-- Source: design spec > Section 13 (Bronze: raw.products)
MODEL (
  name raw.products,
  kind SEED (
    path '../../seeds/products.csv'
  ),
  columns (
    product_id INTEGER,
    product_name TEXT,
    category TEXT,
    list_price NUMERIC(10, 2)
  ),
  column_descriptions (
    product_id = 'Unique product identifier',
    product_name = 'Product name',
    category = 'Product category: Electronics, Home, Fashion, Sports or Books',
    list_price = 'List price of one unit (synthetic)'
  ),
  grains [product_id],
  owner 'akshaychametmdcio',
  tags ('bronze', 'seed', 'products', 'synthetic'),
  description 'Synthetic product catalogue (one row per product), loaded from seeds/products.csv.',
  assertions (
    unique_values(columns := (product_id)),
    not_null(columns := (product_id, product_name, category, list_price)),
    accepted_range(column := list_price, min_v := 0)
  )
);
