
  create view "analytics"."analytics"."stg_empleados_nomina__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_empleados_nomina
)

select
    run_id,
    record.c0540_fecha_actualizacion as c0540_fecha_actualizacion,
    record.c0540_fecha_creacion as c0540_fecha_creacion,
    record.c0540_fecha_exp_identif as c0540_fecha_exp_identif,
    record.c0540_fecha_ingreso as c0540_fecha_ingreso,
    record.c0540_fecha_nacimiento as c0540_fecha_nacimiento,
    record.c0540_id_cia as c0540_id_cia,
    record.c0540_id_ciudad_exp_identif as c0540_id_ciudad_exp_identif,
    record.c0540_id_ciudad_nacimiento as c0540_id_ciudad_nacimiento,
    record.c0540_id_depto_exp_identif as c0540_id_depto_exp_identif,
    record.c0540_id_depto_nacimiento as c0540_id_depto_nacimiento,
    record.c0540_id_nivel_educativo as c0540_id_nivel_educativo,
    record.c0540_id_pais_exp_identif as c0540_id_pais_exp_identif,
    record.c0540_id_pais_nacimiento as c0540_id_pais_nacimiento,
    record.c0540_id_sucursal_cli as c0540_id_sucursal_cli,
    record.c0540_id_sucursal_prov as c0540_id_sucursal_prov,
    record.c0540_ind_declarante as c0540_ind_declarante,
    record.c0540_ind_empleado as c0540_ind_empleado,
    record.c0540_ind_estado_civil as c0540_ind_estado_civil,
    record.c0540_ind_extranjero as c0540_ind_extranjero,
    record.c0540_ind_sexo as c0540_ind_sexo,
    record.c0540_notas as c0540_notas,
    record.c0540_usuario_actualizacion as c0540_usuario_actualizacion,
    record.c0540_usuario_creacion as c0540_usuario_creacion,
    record.f200_id as f200_id,
    record.f200_nit as f200_nit,
    record.f200_rowid as f200_rowid
from source,
     lateral jsonb_to_record(payload) as record(
         c0540_fecha_actualizacion text,
         c0540_fecha_creacion text,
         c0540_fecha_exp_identif text,
         c0540_fecha_ingreso text,
         c0540_fecha_nacimiento text,
         c0540_id_cia text,
         c0540_id_ciudad_exp_identif text,
         c0540_id_ciudad_nacimiento text,
         c0540_id_depto_exp_identif text,
         c0540_id_depto_nacimiento text,
         c0540_id_nivel_educativo text,
         c0540_id_pais_exp_identif text,
         c0540_id_pais_nacimiento text,
         c0540_id_sucursal_cli text,
         c0540_id_sucursal_prov text,
         c0540_ind_declarante text,
         c0540_ind_empleado text,
         c0540_ind_estado_civil text,
         c0540_ind_extranjero text,
         c0540_ind_sexo text,
         c0540_notas text,
         c0540_usuario_actualizacion text,
         c0540_usuario_creacion text,
         f200_id text,
         f200_nit text,
         f200_rowid text
     )
  );