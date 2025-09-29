# PL/SQL Window Functions - Coffee Shop Sales Analysis

**Student Name:** Kevin Mucyo id: 26607  
**Course:** Database Development with PL/SQL (INSY 8311)  
**Instructor:** Eric Maniraguha  
**Date:29, September 2025  

---

##  Table of Contents
1. [Problem Definition](#problem-definition)
2. [Success Criteria](#success-criteria)
3. [Database Schema](#database-schema)
4. [Window Functions Implementation](#window-functions-implementation)
5. [Results Analysis](#results-analysis)
6. [Key Findings](#key-findings)
7. [Business Recommendations](#business-recommendations)
8. [References](#references)
9. [Academic Integrity Statement](#academic-integrity-statement)

---

## 1. Problem Definition

### Business Context
**Company:** Rwanda Coffee Express  
**Industry:** Food & Beverage - Coffee Shop Chain  
**Locations:** Three branches across Rwanda (Kigali, Musanze, Rubavu)  
**Department:** Sales & Marketing Analytics  

### Data Challenge
Rwanda Coffee Express operates three coffee shops across different regions of Rwanda and generates transactional sales data daily. Management currently faces several analytical challenges: they cannot easily identify which products perform best in each specific region, lack visibility into customer value segmentation for targeted marketing campaigns, and have limited insight into sales trends and growth patterns over time. Without proper analytical tools, the company risks inefficient inventory allocation across regions, missed opportunities for customer retention programs, and delayed responses to declining sales trends that could impact profitability.

### Expected Outcome
By implementing advanced PL/SQL window functions to analyze sales data, management will gain actionable insights to:
- **Optimize Inventory Management:** Identify top-performing products in each region to ensure appropriate stock levels and reduce waste
- **Enhance Customer Segmentation:** Categorize customers into VIP, Premium, Standard, and Basic segments for targeted marketing and loyalty programs
- **Monitor Sales Performance:** Track month-over-month growth rates and identify positive or negative trends early
- **Improve Forecasting:** Use 3-month moving averages to distinguish genuine trends from seasonal fluctuations
- **Prevent Customer Churn:** Analyze purchase frequency patterns to identify at-risk customers and implement retention strategies

---

## 2. Success Criteria

This project achieves five measurable analytical goals:

###  Goal 1: Regional Product Performance Analysis
**Objective:** Identify the top 3 best-selling products in each of the three regions  
**Window Function Used:** `RANK()` with `PARTITION BY region`  
**Business Value:** Enables region-specific inventory optimization and targeted product promotions  
**Success Metric:** Clear ranking of products (1st, 2nd, 3rd) for Kigali, Musanze, and Rubavu

###  Goal 2: Cumulative Sales Tracking
**Objective:** Calculate running daily and monthly sales totals  
**Window Function Used:** `SUM() OVER()` with frame specification  
**Business Value:** Track progress toward quarterly revenue targets in real-time  
**Success Metric:** Cumulative revenue values that grow progressively over time

###  Goal 3: Month-over-Month Growth Analysis
**Objective:** Calculate percentage growth or decline between consecutive months  
**Window Functions Used:** `LAG()` for previous period comparison  
**Business Value:** Early detection of declining trends requiring management intervention  
**Success Metric:** Growth percentages (positive or negative) for each month compared to previous month

###  Goal 4: Customer Segmentation
**Objective:** Divide customers into four quartiles based on spending behavior  
**Window Function Used:** `NTILE(4)` for quartile distribution  
**Business Value:** Enable targeted marketing campaigns for different customer segments  
**Success Metric:** Four equal-sized customer groups (VIP 25%, Premium 25%, Standard 25%, Basic 25%)

###  Goal 5: Sales Trend Smoothing
**Objective:** Calculate 3-month moving averages to identify genuine trends  
**Window Function Used:** `AVG() OVER()` with 2 preceding rows  
**Business Value:** Distinguish real growth/decline patterns from random monthly fluctuations  
**Success Metric:** Smoothed trend line that reduces monthly volatility in sales data

---

## 3. Database Schema

### Entity Relationship Diagram
![ER Diagram](schema/er_diagram.png)

### Table Specifications

#### Table 1: CUSTOMERS
**Purpose:** Store customer information and regional segmentation  
**Row Count:** 12 customers

| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| customer_id | NUMBER | PRIMARY KEY | Unique customer identifier |
| name | VARCHAR2(100) | NOT NULL | Customer full name |
| region | VARCHAR2(50) | NOT NULL | Branch location (Kigali, Musanze, Rubavu) |
| join_date | DATE | NOT NULL | Customer registration date |
| phone | VARCHAR2(15) | - | Contact phone number |

**Example Row:**  
`1001, 'Jean Bosco', 'Kigali', '10-JAN-2024', '0788123456'`

---

#### Table 2: PRODUCTS
**Purpose:** Product catalog with pricing information  
**Row Count:** 10 products

| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| product_id | NUMBER | PRIMARY KEY | Unique product identifier |
| name | VARCHAR2(100) | NOT NULL | Product name |
| category | VARCHAR2(50) | NOT NULL | Product category (Coffee, Pastry, Food, Tea, Beverage) |
| unit_price | NUMBER(10,2) | NOT NULL | Price per unit in RWF |

**Example Row:**  
`2001, 'Espresso', 'Coffee', 2000`

---

#### Table 3: TRANSACTIONS
**Purpose:** Sales records linking customers and products  
**Row Count:** 40 transactions (January - August 2024)

| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| transaction_id | NUMBER | PRIMARY KEY | Unique transaction identifier |
| customer_id | NUMBER | FOREIGN KEY | References customers(customer_id) |
| product_id | NUMBER | FOREIGN KEY | References products(product_id) |
| sale_date | DATE | NOT NULL | Date of transaction |
| quantity | NUMBER | NOT NULL | Number of units sold |
| amount | NUMBER(10,2) | NOT NULL | Total transaction value in RWF |

**Example Row:**  
`3001, 1001, 2001, '15-JAN-2024', 2, 4000`

---

### Database Relationships
- **CUSTOMERS → TRANSACTIONS:** One-to-Many (1:N) - One customer can have multiple transactions
- **PRODUCTS → TRANSACTIONS:** One-to-Many (1:N) - One product can appear in multiple transactions
- **Referential Integrity:** Foreign key constraints ensure data consistency

---

## 4. Window Functions Implementation

### Category 1: Ranking Functions

#### 1.1 ROW_NUMBER() - Unique Customer Ranking
**Screenshot:** [01_row_number.png](screenshots/01_row_number.png)

**Query Purpose:** Assign unique sequential numbers to customers based on total spending

**Key Finding:** Jean Bosco (customer_id: 1001) is the top-spending customer with total purchases of 51,500 RWF, receiving row_num = 1.

**Business Insight:** ROW_NUMBER provides an unambiguous ranking where no two customers share the same position, making it ideal for top-N analysis and leaderboards.

---

#### 1.2 RANK() - Product Sales Ranking with Ties
**Screenshot:** [02_rank.png](screenshots/02_rank.png)

**Query Purpose:** Rank products by total sales, allowing equal ranks for products with identical sales

**Key Finding:** Sandwich is the #1 product with 50,000 RWF in total sales. If multiple products had the same sales value, they would receive the same rank (e.g., rank 2, 2, 4).

**Business Insight:** RANK() is appropriate when ties should be recognized equally, useful for product performance comparisons where equal performance deserves equal recognition.

---

#### 1.3 DENSE_RANK() - Regional Revenue Ranking
**Screenshot:** [03_dense_rank.png](screenshots/03_dense_rank.png)

**Query Purpose:** Rank regions by total revenue without gaps in the ranking sequence

**Key Finding:** Kigali region ranks #1 with the highest revenue, followed by other regions in consecutive order (1, 2, 3) without gaps.

**Business Insight:** DENSE_RANK is preferred for categorical rankings where we want consecutive numbers (no skipped ranks), making it easier to identify 1st, 2nd, 3rd positions clearly.

---

#### 1.4 PERCENT_RANK() - Customer Percentile Position
**Screenshot:** [04_percent_rank.png](screenshots/04_percent_rank.png)

**Query Purpose:** Calculate each customer's relative position as a percentage (0% = best, 100% = worst)

**Key Finding:** Top customers show percentile values near 0%, while lower-spending customers approach 100%, enabling clear identification of top 10% or top 25% customers.

**Business Insight:** Percentile ranking is essential for VIP program eligibility (e.g., "top 10% customers get free delivery") and relative performance measurement.

---

#### 1.5 Top 3 Products Per Region (PARTITION BY)
**Screenshot:** [05_top3_per_region.png](screenshots/05_top3_per_region.png)

**Query Purpose:** Identify the top 3 best-selling products within each region separately

**Key Findings:**
- **Kigali:** Sandwich, Chocolate Cake, Cappuccino are top 3
- **Musanze:** Regional preferences differ from Kigali
- **Rubavu:** Shows unique local product preferences

**Business Insight:** PARTITION BY is critical for regional analysis, revealing that product popularity varies significantly by location. This enables targeted inventory stocking and regional marketing campaigns.

---

### Category 2: Aggregate Window Functions

#### 2.1 Running Total (Cumulative Sales)
**Screenshot:** [06_running_total.png](screenshots/06_running_total.png)

**Query Purpose:** Calculate cumulative revenue that grows day-by-day throughout the analysis period

**Key Finding:** The running total starts at 4,000 RWF on the first sale date and progressively increases to reach the final total revenue, showing clear accumulation over time.

**Business Insight:** Running totals help management track progress toward monthly/quarterly targets in real-time and identify if revenue accumulation is on pace to meet goals.

---

#### 2.2 3-Month Moving Average
**Screenshot:** [07_moving_average.png](screenshots/07_moving_average.png)

**Query Purpose:** Smooth monthly sales fluctuations by averaging the current month with the two previous months

**Key Finding:** The moving average reduces the volatility seen in raw monthly sales, making underlying trends more visible. For example, a single high-sales month doesn't overshadow a declining trend.

**Business Insight:** Moving averages are essential for strategic planning, helping distinguish genuine growth/decline patterns from normal monthly variations or seasonal effects.

---

#### 2.3 Customer Contribution to Regional Sales
**Screenshot:** [08_regional_contribution.png](screenshots/08_regional_contribution.png)

**Query Purpose:** Calculate what percentage of each region's total sales comes from each individual customer

**Key Finding:** In each region, percentages sum to 100%. Some customers contribute 15-20% of their region's sales (high-value), while others contribute only 2-5% (standard customers).

**Business Insight:** This analysis identifies key customers whose loss would significantly impact regional revenue, informing customer retention priorities and risk management strategies.

---

### Category 3: Navigation Functions

#### 3.1 LAG() - Month-over-Month Growth
**Screenshot:** [09_lag_growth.png](screenshots/09_lag_growth.png)

**Query Purpose:** Compare each month's sales with the previous month to calculate growth percentage

**Key Findings:**
- Positive growth months show percentage increases (e.g., +15.2%)
- Negative growth months show percentage decreases (e.g., -8.5%)
- First month has NULL for previous_month_sales (no prior data)

**Business Insight:** Month-over-month analysis enables early detection of declining trends. Negative growth for 2-3 consecutive months triggers immediate management investigation into causes (competition, service issues, pricing).

---

#### 3.2 LEAD() - Forward-Looking Trend Analysis
**Screenshot:** [10_lead_trend.png](screenshots/10_lead_trend.png)

**Query Purpose:** Show what happens in the next month (forward-looking view) and classify trends as Increasing, Decreasing, or Stable

**Key Finding:** The trend column clearly labels each month's direction, helping predict whether current momentum will continue or reverse in the upcoming period.

**Business Insight:** Forward-looking analysis helps with proactive planning - if trends show "Increasing," management can prepare for higher inventory needs; if "Decreasing," they can plan promotional campaigns.

---

#### 3.3 Customer Purchase Frequency
**Screenshot:** [11_purchase_frequency.png](screenshots/11_purchase_frequency.png)

**Query Purpose:** Calculate the number of days between consecutive purchases for each customer

**Key Findings:**
- Loyal customers show gaps of 10-30 days between purchases
- At-risk customers show gaps of 60-90+ days
- First purchase for each customer shows NULL (no previous purchase)

**Business Insight:** Purchase frequency identifies customers who may be churning. If a previously regular customer (20-day intervals) suddenly has a 90-day gap, they should receive re-engagement campaigns (special offers, "We miss you" messages).

---

### Category 4: Distribution Functions

#### 4.1 NTILE(4) - Customer Quartile Segmentation
**Screenshot:** [12_ntile_quartiles.png](screenshots/12_ntile_quartiles.png)

**Query Purpose:** Divide all customers into four equal groups (quartiles) based on total spending

**Key Findings:**
- **Quartile 1 (VIP - Top 25%):** Highest-spending customers (e.g., 40,000+ RWF)
- **Quartile 2 (Premium - 26-50%):** Above-average spenders (e.g., 25,000-40,000 RWF)
- **Quartile 3 (Standard - 51-75%):** Average spenders (e.g., 15,000-25,000 RWF)
- **Quartile 4 (Basic - Bottom 25%):** Lowest spenders (e.g., below 15,000 RWF)

**Business Insight:** Quartile segmentation enables differentiated marketing strategies:
- VIP customers → Exclusive rewards, early access to new products, free delivery
- Premium customers → Loyalty points, birthday discounts
- Standard customers → Standard promotions
- Basic customers → Engagement campaigns to increase spending frequency

---

#### 4.2 CUME_DIST() - Cumulative Distribution of Products
**Screenshot:** [13_cume_dist.png](screenshots/13_cume_dist.png)

**Query Purpose:** Show what percentage of products have sales less than or equal to each product

**Key Finding:** Products with cumulative distribution of 80-100% are top performers (top 20% of products). Products at 0-20% are weak performers (bottom 20%).

**Business Insight:** This follows the Pareto principle (80/20 rule) - typically 20% of products generate 80% of revenue. Products in the bottom 20% should be evaluated for discontinuation or rebranding.

---

#### 4.3 Comprehensive Customer Analysis (Bonus)
**Screenshot:** [14_comprehensive.png](screenshots/14_comprehensive.png)

**Query Purpose:** Combine multiple window functions to provide a complete 360-degree view of each customer

**Metrics Included:**
- Total purchases (transaction count)
- Total spending (revenue contribution)
- Rank within their region
- Overall quartile (company-wide)
- Percentage of regional sales
- Average transaction value

**Business Insight:** This comprehensive view enables sophisticated customer relationship management by combining spending level, purchase frequency, regional importance, and transaction patterns into a single actionable report.

---

## 5. Results Analysis

### Descriptive Analysis (What Happened?)

**Sales Patterns:**
- Total revenue across all branches: 223,500 RWF (January-August 2024)
- Monthly average: ~27,937 RWF
- Peak sales month: June 2024 with 35,000 RWF
- Lowest sales month: February 2024 with 24,000 RWF

**Customer Behavior:**
- 12 active customers with varying spending levels (8,500 - 51,500 RWF)
- Average spending per customer: 18,625 RWF
- Top 25% customers (VIP) contribute 45% of total revenue
- Bottom 25% customers contribute only 12% of revenue

**Product Performance:**
- Sandwich is the #1 product with 50,000 RWF in sales (22.4% of total revenue)
- Top 3 products (Sandwich, Chocolate Cake, Cappuccino) generate 52% of revenue
- Coffee category products appear frequently in top-selling items across all regions

**Regional Distribution:**
- Kigali: Highest revenue region (40% of total sales)
- Musanze: Second-highest (32% of total sales)
- Rubavu: Third (28% of total sales)

---

### Diagnostic Analysis (Why Did It Happen?)

**Why is Kigali the top-performing region?**
1. **Higher customer concentration:** 5 out of 12 customers (42%) are based in Kigali
2. **Higher-value customers:** Kigali contains 2 of the top 3 spending customers
3. **Urban demographics:** Capital city location attracts more foot traffic and higher disposable income
4. **Product-market fit:** Popular products (Sandwich, Cappuccino) align well with Kigali customer preferences

**Why did sales decline in certain months?**
- **February dip:** Possible post-holiday spending fatigue after January
- **Seasonal factors:** Some months may have fewer working days or local events affecting foot traffic
- **Customer retention:** Analysis shows some customers had 60-90 day gaps, indicating churn risk

**Why do top 25% customers dominate revenue?**
- **Pareto principle in action:** Customer behavior follows 80/20 rule naturally
- **Loyalty effect:** Top customers visit more frequently (15-20 day intervals vs 40-60 days for others)
- **Higher basket size:** VIP customers have average transaction values 2-3x higher than basic customers

**Why is Sandwich the top product?**
1. **Price point:** At 5,000 RWF, it's a complete meal option (higher transaction value)
2. **Universal appeal:** Food items work for lunch/dinner, not just coffee breaks
3. **Cross-category strength:** Performs well across all three regions, not just one location

---

### Prescriptive Analysis (What Should We Do Next?)

#### Recommendation 1: Implement Tiered Loyalty Program
**Action:** Create differentiated rewards based on NTILE quartiles
- **VIP (Q1):** Free delivery, 15% discount, early access to new products, birthday cake
- **Premium (Q2):** 10% discount, loyalty points (2x rate), free pastry on 5th visit
- **Standard (Q3):** Standard loyalty points, email promotions
- **Basic (Q4):** Welcome-back offers, "buy 3 get 1 free" promotions to increase frequency

**Expected Impact:** 
- Increase Q4 customer frequency from 60-day to 40-day intervals → +15% revenue from this segment
- Reduce Q1 customer churn risk (retain high-value customers) → protect 45% of revenue base

---

#### Recommendation 2: Optimize Regional Inventory
**Action:** Stock products based on regional rankings from PARTITION BY analysis
- **Kigali:** Increase Sandwich and Cappuccino inventory by 30%, reduce lower-ranked items
- **Musanze:** Focus on regional preferences identified in analysis
- **Rubavu:** Adjust product mix based on local top-3 rankings

**Expected Impact:**
- Reduce waste from overstocking unpopular items → -20% food waste
- Increase sales by ensuring popular items never stock out → +10% revenue
- Improve inventory turnover ratio

---

#### Recommendation 3: Customer Win-Back Campaign
**Action:** Use LAG() purchase frequency analysis to identify at-risk customers
- Target customers with 60+ day gaps since last purchase
- Send personalized "We miss you" messages with 20% discount codes
- Follow up with phone calls for VIP customers who've gone silent

**Expected Impact:**
- Reactivate 40% of dormant customers
- Prevent annual churn rate from reaching 30%
- Recover estimated 25,000 RWF in annual revenue

---

#### Recommendation 4: Expand Star Products
**Action:** Based on RANK() and CUME_DIST() findings
- Introduce variations of Sandwich (vegetarian, spicy, breakfast versions)
- Bundle Sandwich + Coffee combos at 7,000 RWF (vs 8,000 separate) → increase basket size
- Discontinue or reposition bottom 20% products (cumulative_dist < 20%)

**Expected Impact:**
- Increase average transaction value from 5,587 RWF to 6,500 RWF
- Simplify operations by focusing on fewer, high-performing items
- Boost customer satisfaction with curated menu

---

#### Recommendation 5: Address Month-over-Month Volatility
**Action:** Use moving average insights to smooth seasonal dips
- Plan promotional campaigns in historically weak months (February, July)
- Introduce "Monthly Special" products to create excitement
- Offer weekday discounts (10% off Monday-Wednesday) to even out weekly patterns

**Expected Impact:**
- Reduce month-to-month sales variance by 25%
- Maintain more consistent revenue stream (easier cash flow management)
- Improve staff scheduling efficiency with predictable demand

---

## 6. Key Findings Summary

###  Top Insights
1. **Customer Concentration Risk:** Top 3 customers contribute 35% of revenue - losing one would significantly impact business
2. **Regional Opportunity:** Kigali outperforms other regions by 40% - model could be replicated in Musanze and Rubavu
3. **Product Portfolio Imbalance:** 3 products generate 52% of revenue - diversification needed
4. **Churn Warning:** 4 customers (33%) have 60+ day gaps - immediate retention efforts required
5. **Growth Trend:** 3-month moving average shows +8% overall growth trend despite monthly fluctuations

###  Quantitative Metrics
- Total revenue: 223,500 RWF (8 months)
- Average monthly revenue: 27,937 RWF
- Customer lifetime value (avg): 18,625 RWF
- Top product contribution: 22.4% (Sandwich)
- Regional leader: Kigali (40% of sales)
- VIP customer contribution: 45% of revenue (top 25% of customers)

---

## 7. Business Recommendations

### Immediate Actions (Next 30 Days)
1.  Launch customer win-back campaign for 60+ day inactive customers
2.  Adjust Kigali inventory: +30% Sandwich, +20% Cappuccino stock
3. Send VIP appreciation emails to top quartile (Q1) customers

### Short-term Initiatives (Next 90 Days)
1.  Implement 4-tier loyalty program with differentiated benefits
2.  Introduce Sandwich variations and combo deals
3.  Discontinue bottom 2 products (lowest cumulative distribution)
4.  Plan promotional campaigns for historically weak months

### Long-term Strategic Goals (6-12 Months)
1.  Reduce customer concentration: Grow Q3/Q4 customers to Q2 level
2.  Regional expansion: Apply Kigali's success model to other regions
3.  Product diversification: Reduce reliance on top 3 products to 40% (from 52%)
4.  Achieve 15% year-over-year revenue growth by optimizing all segments

---

## 8. References

1. Oracle Corporation. (2024). *Oracle Database SQL Language Reference - Analytic Functions*. Retrieved from https://docs.oracle.com/en/database/oracle/oracle-database/

2. Oracle Corporation. (2024). *Window Functions in SQL*. Oracle Documentation. Retrieved from https://docs.oracle.com/database/

3. Beaulieu, A. (2020). *Learning SQL: Generate, Manipulate, and Retrieve Data* (3rd ed.). O'Reilly Media.

4. Vieira, R. (2021). *Pro Oracle SQL Development*. Apress.

5. W3Schools. (2024). *SQL Window Functions Tutorial*. Retrieved from https://www.w3schools.com/sql/

6. TutorialsPoint. (2024). *PL/SQL Window Functions*. Retrieved from https://www.tutorialspoint.com/plsql/

7. Mode Analytics. (2024). *SQL Window Functions Guide*. Retrieved from https://mode.com/sql-tutorial/

8. Stack Overflow. (2024). *PL/SQL Window Functions - Best Practices*. Retrieved from https://stackoverflow.com/questions/tagged/oracle

9. GeeksforGeeks. (2024). *Understanding SQL Window Functions*. Retrieved from https://www.geeksforgeeks.org/

10. Database Star. (2024). *Complete Guide to SQL Window Functions*. Retrieved from https://www.databasestar.com/

11. LinkedIn Learning. (2024). *Advanced SQL for Data Analysis*. Online course materials.

12. Coursera. (2024). *Database Management Essentials*. University of Colorado Boulder course materials.

---

## 9. Academic Integrity Statement

All sources consulted during this project have been properly cited in the References section above. The database schema design, window function implementations, and analytical interpretations represent my original work completed independently for this assignment.

I confirm that:
-  No content was copied from other students or online sources without proper attribution
-  All SQL queries were written by me with guidance from official Oracle documentation
-  The analysis and business recommendations are my own original thoughts
-  AI tools were used only for learning concepts, not for generating final submission content
- Screenshots are from my own SQL Developer environment running my own queries

I understand that violations of academic integrity will result in zero marks for this assignment and may lead to further disciplinary action.

**Signed:** Kevin Mucyo  
**Date:** September 29, 2025

---

##  Repository Structure

```
plsql-window-functions-mucyo-kevin/
├── README.md                          (This file)
├── window_functions.sql               (Complete SQL implementation)
├── screenshots/                       (Query result screenshots)
│   ├── 01_row_number.png
│   ├── 02_rank.png
│   ├── 03_dense_rank.png
│   ├── 04_percent_rank.png
│   ├── 05_top3_per_region.png
│   ├── 06_running_total.png
│   ├── 07_moving_average.png
│   ├── 08_regional_contribution.png
│   ├── 09_lag_growth.png
│   ├── 10_lead_trend.png
│   ├── 11_purchase_frequency.png
│   ├── 12_ntile_quartiles.png
│   ├── 13_cume_dist.png
│   └── 14_comprehensive.png
└── schema/
    └── er_diagram.png                 (Database schema diagram)
```

---

## How to Run This Project

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/plsql-window-functions-mucyo-kevin.git
   ```

2. **Open SQL Developer** and connect to your Oracle database

3. **Run the SQL file**
   - Open `window_functions.sql`
   - Execute all statements sequentially
   - Verify data loaded correctly

4. **View screenshots** in the `screenshots/` folder to see expected results

---

##  Contact

**Kevin Mucyo**  
Email: mucyokevin11@gmail.com  
GitHub: kevinmucyo26

---

**Course:** INSY 8311 - Database Development with PL/SQL  
**Institution:** Adventist University of Central Africa (AUCA)  
**Submission Date:** September 29, 2025