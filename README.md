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

## Status:

In progress.
- Done: setup (repo, environment and raw data download) and business requirements (brief, user stories and KPI definitions).
- Next up: exploring the data with DuckDB and SQL, converting the raw CSVs to Parquet and writing up any data quality issues.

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
