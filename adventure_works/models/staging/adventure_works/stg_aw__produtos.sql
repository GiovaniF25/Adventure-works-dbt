with fonte as (

    select *
    from {{ source('aw', 'production_product') }}

),

renomeado as (

    select
        productid as id_produto,
        cast(productsubcategoryid as bigint) as id_subcategoria,
        trim(productnumber) as codigo_produto,
        trim(name) as nome_produto,
        finishedgoodsflag as produto_acabado,
        trim(color) as cor,
        trim(size) as tamanho,
        cast(listprice as decimal(19, 4)) as preco_lista,
        cast(standardcost as decimal(19, 4)) as custo_padrao
    from fonte

)

select *
from renomeado
