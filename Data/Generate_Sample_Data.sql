-- Environmental Sustainability Sample Data Generation Script
-- This script generates realistic sample data for environmental sustainability analytics

USE EnvironmentalSustainabilityDB;
GO

-- Clear existing sample data
DELETE FROM ESG.SustainabilityMetrics;
DELETE FROM ESG.ComplianceTracking;
DELETE FROM Waste.WasteGeneration;
DELETE FROM Water.WaterUsage;
DELETE FROM Energy.EnergyConsumption;
DELETE FROM Carbon.EmissionSources;
DELETE FROM REF.Facilities;
DELETE FROM REF.EmissionFactors;

-- Insert Reference Data
INSERT INTO REF.EmissionFactors (Source, Unit, EmissionFactor, Scope, CreatedDate)
VALUES 
    ('Electricity', 'kWh', 0.4, 2, GETDATE()),
    ('Natural Gas', 'therms', 5.3, 1, GETDATE()),
    ('Gasoline', 'gallons', 19.6, 1, GETDATE()),
    ('Diesel', 'gallons', 22.4, 1, GETDATE()),
    ('Propane', 'gallons', 12.7, 1, GETDATE()),
    ('Coal', 'tons', 2000.0, 1, GETDATE()),
    ('Jet Fuel', 'gallons', 21.1, 3, GETDATE()),
    ('Heating Oil', 'gallons', 22.4, 1, GETDATE());

INSERT INTO REF.Facilities (FacilityID, FacilityName, FacilityType, Location, SquareFootage, Employees, CreatedDate)
VALUES 
    (1, 'Corporate Headquarters', 'Office', 'New York, NY', 150000, 500, GETDATE()),
    (2, 'Manufacturing Plant A', 'Manufacturing', 'Detroit, MI', 300000, 200, GETDATE()),
    (3, 'Distribution Center', 'Warehouse', 'Chicago, IL', 500000, 100, GETDATE()),
    (4, 'Research Facility', 'Laboratory', 'San Francisco, CA', 75000, 150, GETDATE()),
    (5, 'Regional Office West', 'Office', 'Los Angeles, CA', 50000, 100, GETDATE()),
    (6, 'Regional Office East', 'Office', 'Boston, MA', 40000, 75, GETDATE()),
    (7, 'Manufacturing Plant B', 'Manufacturing', 'Houston, TX', 250000, 180, GETDATE()),
    (8, 'Data Center', 'Technology', 'Phoenix, AZ', 25000, 25, GETDATE());

-- Generate Energy Consumption Data (12 months)
DECLARE @StartDate DATE = DATEADD(YEAR, -1, GETDATE());
DECLARE @EndDate DATE = GETDATE();
DECLARE @CurrentDate DATE = @StartDate;

