# Admin notes

Accounts and settings behind the site. Where another file or dashboard already holds the detail, this links to
it instead of copying it, so there is one place to update. Moved from the private drafts repo on 2026-12-24;
the hosting section describes the site after the move to Cloudflare ([cloudflare.md](cloudflare.md)).

## Hosting and domain

- **Site:** [www.awalsh128.com](https://www.awalsh128.com), served by the Cloudflare Worker `awalsh128-com`
  (`wrangler.toml`, `cloudflare/worker.js`). Cloudflare's GitHub app (Workers Builds) builds it with
  `scripts/build_site.sh` and deploys it on every push to `main`. Settings: Workers & Pages > `awalsh128-com`
  in the [Cloudflare dashboard](https://dash.cloudflare.com/).
- **Project sites:** my other repositories' GitHub Pages sites stay on GitHub. The Worker fetches paths the
  site doesn't have from `awalsh128.github.io`, so they stay at `www.awalsh128.com/<repo>/`.
- **Custom domain:** `www.awalsh128.com`, on the Worker's route `www.awalsh128.com/*` over a proxied DNS
  record. Cloudflare issues and renews the edge certificate (Universal SSL). The bare `awalsh128.com`
  redirects to `www` through a redirect rule.
- **Registrar and DNS:** [Cloudflare](https://dash.cloudflare.com/) for both. The domain is registered through
  2028-04-28.
- **DNS records:** [`cloudflare/dns-import.zone`](../cloudflare/dns-import.zone) lists the records for the
  bare domain and the ones that stay. The zone also has the Google Search Console verification `TXT` and
  Cloudflare email routing (`MX` and SPF).

## Metrics and search

- **Search Console:** property `awalsh128.com`, in [Search Console](https://search.google.com/search-console).
  The site's popular posts list comes from its export; see [site.md](site.md) for the refresh steps.
- **Analytics:** none on the site. The old Universal Analytics property (`UA-169383404-1`) stopped collecting
  in July 2023 and nothing in the site loads a tag.
- **Site search:** Blowfish's built-in search (`enableSearch` in [`hugo.toml`](../hugo.toml)), which needs no
  account. The old Google Custom Search engine is no longer used.

## Comments

- **Disqus:** shortname `andrew-walshs-website`, set in [`hugo.toml`](../hugo.toml). Moderate at
  [andrew-walshs-website.disqus.com/admin](https://andrew-walshs-website.disqus.com/admin/). Renaming a post's
  URL breaks its thread, so keep slugs stable.

## Financial

- **Sponsors:** [GitHub Sponsors](https://github.com/sponsors/awalsh128), linked from the author links in
  `hugo.toml`.
- **Buy Me a Coffee** and **PayPal** donation accounts are no longer linked from the site. Keep or close them
  deliberately: [Buy Me a Coffee](https://www.buymeacoffee.com/awalsh128), [PayPal](https://www.paypal.com).
