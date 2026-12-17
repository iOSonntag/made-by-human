# GOAL_PLAN — `byhuman` static site implementation blueprint

Implementation detail for the goal stated in `GOAL.md`. The product is fully specified in
`spec.md`; this document defines **how** to build a first-draft Astro + SST v4 static site for it.

> **Read first:** `spec.md` is the source of truth for product, copy, badges, tools, legal, and
> tone. This plan defines architecture, structure, design direction, and acceptance criteria. Where
> `spec.md` and this plan differ on infra (e.g. `spec.md` mentions `sst.aws.Astro` + a registered
> domain), **this plan wins**: use `sst.aws.StaticSite` and **no domain**.

---

## 1. Overview & non-goals

**Build now (first draft):**

- A static Astro site covering the entire `spec.md` sitemap with real draft copy.
- All three 100%-client-side tools, fully functional.
- An `sst.config.ts` that deploys the static output to S3 + CloudFront (no domain).
- A warm, organic, editorial design produced via the `frontend-design` skill.

**Explicit non-goals (do not build):**

- No backend, database, accounts, uploads, or server runtime — the site offers no service.
- No custom domain, DNS, or ACM certificate. No domain registration.
- No i18n machinery (English only; structure content so translation is possible later).
- No analytics in v1 (privacy-first; Plausible is a documented open item only).
- This is a **first draft** — a human will hand-edit copy, design, and tool details afterward.
  Optimize for editability and clear structure over polish.

## 2. Tech stack

- **Astro** — static output (`output: 'static'`), the default. Content pages are pure static HTML;
  the three tools are client-side islands.
- **Tailwind** — v4, wired via the `@tailwindcss/vite` plugin in `astro.config.mjs` (the modern
  Astro + Tailwind v4 path; not the legacy `@astrojs/tailwind` integration).
- **TypeScript** throughout (`sst.config.ts`, island logic, lib helpers).
- **SST v4** (`sst.aws.StaticSite`) for infra.
- **`@astrojs/sitemap`** for the sitemap; hand-written `robots.txt`.

> During the build, **invoke the `find-docs` skill** to confirm the current SST v4 `StaticSite`
> API, Astro config, and Tailwind v4 setup before writing config — do not rely on memory for exact
> API shapes/version numbers.

## 3. Repository layout

Single Astro app at the repo root plus `sst.config.ts`. Organize so a **non-coding human editor**
can find and change copy without touching components — copy lives in content collections / clearly
named files.

```
sst.config.ts            # SST v4 infra (StaticSite, no domain)
astro.config.mjs         # Astro + @tailwindcss/vite + sitemap
package.json
tsconfig.json
public/                  # robots.txt, favicon, static badge downloads
src/
  layouts/
    BaseLayout.astro       # shared <head>, SEO, header/footer
    ManifestoLayout.astro  # warm/expressive register (landing, badges, about)
    StandardLayout.astro   # restrained RFC register (/standard)
  components/
    ui/                    # Button, Card, Callout, Nav, Footer, CopyButton
    badges/                # BadgeMark (renders either badge), BadgeArt
    sections/              # Hero, BadgePair, PriorArtTable, FaqList, CTA
    seo/                   # SeoHead.astro, JsonLd.astro, AttributionMeta.astro
  content/                 # EDITABLE COPY (Astro content collections)
    config.ts              # collection schemas
    badges/                # made-by-human.md, shaped-by-human.md
    standard/              # v1.0.md (+ annexes), changelog.md
    faq/                   # *.md entries
    about/                 # about.md, transparency-note.md
    legal/                 # imprint.md, privacy.md, terms.md
  pages/                   # routes — mirrors the sitemap (§7)
  tools/
    image-badger/          # island + canvas + claim embedding
    asset-kit/             # island + downloadable artwork manifest
    snippet-generator/     # island + snippet builders
  lib/
    site.ts                # SITE_URL single source of truth (env var)
    claims.ts              # machine-readable claim strings + JSON-LD
    metadata.ts            # claim embedding — prefer c2pa-js, XMP fallback
    badges.ts              # badge metadata (names, ids, variants)
  styles/
    tokens.css             # design tokens (color/type/spacing/radii)
    global.css             # Tailwind entry + base styles
  assets/
    badges/                # SVG + PNG badge artwork, light/dark/mono
    illustrations/         # organic shapes / hero art
```

