-- Estrutura recuperada da Cloudflare D1 em 2026-12-07. Sem registros de produção.
-- Aplicar somente em banco vazio de desenvolvimento.

CREATE TABLE agent_events (id INTEGER PRIMARY KEY AUTOINCREMENT, agent TEXT NOT NULL, action TEXT NOT NULL, status TEXT NOT NULL, summary TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')));

CREATE TABLE agent_jobs (id INTEGER PRIMARY KEY AUTOINCREMENT, agent TEXT NOT NULL, prompt TEXT NOT NULL, result TEXT, status TEXT DEFAULT 'created', created_at TEXT DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE agent_skills (id TEXT PRIMARY KEY, label TEXT NOT NULL, description TEXT NOT NULL, instructions TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, updated_at TEXT DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE ai_usage (day TEXT PRIMARY KEY, calls INTEGER NOT NULL DEFAULT 0);

CREATE TABLE collections (id INTEGER PRIMARY KEY AUTOINCREMENT, company TEXT NOT NULL, city TEXT NOT NULL, address TEXT NOT NULL, scheduled_at TEXT NOT NULL, estimated_liters REAL NOT NULL DEFAULT 0 CHECK(estimated_liters>=0), actual_liters REAL CHECK(actual_liters>=0), status TEXT NOT NULL DEFAULT 'agendada' CHECK(status IN ('agendada','realizada','cancelada')), created_at TEXT DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE contact_consent (phone TEXT PRIMARY KEY, consent_source TEXT, consent_at TEXT, consent_scope TEXT, status TEXT NOT NULL DEFAULT 'unknown', last_inbound_at TEXT, updated_at TEXT DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE daily_search (day TEXT PRIMARY KEY, city TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'started', found INTEGER NOT NULL DEFAULT 0, inserted INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE leads (id INTEGER PRIMARY KEY AUTOINCREMENT, company TEXT NOT NULL, normalized_company TEXT NOT NULL, segment TEXT, city TEXT, phone TEXT, website TEXT, source_url TEXT, signals TEXT, score INTEGER DEFAULT 0, pitch TEXT, status TEXT NOT NULL DEFAULT 'pending', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, UNIQUE(normalized_company, city));

CREATE TABLE login_attempts (actor_hash TEXT PRIMARY KEY, window_start INTEGER NOT NULL, failures INTEGER NOT NULL DEFAULT 0);

CREATE TABLE monitors (id TEXT PRIMARY KEY, label TEXT NOT NULL, url TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')));

CREATE TABLE whatsapp_events (event_id TEXT PRIMARY KEY, phone TEXT, direction TEXT, event_type TEXT, created_at TEXT DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE whatsapp_outbox (id INTEGER PRIMARY KEY AUTOINCREMENT, phone TEXT NOT NULL, template_name TEXT NOT NULL, template_lang TEXT NOT NULL, consent_source TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'pending', external_message_id TEXT, error_code TEXT, created_at TEXT DEFAULT CURRENT_TIMESTAMP, updated_at TEXT DEFAULT CURRENT_TIMESTAMP, fingerprint TEXT);

CREATE INDEX idx_agent_events_created ON agent_events(created_at DESC);

CREATE INDEX idx_consent_status ON contact_consent(status);

CREATE UNIQUE INDEX idx_lead_phone ON leads(phone) WHERE phone IS NOT NULL AND phone != '';

CREATE INDEX idx_login_window ON login_attempts(window_start);

CREATE INDEX idx_outbox_created ON whatsapp_outbox(created_at DESC);

CREATE UNIQUE INDEX idx_outbox_fingerprint ON whatsapp_outbox(fingerprint);

CREATE TRIGGER first_contact_only BEFORE INSERT ON whatsapp_outbox WHEN EXISTS(SELECT 1 FROM whatsapp_outbox o WHERE o.phone=NEW.phone) OR EXISTS(SELECT 1 FROM leads n JOIN leads old ON old.normalized_company=n.normalized_company JOIN whatsapp_outbox o ON o.phone=old.phone WHERE n.phone=NEW.phone AND n.normalized_company<>'') OR (SELECT COUNT(*) FROM whatsapp_outbox WHERE date(created_at,'-3 hours')=date('now','-3 hours'))>=25 BEGIN SELECT RAISE(IGNORE); END;
