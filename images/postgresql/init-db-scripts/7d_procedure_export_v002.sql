-- Step 7d Eucaim CDM: CSV export and report without touching the server filesystem (v002)
--
-- Steps 7b and 7c write the CDM bundle and its report with a server side COPY, and read
-- them back with pg_ls_dir and pg_read_file. That needs pg_write_server_files and
-- pg_read_server_files (or a superuser), and it only lands in output_data because the
-- docker-compose distribution mounts that folder into the Postgres container too. The
-- reference node has neither: its Postgres is shared, outside the NiFi pod, and those
-- roles give access to the server's whole filesystem, so they are not granted.
--
-- v002 moves the files to the other side of the connection. The database still decides
-- WHAT is exported and WHAT the report says; NiFi (scripts/ExportCdmBundle.groovy) runs
-- the statements below with COPY ... TO STDOUT, which needs nothing beyond SELECT, and
-- writes the files itself into output_data/cdm. The order and the guarantees of v001
-- are kept, and enforced by the caller:
--
--   0. transform                        transform_dataset_for_export_v002
--   1. manifest as in_progress          export_manifest_copy_v002(.., false)
--   2. one CSV per table with rows, or
--      header only when a previous file
--      of that table is already there    export_inventory_v002(..).copy_sql
--   3. manifest as complete             export_manifest_copy_v002(.., true)
--   4. log row of the export            export_dataset_log_v002
--   5. report                           report_dataset_lines_v002(.., bundle)
--                                       or report_dataset_failed_v002 if it raises
--
-- Run steps 0 to 3 in one REPEATABLE READ transaction, so the counts in the manifest
-- are the rows in the files and the transform's log rows share the export's now(),
-- which is how the report tells this run from the earlier ones. The flow chooses v001 or v002 from CDM_EXPORT_VERSION;
-- nothing here replaces or changes a v001 object, and both can live in one database.
--
-- Every object is CREATE OR REPLACE and holds no data: on the reference node this file
-- is applied again on every start, by the project user, who is not a superuser.
-- Changing the result type of one of these functions later needs a new version, not an
-- edit: CREATE OR REPLACE cannot change it on a database that already has the old one.


-- The transform part of transform_and_export_dataset_v001, alone. ExportCdmBundle.groovy
-- calls it inside its export transaction; the schema upgrade calls it on its own.
CREATE OR REPLACE PROCEDURE eucaim_etl_aux.transform_dataset_for_export_v002(p_dataset_id text)
LANGUAGE plpgsql
AS $$
BEGIN
    CALL eucaim_etl_aux.transform_dataset_v001(p_dataset_id);
END;
$$;


-- One row per eucaim_cdm_output.v_export_* view, in the order v001 exports them, with
-- the statement that writes its file. The statement is built here, with the identifiers
-- and the dataset quoted by the database, so the caller never assembles SQL.
CREATE OR REPLACE FUNCTION eucaim_etl_aux.export_inventory_v002(p_dataset_id text)
RETURNS TABLE (cdm_table text, file_name text, row_count bigint, header text, copy_sql text)
LANGUAGE plpgsql
SET search_path = eucaim_etl_aux, eucaim_cdm_output
AS $$
DECLARE
    v_view    text;
    v_select  text;
    v_tables  integer := 0;
BEGIN
    -- The identifier ends up in a file name on the caller's side, so it may carry no
    -- separator or parent reference, as in v001
    IF p_dataset_id IS NULL OR p_dataset_id !~ '^[A-Za-z0-9_-]{1,150}$' THEN
        RAISE EXCEPTION 'export_dataset_to_csv: refusing to export, dataset id % is not a plain identifier', p_dataset_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM eucaim_cdm_output.dataset d WHERE d.dataset_id = p_dataset_id) THEN
        RAISE EXCEPTION 'export_dataset_to_csv: dataset % has no rows in eucaim_cdm_output, run transform_dataset_v001 first', p_dataset_id;
    END IF;

    FOR v_view IN
        SELECT v.table_name
        FROM information_schema.views v
        WHERE v.table_schema = 'eucaim_cdm_output'
          AND v.table_name LIKE 'v_export\_%'
        ORDER BY v.table_name
    LOOP
        cdm_table := substring(v_view from 10);   -- strips the v_export_ prefix
        file_name := p_dataset_id || '__' || cdm_table || '.csv';

        -- The CDM header: the view's columns minus the one added to know the dataset
        SELECT string_agg(quote_ident(c.column_name), ', ' ORDER BY c.ordinal_position),
               string_agg(c.column_name, ',' ORDER BY c.ordinal_position)
        INTO v_select, header
        FROM information_schema.columns c
        WHERE c.table_schema = 'eucaim_cdm_output'
          AND c.table_name = v_view
          AND c.column_name <> 'export_dataset_id';

        EXECUTE format('SELECT count(*) FROM eucaim_cdm_output.%I WHERE export_dataset_id = %L', v_view, p_dataset_id)
        INTO row_count;

        copy_sql := format(
            'COPY (SELECT %s FROM eucaim_cdm_output.%I WHERE export_dataset_id = %L) TO STDOUT WITH (FORMAT csv, HEADER true)',
            v_select, v_view, p_dataset_id);

        v_tables := v_tables + 1;
        RETURN NEXT;
    END LOOP;

    IF v_tables = 0 THEN
        RAISE EXCEPTION 'export_dataset_to_csv: no v_export_* view found in eucaim_cdm_output, nothing was exported';
    END IF;
