# Data Dictionary

| Table | Grain | Important columns |
|---|---|---|
| `categories` | One row per product category | `category_id` (PK), `category_name` |
| `customers` | One row per customer | `customer_id` (PK), `email`, `city`, `state`, `signup_date`, `customer_segment` |
| `products` | One row per product | `product_id` (PK), `category_id` (FK), `unit_cost`, `list_price`, `product_status` |
| `orders` | One row per order | `order_id` (PK), `customer_id` (FK), `order_date`, `order_status`, `shipping_fee`, `tax_amount`, `order_total` |
| `order_items` | One row per product line within an order | `order_item_id` (PK), `order_id` (FK), `product_id` (FK), `quantity`, `unit_price`, `discount_pct`, `line_total` |
| `payments` | One row per order payment attempt | `payment_id` (PK), `order_id` (unique FK), `payment_method`, `payment_status`, `amount`, `payment_date` |
| `returns` | One row per returned order | `return_id` (PK), `order_id` (FK), `return_date`, `return_reason`, `refund_amount` |

## Relationships
`categories → products → order_items ← orders ← customers`, with `payments` and `returns` linked to `orders`.

## Field conventions
- Monetary values use two decimal places.
- `discount_pct` is stored as a decimal fraction (for example, `0.10` means 10%).
- `order_total` includes product subtotal, shipping and tax.
- `line_total` is the discounted line amount before shipping and tax.
- Customer emails use the reserved `example.com` domain.
