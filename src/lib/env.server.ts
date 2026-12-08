import "server-only"

import { z } from "zod"

const serverEnvSchema = z.object({
  SUPABASE_SERVICE_ROLE_KEY: z.string().min(20).optional(),
  RESEND_API_KEY: z.string().min(10).optional(),
  EMAIL_FROM: z.string().email().optional(),
})

/** Env server opsional; sudah divalidasi formatnya bila diisi. */
export function getServerEnv() {
  return serverEnvSchema.parse({
    SUPABASE_SERVICE_ROLE_KEY:
      process.env.SUPABASE_SERVICE_ROLE_KEY || undefined,
    RESEND_API_KEY: process.env.RESEND_API_KEY || undefined,
    EMAIL_FROM: process.env.EMAIL_FROM || undefined,
  })
}

/**
 * Hanya untuk operasi sistem (bootstrap, invitation, audit, approval).
 * Jangan pernah dipakai di komponen client.
 */
export function requireServiceRoleKey(): string {
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY
  if (!key) {
    throw new Error(
      "SUPABASE_SERVICE_ROLE_KEY belum diset. Operasi ini hanya boleh berjalan di server.",
    )
  }
  return key
}
