# Moving to Cloudflare

The site is moving from GitHub Pages to a Cloudflare Worker so this repository can be private. Until the move
is done, every push to `main` deploys to both.

The Worker (`wrangler.jsonc`, `cloudflare/worker.js`) serves `public/`. A path with no file there is fetched
from `awalsh128.github.io`, so my repositories' project sites stay at `www.awalsh128.com/<repo>/`.

## Set up

1. In Cloudflare, create an API token from the "Edit Cloudflare Workers" template.
2. Store it, and the account ID, in this repository. The deploy job is skipped until the ID is set.

   ```sh
   gh secret set CLOUDFLARE_API_TOKEN
   gh variable set CLOUDFLARE_ACCOUNT_ID
   ```

3. Run the deploy (`gh workflow run hugo.yml`), then check the `workers.dev` address it prints. Project site
   paths redirect to the live site until the domain moves.

## Move the domain

Do these together, since the site is unreachable between steps 1 and 3.

1. Remove the custom domain in this repository's Pages settings. Left in place, `awalsh128.github.io` keeps
   redirecting to `www.awalsh128.com` and the Worker loops.
2. In Cloudflare DNS, delete the records for `www` and the bare domain that point at GitHub.
3. Add `www.awalsh128.com` as a custom domain of the Worker.
4. Add a proxied DNS record for the bare domain (`AAAA @ 100::`) and a redirect rule from it to
   `https://www.awalsh128.com`, keeping the path and query string.
5. Check a post, the feed at `/feed.xml`, and a project site such as `/ts-apt/`.

## Afterwards

Remove the Pages deploy from `hugo.yml`, then make the repository private.

- Artifact attestations and CodeQL don't run on a private repository on this plan.
- Actions minutes are limited on a private repository.
