#!/bin/bash
echo "==== RUNNING TEST: start clinical data specific tests ===="

### CETIR_Brain (CETIR, brain MR). Expected values come from the filled template and the synthetic
### sample (10 patients: 6 Cancer group, 4 Control group), not from the generated flow.
### Every query is joined up to CancerPatient to keep it scoped to ${CODE}.
### Controls get no condition, tumour or imaging (ImagingProcedure.PrimaryCancerConditionIdentifier is NOT NULL).

count_is() {
  local LABEL="$1"
  local EXPECTED="$2"
  local SQL="$3"
  local GOT
  GOT=$(docker exec $POSTGRES_CONTAINER psql -U postgres -d eucaim-etl-db -t -c "$SQL" | xargs)
  if [ "$GOT" != "$EXPECTED" ]; then
    echo "❌ Not expected ${LABEL} (got '$GOT', expected '$EXPECTED')"
    exit 1
  fi
}

PJOIN="join eucaim_cdm_ingestion.cancerpatient p on p.identifier = c.patientidentifier and p.datasetidentifier='${CODE}'"

count_is "number of patients" "10" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}';"
echo "✔️ Number of patients in test data is the expected"

### Cancer group -> COM1001087, Control group -> COM1002625
check_category() {
  count_is "diagnostic category on patient $1" "$2" "SELECT p.diagnosticcategoryeucaim FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='$1';"
}
check_category "P001" "COM1001087"
check_category "C001" "COM1002625"
echo "✔️ Patient diagnostic categories are the expected in test data"

count_is "birth sex on patient P001" "COM1001370" "SELECT p.birthsexeucaim FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='P001';"
count_is "birth sex on patient P002" "COM1001366" "SELECT p.birthsexeucaim FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='P002';"
echo "✔️ Patient birth sex codes are the expected in test data"

count_is "managing organization on patient P001" "CETIR" "SELECT p.managingorganization FROM eucaim_cdm_ingestion.cancerpatient p where p.datasetidentifier='${CODE}' and p.identifier='P001';"
echo "✔️ Managing organization is the expected in test data"

### condition, tumour and imaging only for the 6 patients of the Cancer group
count_is "number of primary cancer conditions" "6" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.primarycancercondition c $PJOIN;"
count_is "number of conditions on controls" "0" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.primarycancercondition c $PJOIN where c.patientidentifier like 'C%';"
echo "✔️ Number of primary cancer conditions in test data is the expected"

### patient P001: Glioblastoma, brain, studied 01/03/2021, age 20
check_condition() {
  count_is "$2 on patient $1" "$3" "SELECT c.$2 FROM eucaim_cdm_ingestion.primarycancercondition c $PJOIN where c.patientidentifier='$1';"
}
check_condition "P001" "primarycancerconditioneucaim" "CLIN1007977"
check_condition "P001" "histologymorphologybehavioureucaim" "CLIN1000067"
check_condition "P001" "topographyeucaim" "BP1000051"
check_condition "P001" "ageuniteucaim" "COM1000151"
check_condition "P001" "asserteddate" "2021-03-01"
check_condition "P001" "ageofdiagnosis" "20.00"
echo "✔️ Primary cancer condition of a cancer patient is the expected in test data"

check_condition "P002" "histologymorphologybehavioureucaim" "CLIN1007995"
check_condition "P003" "histologymorphologybehavioureucaim" "CLIN1000081"
echo "✔️ Histologies with EUCAIM concept are the expected"

### Ependymoma and Astrocytoma have no EUCAIM concept: stored with their OMOP id
check_condition "P004" "histologymorphologybehavioureucaim" "omop_id:40482745"
check_condition "P005" "histologymorphologybehavioureucaim" "omop_id:608225"
echo "✔️ Histologies without EUCAIM concept are stored with their OMOP id"

### one tumour per cancer patient, hung from its condition, Brain
count_is "number of tumors" "6" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.tumor t join eucaim_cdm_ingestion.primarycancercondition c on c.identifier = t.primarycancerconditionidentifier $PJOIN;"
count_is "number of tumors with body site Brain" "6" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.tumor t join eucaim_cdm_ingestion.primarycancercondition c on c.identifier = t.primarycancerconditionidentifier $PJOIN where t.bodysiteeucaim='BP1000051';"
count_is "tumor morphology on patient P001" "CLIN1000067" "SELECT t.morphologyeucaim FROM eucaim_cdm_ingestion.tumor t join eucaim_cdm_ingestion.primarycancercondition c on c.identifier = t.primarycancerconditionidentifier $PJOIN where c.patientidentifier='P001';"
echo "✔️ Tumors in test data are the expected"

### imaging only for the 6 cancer patients, each hung from its condition: MR -> IMG1000022, category Imaging (Procedure) IMG1005453
count_is "number of imaging procedures" "6" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.imagingprocedure i join eucaim_cdm_ingestion.cancerpatient p on p.identifier = i.patientidentifier and p.datasetidentifier='${CODE}';"
count_is "number of MR imaging procedures hung from a condition" "6" "SELECT COUNT(*) FROM eucaim_cdm_ingestion.imagingprocedure i join eucaim_cdm_ingestion.cancerpatient p on p.identifier = i.patientidentifier and p.datasetidentifier='${CODE}' join eucaim_cdm_ingestion.primarycancercondition c on c.identifier = i.primarycancerconditionidentifier and c.patientidentifier = i.patientidentifier where i.imagingprocedureeucaim='IMG1000022' and i.imagingprocedurecategorycodeeucaim='IMG1005453';"
count_is "imaging performed date on patient P001" "2021-03-01" "SELECT i.performeddate FROM eucaim_cdm_ingestion.imagingprocedure i join eucaim_cdm_ingestion.cancerpatient p on p.identifier = i.patientidentifier and p.datasetidentifier='${CODE}' where i.patientidentifier='P001';"
echo "✔️ Imaging procedures in test data are the expected"

echo "==== RUNNING TEST: close clinical data specific tests ===="
