export function renderErrorPage(): string {
  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <title>This page didn't load</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <style>
      body { font: 15px/1.5 system-ui, -apple-system, sans-serif; background: #fafafa; color: #111; display: grid; place-items: center; min-height: 100vh; margin: 0; padding: 1.5rem; }
      .card { max-width: 28rem; width: 100%; text-align: center; padding: 2rem; }
      h1 { font-size: 1.25rem; margin: 0 0 0.5rem; }
      p { color: #4b5563; margin: 0 0 1.5rem; }
      .actions { display: flex; gap: 0.5rem; justify-content: center; flex-wrap: wrap; }
      a, button { padding: 0.5rem 1rem; border-radius: 0.375rem; font: inherit; cursor: pointer; text-decoration: none; border: 1px solid transparent; }
      .primary { background: #111; color: #fff; }
      .secondary { background: #fff; color: #111; border-color: #d1d5db; }
    </style>
  </head>
  <body>
    <div class="card">
      <h1>This page didn't load</h1>
      <p>Something went wrong on our end. You can try refreshing or head back home.</p>
      <div class="actions">
        <button class="primary" onclick="location.reload()">Try again</button>
        <a class="secondary" href="/">Go home</a>
      </div>
    </div>
  </body>
</html>`;
}

/**
 * The 500 response for a caller, in the shape that caller can parse.
 *
 * Machine clients (the Android app, the arena page, every /api route) read the body
 * with .json(). Handing them the HTML page turns a handled server failure into an
 * unhandled parse crash on the device, which is what happened in production before
 * this existed. Browser navigations still get the page, because a person needs words.
 */
export function errorResponseFor(request: Request): Response {
  const path = new URL(request.url).pathname;
  const accept = request.headers.get("accept") ?? "";
  const wantsJson =
    path.startsWith("/api/") || (accept.includes("application/json") && !accept.includes("text/html"));

  if (wantsJson) {
    return new Response(
      JSON.stringify({
        error: "Something went wrong on our side. Please try again.",
        code: "internal_error",
      }),
      { status: 500, headers: { "content-type": "application/json", "cache-control": "no-store" } },
    );
  }

  return new Response(renderErrorPage(), {
    status: 500,
    headers: { "content-type": "text/html; charset=utf-8" },
  });
}
