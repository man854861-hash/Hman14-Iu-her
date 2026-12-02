HUUMAN QUIZ – IUHER (bản nâng cấp mẫu)
========================================

THÀNH PHẦN
- index.html: giao diện đăng nhập, tạo đề, làm đề, ghi nhận lượt làm, AI tạo câu hỏi, dashboard admin.
- supabase-schema.sql: bảng dữ liệu, đăng nhập, phân quyền và chính sách RLS.
- supabase/functions/generate-quiz/index.ts: Edge Function gọi AI an toàn phía máy chủ.

CÀI ĐẶT
1. Tạo dự án Supabase miễn phí tại https://supabase.com.
2. Vào SQL Editor, chạy toàn bộ supabase-schema.sql.
3. Đăng ký tài khoản trong website. Trong SQL Editor chạy:
   update public.profiles set role='admin' where email='EMAIL_CUA_BAN';
   Thay EMAIL_CUA_BAN bằng email tài khoản quản trị.
4. Lấy Project URL và anon/public key trong Supabase Project Settings > API.
5. Mở website GitHub Pages, nhập URL và anon key ở màn hình kết nối.
6. Đưa index.html lên repository, ghi đè file cũ và Commit changes.

BẬT AI
1. Cài Supabase CLI và đăng nhập theo hướng dẫn chính thức của Supabase.
2. Deploy function: supabase functions deploy generate-quiz
3. Đặt khóa máy chủ: supabase secrets set OPENAI_API_KEY=...
4. Bật xác thực JWT cho function (mặc định) và chỉ gọi khi người dùng đã đăng nhập.
LƯU Ý: API AI có thể tính phí; khóa chỉ đặt trong Supabase Secrets, tuyệt đối không chèn vào index.html/GitHub.

ĐỊNH DẠNG CÂU HỎI
[
 {"question":"Thủ đô Việt Nam là?","options":["Huế","Hà Nội","Đà Nẵng","TP.HCM"],"answer":1,"explanation":"Hà Nội là thủ đô Việt Nam."}
]

GIỚI HẠN VÀ BẢO MẬT
- Đây là bản nâng cấp mẫu độc lập, không tự động giữ dữ liệu cũ đang lưu trong trình duyệt.
- Admin chỉ xem được dữ liệu tập trung sau khi người dùng đăng nhập và các lần làm bài được lưu vào Supabase.
- Người dùng không được tự nâng quyền admin qua giao diện; hãy cấp quyền bằng SQL trong Supabase.
- AI hiện nhận văn bản dán vào ô; chưa tự đọc trực tiếp PDF/DOCX/XLSX. Hãy trích xuất nội dung thành văn bản trước.
- Trước khi dùng chính thức, hãy kiểm thử RLS, đăng ký, đăng nhập và quyền admin bằng tài khoản thử nghiệm.
