/**
 * The id of the user a Supabase access token belongs to, as Supabase tells it; null when the token is no good.
 * Works with every Supabase JWT signing setup, so the Worker needs no JWT secret.
 */
export async function supabaseUserId(
  token: string,
  supabaseUrl: string,
  publishableKey: string,
  fetcher: typeof fetch = fetch,
): Promise<string | null> {
  if (!token || !supabaseUrl || !publishableKey) return null;
  const res = await fetcher(`${supabaseUrl.replace(/\/$/, "")}/auth/v1/user`, {
    headers: { Authorization: `Bearer ${token}`, apikey: publishableKey },
  });
  if (!res.ok) return null;
  const { id } = (await res.json()) as { id?: string };
  return id || null;
}
