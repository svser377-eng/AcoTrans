create table public.notification_logs (
  id uuid primary key default uuid_generate_v4(),
  notification_id uuid not null references public.notifications(id) on delete cascade,
  event text not null,                 -- 'queued', 'sent', 'delivered', 'failed', 'read'
  metadata jsonb,
  created_at timestamptz not null default now()
);

create index idx_notif_logs_notification on public.notification_logs(notification_id);