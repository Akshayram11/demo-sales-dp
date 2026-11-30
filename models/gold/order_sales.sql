-- Source: design spec > Section 13 (Gold: analytics.order_sales), Section 6 (net_revenue definition)
MODEL (
  name analytics.order_sales,
  kind FULL,
  cron '@daily',
  grains [order_id],
  owner 'akshaychametmdcio',
  tags ('gold', 'orders', 'sales', 'ecommerce'),
  description 'One row per order, joined with customer and product. net_revenue = quantity x unit_price x (1 - discount_pct / 100); cancelled orders have net_revenue 0.',
  columns (
    order_id INTEGER,
    order_date TIMESTAMP,
    order_status TEXT,
    is_cancelled INTEGER,
    customer_id INTEGER,
    customer_lifetime_orders INTEGER,
    customer_segment TEXT,
    country TEXT,
    product_id INTEGER,
    product_name TEXT,
    category TEXT,
    quantity INTEGER,
    unit_price NUMERIC(10, 2),
    discount_pct INTEGER,
    net_revenue NUMERIC(12, 2)
  ),
  column_descriptions (
    order_id = 'Unique order identifier (grain)',
    order_date = 'Timestamp when the order was placed',
    order_status = 'Order status: Delivered, Shipped or Cancelled',
    is_cancelled = '1 if the order was cancelled, else 0',
    customer_id = 'Customer who placed the order',
    customer_lifetime_orders = 'Number of non-cancelled orders this customer has placed in total (same value on every row of the customer); used by repeat_customer_rate',
    customer_segment = 'Customer segment: Consumer, Corporate or Small Business',
    country = 'Customer country',
    product_id = 'Product ordered',
    product_name = 'Product name',
    category = 'Product category',
    quantity = 'Units ordered',
    unit_price = 'Price of one unit at order time',
    discount_pct = 'Discount percentage applied (0-100)',
    net_revenue = 'quantity x unit_price x (1 - discount_pct / 100); 0 for cancelled orders'
  ),
  assertions (
    unique_values(columns := (order_id)),
    not_null(columns := (order_id, order_date, customer_id, customer_lifetime_orders, product_id, customer_segment, category)),
    accepted_range(column := net_revenue, min_v := 0),
    number_of_rows(threshold := 1),
    assert_order_sales_row_count_matches_orders
  )
);

SELECT
  o.order_id::INTEGER AS order_id,
  CAST(o.order_date AS TIMESTAMP) AS order_date,
  o.order_status::TEXT AS order_status,
  (CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END)::INTEGER AS is_cancelled,
  o.customer_id::INTEGER AS customer_id,
  (SUM(CASE WHEN o.order_status = 'Cancelled' THEN 0 ELSE 1 END) OVER (PARTITION BY o.customer_id))::INTEGER AS customer_lifetime_orders,
  c.segment::TEXT AS customer_segment,
  c.country::TEXT AS country,
  o.product_id::INTEGER AS product_id,
  p.product_name::TEXT AS product_name,
  p.category::TEXT AS category,
  o.quantity::INTEGER AS quantity,
  o.unit_price::NUMERIC(10, 2) AS unit_price,
  o.discount_pct::INTEGER AS discount_pct,
  (CASE
     WHEN o.order_status = 'Cancelled' THEN 0
     ELSE ROUND((o.quantity * o.unit_price * (100 - o.discount_pct) / 100.0)::NUMERIC, 2)
   END)::NUMERIC(12, 2) AS net_revenue
FROM raw.orders AS o
INNER JOIN raw.customers AS c ON o.customer_id = c.customer_id
INNER JOIN raw.products AS p ON o.product_id = p.product_id
