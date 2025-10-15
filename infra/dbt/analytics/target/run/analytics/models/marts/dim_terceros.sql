
  create view "analytics"."analytics"."dim_terceros__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (partition by third_party_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_terceros"
)

select
    third_party_id,
    company_id,
    third_party_name,
    nit,
    id_type,
    is_customer,
    is_supplier,
    is_employee,
    status_flag,
    updated_ts
from ranked
where rn = 1
  );