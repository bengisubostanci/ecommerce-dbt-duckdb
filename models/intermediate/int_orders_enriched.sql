with orders as (
    select * from {{ ref('stg_orders') }}
),

payments as (
    select
        order_id,
        sum(amount_currency) as total_paid_amount,
        string_agg(distinct payment_method, ', ') as payment_methods
    from {{ ref('stg_payments') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_status,
    coalesce(p.total_paid_amount, 0.0) as total_paid_amount,
    p.payment_methods
from orders as o
left join payments as p
    on o.order_id = p.order_id