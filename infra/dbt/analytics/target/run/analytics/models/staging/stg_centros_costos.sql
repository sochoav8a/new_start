
  create view "analytics"."analytics"."stg_centros_costos__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_centros_costos
)

select
    run_id,
    record.f284_id_cia::int as company_id,
    record.f284_id as cost_center_id,
    record.f284_descripcion as cost_center_name,
    record.f284_id_co as co_id,
    record.f284_responsable as responsible,
    record.f284_ind_estado::int as status_flag,
    record.f284_id_ccosto_mayor as parent_cost_center,
    record.f284_id_grupo_ccosto as cost_center_group,
    record.f284_id_un as business_unit,
    record.f284_ts as updated_ts
from source,
     lateral jsonb_to_record(payload) as record(
         f284_id_cia int,
         f284_id text,
         f284_descripcion text,
         f284_id_co text,
         f284_responsable text,
         f284_ind_estado int,
         f284_id_ccosto_mayor text,
         f284_id_grupo_ccosto text,
         f284_id_un text,
         f284_ts text
     )
  );