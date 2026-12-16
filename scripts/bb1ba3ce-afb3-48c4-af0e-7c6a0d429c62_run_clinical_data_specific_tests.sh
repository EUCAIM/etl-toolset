#!/bin/bash
echo "==== RUNNING TEST: start clinical data specific tests ===="

### LU_Breast (University of Latvia). Expected values come from the filled template and the
### synthetic sample (200 patients, 4 with cancer), not from the generated flow.
### Every query is joined up to CancerPatient to keep it scoped to ${CODE}: the whole
### config.csv runs against a single database.
### Imaging: ImagingProcedure.PrimaryCancerConditionIdentifier is NOT NULL and only 4 patients get a
### condition, so imaging is loaded for those 4 only (spec.md OPEN-5, decided 2026-12-09).

PATIENTS_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT COUNT(*) FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}';" | xargs)

if [ "$PATIENTS_QUERY" -ne 200 ]; then
  echo "❌ Not expected number of patients in sample data (got '$PATIENTS_QUERY', expected 200)"
  exit 1
fi

echo "✔️ Number of patients in test data is the expected"

### screening negative -> COM1001332, lesion not malignant -> COM1001086, cancer -> COM1001087
check_category() {
  local PATIENT="$1"
  local EXPECTED="$2"
  local GOT
  GOT=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT p.diagnosticcategoryeucaim FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='${PATIENT}';" | xargs)
  if [ "$GOT" != "$EXPECTED" ]; then
    echo "❌ Not expected diagnostic category on patient ${PATIENT} (got '$GOT', expected '$EXPECTED')"
    exit 1
  fi
}

check_category "ANONP872MK1GP" "COM1001332"
check_category "ANONNDSKMK13N" "COM1001086"
check_category "ANON09L3QK1G8" "COM1001087"

echo "✔️ Patient diagnostic categories are the expected in test data"

BIRTH_SEX_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT p.birthsexeucaim FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='ANONP872MK1GP';" | xargs)

if [ "$BIRTH_SEX_QUERY" != "COM1001370" ]; then
  echo "❌ Not expected birth sex code on patient ANONP872MK1GP (got '$BIRTH_SEX_QUERY')"
  exit 1
fi

echo "✔️ Patient birth sex code is the expected in test data"

### a condition is created only when the patient has a cancer code: 4 of 200
CONDITIONS_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT COUNT(*) FROM eucaim_cdm_ingestion.primarycancercondition c join eucaim_cdm_ingestion.cancerpatient p on p.identifier = c.patientidentifier and p.datasetidentifier='${CODE}';" | xargs)

if [ "$CONDITIONS_QUERY" -ne 4 ]; then
  echo "❌ Not expected number of primary cancer conditions (got '$CONDITIONS_QUERY', expected 4)"
  exit 1
fi

echo "✔️ Number of primary cancer conditions in test data is the expected"

### patient ANON09L3QK1G8: C50, 8500/3, right breast, detected 24/10/2025, age 58
check_condition() {
  local PATIENT="$1"
  local COLUMN="$2"
  local EXPECTED="$3"
  local GOT
  GOT=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT c.${COLUMN} FROM eucaim_cdm_ingestion.primarycancercondition c join eucaim_cdm_ingestion.cancerpatient p on p.identifier = c.patientidentifier and p.datasetidentifier='${CODE}' where c.patientidentifier='${PATIENT}';" | xargs)
  if [ "$GOT" != "$EXPECTED" ]; then
    echo "❌ Not expected ${COLUMN} on patient ${PATIENT} (got '$GOT', expected '$EXPECTED')"
    exit 1
  fi
}

check_condition "ANON09L3QK1G8" "primarycancerconditioneucaim" "CLIN1000068"
check_condition "ANON09L3QK1G8" "histologymorphologybehavioureucaim" "CLIN1063589"
check_condition "ANON09L3QK1G8" "ageuniteucaim" "COM1000151"
check_condition "ANON09L3QK1G8" "topographyeucaim" "BP1000223"
check_condition "ANON09L3QK1G8" "asserteddate" "2025-10-24"
check_condition "ANON09L3QK1G8" "ageofdiagnosis" "58.00"

echo "✔️ Primary cancer condition of a cancer patient is the expected in test data"

### 8575/3 has no EUCAIM concept: it is stored with its OMOP id
check_condition "ANON8G111L12J" "histologymorphologybehavioureucaim" "omop_id:44498562"

echo "✔️ Histology without EUCAIM concept is stored with its OMOP id"

### CORE biopsy -> Core needle biopsy of breast, only for the 4 patients with cancer
BIOPSY_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT COUNT(*) FROM eucaim_cdm_ingestion.surgicalprocedure s join eucaim_cdm_ingestion.cancerpatient p on p.identifier = s.patientidentifier and p.datasetidentifier='${CODE}' where s.procedureeucaim='CLIN1060274';" | xargs)

if [ "$BIOPSY_QUERY" -ne 4 ]; then
  echo "❌ Not expected number of core needle biopsies (got '$BIOPSY_QUERY', expected 4)"
  exit 1
fi

echo "✔️ Number of core needle biopsies in test data is the expected"

### imaging procedure only for the 4 patients with cancer, each one hung from its condition, code IMG1000030 (Mammography, procedure)
IMAGING_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT COUNT(*) FROM eucaim_cdm_ingestion.imagingprocedure i join eucaim_cdm_ingestion.cancerpatient p on p.identifier = i.patientidentifier and p.datasetidentifier='${CODE}';" | xargs)

if [ "$IMAGING_QUERY" -ne 4 ]; then
  echo "❌ Not expected number of imaging procedures (got '$IMAGING_QUERY', expected 4)"
  exit 1
fi

IMAGING_LINKED_QUERY=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "SELECT COUNT(*) FROM eucaim_cdm_ingestion.imagingprocedure i join eucaim_cdm_ingestion.cancerpatient p on p.identifier = i.patientidentifier and p.datasetidentifier='${CODE}' join eucaim_cdm_ingestion.primarycancercondition c on c.identifier = i.primarycancerconditionidentifier and c.patientidentifier = i.patientidentifier where i.imagingprocedureeucaim='IMG1000030';" | xargs)

if [ "$IMAGING_LINKED_QUERY" -ne 4 ]; then
  echo "❌ Not all imaging procedures are Mammography hung from a primary cancer condition (got '$IMAGING_LINKED_QUERY', expected 4)"
  exit 1
fi

echo "✔️ Imaging procedures in test data are the expected"

echo "==== RUNNING TEST: close clinical data specific tests ===="
