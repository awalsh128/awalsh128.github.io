# Writing posts

Authoring conventions for `content/posts/`.

## Front matter

Use Hugo and Blowfish keys only: `title`, `summary`, `tags`, `lastmod` for the last meaningful update, and
`slug` for a release post (below). The date comes from the file or folder name, so a `date` key is optional
and doesn't override it. Leave out keys from the old Jekyll and Blogger site (`author`, `toc`, `toc_icon`,
`thumbnail`, `modified_time`, `last_modified_at`, `blogger_*`); nothing reads them. The table of contents is
on for every post via `showTableOfContents` in `hugo.toml`.

Pinning a post to the top of the homepage is covered in AGENTS.md ("Pinned posts").

## Release posts

The site's Worker serves a repository's GitHub Pages site at `/<repo>/` only when no page here has that path,
so a post named after such a repository hides the repository's site. Give it `slug: <repo>-release` in its
front matter and keep the filename. Check whether the repository has a site with
`gh api repos/awalsh128/<repo> --jq .has_pages`.

## Page bundles

A post with its own images is a page bundle instead of a single file: `content/posts/YYYY-MM-DD-slug/index.md`
with the images beside it, referenced by bare filename (e.g. `![alt](diagram.svg)`). The folder name sets the
date and URL the same way, and the images also render in the VSCode Markdown preview.

## Linking to another post

Link by content path with empty link text, e.g. `[](/posts/2026-11-04-safer-curl-bash)` (the file or folder
name under `content/`, with the date and without `.md`; add `#heading` for a section).
`layouts/_default/_markup/render-link.html` fills in the post's title and published URL, so the link survives
title changes. Give link text to override the title. An empty link that isn't a page fails the build.

## References

Cite sources with numbered footnotes (`[^1]`) and define them in a `## References` section at the end of the
post. Hugo renders each marker as an anchor to its reference, with a link back. Use footnotes for sources that
back a claim or quote, and for other projects, tools and docs the post relies on. Keep plain inline links for
the post's own project (its repo, README, issues), for Wikipedia-style definitions of a term, and for links to
other posts here.

Write each reference as `Author(s) (Year). [Title](URL). Venue or site.`, leaving out the year when the page
has none, and add what was read when only part of it was (see `2026-12-01-agentic-ai-is-not-a-multiplier`).
Number footnotes in order of first use and reuse a number for a source cited twice.

```markdown
GitHub Spec Kit[^1] asks about ambiguity before code is written.

## References

[^1]: GitHub. [Spec Kit](https://github.com/github/spec-kit). Toolkit for spec-driven development.
```

## Source files and code blocks

To show a whole source file, put it in the page bundle and use `{{< code-include source="script.sh" >}}`
instead of pasting it into a fenced block. The language defaults to the file extension; override it with
`language="bash"`, and pass Hugo highlight options with `options="linenos=table"`. Add `collapse="true"` to
hide a long file behind a clickable header (or `collapse="open"` to start expanded), with `title="..."` to
change the header from the file name. The file is also published beside the post, so readers can download it.

To collapse a long fenced code block that isn't a bundle file, add attributes to its opening fence, e.g.
` ```yaml {collapse="true" title=".github/workflows/publish.yml"} `. It renders as the same card as
`code-include` (`layouts/partials/code-card.html`, via `layouts/_default/_markup/render-codeblock.html`);
blocks without `collapse` render as before.

## Download archives

To let readers download several bundle files at once, keep them in a folder in the bundle (e.g. `scaffold/`)
and run `scripts/pack_bundle_archives.sh <bundle>/scaffold/` once to create `scaffold.tar.gz` beside it. After
that the pre-commit hook rebuilds the archive whenever files in the folder are staged; don't edit the archive
by hand. Don't start file names in the folder with a dot, since Hugo doesn't publish dotfiles.

## Math

Math uses LaTeX: `$...$` inline and `$$...$$` on their own lines for display. Hugo renders it to KaTeX at
build time (no shortcode or JavaScript needed). Escape a literal dollar sign in prose as `\$`. Units use
siunitx-style macros defined in `layouts/_default/_markup/render-passthrough.html`: `\qty{43.2}{min}`,
`\unit{km/h}`, `\num{43200}`, `\percent` (`\SI` and `\si` also work).

## Callouts

Use GitHub alert syntax (`> [!NOTE]`, `> [!WARNING]`), not shortcodes.

Put the text on the lines below `> [!NOTE]`, never on the same line, and wrap the whole callout in Prettier
ignore comments so Prettier doesn't join the type and text back onto one line:

```markdown
<!-- prettier-ignore-start -->
> [!NOTE]
> The text goes here, wrapped at 110 columns.
<!-- prettier-ignore-end -->
```

## Tags

Tags use a fixed vocabulary; reuse an existing tag before adding a new one, and give each post 1-4 tags. Pick
the language(s) shown in code, then the platform, then the topic:

- Languages: `C`, `C#`, `C++`, `Java`, `PowerShell`, `Python`, `TypeScript`.
- Platforms: `.NET`, `Android`, `Entity Framework`, `GitHub`, `VS Code`.
- Topics: `Agentic AI`, `Algorithms`, `Build Systems`, `Career`, `Compression`, `Computer Science`,
  `Concurrency`, `Data Acquisition`, `Databases`, `Logging`, `Open Source` (project releases), `Performance`,
  `Reliability`, `Security`, `Software Design`, `Static Analysis`, `System Administration`, `Testing`.
- Cross-posting: `Article` marks a post to republish on lykotek.com. Hugo exports these posts to
  `/tags/article/lykotek.json` (`layouts/_default/term.lykotekexport.json`), and each deploy starts
  lykotek.com's sync workflow, which copies them from the live site and publishes them there. It doesn't count
  toward the 1-4 tags. Everything in a tagged post also becomes public on the Lykotek business site, so use it
  only for posts that belong there.

Spell tags exactly as listed; Hugo merges tags case-insensitively into one URL, so `vscode` and `VSCode` would
collide. Add a new topic only when it is the main subject of the post.
