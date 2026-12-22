----------------------------------------------------
-- Re-runnable: every table is dropped before it is created, so applying the file again over
-- an existing database only refreshes the lookup values (scripts/reload_database.sh does it).
CREATE SCHEMA IF NOT EXISTS eucaim_etl_aux;

DROP TABLE IF EXISTS eucaim_etl_aux.LookupHeaderRowsToRemove;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupHeaderRowsToRemove (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);


INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('perproglio', '0');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('aaaadcw3slp2bbsux2urluqaae', '0');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('thyroid', '3');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('1181c8428de05bb98fa8896d281cc0fd', '3');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('breast', '37');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('4fcdd34b95f8eed2a3d07291e4c2173e', '37');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)

VALUES ('sas', '0');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupRadiotherapyCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupRadiotherapyCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupRadiotherapyCode (originalValue, parsedValue)

VALUES ('external radiotherapy', 'External beam radiation therapy procedure');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupRadiotherapyModality;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupRadiotherapyModality (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupRadiotherapyTechnique;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupRadiotherapyTechnique (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupProcedureCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupProcedureCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupProcedureCode (originalValue, parsedValue)

VALUES ('Endobronchial Ultrasound-Guided Fine Needle Aspiration (EBUS-FNA)', 'Fine needle biopsy');

INSERT INTO eucaim_etl_aux.LookupProcedureCode (originalValue, parsedValue)

VALUES ('RID10321', 'Computed tomography');

INSERT INTO eucaim_etl_aux.LookupProcedureCode (originalValue, parsedValue)

VALUES ('10318', 'Magnetic resonance imaging');

INSERT INTO eucaim_etl_aux.LookupProcedureCode (originalValue, parsedValue)

VALUES ('RID39574', 'PET-CT');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupImagingProcedureCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupImagingProcedureCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('CT', 'Computed tomography');

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('RID10321', 'Computed tomography');

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('10318', 'Magnetic resonance imaging');

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('RID39574', 'PET-CT');

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('MG', 'Mammography');

INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)

VALUES ('MRI', 'Magnetic resonance imaging');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupHistologyMorphologyCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupHistologyMorphologyCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)

VALUES ('lung squamous cell carcinoma', 'Squamous cell carcinoma, NOS, of lung, NOS');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)

VALUES ('breast cancer', 'Neoplasm of breast');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)

VALUES ('thyroid cancer', 'Thyroid cancer');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)

VALUES ('lung adenocarcinoma', 'Adenocarcinoma, NOS, of lung, NOS');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)

-- 'Small cell carcinoma of lung, NOS' no existe en la hiperontología; se usa la
-- morfología genérica, ya que la topografía viaja en su propio campo.
VALUES ('lung small cell carcinoma', 'Small cell carcinoma, NOS');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)
VALUES ('occipital (5)', 'Occipital region');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)
VALUES ('frontal (1)', 'Frontal brain region');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)
VALUES ('parietal (4)', 'Parietal region');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)
VALUES ('temporal (2)', 'Temporal brain region');

INSERT INTO eucaim_etl_aux.LookupHistologyMorphologyCode (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupPatientDiagnosticCategory;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPatientDiagnosticCategory (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)

VALUES ('Patient with Cancer', 'Patient with Cancer');


INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)

VALUES ('Primary Cancer', 'Primary Cancer Condition');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupSurgicalProcedureCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupSurgicalProcedureCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('409063005', 'Excision of malignant neoplasm');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('387713004', 'Excision of malignant neoplasm');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('sentinel lymph node biopsy', 'Sentinel lymph node biopsy');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('partial', 'Subtotal Resection');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('complete', 'Gross Total Resection');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('sub-total resection', 'Subtotal Resection');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)