END;
$$;


-- The statement that writes <dataset_id>__manifest.csv, with the columns and the order
-- of v001. In progress it is a single row with no table; complete, one row per table.
-- p_exported_at is the same value for both, taken once by the caller (SELECT now()).
CREATE OR REPLACE FUNCTION eucaim_etl_aux.export_manifest_copy_v002(
    p_dataset_id  text,
    p_exported_at timestamptz,
    p_complete    boolean
)
RETURNS text
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_dataset_id IS NULL OR p_dataset_id !~ '^[A-Za-z0-9_-]{1,150}$' THEN
        RAISE EXCEPTION 'export_dataset_to_csv: refusing to export, dataset id % is not a plain identifier', p_dataset_id;
    END IF;

    IF NOT p_complete THEN
        RETURN format(
            'COPY (SELECT %L::text AS dataset_id, %L::timestamptz AS exported_at, %L::text AS status, '
            'NULL::text AS cdm_table, NULL::bigint AS row_count) TO STDOUT WITH (FORMAT csv, HEADER true)',
            p_dataset_id, p_exported_at, 'in_progress');
    END IF;

    RETURN format(
        'COPY (SELECT %L::text AS dataset_id, %L::timestamptz AS exported_at, %L::text AS status, '
        'i.cdm_table, i.row_count FROM eucaim_etl_aux.export_inventory_v002(%L) i ORDER BY i.cdm_table) '
        'TO STDOUT WITH (FORMAT csv, HEADER true)',
        p_dataset_id, p_exported_at, 'complete', p_dataset_id);
END;
$$;


-- The ProcessLog row v001 writes at the end of the export. The report (section 5) finds
-- the start of the last cdm_output run by this step name, so it must stay the same.
CREATE OR REPLACE PROCEDURE eucaim_etl_aux.export_dataset_log_v002(
    p_dataset_id text,
    p_total      bigint,
    p_tables     integer,
    p_output_dir text
)
LANGUAGE plpgsql
AS $$
BEGIN
    CALL eucaim_etl_aux.insert_log_v001(
        p_dataset_id || '__manifest.csv', p_dataset_id, 'cdm_output', 'export', '1',
        'export_dataset_to_csv', 'INFO', 'OK',
        format('Exported %s rows over %s CDM tables to %s', p_total, p_tables, p_output_dir));
END;
$$;


-- The WARN v001 logs when the report fails after a good export. The bundle stands: the
-- report is a reading of it, and losing the reading is not worth losing the bundle.
CREATE OR REPLACE PROCEDURE eucaim_etl_aux.report_dataset_failed_v002(p_dataset_id text, p_error text)
LANGUAGE plpgsql
AS $$
BEGIN
    CALL eucaim_etl_aux.insert_log_v001(
        p_dataset_id || '__report.md', p_dataset_id, 'cdm_output', 'export', '2',
        'report_dataset', 'WARN', 'ERROR',
        'The bundle was exported but its report could not be written: ' || p_error);
END;
$$;


