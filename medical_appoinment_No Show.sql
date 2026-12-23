CREATE DATABASE Healthcare_analytics;
USE Healthcare_analytics;

SELECT COUNT(*) As Total_row_count FROM dbo.medicalappoinment;

-- =====================================================
-- PHASE 1: INITIAL DATA INSPECTION
-- Project: Medical Appointment No-Show Analysis
-- =====================================================

-- 1. Retrieve the first 10 records

SELECT TOP 10 *
FROM dbo.medicalappoinment;


-- 2. Check total number of records

SELECT
    COUNT(*) AS total_records
FROM dbo.medicalappoinment;


-- Rename incorrectly spelled columns

EXEC sp_rename 
    'dbo.medicalappoinment.Hipertension',
    'hypertension',
    'COLUMN';

EXEC sp_rename 
    'dbo.medicalappoinment.Handcap',
    'disability_count',
    'COLUMN';

EXEC sp_rename 
    'dbo.medicalappoinment.No_show',
    'no_show',
    'COLUMN';
GO

-- Change column data types

ALTER TABLE dbo.medicalappoinment
ALTER COLUMN hypertension INT;

ALTER TABLE dbo.medicalappoinment
ALTER COLUMN disability_count INT;

ALTER TABLE dbo.medicalappoinment
ALTER COLUMN no_show VARCHAR(3);


-- Check the distribution of disability counts

SELECT
    disability_count,
    COUNT(*) AS total_patients
FROM dbo.medicalappoinment
GROUP BY disability_count
ORDER BY disability_count;

-- Create temporary clean date columns

ALTER TABLE dbo.medicalappoinment
ADD
    ScheduledDay_clean DATETIME2(0),
    AppointmentDay_clean DATE;

--Changing the datatypes

ALTER TABLE dbo.medicalappoinment
ALTER COLUMN ScheduledDay DATETIME2(0);

ALTER TABLE dbo.medicalappoinment
ALTER COLUMN AppointmentDay DATE;

-- Convert ScheduledDay and AppointmentDay into SQL Server date formats
-- Replace 'T' with a space and remove 'Z' from the original date strings

UPDATE dbo.medicalappoinment
SET
    -- Convert ScheduledDay into DATETIME2 format
    ScheduledDay_clean = TRY_CONVERT(
        DATETIME2(0),
        REPLACE(
            REPLACE(
                CAST(ScheduledDay AS VARCHAR(50)),
                'T', ' '
            ),
            'Z', ''
        ),
        120
    ),

    -- Convert AppointmentDay into DATE format
    AppointmentDay_clean = TRY_CONVERT(
        DATE,
        LEFT(
            REPLACE(
                REPLACE(
                    CAST(AppointmentDay AS VARCHAR(50)),
                    'T', ' '
                ),
                'Z', ''
            ),
            10
        ),
        23
    );

SELECT TOP 10 *
FROM dbo.medicalappoinment;


-- Remove original date columns

ALTER TABLE dbo.medicalappoinment
DROP COLUMN ScheduledDay, AppointmentDay;

-- Rename clean columns to their original column names

EXEC sp_rename
    'dbo.medicalappoinment.ScheduledDay_clean',
    'ScheduledDay',
    'COLUMN';

EXEC sp_rename
    'dbo.medicalappoinment.AppointmentDay_clean',
    'AppointmentDay',
    'COLUMN';


-- Verify converted dates

SELECT TOP 10
    ScheduledDay,
    AppointmentDay
FROM dbo.medicalappoinment;


-- Check minimum and maximum age

SELECT
    MIN(Age) AS minimum_age,
    MAX(Age) AS maximum_age
FROM dbo.medicalappoinment;
GO

-- Remove records with invalid negative age

DELETE FROM dbo.medicalappoinment
WHERE Age = -1;

---------------------------------------------------------------------------

-- Add lead time column

ALTER TABLE dbo.medicalappoinment
ADD lead_time_days INT;
GO

