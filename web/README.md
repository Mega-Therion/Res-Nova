# res-nova-web

The public Res Nova publications portal — where the collected Zenodo
publications of R.W. Yett (Geometrically Ordered Dynamics & Information
Tension) can be browsed and read.

- Next.js 16 (App Router, Cache Components) + Tailwind 4
- Design tokens: `tokens.css` (Res Nova epistemic-tier palette)
- Publication data source: `../docs/publication_registry.yaml`
- Vercel project: `res-nova` (team `chyrho`), root directory `web`,
  connected to `Mega-Therion/Res-Nova`

## Develop

```bash
pnpm install
pnpm dev
```

## Build behavior

`vercel.json` scopes builds to changes under `web/` or
`docs/publication_registry.yaml`; research-only commits do not trigger
deployments.
