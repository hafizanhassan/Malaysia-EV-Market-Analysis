# Mapping Malaysia's EV Transition & Automotive Market Share (2023–2026)

## Project Overview
An analysis of **3,347,379 vehicle registration records** (`2023-01-01` to `2026-11-30`) from Malaysia's Road Transport Department (JPJ) via [data.gov.my](https://data.gov.my). Using **MySQL** for data profiling, cleaning, and exploratory analysis alongside **Python (Pandas & Matplotlib)** for visualization, this project tracks Malaysia's shift toward electrified vehicles, brand competition, regional adoption gaps, and seasonal buying cycles.

## Business Questions
1. **EV & Hybrid Adoption:** How has market share shifted across Petrol, Hybrid, and EVs over time?
2. **Brand Dominance:** Which automakers lead the overall passenger car market versus the dedicated EV segment?
3. **Regional Adoption:** How do EV adoption rates vary across Malaysian states and federal territories?
4. **Seasonality:** Which calendar months experience the highest and lowest vehicle registration volumes?

---

## Tech Stack & Repository Structure
* **Database & SQL Analysis:** MySQL 8.0, DBeaver (`CASE WHEN`, CTEs, `LAG()`, `OVER (PARTITION BY ...)`)
* **Visualization:** Python (`pandas`, `matplotlib`) in Google Colab

```text
Malaysia-EV-Market-Analysis/
├── data/processed
│   ├── fuel_share_yearly.csv
│   ├── top_brands_comparison.csv
│   ├── state_ev_adoption.csv
│   └── monthly_seasonality.csv
├── charts/
│   ├── chart1_fuel_share_yearly.png
│   ├── chart2_top_brands.png
│   ├── chart3_ev_adoption_state.png
│   └── chart4_monthly_seasonality.png
├── python/
│   └── 05_malaysia_ev_visualizations.ipynb
├── sql/
│   ├── 01_combine_and_profile.sql
│   ├── 02_data_cleaning.sql
│   ├── 03_exploratory_analysis.sql
│   └── 04_chart_exports.sql
└── README.md
```

---

## Key Findings

### 1. Electrified Vehicles Reached 14.3% Market Share in 2026
![Malaysia New Car Market Share by Fuel Type](charts/chart1_fuel_share_yearly.png)
* **EV share nearly quintupled** from **1.60%** (13,301 units) in 2023 to **7.85%** (61,928 units) in Jan–Nov 2026.
* **EVs overtook Hybrids in 2025** (44,813 vs. 31,190), and both EVs and Hybrids overtook Diesel (36,904) in 2026.
* **Combined EV + Hybrid share** rose from **4.27%** in 2023 to **14.31%** in 2026—more than **1 in every 7** new vehicles registered.

---

### 2. Brand Dominance Flips Completely in the EV Segment
![Overall Market vs EV Market Share](charts/chart2_top_brands.png)
* **Overall Market (3.35M cars):** National automakers **Perodua (40.44%)** and **Proton (19.09%)** capture nearly 60% of total registrations, followed by **Toyota (14.78%)** and **Honda (8.77%)**.
* **EV Market (141.8K cars):** **Proton (27.21%)**, **BYD (25.51%)**, and **Tesla (13.49%)** control **66.21%** of all EV registrations. Perodua does not yet appear in the EV Top 10, giving Proton a substantial first-mover advantage among domestic brands.

---

### 3. Strong Regional Divide Between West Coast Hubs and East Malaysia
![EV Adoption Rate by State](charts/chart3_ev_adoption_state.png)
* Filtering strictly for **physical JPJ state offices** (470,114 rows, excluding the *Rakan Niaga* online dealership portal and W.P. Putrajaya with `n = 3`), EV adoption is highest in **Pulau Pinang (10.07%)**, **Selangor (8.87%)**, **W.P. Kuala Lumpur (8.41%)**, and **Melaka (8.02%)**.
* **East Coast & East Malaysia lag below 3%:** Kelantan (2.84%), Sabah (2.61%), Sarawak (2.59%), Terengganu (2.49%), and W.P. Labuan (0.65%).

---

### 4. Clear Year-End and Quarter-End Registration Peaks
![Average Monthly Car Registrations](charts/chart4_monthly_seasonality.png)
* Normalizing monthly totals by the number of available years (4 years for Jan–Nov; 3 years for Dec) shows **December (87,352 avg cars)** is the #1 peak month due to year-end dealership promotions, followed by **October (77,759)**, **August (77,270)**, and **March (74,995)**.

---

## Business Recommendations

1. **Prioritize Highway & Urban Charging Expansion Outside Klang Valley:** Charging network operators (e.g., Gentari, ChargEV, TNB Electron) should target high-volume states with low EV penetration—particularly **Johor (5.63%, 53.6K registrations)**, **Sarawak (2.59%, 42.1K)**, and **Sabah (2.61%, 41.8K)**—to unlock latent demand.
2. **Focus Dealer Inventory & Marketing Around Q4 & March:** Automakers and financing partners should front-load promotional campaigns and stock allocation ahead of **October–December** and **March**, which consistently outperform January (61.5K avg) by **22%–42%**.
3. **Defend Mass-Market Share with Entry-Level EVs:** With **14.3%** of buyers now choosing EVs or Hybrids and **BYD (1.08%)** already entering the overall Top 10 on EVs alone, mass-market incumbents must accelerate affordable sub-RM100k EV/hybrid models before switching behavior cements.

---

## Data Cleaning & Methodology Notes
* **Date Parsing:** Converted raw `VARCHAR` dates (`YYYY-MM-DD`) to `DATE` and extracted `reg_year` and `reg_month`.
* **Fuel & Body Standardization:** Consolidated 10 raw fuel labels into 5 groups (`Petrol`, `Diesel`, `Hybrid`, `Electric (EV)`, `Other`) and translated 5 Malay JPJ vehicle classifications (`motokar`, `jip`, `motokar_pelbagai_utiliti`, `pick_up`, `window_van`) into English categories.
* **Channel Separation:** Separated `Rakan Niaga` (85.96% of rows, online dealership portal) from physical state JPJ offices so state-level adoption rates reflect true regional registration patterns.
* **Partial-Year Caveat:** The 2026 dataset runs through `2026-11-30` (11 months), which is accounted for via percentage shares and year-normalized monthly averages.

