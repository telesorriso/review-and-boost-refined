insert into public.contacts(full_name, phone) values
  ('Mario Rossi', '+39333111222')
on conflict (phone) do nothing;

-- Appuntamento domani alle 10:00 (genererà 19:00 sera prima, -1h, +2h)
insert into public.appointments(contact_id, contact_name, phone, service, starts_at)
values (null, 'Mario Rossi', '+39333111222', 'Igiene', (now() + interval '1 day')::date + time '10:00');
