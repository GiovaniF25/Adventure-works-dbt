with fonte as (

    select *
    from {{ source('aw', 'person_stateprovince') }}

),

renomeado as (

    select
        stateprovinceid as id_estado,
        trim(countryregioncode) as codigo_pais,
        trim(stateprovincecode) as sigla_estado,
        trim(name) as nome_estado
    from fonte

)

select *
from renomeado
