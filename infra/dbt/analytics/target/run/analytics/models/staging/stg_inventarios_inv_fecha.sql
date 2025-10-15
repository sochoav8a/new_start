
  create view "analytics"."analytics"."stg_inventarios_inv_fecha__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_inventarios_inv_fecha
)

select
    run_id,
    record.f120_id as f120_id,
    record.f120_id_cia as f120_id_cia,
    record.f120_id_unidad_inventario as f120_id_unidad_inventario,
    record.f120_referencia as f120_referencia,
    record.f121_id_ext1_detalle as f121_id_ext1_detalle,
    record.f121_id_ext2_detalle as f121_id_ext2_detalle,
    record.f150_id as f150_id,
    record.f400_cant_comprometida_1 as f400_cant_comprometida_1,
    record.f400_cant_comprometida_2 as f400_cant_comprometida_2,
    record.f400_cant_existencia_1 as f400_cant_existencia_1,
    record.f400_cant_existencia_2 as f400_cant_existencia_2,
    record.f400_cant_pos_1 as f400_cant_pos_1,
    record.f400_cant_pos_2 as f400_cant_pos_2,
    record.f400_cant_salida_sin_conf_1 as f400_cant_salida_sin_conf_1,
    record.f400_cant_salida_sin_conf_2 as f400_cant_salida_sin_conf_2,
    record.f400_costo_prom_tot as f400_costo_prom_tot,
    record.f400_costo_prom_uni as f400_costo_prom_uni,
    record.f400_id_lote as f400_id_lote,
    record.f400_id_ubicacion_aux as f400_id_ubicacion_aux
from source,
     lateral jsonb_to_record(payload) as record(
         f120_id text,
         f120_id_cia text,
         f120_id_unidad_inventario text,
         f120_referencia text,
         f121_id_ext1_detalle text,
         f121_id_ext2_detalle text,
         f150_id text,
         f400_cant_comprometida_1 text,
         f400_cant_comprometida_2 text,
         f400_cant_existencia_1 text,
         f400_cant_existencia_2 text,
         f400_cant_pos_1 text,
         f400_cant_pos_2 text,
         f400_cant_salida_sin_conf_1 text,
         f400_cant_salida_sin_conf_2 text,
         f400_costo_prom_tot text,
         f400_costo_prom_uni text,
         f400_id_lote text,
         f400_id_ubicacion_aux text
     )
  );