-- APS EV Solution: run this whole file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;

create or replace function public.is_aps_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.admin_users where user_id = auth.uid()); $$;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in ('Battery','BMS','Charger','Accessories')),
  price numeric(12,2) not null check (price >= 0),
  original_price numeric(12,2) check (original_price is null or original_price >= 0),
  description text not null default '',
  image_url text,
  art_key text not null default 'pack' check (art_key in ('pack','bms','chg')),
  color text not null default '#0f7a5a',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.products enable row level security;

drop policy if exists "Anyone can read active products" on public.products;
create policy "Anyone can read active products" on public.products for select using (is_active = true or public.is_aps_admin());
drop policy if exists "Admins can insert products" on public.products;
create policy "Admins can insert products" on public.products for insert to authenticated with check (public.is_aps_admin());
drop policy if exists "Admins can update products" on public.products;
create policy "Admins can update products" on public.products for update to authenticated using (public.is_aps_admin()) with check (public.is_aps_admin());
drop policy if exists "Admins can delete products" on public.products;
create policy "Admins can delete products" on public.products for delete to authenticated using (public.is_aps_admin());

drop policy if exists "Admins can read own admin row" on public.admin_users;
create policy "Admins can read own admin row" on public.admin_users for select to authenticated using (user_id = auth.uid());

-- Prevent duplicate product names when the seed script is run again.
create unique index if not exists products_name_unique on public.products (lower(name));

-- Seed the current 12 website products. Safe to run more than once.
insert into public.products (name,category,price,original_price,description,art_key,color) values
('Lithium Battery 48V 30Ah','Battery',21500,24000,'Li-ion pack for e-scooters with smart BMS. 800+ cycles, 1 year warranty.','pack','#0f7a5a'),
('LFP Battery 60V 40Ah','Battery',32500,36000,'Safe LiFePO4 chemistry, long life, ideal for e-bikes and e-rickshaw loaders.','pack','#2a6fb0'),
('Lithium Battery 72V 50Ah','Battery',46000,51000,'High-power pack for performance scooters and 3-wheelers with heavy duty BMS.','pack','#b4541a'),
('Smart BMS 16S 60A (Bluetooth)','BMS',4200,5000,'App-monitored BMS with balancing, temperature sensors and short-circuit protection.','bms','#0f7a5a'),
('Smart BMS 20S 100A','BMS',6800,7600,'High-current BMS for 72V systems. Active balancing and over-current cut-off.','bms','#7a3fb0'),
('Fast Charger 48V 10A','Charger',3600,4200,'Auto cut-off intelligent charger with LED indicator and cooling fan.','chg','#c9302c'),
('Lithium Battery 48V 20Ah','Battery',15500,17500,'Compact Li-ion pack for light e-scooters and cycles with built-in BMS.','pack','#0e7490'),
('LFP Battery 72V 30Ah','Battery',38500,42000,'Long-life LiFePO4 pack, stable under heavy load and hot weather.','pack','#7a3fb0'),
('Smart BMS 13S 40A','BMS',2900,3400,'Reliable BMS for 48V packs with balancing and thermal protection.','bms','#b4541a'),
('Heavy Duty BMS 24S 150A','BMS',9800,11000,'For high-power controllers. Bluetooth app, active balancing, strong MOSFETs.','bms','#0e7490'),
('Fast Charger 60V 8A','Charger',3900,4500,'Smart charger with auto cut-off, LED display and overheat protection.','chg','#2a6fb0'),
('Fast Charger 72V 10A','Charger',4600,5200,'High-output charger for 72V packs. Quiet fan and short-circuit safety.','chg','#7a3fb0')
on conflict do nothing;

-- After creating your first Supabase Auth user, replace the email below and run:
-- insert into public.admin_users (user_id)
-- select id from auth.users where email = 'YOUR_ADMIN_EMAIL';
