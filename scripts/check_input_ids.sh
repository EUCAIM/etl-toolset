#!/bin/bash
###
### Compares the identifiers of input csv files with the identifiers the ETL
### ingested, to tell why two files that "hold the same ids" do not link.
###
### It is meant for the cases check_imaging_timepoints.sql can only describe:
### "the timepoints csv never reached the study". It takes the files the node
### fed to the ETL (timepoints, DICOM metadata, clinical data) and, for each of
### their PatientID, StudyInstanceUID and SeriesInstanceUID columns, counts how
### many values the ingestion schema holds exactly as written, and for those it
### does not, the first explanation that applies: surrounding spaces, quotes or
### carriage returns, letter case, leading zeros, a truncated value, a number a
### spreadsheet rewrote, a value of another dataset or of another level (a
### series UID in the study column), or a value the database does not have at all.
###
### The dataset of each file is taken from its name the way the ETL takes it, the
### text before the first "_", in lower case. The separator is detected the way
### the ETL detects it (comma, semicolon or tab).
###
### It reads the files and the database and changes neither: the files are loaded
### into temporary tables of the psql session, which vanish when it ends. It
### prints aggregates only, the header names of the files and counts, never an
### identifier, so its output can be shared as it is.
###
### Usage:
###   scripts/check_input_ids.sh <file.csv> [<file.csv> ...]
###   scripts/check_input_ids.sh --dataset <dataset_id> <file.csv> ...
###
### Options:
###   --dataset <id>        use this dataset id instead of the one in the file names
###   --patient-col <name>  column holding the patient id   (default PatientID)
###   --study-col <name>    column holding the study UID    (default StudyInstanceUID)
###   --series-col <name>   column holding the series UID   (default SeriesInstanceUID)
###
### Example, for a dataset whose imaging studies have no timepoint:
###   scripts/check_input_ids.sh input_data/image_timepoints/<id>_*.csv \
###       input_data/image_metadata/<id>_*.csv
###

set -e
set -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$ROOT_DIR/scripts"

usage() {
    awk 'NR>1 && /^###/ {sub(/^### ?/,""); print; next} NR>1 {exit}' "${BASH_SOURCE[0]}"
    exit "${1:-0}"
}

DATASET=""
PATIENT_COL="PatientID"
STUDY_COL="StudyInstanceUID"
SERIES_COL="SeriesInstanceUID"
FILES=()

while [ $# -gt 0 ]; do
    case "$1" in
        --dataset) DATASET="$2"; shift 2 ;;
        --patient-col) PATIENT_COL="$2"; shift 2 ;;
        --study-col) STUDY_COL="$2"; shift 2 ;;
        --series-col) SERIES_COL="$2"; shift 2 ;;
        -h|--help) usage 0 ;;
        -*) echo "Unknown option: $1" >&2; usage 1 ;;
        *) FILES+=("$1"); shift ;;
    esac
done

