// Profiles table is created by Supabase Auth, so we only add custom fields


-- ============================================================
-- ROOMS TABLE
-- ============================================================
create table rooms (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  location text not null check (location in ('kaghan', 'shogran')),
  category text not null check (category in ('basic', 'vip', 'deluxe')),
  bed_type text not null check (bed_type in ('1-bed', '2-bed')),
  price_per_night numeric(10,2) not null,
  description text,
  image_url text,
  is_active boolean default true,
  created_at timestamptz default now()
);

alter table rooms enable row level security;

-- Anyone (including guests) can view active rooms
create policy "Anyone can view rooms" on rooms
  for select using (is_active = true);

-- Only admin can insert/update/delete rooms
create policy "Admin can manage rooms" on rooms
  for all using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid()
      and profiles.role = 'admin'
    )
  );


-- ============================================================
-- BOOKINGS TABLE
-- ============================================================
create table bookings (
  id uuid default gen_random_uuid() primary key,
  room_id uuid references rooms(id) on delete cascade not null,
  user_id uuid references profiles(id) on delete cascade not null,
  check_in date not null,
  check_out date not null,
  status text not null default 'pending'
    check (status in ('pending', 'confirmed', 'cancelled', 'rejected')),
  total_price numeric(10,2) not null,
  payment_screenshot_url text,
  refund_percentage integer,
  cancellation_reason text,
  created_at timestamptz default now()
);

alter table bookings enable row level security;

-- Users can view their own bookings
create policy "Users can view own bookings" on bookings
  for select using (auth.uid() = user_id);

-- Users can create bookings
create policy "Users can create bookings" on bookings
  for insert with check (auth.uid() = user_id);

-- Users can update their own bookings (for cancellation & uploading screenshot)
create policy "Users can update own bookings" on bookings
  for update using (auth.uid() = user_id);

-- Managers can view bookings for their branch
create policy "Managers can view branch bookings" on bookings
  for select using (
    exists (
      select 1 from profiles p
      join rooms r on r.id = bookings.room_id
      where p.id = auth.uid()
      and p.role = 'manager'
      and p.branch = r.location
    )
  );

-- Managers can update booking status (confirm/reject)
create policy "Managers can update booking status" on bookings
  for update using (
    exists (
      select 1 from profiles p
      join rooms r on r.id = bookings.room_id
      where p.id = auth.uid()
      and p.role = 'manager'
      and p.branch = r.location
    )
  );

-- Admin can do everything
create policy "Admin can manage all bookings" on bookings
  for all using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid()
      and profiles.role = 'admin'
    )
  );


-- ============================================================
-- DISCOUNTS TABLE
-- ============================================================
create table discounts (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text,
  discount_percentage integer not null check (discount_percentage between 1 and 100),
  valid_from date not null,
  valid_until date not null,
  is_active boolean default true,
  created_at timestamptz default now()
);

alter table discounts enable row level security;

-- Anyone can view active discounts
create policy "Anyone can view discounts" on discounts
  for select using (is_active = true);

-- Admin can manage discounts
create policy "Admin can manage discounts" on discounts
  for all using (
    exists (
      select 1 from profiles
      where profiles.id = auth.uid()
      and profiles.role = 'admin'
    )
  );


-- ============================================================
-- SEED: 42 ROOMS (21 Kaghan + 21 Shogran)
-- Kaghan: Basic 1-bed x5, Basic 2-bed x4, VIP 1-bed x4,
--         VIP 2-bed x4, Deluxe 1-bed x2, Deluxe 2-bed x2 = 21
-- Shogran: same distribution = 21
-- ============================================================

insert into rooms (name, location, category, bed_type, price_per_night, description) values

-- KAGHAN - Basic 1-Bed (5 rooms)
('Kaghan Basic 101', 'kaghan', 'basic', '1-bed', 3000, 'Cozy single-bed room with mountain view'),
('Kaghan Basic 102', 'kaghan', 'basic', '1-bed', 3000, 'Cozy single-bed room with garden view'),
('Kaghan Basic 103', 'kaghan', 'basic', '1-bed', 3000, 'Comfortable room on ground floor'),
('Kaghan Basic 104', 'kaghan', 'basic', '1-bed', 3000, 'Comfortable room on first floor'),
('Kaghan Basic 105', 'kaghan', 'basic', '1-bed', 3000, 'Standard room with attached bath'),

-- KAGHAN - Basic 2-Bed (4 rooms)
('Kaghan Basic 106', 'kaghan', 'basic', '2-bed', 5000, 'Double room ideal for couples or friends'),
('Kaghan Basic 107', 'kaghan', 'basic', '2-bed', 5000, 'Double room with valley view'),
('Kaghan Basic 108', 'kaghan', 'basic', '2-bed', 5000, 'Spacious double room ground floor'),
('Kaghan Basic 109', 'kaghan', 'basic', '2-bed', 5000, 'Spacious double room first floor'),

