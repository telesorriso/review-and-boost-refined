const { supabase } = require('./_supabase')

exports.handler = async (event) => {
  if(event.httpMethod !== 'POST') return { statusCode: 405, body: 'Method Not Allowed' }
  try{
    const payload = JSON.parse(event.body||'{}')
    const { contact_id, contact_name, phone, service, starts_at } = payload
    if(!contact_name || !phone || !starts_at){
      return { statusCode: 400, body: JSON.stringify({ error: 'contact_name, phone, starts_at richiesti' }) }
    }
    const { data, error } = await supabase.from('appointments').insert({
      contact_id: contact_id || null,
      contact_name, phone, service: service || 'Visita',
      starts_at
    }).select().single()
    if(error) throw error
    return { statusCode: 200, body: JSON.stringify({ ok:true, appointment: data }) }
  }catch(err){
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) }
  }
}
