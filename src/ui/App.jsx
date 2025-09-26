import React, { useEffect, useState } from 'react'
import { format } from 'date-fns'

const CLINIC = import.meta.env.VITE_CLINIC_NAME || 'Clinic'
const REVIEW_LINK = import.meta.env.VITE_GOOGLE_REVIEW_LINK

function fetchJSON(url, opts={}){
  return fetch(url, { headers: { 'Content-Type': 'application/json' }, ...opts }).then(r=>r.json())
}

export default function App(){
  const [date, setDate] = useState(format(new Date(), 'yyyy-MM-dd'))
  const [list, setList] = useState([])
  const [loading, setLoading] = useState(false)
  const [form, setForm] = useState({
    contact_id: '',
    contact_name: '',
    phone: '',
    service: 'Visita',
    starts_at: ''
  })

  async function load(){
    setLoading(true)
    const data = await fetchJSON(`/.netlify/functions/appointments-by-day?date=${date}`)
    setList(data.items||[])
    setLoading(false)
  }
  useEffect(()=>{ load() }, [date])

  async function createAppointment(e){
    e.preventDefault()
    const res = await fetchJSON('/.netlify/functions/appointments-create', {
      method: 'POST',
      body: JSON.stringify(form)
    })
    if(res.error){ alert(res.error) }
    else{
      setForm({ contact_id:'', contact_name:'', phone:'', service:'Visita', starts_at:'' })
      await load()
      alert('Creato. Reminder accodati: 19:00 sera prima, -1h, +2h.')
    }
  }

  return (
    <div style={{fontFamily:'system-ui, sans-serif', maxWidth:880, margin:'24px auto', padding:'0 16px'}}>
      <h1>{CLINIC} — Agenda & Reminders (v7)</h1>
      <p>Link recensioni: <a href={REVIEW_LINK} target="_blank" rel="noreferrer">{REVIEW_LINK}</a></p>

      <section style={{display:'grid', gap:12}}>
        <div style={{padding:16, border:'1px solid #ddd', borderRadius:12}}>
          <h2>Nuovo appuntamento</h2>
          <form onSubmit={createAppointment} style={{display:'grid', gap:8}}>
            <input placeholder="Contact ID (opzionale)" value={form.contact_id} onChange={e=>setForm(f=>({...f, contact_id:e.target.value}))} />
            <input placeholder="Nome paziente" required value={form.contact_name} onChange={e=>setForm(f=>({...f, contact_name:e.target.value}))} />
            <input placeholder="Telefono (+39...)" required value={form.phone} onChange={e=>setForm(f=>({...f, phone:e.target.value}))} />
            <input placeholder="Servizio" value={form.service} onChange={e=>setForm(f=>({...f, service:e.target.value}))} />
            <input type="datetime-local" required value={form.starts_at} onChange={e=>setForm(f=>({...f, starts_at:e.target.value}))} />
            <button type="submit">Crea + reminders</button>
          </form>
        </div>

        <div style={{padding:16, border:'1px solid #ddd', borderRadius:12}}>
          <h2>Giorno</h2>
          <input type="date" value={date} onChange={e=>setDate(e.target.value)} />
          {loading ? <p>Caricamento…</p> : (
            <ul>
              {list.map(a => (
                <li key={a.id} style={{padding:'8px 0', borderBottom:'1px dashed #ddd'}}>
                  <strong>{new Date(a.starts_at).toLocaleString()}</strong> — {a.contact_name} ({a.phone}) — {a.service}
                </li>
              ))}
              {list.length===0 && <p>Nessun appuntamento.</p>}
            </ul>
          )}
        </div>
      </section>
    </div>
  )
}
