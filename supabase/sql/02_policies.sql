alter table public.appointments enable row level security;
alter table public.scheduled_messages enable row level security;
alter table public.message_templates enable row level security;

create policy if not exists "srw appointments" on public.appointments
  for all using (auth.role() = 'service_role') with check (auth.role() = 'service_role');

create policy if not exists "srw scheduled_messages" on public.scheduled_messages
  for all using (auth.role() = 'service_role') with check (auth.role() = 'service_role');

create policy if not exists "sro message_templates" on public.message_templates
  for select using (true);
