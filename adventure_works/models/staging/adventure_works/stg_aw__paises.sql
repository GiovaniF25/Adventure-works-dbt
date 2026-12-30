with fonte as (

    select *
    from {{ source('aw', 'person_countryregion') }}

),

renomeado as (

    select
        -- A origem registra o codigo da Namibia como nulo.
        case
            when countryregioncode is null and name = 'Namibia' then 'NA'
            else trim(countryregioncode)
        end as codigo_pais,
        trim(name) as nome_pais
    from fonte

)

select *
from renomeado
