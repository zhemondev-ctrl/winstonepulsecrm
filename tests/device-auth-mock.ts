/**
 * Shared mock body for `@/lib/device-auth.server`.
 *
 * Phone-endpoint tests replace that module, and route files now call
 * `jsonSafe()` from it. A mock that forgets `jsonSafe` does not fail loudly — the
 * route throws at import time and every assertion reports a confusing
 * "No jsonSafe export" instead of the behaviour under test. Spreading this
 * object keeps the mocks honest and makes the addition visible in one place.
 *
 * `jsonSafe` here is the real contract, not a stub: it runs the handler and turns
 * a throw into the same 503 JSON the production route returns, so a test that
 * expects a 500 from the handler still sees the handler's own Response.
 */
export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
  });
}

export const jsonSafeMock = {
  json: jsonResponse,
  jsonSafe: async (run: () => Promise<Response>, what: string): Promise<Response> => {
    try {
      return await run();
    } catch (error) {
      // eslint-disable-next-line no-console
      console.error(`[agent-api] ${what} failed`, error);
      return jsonResponse(
        {
          error: "Service temporarily unavailable",
          bn: "সার্ভারে সাময়িক সমস্যা — একটু পরে আবার চেষ্টা করুন",
          retryable: true,
        },
        503,
      );
    }
  },
};
