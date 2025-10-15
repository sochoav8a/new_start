
  create view "analytics"."analytics"."stg_items_precio__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_items_precio
)

select
    run_id,
    record.f120_descripcion as f120_descripcion,
    record.f120_id as f120_id,
    record.f120_id_cia as f120_id_cia,
    record.f120_referencia as f120_referencia,
    record.f120_rowid as f120_rowid,
    record.f120_ts as f120_ts,
    record.f126_fecha_activacion as f126_fecha_activacion,
    record.f126_fecha_inactivacion as f126_fecha_inactivacion,
    record.f126_fecha_ts_actualizacion as f126_fecha_ts_actualizacion,
    record.f126_fecha_ts_creacion as f126_fecha_ts_creacion,
    record.f126_id_cia as f126_id_cia,
    record.f126_id_lista_precio as f126_id_lista_precio,
    record.f126_id_unidad_medida as f126_id_unidad_medida,
    record.f126_ind_tipo_precio as f126_ind_tipo_precio,
    record.f126_precio as f126_precio,
    record.f126_precio_maximo as f126_precio_maximo,
    record.f126_precio_minimo as f126_precio_minimo,
    record.f126_precio_sugerido as f126_precio_sugerido,
    record.f126_rowid as f126_rowid
from source,
     lateral jsonb_to_record(payload) as record(
         f120_descripcion text,
         f120_id text,
         f120_id_cia text,
         f120_referencia text,
         f120_rowid text,
         f120_ts text,
         f126_fecha_activacion text,
         f126_fecha_inactivacion text,
         f126_fecha_ts_actualizacion text,
         f126_fecha_ts_creacion text,
         f126_id_cia text,
         f126_id_lista_precio text,
         f126_id_unidad_medida text,
         f126_ind_tipo_precio text,
         f126_precio text,
         f126_precio_maximo text,
         f126_precio_minimo text,
         f126_precio_sugerido text,
         f126_rowid text
     )
  );