## 4. SST config (`sst.config.ts`)

- `app(input)` returns: `name: "byhuman"`, `home: "aws"`, `removal: "retain"` (production data
  safety), and `providers: { aws: { profile: "galaxfinity" } }`.
- `run()` creates a single static site, **no `domain` key**:

  ```ts
  new sst.aws.StaticSite("Web", {
    build: { command: "npm run build", output: "dist" },
    environment: {
      PUBLIC_SITE_URL: process.env.PUBLIC_SITE_URL ?? "example.com",
    },
  });
  ```

- **One stage only:** production. Deploy with `sst deploy --stage production`. Document this and
  the `AWS_PROFILE=galaxfinity` expectation (profile is also set in `app()`) in the README.
- No secrets, no functions, no other resources.

## 5. Site URL handling (no hardcoded domain)

- `src/lib/site.ts` exports `SITE_URL = import.meta.env.PUBLIC_SITE_URL ?? "example.com"` and
  derived helpers (`absoluteUrl(path)`, brand string).
- Every canonical tag, Open Graph URL, JSON-LD `url`, sitemap base, `robots.txt` host, and the
  machine-readable `<meta name="attribution" content="…/standard/v1#made-by-human">` is built from
  `SITE_URL`. **Grep for hardcoded domains before finishing — there must be none.**
- The value is injected at build time via the StaticSite `environment` block (§4). Default
  `example.com`; the human flips one env var to go live.

## 6. Design system — warm & organic, editorial

Direction (chosen): take the **human warmth** of the Wilde Möhre reference — warm coral→peach
gradient grounds, earthy organic accent colors, soft organic shapes/blobs, a tactile hand-crafted
feel — but keep layouts **clean, disciplined, and editorial** so the standard reads as credible.
Thematic fit: "human / natural / hand-made" vs. AI.

- **Use the `frontend-design` skill** to generate the actual components and visual language; this
  section is the brief, not the final CSS.
- **Tokens** (`src/styles/tokens.css`): warm neutral paper background; coral/peach primary gradient;
  earthy secondary accents (clay, moss, ochre); ink-dark text. Type: a characterful display face
  for headings + a highly legible humanist body face. Generous spacing, soft radii, subtle grain/
  organic motifs used sparingly.
- **Two registers:** `ManifestoLayout` (landing, badge pages, about) is warm and expressive;
  `StandardLayout` (`/standard`) is restrained and RFC-precise. Same tokens, different density.
- **Responsive** mobile + desktop, lean output, accessible color contrast.

## 7. Sitemap → pages (from `spec.md` §5.1)

| Route | File | Notes |
|---|---|---|
| `/` | `pages/index.astro` | Manifesto landing: the problem, two badges at a glance, CTA |
| `/badges/made-by-human` | `pages/badges/made-by-human.astro` | Meaning, allowed/not-allowed, examples, FAQ |
| `/badges/shaped-by-human` | `pages/badges/shaped-by-human.astro` | + living-standard notice + future community process |
| `/standard` | `pages/standard/index.astro` | Points at current version |
| `/standard/v1.0` | `pages/standard/v1.0.astro` | Normative doc + per-medium annexes + claim formats + changelog |
| `/tools` | `pages/tools/index.astro` | Hub for the three tools |
| `/faq` | `pages/faq.astro` | Cross-cutting questions |
| `/about` | `pages/about.astro` | Mission, steward, prior-art table, roadmap, transparency note |
| `/legal/imprint` | `pages/legal/imprint.astro` | §5 DDG imprint (placeholder details) |
| `/legal/privacy` | `pages/legal/privacy.astro` | Trivial-by-architecture privacy policy |
| `/legal/terms` | `pages/legal/terms.astro` | Self-declaration disclaimer + licenses |

**Tone rules to enforce in copy (`spec.md` §1–2):** use **"self-declaration mark"**, never
"certification"; credibility is qualitative only (**no percentages**); never use the phrase
"Human Authored" as a label; the site is **Shaped by Human**, never claims Made by Human.

## 8. The three tools (fully built, 100% client-side)

