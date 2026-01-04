
-- HỆ THỐNG QUẢN LÝ ĐIỂM SINH VIÊN


-- Tạo cơ sở dữ liệu
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'QLDiemSinhVien')
BEGIN
    ALTER DATABASE QLDiemSinhVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLDiemSinhVien;
END
GO

CREATE DATABASE QLDiemSinhVien;
GO

USE QLDiemSinhVien;
GO


-- PHẦN 1: TẠO CÁC BẢNG


-- Bảng KHOA
CREATE TABLE KHOA (
    MaKhoa VARCHAR(10) PRIMARY KEY,
    TenKhoa NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15),
    Email VARCHAR(100),
    TruongKhoa NVARCHAR(100),
    IsDeleted BIT DEFAULT 0
);

-- Bảng LOP
CREATE TABLE LOP (
    MaLop VARCHAR(10) PRIMARY KEY,
    TenLop NVARCHAR(50) NOT NULL,
    KhoaHoc VARCHAR(10) NOT NULL,
    MaKhoa VARCHAR(10) NOT NULL,
    GVCN NVARCHAR(100),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (MaKhoa) REFERENCES KHOA(MaKhoa)
);

-- Bảng SINH_VIEN
CREATE TABLE SINH_VIEN (
    MaSV VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE NOT NULL,
    GioiTinh NVARCHAR(5) CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    DiaChi NVARCHAR(200),
    Email VARCHAR(100) UNIQUE,
    SoDienThoai VARCHAR(15),
    MaLop VARCHAR(10) NOT NULL,
    TinhTrang NVARCHAR(20) DEFAULT N'Đang học' CHECK (TinhTrang IN (N'Đang học', N'Bảo lưu', N'Thôi học', N'Tốt nghiệp')),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (MaLop) REFERENCES LOP(MaLop)
);

-- Bảng GIANG_VIEN
CREATE TABLE GIANG_VIEN (
    MaGV VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE NOT NULL,
    GioiTinh NVARCHAR(5) CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    TrinhDo NVARCHAR(50) CHECK (TrinhDo IN (N'Thạc sĩ', N'Tiến sĩ', N'Giáo sư', N'Phó giáo sư')),
    ChucVu NVARCHAR(50),
    MaKhoa VARCHAR(10) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    SoDienThoai VARCHAR(15),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (MaKhoa) REFERENCES KHOA(MaKhoa)
);

-- Bảng MON_HOC
CREATE TABLE MON_HOC (
    MaMH VARCHAR(10) PRIMARY KEY,
    TenMH NVARCHAR(100) NOT NULL,
    SoTinChi INT NOT NULL CHECK (SoTinChi > 0 AND SoTinChi <= 6),
    HeSo DECIMAL(3,2) DEFAULT 1.0,
    LoaiMon NVARCHAR(20) CHECK (LoaiMon IN (N'Bắt buộc', N'Tự chọn')),
    MaKhoa VARCHAR(10) NOT NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (MaKhoa) REFERENCES KHOA(MaKhoa)
);

-- Bảng MON_HOC_TIEN_QUYET
CREATE TABLE MON_HOC_TIEN_QUYET (
    MaMH VARCHAR(10) NOT NULL,
    MaMHTienQuyet VARCHAR(10) NOT NULL,
    PRIMARY KEY (MaMH, MaMHTienQuyet),
    FOREIGN KEY (MaMH) REFERENCES MON_HOC(MaMH),
    FOREIGN KEY (MaMHTienQuyet) REFERENCES MON_HOC(MaMH)
);

-- Bảng HOC_KY
CREATE TABLE HOC_KY (
    MaHK VARCHAR(10) PRIMARY KEY,
    TenHK NVARCHAR(20) NOT NULL,
    NamHoc VARCHAR(10) NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    TinChiToiDa INT DEFAULT 24,
    CHECK (NgayKetThuc > NgayBatDau)
);

-- Bảng LOP_HOC_PHAN
CREATE TABLE LOP_HOC_PHAN (
    MaLHP VARCHAR(15) PRIMARY KEY,
    MaMH VARCHAR(10) NOT NULL,
    MaHK VARCHAR(10) NOT NULL,
    MaGV VARCHAR(10) NOT NULL,
    SoLuongMax INT DEFAULT 60 CHECK (SoLuongMax > 0),
    SoLuongHienTai INT DEFAULT 0 CHECK (SoLuongHienTai >= 0),
    TrangThai NVARCHAR(20) DEFAULT N'Đang mở' CHECK (TrangThai IN (N'Đang mở', N'Đã đóng')),
    ThuHoc NVARCHAR(50),
    TietBatDau INT,
    SoTiet INT,
    PhongHoc NVARCHAR(20),
    FOREIGN KEY (MaMH) REFERENCES MON_HOC(MaMH),
    FOREIGN KEY (MaHK) REFERENCES HOC_KY(MaHK),
    FOREIGN KEY (MaGV) REFERENCES GIANG_VIEN(MaGV),
    CHECK (SoLuongHienTai <= SoLuongMax)
);

-- Bảng DANG_KY (ĐÃ SỬA: Dùng IDENTITY để tự động tăng)
CREATE TABLE DANG_KY (
    MaDK VARCHAR(25) PRIMARY KEY,
    MaSV VARCHAR(10) NOT NULL,
    MaLHP VARCHAR(15) NOT NULL,
    NgayDangKy DATETIME DEFAULT GETDATE(),
    TrangThai NVARCHAR(20) DEFAULT N'Đang học' CHECK (TrangThai IN (N'Đang học', N'Đã hủy', N'Hoàn thành')),
    FOREIGN KEY (MaSV) REFERENCES SINH_VIEN(MaSV),
    FOREIGN KEY (MaLHP) REFERENCES LOP_HOC_PHAN(MaLHP),
    UNIQUE (MaSV, MaLHP)
);

