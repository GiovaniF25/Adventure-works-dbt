select min(data) as inicio, max(data) as fim, count(*) as dias
from {{ ref('dim_calendario') }}
having count(*) = 0 or count(*) <> datediff(max(data), min(data)) + 1
