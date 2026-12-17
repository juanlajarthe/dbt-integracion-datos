with source as (

    select *
    from {{ source('pokeapi', 'pokemon') }}

),

renamed as (

    select
        cast(id as bigint) as pokemon_id,
        lower(trim(name)) as pokemon_name,
        cast(height as integer) as height,
        cast(weight as integer) as weight,
        cast(base_experience as integer) as base_experience,
        cast(types as json) as types,
        cast(abilities as json) as abilities,
        cast(stats as json) as stats,
        _airbyte_extracted_at as loaded_at
    from source

)

select * from renamed