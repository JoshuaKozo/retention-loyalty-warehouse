# Project 1: Subscription Retention & Loyalty Warehouse

**Business question:** For a subscription software product, which subscribers are about to cancel, why, what is it worth to keep them, and where are subscribers and revenue heading?

**Why this project:** It's the business analyst and BI project, built on the Microsoft stack that many companies run: SQL Server and T-SQL, Azure, dbt, Power BI with DAX, and Excel. It adds churn modeling, survival analysis in R, forecasting, and the requirements-to-presentation work analysts do every day. See `../SKILLS_MAP.md` for every skill it covers.

## Data

**KKBox Churn Prediction Challenge (WSDM Cup 2018)**: https://www.kaggle.com/c/kkbox-churn-prediction-challenge
Real data from KKBox, a large subscription music-streaming app in Asia. Public B2B SaaS data essentially doesn't exist, so this is the closest real subscription software dataset. Four related tables:
- `members`: one row per subscriber (city, age, gender, how they registered, registration date)
- `transactions`: subscription payments (plan length, list price, amount paid, auto-renew flag, cancel flag, transaction and expiration dates)
- `user_logs`: daily listening activity per subscriber (songs played to 25/50/75/98.5/100%, unique songs, total seconds)
- `train`: churn labels

Download needs a Kaggle account and accepting the competition rules (Josh does both himself). The full `user_logs` is roughly 30 GB uncompressed: it gets filtered with DuckDB before anything goes into SQL Server. Don't commit any data to GitHub.

## Stack

Python, DuckDB, Parquet, **Microsoft SQL Server (Docker) and T-SQL**, **Azure SQL Database**, dbt (`dbt-sqlserver`), pandas, scikit-learn, LightGBM or XGBoost, Optuna, SHAP, MLflow, **R** (survival, ggplot2, Quarto), statsmodels and Prophet, **Excel**, **Power BI** (Power Query, DAX), VS Code, Git/GitHub.

## Scope: core first

**Core** milestones make a finished, resume-ready project: about 6-8 weeks at ~10 hours a week, or about 4 weeks at 15-20 hours a week over winter break. **Extension** milestones are about a week each; add them later when a posting asks for that skill.

- Core: M0-M5, M7-M9, M13, M14
- Extensions: M6 Azure SQL, M10 Excel ROI model, M11 survival analysis in R, M12 forecasting, M15 Spark on the full listening log, M16 k-means loyalty segments
- M6 moves into the core if Power BI runs in the browser, because the browser version can't reach a database on the laptop. With Power BI Desktop in a Windows VM, M13 connects to the local SQL Server instead.
- Until an extension is done, the write-up (M14) and resume list only what was actually built.

## Milestones

### M0: Setup (Core)
- [x] Create the GitHub repo and local git repo; `.gitignore` for raw data, Parquet, environment, dbt `target/`, Kaggle credentials, `.env`
- [x] GitHub Projects board with one issue per milestone; each milestone is done on a branch and merged by pull request
- [x] Project environment (Python); install Docker Desktop
- [x] Kaggle API set up, competition rules accepted, data downloaded

### M1: Business requirements (Core)
- [x] One-page brief: the stakeholder (for example a Director of Customer Retention), the business questions, and what decisions the work will support
- [x] User stories for the dashboard ("As a retention manager, I want... so that...")
- [x] KPI dictionary with exact definitions: active subscribers, churn rate, renewal rate, MRR, ARPU, customer lifetime value
- **Learn:** how analysts turn a vague ask into precise requirements and metric definitions.

### M2: First look with DuckDB and Parquet (Core)
- [x] Convert the CSVs to Parquet with DuckDB
- [x] Profile each table in SQL: grain, how tables join, nulls, ranges, odd values
- [x] Filter `user_logs` down to the date window the analysis needs
- [x] "Data quality" section in the README listing each issue and how it will be handled
- **Learn:** SELECT, WHERE, GROUP BY, HAVING, CASE WHEN, NULLs, joins, and why columnar files are fast.

### M3: SQL Server in Docker (Core)
- [x] Run SQL Server 2022 in Docker; connect from VS Code with the `mssql` extension
- [x] Create a database with `raw`, `staging` and `mart` schemas
- [x] Load the raw data (BULK INSERT, `bcp`, or Python with SQLAlchemy and pyodbc)
- **Learn:** T-SQL basics, schemas, data types, bulk loading, how a server database differs from DuckDB.

