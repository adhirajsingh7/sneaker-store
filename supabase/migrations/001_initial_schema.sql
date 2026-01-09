-- ============================================================================
-- SNEAKER ECOMMERCE DATABASE SCHEMA
-- Complete Supabase schema for a sneaker store
-- ============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For text search

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to generate URL-friendly slugs
CREATE OR REPLACE FUNCTION generate_slug(input_text TEXT)
RETURNS TEXT AS $$
BEGIN
    RETURN LOWER(
        REGEXP_REPLACE(
            REGEXP_REPLACE(
                TRIM(input_text),
                '[^a-zA-Z0-9\s-]', '', 'g'
            ),
            '\s+', '-', 'g'
        )
    );
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ============================================================================
-- ENUM TYPES
-- ============================================================================

CREATE TYPE order_status AS ENUM (
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
    'refunded'
);

CREATE TYPE payment_status AS ENUM (
    'pending',
    'processing',
    'completed',
    'failed',
    'refunded'
);

CREATE TYPE payment_method AS ENUM (
    'credit_card',
    'debit_card',
    'paypal',
    'apple_pay',
    'google_pay',
    'bank_transfer'
);

CREATE TYPE shoe_category AS ENUM (
    'running',
    'basketball',
    'lifestyle',
    'skateboarding',
    'training',
    'soccer',
    'tennis',
    'walking',
    'hiking',
    'limited_edition'
);

CREATE TYPE address_type AS ENUM (
    'shipping',
    'billing',
    'both'
);

-- ============================================================================
-- CORE TABLES
-- ============================================================================

-- -----------------------------------------------------------------------------
-- USERS (extends auth.users)
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    phone TEXT,
    avatar_url TEXT,
    date_of_birth DATE,
    preferred_currency TEXT DEFAULT 'USD',
    email_notifications BOOLEAN DEFAULT TRUE,
    sms_notifications BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE users IS 'User profiles extending Supabase auth.users';

-- -----------------------------------------------------------------------------
-- USER ADDRESSES
-- -----------------------------------------------------------------------------
CREATE TABLE user_addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    address_type address_type DEFAULT 'both',
    is_default BOOLEAN DEFAULT FALSE,
    full_name TEXT NOT NULL,
    phone TEXT,
    address_line1 TEXT NOT NULL,
    address_line2 TEXT,
    city TEXT NOT NULL,
    state_province TEXT,
    postal_code TEXT NOT NULL,
    country TEXT NOT NULL DEFAULT 'US',
    delivery_instructions TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_user_addresses_updated_at
    BEFORE UPDATE ON user_addresses
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Ensure only one default address per type per user
CREATE UNIQUE INDEX unique_default_shipping_address
    ON user_addresses(user_id)
    WHERE is_default = TRUE AND address_type IN ('shipping', 'both');

CREATE UNIQUE INDEX unique_default_billing_address
    ON user_addresses(user_id)
    WHERE is_default = TRUE AND address_type IN ('billing', 'both');

COMMENT ON TABLE user_addresses IS 'User shipping and billing addresses';

-- -----------------------------------------------------------------------------
-- BRANDS
-- -----------------------------------------------------------------------------
CREATE TABLE brands (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT UNIQUE NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    logo_url TEXT,
    description TEXT,
    website_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_brands_updated_at
    BEFORE UPDATE ON brands
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Auto-generate slug from name if not provided
CREATE OR REPLACE FUNCTION generate_brand_slug()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.slug IS NULL OR NEW.slug = '' THEN
        NEW.slug := generate_slug(NEW.name);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER brand_slug_trigger
    BEFORE INSERT OR UPDATE ON brands
    FOR EACH ROW
    EXECUTE FUNCTION generate_brand_slug();

COMMENT ON TABLE brands IS 'Sneaker brands (Nike, Adidas, etc.)';

-- -----------------------------------------------------------------------------
-- CATEGORIES
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    description TEXT,
    image_url TEXT,
    parent_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    shoe_category shoe_category,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Prevent self-referencing
    CONSTRAINT no_self_parent CHECK (id != parent_id)
);

CREATE TRIGGER update_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Auto-generate slug from name
CREATE OR REPLACE FUNCTION generate_category_slug()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.slug IS NULL OR NEW.slug = '' THEN
        NEW.slug := generate_slug(NEW.name);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER category_slug_trigger
    BEFORE INSERT OR UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION generate_category_slug();

COMMENT ON TABLE categories IS 'Product categories with optional parent for hierarchy';

