import "server-only"

import { createClient as createSupabaseClient } from "@supabase/supabase-js"

import { publicEnv } from "@/lib/env"
import { requireServiceRoleKey } from "@/lib/env.server"

/**
 * Client dengan service role. Hanya untuk operasi sistem di server
 * (bootstrap, undangan, audit, approval). Mem-bypass RLS.
 */
export function createAdminClient() {
  return createSupabaseClient(
    publicEnv.NEXT_PUBLIC_SUPABASE_URL,
    requireServiceRoleKey(),
    {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    },
  )
}
