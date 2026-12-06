# Supplier Delivery Performance Dashboard (Project No. 26)

## 1. Problem Statement
In supply chain operations, late deliveries and partial shipments directly disrupt production schedules and increase inventory carrying costs. This project builds an end-to-end data analytics solution using **Python**, **Oracle SQL**, and **Power BI** to evaluate supplier reliability, track **On-Time In-Full (OTIF)** performance, and rank suppliers using a standardized composite scorecard.

---

## 2. KPI Definitions & Ranking Formula
* **On-Time Delivery (OTD) %:** Percentage of delivered orders arriving on or before `Expected_Delivery_Date` (early deliveries count as on-time).
* **In-Full Delivery %:** Percentage of delivered orders where `Delivered_Qty >= Ordered_Qty`.
* **OTIF (On-Time In-Full) %:** Percentage of delivered orders that are **both** On-Time and In-Full.
* **Average Delay (Days):** Mean number of days late across delivered orders (early/on-time orders = `0` delay days).
* **Supplier Composite Score (0–100):**
  $$\text{Composite Score} = (0.60 \times \text{OTIF Rate \%}) + (0.40 \times \text{On-Time Rate \%})$$

---

## 3. Repository Structure
```text
supplierdelivery-project/
├── data/
│   ├── raw_purchase_orders.csv        # Raw PO dataset with edge cases
│   └── cleaned_supplier_data.csv      # Cleaned & KPI-enriched dataset
├── python/
│   └── data_cleaning.py               # Python cleaning, test-case handling & verification script
├── sql/
│   ├── 01_ddl.sql                     # Oracle SQL Star-Schema tables & indexes
│   ├── 02_queries.sql                 # KPI & Supplier Ranking queries
│   └── 03_views.sql                   # Power BI integration view
├── powerbi/
│   └── POWERBI_SETUP_GUIDE.md         # DAX formulas & dashboard layout steps (.pbix)
├── docs/
│   ├── ER_Star_Schema.md              # Star-Schema architecture diagram
│   └── Data_Quality_Report.md         # Data cleaning & manual verification audit
└── README.md                          # Project documentation
```

---

## 4. How to Run This Project
1. **Python Cleaning:**
   ```bash
   cd python
   python data_cleaning.py
   ```
2. **Oracle SQL Execution:**
   * Run `sql/01_ddl.sql` to create `dim_supplier`, `dim_date`, and `fact_purchase_orders`.
   * Load `data/cleaned_supplier_data.csv` into the tables and execute `sql/02_queries.sql` & `sql/03_views.sql`.
3. **Power BI Dashboard:**
   * Follow `powerbi/POWERBI_SETUP_GUIDE.md` to connect `cleaned_supplier_data.csv` or the Oracle view and save `Supplier_Delivery_Dashboard.pbix`.
