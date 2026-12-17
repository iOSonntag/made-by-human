# Made by Human — Product Specification

A guidelines-only website that defines a worldwide, self-declared attribution standard for
human-created work in the age of generative AI. Two badges, a versioned standard, and free
client-side tools to apply them. No service, no verification, no accounts, no backend.

Status: v1 spec, approved direction. Open items are listed at the end.

---

## 1. Mission & positioning

AI-generated content floods every medium, and audiences increasingly cannot tell — so the value
of genuinely human work erodes by association. This initiative gives creators a precise,
citable vocabulary to claim what is theirs: two badges with hard definitions, published as an
open standard that anyone may use for free, including commercially.

**What this is:** a definition. A standard text, badge artwork, and tools to apply both.

**What this is not (anti-goals, stated on the site):**

- Not a certification. Nothing is verified, reviewed, or endorsed. A badge is a public promise
  by the author to their audience — the standard defines exactly what that promise means.
  The word "certification" must never appear in site copy; the term is **self-declaration mark**.
- Not a detection service, registry, or police. There is no enforcement beyond the social cost
  of being caught lying about a precisely defined claim.
- Not anti-AI. The second badge exists precisely because AI-as-a-tool can carry a human's
  creative intent. The enemy is misattribution, not the technology.
- No third badge, ever. A badge for "mostly AI" would dilute both marks. The absence of a badge
  is the third tier.

**Tone rule:** credibility hierarchy is expressed qualitatively only (gold standard / honored
standard / unbadged). No percentages, no "80% credibility" style numbers anywhere in copy.

## 2. The badges

### 2.1 Made by Human (the gold standard)

Claim: **no AI-generated or AI-transformed content appears in the artifact.**

The line is *generative contribution*, not "AI anywhere near the process":

- **Allowed:** AI for research, brainstorming, planning, or critique — provided no AI output is (or in other words AI is allowed to use as long it not directly influenced the result without going through a human brain)
  embedded in the final work. Tools that analyze, flag, or mechanically correct without
  contributing content: spell/grammar checking of the author's own words, capture-device
  internal processing (smartphone ISP pipelines), deterministic filters and effects the author
  applies and controls.
- **Not allowed:** any AI-generated text, image regions, audio, video, or code in the artifact;
  AI rewriting or "enhancing" that substitutes generated content for the author's
  (generative fill, AI upscaling that invents detail, AI paraphrasing, AI translation of the
  final text, autocomplete that writes for you).

When in doubt, the test is: *did an AI system decide what any part of the content is?*
If yes, the work is not Made by Human.

### 2.2 Shaped by Human

Claim: **the artifact reflects the spirit, intent, and creative decisions of its human author
at a granular level — AI executed, the human directed.** The work may be 100% AI-rendered.

The normative principle: AI was used as a tool under continuous human creative control. The
human made the creative decisions throughout — selecting, rejecting, re-prompting, and refining
until the output matched their own vision — rather than delegating the creative act.

- **Does not qualify:** a prompt, however rich or personal, fired once (or a few times) and
  published. Prompting alone is commissioning, not creating.
- **Qualifies (non-normative illustration):** an artist generates an image, then works it over
  region by region — selecting small areas, re-generating each until it matches their vision,
  across effectively the whole canvas — until the result is theirs in every part.
- **Stricter rule for written text:** AI-drafted text may not be adopted wholesale. The final
  wording must have passed through the author's own hand; AI suggestions may inform the text,
  but the text as published must be the author's formulation.

**Living standard:** Shaped by Human is explicitly versioned as evolving. Its definition will
be refined through community discussion (a future feature, announced on the page but not built
in v1). Made by Human is stable by design.

### 2.3 Per-medium annexes

The standard carries short annexes interpreting both badges for: **text, images, music/audio,
video, and code**. Code is deliberately included — developers are a large underserved audience
for this claim. Annexes give 2–3 allowed/not-allowed examples per medium; they interpret the
normative rules, never extend them.

## 3. Prior art & differentiation (published on /about)

| Initiative | What it is | How we differ |
|---|---|---|
| Not By AI (notbyai.fyi) | "≥90% human" badge; commercial use requires paid subscription | True 100% bright line, a second tier for AI-as-tool, free including commercial use, versioned spec |
| Authors Guild "Human Authored" | Registry-backed certification mark, books only, US only | All media, worldwide, no registry, no fees; their de minimis carve-out validates our bright line. Their name is trademarked — we never use the phrase "Human Authored" as a label |
| C2PA / Content Credentials | Cryptographic provenance metadata | Complementary, not competing: C2PA proves *where a file came from*, our badges state *how it was made*. The image tool's metadata is designed to coexist with C2PA |

The site acknowledges prior art respectfully; a standard that pretends to be first looks naive.

## 4. The standard as an artifact

- **Versioned spec** at `/standard/v1.0` — immutable permalink per version, plus `/standard`
  pointing at current. Changes produce a new version and a changelog entry. A badge claim means
  the standard version current at the time of application.
- **Machine-readable claims**, defined in the standard:
  - HTML: `<meta name="attribution" content="madebyhuman.world/standard/v1#made-by-human">`
    (final URL scheme follows the registered domain) and a JSON-LD vocabulary.
  - Images: the badge tool embeds an XMP field carrying the claim and standard version.
  - Framed as C2PA-compatible, not C2PA-replacing.
