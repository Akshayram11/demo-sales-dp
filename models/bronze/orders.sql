-- Source: design spec > Section 13 (Bronze: raw.orders)
MODEL (
  name raw.orders,
  kind SEED (
    path '../../seeds/orders.csv'
  ),
  columns (
    order_id INTEGER,
    customer_id INTEGER,
    product_id INTEGER,
    order_date TIMESTAMP,
    quantity INTEGER,
    unit_price NUMERIC(10, 2),
    discount_pct INTEGER,
    order_status TEXT
  ),
  column_descriptions (
    order_id = 'Unique order identifier',
    customer_id = 'Customer who placed the order (raw.customers)',
    product_id = 'Product ordered (raw.products)',
    order_date = 'Timestamp when the order was placed',
    quantity = 'Units ordered',
    unit_price = 'Price of one unit at order time',
    discount_pct = 'Discount percentage applied to the order line (0-100)',
    order_status = 'Order status: Delivered, Shipped or Cancelled'
  ),
  grains [order_id],
  owner 'akshaychametmdcio',
  tags ('bronze', 'seed', 'orders', 'synthetic'),
  description 'Synthetic orders (one product line per order), loaded from seeds/orders.csv.',
  assertions (
    unique_values(columns := (order_id)),
    not_null(columns := (order_id, customer_id, product_id, order_date, quantity, unit_price, discount_pct, order_status)),
    accepted_values(column := order_status, is_in := ('Delivered', 'Shipped', 'Cancelled')),
    accepted_range(column := quantity, min_v := 1),
    accepted_range(column := discount_pct, min_v := 0, max_v := 100)
  )
);
