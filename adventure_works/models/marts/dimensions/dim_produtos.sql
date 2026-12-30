select
    id_produto,
    codigo_produto,
    nome_produto,
    cor,
    tamanho,
    preco_lista,
    custo_padrao,
    id_subcategoria,
    nome_subcategoria,
    id_categoria,
    nome_categoria
from {{ ref('int_produtos') }}
where produto_acabado
