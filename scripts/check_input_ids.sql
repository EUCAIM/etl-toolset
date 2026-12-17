-- Compares the identifiers of input csv files with the ingestion schema, to tell why files that
-- "hold the same ids" do not link. It answers what check_imaging_timepoints.sql can only describe as
-- "the timepoints csv never reached the study".
--
-- Not runnable on its own: scripts/check_input_ids.sh loads the files into the temporary tables
-- input_file and input_ids of the same psql session and then feeds this script.
--
-- Every figure is an aggregate: no patient, study or series identifier is printed, so the output
-- can be shared as it is.


-- a value as it would match once the usual stray characters around it are gone: spaces, tabs,
-- quotes, carriage returns, line feeds, no-break spaces and the byte order mark
CREATE FUNCTION pg_temp.clean(v text) RETURNS text LANGUAGE sql IMMUTABLE AS
$$ SELECT btrim(v, ' "''' || chr(9) || chr(10) || chr(13) || chr(160) || chr(65279)) $$;

-- the value as a number when it is digits, one dot and digits, as a UID with a single dot is,
-- else NULL. It never fails: a failed cast would print the value it failed on, an identifier.
CREATE FUNCTION pg_temp.as_number(v text) RETURNS numeric LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
    IF v ~ '^[0-9]{1,100}\.[0-9]{1,100}$' THEN
        RETURN v::numeric;
    END IF;
    RETURN NULL;
EXCEPTION WHEN others THEN
    RETURN NULL;
END
$$;

-- every identifier the ingestion schema holds, by kind and dataset. A patient is known from the
-- clinical data (CancerPatient) or from the DICOM metadata (ImageStudy).
CREATE TEMP TABLE db_ids AS
SELECT 'patient'::text AS kind, lower(datasetidentifier) AS dataset, identifier AS val
FROM eucaim_cdm_ingestion.cancerpatient
UNION
SELECT 'patient', lower(datasetidentifier), patientidentifier
FROM eucaim_cdm_ingestion.imagestudy
WHERE patientidentifier IS NOT NULL
UNION
SELECT 'study', lower(datasetidentifier), imagestudyuid
FROM eucaim_cdm_ingestion.imagestudy
UNION
SELECT 'series', lower(st.datasetidentifier), se.imageseriesuid
FROM eucaim_cdm_ingestion.imageseries se
LEFT JOIN eucaim_cdm_ingestion.imagestudy st ON st.imagestudyuid = se.imagestudyuid
UNION
SELECT 'series', lower(st.datasetidentifier), sg.segmentationseriesuid
FROM eucaim_cdm_ingestion.segmentationseries sg
LEFT JOIN eucaim_cdm_ingestion.imagestudy st ON st.imagestudyuid = sg.imagestudyuid;

ALTER TABLE db_ids ADD COLUMN num numeric;
UPDATE db_ids SET num = pg_temp.as_number(val);

CREATE INDEX ON db_ids (val);
CREATE INDEX ON db_ids (kind, dataset, val);
CREATE INDEX ON db_ids (kind, dataset, lower(val));
CREATE INDEX ON db_ids (kind, dataset, ltrim(val, '0'));
ANALYZE db_ids;

-- one row per identifier cell of the files, for the columns each file has
CREATE TEMP TABLE input_vals AS
SELECT i.file, i.dataset, k.kind, split_part(k.how, ' ', 1) AS column_name, k.val
FROM input_ids i
JOIN input_file f ON f.file = i.file
CROSS JOIN LATERAL (VALUES
        ('patient', i.patientid, f.patient_column),
        ('study',   i.studyuid,  f.study_column),
        ('series',  i.seriesuid, f.series_column)) AS k(kind, val, how)
WHERE k.how NOT LIKE '% missing';
ANALYZE input_vals;


