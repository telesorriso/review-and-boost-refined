exports.handler = async () => ({ statusCode: 200, body: JSON.stringify({ ok:true, ts: new Date().toISOString() }) })
