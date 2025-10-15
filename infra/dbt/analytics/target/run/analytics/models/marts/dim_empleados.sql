
  create view "analytics"."analytics"."dim_empleados__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (partition by f200_id order by run_id desc) as rn
    from "analytics"."analytics"."stg_empleados_nomina"
)

select
    f200_id as employee_id,
    c0540_id_cia as company_id,
    f200_nit as identification,
    c0540_fecha_ingreso::date as hire_date,
    c0540_fecha_nacimiento::date as birth_date,
    c0540_ind_sexo as gender,
    c0540_ind_estado_civil as marital_status,
    c0540_ind_empleado as employee_flag,
    c0540_ind_declarante as tax_declarant_flag,
    c0540_id_nivel_educativo as education_level,
    c0540_usuario_actualizacion as updated_by,
    c0540_fecha_actualizacion::timestamp as updated_at
from ranked
where rn = 1
  );