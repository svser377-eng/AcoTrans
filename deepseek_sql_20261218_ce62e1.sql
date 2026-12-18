create or replace function public.create_vehicle_alerts()
returns trigger as $$
begin
  -- Alerta SOAT
  insert into public.alerts (vehicle_id, alert_type, expiration_date, status)
  values (new.id, 'soat', new.soat_expiration_date, 'activa');

  -- Alerta tecnomecánica
  insert into public.alerts (vehicle_id, alert_type, expiration_date, status)
  values (new.id, 'tecnomecanica', new.tecno_expiration_date, 'activa');

  return new;
end;
$$ language plpgsql;

create trigger trg_vehicle_alerts
after insert on public.vehicles
for each row execute function public.create_vehicle_alerts();