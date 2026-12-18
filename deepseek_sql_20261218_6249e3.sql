create table public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  role user_role not null default 'propietario',
  full_name text not null,
  phone text,                          -- WhatsApp (formato internacional: +573001234567)
  email text not null unique,
  notification_preference notification_preference not null default 'ambos',
  consent_accepted_at timestamptz,     -- Ley 1581 de 2022
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Índices
create index idx_users_role on public.users(role);
create index idx_users_email on public.users(email);

-- Trigger para updated_at
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger trg_users_updated_at
before update on public.users
for each row execute function public.set_updated_at();