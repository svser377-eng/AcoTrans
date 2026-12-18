-- Obtener dashboard del propietario
create or replace function public.get_owner_dashboard(p_owner_id uuid)
returns jsonb as $$
declare
  v_result jsonb;
begin
  select jsonb_build_object(
    'pending_invoices', (
      select count(*) from public.invoices i
      join public.vehicles v on v.id = i.vehicle_id
      where v.owner_id = p_owner_id and i.status = 'pendiente'
    ),
    'pending_amount', (
      select coalesce(sum(i.amount), 0) from public.invoices i
      join public.vehicles v on v.id = i.vehicle_id
      where v.owner_id = p_owner_id and i.status = 'pendiente'
    ),
    'approved_this_month', (
      select coalesce(sum(i.amount), 0) from public.invoices i
      join public.vehicles v on v.id = i.vehicle_id
      where v.owner_id = p_owner_id
        and i.status = 'aprobada'
        and date_trunc('month', i.approved_at) = date_trunc('month', now())
    ),
    'upcoming_alerts', (
      select jsonb_agg(jsonb_build_object(
        'alert_id', a.id,
        'vehicle_plate', v.plate,
        'type', a.alert_type,
        'expiration_date', a.expiration_date,
        'days_left', a.expiration_date - current_date
      ))
      from public.alerts a
      join public.vehicles v on v.id = a.vehicle_id
      where v.owner_id = p_owner_id
        and a.status = 'activa'
        and a.expiration_date <= current_date + interval '30 days'
    )
  ) into v_result;

  return v_result;
end;
$$ language plpgsql security definer;