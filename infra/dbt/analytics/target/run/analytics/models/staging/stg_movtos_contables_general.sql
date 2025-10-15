
  create view "analytics"."analytics"."stg_movtos_contables_general__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_movtos_contables_general
)

select
    run_id,
    record.f200_apellido1 as f200_apellido1,
    record.f200_apellido2 as f200_apellido2,
    record.f200_dv_nit as f200_dv_nit,
    record.f200_fecha_nacimiento as f200_fecha_nacimiento,
    record.f200_id as f200_id,
    record.f200_id_cia as f200_id_cia,
    record.f200_id_ciiu as f200_id_ciiu,
    record.f200_id_tipo_ident as f200_id_tipo_ident,
    record.f200_ind_accionista as f200_ind_accionista,
    record.f200_ind_cliente as f200_ind_cliente,
    record.f200_ind_empleado as f200_ind_empleado,
    record.f200_ind_estado as f200_ind_estado,
    record.f200_ind_interno as f200_ind_interno,
    record.f200_ind_no_domiciliado as f200_ind_no_domiciliado,
    record.f200_ind_otros as f200_ind_otros,
    record.f200_ind_proveedor as f200_ind_proveedor,
    record.f200_ind_tipo_tercero as f200_ind_tipo_tercero,
    record.f200_nit as f200_nit,
    record.f200_nombre_est as f200_nombre_est,
    record.f200_nombres as f200_nombres,
    record.f200_razon_social as f200_razon_social,
    record.f200_rowid as f200_rowid,
    record.f200_ts as f200_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f200_apellido1 text,
         f200_apellido2 text,
         f200_dv_nit text,
         f200_fecha_nacimiento text,
         f200_id text,
         f200_id_cia text,
         f200_id_ciiu text,
         f200_id_tipo_ident text,
         f200_ind_accionista text,
         f200_ind_cliente text,
         f200_ind_empleado text,
         f200_ind_estado text,
         f200_ind_interno text,
         f200_ind_no_domiciliado text,
         f200_ind_otros text,
         f200_ind_proveedor text,
         f200_ind_tipo_tercero text,
         f200_nit text,
         f200_nombre_est text,
         f200_nombres text,
         f200_razon_social text,
         f200_rowid text,
         f200_ts text
     )
  );