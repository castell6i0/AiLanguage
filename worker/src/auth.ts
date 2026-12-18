/**
 * Checks a Supabase access token by asking Supabase who it belongs to.
 * Works with every Supabase JWT signing setup, so the Worker needs no JWT secret.
 */
export async function verifySupabaseUser(
  token: string,
  supabaseUrl: string,
  publishableKey: string,
  fetcher: typeof fetch = fetch,
): Promise<boolean> {
  if (!token || !supabaseUrl || !publishableKey) return false;
  const res = await fetcher(`${supabaseUrl.replace(/\/$/, "")}/auth/v1/user`, {
    headers: { Authorization: `Bearer ${token}`, apikey: publishableKey },
  });
  return res.ok;
}