### M4: Warehouse with dbt (Core)
- [ ] Sketch the star schema: `dim_members`, `dim_date`, `fct_transactions`, `fct_daily_usage`, `fct_subscription_periods` (continuous paid stretches built from transactions). Decide each table's grain.
- [ ] `dbt init` with `dbt-sqlserver`; sources, staging models, mart models
- [ ] dbt tests: unique, not_null, relationships, accepted_values, plus one custom test
- [ ] `dbt docs generate`; read the lineage graph
- **Learn:** dimensional modeling (Kimball), CTEs, the gaps-and-islands pattern, ELT, analytics engineering.

### M5: T-SQL in depth (Core)
- [ ] Reporting views on top of the marts
- [ ] A stored procedure that refreshes a monthly KPI snapshot table, with parameters and error handling
- [ ] Indexes: clustered, nonclustered and columnstore; read execution plans and measure query time before and after
- **Learn:** views vs tables, stored procedures, indexing, execution plans, query optimization.

### M6: Azure SQL Database (Extension; Core if you use Power BI in the browser)
- [ ] Azure for Students account; create an Azure SQL Database on the free offer
- [ ] Firewall rule for your IP; deploy the mart tables there (dbt target or a load script)
- **Learn:** cloud databases, connection security, dev vs prod targets.

### M7: Retention, funnel and loyalty analytics in SQL (Core)
- [ ] Monthly cohort retention table (first subscription month by months since)
- [ ] Lifecycle funnel: registered, first paid, renewed once, renewed three or more times
- [ ] Renewal rate by plan length, discount and auto-renew
- [ ] Listening trends before churn vs before renewal
- [ ] Loyalty segments combining tenure, engagement and auto-renew
- **Learn:** window functions (ROW_NUMBER, LAG, LEAD, NTILE, running totals, rolling windows), date logic, self-joins.

### M8: Churn label and point-in-time features (Core)
- [ ] Build the churn label the way KKBox defines it (no new subscription within 30 days after the current one expires) and check it against KKBox's `train` labels
- [ ] Features in SQL using only data from before each expiration: usage trends, completion rate, plan, discount, auto-renew, past cancels, tenure, payment method
- **Learn:** label leakage and look-ahead bias (the same idea as the LIHTC backtest), snapshot tables.

### M9: Churn model (Core)
- [ ] Logistic regression baseline, then LightGBM or XGBoost
- [ ] Time-based split: train on earlier expirations, test on later ones
- [ ] Hyperparameter tuning with Optuna; track every run in MLflow
- [ ] ROC AUC, PR AUC, calibration curve, lift in the top decile
- [ ] SHAP: overall importance and explanations for individual subscribers
- **Learn:** gradient boosting, imbalanced classes, calibration, tuning, experiment tracking, explainability.

### M10: Retention offer ROI model in Excel (Extension)
- [ ] Import churn scores grouped by risk decile
- [ ] Pivot tables and XLOOKUP to build the model; inputs for offer cost and expected save rate
- [ ] Scenario and sensitivity analysis (Data Table, Goal Seek): which deciles are worth targeting, and the break-even save rate
- **Learn:** the Excel modeling business teams actually use; cost-benefit analysis.

### M11: Survival analysis and lifetime value in R (Extension)
- [ ] Kaplan-Meier curves of subscription lifetime by plan and auto-renew; log-rank tests
- [ ] Cox proportional hazards model; check the proportional hazards assumption
- [ ] Lifetime value by segment (expected lifetime times average revenue)
- [ ] Report written in Quarto with ggplot2 charts
- **Learn:** R, survival analysis and censoring, reproducible reports.

### M12: Forecasting subscribers and revenue (Extension)
- [ ] Monthly active subscribers and MRR as time series
- [ ] SARIMA (statsmodels) vs Prophet, backtested on held-out months (MAPE)
- [ ] A three-month forecast with uncertainty intervals
- **Learn:** time series decomposition, seasonality, backtesting forecasts.

### M13: Power BI dashboard (Core)
- [ ] Connect Power BI to the Azure SQL marts; clean with Power Query
- [ ] Relationships in the data model (star schema), a date table
- [ ] DAX measures for every KPI in the M1 dictionary (CALCULATE, DIVIDE, time intelligence such as month-over-month change)
- [ ] Pages: executive KPIs, cohort retention, churn risk with drill-through to segments, forecast
- [ ] Row-level security demo (for example a regional manager sees only their cities)
- [ ] Publish; add screenshots and a link to the README
- **Learn:** BI data modeling, DAX, dashboard design for decision makers.

