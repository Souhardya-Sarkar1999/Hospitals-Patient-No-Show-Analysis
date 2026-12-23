
# Hospital Appointment No-Show Analysis | SQL & Tableau

## Project Overview

An end-to-end healthcare data analytics project focused on identifying patient appointment no-show patterns and improving hospital operational efficiency. Using Microsoft SQL Server and Tableau, the project transforms raw hospital appointment data into actionable business insights through data cleaning, exploratory analysis, advanced SQL queries, patient risk segmentation, and interactive dashboard reporting.

## Business Objective

The primary objective is to understand why patients miss scheduled appointments and identify opportunities to:

- Reduce hospital appointment no-shows.
- Improve patient attendance and engagement.
- Evaluate SMS reminder effectiveness.
- Identify high-risk patients and appointment patterns.
- Optimize appointment scheduling and resource utilization.

## Dataset Overview

The project uses the Hospital Appointment No-Show dataset.

| Metric | Value |
|---|---:|
| Original Records | 110,527 |
| Processed Records | 110,323 |
| Final Columns | 15 |
| Attended Appointments | 88,015 |
| Missed Appointments | 22,308 |
| Overall No-Show Rate | 20.22% |
| Average Lead Time | 10.19 Days |
| Maximum Lead Time | 179 Days |
| Neighbourhoods Covered | 81 |

## Project Workflow

### 1. Data Cleaning & Preparation – SQL Server

- Inspected and validated 110,527 appointment records.
- Standardized inconsistent column names.
- Corrected data types and converted date columns.
- Removed invalid age and negative lead-time records.
- Created `lead_time_days` using DATEDIFF().
- Prepared a cleaned dataset containing 110,323 records and 15 columns.

### 2. Exploratory Data Analysis – SQL

Analyzed key business questions:

- What is the overall hospital appointment no-show rate?
- Which weekdays have higher no-show rates?
- How does appointment lead time influence patient attendance?
- Which age groups have higher no-show rates?
- Are SMS reminders associated with improved attendance?
- Which neighbourhoods experience higher no-show rates?
- How does historical patient behaviour influence future attendance?

### 3. Advanced SQL Analysis

Implemented:

- Aggregate functions and conditional aggregation.
- CASE WHEN statements.
- GROUP BY and HAVING clauses.
- Common Table Expressions (CTEs).
- Window functions.
- RANK() and historical patient analysis.
- SQL Views for reusable analytical outputs.

### 4. Patient Risk Segmentation

Developed a SQL view named `v_appointment_risk` to classify appointments into four categories:

| Risk Category | Classification |
|---|---|
| High Risk | Historical no-show rate ≥50% or lead time ≥8 days |
| Medium Risk | Historical no-show rate ≥20% or lead time of 4–7 days |
| Low Risk | Does not meet high- or medium-risk conditions |
| New Patient – Monitor | No previous appointment history |

## Key Business Findings

### 1. Overall Appointment Performance

| KPI | Result |
|---|---:|
| Total Appointments | 110,323 |
| Attended | 88,015 |
| No-Shows | 22,308 |
| Attendance Rate | 79.78% |
| No-Show Rate | 20.22% |

Approximately one in five scheduled appointments was missed.

### 2. Lead-Time Analysis

| Lead Time | Appointments | No-Show Rate |
|---|---:|---:|
| Same Day | 38,430 | 4.67% |
| 1–3 Days | 14,665 | 22.94% |
| 4–7 Days | 17,492 | 25.18% |
| 8+ Days | 39,736 | 32.07% |

**Insight:** Appointments scheduled 8 or more days in advance recorded the highest no-show rate of 32.07%.

### 3. SMS Reminder Analysis

| SMS Status | Appointments | No-Show Rate |
|---|---:|---:|
| Received SMS | 35,482 | 27.57% |
| No SMS | 74,841 | 16.73% |

**Insight:** The observed no-show rate was 10.84 percentage points higher among appointments marked as receiving SMS. This association does not establish that SMS reminders cause missed appointments.

### 4. Age Group Analysis

