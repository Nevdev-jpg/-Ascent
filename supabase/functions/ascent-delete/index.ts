// Deploy in the Ascent project as ascent-delete. No client-supplied user IDs.
const cors = {"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, apikey, content-type, x-client-info","Access-Control-Allow-Methods":"POST, OPTIONS","Cache-Control":"no-store"}
const reply = (status:number, body:object) => Response.json(body,{status,headers:cors})
Deno.serve(async (req: Request) => {
 if (req.method==="OPTIONS") return new Response("ok",{headers:cors})
 if (req.method!=="POST") return reply(405,{error:"POST required"})
 const authorization=req.headers.get("Authorization")||""
 if(!authorization.startsWith("Bearer "))return reply(401,{error:"Sign in first."})
 const base=Deno.env.get("SUPABASE_URL")+"/auth/v1"
 const key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")
 const api=Deno.env.get("SUPABASE_ANON_KEY")
 if(!key||!api)return reply(503,{error:"Missing server configuration."})
 try {
  const {code}=await req.json()
  if(typeof code!=="string"||!/^\d{6,10}$/.test(code))return reply(400,{error:"Enter your code."})
  const me=await fetch(base+"/user",{headers:{apikey:api,authorization}})
  if(!me.ok)return reply(401,{error:"Sign in again."})
  const user=await me.json()
  if(!user.id||!user.email_confirmed_at||!user.email||user.is_anonymous)return reply(403,{error:"Verified email required."})
  const check=await fetch(base+"/verify",{method:"POST",headers:{apikey:api,"Content-Type":"application/json"},body:JSON.stringify({email:user.email,token:code,type:"email"})})
  if(!check.ok||(await check.json()).user?.id!==user.id)return reply(403,{error:"Invalid or expired code."})
  const deleted=await fetch(base+"/admin/users/"+encodeURIComponent(user.id),{method:"DELETE",headers:{apikey:key,Authorization:"Bearer "+key}})
  return deleted.ok?reply(200,{deleted:true}):reply(500,{error:"Could not delete the account."})
 }catch{return reply(400,{error:"Cannot process deletion. Check your account before trying again."})}
})