-- 1. The files as the ETL reads them. dataset_in_db false means no identifier of the database
--    belongs to the dataset named in the file name, so nothing of the file can link. A column
--    found "as '<name>'" is there under a name the ETL does not recognise; the comparison below
--    uses it anyway. rows_more_fields and rows_fewer_fields count the rows whose number of fields
--    is not the header's, usually a separator inside a value that is not quoted: the values after
--    it are read under the wrong column, while the columns before it are still right.
\echo
\echo '==== 1. Input files ===='
SELECT f.file,
       f.dataset,
       EXISTS (SELECT 1 FROM db_ids d WHERE d.dataset = f.dataset)        AS dataset_in_db,
       f.separator,
       f.has_bom                                                          AS bom,
       f.crlf_lines,
       pg_temp.csv_field_count(f.header, f.sep_char)                      AS columns,
       f.data_lines,
       (SELECT COUNT(*) FROM input_ids i WHERE i.file = f.file)            AS rows_read,
       (SELECT COUNT(*) FROM input_ids i
         WHERE i.file = f.file AND i.field_count > pg_temp.csv_field_count(f.header, f.sep_char))       AS rows_more_fields,
       (SELECT COUNT(*) FROM input_ids i
         WHERE i.file = f.file AND i.field_count < pg_temp.csv_field_count(f.header, f.sep_char))       AS rows_fewer_fields,
       f.patient_column,
       f.study_column,
       f.series_column
FROM input_file f
ORDER BY f.file;


-- 2. Per file and identifier column: how many values it has and how many the database holds for
--    the dataset. db_not_in_file counts the database identifiers of the dataset that the file does
--    not carry as written; with several files per dataset (prospective and retrospective, say)
--    each file is expected to leave out the others'. Lengths help spot truncated values: a DICOM
--    UID is at most 64 characters.
\echo
\echo '==== 2. Identifier columns ===='
SELECT v.file,
       v.column_name,
       COUNT(*)                                                                  AS cells,
       COUNT(*) FILTER (WHERE COALESCE(pg_temp.clean(v.val), '') = '')           AS empty,
       COUNT(DISTINCT v.val) FILTER (WHERE COALESCE(pg_temp.clean(v.val), '') <> '') AS distinct_values,
       MIN(length(pg_temp.clean(v.val)))                                         AS min_len,
       MAX(length(pg_temp.clean(v.val)))                                         AS max_len,
       (SELECT COUNT(*) FROM db_ids d
         WHERE d.kind = v.kind AND d.dataset = v.dataset)                        AS db_values,
       (SELECT MIN(length(d.val)) || '-' || MAX(length(d.val)) FROM db_ids d
         WHERE d.kind = v.kind AND d.dataset = v.dataset)                        AS db_len,
       (SELECT COUNT(*) FROM db_ids d
         WHERE d.kind = v.kind AND d.dataset = v.dataset
           AND NOT EXISTS (SELECT 1 FROM input_vals x
                           WHERE x.file = v.file AND x.kind = v.kind AND x.val = d.val)) AS db_not_in_file
FROM input_vals v
GROUP BY v.file, v.dataset, v.kind, v.column_name
ORDER BY v.file, MIN(CASE v.kind WHEN 'patient' THEN 1 WHEN 'study' THEN 2 ELSE 3 END);