-- The lines of <dataset_id>__report.md, one per row, for the caller to write as they
-- come. Same report as report_dataset_v001 (step 7c), with the two reads it did on disk
-- replaced by what the caller read back after writing the bundle:
--
--   p_bundle = {"manifest_status": "<third field of the manifest's second line>",
--               "files": {"<file name>": "<its first line>", ...}}
--
-- "files" lists the dataset's .csv files present in the output folder. A missing
-- manifest is a missing or null manifest_status; a manifest with no second line is ''. Keep this body in step with 7c: a
-- change to the report goes to both, and a v001 and a v002 run of the same dataset
-- must produce the same report but for the Generated line and the footer.
CREATE OR REPLACE FUNCTION eucaim_etl_aux.report_dataset_lines_v002(
    p_dataset_id text,
    p_bundle     jsonb
)
RETURNS SETOF text
LANGUAGE plpgsql
SET search_path = eucaim_etl_aux, eucaim_cdm_output
AS $$
DECLARE
    v_md          text[] := ARRAY[]::text[];
    v_existing    text[];
    v_view        text;
    v_table       text;
    v_columns     text;
    v_rows        bigint;
    v_total       bigint := 0;
    v_header      text;
    v_first_line  text;
    v_status      text;
    v_bad_headers integer := 0;
    v_missing     integer := 0;
    v_studies     bigint;
    v_orphans     bigint;
    v_no_tp       bigint;
    v_no_proc     bigint;
    v_empty       text[] := ARRAY[]::text[];
    v_absent      text[] := ARRAY[]::text[];
    v_producible  boolean;
    v_mapped      bigint;
    v_unmapped    bigint;
    v_blank       bigint;
    v_nf          bigint;
    v_nf_shown    integer := 0;
    v_since       text;
    v_earlier     bigint;
    -- Neither ProcessLog nor the mapping results carry a run id, and nothing clears them
    -- between runs. A run is told apart by time instead: a pause longer than this between
    -- two run starts (or two mapping rows) means a new run began
    v_run_gap     interval := interval '15 minutes';
    v_shown       integer := 0;
    r             record;