-- -----------------------------------------------------------------------------
-- PRODUCTS (Sneakers)
-- -----------------------------------------------------------------------------
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    brand_id UUID NOT NULL REFERENCES brands(id) ON DELETE RESTRICT,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,

    -- Basic info
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    model TEXT,
    description TEXT,
    short_description TEXT,

    -- Pricing (base price, variants may have modifiers)
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    sale_price DECIMAL(10, 2) CHECK (sale_price IS NULL OR sale_price >= 0),
    currency TEXT DEFAULT 'USD',

    -- Product details
    release_date DATE,
    colorway TEXT, -- e.g., "University Blue/White"
    style_code TEXT, -- e.g., "DD1391-102"
    materials TEXT[], -- e.g., ARRAY['leather', 'rubber', 'mesh']

    -- Flags
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_new_arrival BOOLEAN DEFAULT FALSE,
    is_on_sale BOOLEAN DEFAULT FALSE,
    is_limited_edition BOOLEAN DEFAULT FALSE,

    -- SEO
    meta_title TEXT,
    meta_description TEXT,

    -- Stats (denormalized for performance)
    average_rating DECIMAL(3, 2) DEFAULT 0 CHECK (average_rating >= 0 AND average_rating <= 5),
    review_count INTEGER DEFAULT 0 CHECK (review_count >= 0),
    total_sold INTEGER DEFAULT 0 CHECK (total_sold >= 0),

    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Auto-generate slug from name
CREATE OR REPLACE FUNCTION generate_product_slug()
RETURNS TRIGGER AS $$
DECLARE
    base_slug TEXT;
    final_slug TEXT;
    counter INTEGER := 0;
BEGIN
    IF NEW.slug IS NULL OR NEW.slug = '' THEN
        base_slug := generate_slug(NEW.name);
        final_slug := base_slug;

        -- Handle duplicates by appending a number
        WHILE EXISTS (SELECT 1 FROM products WHERE slug = final_slug AND id != NEW.id) LOOP
            counter := counter + 1;
            final_slug := base_slug || '-' || counter;
        END LOOP;

        NEW.slug := final_slug;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER product_slug_trigger
    BEFORE INSERT OR UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION generate_product_slug();

-- Update is_on_sale flag based on sale_price
CREATE OR REPLACE FUNCTION update_sale_flag()
RETURNS TRIGGER AS $$
BEGIN
    NEW.is_on_sale := (NEW.sale_price IS NOT NULL AND NEW.sale_price < NEW.price);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER product_sale_flag_trigger
    BEFORE INSERT OR UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_sale_flag();

COMMENT ON TABLE products IS 'Main sneaker products table';

-- -----------------------------------------------------------------------------
-- PRODUCT IMAGES
-- -----------------------------------------------------------------------------
CREATE TABLE product_images (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    alt_text TEXT,
    is_primary BOOLEAN DEFAULT FALSE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- Ensure only one primary image per product
CREATE UNIQUE INDEX unique_primary_image
    ON product_images(product_id)
    WHERE is_primary = TRUE;

COMMENT ON TABLE product_images IS 'Product image gallery';

-- -----------------------------------------------------------------------------
-- PRODUCT VARIANTS (Size/Color combinations)
-- -----------------------------------------------------------------------------
CREATE TABLE product_variants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,

    -- Variant specifics
    size TEXT NOT NULL, -- e.g., "10", "10.5", "EU 44"
    size_system TEXT DEFAULT 'US', -- US, EU, UK
    color TEXT, -- Specific color variant if different from product

    -- Identification
    sku TEXT UNIQUE NOT NULL,
    barcode TEXT,

    -- Inventory
    stock_quantity INTEGER DEFAULT 0 CHECK (stock_quantity >= 0),
    low_stock_threshold INTEGER DEFAULT 5,
    reserved_quantity INTEGER DEFAULT 0 CHECK (reserved_quantity >= 0),

    -- Pricing (optional modifier to base price)
    price_modifier DECIMAL(10, 2) DEFAULT 0, -- Can be + or -

    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Unique constraint for product/size/color combination
    CONSTRAINT unique_variant UNIQUE (product_id, size, color)
);

CREATE TRIGGER update_product_variants_updated_at
    BEFORE UPDATE ON product_variants
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Function to check available stock (considering reservations)
CREATE OR REPLACE FUNCTION available_stock(variant_id UUID)
RETURNS INTEGER AS $$
DECLARE
    available INTEGER;
BEGIN
    SELECT GREATEST(0, stock_quantity - reserved_quantity)
    INTO available
    FROM product_variants
    WHERE id = variant_id;

    RETURN COALESCE(available, 0);
END;
$$ LANGUAGE plpgsql STABLE;

COMMENT ON TABLE product_variants IS 'Size and color variants for each product';

-- -----------------------------------------------------------------------------
-- CARTS (Persistent shopping cart)
-- -----------------------------------------------------------------------------
CREATE TABLE carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    session_id TEXT, -- For guest carts
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Either user_id or session_id must be present
    CONSTRAINT cart_owner CHECK (user_id IS NOT NULL OR session_id IS NOT NULL)
);

CREATE TRIGGER update_carts_updated_at
    BEFORE UPDATE ON carts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- One active cart per user
CREATE UNIQUE INDEX unique_user_cart ON carts(user_id) WHERE user_id IS NOT NULL;