-- Bảng DIEM
CREATE TABLE DIEM (
    MaDiem VARCHAR(30) PRIMARY KEY,
    MaDK VARCHAR(25) NOT NULL UNIQUE,
    DiemChuyenCan DECIMAL(4,2) CHECK (DiemChuyenCan >= 0 AND DiemChuyenCan <= 10),
    DiemGiuaKy DECIMAL(4,2) CHECK (DiemGiuaKy >= 0 AND DiemGiuaKy <= 10),
    DiemCuoiKy DECIMAL(4,2) CHECK (DiemCuoiKy >= 0 AND DiemCuoiKy <= 10),
    DiemTongKet DECIMAL(4,2),
    DiemChu CHAR(2),
    DiemHe4 DECIMAL(3,2),
    KetQua NVARCHAR(20),
    NgayCapNhat DATETIME DEFAULT GETDATE(),
    NguoiCapNhat VARCHAR(10),
    FOREIGN KEY (MaDK) REFERENCES DANG_KY(MaDK)
);

-- Bảng KET_QUA_HOC_TAP
CREATE TABLE KET_QUA_HOC_TAP (
    MaKQHT VARCHAR(25) PRIMARY KEY,
    MaSV VARCHAR(10) NOT NULL,
    MaHK VARCHAR(10) NOT NULL,
    TongTinChi INT DEFAULT 0,
    TinChiDat INT DEFAULT 0,
    DiemTBHK DECIMAL(4,2),
    DiemTBTL DECIMAL(4,2),
    XepLoai NVARCHAR(20),
    TinhTrangHV NVARCHAR(30) DEFAULT N'Bình thường',
    FOREIGN KEY (MaSV) REFERENCES SINH_VIEN(MaSV),
    FOREIGN KEY (MaHK) REFERENCES HOC_KY(MaHK),
    UNIQUE (MaSV, MaHK)
);

-- Bảng NGUOI_DUNG
CREATE TABLE NGUOI_DUNG (
    MaND VARCHAR(10) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhauHash VARBINARY(64) NOT NULL,
    Salt UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    VaiTro NVARCHAR(20) NOT NULL CHECK (VaiTro IN (N'Admin', N'PhongDaoTao', N'GiangVien', N'SinhVien')),
    MaSV_GV VARCHAR(10),
    TrangThai NVARCHAR(20) DEFAULT N'Hoạt động' CHECK (TrangThai IN (N'Hoạt động', N'Khóa')),
    NgayTao DATETIME DEFAULT GETDATE(),
    LanDangNhapCuoi DATETIME
);

-- Bảng LOG_DIEM
CREATE TABLE LOG_DIEM (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    MaDiem VARCHAR(30) NOT NULL,
    ThaoTac NVARCHAR(20),
    DiemCu NVARCHAR(100),
    DiemMoi NVARCHAR(100),
    NguoiThayDoi VARCHAR(10),
    ThoiGian DATETIME DEFAULT GETDATE()
);


-- PHẦN 2: TẠO INDEX


CREATE INDEX idx_SINH_VIEN_MaLop ON SINH_VIEN(MaLop);
CREATE INDEX idx_SINH_VIEN_TinhTrang ON SINH_VIEN(TinhTrang);
CREATE INDEX idx_DANG_KY_MaSV ON DANG_KY(MaSV);
CREATE INDEX idx_DANG_KY_MaLHP ON DANG_KY(MaLHP);
CREATE INDEX idx_DANG_KY_TrangThai ON DANG_KY(TrangThai);
CREATE INDEX idx_DIEM_MaDK ON DIEM(MaDK);
CREATE INDEX idx_DIEM_KetQua ON DIEM(KetQua);
CREATE INDEX idx_LOP_HOC_PHAN_MaHK ON LOP_HOC_PHAN(MaHK);
CREATE INDEX idx_LOP_HOC_PHAN_MaMH ON LOP_HOC_PHAN(MaMH);
CREATE INDEX idx_LOP_HOC_PHAN_MaGV ON LOP_HOC_PHAN(MaGV);
CREATE INDEX idx_KET_QUA_HOC_TAP_MaSV_MaHK ON KET_QUA_HOC_TAP(MaSV, MaHK);
CREATE INDEX idx_LOG_DIEM_MaDiem ON LOG_DIEM(MaDiem);

-- PHẦN 3: TẠO TRIGGERS


-- Trigger: Tự động tính điểm tổng kết
GO
CREATE TRIGGER trg_TinhDiemTongKet
ON DIEM
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE D
        SET 
            DiemTongKet = ROUND(
                ISNULL(i.DiemChuyenCan, 0) * 0.1 + 
                ISNULL(i.DiemGiuaKy, 0) * 0.3 + 
                ISNULL(i.DiemCuoiKy, 0) * 0.6, 2
            ),
            DiemChu = CASE
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 8.5 THEN 'A'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 8.0 THEN 'B+'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 7.0 THEN 'B'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 6.5 THEN 'C+'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 5.5 THEN 'C'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 5.0 THEN 'D+'
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 4.0 THEN 'D'
                ELSE 'F'
            END,
            DiemHe4 = CASE
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 8.5 THEN 4.0
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 8.0 THEN 3.5
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 7.0 THEN 3.0
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 6.5 THEN 2.5
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 5.5 THEN 2.0
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 5.0 THEN 1.5
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 4.0 THEN 1.0
                ELSE 0.0
            END,
            KetQua = CASE
                WHEN ROUND(ISNULL(i.DiemChuyenCan, 0) * 0.1 + ISNULL(i.DiemGiuaKy, 0) * 0.3 + ISNULL(i.DiemCuoiKy, 0) * 0.6, 2) >= 4.0 THEN N'Đạt'
                ELSE N'Không đạt'
            END
        FROM DIEM D
        INNER JOIN inserted i ON D.MaDiem = i.MaDiem;
    END TRY
    BEGIN CATCH
        PRINT N'Lỗi trong trigger tính điểm: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Trigger: Cập nhật số lượng sinh viên khi đăng ký
