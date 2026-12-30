with fonte as (

    select *
    from {{ source('aw', 'sales_salesorderheadersalesreason') }}

),

renomeado as (

    select
        salesorderid as id_pedido,
        salesreasonid as id_motivo_venda
    from fonte

)

select *
from renomeado
