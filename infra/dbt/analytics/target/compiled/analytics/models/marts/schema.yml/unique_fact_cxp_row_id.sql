
    
    

select
    row_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."fact_cxp"
where row_id is not null
group by row_id
having count(*) > 1


