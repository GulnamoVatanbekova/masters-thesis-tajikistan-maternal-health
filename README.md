# The Impact of Family Planning Programs on the Utilization of Maternal Healthcare Services in Tajikistan

Empirical econometric research project conducted at the **University of Passau** examining the impact of exposure to family planning messages on television on maternal and child healthcare utilization in Tajikistan.

The study uses pooled **2012 and 2017 Demographic and Health Survey (DHS)** data and applies an **Instrumental Variables (IV)** approach to address potential endogeneity in exposure to family planning messages. The analysis also investigates the potential mediating role of **women's empowerment**.

---

## Research Question

**What is the impact of exposure to family planning messages on television on the utilization of maternal and child healthcare services in Tajikistan?**

The study examines whether exposure to TV family planning messages is associated with improvements in:

* Timing of the first antenatal care (ANC) visit
* Number of ANC visits
* Early ANC attendance
* Four or more ANC visits
* Facility-based delivery
* Delivery with skilled assistance
* Maternal postnatal care (PNC)
* Child postnatal care (PNC)

The study also investigates whether **women's empowerment** acts as a mediator between exposure to family planning messages and maternal healthcare utilization.

---

# Data

The analysis uses two independent cross-sectional **Tajikistan Demographic and Health Survey (DHS)** datasets from **2012 and 2017**.

The two survey waves were appended to create a pooled cross-sectional dataset.

### Data Source

The original DHS datasets are **not included in this repository**. They can be obtained through the official DHS Program data archive by users with authorized access.

