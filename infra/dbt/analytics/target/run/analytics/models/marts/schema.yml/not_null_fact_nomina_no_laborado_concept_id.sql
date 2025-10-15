select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select concept_id
from "analytics"."analytics"."fact_nomina_no_laborado"
where concept_id is null



      
    ) dbt_internal_test