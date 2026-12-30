with fonte as (

    select *
    from {{ source('aw', 'sales_salesorderdetail') }}

),

renomeado as (

    select
        salesorderdetailid as id_item_pedido,
        salesorderid as id_pedido,
        productid as id_produto,
        specialofferid as id_oferta_especial,
        orderqty as quantidade,
        cast(unitprice as decimal(19, 4)) as preco_unitario,
        cast(unitpricediscount as decimal(19, 4)) as taxa_desconto
    from fonte

)

select *
from renomeado
