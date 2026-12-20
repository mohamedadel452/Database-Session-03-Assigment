-- =============================================================
-- Database: Hotel Reservation & Management System
-- =============================================================
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'HotelManagementDB')
BEGIN
    CREATE DATABASE HotelManagementDB;
END
GO
USE HotelManagementDB;
GO
-- =============================================================
-- 1. Reservations Table
CREATE TABLE Reservations (
    ReservationId INT IDENTITY(1,1) PRIMARY KEY,
    BookingDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    ReservationStatus VARCHAR(50) NOT NULL,
    TotalPrice DECIMAL(18,2) NOT NULL DEFAULT 0.00,
    NumberOfAdults INT NOT NULL DEFAULT 1,
    NumberOfChildren INT NOT NULL DEFAULT 0
);
-- 2. Payments Table
CREATE TABLE Payments (
    PaymentId INT IDENTITY(1,1)  PRIMARY KEY,
    Method VARCHAR(50) NOT NULL,
    [Date] DATETIME2 NOT NULL DEFAULT GETDATE(),
    Amount DECIMAL(18,2) NOT NULL,
    ConfirmationNumber VARCHAR(100) NULL
);
-- 3. Guests Table
CREATE TABLE Guests (
    GuestId INT IDENTITY(1,1)  PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL,
    Nationality VARCHAR(100) ,
    PassportNumber VARCHAR(50) ,
    DateOfBirth DATE 
);
-- 4. Guest_Contact_Details Table (Weak Entity / Composite PK)
CREATE TABLE Guest_Contact_Details (
    GuestId INT NOT NULL,
    Detail VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Guest_Contact_Details PRIMARY KEY (GuestId, Detail),
    CONSTRAINT FK_Guest_Contact_Details_Guests FOREIGN KEY (GuestId) 
        REFERENCES Guests(GuestId) ON DELETE CASCADE
);
-- 5. Reservations_Payment Table (Many-to-Many Junction)
CREATE TABLE Reservations_Payment (
    ReservationId INT NOT NULL,
    PaymentId INT NOT NULL,
    CONSTRAINT PK_Reservations_Payment PRIMARY KEY (ReservationId, PaymentId),
    CONSTRAINT FK_Reservations_Payment_Reservations FOREIGN KEY (ReservationId) 
        REFERENCES Reservations(ReservationId) ON DELETE CASCADE,
    CONSTRAINT FK_Reservations_Payment_Payments FOREIGN KEY (PaymentId) 
        REFERENCES Payments(PaymentId) ON DELETE CASCADE
);
-- 6. Reservations_Guest Table (Many-to-Many Junction)
CREATE TABLE Reservations_Guest (
    ReservationId INT NOT NULL,
    GuestId INT NOT NULL,
    CONSTRAINT PK_Reservations_Guest PRIMARY KEY (ReservationId, GuestId),
    CONSTRAINT FK_Reservations_Guest_Reservations FOREIGN KEY (ReservationId) 
        REFERENCES Reservations(ReservationId) ON DELETE CASCADE,
    CONSTRAINT FK_Reservations_Guest_Guests FOREIGN KEY (GuestId) 
        REFERENCES Guests(GuestId) ON DELETE CASCADE
);

-- 7. Hotels Table
CREATE TABLE Hotels (
    HotelId INT IDENTITY(1,1) PRIMARY KEY,
    [Name] VARCHAR(150) NOT NULL,
    [Address] VARCHAR(250) ,
    City VARCHAR(100) ,
    StarRating INT ,
    ContactNumber VARCHAR(50) ,
    ManageId INT NOT NULL 
);

