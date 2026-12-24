with customers as (
    select * from {{ ref('stg_customers') }}
),

order_stats as (
    select
        customer_id,
        count(order_id) as total_orders,
        sum(net_revenue) as lifetime_net_revenue,
        max(order_date) as last_order_date
    from {{ ref('fct_orders') }}
    group by customer_id
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.city,
    c.customer_created_at,
    coalesce(s.total_orders, 0) as total_orders,
    coalesce(s.lifetime_net_revenue, 0.0) as lifetime_net_revenue,
    s.last_order_date
from customers as c
left join order_stats as s
    on c.customer_id = s.customer_id