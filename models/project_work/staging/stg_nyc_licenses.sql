-- Clean and standardize business license data
-- One row per service request

WITH source AS (
   SELECT * FROM {{ source('raw', 'source_licenses_all') }}
), -- Easier to refer to the dbt reference to a long name table this way

cleaned AS (
   SELECT
       -- Get all columns from source, except ones we're transforming below
       -- To do cleaning on them or explicitly cast them as types just in case
       * EXCEPT (
           business_unique_id,
           license_nbr,
           license_status,
           license_creation_date,
           lic_expir_dd,
           license_type,
           business_name,
           dba_trade_name,
           detail,
           address_zip,
           address_borough,
           address_street_name,
           address_building,
           address_city,
           address_state,
           latitude,
           longitude
       ),

       -- Identifiers
       CAST(business_unique_id AS STRING) AS business_unique_id,
       CAST(license_nbr AS STRING) AS license_nbr,

       -- Date/Time
       CAST(license_creation_date AS TIMESTAMP) AS license_creation_date,
       CAST(lic_expir_dd AS TIMESTAMP) AS expiration_date,

       -- Request details
       CAST(business_name AS STRING) AS business_name,
       CAST(dba_trade_name AS STRING) AS dba_trade_name,
       CAST(license_type AS STRING) AS license_type,
       CAST(detail AS STRING) AS detail,
       UPPER(TRIM(CAST(license_status AS STRING))) AS license_status,

       -- Location - clean zip code, handling several common zip code data problems
       CASE
           WHEN UPPER(TRIM(CAST(address_zip AS STRING))) IN ('N/A', 'NA') THEN NULL
           WHEN UPPER(TRIM(CAST(address_zip AS STRING))) = 'ANONYMOUS' THEN 'Anonymous'
           WHEN LENGTH(CAST(address_zip AS STRING)) = 5 THEN CAST(address_zip AS STRING)
           WHEN LENGTH(CAST(address_zip AS STRING)) = 9 THEN CAST(address_zip AS STRING)
           WHEN LENGTH(CAST(address_zip AS STRING)) = 10
               AND REGEXP_CONTAINS(CAST(address_zip AS STRING), r'^\d{5}-\d{4}')
           THEN CAST(address_zip AS STRING)
           ELSE NULL
       END AS zip,

       -- Location - standardized borough, just in case
       CASE
           WHEN UPPER(TRIM(address_borough)) IN ('MANHATTAN', 'NEW YORK COUNTY') THEN 'Manhattan'
           WHEN UPPER(TRIM(address_borough)) IN ('BRONX', 'THE BRONX') THEN 'Bronx'
           WHEN UPPER(TRIM(address_borough)) IN ('BROOKLYN', 'KINGS COUNTY') THEN 'Brooklyn'
           WHEN UPPER(TRIM(address_borough)) IN ('QUEENS', 'QUEEN', 'QUEENS COUNTY') THEN 'Queens'
           WHEN UPPER(TRIM(address_borough)) IN ('STATEN ISLAND', 'RICHMOND COUNTY') THEN 'Staten Island'
           ELSE 'UNKNOWN or CITYWIDE'
       END AS address_borough,

    
       CAST(address_street_name AS STRING) AS street_name,
       CAST(address_building AS STRING) AS address_building,
       CAST(address_city AS STRING) AS address_city,
       CAST(address_state AS STRING) AS address_state,
       CAST(latitude AS DECIMAL) AS latitude,
       CAST(longitude AS DECIMAL) AS longitude,


       -- Metadata
       CURRENT_TIMESTAMP() AS _stg_loaded_at

   FROM source

   -- Filters
   WHERE business_unique_id IS NOT NULL
   AND license_creation_date IS NOT NULL
   AND CAST(license_creation_date AS DATE) >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 YEAR)
   AND address_borough IS NOT NULL

   -- Deduplicate
   QUALIFY ROW_NUMBER() OVER (PARTITION BY business_unique_id ORDER BY license_creation_date DESC) = 1
)

SELECT * FROM cleaned
-- All should be part of this table after running: stg_nyc_licenses