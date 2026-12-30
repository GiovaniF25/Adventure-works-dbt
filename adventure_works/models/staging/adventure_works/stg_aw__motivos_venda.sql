with fonte as (

    select *
    from {{ source('aw', 'sales_salesreason') }}

),

renomeado as (

    select
        salesreasonid as id_motivo_venda,
        trim(name) as nome_motivo_venda,
        trim(reasontype) as tipo_motivo_venda
    from fonte

)

select *
from renomeado
