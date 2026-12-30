with fonte as (

    select *
    from {{ source('aw', 'sales_salesorderheader') }}

),

renomeado as (

    select
        salesorderid as id_pedido,
        customerid as id_cliente,
        cast(creditcardid as bigint) as id_cartao,
        shiptoaddressid as id_endereco_entrega,
        billtoaddressid as id_endereco_cobranca,
        territoryid as id_territorio,
        status as codigo_status,
        onlineorderflag as pedido_online,
        cast(orderdate as date) as data_pedido,
        cast(duedate as date) as data_prevista,
        cast(shipdate as date) as data_envio,
        cast(subtotal as decimal(19, 4)) as subtotal_pedido,
        cast(taxamt as decimal(19, 4)) as valor_imposto,
        cast(freight as decimal(19, 4)) as valor_frete,
        cast(totaldue as decimal(19, 4)) as valor_total_pedido
    from fonte

)

select *
from renomeado
