import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  // Compatibilidade temporária com .env já criado usando NEXT_PUBLIC_SUPABASE_.
  // Não coloque chaves secretas com esse prefixo.
  envPrefix: ['VITE_', 'NEXT_PUBLIC_SUPABASE_'],
})