### M14: Write-up and presentation (Core)
- [ ] README: business question, findings, recommendations, architecture, how to run it
- [ ] One-page executive memo with recommendations
- [ ] Five-slide PowerPoint deck and a three-minute recorded walkthrough
- [ ] Resume bullets (XYZ form, real numbers only)

### M15: Spark on the full listening log (Extension)
- [ ] Process the full ~30 GB `user_logs` with PySpark: DataFrame API and Spark SQL, locally and on Databricks Free Edition
- [ ] Build monthly listening features per subscriber for the whole history; compare speed and code with the DuckDB approach from M2
- **Learn:** Apache Spark, Databricks, when data is too big for one machine's tools.

### M16: k-means loyalty segments (Extension)
- [ ] Cluster subscribers on tenure, engagement, plan and payment behavior with k-means; choose k (elbow, silhouette); visualize with PCA
- [ ] Compare the clusters with M7's rule-based segments and name them for the business
- **Learn:** unsupervised learning, PCA, turning clusters into segments a business can act on.

## Tutor notes (spoilers: let Josh find these himself)

**Data**
- `is_cancel` does not mean churn: subscribers often cancel to switch plans and keep subscribing.
- A subscriber can have many transactions, some with expiration dates before the transaction date or several on one day. Building continuous subscription periods is a gaps-and-islands problem; let him work toward it.
- `bd` (age) has impossible values (zero, negative, far over 100); gender is often missing. `total_secs` has extreme outliers.
- Features must use only data from before the expiration date. Transactions after it define the label, so using them leaks the answer.
- The full `user_logs` is too big for pandas or a laptop SQL Server: filter and aggregate it with DuckDB first, and load only what the analysis needs.
- Retail lifetime-value models (BG/NBD) assume customers can buy anytime without a contract. Subscriptions are contractual, which is why survival analysis is the right tool: a good interview point.
- Check the competition's data rules before publishing anything; publish only aggregated results.

**Tools on a Mac**
- SQL Server 2022's Docker image is x86-only. On Apple Silicon, turn on Docker Desktop's Rosetta emulation for x86/amd64. SSMS is Windows-only and Azure Data Studio has been retired, so use VS Code with the `mssql` extension.
- Python to SQL Server needs Microsoft's ODBC Driver 18 (Homebrew) plus pyodbc; SQLAlchemy's `fast_executemany` makes loading much faster.
- `dbt-sqlserver` is a community-maintained adapter that also works with Azure SQL. Check that its version matches dbt-core's.
- Azure for Students gives credit without a credit card. Check the Azure SQL Database free offer's current limits and load only the marts, not raw logs.
- Power BI Desktop is Windows-only. Options: Power BI in the browser with Josh's Emory account (if Emory licenses it; web modeling and DAX are more limited), Windows in a VM (Parallels), or a campus Windows lab. Power BI in the browser reaches Azure SQL directly, but a local SQL Server would need a gateway (Windows-only), which is the reason for M6.
- Excel for Mac has pivot tables, XLOOKUP, Data Tables and Goal Seek, but not Power Pivot.
- M15: local PySpark needs Java (for example OpenJDK 17 from Homebrew). Databricks Free Edition replaced Community Edition; check its upload and compute limits, and use a sample there if the full log doesn't fit.
- Josh creates every account (Kaggle, Azure, Microsoft, Databricks) and handles all credentials himself. Keys go in `.env` or the tool's own config, never in the repo.

## Progress log