CREATE TRIGGER trg_CapNhatSoLuongDangKy
ON DANG_KY
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE LHP
        SET SoLuongHienTai = SoLuongHienTai + c.SoLuong
        FROM LOP_HOC_PHAN LHP
        JOIN (
            SELECT MaLHP, COUNT(*) AS SoLuong
            FROM inserted
            WHERE TrangThai = N'Đang học'
            GROUP BY MaLHP
        ) c ON LHP.MaLHP = c.MaLHP;
    END TRY
    BEGIN CATCH
        PRINT N'Lỗi cập nhật số lượng: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Trigger: Giảm số lượng sinh viên khi hủy đăng ký
CREATE TRIGGER trg_GiamSoLuongHuyDangKy
ON DANG_KY
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE LHP
        SET SoLuongHienTai = SoLuongHienTai - c.SoLuong
        FROM LOP_HOC_PHAN LHP
        JOIN (
            SELECT i.MaLHP, COUNT(*) AS SoLuong
            FROM inserted i
            JOIN deleted d ON i.MaDK = d.MaDK
            WHERE i.TrangThai = N'Đã hủy'
              AND d.TrangThai = N'Đang học'
            GROUP BY i.MaLHP
        ) c ON LHP.MaLHP = c.MaLHP;
    END TRY
    BEGIN CATCH
        PRINT N'Lỗi giảm số lượng: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Trigger: Giảm số lượng khi xóa đăng ký
CREATE TRIGGER trg_GiamSoLuongXoaDangKy
ON DANG_KY
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE LHP
        SET SoLuongHienTai = SoLuongHienTai - c.SoLuong
        FROM LOP_HOC_PHAN LHP
        JOIN (
            SELECT MaLHP, COUNT(*) AS SoLuong
            FROM deleted
            WHERE TrangThai = N'Đang học'
            GROUP BY MaLHP
        ) c ON LHP.MaLHP = c.MaLHP;
    END TRY
    BEGIN CATCH
        PRINT N'Lỗi xóa đăng ký: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Trigger: Ghi log khi thay đổi điểm
CREATE TRIGGER trg_LogThayDoiDiem
ON DIEM
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO LOG_DIEM (MaDiem, ThaoTac, DiemCu, DiemMoi, NguoiThayDoi)
        SELECT 
            i.MaDiem,
            N'Cập nhật',
            CONCAT('CC:', d.DiemChuyenCan, ' GK:', d.DiemGiuaKy, ' CK:', d.DiemCuoiKy),
            CONCAT('CC:', i.DiemChuyenCan, ' GK:', i.DiemGiuaKy, ' CK:', i.DiemCuoiKy),
            i.NguoiCapNhat
        FROM inserted i
        INNER JOIN deleted d ON i.MaDiem = d.MaDiem
        WHERE ISNULL(i.DiemChuyenCan,-1) <> ISNULL(d.DiemChuyenCan,-1)
           OR ISNULL(i.DiemGiuaKy,-1) <> ISNULL(d.DiemGiuaKy,-1)
           OR ISNULL(i.DiemCuoiKy,-1) <> ISNULL(d.DiemCuoiKy,-1);
    END TRY
    BEGIN CATCH
        PRINT N'Lỗi ghi log: ' + ERROR_MESSAGE();
    END CATCH
END;
GO


-- PHẦN 4: TẠO STORED PROCEDURES


-- SP: Tạo tài khoản người dùng
CREATE PROCEDURE sp_TaoNguoiDung
    @TenDangNhap VARCHAR(50),
    @MatKhau VARCHAR(255),
    @VaiTro NVARCHAR(20),
    @MaSV_GV VARCHAR(10) = NULL
AS
BEGIN
    BEGIN TRY
        DECLARE @MaND VARCHAR(10);
        DECLARE @Salt UNIQUEIDENTIFIER = NEWID();
        DECLARE @MatKhauHash VARBINARY(64);
        
        -- Tạo mã người dùng
        SET @MaND = 'ND' + RIGHT('00000000' + CAST((SELECT COUNT(*) + 1 FROM NGUOI_DUNG) AS VARCHAR), 8);
        
        -- Hash mật khẩu với salt
        SET @MatKhauHash = HASHBYTES('SHA2_512', @MatKhau + CAST(@Salt AS VARCHAR(36)));
        
        INSERT INTO NGUOI_DUNG (MaND, TenDangNhap, MatKhauHash, Salt, VaiTro, MaSV_GV)
        VALUES (@MaND, @TenDangNhap, @MatKhauHash, @Salt, @VaiTro, @MaSV_GV);
        
        PRINT N'✓ Tạo tài khoản thành công! Mã ND: ' + @MaND;
    END TRY
    BEGIN CATCH
        PRINT N'✗ Lỗi: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- SP: Xác thực đăng nhập
CREATE PROCEDURE sp_XacThucDangNhap
    @TenDangNhap VARCHAR(50),
    @MatKhau VARCHAR(255)
AS
BEGIN
    DECLARE @Salt UNIQUEIDENTIFIER;
    DECLARE @MatKhauHash VARBINARY(64);
    DECLARE @MaND VARCHAR(10);
    
    SELECT @Salt = Salt, @MaND = MaND
    FROM NGUOI_DUNG
    WHERE TenDangNhap = @TenDangNhap AND TrangThai = N'Hoạt động';
    
    IF @Salt IS NULL
    BEGIN
        SELECT 0 AS KetQua, N'Tài khoản không tồn tại hoặc đã bị khóa' AS ThongBao;
        RETURN;
    END
    
    SET @MatKhauHash = HASHBYTES('SHA2_512', @MatKhau + CAST(@Salt AS VARCHAR(36)));
    
    IF EXISTS (
        SELECT 1 FROM NGUOI_DUNG
        WHERE TenDangNhap = @TenDangNhap AND MatKhauHash = @MatKhauHash
    )
    BEGIN
        UPDATE NGUOI_DUNG SET LanDangNhapCuoi = GETDATE() WHERE MaND = @MaND;
        SELECT 1 AS KetQua, N'Đăng nhập thành công' AS ThongBao, MaND, VaiTro, MaSV_GV
        FROM NGUOI_DUNG WHERE MaND = @MaND;
    END
    ELSE
    BEGIN
        SELECT 0 AS KetQua, N'Mật khẩu không đúng' AS ThongBao;
    END
