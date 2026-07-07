# E-Commerce Customer Analytics & Churn Prediction

<table align="center" width="100%">
  <tr>
    <td width="30%" align="center" valign="middle">
      <img src="assets/barkiano_meowrotti_logo.png" alt="Company Logo" width="200"/>
    </td>
    <td width="70%" valign="top">
      <h3>Background</h3>
      <p>
        In non-subscription-based e-commerce businesses, customer churn is a silent operational threat. Because customers do not always explicitly cancel accounts, understanding them requires systematic behavioral tracing. 
      </p>
      <p>
      Barkiano Meowrotti is a U.S.-based e-commerce pet shop, founded one year ago, offering pet products exclusively online. After a year of their foundation, the company wanted to gain a broad view of business performance, with a primary focus on customer behavior and relationships.
      </p>
      <p>
        This end-to-end data project was built to provide a performance summary, diagnose historical customer retention patterns, create human-readable behavioral segments, and train a simple supervised machine learning model to intercept customer churn before it occurs.
      </p>
    </td>
  </tr>
</table>

##  Project Architecture & Workflow

* **Data Cleaning & Preparation:** `SQL`
* **Data Manipulation:** `Pandas`, `NumPy`
* **Visualization:** `Matplotlib`, `Seaborn`
* **Machine Learning Environment:** `Scikit-Learn`

The analytics pipeline is structured into six phases:

*For the initial step, see the SQL files. The remaining analytical workflow is in the Python file linked [here](e_comm_eda_and_pred.ipynb)*

**1. Data Cleaning:** Fixing dirty strings, spotting nulls, handling impossible numeric values.  
**2. Core Metrics Overview:** Calculating some core metrics, monthly revenue figures, regional performance, categorical performance at the product level.  
**3. CLV Analysis:** CLV distribution and Pareto analysis at customer level.  
**4. Cohort Analysis:** Tracking baseline monthly retention trends per Cohort (Heatmap Matrix).  
**5. RFM Segmentation:** Grouping customers into behavioral tiers using quantile scoring.  
**6. Churn Prediction:** Training a Logistic Regression model to classify and flag high-risk accounts.

## Key Findings
- The business shows strong first-year performance with **$1.2M+ revenue**, high transaction volume, and an excellent **59% repeat purchase rate**, driven by recurring consumable products. High AOV ($117) and basket size (~6 items) suggest strong bulk purchasing behavior.
- Revenue and sales volume grew steadily throughout the year, **accelerating from May and peaking in November**, likely due to seasonal promotions.
- The business is led by **food category (> $400K)** and heavily concentrated in **California (~$173K revenue)**, confirming strong demand in recurring necessity categories and key markets.
- Customer Lifetime Value is highly skewed: most customers spend under $200 lifetime, while a small group contributes disproportionately, **following a clear 80/20 Pareto distribution**.
- The company shows weak retention at the earlier stages in many cohorts but but then **stabilizing around ~15–30% retention after a few months**. 2020-12 cohort shows unusually strong later retention.
- RFM segmentation is looking healthy, with ~30% of customers in Loyal/Champion segments, while **Casual/Mid-tier customers represent the largest group with 45%**.
- **Churn rate is ~36% (90-day inactivity definition)**, and the **logistic regression model** we built performs well **(ROC-AUC 0.91, 86% accuracy)**, though **recall (74%)** indicates it is better suited for targeted retention with "early churn warning" rather than "churned customer alert".

<table>
  <tr>
    <td><img src="assets/monthly_trends.png" width="500"></td>
    <td><img src="assets/clv.png" width="500"></td>
  </tr>
  <tr>
    <td><img src="assets/prod_cat_breakdown.png" width="500"></td>
    <td><img src="assets/geographical_results.png" width="500"></td>
  </tr>
  <tr>
    <td><img src="assets/cohort.png" width="500"></td>
    <td><img src="assets/rfm_segmentation.png" width="500"></td>
  </tr>
</table>

### Recommendations
* Profitability needs to be visiable. Revenue is strong, but profitability is unclear. The mismatch between Avg. Basket Size × Avg. Unit Price and AOV may indicate heavy dependance on discounts and/or bulk purchases.
* Bundling food (the top revenue driver) with supplements (highest average price) could further improve basket size and customer lifetime value.
* Expanding customer acquision in Florida and Texas and increasing promotions in California for further growth can be helpful to partialize the revenue sources.
* Loyalty incentives can be applied to top 20% customer base but more importantly, there is an opportunity to increase the value of mid-spending customers (largest portion of the customer base) through targeted repeat purchase campaigns. 
* Focus on converting Casual/Mid-Tier RFM segments into Loyals, the largest opportunity for long-term growth.
* Based on our model; we can deploy early churn trigger systems, that activates at 60 days of inactivity and rank those customers based on churn probability to prioritize.
* The model we built strongly suggests the company should also focus on frequency (repeat purchases) rather than monetary-value.


---

