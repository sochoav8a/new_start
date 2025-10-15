select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select note_number
from "analytics"."analytics"."stg_ventas_notas"
where note_number is null



      
    ) dbt_internal_test