END;
GO

-- SP: Kiểm tra môn học tiên quyết
CREATE PROCEDURE sp_KiemTraMonTienQuyet
    @MaSV VARCHAR(10),
    @MaMH VARCHAR(10),
    @DaDat BIT OUTPUT
AS
BEGIN
    SET @DaDat = 1;
    
    IF NOT EXISTS (SELECT 1 FROM MON_HOC_TIEN_QUYET WHERE MaMH = @MaMH)
    BEGIN
        RETURN;
    END
    
    IF EXISTS (
        SELECT 1 
        FROM MON_HOC_TIEN_QUYET TQ
        WHERE TQ.MaMH = @MaMH
        AND NOT EXISTS (
            SELECT 1 
            FROM DIEM D
            INNER JOIN DANG_KY DK ON D.MaDK = DK.MaDK
            INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
            WHERE DK.MaSV = @MaSV 
              AND LHP.MaMH = TQ.MaMHTienQuyet
              AND D.KetQua = N'Đạt'
        )
    )
    BEGIN
        SET @DaDat = 0;
    END
END;
GO

-- SP: Kiểm tra trùng lịch học
CREATE PROCEDURE sp_KiemTraTrungLich
    @MaSV VARCHAR(10),
    @MaLHP VARCHAR(15),
    @BiTrung BIT OUTPUT
AS
BEGIN
    SET @BiTrung = 0;
    
    DECLARE @ThuHoc NVARCHAR(50);
    DECLARE @TietBatDau INT;
    DECLARE @SoTiet INT;
    DECLARE @MaHK VARCHAR(10);
    
    SELECT @ThuHoc = ThuHoc, @TietBatDau = TietBatDau, 
           @SoTiet = SoTiet, @MaHK = MaHK
    FROM LOP_HOC_PHAN
    WHERE MaLHP = @MaLHP;
    
    IF EXISTS (
        SELECT 1
        FROM DANG_KY DK
        INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
        WHERE DK.MaSV = @MaSV
          AND DK.TrangThai = N'Đang học'
          AND LHP.MaHK = @MaHK
          AND LHP.ThuHoc = @ThuHoc
          AND (
              (@TietBatDau >= LHP.TietBatDau AND @TietBatDau < LHP.TietBatDau + LHP.SoTiet)
              OR
              (@TietBatDau + @SoTiet > LHP.TietBatDau AND @TietBatDau + @SoTiet <= LHP.TietBatDau + LHP.SoTiet)
              OR
              (@TietBatDau <= LHP.TietBatDau AND @TietBatDau + @SoTiet >= LHP.TietBatDau + LHP.SoTiet)
          )
    )
    BEGIN
        SET @BiTrung = 1;
    END
END;
GO

-- SP: Đăng ký học phần (ĐÃ SỬA LỖI MaDK)
CREATE PROCEDURE sp_DangKyHocPhan
    @MaSV VARCHAR(10),
    @MaLHP VARCHAR(15)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @SoLuongHienTai INT, @SoLuongMax INT, @MaMH VARCHAR(10), @MaHK VARCHAR(10);
        DECLARE @DaDatTienQuyet BIT, @BiTrungLich BIT;
        DECLARE @TongTinChiHK INT, @TinChiToiDa INT;
        DECLARE @MaDK VARCHAR(25);
        
        SELECT @SoLuongHienTai = SoLuongHienTai, @SoLuongMax = SoLuongMax, 
               @MaMH = MaMH, @MaHK = MaHK
        FROM LOP_HOC_PHAN
        WHERE MaLHP = @MaLHP;
        
        IF @SoLuongHienTai >= @SoLuongMax
        BEGIN
            RAISERROR (N'Lớp học phần đã đầy!', 16, 1);
            ROLLBACK;
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM LOP_HOC_PHAN WHERE MaLHP = @MaLHP AND TrangThai = N'Đã đóng')
        BEGIN
            RAISERROR (N'Lớp học phần đã đóng!', 16, 1);
            ROLLBACK;
            RETURN;
        END
        
        IF EXISTS (SELECT 1 FROM DANG_KY WHERE MaSV = @MaSV AND MaLHP = @MaLHP)
        BEGIN
            RAISERROR (N'Sinh viên đã đăng ký lớp học phần này!', 16, 1);
            ROLLBACK;
            RETURN;
        END
        
        EXEC sp_KiemTraMonTienQuyet @MaSV, @MaMH, @DaDatTienQuyet OUTPUT;
        IF @DaDatTienQuyet = 0
        BEGIN
            RAISERROR (N'Chưa đạt môn học tiên quyết!', 16, 1);
            ROLLBACK;
            RETURN;
        END
        
        EXEC sp_KiemTraTrungLich @MaSV, @MaLHP, @BiTrungLich OUTPUT;
        IF @BiTrungLich = 1
        BEGIN
            RAISERROR (N'Trùng lịch học với lớp đã đăng ký!', 16, 1);
            ROLLBACK;
            RETURN;
        END
        
        SELECT @TinChiToiDa = TinChiToiDa FROM HOC_KY WHERE MaHK = @MaHK;
        
        SELECT @TongTinChiHK = ISNULL(SUM(M.SoTinChi), 0)
        FROM DANG_KY DK
        INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
        INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
        WHERE DK.MaSV = @MaSV AND LHP.MaHK = @MaHK AND DK.TrangThai = N'Đang học';
        
        DECLARE @SoTinChiMon INT;
        SELECT @SoTinChiMon = SoTinChi FROM MON_HOC WHERE MaMH = @MaMH;
        
        IF @TongTinChiHK + @SoTinChiMon > @TinChiToiDa
        BEGIN
            RAISERROR (N'Vượt quá số tín chỉ tối đa trong học kỳ!', 16, 1);
            ROLLBACK;
            RETURN;
        END
        
        -- Tạo MaDK tự động: DK + MaSV + MaLHP
        SET @MaDK = 'DK_' + @MaSV + '_' + @MaLHP;
        
        INSERT INTO DANG_KY (MaDK, MaSV, MaLHP, NgayDangKy, TrangThai)
        VALUES (@MaDK, @MaSV, @MaLHP, GETDATE(), N'Đang học');
        
        INSERT INTO DIEM (MaDiem, MaDK)
        VALUES ('D_' + @MaDK, @MaDK);
        
        COMMIT;
        
        SELECT 
            1 AS KetQua,
            N'✓ Đăng ký thành công!' AS ThongBao,
            @MaDK AS MaDK,
            @MaSV AS MaSV,
            @MaLHP AS MaLHP;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        
        SELECT 
            0 AS KetQua,
            N'✗ Lỗi: ' + ERROR_MESSAGE() AS ThongBao;
    END CATCH
