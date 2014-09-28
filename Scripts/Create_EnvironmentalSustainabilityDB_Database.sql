-- =============================================
-- Environmental Sustainability Database Creation Script
-- Comprehensive database for ESG reporting, carbon footprint tracking, and environmental compliance
-- =============================================

USE master;
GO

-- Create database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'EnvironmentalSustainabilityDB')
BEGIN
    CREATE DATABASE EnvironmentalSustainabilityDB
    ON (
        NAME = 'EnvironmentalSustainabilityDB',
        FILENAME = 'C:\Database\EnvironmentalSustainabilityDB.mdf',
        SIZE = 1GB,
        MAXSIZE = 100GB,
        FILEGROWTH = 100MB
    )
    LOG ON (
        NAME = 'EnvironmentalSustainabilityDB_Log',
        FILENAME = 'C:\Database\EnvironmentalSustainabilityDB_Log.ldf',
        SIZE = 100MB,
        MAXSIZE = 10GB,
        FILEGROWTH = 10MB
    );
END
GO

USE EnvironmentalSustainabilityDB;
GO

-- =============================================
-- Create Schemas for Data Organization
-- =============================================

-- Main business data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Main')
    EXEC('CREATE SCHEMA Main');
GO

-- Staging data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'STG')
    EXEC('CREATE SCHEMA STG');
GO

-- Logging and audit schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'LOG')
    EXEC('CREATE SCHEMA LOG');
GO

-- Reference data schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'REF')
    EXEC('CREATE SCHEMA REF');
GO

-- =============================================
-- Reference Tables
-- =============================================

