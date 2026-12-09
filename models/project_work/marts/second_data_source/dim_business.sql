-- business dimension for DOT 311 service requests.
-- Grain: one row per distinct (status, agency, agency name) combination.

WITH stg_311 AS (
    SELECT * FROM {{ ref('stg_nyc_licenses') }}
),
distinct_business AS (

    SELECT DISTINCT
        business_name, 
        dba_trade_name,
        business_category,
        detail
    FROM stg_311
    WHERE agency_name IS NOT NULL
    

),

enriched AS (

    SELECT
        status, 
        agency,
        agency_name

    FROM distinct_agency 

),

dim_agency AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'status', 'agency', 'agency_name'
        ]) }} AS dim_key,

        status, 
        agency,
        agency_name


    FROM enriched

)
SELECT * FROM dim_agency