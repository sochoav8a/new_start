
  create view "analytics"."analytics"."dim_clientes__dbt_tmp"
    
    
  as (
    with terceros_clientes as (
    select
        *,
        row_number() over (partition by third_party_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_terceros"
    where is_customer = 1
)

select
    third_party_id as customer_id,
    company_id,
    third_party_name as customer_name,
    nit,
    id_type,
    status_flag,
    updated_ts
from terceros_clientes
where rn = 1
  );