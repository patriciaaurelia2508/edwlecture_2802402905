# Data Warehouse Architecture & Analytics: Olist Brazilian E-Commerce

Final term project for **ISYS6932003 Enterprise Data Warehouse** (School of Information Systems, Business Analytics, BINUS University, 2026/2027 Odd).  
Patricia Aurelia - 2802402905.

The project builds an end-to-end data warehouse for an e-commerce retail marketplace (Case 1: Sales, Customers & Logistics) from the real, anonymized records of the **Olist Brazilian E-Commerce** public dataset (analytical prototype snapshot: **May 2018, 85 order items**). It goes from raw source files to a 3NF operational database (`Olist_OLTP`), an ETL load process, a Star Schema data warehouse (`Olist_DW`), two independent departmental OLAP cubes, and an interactive Microsoft Excel BI prototype with an Executive Dashboard.

**GitHub repository:** [https://github.com/patriciaaurelia2508/edwlecture_2802402905](https://github.com/patriciaaurelia2508/edwlecture_2802402905)

## Repository contents

| Path | Contents |
|---|---|
| `Technical Documentation Report_2802402905_Patricia Aurelia.pdf` | Technical report: Tasks 1 to 5, Executive Dashboard, strategic recommendations, references, and AI use declaration |
| `SQL Scripts File/Task 2.sql` | OLTP database `Olist_OLTP`: normalized 3NF schema with PK/FK constraints and sample records |
| `SQL Scripts File/SQLQuery2(Task 3).sql` | Data warehouse `Olist_DW`: Star Schema DDL (5 dimensions + 1 central fact table) and ETL population script |
| `SQL Scripts File/SQLQuery3 (Task 4).sql` | Analytical OLAP cube views (`vw_Cube1_Sales_Performance` and `vw_Cube2_Logistics_Operations`) |
| `Database Architecture Visuals/` | OLTP ERD (3NF) and Data Warehouse Star Schema diagrams as PNG |
| `Dataset/olist_real_dataset.zip` | Olist Brazilian E-Commerce source dataset archive |
| `Dashboard/BI Prototype File (Olist_OLAP_PivotTables_Dashboard).xlsx` | Excel BI prototype: both cube datasets (85 rows each), native PivotTables, and a 2×2 Executive Dashboard with 5 KPI cards |

## Dataset

The project uses the **Brazilian E-Commerce Public Dataset by Olist**, prepared by Olist and André Sionek on Kaggle. It covers customers, sellers, products, categories, payments, and delivery logistics from real anonymized orders in Brazil. All monetary values are in **Brazilian Real (BRL)**.

The prototype evaluates a curated operational snapshot from **May 2018** (`n = 85` order items across 5 product categories, 3 payment methods, and 5 interstate logistics routes; 17 units per category/route).

### Links

- Kaggle dataset page: [https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

> **Note:** If `olist_real_dataset.zip` is too large to upload directly via browser, download the raw CSV files from the Kaggle link above.

## How to run

### Requirements

- Microsoft SQL Server & **SQL Server Management Studio (SSMS)**
- **Microsoft Excel** (with native PivotTable / Power Pivot support)

### Steps

1. Clone the repository and open its root folder:

   ```bash
   git clone https://github.com/patriciaaurelia2508/edwlecture_2802402905.git
   cd edwlecture_2802402905
   ```

2. Open **SSMS** and run the SQL scripts in order:

   1. `SQL Scripts File/Task 2.sql`
   2. `SQL Scripts File/SQLQuery2(Task 3).sql`
   3. `SQL Scripts File/SQLQuery3 (Task 4).sql`

   | Script | Creates or fills |
   |---|---|
   | `Task 2.sql` | Database `Olist_OLTP` (3NF operational tables and sample records) |
   | `SQLQuery2(Task 3).sql` | Database `Olist_DW` (Star Schema dimensions, `Fact_Sales_Logistics`, and ETL load from `Olist_OLTP`) |
   | `SQLQuery3 (Task 4).sql` | OLAP views `vw_Cube1_Sales_Performance` and `vw_Cube2_Logistics_Operations` |

3. Verify the views in `Olist_DW`:

   ```sql
   SELECT * FROM vw_Cube1_Sales_Performance;
   SELECT * FROM vw_Cube2_Logistics_Operations;
   ```

### BI prototype and dashboard

- **Excel:** open `Dashboard/BI Prototype File (Olist_OLAP_PivotTables_Dashboard).xlsx`. The `Dashboard` sheet displays the 5 KPI cards and 4 OLAP visualizations (`2×2` grid). The supporting PivotTable sheets (`Sales Revenue Share`, `Total Freight Cost`, `Avg delivery lead time`) allow interactive slicing and dicing. After modifying `Data_Cube1_Sales` or `Data_Cube2_Logistics`, right-click any PivotTable and choose **Refresh**.

## Data warehouse design

- **Fact table & grain:** `Fact_Sales_Logistics` (one row per order item per order, `n = 85` in the May 2018 prototype sample).
- **Dimensions:** `DIM_DATE`, `DIM_CUSTOMER`, `DIM_PRODUCT`, `DIM_SELLER`, and `DIM_PAYMENT`, plus degenerate dimensions (`Order_ID`, `Order_Item_ID`, `Order_Status`, and `Delivery_Status_Flag`) inside the fact table.
- **Cubes:**
  - **Cube 1 — Commercial Sales Performance** (`vw_Cube1_Sales_Performance`): for Commercial, Merchandising, and Marketing teams.
  - **Cube 2 — Supply Chain & Logistics Operations** (`vw_Cube2_Logistics_Operations`): for Supply Chain, Logistics, and Seller Operations teams.

## Main findings (May 2018, n = 85)

- **Overall KPIs:** Total Sales Revenue reached **BRL 12,313.10** with **BRL 1,868.30** in freight cost (Gross Revenue **BRL 14,181.40**). On-Time Delivery Rate stood at **80.0%** (68 On-Time vs. 17 Late) with an average lead time of **7.0 days**.
- **Category revenue concentration:** Despite equal volume (17 units each), `furniture_decor` led with **BRL 5,098.30 (41.4%)**, more than double `computers_accessories` (BRL 2,533.00 / 20.6%) and nearly four times `sports_leisure` (BRL 1,275.00 / 10.4%).
- **High credit card reliance:** `credit_card` accounted for **BRL 8,505.10 (69.1%)** of sales revenue (51 units), compared to `boleto` (20.6%) and `voucher` (10.4%).
- **SLA anomaly (`RJ → MG`):** All 17 shipments from Rio de Janeiro to Minas Gerais arrived late (**100% Late**) with an average lead time of **13.0 days**—over three times slower than local `SP → SP` deliveries (**4.0 days**, 100% On-Time).
- **Cost anomaly (`MG → RS`):** The `MG → RS` corridor absorbed **BRL 727.60 (38.9%)** of total freight cost while accounting for only **20%** of shipment volume (17 of 85 units), though maintaining 100% On-Time delivery in 6.0 days.

The report explains each finding and the four strategic recommendations that follow from them.

## References

- Olist, & Sionek, A. (2018). *Brazilian E-Commerce Public Dataset by Olist*. Kaggle. [https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- Kimball, R., & Ross, M. (2013). *The Data Warehouse Toolkit: The Definitive Guide to Dimensional Modeling* (3rd ed.). John Wiley & Sons.
- Inmon, W. H. (2005). *Building the Data Warehouse* (4th ed.). John Wiley & Sons.

AI use for this project is declared in the last page of the report.