| Age Group | Appointments | No-Show Rate |
|---|---:|---:|
| Teen | 9,362 | 25.98% |
| Young Adult | 28,795 | 23.18% |
| Child | 21,025 | 20.47% |
| Adult | 30,001 | 18.85% |
| Senior | 21,140 | 15.33% |

**Insight:** Teenagers recorded the highest no-show rate at 25.98%, while senior patients recorded the lowest at 15.33%.

### 5. Neighbourhood Analysis

Top five neighbourhoods by no-show rate (minimum 100 appointments):

| Neighbourhood | Appointments | No-Show Rate |
|---|---:|---:|
| Santos Dumont | 1,270 | 28.90% |
| Santa Cecília | 447 | 27.52% |
| Santa Clara | 506 | 26.48% |
| Itararé | 3,513 | 26.25% |
| Jesus de Nazareth | 2,853 | 24.40% |

**Insight:** Santos Dumont recorded the highest no-show rate at 28.90%.

### 6. Patient Risk Segmentation

| Risk Category | Appointments | No-Show Rate |
|---|---:|---:|
| High Risk | 22,131 | 30.86% |
| Medium Risk | 8,804 | 21.18% |
| Low Risk | 17,175 | 8.41% |
| New Patient – Monitor | 62,213 | 19.56% |

**Insight:** High-risk appointments recorded a 30.86% no-show rate compared with 8.41% for low-risk appointments.

## Tableau Dashboard

Developed an interactive Tableau dashboard to provide a consolidated view of hospital appointment performance.

### Dashboard Components

- **KPI Overview:** Total appointments, attendance rate, no-show rate and missed appointments.
- **Appointment Trends:** Attendance and no-show patterns across weekdays.
- **Lead-Time Analysis:** Appointment no-show rates by booking intervals.
- **SMS Analysis:** Comparison of attendance by SMS reminder status.
- **Demographic Analysis:** No-show trends across age groups and gender.
- **Geographical Analysis:** Neighbourhood-level appointment performance.
- **Risk Segmentation:** Distribution of high-, medium-, low-risk and new-patient appointments.

## Business Requirements

| Business Requirement | Analytical Solution |
|---|---|
| Monitor patient attendance | Overall attendance and no-show KPIs |
| Identify high-risk appointments | Historical no-show and lead-time segmentation |
| Evaluate reminder effectiveness | SMS-based attendance comparison |
| Understand scheduling patterns | Lead-time and weekday analysis |
| Identify geographical trends | Neighbourhood-level analysis |
| Improve operational planning | Patient risk classification and dashboard reporting |

## Business Impact

The analysis provides actionable opportunities for hospital management:

1. **Patient Engagement:** Prioritize follow-ups for 22,131 high-risk appointments.
2. **Scheduling Optimization:** Investigate the 32.07% no-show rate among appointments booked 8+ days in advance.
3. **Communication Strategy:** Reassess SMS reminder timing and patient confirmation processes.
4. **Targeted Outreach:** Focus on neighbourhoods with consistently higher no-show rates.
5. **Resource Optimization:** Improve appointment planning through risk-based patient prioritization.
6. **Data-Driven Decisions:** Enable management to monitor operational KPIs through Tableau.

*These are potential business improvements identified through analysis, not measured reductions in no-shows or verified financial savings.*

## Project Deliverables

- Raw hospital appointment dataset.
- SQL data cleaning and transformation script.
- Business analysis SQL queries.
- Advanced SQL analysis using CTEs and window functions.
- Patient risk segmentation SQL view.
- Processed dataset containing 110,323 records.
- Interactive Tableau dashboard.
- Business findings and recommendations.

## Tools & Technologies

- Microsoft SQL Server
- SQL
- Tableau
- Microsoft Excel
- Data Cleaning
- Exploratory Data Analysis
- Window Functions
- Common Table Expressions
- Business Intelligence

## Final Outcome

Transformed 110K+ hospital appointment records into actionable healthcare insights using SQL and Tableau. Identified a 20.22% overall no-show rate, uncovered important appointment scheduling and demographic patterns, and developed a four-category patient risk segmentation framework to support improved patient engagement and hospital operational efficiency.