VALUES ('Gross-total resection', 'Gross Total Resection');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupSurgicalProcedureBodySite;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupSurgicalProcedureBodySite (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureBodySite (originalValue, parsedValue)

VALUES ('right breast structure', 'Right breast structure');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureBodySite (originalValue, parsedValue)

VALUES ('left breast structure', 'Left breast structure');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorOrganCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorOrganCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorOrganCode (originalValue, parsedValue)

VALUES ('lung', 'Lung, NOS');

INSERT INTO eucaim_etl_aux.LookupTumorOrganCode (originalValue, parsedValue)

VALUES ('breast', 'Breast');

INSERT INTO eucaim_etl_aux.LookupTumorOrganCode (originalValue, parsedValue)

VALUES ('Thyroid BED', 'Head and neck');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorSizeDimensionUnit;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorSizeDimensionUnit (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorSizeDimensionUnit (originalValue, parsedValue)

VALUES ('cm', 'centimeter');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorLocationCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorLocationCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorLocationCode (originalValue, parsedValue)

VALUES ('1', 'Frontal brain region');

INSERT INTO eucaim_etl_aux.LookupTumorLocationCode (originalValue, parsedValue)

VALUES ('2', 'Temporal brain region');

INSERT INTO eucaim_etl_aux.LookupTumorLocationCode (originalValue, parsedValue)

VALUES ('4', 'Parietal brain region');

INSERT INTO eucaim_etl_aux.LookupTumorLocationCode (originalValue, parsedValue)

VALUES ('5', 'Occipital brain region');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorGradeCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorGradeCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorGradeCode (originalValue, parsedValue)

VALUES ('Grade-1', 'Grade 1 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorGradeCode (originalValue, parsedValue)

VALUES ('Grade-2', 'Grade 2 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorGradeCode (originalValue, parsedValue)

VALUES ('Grade-3', 'Grade 3 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorGradeCode (originalValue, parsedValue)

VALUES ('Grade-4', 'Grade 4 tumor');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupHealthStatusValueCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupHealthStatusValueCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class I', 'ASA physical status class 1');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class II', 'ASA physical status class 2');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class III', 'ASA physical status class 3');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class IV', 'ASA physical status class 4');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class V', 'ASA physical status class 5');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('Class VI', 'ASA physical status class 6');

INSERT INTO eucaim_etl_aux.LookupHealthStatusValueCode (originalValue, parsedValue)

VALUES ('KPS', 'Karnofsky Performance Scale (KPS) 0');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('Breast cancer', 'Carcinoma of breast');

INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('Prostate cancer', 'Carcinoma of prostate');

INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('Prostate cancer', 'Carcinoma of prostate');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTestCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTestCode (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestCode (originalValue, parsedValue)
VALUES ('PSA', 'Prostate specific antigen measurement');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestCode (originalValue, parsedValue)
VALUES ('ER', 'Presence of estrogen receptor in neoplasm');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestCode (originalValue, parsedValue)
VALUES ('PR', 'Presence of progesterone receptor in neoplasm');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestCode (originalValue, parsedValue)
VALUES ('KI-67', 'MKI67 (marker of proliferation Ki-67) gene variant measurement');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTestResultValueAsConcept;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTestResultValueAsConcept (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestResultValueAsConcept (originalValue, parsedValue)
VALUES ('M-124', 'Mutated/c.1-124C>T');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestResultValueAsConcept (originalValue, parsedValue)
VALUES ('M-146', 'Mutated/c.1-146C>T');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTestResultValueAsConcept (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTest1ResultValueAsConcept;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTest1ResultValueAsConcept (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest1ResultValueAsConcept (originalValue, parsedValue)
VALUES ('positive', 'HER2 positive');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest1ResultValueAsConcept (originalValue, parsedValue)
VALUES ('negative', 'HER2 negative');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTest2ResultValueAsConcept;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTest2ResultValueAsConcept (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest2ResultValueAsConcept (originalValue, parsedValue)
VALUES ('positive', 'ER positive');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest2ResultValueAsConcept (originalValue, parsedValue)
VALUES ('negative', 'ER negative');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTest3ResultValueAsConcept;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTest3ResultValueAsConcept (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest3ResultValueAsConcept (originalValue, parsedValue)
VALUES ('positive', 'PR positive');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest3ResultValueAsConcept (originalValue, parsedValue)
VALUES ('negative', 'PR negative');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorMarkerTest4ResultValueAsConcept;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorMarkerTest4ResultValueAsConcept (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest4ResultValueAsConcept (originalValue, parsedValue)
VALUES ('positive', 'MKI67 Positive');

INSERT INTO eucaim_etl_aux.LookupTumorMarkerTest4ResultValueAsConcept (originalValue, parsedValue)
VALUES ('negative', 'MKI67 Negative');


DROP TABLE IF EXISTS eucaim_etl_aux.lookupmedicalhistorycategory;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.lookupmedicalhistorycategory (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupMedicalHistoryCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupMedicalHistoryCode (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupRadiotherapyAdverseEvent;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupRadiotherapyAdverseEvent (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupRadiotherapyResponse;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupRadiotherapyResponse (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorBodySiteCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorBodySiteCode (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteCode (originalValue, parsedValue)
VALUES ('breast', 'Breast');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('occipital (5)', 'Occipital region');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('frontal (1)', 'Frontal brain region');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('parietal (4)', 'Parietal region');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('temporal (2)', 'Temporal brain region');

-- UoA Brain: a tumour on both sides is written 'Left - Right'. 'Bilateral' is IMG1016659.
INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('Left - Right', 'Bilateral');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('Left', 'Left'), ('left', 'Left'), ('Right', 'Right'), ('right', 'Right'), ('Bilateral', 'Bilateral'), ('bilateral', 'Bilateral');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorBodySiteLocationQualifier;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('occipital (5)', 'Occipital lobe');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('frontal (1)', 'Frontal lobe');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('parietal (4)', 'Parietal lobe');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('temporal (2)', 'Temporal lobe');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('Temporal', 'Temporal lobe');

-- Estaba mapeado a 'Temporal', que es el originalValue de la fila anterior y no existe
-- como concept_name, así que el servicio de conceptos lo convertía en 'NOT FOUND'.
INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('Thalamus - Cingulum', 'Thalamus');

-- UoA Brain (90a34e05855697899fe5e22ad6259c89): 368 valores de "Topography : Region" salian sin
-- codigo. El lookup compara el texto exacto (mayusculas, guiones y espacios incluidos), asi que
-- cada variante de escritura del origen necesita su fila, tal como llega, typos incluidos.
-- parsedValue debe ser un concept_name que exista: el servicio de conceptos lo resuelve por nombre.
-- Tumor_BodySiteLocationQualifier admite un unico concepto, asi que las combinaciones de varias
-- regiones no se pueden partir en varias filas. Se codifican con el concepto que las engloba:
--   * varios lobulos (con o sin talamo)  -> 'Supratentorial brain'
--   * mesencefalo / protuberancia        -> 'Brain stem'
-- Es una perdida de detalle deliberada, preferible a dejar el valor sin codigo.
INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES
    -- una sola region
    ('Frontal', 'Frontal lobe'),
    ('Parietal', 'Parietal lobe'),
    ('Occipital', 'Occipital lobe'),
    ('Thalamus', 'Thalamus'),
    ('Cerebellum', 'Cerebellum'),
    ('cerebellum', 'Cerebellum'),
    ('caudate nucleus / basal ganglia', 'Basal ganglia'),
    ('3rd Ventricle', 'Ventricle, NOS'),
    ('4th Ventricle', 'Ventricle, NOS'),
    ('Pons', 'Brain stem'),
    ('Midbrain - Pons', 'Brain stem'),
    ('Posterior Fossa', 'Infratentorial brain structure'),
    -- varios lobulos: supratentorial
    ('Frontal - Parietal', 'Supratentorial brain'),
    ('Parietal - Frontal', 'Supratentorial brain'),
    ('Frontal Parietal', 'Supratentorial brain'),
    ('Frontal Temporal', 'Supratentorial brain'),
    ('Frontal Temporal Parietal', 'Supratentorial brain'),
    ('Frontal Parietal Temporal', 'Supratentorial brain'),
    ('Frontal  Parietal Temporal', 'Supratentorial brain'),
    ('Frontal Parietal Occipital', 'Supratentorial brain'),
    ('Frontal - Parietal - Thalamus - Occipital', 'Supratentorial brain'),
    ('Parietal - Temporal', 'Supratentorial brain'),
    ('Parietal Temporal', 'Supratentorial brain'),
    ('Temporal - Parietal', 'Supratentorial brain'),
    ('Parietal Temporal Occipital', 'Supratentorial brain'),
    ('Parietal - Occipial', 'Supratentorial brain'),
    ('Temporal Occipital', 'Supratentorial brain'),
    ('Temporal - Occipital', 'Supratentorial brain');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorGradeCodeService;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorGradeCodeService (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStageValue;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStageValue (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupLabTestResultCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupLabTestResultCode (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStageCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStageCode (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);


DROP TABLE IF EXISTS eucaim_etl_aux.LookupMedicationAdministrationCode;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupMedicationAdministrationCode (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationCode (originalValue, parsedValue)
VALUES ('TMZ', 'Temozolomide');

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationCode (originalValue, parsedValue)
VALUES ('Fotemustina', 'Fotemustine');

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationCode (originalValue, parsedValue)
VALUES ('Unknown', 'Unknown');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupMedicationAdministrationResponse;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupMedicationAdministrationResponse (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationResponse (originalValue, parsedValue)
VALUES ('partial response', 'Partial response');

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationResponse (originalValue, parsedValue)
VALUES ('complete response', 'Complete response');

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationResponse (originalValue, parsedValue)
VALUES ('stable disease', 'Stable disease');

INSERT INTO eucaim_etl_aux.LookupMedicationAdministrationResponse (originalValue, parsedValue)
VALUES ('progressive disease', 'Progressive disease');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('8140', 'Adenocarcinoma, NOS, of prostate gland');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionTopography;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionTopography (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Malignant neoplasm of the nipple and areola of the right breast', 'Malignant neoplasm: Nipple and areola');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupImagingModality;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupImagingModality (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CT', 'IMG1000042');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('MG', 'IMG1004455');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('MR', 'IMG1000038');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('SEG', 'Segmentation');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('PT', 'IMG1000062');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('ST', 'IMG1000061');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('US', 'IMG1000035');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('XA', 'X-Ray Angiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OT', 'Other');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('NM', 'IMG1000071');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('ANN', 'Annotation');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('AS', 'IMG1004462');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('AU', 'Audio');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('STAIN', 'Automated Slide Stainer');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('AR', 'Autorefraction');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('BI', 'Biomagnetic imaging');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('BDUS', 'Bone Densitometry (ultrasound)');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('BMD', 'Bone Densitometry (X-Ray)');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('EPS', 'Cardiac Electrophysiology');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CF', 'Cinefluorography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CD', 'Color flow Doppler');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CR', 'IMG1000024');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CFM', 'Confocal Microscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('ASMT', 'Content Assessment Results');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CTPROTOCOL', 'CT Protocol (Performed)');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CP', 'Culposcopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('CS', 'Cystoscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DMS', 'Dermoscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DG', 'Diaphanography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DF', 'Digital fluoroscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DM', 'IMG1004458');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DX', 'IMG1000028');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DS', 'Digital Subtraction Angiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DOC', 'Document');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('DD', 'Duplex Doppler');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('EC', 'Echocardiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('ECG', 'Electrocardiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('EEG', 'Electroencephalography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('EMG', 'Electromyography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('EOG', 'Electrooculography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('ES', 'Endoscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('XC', 'External-camera Photography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('FID', 'Fiducials');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('FA', 'Fluorescein angiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('FS', 'Fundoscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('GM', 'IMG1004457');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('HC', 'Hard Copy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('HD', 'Hemodynamic Waveform');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('IOL', 'Intraocular Lens Data');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('IO', 'Intra-Oral Radiography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('IVOCT', 'Intravascular Optical Coherence Tomography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('IVUS', 'IMG1000035');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('KER', 'Keratometry');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('KO', 'Key Object Selection');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('LP', 'Laparoscopy');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('LS', 'Laser surface scan');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('LEN', 'Lensometry');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('MA', 'IMG1004462');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('MS', 'IMG1000083');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('M3D', 'Model for 3D Manufacturing');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OAM', 'Ophthalmic Axial Measurements');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPM', 'Ophthalmic Mapping');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OP', 'Ophthalmic Photography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPR', 'Ophthalmic Refraction');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPT', 'Ophthalmic Tomography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPTBSV', 'Ophthalmic Tomography B-scan Volume Analysis');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPTENF', 'Ophthalmic Tomography En Face');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OPV', 'Ophthalmic Visual Field');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OCT', 'Optical Coherence Tomography (non-Ophthalmic)');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('OSS', 'Optical Surface Scan');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('PX', 'Panoramic X-Ray');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('PA', 'Photoacoustic');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('PLAN', 'Plan');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('POS', 'Position Sensor');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('PR', 'Presentation State');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RF', 'IMG1000041');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RG', 'Radiographic imaging (conventional film/screen)');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTDOSE', 'Radiotherapy Dose');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTIMAGE', 'Radiotherapy Image');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTINTENT', 'Radiotherapy Intent');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTPLAN', 'Radiotherapy Plan');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTSEGANN', 'Radiotherapy Segment Annotation');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTSTRUCT', 'Radiotherapy Structure Set');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RWV', 'Real World Value Map');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('REG', 'Registration');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RESP', 'Respiratory Waveform');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTRAD', 'RT Radiation');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('RTRECORD', 'RT Treatment Record');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('SM', 'IMG1004456');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('SR', 'SR Document');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('SMR', 'Stereometric Relationship');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('SRF', 'Subjective Refraction');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('TEXTUREMAP', 'Texture Map');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('TG', 'Thermography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('VF', 'Videofluorography');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('VA', 'Visual Acuity');

INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)

VALUES ('XAPROTOCOL', 'XA Protocol (Performed)');									 


DROP TABLE IF EXISTS eucaim_etl_aux.LookupBodyPartForImaging;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupBodyPartForImaging (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('prostate', 'BP1000021');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('brain', 'BP1000051');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('heart', 'BP1000075');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('gallbladder', 'BP1000142');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('bronchus', 'BP1000192');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('lung', 'BP1000192');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('pancreas', 'BP1000209');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('thyroid', 'BP1000286');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('cervix uteri', 'BP1000290');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('uterus', 'BP1000291');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('kidney', 'BP1000298');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('vagina', 'BP1000299');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('bladder', 'BP1000301');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('stomach', 'BP1000302');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('esophagus', 'BP1000303');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('ovary', 'BP1000340');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('colon', 'CLIN1063722');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('rectum', 'CLIN1063724');

INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('breast', 'CLIN1063727');

-- THORAX
INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('thorax', 'BP1000067');

-- IAC: 'Structure of peripheral auditory system' is the closest one
INSERT INTO eucaim_etl_aux.LookupBodyPartForImaging (originalValue, parsedValue) VALUES ('iac', 'BP1000174');


DROP TABLE IF EXISTS eucaim_etl_aux.LookupManufacturerAlias;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupManufacturerAlias (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Siemens Healthineers', 'SIEMENS');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('SIEMENS', 'SIEMENS');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Philips Medical Systems', 'PHILIPS');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Philips Healthcare', 'PHILIPS');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Philips Digital Mammography Sweden AB', 'PHILIPS');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Toshiba Medical', 'TOSHIBA');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Toshiba Medical', 'TOSHIBA');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('FUJIFILM Corporation', 'FUJIFILM');

INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('GE MEDICAL SYSTEMS', 'GENERAL ELECTRIC');

-- UoA Brain: the DICOM manufacturer reads 'Canon Medical Systems'; the concept is 'Canon' (IMG1000050).
-- 'Manufactured Image' is deliberately absent: it is not a manufacturer but the value some
-- systems write on derived objects, so it has no concept to map to.
INSERT INTO eucaim_etl_aux.LookupManufacturerAlias (originalValue, parsedValue) VALUES ('Canon Medical Systems', 'CANON');

----------------------------------------------------



-------------------------------------------------------------------------------
-- Lookup values that only existed in the per-dataset branches (UoA, KI, SAS).
-- Recovered verbatim from those branches when the datasets were unified here:
-- without them the SAS_Breast and KI mappings resolve no code at all.
-------------------------------------------------------------------------------

-- lookupcancerstage1code: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStage1Code;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStage1Code (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th T0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('5', 'AJCC/UICC 8th Tis Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('10', 'AJCC/UICC T1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('20', 'AJCC/UICC T2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('30', 'AJCC/UICC T3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('42', 'AJCC/UICC 8th T4a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('44', 'AJCC/UICC 8th T4b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('45', 'AJCC/UICC 8th T4c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('46', 'AJCC/UICC 8th T4d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage1Code (originalValue, parsedValue)
VALUES ('50', 'AJCC/UICC TX Category');

-- lookupcancerstage2code: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStage2Code;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStage2Code (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupCancerStage2Code (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th N0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage2Code (originalValue, parsedValue)
VALUES ('10', 'AJCC/UICC 8th N1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage2Code (originalValue, parsedValue)
VALUES ('20', 'AJCC/UICC 8th N2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage2Code (originalValue, parsedValue)
VALUES ('30', 'AJCC/UICC 8th N3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage2Code (originalValue, parsedValue)
VALUES ('40', 'AJCC/UICC 8th NX Category');

-- lookupcancerstage3code: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStage3Code;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStage3Code (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupCancerStage3Code (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th M0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage3Code (originalValue, parsedValue)
VALUES ('10', 'AJCC/UICC 8th M1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStage3Code (originalValue, parsedValue)
VALUES ('20', 'AJCC/UICC 8th MX Category');

-- lookupcancerstagemvalue: recovered from branch SAS
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStageMValue;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStageMValue (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th clinical M0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('1', 'AJCC/UICC 8th clinical M1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('1a', 'AJCC/UICC 8th clinical M1a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('1b', 'AJCC/UICC 8th clinical M1b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('1c', 'AJCC/UICC 8th clinical M1c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('1d', 'AJCC/UICC 8th clinical M1d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageMValue (originalValue, parsedValue)
VALUES ('X', 'AJCC/UICC 8th clinical MX Category');

-- lookupcancerstagenvalue: recovered from branch SAS
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStageNValue;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStageNValue (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th clinical N0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('0a', 'AJCC/UICC 8th clinical N0a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('0b', 'AJCC/UICC 8th clinical N0b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1', 'AJCC/UICC 8th clinical N1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1a', 'AJCC/UICC 8th clinical N1a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1b', 'AJCC/UICC 8th clinical N1b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1b1', 'AJCC/UICC 8th clinical N1b1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1b2', 'AJCC/UICC 8th clinical N1b2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1b3', 'AJCC/UICC 8th clinical N1b3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1b4', 'AJCC/UICC 8th clinical N1b4 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1c', 'AJCC/UICC 8th clinical N1c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('1mi', 'AJCC/UICC 8th clinical N1mi Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('2', 'AJCC/UICC 8th clinical N2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('2a', 'AJCC/UICC 8th clinical N2a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('2b', 'AJCC/UICC 8th clinical N2b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('2c', 'AJCC/UICC 8th clinical N2c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('2mi', 'AJCC/UICC 8th clinical N2mi Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('3', 'AJCC/UICC 8th clinical N3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('3a', 'AJCC/UICC 8th clinical N3a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('3b', 'AJCC/UICC 8th clinical N3b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('3c', 'AJCC/UICC 8th clinical N3c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageNValue (originalValue, parsedValue)
VALUES ('X', 'AJCC/UICC 8th clinical NX Category');

-- lookupcancerstagetvalue: recovered from branch SAS
DROP TABLE IF EXISTS eucaim_etl_aux.LookupCancerStageTValue;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupCancerStageTValue (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);
INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('0', 'AJCC/UICC 8th clinical T0 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1', 'AJCC/UICC 8th clinical T1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1a', 'AJCC/UICC 8th clinical T1a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1a1', 'AJCC/UICC 8th clinical T1a1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1a2', 'AJCC/UICC 8th clinical T1a2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1b', 'AJCC/UICC 8th clinical T1b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1b1', 'AJCC/UICC 8th clinical T1b1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1b2', 'AJCC/UICC 8th clinical T1b2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1b3', 'AJCC/UICC 8th clinical T1b3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1c', 'AJCC/UICC 8th clinical T1c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1c1', 'AJCC/UICC 8th clinical T1c1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1c2', 'AJCC/UICC 8th clinical T1c2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1c3', 'AJCC/UICC 8th clinical T1c3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1d', 'AJCC/UICC 8th clinical T1d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('1mi', 'AJCC/UICC 8th clinical T1mi Category');

-- The SAS branch stopped at T1mi, while N and M were complete. The rest of the clinical T
-- categories, whose concepts are in 5_init_eucaim_hyperontology_codes_update.sql
INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2', 'AJCC/UICC 8th clinical T2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2a', 'AJCC/UICC 8th clinical T2a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2a1', 'AJCC/UICC 8th clinical T2a1 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2a2', 'AJCC/UICC 8th clinical T2a2 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2b', 'AJCC/UICC 8th clinical T2b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2c', 'AJCC/UICC 8th clinical T2c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('2d', 'AJCC/UICC 8th clinical T2d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3', 'AJCC/UICC 8th clinical T3 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3a', 'AJCC/UICC 8th clinical T3a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3b', 'AJCC/UICC 8th clinical T3b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3c', 'AJCC/UICC 8th clinical T3c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3d', 'AJCC/UICC 8th clinical T3d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('3e', 'AJCC/UICC 8th clinical T3e Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4', 'AJCC/UICC 8th clinical T4 Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4a', 'AJCC/UICC 8th clinical T4a Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4b', 'AJCC/UICC 8th clinical T4b Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4c', 'AJCC/UICC 8th clinical T4c Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4d', 'AJCC/UICC 8th clinical T4d Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('4e', 'AJCC/UICC 8th clinical T4e Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('is', 'AJCC/UICC 8th clinical Tis Category');

INSERT INTO eucaim_etl_aux.LookupCancerStageTValue (originalValue, parsedValue)
VALUES ('X', 'AJCC/UICC 8th clinical TX Category');

-- lookuppatientbirthsex: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupPatientBirthSex;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPatientBirthSex (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);

INSERT INTO eucaim_etl_aux.LookupPatientBirthSex (originalValue, parsedValue)

VALUES ('F', 'Female');

INSERT INTO eucaim_etl_aux.LookupPatientBirthSex (originalValue, parsedValue)

VALUES ('M', 'Male');

-- lookupprimarycancerconditionhistologymorphologybehaviorinsitu: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu (originalValue, parsedValue)
VALUES ('10', 'DCIS (Ductal carcinoma in situ) of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu (originalValue, parsedValue)
VALUES ('20', 'LCIS (lobular carcinoma in situ) of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu (originalValue, parsedValue)
VALUES ('40', 'Mixed ductal and lobular carcinoma in situ of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInSitu (originalValue, parsedValue)
VALUES ('50', 'Other carcinoma in situ of breast');

-- lookupprimarycancerconditionhistologymorphologybehaviorinvasive: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (originalValue, parsedValue)
VALUES ('10', 'Invasive carcinoma of breast with extensive intraductal component');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (originalValue, parsedValue)
VALUES ('20', 'Infiltrating duct and lobular carcinoma');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (originalValue, parsedValue)
VALUES ('30', 'DUCT CARCINOMA/ Invasive carcinoma of no special type');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (originalValue, parsedValue)
VALUES ('40', 'Invasive carcinoma of breast without extensive intraductal component');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehaviorInvasive (originalValue, parsedValue)
VALUES ('70', 'Invasive carcinoma of breast');

-- lookupsurgicalprocedurecodeaxillary: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);



INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (originalValue, parsedValue)

VALUES ('1', 'Sentinel lymph node biopsy');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (originalValue, parsedValue)

VALUES ('2', 'Dissection of lymph node');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (originalValue, parsedValue)

VALUES ('3', 'Biopsy of lymph node');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (originalValue, parsedValue)

VALUES ('4', 'Sampling of tissue specimen');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeAxillary (originalValue, parsedValue)

VALUES ('98', 'Not available');

-- lookupsurgicalprocedurecodebreast: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupSurgicalProcedureCodeBreast;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupSurgicalProcedureCodeBreast (

    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    originalValue VARCHAR(200),

    parsedValue VARCHAR(200)

);



INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeBreast (originalValue, parsedValue)

VALUES ('1', 'Excision of breast');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeBreast (originalValue, parsedValue)

VALUES ('2', 'Excision of breast');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeBreast (originalValue, parsedValue)

VALUES ('3', 'Breast Conservation Treatment');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCodeBreast (originalValue, parsedValue)

VALUES ('4', 'Excision of axillary lymph node');

-- lookuptumorhistologicgrade: recovered from branch KI
DROP TABLE IF EXISTS eucaim_etl_aux.LookupTumorHistologicGrade;

CREATE TABLE IF NOT EXISTS eucaim_etl_aux.LookupTumorHistologicGrade (
    Id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    originalValue VARCHAR(200),
    parsedValue VARCHAR(200)
);

INSERT INTO eucaim_etl_aux.LookupTumorHistologicGrade (originalValue, parsedValue)
VALUES ('1', 'Grade 1 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorHistologicGrade (originalValue, parsedValue)
VALUES ('2', 'Grade 2 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorHistologicGrade (originalValue, parsedValue)
VALUES ('3', 'Grade 3 tumor');

INSERT INTO eucaim_etl_aux.LookupTumorHistologicGrade (originalValue, parsedValue)
VALUES ('97', 'Not performed');

INSERT INTO eucaim_etl_aux.LookupTumorHistologicGrade (originalValue, parsedValue)
VALUES ('98', 'Not assessable/applicable');


-- lookupimagingmodality: recovered from branch UoA
INSERT INTO eucaim_etl_aux.LookupImagingModality (originalValue, parsedValue)
VALUES ('MRI', 'Magnetic Resonance Imaging');

-- lookuppatientdiagnosticcategory: recovered from branch KI
INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('HEALTHY', 'Healthy patient');

INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('DISCUSSION', 'Subject under discussion with suspicious findings');

-- lookupprimarycancerconditionhistologymorphologybehavior: recovered from branch SAS
-- The SAS branch mapped invasive ductal carcinoma to 'Invasive ductal carcinoma with an
-- extensive intraductal component', which states a component the source does not mention.
-- Invasive and infiltrating are synonyms here (ICD-O 8500/3 ductal, 8520/3 lobular)
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('invasive ductal carninoma of breast', 'Infiltrating duct carcinoma of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('invasive ductal carcinoma of breast', 'Infiltrating duct carcinoma of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('invasive lobular carcinoma of breast', 'Infiltrating lobular carcinoma of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('invasive carcinoma of breast, unspecified', 'Invasive carcinoma of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('small cell carcinoma', 'Neoplasm of lung');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('lung squamous cell carcinoma', 'Squamous cell carcinoma, NOS, of lung, NOS');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('breast cancer', 'Neoplasm of breast');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('thyroid cancer', 'Thyroid cancer');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('lung adenocarcinoma', 'Adenocarcinoma, NOS, of lung, NOS');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('lung small cell carcinoma', 'Neoplasm of lung');

-- lookupsurgicalprocedurecode: recovered from branch SAS
INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('mastectomy', 'Excision of breast');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('breast-conserving surgery', 'Breast Conservation Treatment');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('axillary lymph node dissection', 'Biopsy of lymph node');

-- lookuptumorbodysitelateralityqualifier: recovered from branch KI
INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('1', 'Right');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLateralityQualifier (originalValue, parsedValue)
VALUES ('2', 'Left');

-- lookuptumorbodysitelocationqualifier: recovered from branch UoA
INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('PZ, TZ', 'PZ+TZ');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('TZ, PZ', 'PZ+TZ');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('TZ, CZ', 'TZ+CZ');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('CZ, TZ', 'TZ+CZ');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteLocationQualifier (originalValue, parsedValue)
VALUES ('Thalamus, Cingulum', 'Thalamus');

-- lookuptumororgancode: recovered from branch SAS
INSERT INTO eucaim_etl_aux.LookupTumorOrganCode (originalValue, parsedValue)
VALUES ('lung cancer', 'Neoplasm of lung');


-------------------------------------------------------------------------------------------
-- SAS_NHL (8e92d702a8874791869c37a4b17157dc): non-Hodgkin lymphoma treated with CAR-T.
INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('nhl', '0');

INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('8e92d702a8874791869c37a4b17157dc', '0');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionCode (originalValue, parsedValue)
VALUES ('NHL', 'Non-Hodgkin''s lymphoma (clinical)');

-- UoA Brain: histologies with no concept of their own in the hyperontology, generalised on purpose to
-- the closest parent that exists (the diagnosis loses precision: the original text stays in the source).
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionCode (originalValue, parsedValue)
VALUES ('Diffuse Gliomas', 'Glioma'),
       ('Astrocytoma', 'Glioma'),
       ('Diffuse Astrocytoma', 'Glioma'),
       ('CNS-DLBCL', 'Malignant lymphoma');

-- Histological subtype -> nearest ICDO Histology ancestor present in the hyperontology.
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Diffuse Large B-Cell Lymphoma', 'Malignant lymphomas, NOS or diffuse');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Follicular Lymphoma', 'Malignant lymphoma, non-Hodgkin, NOS');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Lymph node', 'Structure of lymph node');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Bone marrow', 'Bone marrow structure');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Abdomen', 'Abdomen');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Skin', 'Skin structure');

-- 'Lung' is only a synonym, and the codeable-concept lookup matches concept_name alone.
-- Spleen and nasopharynx have no structure concept in the hyperontology: generalised on
-- purpose to the closest parent that exists (the original text stays in the source).
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Lung', 'Lung structure'),
       ('Spleen', 'Structure of lymphatic system'),
       ('Nasopharynx', 'Head and neck');

-- Family history of cancer, the text after the comma of 'Father, lung cancer'. The lookup is
-- case sensitive and these come in lower case.
INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('lung cancer', 'Primary malignant neoplasm of lung'),
       ('leukemia', 'Leukemia Finding'),
       ('brain cancer', 'Malignant neoplasm of brain'),
       ('intestinal cancer', 'Malignant tumor of intestine'),
       ('NHL', 'Non-Hodgkin''s lymphoma (clinical)'),
       ('prostate cancer', 'Carcinoma of prostate'),
       ('breast cancer', 'Carcinoma of breast'),
       ('ovarian cancer', 'Malignant neoplasm of ovary');

INSERT INTO eucaim_etl_aux.LookupCancerStageCode (originalValue, parsedValue)
VALUES ('Ann Arbor classification', 'snomed:4115000');

-- Ann Arbor stage values, stripped of their modifiers. Roman numeral -> generic stage.
INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('I', 'Stage 1');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('II', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIA', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIEX', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIEXA', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('III', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIA', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIB', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIEXB', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IV', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVA', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVEXB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVSB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVSXB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVXA', 'Stage 4');

-- Seen in the NHL dataset (8e92d702a8874791869c37a4b17157dc). The modifiers (A/B symptoms,
-- E extranodal, S spleen, X bulky) do not change the stage.
INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IA', 'Stage 1');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IEA', 'Stage 1');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IX', 'Stage 1');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIB', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIX', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIXB', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIEXB', 'Stage 2');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIEX', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIISA', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIISB', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIX', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIXA', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IIIXB', 'Stage 3');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVE', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVEA', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVEB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVESXB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVEX', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVSA', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupCancerStageValue (originalValue, parsedValue)
VALUES ('IVXB', 'Stage 4');

INSERT INTO eucaim_etl_aux.LookupTumorSizeDimensionUnit (originalValue, parsedValue)
VALUES ('mm', 'millimeter');


INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('colon cancer', 'Carcinoma of colon');

INSERT INTO eucaim_etl_aux.LookupFamilyMemberHistoryConditionCode (originalValue, parsedValue)
VALUES ('pancreatic cancer', 'Carcinoma of pancreas');


-------------------------------------------------------------------------------------------
-- APHP IMALIVE (bf7d344c9a50f00888da03c982d8f439): hepatocellular carcinoma, MRI/CT and pathology.
INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('bf7d344c9a50f00888da03c982d8f439', '0');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionCode (originalValue, parsedValue)
VALUES ('C22.0', 'Liver cell carcinoma');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Hepatocellular carcinoma', 'Hepatocellular carcinoma (morphologic abnormality)');

INSERT INTO eucaim_etl_aux.LookupProcedureCode (originalValue, parsedValue)
VALUES ('Surgical specimen', 'snomed:39228008');

INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('Segmentectomy 4b', 'snomed:71273005');


-------------------------------------------------------------------------------------------
-- APHP PAIMRI (0defb26a0d9c36d5b5c33fdf876fffb1): prostate MRI. Delivered as one CSV per CDM entity
-- already labelled with hyperontology terms, so it needs no lookup tables of its own.
INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('0defb26a0d9c36d5b5c33fdf876fffb1', '0');


-------------------------------------------------------------------------------------------
-- LU_Breast (bb1ba3ce-afb3-48c4-af0e-7c6a0d429c62): University of Latvia, "Latvian breast cancer screening sample".
-- Mammography screening. The sample holds 200 patients and only 4 with cancer. Values that already match a
-- hyperontology name (Female) need no row here.
-- A parsedValue that is already an EUCAIM concept_code is accepted as is by CodeableConceptLookupService;
-- 'omop:<id>' resolves an OMOP concept id, or is stored as 'omop_id:<id>' when the hyperontology has no mapping for it.
INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('bb1ba3ce-afb3-48c4-af0e-7c6a0d429c62', '0');

-- Population: screening with a negative result is the generic EUCAIM concept 'Negative' (COM1001332)
INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('Subject on Screening with a negative result', 'COM1001332');

-- Population: lesion that is not a malignant tumour. The flow reads the parsed value, so it needs its own row
INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('Patient with lesion not being a malignant tumor', 'COM1001086');

-- Topography: 'Both' has no bilateral concept, so it maps to the breast as a whole
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Left breast', 'BP1000165');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Right breast', 'BP1000223');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Both', 'BP1000136');

-- Cancer code (ICD-10): C50 -> Primary malignant neoplasm of breast
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionCode (originalValue, parsedValue)
VALUES ('C50', 'CLIN1000068');

-- Pathology (ICD-O-3): 8500/3 -> Infiltrating duct carcinoma, NOS; 8575/3 has no EUCAIM concept, so it uses its OMOP id
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('8500/3', 'CLIN1063589');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('8575/3', 'omop:44498562');

-- Pathology Confirmation: CORE biopsy -> Core needle biopsy of breast
INSERT INTO eucaim_etl_aux.LookupSurgicalProcedureCode (originalValue, parsedValue)
VALUES ('CORE biopsy', 'CLIN1060274');

-- CETIR_Brain (cetir-brain-mr, provisional id until CETIR provides the real one): CETIR, brain MR dataset. Template CETIR_Brain_MR_CDM.
-- Controls get no condition, tumour or imaging link (ImagingProcedure.PrimaryCancerConditionIdentifier is NOT NULL).
-- Ependymoma and Astrocytoma have no EUCAIM concept, so they use their OMOP concept id ('omop:<id>').
INSERT INTO eucaim_etl_aux.LookupHeaderRowsToRemove (originalValue, parsedValue)
VALUES ('cetir-brain-mr', '0');

-- Classification
INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('Cancer group', 'COM1001087');

INSERT INTO eucaim_etl_aux.LookupPatientDiagnosticCategory (originalValue, parsedValue)
VALUES ('Control group', 'COM1002625');

-- Topography and tumour site: Brain
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionTopography (originalValue, parsedValue)
VALUES ('Brain', 'BP1000051');

INSERT INTO eucaim_etl_aux.LookupTumorBodySiteCode (originalValue, parsedValue)
VALUES ('Brain', 'BP1000051');

-- SegmentLabel / Morphology
INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Glioblastoma', 'CLIN1000067');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Glioma', 'CLIN1007995');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Oligodendroglioma', 'CLIN1000081');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Ependymoma', 'omop:40482745');

INSERT INTO eucaim_etl_aux.LookupPrimaryCancerConditionHistologyMorphologyBehavior (originalValue, parsedValue)
VALUES ('Astrocytoma', 'omop:608225');

-- Modality: MR -> Magnetic resonance imaging (Procedure class, IMG1000022; IMG1000038 is the Observation concept)
INSERT INTO eucaim_etl_aux.LookupImagingProcedureCode (originalValue, parsedValue)
VALUES ('MR', 'IMG1000022');
