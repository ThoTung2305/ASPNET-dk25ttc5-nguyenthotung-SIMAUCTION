-- =================================================================================
-- SCRIPT TẠO CƠ SỞ DỮ LIỆU & NẠP DỮ LIỆU MẪU (FULL SCHEMA + SEED DATA)
-- ĐỀ TÀI: WEBSITE ĐẤU GIÁ SIM SỐ ĐẸP TRỰC TUYẾN BẰNG CÔNG NGHỆ ASP.NET CORE
-- SINH VIÊN: NGUYỄN THỌ TÙNG | MSSV: 170125383 | LỚP: DK25TTC5
-- TRƯỜNG: ĐẠI HỌC TRÀ VINH | GVHD: TS. NGUYỄN NHỨT LAM
-- =================================================================================

USE [master];
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'SimAuctionDb')
BEGIN
    CREATE DATABASE [SimAuctionDb];
END
GO

USE [SimAuctionDb];
GO

-- 1. Bảng Users (Mở rộng theo chuẩn ASP.NET Core Identity)
IF OBJECT_ID(N'dbo.AspNetUsers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AspNetUsers (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        FullName NVARCHAR(150) NOT NULL,
        Email NVARCHAR(256) NOT NULL UNIQUE,
        PhoneNumber NVARCHAR(20) NULL,
        WalletBalance DECIMAL(18, 2) NOT NULL DEFAULT 0,
        LockedBalance DECIMAL(18, 2) NOT NULL DEFAULT 0,
        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

-- 2. Bảng Categories (Phân loại SIM số đẹp)
IF OBJECT_ID(N'dbo.Categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categories (
        Id INT NOT NULL PRIMARY KEY,
        Name NVARCHAR(100) NOT NULL,
        Slug NVARCHAR(100) NOT NULL UNIQUE
    );
END
GO

-- 3. Bảng SimCards (Kho SIM số đẹp)
IF OBJECT_ID(N'dbo.SimCards', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SimCards (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        OwnerId UNIQUEIDENTIFIER NOT NULL,
        CategoryId INT NOT NULL,
        SimNumber NVARCHAR(20) NOT NULL UNIQUE,
        Telco NVARCHAR(50) NOT NULL,
        Status INT NOT NULL DEFAULT 0, -- 0: Pending, 1: Verified, 2: Sold
        Description NVARCHAR(500) NULL,
        CONSTRAINT FK_SimCards_Users FOREIGN KEY (OwnerId) REFERENCES dbo.AspNetUsers(Id),
        CONSTRAINT FK_SimCards_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id)
    );
END
GO

-- 4. Bảng Auctions (Phiên đấu giá với RowVersion Optimistic Concurrency)
IF OBJECT_ID(N'dbo.Auctions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Auctions (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        SimCardId UNIQUEIDENTIFIER NOT NULL UNIQUE,
        StartingPrice DECIMAL(18, 2) NOT NULL,
        StepPrice DECIMAL(18, 2) NOT NULL,
        DepositAmount DECIMAL(18, 2) NOT NULL,
        CurrentPrice DECIMAL(18, 2) NOT NULL,
        CurrentWinnerId UNIQUEIDENTIFIER NULL,
        StartTime DATETIME2 NOT NULL,
        EndTime DATETIME2 NOT NULL,
        Status INT NOT NULL DEFAULT 0, -- 0: Scheduled, 1: Active, 2: Closed, 3: Cancelled
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT FK_Auctions_SimCards FOREIGN KEY (SimCardId) REFERENCES dbo.SimCards(Id)
    );
END
GO

-- 5. Bảng Bids (Lịch sử các lượt đặt giá)
IF OBJECT_ID(N'dbo.Bids', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Bids (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        AuctionId UNIQUEIDENTIFIER NOT NULL,
        BidderId UNIQUEIDENTIFIER NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        BidTime DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Bids_Auctions FOREIGN KEY (AuctionId) REFERENCES dbo.Auctions(Id),
        CONSTRAINT FK_Bids_Users FOREIGN KEY (BidderId) REFERENCES dbo.AspNetUsers(Id)
    );
    CREATE INDEX IX_Bids_AuctionId ON dbo.Bids(AuctionId);
END
GO

-- 6. Bảng Deposits (Tiền ký quỹ đặt cọc giữ chỗ)
IF OBJECT_ID(N'dbo.Deposits', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Deposits (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        AuctionId UNIQUEIDENTIFIER NOT NULL,
        UserId UNIQUEIDENTIFIER NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        Status INT NOT NULL DEFAULT 1, -- 1: Held, 2: Refunded, 3: Applied
        DepositedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Deposits_Auctions FOREIGN KEY (AuctionId) REFERENCES dbo.Auctions(Id),
        CONSTRAINT FK_Deposits_Users FOREIGN KEY (UserId) REFERENCES dbo.AspNetUsers(Id)
    );
END
GO

-- 7. Bảng WalletTransactions (Lịch sử giao dịch nạp rút ví qua VNPay)
IF OBJECT_ID(N'dbo.WalletTransactions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.WalletTransactions (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY,
        UserId UNIQUEIDENTIFIER NOT NULL,
        Amount DECIMAL(18, 2) NOT NULL,
        Type NVARCHAR(50) NOT NULL,
        ProviderRef NVARCHAR(100) NULL,
        Status INT NOT NULL DEFAULT 0, -- 0: Pending, 1: Success, 2: Failed
        CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Transactions_Users FOREIGN KEY (UserId) REFERENCES dbo.AspNetUsers(Id)
    );
END
GO

-- =================================================================================
-- NẠP DỮ LIỆU MẪU (SEED DATA)
-- =================================================================================
IF NOT EXISTS (SELECT 1 FROM dbo.Categories)
BEGIN
    INSERT INTO dbo.Categories (Id, Name, Slug) VALUES 
    (1, N'SIM Lục Quý', 'sim-luc-quy'),
    (2, N'SIM Ngũ Quý', 'sim-ngu-quy'),
    (3, N'SIM Tứ Quý', 'sim-tu-quy'),
    (4, N'SIM Thần Tài (39-79)', 'sim-than-tai'),
    (5, N'SIM Lộc Phát (68-86)', 'sim-loc-phat'),
    (6, N'SIM Tiến Đơn / Tiến Đôi', 'sim-tien-len');
END
GO

DECLARE @SellerId UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111111';
DECLARE @Bidder1Id UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222222';
DECLARE @Bidder2Id UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333333333';

IF NOT EXISTS (SELECT 1 FROM dbo.AspNetUsers)
BEGIN
    INSERT INTO dbo.AspNetUsers (Id, FullName, Email, PhoneNumber, WalletBalance, LockedBalance) VALUES
    (@SellerId,  N'Trần Minh Chủ SIM', 'seller.vip@gmail.com', '0988000111', 50000000, 0),
    (@Bidder1Id, N'Nguyễn Thọ Tùng',   'tungnt230582@tvu-onschool.edu.vn', '0976572020', 250000000, 50000000),
    (@Bidder2Id, N'Lê Hoàng Đấu Giá',  'bidder02@gmail.com', '0909123456', 300000000, 50000000);
END
GO

DECLARE @Sim1 UNIQUEIDENTIFIER = 'AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA';
DECLARE @Sim2 UNIQUEIDENTIFIER = 'BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB';
DECLARE @Sim3 UNIQUEIDENTIFIER = 'CCCCCCCC-CCCC-CCCC-CCCC-CCCCCCCCCCCC';

IF NOT EXISTS (SELECT 1 FROM dbo.SimCards)
BEGIN
    INSERT INTO dbo.SimCards (Id, OwnerId, CategoryId, SimNumber, Telco, Status, Description) VALUES
    (@Sim1, '11111111-1111-1111-1111-111111111111', 1, '0988.888.888', 'Viettel', 1, N'SIM Lục quý 8 phát tài phát lộc, chính chủ sang tên trong ngày'),
    (@Sim2, '11111111-1111-1111-1111-111111111111', 2, '0979.797.979', 'Viettel', 1, N'SIM Thần Tài lớn lặp kép đẳng cấp doanh nhân'),
    (@Sim3, '11111111-1111-1111-1111-111111111111', 5, '0968.686.868', 'MobiFone', 1, N'SIM Lộc Phát phong thủy cực đẹp');
END
GO

DECLARE @Auc1 UNIQUEIDENTIFIER = 'DDDDDDDD-DDDD-DDDD-DDDD-DDDDDDDDDDDD';
DECLARE @Auc2 UNIQUEIDENTIFIER = 'EEEEEEEE-EEEE-EEEE-EEEE-EEEEEEEEEEEE';

IF NOT EXISTS (SELECT 1 FROM dbo.Auctions)
BEGIN
    INSERT INTO dbo.Auctions (Id, SimCardId, StartingPrice, StepPrice, DepositAmount, CurrentPrice, CurrentWinnerId, StartTime, EndTime, Status) VALUES
    (@Auc1, @Sim1, 500000000, 10000000, 50000000, 520000000, '22222222-2222-2222-2222-222222222222', DATEADD(HOUR, -1, SYSUTCDATETIME()), DATEADD(HOUR, 2, SYSUTCDATETIME()), 1),
    (@Auc2, @Sim2, 150000000, 5000000,  15000000, 150000000, NULL, SYSUTCDATETIME(), DATEADD(HOUR, 5, SYSUTCDATETIME()), 1);
END
GO

PRINT N'Đã khởi tạo Schema và nạp dữ liệu mẫu SimAuctionDb thành công!';