-- One cart per session for guests
CREATE UNIQUE INDEX unique_session_cart ON carts(session_id) WHERE session_id IS NOT NULL;

COMMENT ON TABLE carts IS 'Shopping carts for users and guests';

-- -----------------------------------------------------------------------------
-- CART ITEMS
-- -----------------------------------------------------------------------------
CREATE TABLE cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    product_variant_id UUID NOT NULL REFERENCES product_variants(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    added_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- Unique: one entry per variant per cart
    CONSTRAINT unique_cart_item UNIQUE (cart_id, product_variant_id)
);

COMMENT ON TABLE cart_items IS 'Items in shopping carts';

-- -----------------------------------------------------------------------------
-- ORDERS
-- -----------------------------------------------------------------------------
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number TEXT UNIQUE NOT NULL,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,

    -- Status
    status order_status DEFAULT 'pending',
    payment_status payment_status DEFAULT 'pending',
    payment_method payment_method,

    -- Amounts
    subtotal DECIMAL(10, 2) NOT NULL CHECK (subtotal >= 0),
    discount_amount DECIMAL(10, 2) DEFAULT 0 CHECK (discount_amount >= 0),
    shipping_amount DECIMAL(10, 2) DEFAULT 0 CHECK (shipping_amount >= 0),
    tax_amount DECIMAL(10, 2) DEFAULT 0 CHECK (tax_amount >= 0),
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
    currency TEXT DEFAULT 'USD',

    -- Discount code used (if any)
    discount_code TEXT,

    -- Addresses (stored as JSONB for immutability)
    shipping_address JSONB NOT NULL,
    billing_address JSONB NOT NULL,

    -- Shipping info
    shipping_method TEXT,
    tracking_number TEXT,
    estimated_delivery DATE,
    shipped_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ,

    -- Payment info
    payment_intent_id TEXT, -- Stripe or other payment provider ID
    paid_at TIMESTAMPTZ,

    -- Notes
    customer_notes TEXT,
    internal_notes TEXT,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    cancelled_at TIMESTAMPTZ,
    refunded_at TIMESTAMPTZ
);

CREATE TRIGGER update_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Generate order number
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.order_number IS NULL THEN
        NEW.order_number := 'ORD-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' ||
                           UPPER(SUBSTRING(gen_random_uuid()::TEXT FROM 1 FOR 8));
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER order_number_trigger
    BEFORE INSERT ON orders
    FOR EACH ROW
    EXECUTE FUNCTION generate_order_number();

COMMENT ON TABLE orders IS 'Customer orders';

-- -----------------------------------------------------------------------------
-- ORDER ITEMS
-- -----------------------------------------------------------------------------
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_variant_id UUID NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,

    -- Denormalized product info (for historical record)
    product_name TEXT NOT NULL,
    product_brand TEXT NOT NULL,
    variant_size TEXT NOT NULL,
    variant_color TEXT,
    variant_sku TEXT NOT NULL,
    product_image_url TEXT,

    -- Pricing at time of order
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total_price DECIMAL(10, 2) NOT NULL CHECK (total_price >= 0),

    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

COMMENT ON TABLE order_items IS 'Individual items within an order';

-- -----------------------------------------------------------------------------
-- WISHLISTS
-- -----------------------------------------------------------------------------
CREATE TABLE wishlists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT DEFAULT 'My Wishlist',
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_wishlists_updated_at
    BEFORE UPDATE ON wishlists
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Default wishlist per user
CREATE UNIQUE INDEX unique_default_wishlist
    ON wishlists(user_id)
    WHERE name = 'My Wishlist';

COMMENT ON TABLE wishlists IS 'User wishlists';

-- -----------------------------------------------------------------------------
-- WISHLIST ITEMS
-- -----------------------------------------------------------------------------
CREATE TABLE wishlist_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wishlist_id UUID NOT NULL REFERENCES wishlists(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    product_variant_id UUID REFERENCES product_variants(id) ON DELETE SET NULL,
    notes TEXT,
    added_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- One entry per product per wishlist
    CONSTRAINT unique_wishlist_item UNIQUE (wishlist_id, product_id)
);

COMMENT ON TABLE wishlist_items IS 'Products saved to wishlists';

-- -----------------------------------------------------------------------------
-- REVIEWS
-- -----------------------------------------------------------------------------
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    order_id UUID REFERENCES orders(id) ON DELETE SET NULL, -- Link to verified purchase

    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title TEXT,
    comment TEXT,

    -- Review details
    fit_rating TEXT CHECK (fit_rating IN ('runs_small', 'true_to_size', 'runs_large')),
    comfort_rating INTEGER CHECK (comfort_rating >= 1 AND comfort_rating <= 5),
    quality_rating INTEGER CHECK (quality_rating >= 1 AND quality_rating <= 5),

    -- Status
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    is_approved BOOLEAN DEFAULT FALSE, -- For moderation
    is_featured BOOLEAN DEFAULT FALSE,

    -- Helpful votes
    helpful_count INTEGER DEFAULT 0 CHECK (helpful_count >= 0),

    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    -- One review per product per user
    CONSTRAINT unique_user_review UNIQUE (product_id, user_id)
);