-- Calculate lead time in days

UPDATE dbo.medicalappoinment
SET lead_time_days =
    DATEDIFF(
        DAY,
        CAST(ScheduledDay AS DATE),
        AppointmentDay
    );
GO

-- Check minimum and maximum lead time

SELECT
    MIN(lead_time_days) AS minimum_lead_time,
    MAX(lead_time_days) AS maximum_lead_time
FROM dbo.medicalappoinment;
GO

-- Identify appointments with negative lead time

SELECT *
FROM dbo.medicalappoinment
WHERE lead_time_days < 0;
GO

-- Remove records with negative lead time



DELETE FROM dbo.medicalappoinment
WHERE lead_time_days < 0;

--------------------------------------------------------------------------------------

--Business Exploration - 

---Question 1: What is the overall no-show rate? 

SELECT
    no_show,
    COUNT(*) AS total_appointments,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.medicalappoinment),
        2
    ) AS pct_of_total
FROM dbo.medicalappoinment
GROUP BY no_show;

-- Question 2: Does the day of the week affect appointment attendance?

SELECT
    DATENAME(WEEKDAY, AppointmentDay) AS appointment_day,
    COUNT(*) AS total_appointments,

    SUM(
        CASE
            WHEN no_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS no_shows,

    ROUND(
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1.0
                ELSE 0
            END
        ) * 100 / COUNT(*),
        2
    ) AS rate_of_no_shows

FROM dbo.medicalappoinment
GROUP BY DATENAME(WEEKDAY, AppointmentDay)
ORDER BY rate_of_no_shows DESC;

-- Question 3: Does appointment lead time affect no-show rates?

SELECT
    CASE
        WHEN lead_time_days = 0 THEN 'Same Day'
        WHEN lead_time_days BETWEEN 1 AND 3 THEN 'Short (1-3 Days)'
        WHEN lead_time_days BETWEEN 4 AND 7 THEN 'Within a Week'
        ELSE 'Long Lead (8+ Days)'
    END AS lead_time_bucket,

    COUNT(*) AS total_appointments,

    ROUND(
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1.0
                ELSE 0
            END
        ) * 100 / COUNT(*),
        2
    ) AS no_show_rate

FROM dbo.medicalappoinment
GROUP BY
    CASE
        WHEN lead_time_days = 0 THEN 'Same Day'
        WHEN lead_time_days BETWEEN 1 AND 3 THEN 'Short (1-3 Days)'
        WHEN lead_time_days BETWEEN 4 AND 7 THEN 'Within a Week'
        ELSE 'Long Lead (8+ Days)'
    END
ORDER BY no_show_rate DESC;


-- Question 4: Which age groups have higher no-show rates?

SELECT
    CASE
        WHEN Age BETWEEN 0 AND 12 THEN 'Child'
        WHEN Age BETWEEN 13 AND 19 THEN 'Teen'
        WHEN Age BETWEEN 20 AND 39 THEN 'Young Adult'
        WHEN Age BETWEEN 40 AND 59 THEN 'Adult'
        ELSE 'Senior'
    END AS age_group,

    COUNT(*) AS total_appointments,

    ROUND(
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1.0
                ELSE 0
            END
        ) * 100 / COUNT(*),
        2
    ) AS no_show_rate

FROM dbo.medicalappoinment
GROUP BY
    CASE
        WHEN Age BETWEEN 0 AND 12 THEN 'Child'
        WHEN Age BETWEEN 13 AND 19 THEN 'Teen'
        WHEN Age BETWEEN 20 AND 39 THEN 'Young Adult'
        WHEN Age BETWEEN 40 AND 59 THEN 'Adult'
        ELSE 'Senior'
    END
ORDER BY no_show_rate DESC;


-- Question 5: Do SMS reminders help reduce no-shows?

