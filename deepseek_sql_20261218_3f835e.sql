-- Rol del usuario
create type user_role as enum ('propietario', 'conductor');

-- Tipo de servicio del vehículo
create type service_type as enum ('particular', 'publico');

-- Estado de una factura
create type invoice_status as enum ('pendiente', 'aprobada', 'rechazada');

-- Categoría de factura (MVP: las más comunes)
create type invoice_category as enum (
  'combustible',
  'peaje',
  'mantenimiento',
  'lavado',
  'multa',
  'otro'
);

-- Tipo de alerta
create type alert_type as enum ('soat', 'tecnomecanica');

-- Estado de alerta
create type alert_status as enum ('activa', 'renovada', 'vencida');

-- Canal de notificación
create type notification_channel as enum ('whatsapp', 'email');

-- Estado de envío de notificación
create type notification_status as enum ('pendiente', 'enviada', 'fallida', 'rebotada');

-- Preferencia de notificación
create type notification_preference as enum ('whatsapp', 'email', 'ambos');