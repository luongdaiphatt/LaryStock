create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 240),
  sku text,
  quantity integer not null default 0 check (quantity >= 0),
  cost_price numeric(14,2) not null default 0 check (cost_price >= 0),
  sale_price numeric(14,2) not null default 0 check (sale_price >= 0),
  target_net_margin_percent numeric(5,2) not null default 20 check (target_net_margin_percent between 0 and 99.99),
  fee_percent numeric(5,2) not null default 15 check (fee_percent between 0 and 100),
  other_cost numeric(14,2) not null default 0 check (other_cost >= 0),
  tax_percent numeric(5,2) not null default 1.5 check (tax_percent between 0 and 100),
  piship_fee numeric(14,2) not null default 1620 check (piship_fee >= 0),
  shopee_service_fee numeric(14,2) not null default 3000 check (shopee_service_fee >= 0),
  voucher_extra_percent numeric(5,2) not null default 3 check (voucher_extra_percent between 0 and 100),
  voucher_extra_cap numeric(14,2) not null default 50000 check (voucher_extra_cap >= 0),
  fixed_overhead numeric(14,2) not null default 0 check (fixed_overhead >= 0),
  employee_bonus_percent numeric(5,2) not null default 1 check (employee_bonus_percent between 0 and 100),
  discount_percent numeric(5,2) not null default 1 check (discount_percent between 0 and 100),
  affiliate_percent numeric(5,2) not null default 0 check (affiliate_percent between 0 and 100),
  ads_percent numeric(5,2) not null default 10 check (ads_percent between 0 and 100),
  packaging_percent numeric(5,2) not null default 1 check (packaging_percent between 0 and 100),
  pricing_note text,
  image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Recreate legacy pricing columns temporarily so repeated runs can migrate old rows safely.
alter table public.products add column if not exists fee_percent numeric(5,2) not null default 15 check (fee_percent between 0 and 100);
alter table public.products add column if not exists other_cost numeric(14,2) not null default 0 check (other_cost >= 0);
alter table public.products alter column fee_percent set default 15;
alter table public.products add column if not exists target_net_margin_percent numeric(5,2) not null default 20 check (target_net_margin_percent between 0 and 99.99);
alter table public.products add column if not exists tax_percent numeric(5,2) not null default 1.5 check (tax_percent between 0 and 100);
alter table public.products add column if not exists piship_fee numeric(14,2) not null default 1620 check (piship_fee >= 0);
alter table public.products add column if not exists shopee_service_fee numeric(14,2) not null default 3000 check (shopee_service_fee >= 0);
alter table public.products add column if not exists voucher_extra_percent numeric(5,2) not null default 3 check (voucher_extra_percent between 0 and 100);
alter table public.products add column if not exists voucher_extra_cap numeric(14,2) not null default 50000 check (voucher_extra_cap >= 0);
alter table public.products add column if not exists fixed_overhead numeric(14,2) not null default 0 check (fixed_overhead >= 0);
alter table public.products add column if not exists employee_bonus_percent numeric(5,2) not null default 1 check (employee_bonus_percent between 0 and 100);
alter table public.products add column if not exists discount_percent numeric(5,2) not null default 1 check (discount_percent between 0 and 100);
alter table public.products add column if not exists affiliate_percent numeric(5,2) not null default 0 check (affiliate_percent between 0 and 100);
alter table public.products add column if not exists ads_percent numeric(5,2) not null default 10 check (ads_percent between 0 and 100);
alter table public.products add column if not exists packaging_percent numeric(5,2) not null default 1 check (packaging_percent between 0 and 100);