SELECT
    CASE
        WHEN sms_received = 1 THEN 'Received SMS'
        ELSE 'No SMS'
    END AS sms_status,

    COUNT(*) AS total_appointments,

    ROUND(
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1.0
                ELSE 0
            END
        ) * 100 / COUNT(*),
        2
    ) AS no_show_rate

FROM dbo.medicalappoinment
GROUP BY
    CASE
        WHEN sms_received = 1 THEN 'Received SMS'
        ELSE 'No SMS'
    END;


-- Question 6: Which neighbourhoods have the highest no-show risk?

SELECT TOP 15
    Neighbourhood,
    COUNT(*) AS total_appointments,

    ROUND(
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1.0
                ELSE 0
            END
        ) * 100 / COUNT(*),
        2
    ) AS no_show_rate,

    RANK() OVER (
        ORDER BY
            SUM(
                CASE
                    WHEN no_show = 'Yes' THEN 1.0
                    ELSE 0
                END
            ) * 100 / COUNT(*) DESC
    ) AS risk_rank

FROM dbo.medicalappoinment
GROUP BY Neighbourhood
HAVING COUNT(*) >= 100
ORDER BY no_show_rate DESC;


-- 8. Patient-level historical risk analysis

SELECT
    PatientId,
    AppointmentId,
    AppointmentDay,
    no_show,

    -- Count previous appointments for each patient
    COUNT(*) OVER (
        PARTITION BY PatientId
        ORDER BY AppointmentDay, AppointmentId
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_appointments,

    -- Count previous no-show appointments
    SUM(
        CASE
            WHEN no_show = 'Yes' THEN 1
            ELSE 0
        END
    ) OVER (
        PARTITION BY PatientId
        ORDER BY AppointmentDay, AppointmentId
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_no_shows

FROM dbo.medicalappoinment
ORDER BY PatientId, AppointmentDay, AppointmentId;

-- 9. Create patient appointment risk view

-- Create or update the appointment risk view

CREATE OR ALTER VIEW dbo.v_appointment_risk
AS

WITH patient_history AS
(
    SELECT
        PatientId,
        AppointmentId,
        AppointmentDay,
        Neighbourhood,
        lead_time_days,
        sms_received,
        Scholarship,
        no_show,

        -- Calculate previous appointments
        COUNT(*) OVER (
            PARTITION BY PatientId
            ORDER BY AppointmentDay, AppointmentId
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS prior_appointments,

        -- Calculate previous no-show appointments
        SUM(
            CASE
                WHEN no_show = 'Yes' THEN 1
                ELSE 0
            END
        ) OVER (
            PARTITION BY PatientId
            ORDER BY AppointmentDay, AppointmentId
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS prior_no_shows

    FROM dbo.medicalappoinment
)

SELECT
    PatientId,
    AppointmentId,
    AppointmentDay,
    Neighbourhood,
    lead_time_days,

    prior_appointments,
    prior_no_shows,

    -- Calculate historical no-show rate
    ROUND(
        1.0 * prior_no_shows /
        NULLIF(prior_appointments, 0),
        2
    ) AS prior_no_show_rate,

    -- Assign patient risk category
    CASE
        WHEN prior_appointments = 0
            THEN 'New Patient - Monitor'

        WHEN
            (1.0 * prior_no_shows /
             NULLIF(prior_appointments, 0)) >= 0.5
            OR lead_time_days >= 8
            THEN 'High Risk'

        WHEN
            (1.0 * prior_no_shows /
             NULLIF(prior_appointments, 0)) >= 0.2
            OR lead_time_days BETWEEN 4 AND 7
            THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS risk_tier

FROM patient_history;


-- 10. Retrieve high-risk appointments

-- View the first 50 high-risk appointments

SELECT TOP 50
    *
FROM dbo.v_appointment_risk
WHERE risk_tier = 'High Risk'
ORDER BY AppointmentDay;




SELECT * FROM medicalappoinment;


SELECT * FROM dbo.v_appointment_risk;























