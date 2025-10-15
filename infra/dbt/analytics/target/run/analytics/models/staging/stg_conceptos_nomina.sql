
  create view "analytics"."analytics"."stg_conceptos_nomina__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_conceptos_nomina
)

select
    run_id,
    record.c0501_abreviatura as c0501_abreviatura,
    record.c0501_descripcion as c0501_descripcion,
    record.c0501_fecha_actualizacion as c0501_fecha_actualizacion,
    record.c0501_fecha_creacion as c0501_fecha_creacion,
    record.c0501_id as c0501_id,
    record.c0501_rowid as c0501_rowid
from source,
     lateral jsonb_to_record(payload) as record(
         c0501_abreviatura text,
         c0501_descripcion text,
         c0501_fecha_actualizacion text,
         c0501_fecha_creacion text,
         c0501_id text,
         c0501_rowid text
     )
  );