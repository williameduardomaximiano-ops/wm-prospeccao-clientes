-- Estrutura recuperada da Cloudflare D1 em 2026-12-07. Sem registros de produção.
-- Aplicar somente em banco vazio de desenvolvimento.

CREATE TABLE access_periods(company_id TEXT PRIMARY KEY REFERENCES companies(id),valid_until INTEGER NOT NULL DEFAULT 0);

CREATE TABLE billing_portal_keys(company_id TEXT PRIMARY KEY REFERENCES companies(id),key_hash TEXT NOT NULL);

CREATE TABLE companies(id TEXT PRIMARY KEY,name TEXT NOT NULL,segment TEXT NOT NULL,region TEXT NOT NULL,profile TEXT NOT NULL,agents TEXT NOT NULL DEFAULT '[]',created INTEGER NOT NULL);

CREATE TABLE company_briefings(company_id TEXT PRIMARY KEY REFERENCES companies(id),services TEXT NOT NULL DEFAULT '',audience TEXT NOT NULL DEFAULT '',region TEXT NOT NULL DEFAULT '',exclusions TEXT NOT NULL DEFAULT '',keywords TEXT NOT NULL DEFAULT '',daily_limit INTEGER NOT NULL DEFAULT 30 CHECK(daily_limit BETWEEN 1 AND 30),updated INTEGER NOT NULL);

CREATE TABLE integrations(company_id TEXT PRIMARY KEY REFERENCES companies(id),phone_id TEXT UNIQUE NOT NULL,waba_id TEXT NOT NULL,api_version TEXT NOT NULL,encrypted TEXT NOT NULL,verified INTEGER NOT NULL DEFAULT 0,webhook_verified INTEGER NOT NULL DEFAULT 0,last_event INTEGER);

CREATE TABLE invoices(company_id TEXT NOT NULL REFERENCES companies(id),period TEXT NOT NULL,amount_cents INTEGER NOT NULL,due_date TEXT NOT NULL,paid_at INTEGER,PRIMARY KEY(company_id,period));

CREATE TABLE login_limits(bucket TEXT PRIMARY KEY,attempts INTEGER NOT NULL,expires INTEGER NOT NULL);

CREATE TABLE mp_payments(id TEXT PRIMARY KEY,company_id TEXT NOT NULL REFERENCES companies(id),amount_cents INTEGER NOT NULL,status TEXT NOT NULL,due_date TEXT,updated INTEGER NOT NULL);

CREATE TABLE mp_subscriptions(company_id TEXT PRIMARY KEY REFERENCES companies(id),reference TEXT UNIQUE NOT NULL,mp_id TEXT UNIQUE,checkout TEXT,status TEXT NOT NULL,amount_cents INTEGER NOT NULL,updated INTEGER NOT NULL);

CREATE TABLE renewal_orders(id TEXT PRIMARY KEY,company_id TEXT NOT NULL REFERENCES companies(id),amount_cents INTEGER NOT NULL,created INTEGER NOT NULL,checkout TEXT,paid_id TEXT UNIQUE);

CREATE TABLE renewal_receipts(payment_id TEXT PRIMARY KEY,order_id TEXT UNIQUE NOT NULL REFERENCES renewal_orders(id),company_id TEXT NOT NULL REFERENCES companies(id),paid_at INTEGER NOT NULL);

CREATE TABLE subscriptions(company_id TEXT PRIMARY KEY REFERENCES companies(id),amount_cents INTEGER NOT NULL CHECK(amount_cents>0),due_day INTEGER CHECK(due_day BETWEEN 1 AND 28),active INTEGER NOT NULL DEFAULT 1,updated INTEGER NOT NULL);

CREATE TABLE webhook_events(company_id TEXT NOT NULL,event_id TEXT NOT NULL,kind TEXT NOT NULL,received INTEGER NOT NULL,PRIMARY KEY(company_id,event_id,kind));

CREATE TRIGGER apply_renewal AFTER INSERT ON renewal_receipts BEGIN INSERT INTO access_periods(company_id,valid_until) VALUES(NEW.company_id,NEW.paid_at+2592000) ON CONFLICT(company_id) DO UPDATE SET valid_until=max(valid_until,NEW.paid_at)+2592000; UPDATE renewal_orders SET paid_id=NEW.payment_id WHERE id=NEW.order_id; END;

CREATE TRIGGER briefing_limit_insert BEFORE INSERT ON company_briefings WHEN NEW.daily_limit>25 BEGIN SELECT RAISE(ABORT,'daily limit 25'); END;

CREATE TRIGGER briefing_limit_update BEFORE UPDATE ON company_briefings WHEN NEW.daily_limit>25 BEGIN SELECT RAISE(ABORT,'daily limit 25'); END;
