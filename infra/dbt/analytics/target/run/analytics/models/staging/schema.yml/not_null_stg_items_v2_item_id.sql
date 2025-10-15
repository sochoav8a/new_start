select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select item_id
from "analytics"."analytics"."stg_items_v2"
where item_id is null



      
    ) dbt_internal_test