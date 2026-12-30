with fonte as (

    select *
    from {{ source('aw', 'person_address') }}

),

renomeado as (

    select
        addressid as id_endereco,
        stateprovinceid as id_estado,
        trim(city) as cidade
    from fonte

)

select *
from renomeado
