
  create view "analytics"."analytics"."stg_items_extensiones__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_items_extensiones
)

select
    run_id,
    record.f120_descripcion as f120_descripcion,
    record.f120_id as f120_id,
    record.f120_id_cia as f120_id_cia,
    record.f120_referencia as f120_referencia,
    record.f120_rowid as f120_rowid,
    record.f120_ts as f120_ts,
    record.f121_fecha_actualizacion as f121_fecha_actualizacion,
    record.f121_fecha_creacion as f121_fecha_creacion,
    record.f121_fecha_inactivacion as f121_fecha_inactivacion,
    record.f121_id_barras_principal as f121_id_barras_principal,
    record.f121_id_ext1_detalle as f121_id_ext1_detalle,
    record.f121_id_ext2_detalle as f121_id_ext2_detalle,
    record.f121_id_extension1 as f121_id_extension1,
    record.f121_id_extension2 as f121_id_extension2,
    record.f121_id_plan_kit as f121_id_plan_kit,
    record.f121_id_unidad_validacion_kit as f121_id_unidad_validacion_kit,
    record.f121_ind_estado as f121_ind_estado,
    record.f121_notas as f121_notas,
    record.f121_porc_max_exceso_kit as f121_porc_max_exceso_kit,
    record.f121_porc_min_exceso_kit as f121_porc_min_exceso_kit,
    record.f121_ts as f121_ts,
    record.f121_usuario_actualizacion as f121_usuario_actualizacion,
    record.f121_usuario_creacion as f121_usuario_creacion,
    record.f121_usuario_inactivacion as f121_usuario_inactivacion
from source,
     lateral jsonb_to_record(payload) as record(
         f120_descripcion text,
         f120_id text,
         f120_id_cia text,
         f120_referencia text,
         f120_rowid text,
         f120_ts text,
         f121_fecha_actualizacion text,
         f121_fecha_creacion text,
         f121_fecha_inactivacion text,
         f121_id_barras_principal text,
         f121_id_ext1_detalle text,
         f121_id_ext2_detalle text,
         f121_id_extension1 text,
         f121_id_extension2 text,
         f121_id_plan_kit text,
         f121_id_unidad_validacion_kit text,
         f121_ind_estado text,
         f121_notas text,
         f121_porc_max_exceso_kit text,
         f121_porc_min_exceso_kit text,
         f121_ts text,
         f121_usuario_actualizacion text,
         f121_usuario_creacion text,
         f121_usuario_inactivacion text
     )
  );