
    
    

select
    warehouse_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."dim_bodegas"
where warehouse_id is not null
group by warehouse_id
having count(*) > 1