CREATE TRIGGER update_reviews_updated_at
    BEFORE UPDATE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Function to update product average rating
CREATE OR REPLACE FUNCTION update_product_rating()
RETURNS TRIGGER AS $$
BEGIN
    -- Update the product's average rating and review count
    UPDATE products
    SET
        average_rating = (
            SELECT COALESCE(AVG(rating)::DECIMAL(3,2), 0)
            FROM reviews
            WHERE product_id = COALESCE(NEW.product_id, OLD.product_id)
            AND is_approved = TRUE
        ),
        review_count = (
            SELECT COUNT(*)
            FROM reviews
            WHERE product_id = COALESCE(NEW.product_id, OLD.product_id)
            AND is_approved = TRUE
        )
    WHERE id = COALESCE(NEW.product_id, OLD.product_id);

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_product_rating_trigger
    AFTER INSERT OR UPDATE OR DELETE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_product_rating();

COMMENT ON TABLE reviews IS 'Product reviews from customers';

-- -----------------------------------------------------------------------------
-- REVIEW HELPFUL VOTES
-- -----------------------------------------------------------------------------
CREATE TABLE review_votes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    is_helpful BOOLEAN NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,

    CONSTRAINT unique_review_vote UNIQUE (review_id, user_id)
);

-- Update helpful count on reviews
CREATE OR REPLACE FUNCTION update_review_helpful_count()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE reviews
    SET helpful_count = (
        SELECT COUNT(*)
        FROM review_votes
        WHERE review_id = COALESCE(NEW.review_id, OLD.review_id)
        AND is_helpful = TRUE
    )
    WHERE id = COALESCE(NEW.review_id, OLD.review_id);

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_helpful_count_trigger
    AFTER INSERT OR UPDATE OR DELETE ON review_votes
    FOR EACH ROW
    EXECUTE FUNCTION update_review_helpful_count();

COMMENT ON TABLE review_votes IS 'User votes on review helpfulness';

-- -----------------------------------------------------------------------------
-- DISCOUNT CODES
-- -----------------------------------------------------------------------------
CREATE TABLE discount_codes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL,
    description TEXT,

    -- Discount type and value
    discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
    discount_value DECIMAL(10, 2) NOT NULL CHECK (discount_value >= 0),

    -- Constraints
    minimum_order_amount DECIMAL(10, 2) DEFAULT 0,
    maximum_discount_amount DECIMAL(10, 2), -- Cap for percentage discounts

    -- Usage limits
    usage_limit INTEGER, -- Total uses allowed
    usage_count INTEGER DEFAULT 0,
    per_user_limit INTEGER DEFAULT 1,

    -- Validity
    starts_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT TRUE,

    -- Restrictions (NULL means no restriction)
    applicable_product_ids UUID[], -- Specific products only
    applicable_category_ids UUID[], -- Specific categories only
    applicable_brand_ids UUID[], -- Specific brands only

    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

CREATE TRIGGER update_discount_codes_updated_at
    BEFORE UPDATE ON discount_codes
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE discount_codes IS 'Promotional discount codes';

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Users
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- User Addresses
CREATE INDEX idx_user_addresses_user_id ON user_addresses(user_id);

-- Brands
CREATE INDEX idx_brands_slug ON brands(slug);
CREATE INDEX idx_brands_is_active ON brands(is_active) WHERE is_active = TRUE;

-- Categories
CREATE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
CREATE INDEX idx_categories_is_active ON categories(is_active) WHERE is_active = TRUE;

