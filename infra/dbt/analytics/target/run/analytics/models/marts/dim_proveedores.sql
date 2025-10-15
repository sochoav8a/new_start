
  create view "analytics"."analytics"."dim_proveedores__dbt_tmp"
    
    
  as (
    with terceros_proveedores as (
    select
        *,
        row_number() over (partition by third_party_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_terceros"
    where is_supplier = 1
)

select
    third_party_id as supplier_id,
    company_id,
    third_party_name as supplier_name,
    nit,
    id_type,
    status_flag,
    updated_ts
from terceros_proveedores
where rn = 1
  );