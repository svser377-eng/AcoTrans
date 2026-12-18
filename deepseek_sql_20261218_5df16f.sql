-- UUIDs
create extension if not exists "uuid-ossp";
-- Encriptación de contraseñas (Supabase ya la maneja en auth, pero por si acaso)
create extension if not exists "pgcrypto";