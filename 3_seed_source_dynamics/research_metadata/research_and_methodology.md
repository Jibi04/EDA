

*Project Title:* Seed-Source Dynamics and Varietal Use Patterns During the Dry Season in Nigerian Agriculture

*Data Source:* Nigeria National Agricultural Sample Survey (NASS) 2023

---

## 1. Theme Text & Background Overview

Dry-season farming in Nigeria represents a critical adaptation to seasonal climatic constraints, requiring specialized management, irrigation, and distinct agricultural inputs compared to the main rainy season. While main-season cropping often relies heavily on recycled, farm-saved seeds, the minor (dry) season introduces unique demands for high-value or resilient planting materials.

This theme investigates **how agricultural households acquire planting inputs during the dry season**, mapping the distribution between commercial channels (seed companies, local markets) and non-commercial/informal channels (self-produced holdings, community exchanges, donations). By incorporating design-adjusted statistical testing and structured cross-tabulations, this framework evaluates how geographic location, sector dynamics, and manager characteristics shape input security.

---

## 2. Research Questions & Analytical Approach

### RQ1: Seed-Source Patterns (Descriptive Analysis)

* **Research Question:** How do seed acquisition patterns during the dry season vary across Nigeria's geopolitical zones and urban–rural sectors, and what proportion of reported seed use comes from commercial versus non-commercial sources?
* **Analytical Focus:** Computes design-weighted population proportions of seed acquisition channels. It establishes baseline descriptive statistics and provides the foundation for initial comparative visualizations.

### RQ2: Association and Design-Adjusted Chi-Square Testing

* **Research Question:** Is dry-season seed-source selection associated with geopolitical zone, urban–rural sector, and plot-manager sex?
* **Analytical Focus:** Moves beyond raw counts by applying design-adjusted tests of independence (such as the Rao-Scott chi-square test) to account for multi-stage survey stratification and clustering. Results include test statistics, p-values, and Cramér's V to measure the effect size/strength of association.

### RQ3: Varietal Use (Modern vs. Traditional Adoption)

* **Research Question:** What is the prevalence of modern versus traditional variety use during the dry season across different administrative zones and farm management types?
* **Analytical Focus:** Examines binary indicators of varietal adoption status (`s04_q03_ds_1` and `s04_q03_ds_2`) to understand technology adoption trends when rainfall is absent.



### Optional RQ4: Seasonal Comparison (Main vs. Dry Season)

* **Research Question:** How do reported seed-source patterns and modern-variety use differ between the main and dry agricultural seasons?
* **Analytical Focus:** Compares macro-level distributions between main-season datasets (`8_Seed_use_mainSeason`) and dry-season datasets (`13_Seed_use_drySeason`) to highlight seasonal shifts in input dependency.



---

## 3. Target Metadata & Feature Dictionary

To execute this framework, you will extract and merge variables from the following NASS 2023 microdata files using the household identifier (`hhid`) and roster keys:

### A. Dry-Season Seed Use & Varietal Data (`13_Seed_use_drySeason`)

* `s04_q03_ds_1`: Indicator for modern varieties used during the minor/dry season.


* `s04_q03_ds_2`: Indicator for traditional varieties used during the minor/dry season.


* `s04_q03a_ds_1`: Main source - Produced on holding.


* `s04_q03a_ds_2`: Main source - Obtained at exchanges within the community.


* `s04_q03a_ds_3`: Main source - Purchased from local market.


* `s04_q03a_ds_4`: Main source - Purchased from seed company.


* `s04_q03a_ds_5`: Main source - Received as a donation.


* `s04_q04a_ds`: Total quantity of seeds/seedlings planted.



### B. Administrative & Survey Design Context (`1_households`)

* `zone_id`: Geopolitical Zone classification.


* `state_id`: State-level identifier.


* `sector`: Urban vs. rural sector classification.


* `final_weight`: Household sampling weight required for design-unbiased population estimates.



### C. Plot & Manager Characteristics (`10_Plots_drySeason`)

* `s02_q04_ds`: Tenure modality of the dry-season plot.


* `s02_q03b_ds`: Sex of the plot manager.


* `s02_q03c_ds`: Age of the plot manager.



---

## 4. Expected Insights & Visualization Strategy

1. **Descriptive Stacked Bar Charts (RQ1):** Visualizing the percentage share of seed sources grouped by geopolitical zones (`zone_id`) will immediately show whether commercial seed penetration is concentrated in specific regions or universally constrained.


2. **Contingency Reporting & Effect Sizes (RQ2):** Rather than standard chi-square outputs, reporting Rao-Scott adjusted statistics alongside Cramér’s V will provide robust, defensible evidence on whether demographic factors like manager sex (`s02_q03b_ds`) or geographic sector (`sector`) genuinely drive input-sourcing behavior.


3. **Varietal Distribution Maps (RQ3):** Comparing binary adoption flags (`s04_q03_ds_1` vs `s04_q03_ds_2`) will clarify the footprint of modern agricultural science interventions during Nigeria's dry months.