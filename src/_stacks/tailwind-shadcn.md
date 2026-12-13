# Stack: Tailwind CSS with shadcn/ui

Shared stack reference (ADR 0038): each hub that declares `tailwind-shadcn` gets this file as
`references/stack-tailwind-shadcn.md`. One section per hub; read the one for the hub you are in.

## Frontend UI

Read when the project has `tailwindcss` in `package.json`, a `components.json` (shadcn/ui), or
`components/ui/`.

Sources: Tailwind CSS v4 docs, "Theme variables", "Dark mode", "Adding custom styles"
(tailwindcss.com/docs, Tailwind 4.1, checked 2026-12-13); shadcn/ui "Theming", "Dark mode", "CLI"
(ui.shadcn.com/docs, re-read 2026-12-13); ibelick `baseline-ui` (Tailwind defaults first, `cn`, `size-*`,
`h-dvh`, no arbitrary z-index, re-read 2026-12-13); `tailwind-merge` 3.x and `class-variance-authority`
0.7 (checked 2026-12-13); `tw-animate-css` (the Tailwind v4 replacement of `tailwindcss-animate`).

### Tokens: one place, both themes

Tailwind v4 is configured in CSS. shadcn/ui puts role tokens on `:root` and `.dark`, in `oklch()`, each
surface with its `-foreground` pair, and maps them to utilities with `@theme inline`:

```css
@import "tailwindcss";
@import "tw-animate-css";
@custom-variant dark (&:is(.dark *));

:root {
  --background: oklch(0.985 0.004 85);  --foreground: oklch(0.22 0.01 85);
  --card: oklch(1 0 0);                 --card-foreground: oklch(0.22 0.01 85);
  --primary: oklch(0.45 0.12 255);      --primary-foreground: oklch(0.98 0 0);
  --muted: oklch(0.95 0.006 85);        --muted-foreground: oklch(0.5 0.01 85);
  --destructive: oklch(0.55 0.2 27);    --border: oklch(0.9 0.006 85);  --ring: oklch(0.45 0.12 255);
  --radius: 0.625rem;
}
.dark {
  --background: oklch(0.17 0.006 85);   --foreground: oklch(0.93 0.004 85);
  --card: oklch(0.21 0.006 85);         --card-foreground: oklch(0.93 0.004 85);
  --primary: oklch(0.72 0.11 255);      --primary-foreground: oklch(0.18 0.02 255);
  --muted: oklch(0.25 0.006 85);        --muted-foreground: oklch(0.7 0.01 85);
  --destructive: oklch(0.68 0.17 25);   --border: oklch(1 0 0 / 12%);   --ring: oklch(0.72 0.11 255);
}
@theme inline {
  --color-background: var(--background); --color-foreground: var(--foreground);
  --color-card: var(--card); --color-card-foreground: var(--card-foreground);
  --color-primary: var(--primary); --color-primary-foreground: var(--primary-foreground);
  --color-muted: var(--muted); --color-muted-foreground: var(--muted-foreground);
  --color-destructive: var(--destructive); --color-border: var(--border); --color-ring: var(--ring);
  --radius-sm: calc(var(--radius) * 0.6); --radius-md: calc(var(--radius) * 0.8); --radius-lg: var(--radius);
  --font-sans: var(--font-body); --font-display: var(--font-display);
}
```

- Components use the role utilities (`bg-card text-card-foreground`, `text-muted-foreground`,
  `border-border`), never palette classes (`bg-white`, `text-gray-500`, `bg-blue-600`) or arbitrary hex
  (`bg-[#1e40af]`): those skip dark mode. A new colour goes in `:root`, `.dark` and `@theme inline`, then
  becomes a utility (`bg-warning`).
- Change the palette by editing the tokens, not by restyling each component. The default neutral base
  (`baseColor` in `components.json`) is a starting point, not a direction: tune hue and accent to the
  plan, or the app looks like every other shadcn app.
- Rescale every radius by changing `--radius`; vary radii by level (`rounded-md` controls,
  `rounded-lg` cards, `rounded-xl` dialogs).
- Tailwind v3 projects (`tailwind.config.js`, `theme.extend.colors` with `hsl(var(--primary))`): keep
  their format; do not mix v3 config and v4 `@theme` in one project.

### Dark mode

- One mechanism: the `.dark` class through `next-themes` (`ThemeProvider attribute="class"
  defaultTheme="system" enableSystem disableTransitionOnChange`), with `suppressHydrationWarning` on
  `<html>`; or `prefers-color-scheme` alone when there is no toggle.
- `dark:` variants are for exceptions; the tokens carry most of the theme. A component full of
  `dark:bg-…` pairs has its colours in the wrong place.

### Components

- Add with the CLI (`npx shadcn@latest add button dialog select`): the code lands in `components/ui/`
  and belongs to the project. Edit variants there, once, rather than overriding classes at every use.
- Variants with `cva` (`variant: default | secondary | outline | ghost | destructive`, `size`), class
  merging with `cn()` (`clsx` and `tailwind-merge`), so a caller's `className` wins over the defaults.
- Use the library's `Select`, `Calendar` with `Popover`, `RadioGroup`, `Switch`, `Checkbox`, `Tabs`,
  `Dialog`, `AlertDialog` (destructive actions), `Sheet`, `Skeleton`, `Sonner` (toasts) instead of raw
  native controls. Primitives come from Radix or Base UI: do not mix both in one interaction.
- Busy buttons: `disabled` plus a spinner icon and the label kept ("Saving…").

### Utilities worth knowing

- Layout: `h-dvh`, `min-h-dvh` (never `h-screen`), `size-10` for squares, `min-w-0` on flex children
  with long text, `@container` and `@md:` variants for container queries, `pb-[env(safe-area-inset-bottom)]`.
- Type: `text-balance` on headings, `text-pretty` on paragraphs, `tabular-nums` on figures, `max-w-prose`
  or `max-w-[65ch]` for reading width, `truncate` and `line-clamp-2` in dense UI.
- Motion: `transition-[opacity,transform]` or `transition-opacity` with `duration-150 ease-out`, never
  `transition-all`; `motion-safe:` and `motion-reduce:` variants for reduced motion; `animate-in fade-in
  zoom-in-95` from `tw-animate-css` on overlays.
- Layers: z-index as theme tokens (`--z-index-modal: 40` in `@theme`, giving `z-modal`), not `z-[9999]`.
- Focus: `focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2` whenever
  `outline-none` is set.

### Pitfalls

- Class names built by string concatenation (`bg-${color}-500`) are not generated: map to full class
  names.
- Conflicting utilities (`p-2 p-4`) without `cn()` resolve by stylesheet order, not by the order written.
- `@apply` everywhere rebuilds CSS-in-classes with none of the benefits; keep it for the base layer.
- Copying a shadcn block as-is ships its placeholder copy and its default look: replace the content and
  check it against the direction.
