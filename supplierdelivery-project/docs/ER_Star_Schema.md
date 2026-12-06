# Star-Schema & ER Architecture

```
+-----------------------+          +-----------------------------------+          +-----------------------+
|     dim_supplier      |          |       fact_purchase_orders        |          |       dim_date        |
+-----------------------+          +-----------------------------------+          +-----------------------+
| PK supplier_id        |<---+     | PK order_id                       |     +--->| PK date_key           |
|    supplier_name      |    +-----| FK supplier_id                    |     |    |    year_num           |
|    city               |          | FK order_date                     |-----+    |    quarter_num        |
|    tier               |          |    expected_delivery_date         |          |    month_num          |
+-----------------------+          |    actual_delivery_date           |          |    month_name         |
                                   |    ordered_qty                    |          |    day_of_week        |
                                   |    delivered_qty                  |          +-----------------------+
                                   |    order_amount_inr               |
                                   |    delivery_status                |
                                   |    late_days                      |
                                   |    is_on_time                     |
                                   |    is_in_full                     |
                                   |    is_otif                        |
                                   |    shipment_category              |
                                   +-----------------------------------+
```

## Relationships
* `dim_supplier (1)` ---> `fact_purchase_orders (Many)` on `supplier_id`
* `dim_date (1)` ---> `fact_purchase_orders (Many)` on `date_key = order_date`
