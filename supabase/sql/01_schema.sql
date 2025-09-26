-- Lascia intatta contacts se già presente; altrimenti la crea compatibile
create table if not exists public.contacts (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  contact_id uuid references public.contacts(id) on delete set null,
  contact_name text not null,
  phone text not null,
  service text not null default 'Visita',
  starts_at timestamptz not null,
  created_at timestamptz not null default now()
);

do $$ begin
  perform 1 from pg_type where typname = 'message_status';
  if not found then
    create type public.message_status as enum ('queued','sending','sent','failed','canceled');
  end if;
end $$;

create table if not exists public.scheduled_messages (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid references public.appointments(id) on delete cascade,
  to_phone text not null,
  text text not null,
  send_at timestamptz not null,
  status public.message_status not null default 'queued',
  sent_at timestamptz,
  provider_message_id text,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.message_templates (
  code text primary key,
  body text not null
);

insert into public.message_templates(code, body) values
  ('reminder_evening_19', 'Ciao {{name}}, ti ricordiamo l\'appuntamento di domani alle {{time}} presso {{clinic}}. Rispondi 1 per confermare, 2 per spostare.'),
  ('reminder_1h', 'Ciao {{name}}, ci vediamo tra un\'ora ({{time}}). Se ritardi o devi spostare, rispondi qui.'),
  ('review_2h_after', 'Ciao {{name}}, com\'è andata oggi? Se ti va lascia una recensione: {{review_link}} Grazie!')
on conflict (code) do nothing;

create or replace function public.tpl_render(body text, name text, time text, clinic text, review_link text)
returns text language sql immutable as $$
  select replace(replace(replace(replace(replace(body,
    '{{name}}', coalesce(name,'')), '{{time}}', coalesce(time,'')), '{{clinic}}', coalesce(clinic,'')),
    '{{review_link}}', coalesce(review_link,'')), '{{review}}', coalesce(review_link,''));
$$;

create or replace function public.get_appointments_by_day(p_day date)
returns table (
  id uuid,
  contact_name text,
  phone text,
  service text,
  starts_at timestamptz
) language sql stable as $$
  select a.id, a.contact_name, a.phone, a.service, a.starts_at
  from public.appointments a
  where a.starts_at >= p_day::timestamptz
    and a.starts_at < (p_day + 1)::timestamptz
  order by a.starts_at asc;
$$;
