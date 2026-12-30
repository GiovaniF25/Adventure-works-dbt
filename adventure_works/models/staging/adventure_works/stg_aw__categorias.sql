with fonte as (

    select *
    from {{ source('aw', 'production_productcategory') }}

),

renomeado as (

    select
        productcategoryid as id_categoria,
        trim(name) as nome_categoria
    from fonte

)

select *
from renomeado
