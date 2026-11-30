#!/bin/bash
set -euo pipefail

# Search
# https://context7.com/docs/clients/cli
pnpm add -g ctx7@latest
pnpm dlx skills add upstash/context7 \
  --skill find-docs \
  -a codex claude-code -g -y </dev/null

# https://exa.ai/docs/get-started/agent-skills/overview
pnpm dlx skills add exa-labs/agent-skills \
   --skill exa-search exa-contents \
  -a codex claude-code -g -y </dev/null

# UI / React
pnpm dlx skills add vercel-labs/agent-skills \
  --skill vercel-react-best-practices \
  --skill vercel-composition-patterns \
  --skill web-design-guidelines \
  -a codex claude-code -g -y </dev/null

pnpm dlx skills add shadcn/ui --skill shadcn -a codex claude-code -g -y </dev/null

# Backend / Database
pnpm dlx skills add honojs/skills --skill hono -a codex claude-code -g -y </dev/null

pnpm dlx skills add \
  https://github.com/drizzle-team/drizzle-orm/tree/beta/drizzle-kit/skills/drizzle \
  --skill drizzle \
  -a codex claude-code -g -y </dev/null

# Tooling
pnpm dlx skills add antfu/skills \
  --skill pnpm vite \
  -a codex claude-code -g -y </dev/null

pnpm dlx skills add microsoft/playwright-cli \
  --skill playwright-cli \
   -a codex claude-code -g -y </dev/null

# Security
pnpm dlx skills add openai/skills \
  --skill security-best-practices security-threat-model \
  -a codex claude-code -g -y </dev/null

# Cloudflare
pnpm add -g wrangler@latest
pnpm dlx skills add cloudflare/skills \
  --skill cloudflare frameworks-on-cloudflare workers-best-practices wrangler \
  -a codex claude-code -g -y </dev/null
