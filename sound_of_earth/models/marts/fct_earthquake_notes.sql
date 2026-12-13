{{ config(materialized='table') }}

with quakes as (
    select * from {{ ref('int_earthquakes_with_country') }}
    where magnitude is not null
),

scale as (
    -- Do menor pentatónica en 3 octavas, de grave a agudo
    select ['c2','eb2','f2','g2','bb2',
            'c3','eb3','f3','g3','bb3',
            'c4','eb4','f4','g4','bb4'] as notes
),

mapped as (
    select
        q.*,
        -- 0 km = más agudo, 700 km = más grave
        14 - cast(least(greatest(q.depth_km, 0), 700) / 700 * 14 as int64) as note_index,
        round(least(greatest(q.magnitude, 0), 8) / 8, 2) as gain
    from quakes q
)

select
    m.* except (note_index),
    s.notes[offset(m.note_index)] as note
from mapped m
cross join scale s