-- KAGHAN - VIP 1-Bed (4 rooms)
('Kaghan VIP 201', 'kaghan', 'vip', '1-bed', 6000, 'VIP room with premium furnishing and mountain view'),
('Kaghan VIP 202', 'kaghan', 'vip', '1-bed', 6000, 'VIP room with AC and flat-screen TV'),
('Kaghan VIP 203', 'kaghan', 'vip', '1-bed', 6000, 'VIP room with private balcony'),
('Kaghan VIP 204', 'kaghan', 'vip', '1-bed', 6000, 'VIP corner room with panoramic view'),

-- KAGHAN - VIP 2-Bed (4 rooms)
('Kaghan VIP 205', 'kaghan', 'vip', '2-bed', 9000, 'Spacious VIP double room with lounge area'),
('Kaghan VIP 206', 'kaghan', 'vip', '2-bed', 9000, 'VIP double with premium valley view'),
('Kaghan VIP 207', 'kaghan', 'vip', '2-bed', 9000, 'VIP double with private balcony'),
('Kaghan VIP 208', 'kaghan', 'vip', '2-bed', 9000, 'VIP double corner room'),

-- KAGHAN - Deluxe 1-Bed (2 rooms)
('Kaghan Deluxe 301', 'kaghan', 'deluxe', '1-bed', 10000, 'Luxury deluxe room with full mountain panorama'),
('Kaghan Deluxe 302', 'kaghan', 'deluxe', '1-bed', 10000, 'Luxury deluxe room with premium amenities'),

-- KAGHAN - Deluxe 2-Bed (2 rooms)
('Kaghan Deluxe 303', 'kaghan', 'deluxe', '2-bed', 15000, 'Premium deluxe suite for families'),
('Kaghan Deluxe 304', 'kaghan', 'deluxe', '2-bed', 15000, 'Premium deluxe suite with private lounge'),

-- SHOGRAN - Basic 1-Bed (5 rooms)
('Shogran Basic 101', 'shogran', 'basic', '1-bed', 3000, 'Cozy single room with Shogran meadow view'),
('Shogran Basic 102', 'shogran', 'basic', '1-bed', 3000, 'Comfortable room near the forest trail'),
('Shogran Basic 103', 'shogran', 'basic', '1-bed', 3000, 'Standard room on ground floor'),
('Shogran Basic 104', 'shogran', 'basic', '1-bed', 3000, 'Standard room on first floor'),
('Shogran Basic 105', 'shogran', 'basic', '1-bed', 3000, 'Compact room with attached bath'),

-- SHOGRAN - Basic 2-Bed (4 rooms)
('Shogran Basic 106', 'shogran', 'basic', '2-bed', 5000, 'Double room with meadow view'),
('Shogran Basic 107', 'shogran', 'basic', '2-bed', 5000, 'Double room ideal for small families'),
('Shogran Basic 108', 'shogran', 'basic', '2-bed', 5000, 'Spacious double on ground floor'),
('Shogran Basic 109', 'shogran', 'basic', '2-bed', 5000, 'Spacious double on first floor'),

-- SHOGRAN - VIP 1-Bed (4 rooms)
('Shogran VIP 201', 'shogran', 'vip', '1-bed', 6000, 'VIP room with Makra Peak view'),
('Shogran VIP 202', 'shogran', 'vip', '1-bed', 6000, 'VIP room with premium furnishing'),
('Shogran VIP 203', 'shogran', 'vip', '1-bed', 6000, 'VIP room with private balcony'),
('Shogran VIP 204', 'shogran', 'vip', '1-bed', 6000, 'VIP corner room with panoramic meadow view'),

-- SHOGRAN - VIP 2-Bed (4 rooms)
('Shogran VIP 205', 'shogran', 'vip', '2-bed', 9000, 'Spacious VIP double with lounge area'),
('Shogran VIP 206', 'shogran', 'vip', '2-bed', 9000, 'VIP double with Makra Peak view'),
('Shogran VIP 207', 'shogran', 'vip', '2-bed', 9000, 'VIP double with private balcony'),
('Shogran VIP 208', 'shogran', 'vip', '2-bed', 9000, 'VIP double corner suite'),

-- SHOGRAN - Deluxe 1-Bed (2 rooms)
('Shogran Deluxe 301', 'shogran', 'deluxe', '1-bed', 10000, 'Luxury room with full Makra Peak panorama'),
('Shogran Deluxe 302', 'shogran', 'deluxe', '1-bed', 10000, 'Luxury room with premium amenities and meadow view'),

-- SHOGRAN - Deluxe 2-Bed (2 rooms)
('Shogran Deluxe 303', 'shogran', 'deluxe', '2-bed', 15000, 'Premium deluxe suite for families'),
('Shogran Deluxe 304', 'shogran', 'deluxe', '2-bed', 15000, 'Premium deluxe suite with private lounge');
