select
    id_cliente,
    nome_cliente,
    tipo_cliente,
    id_pessoa,
    nome_pessoa,
    tipo_pessoa,
    id_loja,
    nome_loja,
    nome_contato,
    id_territorio
from {{ ref('int_clientes') }}
