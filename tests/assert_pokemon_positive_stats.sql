select
    pokemon_id,
    pokemon_name,
    hp,
    attack,
    defense,
    special_attack,
    special_defense,
    speed
from {{ ref('obt_pokemon_complete') }}
where
    hp is null or hp <= 0
    or attack is null or attack <= 0
    or defense is null or defense <= 0
    or special_attack is null or special_attack <= 0
    or special_defense is null or special_defense <= 0
    or speed is null or speed <= 0