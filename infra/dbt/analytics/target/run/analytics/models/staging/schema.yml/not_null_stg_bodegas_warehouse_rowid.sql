select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select warehouse_rowid
from "analytics"."analytics"."stg_bodegas"
where warehouse_rowid is null



      
    ) dbt_internal_test