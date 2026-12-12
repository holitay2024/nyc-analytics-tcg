CREATE OR REPLACE VIEW `tayg-cis-baruch.monitoring.query_usage` AS
SELECT
   DATE(creation_time) as query_date,
   TIMESTAMP(creation_time) as query_timestamp,
   user_email,
   job_id,
   TIMESTAMP_DIFF(end_time, start_time, SECOND) as execution_seconds,
   total_slot_ms / 1000 as slot_seconds,
   total_bytes_processed / 1024 / 1024 / 1024 as gb_processed,
   total_bytes_billed / 1024 / 1024 / 1024 as gb_billed,

   -- FOUR divisions by 1024 to get to TB, as BQ bills in TB
   ROUND(total_bytes_billed / 1024 / 1024 / 1024 / 1024 * 5, 4) as cost_usd,

   cache_hit,
   LEFT(query, 200) as query_preview,
   DATE_TRUNC(DATE(creation_time), WEEK(MONDAY)) as week_start,
   DATE_TRUNC(DATE(creation_time), MONTH) as month_start

 FROM `region-us`.INFORMATION_SCHEMA.JOBS_BY_PROJECT
 WHERE
   creation_time >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 90 DAY)
   AND job_type = 'QUERY'
   AND state = 'DONE'