## Churn Prediction Model (Logistic Regression)

* **Target Definition:** Churn (y=1) is defined as no-activity for **90 consecutive days**.
* **Engineered Predictors (X):** `Frequency` (number of unique orders), `Monetary` (total spend), and `Customer Tenure` (days elapsed since their first-ever purchase profile).
* **Pre-processing Engine:** Heavy right-skewness within `Frequency` and `Monetary` was handled utilizing natural log transformations alongside standardized Z-score scaling. `Total Quantity` was kept out since it was highly correlated with `Monetary` (0.78 Pearson corr). `order_state` was also left out to keep the model about "customer relationship and behaviour" rather than demographical features.

### Model Performance

The trained Scikit-Learn Logistic Regression model yielded high diagnostic power on the unseen testing split:

* **ROC-AUC Score:** `0.9116`  
ROCAUC signals a very strong classification power.
* **Overall Classification Accuracy:** `86%`
* **Recall (Churn Catch Rate):** `74%`  
Recall is the most important metric here, it means we only catch 74% of the churners. Good but not enough, missed churners can be costly for the company.
* **Precision (Churn Identification):** `86%`  
Precision means "when the model says a customer will churn, it is right about 86% of the time.

### Confusion Matrix Breakdown
*	True Active correctly predicted (TN): **375** 

*	Active incorrectly flagged as churn (FP): **28**  

*	Churn correctly detected (TP): **168** 

*	Churn missed (FN): **58**

### Feature Importance Insights
* **Frequency ($\beta = -3.3867$):** The primary driver of retention. **More frequency = much less likely to churn.**
* **Tenure ($\beta = +2.2156$):** This is a counter-intuitive result, but at the same time, can be logical. **Longer the customer stays, slightly more likely to churn.**
* **Monetary ($\beta = +0.0675$):** This one is the weakest. It implies that spending alone is not a strong churn predictor; when a customer spends a lot, it doesn't necessarily mean loyalty. **Retention is behaviour-driven, not money-driven.**


## Some Other Technical Details (*For full scripts with explanatory notes, refer to relative files*)

### Data Cleaning with SQL and loading to Python.
Our primary problem was string columns in `order_state` and `order_city` columns in customers table. Luckily, we had "state region mapping" table for the states. We handled the problem with below query: 

```SQL
UPDATE dim_customers c
SET  order_state = m.state
FROM state_region_mapping m 
WHERE LOWER(TRIM(c.order_state)) = LOWER(TRIM(m.order_state));
```


`order_city` were easier to fix: 

```SQL
UPDATE dim_customers
SET order_city = INITCAP(TRIM(order_city));
```
We conducted a sanity-check on numerical columns to see if they correctly match. There were some impossible "minus" values but overall, there was no incorrect records.  
For the minus values, we just needed to get the absolute values of them. 

```SQL
SELECT *
FROM (
SELECT 
sales,
quantity,
unit_price,
(quantity * unit_price) AS calc_sales
FROM fact_sales
) AS sub
WHERE sales != calc_sales;


UPDATE fact_sales
SET sales = ABS(sales), quantity = ABS(quantity);
```

* **This is an important part:**   
The analysis was conducted based on the company's registered customers. No guest customer (null customer_id) were included. We dropped the small number of zero quantity and null invoice number records as well. 

```Python
fact_sales = fact_sales.dropna(subset=['customer_id'])
fact_sales = fact_sales.dropna(subset=['invoice_no'])
fact_sales = fact_sales[fact_sales['quantity'] > 0]
```

### Customer Lifetime Value Analysis 
* Calculating total spend per customer (CLV) and showing how CLV is distributed among the customers. 
* Sorting the values highest to lowest and computing cumulative total.
* Finally, calculating the percentages of both total spend and number of customers to plot them on a pareto chart.


### Month-Based Cohort Analysis
* Establishing an operational baseline of month-over-month (MoM) customer retention.
* Customers are grouped by their initial acquisition month (Cohort Month) (e.g. 2021-01) and tracked iteratively across month intervals via a custom index to map a retention matrix on a heatmap.

### RFM Segmentation
* Customers are scored quintile-by-quintile (1 to 5) across Recency, Frequency, and Monetary attributes. To eliminate data distribution bottlenecks caused by "one-and-done" e-commerce buyers, a consolidated scoring metric was implemented:

```Python
 # Best customers
    if score >= 14:
        return 'Champions'

    # Historically valuable but inactive
    elif r <= 2 and (f + m) >= 8:
        return 'High-Value Churn Risk'

    # Recent and frequent customers
    elif r >= 4 and (f + m) >= 6:
        return 'Loyal Customers'

    # Recent customers with little purchase history
    elif r >= 4:
        return 'New & Recent Customers'

    # Least engaged customers
    elif r == 1 and (f + m) <= 3:
        return 'Hibernating / Lost'

    # Everyone else
    else:
        return 'Casual / Mid-Tier'
```

---