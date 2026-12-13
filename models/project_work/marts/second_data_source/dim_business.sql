-- business dimension for DOT 311 service requests.
-- Grain: one row per distinct (business name, trade name, business category and detail) combination.

WITH stg_licenses AS (
    SELECT * FROM {{ ref('stg_nyc_licenses') }}
),
distinct_business AS (

    SELECT DISTINCT
        business_unique_id,
        business_name, 
        dba_trade_name,
        business_category,
        detail
    FROM stg_licenses
    WHERE business_name IS NOT NULL
    

),

enriched AS (

    SELECT
        business_unique_id,
        business_name, 
        dba_trade_name,
        business_category,
        detail

    FROM distinct_business 

),

dim_business AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'business_name', 'dba_trade_name', 'business_category', 'detail', 'business_unique_id'
        ]) }} AS dim_business_key,
        business_unique_id,
        business_name, 
        dba_trade_name,
        business_category,
        detail


    FROM enriched

)
SELECT * FROM dim_business