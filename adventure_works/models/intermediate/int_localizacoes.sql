select
    e.id_endereco,
    e.cidade,
    e.id_estado,
    s.sigla_estado,
    s.nome_estado,
    s.codigo_pais,
    p.nome_pais
from {{ ref('stg_aw__enderecos') }} as e
left join {{ ref('stg_aw__estados') }} as s on e.id_estado = s.id_estado
left join {{ ref('stg_aw__paises') }} as p on s.codigo_pais = p.codigo_pais
