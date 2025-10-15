
  create view "analytics"."analytics"."stg_items_criterios__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_items_criterios
)

select
    run_id,
    record.f105_descripcion as f105_descripcion,
    record.f106_descripcion as f106_descripcion,
    record.f120_descripcion as f120_descripcion,
    record.f120_id as f120_id,
    record.f120_id_cia as f120_id_cia,
    record.f120_referencia as f120_referencia,
    record.f120_rowid as f120_rowid,
    record.f120_ts as f120_ts,
    record.f125_id_criterio_mayor as f125_id_criterio_mayor,
    record.f125_id_plan as f125_id_plan,
    record.f125_ts as f125_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f105_descripcion text,
         f106_descripcion text,
         f120_descripcion text,
         f120_id text,
         f120_id_cia text,
         f120_referencia text,
         f120_rowid text,
         f120_ts text,
         f125_id_criterio_mayor text,
         f125_id_plan text,
         f125_ts text
     )
  );