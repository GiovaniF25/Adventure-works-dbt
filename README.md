# Adventure Works | Análise de vendas

Projeto para a certificação em Analytics Engineer e AI da Indicium AI, com foco na modelagem dimensional dos dados de vendas da Adventure Works.

As transformações em SQL e dbt Core organizam os dados no Databricks para análise de faturamento, volume de vendas e ticket médio no Power BI.

[Guia de execução](adventure_works/README.md) · [Dicionário dos marts](adventure_works/models/marts/_marts.yml) · [Testes de dados](adventure_works/tests)

## Arquitetura

Das 68 tabelas disponíveis no Databricks, 14 do schema `fea_academy.adventure_works` alimentam o modelo de vendas.

| Camada | Modelos | Função |
|---|---:|---|
| [Staging](adventure_works/models/staging/adventure_works) | 14 views | Padronização de nomes, tipos de dados e tratamento de inconsistências |
| [Intermediate](adventure_works/models/intermediate) | 4 views | Integração de clientes, produtos e endereços e cálculo dos valores por item |
| [Marts](adventure_works/models/marts) | 9 tabelas | Uma tabela fato, sete dimensões e uma ponte entre pedidos e motivos de venda |

O catálogo `aw_dev` concentra o desenvolvimento. Em produção, o schema `aw_prod.marts` reúne as tabelas de consumo do Power BI.

## Modelo de vendas

Cada linha da [fato de vendas](adventure_works/models/marts/facts/fct_vendas.sql) representa um item de pedido. Um pedido com três produtos gera três linhas na fato e conta uma única vez no total de pedidos.

| Indicador | Cálculo |
|---|---|
| Pedidos | Contagem distinta de `id_pedido` |
| Unidades vendidas | Soma das quantidades dos itens |
| Faturamento bruto | Soma de quantidade × preço unitário |
| Descontos | Soma do valor bruto de cada item × sua taxa de desconto |
| Faturamento líquido | Faturamento bruto menos descontos, sem frete e impostos |
| Ticket médio por produto | Faturamento líquido do produto dividido pelo número de pedidos distintos que incluem esse produto |

### Critérios de análise

- **Clientes** — O ranking agrupa as vendas por `id_cliente` para distinguir homônimos. Nas vendas comerciais, o painel identifica o cliente pelo nome da loja.
- **Geografia** — O endereço de entrega define a cidade, o estado e o país da venda. A chave de cobrança também fica disponível na fato.
- **Motivos de venda** — Há 4.482 pedidos com mais de um motivo. A [tabela ponte](adventure_works/models/marts/bridges/bridge_pedidos_motivos.sql) permite filtrar os pedidos sem repetir os valores dos itens. Sem filtro de motivo, o total inclui os 8.453 pedidos sem motivo registrado.

## Resultados

| Indicador | 31/05/2011 a 30/06/2014 |
|---|---:|
| Pedidos distintos | 31.465 |
| Itens de pedido | 121.317 |
| Unidades vendidas | 274.914 |
| Faturamento bruto | 110.373.889,31 |
| Descontos | 527.507,91 |
| Faturamento líquido | 109.846.381,40 |

A **Water Bottle - 30 oz.** liderou o ranking de unidades vendidas nos pedidos com motivo do tipo `Promotion`, com **546 unidades**.

<details>
<summary>Consulta SQL do ranking por motivo de venda</summary>

```sql
select
    p.id_produto,
    p.nome_produto,
    sum(v.quantidade) as unidades
from aw_prod.marts.fct_vendas as v
join aw_prod.marts.dim_produtos as p
    on v.id_produto = p.id_produto
where v.id_pedido in (
    select b.id_pedido
    from aw_prod.marts.bridge_pedidos_motivos as b
    join aw_prod.marts.dim_motivos as m
        on b.id_motivo_venda = m.id_motivo_venda
    where m.tipo_motivo_venda = 'Promotion'
)
group by p.id_produto, p.nome_produto
order by unidades desc, p.id_produto
limit 10
```

</details>

## Qualidade dos dados

O último build de produção executou 27 modelos e 207 testes com sucesso.

O [teste de auditoria de 2011](adventure_works/tests/auditoria_vendas_brutas_2011.sql) compara o faturamento bruto anual com o valor de **12.646.112,16** informado pela contabilidade. A diferença foi de **0,00**.

Na origem, o código da Namíbia está nulo. A camada de staging atribui `NA` apenas a esse registro. Um [teste específico](adventure_works/tests/stg_aw__namibia.sql) verifica se o país aparece uma única vez com o código correto.
