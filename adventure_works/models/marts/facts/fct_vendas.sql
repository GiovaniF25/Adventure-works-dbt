-- Os motivos ficam na ponte para preservar uma linha por item.
select
    id_item_pedido,
    id_pedido,
    id_produto,
    id_cliente,
    coalesce(id_cartao, cast(-1 as bigint)) as id_cartao,
    codigo_status,
    id_endereco_entrega,
    id_endereco_cobranca,
    data_pedido,
    data_prevista,
    data_envio,
    pedido_online,
    quantidade,
    preco_unitario,
    taxa_desconto,
    valor_bruto,
    valor_desconto,
    valor_liquido
from {{ ref('int_vendas') }}
