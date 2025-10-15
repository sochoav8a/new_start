select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select concept_id
from "analytics"."analytics"."stg_documentos_nomina"
where concept_id is null



      
    ) dbt_internal_test