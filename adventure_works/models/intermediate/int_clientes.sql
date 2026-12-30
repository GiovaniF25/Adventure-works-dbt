with pessoas as (
    select
        id_pessoa,
        tipo_pessoa,
        nullif(trim(concat_ws(' ', primeiro_nome, nome_meio, sobrenome)), '') as nome_pessoa
    from {{ ref('stg_aw__pessoas') }}
)

select
    c.id_cliente,
    c.id_pessoa,
    c.id_loja,
    c.id_territorio,
    p.tipo_pessoa,
    p.nome_pessoa,
    l.nome_loja,
    case when c.id_loja is not null then 'Loja' else 'Individual' end as tipo_cliente,
    case when c.id_loja is not null then l.nome_loja else p.nome_pessoa end as nome_cliente,
    case when c.id_loja is not null then p.nome_pessoa end as nome_contato
from {{ ref('stg_aw__clientes') }} as c
left join pessoas as p on c.id_pessoa = p.id_pessoa
left join {{ ref('stg_aw__lojas') }} as l on c.id_loja = l.id_loja
