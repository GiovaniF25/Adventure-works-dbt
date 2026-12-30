select
    p.id_produto,
    p.codigo_produto,
    p.nome_produto,
    p.produto_acabado,
    p.cor,
    p.tamanho,
    p.preco_lista,
    p.custo_padrao,
    p.id_subcategoria,
    s.nome_subcategoria,
    s.id_categoria,
    c.nome_categoria
from {{ ref('stg_aw__produtos') }} as p
left join {{ ref('stg_aw__subcategorias') }} as s on p.id_subcategoria = s.id_subcategoria
left join {{ ref('stg_aw__categorias') }} as c on s.id_categoria = c.id_categoria
