-- Encuentra alertas que deben notificarse hoy
create or replace function public.enqueue_alert_notifications()
returns void as $$
declare
  r record;
  v_days_before int;
begin
  for r in
    select a.id as alert_id, a.vehicle_id, a.alert_type, a.expiration_date,
           v.owner_id, v.plate,
           a.expiration_date - current_date as days_left
    from public.alerts a
    join public.vehicles v on v.id = a.vehicle_id
    where a.status = 'activa'
      and a.expiration_date >= current_date
      and (a.expiration_date - current_date) in (30, 15, 7, 0)
      and not (a.expiration_date - current_date) = any(a.notified_days_before)
  loop
    v_days_before := r.days_left;

    -- Encolar notificación WhatsApp
    insert into public.notifications (user_id, alert_id, channel, status, template_name, payload)
    values (
      r.owner_id,
      r.alert_id,
      'whatsapp',
      'pendiente',
      'alert_' || r.alert_type::text || '_' || v_days_before || 'd',
      jsonb_build_object(
        'plate', r.plate,
        'expiration_date', r.expiration_date,
        'days_left', v_days_before,
        'alert_type', r.alert_type
      )
    );

    -- Encolar notificación email
    insert into public.notifications (user_id, alert_id, channel, status, template_name, payload)
    values (
      r.owner_id,
      r.alert_id,
      'email',
      'pendiente',
      'alert_' || r.alert_type::text || '_' || v_days_before || 'd',
      jsonb_build_object(
        'plate', r.plate,
        'expiration_date', r.expiration_date,
        'days_left', v_days_before,
        'alert_type', r.alert_type
      )
    );

    -- Marcar como notificado ese día
    update public.alerts
    set notified_days_before = array_append(notified_days_before, v_days_before),
        last_notified_at = now()
    where id = r.alert_id;
  end loop;
end;
$$ language plpgsql security definer;