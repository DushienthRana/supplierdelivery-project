# Power BI Dashboard Build Guide (`Supplier_Delivery_Dashboard.pbix`)

1. **Get Data:** Open Power BI Desktop -> Get Data -> Text/CSV -> Load `data/cleaned_supplier_data.csv` (or connect to Oracle DB `vw_supplier_scorecard`).
2. **Create DAX Measures:**
   * `Total Orders = COUNT('cleaned_supplier_data'[Order_ID])`
   * `Delivered Orders = CALCULATE([Total Orders], 'cleaned_supplier_data'[Delivery_Status] = "Delivered")`
   * `On-Time Rate % = DIVIDE(SUM('cleaned_supplier_data'[Is_On_Time]), [Delivered Orders], 0) * 100`
   * `In-Full Rate % = DIVIDE(SUM('cleaned_supplier_data'[Is_In_Full]), [Delivered Orders], 0) * 100`
   * `OTIF Rate % = DIVIDE(SUM('cleaned_supplier_data'[Is_OTIF]), [Delivered Orders], 0) * 100`
   * `Avg Late Days = AVERAGE('cleaned_supplier_data'[Late_Days])`
   * `Supplier Score = (0.60 * [OTIF Rate %]) + (0.40 * [On-Time Rate %])`
3. **Add Visuals:**
   * **Top Row:** 5 KPI Cards (`Total Orders`, `OTIF Rate %`, `On-Time Rate %`, `In-Full Rate %`, `Avg Late Days`).
   * **Left Chart:** Clustered Bar Chart — `Supplier_Name` vs `Supplier Score` & `OTIF Rate %` (sorted descending).
   * **Right Chart:** Line & Stacked Column Chart — `Order_Date (Month)` vs `OTIF Rate %` and `Avg Late Days`.
   * **Bottom Visual:** Matrix Table showing Supplier Ranking, Tier, City, Spend (INR), and Shipment Category breakdown.
   * **Slicers:** `Supplier_Name`, `Tier`, `City`, and `Delivery_Status`.
4. **Save:** Save the file inside `powerbi/Supplier_Delivery_Dashboard.pbix`.
