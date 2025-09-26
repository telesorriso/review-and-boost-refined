const { supabase } = require('./_supabase')

exports.handler = async (event) => {
  if(event.httpMethod !== 'POST') return { statusCode: 405, body: 'Method Not Allowed' }
  try{
    const payload = JSON.parse(event.body||'{}')
    const { to_phone, text, send_at, meta } = payload
    if(!to_phone || !text || !send_at){
      return { statusCode: 400, body: JSON.stringify({ error: 'to_phone, text, send_at richiesti' }) }
    }
    const { data, error } = await supabase.from('scheduled_messages').insert({
      to_phone, text, send_at, meta: meta || {}, status: 'queued'
    }).select().single()
    if(error) throw error
    return { statusCode: 200, body: JSON.stringify({ ok:true, message: data }) }
  }catch(err){
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) }
  }
}
