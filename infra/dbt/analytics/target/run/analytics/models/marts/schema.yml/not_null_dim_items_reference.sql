select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select reference
from "analytics"."analytics"."dim_items"
where reference is null



      
    ) dbt_internal_test