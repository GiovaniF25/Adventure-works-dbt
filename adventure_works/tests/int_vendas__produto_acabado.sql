select distinct v.id_produto
from {{ ref('int_vendas') }} as v
left join {{ ref('int_produtos') }} as p on v.id_produto = p.id_produto
where not coalesce(p.produto_acabado, false)
    or p.nome_categoria is null
    or p.nome_subcategoria is null
