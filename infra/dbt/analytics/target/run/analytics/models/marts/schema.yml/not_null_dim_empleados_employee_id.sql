select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select employee_id
from "analytics"."analytics"."dim_empleados"
where employee_id is null



      
    ) dbt_internal_test