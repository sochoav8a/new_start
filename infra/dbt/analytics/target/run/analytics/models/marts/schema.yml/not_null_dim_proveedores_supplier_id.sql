select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select supplier_id
from "analytics"."analytics"."dim_proveedores"
where supplier_id is null



      
    ) dbt_internal_test