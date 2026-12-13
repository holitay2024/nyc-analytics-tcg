{{
    config(
        materialized = 'table'
    )
}}

WITH source AS (

    SELECT *
    FROM {{ ref('stg_nyc_licenses') }}

),

fact_licenses AS (

    SELECT
        -- Primary key: one key for each business/license combination
        {{ dbt_utils.generate_surrogate_key([
            'src.business_unique_id',
            'src.license_nbr'
        ]) }} AS business_license_key,

        -- Business/license identifiers
        src.business_unique_id,
        src.license_nbr,

        -- Date dimension foreign keys
        COALESCE(license_creation_date.date_key, '-1') AS date_created_key,
        COALESCE(expiration_date.date_key, '-1') AS date_expired_key,

        -- Other dimension foreign keys
        COALESCE(loc.location_key, '-1') AS location_key,
        COALESCE(ls.dim_license_key, '-1') AS dim_license_key,
        COALESCE(bs.dim_business_key, '-1') AS dim_business_key,

        -- License/business attributes
        src.address_type,
        src.address_building,
        src.address_street_name,
        src.address_street_name_2,
        src.street3,
        src.unit_type,
        src.apt_suite,
        src.address_city,
        src.address_state,
        src.community_board,
        src.council_district,
        src.bin,
        src.bbl,
        src.nta,
        src.census_block_2010_,
        src.census_tract,
        src.latitude,
        src.longitude,
        src.contact_phone

    FROM source src

    -- Date dimension joins
    LEFT JOIN {{ ref('dim_date') }} license_creation_date
        ON CAST(src.license_creation_date AS DATE) = license_creation_date.full_date

    LEFT JOIN {{ ref('dim_date') }} expiration_date
        ON CAST(src.expiration_date AS DATE) = expiration_date.full_date

    -- Location dimension: borough + zip
    LEFT JOIN {{ ref('dim_location') }} loc
        ON src.address_borough = loc.borough
       AND src.zip = loc.zip

    -- Business dimension
    LEFT JOIN {{ ref('dim_business') }} bs
        ON src.business_name = bs.business_name

    -- License type dimension
    LEFT JOIN {{ ref('dim_license_type') }} ls
        ON src.license_type = ls.license_type

)

SELECT *
FROM fact_licenses
