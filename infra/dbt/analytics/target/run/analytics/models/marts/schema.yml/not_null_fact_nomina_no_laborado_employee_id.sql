select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select employee_id
from "analytics"."analytics"."fact_nomina_no_laborado"
where employee_id is null



      
    ) dbt_internal_test