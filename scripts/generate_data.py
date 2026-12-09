"""Generate deterministic synthetic GTM, usage and security data as dbt seeds."""
import csv, random, datetime as dt
from pathlib import Path

random.seed(42)
OUT = Path(__file__).resolve().parent.parent / "seeds"
START = dt.date(2026, 1, 1)
DAYS = 330
REGIONS = ["EMEA", "NA", "APJ", "LATAM"]
SEGMENTS = ["Enterprise", "Mid-Market", "SMB"]
INDUSTRIES = ["Healthcare", "Financial Services", "Retail", "Technology", "Public Sector"]
STAGES = ["Prospecting", "Discovery", "Proposal", "Negotiation", "Closed Won", "Closed Lost"]

def write(name, header, rows):
    with open(OUT / f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f); w.writerow(header); w.writerows(rows)

accounts = []
for i in range(1, 121):
    accounts.append([f"ACC-{i:04d}", f"Account {i}", random.choice(REGIONS),
                     random.choice(SEGMENTS), random.choice(INDUSTRIES),
                     (START + dt.timedelta(days=random.randint(0, 200))).isoformat()])
write("raw_crm_accounts", ["account_id", "account_name", "region", "segment", "industry", "created_at"], accounts)

opps = []
for i in range(1, 401):
    acc = random.choice(accounts)
    created = dt.date.fromisoformat(acc[5]) + dt.timedelta(days=random.randint(0, 90))
    stage = random.choices(STAGES, weights=[15, 15, 15, 10, 25, 20])[0]
    amount = round(random.lognormvariate(10.5, 0.8), 2)
    close = created + dt.timedelta(days=random.randint(20, 120))
    opps.append([f"OPP-{i:05d}", acc[0], stage, amount, created.isoformat(), close.isoformat(),
                 random.choice(["Inbound", "Outbound", "Partner", "Event"])])
write("raw_crm_opportunities", ["opportunity_id", "account_id", "stage", "amount_usd", "created_at", "close_date", "lead_source"], opps)

usage = []
for acc in accounts:
    base = random.uniform(5, 80)
    first = dt.date.fromisoformat(acc[5])
    for d in range(DAYS):
        day = START + dt.timedelta(days=d)
        if day < first:
            continue
        growth = 1 + (day - first).days * 0.002
        weekend = 0.55 if day.weekday() >= 5 else 1
        credits = base * growth * weekend * random.uniform(0.85, 1.15)
        if random.random() < 0.002:  # injected anomalies
            credits *= random.uniform(4, 8)
        usage.append([acc[0], day.isoformat(), round(credits, 3), random.randint(50, 5000)])
write("raw_usage_daily", ["account_id", "usage_date", "credits_used", "query_count"], usage)

events, users = [], [f"user_{i:03d}" for i in range(1, 61)]
countries = ["IE", "US", "GB", "DE", "BR", "IN", "AU"]
for i in range(1, 6001):
    u = random.choice(users)
    ts = dt.datetime.combine(START, dt.time()) + dt.timedelta(minutes=random.randint(0, DAYS * 1440))
    ok = random.random() > 0.06
    events.append([f"EVT-{i:06d}", u, ts.isoformat(sep=" "), random.choice(countries),
                   "success" if ok else "failure", random.choice(["password", "sso", "keypair"])])
write("raw_login_events", ["event_id", "user_name", "event_ts", "country", "outcome", "auth_method"], events)

# Row counts reported by the source system, used for source-to-target validation.
write("source_row_counts", ["table_name", "expected_rows"], [
    ["stg_crm_accounts", len(accounts)], ["stg_crm_opportunities", len(opps)],
    ["stg_usage_daily", len(usage)], ["stg_login_events", len(events)]])
print("seeds written:", len(accounts), len(opps), len(usage), len(events))
