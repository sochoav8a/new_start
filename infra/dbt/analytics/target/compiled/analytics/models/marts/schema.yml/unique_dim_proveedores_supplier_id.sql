
    
    

select
    supplier_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."dim_proveedores"
where supplier_id is not null
group by supplier_id
having count(*) > 1


