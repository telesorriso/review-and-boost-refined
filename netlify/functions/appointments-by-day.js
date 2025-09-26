const { supabase } = require('./_supabase')

exports.handler = async (event) => {
  if(event.httpMethod !== 'GET') return { statusCode: 405, body: 'Method Not Allowed' }
  const date = (event.queryStringParameters && event.queryStringParameters.date) || new Date().toISOString().slice(0,10)
  try{
    const { data, error } = await supabase.rpc('get_appointments_by_day', { p_day: date })
    if(error) throw error
    return { statusCode: 200, body: JSON.stringify({ items: data }) }
  }catch(err){
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) }
  }
}
