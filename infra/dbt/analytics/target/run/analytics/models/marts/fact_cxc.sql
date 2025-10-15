
  create view "analytics"."analytics"."fact_cxc__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        *,
        row_number() over (
            partition by row_id
            order by run_id desc
        ) as rn
    from "analytics"."analytics"."stg_cxc_general"
)

select
    r.run_id,
    r.row_id,
    r.company_id,
    c.company_name,
    r.third_party_id,
    t.third_party_name,
    r.document_type,
    r.document_number,
    r.document_date,
    r.due_date,
    r.total_debit,
    r.total_credit,
    coalesce(r.total_credit, 0) - coalesce(r.total_debit, 0) as balance,
    r.notes,
    r.business_unit
from ranked r
left join "analytics"."analytics"."stg_companias" c on r.company_id = c.company_id
left join "analytics"."analytics"."dim_terceros" t on r.third_party_id = t.third_party_id
where r.rn = 1
  );