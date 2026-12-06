import pandas as pd
import numpy as np

# 1. Load Raw Dataset
raw_path = "../data/raw_purchase_orders.csv"
df = pd.read_csv(raw_path)
print(f"Initial Row Count: {len(df)}")

# 2. Remove Duplicate Rows
duplicates_count = df.duplicated(subset=["Order_ID"]).sum()
df = df.drop_duplicates(subset=["Order_ID"]).copy()
print(f"Duplicates Removed: {duplicates_count}")

# 3. Standardize Text & Dates
df["Supplier_Name"] = df["Supplier_Name"].str.strip().str.title()
df["Order_Date"] = pd.to_datetime(df["Order_Date"])
df["Expected_Delivery_Date"] = pd.to_datetime(df["Expected_Delivery_Date"])
df["Actual_Delivery_Date"] = pd.to_datetime(df["Actual_Delivery_Date"], errors="coerce")

# 4. Handle Test Cases & Calculate Delivery Metrics
# Case A: Missing Actual Delivery Date -> Pending / In-Transit
df["Delivery_Status"] = np.where(df["Actual_Delivery_Date"].isna(), "Pending", "Delivered")

# Calculate Variance (Positive = Late, Negative = Early, 0 = Exact)
df["Delay_Days_Raw"] = (df["Actual_Delivery_Date"] - df["Expected_Delivery_Date"]).dt.days
# For SLA delay penalty, early deliveries have 0 delay days
df["Late_Days"] = np.where(df["Delay_Days_Raw"] > 0, df["Delay_Days_Raw"], 0)

# Case B: On-Time Flag (Early or Exact date counts as On-Time; Pending is NaN/False)
df["Is_On_Time"] = np.where(
    df["Delivery_Status"] == "Pending", 
    np.nan, 
    np.where(df["Delay_Days_Raw"] <= 0, 1, 0)
)

# Case C: Partial Shipments -> In-Full Flag
df["Fill_Rate_Pct"] = round((df["Delivered_Qty"] / df["Ordered_Qty"]) * 100, 2)
df["Is_In_Full"] = np.where(
    df["Delivery_Status"] == "Pending",
    np.nan,
    np.where(df["Delivered_Qty"] >= df["Ordered_Qty"], 1, 0)
)

# OTIF (On-Time In-Full) Flag
df["Is_OTIF"] = np.where(
    df["Delivery_Status"] == "Pending",
    np.nan,
    np.where((df["Is_On_Time"] == 1) & (df["Is_In_Full"] == 1), 1, 0)
)

# Shipment Category for Dashboard Breakdown
def classify_shipment(row):
    if row["Delivery_Status"] == "Pending":
        return "Pending / In-Transit"
    elif row["Is_OTIF"] == 1:
        return "OTIF (On-Time & In-Full)"
    elif row["Is_On_Time"] == 1 and row["Is_In_Full"] == 0:
        return "On-Time but Partial"
    elif row["Is_On_Time"] == 0 and row["Is_In_Full"] == 1:
        return "Late but In-Full"
    else:
        return "Late & Partial"

df["Shipment_Category"] = df.apply(classify_shipment, axis=1)

# 5. Export Cleaned Data
cleaned_path = "../data/cleaned_supplier_data.csv"
df.to_csv(cleaned_path, index=False)
print(f"Cleaned Data Saved to {cleaned_path} | Final Rows: {len(df)}")

# 6. Verification Check for Top 5 Suppliers
delivered_df = df[df["Delivery_Status"] == "Delivered"]
scorecard = delivered_df.groupby(["Supplier_ID", "Supplier_Name"]).agg(
    Total_Delivered_Orders=("Order_ID", "count"),
    On_Time_Rate=("Is_On_Time", lambda x: round(x.mean() * 100, 2)),
    In_Full_Rate=("Is_In_Full", lambda x: round(x.mean() * 100, 2)),
    OTIF_Rate=("Is_OTIF", lambda x: round(x.mean() * 100, 2)),
    Avg_Late_Days=("Late_Days", lambda x: round(x.mean(), 2))
).reset_index()

scorecard["Composite_Score"] = round(0.6 * scorecard["OTIF_Rate"] + 0.4 * scorecard["On_Time_Rate"], 2)
scorecard = scorecard.sort_values(by="Composite_Score", ascending=False)
print("\n--- SUPPLIER SCORECARD VERIFICATION ---")
print(scorecard.to_string(index=False))
