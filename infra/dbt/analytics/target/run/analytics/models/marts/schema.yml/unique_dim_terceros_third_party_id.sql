select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    third_party_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."dim_terceros"
where third_party_id is not null
group by third_party_id
having count(*) > 1



      
    ) dbt_internal_test