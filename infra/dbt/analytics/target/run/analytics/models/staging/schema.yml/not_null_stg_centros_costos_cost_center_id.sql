select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select cost_center_id
from "analytics"."analytics"."stg_centros_costos"
where cost_center_id is null



      
    ) dbt_internal_test