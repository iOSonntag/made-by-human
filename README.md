# Made by Human — Attribution Standard Website

The official website for the Made by Human attribution standard, built with Astro + SST v4.

## Development

```bash
npm install
npm run dev       # Start local dev server
npm run build     # Build static output to dist/
npm run preview   # Preview the built output
```

## Deployment

This site deploys to AWS S3 + CloudFront via SST v4. **Deploy to production only:**

```bash
# Set your domain (or leave as example.com for testing)
export PUBLIC_SITE_URL=madebyhuman.world

# Deploy
npx sst deploy --stage production
```

The AWS profile `galaxfinity` is configured in `sst.config.ts`.

## Before launch — checklist

- [ ] Register domain: madebyhuman.world
- [ ] Fill in imprint details: `src/pages/legal/imprint.astro` (search [PLACEHOLDER])
- [ ] Set PUBLIC_SITE_URL to the real domain
- [ ] Review all badge artwork and refine if needed
- [ ] Run accessibility audit
- [ ] Review all copy and tighten

## Structure

- `src/pages/` — all routes (mirrors the sitemap)
- `src/content/` — editable copy (Astro content collections)
- `src/components/` — reusable components
- `src/tools/` — the three client-side browser tools
- `src/lib/` — shared utilities
- `public/badges/` — downloadable badge artwork
- `sst.config.ts` — AWS infrastructure (SST v4)

## License

- Site code: MIT
- Standard text: CC BY-ND 4.0
- Badge artwork: custom truthful-use license (see /legal/terms)
