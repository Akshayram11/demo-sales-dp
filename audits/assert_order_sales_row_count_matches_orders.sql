-- Source: design spec > Section 15 (custom audit; enforces join/grain assumptions in Section 11)
-- Fails (returns a row) when the gold model lost or duplicated orders relative to raw.orders.
AUDIT (name assert_order_sales_row_count_matches_orders);
SELECT
  gold.n AS gold_rows,
  src.n AS source_rows
FROM (SELECT COUNT(*) AS n FROM @this_model) AS gold
CROSS JOIN (SELECT COUNT(*) AS n FROM raw.orders) AS src
WHERE gold.n <> src.n;