-- One owner-scoped pricing configuration is shared by every product in the shop.
create table if not exists public.pricing_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  target_net_margin_percent numeric(5,2) not null default 20 check (target_net_margin_percent between 0 and 99.99),
  fee_percent numeric(5,2) not null default 15 check (fee_percent between 0 and 100),
  other_cost numeric(14,2) not null default 0 check (other_cost >= 0),
  tax_percent numeric(5,2) not null default 1.5 check (tax_percent between 0 and 100),
  piship_fee numeric(14,2) not null default 1620 check (piship_fee >= 0),
  shopee_service_fee numeric(14,2) not null default 3000 check (shopee_service_fee >= 0),
  voucher_extra_percent numeric(5,2) not null default 3 check (voucher_extra_percent between 0 and 100),
  voucher_extra_cap numeric(14,2) not null default 50000 check (voucher_extra_cap >= 0),
  fixed_overhead numeric(14,2) not null default 0 check (fixed_overhead >= 0),
  employee_bonus_percent numeric(5,2) not null default 1 check (employee_bonus_percent between 0 and 100),
  discount_percent numeric(5,2) not null default 1 check (discount_percent between 0 and 100),
  affiliate_percent numeric(5,2) not null default 0 check (affiliate_percent between 0 and 100),
  ads_percent numeric(5,2) not null default 10 check (ads_percent between 0 and 100),
  packaging_percent numeric(5,2) not null default 1 check (packaging_percent between 0 and 100),
  updated_at timestamptz not null default now()
);
insert into public.pricing_settings (user_id,target_net_margin_percent,fee_percent,other_cost,tax_percent,piship_fee,shopee_service_fee,voucher_extra_percent,voucher_extra_cap,fixed_overhead,employee_bonus_percent,discount_percent,affiliate_percent,ads_percent,packaging_percent)
select distinct on (p.user_id) p.user_id,p.target_net_margin_percent,p.fee_percent,p.other_cost,p.tax_percent,p.piship_fee,p.shopee_service_fee,p.voucher_extra_percent,p.voucher_extra_cap,p.fixed_overhead,p.employee_bonus_percent,p.discount_percent,p.affiliate_percent,p.ads_percent,p.packaging_percent
from public.products p order by p.user_id,p.updated_at desc
on conflict (user_id) do nothing;
alter table public.products
  drop column if exists target_net_margin_percent,
  drop column if exists fee_percent,
  drop column if exists other_cost,
  drop column if exists tax_percent,
  drop column if exists piship_fee,
  drop column if exists shopee_service_fee,
  drop column if exists voucher_extra_percent,
  drop column if exists voucher_extra_cap,
  drop column if exists fixed_overhead,
  drop column if exists employee_bonus_percent,
  drop column if exists discount_percent,
  drop column if exists affiliate_percent,
  drop column if exists ads_percent,
  drop column if exists packaging_percent;

create index if not exists products_user_created_idx on public.products(user_id, created_at desc);
create index if not exists products_name_search_idx on public.products using gin (to_tsvector('simple', name));
alter table public.products enable row level security;
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.products to authenticated;
alter table public.pricing_settings enable row level security;
grant select, insert, update, delete on table public.pricing_settings to authenticated;
drop policy if exists "Users can manage own pricing settings" on public.pricing_settings;
create policy "Users can manage own pricing settings" on public.pricing_settings for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "Users can read own products" on public.products;
create policy "Users can read own products" on public.products for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can insert own products" on public.products;
create policy "Users can insert own products" on public.products for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can update own products" on public.products;
create policy "Users can update own products" on public.products for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "Users can delete own products" on public.products;
create policy "Users can delete own products" on public.products for delete to authenticated using ((select auth.uid()) = user_id);
drop function if exists public.replace_my_products(jsonb);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp','image/gif','application/octet-stream'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = excluded.allowed_mime_types;
drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images" on storage.objects for select using (bucket_id = 'product-images');
drop policy if exists "Users can upload own product images" on storage.objects;
create policy "Users can upload own product images" on storage.objects for insert to authenticated with check (bucket_id = 'product-images' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "Users can update own product images" on storage.objects;
create policy "Users can update own product images" on storage.objects for update to authenticated using (bucket_id = 'product-images' and (storage.foldername(name))[1] = (select auth.uid())::text) with check (bucket_id = 'product-images' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "Users can delete own product images" on storage.objects;
create policy "Users can delete own product images" on storage.objects for delete to authenticated using (bucket_id = 'product-images' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Restrict Auth signup at the database boundary to the owner's address.
create or replace function public.restrict_larystock_signup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if lower(coalesce(new.email, '')) <> 'luongdaiphat123@gmail.com' then
    raise exception 'This email is not allowed to create a LaryStock account.';
  end if;
  return new;
end;
$$;

drop trigger if exists restrict_larystock_signup on auth.users;
create trigger restrict_larystock_signup
before insert on auth.users

for each row execute function public.restrict_larystock_signup();