-- Environmental Standards Reference
CREATE TABLE REF.EnvironmentalStandards (
    StandardID INT IDENTITY(1,1) PRIMARY KEY,
    StandardName NVARCHAR(100) NOT NULL,
    StandardType NVARCHAR(50), -- ESG, Carbon, Water, Waste, etc.
    RegulatoryBody NVARCHAR(100), -- EPA, GRI, SASB, TCFD, etc.
    Version NVARCHAR(20),
    EffectiveDate DATE,
    Requirements NVARCHAR(MAX), -- JSON format
    ComplianceThresholds NVARCHAR(MAX), -- JSON format
    ReportingFrequency NVARCHAR(50),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Emission Factors Reference
CREATE TABLE REF.EmissionFactors (
    FactorID INT IDENTITY(1,1) PRIMARY KEY,
    SourceCategory NVARCHAR(100) NOT NULL, -- Electricity, Natural Gas, Transportation, etc.
    SourceType NVARCHAR(100), -- Grid Electricity, Company Vehicle, etc.
    FuelType NVARCHAR(50),
    Region NVARCHAR(50),
    EmissionFactor DECIMAL(15,6), -- kg CO2e per unit
    Unit NVARCHAR(50), -- kWh, gallon, mile, etc.
    Scope NVARCHAR(10), -- Scope 1, 2, 3
    DataSource NVARCHAR(100),
    EffectiveDate DATE,
    ExpirationDate DATE,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Sustainability Metrics Reference
CREATE TABLE REF.SustainabilityMetrics (
    MetricID INT IDENTITY(1,1) PRIMARY KEY,
    MetricName NVARCHAR(100) NOT NULL,
    MetricCategory NVARCHAR(50), -- Environmental, Social, Governance
    MetricType NVARCHAR(50), -- Quantitative, Qualitative
    Unit NVARCHAR(50),
    CalculationMethod NVARCHAR(MAX),
    BenchmarkValue DECIMAL(15,4),
    TargetValue DECIMAL(15,4),
    ESGFramework NVARCHAR(50), -- GRI, SASB, TCFD, etc.
    ReportingRequired BIT DEFAULT 0,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Renewable Energy Sources Reference
CREATE TABLE REF.RenewableEnergySources (
    SourceID INT IDENTITY(1,1) PRIMARY KEY,
    SourceName NVARCHAR(100) NOT NULL,
    SourceType NVARCHAR(50), -- Solar, Wind, Hydro, Geothermal, etc.
    Technology NVARCHAR(100),
    Capacity DECIMAL(10,2), -- MW
    EfficiencyRating DECIMAL(5,2), -- Percentage
    CarbonIntensity DECIMAL(10,4), -- kg CO2e/MWh
    LifecycleEmissions DECIMAL(10,4),
    CostPerMWh DECIMAL(10,2),
    Availability DECIMAL(5,2), -- Percentage
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- =============================================
-- Main Business Tables
-- =============================================

-- Organizations/Entities Master
CREATE TABLE Main.Organizations (
    OrganizationID INT IDENTITY(1,1) PRIMARY KEY,
    OrganizationName NVARCHAR(200) NOT NULL,
    OrganizationType NVARCHAR(50), -- Corporation, Government, NGO, etc.
    Industry NVARCHAR(100),
    Sector NVARCHAR(100),
    HeadquartersLocation GEOGRAPHY,
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    ZipCode NVARCHAR(20),
    EmployeeCount INT,
    AnnualRevenue MONEY,
    FiscalYearEnd DATE,
    SustainabilityOfficer NVARCHAR(200),
    ESGCommitments NVARCHAR(MAX), -- JSON format
    CarbonNeutralityTarget DATE,
    RenewableEnergyTarget DECIMAL(5,2),
    WaterConservationTarget DECIMAL(5,2),
    WasteReductionTarget DECIMAL(5,2),
    SustainabilityRating NVARCHAR(10), -- AAA, AA, A, BBB, etc.
    ESGScore DECIMAL(5,2),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Facilities/Sites
CREATE TABLE Main.Facilities (
    FacilityID INT IDENTITY(1,1) PRIMARY KEY,
    OrganizationID INT FOREIGN KEY REFERENCES Main.Organizations(OrganizationID),
    FacilityName NVARCHAR(200) NOT NULL,
    FacilityType NVARCHAR(100), -- Manufacturing, Office, Warehouse, etc.
    Location GEOGRAPHY,
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State NVARCHAR(50),
    Country NVARCHAR(50),
    ZipCode NVARCHAR(20),
    FloorArea DECIMAL(10,2), -- Square feet
    EmployeeCount INT,
    OperatingHours NVARCHAR(100),
    EnergyIntensity DECIMAL(10,4), -- kWh per sq ft
    WaterIntensity DECIMAL(10,4), -- Gallons per sq ft
    WasteIntensity DECIMAL(10,4), -- Pounds per sq ft
    CertificationLevel NVARCHAR(50), -- LEED, BREEAM, etc.
    CertificationDate DATE,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Environmental Data Collection
CREATE TABLE Main.EnvironmentalData (
    DataID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    DataType NVARCHAR(50) NOT NULL, -- Air Quality, Water Quality, Soil, Noise, etc.
    MetricName NVARCHAR(100),
    MeasurementDate DATETIME2 NOT NULL,
    Value DECIMAL(15,6),
    Unit NVARCHAR(50),
    MonitoringPoint NVARCHAR(100),
    Location GEOGRAPHY,
    SensorID NVARCHAR(100),
    DataSource NVARCHAR(100),
    QualityFlag NVARCHAR(20), -- Good, Fair, Poor
    ComplianceStatus NVARCHAR(20), -- Compliant, Non-Compliant, Warning
    RegulatoryLimit DECIMAL(15,6),
    ExceedanceFlag BIT DEFAULT 0,
    WeatherConditions NVARCHAR(200),
    Notes NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Carbon Emissions Tracking
CREATE TABLE Main.CarbonEmissions (
    EmissionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    OrganizationID INT FOREIGN KEY REFERENCES Main.Organizations(OrganizationID),
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    EmissionDate DATE NOT NULL,
    EmissionScope NVARCHAR(10), -- Scope 1, 2, 3
    SourceCategory NVARCHAR(100), -- Stationary Combustion, Mobile Combustion, etc.
    SourceType NVARCHAR(100),
    ActivityData DECIMAL(15,4), -- Fuel consumption, electricity usage, etc.
    ActivityUnit NVARCHAR(50),
    EmissionFactor DECIMAL(15,6),
    CO2Emissions DECIMAL(15,4), -- Metric tons CO2
    CH4Emissions DECIMAL(15,4), -- Metric tons CH4
    N2OEmissions DECIMAL(15,4), -- Metric tons N2O
    TotalCO2e DECIMAL(15,4), -- Metric tons CO2 equivalent
    BiogenicCO2 DECIMAL(15,4),
    UncertaintyPercentage DECIMAL(5,2),
    VerificationStatus NVARCHAR(50),
    OffsetCredits DECIMAL(15,4),
    NetEmissions DECIMAL(15,4),
    ReportingPeriod NVARCHAR(50),
    DataQuality NVARCHAR(20),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- Energy Consumption Tracking
CREATE TABLE Main.EnergyConsumption (
    ConsumptionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    ConsumptionDate DATE NOT NULL,
    EnergyType NVARCHAR(50), -- Electricity, Natural Gas, Steam, etc.
    EnergySource NVARCHAR(100), -- Grid, Solar, Wind, etc.
    IsRenewable BIT DEFAULT 0,
    Consumption DECIMAL(15,4),
    Unit NVARCHAR(50), -- kWh, therms, MMBtu, etc.
    Cost MONEY,
    CostPerUnit DECIMAL(10,4),
    PeakDemand DECIMAL(10,4),
    LoadFactor DECIMAL(5,2),
    PowerFactor DECIMAL(5,2),
    EnergyIntensity DECIMAL(10,4), -- Per sq ft or per unit production
    CarbonIntensity DECIMAL(10,4), -- kg CO2e per unit
    SupplierName NVARCHAR(200),
    ContractType NVARCHAR(50),
    MeterID NVARCHAR(100),
    ReadingType NVARCHAR(20), -- Actual, Estimated
    WeatherNormalized BIT DEFAULT 0,
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Water Usage Tracking
CREATE TABLE Main.WaterUsage (
    UsageID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    UsageDate DATE NOT NULL,
    WaterSource NVARCHAR(100), -- Municipal, Well, Surface, Recycled, etc.
    UsageType NVARCHAR(50), -- Process, Cooling, Domestic, Irrigation, etc.
    Consumption DECIMAL(15,4), -- Gallons or cubic meters
    Unit NVARCHAR(20),
    Cost MONEY,
    CostPerUnit DECIMAL(10,4),
    WaterIntensity DECIMAL(10,4), -- Per sq ft or per unit production
    QualityParameters NVARCHAR(MAX), -- JSON format
    TreatmentRequired BIT DEFAULT 0,
    TreatmentType NVARCHAR(100),
    DischargeVolume DECIMAL(15,4),
    DischargeQuality NVARCHAR(MAX), -- JSON format
    ReuseVolume DECIMAL(15,4),
    ConservationMeasures NVARCHAR(MAX),
    SupplierName NVARCHAR(200),
    MeterID NVARCHAR(100),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Waste Management Tracking
CREATE TABLE Main.WasteManagement (
    WasteID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    WasteDate DATE NOT NULL,
    WasteType NVARCHAR(100), -- Solid, Liquid, Hazardous, Electronic, etc.
    WasteCategory NVARCHAR(100), -- Municipal, Industrial, Construction, etc.
    WasteStream NVARCHAR(100),
    GeneratedQuantity DECIMAL(15,4),
    Unit NVARCHAR(50), -- Tons, cubic yards, gallons, etc.
    DisposalMethod NVARCHAR(100), -- Landfill, Incineration, Recycling, etc.
    DisposedQuantity DECIMAL(15,4),
    RecycledQuantity DECIMAL(15,4),
    CompostedQuantity DECIMAL(15,4),
    ReusedQuantity DECIMAL(15,4),
    DivertedQuantity DECIMAL(15,4),
    DiversionRate DECIMAL(5,2), -- Percentage
    DisposalCost MONEY,
    CostPerUnit DECIMAL(10,4),
    WasteIntensity DECIMAL(10,4), -- Per sq ft or per unit production
    HazardousFlag BIT DEFAULT 0,
    RegulatoryClassification NVARCHAR(50),
    ManifestNumber NVARCHAR(100),
    DisposalFacility NVARCHAR(200),
    TransporterName NVARCHAR(200),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- ESG Metrics and KPIs
CREATE TABLE Main.ESGMetrics (
    MetricID BIGINT IDENTITY(1,1) PRIMARY KEY,
    OrganizationID INT FOREIGN KEY REFERENCES Main.Organizations(OrganizationID),
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    ReportingPeriod DATE NOT NULL,
    MetricCategory NVARCHAR(50), -- Environmental, Social, Governance
    MetricName NVARCHAR(100),
    MetricValue DECIMAL(15,4),
    Unit NVARCHAR(50),
    TargetValue DECIMAL(15,4),
    BenchmarkValue DECIMAL(15,4),
    PerformanceRatio DECIMAL(5,2), -- Actual vs Target
    TrendDirection NVARCHAR(20), -- Improving, Declining, Stable
    YearOverYearChange DECIMAL(10,2), -- Percentage
    ESGFramework NVARCHAR(50), -- GRI, SASB, TCFD, etc.
    DisclosureRequired BIT DEFAULT 0,
    MaterialityLevel NVARCHAR(20), -- High, Medium, Low
    StakeholderRelevance NVARCHAR(20),
    DataSource NVARCHAR(100),
    VerificationStatus NVARCHAR(50),
    AssuranceLevel NVARCHAR(50),
    Notes NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- Sustainability Initiatives and Projects
CREATE TABLE Main.SustainabilityInitiatives (
    InitiativeID INT IDENTITY(1,1) PRIMARY KEY,
    OrganizationID INT FOREIGN KEY REFERENCES Main.Organizations(OrganizationID),
    InitiativeName NVARCHAR(200) NOT NULL,
    InitiativeType NVARCHAR(100), -- Energy Efficiency, Renewable Energy, etc.
    Description NVARCHAR(MAX),
    StartDate DATE,
    EndDate DATE,
    Status NVARCHAR(50), -- Planning, In Progress, Completed, Cancelled
    Budget MONEY,
    ActualCost MONEY,
    ExpectedSavings MONEY,
    ActualSavings MONEY,
    ROI DECIMAL(10,2),
    PaybackPeriod DECIMAL(5,1), -- Years
    CarbonReduction DECIMAL(15,4), -- Metric tons CO2e
    EnergyReduction DECIMAL(15,4), -- kWh or MMBtu
    WaterReduction DECIMAL(15,4), -- Gallons
    WasteReduction DECIMAL(15,4), -- Tons
    ProjectManager NVARCHAR(200),
    Stakeholders NVARCHAR(MAX),
    KPIs NVARCHAR(MAX), -- JSON format
    RiskFactors NVARCHAR(MAX),
    SuccessMetrics NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- Environmental Compliance Tracking
CREATE TABLE Main.EnvironmentalCompliance (
    ComplianceID INT IDENTITY(1,1) PRIMARY KEY,
    OrganizationID INT FOREIGN KEY REFERENCES Main.Organizations(OrganizationID),
    FacilityID INT FOREIGN KEY REFERENCES Main.Facilities(FacilityID),
    StandardID INT FOREIGN KEY REFERENCES REF.EnvironmentalStandards(StandardID),
    ComplianceDate DATE NOT NULL,
    ComplianceType NVARCHAR(100), -- Permit, Regulation, Standard, etc.
    RequirementDescription NVARCHAR(MAX),
    ComplianceStatus NVARCHAR(50), -- Compliant, Non-Compliant, Partial
    ComplianceScore DECIMAL(5,2),
    MaxScore DECIMAL(5,2),
    Violations NVARCHAR(MAX), -- JSON format
    CorrectiveActions NVARCHAR(MAX), -- JSON format
    ActionDueDate DATE,
    ActionCompletedDate DATE,
    Penalties MONEY,
    InspectionDate DATE,
    InspectorName NVARCHAR(200),
    InspectionResults NVARCHAR(MAX),
    CertificateNumber NVARCHAR(100),
    CertificateExpiration DATE,
    NextReviewDate DATE,
    ResponsibleParty NVARCHAR(200),
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    LastModified DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Staging Tables for Data Processing
-- =============================================

-- Staging table for environmental data
CREATE TABLE STG.EnvironmentalData_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Staging table for carbon emissions data
CREATE TABLE STG.CarbonEmissions_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Staging table for energy consumption data
CREATE TABLE STG.EnergyConsumption_Raw (
    ID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceSystem NVARCHAR(100),
    RawData NVARCHAR(MAX),
    ProcessingStatus NVARCHAR(50) DEFAULT 'PENDING',
    ProcessedDate DATETIME2,
    ErrorMessage NVARCHAR(MAX),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Logging and Audit Tables
-- =============================================

-- Package execution logging
CREATE TABLE LOG.PackageExecution (
    ExecutionID BIGINT IDENTITY(1,1) PRIMARY KEY,
    PackageName NVARCHAR(200) NOT NULL,
    ExecutionStatus NVARCHAR(50) NOT NULL,
    StartTime DATETIME2 NOT NULL,
    EndTime DATETIME2,
    Duration AS DATEDIFF(SECOND, StartTime, EndTime),
    RecordsProcessed BIGINT,
    ErrorCount INT DEFAULT 0,
    WarningCount INT DEFAULT 0,
    ErrorMessage NVARCHAR(MAX),
    ServerName NVARCHAR(100),
    UserName NVARCHAR(100),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Data quality monitoring
CREATE TABLE LOG.DataQualityMetrics (
    MetricID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(200) NOT NULL,
    MetricDate DATE NOT NULL,
    TotalRecords BIGINT,
    ValidRecords BIGINT,
    InvalidRecords BIGINT,
    DuplicateRecords BIGINT,
    NullValueCount BIGINT,
    DataQualityScore DECIMAL(5,2),
    Issues NVARCHAR(MAX), -- JSON format
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- =============================================
-- Indexes for Performance Optimization
-- =============================================

-- Organizations table indexes
CREATE NONCLUSTERED INDEX IX_Organizations_Industry ON Main.Organizations (Industry);
CREATE NONCLUSTERED INDEX IX_Organizations_Country ON Main.Organizations (Country);
CREATE NONCLUSTERED INDEX IX_Organizations_ESGScore ON Main.Organizations (ESGScore);

-- Facilities table indexes
CREATE NONCLUSTERED INDEX IX_Facilities_OrganizationID ON Main.Facilities (OrganizationID);
CREATE NONCLUSTERED INDEX IX_Facilities_Location ON Main.Facilities (Location);
CREATE NONCLUSTERED INDEX IX_Facilities_FacilityType ON Main.Facilities (FacilityType);

-- Environmental data indexes
CREATE NONCLUSTERED INDEX IX_EnvironmentalData_FacilityID ON Main.EnvironmentalData (FacilityID);
CREATE NONCLUSTERED INDEX IX_EnvironmentalData_Date ON Main.EnvironmentalData (MeasurementDate);
CREATE NONCLUSTERED INDEX IX_EnvironmentalData_Type ON Main.EnvironmentalData (DataType);

-- Carbon emissions indexes
CREATE NONCLUSTERED INDEX IX_CarbonEmissions_OrganizationID ON Main.CarbonEmissions (OrganizationID);
CREATE NONCLUSTERED INDEX IX_CarbonEmissions_Date ON Main.CarbonEmissions (EmissionDate);
CREATE NONCLUSTERED INDEX IX_CarbonEmissions_Scope ON Main.CarbonEmissions (EmissionScope);

-- Energy consumption indexes
CREATE NONCLUSTERED INDEX IX_EnergyConsumption_FacilityID ON Main.EnergyConsumption (FacilityID);
CREATE NONCLUSTERED INDEX IX_EnergyConsumption_Date ON Main.EnergyConsumption (ConsumptionDate);
CREATE NONCLUSTERED INDEX IX_EnergyConsumption_Type ON Main.EnergyConsumption (EnergyType);

-- =============================================
-- Views for Common Queries
-- =============================================

-- Organization sustainability overview
CREATE VIEW Main.vw_OrganizationSustainabilityOverview AS
SELECT 
    o.OrganizationID,
    o.OrganizationName,
    o.Industry,
    o.ESGScore,
    o.SustainabilityRating,
    o.CarbonNeutralityTarget,
    COUNT(DISTINCT f.FacilityID) as TotalFacilities,
    SUM(ce.TotalCO2e) as TotalCarbonEmissions,
    SUM(ec.Consumption) as TotalEnergyConsumption,
    SUM(wu.Consumption) as TotalWaterUsage,
    SUM(wm.GeneratedQuantity) as TotalWasteGenerated,
    AVG(wm.DiversionRate) as AvgWasteDiversionRate
FROM Main.Organizations o
LEFT JOIN Main.Facilities f ON o.OrganizationID = f.OrganizationID
LEFT JOIN Main.CarbonEmissions ce ON o.OrganizationID = ce.OrganizationID 
    AND ce.EmissionDate >= DATEADD(YEAR, -1, GETDATE())
LEFT JOIN Main.EnergyConsumption ec ON f.FacilityID = ec.FacilityID 
    AND ec.ConsumptionDate >= DATEADD(YEAR, -1, GETDATE())
LEFT JOIN Main.WaterUsage wu ON f.FacilityID = wu.FacilityID 
    AND wu.UsageDate >= DATEADD(YEAR, -1, GETDATE())
LEFT JOIN Main.WasteManagement wm ON f.FacilityID = wm.FacilityID 
    AND wm.WasteDate >= DATEADD(YEAR, -1, GETDATE())
WHERE o.IsActive = 1
GROUP BY o.OrganizationID, o.OrganizationName, o.Industry, o.ESGScore, 
         o.SustainabilityRating, o.CarbonNeutralityTarget;
GO

-- Current environmental compliance status
CREATE VIEW Main.vw_EnvironmentalComplianceStatus AS
SELECT 
    ec.ComplianceID,
    o.OrganizationName,
    f.FacilityName,
    es.StandardName,
    ec.ComplianceStatus,
    ec.ComplianceScore,
    ec.ComplianceDate,
    ec.NextReviewDate,
    CASE 
        WHEN ec.NextReviewDate < GETDATE() THEN 'Overdue'
        WHEN ec.NextReviewDate <= DATEADD(DAY, 30, GETDATE()) THEN 'Due Soon'
        ELSE 'Current'
    END as ReviewStatus
FROM Main.EnvironmentalCompliance ec
INNER JOIN Main.Organizations o ON ec.OrganizationID = o.OrganizationID
LEFT JOIN Main.Facilities f ON ec.FacilityID = f.FacilityID
INNER JOIN REF.EnvironmentalStandards es ON ec.StandardID = es.StandardID
WHERE es.IsActive = 1;
GO

PRINT 'Environmental Sustainability Database created successfully!';
PRINT 'Database includes comprehensive tables for:';
PRINT '- Organization and facility management';
PRINT '- Environmental data collection and monitoring';
PRINT '- Carbon emissions tracking and reporting';
PRINT '- Energy consumption and renewable energy tracking';
PRINT '- Water usage and conservation monitoring';
PRINT '- Waste management and circular economy metrics';
PRINT '- ESG metrics and sustainability KPIs';
PRINT '- Environmental compliance and regulatory tracking';
PRINT '- Sustainability initiatives and project management';
PRINT '- Data staging and logging infrastructure';
GO