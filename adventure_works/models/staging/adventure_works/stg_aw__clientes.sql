with fonte as (

    select *
    from {{ source('aw', 'sales_customer') }}

),

renomeado as (

    select
        customerid as id_cliente,
        cast(personid as bigint) as id_pessoa,
        cast(storeid as bigint) as id_loja,
        territoryid as id_territorio

    from fonte

)

select *
from renomeado