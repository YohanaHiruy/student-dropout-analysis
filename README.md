# 🎓 Student Dropout Analysis

**Author:** Yohana Hiruy
**Tools:** MySQL 8.0 · Power BI

## 📌 Project Overview

I analyzed a dataset of **12,000 students** to find out which factors are linked to dropping out of university. I validated the data and built a clean analysis view in MySQL, answered six questions with SQL, and then built a Power BI dashboard to show the results.

## 📊 Power BI Dashboard
![Overview](dashboard/dashboard_overview.png)
![Profile](dashboard/dashboard_profile.png)

**The main question:** *Which students are most at risk of dropping out, and what can be seen early enough to help them?*

## 🧹 Data Cleaning and Validation

The dataset was already in good shape. I checked it in MySQL and found:

- ✅ No null values
- ✅ No duplicate rows or duplicate `student_id`s
- ✅ No extra whitespace in text columns
- ✅ All GPAs between 0 and 4, all percentages 100 or below
- ⚠️ Some extreme but plausible values (for example `commute_km` up to 120 and `lms_logins_week` up to 40). I kept them and did not delete them.

I left the raw table untouched and created a **view called `students_clean`**. It adds readable labels (`status`) and grouped bands (`attendance_band`, `work_load`, `sem1_gpa_band`, `stress_band`) plus `gpa_change`. The Power BI dashboard connects to this view.

## ❓ Questions and Findings

### 1. Does the program matter?
**Not really.** Dropout rates ranged only from **21.3%** (Natural Sciences) to **22.9%** (Health Sciences). Gender and international status also stayed within about 2 points of the 22% average.

### 2. Do money and background matter?
**Yes.**

| Factor | Dropout rate |
|---|---|
| Has scholarship | **13.1%** |
| No scholarship | 25.0% |
| Has tuition debt | **30.7%** |
| No tuition debt | 20.5% |
| First-generation student | **25.8%** |
| Not first-generation | 20.4% |

### 3. How strongly does attendance predict dropout?
**Very strongly.** This was the clearest signal in the data.

| Attendance | Dropout rate |
|---|---|
| 60% or below | 86.2% |
| 60–70% | 62.0% |
| 70–80% | 28.6% |
| 80–90% | 8.4% |
| 90–100% | **1.4%** |

### 4. Does working while studying hurt?
Dropout rises steadily with weekly job hours.

| Job hours per week | Dropout rate |
|---|---|
| None | 12.7% |
| 1–10 | 18.1% |
| 11–20 | 26.2% |
| 21+ | **42.4%** |

### 5. Is first-semester GPA an early warning sign?
**Yes.** Semester 1 is the window for intervention.

| Sem 1 GPA | Dropout rate |
|---|---|
| 1.5 or below | **92.9%** |
| 1.5–2.0 | 65.2% |
| 2.0–2.5 | 32.2% |
| 2.5–3.0 | 7.9% |
| 3.0–3.5 | 1.5% |
| 3.5–4.0 | 0.1% |

### 6. What do dropouts look like compared with students who stay?

| Metric | Stayed | Dropped out |
|---|---|---|
| Attendance (%) | 82.6 | 72.1 |
| Study hours / week | 12.3 | 5.6 |
| LMS logins / week | 5.8 | 3.8 |
| Stress index | 5.2 | 6.1 |
| Part-time job hours / week | 8.0 | 12.3 |
| High school GPA | 3.07 | 2.75 |
| Admission score | 71.9 | 63.5 |

## 💡 Key Takeaways

1. **Dropouts spend more time on part-time work (12.3 vs 8.0 hrs/week) and less time on academics** (5.6 vs 12.3 study hrs/week, and lower attendance).
2. **Attendance and first-semester GPA are the strongest early warning signs.** Students with 70% attendance or lower, or a sem 1 GPA below 2.0, are at very high risk.
3. **Financial pressure matters.** Scholarships go with much lower dropout, and tuition debt with much higher dropout.
4. **Stress also shows a pattern:** dropout is 12.1% at low stress (3 or below) and 37.3% at very high stress (above 7).
5. **Program, gender and international status are not major drivers.**

## ⚠️ Limitations

- These are **associations, not proof of cause.** For example, students may work more *because* of money pressure, and that pressure may be what drives dropout.
- `sem2_gpa` and `final_gpa` are partly *results* of dropping out, so I treated them as descriptive and not as early predictors.
- The non-binary group is small (258 students), so I avoided strong conclusions about it.

## 👤 Author

**Yohana Hiruy**
`[https://github.com/YohanaHiruy/]` · `[https://linkedin.com/YohanaHiruy]`
