{% set pares = [('clientes', 'clientes'), ('produtos', 'produtos'),
                ('localizacoes', 'enderecos'), ('vendas', 'itens_pedidos')] %}
{% for destino, origem in pares %}
select '{{ destino }}' as modelo, a.linhas as origem, b.linhas as destino
from (select count(*) as linhas from {{ ref('stg_aw__' ~ origem) }}) as a
cross join (select count(*) as linhas from {{ ref('int_' ~ destino) }}) as b
where a.linhas <> b.linhas
{% if not loop.last %}union all{% endif %}
{% endfor %}