[ ${#FILES[@]} -gt 0 ] || usage 1
for f in "${FILES[@]}"; do
    [ -f "$f" ] || { echo "❌ $f not found" >&2; exit 1; }
done

# POSTGRES_CONTAINER may be set to point the check at another container
POSTGRES_CONTAINER=${POSTGRES_CONTAINER:-$(docker compose -f "$ROOT_DIR/docker-compose.yaml" ps -q nifi-postgres)}
if [ -z "$POSTGRES_CONTAINER" ]; then
    echo "❌ nifi-postgres is not running (docker compose ps found nothing)"
    exit 1
fi

sql_quote() {
    printf "'%s'" "${1//\'/\'\'}"
}

# the same rule as RouteOnTypeOfSeparator in the ingest flows: the character
# that appears most in the header, comma winning a tie
detect_separator() {
    local header="$1" commas semis tabs
    commas=$(tr -cd ',' <<< "$header" | wc -c)
    semis=$(tr -cd ';' <<< "$header" | wc -c)
    tabs=$(tr -cd '\t' <<< "$header" | wc -c)
    if [ "$tabs" -gt 0 ] && [ "$tabs" -gt "$commas" ] && [ "$tabs" -gt "$semis" ]; then
        echo "tab"
    elif [ "$semis" -gt 0 ] && [ "$semis" -gt "$commas" ] && [ "$semis" -ge "$tabs" ]; then
        echo "semicolon"
    else
        echo "comma"
    fi
}

# position (1-based) of a column in the header and how it was found: "exact",
# "as '<name>'" when only a loose comparison finds it, or "missing"
find_column() {
    local wanted="$1"; shift
    local names=("$@") i loose_wanted loose_name
    for i in "${!names[@]}"; do
        if [ "${names[$i]}" = "$wanted" ]; then
            echo "$((i + 1)) exact"
            return
        fi
    done
    loose_wanted=$(tr -d ' _-' <<< "${wanted,,}")
    for i in "${!names[@]}"; do
        loose_name=$(tr -d ' _-' <<< "${names[$i],,}")
        if [ "$loose_name" = "$loose_wanted" ]; then
            echo "$((i + 1)) as '${names[$i]}'"
            return
        fi
    done
    echo "0 missing"
}

# the whole session goes to psql on stdin: the csv rows travel inline after each
# COPY ... FROM STDIN, so nothing has to be copied into the container
build_session() {
    # an error must not quote the row it failed on: that row holds identifiers
    echo '\set VERBOSITY terse'
    echo '\set SHOW_CONTEXT never'
    echo "CREATE TEMP TABLE input_file (file text, dataset text, separator text, sep_char text, has_bom boolean, crlf_lines integer, header text, data_lines integer, patient_column text, study_column text, series_column text);"
    echo "CREATE TEMP TABLE input_ids (file text, dataset text, field_count integer, patientid text, studyuid text, seriesuid text);"
    # the rows are split here rather than by COPY, which rejects a whole file
    # for one row with more or fewer fields than the header; the ETL reader
    # does not, and the identifier columns usually come before the field that
    # holds the stray separator. A field is either quoted, with "" for a quote,
    # or runs up to the next separator.
    cat <<'SQL'
CREATE FUNCTION pg_temp.csv_fields(line text, sep text) RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
    SELECT array_agg(CASE WHEN m[1] LIKE '"%"' AND length(m[1]) >= 2
                          THEN replace(substr(m[1], 2, length(m[1]) - 2), '""', '"')
                          ELSE m[1] END ORDER BY n)
    FROM regexp_matches(line, '("(?:[^"]|"")*"|[^' || sep || ']*)(?:' || sep || '|$)', 'g')
         WITH ORDINALITY AS r(m, n)
$$;
CREATE FUNCTION pg_temp.csv_field_count(line text, sep text) RETURNS integer LANGUAGE sql IMMUTABLE AS $$
    SELECT length(regexp_replace(regexp_replace(line, '"(?:[^"]|"")*"', '', 'g'), '[^' || sep || ']', '', 'g')) + 1
$$;
SQL

    local n=0 f name dataset header sep sep_char has_bom crlf data_lines
    for f in "${FILES[@]}"; do
        n=$((n + 1))
        name=$(basename "$f")
        if [ -n "$DATASET" ]; then
            dataset="${DATASET,,}"
        else
            dataset="${name%%_*}"
            dataset="${dataset,,}"
        fi
        # the results are keyed by file name: two files of the same name from
        # different folders (prospective and retrospective, say) are told apart
        # by their position on the command line
        local other dup=0
        for other in "${FILES[@]}"; do
            [ "$(basename "$other")" = "$name" ] && dup=$((dup + 1))
        done
        [ "$dup" -gt 1 ] && name="$name #$n"

        has_bom=false
        [ "$(head -c 3 "$f" | od -An -tx1 | tr -d ' \n')" = "efbbbf" ] && has_bom=true
        crlf=$(grep -c $'\r$' "$f" || true)
        # printable ASCII and tabs only: the header travels as SQL text, which
        # must be valid UTF-8, and the column names that matter are ASCII
        header=$(head -n 1 "$f" | sed $'1s/^\xef\xbb\xbf//' | LC_ALL=C tr -cd '\11\40-\176')
        data_lines=$(tail -n +2 "$f" | tr -d '\r' | grep -c '[^[:space:]]' || true)

        sep=$(detect_separator "$header")
        case "$sep" in
            tab) sep_char=$'\t' ;;
            semicolon) sep_char=';' ;;
            *) sep_char=',' ;;
        esac

        # split on a stand-in for the separator: read collapses runs of a
        # whitespace IFS such as a tab, which would shift the column positions
        local names=()
        IFS=$'\x1f' read -r -a names <<< "${header//"$sep_char"/$'\x1f'}"
        local i
        for i in "${!names[@]}"; do
            names[$i]=$(sed -e 's/^"//' -e 's/"$//' <<< "${names[$i]}")
        done

        local p s se sql_sep p_idx p_how s_idx s_how se_idx se_how
        read -r p_idx p_how <<< "$(find_column "$PATIENT_COL" "${names[@]}")"
        read -r s_idx s_how <<< "$(find_column "$STUDY_COL" "${names[@]}")"
        read -r se_idx se_how <<< "$(find_column "$SERIES_COL" "${names[@]}")"

        echo >&2 "Header of $name ($sep separated): $(IFS=,; echo "${names[*]}")"

        if [ "$sep" = "tab" ]; then sql_sep="E'\\t'"; else sql_sep="'$sep_char'"; fi
        echo "INSERT INTO input_file VALUES ($(sql_quote "$name"), $(sql_quote "$dataset"), '$sep', $sql_sep, $has_bom, $crlf, $(sql_quote "$header"), $data_lines, $(sql_quote "$PATIENT_COL $p_how"), $(sql_quote "$STUDY_COL $s_how"), $(sql_quote "$SERIES_COL $se_how"));"

        # one physical line per row, whole: \001 and \002 stand for a delimiter
        # and a quote that never occur, so COPY splits nothing. Read as LATIN1,
        # where every byte is valid, so a file that is not UTF-8 still loads:
        # the identifiers are ASCII either way
        echo "CREATE TEMP TABLE raw_$n (line text);"
        echo "COPY raw_$n FROM STDIN WITH (FORMAT csv, HEADER true, DELIMITER E'\\001', QUOTE E'\\002', ENCODING 'LATIN1');"
        # without the BOM, the carriage returns and the blank lines; their
        # presence is already recorded
        sed $'1s/^\xef\xbb\xbf//' "$f" | tr -d '\r' | awk '/[^[:space:]]/'
        echo '\.'

        p=NULL; s=NULL; se=NULL
        [ "$p_idx" -gt 0 ] && p="f[$p_idx]"
        [ "$s_idx" -gt 0 ] && s="f[$s_idx]"
        [ "$se_idx" -gt 0 ] && se="f[$se_idx]"
        echo "INSERT INTO input_ids SELECT $(sql_quote "$name"), $(sql_quote "$dataset"), pg_temp.csv_field_count(line, $sql_sep), $p, $s, $se FROM (SELECT line, pg_temp.csv_fields(line, $sql_sep) AS f FROM raw_$n) x;"
    done

    cat "$SCRIPTS_DIR/check_input_ids.sql"
}

build_session | docker exec -i "$POSTGRES_CONTAINER" psql -U postgres -d eucaim-etl-db -X -q -f -
