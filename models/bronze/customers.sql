-- Source: design spec > Section 13 (Bronze: raw.customers)
MODEL (
  name raw.customers,
  kind SEED (
    path '../../seeds/customers.csv'
  ),
  columns (
    customer_id INTEGER,
    name TEXT,
    email TEXT,
    segment TEXT,
    country TEXT,
    signup_date DATE
  ),
  column_descriptions (
    customer_id = 'Unique customer identifier',
    name = 'Customer full name (synthetic)',
    email = 'Customer email (synthetic, example.com)',
    segment = 'Customer segment: Consumer, Corporate or Small Business',
    country = 'Customer country',
    signup_date = 'Date the customer signed up'
  ),
  grains [customer_id],
  owner 'akshaychametmdcio',
  tags ('bronze', 'seed', 'customers', 'synthetic'),
  description 'Synthetic customers (one row per customer), loaded from seeds/customers.csv.',
  assertions (
    unique_values(columns := (customer_id)),
    not_null(columns := (customer_id, name, segment, country, signup_date)),
    accepted_values(column := segment, is_in := ('Consumer', 'Corporate', 'Small Business'))
  )
);
