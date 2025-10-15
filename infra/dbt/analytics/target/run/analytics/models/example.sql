
  create view "analytics"."analytics"."example__dbt_tmp"
    
    
  as (
    with source_data as (
    select 1 as example_field
)

select *
from source_data
  );