-- Products (most critical for performance)
CREATE INDEX idx_products_brand_id ON products(brand_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_slug ON products(slug);
CREATE INDEX idx_products_is_active ON products(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_products_is_featured ON products(is_featured) WHERE is_featured = TRUE;
CREATE INDEX idx_products_is_new_arrival ON products(is_new_arrival) WHERE is_new_arrival = TRUE;
CREATE INDEX idx_products_is_on_sale ON products(is_on_sale) WHERE is_on_sale = TRUE;
CREATE INDEX idx_products_release_date ON products(release_date DESC);
CREATE INDEX idx_products_price ON products(price);
CREATE INDEX idx_products_average_rating ON products(average_rating DESC);
CREATE INDEX idx_products_created_at ON products(created_at DESC);

-- Full-text search on products
CREATE INDEX idx_products_name_trgm ON products USING gin(name gin_trgm_ops);
CREATE INDEX idx_products_search ON products USING gin(
    to_tsvector('english', COALESCE(name, '') || ' ' || COALESCE(model, '') || ' ' || COALESCE(description, ''))
);

-- Product Images
CREATE INDEX idx_product_images_product_id ON product_images(product_id);

-- Product Variants
CREATE INDEX idx_product_variants_product_id ON product_variants(product_id);
CREATE INDEX idx_product_variants_sku ON product_variants(sku);
CREATE INDEX idx_product_variants_size ON product_variants(size);
CREATE INDEX idx_product_variants_in_stock ON product_variants(product_id)
    WHERE is_active = TRUE AND stock_quantity > 0;

-- Carts
CREATE INDEX idx_carts_user_id ON carts(user_id);
CREATE INDEX idx_carts_session_id ON carts(session_id);
CREATE INDEX idx_carts_expires_at ON carts(expires_at) WHERE expires_at IS NOT NULL;

-- Cart Items
CREATE INDEX idx_cart_items_cart_id ON cart_items(cart_id);

-- Orders
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_payment_status ON orders(payment_status);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);
CREATE INDEX idx_orders_order_number ON orders(order_number);

-- Order Items
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_variant_id ON order_items(product_variant_id);

-- Wishlists
CREATE INDEX idx_wishlists_user_id ON wishlists(user_id);

-- Wishlist Items
CREATE INDEX idx_wishlist_items_wishlist_id ON wishlist_items(wishlist_id);
CREATE INDEX idx_wishlist_items_product_id ON wishlist_items(product_id);

-- Reviews
CREATE INDEX idx_reviews_product_id ON reviews(product_id);
CREATE INDEX idx_reviews_user_id ON reviews(user_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);
CREATE INDEX idx_reviews_is_approved ON reviews(is_approved) WHERE is_approved = TRUE;
CREATE INDEX idx_reviews_created_at ON reviews(created_at DESC);

-- Review Votes
CREATE INDEX idx_review_votes_review_id ON review_votes(review_id);

-- Discount Codes
CREATE INDEX idx_discount_codes_code ON discount_codes(code);
CREATE INDEX idx_discount_codes_is_active ON discount_codes(is_active) WHERE is_active = TRUE;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on all tables with user data
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE carts ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE wishlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE wishlist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE review_votes ENABLE ROW LEVEL SECURITY;

-- Public read-only tables (enable RLS but allow public reads)
ALTER TABLE brands ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE discount_codes ENABLE ROW LEVEL SECURITY;

-- -----------------------------------------------------------------------------
-- USERS Policies
-- -----------------------------------------------------------------------------
-- Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON users FOR SELECT
    USING (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON users FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Users can insert their own profile (on signup)
CREATE POLICY "Users can create own profile"
    ON users FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Service role can manage all users
CREATE POLICY "Service role can manage users"
    ON users FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- USER ADDRESSES Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own addresses"
    ON user_addresses FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create own addresses"
    ON user_addresses FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own addresses"
    ON user_addresses FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own addresses"
    ON user_addresses FOR DELETE
    USING (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- BRANDS Policies (Public read, admin write)
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view active brands"
    ON brands FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Service role can manage brands"
    ON brands FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- CATEGORIES Policies (Public read, admin write)
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view active categories"
    ON categories FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Service role can manage categories"
    ON categories FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- PRODUCTS Policies (Public read, admin write)
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view active products"
    ON products FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Service role can manage products"
    ON products FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- PRODUCT IMAGES Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view product images"
    ON product_images FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM products
            WHERE products.id = product_images.product_id
            AND products.is_active = TRUE
        )
    );

CREATE POLICY "Service role can manage product images"
    ON product_images FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- PRODUCT VARIANTS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view active product variants"
    ON product_variants FOR SELECT
    USING (
        is_active = TRUE AND
        EXISTS (
            SELECT 1 FROM products
            WHERE products.id = product_variants.product_id
            AND products.is_active = TRUE
        )
    );

CREATE POLICY "Service role can manage product variants"
    ON product_variants FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- CARTS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own cart"
    ON carts FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create own cart"
    ON carts FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own cart"
    ON carts FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own cart"
    ON carts FOR DELETE
    USING (auth.uid() = user_id);

-- Guest carts (by session)
CREATE POLICY "Guests can view cart by session"
    ON carts FOR SELECT
    USING (session_id IS NOT NULL AND user_id IS NULL);

CREATE POLICY "Guests can create cart"
    ON carts FOR INSERT
    WITH CHECK (session_id IS NOT NULL AND user_id IS NULL);

-- -----------------------------------------------------------------------------
-- CART ITEMS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own cart items"
    ON cart_items FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM carts
            WHERE carts.id = cart_items.cart_id
            AND carts.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can manage own cart items"
    ON cart_items FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM carts
            WHERE carts.id = cart_items.cart_id
            AND carts.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can update own cart items"
    ON cart_items FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM carts
            WHERE carts.id = cart_items.cart_id
            AND carts.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete own cart items"
    ON cart_items FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM carts
            WHERE carts.id = cart_items.cart_id
            AND carts.user_id = auth.uid()
        )
    );

