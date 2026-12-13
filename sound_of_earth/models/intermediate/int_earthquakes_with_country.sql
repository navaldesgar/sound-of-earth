with quakes as (
    select
        *,
        st_geogpoint(longitude, latitude) as geo_point
    from {{ ref('stg_earthquakes') }}
),

countries as (
    select
        country as country_code,
        coalesce(
            (select value from unnest(names.common.key_value) where key = 'es'),
            (select value from unnest(names.common.key_value) where key = 'en'),
            names.primary
        ) as country_name,
        geometry
    from `bigquery-public-data.overture_maps.division_area`
    where subtype = 'country'
),

matched as (
    select
        q.earthquake_id,
        c.country_code,
        c.country_name,
        st_distance(q.geo_point, c.geometry) / 1000 as distance_km
    from quakes q
    join countries c
      on st_dwithin(q.geo_point, c.geometry, 300000)
    qualify row_number() over (
        partition by q.earthquake_id order by st_distance(q.geo_point, c.geometry)
    ) = 1
)

select
    q.* except (geo_point),
    coalesce(m.country_code, 'OCEAN') as country_code,
    coalesce(m.country_name, 'Océano') as country_name,
    coalesce(m.distance_km, 0) = 0 and m.country_code is not null as is_on_land
from quakes q
left join matched m using (earthquake_id)