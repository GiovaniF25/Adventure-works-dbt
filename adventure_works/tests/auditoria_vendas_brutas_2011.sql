-- Controle independente fornecido pela auditoria da Adventure Works.
with auditoria as (
    select round(sum(valor_bruto), 2) as bruto_2011
    from {{ ref('fct_vendas') }}
    where data_pedido >= date '2011-01-01' and data_pedido < date '2012-01-01'
)
select bruto_2011, 12646112.16 as esperado
from auditoria
where bruto_2011 is null or bruto_2011 <> 12646112.16
