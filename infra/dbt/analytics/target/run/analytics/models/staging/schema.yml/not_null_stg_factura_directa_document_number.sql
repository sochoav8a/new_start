select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select document_number
from "analytics"."analytics"."stg_factura_directa"
where document_number is null



      
    ) dbt_internal_test