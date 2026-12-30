select
    id_pedido,
    id_motivo_venda
from {{ ref('stg_aw__pedidos_motivos') }}
