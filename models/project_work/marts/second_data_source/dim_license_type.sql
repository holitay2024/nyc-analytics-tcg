-- license type dimension for DOT 311 service requests.
-- Grain: one row per distinct (license status and license type) combination.

WITH stg_licenses AS (
    SELECT * FROM {{ ref('stg_nyc_licenses') }}
),
distinct_license_type AS (

    SELECT DISTINCT
        license_nbr,
        license_status, 
        license_type

    FROM stg_licenses
    WHERE license_type IS NOT NULL
    

),

enriched AS (

    SELECT
        license_nbr
        license_status, 
        license_type

    FROM distinct_license_type 

),

dim_license_type AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'license_status', 'license_type',  'license_nbr'
        ]) }} AS dim_key,
        license_nbr,
        license_status, 
        license_type


    FROM enriched

)
SELECT * FROM dim_license_type