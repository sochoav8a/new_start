
  create view "analytics"."analytics"."stg_items_unidades_medida__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_items_unidades_medida
)

select
    run_id,
    record.f120_descripcion as f120_descripcion,
    record.f120_id as f120_id,
    record.f120_id_cia as f120_id_cia,
    record.f120_referencia as f120_referencia,
    record.f120_rowid as f120_rowid,
    record.f120_ts as f120_ts,
    record.f122_factor as f122_factor,
    record.f122_id_unidad as f122_id_unidad,
    record.f122_peso as f122_peso,
    record.f122_volumen as f122_volumen
from source,
     lateral jsonb_to_record(payload) as record(
         f120_descripcion text,
         f120_id text,
         f120_id_cia text,
         f120_referencia text,
         f120_rowid text,
         f120_ts text,
         f122_factor text,
         f122_id_unidad text,
         f122_peso text,
         f122_volumen text
     )
  );