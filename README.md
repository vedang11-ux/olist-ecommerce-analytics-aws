# Olist E-Commerce Analytics on AWS

## Business Problem
Where does Olist's revenue come from, how are late deliveries related to review scores,
and which categories, sellers and states perform best?

## Pipeline
Kaggle CSV -> Python (cleaning) -> AWS S3 -> AWS RDS MySQL -> Power BI

## Tools
Python (pandas, boto3, SQLAlchemy), SQL (JOINs, CTEs, window functions), AWS S3, RDS, IAM, Power BI (DAX)

## Dataset
Brazilian E-Commerce Public Dataset by Olist:
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Key Findings (delivered orders)
- Revenue of 13,221,498 from 96,478 orders and 93,358 customers
- Top category: health_beauty, 9.3% of revenue
- Average review: 4.29 on time vs 2.27 late
- Orders delayed 8+ days average only 1.70
- Repeat customers: 3.0%

## Dashboard
![Overview](screenshots/page1_overview.png)
![Delivery](screenshots/page2_delivery.png)
![Sellers](screenshots/page3_sellers.png)

## Files
- Olist_AWS_Analytics.ipynb : cleaning, S3 upload, RDS load
- create_table.sql : analytics table
- queries.sql : 11 business queries
- outputs/ : query results
- powerbi/ : dashboard (.pbix and .pdf)

Note: AWS resources were deleted after the project to avoid cost.