BEGIN
    IF p_dataset_id IS NULL OR p_dataset_id !~ '^[A-Za-z0-9_-]{1,150}$' THEN
        RAISE EXCEPTION 'report_dataset: dataset id % is not a plain identifier', p_dataset_id;
    END IF;

    -- What the export left on disk, as the caller read it back after writing: the
    -- database never touches the output folder in v002 (see the header of this file)
    SELECT coalesce(array_agg(f), '{}') INTO v_existing
    FROM jsonb_object_keys(coalesce(p_bundle -> 'files', '{}'::jsonb)) f
    WHERE starts_with(f, p_dataset_id || '__') AND f LIKE '%.csv';

    -- The manifest's own verdict, read back from disk by the caller rather than assumed
    v_status := coalesce(p_bundle ->> 'manifest_status', 'no manifest');

    ---------------------------------------------------------------- heading
    v_md := v_md || ARRAY[
        '# EUCAIM ETL report',
        '',
        '| | |',
        '|---|---|',
        '| Dataset | `' || p_dataset_id || '` |',
        '| Title | ' || eucaim_etl_aux.md_cell((SELECT dataset_title FROM eucaim_cdm_output.dataset WHERE dataset_id = p_dataset_id)) || ' |',
        '| Generated | ' || to_char(now(), 'YYYY-MM-DD HH24:MI:SS') || ' |',
        '| Bundle status | **' || v_status || '** |',
        '| CDM | clinical v4.2, imaging v4.1 |',
        '',
        '> This report contains no patient identifier and no identifying data. Every',
        '> figure below is an aggregate over the dataset. The source values listed in',
        '> section 3 are the vocabulary of the source file, never linked to a patient.',
        ''];

    ------------------------------------------------- 1. what was exported
    v_md := v_md || ARRAY['## 1. What was exported', '', '| CDM table | Rows |', '|---|---:|'];

    FOR v_view IN
        SELECT table_name FROM information_schema.views
        WHERE table_schema = 'eucaim_cdm_output' AND table_name LIKE 'v_export\_%'
        ORDER BY table_name
    LOOP
        v_table := substring(v_view from 10);
        EXECUTE format('SELECT count(*) FROM eucaim_cdm_output.%I WHERE export_dataset_id = %L', v_view, p_dataset_id)
        INTO v_rows;

        IF v_rows > 0 THEN
            v_md    := v_md || ('| ' || v_table || ' | ' || v_rows || ' |');
            v_total := v_total + v_rows;

            -- 2. does the file on disk say the same thing?
            IF NOT (p_dataset_id || '__' || v_table || '.csv') = ANY(v_existing) THEN
                v_missing := v_missing + 1;
                v_md := v_md || ('| ' || v_table || ' | **file missing** |');
            ELSE
                SELECT string_agg(column_name, ',' ORDER BY ordinal_position) INTO v_columns
                FROM information_schema.columns
                WHERE table_schema = 'eucaim_cdm_output' AND table_name = v_view
                  AND column_name <> 'export_dataset_id';

                v_first_line := coalesce(p_bundle -> 'files' ->> (p_dataset_id || '__' || v_table || '.csv'), '');
                v_header := rtrim(v_first_line, E'\r');
                IF v_header <> v_columns THEN
                    v_bad_headers := v_bad_headers + 1;
                END IF;
            END IF;
        ELSE
            -- keep it for section 4, where the distinction is made
            SELECT EXISTS (
                SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'eucaim_etl_aux' AND p.proname = 'transform_dataset_v001'
                  AND p.prosrc ~* ('INSERT\s+INTO\s+eucaim_cdm_output\.' || v_table || '\M')
            ) INTO v_producible;

            IF v_producible THEN
                v_empty := v_empty || v_table;
            ELSE
                v_absent := v_absent || v_table;
            END IF;
        END IF;
    END LOOP;

    v_md := v_md || ARRAY['| **Total** | **' || v_total || '** |', ''];

    ---------------------------------------------------------- 2. integrity
    v_md := v_md || ARRAY['## 2. Integrity', ''];
    IF v_status <> 'complete' THEN
        v_md := v_md || ('- ❌ the manifest says `' || v_status || '`: this bundle is not complete and must not be used');
    ELSE
        v_md := v_md || '- ✅ the manifest declares the bundle complete'::text;
    END IF;
    IF v_missing > 0 THEN
        v_md := v_md || ('- ❌ ' || v_missing || ' table(s) have rows but no file on disk');
    END IF;
    IF v_bad_headers > 0 THEN
        v_md := v_md || ('- ❌ ' || v_bad_headers || ' file(s) have a header that is not the CDM column list of their table');
    ELSIF v_missing = 0 THEN
        v_md := v_md || '- ✅ every exported file was read back and its header is the CDM column list of its table'::text;
    END IF;

    -- DICOM studies reach the CDM only through an imaging procedure, and that link is made by
    -- the timepoints file. A study left unlinked drops out of the output together with its
    -- series and modality rows, without any error: the pipeline log only has INFO rows and the
    -- orphan warning of the output procedure goes to the database log, which nobody reads
    -- The breakdown is the one transform_dataset_v001 logs, so both say the same
    SELECT count(*),
           count(*) FILTER (WHERE o.orphan),
           count(*) FILTER (WHERE o.orphan AND s.ImagingTimepoint IS NULL),
           count(*) FILTER (WHERE o.orphan AND s.ImagingTimepoint IS NOT NULL
                              AND NOT EXISTS (SELECT 1
                                              FROM eucaim_cdm_ingestion.ImagingProcedure ip
                                              JOIN eucaim_cdm_ingestion.PrimaryCancerCondition pcc
                                                ON ip.PrimaryCancerConditionIdentifier = pcc.Identifier
                                              WHERE pcc.PatientIdentifier = s.PatientIdentifier
                                                AND ip.ImagingTimepoint   = s.ImagingTimepoint))
    INTO v_studies, v_orphans, v_no_tp, v_no_proc
    FROM eucaim_cdm_ingestion.ImageStudy s
    CROSS JOIN LATERAL (SELECT NOT EXISTS (SELECT 1 FROM eucaim_cdm_output.procedure op
                                           WHERE op.procedure_id = s.ImagingProcedureIdentifier
                                             AND op.patient_id   = s.PatientIdentifier) AS orphan) o
    WHERE s.DatasetIdentifier = p_dataset_id;

    IF v_studies > 0 THEN
        IF v_orphans = 0 THEN
            v_md := v_md || ('- ✅ the ' || v_studies || ' ingested DICOM studies are linked to an imaging procedure')::text;
        ELSE
            v_md := v_md || ('- ❌ ' || v_orphans || ' of ' || v_studies || ' ingested DICOM studies are NOT in the CDM, '
                          || 'and their series and modality rows are left out with them')::text;
            IF v_no_tp > 0 THEN
                v_md := v_md || ('    - ' || v_no_tp || ' have no timepoint: the imaging timepoints csv did not reach '
                              || 'them. Check that it holds the same PatientID and StudyInstanceUID as the DICOM '
                              || 'metadata and that its Timepoint column is a whole number (if it has not been '
                              || 'ingested yet, this is expected)')::text;
            END IF;
            IF v_no_proc > 0 THEN
                v_md := v_md || ('    - ' || v_no_proc || ' have a timepoint, but the clinical data has no imaging '
                              || 'procedure for that patient at that timepoint. Check the timepoints csv against '
                              || 'the imaging procedures of the clinical file')::text;
            END IF;
            IF v_orphans - v_no_tp - v_no_proc > 0 THEN
                v_md := v_md || ('    - ' || (v_orphans - v_no_tp - v_no_proc) || ' have a timepoint and a matching '
                              || 'imaging procedure, and still are not linked: this is an ETL fault, please report it')::text;
            END IF;
        END IF;
    END IF;
    v_md := v_md || ''::text;

    ----------------------------------------------------- 3. mapping quality
    -- The lookups write the literal 'NOT FOUND' when a term has no concept, so that string
    -- is an unmapped value, not a code. A source value that is empty has nothing to map:
    -- it is counted apart instead of inflating the share of failures.
    -- Only the last mapping run counts: the table keeps every run since the node was set
    -- up, and the older ones describe lookups that may have changed since. Its timestamps
    -- come from the mapping service, not from the database, so the run is found from
    -- them alone rather than compared with ProcessLog
    DROP TABLE IF EXISTS pg_temp.report_mapping;
    CREATE TEMP TABLE report_mapping AS
    WITH m AS (
        SELECT propertyNameOriginal, originalValue, codeInEUCAIM, mappingTimestamp::timestamp AS ts
        FROM eucaim_cdm_ingestion.MappedCodeableConceptsResults
        WHERE datasetId = p_dataset_id
    ), starts AS (
        SELECT ts, ts - lag(ts) OVER (ORDER BY ts) AS pause
        FROM (SELECT DISTINCT ts FROM m) d
    )
    SELECT m.*, (m.ts >= (SELECT max(ts) FROM starts WHERE pause IS NULL OR pause > v_run_gap)) AS last_run
    FROM m;

    SELECT count(*) FILTER (WHERE last_run AND coalesce(codeInEUCAIM, '') NOT IN ('', 'NOT FOUND')),
           count(*) FILTER (WHERE last_run AND coalesce(codeInEUCAIM, '') IN ('', 'NOT FOUND')
                              AND coalesce(trim(originalValue), '') <> ''),
           count(*) FILTER (WHERE last_run AND coalesce(codeInEUCAIM, '') IN ('', 'NOT FOUND')
                              AND coalesce(trim(originalValue), '') =  ''),
           to_char(min(ts) FILTER (WHERE last_run), 'YYYY-MM-DD HH24:MI'),
           count(*) FILTER (WHERE NOT last_run)
    INTO v_mapped, v_unmapped, v_blank, v_since, v_earlier
    FROM report_mapping;

    v_md := v_md || ARRAY['## 3. Mapping quality', ''];

    IF coalesce(v_mapped, 0) + coalesce(v_unmapped, 0) + coalesce(v_blank, 0) = 0 THEN
        v_md := v_md || ARRAY['No mapping result recorded for this dataset.', ''];
    ELSE
        v_md := v_md || ARRAY[
            '| | |',
            '|---|---:|',
            '| Source values mapped to a EUCAIM code | ' || v_mapped || ' |',
            '| Source values with **no** EUCAIM code | ' || v_unmapped || ' |',
            '| Source values left empty (nothing to map) | ' || v_blank || ' |',
            '| Share unmapped | **' || round(100.0 * v_unmapped / nullif(v_mapped + v_unmapped, 0), 1) || '%** |',
            '| Mapping run started | ' || coalesce(v_since, '-') || ' |',
            '| Results of earlier runs, not counted | ' || v_earlier || ' |',
            ''];

        -- Empty values are left out of the list: they are already counted above, and in a
        -- source file with one row per treatment or per event they outnumber the real
        -- failures by far and push them out of sight
        IF v_unmapped > 0 THEN
            v_md := v_md || ARRAY[
                'Every source value below reached the mapping and came out without a code, so',
                'the data behind it is not in the CDM output. Each row is a distinct value and',
                'how many times it appeared. Empty values are not listed: they are a gap in',
                'the source file, not a failure of the mapping, and are counted above.',
                '',
                '| Source column | Source value | Times |',
                '|---|---|---:|'];

            FOR r IN
                SELECT propertyNameOriginal AS col, originalValue AS val, count(*) AS n
                FROM report_mapping
                WHERE last_run AND coalesce(codeInEUCAIM, '') IN ('', 'NOT FOUND')
                  AND coalesce(trim(originalValue), '') <> ''
                GROUP BY 1, 2
                ORDER BY count(*) DESC, 1, 2
                LIMIT 100
            LOOP
                v_md    := v_md || ('| ' || eucaim_etl_aux.md_cell(r.col) || ' | ' || eucaim_etl_aux.md_cell(r.val) || ' | ' || r.n || ' |');
                v_shown := v_shown + 1;
            END LOOP;

            IF v_shown = 100 THEN
                v_md := v_md || ARRAY['', '_Only the 100 most frequent are listed; output_data/mapping_logs has them all._'];
            END IF;
            v_md := v_md || ''::text;
        END IF;
    END IF;

    -- The mapping log only covers the clinical columns. The DICOM-derived ones (series body
    -- site, manufacturer...) never reach it, so the exported CDM itself is scanned for the
    -- literal the lookups leave behind when a term has no concept
    v_md := v_md || ARRAY['### Unresolved values in the exported CDM', ''];
    FOR r IN
        SELECT c.table_name AS vw, c.column_name AS col
        FROM information_schema.columns c
        WHERE c.table_schema = 'eucaim_cdm_output' AND c.table_name LIKE 'v\_export\_%'
          AND c.column_name <> 'export_dataset_id'
          AND c.data_type IN ('character varying', 'text', 'character')
        ORDER BY c.table_name, c.ordinal_position
    LOOP
        EXECUTE format('SELECT count(*) FROM eucaim_cdm_output.%I WHERE export_dataset_id = %L AND %I = %L',
                       r.vw, p_dataset_id, r.col, 'NOT FOUND')
        INTO v_nf;
        IF v_nf > 0 THEN
            IF v_nf_shown = 0 THEN
                v_md := v_md || ARRAY[
                    'These cells hold the text `NOT FOUND` instead of a code: the term reached a',
                    'lookup and no concept matched. Add it to the lookup tables or the ontology.',
                    '',
                    '| CDM table | Column | Cells |',
                    '|---|---|---:|'];
            END IF;
            v_md := v_md || ('| ' || substring(r.vw from 10) || ' | ' || r.col || ' | ' || v_nf || ' |');
            v_nf_shown := v_nf_shown + 1;
        END IF;
    END LOOP;
    IF v_nf_shown = 0 THEN
        v_md := v_md || '- ✅ no exported cell holds `NOT FOUND`'::text;
    END IF;
    v_md := v_md || ''::text;

    ----------------------------------------------------- 4. CDM coverage
    v_md := v_md || ARRAY['## 4. CDM coverage', ''];
    IF array_length(v_empty, 1) > 0 THEN
        v_md := v_md || ARRAY[
            'The ETL knows how to fill these, and this dataset brought no data for them:',
            '',
            '- ' || array_to_string(v_empty, ', '),
            ''];
    END IF;
    IF array_length(v_absent, 1) > 0 THEN
        v_md := v_md || ARRAY[
            'No coverage yet in current branch:',
            '',
            '- ' || array_to_string(v_absent, ', '),
            ''];
    END IF;

    ------------------------------------------------------- 5. pipeline log
    -- Each input (clinical data, DICOM metadata, timepoints) is run on its own and can be
    -- run again without the others, so each one is read from the start of ITS last run:
    -- the last loop01 step 1, or the first of a burst of them when several files went in
    -- together. The transform and export (cdm_output) are one transaction, whose rows all
    -- carry the timestamp of its export. A type with no recorded start is read in full
    v_md := v_md || ARRAY['## 5. Pipeline log', ''];
    DROP TABLE IF EXISTS pg_temp.report_log;
    CREATE TEMP TABLE report_log AS
    WITH l AS (
        SELECT * FROM eucaim_cdm_ingestion.ProcessLog WHERE datasetId = p_dataset_id
    ), starts AS (
        SELECT datasetType, timestamp AS ts,
               timestamp - lag(timestamp) OVER (PARTITION BY datasetType ORDER BY timestamp) AS pause
        FROM l
        WHERE (pipelineStage = 'loop01' AND stepNumber = 1 AND level = 'INFO')
           OR (datasetType = 'cdm_output' AND stepName = 'export_dataset_to_csv')
    ), run AS (
        SELECT datasetType, max(ts) AS started
        FROM starts
        WHERE pause IS NULL OR pause > v_run_gap OR datasetType = 'cdm_output'
        GROUP BY datasetType
    )
    SELECT l.*, run.started
    FROM l LEFT JOIN run ON run.datasetType IS NOT DISTINCT FROM l.datasetType
    WHERE run.started IS NULL OR l.timestamp >= run.started;

    SELECT count(*) INTO v_earlier
    FROM eucaim_cdm_ingestion.ProcessLog WHERE datasetId = p_dataset_id;
    v_earlier := v_earlier - (SELECT count(*) FROM report_log);

    IF NOT EXISTS (SELECT 1 FROM report_log) THEN
        v_md := v_md || ARRAY['No pipeline step recorded for this dataset.', ''];
    ELSE
        v_md := v_md || ARRAY['Only the last run of each input is read:', '',
                              '| Input | Last run started |', '|---|---|'];
        FOR r IN
            SELECT datasetType AS input, to_char(coalesce(max(started), min(timestamp)), 'YYYY-MM-DD HH24:MI:SS') AS ts
            FROM report_log GROUP BY datasetType ORDER BY 2
        LOOP
            v_md := v_md || ('| ' || eucaim_etl_aux.md_cell(r.input) || ' | ' || r.ts || ' |');
        END LOOP;
        v_md := v_md || ARRAY['', v_earlier || ' rows of earlier runs are not counted.', ''];

        v_md := v_md || ARRAY['| Level | Steps |', '|---|---:|'];
        FOR r IN
            SELECT level, count(*) AS n FROM report_log GROUP BY level ORDER BY level
        LOOP
            v_md := v_md || ('| ' || eucaim_etl_aux.md_cell(r.level) || ' | ' || r.n || ' |');
        END LOOP;
        v_md := v_md || ''::text;

        IF EXISTS (SELECT 1 FROM report_log WHERE level <> 'INFO') THEN
            v_md := v_md || ARRAY['| When | Input | Stage | Step | Level | Message |', '|---|---|---|---|---|---|'];
            FOR r IN
                SELECT to_char(timestamp, 'YYYY-MM-DD HH24:MI:SS') AS ts, datasetType AS input,
                       pipelineStage AS stage, stepName AS step, level, message
                FROM report_log
                WHERE level <> 'INFO'
                ORDER BY timestamp DESC
                LIMIT 50
            LOOP
                v_md := v_md || ('| ' || r.ts || ' | ' || eucaim_etl_aux.md_cell(r.input) || ' | '
                              || eucaim_etl_aux.md_cell(r.stage) || ' | '
                              || eucaim_etl_aux.md_cell(r.step) || ' | ' || eucaim_etl_aux.md_cell(r.level)
                              || ' | ' || eucaim_etl_aux.md_cell(r.message) || ' |');
            END LOOP;
            IF (SELECT count(*) FROM report_log WHERE level <> 'INFO') > 50 THEN
                v_md := v_md || ARRAY['', '_Only the 50 most recent are listed; output_data/etl_process_logs has them all._'];
            END IF;
        ELSE
            -- A clean log is not by itself evidence that nothing failed: a file can still
            -- fail in a way that neither the flows nor ProvenanceToProcessLog record
            v_md := v_md || ARRAY[
                'No warning or error recorded in the last run of this dataset. Failures the',
                'pipeline does not record are found in output_data/etl_process_logs/etl-errors.log.',
                ''];
        END IF;
    END IF;

    DROP TABLE pg_temp.report_mapping;
    DROP TABLE pg_temp.report_log;

    v_md := v_md || ARRAY['', '---', '', 'Generated by `eucaim_etl_aux.report_dataset_lines_v002`. Checks the bundle against the',
                          'database it came from; `scripts/check_cdm_bundle.sh` runs the same comparison on demand.'];

    CALL eucaim_etl_aux.insert_log_v001(
        p_dataset_id || '__report.md', p_dataset_id, 'cdm_output', 'export', '2',
        'report_dataset', 'INFO', 'OK',
        format('Report written, %s rows exported, %s source values unmapped', v_total, coalesce(v_unmapped, 0)));

    RETURN QUERY SELECT t.line FROM unnest(v_md) WITH ORDINALITY t(line, i) ORDER BY t.i;
END;
$$;