-- -----------------------------------------------------------------------------
-- ORDERS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own orders"
    ON orders FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create own orders"
    ON orders FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users cannot update orders (only service role can)
CREATE POLICY "Service role can manage orders"
    ON orders FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- ORDER ITEMS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own order items"
    ON order_items FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_items.order_id
            AND orders.user_id = auth.uid()
        )
    );

CREATE POLICY "Service role can manage order items"
    ON order_items FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- WISHLISTS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own wishlists"
    ON wishlists FOR SELECT
    USING (auth.uid() = user_id);

-- Public wishlists can be viewed by anyone
CREATE POLICY "Anyone can view public wishlists"
    ON wishlists FOR SELECT
    USING (is_public = TRUE);

CREATE POLICY "Users can create own wishlists"
    ON wishlists FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own wishlists"
    ON wishlists FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own wishlists"
    ON wishlists FOR DELETE
    USING (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- WISHLIST ITEMS Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Users can view own wishlist items"
    ON wishlist_items FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM wishlists
            WHERE wishlists.id = wishlist_items.wishlist_id
            AND (wishlists.user_id = auth.uid() OR wishlists.is_public = TRUE)
        )
    );

CREATE POLICY "Users can manage own wishlist items"
    ON wishlist_items FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM wishlists
            WHERE wishlists.id = wishlist_items.wishlist_id
            AND wishlists.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete own wishlist items"
    ON wishlist_items FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM wishlists
            WHERE wishlists.id = wishlist_items.wishlist_id
            AND wishlists.user_id = auth.uid()
        )
    );

-- -----------------------------------------------------------------------------
-- REVIEWS Policies
-- -----------------------------------------------------------------------------
-- Anyone can view approved reviews
CREATE POLICY "Anyone can view approved reviews"
    ON reviews FOR SELECT
    USING (is_approved = TRUE);

-- Users can view their own reviews (even if not approved)
CREATE POLICY "Users can view own reviews"
    ON reviews FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create reviews
CREATE POLICY "Users can create reviews"
    ON reviews FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own reviews
CREATE POLICY "Users can update own reviews"
    ON reviews FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Users can delete their own reviews
CREATE POLICY "Users can delete own reviews"
    ON reviews FOR DELETE
    USING (auth.uid() = user_id);

-- Service role can manage all reviews
CREATE POLICY "Service role can manage reviews"
    ON reviews FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- -----------------------------------------------------------------------------
-- REVIEW VOTES Policies
-- -----------------------------------------------------------------------------
CREATE POLICY "Anyone can view review votes"
    ON review_votes FOR SELECT
    USING (TRUE);

CREATE POLICY "Users can create review votes"
    ON review_votes FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own votes"
    ON review_votes FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own votes"
    ON review_votes FOR DELETE
    USING (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- DISCOUNT CODES Policies
-- -----------------------------------------------------------------------------
-- Only service role can view all discount codes
CREATE POLICY "Service role can manage discount codes"
    ON discount_codes FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- Function to validate discount code (callable by users)
CREATE OR REPLACE FUNCTION validate_discount_code(p_code TEXT, p_user_id UUID DEFAULT NULL)
RETURNS TABLE (
    is_valid BOOLEAN,
    discount_type TEXT,
    discount_value DECIMAL,
    minimum_order_amount DECIMAL,
    maximum_discount_amount DECIMAL,
    message TEXT
) AS $$
DECLARE
    v_code discount_codes%ROWTYPE;
    v_user_usage INTEGER;
BEGIN
    -- Find the discount code
    SELECT * INTO v_code
    FROM discount_codes
    WHERE code = UPPER(p_code)
    AND is_active = TRUE;

    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, NULL::TEXT, NULL::DECIMAL, NULL::DECIMAL, NULL::DECIMAL, 'Invalid discount code'::TEXT;
        RETURN;
    END IF;

    -- Check if expired
    IF v_code.expires_at IS NOT NULL AND v_code.expires_at < NOW() THEN
        RETURN QUERY SELECT FALSE, NULL::TEXT, NULL::DECIMAL, NULL::DECIMAL, NULL::DECIMAL, 'Discount code has expired'::TEXT;
        RETURN;
    END IF;

    -- Check if not yet valid
    IF v_code.starts_at > NOW() THEN
        RETURN QUERY SELECT FALSE, NULL::TEXT, NULL::DECIMAL, NULL::DECIMAL, NULL::DECIMAL, 'Discount code is not yet active'::TEXT;
        RETURN;
    END IF;

    -- Check usage limit
    IF v_code.usage_limit IS NOT NULL AND v_code.usage_count >= v_code.usage_limit THEN
        RETURN QUERY SELECT FALSE, NULL::TEXT, NULL::DECIMAL, NULL::DECIMAL, NULL::DECIMAL, 'Discount code usage limit reached'::TEXT;
        RETURN;
    END IF;

    -- Check per-user limit if user is provided
    IF p_user_id IS NOT NULL AND v_code.per_user_limit IS NOT NULL THEN
        SELECT COUNT(*) INTO v_user_usage
        FROM orders
        WHERE user_id = p_user_id
        AND discount_code = v_code.code;

        IF v_user_usage >= v_code.per_user_limit THEN
            RETURN QUERY SELECT FALSE, NULL::TEXT, NULL::DECIMAL, NULL::DECIMAL, NULL::DECIMAL, 'You have already used this discount code'::TEXT;
            RETURN;
        END IF;
    END IF;

    -- Code is valid
    RETURN QUERY SELECT
        TRUE,
        v_code.discount_type,
        v_code.discount_value,
        v_code.minimum_order_amount,
        v_code.maximum_discount_amount,
        'Discount code applied successfully'::TEXT;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to create user profile on signup (called by trigger on auth.users)
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO users (id, email, full_name, avatar_url)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', NEW.raw_user_meta_data ->> 'name'),
        COALESCE(NEW.raw_user_meta_data ->> 'avatar_url', NEW.raw_user_meta_data ->> 'picture')
    );

    -- Create default wishlist for user
    INSERT INTO wishlists (user_id, name)
    VALUES (NEW.id, 'My Wishlist');

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create user profile on auth signup
CREATE OR REPLACE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION handle_new_user();

