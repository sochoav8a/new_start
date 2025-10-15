select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select third_party_id
from "analytics"."analytics"."stg_terceros"
where third_party_id is null



      
    ) dbt_internal_test