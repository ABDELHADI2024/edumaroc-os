// Déployer avec JWT vérifié. APP_REDIRECT_URL doit être une URL autorisée dans Supabase Auth.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.8'
Deno.serve(async (req: Request) => {
  const headers = { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': Deno.env.get('APP_ORIGIN') ?? 'null', 'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info', 'Vary': 'Origin' }
  const reply = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers })
  if (req.method === 'OPTIONS') return new Response(null, { headers })
  if (req.method !== 'POST') return reply(405, { error: 'Méthode refusée' })
  const token = req.headers.get('Authorization')
  if (!token?.startsWith('Bearer ')) return reply(401, { error: 'Connexion requise' })
  try {
    const url = Deno.env.get('SUPABASE_URL')!
    const caller = createClient(url, Deno.env.get('SUPABASE_ANON_KEY')!, { global: { headers: { Authorization: token } }, auth: { persistSession: false } })
    const { data: user, error: authError } = await caller.auth.getUser()
    if (authError || !user.user) return reply(401, { error: 'Session invalide' })
    const body = await req.json()
    const { data: invitation, error } = await caller.rpc('edu_provisionner152', { op: 'preparer_invitation', payload: { site: body.site, email: body.email } })
    if (error) return reply(403, { error: 'Invitation refusée' })
    if (invitation.etat === 'active') return reply(409, { error: 'Compte déjà activé' })
    const admin = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false, autoRefreshToken: false } })
    const redirect = new URL(Deno.env.get('APP_REDIRECT_URL')!)
    redirect.searchParams.set('invitation', invitation.id)
    const sent = await admin.auth.admin.inviteUserByEmail(invitation.email, { redirectTo: redirect.toString() })
    if (sent.error) return reply(409, { error: 'Envoi impossible. Vérifier le compte existant ou le service e-mail.', id: invitation.id })
    const mark = await caller.rpc('edu_provisionner152', { op: 'marquer_envoyee', payload: { id: invitation.id } })
    if (mark.error) return reply(502, { error: 'Invitation envoyée, état à vérifier', id: invitation.id })
    return reply(200, { id: invitation.id, etat: 'envoyee' })
  } catch { return reply(500, { error: 'Invitation indisponible' }) }
})
