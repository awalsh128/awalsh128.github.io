# Cloudflare hosting and the private repo

The site is served by a Cloudflare Worker, so this repository can be private and hold the drafts that used to
live in `awalsh128/awalsh128.github.io.private`. GitHub Pages on the free plan needs a public repository;
Cloudflare doesn't.

The Worker (`wrangler.jsonc`, `cloudflare/worker.js`) serves `public/`. A path with no file there is fetched
from `awalsh128.github.io`, so my repositories' project sites stay at `www.awalsh128.com/<repo>/`. The
`deploy` job in `.github/workflows/hugo.yml` deploys it on every push to `main`.

## Moving over

These are the manual steps, in order. Each says what to check before going on.

### 1. Give the workflow Cloudflare access (before merging)

The deploy job fails without these, so set them before the change that adds it reaches `main`.

1. In Cloudflare, under My Profile > API Tokens, create a token from the "Edit Cloudflare Workers" template,
   limited to this account and the `awalsh128.com` zone.
2. Store it, and the account ID (Workers & Pages overview, right-hand column), in this repository:

   ```sh
   gh secret set CLOUDFLARE_API_TOKEN
   gh variable set CLOUDFLARE_ACCOUNT_ID
   ```

Optionally, try the Worker locally first: `.tools/hugo --gc --minify && npx wrangler@4.176.0 dev`.

### 2. Merge and check the `workers.dev` address

Merging stops the GitHub Pages deploys. Pages keeps serving its last build at `www.awalsh128.com`, so nothing
visible changes yet, but don't publish a post until step 3 is done: it would only reach the Worker.

1. Merge the pull request and watch the run: `gh run watch`.
2. Open the `https://awalsh128-com.<subdomain>.workers.dev` address the deploy step prints. Check the
   homepage, a post, `/feed.xml` and `/resume/`. Project site paths such as `/ts-apt/` redirect to
   `www.awalsh128.com` until the domain moves; that is expected.

### 3. Move the domain

Do these together: the site is unreachable between items 1 and 3.

1. In this repository's Pages settings, remove the custom domain. Left in place, `awalsh128.github.io` keeps
   redirecting to `www.awalsh128.com` and the Worker loops.
2. In Cloudflare DNS for `awalsh128.com`, delete the GitHub Pages records listed under "Remove" in
   `cloudflare/dns-import.zone`: the `CNAME` for `www`, and the four `A` and four `AAAA` records for the bare
   domain. Leave the Search Console `TXT` and the email routing `MX` and SPF records.
3. In Workers & Pages > `awalsh128-com` > Settings > Domains & Routes, add `www.awalsh128.com` as a custom
   domain. Cloudflare creates its DNS record and certificate.
4. Import `cloudflare/dns-import.zone` (DNS > Records > Import and Export), which adds the proxied record for
   the bare domain. Then add a redirect rule (Rules > Redirect Rules) from `awalsh128.com` to
   `https://www.awalsh128.com`, keeping the path and query string, status 301.
5. Check, from a private window: `https://www.awalsh128.com/`, a post, `/feed.xml`, a project site such as
   `/ts-apt/` and a missing path (expect the site's 404 page). Check that `https://awalsh128.com/resume/`
   redirects to `https://www.awalsh128.com/resume/`.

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
- Actions minutes count against the free plan's monthly allowance. The weekly rebuild is well inside it.

Check: `gh run list --limit 1` still deploys on the next push, and `https://www.awalsh128.com/` still loads.

### 5. Merge the drafts repo

Only once step 4 is done. The script checks that the repo is private, and refuses to run otherwise.

1. Pull `main` in both repos and leave both working trees clean.
2. Run `scripts/merge_drafts_repo.sh` on `main`. It merges the drafts repo with its history: drafts go to
   `content/posts/`, its README to `docs/admin.md`, and its old Blogger and Jekyll exports to `archive/`. It
   removes `scripts/publish_draft.sh` and the Octo STS policy the drafts repo's workflow used, and builds the
   site. It lists any post marked `draft: false`, which goes live on the next push.
3. Review with `git log --stat -3`, then `git push origin main`.
4. Delete the "Until the drafts repo is merged" section of `AGENTS.md`, and update `docs/admin.md`'s hosting
   section to say the site is on Cloudflare.
5. Archive the drafts repo so its workflows stop: `gh repo archive awalsh128/awalsh128.github.io.private`.
6. On each machine, delete `hugo.local.toml`, its line in `.git/info/exclude`, and the drafts repo's clone.
