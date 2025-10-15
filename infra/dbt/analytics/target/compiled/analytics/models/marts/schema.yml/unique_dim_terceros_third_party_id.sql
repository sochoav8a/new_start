
    
    

select
    third_party_id as unique_field,
    count(*) as n_records

from "analytics"."analytics"."dim_terceros"
where third_party_id is not null
group by third_party_id
having count(*) > 1


