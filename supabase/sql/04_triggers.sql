drop trigger if exists trg_appointments_enqueue on public.appointments;
create trigger trg_appointments_enqueue
after insert on public.appointments
for each row execute function public.trg_appointments_enqueue();
