-- Se ejecuta cada 5 minutos vía pg_cron
select cron.schedule(
  'process_pending_notifications',
  '*/5 * * * *',
  'select net.http_post(
     url:=''https://<tu-proyecto>.supabase.co/functions/v1/process-notifications'',
     headers:=''{"Authorization":"Bearer <service_role_key>"}''::jsonb
   );'
);