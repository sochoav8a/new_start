select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    cost_center_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."dim_centros_costo"
where cost_center_id is not null
group by cost_center_id
having count(*) > 1



      
    ) dbt_internal_test