# Which patients come back within 30 days?

Notes from an analysis of 101,766 hospital encounters with diabetic patients, 130 US
hospitals, 1999-2008. The question I set out to answer was the one a discharge unit
actually asks:

**Which patients are going to be back within a month, and how much of that is a small
list of names rather than a modelling problem?**

## The data

UCI Machine Learning Repository, *Diabetes 130-US hospitals for years 1999-2008*
(dataset 296), CC BY 4.0.
<https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008>

Strack, B. et al. (2014). *Impact of HbA1c Measurement on Hospital Readmission Rates.*
BioMed Research International.

101,766 encounters, 50 columns: demographics, admission and discharge codes, length of
stay, number of labs, procedures and medications, three diagnosis codes, prior-year
utilisation, and the outcome column `readmitted` with three values: `NO`, `>30`, `<30`.

`scripts/load_data.py` downloads it; the CSV is not committed.

## First, the trap

The file looks like 101,766 independent rows. It is not: those rows belong to **71,518
patients**, and the outcome is defined by looking forward in time. Two consequences, and
both change the headline number:

| Population | Encounters | 30-day readmissions | Rate |
|---|---|---|---|
| Every encounter in the file | 101,766 | 11,357 | 11.16% |
| Alive at discharge | 100,124 | 11,357 | 11.34% |
| Not the patient's last encounter | 30,248 | 8,133 | **26.89%** |

The third row is the honest one. A patient's final encounter in the file has no later row
to readmit them, so it can never be counted, even if they came back the following week.
Any model or dashboard that quotes 11% as "the readmission rate" is quoting a number
that the data structure manufactured. Excluding the 1,642 encounters that ended in death
matters less, but it matters: a dead patient cannot be readmitted, and leaving them in
flatters the discharge process.

## What the numbers say

**1. Prior use is the signal, and it is already on the screen.**

| Inpatient visits in the prior year | Encounters | 30-day rate |
|---|---|---|
| 0 | 66,680 | 8.6% |
| 1 | 19,164 | 13.2% |
| 2 | 7,382 | 17.9% |
| 3 | 3,322 | 20.8% |
| 4+ | 3,576 | **31.2%** |

Nothing in this table needs a model. It needs a column in the discharge summary and a
rule: four or more inpatient visits in the past year goes on the follow-up call list.

**2. Repeat patients are a small, nameable group.**

| Encounters per patient | Patients | Encounters | Share of all encounters |
|---|---|---|---|
| 1 | 54,745 | 54,745 | 53.8% |
| 2 | 10,434 | 20,868 | 20.5% |
| 3-4 | 4,749 | 15,668 | 15.4% |
| 5-9 | 1,451 | 8,628 | 8.5% |
| 10+ | 139 | 1,857 | 1.8% |

139 patients produced 1,857 encounters and 745 of the 30-day readmissions. A hospital
does not need a triage algorithm to phone 139 people.

**3. It is a bed problem, not a visit problem.** The 11,357 encounters that ended in a
30-day readmission account for **54,153 bed days, 12.1% of all bed days in the file**,
and their average stay is longer than the stays that did not come back (4.77 days
against 4.25). Readmissions are not a rounding error in occupancy.

**4. Sicker stays come back more, which changes what an intervention can do.** Rate by
length of stay: 9.3% for 1-2 days, 11.3% for 3-4, 12.6% for 5-7, 13.7% for 8+. The same
gradient runs through lab procedures and medications. That does not mean the discharge
process is fine; it means the readmission is partly a symptom of how ill the patient was
on arrival, and a follow-up call will not fix a patient who needed a longer admission.

## What I would do with it

- A discharge list sorted by prior inpatient visits, not by diagnosis. It costs nothing
  to compute and it covers the 3,576 encounters in the 4+ group where the rate is 31%.
- A named list of the 139 patients with 10+ encounters, reviewed by a care manager. That
  is a case-management problem, not an analytics one.
- Report readmission as "per eligible encounter" (26.9%), not per row (11.2%), and say
  which denominator is in use. Half the disagreement between two readmission dashboards
  is this.

## What I would not claim

- **No causation.** Prior visits, illness severity and readmission all move together.
  Nothing here says a follow-up call would have prevented a return.
- **No cost in dollars.** The data has bed days, not prices. The bed-day share is a
  proxy and I have labelled it as one.
- **1999-2008.** Discharge practice, coding and readmission penalties have all changed.
- **The last encounter problem is only partly fixed** by excluding it: the second-to-last
  encounter of a patient is still censored if the return happened after the data cut.

## Files

```
sql/00_load.sql            load the raw CSV as-is
sql/01_clean.sql           the cleaning layer, with the three decisions written down
sql/02_baseline.sql        the headline rate, three denominators
sql/03_prior_use.sql       readmission by prior inpatient visits
sql/04_repeat_patients.sql how concentrated the encounters are
sql/05_bed_days.sql        bed days and average stay by outcome
sql/06_stay_and_tests.sql  does a longer, more investigated stay predict a return
scripts/load_data.py       downloads the UCI zip
scripts/run_queries.py     runs every query in DuckDB, writes results/*.csv
results/                   one CSV per query, so every number above can be traced
```

```bash
pip install -r requirements.txt
python scripts/load_data.py
python scripts/run_queries.py
```

DuckDB reads the CSV directly, so there is no server to set up and the whole run takes
about four seconds. The SQL is standard enough to move to Postgres or SQL Server by
changing the load step; the window function in `02_baseline.sql` is the only piece that
needs rewriting.

---

Islam Attia — data analyst working with SQL, Python, Excel and Power BI.
