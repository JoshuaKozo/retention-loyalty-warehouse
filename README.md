# KKBox Subscriber Churn and Retention Project

In this project I will be predicting customer churn using KKBox's churn challenge data set, which covers subscribers of a music streaming app from 2015 to 2017. I'll also build a SQL data warehouse and a dashboard on top of it, so the results are useful to a business.

## Business Question:

Understanding customer churn is essential to any subscription business as keeping a customer you already have is usually much cheaper than finding a new one. A small drop in churn adds up to a lot of revenue over time.

I want to answer four questions:
- Which subscribers are about to cancel?
- Why are they leaving?
- What is it worth to keep them?
- Where are subscribers and revenue heading?

## Data:

This data set comes from the [KKBox Churn Prediction Challenge](https://www.kaggle.com/c/kkbox-churn-prediction-challenge) on Kaggle. KKBox is a large music streaming service in Asia that runs on paid subscriptions, which makes it a close stand-in for any subscription software company. It has four main tables:

- **members:** one row per subscriber (city, age, gender, how and when they signed up)
- **transactions:** every subscription payment (plan length, price, amount paid, auto-renew, cancellations, expiration dates)
- **user_logs:** daily listening activity for each subscriber (songs played, how much of each song, total listening time)
- **train:** whether each subscriber churned

The data isn't included in this repo, since the full set is over 30 GB and the competition rules don't allow sharing it. If you'd like to recreate this project you'll have to download it from Kaggle (steps below). Anything I publish from it will be aggregated, not individual subscriber data.

## Data quality:

Before building anything on top of this data I profiled every table in SQL to check what one row represents, how the tables connect and which values are missing or don't make sense. All of the queries and results are in [notebook 01](notebooks/01_profiling.ipynb) (members and churn labels) and [notebook 02](notebooks/02_profiling_transactions_logs.ipynb) (transactions and listening logs).

Each table is set up the way I expected: one row per subscriber in members and train, one row per payment in transactions and one row per subscriber per day in the listening logs. The values themselves have some problems though, and several of them would throw off the results if I ignored them. I'm leaving the raw data as it is and fixing these issues in the cleaning step of the warehouse, so every rule is written down and tested in one place.

| Issue | How many | How I'll handle it |
|---|---|---|
| Age is missing (stored as 0) or impossible (anywhere from -7,168 to 2,016) | 67% of members | Treat any age outside 10–80 as missing |
| Gender is missing | 65% of members, and 99% of them are also missing an age | Label it "unknown" and test whether a "profile missing" flag predicts churn |
| Subscribers with a churn label but no member record | 11% of labeled subscribers | Keep them in, with age, city and gender unknown |
| Exact duplicate payments | 3,339 rows | Remove the copies so revenue isn't counted twice |
| Expiration dates that can't be right (1970-01-01, before 2015 or as late as 2036) | About 48,000 payments | Treat as missing |
| Plans that last 0 days | 872,342 payments | Leave out of monthly recurring revenue (MRR), since MRR spreads each payment over the length of its plan |
| Plans with a list price of 0 | About 1.5 million payments | Leave out of the discount rate |
| Listening time below 0 or over 24 hours in one day (some values are around ±9 quadrillion seconds) | About 204,000 subscriber-days | Treat as missing |

The cancellation flag is easy to misread. 3.9% of payments are marked as cancellations, and all but 10 of those rows also have auto-renew turned on. This suggests the flag records a subscriber turning off auto-renew, not leaving the service, so I'm not using it to define churn. Instead I'm using KKBox's definition: a subscriber has churned if they don't start a new subscription within 30 days of their current one expiring.

There are also two limits on what this data can show:
- **Payment history only starts in January 2015**, but some members registered as far back as 2004. For those members the first payment in the data isn't their first subscription. Because of this, tenure will come from the registration date, and the cohort analysis (grouping subscribers by the month they started) can't treat January 2015 as a real starting month.
- **Churn is rare.** Only 9% of labeled subscribers churned, so a model that always guessed "stays" would be 91% accurate. I'll judge the churn model on how well it ranks subscribers by risk rather than on accuracy.

The full listening log is 392 million daily rows, which is a lot more than the analysis needs. I kept October 2016 through March 2017, about 106 million rows. That gives three months of listening history before every expiration from January to March 2017, so the model can learn from January and February and then be tested on March.

## Status:

In progress.
- Done: setup (repo, environment and raw data download), business requirements (brief, user stories and KPI definitions), a first look at the data with DuckDB and SQL (Parquet conversion, profiling and data quality) and loading the raw data into SQL Server running in Docker (about 135 million rows, with row counts checked against the source files).
- Next up: building the warehouse with dbt, which is where the data quality rules above get applied and tested.

## Project documents:

- [Business brief](docs/business_brief.md): who this is for, the business questions and the decisions they support
- [User stories](docs/user_stories.md): what each dashboard user needs and how we'll know it's done
- [KPI dictionary](docs/kpi_dictionary.md): one exact definition for every metric

Planned tools: SQL (DuckDB and SQL Server), dbt, Python (pandas, scikit-learn, LightGBM, SHAP), Docker and Power BI.

## Setup to run this project yourself:

You'll need [Anaconda or Miniconda](https://docs.conda.io/), [Docker Desktop](https://www.docker.com/products/docker-desktop/), [Homebrew](https://brew.sh/) (on a Mac) and a free Kaggle account.

1. Clone the repo and build the environment:

   ```bash
   git clone https://github.com/JoshuaKozo/retention-loyalty-warehouse.git
   cd retention-loyalty-warehouse
   conda env create -f environment.yml
   conda activate retention
   ```

2. Sign in to Kaggle and accept the competition rules on the competition's Rules page:

   ```bash
   kaggle auth login
   ```

3. Download the files I use into `data/raw/`:

   ```bash
   for f in members_v3.csv.7z transactions.csv.7z transactions_v2.csv.7z user_logs.csv.7z user_logs_v2.csv.7z train_v2.csv.7z WSDMChurnLabeller.scala; do
     kaggle competitions download kkbox-churn-prediction-challenge -f "$f" -p data/raw
   done
   ```

4. Extract the archives (needs about 40 GB of free space):

   ```bash
   brew install sevenzip
   for f in data/raw/*.7z; do 7zz e "$f" -odata/raw; done
   ```

5. Convert the CSVs to Parquet, then keep the six months of listening logs the analysis uses (run from the project folder, takes a few minutes):

   ```bash
   python scripts/csv_to_parquet.py
   python scripts/filter_user_logs.py
   ```

   The second script should print 105,536,715 rows from 20161001 to 20170331.

6. Start SQL Server 2022 in Docker. On an Apple Silicon Mac, first make sure "Use Rosetta for x86_64/amd64 emulation" is ticked in Docker Desktop under Settings > General, since the SQL Server image is only built for Intel chips. Then create a `.env` file in the project folder with an admin password of your choice (at least 8 characters with upper case, lower case and a number). The file is gitignored so the password never ends up on GitHub.

   ```
   MSSQL_SA_PASSWORD=YourPasswordHere
   ```

   ```bash
   docker run -d --name sql2022 --platform linux/amd64 -e "ACCEPT_EULA=Y" --env-file .env -p 1433:1433 -v sql2022-data:/var/opt/mssql -v "$PWD/data:/data:ro" mcr.microsoft.com/mssql/server:2022-latest
   ```

   This mounts the `data/` folder into the container as read only, so SQL Server can load the files directly. `docker logs sql2022` should end with "SQL Server is now ready for client connections".

7. Load the raw data into SQL Server. `BULK INSERT` can't read Parquet, so first export the listening logs to CSV (about 7.5 GB):

   ```bash
   python scripts/export_user_logs_csv.py
   ```

   Then connect to the server in VS Code with the [SQL Server (mssql) extension](https://marketplace.visualstudio.com/items?itemName=ms-mssql.mssql) (server `localhost`, user `sa`, your password, and trust server certificate turned on) and run the scripts in `sql/` in order:

   - `01_create_database.sql` creates the `kkbox_warehouse` database with `raw`, `staging` and `mart` schemas
   - `02_create_raw_tables.sql` creates one raw table per source file
   - `03_load_raw.sql` bulk loads every file and finishes with a row count for each table

   The listening logs take the longest to load. The row counts at the end should be members 6,769,473, train 970,960, transactions 21,547,746, transactions_v2 1,431,009 and user_logs 105,536,715.
