with source as (
    select * from {{ source('raw', 'usgs_earthquakes') }}
),

parsed as (
    select
        id as earthquake_id,
        json_value(payload, '$.properties.place') as place,
        cast(json_value(payload, '$.properties.mag') as float64) as magnitude,
        cast(json_value(payload, '$.geometry.coordinates[0]') as float64) as longitude,
        cast(json_value(payload, '$.geometry.coordinates[1]') as float64) as latitude,
        cast(json_value(payload, '$.geometry.coordinates[2]') as float64) as depth_km,
        timestamp_millis(cast(json_value(payload, '$.properties.time') as int64)) as occurred_at,
        loaded_at
    from source
)

select * from parsed
qualify row_number() over (partition by earthquake_id order by loaded_at desc) = 1