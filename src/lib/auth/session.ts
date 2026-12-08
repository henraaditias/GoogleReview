import { cache } from "react"
import type { User } from "@supabase/supabase-js"

import { createClient } from "@/lib/supabase/server"

/**
 * User yang sedang login, atau `null`. Divalidasi ke Supabase (bukan
 * sekadar membaca cookie) dan di-cache per request.
 */
export const getCurrentUser = cache(async (): Promise<User | null> => {
  const supabase = await createClient()
  const {
    data: { user },
    error,
  } = await supabase.auth.getUser()

  if (error) {
    return null
  }

  return user
})
