
  create view "analytics"."analytics"."stg_cxp_general__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_cxp_general
)

select
    run_id,
    record.f200_id as f200_id,
    record.f202_id_sucursal as f202_id_sucursal,
    record.f253_id as f253_id,
    record.f253_ind_sa as f253_ind_sa,
    record.f350_id_periodo as f350_id_periodo,
    record.f353_consec_docto_cruce as f353_consec_docto_cruce,
    record.f353_fecha as f353_fecha,
    record.f353_fecha_cancelacion as f353_fecha_cancelacion,
    record.f353_fecha_dscto_pp as f353_fecha_dscto_pp,
    record.f353_fecha_vcto as f353_fecha_vcto,
    record.f353_id_cia as f353_id_cia,
    record.f353_id_co_cruce as f353_id_co_cruce,
    record.f353_id_tipo_docto_cruce as f353_id_tipo_docto_cruce,
    record.f353_id_un_cruce as f353_id_un_cruce,
    record.f353_notas as f353_notas,
    record.f353_nro_cuota_cruce as f353_nro_cuota_cruce,
    record.f353_rowid as f353_rowid,
    record.f353_total_cr as f353_total_cr,
    record.f353_total_db as f353_total_db
from source,
     lateral jsonb_to_record(payload) as record(
         f200_id text,
         f202_id_sucursal text,
         f253_id text,
         f253_ind_sa text,
         f350_id_periodo text,
         f353_consec_docto_cruce text,
         f353_fecha text,
         f353_fecha_cancelacion text,
         f353_fecha_dscto_pp text,
         f353_fecha_vcto text,
         f353_id_cia text,
         f353_id_co_cruce text,
         f353_id_tipo_docto_cruce text,
         f353_id_un_cruce text,
         f353_notas text,
         f353_nro_cuota_cruce text,
         f353_rowid text,
         f353_total_cr text,
         f353_total_db text
     )
  );