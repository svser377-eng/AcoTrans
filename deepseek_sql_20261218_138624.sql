create or replace function public.update_vehicle_alerts()
returns trigger as $$
begin
  -- Si cambió la fecha de SOAT
  if new.soat_expiration_date <> old.soat_expiration_date then
    update public.alerts
    set expiration_date = new.soat_expiration_date,
        status = 'activa',
        notified_days_before = '{}',
        last_notified_at = null
    where vehicle_id = new.id and alert_type = 'soat';
  end if;

  -- Si cambió la fecha de tecnomecánica
  if new.tecno_expiration_date <> old.tecno_expiration_date then
    update public.alerts
    set expiration_date = new.tecno_expiration_date,
        status = 'activa',
        notified_days_before = '{}',
        last_notified_at = null
    where vehicle_id = new.id and alert_type = 'tecnomecanica';
  end if;

  return new;
end;
$$ language plpgsql;

create trigger trg_update_vehicle_alerts
after update on public.vehicles
for each row execute function public.update_vehicle_alerts();