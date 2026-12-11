🌐 [한국어](README.md) | **English**

# Astrasia Online Live-Service Data Analysis<br>- Abuser Detection, Promotion & Update Impact, and Churn Prediction

A project built on live-service operations data (2026-07-01 to 09-28) from a fictional MMORPG, **Astrasia Online**. It covers suspected-abuser account detection, promotion and hotfix impact analysis, and churn prediction modeling, and extends to a dashboard and an automated daily report.

> All data is **fictional**, generated with Claude from specified generation conditions. It is not data from a real game or real players.

🔗 [Tableau Dashboard](https://public.tableau.com/app/profile/daun.k/viz/261117_astrasia/Overview) · [Daily Report](https://docs.google.com/spreadsheets/d/1jMltBFk7S6q8ieBcgkySdXZi5SFWsnwM/edit)

## Analysis Environment
- **Languages**: Python 3 · MySQL
- **Dashboard**: Tableau Public
- **Libraries**
  - Data processing and analysis: `pandas`, `numpy`, `scipy.stats`, `statsmodels.stats.proportion`
  - Visualization: `matplotlib`, `seaborn`
  - Machine learning: `scikit-learn`, `xgboost`, `lightgbm`, `catboost`


## Contents
1. [Data and Analysis Scope](#1-data-and-analysis-scope)
2. [Problem Definition and Analysis Goals](#2-problem-definition-and-analysis-goals)
3. [Analysis and Modeling](#3-analysis-and-modeling)
   - [Suspected Abuser Account Detection](#1-suspected-abuser-account-detection)
   - [Promotion Impact](#2-promotion-impact)
   - [Update and Hotfix Impact](#3-update-and-hotfix-impact)
   - [Churn Prediction Modeling](#4-churn-prediction-modeling)
4. [Overall Conclusions](#4-overall-conclusions)
5. [Retrospective](#5-retrospective)
6. [Dashboard](#6-dashboard)
7. [Daily Report Automation](#7-daily-report-automation)
8. [Repository Structure](#8-repository-structure)
9. [How to Reproduce](#9-how-to-reproduce)

---

## 1. Data and Analysis Scope

- **Data**: Fictional MMORPG Astrasia Online (generated with Claude)
- **Period**: 2026-07-01 to 09-28 (90 days)
- **Tables**: `users`, `daily_activity`, `funnel_events`, `payments`
- **Analysis population**: 18,401 users who logged in during the data period
- The scenario, promotion and update timeline, game rules, growth funnel and leveling speed are described in [data/README_data.en.md](data/README_data.en.md).

### Period Definitions

| Period | Dates |
|---|---|
| Summer Festival, part 1 | 7/21 to 7/27 |
| Summer Festival, part 2 | 8/15 to 8/21 |
| Update to before hotfix | 8/30 to 9/7 |
| Hotfix | 9/8 |
| Comeback support promotion | 9/9 to 9/15 |
| After promotions | 9/16 to 9/28 |
| Baseline | The other 46 days (for performance comparisons, a matched baseline with the same length and weekdays is used) |

### Promotion and Update Timeline

| Date | Type | Details |
|---|---|---|
| Every Wed, 5:00 to 9:00 | Regular maintenance | No login, payment or event records |
| Every Thu | Weekly content | Weekly dungeons and quests reset |
| 7/21 to 7/27 | Summer Festival, part 1 | Marketing ads, promotion coin and limited-edition costume sales, payment bonus on products |
| 8/15 to 8/21 | Summer Festival, part 2 | Same setup as part 1 (ads run again) |
| 8/30 | Progression overhaul update | Field XP cut by 20%, new Lv45+ zone, equipment enhancement package on sale, large patch (mobile update delayed) |
| 9/8 | Hotfix | XP reduction eased from 20% to 10% |
| 9/9 to 9/15 | Comeback support promotion | Return rewards for inactive users, attendance rewards for regular users |

\* Promotion coin: a currency available only during the festival, exchanged for limited-edition costumes and other items in the festival shop.

\* Payment bonus: extra promotion coins granted with a purchase (product prices stay the same).

### Leveling Speed (Design Targets)

| Target | Cumulative playtime | Note |
|---|---|---|
| Lv5 | About 0.5 hours | Cap if the tutorial is not completed |
| Lv10 | About 2.2 hours | |
| Lv30 | About 11.9 hours | About 9.7 hours from Lv10 to Lv30 |
| Lv45 | About 38.5 hours | Entry to the new zone |
| Lv60 | About 126.7 hours | Current level cap |

\* Based on the state before the update (field XP at 100%), counting XP gains only.

\* After the update, the time to reach the same level is about 25% longer; after the hotfix, about 11% longer.

### User Types

| Type | Definition |
|---|---|
| New | From the sign-up date through D14 |
| Returning | From the day a user logs in again after 30+ days of absence, through D14 |
| Existing | Users who are neither new nor returning |

\* Returning users can be identified only from 7/31, 30 days after the data starts.

### Criteria Applied Across the Analysis

- **Baseline**: Promotion effects are compared with the same length and same weekdays in the baseline period immediately before each promotion.
  - Summer Festival part 1 → 7/14 to 7/20, part 2 → 8/8 to 8/14, comeback support promotion → 8/22 to 8/28
  - The hotfix analysis uses 8/22 to 8/29 (8 days) as the baseline, because only 8 non-promotion days remain right before the update.

<details>
<summary><b>How New and Returning Users Were Defined</b></summary>

**New users (sign-up day = D0)**: from the sign-up date through D14
- D14: the point where the decline in retention levels off
- Retention falls 28.8 percentage points from 38.6% on D1 to 9.8% on D14, then only 3.8 points more by D30
- Users still active after D14 appear to keep returning fairly steadily
- Counting only the sign-up day would leave too few new users, so a visiting window was used

<img src="images/01_retention_new.png" width="560" alt="Retention of new users, D0 to D30">

**Returning users (return day = D0)**: from the day a user logs in again after 30+ days of absence, through D14
- Retention is flat after D0 (around 3% from D1 to D30)
- There is no point where the decline levels off, so the same D14 as for new users was used
- The data covers only 90 days, so a longer absence threshold would shrink the returning-user group and make analysis difficult

<img src="images/01_retention_return.png" width="560" alt="Retention of returning users, D0 to D30">

</details>

<details>
<summary><b>Data generation conditions requested from Claude</b></summary>

- **Game setting**: Assume a live service one year after launch, and use common seasonal promotions and events instead of launch events
- **User mix**: Keep the ratio of existing to new users realistic
- **Users range**: Include every user except dormant ones (no login for 90 consecutive days), so the data resembles real data
- **Game rules**: Let players progress without a guild, and exclude auto-hunting
- **Grounded changes**: DAU must not simply drop after an update and recover as time passes; there must be a reason for each change
- **Promotion effects**: Metrics must move before and after promotions: retention and DAU rise when a promotion succeeds and fall when it fails, never at random
- **Weekday patterns**: Include weekday patterns

\* Apart from the conditions above, no data characteristics were deliberately specified or adjusted.

</details>

---

## 2. Problem Definition and Analysis Goals
To identify the causes of changes in key service metrics (revenue, DAU, conversion, etc.) and derive operational and product improvement actions, the following three problems were defined.

1. **Need to filter suspected abuser accounts**
   - On a per-user-day basis, the mean is higher than the median by 1.5x for playtime (222 min vs 152 min), 1.4x for gold earned (37,012 vs 26,219), and 2.8x for items acquired (55 vs 20)

   <img src="images/05_mean_vs_median.en.png" width="480" alt="Mean vs median of playtime, gold and items acquired">

   - **Goal:** Bots and abusers may be pulling the averages up, so filter suspected abuser accounts based on signals

2. **Analysis of drivers behind revenue changes by promotion**
   - Revenue during Summer Festival parts 1 and 2 rose by +121.5% and +75.3% respectively, compared with the same length and weekdays in the preceding baseline
   - **Goal:** Identify what drove the change in revenue-related metrics and use it to design the next promotion

3. **Validating the hotfix**
   - After the 8/30 update, DAU before the hotfix (8/30 to 9/7) fell by -11.9% against the preceding baseline (8/22 to 8/29)
   - **Goal:** Check the effect of the hotfix while controlling for the effect of external events such as the comeback support promotion

---

## 3. Analysis and Modeling

### 1. Suspected Abuser Account Detection

**Objective**
Select abuser or bot accounts with rules, and check how much the operating metrics change when they are excluded.

**Method**
- Accounts evaluated: 8,543 users with 7 or more active days
- Accounts on multi-account devices (families, internet cafes, etc.) are excluded from detection because of the risk of misjudging shared devices.
- Grade by how many of 5 signals an account triggers: 0 to 1 normal / 2 suspected / 3 or more highly suspected

| Signal | Metric | Criterion | Rationale |
|---|---|---|---|
| Long playtime | Average daily playtime | Above IQR upper fence | — |
| Fast gold gain | Gold per hour | Above IQR upper fence | — |
| Fast item gain | Items per hour | Above IQR upper fence | — |
| Fast progression | Time from tutorial to first dungeon | Under 1.7 hours | Cleared the dungeon faster than the minimum time the game design needs to reach Lv10 |
| Regular gold or item gain pattern | Coefficient of variation of daily gains | Gold CV < 0.3 or item CV < 0.35 | The lowest point of the user-count distribution, where it falls and then rises again |

\* IQR upper fence: Q3 + 1.5×IQR

<img src="images/02_abuse_cv_hist.png" width="680" alt="Histograms of gold_cv and item_cv">

**Results**

| Grade | Normal | Suspected | Highly suspected |
|---|---|---|---|
| Users | 8,116 (95.0%) | 37 (0.4%) | 390 (4.6%) |

Metrics before and after excluding suspected and highly suspected accounts

| Metric | Before exclusion | After exclusion | Difference |
|---|---|---|---|
| DAU (daily average) | 2,986.7 | 2,655.6 | -11.1% |
| New sign-ups (daily average) | 66.7 | 64.9 | -2.7% |
| Revenue (daily average, KRW) | 1,314,854 | 1,314,463 | -0.0% |
| Playtime mean / median (min, per user-day) | 221.8 / 152.1 | 153.3 / 140.1 | mean -30.9% |
| Gold earned mean / median (per user-day) | 37,012 / 26,219 | 30,942 / 23,019 | mean -16.4% |
| Items acquired mean / median (per user-day) | 55.0 / 20.0 | 23.5 / 17.0 | mean -57.3% |

\* Data period 7/1 to 9/28. DAU, new sign-ups and revenue are daily averages; activity metrics are per user-day.

**Interpretation**
- Their contribution to revenue appears minimal, while they appear to inflate DAU and activity metrics considerably.
- Prompt sanctions appear necessary to prevent distorted operating metrics, devaluation of gold and items, and complaints from legitimate players.

> **Conclusion**: After excluding suspected accounts, revenue differs by -0.0% and DAU by -11.1%, while activity metrics drop by up to -57.3%. Their revenue contribution appears minimal and they appear to inflate DAU and activity metrics considerably, so prompt sanctions appear necessary. Suspected and highly suspected accounts should be classified as priority targets for investigation, and whether to sanction them should be decided through log and operational review.

---

### 2. Promotion Impact

**Objective**
Check whether revenue-related metrics during promotions differ from the preceding baseline, and through which path (DAU, payment conversion rate, ARPPU) revenue increased.

**Method**
- Percentage change versus the same length and weekdays in the preceding baseline, with the Mann-Whitney U test (p-value < 0.05)
- 37 suspected and 390 highly suspected users excluded (17,974 users analyzed)
- Analysis by payment history: users were split into first-time payers (active users with no payment record before the period starts) and repeat payers (active users with a payment record before the period starts), and their payment conversion rates were compared

**Results**

Key metric changes by promotion (preceding baseline → promotion, p-value)

| Metric | Summer Festival part 1 (baseline 7/14 to 7/20) | Summer Festival part 2 (baseline 8/8 to 8/14) | Comeback support promotion (baseline 8/22 to 8/28) |
|---|---|---|---|
| DAU | **+34.6%** · 2,458 → 3,308 · p 0.0006 | **+23.2%** · 2,556 → 3,150 · p 0.0012 | **+13.3%** · 2,649 → 3,002 · p 0.0023 |
| Revenue (KRW) | **+121.5%** · 991K → 2.196M · p 0.0006 | **+75.3%** · 1.091M → 1.913M · p 0.0006 | +25.0% · 1.115M → 1.394M · p 0.0728 |
| Payment conversion rate | **+65.8%** · 1.02% → 1.69% · p 0.0006 | **+44.5%** · 1.03% → 1.48% · p 0.0006 | +7.1% · 1.05% → 1.12% · p 0.4557 |
| ARPU (KRW) | **+64.7%** · 402 → 662 · p 0.0006 | **+43.4%** · 423 → 606 · p 0.0006 | +10.2% · 419 → 462 · p 0.4557 |
| ARPPU (KRW) | -0.8% · 39,561 → 39,257 · p 0.9015 | -0.2% · 41,111 → 41,016 · p 1.0000 | +2.6% · 40,117 → 41,155 · p 0.8048 |

\* Bold values differ significantly from the preceding baseline (p < 0.05).

Payment conversion rate by payment history

| Promotion | Payment history | Payment conversion rate (preceding baseline → promotion) | Change | ARPPU (KRW) | Share of active users during the promotion |
|---|---|---|---|---|---|
| Summer Festival part 1 | First-time payers | 2.00% → 2.96% | +0.96 pp | 38,248 | 95.5% |
| | Repeat payers | 11.19% → 22.76% | +11.57 pp | 58,534 | 4.5% |
| Summer Festival part 2 | First-time payers | 1.23% → 1.91% | +0.68 pp | 34,347 | 90.6% |
| | Repeat payers | 10.80% → 16.69% | +5.89 pp | 56,557 | 9.4% |

**Interpretation**
- Revenue rose significantly in Summer Festival parts 1 and 2, but ARPPU did not differ significantly → the increase appears driven more by higher DAU and payment conversion than by paying users spending more.
- The conversion rate of repeat payers rose sharply, while first-time payers rose by less than 1 pp → prior payment experience may have lowered the psychological and behavioral barrier to paying again.
- First-time payers make up most of the active users (90.6% to 95.5%) → assuming ARPPU holds, a 1 pp rise in the first-time payment conversion rate is estimated to have added about KRW 3.34 million in part 1 and KRW 2.80 million in part 2.

**Limitations**
- With only 7 days per sample, statistical power may be low, so "not significant" does not mean "no difference".
- Residual effects of earlier promotions may be included in the baseline.
- The data starts on 7/1 and earlier payment records are unavailable, so some first-time payers may have paid before 7/1.
- There is no product-level sales information, so which products contributed to revenue cannot be determined.

> **Conclusion**: The revenue increase in Summer Festival parts 1 and 2 appears driven more by higher DAU and payment conversion than by ARPPU. It is worth testing whether highlighting low-priced products to users with no payment history induces first-time payments.

<details>
<summary><b>A/B Test Design</b></summary>

| Item | Details |
|---|---|
| Objective | Verify whether highlighting the lowest-priced product to users with no payments in the last 90+ days raises the first-time payment conversion rate |
| Hypothesis | Users shown option B will have a higher first-time payment conversion rate than users shown option A |
| Rationale | - Revenue in Summer Festival parts 1 and 2 rose +121.5% and +75.3% against the same length and weekdays in the preceding baseline<br>- Payment conversion rose +5.9 to 11.6 pp for repeat payers but only +0.7 to 1.0 pp for first-time payers<br>- First-time payers make up 90.6% to 95.5% of active users, so even a small rise in their conversion rate appears likely to have a large effect on revenue<br>- It is also worth checking whether the first payment leads to further payments |
| Target | Active users in the next promotion period who have not paid in the last 90+ days<br> |
| Group assignment | Group A: current approach (popular products shown and highlighted first)<br>Group B: lowest-priced product shown and highlighted first |
| Traffic Allocation | Random 50:50 split by user_id (the 90-day window matches the spending-tier definition in the [dashboard](#6-dashboard))  |
| Duration | Next promotion period (dates not yet set) |
| Metrics | Success metric: first-time payment conversion rate<br>Secondary metrics: repeat payment rate of first-time payers, ARPPU<br>Guardrail metrics: ARPU, refund inquiry rate |
| Analysis method | [Success metric] First-time payment conversion rate: two-proportion z-test (two-sided)<br>[Secondary metrics] Repeat payment rate of first-time payers: two-proportion z-test (two-sided) / ARPPU: independent-samples t-test<br>[Guardrail metrics] ARPU: independent-samples t-test / refund inquiry rate: two-proportion z-test (two-sided)<br>Significance level α = 0.05 |
| Final decision criteria | B's first-time payment conversion rate is significantly higher → highlight the lowest-priced product to users with no payments in the last 90+ days in future promotions<br>No statistically significant difference between groups, or B is significantly lower → hold off on rollout<br>If ARPU worsens significantly, hold off on rollout even if the success metric improves<br>The final rollout decision is made by reviewing the success and guardrail metrics together |

</details>

---

### 3. Update and Hotfix Impact

**Objective**
Check whether existing users, whose numbers dropped after the update, recovered because of the hotfix (easing the XP reduction). The comeback support promotion started the day after the hotfix, so the effects of the two factors are separated.

**Method**
- Periods compared (Sunday to Monday, 9 days each)
  - After the update, before the hotfix: 8/30 to 9/7
  - After the comeback support promotion ended: 9/20 to 9/28
- Compare average daily DAU of existing users (excluding returning and new users); the baseline is 8/22 to 8/29 (8 days)
- Suspected and highly suspected users excluded
- Mann-Whitney U test, significance level α = 0.05
- Decision rule: if the number of existing users increases, the hotfix (easing the XP reduction) is judged to possibly have had an effect; if it stays flat or falls, the hotfix is judged to have had little effect and the promotion is judged to have had a larger effect

**Results**

Average daily DAU of existing users

| Baseline (8/22 to 8/29) | After update, before hotfix (8/30 to 9/7) | After promotions (9/20 to 9/28) |
|---|---|---|
| 2,324 | 2,145 (-7.7% vs baseline) | 2,348 (+1.0% vs baseline) |

- Before hotfix vs after promotions: the difference is significant (p-value 0.0379 < 0.05, +9.5% vs before the hotfix)

<img src="images/03_hotfix_existing_dau.png" width="800" alt="Daily DAU of existing users (8/22 to 9/28)">

**Interpretation**
- Average daily DAU of existing users after the promotions was significantly higher than before the hotfix → easing the XP reduction in the hotfix may have contributed to the recovery of existing users.
- After the hotfix, existing users recovered to the baseline level (+1.0% vs the preceding baseline of 8/22 to 8/29) → players appear to have reacted sensitively to the XP reduction.

**Limitations**
- This is a before-and-after comparison without a control group, so the effects of natural recovery over time (for example, completion of the large patch rollout) and other factors cannot be ruled out.
- With only 9 daily values per sample, statistical power may be low.
- Only 8 non-promotion days remain right before the update, so the baseline is 8 days (8/22 to 8/29).

> **Conclusion**: Before an update that adjusts XP gain, it appears necessary to verify player reaction in advance (for example, on a test server or by announcing the change beforehand and checking responses).

---

### 4. Churn Prediction Modeling

**Objective**
Examine whether users at risk of churn after an update can be predicted and checked on a regular basis.

**Method**
- Prediction definition: use behavior in the 14 days before the reference date (8/9) to predict churn in the following 30 days
- 5,520 users, churn rate 3.59%
- Handling class imbalance: class-weight correction applied to all models; stratified train/test split to preserve the churn ratio
- Evaluation metric: PR-AUC, chosen to measure how well the minority of churners is detected, since the churn rate is low at 3.59%

**Results**

| Stage | Model | Features | PR-AUC | Precision | Recall |
|---|---|---|---|---|---|
| Baseline | Logistic Regression | 28 | 0.545 | 0.195 | 0.831 |
| Model comparison | Random Forest | 28 | 0.542 | 0.561 | 0.627 |
| | LightGBM | 28 | 0.557 | 0.540 | 0.576 |
| | XGBoost | 28 | 0.564 | 0.533 | 0.542 |
| | CatBoost | 28 | 0.573 | 0.539 | 0.695 |
| Feature engineering | Logistic Regression | 30 | 0.576 | 0.199 | 0.831 |
| | Random Forest | 30 | 0.573 | 0.562 | 0.610 |
| | LightGBM | 30 | 0.559 | 0.540 | 0.576 |
| | XGBoost | 30 | 0.581 | 0.583 | 0.593 |
| | CatBoost | 30 | 0.572 | 0.500 | 0.644 |
| Tuning | XGBoost (Tuned) | 30 | 0.611 | 0.245 | 0.864 |
| | CatBoost (Tuned) | 30 | **0.614** | 0.258 | 0.831 |

\* Precision and recall use the default threshold of 0.5.

**Interpretation**
- At the feature engineering stage, XGBoost (train 1.000 vs test 0.581) and CatBoost (train 0.998 vs test 0.572) are judged to have overfit by memorizing the training data, so overfitting was eased by tuning with shallower trees (CatBoost after tuning: train PR-AUC 0.653, a gap of 0.039 with test).
- After tuning with Grid Search (5-fold, PR-AUC), the train-test gap was resolved to within 0.04.
- CatBoost (Tuned), which had a slightly higher PR-AUC, the evaluation criterion set in advance, was selected as the final model.

> **Conclusion**: The final model is CatBoost (Tuned) (PR-AUC 0.614). It can be used to check the share of users at risk of churn on a regular basis after updates, so that follow-up updates or hotfixes can be decided sooner.

---

## 4. Overall Conclusions

### Key Insights
1. Suspected abusers inflate activity metrics: average playtime -30.9%, average gold earned -16.4%, average items acquired -57.3% (after excluding suspected and highly suspected accounts, versus before exclusion). Suspected and highly suspected accounts should be classified as priority targets for investigation, and whether to sanction them should be decided through log and operational review
2. The revenue rise during promotions appears driven by higher DAU and payment conversion: payment conversion rate rose +65.8% in festival part 1 and +44.5% in part 2 versus the baseline
3. Users are sensitive to changes in progression speed: existing users rose +9.5% after the comeback promotion ended, compared with after the update and before the hotfix

### Action Plan
1. **Filter suspected abuser accounts with detection signals**: accounts that meet 2 of the 5 signals are judged suspected, and those that meet 3 or more are judged highly suspected
2. **A/B test to encourage first-time payments**: in the next promotion, compare popular products shown first (A) with the lowest-priced product shown first (B) for users with no payments in the last 90+ days
3. **Monitor churn risk after updates and hotfixes**: use the churn prediction model to check the share of at-risk users on a regular basis

---

## 5. Retrospective

### 1. Limits of the promotion revenue analysis

What fell short

Revenue rose sharply during Summer Festival parts 1 and 2, but without product sales data, I could not tell which products contributed most to revenue, **products that were already on sale** or **products introduced during the promotion**.

The share of payments by price tier also differed little from the baseline (+0.3 to 0.8 pp for the 1,100 KRW product). I suspect that the festival products appealed to players or that the payment bonus had an effect rather than price, but without the relevant data I could not identify the specific cause.

What I learned

To analyze causes, I learned that **the data should be designed from the start with the items the analysis needs (such as product type)**.

### 2. Measuring effects that overlap with other factors

What fell short

At first, I compared promotion effects against a single reference, the baseline of the whole period as "days without promotions", instead of the period right before each promotion. I realized only after first completing the portfolio that this was not appropriate, because residual effects of earlier promotions and weekday or seasonal effects could mix into the reference.

So I redid the comparison for each promotion against **the same length and weekdays in the baseline right before the promotion started**.

What I learned

I expect that real-world data involves even more interacting factors.<br>
I learned that, when evaluating events such as updates, hotfixes and promotions, **it is important to set a comparison reference that mixes in as few external factors as possible**.<br>
I also came to feel that **time-series variables such as weekdays, and the length of the comparison period, must be considered as well**.

### 3. Overfitting in tree models

What fell short

I trained the first model with default settings, and it overfit to the point of nearly memorizing the training data (CatBoost train PR-AUC 0.998).

What I learned

I eased the overfitting by reducing tree depth with grid search (train PR-AUC 0.653, a gap of 0.039 with test). I learned that **tree depth and the number of trees must always be checked,** and that **keeping an appropriate number of features through feature engineering that picks features fitting the goal is also important**.

---

## 6. Dashboard

A dashboard built on data from the fictional MMORPG **Astrasia Online**, so that daily-updated KPIs and suspected abusers can be checked on a single screen every morning.

<img width="300" alt="image" src="https://github.com/user-attachments/assets/7f0b644a-0290-46ce-b04c-d8b872734d81" />

🔗 **[View on Tableau Public](https://public.tableau.com/app/profile/daun.k/viz/261117_astrasia/Overview)**

### Who It Is For

Game operators who check KPIs and anomalous users **every morning or in real time**.
Every page can be filtered by **country, platform, current level, and date range**.

### Pages

#### 1. Summary

- **Key KPIs**: Judging that user count, inflow, and payments matter most for operations, six KPIs were chosen: **DAU, new users, paying users, payment conversion rate, revenue, and ARPPU**.
- Promotions were built into the fictional data. For each promotion, the page shows at a glance how much interest users showed (DAU), whether new users arrived (new users), and whether it led to payments, the most important outcome (paying users, revenue, ARPPU).
- **By-country view**: Astrasia operates in several countries. Switching the view to `By country` shows trends and comparison bars per country. It can help design country-specific promotions or decide which country to focus operations on.

#### 2. User Details

- **Spending tier**: Spending is a core element of an online MMORPG. Users are divided into five spending tiers, and the page shows active-user trends by tier and the composition of active users and revenue. It can be used later when designing paid products.

  | Tier | Spending in the last 90 days (KRW) | Cutoff |
  |---|---|---|
  | Free | 0 (no payments) | — |
  | Minnow | 1 to 15,999 | The rest |
  | Dolphin | 16,000 to 219,999 | Top 60% |
  | Whale | 220,000 to 406,999 | Top 10% |
  | Super Whale | 407,000 or more | Top 1% |

  \* Top 60%: the point where the number of paying users drops sharply

  <img src="images/04_spender_hist.png" width="640" alt="Histogram of 90-day spending among paying users, with tier cutoffs at 16,000, 220,000 and 407,000 KRW marked">

- **Abuser classification**: Abusers lead to in-game inflation and complaints from regular players. To monitor them, users are classified as `Normal`, `Suspected`, and `Highly suspected`.
- **Users by abuse signal**: Shows the number of users per signal (long playtime, fast gold gain, fast item gain, regular gain pattern, fast progression). It helps decide which types to block first and monitor closely.

#### 3. New User Details

- **Retention trend / retention by sign-up week**: Shows D1, D3, D7, and D14 retention after sign-up. It helps identify how external factors such as a specific promotion or intensifying competition affected user retention.
- **Growth funnel**: Shows the number of users and the conversion rate at each step: sign-up → tutorial complete → reach Lv10 → first dungeon cleared → reach Lv30. It helps find the step where a bottleneck forms, and check for sections where users struggle in particular or for a possible bug at a specific point.

#### 4. Gold and Items

- **Gold and items acquired per user**: Monitors whether in-game currency and item acquisition stay steady.
- The mean and the median are shown together. A growing gap between them can be a signal that abusers exist, or that the acquisition probability, which should be similar across users, has come to differ.

### Metric Definitions

| Item | Definition |
|---|---|
| KPI cards | Value for the **last day** of the selected period. The change is versus the previous day |
| Spending tier | Spending in the **last 90 days** as of the last day of the selected period |
| Abuser classification | Activity in the **last 30 days** as of the last day of the selected period, for users with **7 or more active days** |
| Spending tier and abuser targets | Users who were active during the selected period |
| Retention (D1 to D14) | Share of users who logged in exactly N days after sign-up. Users for whom N days have not yet passed are excluded |
| Growth funnel | The step reached by the last day of the data, among users who signed up during the selected period |

**Why KPI cards use the last day only**
The dashboard is designed for daily checks. It shows the value for the most recent date in the selected period and the change from the previous day.

**Why the spending tier uses the last 90 days**
A 30-day window **misses high spenders with long payment cycles.** Applying the same tier thresholds to the last 30 days of spending gives the following:

- Of the 1,525 users who paid during the 90 days, **50.5% would be classified as Free**.
- **None of the 16 Super Whales remain** (dropping to 11 Dolphins and 5 Whales). Only 12 of the 144 Whales remain.
- For users who paid again, the median gap between payments is 13 days, but the top 10% wait 40 days or more, and 18% of gaps exceed 30 days.

So 90 days (one quarter) was chosen, since it covers repeat-payment gaps well and also includes the seasonal promotion cycle.

**Why abuser classification uses the last 30 days and 7+ active days**
- Abusers need to be identified quickly. Abuser detection and sanctions are ongoing, so a longer window would mix in accounts that have already been sanctioned and blur the current picture.
- Abuse is more likely to repeat steadily than to happen once, so 30 days was judged enough for it to show.
- Patterns such as long playtime or regular gain patterns appear only after enough play days accumulate, so only users with at least a week (7 days) of activity are evaluated.

### Design Decisions

- **The evaluation point is the last day of the selected period**: When a past date range is selected, spending tiers and abuser classification are also shown **as of that point in time**, so that today's classification is not overlaid on past views.
- **Abuser classifications are stored as daily snapshots**: The number of abusers and the signals each user showed should change with the period. So instead of one fixed list, results classified as of each day are precomputed (`Abuser_Snapshots`), and the dashboard reads the snapshot for the last day of the selected period.
- **Fixed 1600×900 size**: The size is fixed so that the content of each page fits on one screen and is easy to take in at a glance.

### Dashboard Data Workflow

```mermaid
flowchart LR
    A["data/<br/>users · daily_activity<br/>payments · funnel_events<br/>(CSV)"] -->|load_to_db.py| B[("MySQL")]
    B -->|dashboard_export_retention_funnel.py| C["output/dashboard_data/<br/>Retention · Funnel"]
    B -->|dashboard_export_abuser_snapshots.py| D["output/dashboard_data/<br/>Abuser_Snapshots"]
    A --> E["Tableau<br/>Dashboard"]
    C --> E
    D --> E
    E -->|publish| F["Tableau Public"]
```

- Basic metrics (users, activity, payments) are computed by connecting Tableau directly to the CSV files in `data/`.
- The retention and funnel tables and the abuser snapshots need SQL, so they are built from MySQL with Python scripts and saved to `output/dashboard_data/`.

```
output/
├── daily_report/     # daily report (xlsx) and suspected user list (csv)
└── dashboard_data/   # dashboard-only data (retention, funnel, abuser snapshots)
```

### Limitations and Notes on Interpretation

- **The range of the current-level slider is fixed.** If the maximum level rises above 60, the filter range must be set again.
- **Interpret the funnel for recent sign-ups with care.** The closer the last day of the selected period is to the present, the less time recent sign-ups have had to go from sign-up to Lv30, so they may not yet have reached the later steps.

---

## 7. Daily Report Automation

### Daily Report Workflow

```mermaid
flowchart LR
    A["data/<br/>users · daily_activity<br/>payments · funnel_events<br/>(CSV)"] -->|load_to_db.py| B[("MySQL")]
    T["report_template/<br/>Blank report template (xlsx)"] --> C
    B -->|update_report.py<br/>abuser detection · Excel report| C["output/daily_report/<br/>Daily report (xlsx)<br/>Suspected user list (csv)"]
```

- The daily report consists of sheets for the summary and daily trends, new-user cohorts, growth funnel, spending tiers, abuser classification, and the suspected user list.
- 🔗 [View the report (Google Sheets)](https://docs.google.com/spreadsheets/d/1jMltBFk7S6q8ieBcgkySdXZi5SFWsnwM/edit)

<details>
<summary><b>Report sheet previews</b> (click an image to enlarge)</summary>

<table><tr><td align="center"><a href="images/report_1_summary.png"><img src="images/report_1_summary.png" width="300" alt="Summary and daily trend"></a><br><sub>Summary and daily trend</sub></td><td align="center"><a href="images/report_2_cohort.png"><img src="images/report_2_cohort.png" width="300" alt="New-user cohort"></a><br><sub>New-user cohort</sub></td><td align="center"><a href="images/report_3_funnel.png"><img src="images/report_3_funnel.png" width="300" alt="Growth funnel"></a><br><sub>Growth funnel</sub></td></tr><tr><td align="center"><a href="images/report_4_tiers.png"><img src="images/report_4_tiers.png" width="300" alt="Spending tiers"></a><br><sub>Spending tiers</sub></td><td align="center"><a href="images/report_5_abuse.png"><img src="images/report_5_abuse.png" width="300" alt="Abuser classification"></a><br><sub>Abuser classification</sub></td><td align="center"><a href="images/report_6_suspects.png"><img src="images/report_6_suspects.png" width="300" alt="Suspected user list"></a><br><sub>Suspected user list</sub></td></tr></table>

</details>

---

## 8. Repository Structure

```
mmorpg-liveops-analytics/
├── data/                         # Raw data used in the analysis
│   ├── users.csv
│   ├── daily_activity.csv
│   ├── payments.csv
│   ├── funnel_events.csv
│   ├── generator/                # Data generation and validation scripts
│   ├── README_data.md            # Data specification (Korean)
│   └── README_data.en.md         # Data specification (English)
├── images/                       # README images
├── notebooks/                    # EDA and topic-specific analysis notebooks
│   ├── 01_EDA.ipynb
│   ├── 02_abuser_analysis.ipynb
│   ├── 03_promotion_impact_analysis.ipynb
│   └── 04_churn_predict_model.ipynb
├── output/
│   ├── abuser_analysis/          # Suspected abuser list (result of notebook 02)
│   ├── daily_report/             # Daily report (xlsx), suspected user list (csv)
│   └── dashboard_data/           # Dashboard-only data
├── report_template/              # Blank daily report template
├── sql/                          # MySQL queries (table creation and loading, funnel, retention, DAU/WAU, payment analysis)
├── src/                          # Daily report automation, dashboard data scripts
├── .env.example
├── .gitignore
├── README.md
├── README.en.md
└── requirements.txt
```

---

## 9. How to Reproduce

1. **Set up the environment**
   ```bash
   pip install -r requirements.txt
   ```
2. **Set the MySQL connection details**: copy `.env.example` to `.env` in the repository root and fill in the values (`.env` is not uploaded to GitHub). The database named in `DB_NAME` must already exist
   ```
   DB_HOST=
   DB_PORT=
   DB_USER=
   DB_PASSWORD=
   DB_NAME=
   ```
3. **Data**: use the four CSV files in `data/` as they are. To regenerate them, run the commands below from the repository root (the seed is fixed, so the same command produces the same data; `numpy` and `pandas` are required)
   ```bash
   python data/generator/gen_mmorpg_data.py --seed 42 --out data --answer-out data/answer_key
   python data/generator/validate_data.py data
   ```
   See [data/README_data.en.md](data/README_data.en.md) for details
4. **Run the analysis notebooks**: run the notebooks in `notebooks/` in the order 01 → 02 → 03 → 04. They read the CSV files in `data/` by relative path, so run them from the `notebooks/` folder (MySQL is not needed)
   - Running 02 saves the suspected abuser list to `output/abuser_analysis/abuser_suspect_list.csv`; 03 reads this file, so 02 must be run first
5. **Load the CSV files into MySQL**: run this only when the data is new; tables with the same names are dropped and recreated
   ```bash
   python src/load_to_db.py
   ```
6. **Generate the daily report**: the data is filled into the blank template (`report_template/astrasia_report_template.xlsx`) and saved to `output/daily_report/`
   ```bash
   python src/update_report.py
   ```
   - Outputs: `YYYYMMDD_Astrasia_Daily_Report.xlsx` and `YYYYMMDD_Abuser_List.csv` (YYYYMMDD = last date of the data + 1 day)
   - Formula results are not stored in the file, so click "Enable Editing" when opening it in Excel and the values are calculated
7. **Generate the dashboard data**: run after step 5; the results are saved to `output/dashboard_data/` and connected in Tableau
   ```bash
   python src/dashboard_export_retention_funnel.py
   python src/dashboard_export_abuser_snapshots.py
   ```
