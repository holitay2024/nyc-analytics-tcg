-- location type dimension for DOT 311 service requests.
-- Grain: one row per distinct (location_type, facility_type, address_type) combination.

WITH stg_311 AS (
    SELECT * FROM {{ ref('stg_nyc_311_dot') }}
),
distinct_location_context AS (

    SELECT DISTINCT
        location_type, 
        facility_type,
        address_type
    FROM stg_311
    WHERE location_type IS NOT NULL
    OR address_type IS NOT NULL

),

enriched AS (

    SELECT
        location_type, 
        facility_type,
        address_type

    FROM distinct_location_context

),

dim_location_context AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'location_type', 'facility_type', 'address_type'
        ]) }} AS location_context_key,

        location_type, 
        facility_type,
        address_type


    FROM enriched

)
SELECT * FROM dim_location_context