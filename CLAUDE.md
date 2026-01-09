# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build and Development Commands

This project uses **Bun** as the package manager.

```bash
bun run dev      # Start development server on localhost:3000
bun run build    # Create production build
bun run start    # Start production server
bun run lint     # Run ESLint
```

## Architecture

- **Framework**: Next.js 16.1.1 with App Router (not Pages Router)
- **React**: Version 19.x with Server Components as default
- **Language**: TypeScript with strict mode
- **Styling**: Tailwind CSS v4 with PostCSS
- **Path Alias**: `@/*` maps to project root (e.g., `@/app/page`)

### Directory Structure

- `app/` - Next.js App Router pages and layouts (React Server Components by default)
- `public/` - Static assets served at root URL

## Configuration Notes

- ESLint uses flat config format (v9+) in `eslint.config.mjs`
- TypeScript path alias `@/*` configured in `tsconfig.json`
- Tailwind CSS v4 uses `@import` syntax in CSS files
