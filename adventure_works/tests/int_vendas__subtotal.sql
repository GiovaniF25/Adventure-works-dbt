with totais as (
    select id_pedido, sum(valor_liquido) as liquido
    from {{ ref('int_vendas') }}
    group by id_pedido
)

select p.id_pedido, p.subtotal_pedido, t.liquido
from {{ ref('stg_aw__pedidos') }} as p
left join totais as t on p.id_pedido = t.id_pedido
where t.liquido is null or p.subtotal_pedido is null
    or abs(t.liquido - p.subtotal_pedido) > 0.01
