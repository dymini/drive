-- Recovery for the hardened decode pipeline: jobs that failed or were
-- rejected under the old limits get one fresh attempt on the fixed pipeline.

-- Face-index jobs from pre-recipe-4 eras are obsolete: every indexed file
-- already carries a current-recipe job, so these rows can never contribute
-- and only distort the failure statistics.
DELETE FROM media_index_jobs
 WHERE task = 'face_index' AND recipe_version < 4;

-- Requeue unfinished jobs once. Rows that hit permanent decode errors again
-- fail fast; rows blocked by the old size limits, probe windows or missing
-- decoders now get through.
UPDATE media_index_jobs
   SET state = 'queued', attempts = 0, available_at = now(), lease_expires_at = NULL,
       current_stage = NULL, processed_bytes = 0, error_code = NULL,
       last_error_at = NULL, completed_at = NULL, updated_at = now()
 WHERE state IN ('failed', 'unsupported');
