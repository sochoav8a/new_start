
  create view "analytics"."analytics"."fact_cxp__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (
            partition by f353_rowid
            order by run_id desc
        ) as rn
    from "analytics"."analytics"."stg_cxp_general"
)

select
    r.run_id,
    r.f353_rowid::int as row_id,
    r.f353_id_cia::int as company_id,
    c.company_name,
    r.f200_id as third_party_id,
    t.third_party_name,
    r.f353_id_tipo_docto_cruce as document_type,
    r.f353_consec_docto_cruce::int as document_number,
    r.f353_fecha::timestamp as document_date,
    r.f353_fecha_vcto::timestamp as due_date,
    r.f353_fecha_cancelacion::timestamp as cancellation_date,
    r.f353_total_db::numeric as total_debit,
    r.f353_total_cr::numeric as total_credit,
    coalesce(r.f353_total_cr::numeric, 0) - coalesce(r.f353_total_db::numeric, 0) as balance,
    r.f353_notas as notes,
    r.f353_id_un_cruce as business_unit,
    r.f350_id_periodo as accounting_period
from ranked r
left join "analytics"."analytics"."stg_companias" c on r.f353_id_cia::int = c.company_id
left join "analytics"."analytics"."dim_terceros" t on r.f200_id = t.third_party_id
where r.rn = 1
  );