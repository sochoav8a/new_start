
  create view "analytics"."analytics"."stg_lista_precio__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_lista_precio
)

select
    run_id,
    record.f112_descripcion as f112_descripcion,
    record.f112_id as f112_id,
    record.f112_id_cia as f112_id_cia,
    record.f112_id_moneda as f112_id_moneda,
    record.f112_ind_estado as f112_ind_estado,
    record.f112_ind_impuesto as f112_ind_impuesto,
    record.f112_ind_tipo_lista as f112_ind_tipo_lista,
    record.f112_precision_base as f112_precision_base,
    record.f112_ts as f112_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f112_descripcion text,
         f112_id text,
         f112_id_cia text,
         f112_id_moneda text,
         f112_ind_estado text,
         f112_ind_impuesto text,
         f112_ind_tipo_lista text,
         f112_precision_base text,
         f112_ts text
     )
  );