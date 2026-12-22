-- Schema upgrade, step 3 of 3: transform and export again the datasets of a rebuilt output
--
-- Run by scripts/reload_database.sh (group "schema") AFTER the upgrade transaction has
-- committed, and on its own: every dataset is transformed in its own transaction, so one that
-- fails does not undo the others, nor the upgrade. A dataset that fails stays queued in
-- public.schema_upgrade_pending and is retried the next time the group runs (or by hand with
-- CALL eucaim_etl_aux.transform_and_export_dataset_v001('<dataset>')).
--
-- transform_and_export_dataset_v001 is what the pipeline itself calls, so the CDM bundle in
-- the output folder is written again too, in the format of the new schema.
--
-- With the v002 export (CDM_EXPORT_VERSION, passed by reload_database as the psql variable
-- cdm_export_version) the bundle is written by NiFi, not by Postgres, so a dataset is only
-- transformed here (transform_dataset_for_export_v002), and a WARN in ProcessLog says that
-- its bundle in output_data/cdm is the one of the previous schema until its pipeline runs
-- again. Run on its own, without the variable, this file keeps doing v001.

\if :{?cdm_export_version}
SET eucaim.cdm_export_version = :'cdm_export_version';
\else
SET eucaim.cdm_export_version = 'v001';
\endif

DO $$
DECLARE
    r  record;
    ok int := 0;
    ko int := 0;
    v_version text := coalesce(nullif(current_setting('eucaim.cdm_export_version', true), ''), 'v001');
BEGIN
    IF v_version NOT IN ('v001', 'v002') THEN
        RAISE EXCEPTION 'schema upgrade: CDM export version must be v001 or v002, not %', v_version;
    END IF;

    IF to_regclass('public.schema_upgrade_pending') IS NULL THEN
        RETURN;
    END IF;

    FOR r IN SELECT dataset_id FROM public.schema_upgrade_pending ORDER BY dataset_id LOOP
        BEGIN
            IF v_version = 'v002' THEN
                CALL eucaim_etl_aux.transform_dataset_for_export_v002(r.dataset_id);
                CALL eucaim_etl_aux.insert_log_v001(
                    r.dataset_id || '__manifest.csv', r.dataset_id, 'cdm_output', 'export', '1',
                    'schema_upgrade', 'WARN', 'PENDING',
                    'Output rebuilt by a schema upgrade and transformed again; its CDM bundle and report '
                    || 'are written again by NiFi the next time the pipeline of this dataset runs');
                DELETE FROM public.schema_upgrade_pending WHERE dataset_id = r.dataset_id;
                RAISE NOTICE 'schema upgrade: dataset % transformed again, its bundle is written by the next pipeline run', r.dataset_id;
            ELSE
                CALL eucaim_etl_aux.transform_and_export_dataset_v001(r.dataset_id);
                DELETE FROM public.schema_upgrade_pending WHERE dataset_id = r.dataset_id;
                RAISE NOTICE 'schema upgrade: dataset % transformed and exported again', r.dataset_id;
            END IF;
            ok := ok + 1;
        EXCEPTION WHEN OTHERS THEN
            RAISE WARNING 'schema upgrade: dataset % could not be transformed again, left queued: %', r.dataset_id, SQLERRM;
            ko := ko + 1;
        END;
        COMMIT;
    END LOOP;

    IF ok + ko > 0 THEN
        RAISE NOTICE 'schema upgrade: % dataset(s) regenerated, % still pending', ok, ko;
    END IF;
END $$;