-- 3. Why the values do or do not match. Each distinct value of a column falls in the first case
--    that applies. The ETL compares identifiers exactly, so from case 3 on the value will not link
--    as it stands; case 2 may, if the reader of the ETL trims the field.
\echo
\echo '==== 3. How the values match the database ===='
WITH vals AS (
    SELECT DISTINCT file, dataset, kind, column_name, val, pg_temp.clean(val) AS c,
           pg_temp.as_number(pg_temp.clean(val)) AS num
    FROM input_vals
    WHERE COALESCE(pg_temp.clean(val), '') <> ''
),
classified AS (
    SELECT v.file, v.kind, v.column_name,
        CASE
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset = v.dataset AND d.val = v.val)
            THEN '1 found as written'
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset = v.dataset AND d.val = v.c)
            THEN '2 found once the spaces, quotes or line breaks around it are removed'
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset = v.dataset AND lower(d.val) = lower(v.c))
            THEN '3 found ignoring upper and lower case'
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset = v.dataset
                         AND ltrim(d.val, '0') = ltrim(v.c, '0'))
            THEN '4 found ignoring leading zeros'
          -- a UID with a single dot reads as a decimal number: a spreadsheet keeps 15 significant
          -- digits of it, rounding the last one in binary, so it may be off by one unit, or writes
          -- it in scientific notation
          WHEN v.c ~* '^[0-9]+(\.[0-9]+)?e[+-]?[0-9]+$'
            OR (v.num IS NOT NULL AND EXISTS (
                  SELECT 1 FROM db_ids d
                  WHERE d.kind = v.kind AND d.dataset = v.dataset AND d.num IS NOT NULL
                    AND abs(d.num - v.num) <= power(10::numeric, -length(split_part(v.c, '.', 2)))))
            THEN '5 a spreadsheet read it as a number: rounded or in scientific notation'
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset <> v.dataset AND d.val = v.c)
            THEN '6 found in another dataset: check the dataset id at the start of the file name'
          WHEN EXISTS (SELECT 1 FROM db_ids d WHERE d.kind <> v.kind AND d.val = v.c)
            THEN '7 found as a ' || (SELECT MIN(d.kind) FROM db_ids d
                                     WHERE d.kind <> v.kind AND d.val = v.c)
                 || ' identifier: the column holds the wrong level'
          WHEN EXISTS (SELECT 1 FROM db_ids d
                       WHERE d.kind = v.kind AND d.dataset = v.dataset
                         AND least(length(d.val), length(v.c)) >= 8
                         AND (left(d.val, length(v.c)) = v.c OR left(v.c, length(d.val)) = d.val))
            THEN '8 one is the beginning of the other: truncated, or with a prefix or suffix added'
          ELSE '9 not in the database'
        END AS cause
    FROM vals v
)
SELECT file, column_name, cause, COUNT(*) AS distinct_values
FROM classified
GROUP BY file, kind, column_name, cause
ORDER BY file, MIN(CASE kind WHEN 'patient' THEN 1 WHEN 'study' THEN 2 ELSE 3 END), cause;


-- 4. Rows whose study is in the database but under another patient, or whose series is in the
--    database but under another study. Only rows where both values are found count.
\echo
\echo '==== 4. Consistency of each row with the database ===='
SELECT i.file,
       'study belongs to the PatientID of the row'                                   AS check_name,
       COUNT(*)                                                                      AS rows_found,
       COUNT(*) FILTER (WHERE st.patientidentifier IS DISTINCT FROM pg_temp.clean(i.patientid)) AS offenders
FROM input_ids i
JOIN input_file f ON f.file = i.file
JOIN eucaim_cdm_ingestion.imagestudy st
  ON st.imagestudyuid = pg_temp.clean(i.studyuid) AND lower(st.datasetidentifier) = i.dataset
WHERE f.patient_column NOT LIKE '% missing' AND f.study_column NOT LIKE '% missing'
GROUP BY i.file
UNION ALL
SELECT i.file,
       'series belongs to the StudyInstanceUID of the row',
       COUNT(*),
       COUNT(*) FILTER (WHERE se.imagestudyuid IS DISTINCT FROM pg_temp.clean(i.studyuid))
FROM input_ids i
JOIN input_file f ON f.file = i.file
JOIN eucaim_cdm_ingestion.imageseries se ON se.imageseriesuid = pg_temp.clean(i.seriesuid)
WHERE f.study_column NOT LIKE '% missing' AND f.series_column NOT LIKE '% missing'
GROUP BY i.file
ORDER BY 1, 2;
