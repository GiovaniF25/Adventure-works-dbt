# Adventure Works • Analytics de vendas

Projeto de **Giovani Ferrari** para a certificação em Analytics Engineer e AI da Indicium AI. O modelo organiza pedidos e itens de uma indústria de bicicletas para analisar receita, volume e ticket médio por produto, cliente, período, região, cartão, status e motivo de venda.

[Dicionário dos marts](adventure_works/models/marts/_marts.yml) · [Teste de auditoria](adventure_works/tests/auditoria_vendas_brutas_2011.sql) · [Guia de execução](adventure_works/README.md)

## Resultados validados

Período de 31/05/2011 a 30/06/2014, considerando a data do pedido. Valores monetários na unidade da origem.

| Pedidos distintos | Itens de pedido | Unidades | Valor bruto | Descontos | Valor líquido |
|---:|---:|---:|---:|---:|---:|
| 31.465 | 121.317 | 274.914 | 110.373.889,31 | 527.507,91 | 109.846.381,40 |

O faturamento bruto de 2011 foi **12.646.112,16**, igual ao controle contábil fornecido no desafio. O teste compara o total anual da fato, arredondado a centavos, com esse valor fixo.

Nos pedidos classificados como **Promotion**, o produto com mais unidades foi **Water Bottle - 30 oz.**, com **546 unidades**. O motivo pertence ao pedido inteiro. Essa classificação, por si só, não demonstra que cada item recebeu desconto.

## Arquitetura

O projeto dbt começa nas tabelas Delta já ingeridas no Databricks. Das 68 tabelas disponíveis em `fea_academy.adventure_works`, 14 alimentam o modelo de vendas. A ingestão é uma etapa anterior à execução deste repositório.

| Camada | Objetos | Responsabilidade |
|---|---:|---|
| [Staging](adventure_works/models/staging/adventure_works) | 14 views | Seleção de colunas, nomes em português, tipos de dados e correções de origem |
| [Intermediate](adventure_works/models/intermediate) | 4 views | Cadastro de clientes, hierarquia de produtos, endereços e valores por item |
| [Marts](adventure_works/models/marts) | 9 tabelas | Uma fato, sete dimensões e uma ponte para consumo no BI |

O último build completo em produção executou **27 modelos e 207 testes** com sucesso. A execução é manual pelo dbt Core. Os resultados publicados ficam em `aw_prod.marts`.

## Modelo dimensional

| Modelo | Unidade de análise |
|---|---|
| `fct_vendas` | Item de pedido |
| `dim_clientes` | Cadastro de cliente |
| `dim_produtos` | Produto acabado |
| `dim_localizacao` | Endereço de entrega ou cobrança |
| `dim_calendario` | Dia do calendário |
| `dim_cartoes` | Cartão ou registro de cartão não informado |
| `dim_status` | Código de status observado |
| `dim_motivos` | Motivo de venda |
| `bridge_pedidos_motivos` | Par único de pedido e motivo |

A tabela `fct_vendas` contém uma linha por `id_item_pedido`. Um pedido pode ter vários produtos. Somar subtotais do cabeçalho após o vínculo com itens repetiria valores.

| Métrica | Cálculo no contexto dos filtros |
|---|---|
| Pedidos | `COUNT(DISTINCT id_pedido)` |
| Unidades | `SUM(quantidade)` |
| Valor negociado bruto | `SUM(valor_bruto)`, com quantidade × preço unitário |
| Descontos | `SUM(valor_desconto)`, com bruto do item × taxa de desconto |
| Valor líquido | `SUM(valor_liquido)`, sem frete ou impostos |
| Ticket médio por produto | `SUM(valor_liquido) / NULLIF(COUNT(DISTINCT id_pedido), 0)` por produto |

### Decisões para o painel

- **Clientes** — agrupar por `id_cliente` e exibir o nome da loja ou da pessoa. Há homônimos e cadastros comerciais sem compras.
- **Geografia** — usar entrega como relação principal e cobrança como alternativa. A cidade, o estado ou o país diferem em 13 pedidos. Identificar as cidades pelo conjunto cidade, estado e país.
- **Produtos** — incluir os 295 produtos acabados, inclusive 29 sem vendas. Todos os itens vendidos têm produto acabado correspondente.
- **Cartões** — preservar os 1.131 pedidos sem cartão informado com a chave -1. O número do cartão não entra nos marts.
- **Tempo** — usar a data do pedido e um calendário contínuo de 1.127 dias, inclusive dias sem vendas.
- **Motivos** — 4.482 pedidos têm mais de um motivo e 8.453 não têm motivo. Aplicar o filtro pelos pedidos distintos da ponte somente quando houver seleção. Somar as vendas após um vínculo direto com todos os motivos inflaria o bruto em 8.426.399,95.

### Reproduzir o ranking de promoção

A consulta usa o tipo `Promotion`, cujo nome observado é `On Promotion`. O filtro por conjunto de pedidos preserva a granularidade dos itens.

```sql
select
    p.id_produto,
    p.nome_produto,
    sum(v.quantidade) as unidades
from aw_prod.marts.fct_vendas as v
join aw_prod.marts.dim_produtos as p on v.id_produto = p.id_produto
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

## Qualidade e limites

Os [testes SQL](adventure_works/tests) complementam os testes de unicidade, preenchimento e integridade referencial declarados em YAML. Eles conferem a continuidade do calendário, a preservação das contagens, os subtotais por pedido e a auditoria de 2011.

A origem contém um código de país nulo para a Namíbia. O teste de origem documenta essa exceção. A staging atribui `NA` somente a esse caso e um teste específico exige uma única ocorrência corrigida. A causa do nulo na ingestão permanece desconhecida.

O dashboard interativo e o vídeo de apresentação são entregas separadas. Os números acima foram verificados no Databricks.
