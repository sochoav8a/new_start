
  create view "analytics"."analytics"."stg_unidades_negocio__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_unidades_negocio
)

select
    run_id,
    record.f281_descripcion as f281_descripcion,
    record.f281_id as f281_id,
    record.f281_id_cia as f281_id_cia,
    record.f281_ind_estado as f281_ind_estado
from source,
     lateral jsonb_to_record(payload) as record(
         f281_descripcion text,
         f281_id text,
         f281_id_cia text,
         f281_ind_estado text
     )
  );