END;
GO

-- SP: Nhập điểm cho sinh viên
CREATE PROCEDURE sp_NhapDiem
    @MaDK VARCHAR(25),
    @DiemChuyenCan DECIMAL(4,2) = NULL,
    @DiemGiuaKy DECIMAL(4,2) = NULL,
    @DiemCuoiKy DECIMAL(4,2) = NULL,
    @NguoiCapNhat VARCHAR(10)
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM DIEM WHERE MaDK = @MaDK)
        BEGIN
            RAISERROR (N'Không tìm thấy bản ghi điểm!', 16, 1);
            RETURN;
        END
        
        UPDATE DIEM
        SET 
            DiemChuyenCan = ISNULL(@DiemChuyenCan, DiemChuyenCan),
            DiemGiuaKy = ISNULL(@DiemGiuaKy, DiemGiuaKy),
            DiemCuoiKy = ISNULL(@DiemCuoiKy, DiemCuoiKy),
            NguoiCapNhat = @NguoiCapNhat,
            NgayCapNhat = GETDATE()
        WHERE MaDK = @MaDK;
        
        SELECT 
            1 AS KetQua,
            N'✓ Cập nhật điểm thành công!' AS ThongBao,
            DiemTongKet,
            DiemChu,
            KetQua
        FROM DIEM WHERE MaDK = @MaDK;
    END TRY
    BEGIN CATCH
        SELECT 0 AS KetQua, N'✗ Lỗi: ' + ERROR_MESSAGE() AS ThongBao;
    END CATCH
END;
GO

-- SP: Tính GPA
CREATE PROCEDURE sp_TinhGPA
    @MaSV VARCHAR(10),
    @MaHK VARCHAR(10)
AS
BEGIN
    BEGIN TRY
        DECLARE @GPA DECIMAL(4,2);
        DECLARE @TongTinChi INT;
        DECLARE @TinChiDat INT;
        
        SELECT @TongTinChi = SUM(M.SoTinChi)
        FROM DANG_KY DK
        INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
        INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
        WHERE DK.MaSV = @MaSV AND LHP.MaHK = @MaHK;
        
        SELECT 
            @TinChiDat = SUM(M.SoTinChi),
            @GPA = ROUND(SUM(D.DiemHe4 * M.SoTinChi) / NULLIF(SUM(M.SoTinChi), 0), 2)
        FROM DIEM D
        INNER JOIN DANG_KY DK ON D.MaDK = DK.MaDK
        INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
        INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
        WHERE DK.MaSV = @MaSV AND LHP.MaHK = @MaHK AND D.KetQua = N'Đạt';
        
        IF EXISTS (SELECT 1 FROM KET_QUA_HOC_TAP WHERE MaSV = @MaSV AND MaHK = @MaHK)
        BEGIN
            UPDATE KET_QUA_HOC_TAP
            SET DiemTBHK = @GPA,
                TongTinChi = ISNULL(@TongTinChi, 0),
                TinChiDat = ISNULL(@TinChiDat, 0)
            WHERE MaSV = @MaSV AND MaHK = @MaHK;
        END
        ELSE
        BEGIN
            INSERT INTO KET_QUA_HOC_TAP (MaKQHT, MaSV, MaHK, DiemTBHK, TongTinChi, TinChiDat)
            VALUES ('KQHT_' + @MaSV + '_' + @MaHK, @MaSV, @MaHK, @GPA, 
                    ISNULL(@TongTinChi, 0), ISNULL(@TinChiDat, 0));
        END;
        
        SELECT 
            1 AS KetQua,
            @GPA AS DiemTBHK, 
            @TongTinChi AS TongTinChi, 
            @TinChiDat AS TinChiDat,
            N'✓ Tính GPA thành công!' AS ThongBao;
    END TRY
    BEGIN CATCH
        SELECT 0 AS KetQua, N'✗ Lỗi: ' + ERROR_MESSAGE() AS ThongBao;
    END CATCH
END;
GO

-- SP: Tính CPA
CREATE PROCEDURE sp_TinhCPA
    @MaSV VARCHAR(10)
AS
BEGIN
    BEGIN TRY
        DECLARE @CPA DECIMAL(4,2);
        
        SELECT @CPA = ROUND(
            SUM(D.DiemHe4 * M.SoTinChi) / NULLIF(SUM(M.SoTinChi), 0), 2
        )
        FROM DIEM D
        INNER JOIN DANG_KY DK ON D.MaDK = DK.MaDK
        INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
        INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
        WHERE DK.MaSV = @MaSV AND D.KetQua = N'Đạt';
        
        UPDATE KET_QUA_HOC_TAP
        SET DiemTBTL = @CPA,
            XepLoai = CASE
                WHEN @CPA >= 3.6 THEN N'Xuất sắc'
                WHEN @CPA >= 3.2 THEN N'Giỏi'
                WHEN @CPA >= 2.5 THEN N'Khá'
                WHEN @CPA >= 2.0 THEN N'Trung bình'
                WHEN @CPA >= 1.0 THEN N'Yếu'
                ELSE N'Kém'
            END,
            TinhTrangHV = CASE
                WHEN @CPA < 1.2 THEN N'Cảnh báo học vụ lần 2'
                WHEN @CPA < 1.4 THEN N'Cảnh báo học vụ lần 1'
                ELSE N'Bình thường'
            END
        WHERE MaSV = @MaSV;
        
        SELECT 
            1 AS KetQua,
            @CPA AS DiemTBTL,
            N'✓ Tính CPA thành công!' AS ThongBao;
    END TRY
    BEGIN CATCH
        SELECT 0 AS KetQua, N'✗ Lỗi: ' + ERROR_MESSAGE() AS ThongBao;
    END CATCH
