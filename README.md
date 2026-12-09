# GTM Analytics (dbt)

An analytics engineering project modelling go-to-market, product usage and security data, built with dbt.
It runs locally on DuckDB and on Snowflake via the `snowflake` target.

## What it does

| Layer | Models |
|---|---|
| Staging | Typed, cleaned views over raw CRM accounts, opportunities, daily credit usage and login events |
| GTM marts | `dim_accounts`, `fct_pipeline_by_month` (pipeline, won revenue, win rate), `fct_consumption_monthly`, `fct_consumption_forecast` (3-month linear trend, fitted in SQL) |
| Security mart | `fct_suspicious_logins`: failed-login bursts and multi-country sign-ins on the same day |
| Data quality | `dq_source_to_target` (row counts vs. counts reported by the source), `dq_usage_anomalies` (rolling 28-day z-score) |

There are 18 tests: unique, not-null, accepted values and referential integrity on the keys, plus singular tests. The singular tests fail the build when:
- the source-to-target row counts don't match;
- the anomaly rate goes above 1% of account-days;
- an opportunity has a negative amount.

## Orchestration

- `dags/gtm_analytics_dag.py`: an Airflow DAG that runs extract → seed → staging → marts → quality tests every day, with retries.
- `.github/workflows/dbt.yml`: runs `dbt build` on every push and pull request, and on a daily cron.

## Run it

```bash
python -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
python scripts/generate_data.py   # deterministic synthetic data
DBT_PROFILES_DIR=. dbt build      # DuckDB
```

To run on Snowflake, `pip install dbt-snowflake`, set `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER` and `SNOWFLAKE_PASSWORD`, then run `DBT_TARGET=snowflake dbt build`.

The data is synthetic and generated with a fixed seed. Anomalies are injected on purpose so the detector has something to find.
