
  create view "analytics"."analytics"."stg_bodegas__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_bodegas
)

select
    run_id,
    record.f150_rowid::int as warehouse_rowid,
    record.f150_id_cia::int as company_id,
    record.f150_id as warehouse_id,
    record.f150_descripcion as warehouse_name,
    record.f150_descripcion_corta as warehouse_name_short,
    record.f150_id_co as company_center,
    record.f150_id_instalacion as facility_id,
    record.f150_ind_estado::int as status_flag,
    record.f150_ind_cntrl_existencia::int as inventory_control_flag,
    record.f150_ind_multi_ubicacion::int as multi_location_flag,
    record.f150_ind_lotes::int as lots_flag,
    record.f150_ts as updated_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f150_rowid int,
         f150_id_cia int,
         f150_id text,
         f150_descripcion text,
         f150_descripcion_corta text,
         f150_id_co text,
         f150_id_instalacion text,
         f150_ind_estado int,
         f150_ind_cntrl_existencia int,
         f150_ind_multi_ubicacion int,
         f150_ind_lotes int,
         f150_ts text
     )
  );