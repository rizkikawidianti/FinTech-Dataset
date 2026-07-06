# FinTech Transaction Data Cleaning & Suspicious Record Flagging
## Executive Summary
This project demonstrates SQL-based data cleaning, validation, and suspicious record flagging on a synthetic fintech transaction dataset.
The raw data contains customer accounts, transaction values, account status, payment rails, balances, credit scores, KYC status, and risk indicators. It also includes duplicate records, inconsistent identifiers, corrupted financial values, invalid formats, missing customer information, and suspicious transaction patterns.
The final output is a validated transaction dataset with standardized fields, cleaned financial values, duplicate issues resolved, and 86 suspicious records flagged for further review.

## Business Context:
The dataset represents transactional and customer-level data from a fintech platform, where users perform financial activities such as payments, transfers, and account operations. This data is typically used by multiple teams, like for Operations teams to monitor transaction flows and system performance, Risk and Compliance teams to track suspicious activities, chargebacks, and KYC status, Finance teams to analyze transaction volumes, fees, and balances, and Product teams to understand user behavior across different product lines and channels. To ensure reliable analysis and decision-making, the dataset must be thoroughly cleaned, standardized, and validated before it can be used for reporting, monitoring, or modeling purposes.

## Business Problem
Fintech, financial services, and risk teams need transaction data that is accurate, consistent, and ready for monitoring. If duplicate records, malformed financial values, missing customer identifiers, or suspicious patterns are not handled early, reporting outputs can become unreliable and risk signals may be missed.
This project focuses on preparing transaction data for fraud analytics, risk monitoring, operational reporting, and compliance review.

## Key Challenges
- Handling highly inconsistent and corrupted values across multiple columns
- Cleaning financial fields containing mixed formats (text, symbols, malformed numbers)
- Standardizing identifiers with varying formats and missing values
- Reconstructing missing customer information from partial data (e.g., email)
- Ensuring data consistency across transactional and risk-related fields


## Cleaning Objectives
- Removing duplicate and inconsistent records
- Standardizing missing and malformed values across multiple columns
- Cleaning and converting financial and numerical fields into usable formats
- Reconstructing missing customer information where possible
- Identifying and flagging suspicious or potentially unreliable records


## Dataset Overview
- Grain: 1 row = 1 transaction
- 5000 rows and 31 columns
- date range: 2023 - 2026

## Data Issues Identified
During initial exploration, several data quality issues were identified:
1. Duplicate records identified based on order_id with conflicting attribute values
2. Missing and inconsistent values in categorical columns  (symbols, typos, blanks)
3. Missing first and last names
4. Invalid date formats
5. Invalid data types
6. Identified suspicious rows with highly similar patterns across multiple columns


## Cleaning Steps Performed:
1. Resolved Duplicates
    - Investigated duplicate order_id
    - Removed inconsistent duplicates after validation
2. Handled Missing Values
    - Removed symbol that’s irrelevant to the value
    - Replaced blanks with NULL
3. Missing first and last names
    - Using email for getting the first and last name
4. Validated Data Types
    - Converted date columns into a proper date format
5. Suspicious rows
    - Identified suspicious rows and assessed business validity


## Key Decisions & Assumptions:
- Exact duplicate values are removed after validation
- Rows with the same record_id duplicates are flagged as suspicious
- Blank values were treated as NULL to standardize missing data handling
- Fill the first name and last name based on the email value pattern
- Suspicious rows are flagged in anomalies column (added for this purpose)

## Suspicious Record Flagging Logic
Suspicious records were flagged when they showed patterns that required further review, such as duplicated identifiers, highly similar records, inconsistent transaction information, or values that did not align with expected data behavior.
These flags do not confirm fraud. They create an exception layer for further risk review.

## How This Project Follows the V.E.R.I.F.Y. Framework

| VERIFY Step | How It Appears in This Project |
| --- | --- |
| Validate | Checked dates, numeric fields, categorical values, financial columns, and customer identifiers. |
| Examine | Reviewed duplicate records, malformed values, missing fields, corrupted formats, and suspicious rows. |
| Reconcile | Resolved inconsistent duplicates and reconstructed missing customer information from available patterns. |
| Identify Signals | Flagged 86 suspicious records that required further review. |
| Flag and Escalate | Added anomaly flags to separate normal records from records needing investigation. |
| Yield Standards | Created a reproducible SQL cleaning process that can support reporting, monitoring, and audit review. |

## Before VS After:
- Before Cleaning
<img width="1539" height="772" alt="before" src="https://github.com/user-attachments/assets/7eeb6272-8557-4a7b-a60e-cc730af92ddd" />



- After Cleaning
<img width="1537" height="772" alt="after" src="https://github.com/user-attachments/assets/3b81b93f-3aa0-45fd-bf4c-3f3d5a421081" />




## Data Validation
- Verified no remaining invalid date formats
- Checked for consistency in categorical values
- Checked for all suspicious rows to be flagged
- Confirmed no unexpected data loss during cleaning


## Final Output:

**Dataset Overview:**
- Final dataset contains **4,939 rows and 13 columns**
- **61 duplicate records removed** after validation
- **86 records flagged as suspicious** for further investigation
- Date formats standardized across all transaction records
- Financial fields (transaction_amount, fee_amount, balance, risk_score) cleaned and converted into usable numeric formats


**The cleaned dataset is now:**
- **Free from duplicate inconsistencies**, ensuring accurate transaction counts
- **Standardized across categorical fields**, enabling reliable segmentation and reporting
- **Cleaned of corrupted numeric values**, allowing accurate financial calculations
- **Improved in customer identification**, with reconstructed names where possible
- **Enhanced with anomaly flags**, supporting risk monitoring and investigation

**This dataset can now be reliably used for:**
- **Transaction and revenue analysis** (volume, fees, balances)
- **Customer behavior analysis** across product lines and channels
- **Risk and fraud monitoring**, using flagged suspicious records
- **Operational and financial reporting**, with consistent and validated data
- **Compliance and audit support**, through improved data integrity


## Data Quality Summary
- Duplicate Rate Reduced: ~1.2% of total records removed
- Suspicious Records Identified: ~1.7% flagged for review
- Missing & Invalid Values Standardized Across Key Fields
- Numeric Conversion Applied to Financial Columns


All cleaning steps are fully reproducible using the SQL script provided.















