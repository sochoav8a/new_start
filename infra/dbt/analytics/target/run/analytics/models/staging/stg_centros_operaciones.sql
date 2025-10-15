
  create view "analytics"."analytics"."stg_centros_operaciones__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_centros_operaciones
)

select
    run_id,
    record.c0501_descripcion as c0501_descripcion,
    record.c0501_id as c0501_id,
    record.c0550_id as c0550_id,
    record.c0550_ind_estado as c0550_ind_estado,
    record.c0610_consec_tnl as c0610_consec_tnl,
    record.c0610_dias as c0610_dias,
    record.c0610_fecha_final as c0610_fecha_final,
    record.c0610_fecha_inicial as c0610_fecha_inicial,
    record.c0610_id_cia as c0610_id_cia,
    record.c0610_ind_estado as c0610_ind_estado,
    record.c0610_ind_prorroga as c0610_ind_prorroga,
    record.f200_id as f200_id,
    record.f200_razon_social as f200_razon_social
from source,
     lateral jsonb_to_record(payload) as record(
         c0501_descripcion text,
         c0501_id text,
         c0550_id text,
         c0550_ind_estado text,
         c0610_consec_tnl text,
         c0610_dias text,
         c0610_fecha_final text,
         c0610_fecha_inicial text,
         c0610_id_cia text,
         c0610_ind_estado text,
         c0610_ind_prorroga text,
         f200_id text,
         f200_razon_social text
     )
  );