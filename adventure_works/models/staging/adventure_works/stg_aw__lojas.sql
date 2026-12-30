with fonte as (

    select *
    from {{ source('aw', 'sales_store') }}

),

renomeado as (

    select
        businessentityid as id_loja,
        trim(name) as nome_loja
    from fonte

)

select *
from renomeado
