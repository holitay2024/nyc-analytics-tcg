-- request channel dimension for DOT 311 service requests.
-- Grain: one row per distinct (location_type, facility_type, address_type) combination.

WITH stg_311 AS (
    SELECT * FROM {{ ref('stg_nyc_311_dot') }}
),
distinct_request_channel AS (

    SELECT DISTINCT
        status, 
        agency,
        agency_name,
        open_data_channel_type
    FROM stg_311
    WHERE open_data_channel_type IS NOT NULL
    

),

enriched AS (

    SELECT
        status, 
        agency,
        agency_name,
        open_data_channel_type

    FROM distinct_request_channel 

),

distinct_request_channel AS (

    SELECT
        {{ dbt_utils.generate_surrogate_key([
            'status', 'agency', 'agency_name', 'open_data_channel_type'
        ]) }} AS request_channel_key,

        status, 
        agency,
        agency_name,
        open_data_channel_type


    FROM enriched

)
SELECT * FROM dim_request_channel