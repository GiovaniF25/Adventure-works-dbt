-- Valores do cabecalho e motivos nao devem multiplicar as medidas por item.
with itens as (
    select
        id_item_pedido,
        id_pedido,
        id_produto,
        id_oferta_especial,
        quantidade,
        preco_unitario,
        taxa_desconto,
        cast(quantidade * preco_unitario as decimal(24, 4)) as valor_bruto
    from {{ ref('stg_aw__itens_pedidos') }}
),

valores as (
    select
        *,
        cast(valor_bruto * taxa_desconto as decimal(28, 8)) as valor_desconto
    from itens
)

select
    i.id_item_pedido,
    i.id_pedido,
    i.id_produto,
    i.id_oferta_especial,
    p.id_cliente,
    p.id_cartao,
    p.id_endereco_entrega,
    p.id_endereco_cobranca,
    p.id_territorio,
    p.codigo_status,
    p.pedido_online,
    p.data_pedido,
    p.data_prevista,
    p.data_envio,
    i.quantidade,
    i.preco_unitario,
    i.taxa_desconto,
    i.valor_bruto,
    i.valor_desconto,
    i.valor_bruto - i.valor_desconto as valor_liquido
from valores as i
left join {{ ref('stg_aw__pedidos') }} as p on i.id_pedido = p.id_pedido
