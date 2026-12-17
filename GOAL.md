# Goal — Build the `byhuman` static site (first draft)

Build a deployable **SST v4 + Astro** static site for the **"Made by Human"** attribution standard,
following `spec.md` (the product) and `GOAL_PLAN.md` (the implementation blueprint). Output is a
**well-structured first draft** meant for a human to hand-edit afterward — not the final result.

## Hard constraints

- **Infra:** SST v4, **TypeScript**, `sst.aws.StaticSite` construct → S3 + CloudFront.
- **SST app name:** `byhuman`. **AWS profile:** `galaxfinity`. **Stage:** production only.
- **No custom domain** bound to CloudFront. Use the CloudFront default URL.
- **Site URL** comes from build-time env var `PUBLIC_SITE_URL`, default **`example.com`**, passed
  through StaticSite `environment`. Never hardcode a domain anywhere.
- **Framework:** Astro static output, **Tailwind**, SEO-optimized, responsive (mobile + desktop),
  lean and modern.
- **Design:** warm, organic, hand-crafted *but* clean and editorial. Use the **`frontend-design`
  skill**; reference the Wilde Möhre festival aesthetic for the "natural" direction.
- **Content:** implement everything in `spec.md` (full sitemap + the three client-side tools).

## Definition of done

- Every route in the `spec.md` sitemap exists with draft content.
- All three tools (image badger, asset kit, snippet generator) are functional and 100% client-side.
- `npm run build` succeeds; `sst deploy --stage production` is wired (running it is optional).
- No hardcoded domain; folders are organized so a human editor can navigate and edit easily.

Follow `GOAL_PLAN.md` for full detail. Treat all output as a first draft for human hand-editing.
