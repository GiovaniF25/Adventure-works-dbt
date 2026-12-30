with fonte as (

    select *
    from {{ source('aw', 'sales_creditcard') }}

),

renomeado as (

    select
        creditcardid as id_cartao,
        trim(cardtype) as tipo_cartao
    from fonte

)

select *
from renomeado
