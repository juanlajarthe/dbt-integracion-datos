with pokemon as (

    select *
    from {{ ref('stg_pokemon') }}

),

types as (

    select
        p.pokemon_id,
        cast(j.value->>'slot' as integer) as slot,
        j.value->'type'->>'name' as type_name,
        try_cast(regexp_extract(
            j.value->'type'->>'url', '/([0-9]+)/?$', 1
        ) as bigint) as type_id
    from pokemon p,
         json_each(p.types) j

),

abilities as (

    select
        p.pokemon_id,
        cast(j.value->>'slot' as integer) as slot,
        j.value->'ability'->>'name' as ability_name,
        try_cast(regexp_extract(
            j.value->'ability'->>'url', '/([0-9]+)/?$', 1
        ) as bigint) as ability_id,
        cast(j.value->>'is_hidden' as boolean) as is_hidden
    from pokemon p,
         json_each(p.abilities) j

),

stats as (

    select
        p.pokemon_id,
        j.value->'stat'->>'name' as stat_name,
        cast(j.value->>'base_stat' as integer) as stat_value
    from pokemon p,
         json_each(p.stats) j

),

types_pivot as (

    select
        pokemon_id,
        max(type_id) filter (where slot = 1) as type_1_id,
        max(type_id) filter (where slot = 2) as type_2_id,
        max(type_name) filter (where slot = 1) as type_1_name,
        max(type_name) filter (where slot = 2) as type_2_name
    from types
    group by pokemon_id

),

abilities_pivot as (

    select
        pokemon_id,
        max(ability_id) filter (where slot = 1) as ability_1_id,
        max(ability_id) filter (where slot = 2) as ability_2_id,
        max(ability_id) filter (where slot = 3) as ability_3_id,
        max(ability_name) filter (where slot = 1) as ability_1_name,
        max(ability_name) filter (where slot = 2) as ability_2_name,
        max(ability_name) filter (where slot = 3) as ability_3_name,
        bool_or(is_hidden) filter (where slot = 1) as ability_1_is_hidden,
        bool_or(is_hidden) filter (where slot = 2) as ability_2_is_hidden,
        bool_or(is_hidden) filter (where slot = 3) as ability_3_is_hidden
    from abilities
    group by pokemon_id

),

stats_pivot as (

    select
        pokemon_id,
        max(stat_value) filter (where stat_name = 'hp') as hp,
        max(stat_value) filter (where stat_name = 'attack') as attack,
        max(stat_value) filter (where stat_name = 'defense') as defense,
        max(stat_value) filter (where stat_name = 'special-attack') as special_attack,
        max(stat_value) filter (where stat_name = 'special-defense') as special_defense,
        max(stat_value) filter (where stat_name = 'speed') as speed
    from stats
    group by pokemon_id

)

select
    p.pokemon_id,
    p.pokemon_name,
    p.height,
    p.weight,
    p.base_experience,
    t.* exclude (pokemon_id),
    a.* exclude (pokemon_id),
    s.* exclude (pokemon_id)
from pokemon p
left join types_pivot t using (pokemon_id)
left join abilities_pivot a using (pokemon_id)
left join stats_pivot s using (pokemon_id)