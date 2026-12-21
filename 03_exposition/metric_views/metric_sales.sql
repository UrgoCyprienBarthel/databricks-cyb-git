-- Unity Catalog metric view: sales KPIs (revenue, units, orders, average order value).
-- Consumed by the sales_stock_overview dashboard and reusable by any dashboard,
-- Genie space or SQL consumer.
-- Replace the catalog prefix (dev) when deploying to another environment.

CREATE VIEW dev.sales_gold.metric_sales
WITH METRICS
LANGUAGE YAML
AS $$
  version: 1.1
  source: dev.sales_gold.v_sales
  comment: Sales KPIs (revenue, units, orders, average order value) exposed on the gold layer for reuse across dashboards, Genie and queries.
  dimensions:
    - name: sale_date
      expr: sale_date
    - name: category
      expr: category
    - name: brand
      expr: brand
    - name: channel
      expr: channel
    - name: city
      expr: city
    - name: country_name
      expr: country_name
    - name: market
      expr: market
    - name: product_name
      expr: product_name
  measures:
    - name: Revenue
      expr: SUM(net_amount)
      format:
        type: currency
        currency_code: EUR
        decimal_places:
          type: exact
          places: 2
      synonyms:
        - turnover
        - sales
    - name: Units
      expr: SUM(quantity)
    - name: Orders
      expr: COUNT(DISTINCT sale_id)
    - name: AvgOrderValue
      expr: MEASURE(`Revenue`) / MEASURE(`Orders`)
      format:
        type: currency
        currency_code: EUR
        decimal_places:
          type: exact
          places: 2
$$;