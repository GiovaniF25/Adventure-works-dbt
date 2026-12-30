select count(*) as linhas
from {{ ref('stg_aw__paises') }}
where nome_pais = 'Namibia'
having count(*) <> 1 or count_if(codigo_pais = 'NA') <> 1