All are Astro islands hydrated client-side; **no uploads, no network round-trips**.

1. **Image badger** (`src/tools/image-badger/`): drop/upload an image, processed in-browser via
   `<canvas>` and never sent anywhere. Controls: badge choice, corner (default bottom-right), size,
   margin, light/dark variant. Export PNG/JPEG/WebP with the badge composited and the **claim +
   standard version** embedded (`lib/metadata.ts`, `lib/claims.ts`). For embedding, **prefer the
   C2PA Content Credentials SDK (`c2pa-js`)** so the claim rides as a real content credential;
   fall back to a plain XMP field only where C2PA in-browser embedding is impractical for a format.
   This realizes `spec.md`'s "C2PA-compatible, not C2PA-replacing" intent the state-of-the-art way.
2. **Asset kit** (`src/tools/asset-kit/`): download badge artwork — SVG + PNG at standard sizes,
   light/dark/monochrome variants — plus a short usage page (clear space, minimum size, don'ts).
   Source files live in `src/assets/badges/` and/or `public/`.
3. **Snippet generator** (`src/tools/snippet-generator/`): produce **HTML and Markdown** snippets
   (badge image + link to the badge page + machine-readable meta tag) with copy-to-clipboard.

Badge artwork must be legible at 24px and monochrome-safe (`spec.md` open items / §2).

## 9. SEO & performance

- Per-page `<title>` + meta description, canonical, Open Graph + Twitter cards (`components/seo/`).
- JSON-LD vocabulary for the standard and badges (`lib/claims.ts`); the
  `<meta name="attribution">` machine-readable claim on relevant pages.
- `@astrojs/sitemap` + hand-written `robots.txt`, both built from `SITE_URL`.
- Semantic HTML, accessible landmarks/contrast, responsive mobile + desktop, minimal JS (islands
  only on tool pages), lean cacheable static output.
- **Analytics:** none in v1. Leave a clearly commented seam where Plausible could later drop in.

## 10. Content & legal

- Draft all copy from `spec.md`: manifesto (§1), badge definitions + allowed/not-allowed (§2),
  per-medium annexes (§2.3), standard v1.0 + machine-readable formats + changelog (§4), prior-art
  table (§3), FAQ (§5.1), about + steward + roadmap (§7/§10), and the transparency note that the
  site is the first showcased **Shaped by Human** work (§5.3).
- **Legal** (operator in Germany, `spec.md` §7): imprint (§5 DDG), privacy (no cookies/accounts/
  uploads/embeds; note CloudFront access logs if enabled), terms (self-declaration disclaimer +
  badge usage license + spec license). Use **clearly marked placeholders** for imprint details
  (name, address, contact email) — flagged for the human to fill before launch.
- **Licensing notes** in-repo: badge artwork/names under the custom truthful-use license; spec text
  CC BY-ND 4.0; site code MIT (`spec.md` §4).

## 11. Milestones (adapted from `spec.md` §11)

1. **M1 — Skeleton:** Astro + SST v4 scaffold, Tailwind wired, env-var `SITE_URL`, placeholder
   pages for the full sitemap, `npm run build` green. (No domain wiring — env var instead.)
2. **M2 — Content:** all draft copy + badge artwork placed via content collections.
3. **M3 — Tools:** image badger, asset kit, snippet generator fully functional.
4. **M4 — Polish:** legal pages, finalized machine-readable claims, design pass via
   `frontend-design`, accessibility/perf check.

## 12. Acceptance criteria

- `npm run build` succeeds and emits static `dist/`.
- Every sitemap route (§7) renders correctly on mobile and desktop.
- All three tools work entirely in-browser (no network calls; verify image badger never uploads).
- **Zero hardcoded domains**; all URLs derive from `PUBLIC_SITE_URL` (default `example.com`).
- `sst.config.ts` uses name `byhuman`, profile `galaxfinity`, `sst.aws.StaticSite`, **no domain**,
  production stage only, and passes `PUBLIC_SITE_URL` through `environment`.
- Tone rules honored: "self-declaration mark", no percentages, no "Human Authored" label, site
  badges itself as Shaped by Human only.
- Folder structure is clean and copy is editable without touching component code.
- Output is a coherent **first draft** — explicitly handed off for human hand-editing.
