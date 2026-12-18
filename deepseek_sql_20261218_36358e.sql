create table public.alerts (
  id uuid primary key default uuid_generate_v4(),
  vehicle_id uuid not null references public.vehicles(id) on delete cascade,
  alert_type alert_type not null,
  expiration_date date not null,
  status alert_status not null default 'activa',
  last_notified_at timestamptz,
  notified_days_before int[] default '{}',   -- ej. {30, 15, 7, 0}
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (vehicle_id, alert_type, expiration_date)
);

-- Índices
create index idx_alerts_vehicle on public.alerts(vehicle_id);
create index idx_alerts_type on public.alerts(alert_type);
create index idx_alerts_status on public.alerts(status);
create index idx_alerts_expiration on public.alerts(expiration_date);

create trigger trg_alerts_updated_at
before update on public.alerts
for each row execute function public.set_updated_at();