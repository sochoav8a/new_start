
  create view "analytics"."analytics"."stg_items_v2__dbt_tmp"
    
    
  as (
    with source as (
    select run_id, payload
    from stg.raw_items_v2
)

select
    run_id,
    record.f120_id_cia::int as company_id,
    record.f120_id::int as item_id,
    record.f120_referencia as reference,
    record.f120_descripcion as description,
    record.f120_descripcion_corta as short_description,
    record.f120_id_grupo_impositivo as tax_group,
    record.f120_id_tipo_inv_serv as item_type,
    record.f120_ind_compra::int as purchase_flag,
    record.f120_ind_venta::int as sales_flag,
    record.f120_ind_manufactura::int as manufacturing_flag,
    record.f120_id_unidad_inventario as inventory_unit,
    record.f120_usuario_actualizacion as updated_by,
    record.f120_fecha_actualizacion::timestamp as updated_at
from source,
     lateral jsonb_to_record(payload) as record(
         f120_id_cia int,
         f120_id int,
         f120_referencia text,
         f120_descripcion text,
         f120_descripcion_corta text,
         f120_id_grupo_impositivo text,
         f120_id_tipo_inv_serv text,
         f120_ind_compra int,
         f120_ind_venta int,
         f120_ind_manufactura int,
         f120_id_unidad_inventario text,
         f120_usuario_actualizacion text,
         f120_fecha_actualizacion timestamp
     )
  );