END;
GO

-- SP: Xem bảng điểm
CREATE PROCEDURE sp_XemBangDiem
    @MaSV VARCHAR(10),
    @MaHK VARCHAR(10) = NULL
AS
BEGIN
    SELECT 
        M.MaMH,
        M.TenMH,
        M.SoTinChi,
        D.DiemChuyenCan,
        D.DiemGiuaKy,
        D.DiemCuoiKy,
        D.DiemTongKet,
        D.DiemChu,
        D.DiemHe4,
        D.KetQua,
        HK.TenHK,
        HK.NamHoc
    FROM DIEM D
    INNER JOIN DANG_KY DK ON D.MaDK = DK.MaDK
    INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
    INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
    INNER JOIN HOC_KY HK ON LHP.MaHK = HK.MaHK
    WHERE DK.MaSV = @MaSV
      AND (@MaHK IS NULL OR LHP.MaHK = @MaHK)
    ORDER BY HK.NgayBatDau DESC, M.TenMH;
END;
GO

-- SP: Danh sách sinh viên cảnh báo học vụ
CREATE PROCEDURE sp_DanhSachCanhBaoHocVu
    @MaHK VARCHAR(10)
AS
BEGIN
    SELECT 
        SV.MaSV,
        SV.HoTen,
        L.TenLop,
        K.TenKhoa,
        KQHT.DiemTBHK,
        KQHT.DiemTBTL,
        KQHT.TinhTrangHV,
        SV.Email,
        SV.SoDienThoai
    FROM KET_QUA_HOC_TAP KQHT
    INNER JOIN SINH_VIEN SV ON KQHT.MaSV = SV.MaSV
    INNER JOIN LOP L ON SV.MaLop = L.MaLop
    INNER JOIN KHOA K ON L.MaKhoa = K.MaKhoa
    WHERE KQHT.MaHK = @MaHK
      AND KQHT.TinhTrangHV != N'Bình thường'
      AND SV.IsDeleted = 0
    ORDER BY KQHT.DiemTBTL ASC;
END;
GO


-- PHẦN 5: TẠO FUNCTIONS


CREATE FUNCTION fn_QuiDoiDiemChu(@Diem DECIMAL(4,2))
RETURNS CHAR(2)
AS
BEGIN
    RETURN CASE
        WHEN @Diem >= 8.5 THEN 'A'
        WHEN @Diem >= 8.0 THEN 'B+'
        WHEN @Diem >= 7.0 THEN 'B'
        WHEN @Diem >= 6.5 THEN 'C+'
        WHEN @Diem >= 5.5 THEN 'C'
        WHEN @Diem >= 5.0 THEN 'D+'
        WHEN @Diem >= 4.0 THEN 'D'
        ELSE 'F'
    END;
END;
GO

CREATE FUNCTION fn_QuiDoiDiemHe4(@Diem DECIMAL(4,2))
RETURNS DECIMAL(3,2)
AS
BEGIN
    RETURN CASE
        WHEN @Diem >= 8.5 THEN 4.0
        WHEN @Diem >= 8.0 THEN 3.5
        WHEN @Diem >= 7.0 THEN 3.0
        WHEN @Diem >= 6.5 THEN 2.5
        WHEN @Diem >= 5.5 THEN 2.0
        WHEN @Diem >= 5.0 THEN 1.5
        WHEN @Diem >= 4.0 THEN 1.0
        ELSE 0.0
    END;
END;
GO

CREATE FUNCTION fn_XepLoaiHocTap(@CPA DECIMAL(4,2))
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CASE
        WHEN @CPA >= 3.6 THEN N'Xuất sắc'
        WHEN @CPA >= 3.2 THEN N'Giỏi'
        WHEN @CPA >= 2.5 THEN N'Khá'
        WHEN @CPA >= 2.0 THEN N'Trung bình'
        WHEN @CPA >= 1.0 THEN N'Yếu'
        ELSE N'Kém'
    END;
END;
GO

-- PHẦN 6: TẠO VIEWS


CREATE VIEW vw_SinhVienDangHoc AS
SELECT 
    SV.MaSV, SV.HoTen, SV.NgaySinh, SV.GioiTinh, 
    SV.Email, SV.SoDienThoai, 
    L.MaLop, L.TenLop, L.KhoaHoc,
    K.MaKhoa, K.TenKhoa
FROM SINH_VIEN SV
INNER JOIN LOP L ON SV.MaLop = L.MaLop
INNER JOIN KHOA K ON L.MaKhoa = K.MaKhoa
WHERE SV.TinhTrang = N'Đang học' AND SV.IsDeleted = 0;
GO

CREATE VIEW vw_ThongKeDiemLopHocPhan AS
SELECT 
    LHP.MaLHP,
    M.TenMH,
    HK.TenHK,
    HK.NamHoc,
    GV.HoTen AS GiangVien,
    COUNT(*) AS SoLuongSV,
    AVG(D.DiemTongKet) AS DiemTrungBinh,
    SUM(CASE WHEN D.KetQua = N'Đạt' THEN 1 ELSE 0 END) AS SoSVDat,
    SUM(CASE WHEN D.KetQua = N'Không đạt' THEN 1 ELSE 0 END) AS SoSVKhongDat
FROM DIEM D
INNER JOIN DANG_KY DK ON D.MaDK = DK.MaDK
INNER JOIN LOP_HOC_PHAN LHP ON DK.MaLHP = LHP.MaLHP
INNER JOIN MON_HOC M ON LHP.MaMH = M.MaMH
INNER JOIN HOC_KY HK ON LHP.MaHK = HK.MaHK
INNER JOIN GIANG_VIEN GV ON LHP.MaGV = GV.MaGV
WHERE D.DiemTongKet IS NOT NULL
GROUP BY LHP.MaLHP, M.TenMH, HK.TenHK, HK.NamHoc, GV.HoTen;
GO

