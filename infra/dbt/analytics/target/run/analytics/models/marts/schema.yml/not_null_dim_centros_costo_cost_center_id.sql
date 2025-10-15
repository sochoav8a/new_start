select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select cost_center_id
from "analytics"."analytics"."dim_centros_costo"
where cost_center_id is null



      
    ) dbt_internal_test