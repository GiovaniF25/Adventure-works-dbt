with fonte as (

    select *
    from {{ source('aw', 'production_productsubcategory') }}

),

renomeado as (

    select
        productsubcategoryid as id_subcategoria,
        productcategoryid as id_categoria,
        trim(name) as nome_subcategoria
    from fonte

)

select *
from renomeado
