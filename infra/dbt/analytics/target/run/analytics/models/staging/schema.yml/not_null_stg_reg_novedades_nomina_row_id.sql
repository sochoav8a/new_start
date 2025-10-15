select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select row_id
from "analytics"."analytics"."stg_reg_novedades_nomina"
where row_id is null



      
    ) dbt_internal_test