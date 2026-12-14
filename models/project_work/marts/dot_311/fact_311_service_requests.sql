{{
    config(
        materialized = 'table'
    )
}}

WITH source AS (

    SELECT *
    FROM {{ ref('stg_nyc_311_dot') }}

),

fact_311 AS (

    SELECT
        -- Primary key: one key for each service request
        {{ dbt_utils.generate_surrogate_key([
            'src.unique_key'
        ]) }} AS service_request_key,

        -- Original 311 request identifier
        src.unique_key,

        -- Date dimension: created date
        COALESCE(created_date.date_key, '-1') AS date_created_key,

        -- Date dimension: closed date
        COALESCE(closed_date.date_key, '-1') AS date_closed_key,

        -- Other dimension foreign keys
        COALESCE(loc.location_key, '-1') AS location_key,
        COALESCE(ct.complaint_type_key, '-1') AS complaint_type_key,
        COALESCE(rc.dim_key, '-1') AS dim_key,
        COALESCE(lc.location_context_key, '-1') AS location_context_key,

        -- Request attributes
        src.agency,
        src.bbl,
        src.incident_address,
        src.street_name,
        src.latitude,
        src.longitude,
        src.bridge_highway_name,
        src.bridge_highway_direction,
        src.road_ramp,
        src.bridge_highway_segment,
        src.is_overdue

    FROM source src

    -- Date dimension joined twice for the two date roles
    LEFT JOIN {{ ref('dim_date') }} created_date
        ON CAST(src.created_date AS DATE) = created_date.full_date

    LEFT JOIN {{ ref('dim_date') }} closed_date
        ON CAST(src.closed_date AS DATE) = closed_date.full_date

    -- Other dimension joins
    LEFT JOIN {{ ref('dim_location') }} loc
        ON src.address_borough = loc.borough
       AND src.zip = loc.zip

    LEFT JOIN {{ ref('dim_complaint_type') }} ct
        ON src.complaint_type = ct.complaint_type

    LEFT JOIN {{ ref('dim_agency') }} rc
        ON src.request_channel = rc.request_channel

    LEFT JOIN {{ ref('dim_location_context') }} lc
        ON src.location_context = lc.location_context

)

SELECT *
FROM fact_311