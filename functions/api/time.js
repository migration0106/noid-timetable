// Cloudflare Pages Function: GET /api/time
// server.js 의 /api/time 과 같은 응답을 Cloudflare 에서 무료로 제공해요.
export function onRequest() {
  return new Response(JSON.stringify({ now: Date.now() }), {
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  });
}
