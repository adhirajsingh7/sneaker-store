# Sneaker Store Database Schema

## Overview

This document describes the Supabase PostgreSQL database schema for the sneaker ecommerce application.

**Schema Location:** `supabase/migrations/001_initial_schema.sql`

## Tables

| Table | Description |
|-------|-------------|
| `users` | User profiles (extends Supabase auth.users) |
| `user_addresses` | Shipping and billing addresses |
| `brands` | Sneaker brands (Nike, Adidas, Jordan, etc.) |
| `categories` | Product categories with hierarchy support |
| `products` | Main sneaker products |
| `product_images` | Product image gallery |
| `product_variants` | Size/color combinations with inventory |
| `carts` | Persistent shopping carts |
| `cart_items` | Items in shopping carts |
| `orders` | Customer orders |
| `order_items` | Individual items within orders |
| `wishlists` | User wishlists |
| `wishlist_items` | Products saved to wishlists |
| `reviews` | Product reviews with ratings |
| `review_votes` | Helpful votes on reviews |
| `discount_codes` | Promotional discount codes |

## Enum Types

```sql
order_status: pending, confirmed, processing, shipped, delivered, cancelled, refunded
payment_status: pending, processing, completed, failed, refunded
payment_method: credit_card, debit_card, paypal, apple_pay, google_pay, bank_transfer
shoe_category: running, basketball, lifestyle, skateboarding, training, soccer, tennis, walking, hiking, limited_edition
address_type: shipping, billing, both
```

## Key Features

### Row Level Security (RLS)
- All user data tables have RLS enabled
- Users can only access their own data (profiles, addresses, carts, orders, wishlists)
- Public read access for products, brands, categories
- Service role has full access for backend operations

### Automatic Triggers
- `updated_at` timestamp auto-updates on all tables
- Automatic slug generation for products, brands, categories
- Auto-update `is_on_sale` flag based on `sale_price`
- Product rating/review count updates when reviews change
- Order number generation (e.g., `ORD-20260109-A1B2C3D4`)

### Helper Functions
- `validate_discount_code(code, user_id)` - Validate promo codes
- `get_user_cart(user_id)` - Get cart with product details
- `search_products(...)` - Full-text search with filtering
- `available_stock(variant_id)` - Check inventory

## Seed Data

Pre-populated with:
- 10 brands: Nike, Adidas, Jordan, New Balance, Puma, Converse, Vans, Reebok, Asics, Yeezy
- 10 categories matching shoe_category enum

## Setup

```bash
# Apply migration in Supabase SQL Editor or via CLI
supabase db push
```
