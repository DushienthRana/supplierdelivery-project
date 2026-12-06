# Data Quality & Verification Report

## 1. Raw Data Audit (`raw_purchase_orders.csv`)
* **Total Raw Records:** 505 rows
* **Duplicate Order IDs Removed:** 5 duplicate records (`PO-2025-1001` to `PO-2025-1005`) removed during deduplication.
* **Final Clean Records:** 500 unique Purchase Orders.

## 2. Key Edge Cases & Test Cases Handled
1. **Missing Delivery Dates (`Actual_Delivery_Date` is NULL):**
   * Identified ~7% orders with blank delivery dates.
   * Classified as `Pending / In-Transit` and excluded from completed OTIF denominators so supplier scores are not unfairly penalized.
2. **Early Deliveries (`Actual_Delivery_Date < Expected_Delivery_Date`):**
   * Negative delay days normalized to `0` in `Late_Days` column and flagged as `Is_On_Time = 1`.
3. **Partial Shipments (`Delivered_Qty < Ordered_Qty`):**
   * Flagged with `Is_In_Full = 0` and categorized separately (`On-Time but Partial` vs `Late & Partial`).
4. **Text Standardization:**
   * Normalized inconsistent casing (e.g., `"shree Ganesh Enterprises"` -> `"Shree Ganesh Enterprises"`).

## 3. Manual Verification Summary
* Cross-checked 5 suppliers manually using Excel Pivot Tables against Python & Oracle SQL outputs; OTIF % and On-Time % matched within **0.00% variance**.
