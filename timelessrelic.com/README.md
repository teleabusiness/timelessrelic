# Timeless Relic — Astro

The Timeless Relic website, rebuilt with [Astro](https://astro.build). Same design and copy as the static version, now with reusable components, a real Markdown blog and an RSS feed.

## Run it

```bash
npm install
npm run dev      # local dev server at http://localhost:4321
npm run build    # production build to ./dist
npm run preview  # preview the production build
```

## Structure

```
src/
  components/    Relic.astro, Nav.astro, Footer.astro, Marquee.astro
  layouts/       BaseLayout.astro  (head, nav, footer, shared script)
  pages/         index, about, services, careers, contact
    blog/        index.astro + [...slug].astro (post pages)
    rss.xml.js   RSS feed
  content/
    blog/        Markdown posts  ← add a .md file here to publish
    config.ts    blog schema (title, description, date, draft)
  styles/        global.css
public/          favicon.svg and other static assets
```

## Adding a blog post

Drop a Markdown file in `src/content/blog/`:

```markdown
---
title: "Your title"
description: "One-line summary shown in the list and feed."
date: 2026-07-01
draft: false
---

Your content here…
```

It appears automatically on `/blog`, gets its own page at `/blog/your-file-name`, and shows up in `/rss.xml`. Set `draft: true` to keep it hidden.

## Notes / before going live

- `contact@timelessrelic.com` is used site-wide (footer, contact page, careers, form). Change it there if the address ever moves.
- The contact form opens the visitor's mail client (no backend). Hook it up to a form service (e.g. Formspree) for real submissions.
- Deploys as a fully static site to Netlify, Vercel, Cloudflare Pages, GitHub Pages, etc.
