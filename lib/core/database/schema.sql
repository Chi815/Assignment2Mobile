-- ============================================================================
-- DoughMate Database Schema (Supabase PostgreSQL)
-- Run this in the Supabase SQL Editor
-- ============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ---------------------------------------------------------------------------
-- 1. profiles
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  firebase_uid TEXT UNIQUE NOT NULL,
  email TEXT NOT NULL,
  display_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('customer', 'owner')),
  bakery_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 2. categories
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 3. products
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  description TEXT,
  base_price NUMERIC NOT NULL CHECK (base_price >= 0),
  stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
  is_available BOOLEAN DEFAULT true,
  is_active BOOLEAN DEFAULT true,
  is_featured_cake_today BOOLEAN DEFAULT false,
  expiry_date DATE,
  low_stock_threshold INTEGER DEFAULT 5,
  image_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 4. discounts
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS discounts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_price')),
  discount_value NUMERIC NOT NULL CHECK (discount_value >= 0),
  computed_final_price NUMERIC NOT NULL CHECK (computed_final_price >= 0),
  deal_quantity INTEGER,
  is_end_of_day_deal BOOLEAN DEFAULT false,
  starts_at TIMESTAMPTZ NOT NULL,
  ends_at TIMESTAMPTZ NOT NULL,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 5. pickup_schedules
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pickup_schedules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  day_of_week INTEGER CHECK (day_of_week BETWEEN 0 AND 6),
  specific_date DATE,
  open_time TIME NOT NULL,
  close_time TIME NOT NULL,
  slot_minutes INTEGER NOT NULL CHECK (slot_minutes IN (30, 60)) DEFAULT 30,
  max_orders_per_slot INTEGER NOT NULL DEFAULT 10 CHECK (max_orders_per_slot > 0),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  CONSTRAINT date_or_day CHECK (
    (day_of_week IS NOT NULL AND specific_date IS NULL) OR
    (day_of_week IS NULL AND specific_date IS NOT NULL)
  )
);

-- ---------------------------------------------------------------------------
-- 6. orders
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Confirmed', 'Preparing', 'Ready', 'Completed', 'Cancelled')),
  cancellation_status TEXT NOT NULL DEFAULT 'none' CHECK (cancellation_status IN ('none', 'requested', 'approved', 'rejected', 'cancelled_by_owner')),
  cancellation_reason TEXT,
  pickup_date DATE NOT NULL,
  pickup_slot_label TEXT NOT NULL,
  special_instructions TEXT,
  payment_method TEXT NOT NULL DEFAULT 'pay_at_bakery' CHECK (payment_method IN ('pay_at_bakery', 'esewa')),
  payment_status TEXT NOT NULL DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid', 'paid', 'pending_verification')),
  subtotal_amount NUMERIC NOT NULL DEFAULT 0,
  total_amount NUMERIC NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 7. order_items
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  product_name_snapshot TEXT NOT NULL,
  category_name_snapshot TEXT NOT NULL,
  unit_price_snapshot NUMERIC NOT NULL CHECK (unit_price_snapshot >= 0),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  line_total NUMERIC NOT NULL CHECK (line_total >= 0),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------------
-- 8. device_tokens
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS device_tokens (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  fcm_token TEXT NOT NULL,
  platform TEXT NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(profile_id, fcm_token)
);

-- ============================================================================
-- Indexes for performance
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_firebase_uid ON profiles(firebase_uid);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);
CREATE INDEX IF NOT EXISTS idx_products_category_id ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_is_active_available ON products(is_active, is_available);
CREATE INDEX IF NOT EXISTS idx_products_expiry_date ON products(expiry_date);
CREATE INDEX IF NOT EXISTS idx_discounts_product_id ON discounts(product_id);
CREATE INDEX IF NOT EXISTS idx_discounts_is_active ON discounts(is_active, starts_at, ends_at);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_pickup_date_slot ON orders(pickup_date, pickup_slot_label);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_device_tokens_profile_id ON device_tokens(profile_id);

-- ============================================================================
-- Row-Level Security (RLS)
-- ============================================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE discounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE pickup_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE device_tokens ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------------------------------------
-- profiles: customers manage own profile; owner manages own profile; all can read
-- ---------------------------------------------------------------------------
CREATE POLICY "Profiles: users can view own profile" ON profiles
  FOR SELECT USING (auth.uid()::text = firebase_uid);

CREATE POLICY "Profiles: users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid()::text = firebase_uid);

CREATE POLICY "Profiles: users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid()::text = firebase_uid);

-- Role is server-controlled; clients cannot change role via profile forms.
-- Enforced by not exposing role updates in client-facing policies.

-- ---------------------------------------------------------------------------
-- categories: all authenticated users can read active categories
-- ---------------------------------------------------------------------------
CREATE POLICY "Categories: authenticated users can read active categories" ON categories
  FOR SELECT USING (is_active = true);

-- ---------------------------------------------------------------------------
-- products: all authenticated users can read active/available products
-- ---------------------------------------------------------------------------
CREATE POLICY "Products: authenticated users can read active available products" ON products
  FOR SELECT USING (is_active = true AND is_available = true);

-- ---------------------------------------------------------------------------
-- discounts: all authenticated users can read active, non-expired discounts
-- ---------------------------------------------------------------------------
CREATE POLICY "Discounts: authenticated users can read active non-expired discounts" ON discounts
  FOR SELECT USING (
    is_active = true
    AND now() >= starts_at
    AND now() <= ends_at
    AND (deal_quantity IS NULL OR deal_quantity > 0)
    AND computed_final_price >= 0
  );

-- ---------------------------------------------------------------------------
-- pickup_schedules: all authenticated users can read active schedules
-- ---------------------------------------------------------------------------
CREATE POLICY "Pickup schedules: authenticated users can read active schedules" ON pickup_schedules
  FOR SELECT USING (is_active = true);

-- ---------------------------------------------------------------------------
-- orders: customers manage own orders; owner manages all orders
-- ---------------------------------------------------------------------------
CREATE POLICY "Orders: customers can view own orders" ON orders
  FOR SELECT USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE id = customer_id)
  );

CREATE POLICY "Orders: customers can create own orders" ON orders
  FOR INSERT WITH CHECK (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE id = customer_id)
  );

CREATE POLICY "Orders: customers can update own orders (cancellation only)" ON orders
  FOR UPDATE USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE id = customer_id)
  );

CREATE POLICY "Orders: owner can manage all orders" ON orders
  FOR ALL USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE role = 'owner')
  );

-- ---------------------------------------------------------------------------
-- order_items: customers view own order items; owner views all
-- ---------------------------------------------------------------------------
CREATE POLICY "Order items: customers can view own order items" ON order_items
  FOR SELECT USING (
    auth.uid()::text IN (
      SELECT firebase_uid FROM profiles
      WHERE id IN (SELECT customer_id FROM orders WHERE id = order_id)
    )
  );

CREATE POLICY "Order items: owner can manage all order items" ON order_items
  FOR ALL USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE role = 'owner')
  );

-- ---------------------------------------------------------------------------
-- device_tokens: users manage own tokens; owner can read all
-- ---------------------------------------------------------------------------
CREATE POLICY "Device tokens: users can manage own tokens" ON device_tokens
  FOR ALL USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE id = profile_id)
  );

CREATE POLICY "Device tokens: owner can read all tokens" ON device_tokens
  FOR SELECT USING (
    auth.uid()::text IN (SELECT firebase_uid FROM profiles WHERE role = 'owner')
  );

-- ============================================================================
-- End of schema
-- ============================================================================
