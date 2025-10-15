
  create view "analytics"."analytics"."stg_conceptos__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_conceptos
)

select
    run_id,
    record.f145_descripcion as f145_descripcion,
    record.f145_id as f145_id,
    record.f145_ind_naturaleza as f145_ind_naturaleza
from source,
     lateral jsonb_to_record(payload) as record(
         f145_descripcion text,
         f145_id text,
         f145_ind_naturaleza text
     )
  );