-- PHẦN 7: NHẬP DỮ LIỆU MẪU


PRINT N'==================================================';
PRINT N'ĐANG NHẬP DỮ LIỆU MẪU...';
PRINT N'==================================================';

-- Dữ liệu KHOA
INSERT INTO KHOA VALUES
('CNTT', N'Công nghệ thông tin', '0243.123.4567', 'cntt@university.edu.vn', N'TS. Nguyễn Văn A', 0),
('KTDN', N'Kinh tế doanh nghiệp', '0243.123.4568', 'ktdn@university.edu.vn', N'PGS.TS. Trần Thị B', 0),
('QTKD', N'Quản trị kinh doanh', '0243.123.4569', 'qtkd@university.edu.vn', N'TS. Lê Văn C', 0),
('KT', N'Kế toán', '0243.123.4570', 'kt@university.edu.vn', N'ThS. Phạm Thị D', 0);

-- Dữ liệu LOP
INSERT INTO LOP VALUES
('CNTT2021A', N'Công nghệ thông tin 2021A', 'K2021', 'CNTT', N'TS. Hoàng Văn E', 0),
('CNTT2021B', N'Công nghệ thông tin 2021B', 'K2021', 'CNTT', N'ThS. Đỗ Thị F', 0),
('KTDN2021A', N'Kinh tế doanh nghiệp 2021A', 'K2021', 'KTDN', N'TS. Vũ Văn G', 0),
('QTKD2022A', N'Quản trị kinh doanh 2022A', 'K2022', 'QTKD', N'ThS. Bùi Thị H', 0);

-- Dữ liệu SINH_VIEN
INSERT INTO SINH_VIEN VALUES
('SV00001', N'Nguyễn Văn An', '2003-05-15', N'Nam', N'Hà Nội', 'an.nv@student.edu.vn', '0987654321', 'CNTT2021A', N'Đang học', 0),
('SV00002', N'Trần Thị Bình', '2003-08-20', N'Nữ', N'Hải Phòng', 'binh.tt@student.edu.vn', '0987654322', 'CNTT2021A', N'Đang học', 0),
('SV00003', N'Lê Văn Công', '2003-02-10', N'Nam', N'Nam Định', 'cong.lv@student.edu.vn', '0987654323', 'CNTT2021B', N'Đang học', 0),
('SV00004', N'Phạm Thị Dung', '2003-11-25', N'Nữ', N'Ninh Bình', 'dung.pt@student.edu.vn', '0987654324', 'KTDN2021A', N'Đang học', 0),
('SV00005', N'Hoàng Văn Em', '2004-03-18', N'Nam', N'Hà Nội', 'em.hv@student.edu.vn', '0987654325', 'QTKD2022A', N'Đang học', 0);

-- Dữ liệu GIANG_VIEN
INSERT INTO GIANG_VIEN VALUES
('GV001', N'Nguyễn Văn Khoa', '1980-05-20', N'Nam', N'Tiến sĩ', N'Giảng viên chính', 'CNTT', 'khoa.nv@university.edu.vn', '0912345678', 0),
('GV002', N'Trần Thị Lan', '1985-08-15', N'Nữ', N'Thạc sĩ', N'Giảng viên', 'CNTT', 'lan.tt@university.edu.vn', '0912345679', 0),
('GV003', N'Lê Văn Minh', '1978-12-10', N'Nam', N'Tiến sĩ', N'Phó trưởng khoa', 'KTDN', 'minh.lv@university.edu.vn', '0912345680', 0),
('GV004', N'Phạm Thị Nga', '1982-03-25', N'Nữ', N'Thạc sĩ', N'Giảng viên', 'QTKD', 'nga.pt@university.edu.vn', '0912345681', 0);

-- Dữ liệu MON_HOC
INSERT INTO MON_HOC VALUES
('IT101', N'Nhập môn lập trình', 3, 1.0, N'Bắt buộc', 'CNTT', 0),
('IT102', N'Cấu trúc dữ liệu và giải thuật', 4, 1.0, N'Bắt buộc', 'CNTT', 0),
('IT103', N'Cơ sở dữ liệu', 3, 1.0, N'Bắt buộc', 'CNTT', 0),
('IT201', N'Lập trình hướng đối tượng', 4, 1.0, N'Bắt buộc', 'CNTT', 0),
('EC101', N'Kinh tế vi mô', 3, 1.0, N'Bắt buộc', 'KTDN', 0),
('EC102', N'Kinh tế vĩ mô', 3, 1.0, N'Bắt buộc', 'KTDN', 0),
('BA101', N'Nguyên lý quản trị', 3, 1.0, N'Bắt buộc', 'QTKD', 0);

INSERT INTO MON_HOC_TIEN_QUYET VALUES
('IT102', 'IT101'),
('IT201', 'IT101'),
('EC102', 'EC101');

-- Dữ liệu HOC_KY
INSERT INTO HOC_KY VALUES
('HK1_2023', N'Học kỳ 1', '2023-2024', '2023-09-01', '2023-12-31', 24),
('HK2_2023', N'Học kỳ 2', '2023-2024', '2024-01-15', '2024-05-31', 24),
('HK1_2024', N'Học kỳ 1', '2024-2025', '2024-09-01', '2024-12-31', 24);

-- Dữ liệu LOP_HOC_PHAN
INSERT INTO LOP_HOC_PHAN VALUES
('LHP001', 'IT101', 'HK1_2023', 'GV001', 60, 0, N'Đang mở', N'Thứ 2, Thứ 4', 1, 3, 'A101'),
('LHP002', 'IT102', 'HK1_2023', 'GV001', 60, 0, N'Đang mở', N'Thứ 3, Thứ 5', 4, 3, 'A102'),
('LHP003', 'IT103', 'HK2_2023', 'GV002', 60, 0, N'Đang mở', N'Thứ 6', 1, 4, 'A103'),
('LHP004', 'EC101', 'HK1_2023', 'GV003', 80, 0, N'Đang mở', N'Thứ 2', 7, 3, 'B201'),
('LHP005', 'BA101', 'HK1_2024', 'GV004', 70, 0, N'Đang mở', N'Thứ 3', 1, 3, 'B202');

