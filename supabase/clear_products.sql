-- Xoa san pham trong kho cua tai khoan LaryStock nay.
-- Cau hinh gia chung trong pricing_settings va anh trong Storage duoc giu lai.
delete from public.products
where user_id in (
  select id
  from auth.users
  where lower(email) = lower('luongdaiphat123@gmail.com')
);
