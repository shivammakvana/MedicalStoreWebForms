/*
  MediCare Pro — Seed Data Import Script (from Excel Workbook)
  ------------------------------------------------------------
  Generated: 2027-01-02
  Contents:
    - 21 Medical / Pharma Suppliers (skipped 4 printing/paper vendors)
    - 8 Pharmacy Categories (Tablet, Injection, Syrup, Capsule, Drops, IV, Powder, Cream)
    - 100 Pharmacy Items (real PackSize from Opening_Stock.[Qty Per Pack], cleaned typos)
    - 100 Opening Stock Batches (realistic testing quantities, LooseSaleRate calculated)
    - 100 StockLedgers Opening entries

  Safety:
    - Fully idempotent (uses WHERE NOT EXISTS checks)
    - Wrapped in a single TRANSACTION with TRY/CATCH rollback on error
    - Preserves all existing data
    - Avoids doubled stock (LooseQty is separate from StripQty)

  Test Scenarios Included:
    - Low Stock (< 5 strips/units) across categories
    - 1 Out of Stock item (StripQty = 0)
    - 5 Tablet/Capsule items with mixed Strip + LooseQty
    - 5 Near-Expiry batches (2027-02 to 2027-04) for ExpiryAlert testing
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;
BEGIN TRY

    DECLARE @UserID INT = ISNULL((SELECT TOP 1 UserID FROM Users ORDER BY UserID ASC), 1);
    DECLARE @Now DATETIME = GETDATE();

    -------------------------------------------------------------------------
    -- 1. SUPPLIERS (21 Pharma / Medical / Surgical Vendors)
    --    Skipped non-pharma: D.M. PRINTERS, FOUR DOTS PRESS, KRISHNA PAPER MART, PUSTAK MAHAL
    -------------------------------------------------------------------------
    DECLARE @Suppliers TABLE (
        SupplierName  NVARCHAR(200),
        ContactPerson NVARCHAR(150),
        Phone         NVARCHAR(50),
        GSTIN         NVARCHAR(50),
        Address       NVARCHAR(500)
    );

    INSERT INTO @Suppliers (SupplierName, ContactPerson, Phone, GSTIN, Address) VALUES
    (N'A R ENTERPRISES', N'ARUN JI', N'7879296128', N'23FARPS9404J2Z1', N'184 SYNERGY REGENCY, GOKUL NAGAR, NEAR BYPASS'),
    (N'ABHAY PHARMA', N'ABHAY JI', N'2561896', N'23AAKFA5760F1ZN', N'59, MUSADDIPURA, UJJAIN, MADHYA PRADESH'),
    (N'ALLIANCE DEVICE CARE PVT LTD', N'ADC', N'7722957459', N'23AAZCA5349N1ZW', N'38, 2ND FLOOR, DAWA BAZAR, INDORE'),
    (N'ATHARVA MEDICAL & SURGICAL', N'GOURAV JI', N'8818885756', N'23GDVPS8687F1ZH', N'12, SUKH SHANTI NAGAR, NEAR BANGALI SQUARE, BICHOLI HAPSI ROAD, INDORE'),
    (N'BANSAL & BANSAL', N'DEVESH JI', N'9827015187', N'23FWGPB4545G1ZS', N'HAWAMAHAL ROAD, MALIPURA, PEERGATE'),
    (N'CS SCIENTIFIC', N'DHARMENDRA JI', N'9827685794', N'23AAVFK5298H1ZP', N'SHOP NO.5, NEW 50/A, FIRST FLOOR, DHARMRAJ COLONY, AIRPORT ROAD, INDORE, M.P.'),
    (N'DMS HEALTHCARE', N'DHIRAJ JI', N'9981542542', N'23CRIPR1281D1ZY', N'574/1, SIDDWAT MARG, MAHAVIR NAGAR, UJJAIN'),
    (N'ENVIRO CARE INDIA', N'RAMNIVAS JI', N'9691808014', N'23CCKPM7147N1Z2', N'56, NEAR JAIN MANDIR, JAIN NAGAR'),
    (N'HARSHA ENTERPRISES', NULL, N'9754137771', N'23AKUPM0800A1ZQ', N'585/2, AKBAR ALI COMPLEX, SHOP NO. 111, INDORE'),
    (N'JHALANI MEDICAL & SURGICAL', N'JHALANI', N'9827224927', N'23AAJFJ3668G1ZA', N'E-66, DAWA BAZAR, UJJAIN'),
    (N'KENA MARKETING PVT LTD', N'MR. PANKAJ RAWAL', N'9227590236', N'24AADCK0807D1Z6', N'C-7/B, SARDAR INDUSTRIAL ESTATE, ROAD NO. 2, AJWA ROAD, VADODARA'),
    (N'LUCKY SURGICALS', N'SHAHRUKH JI', N'7869834404', N'23AWLPS6716L1ZZ', N'26-GF, DAWA BAZAR, 13-14 R.N.T. MARG, INDORE'),
    (N'LYF HEALTHCARE', N'B.K. PATEL', N'9327010280', N'24AAIFL4378E1ZA', N'F-303, SUMEL BUSINESS PARK 6, OPP. HANUMANPURA BRTS, NR DUDESHWAR ROAD, SHAHIBAUG'),
    (N'M.P. MEDICAL AGENCIES', N'AMIT JI', N'9754035710', N'23ABLPA1840J1Z1', N'10, CENTRAL KOTWALI ROAD, UJJAIN'),
    (N'MAYANK TRADERS', N'MAYANK JI', N'0734-2530481', N'23AFOPS3840K1Z2', N'8, GHAT KAR PAR MARG, FREEGANJ, UJJAIN'),
    (N'PRISHA MEDICAL AND SURGICAL', N'MUKESH JI', N'9977061630', N'23ALLPV1784E1ZV', N'66, SABJI MANDI, MAXI ROAD, UJJAIN'),
    (N'RAM JI PHARMA', N'ANAND JI', N'9713333083', N'23ABNPI4175Q1Z3', N'163, VRINDAVAN COLONY, PIPLIYAHANA CHOURAHA, SCH.140, INDORE'),
    (N'RITESH TRADING CORPORATION', N'RITESH JI', N'8818835100', N'23AJIPM6413G1ZF', N'157, SHASTRI NAGAR, RATLAM'),
    (N'RUDRA ENTERPRISES', N'ARCHIT JI', N'9179585333', N'23APFPD8533H1Z4', N'211, GOYAL NAGAR, INDORE'),
    (N'RX PHARMA SOLUTIONS', N'DHRUVESH JI', N'9479808726', N'23CDMPS2119F1ZN', N'178, CHITRA COMPLEX, 3RD FLOOR, ZONE-1, M.P. NAGAR'),
    (N'SAR HEALTHLINE PVT.LTD', N'RAJAT JI', N'9009516134', N'23AAECS9623A1ZP', N'105-A, 1ST FLOOR, VIKRAM URBANE, BHAMORI ROAD, INDORE');

    INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, GSTIN, Address, IsActive, CreatedAt)
    SELECT s.SupplierName, s.ContactPerson, s.Phone, NULL, s.GSTIN, s.Address, 1, @Now
    FROM @Suppliers s
    WHERE NOT EXISTS (
        SELECT 1 FROM Suppliers existing
        WHERE UPPER(LTRIM(RTRIM(existing.SupplierName))) = UPPER(LTRIM(RTRIM(s.SupplierName)))
    );

    -------------------------------------------------------------------------
    -- 2. CATEGORIES (8 Pharmacy Categories)
    -------------------------------------------------------------------------
    DECLARE @Categories TABLE (CategoryName NVARCHAR(100));
    INSERT INTO @Categories (CategoryName) VALUES
    (N'Tablet'), (N'Injection'), (N'Syrup'), (N'Capsule'),
    (N'Drops'), (N'IV'), (N'Powder'), (N'Cream');

    INSERT INTO Categories (CategoryName, IsActive, CreatedAt)
    SELECT c.CategoryName, 1, @Now
    FROM @Categories c
    WHERE NOT EXISTS (
        SELECT 1 FROM Categories existing
        WHERE UPPER(LTRIM(RTRIM(existing.CategoryName))) = UPPER(LTRIM(RTRIM(c.CategoryName)))
    );

    -------------------------------------------------------------------------
    -- 3. STAGING: 100 ITEMS + OPENING STOCK (Scaled Testing Quantities)
    -------------------------------------------------------------------------
    DECLARE @SeedItems TABLE (
        ItemCode     NVARCHAR(50),
        ItemName     NVARCHAR(200),
        CategoryName NVARCHAR(100),
        CompanyName  NVARCHAR(200),
        Unit         NVARCHAR(50),
        HSNCode      NVARCHAR(50),
        GSTPercent   DECIMAL(10,2),
        PackSize     INT,
        SaleType     NVARCHAR(20),
        BatchNo      NVARCHAR(50),
        StripQty     INT,
        LooseQty     INT,
        PurchaseRate DECIMAL(18,2),
        SaleRate     DECIMAL(18,2),
        MRP          DECIMAL(18,2),
        ExpiryDate   DATE
    );

    INSERT INTO @SeedItems
    (ItemCode, ItemName, CategoryName, CompanyName, Unit, HSNCode, GSTPercent, PackSize, SaleType, BatchNo, StripQty, LooseQty, PurchaseRate, SaleRate, MRP, ExpiryDate)
    VALUES
    -- TABLETS (35) — Testing Qty 15–50 strips; 2 Low Stock (2, 4), 1 Out of Stock (0), 3 LooseQty samples, 2 Near Expiry
    (N'PHTA10580', N'NODARD PLUS', N'Tablet', N'CIPLA LTD', N'Strip', N'3004', 5.00, 10, N'Both', N'B27-0001', 45, 5, 10.95, 25.00, 25.00, '2028-06-30'),
    (N'PHTA14200', N'PANTOCID D CAP 15', N'Tablet', N'SUN PHARMA', N'Strip', N'30049039', 5.00, 15, N'Both', N'B27-0002', 40, 4, 126.52, 202.50, 202.50, '2028-09-30'),
    (N'PHTA9403',  N'ACILOC RD TAB', N'Tablet', N'CADILA', N'Strip', N'3004', 5.00, 15, N'Both', N'B27-0003', 35, 0, 72.15, 86.53, 86.53, '2028-12-31'), -- SaleRate matched to MRP
    (N'PHTA9705',  N'CHESTON COLD TAB', N'Tablet', N'CIPLA', N'Strip', N'30049031', 5.00, 10, N'Both', N'B27-0004', 50, 0, 19.05, 25.00, 25.00, '2029-03-31'),
    (N'PHTA11140', N'THYRONORM 100MCG TAB', N'Tablet', N'ABBOTT INDIA LTD', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0005', 30, 0, 129.46, 169.00, 169.00, '2028-06-30'),
    (N'PHTA10801', N'PTU 50MG TAB', N'Tablet', N'Macleods Pharmaceuticals', N'Bottle', N'30043190', 5.00, 1, N'Strip', N'B27-0006', 18, 0, 751.92, 897.18, 897.18, '2028-09-30'),
    (N'PHTA11373', N'ZERODOL SP TAB', N'Tablet', N'Ipca Laboratories Ltd', N'Strip', N'300490', 5.00, 10, N'Both', N'B27-0007', 42, 6, 103.45, 139.69, 139.69, '2028-12-31'),
    (N'PHTA10569', N'NIKORAN 5MG TAB', N'Tablet', N'USV PVT LTD', N'Strip', N'30049099', 5.00, 1, N'Strip', N'B27-0008', 22, 0, 339.26, 494.76, 494.76, '2029-03-31'),
    (N'PHTA9633',  N'CALPOL TAB', N'Tablet', N'GSK', N'Strip', N'30049069', 5.00, 15, N'Both', N'B27-0009', 48, 0, 10.93, 14.26, 14.26, '2028-06-30'),
    (N'PHTA10556', N'NEXICHARGE GOLD', N'Tablet', N'NEXINA HEALTHCARE PVT LTD', N'Strip', N'21069099', 5.00, 10, N'Both', N'B27-0010', 20, 0, 377.14, 463.00, 463.00, '2028-09-30'),
    (N'PHTA11028', N'STREPSILS ORANGE TAB', N'Tablet', N'RECKITT BENCKISER PVT LTD', N'Strip', N'30049099', 5.00, 8, N'Both', N'B27-0011', 35, 0, 22.24, 28.00, 28.00, '2028-12-31'),
    (N'PHTA9806',  N'CTZ TAB', N'Tablet', N'NOVITA HEALTHCARE PVT LTD', N'Strip', N'3004', 5.00, 20, N'Both', N'B27-0012', 40, 0, 7.62, 20.00, 20.00, '2029-03-31'),
    (N'PHTA10400', N'MEGACECLO SP TAB', N'Tablet', N'ARISTO PHARMACEUTICALS', N'Strip', N'30049099', 5.00, 10, N'Both', N'B27-0013', 28, 0, 20.95, 100.00, 100.00, '2028-06-30'),
    (N'PHTA9929',  N'DYDROBOON TAB', N'Tablet', N'MANKIND PHARMA PVT LTD', N'Strip', N'3004', 5.00, 10, N'Both', N'B27-0014', 15, 0, 560.21, 668.43, 668.43, '2028-09-30'),
    (N'PHTA9668',  N'CCM TAB', N'Tablet', N'GSK', N'Strip', N'30045090', 5.00, 1, N'Strip', N'B27-0015', 16, 0, 427.86, 562.00, 562.00, '2028-12-31'),
    (N'PHTA10318', N'LIMCEE TAB', N'Tablet', N'ABBOTT', N'Strip', N'2106', 5.00, 15, N'Both', N'B27-0016', 50, 0, 18.93, 24.68, 24.68, '2029-03-31'),
    (N'PHTA10775', N'PROGYNOVA 2MG TAB', N'Tablet', N'BAYER ZYDUS PHARMA PVT LTD', N'Strip', N'3004', 5.00, 1, N'Strip', N'B27-0017', 20, 0, 450.00, 590.63, 590.63, '2028-06-30'),
    (N'PHTA10252', N'K COR 5MG TAB', N'Tablet', N'Macleods Pharmaceuticals', N'Strip', N'30049079', 5.00, 1, N'Strip', N'B27-0018', 18, 0, 237.18, 374.34, 374.34, '2028-09-30'),
    (N'PHTA9952',  N'ECOSPRIN 75MG TAB', N'Tablet', N'USV PVT LTD', N'Strip', N'30049062', 5.00, 14, N'Both', N'B27-0019', 45, 0, 4.34, 5.29, 5.29, '2028-12-31'),
    (N'PHTA13544', N'LIVOGEN Z TAB 15', N'Tablet', N'GENERIC', N'Strip', N'30045010', 5.00, 15, N'Both', N'B27-0020', 32, 0, 82.98, 108.92, 108.92, '2029-03-31'),
    (N'PHTA10700', N'PANTOCID 40MG TAB', N'Tablet', N'SUN PHARMACEUTICALS PVT LTD', N'Strip', N'30049039', 5.00, 15, N'Both', N'B27-0021', 38, 0, 134.33, 195.94, 195.94, '2028-06-30'),
    (N'PHTA9489',  N'APALE M TABLET', N'Tablet', N'Uniza Healthcare LLP', N'Strip', N'30049049', 5.00, 10, N'Both', N'B27-0022', 24, 0, 189.72, 213.56, 213.56, '2028-09-30'),
    (N'PHTA9944',  N'DYTOR PLUS 5MG TAB', N'Tablet', N'CIPLA LTD', N'Strip', N'30049079', 5.00, 15, N'Both', N'B27-0023', 26, 0, 82.65, 99.00, 99.00, '2027-02-28'), -- Near Expiry test
    (N'PHTA9631',  N'CALPOL 650MG TAB', N'Tablet', N'GSK', N'Strip', N'30049069', 5.00, 15, N'Both', N'B27-0024', 50, 0, 24.58, 32.04, 32.04, '2029-03-31'),
    (N'PHTA10262', N'KOFLET LOZENGES', N'Tablet', N'HIMALAYA', N'Strip', N'3004', 5.00, 1, N'Strip', N'B27-0025', 40, 0, 1.00, 2.00, 2.00, '2028-06-30'),
    (N'PHTA11371', N'ZERODOL P TAB', N'Tablet', N'Ipca Laboratories Ltd', N'Strip', N'30049069', 5.00, 10, N'Both', N'B27-0026', 36, 0, 52.07, 75.94, 75.94, '2028-09-30'),
    (N'PHTA10049', N'FASTCLAV 500MG TAB', N'Tablet', N'IPCA LABORATORIES', N'Strip', N'30049099', 5.00, 10, N'Both', N'B27-0027', 4, 0, 365.66, 665.62, 665.62, '2028-12-31'), -- Low Stock test
    (N'PHPU12837', N'NUROKIND FAST DIST STRIP TAB', N'Tablet', N'GENERIC', N'Strip', N'3004', 5.00, 1, N'Strip', N'B27-0028', 25, 0, 18.98, 22.65, 22.65, '2029-03-31'),
    (N'PHTA9912',  N'DRONIS 30 TAB', N'Tablet', N'SUN PHARMACEUTICAL', N'Strip', N'3004', 0.00, 1, N'Strip', N'B27-0029', 15, 0, 424.00, 530.00, 530.00, '2028-06-30'),
    (N'PHTA11282', N'VEE CEE Z TAB', N'Tablet', N'Curewell Drugs and Pharmaceuticals Pvt Ltd', N'Strip', N'30045035', 5.00, 15, N'Both', N'B27-0030', 22, 0, 19.05, 40.00, 40.00, '2028-09-30'),
    (N'PHTA9902',  N'DOXINATE PLUS TAB', N'Tablet', N'MANEESH PHARMACEUTICALS', N'Strip', N'3004', 5.00, 15, N'Both', N'B27-0031', 2, 0, 242.00, 317.00, 317.00, '2027-03-15'), -- Low Stock + Near Expiry
    (N'PHTA9945',  N'DYTOR PLUS LS TAB', N'Tablet', N'CIPLA LTD', N'Strip', N'3004', 5.00, 15, N'Both', N'B27-0032', 20, 0, 65.41, 78.05, 78.05, '2029-03-31'),
    (N'PHTA9774',  N'COMBIFLAM TAB', N'Tablet', N'Sanofi India Ltd', N'Strip', N'30049063', 5.00, 20, N'Both', N'B27-0033', 42, 0, 43.77, 52.23, 52.23, '2028-06-30'),
    (N'PHTA10554', N'NEXIBONE 750 TAB', N'Tablet', N'NEXINA HEALTHCARE PVT LTD', N'Strip', N'21069099', 5.00, 10, N'Both', N'B27-0034', 0, 0, 147.81, 169.00, 169.00, '2028-09-30'), -- Out of Stock test
    (N'PHTA10401', N'MEGACELO P TAB', N'Tablet', N'ARISTO PHARMACEUTICALS', N'Strip', N'30049099', 5.00, 10, N'Both', N'B27-0035', 30, 0, 9.52, 50.00, 50.00, '2028-12-31'),

    -- INJECTIONS (20) — Testing Qty 20–60 vials; 2 Low Stock (3, 4), 1 Near Expiry
    (N'PHIN6447',  N'ACILOC 50MG INJ', N'Injection', N'CADILA', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0036', 60, 0, 5.64, 6.75, 6.75, '2029-03-31'),
    (N'PHIN6627',  N'EMISAFE INJ', N'Injection', N'NOTION', N'Vial', N'300490', 5.00, 1, N'Strip', N'B27-0037', 50, 0, 3.00, 11.72, 11.72, '2028-06-30'),
    (N'PHIN6842',  N'NORAD INJ', N'Injection', N'NEON', N'Vial', N'30049079', 5.00, 1, N'Strip', N'B27-0038', 35, 0, 13.70, 43.06, 43.06, '2028-09-30'),
    (N'PHIN7017',  N'VOMIKIND INJ 2 ML', N'Injection', N'MANKIND PHARMA', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0039', 45, 0, 3.38, 12.52, 12.52, '2028-12-31'),
    (N'PHIN13489', N'TRAMASURE INJ', N'Injection', N'GENERIC', N'Vial', N'30049099', 5.00, 1, N'Strip', N'B27-0040', 30, 0, 8.62, 25.30, 25.30, '2029-03-31'),
    (N'PHIN6843',  N'NOTIDOL 2ML INJ', N'Injection', N'Notion Pharma', N'Vial', N'30152019', 5.00, 1, N'Strip', N'B27-0041', 40, 0, 4.50, 23.44, 23.44, '2028-06-30'),
    (N'PHIN6763',  N'MEGAFENAC AQ 1ML INJ', N'Injection', N'Notion Pharma', N'Vial', N'300490', 5.00, 1, N'Strip', N'B27-0042', 42, 0, 3.00, 25.31, 25.31, '2028-09-30'),
    (N'PHIN13792', N'AMIKAMAC 500MG INJ', N'Injection', N'GENERIC', N'Vial', N'300490', 5.00, 1, N'Strip', N'B27-0043', 25, 0, 22.00, 100.00, 100.00, '2028-12-31'),
    (N'PHIN6593',  N'DEXONA 2 ML', N'Injection', N'ZYDUS CADILLA', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0044', 55, 0, 8.33, 11.00, 11.00, '2029-03-31'),
    (N'PHIN6951',  N'T.T. INJ', N'Injection', N'CIPLA LTD', N'Vial', N'3005', 5.00, 1, N'Strip', N'B27-0045', 40, 0, 9.00, 9.17, 13.00, '2028-06-30'),
    (N'PHIN6783',  N'MILIBACT 1.5GM INJ', N'Injection', N'Glenmark', N'Vial', N'30042019', 5.00, 1, N'Strip', N'B27-0046', 4, 0, 30.50, 200.00, 200.00, '2028-09-30'), -- Low Stock test
    (N'PHIN7010',  N'VASOCON INJ', N'Injection', N'NEON LABORATORIES', N'Vial', N'30049099', 5.00, 1, N'Strip', N'B27-0047', 28, 0, 10.20, 13.00, 13.00, '2028-12-31'),
    (N'PHIN6626',  N'EMESET INJ 4ML', N'Injection', N'CIPLA', N'Vial', N'30049035', 5.00, 1, N'Strip', N'B27-0048', 36, 0, 19.50, 25.44, 25.44, '2029-03-31'),
    (N'PHIN6933',  N'SODIUM BICORBONATE 10ML', N'Injection', N'Life Care Pharma', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0049', 30, 0, 5.71, 11.00, 11.00, '2028-06-30'),
    (N'PHIN6761',  N'MEDZOL 5ML INJ', N'Injection', N'Themis', N'Vial', N'30049099', 5.00, 1, N'Strip', N'B27-0050', 22, 0, 18.50, 32.00, 32.00, '2028-09-30'),
    (N'PHIN6656',  N'FEBRINIL 3ML', N'Injection', N'Svizera Healthcare Pvt Ltd', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0051', 26, 0, 8.88, 11.58, 11.58, '2028-12-31'),
    (N'PHIN7001',  N'TROPINE 1ML INJ', N'Injection', N'NEON LABORATORIES', N'Vial', N'3004', 5.00, 1, N'Strip', N'B27-0052', 24, 0, 5.73, 7.00, 7.00, '2029-03-31'),
    (N'PHIN6734',  N'LEVOSULF 2ML INJ', N'Injection', N'BIOGEN', N'Vial', N'30049099', 5.00, 1, N'Strip', N'B27-0053', 20, 0, 54.00, 92.81, 92.81, '2027-03-31'), -- Near Expiry test
    (N'PHIN13599', N'MEROTROL 1 GM INJ', N'Injection', N'LUPIN PVT', N'Vial', N'30041090', 5.00, 1, N'Strip', N'B27-0054', 3, 0, 129.00, 950.00, 950.00, '2028-09-30'), -- Low Stock test
    (N'PHIN6913',  N'RANITIDINE INJ', N'Injection', N'Notion Pharma', N'Vial', N'30042019', 5.00, 1, N'Strip', N'B27-0055', 45, 0, 3.33, 7.00, 7.00, '2028-12-31'),

    -- SYRUPS (12) — Testing Qty 8–25 bottles; 1 Low Stock (3), 1 Near Expiry
    (N'PHSY9156',  N'IBUGESIC PLUS 100ML', N'Syrup', N'CIPLA', N'Bottle', N'30049063', 5.00, 1, N'Strip', N'B27-0056', 25, 0, 47.44, 56.61, 56.61, '2029-03-31'),
    (N'PHSY9020',  N'ARACHITAL 60K LIQUID', N'Syrup', N'ABBOTT', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0057', 18, 0, 90.61, 108.12, 108.12, '2028-06-30'),
    (N'PHSY9329',  N'SUCRAL O 200ML SYRUP', N'Syrup', N'Strassenburg Pharmaceuticals Ltd', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0058', 15, 0, 254.48, 312.19, 312.19, '2028-09-30'),
    (N'PHSY9060',  N'BUTADRYL 100ML SYP', N'Syrup', N'MEDLEY', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0059', 14, 0, 128.73, 160.96, 160.96, '2028-12-31'),
    (N'PHSY9159',  N'INSTARAFT SYRUP 200ML', N'Syrup', N'SUN PHARMA', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0060', 12, 0, 144.33, 210.94, 210.94, '2029-03-31'),
    (N'PHSY9115',  N'DUPHALAC 150ML SYRUP', N'Syrup', N'ABBOTT', N'Bottle', N'30049039', 5.00, 1, N'Strip', N'B27-0061', 16, 0, 150.96, 196.87, 196.87, '2027-04-15'), -- Near Expiry test
    (N'PHSY9364',  N'ZEDEX SF 100ML SYRUP', N'Syrup', N'Dr Reddy''s', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0062', 15, 0, 159.50, 190.31, 190.31, '2028-09-30'),
    (N'PHSY9076',  N'CITAL 100ML SYRUP', N'Syrup', N'INDOCO REMEDIES', N'Bottle', N'3002', 5.00, 1, N'Strip', N'B27-0063', 10, 0, 99.81, 119.53, 119.53, '2028-12-31'),
    (N'PHSY9208',  N'M2 TONE SYRUP', N'Syrup', N'Charak Pharma Pvt Ltd', N'Bottle', N'30049087', 5.00, 1, N'Strip', N'B27-0064', 12, 0, 128.76, 159.00, 159.00, '2029-03-31'),
    (N'PHSY13716', N'SETFLOW SYP', N'Syrup', N'GENERIC', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0065', 8, 0, 200.00, 262.50, 262.50, '2028-06-30'),
    (N'PHSY9285',  N'POTKLOR 200ML SYRUP', N'Syrup', N'WALTER BUSHNELL', N'Bottle', N'3003', 5.00, 1, N'Strip', N'B27-0066', 10, 0, 51.62, 64.10, 64.10, '2028-09-30'),
    (N'PHSY9024',  N'ASCORIL D PLUS SYRUP 100ML', N'Syrup', N'Glenmark', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0067', 3, 0, 120.71, 158.00, 158.00, '2028-12-31'), -- Low Stock test

    -- CAPSULES (12) — Testing Qty 12–40 strips; 1 Low Stock (3), 2 LooseQty samples
    (N'PHCA5938',  N'PANTOCID DSR CAP', N'Capsule', N'SUN PHARMA', N'Strip', N'30049039', 5.00, 15, N'Both', N'B27-0068', 40, 5, 172.45, 252.19, 252.19, '2029-03-31'),
    (N'PHCA5838',  N'ECOSPRIN GOLD 20MG CAP', N'Capsule', N'USV', N'Strip', N'3004', 5.00, 15, N'Both', N'B27-0069', 28, 0, 159.80, 182.00, 182.00, '2028-06-30'),
    (N'PHCA5937',  N'PANTOCID D CAP', N'Capsule', N'SUN PHARMA', N'Strip', N'30049039', 5.00, 10, N'Both', N'B27-0070', 30, 3, 84.35, 122.81, 122.81, '2028-09-30'),
    (N'PHCA5862',  N'FORCAN 50MG CAP', N'Capsule', N'CIPLA', N'Strip', N'30049029', 5.00, 1, N'Strip', N'B27-0071', 22, 0, 30.97, 40.65, 40.65, '2028-12-31'),
    (N'PHCA5807',  N'CYRA D CAP', N'Capsule', N'SYSTOPIC', N'Strip', N'3004', 5.00, 10, N'Both', N'B27-0072', 25, 0, 38.86, 48.00, 48.00, '2029-03-31'),
    (N'PHCA5836',  N'ECOSPRIN GOLD 10 CAP', N'Capsule', N'USV', N'Strip', N'30049062', 5.00, 15, N'Both', N'B27-0073', 20, 0, 102.67, 129.19, 129.19, '2028-06-30'),
    (N'PHCA5839',  N'ECOSPRIN GOLD 40 CAP', N'Capsule', N'USV', N'Strip', N'30019062', 5.00, 15, N'Both', N'B27-0074', 18, 0, 199.49, 258.19, 258.19, '2028-09-30'),
    (N'PHCA6039',  N'VIZYLAC CAP', N'Capsule', N'Torrent', N'Strip', N'3004', 5.00, 15, N'Both', N'B27-0075', 24, 0, 64.96, 78.47, 78.47, '2028-12-31'),
    (N'PHCA5845',  N'ESOMLITE-DSR CAP', N'Capsule', N'GENERIC', N'Strip', N'30049069', 5.00, 10, N'Both', N'B27-0076', 16, 0, 75.43, 103.00, 103.00, '2029-03-31'),
    (N'PHCA5799',  N'CLOPITAB A 75MG CAP', N'Capsule', N'LUPIN', N'Strip', N'30049079', 5.00, 15, N'Both', N'B27-0077', 15, 0, 104.76, 125.00, 125.00, '2028-06-30'),
    (N'PHCA5997',  N'ROSULESS GOLD 20MG CAP', N'Capsule', N'CORONA', N'Strip', N'30049099', 5.00, 15, N'Both', N'B27-0078', 3, 0, 342.03, 408.10, 408.10, '2028-09-30'), -- Low Stock test
    (N'PHCA5822',  N'DOXY 1L DR FORTE CAP', N'Capsule', N'USV', N'Strip', N'30042049', 5.00, 10, N'Both', N'B27-0079', 14, 0, 81.50, 113.20, 113.20, '2028-12-31'),

    -- DROPS (6) — Testing Qty 6–15 bottles; 1 Low Stock (2)
    (N'PHDR6213',  N'CIPLOX D 10ML DROP', N'Drops', N'CIPLA', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0080', 15, 0, 22.93, 27.00, 27.00, '2029-03-31'),
    (N'PHDR6214',  N'CIPLOX EYE DROP', N'Drops', N'CIPLA', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0081', 12, 0, 12.63, 16.48, 16.48, '2028-06-30'),
    (N'PHDR6277',  N'OTOLIN H', N'Drops', N'LINCOLN PHARMA', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0082', 10, 0, 63.09, 75.28, 75.28, '2028-09-30'),
    (N'PHDR6285',  N'REFRESH TEARS 10ML DROP', N'Drops', N'ALLERGAN HEALTHCARE', N'Bottle', N'3004', 5.00, 1, N'Strip', N'B27-0083', 8, 0, 108.48, 131.28, 131.28, '2028-12-31'),
    (N'PHDR6308',  N'YZINC DROP', N'Drops', N'YGEIA HEALTH', N'Bottle', N'3306', 5.00, 1, N'Strip', N'B27-0084', 9, 0, 80.10, 92.00, 92.00, '2029-03-31'),
    (N'PHDR6210',  N'CALPOL 15ML DROP', N'Drops', N'GSK', N'Bottle', N'30049069', 5.00, 1, N'Strip', N'B27-0085', 2, 0, 23.60, 31.00, 31.00, '2028-06-30'), -- Low Stock test

    -- IV FLUIDS (5) — Scaled down from 5,000+ to 25–80 bottles
    (N'PHIV7119',  N'NS 100ML STERIPORT', N'IV', N'Steriport', N'Bottle', N'30045020', 5.00, 1, N'Strip', N'B27-0086', 80, 0, 16.00, 45.00, 45.00, '2028-09-30'),
    (N'PHIV7086',  N'IV NS 100ML', N'IV', N'AMANTA', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0087', 75, 0, 9.75, 21.00, 21.00, '2028-12-31'),
    (N'PHIV7077',  N'IV MANNITOL 100ML', N'IV', N'AMANTA', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0088', 40, 0, 22.50, 37.80, 37.80, '2029-03-31'),
    (N'PHIV7124',  N'PANTOCID IV', N'IV', N'SUN PHARMA', N'Bottle', N'30049039', 5.00, 1, N'Strip', N'B27-0089', 35, 0, 9.92, 53.89, 53.89, '2028-06-30'),
    (N'PHIV7097',  N'IV RL 500 ML', N'IV', N'AMANTA', N'Bottle', N'30049099', 5.00, 1, N'Strip', N'B27-0090', 30, 0, 19.25, 60.00, 60.00, '2028-09-30'),

    -- POWDERS (5) — Testing Qty 15–45 sachets; 1 Low Stock (4)
    (N'PHPO7426',  N'ELECTRAL 21 80G POWDER', N'Powder', N'FDC LTD', N'Sachet', N'3004', 5.00, 1, N'Strip', N'B27-0091', 45, 0, 17.56, 23.00, 23.00, '2028-12-31'),
    (N'PHPO7428',  N'ENO LEMON 5GM', N'Powder', N'GSK', N'Sachet', N'3004', 5.00, 1, N'Strip', N'B27-0092', 40, 0, 8.14, 10.00, 10.00, '2029-03-31'),
    (N'PHPO7440',  N'FRUTOLYTE SACHETS', N'Powder', N'SYNCHEM LAB', N'Sachet', N'3004', 5.00, 1, N'Strip', N'B27-0093', 25, 0, 3.80, 4.75, 4.75, '2028-06-30'),
    (N'PHPO7395',  N'ARGIPREG 5GM', N'Powder', N'MANKIND PHARMA LTD', N'Sachet', N'3004', 5.00, 1, N'Strip', N'B27-0094', 20, 0, 31.45, 60.83, 60.83, '2028-09-30'),
    (N'PHPO7441',  N'GASOFAST POUCH JIRA', N'Powder', N'MANKIND PHARMA LTD', N'Sachet', N'330610', 5.00, 1, N'Strip', N'B27-0095', 4, 0, 6.86, 10.00, 10.00, '2028-12-31'), -- Low Stock test

    -- CREAMS (5) — Testing Qty 6–20 tubes; 1 Low Stock (2), 1 Near Expiry
    (N'PHCR6189',  N'ZANDU BALM 10GM', N'Cream', N'EMAMI LTD', N'Tube', N'30049011', 5.00, 1, N'Strip', N'B27-0096', 20, 0, 39.11, 43.00, 43.00, '2029-03-31'),
    (N'PHCR6156',  N'PANDERM CREAM 15GM', N'Cream', N'MACLEODES', N'Tube', N'30042039', 5.00, 1, N'Strip', N'B27-0097', 12, 0, 92.40, 110.25, 110.25, '2027-02-15'), -- Near Expiry test
    (N'PHCR6180',  N'T BACT OINT. 5GM', N'Cream', N'GSK', N'Tube', N'30042099', 5.00, 1, N'Strip', N'B27-0098', 10, 0, 83.08, 108.36, 108.36, '2028-09-30'),
    (N'PHCR14295', N'CILCAN-CM CREAM', N'Cream', N'GENERIC', N'Tube', N'30059090', 5.00, 1, N'Strip', N'B27-0099', 8, 0, 510.72, 670.32, 670.32, '2028-12-31'),
    (N'PHCR6182',  N'TERBINAFORCE 10GM CREAM', N'Cream', N'MANKIND PHARMA', N'Tube', N'30049029', 5.00, 1, N'Strip', N'B27-0100', 2, 0, 43.00, 55.12, 55.12, '2029-03-31'); -- Low Stock test

    -------------------------------------------------------------------------
    -- 4. INSERT ITEMS (100 Pharmacy Items)
    -------------------------------------------------------------------------
    INSERT INTO Items (CategoryID, ItemName, ItemCode, GenericName, CompanyName, Unit, HSNCode, GSTPercent, PackSize, SaleType, IsActive, CreatedAt)
    SELECT
        c.CategoryID,
        s.ItemName,
        s.ItemCode,
        NULL,
        s.CompanyName,
        s.Unit,
        s.HSNCode,
        s.GSTPercent,
        s.PackSize,
        s.SaleType,
        1,
        @Now
    FROM @SeedItems s
    INNER JOIN Categories c
        ON UPPER(LTRIM(RTRIM(c.CategoryName))) = UPPER(LTRIM(RTRIM(s.CategoryName)))
    WHERE NOT EXISTS (
        SELECT 1 FROM Items existing
        WHERE existing.ItemCode = s.ItemCode
    );

    -------------------------------------------------------------------------
    -- 5. INSERT ITEM BATCHES (100 Opening Stock Batches)
    -------------------------------------------------------------------------
    DECLARE @InsertedBatches TABLE (
        BatchId  INT,
        ItemId   INT,
        StripQty INT
    );

    INSERT INTO ItemBatches (ItemId, BatchNo, PurchaseRate, SaleRate, LooseSaleRate, MRP, Quantity, StripQty, LooseQty, ExpiryDate, IsActive)
    OUTPUT inserted.BatchId, inserted.ItemId, inserted.StripQty
    INTO @InsertedBatches (BatchId, ItemId, StripQty)
    SELECT
        i.ItemId,
        s.BatchNo,
        s.PurchaseRate,
        s.SaleRate,
        CASE WHEN s.PackSize > 1 THEN ROUND(s.SaleRate / CAST(s.PackSize AS DECIMAL(10,2)), 2) ELSE s.SaleRate END,
        s.MRP,
        s.StripQty,
        s.StripQty,
        s.LooseQty,
        s.ExpiryDate,
        1
    FROM @SeedItems s
    INNER JOIN Items i ON i.ItemCode = s.ItemCode
    WHERE NOT EXISTS (
        SELECT 1 FROM ItemBatches existing
        WHERE existing.ItemId = i.ItemId AND existing.BatchNo = s.BatchNo
    );

    -------------------------------------------------------------------------
    -- 6. INSERT OPENING STOCK LEDGER ENTRIES
    -------------------------------------------------------------------------
    INSERT INTO StockLedgers (ItemId, BatchId, TxnType, SaleMode, Quantity, BalanceQty, RefID, RefType, TxnDate, UserID)
    SELECT
        b.ItemId,
        b.BatchId,
        N'Opening',
        N'Strip',
        b.StripQty,
        b.StripQty,
        NULL,
        N'Opening',
        @Now,
        @UserID
    FROM @InsertedBatches b;

    COMMIT TRANSACTION;
    PRINT 'Seed data import completed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
    RAISERROR(@ErrMsg, 16, 1);
END CATCH;
