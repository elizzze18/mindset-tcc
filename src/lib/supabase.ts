import { createClient } from '@supabase/supabase-js'

// Vite usa VITE_. O prefixo NEXT_PUBLIC_SUPABASE_ é aceito temporariamente
// para aproveitar arquivos .env já criados em versões anteriores do Mindset.
const env = import.meta.env as Record<string, string | undefined>
const supabaseUrl = (env.VITE_SUPABASE_URL || env.NEXT_PUBLIC_SUPABASE_URL || '').trim()
const supabaseKey = (
  env.VITE_SUPABASE_PUBLISHABLE_KEY ||
  env.VITE_SUPABASE_ANON_KEY ||
  env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
  ''
).trim()

export const isSupabaseConfigured = Boolean(
  supabaseUrl.startsWith('https://') &&
  supabaseUrl.includes('.supabase.co') &&
  supabaseKey &&
  !supabaseKey.includes('COLE_') &&
  !supabaseKey.includes('SUA_CHAVE')
)

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    })
  : null
