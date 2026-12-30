select
    id_endereco,
    cidade,
    id_estado,
    nome_estado,
    sigla_estado,
    codigo_pais,
    nome_pais
from {{ ref('int_localizacoes') }}
