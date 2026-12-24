# Cloudflare hosting and the private repo

The site is served by a Cloudflare Worker, so this repository can be private and hold the drafts that used to
live in `awalsh128/awalsh128.github.io.private`. GitHub Pages on the free plan needs a public repository;
Cloudflare doesn't.

The Worker (`wrangler.toml`, `cloudflare/worker.js`) serves `public/`. A path with no file there is fetched
from `awalsh128.github.io`, so my repositories' project sites stay at `www.awalsh128.com/<repo>/`.

Cloudflare builds and deploys it on every push to `main` through its GitHub app (Workers Builds), so GitHub
holds no Cloudflare credential. The build runs `scripts/build_site.sh`, which installs the Hugo version in
`.hugo-version`. `.github/workflows/hugo.yml` only waits for that deploy (it reads `/version.txt`) and then
starts lykotek.com's post sync. Nothing rebuilds on a schedule: the homepage project list and the footer's
copyright year update on the next push.

## Moving over

These are the manual steps, in order. Each says what to check before going on.

### 1. Configure the Cloudflare build (before merging)

The repository is already connected through Cloudflare's GitHub app. In Workers & Pages > the connected
Worker > Settings > Build:

1. Check the Worker's name is `awalsh128-com`, the `name` in `wrangler.toml`. Workers Builds fails when they
   differ; rename one to match.
2. Build configuration: build command `scripts/build_site.sh`, deploy command `npx wrangler@4.176.0 deploy`,
   root directory `/`.
3. Branch control: production branch `main`. Turn off preview builds unless you want a preview of every
   branch.
4. Build variables and secrets: none are needed. Hugo comes from `.hugo-version`, and the build image's Go and
   Python are new enough. Without `gh`, the build uses the committed homepage project list.

Optionally, try the Worker locally first: `scripts/build_site.sh && npx wrangler@4.176.0 dev`.

### 2. Merge and check the `workers.dev` address

Merging stops the GitHub Pages deploys. Pages keeps serving its last build at `www.awalsh128.com`, so nothing
visible changes yet, but don't publish a post until step 3 is done: it would only reach the Worker. Until then
the lykotek.com sync in Actions fails, since it waits for `www.awalsh128.com` to serve the new build.

1. Merge the pull request and watch the build in Workers & Pages > `awalsh128-com` > Deployments.
2. Open the `https://awalsh128-com.<subdomain>.workers.dev` address shown there. Check the homepage, a post,
   `/feed.xml`, `/resume/` and `/version.txt` (the merged commit). Project site paths such as `/ts-apt/`
   redirect to `www.awalsh128.com` until the domain moves; that is expected.
3. In Settings > Domains & Routes, check the route `www.awalsh128.com/*` is listed. If the deploy couldn't add
   it, add it there.

### 3. Move the domain without an outage

The Worker runs on the route `www.awalsh128.com/*` (`wrangler.toml`), which only takes effect while the `www`
DNS record is proxied. Moving traffic is a proxy toggle that can be undone, and GitHub Pages keeps serving
behind Cloudflare until step 4. Project sites keep working throughout: while this repository's Pages site
still holds the domain, the Worker passes their paths to GitHub through the proxied record. Don't stay in this
phase for weeks, since GitHub may fail to renew its certificate for `www` behind the proxy.

1. Prepare. Nothing changes for visitors yet.
   - SSL/TLS > Overview: set the encryption mode to Full (strict), so Cloudflare reaches GitHub over HTTPS.
     With Flexible, GitHub's redirect to HTTPS loops.
   - SSL/TLS > Edge Certificates: check the Universal certificate is active, and turn on Always Use HTTPS.
   - Rules > Redirect Rules: redirect hostname `awalsh128.com` to `https://www.awalsh128.com` with the path,
     keeping the query string, status 301. It only runs on proxied traffic.
2. Cut over. In DNS, set the `www` `CNAME` to Proxied, then the four `A` and four `AAAA` records of the bare
   domain.
3. Check, from a private window: `curl -sI https://www.awalsh128.com/ | grep -i '^server'` says `cloudflare`;
   a post, `/feed.xml`, a project site such as `/ts-apt/` and a missing path (expect the site's 404 page)
   load; `https://awalsh128.com/resume/` redirects to `https://www.awalsh128.com/resume/`. To roll back, set
   the records back to DNS only.
4. Remove the custom domain in this repository's Pages settings. GitHub stops sending project sites back to
   `www.awalsh128.com`, and the Worker fetches them from `awalsh128.github.io` directly. Check `/ts-apt/`
   again.
5. Tidy the bare domain: import `cloudflare/dns-import.zone` (DNS > Records > Import and Export), which adds a
   proxied placeholder record, then delete the GitHub records it lists under "Remove". Add before deleting, so
   the redirect rule always has a proxied record. Leave `www` as a proxied `CNAME`: the route answers before
   it, and replacing it would leave `www` briefly without a record.

### 4. Make the repository private

```sh
gh repo edit awalsh128/awalsh128.github.io --visibility private --accept-visibility-change-consequences
```

What changes:

- GitHub unpublishes this repository's Pages site. My other repositories' project sites keep working.
- GitHub erases the repository's stars and watchers, and detaches any public forks.
- Links to this repository's files on github.com stop working for readers.
- Artifact attestations need GitHub Enterprise Cloud on a private repository, so the workflow no longer makes
  them, and the "safer curl bash" post no longer tells readers to verify them. Its `TODO(andrew):` comments
  mark where to say what replaces that check, if anything.
- CodeQL is gone: code scanning isn't free on a private repository, so its workflow was removed.
- Actions minutes count against the free plan's monthly allowance. Only the short lykotek.com sync runs there
  now.

Check: the next push still builds in Cloudflare, and `https://www.awalsh128.com/` still loads.

### 5. Merge the drafts repo

Only once step 4 is done. The script checks that the repo is private, and refuses to run otherwise.

1. Pull `main` in both repos and leave both working trees clean.
2. Run `scripts/merge_drafts_repo.sh` on `main`. It merges the drafts repo with its history: drafts go to
   `content/posts/`, its README to `docs/admin.md`, and its old Blogger and Jekyll exports to `archive/`. It
   removes the scripts that only served the public repo (`scripts/publish_draft.sh` and the Octo STS policy
   the drafts repo's workflow used, `scripts/wipe_git_history.sh`, and itself), and builds the site. It lists
   any post marked `draft: false`, which goes live on the next push.
3. Review with `git log --stat -3`, then `git push origin main`.
4. Delete the "Until the drafts repo is merged" section of `AGENTS.md`, and update `docs/admin.md`'s hosting
   section to say the site is on Cloudflare.
5. Archive the drafts repo so its workflows stop: `gh repo archive awalsh128/awalsh128.github.io.private`.
6. On each machine, delete `hugo.local.toml`, its line in `.git/info/exclude`, and the drafts repo's clone.
