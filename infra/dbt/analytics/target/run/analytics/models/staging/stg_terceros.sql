
  create view "analytics"."analytics"."stg_terceros__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_terceros
)

select
    run_id,
    record.f200_id_cia::int as company_id,
    record.f200_id as third_party_id,
    coalesce(record.f200_razon_social, trim(concat(record.f200_apellido1, ' ', record.f200_apellido2, ' ', record.f200_nombres))) as third_party_name,
    record.f200_nit as nit,
    record.f200_id_tipo_ident as id_type,
    record.f200_ind_cliente::int as is_customer,
    record.f200_ind_proveedor::int as is_supplier,
    record.f200_ind_empleado::int as is_employee,
    record.f200_ind_estado::int as status_flag,
    record.f200_ts as updated_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f200_id_cia int,
         f200_id text,
         f200_razon_social text,
         f200_apellido1 text,
         f200_apellido2 text,
         f200_nombres text,
         f200_nit text,
         f200_id_tipo_ident text,
         f200_ind_cliente int,
         f200_ind_proveedor int,
         f200_ind_empleado int,
         f200_ind_estado int,
         f200_ts text
     )
  );