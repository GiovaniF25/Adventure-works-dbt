with fonte as (

    select *
    from {{ source('aw', 'person_person') }}

),

renomeado as (

    select
        businessentityid as id_pessoa,
        trim(persontype) as tipo_pessoa,
        trim(firstname) as primeiro_nome,
        nullif(trim(middlename), '') as nome_meio,
        trim(lastname) as sobrenome
    from fonte

)

select *
from renomeado
