
    
    

select
    row_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."fact_movtos_contables"
where row_id is not null
group by row_id
having count(*) > 1


