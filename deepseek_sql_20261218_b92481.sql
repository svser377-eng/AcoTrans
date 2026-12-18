create or replace function public.validate_invoice_driver()
returns trigger as $$
declare
  v_driver_id uuid;
begin
  select driver_id into v_driver_id
  from public.vehicles
  where id = new.vehicle_id;

  if v_driver_id is null then
    raise exception 'El vehículo no tiene conductor asignado';
  end if;

  if v_driver_id <> new.driver_id then
    raise exception 'El conductor no está asignado a este vehículo';
  end if;

  return new;
end;
$$ language plpgsql;

create trigger trg_validate_invoice_driver
before insert on public.invoices
for each row execute function public.validate_invoice_driver();