-- Habilitar RLS en todas las tablas
alter table public.users enable row level security;
alter table public.vehicles enable row level security;
alter table public.invoices enable row level security;
alter table public.alerts enable row level security;
alter table public.notifications enable row level security;
alter table public.notification_logs enable row level security;

-- ===== USERS =====
create policy "users_select_self"
  on public.users for select
  using (auth.uid() = id);

create policy "users_update_self"
  on public.users for update
  using (auth.uid() = id);

-- ===== VEHICLES =====
create policy "vehicles_select_owner_or_driver"
  on public.vehicles for select
  using (auth.uid() = owner_id or auth.uid() = driver_id);

create policy "vehicles_insert_owner"
  on public.vehicles for insert
  with check (auth.uid() = owner_id);

create policy "vehicles_update_owner"
  on public.vehicles for update
  using (auth.uid() = owner_id);

create policy "vehicles_delete_owner"
  on public.vehicles for delete
  using (auth.uid() = owner_id);

-- ===== INVOICES =====
create policy "invoices_select_owner_or_driver"
  on public.invoices for select
  using (
    exists (
      select 1 from public.vehicles v
      where v.id = invoices.vehicle_id
        and (v.owner_id = auth.uid() or v.driver_id = auth.uid())
    )
  );

create policy "invoices_insert_driver"
  on public.invoices for insert
  with check (
    exists (
      select 1 from public.vehicles v
      where v.id = invoices.vehicle_id
        and v.driver_id = auth.uid()
    )
  );

-- Solo el propietario puede aprobar/rechazar
create policy "invoices_update_owner"
  on public.invoices for update
  using (
    exists (
      select 1 from public.vehicles v
      where v.id = invoices.vehicle_id
        and v.owner_id = auth.uid()
    )
  );

-- ===== ALERTS =====
create policy "alerts_select_owner_or_driver"
  on public.alerts for select
  using (
    exists (
      select 1 from public.vehicles v
      where v.id = alerts.vehicle_id
        and (v.owner_id = auth.uid() or v.driver_id = auth.uid())
    )
  );

-- Las alertas se crean/actualizan vía trigger (security definer)
-- No se exponen a escritura directa desde el cliente

-- ===== NOTIFICATIONS =====
create policy "notifications_select_self"
  on public.notifications for select
  using (auth.uid() = user_id);