_(Claude appends a dated entry at the end of each session: what got done, what's next.)_

**2026-12-09: Kickoff.** Walked Josh through the project and the M0 to M8 path. Started M0 step 1 (GitHub repo + local git repo + `.gitignore`); Josh is running the commands himself. Folder had only `CLAUDE.md` and `PROJECT.md`, not yet a git repo; `gh` CLI is installed and logged in as JoshuaKozo. **Next:** review his `.gitignore` and first commit, tick M0 step 1, then M0 step 2 (conda environment).

**2026-12-09: Dataset changed.** At Josh's request the project switched from UCI Online Retail II (retail) to KKBox subscription data (software subscription retention). Milestones were rewritten; M6 is now survival analysis instead of BG/NBD. M0 step 1 is unchanged, but the `.gitignore` should also cover Kaggle credentials and Parquet files, and the repo can take a subscription-focused name if he hasn't created it yet.

**2026-12-09: Plan expanded (M0 to M14).** At Josh's request every project now covers the skills in `../SKILLS_MAP.md`, with tools spread across projects. This one became the Microsoft and BI project: SQL Server in Docker (T-SQL, stored procedures, indexing), Azure SQL Database, dbt on SQL Server, an Excel ROI model, survival analysis in R, forecasting, and Power BI with DAX (replacing Tableau, which moved to Project 2). New M1 is business requirements. M0 now also has a GitHub Projects board and a branch-and-pull-request workflow. Nothing was ticked before the change.

**2026-12-09: Core and extensions marked.** Josh wants each project to take less than a semester. Every milestone heading now says Core or Extension; see the Scope section. Core: M0-M5, M7-M9, M13, M14 (about 4 weeks over winter break at 15-20 hours a week). M6 Azure SQL becomes core if Power BI runs in the browser. This project goes first.

**2026-12-11: Two extensions added.** The telematics project was made optional, so two of its skills moved here: M15 PySpark and Databricks on the full listening log, and M16 k-means loyalty segments. The core is unchanged, and this project is still first.

**2026-12-11: M0 step 1 in progress.** Josh ran `git init -b main` and wrote `.gitignore` himself (data/, Parquet, DuckDB, archives, `.env`, `kaggle.json`, Python/Jupyter, dbt folders, `.DS_Store`). Review found: `.pynb_checkpoints/` typo (Jupyter checkpoints not ignored), `*7z` missing its dot, no trailing newline. Git identity is configured. **Next:** he fixes those, makes the first commit, runs `gh repo create ... --push`; then tick M0 step 1 and start M0 step 2 (GitHub Projects board, issues per milestone, branch-per-milestone workflow).
Update: fixes made, first commit `2356caa` pushed, working tree clean. The GitHub repo was created with a typo, `retention-lloyalty-warehouse` (public); Josh is renaming it with `gh repo rename`. The commit message has a typo ("breif"), left as is because it's already pushed. Rename confirmed (`origin` now points at github.com/JoshuaKozo/retention-loyalty-warehouse). **M0 step 1 done.** Josh's mental model of working folder, local repo (`.git`) and remote is correct. **Next:** M0 step 2: add the `project` scope to gh, create the Projects board, one issue per core milestone, and a `m0-setup` branch (the uncommitted PROJECT.md changes go there).

**2026-12-11: M0 step 2 done.** Board "Retention & Loyalty Warehouse" (project #2) is linked to the repo, with 11 issues for the core milestones. Issue numbers don't match milestone numbers from M5 on: #1-#4 = M0-M3, #5 = M4, #6 = M5, #7 = M7, #8 = M8, #9 = M9, #10 = M13, #11 = M14. Branch `m0-setup` pushed with upstream (commit `090005e`). Left for Josh: switch the board to a Board layout, move M0 to In Progress, optionally fix typos in #1, #2 and #4, optionally delete the empty "untitled project" #1. Interview answer on branches was partial (isolation yes; missed review and keeping main working). Machine: Apple Silicon (arm64), 182 GB free, Docker Desktop 29.1.3 installed but not running; conda 26.7 with no env for this project yet. **Next:** M0 step 3: conda env `retention` (Python 3.12; duckdb, pandas, jupyterlab, kaggle), export `environment.yml`, start Docker Desktop and run `hello-world`.

**2026-12-11: M0 step 3 done.** Conda env `retention` (Python 3.12, conda-forge: duckdb 2.0, pandas 3.1, jupyterlab, ipykernel; pip: kaggle 2.2.5). `environment.yml` committed on `m0-setup` (`5428947`) after review: channel set to conda-forge, prefix removed, kaggle under `pip:`. Docker Desktop works (`hello-world` exited 0); Josh can explain image vs container. **Next:** M0 step 4. Kaggle CLI 2.x signs in with `kaggle auth login` (OAuth in the browser) or a token in `~/.kaggle/access_token`; no `~/.kaggle` folder exists yet. Add `access_token` to `.gitignore`. Josh accepts the competition rules himself. Needs a 7-Zip tool (`brew install sevenzip`, not installed yet). Then open the M0 pull request (Closes #1).

**2026-12-11: M0 step 4 done.** Signed in with `kaggle auth login`. Josh chose members_v3, transactions + transactions_v2, user_logs + user_logs_v2, train_v2 and WSDMChurnLabeller.scala; he skipped train v1 and the sample submissions. Full user_logs is kept for multi-month listening trends (M7/M8). Extracted with `7zz e` into `data/raw/`: members_v3 408M, train_v2 44M, transactions 1.6G, transactions_v2 110M, user_logs 28G, user_logs_v2 1.3G (40 GB with the .7z archives; 139 GB free). Dates are YYYYMMDD integers; `bd` = 0 visible in the first members row. `data/` is ignored by git; `access_token` added to `.gitignore`. **Next:** optional short README, commit, open the M0 PR (Closes #1), Claude reviews, Josh merges, then M1 on a new branch.

**2026-12-12: M0 done.** README written (Claude drafted it in Josh's voice at his request). PR #12 reviewed (approved; nits: commit message mood, pin versions at the end) and squash-merged as `45a44f6`; issue #1 closed; board shows M0 Done. Josh can explain GitHub Flow vs Agile/Kanban and that issues and PRs share one number sequence. **Next:** M1 step 1, the one-page business brief, on branch `m1-requirements` (issue #2).

**2026-12-12: M1 step 1 done.** Josh drafted `docs/business_brief.md`; at his request Claude refined it in his voice (6 questions mapped 1:1 to decisions, churn defined as no renewal within 30 days of expiry, limitations rewritten around testing on a later month, measurable success criteria). He committed on `main` by mistake and fixed it with `git switch -c` + `git branch -f main origin/main`. Pushed as `47d6b76` on `m1-requirements`; issue #2 In Progress. **Next:** M1 step 2, user stories in `docs/user_stories.md`.

**2026-12-13: M1 step 2 done.** First draft of `docs/user_stories.md` was an unsaved VS Code tab; Josh restarted it. He wrote the director and finance stories; at his request Claude refined them and wrote the rest: 7 stories across 5 roles covering Q1-Q6, each with acceptance criteria. Story 7 (regional manager) sets up the M13 row-level security demo. Story 3's forecast is marked stretch because M12 is an extension. Suggested he turn on VS Code Auto Save. **Next:** M1 step 3, the KPI dictionary in `docs/kpi_dictionary.md`, then the M1 PR (Closes #2).

**2026-12-13: M1 step 3 done (pending commit and PR).** Josh drafted active subscribers and ARPU (churn rate left blank). Review: right idea of active as a dated snapshot and of paying vs all ARPU; missing which columns decide "active", ARPU grain wrong (per user → per month), no source tables. At his request Claude wrote the full `docs/kpi_dictionary.md`: 10 KPIs in his format, plus "Check in M2" items (is_cancel effect, expire < transaction dates, plan_days = 0, paid > list, pre-2015 starters, right censoring after 2017-03-01). These are M2 profiling targets. **Next:** commit, open the M1 PR (Closes #2), review, merge; then M2 on `m2-duckdb` (CSV → Parquet with DuckDB).

**2026-12-13: M1 done.** PR #13 squash-merged as `0607e60`, closing issue #2. Josh merged before the README status update, so that update is uncommitted on `main` and goes in as the first commit on the M2 branch. **Next:** `git switch -c m2-duckdb`, commit the README, then M2 step 1: convert the CSVs to Parquet with DuckDB.

**2026-12-13: M2 step 1 done (pending commit).** `scripts/csv_to_parquet.py` (Josh wrote it; after two review rounds he asked Claude to apply the final fixes). DuckDB 2.0 note: relations no longer have `.fetchone()`, so use `.fetchall()[0][0]`. `con.execute(...).fetchone()` also breaks in a loop (unfinished-result error). Row counts verified CSV = Parquet: train_v2 970,960; transactions_v2 1,431,009; transactions 21,547,746; user_logs_v2 18,396,362; members_v3 6,769,473; user_logs 392,106,543. Sizes CSV → Parquet: user_logs 28G → 8.6G, transactions 1.6G → 1.0G, members 408M → 309M (random `msno` hashes compress poorly). All dates loaded as BIGINT (YYYYMMDD), `total_secs` DOUBLE, rest BIGINT/VARCHAR. Count check across all 6 tables, CSV and Parquet, took ~28 s. Recurring issue: running in `(base)` instead of `(retention)`. Add `.vscode/` to `.gitignore`. **Next:** commit, then M2 step 2: profile each table in SQL (grain, joins, nulls, ranges), starting with the "Check in M2" items in the KPI dictionary.

**2026-12-13: M2 step 2 in progress (members and train profiled).** `notebooks/01_profiling.ipynb` builds views over the Parquet files with a `ROOT` path that works from the project folder or from `notebooks/`. Findings: members has one row per msno (6,769,473); gender NULL for 4,429,505 (65%); bd ranges from -7168 to 2016, with bd = 0 for 4,540,215 (67%, a missing value disguised as 0; 274 negative; 5,377 over 100); registrations run 2004-03-26 to 2017-04-29 while transactions run 2015-01-01 to 2017-02-28 (left censoring). train_v2 has one row per msno (970,960) and churn rate 0.0899 (imbalanced); 109,993 train subscribers (11.3%) have no members row. Review: queries correct; markdown cells describe the code instead of stating findings; the `LIMIT 5` cell has subscriber rows that must be cleared before commit; no age cutoff decided yet. Josh learned parser vs binder errors, LEFT JOIN anti-join, and that `os.getcwd()`/`Path.cwd()` explain path problems. **Next:** finish the answer cells, then profile transactions (the "Check in M2" items) and user_logs.

**2026-12-13: M2 step 2 profiling written (pending Josh's review and commit).** At Josh's request Claude built `notebooks/02_profiling_transactions_logs.ipynb` in the style of notebook 01 (runs in ~1 min, aggregates only) and walked him through each query. New SQL: UNION ALL, subqueries, SELECT DISTINCT *, INTERSECT ALL, MEDIAN, approx_quantile, SUMMARIZE ... EXCLUDE. Findings: all_transactions has 22,978,755 rows for 2,426,143 subscribers (median 5 each); 3,339 exact duplicates; transactions_v2 has 361,187 rows before March 2017 but none duplicate v1; expire dates include 1970-01-01 (1,776), 9,840 before 2015 and 38,503 after March 2018; is_cancel = 3.9% of rows, all with auto-renew on; 158,766 rows expire before the transaction date (152,304 are cancels); 0-day plans 872,342; list price 0 for 1,516,957, paid less 867,020, paid more 202; user_logs is one row per msno per day (no duplicates in either file); user_logs covers 2015-01-01 to 2017-02-28 and v2 March 2017; total_secs has ±9.2e15 sentinels, 61,493 negative days, 142,993 over 24 h, median 1.29 h, p99 12.46 h. Notebook ends with a staging-rules summary. **Next:** Josh commits, then M2 step 3 (filter user_logs to the analysis window), the README "Data quality" section, and the M2 PR (Closes #3).

**2026-12-13: M2 step 3 done (pending commit).** Josh chose a 6-month window. `scripts/filter_user_logs.py` (Josh wrote it; after one review round Claude gave the corrected version with line-by-line reasons) writes `data/parquet/user_logs_window.parquet`: user_logs from 2016-10-01 plus all of user_logs_v2, 105,536,715 rows, 2016-10-01 to 2017-03-31, 4.4 GB, verified. Reasoning: a 3-month look-back for expirations in Jan–Mar 2017 allows training on Jan–Feb and testing on March; keeps the daily grain for `fct_daily_usage`. No cleaning applied (raw stays raw; total_secs fixes go in dbt staging). Bugs found in review: unclosed quote, wrong relative paths, `>` dropping Oct 1, check query with no SELECT, no `.show()` in a script. **Next:** commit, then the README "Data quality" section (Claude may draft it in Josh's voice from the notebook 02 summary), then the M2 PR (Closes #3).

**2026-12-13: M2 step 4 done (pending commit and PR).** At Josh's request Claude wrote the README "Data quality" section in his voice (from his own early drafts) following the elements-of-style guide (github.com/sdi2200262/elements-of-style-for-agents; its text was read, not installed). The section covers each table's grain, a table of 8 issues with counts and handling rules, the is_cancel finding, left censoring and class imbalance, and the 6-month log window. Status and Setup (step 5: run both scripts) were updated too. Verifying claims caught one error: all but 10 of 891,984 cancel rows have auto-renew on (not every one); notebook 02 was corrected. The 10–80 age cutoff is still Claude's placeholder for Josh to confirm. **Next:** commit, open the M2 PR (Closes #3), Claude reviews, Josh merges; then M3 (SQL Server 2022 in Docker; Apple Silicon needs Rosetta emulation).

**2026-12-13: M2 done.** PR #14 reviewed (approved; nits: filter script formatting, mixed commit-message mood fixed by squash, PR body should state validation, pin environment.yml versions later) and squash-merged; issue #3 closed. Josh is on `main`. He can explain why Parquet is faster (columnar reads, compression, stored types, row-group skipping) and the row-count reconciliation. Machine check for M3: 16 GB RAM, Docker has 7.7 GB, 130 GB free, Docker running, ODBC Driver 18 not installed yet. **Next:** M3 on branch `m3-sqlserver` (issue #4): step 1 run SQL Server 2022 in Docker with Rosetta and connect from VS Code's mssql extension; SA password goes in `.env`, set by Josh.

**2026-12-14: M3 step 1 done.** Branch `m3-sqlserver`. Docker Desktop 4.56.0 already had Apple Virtualization framework + Rosetta + VirtioFS on by default. Container `sql2022` (mcr.microsoft.com/mssql/server:2022-latest, `--platform linux/amd64`, Developer edition) runs with `-p 1433:1433`, named volume `sql2022-data` for the databases, and `data/` mounted read-only at `/data` for bulk loading in step 3. The SA password is in `.env` (gitignored, verified with `git check-ignore`); the first `docker run` failed because `.env` was an unsaved VS Code tab. VS Code `mssql` extension v1.48.1 connects as `sa` to `localhost` with Trust server certificate; `SELECT @@VERSION` ran. Use the Command Palette's "MS SQL: Add Connection", not the Database Projects button. **Next:** M3 step 2, a T-SQL script (e.g. `sql/01_create_database.sql`) for the database and the `raw`, `staging` and `mart` schemas.

**2026-12-14: M3 step 2 done (pending commit).** `sql/01_create_database.sql` (Josh wrote it) creates `kkbox_warehouse` idempotently (`IF DB_ID(...) IS NULL`), sets RECOVERY SIMPLE so the big load doesn't bloat the log, and creates `raw`, `staging` and `mart` with `IF SCHEMA_ID(...) IS NULL EXEC('CREATE SCHEMA ...')`. He learned GO batches, USE, and why CREATE SCHEMA needs its own batch. Bug found in review: `ALTER DATABASE shop` copied from the toy example (a repeat pattern: check adapted examples for leftover names). Josh reports it runs twice cleanly and the checks pass. Nit left: no `;` after CREATE DATABASE. **Next:** commit, then M3 step 3: raw tables and bulk load (members, train, transactions + v2, user_logs_window at 105.5M rows). Choose a load method (BULK INSERT from the `/data` mount vs Python pyodbc + fast_executemany, which needs ODBC Driver 18); do it in a fresh session.

**2026-12-14: M3 step 3 done (all M3 items ticked; PR pending).** Load method: T-SQL `BULK INSERT` from the read-only `/data` mount (fast, pure T-SQL; pyodbc would have taken hours). BULK INSERT can't read Parquet, so `scripts/export_user_logs_csv.py` (Josh) writes `data/export/user_logs_window.csv` (7.5 GB, 105,536,715 rows, verified by reading it back). `sql/02_create_raw_tables.sql`: 5 raw tables mirroring the files, all columns NULL, INT dates, VARCHAR(44) msno, TINYINT flags, FLOAT total_secs. `sql/03_load_raw.sql`: TRUNCATE + BULK INSERT (FORMAT='CSV', FIRSTROW=2, ROWTERMINATOR='0x0a', TABLOCK) per table, then a UNION ALL row-count check. All 5 counts match M2: members 6,769,473; train 970,960; transactions 21,547,746; transactions_v2 1,431,009; user_logs 105,536,715. The database is about 13 GB. Bugs found in review: gender as BIT, `kkbox_warehous` typo, wrong file names, `raw.TRAILING` from autocomplete, a missing leading slash, and a comma cross join in the count query (would have been 6.6 trillion rows). Unsaved VS Code tabs caused two problems (`.env`, and 02/03 not on disk). Josh asked that pattern fills copy his exact code style (saved to memory). **Next:** push, README Status + Setup step 6 (run container + scripts 01–03), open the M3 PR (Closes #4); then M4 dbt.