-- Function to get cart with items for a user
CREATE OR REPLACE FUNCTION get_user_cart(p_user_id UUID)
RETURNS TABLE (
    cart_id UUID,
    item_id UUID,
    product_id UUID,
    product_name TEXT,
    product_slug TEXT,
    brand_name TEXT,
    variant_id UUID,
    variant_size TEXT,
    variant_color TEXT,
    variant_sku TEXT,
    quantity INTEGER,
    unit_price DECIMAL,
    stock_available INTEGER,
    image_url TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        c.id AS cart_id,
        ci.id AS item_id,
        p.id AS product_id,
        p.name AS product_name,
        p.slug AS product_slug,
        b.name AS brand_name,
        pv.id AS variant_id,
        pv.size AS variant_size,
        pv.color AS variant_color,
        pv.sku AS variant_sku,
        ci.quantity,
        (COALESCE(p.sale_price, p.price) + pv.price_modifier) AS unit_price,
        (pv.stock_quantity - pv.reserved_quantity)::INTEGER AS stock_available,
        (SELECT pi.url FROM product_images pi WHERE pi.product_id = p.id AND pi.is_primary = TRUE LIMIT 1) AS image_url
    FROM carts c
    JOIN cart_items ci ON ci.cart_id = c.id
    JOIN product_variants pv ON pv.id = ci.product_variant_id
    JOIN products p ON p.id = pv.product_id
    JOIN brands b ON b.id = p.brand_id
    WHERE c.user_id = p_user_id;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- Function to search products
CREATE OR REPLACE FUNCTION search_products(
    p_query TEXT DEFAULT NULL,
    p_brand_ids UUID[] DEFAULT NULL,
    p_category_ids UUID[] DEFAULT NULL,
    p_min_price DECIMAL DEFAULT NULL,
    p_max_price DECIMAL DEFAULT NULL,
    p_sizes TEXT[] DEFAULT NULL,
    p_on_sale BOOLEAN DEFAULT NULL,
    p_sort_by TEXT DEFAULT 'created_at',
    p_sort_order TEXT DEFAULT 'desc',
    p_limit INTEGER DEFAULT 20,
    p_offset INTEGER DEFAULT 0
)
RETURNS TABLE (
    id UUID,
    name TEXT,
    slug TEXT,
    brand_name TEXT,
    brand_slug TEXT,
    price DECIMAL,
    sale_price DECIMAL,
    average_rating DECIMAL,
    review_count INTEGER,
    is_new_arrival BOOLEAN,
    is_on_sale BOOLEAN,
    primary_image_url TEXT,
    available_sizes TEXT[]
) AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        p.id,
        p.name,
        p.slug,
        b.name AS brand_name,
        b.slug AS brand_slug,
        p.price,
        p.sale_price,
        p.average_rating,
        p.review_count,
        p.is_new_arrival,
        p.is_on_sale,
        (SELECT pi.url FROM product_images pi WHERE pi.product_id = p.id AND pi.is_primary = TRUE LIMIT 1) AS primary_image_url,
        ARRAY(
            SELECT DISTINCT pv.size
            FROM product_variants pv
            WHERE pv.product_id = p.id
            AND pv.is_active = TRUE
            AND pv.stock_quantity > 0
            ORDER BY pv.size
        ) AS available_sizes
    FROM products p
    JOIN brands b ON b.id = p.brand_id
    LEFT JOIN product_variants pv ON pv.product_id = p.id
    WHERE p.is_active = TRUE
    AND (p_query IS NULL OR (
        p.name ILIKE '%' || p_query || '%' OR
        p.model ILIKE '%' || p_query || '%' OR
        p.description ILIKE '%' || p_query || '%' OR
        b.name ILIKE '%' || p_query || '%'
    ))
    AND (p_brand_ids IS NULL OR p.brand_id = ANY(p_brand_ids))
    AND (p_category_ids IS NULL OR p.category_id = ANY(p_category_ids))
    AND (p_min_price IS NULL OR COALESCE(p.sale_price, p.price) >= p_min_price)
    AND (p_max_price IS NULL OR COALESCE(p.sale_price, p.price) <= p_max_price)
    AND (p_sizes IS NULL OR EXISTS (
        SELECT 1 FROM product_variants pv2
        WHERE pv2.product_id = p.id
        AND pv2.size = ANY(p_sizes)
        AND pv2.is_active = TRUE
        AND pv2.stock_quantity > 0
    ))
    AND (p_on_sale IS NULL OR p.is_on_sale = p_on_sale)
    ORDER BY
        CASE WHEN p_sort_by = 'price' AND p_sort_order = 'asc' THEN COALESCE(p.sale_price, p.price) END ASC,
        CASE WHEN p_sort_by = 'price' AND p_sort_order = 'desc' THEN COALESCE(p.sale_price, p.price) END DESC,
        CASE WHEN p_sort_by = 'rating' AND p_sort_order = 'desc' THEN p.average_rating END DESC,
        CASE WHEN p_sort_by = 'rating' AND p_sort_order = 'asc' THEN p.average_rating END ASC,
        CASE WHEN p_sort_by = 'name' AND p_sort_order = 'asc' THEN p.name END ASC,
        CASE WHEN p_sort_by = 'name' AND p_sort_order = 'desc' THEN p.name END DESC,
        CASE WHEN p_sort_by = 'created_at' AND p_sort_order = 'desc' THEN p.created_at END DESC,
        CASE WHEN p_sort_by = 'created_at' AND p_sort_order = 'asc' THEN p.created_at END ASC,
        p.created_at DESC
    LIMIT p_limit
    OFFSET p_offset;
END;
$$ LANGUAGE plpgsql STABLE;

-- ============================================================================
-- SEED DATA (Optional - for development)
-- ============================================================================

-- Insert some initial brands
INSERT INTO brands (name, slug, description) VALUES
    ('Nike', 'nike', 'Just Do It. World''s largest athletic footwear brand.'),
    ('Adidas', 'adidas', 'Impossible Is Nothing. German multinational sportswear corporation.'),
    ('Jordan', 'jordan', 'Air Jordan brand by Nike, inspired by Michael Jordan.'),
    ('New Balance', 'new-balance', 'Fearlessly Independent Since 1906.'),
    ('Puma', 'puma', 'Forever Faster. German multinational corporation.'),
    ('Converse', 'converse', 'Shoes are boring. Wear sneakers.'),
    ('Vans', 'vans', 'Off The Wall. American skateboarding shoe manufacturer.'),
    ('Reebok', 'reebok', 'Be More Human. American fitness footwear brand.'),
    ('Asics', 'asics', 'Sound Mind, Sound Body. Japanese athletic equipment company.'),
    ('Yeezy', 'yeezy', 'Kanye West''s footwear line in collaboration with Adidas.')
ON CONFLICT (slug) DO NOTHING;

-- Insert some categories
INSERT INTO categories (name, slug, shoe_category, description) VALUES
    ('Running', 'running', 'running', 'High-performance running shoes for all distances'),
    ('Basketball', 'basketball', 'basketball', 'Court-ready basketball sneakers'),
    ('Lifestyle', 'lifestyle', 'lifestyle', 'Everyday casual sneakers'),
    ('Skateboarding', 'skateboarding', 'skateboarding', 'Durable skate shoes'),
    ('Training', 'training', 'training', 'Versatile training and gym shoes'),
    ('Soccer', 'soccer', 'soccer', 'Cleats and indoor soccer shoes'),
    ('Tennis', 'tennis', 'tennis', 'Court tennis shoes'),
    ('Walking', 'walking', 'walking', 'Comfortable walking shoes'),
    ('Hiking', 'hiking', 'hiking', 'Trail and hiking boots'),
    ('Limited Edition', 'limited-edition', 'limited_edition', 'Exclusive and limited release sneakers')
ON CONFLICT (slug) DO NOTHING;

-- ============================================================================
-- GRANT PERMISSIONS
-- ============================================================================

-- Grant usage on sequences
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- Grant execute on functions
GRANT EXECUTE ON FUNCTION validate_discount_code TO authenticated;
GRANT EXECUTE ON FUNCTION get_user_cart TO authenticated;
GRANT EXECUTE ON FUNCTION search_products TO anon, authenticated;
GRANT EXECUTE ON FUNCTION available_stock TO anon, authenticated;
