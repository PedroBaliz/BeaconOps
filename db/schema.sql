-- Esquema do BeaconOps (PostgreSQL 13+).
-- Pode rodar mais de uma vez: só cria o que ainda não existe.
--   psql "$DATABASE_URL" -f db/schema.sql

-- Cada verificação de URL, avulsa (POST /api/analyze) ou agendada (monitor).
CREATE TABLE IF NOT EXISTS analysis_history (
  id              BIGSERIAL    PRIMARY KEY,
  url             TEXT         NOT NULL,
  status_code     INTEGER,
  latency_ms      INTEGER      NOT NULL CHECK (latency_ms >= 0),
  is_online       BOOLEAN      NOT NULL,
  error           TEXT,
  analysis_status TEXT         NOT NULL CHECK (analysis_status IN ('UP', 'DEGRADED', 'DOWN')),
  summary         TEXT         NOT NULL,
  recommendations JSONB        NOT NULL DEFAULT '[]'::jsonb,
  checked_at      TIMESTAMPTZ  NOT NULL,
  created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Última análise por URL (LATERAL JOIN da lista de monitores) e média de latência das 24 h.
CREATE INDEX IF NOT EXISTS analysis_history_url_checked_at_idx
  ON analysis_history (url, checked_at DESC);

-- Serviços verificados pelo agendador a cada interval_seconds.
CREATE TABLE IF NOT EXISTS monitored_services (
  id               BIGSERIAL    PRIMARY KEY,
  name             VARCHAR(100) NOT NULL,
  url              TEXT         NOT NULL,
  interval_seconds INTEGER      NOT NULL DEFAULT 300 CHECK (interval_seconds BETWEEN 60 AND 86400),
  is_active        BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  next_check_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Busca dos serviços vencidos a cada minuto (getDueMonitoredServices).
CREATE INDEX IF NOT EXISTS monitored_services_due_idx
  ON monitored_services (next_check_at)
  WHERE is_active;
