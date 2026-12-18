create table public.invoices (
  id uuid primary key default uuid_generate_v4(),
  vehicle_id uuid not null references public.vehicles(id) on delete cascade,
  driver_id uuid not null references public.users(id) on delete restrict,
  category invoice_category not null,
  amount numeric(12,2) not null check (amount > 0),
  invoice_date date not null default current_date,
  photo_url text not null,             -- URL en Supabase Storage
  description text,
  status invoice_status not null default 'pendiente',
  rejection_reason text,
  approved_by uuid references public.users(id) on delete set null,
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Índices
create index idx_invoices_vehicle on public.invoices(vehicle_id);
create index idx_invoices_driver on public.invoices(driver_id);
create index idx_invoices_status on public.invoices(status);
create index idx_invoices_date on public.invoices(invoice_date desc);
create index idx_invoices_vehicle_status on public.invoices(vehicle_id, status);

create trigger trg_invoices_updated_at
before update on public.invoices
for each row execute function public.set_updated_at();

-- Regla: si está rechazada, debe tener motivo
alter table public.invoices
  add constraint chk_rejection_reason
  check (
    (status = 'rechazada' and rejection_reason is not null)
    or (status <> 'rechazada')
  );

-- Regla: si está aprobada, debe tener aprobador y fecha
alter table public.invoices
  add constraint chk_approval_fields
  check (
    (status = 'aprobada' and approved_by is not null and approved_at is not null)
    or (status <> 'aprobada')
  );