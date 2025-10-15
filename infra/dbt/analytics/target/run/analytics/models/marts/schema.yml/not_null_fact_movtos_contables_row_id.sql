select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select row_id
from "analytics"."analytics"."fact_movtos_contables"
where row_id is null



      
    ) dbt_internal_test