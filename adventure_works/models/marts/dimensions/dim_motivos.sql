select
    id_motivo_venda,
    nome_motivo_venda,
    tipo_motivo_venda
from {{ ref('stg_aw__motivos_venda') }}
