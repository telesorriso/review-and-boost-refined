const { supabase } = require('./_supabase')

exports.handler = async () => {
  try{
    const { data: res, error } = await supabase.rpc('cron_enqueue_for_tomorrow_19h')
    if(error) throw error
    return { statusCode: 200, body: JSON.stringify({ ok:true, stats: res }) }
  }catch(err){
    return { statusCode: 500, body: JSON.stringify({ error: err.message }) }
  }
}
