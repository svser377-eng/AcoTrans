create table public.notifications (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(id) on delete cascade,
  alert_id uuid references public.alerts(id) on delete set null,
  invoice_id uuid references public.invoices(id) on delete set null,
  channel notification_channel not null,
  status notification_status not null default 'pendiente',
  template_name text,                  -- ej. 'invoice_new', 'soat_30d'
  payload jsonb,                       -- datos del mensaje (monto, placa, etc.)
  external_id text,                    -- ID de Twilio / Resend
  error_message text,
  sent_at timestamptz,
  read_at timestamptz,                 -- solo email
  created_at timestamptz not null default now()
);

-- Índices
create index idx_notifications_user on public.notifications(user_id);
create index idx_notifications_alert on public.notifications(alert_id);
create index idx_notifications_invoice on public.notifications(invoice_id);
create index idx_notifications_status on public.notifications(status);
create index idx_notifications_channel on public.notifications(channel);
create index idx_notifications_created on public.notifications(created_at desc);