
  
    

  create  table "analytics"."analytics"."agg_cxc_aging__dbt_tmp"
  
  
    as
  
  (
    

with latest_run as (
    select max(run_id) as run_id
    from "analytics"."analytics"."fact_cxc"
),

cxc_with_aging as (
    select
        c.*,
        current_date - c.due_date::date as days_overdue,
        case
            when c.due_date::date >= current_date then 'VIGENTE'
            when current_date - c.due_date::date <= 30 then '1-30_DIAS'
            when current_date - c.due_date::date <= 60 then '31-60_DIAS'
            when current_date - c.due_date::date <= 90 then '61-90_DIAS'
            when current_date - c.due_date::date <= 120 then '91-120_DIAS'
            else 'MAS_120_DIAS'
        end as aging_bucket
    from "analytics"."analytics"."fact_cxc" c
    inner join latest_run lr on c.run_id = lr.run_id
    where c.balance > 0
)

select
    company_id,
    company_name,
    third_party_id,
    third_party_name,
    aging_bucket,
    count(*) as document_count,
    sum(balance) as total_balance,
    avg(balance) as avg_balance,
    max(balance) as max_balance,
    min(days_overdue) as min_days_overdue,
    max(days_overdue) as max_days_overdue,
    avg(days_overdue) as avg_days_overdue
from cxc_with_aging
group by 1, 2, 3, 4, 5
  );
  