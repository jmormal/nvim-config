# Render Check

Open this file in nvim and check each section below. Nothing here needs to be
edited — it's a fixture, not a document.

## 1. render-markdown.nvim (text formatting)

- **bold**, *italic*, ~~strikethrough~~, `inline code`
- [ ] unchecked box
- [x] checked box

> A blockquote, to check quote styling.

```lua
-- a fenced code block, to check code-block styling
local ok = true
```

If this section looks like plain unstyled markdown (visible `**`/`#`
characters), render-markdown.nvim isn't active — check `:Lazy` for errors on
that plugin, or run `:checkhealth render-markdown`.

## 2. nabla.nvim (LaTeX)

Put the cursor on the line below and press `<localleader>p`
(`º` is localleader here, so `ºp`):

$$e^{i\pi} + 1 = 0$$

Expected: a floating window pops up showing the typeset equation as an image.
If nothing happens, check `:messages` for `latex`/`dvipng` errors.

## Summary

| Feature          | Plugin          | Pass? |
| ---------------- | ---------------- | ----- |
| Text formatting  | render-markdown.nvim | |
| LaTeX popup      | nabla.nvim        | |
