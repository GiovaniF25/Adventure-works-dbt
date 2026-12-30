select distinct
    codigo_status,
    case codigo_status
        when 1 then 'Em processamento'
        when 2 then 'Aprovado'
        when 3 then 'Aguardando estoque'
        when 4 then 'Rejeitado'
        when 5 then 'Enviado'
        when 6 then 'Cancelado'
        else 'Desconhecido'
    end as nome_status
from {{ ref('stg_aw__pedidos') }}
