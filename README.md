# WhatsApp Reminder & Review Booster — v7 (refined)

Questa versione implementa esattamente gli orari richiesti:
- **Sera prima alle 19:00** (ora locale Europe/Rome)
- **1 ora prima** dell'appuntamento
- **2 ore dopo** l'appuntamento (per richiesta recensione)

Mantiene la compatibilità con **VPS + bot WhatsApp** già in uso.

## Deploy rapido

1) **Supabase** → esegui nell'ordine:
- `supabase/sql/01_schema.sql`
- `supabase/sql/02_policies.sql`
- `supabase/sql/03_functions.sql`
- `supabase/sql/04_triggers.sql`
- (opzionale) `supabase/sql/05_sample.sql`

2) **Env**
- Copia `.env.example` → `.env`
- Imposta `SUPABASE_SERVICE_ROLE_KEY` (server) su Netlify
- `TZ=Europe/Rome`

3) **Netlify**
- Build: `npm run build`
- Publish: `dist`
- Functions: `netlify/functions`
- Cron `reminders-daily` rimane come fallback (non sostituisce i 3 messaggi principali).

4) **VPS + Bot WhatsApp**
- Legge `scheduled_messages` con `status='queued'` e `send_at <= now()`,
  invia e aggiorna `status='sent'`, `sent_at`, `provider_message_id`.