**Official source:**
[The DHS Program — Available Datasets](https://dhsprogram.com/data/available-datasets.cfm)

The repository contains the Stata code used to prepare and analyze the data. Users with authorized access to the relevant DHS datasets can use the code to reproduce the analysis.

---

# Research Design

The main explanatory variable is exposure to **family planning messages on television**.

The variable is a binary indicator:

* `0` = No exposure to family planning messages on TV
* `1` = Exposure to family planning messages on TV

The analysis controls for a common set of individual, household, and contextual characteristics as well as the survey year.

Because the DHS uses a complex multistage sampling design, the analysis accounts for:

* Sampling weights
* Primary Sampling Units (PSUs)
* Survey strata
* Differences between survey waves

The survey design was specified in **Stata 14** using `svyset`.

PSUs and strata were made unique across the two survey years before pooling the datasets to avoid identification conflicts between survey waves.

---

# Methodology

All empirical analysis was conducted using **Stata 14**.

The analysis consists of two main components:

1. Estimation of the effect of TV family planning message exposure on maternal and child healthcare outcomes using an **Instrumental Variables approach**
2. Mediation analysis examining the potential role of **women's empowerment**

Different econometric models were used depending on the type of outcome variable.

| Outcome Type | Baseline Model      | IV Model   |
| :----------- | :------------------ | :--------- |
| Continuous   | OLS                 | 2SLS       |
| Binary       | Logistic Regression | IV-Probit  |
| Count        | Poisson Regression  | IV-Poisson |

---

# 1. Baseline Models

Before applying the IV approach, non-IV models were estimated as a benchmark.

The basic specification is:

$$
Y_i = \beta_0 + \beta_1 TVFP_i + \beta_2 X_i + u_i
$$

where:

* $Y_i$ represents the maternal or child healthcare outcome
* $TVFP_i$ represents exposure to TV family planning messages
* $X_i$ represents the vector of control variables
* $\beta_1$ represents the estimated association between TV exposure and the outcome
* $u_i$ represents the error term

### Continuous Outcomes

For the continuous outcome measuring the timing of the first ANC visit, **Ordinary Least Squares (OLS)** was used.

The coefficient is interpreted in the original unit of the outcome.

### Binary Outcomes

For binary healthcare outcomes, **logistic regression** was used.

Results are presented using **Average Marginal Effects (AMEs)**, which can be interpreted as changes in the probability of the outcome when TV exposure changes from 0 to 1, holding other variables constant.

### Count Outcomes

The number of ANC visits was modeled using **Poisson regression**.

Because Poisson coefficients are expressed on the log-count scale, the results were transformed into percentage changes in the expected number of visits:

$$
100 \times [\exp(\beta_1)-1]
$$

The `nlcom` command in Stata was used to calculate the transformed estimates and corresponding standard errors and confidence intervals.

---

# 2. Instrumental Variables Approach

## Motivation

Exposure to family planning messages on television may be endogenous.

Healthcare-seeking behavior can be influenced by characteristics that are difficult to observe or measure, including:

* Health orientation
* Information-seeking behavior
* Social norms
* Local healthcare conditions
* Access to health information
* Other unobserved individual or community characteristics

In addition, self-reported exposure to television messages may be subject to measurement error.

To address potential endogeneity, an **Instrumental Variables (IV)** strategy was implemented.

The instruments were adopted from the approach used by:

> Habibov, N., & Zainiddinov, H. (2017). *Do family planning messages improve antenatal care utilization? Evidence from Tajikistan.* Sexual & Reproductive Healthcare, 13, 29–34.

---

## Instruments

Two instrumental variables were used.

### 1. Frequency of Television Viewing

A binary variable indicating whether a woman reported watching television at least once per week.

The underlying assumption is that women who watch television more frequently are more likely to encounter family planning messages broadcast through television.

### 2. Community-Level TV Family Planning Exposure

A continuous variable measuring the mean number of women in the community who reported exposure to family planning messages on television.

This instrument captures the community-level information environment surrounding family planning messages.

---

# Identification Assumptions

The validity of the IV strategy depends primarily on two assumptions.

## Relevance

The instruments must be sufficiently correlated with exposure to family planning messages on television.

More frequent television viewing is expected to increase the probability of encountering family planning messages.

Similarly, higher community-level exposure is expected to reflect greater availability of family planning information within the local information environment.

## Exclusion Restriction

Conditional on the included covariates, the instruments should affect maternal and child healthcare utilization through exposure to the family planning messages rather than through an independent direct pathway.

For example, simply watching television at least once per week should not directly change ANC utilization unless the individual is exposed to relevant information through the family planning messages.

---

# Two-Stage Least Squares (2SLS)

For the continuous outcome, a survey-adjusted **Two-Stage Least Squares (2SLS)** model was used.

### First Stage

The first stage estimates the relationship between TV family planning exposure and the two instruments:

$$
TVFP_i =
\delta_0 +
\delta_1 TVFreq_i +
\delta_2 CommunityTVFP_i +
\delta_3 X_i +
\epsilon_i
$$

where:

* `TVFreq` = frequency of watching television
* `CommunityTVFP` = community-level exposure to TV family planning messages
* $X_i$ = control variables
* $\epsilon_i$ = first-stage error term

### Second Stage

The second stage estimates the healthcare outcome using the predicted values from the first stage:

$$
Y_i =
\beta_0 +
\beta_1 \widehat{TVFP}_i +
\beta_2 X_i +
u_i
$$

The coefficient of interest represents the estimated effect of TV family planning message exposure on the outcome under the IV assumptions.

---

# IV-Probit

For binary outcomes, **survey-adjusted IV-Probit** models were estimated.

The resulting estimates were converted into **Average Partial Effects (APEs)** to make the results interpretable as changes in the probability of the outcome when TV exposure changes from 0 to 1.

The main binary outcomes include:

* Early ANC
* Four or more ANC visits
* Early maternal PNC

---

# IV-Poisson

For the count outcome, the number of ANC visits, an **IV-Poisson** model was estimated.

The model uses sampling weights and PSU clustering.

A survey-adjusted `svy:` specification was not available for the IV-Poisson estimation in Stata, so the model was estimated using an alternative specification incorporating the relevant survey weighting and clustering structure.

The coefficient was transformed into a percentage change in the expected number of ANC visits.

---

# Instrument Diagnostics

Instrument relevance and validity were assessed using several diagnostic procedures.

## First-Stage Relevance

Survey-adjusted **Adjusted Wald F-statistics** were used to assess whether the instruments were sufficiently correlated with the endogenous TV exposure variable.

Across the estimated models, the instruments showed strong relevance, providing no indication of a weak-instrument problem.

## Overidentification Tests

Instrument validity was assessed using overidentification tests where supported by the estimation framework.

The following tests were used:

* **Hansen J test** for continuous and binary outcome specifications
* **Sargan/Basmann overidentification test** for the count outcome specification

The tests consistently produced high p-values, meaning that the null hypothesis of valid overidentifying restrictions was not rejected.

Because Stata does not provide all IV diagnostics directly within the complex survey framework, additional IV specifications were used for the diagnostic tests.

---

# 3. Mediation Analysis

The second component of the analysis examines whether **women's empowerment** mediates the relationship between exposure to TV family planning messages and healthcare utilization.

The mediation analysis follows the traditional framework proposed by **Baron and Kenny (1986)** and the simultaneous estimation approach described by **Iacobucci et al. (2007)** using **Generalized Structural Equation Models (GSEM)**.

---

## Mediation Framework

The model contains three main components:

* **X:** Exposure to family planning messages on television
* **M:** Women's empowerment index
* **Y:** Maternal or child healthcare outcome

The analysis estimates several pathways.

### Path A

Effect of TV family planning message exposure on women's empowerment.

### Path B

Effect of women's empowerment on the healthcare outcome, controlling for TV exposure.

### Direct Effect

Effect of TV family planning message exposure on the healthcare outcome while controlling for the mediator.

### Indirect Effect

The effect transmitted through women's empowerment:

$$
Indirect\ Effect = a \times b
$$

### Total Effect

The overall effect combining the direct and indirect pathways:

$$
Total\ Effect = Direct\ Effect + Indirect\ Effect
$$

---

# Mediation Models

Because women's empowerment is an ordinal categorical variable, an **ordered probit model** was used for the mediator equation.

The outcome model was selected according to the type of healthcare outcome.

| Outcome                    | Model               |
| :------------------------- | :------------------ |
| Timing of first ANC        | OLS                 |
| Number of ANC visits       | Poisson             |
| Binary healthcare outcomes | Logistic Regression |

For count outcomes, results were transformed into **Incidence Rate Ratios (IRRs)**.

For binary outcomes, results were transformed into **Odds Ratios (ORs)**.

---

# Key Results

## Antenatal Care

The IV estimates indicate that exposure to TV family planning messages is associated with improved antenatal care utilization.

### Timing of First ANC Visit

The IV estimate indicates that women exposed to TV family planning messages attended their first ANC visit approximately **0.339 months earlier**, equivalent to approximately **10 days earlier**, holding other factors constant.

The estimate is statistically significant at the 1% level.

### Number of ANC Visits

The IV-Poisson model indicates that exposure to TV family planning messages is associated with approximately a **22% increase in the expected number of ANC visits**.

This effect is statistically significant at the 1% level.

The estimated effect is larger than the corresponding baseline Poisson estimate of approximately 9%.

### Early ANC

The IV-Probit model estimates an approximately **5.16 percentage-point increase** in the probability of early ANC attendance.

The estimate is statistically significant at the 10% level.

### Four or More ANC Visits

Exposure to TV family planning messages is associated with an approximately **5.96 percentage-point increase** in the probability of having four or more ANC visits.

The estimate is statistically significant at the 10% level.

---

# Baseline vs. IV Results

The results demonstrate how accounting for potential endogeneity changes the estimated relationship.

| Outcome              | Baseline Estimate |                   IV Estimate |
| :------------------- | ----------------: | ----------------------------: |
| Timing of first ANC  |     −0.206 months |             **−0.339 months** |
| Number of ANC visits |             +9.0% |                    **+22.0%** |
| Early ANC            |           +7.5 pp |                  **+5.16 pp** |
| 4+ ANC visits        |           +7.2 pp |                  **+5.96 pp** |
| Early maternal PNC   |           +2.9 pp | Not statistically significant |

*pp = percentage points.*

The direction of the estimated effects remains generally positive for ANC utilization, although the magnitude and statistical significance change after accounting for potential endogeneity.

---

# Postnatal Care

The IV analysis does not find statistically significant evidence of an effect of TV family planning message exposure on early maternal postnatal care.

This differs from some of the baseline logistic regression results, where TV exposure was positively associated with early PNC.

---

# Mediation Results

The mediation analysis provides evidence of a statistically significant but relatively small pathway through women's empowerment.

### Number of ANC Visits

The total effect corresponds to an IRR of approximately **1.085**, while the indirect effect through women's empowerment corresponds to an IRR of approximately **1.002**.

Approximately **2.7% of the total effect** is mediated through women's empowerment.

### Child Postnatal Care

The indirect pathway through women's empowerment corresponds to an approximately **1.7% increase in the odds** of child postnatal care.

The indirect effect is statistically significant.

### Early Maternal Postnatal Care

The indirect pathway through women's empowerment corresponds to an approximately **0.8% increase in the odds** of early maternal postnatal care.

The indirect effect is statistically significant at the 10% level.

---

# Interpretation of IV and Mediation Results

The IV estimates and mediation estimates should not be interpreted as directly equivalent.

The IV framework identifies a **Local Average Treatment Effect (LATE)** under the relevant instrumental-variable assumptions.

The mediation analysis estimates effects within an **Average Treatment Effect (ATE)** framework.

Therefore, differences between the two approaches are expected and the estimates should not be treated as interchangeable.

Nevertheless, the two approaches show broadly consistent patterns for several outcomes, particularly:

* Four or more ANC visits
* Early maternal postnatal care

---

# Main Findings

The main findings of the analysis are:

1. **Exposure to TV family planning messages is associated with improved antenatal care utilization.**

2. The IV results suggest that exposed women attend their first ANC visit approximately **10 days earlier**.

3. Exposure is associated with approximately **22% more ANC visits** in the IV-Poisson specification.

4. Exposure is associated with approximately **5.16 percentage points higher early ANC attendance**.

5. Exposure is associated with approximately **5.96 percentage points higher probability of having four or more ANC visits**.

6. The IV results generally remain consistent in direction with the baseline models, although the magnitude and statistical significance change after accounting for potential endogeneity.

7. **Women's empowerment provides a statistically significant but relatively small mediation pathway** for several healthcare outcomes.

8. The results highlight the potential role of mass-media family planning programs in influencing maternal healthcare utilization.

---

# Repository Structure

```text
family-planning-maternal-health-tajikistan/
│
├── README.md
│
└── do_files/
    └── thesis_analysis.do
```

The Stata code contains the empirical workflow used in the research.

### Stata Code Includes

* Data preparation
* Variable generation
* Variable recoding and labeling
* Pooling of 2012 and 2017 DHS datasets
* Survey design specification
* Sampling weight preparation
* Baseline OLS models
* Logistic regression
* Poisson regression
* 2SLS estimation
* IV-Probit estimation
* IV-Poisson estimation
* First-stage diagnostics
* Overidentification tests
* Marginal effects
* Percentage-change calculations
* Mediation analysis
* GSEM estimation
* Direct, indirect, and total effects

---

# Reproducibility

The repository is intended to document the empirical workflow and make the analysis reproducible for researchers with authorized access to the underlying DHS datasets.

### To reproduce the analysis:

1. Obtain authorized access to the relevant **Tajikistan DHS 2012 and 2017 datasets**.
2. Download the required survey files from the official DHS Program.
3. Place the relevant data files in the directory specified in the Stata code.
4. Update the file paths in the `.do` file if necessary.
5. Run the Stata `.do` file.

The original DHS datasets are **not redistributed in this repository**.

---

# Data Access

The DHS datasets can be obtained through the official DHS Program data archive:

**[The DHS Program — Available Datasets](https://dhsprogram.com/data/available-datasets.cfm)**

Users should follow the DHS Program's data access and usage requirements.

---

# Software

The analysis was conducted using:

* **Stata 14**

---

# Methods & Skills

### Econometrics

* Instrumental Variables
* Two-Stage Least Squares (2SLS)
* IV-Probit
* IV-Poisson
* Ordinary Least Squares
* Logistic Regression
* Poisson Regression
* Generalized Structural Equation Models (GSEM)

### Research Methods

* Causal Inference
* Mediation Analysis
* Survey-Weighted Estimation
* Empirical Research
* Regression Analysis
* Hypothesis Testing
* Instrument Diagnostics

### Data Analysis

* Data Cleaning
* Data Preparation
* Variable Construction
* Survey Data Management
* Merging and Appending Datasets
* Statistical Modeling
* Interpretation of Regression Results

---

# Academic Reference

The instrumental-variable strategy builds on the approach developed by:

Habibov, N., & Zainiddinov, H. (2017). Do family planning messages improve antenatal care utilization? Evidence from Tajikistan. *Sexual & Reproductive Healthcare, 13*, 29–34. https://doi.org/10.1016/j.srhc.2017.05.005

---

# Academic Context

**Master's Thesis**
**University of Passau**

**Title:**
*The Impact of Family Planning Programs on the Utilization of Maternal Healthcare Services in Tajikistan*

**Software:** Stata 14

**Data:** Tajikistan Demographic and Health Surveys, 2012 and 2017

---

# Disclaimer

This repository is intended for **academic and portfolio purposes**.

The original DHS datasets are not included or redistributed. Access to the data must be obtained directly through the official DHS Program in accordance with its data access and usage requirements.

The repository contains the author's Stata code and documentation of the empirical methodology used in the research.

---

# Author
Gulnamo Vatanbekova