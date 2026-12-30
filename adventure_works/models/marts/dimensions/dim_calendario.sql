with datas as (
    select explode(sequence(min(data_pedido), max(data_pedido), interval 1 day)) as data
    from {{ ref('stg_aw__pedidos') }}
)

select
    data,
    year(data) as ano,
    quarter(data) as trimestre,
    month(data) as mes,
    element_at(array(
        'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
        'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ), month(data)) as nome_mes,
    date_format(data, 'yyyy-MM') as ano_mes,
    trunc(data, 'MM') as inicio_mes,
    dayofmonth(data) as dia
from datas
