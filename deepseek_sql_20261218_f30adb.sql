-- Insertar un propietario de prueba (primero créalo en auth.users desde Supabase)
-- Suponiendo que el auth user id es '00000000-0000-0000-0000-000000000001'

insert into public.users (id, role, full_name, phone, email, notification_preference, consent_accepted_at)
values (
  '00000000-0000-0000-0000-000000000001',
  'propietario',
  'Carlos Propietario',
  '+573001234567',
  'carlos@example.com',
  'ambos',
  now()
);

-- Insertar un conductor
insert into public.users (id, role, full_name, phone, email, notification_preference, consent_accepted_at)
values (
  '00000000-0000-0000-0000-000000000002',
  'conductor',
  'Juan Conductor',
  '+573009876543',
  'juan@example.com',
  'ambos',
  now()
);

-- Insertar un vehículo (esto crea automáticamente las alertas SOAT y tecno)
insert into public.vehicles (
  owner_id, driver_id, plate, brand, model, year,
  service_type, soat_expiration_date, tecno_expiration_date
) values (
  '00000000-0000-0000-0000-000000000001',
  '00000000-0000-0000-0000-000000000002',
  'ABC123', 'Chevrolet', 'Onix', 2022,
  'particular',
  current_date + interval '20 days',
  current_date + interval '45 days'
);