PRINT N'✓ Nhập dữ liệu cơ bản thành công!';
PRINT N'';

-- Tạo tài khoản
PRINT N'--------------------------------------------------';
PRINT N'TẠO TÀI KHOẢN NGƯỜI DÙNG...';
PRINT N'--------------------------------------------------';

EXEC sp_TaoNguoiDung 'admin', 'Admin@123', N'Admin', NULL;
EXEC sp_TaoNguoiDung 'sv00001', 'Sv123456', N'SinhVien', 'SV00001';
EXEC sp_TaoNguoiDung 'sv00002', 'Sv123456', N'SinhVien', 'SV00002';
EXEC sp_TaoNguoiDung 'gv001', 'Gv123456', N'GiangVien', 'GV001';
EXEC sp_TaoNguoiDung 'daotao', 'Dt123456', N'PhongDaoTao', NULL;

PRINT N'';
PRINT N'--------------------------------------------------';
PRINT N'ĐĂNG KÝ HỌC PHẦN...';
PRINT N'--------------------------------------------------';

EXEC sp_DangKyHocPhan 'SV00001', 'LHP001';
EXEC sp_DangKyHocPhan 'SV00001', 'LHP002';
EXEC sp_DangKyHocPhan 'SV00002', 'LHP001';
EXEC sp_DangKyHocPhan 'SV00002', 'LHP003';

PRINT N'';
PRINT N'--------------------------------------------------';
PRINT N'NHẬP ĐIỂM...';
PRINT N'--------------------------------------------------';

-- Lấy MaDK thực tế để nhập điểm
DECLARE @MaDK1 VARCHAR(25) = (SELECT MaDK FROM DANG_KY WHERE MaSV = 'SV00001' AND MaLHP = 'LHP001');
DECLARE @MaDK2 VARCHAR(25) = (SELECT MaDK FROM DANG_KY WHERE MaSV = 'SV00001' AND MaLHP = 'LHP002');
DECLARE @MaDK3 VARCHAR(25) = (SELECT MaDK FROM DANG_KY WHERE MaSV = 'SV00002' AND MaLHP = 'LHP001');

EXEC sp_NhapDiem @MaDK1, 9.0, 8.5, 9.0, 'GV001';
EXEC sp_NhapDiem @MaDK2, 8.0, 7.5, 8.5, 'GV001';
EXEC sp_NhapDiem @MaDK3, 7.0, 6.5, 7.5, 'GV001';

PRINT N'';
PRINT N'--------------------------------------------------';
PRINT N'TÍNH GPA VÀ CPA...';
PRINT N'--------------------------------------------------';

EXEC sp_TinhGPA 'SV00001', 'HK1_2023';
EXEC sp_TinhCPA 'SV00001';

PRINT N'';
PRINT N'==================================================';
PRINT N'HOÀN THÀNH CÀI ĐẶT HỆ THỐNG!';
PRINT N'==================================================';
PRINT N'';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT N'📚 HƯỚNG DẪN SỬ DỤNG HỆ THỐNG';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT N'';
PRINT N'1️⃣  ĐĂNG NHẬP:';
PRINT N'   EXEC sp_XacThucDangNhap ''admin'', ''Admin@123''';
PRINT N'   EXEC sp_XacThucDangNhap ''sv00001'', ''Sv123456''';
PRINT N'';
PRINT N'2️⃣  ĐĂNG KÝ HỌC PHẦN:';
PRINT N'   EXEC sp_DangKyHocPhan ''SV00001'', ''LHP001''';
PRINT N'';
PRINT N'3️⃣  NHẬP ĐIỂM:';
PRINT N'   EXEC sp_NhapDiem ''MaDK'', 9.0, 8.5, 9.0, ''GV001''';
PRINT N'';
PRINT N'4️⃣  XEM BẢNG ĐIỂM:';
PRINT N'   EXEC sp_XemBangDiem ''SV00001'', NULL';
PRINT N'   EXEC sp_XemBangDiem ''SV00001'', ''HK1_2023''';
PRINT N'';
PRINT N'5️⃣  TÍNH ĐIỂM:';
PRINT N'   EXEC sp_TinhGPA ''SV00001'', ''HK1_2023''';
PRINT N'   EXEC sp_TinhCPA ''SV00001''';
PRINT N'';
PRINT N'6️⃣  CẢNH BÁO HỌC VỤ:';
PRINT N'   EXEC sp_DanhSachCanhBaoHocVu ''HK1_2023''';
PRINT N'';
PRINT N'7️⃣  XEM DỮ LIỆU:';
PRINT N'   SELECT * FROM SINH_VIEN';
PRINT N'   SELECT * FROM DANG_KY';
PRINT N'   SELECT * FROM DIEM';
PRINT N'   SELECT * FROM KET_QUA_HOC_TAP';
PRINT N'';
PRINT N'8️⃣  XEM VIEWS:';
PRINT N'   SELECT * FROM vw_SinhVienDangHoc';
PRINT N'   SELECT * FROM vw_ThongKeDiemLopHocPhan';
PRINT N'';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT N'📋 DANH SÁCH TÀI KHOẢN';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT N'';
PRINT N'👤 Admin:        admin    / Admin@123';
PRINT N'🎓 Sinh viên 1:  sv00001  / Sv123456';
PRINT N'🎓 Sinh viên 2:  sv00002  / Sv123456';
PRINT N'👨‍🏫 Giảng viên:   gv001    / Gv123456';
PRINT N'🏢 Phòng đào tạo: daotao   / Dt123456';
PRINT N'';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT N'✅ HỆ THỐNG SẴN SÀNG SỬ DỤNG!';
PRINT N'━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
GO