-- 8. Staff Table
CREATE TABLE Staff (
    StaffId INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL,
    Position VARCHAR(100) NOT NULL,
    Salary DECIMAL(18,2) NOT NULL,
    HotelId INT NOT NULL
);
-- 9. Services Table
CREATE TABLE Services (
    ServiceId INT IDENTITY(1,1) PRIMARY KEY,
    ServiceName VARCHAR(150) NOT NULL,
    Charge DECIMAL(18,2) NOT NULL,
    RequestDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    StaffId INT NOT NULL
);
-- 10. Rooms Table
CREATE TABLE Rooms (
    RoomNumber INT PRIMARY KEY,
    RoomType VARCHAR(50) NOT NULL,
    Capacity INT NOT NULL,
    DailyRate DECIMAL(18,2) NOT NULL,
    [Availability] BIT NOT NULL DEFAULT 1 ,
    HotelId INT NOT NULL
);
-- 11. Amenities Table (Weak Entity / Composite PK)
CREATE TABLE Amenities (
    RoomNumber INT NOT NULL,
    Amenity VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Amenities PRIMARY KEY (RoomNumber, Amenity)
);
-- 12. Reservations_Rooms Table (Many-to-Many Junction)
CREATE TABLE Reservations_Rooms (
    ReservationId INT NOT NULL,
    RoomNumber INT NOT NULL,
    CONSTRAINT PK_Reservations_Rooms PRIMARY KEY (ReservationId, RoomNumber)
);
-- 13. ReservationService Table (Many-to-Many Junction)
CREATE TABLE ReservationService (
    ServiceId INT NOT NULL,
    ReservationId INT NOT NULL,
    CONSTRAINT PK_ReservationService PRIMARY KEY (ServiceId, ReservationId)
);

-- 1. ربط Hotels with Staff 
ALTER TABLE Hotels
ADD CONSTRAINT UQ_Hotels_ManageId UNIQUE (ManageId);
ALTER TABLE Hotels
ADD CONSTRAINT FK_Hotels_Staff FOREIGN KEY (ManageId) 
    REFERENCES Staff(StaffId);

-- 2. ربط Staff بـ Hotels (HotelId)
ALTER TABLE Staff
ADD CONSTRAINT FK_Staff_Hotels FOREIGN KEY (HotelId) 
    REFERENCES Hotels(HotelId);

-- 3. ربط Services بـ Staff (StaffId)
ALTER TABLE Services
ADD CONSTRAINT FK_Services_Staff FOREIGN KEY (StaffId) 
    REFERENCES Staff(StaffId);

-- 4. ربط Rooms بـ Hotels (HotelId)
ALTER TABLE Rooms
ADD CONSTRAINT FK_Rooms_Hotels FOREIGN KEY (HotelId) 
    REFERENCES Hotels(HotelId);

-- 5. ربط Amenities بـ Rooms (RoomNumber)
ALTER TABLE Amenities
ADD CONSTRAINT FK_Amenities_Rooms FOREIGN KEY (RoomNumber) 
    REFERENCES Rooms(RoomNumber) ON DELETE CASCADE;

-- 6. ربط Reservations_Rooms بالجدولين (Reservations & Rooms)
ALTER TABLE Reservations_Rooms
ADD CONSTRAINT FK_Reservations_Rooms_Reservations FOREIGN KEY (ReservationId) 
    REFERENCES Reservations(ReservationId) ON DELETE CASCADE;

ALTER TABLE Reservations_Rooms
ADD CONSTRAINT FK_Reservations_Rooms_Rooms FOREIGN KEY (RoomNumber) 
    REFERENCES Rooms(RoomNumber) ON DELETE CASCADE;

-- 7. ربط ReservationService بالجدولين (Services & Reservations)
ALTER TABLE ReservationService
ADD CONSTRAINT FK_ReservationService_Services FOREIGN KEY (ServiceId) 
    REFERENCES Services(ServiceId) ON DELETE CASCADE;

ALTER TABLE ReservationService
ADD CONSTRAINT FK_ReservationService_Reservations FOREIGN KEY (ReservationId) 
    REFERENCES Reservations(ReservationId) ON DELETE CASCADE;

