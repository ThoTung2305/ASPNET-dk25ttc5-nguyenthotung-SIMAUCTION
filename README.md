# ĐỒ ÁN CHUYÊN ĐỀ ASP.NET: XÂY DỰNG WEBSITE ĐẤU GIÁ SIM SỐ ĐẸP TRỰC TUYẾN

> **Repository:** `ASPNET-dk25ttc5-nguyenthotung-SIMAUCTION`  
> **Trường:** Đại Học Trà Vinh – **Khoa:** Công Nghệ Thông Tin  
> **Giảng viên hướng dẫn:** TS. Nguyễn Nhứt Lam  
> **Sinh viên thực hiện:** Nguyễn Thọ Tùng – **MSSV:** 170125383 – **Lớp:** DK25TTC5  
> **Email liên hệ:** `tungnt230582@tvu-onschool.edu.vn` | **Điện thoại:** `0976572020`  

---

## 1. Giới thiệu đề tài
Dự án nghiên cứu và hiện thực hóa hệ thống **Website đấu giá SIM số đẹp trực tuyến** ứng dụng công nghệ **ASP.NET Core 8**, **SignalR**, **Redis Distributed Caching & RedLock**, và **SQL Server 2022**. Hệ thống giải quyết triệt để bài toán xử lý tranh chấp đặt giá đồng thời (Race Condition), giảm thiểu độ trễ cập nhật bảng giá theo thời gian thực (Real-time Latency < 50ms), cơ chế chống "bắn tỉa phút chót" (Soft Close), và tích hợp ví ký quỹ đặt cọc - thanh toán qua cổng VNPay Sandbox.

---

## 2. Cấu trúc thư mục gói nộp bài (Theo quy định)

```text
├── docker/                 # docker-compose.yml khởi chạy SQL Server 2022 & Redis 7.2
├── progress-report/        # Báo cáo tiến độ thực hiện đồ án hàng tuần
├── scr/                    # Mã nguồn Clean Architecture (.NET 8 - ĐÃ XÓA bin, obj)
│   ├── SimAuction.sln
│   ├── SimAuction.Domain/
│   ├── SimAuction.Application/
│   ├── SimAuction.Infrastructure/
│   └── SimAuction.WebApi/
├── setup/                  # Script CSDL (seed_data.sql) tạo bảng & nạp dữ liệu mẫu
├── soft/                   # Kịch bản kiểm thử tải k6 (k6-loadtest.js)
├── thesis/                 # Báo cáo kỹ thuật (.DOCX / .PDF), Slide (.PPTX), hình minh họa
└── README.md               # Hướng dẫn cài đặt và chạy chương trình
```

---

## 3. Hướng dẫn cài đặt và chạy chương trình

### Yêu cầu môi trường
- **.NET 8.0 SDK** trở lên
- **Docker Desktop** (hoặc SQL Server 2022 + Redis Server cục bộ)

### Bước 1: Khởi tạo SQL Server 2022 và Redis bằng Docker
```bash
cd docker
docker compose up -d
```

### Bước 2: Khởi tạo Cơ sở dữ liệu bằng Script SQL
Chạy file `setup/seed_data.sql` trên SQL Server Management Studio (SSMS) hoặc `sqlcmd` để tạo Database `SimAuctionDb`, toàn bộ các bảng (`AspNetUsers`, `Categories`, `SimCards`, `Auctions`, `Bids`, `Deposits`, `WalletTransactions`) và nạp dữ liệu mẫu:
```bash
sqlcmd -S localhost,1433 -U sa -P "YourStrong@Password123" -i setup/seed_data.sql
```

### Bước 3: Khôi phục gói thư viện và chạy Web API
```bash
cd scr/SimAuction.WebApi
dotnet restore
dotnet run
```
- Truy cập **Swagger UI**: `https://localhost:7001/swagger`
- Truy cập **Giao diện Live Room**: `https://localhost:7001`
