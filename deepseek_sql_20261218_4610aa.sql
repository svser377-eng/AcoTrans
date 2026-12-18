create table public.vehicles (
  id uuid primary key default uuid_generate_v4(),
  owner_id uuid not null references public.users(id) on delete cascade,
  driver_id uuid references public.users(id) on delete set null,
  plate text not null unique,          -- Placa: ABC123
  brand text,
  model text,
  year int,
  service_type service_type not null default 'particular',
  soat_expiration_date date not null,
  tecno_expiration_date date not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Índices
create index idx_vehicles_owner on public.vehicles(owner_id);
create index idx_vehicles_driver on public.vehicles(driver_id);
create index idx_vehicles_plate on public.vehicles(plate);
create index idx_vehicles_soat_exp on public.vehicles(soat_expiration_date);
create index idx_vehicles_tecno_exp on public.vehicles(tecno_expiration_date);

create trigger trg_vehicles_updated_at
before update on public.vehicles
for each row execute function public.set_updated_at();

-- Regla: un vehículo debe tener dueño; el conductor es opcional al inicio
-- Regla: la placa debe estar en mayúsculas sin espacios
alter table public.vehicles
  add constraint chk_plate_format check (plate ~ '^[A-Z]{3}[0-9]{3}$');