WHILE @CurrentDate <= @EndDate
BEGIN
    INSERT INTO Energy.EnergyConsumption (FacilityID, EnergyType, ConsumptionAmount, Unit, ConsumptionDate, Cost, CreatedDate)
    SELECT 
        f.FacilityID,
        'Electricity',
        CASE 
            WHEN f.FacilityType = 'Office' THEN ROUND(f.SquareFootage * 4.2 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Manufacturing' THEN ROUND(f.SquareFootage * 12.5 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Warehouse' THEN ROUND(f.SquareFootage * 2.1 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Laboratory' THEN ROUND(f.SquareFootage * 8.3 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Technology' THEN ROUND(f.SquareFootage * 25.0 * (0.8 + RAND() * 0.4), 2)
        END,
        'kWh',
        @CurrentDate,
        CASE 
            WHEN f.FacilityType = 'Office' THEN ROUND(f.SquareFootage * 4.2 * 0.12 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Manufacturing' THEN ROUND(f.SquareFootage * 12.5 * 0.12 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Warehouse' THEN ROUND(f.SquareFootage * 2.1 * 0.12 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Laboratory' THEN ROUND(f.SquareFootage * 8.3 * 0.12 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Technology' THEN ROUND(f.SquareFootage * 25.0 * 0.12 * (0.8 + RAND() * 0.4), 2)
        END,
        GETDATE()
    FROM REF.Facilities f;

    -- Natural Gas for heating (seasonal variation)
    INSERT INTO Energy.EnergyConsumption (FacilityID, EnergyType, ConsumptionAmount, Unit, ConsumptionDate, Cost, CreatedDate)
    SELECT 
        f.FacilityID,
        'Natural Gas',
        CASE 
            WHEN MONTH(@CurrentDate) IN (12, 1, 2, 3) THEN ROUND(f.SquareFootage * 0.8 * (0.8 + RAND() * 0.4), 2)
            WHEN MONTH(@CurrentDate) IN (4, 5, 10, 11) THEN ROUND(f.SquareFootage * 0.4 * (0.8 + RAND() * 0.4), 2)
            ELSE ROUND(f.SquareFootage * 0.1 * (0.8 + RAND() * 0.4), 2)
        END,
        'therms',
        @CurrentDate,
        CASE 
            WHEN MONTH(@CurrentDate) IN (12, 1, 2, 3) THEN ROUND(f.SquareFootage * 0.8 * 1.2 * (0.8 + RAND() * 0.4), 2)
            WHEN MONTH(@CurrentDate) IN (4, 5, 10, 11) THEN ROUND(f.SquareFootage * 0.4 * 1.2 * (0.8 + RAND() * 0.4), 2)
            ELSE ROUND(f.SquareFootage * 0.1 * 1.2 * (0.8 + RAND() * 0.4), 2)
        END,
        GETDATE()
    FROM REF.Facilities f
    WHERE f.FacilityType IN ('Office', 'Manufacturing', 'Laboratory');

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;

-- Generate Carbon Emission Data
INSERT INTO Carbon.EmissionSources (FacilityID, EmissionSource, EmissionAmount, Unit, Scope, EmissionDate, CreatedDate)
SELECT 
    ec.FacilityID,
    ec.EnergyType,
    ROUND(ec.ConsumptionAmount * ef.EmissionFactor / 1000, 3), -- Convert to metric tons
    'tCO2e',
    ef.Scope,
    ec.ConsumptionDate,
    GETDATE()
FROM Energy.EnergyConsumption ec
JOIN REF.EmissionFactors ef ON ec.EnergyType = ef.Source;

-- Generate Water Usage Data
SET @CurrentDate = @StartDate;
WHILE @CurrentDate <= @EndDate
BEGIN
    INSERT INTO Water.WaterUsage (FacilityID, UsageType, UsageAmount, Unit, UsageDate, Cost, CreatedDate)
    SELECT 
        f.FacilityID,
        'Potable Water',
        CASE 
            WHEN f.FacilityType = 'Office' THEN ROUND(f.Employees * 20 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Manufacturing' THEN ROUND(f.Employees * 500 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Warehouse' THEN ROUND(f.Employees * 15 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Laboratory' THEN ROUND(f.Employees * 100 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Technology' THEN ROUND(f.Employees * 50 * (0.8 + RAND() * 0.4), 2)
        END,
        'gallons',
        @CurrentDate,
        CASE 
            WHEN f.FacilityType = 'Office' THEN ROUND(f.Employees * 20 * 0.004 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Manufacturing' THEN ROUND(f.Employees * 500 * 0.004 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Warehouse' THEN ROUND(f.Employees * 15 * 0.004 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Laboratory' THEN ROUND(f.Employees * 100 * 0.004 * (0.8 + RAND() * 0.4), 2)
            WHEN f.FacilityType = 'Technology' THEN ROUND(f.Employees * 50 * 0.004 * (0.8 + RAND() * 0.4), 2)
        END,
        GETDATE()
    FROM REF.Facilities f;

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;

-- Generate Waste Generation Data
SET @CurrentDate = @StartDate;
WHILE @CurrentDate <= @EndDate
BEGIN
    INSERT INTO Waste.WasteGeneration (FacilityID, WasteType, WasteAmount, Unit, DisposalMethod, WasteDate, Cost, CreatedDate)
    SELECT 
        f.FacilityID,
        'General Waste',
        ROUND(f.Employees * 4.5 * (0.8 + RAND() * 0.4), 2),
        'pounds',
        CASE WHEN RAND() > 0.7 THEN 'Landfill' ELSE 'Recycling' END,
        @CurrentDate,
        ROUND(f.Employees * 4.5 * 0.15 * (0.8 + RAND() * 0.4), 2),
        GETDATE()
    FROM REF.Facilities f;

    -- Paper waste
    INSERT INTO Waste.WasteGeneration (FacilityID, WasteType, WasteAmount, Unit, DisposalMethod, WasteDate, Cost, CreatedDate)
    SELECT 
        f.FacilityID,
        'Paper',
        ROUND(f.Employees * 2.1 * (0.8 + RAND() * 0.4), 2),
        'pounds',
        CASE WHEN RAND() > 0.1 THEN 'Recycling' ELSE 'Landfill' END,
        @CurrentDate,
        ROUND(f.Employees * 2.1 * 0.08 * (0.8 + RAND() * 0.4), 2),
        GETDATE()
    FROM REF.Facilities f
    WHERE f.FacilityType IN ('Office', 'Laboratory');

    -- Electronic waste (monthly)
    IF DAY(@CurrentDate) = 1
    BEGIN
        INSERT INTO Waste.WasteGeneration (FacilityID, WasteType, WasteAmount, Unit, DisposalMethod, WasteDate, Cost, CreatedDate)
        SELECT 
            f.FacilityID,
            'Electronic',
            ROUND(f.Employees * 0.5 * (0.8 + RAND() * 0.4), 2),
            'pounds',
            'Recycling',
            @CurrentDate,
            ROUND(f.Employees * 0.5 * 0.25 * (0.8 + RAND() * 0.4), 2),
            GETDATE()
        FROM REF.Facilities f;
    END;

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;

-- Generate ESG Sustainability Metrics (monthly)
SET @CurrentDate = @StartDate;
WHILE @CurrentDate <= @EndDate
BEGIN
    IF DAY(@CurrentDate) = 1 -- First day of month
    BEGIN
        INSERT INTO ESG.SustainabilityMetrics (FacilityID, MetricType, MetricValue, Unit, MetricDate, Target, CreatedDate)
        SELECT 
            f.FacilityID,
            'Energy Intensity',
            ROUND((SELECT SUM(ConsumptionAmount) FROM Energy.EnergyConsumption ec WHERE ec.FacilityID = f.FacilityID AND MONTH(ec.ConsumptionDate) = MONTH(@CurrentDate) AND ec.EnergyType = 'Electricity') / f.SquareFootage, 2),
            'kWh/sqft',
            @CurrentDate,
            CASE 
                WHEN f.FacilityType = 'Office' THEN 4.2
                WHEN f.FacilityType = 'Manufacturing' THEN 12.5
                WHEN f.FacilityType = 'Warehouse' THEN 2.1
                WHEN f.FacilityType = 'Laboratory' THEN 8.3
                WHEN f.FacilityType = 'Technology' THEN 25.0
            END,
            GETDATE()
        FROM REF.Facilities f;

        INSERT INTO ESG.SustainabilityMetrics (FacilityID, MetricType, MetricValue, Unit, MetricDate, Target, CreatedDate)
        SELECT 
            f.FacilityID,
            'Carbon Intensity',
            ROUND((SELECT SUM(EmissionAmount) FROM Carbon.EmissionSources cs WHERE cs.FacilityID = f.FacilityID AND MONTH(cs.EmissionDate) = MONTH(@CurrentDate)) / f.Employees, 3),
            'tCO2e/employee',
            @CurrentDate,
            2.5,
            GETDATE()
        FROM REF.Facilities f;

        INSERT INTO ESG.SustainabilityMetrics (FacilityID, MetricType, MetricValue, Unit, MetricDate, Target, CreatedDate)
        SELECT 
            f.FacilityID,
            'Waste Diversion Rate',
            ROUND(
                (SELECT SUM(WasteAmount) FROM Waste.WasteGeneration wg WHERE wg.FacilityID = f.FacilityID AND MONTH(wg.WasteDate) = MONTH(@CurrentDate) AND wg.DisposalMethod = 'Recycling') /
                (SELECT SUM(WasteAmount) FROM Waste.WasteGeneration wg WHERE wg.FacilityID = f.FacilityID AND MONTH(wg.WasteDate) = MONTH(@CurrentDate)) * 100, 1
            ),
            'percent',
            @CurrentDate,
            75.0,
            GETDATE()
        FROM REF.Facilities f;
    END;

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;

-- Generate Compliance Tracking Data
INSERT INTO ESG.ComplianceTracking (FacilityID, ComplianceType, Status, DueDate, CompletionDate, Notes, CreatedDate)
SELECT 
    f.FacilityID,
    'EPA Air Quality Report',
    CASE WHEN RAND() > 0.2 THEN 'Compliant' ELSE 'Pending' END,
    DATEADD(MONTH, 3, GETDATE()),
    CASE WHEN RAND() > 0.2 THEN DATEADD(DAY, -30, GETDATE()) ELSE NULL END,
    'Annual air quality emissions reporting',
    GETDATE()
FROM REF.Facilities f;

INSERT INTO ESG.ComplianceTracking (FacilityID, ComplianceType, Status, DueDate, CompletionDate, Notes, CreatedDate)
SELECT 
    f.FacilityID,
    'ISO 14001 Audit',
    CASE WHEN RAND() > 0.1 THEN 'Compliant' ELSE 'In Progress' END,
    DATEADD(MONTH, 6, GETDATE()),
    CASE WHEN RAND() > 0.1 THEN DATEADD(DAY, -60, GETDATE()) ELSE NULL END,
    'Environmental management system audit',
    GETDATE()
FROM REF.Facilities f;

INSERT INTO ESG.ComplianceTracking (FacilityID, ComplianceType, Status, DueDate, CompletionDate, Notes, CreatedDate)
SELECT 
    f.FacilityID,
    'Waste Management Permit',
    'Compliant',
    DATEADD(YEAR, 1, GETDATE()),
    DATEADD(DAY, -90, GETDATE()),
    'Annual waste management permit renewal',
    GETDATE()
FROM REF.Facilities f;

-- Summary Statistics
SELECT 'Sample Data Generation Complete' AS Status;

SELECT 
    'Energy Consumption Records' AS DataType,
    COUNT(*) AS RecordCount
FROM Energy.EnergyConsumption
UNION ALL
SELECT 
    'Carbon Emission Records',
    COUNT(*)
FROM Carbon.EmissionSources
UNION ALL
SELECT 
    'Water Usage Records',
    COUNT(*)
FROM Water.WaterUsage
UNION ALL
SELECT 
    'Waste Generation Records',
    COUNT(*)
FROM Waste.WasteGeneration
UNION ALL
SELECT 
    'ESG Metrics Records',
    COUNT(*)
FROM ESG.SustainabilityMetrics
UNION ALL
SELECT 
    'Compliance Records',
    COUNT(*)
FROM ESG.ComplianceTracking;

PRINT 'Environmental Sustainability sample data generation completed successfully!';
PRINT 'Generated data includes:';
PRINT '- 12 months of energy consumption data for 8 facilities';
PRINT '- Carbon footprint calculations based on emission factors';
PRINT '- Water usage tracking with facility-specific patterns';
PRINT '- Waste generation with recycling and disposal methods';
PRINT '- ESG sustainability metrics and KPI tracking';
PRINT '- Regulatory compliance monitoring and reporting';