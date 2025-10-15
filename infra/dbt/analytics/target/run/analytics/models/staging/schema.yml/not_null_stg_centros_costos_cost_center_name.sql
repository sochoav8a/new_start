select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select cost_center_name
from "analytics"."analytics"."stg_centros_costos"
where cost_center_name is null



      
    ) dbt_internal_test