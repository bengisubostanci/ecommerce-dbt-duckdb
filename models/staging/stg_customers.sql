with source as (
    select * from {{ source('raw_ecommerce', 'raw_customers') }}
)

select
    cast(customer_id as integer) as customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    lower(trim(email)) as email,
    trim(city) as city,
    cast(created_at as date) as customer_created_at
from source