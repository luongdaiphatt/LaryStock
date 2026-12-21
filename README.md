# LaryStock

Ứng dụng quản lý kho Shopee với Next.js, Supabase Auth, PostgreSQL RLS và Storage. Dữ liệu mỗi tài khoản được cô lập theo `user_id`; ảnh nằm trong bucket `product-images`.

## Chạy cục bộ

1. Cài Node.js 20.9 trở lên và tạo dự án Supabase.
2. Trong Supabase SQL Editor, chạy toàn bộ `supabase/schema.sql`.
3. Tạo `.env.local` từ `.env.example`, điền Project URL và anon/publishable key trong Project Settings → API.
4. Cài dependencies và chạy:

```bash
npm install
npm run dev
```

Mở `http://localhost:3000`. Màn hình đăng nhập có nút tạo tài khoản, chỉ cho phép `luongdaiphat123@gmail.com`. `supabase/schema.sql` cài trigger database để từ chối đăng ký địa chỉ khác. Trong Supabase Dashboard → Authentication → Providers → Email, bật xác nhận email để chỉ chủ hộp thư có thể kích hoạt tài khoản. Sau khi chạy schema, đăng ký bằng email đó và kiểm tra email xác nhận.

## Storage

SQL schema tạo bucket public `product-images`, giới hạn file 5 MB và cho phép MIME ảnh phổ biến cùng `application/octet-stream` để tương thích với file ZIP. Importer vẫn gán MIME ảnh theo phần mở rộng trước khi upload. Public chỉ cho phép đọc URL ảnh; upload/sửa/xóa yêu cầu đăng nhập và đường dẫn bắt đầu bằng ID người dùng. `image_url` lưu public URL trong bảng sản phẩm.

## Deploy lên Vercel

Import repository trong Vercel, đặt framework preset Next.js và thêm `NEXT_PUBLIC_SUPABASE_URL` cùng `NEXT_PUBLIC_SUPABASE_ANON_KEY` trong Environment Variables cho Production/Preview. Deploy. Trong Supabase Auth URL Configuration, cập nhật Site URL và Redirect URLs tới domain Vercel. Không đặt service role key vào frontend.

## Nghiệp vụ / xuất file

- Công thức P&L: lãi gộp = giá bán − giá nhập. Lãi ròng/đơn = lãi gộp − thuế hộ kinh doanh − phí cố định Shopee − Piship − phí hạ tầng − Voucher Extra − chi phí cố định phân bổ − thưởng doanh số − voucher giảm giá − affiliate − quảng cáo − đóng gói − chi phí khác. Voucher Extra được giới hạn bởi mức trần cấu hình.
- Dashboard tính lãi ròng dự kiến bằng lãi ròng/đơn × số lượng tồn. Biên lãi gộp = lãi gộp / giá bán; biên lãi ròng = lãi ròng / giá bán. Sheet P&L dùng một số tỷ lệ tham khảo; cấu hình phí Shopee có thể chỉnh theo ngành hàng.
- Tất cả tỷ lệ và chi phí P&L nằm trong một cấu hình chung trong bảng `pricing_settings`, áp dụng thống nhất cho mọi sản phẩm thuộc tài khoản. Biểu mẫu sản phẩm chỉ lưu thông tin riêng như giá vốn, giá bán và số lượng.
- Có thể đặt biên lãi ròng mục tiêu chung để tính ngược giá bán đề xuất cho từng sản phẩm. Công thức tính các phí phần trăm, chi phí cố định theo đơn và mức trần Voucher Extra; người dùng chọn áp dụng giá đề xuất hoặc nhập giá bán thủ công.
- Sau khi cập nhật phiên bản này, chạy lại toàn bộ `supabase/schema.sql` trong SQL Editor. Schema tạo bảng cài đặt chung, RLS theo tài khoản và chuyển cấu hình gần nhất từ sản phẩm cũ nếu có.
- Nhập kho, xuất kho, sửa tồn kho dùng điều chỉnh số lượng trực tiếp; dữ liệu vẫn được RLS bảo vệ theo tài khoản.
- CSV có UTF-8 BOM và public URL ảnh. XLSX nhúng ảnh từ URL khi trình duyệt tải được ảnh; ảnh có thể không nhúng được nếu mạng hoặc chính sách trình duyệt chặn request.
- Có thể nhập hàng loạt bằng nút **Thêm nhanh CSV**. Tải mẫu CSV trong giao diện; hỗ trợ cột `Image URL`, `Product name`, `SKU`, `Quantity`, `Cost price`, `Sale price`, `Pricing formula` và các tiêu đề tiếng Việt tương ứng. Có thể chọn một CSV độc lập hoặc ZIP chứa CSV cùng ảnh; ảnh trong ZIP được tải lên Supabase Storage khi import. CSV độc lập dùng URL ảnh công khai.
- Thanh công cụ gộp nhập CSV/ZIP, tải mẫu CSV và xuất CSV/Excel vào menu **Nhập / Xuất**. Có thể xóa sản phẩm hàng loạt riêng bằng câu lệnh trong `supabase/clear_products.sql`.
- Tự động lấy cả danh mục từ một shop Shopee cần Shopee Open Platform, ứng dụng nhà phát triển và chủ shop ủy quyền quyền Product. Lấy dữ liệu trực tiếp bằng cách cào trang công khai không được tích hợp vì trang có thể chặn truy cập và dữ liệu thay đổi. Tài liệu: [Shopee Open Platform authorization](https://open.shopee.com/developer-guide/20).
- Tạo tài khoản riêng cho từng người dùng để kho được tách biệt. Muốn chia sẻ một kho cho nhiều người, cần bổ sung mô hình workspace/membership và policy tương ứng.
