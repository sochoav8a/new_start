
  
    

  create  table "analytics"."analytics"."agg_ventas_diarias__dbt_tmp"
  
  
    as
  
  (
    

select
    date_trunc('day', document_date) as sale_date,
    company_id,
    customer_id,
    sale_type,
    currency,
    count(distinct document_number) as order_count,
    count(*) as line_count,
    sum(quantity) as total_quantity,
    sum(gross_amount) as total_gross_amount,
    sum(discount_value) as total_discount,
    sum(net_amount) as total_net_amount,
    sum(tax_value) as total_tax,
    sum(total_amount) as total_amount,
    avg(total_amount) as avg_order_value,
    max(total_amount) as max_order_value,
    min(total_amount) as min_order_value
from "analytics"."analytics"."fact_ventas"
where document_date is not null
group by 1, 2, 3, 4, 5
  );
  