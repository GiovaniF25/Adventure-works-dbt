select id_cartao, tipo_cartao
from {{ ref('stg_aw__cartoes') }}

union all

select cast(-1 as bigint) as id_cartao, 'Cartão não informado' as tipo_cartao
