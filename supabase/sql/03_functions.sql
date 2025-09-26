create or replace function public.enqueue_standard_reminders(p_appointment_id uuid)
returns int language plpgsql as $$
declare
  a record;
  cnt int := 0;
  clinic text := coalesce(current_setting('app.clinic_name', true), 'V Dental');
  review_link text := coalesce(current_setting('app.review_link', true), 'https://g.page/r/CWjVAgPOKNGyEBM/review');
  t19 text; t1 text; tr text;
  send_19 timestamptz;
begin
  select * into a from public.appointments where id = p_appointment_id;
  if not found then return 0; end if;

  -- 19:00 della sera prima (timezone preservata da timestamptz)
  send_19 := date_trunc('day', a.starts_at) - interval '1 day' + time '19:00';

  t19 := public.tpl_render((select body from public.message_templates where code='reminder_evening_19'),
        a.contact_name, to_char(a.starts_at, 'DD/MM HH24:MI'), clinic, review_link);
  t1  := public.tpl_render((select body from public.message_templates where code='reminder_1h'),
        a.contact_name, to_char(a.starts_at, 'HH24:MI'), clinic, review_link);
  tr  := public.tpl_render((select body from public.message_templates where code='review_2h_after'),
        a.contact_name, to_char(a.starts_at, 'HH24:MI'), clinic, review_link);

  insert into public.scheduled_messages(appointment_id, to_phone, text, send_at, status, meta) values
    (a.id, a.phone, t19, send_19, 'queued', jsonb_build_object('kind','reminder_evening_19')),
    (a.id, a.phone, t1 , a.starts_at - interval '1 hour', 'queued', jsonb_build_object('kind','reminder_1h')),
    (a.id, a.phone, tr , a.starts_at + interval '2 hours', 'queued', jsonb_build_object('kind','review_2h_after'));

  get diagnostics cnt = row_count;
  return cnt;
end;
$$;

create or replace function public.trg_appointments_enqueue()
returns trigger language plpgsql as $$
begin
  perform public.enqueue_standard_reminders(new.id);
  return new;
end;
$$;

-- Cron utility: per domani, accoda 19:00 se assente (safe idempotent)
create or replace function public.cron_enqueue_for_tomorrow_19h()
returns jsonb language plpgsql as $$
declare
  d date := (now() + interval '1 day')::date;
  done int := 0;
begin
  insert into public.scheduled_messages(appointment_id, to_phone, text, send_at, status, meta)
  select a.id, a.phone,
         public.tpl_render((select body from public.message_templates where code='reminder_evening_19'),
           a.contact_name, to_char(a.starts_at, 'DD/MM HH24:MI'),
           coalesce(current_setting('app.clinic_name', true),'V Dental'),
           coalesce(current_setting('app.review_link', true),'https://g.page/r/CWjVAgPOKNGyEBM/review')
         ),
         date_trunc('day', a.starts_at) - interval '1 day' + time '19:00',
         'queued',
         jsonb_build_object('kind','reminder_evening_19','cron',true)
  from public.appointments a
  where a.starts_at::date = d
    and not exists (
      select 1 from public.scheduled_messages m
      where m.appointment_id = a.id and (m.meta->>'kind') = 'reminder_evening_19'
    );
  get diagnostics done = row_count;
  return jsonb_build_object('day', d, 'enqueued_19h', done);
end;
$$;
