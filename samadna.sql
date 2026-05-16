-- =====================================================================
-- 1. مسح إجباري لجميع الجداول السابقة للتخلص من العوالق والأخطاء القديمة
-- =====================================================================
IF OBJECT_ID('dbo.OrderDetails', 'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID('dbo.FertilizerOrders', 'U') IS NOT NULL DROP TABLE dbo.FertilizerOrders;
IF OBJECT_ID('dbo.SurplusRequests', 'U') IS NOT NULL DROP TABLE dbo.SurplusRequests;
IF OBJECT_ID('dbo.Farms', 'U') IS NOT NULL DROP TABLE dbo.Farms;
IF OBJECT_ID('dbo.Restaurants', 'U') IS NOT NULL DROP TABLE dbo.Restaurants;
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID('dbo.Products', 'U') IS NOT NULL DROP TABLE dbo.Products;

-- =====================================================================

-- =====================================================================

-- جدول المستخدمين (تسجيل الدخول / إنشاء الحساب / حسابي)
CREATE TABLE Users (
    UserID INT PRIMARY KEY IDENTITY(1000,1),
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    UserType NVARCHAR(20) CHECK (UserType IN ('Farmer', 'Restaurant', 'Admin')),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- جدول المزارع (سجل مزرعتك )
CREATE TABLE Farms (
    FarmName NVARCHAR(100) NOT NULL,
    ManagerName NVARCHAR(100) NOT NULL,
    PhoneNumber NVARCHAR(20) NOT NULL,
    Governorate NVARCHAR(50) NOT NULL,
    GPS_Location NVARCHAR(255),
    FarmID INT PRIMARY KEY IDENTITY(1,1),
    UserID INT FOREIGN KEY REFERENCES Users(UserID)
);

-- جدول المطاعم (سجل مطعمك - )
CREATE TABLE Restaurants (
    RestaurantName NVARCHAR(100) NOT NULL,
    ManagerName NVARCHAR(100) NOT NULL,
    PhoneNumber NVARCHAR(20) NOT NULL,
    GPS_Location NVARCHAR(255),
    PreferredCollectionTime NVARCHAR(100),
    RestaurantID INT PRIMARY KEY IDENTITY(1,1),
    UserID INT FOREIGN KEY REFERENCES Users(UserID)
);

-- جدول المنتجات (متجر سمادنا الإلكتروني - Frame 5)
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX),
    Price DECIMAL(18,2) NOT NULL,
    WeightOrSize NVARCHAR(50),
    ImageURL NVARCHAR(255),
    StockQuantity INT NOT NULL
);

-- جدول طلبات الأسمدة (طلب سماد )
CREATE TABLE FertilizerOrders (
    OrderID INT PRIMARY KEY IDENTITY(5000,1),
    UserID INT FOREIGN KEY REFERENCES Users(UserID),
    GPS_Location NVARCHAR(255) NOT NULL,
    PaymentMethod NVARCHAR(50) NOT NULL,
    UsagePurpose NVARCHAR(255),
    AdditionalNotes NVARCHAR(MAX),
    OrderStatus NVARCHAR(50) DEFAULT 'Pending',
    OrderDate DATETIME DEFAULT GETDATE()
);

-- جدول تفاصيل طلبات الأسمدة (العربة )
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES FertilizerOrders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT NOT NULL,
    PriceAtOrder DECIMAL(18,2) NOT NULL
);

-- جدول طلبات نقل الفائض للمطاعم (طلب نقل الفائض )
CREATE TABLE SurplusRequests (
    RequestID INT PRIMARY KEY IDENTITY(7000,1),
    RestaurantID INT FOREIGN KEY REFERENCES Restaurants(RestaurantID),
    FoodType NVARCHAR(100) NOT NULL,
    AvailableQuantity NVARCHAR(50) NOT NULL,
    CollectionTime NVARCHAR(100) NOT NULL,
    GPS_Location NVARCHAR(255) NOT NULL,
    PackagingMethod NVARCHAR(100),
    FoodCondition NVARCHAR(100),
    AdditionalNotes NVARCHAR(MAX),
    RequestStatus NVARCHAR(50) DEFAULT 'Pending',
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- =====================================================================

-- =====================================================================


INSERT INTO Users (FirstName, LastName, Email, PasswordHash, UserType) 
VALUES (N'أحمد', N'المحمد', 'ahmed@farmer.com', 'hash123', 'Farmer');
INSERT INTO Users (FirstName, LastName, Email, PasswordHash, UserType) 
VALUES (N'سارة', N'علي', 'sara@restaurant.com', 'hash456', 'Restaurant');


INSERT INTO Farms (FarmName, ManagerName, PhoneNumber, Governorate, GPS_Location, UserID)
VALUES (N'مزارع النخيل الخضراء', N'أحمد المحمد', '0791234567', N'إربد', '32.5514,35.8514', 1000);
INSERT INTO Restaurants (RestaurantName, ManagerName, PhoneNumber, GPS_Location, PreferredCollectionTime, UserID) 
VALUES (N'مطعم خيرات زمان', N'سارة علي', '0789876543', '29.5321,35.0063', N'الساعة 11 مساءً', 1001);

INSERT INTO Products (ProductName, Description, Price, WeightOrSize, ImageURL, StockQuantity) VALUES 
(N'سماد كمبوست محسن للتربة', N'أكياس غنية بالمواد العضوية', 30.00, N'25 كجم', '/images/compost25.jpg', 100),
(N'سماد عضوي سائل سعة 10 لتر', N'غني بالنيتروجين لتسريع النمو', 10.00, N'10 لتر', '/images/liquid10l.jpg', 50),
(N'Premium Garden Boost', N'لنمو الخضروات الورقية مضاعفة الفعالية', 20.00, N'عبوة قياسية', '/images/gardenboost.jpg', 40),
(N'مستلزمات الحدائق العضوية', N'أربعة قطع أساسية تساعدك في الإنتاجية', 15.00, N'4 قطع', '/images/tools4p.jpg', 25),
(N'باقة سمادنا المتطورة', N'القوة، النضارة والاستدامة للنباتات', 30.00, N'10 كجم', '/images/advanced_pack.jpg', 30),
(N'أواني شتلات سمادنا', N'أواني تتحلل طبيعياً وتغذي التربة', 7.99, N'مجموعة أواني', '/images/pots.jpg', 200);


INSERT INTO FertilizerOrders (UserID, GPS_Location, PaymentMethod, UsagePurpose, AdditionalNotes, OrderStatus) 
VALUES (1000, '32.5514,35.8514', N'الدفع عند الاستلام', N'زراعة خضروات', N'يرجى الاتصال قبل التوصيل', 'Pending');
INSERT INTO OrderDetails (OrderID, ProductID, Quantity, PriceAtOrder)
VALUES (5000, 1, 2, 30.00);


INSERT INTO SurplusRequests (RestaurantID, FoodType, AvailableQuantity, CollectionTime, GPS_Location, PackagingMethod, FoodCondition, AdditionalNotes)
VALUES 
(1, N'بقايا خضروات ومواد تحضير', N'50 كجم', N'غداً صباحاً الساعة 8', '29.5321,35.0063', N'صناديق بلاستيكية', N'طازجة وصالحة للتدوير', N'في ساحة التحميل الخلفية');


select*From Users;

select*From Farms ;

select*From Restaurants  ;

select*From Products  ;

select*From FertilizerOrders   ;

select*From OrderDetails   ;

select*From SurplusRequests  ;



