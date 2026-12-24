// Handles requests that no file in public/ matches: my repositories' project sites, which GitHub Pages hosts.
const PAGES_ORIGIN = "https://awalsh128.github.io";

export default {
  /** Returns the project site's response for this path, or this site's 404 page when there is none. */
  async fetch(request, env) {
    const url = new URL(request.url);
    // Set the parts separately: a path starting with "//" would otherwise choose the host.
    const target = new URL(PAGES_ORIGIN);
    target.pathname = url.pathname;
    target.search = url.search;

    const response = await fetch(new Request(target, request), { redirect: "manual" });
    if (redirectsTo(response, url.host)) {
      // While this repository's Pages site still holds the domain, GitHub sends project sites back here. On a
      // route, a subrequest to the Worker's own host skips the Worker and reaches the DNS record's origin, GitHub.
      return fetch(request);
    }
    if (response.status === 404) {
      return notFound(url, env);
    }
    return keepOnThisHost(response, target, url);
  },
};

function redirectsTo(response, host) {
  const location = response.headers.get("Location");
  return location !== null && new URL(location, PAGES_ORIGIN).host === host;
}

async function notFound(url, env) {
  const page = await env.ASSETS.fetch(new URL("/404", url));
  return new Response(page.body, { status: 404, headers: page.headers });
}

/** Rewrites a redirect to GitHub's host, such as the one adding a trailing slash, to stay on this one. */
function keepOnThisHost(response, target, url) {
  const location = response.headers.get("Location");
  if (!location) {
    return response;
  }

  const destination = new URL(location, target);
  if (destination.hostname !== target.hostname) {
    return response;
  }
  destination.protocol = url.protocol;
  destination.host = url.host;

  const rewritten = new Response(response.body, response);
  rewritten.headers.set("Location", destination.href);
  return rewritten;
}