- **Licensing:** badge artwork and names under a custom usage license — free for any use,
  commercial included, **when the claim is truthful per the standard**; any other use
  prohibited. Spec text under CC BY-ND 4.0 (no modified copies posing as the standard).
  Site code MIT (this repo is public). EU trademark registration: roadmap, not v1.

## 5. Website

### 5.1 Sitemap

| Route | Content |
|---|---|
| `/` | Manifesto landing: the problem, the two badges at a glance, primary CTA to badge pages and tools |
| `/badges/made-by-human` | Meaning, why it matters, allowed / not allowed, examples, per-badge FAQ |
| `/badges/shaped-by-human` | Same structure + living-standard notice + future community process announcement |
| `/standard` → `/standard/v1.0` | The normative document: definitions, per-medium annexes, machine-readable claim formats, changelog |
| `/tools` | Hub for the three v1 tools (below) |
| `/faq` | Cross-cutting questions: "isn't this unverifiable?", "why no third badge?", "is this anti-AI?", edge cases |
| `/about` | Mission, steward (initiative + founder), prior-art comparison, roadmap |
| `/legal/imprint`, `/legal/privacy`, `/legal/terms` | See §7 |

### 5.2 Tone & language

Two registers: manifesto warmth on the landing page, RFC precision in `/standard`. English only
in v1; structure content for later translation but build no i18n machinery.

### 5.3 The site badges itself

The website is published as the first showcased **Shaped by Human** work, with a short
transparency note on /about describing how it was made (AI-built under continuous human
direction). This demonstrates badge 2 and pre-empts the obvious critique. The site never
claims Made by Human.

## 6. Tools (v1 — exactly these three, all 100% client-side)

1. **Image badger** — upload/drop an image (processed in-browser via canvas, never uploaded),
   choose badge, corner (default bottom-right), size and margin, light/dark variant; export
   PNG/JPEG/WebP with the badge composited and the XMP claim embedded.
2. **Asset kit** — download badge artwork: SVG + PNG at standard sizes, light/dark/monochrome
   variants, plus a short usage page (clear space, minimum size, don'ts).
3. **Snippet generator** — HTML and Markdown snippets: badge image + link to the badge page +
   machine-readable meta tag, copy-to-clipboard.

No uploads, no accounts, no server round-trips. Video/audio badging is explicitly deferred.

## 7. Legal (operator is in Germany)

- **Imprint** (§5 DDG): names Oliver as the natural person behind the initiative, with required
  contact details. Site identity: "the Made by Human initiative"; /about names the founder.
- **Privacy policy:** trivial by architecture — no cookies, no accounts, no uploads, no
  third-party embeds. Analytics: none in v1, or Plausible at most (open item). Note CloudFront
  access logs if enabled.
- **Terms of use:** self-declaration disclaimer (no verification, no endorsement, no warranty),
  no liability for third parties' badge claims, badge usage license (§4), spec license.

## 8. Technical architecture

- **Framework:** Astro static site; interactive islands (the three tools) as components with
  client-side JS only. Content pages are pure static HTML.
- **Deployment:** SST v4, `sst.aws.Astro` (static output) → S3 + CloudFront, Route 53 for the
  domain, ACM certificate. No server, no database, no environment secrets at runtime.
- **Repo layout:** this repository, single Astro app at the root plus `sst.config.ts`.
- **Why static:** "no service offered" stays literally true; near-zero cost and attack surface;
  infinitely cacheable.

## 9. Domain

- **`madebyhuman.world`** — unregistered at DNS level as of 2026-06-13, exact name, and the
  TLD restates the mission (a worldwide standard). ~$25/yr. Single domain by decision; name
  protection comes from the trademark roadmap item, not defensive registrations.
- `madebyhuman.org/.com/.net/.io/.eu` are taken or aftermarket-parked; not worth four figures
  for a guidelines site. Availability must be confirmed at the registrar before launch copy
  hard-codes the domain.

## 10. Roadmap (post-v1, announced but not built)

- Community discussion process for evolving Shaped by Human (the living standard).
- EU trademark registration for the badge names/artwork.
- Translations.
- Video/audio badging tools.
- Never: verification services, registries, accounts, a third badge.

## 11. Milestones

1. **M1 — Skeleton live:** Astro + SST v4 scaffold, domain wired, deploy pipeline working,
   placeholder pages for the full sitemap.
2. **M2 — Content:** all copy (landing, badge pages, standard v1.0, FAQ, about), badge artwork.
3. **M3 — Tools:** image badger, asset kit, snippet generator.
4. **M4 — Launch polish:** legal pages, machine-readable claim formats finalized, design pass,
   accessibility/perf check, public.

## Open items

- [ ] Register `madebyhuman.world` (Oliver, at registrar — confirm availability there;
      DNS checks are indicative only).
- [ ] Imprint details (name, address, contact email) — needed before M4.
- [ ] Analytics: none vs. Plausible.
- [ ] Badge visual design direction (stamp/seal aesthetic, legible at 24px, monochrome-safe,
      carries the domain in the artwork) — concepts due in M2.
