select coalesce(i.id_item_pedido, f.id_item_pedido) as id_item
from {{ ref('stg_aw__itens_pedidos') }} as i
full outer join {{ ref('fct_vendas') }} as f on i.id_item_pedido = f.id_item_pedido
where i.id_item_pedido is null or f.id_item_pedido is null
    or i.id_pedido <> f.id_pedido or i.id_produto <> f.id_produto
    or i.quantidade <> f.quantidade or f.quantidade <= 0
    or f.taxa_desconto not between 0 and 1
    or f.valor_bruto <> i.preco_unitario * i.quantidade
    or f.valor_desconto <> f.valor_bruto * i.taxa_desconto
    or f.valor_liquido <> f.valor_bruto - f.valor_desconto
