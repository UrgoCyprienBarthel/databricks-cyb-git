-- Unity Catalog metric view: stock KPIs (on-hand, reserved, inbound, line counts).
-- Consumed by the sales_stock_overview dashboard and reusable by any dashboard,
-- Genie space or SQL consumer.
-- Replace the catalog prefix (dev) when deploying to another environment.

CREATE VIEW dev.sales_gold.metric_stock
WITH METRICS
LANGUAGE YAML
AS $$
  version: 1.1
  source: dev.sales_gold.v_stock
  comment: Stock KPIs (on-hand, reserved, inbound quantities and line counts) at the latest snapshot per product x warehouse, exposed on the gold layer.
  dimensions:
    - name: warehouse_id
      expr: warehouse_id
    - name: stock_status
      expr: stock_status
    - name: category
      expr: category
    - name: product_name
      expr: product_name
  measures:
    - name: OnHand
      expr: SUM(quantity_on_hand)
    - name: Reserved
      expr: SUM(quantity_reserved)
    - name: Inbound
      expr: SUM(quantity_inbound)
    - name: Lines
      expr: COUNT(*)
$$;