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
    echo "CREATE TEMP TABLE input_file (file text, dataset text, separator text, has_bom boolean, crlf_lines integer, header_columns integer, data_lines integer, patient_column text, study_column text, series_column text);"
    echo "CREATE TEMP TABLE input_ids (file text, dataset text, patientid text, studyuid text, seriesuid text);"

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
        header=$(head -n 1 "$f" | sed $'1s/^\xef\xbb\xbf//' | tr -d '\r')
        data_lines=$(tail -n +2 "$f" | tr -d '\r' | grep -c '[^[:space:]]' || true)

        sep=$(detect_separator "$header")
        case "$sep" in
            tab) sep_char=$'\t' ;;
            semicolon) sep_char=';' ;;
            *) sep_char=',' ;;
        esac

        local names=()
        IFS="$sep_char" read -r -a names <<< "$header"
        local i
        for i in "${!names[@]}"; do
            names[$i]=$(sed -e 's/^"//' -e 's/"$//' <<< "${names[$i]}")
        done

        local p s se c cols=() p_idx p_how s_idx s_how se_idx se_how
        read -r p_idx p_how <<< "$(find_column "$PATIENT_COL" "${names[@]}")"
        read -r s_idx s_how <<< "$(find_column "$STUDY_COL" "${names[@]}")"
        read -r se_idx se_how <<< "$(find_column "$SERIES_COL" "${names[@]}")"

        echo >&2 "Header of $name ($sep separated): $(IFS=,; echo "${names[*]}")"

        echo "INSERT INTO input_file VALUES ($(sql_quote "$name"), $(sql_quote "$dataset"), '$sep', $has_bom, $crlf, ${#names[@]}, $data_lines, $(sql_quote "$PATIENT_COL $p_how"), $(sql_quote "$STUDY_COL $s_how"), $(sql_quote "$SERIES_COL $se_how"));"

        for c in $(seq 1 ${#names[@]}); do cols+=("c$c text"); done
        echo "CREATE TEMP TABLE raw_$n ($(IFS=,; echo "${cols[*]}"));"
        if [ "$sep" = "tab" ]; then
            echo "COPY raw_$n FROM STDIN WITH (FORMAT csv, HEADER true, DELIMITER E'\\t');"
        else
            echo "COPY raw_$n FROM STDIN WITH (FORMAT csv, HEADER true, DELIMITER '$sep_char');"
        fi
        # without the BOM, the carriage returns and the blank lines, which COPY
        # rejects and the ETL reader tolerates; their presence is already recorded
        sed $'1s/^\xef\xbb\xbf//' "$f" | tr -d '\r' | awk '/[^[:space:]]/'
        echo '\.'

        p=NULL; s=NULL; se=NULL
        [ "$p_idx" -gt 0 ] && p="c$p_idx"
        [ "$s_idx" -gt 0 ] && s="c$s_idx"
        [ "$se_idx" -gt 0 ] && se="c$se_idx"
        echo "INSERT INTO input_ids SELECT $(sql_quote "$name"), $(sql_quote "$dataset"), $p, $s, $se FROM raw_$n;"
    done

    cat "$SCRIPTS_DIR/check_input_ids.sql"
}

build_session | docker exec -i "$POSTGRES_CONTAINER" psql -U postgres -d eucaim-etl-db -X -q -f -
