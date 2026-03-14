# Fraud Detection Analysis using SQL and Power BI

## Project Overview

This project focuses on analyzing banking transaction data to identify potentially fraudulent activities. Using SQL for data processing and Power BI for visualization, the project detects suspicious patterns such as high-value transactions, repeated login attempts, rapid consecutive transactions, and multiple accounts using the same IP address.

The goal is to simulate a real-world fraud monitoring system where transactions are analyzed and categorized based on risk level.

---

## Objectives

* Analyze financial transaction data to detect suspicious behavior
* Create a fraud risk scoring system using SQL
* Categorize transactions into **Low**, **Medium**, and **High** risk
* Build an interactive dashboard using Power BI to visualize fraud patterns
* Demonstrate an end-to-end data analytics workflow

---

## Dataset Description

The dataset contains simulated bank transaction records with information related to customers, transaction details, and login behavior.

### Key Columns

* **TransactionID** – Unique identifier for each transaction
* **AccountID** – Customer account identifier
* **TransactionAmount** – Amount involved in the transaction
* **TransactionDate** – Date and time of the transaction
* **TransactionType** – Debit or Credit
* **Location** – Location where transaction occurred
* **DeviceID** – Device used for the transaction
* **IP Address** – IP address used during login
* **MerchantID** – Merchant involved in the transaction
* **Channel** – Transaction method (ATM / Online)
* **CustomerAge** – Age of the account holder
* **CustomerOccupation** – Occupation of the customer
* **TransactionDuration** – Time taken for transaction
* **LoginAttempts** – Number of login attempts
* **AccountBalance** – Account balance at the time of transaction
* **PreviousTransactionDate** – Last transaction timestamp

---

## Fraud Detection Logic

Fraud risk is calculated using several indicators:

1. **High transaction amount**
   Transactions above a threshold (e.g., $500) may indicate suspicious activity.

2. **Multiple login attempts**
   Frequent login attempts can signal unauthorized access.

3. **Rapid transactions**
   Transactions occurring within a short time interval from the previous one.

4. **Multiple accounts using the same IP address**
   A single IP associated with multiple accounts can indicate coordinated activity.

Based on these conditions, each transaction receives a **fraud risk score**, which is classified into:

* **Low Risk**
* **Medium Risk**
* **High Risk**

---

## SQL Processing

SQL is used to:

* Import and structure the raw dataset
* Calculate suspicious activity indicators
* Generate a **fraud risk score**
* Create a processed table (`fraud_analysis`) used for visualization

---

## Power BI Dashboard

An interactive dashboard was created to monitor fraud-related patterns.

### Dashboard Features

* **KPI Cards**

  * Total Transactions
  * High Risk Transactions
  * Average Transaction Amount

* **Fraud Risk Distribution**

  * Donut chart showing proportion of Low, Medium, and High risk transactions

* **Fraud Trend Over Time**

  * Line chart tracking suspicious transactions across time

* **Fraud Hotspots by Location**

  * Bar chart highlighting locations with high-risk transactions

* **Average Transaction Amount by Risk Level**

  * Column chart comparing transaction behavior across risk categories

* **Detailed Suspicious Transactions Table**

  * Displays important attributes for flagged transactions

---

## Project Structure

```
Fraud_Detection_Analysis
│
├── Data
│   ├── fraud_detection_raw.csv
│   └── fraud_detection_processed.csv
│
├── SQL
│   └── fraud_detection_analysis.sql
│
├── PowerBI
│   └── fraud_detection_dashboard.pbix
│
└── README.md
```

---

## Tools & Technologies

* **SQL (MySQL)** – Data processing and fraud risk logic
* **Power BI** – Data visualization and dashboard creation
* **CSV Dataset** – Transaction data source

---

## Key Insights

* High-risk transactions are often associated with higher transaction amounts and repeated login attempts.
* Certain locations and IP addresses show unusual activity patterns.
* Fraud risk scoring helps prioritize transactions that require further investigation.

---

## Conclusion

This project demonstrates how data analysis techniques can be applied to detect potentially fraudulent financial transactions. By combining SQL-based data processing with interactive visualizations in Power BI, the system provides insights that could assist financial institutions in monitoring suspicious activities.

---

## Author

Om Prakash
