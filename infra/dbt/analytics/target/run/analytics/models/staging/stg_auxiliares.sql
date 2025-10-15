
  create view "analytics"."analytics"."stg_auxiliares__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_auxiliares
)

select
    run_id,
    record.f253_descripcion as f253_descripcion,
    record.f253_id as f253_id,
    record.f253_id_cia as f253_id_cia,
    record.f253_ind_estado as f253_ind_estado,
    record.f253_rowid as f253_rowid,
    record.f253_ts as f253_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f253_descripcion text,
         f253_id text,
         f253_id_cia text,
         f253_ind_estado text,
         f253_rowid text,
         f253_ts text
     )
  );