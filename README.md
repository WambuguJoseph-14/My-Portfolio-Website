# Joseph Wambugu — Portfolio

Personal portfolio for Joseph Wambugu, a DevOps, cloud, and AI automation engineer with 7+ years of IT support experience across AWS, Azure, GCP, and Oracle Cloud.

The site is a single-page React application with client-side page switching, light/dark themes, a floating AI-style assistant, project filtering, and a delivery-architecture diagram.

## Tech stack

- **React 18** + TypeScript (`.tsx`)
- **Vite 6** for dev server and builds
- **Tailwind CSS v4** via `@tailwindcss/vite`
- **Motion** for small entrance animations
- **Lucide React** for icons

## Getting started

```bash
npm install
npm run dev      # start the dev server
npm run build    # build to dist/
npm run preview  # preview the production build
```

## Project structure

```text
.
├─ index.html                 # App shell and metadata
├─ vite.config.ts             # Vite + React + Tailwind
├─ public/
│  ├─ favicon.svg
│  ├─ robots.txt
│  └─ Joseph_Wambugu_Resume.pdf
├─ src/
│  ├─ main.tsx                # React entry point
│  ├─ app/App.tsx             # Pages, data, diagram, and chat assistant
│  └─ styles/                 # Tailwind, theme tokens, fonts
└─ dist/                      # Generated production build
```

## Delivery architecture

The "How I Work" section on the home page visualises one critical path from request intake to monitored operations. Each stage is a boundary, and each hand-off is labelled.

```mermaid
flowchart LR
  subgraph Intake["Intake"]
    direction TB
    A["Requests<br/>email · chat · phone"]
    B["Unified queue<br/>Jira Service Management"]
    A --> B
  end

  subgraph Automate["Automate"]
    direction TB
    C["AI triage<br/>OpenAI · prompt routing"]
    D["Workflow<br/>n8n · Zapier · Make"]
    C --> D
  end

  subgraph Deliver["Deliver"]
    direction TB
    E["Infrastructure<br/>Terraform · Ansible"]
    F["Build & runtime<br/>Docker · Kubernetes"]
    E --> F
  end

  subgraph Operate["Operate"]
    direction TB
    G["Monitoring<br/>Prometheus · Grafana · ELK"]
    H["Feedback<br/>SLO reviews · runbooks"]
    G --> H
  end

  B -- classify --> C
  D -- provision --> E
  F -- observe --> G
  H -. feedback .-> C

  classDef critical fill:#1f6feb,stroke:#0d419d,color:#fff;
  class B,C,F,G critical;
```

**Reading it:** a request lands in a unified queue, is classified and automated, then delivered as infrastructure and a running workload, and finally observed. Monitoring and SLA reviews loop back into triage rules and runbooks.

## Content

All portfolio content (experience, skills, projects, certifications, and contact details) lives in typed constants at the top of `src/app/App.tsx`. Update those arrays to change the site.

## Resume

The downloadable resume is served from `public/Joseph_Wambugu_Resume.pdf`. Replace that file to update the download without changing code.

## Deployment

Run `npm run build` and deploy the generated `dist/` directory to any static host (Netlify, Vercel, GitHub Pages, Cloudflare Pages, or a static bucket).
