# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal Neovim configuration at `~/.config/nvim`, built on the [LazyVim](https://lazyvim.github.io) starter template. Its center of gravity is LaTeX/academic writing. There is no build, no test suite, and no CI — this is Lua config loaded by Neovim at startup.

## Commands

```bash
# Format (the only lint-ish step). stylua is Mason-installed and NOT on PATH.
~/.local/share/nvim/mason/bin/stylua .

# Verify the config still loads cleanly — the closest thing to a test.
nvim --headless "+q"
nvim --headless "+Lazy! sync" +qa
```

In-editor: `:Lazy` (sync/update/clean), `:LazyExtras` (owns `lazyvim.json` — never hand-edit that file), `:LazyHealth`.

`lazy-lock.json` is tracked in git; commit it alongside any plugin change.

## Architecture

**Entry chain.** `init.lua` → `lua/config/lazy.lua` bootstraps lazy.nvim, imports `lazyvim.plugins`, then auto-imports every file under `lua/plugins/`. Custom plugins default to `lazy = false`.

**Only `options.lua`, `keymaps.lua`, and `autocmds.lua` under `lua/config/` are auto-loaded.** Anything else in that directory is inert unless explicitly `require`d, and nothing requires it:
- `lua/config/latex.lua` is a near-verbatim dead copy of the LaTeX block in `autocmds.lua`. Only the copy in `autocmds.lua` runs. The one thing `latex.lua` adds — a `<localleader>v` → `:VimtexView` map — therefore does nothing. Edit `autocmds.lua`.
- `lua/config/center.lua` is empty.

**Theming is externally managed by Omarchy.** `lua/plugins/theme.lua` is a *tracked symlink* → `~/.config/omarchy/current/theme/neovim.lua`, so the active colorscheme changes out from under the repo when Omarchy switches themes. Three pieces cooperate:
- `all-themes.lua` preloads ~11 colorscheme plugins as `lazy = true`, so whichever one the symlink names is already available.
- `omarchy-theme-hotreload.lua` listens for `User LazyReload`, purges the theme plugin's Lua modules from `package.loaded`, re-applies the colorscheme, then re-sources `plugin/after/transparency.lua`.
- `plugin/after/transparency.lua` strips `bg` from ~45 highlight groups. It is re-sourced on every theme swap, so transparency tweaks belong there and nowhere else.

**Telescope is not the picker.** LazyVim defaults to `snacks.picker`, and the `editor.telescope` extra is *not* enabled in `lazyvim.json`. Telescope is installed only because this repo's own specs (`zotero.lua`, `bibtex-telescope.lua`, `telescope_latex.lua`) request it non-optionally. Consequence: there are no LazyVim Telescope keymaps, so every one here is hand-written — `<leader>sz` at the bottom of `autocmds.lua` (global, for the markdown/quarto filetypes zotero also supports), plus the tex-local `ºs*` pair below.

**The LaTeX thread runs through many files.** Changing LaTeX behavior usually means touching more than one:
- `lua/plugins/latex.lua` — vimtex with latexmk (`-shell-escape` enabled), sioyek as viewer, texlab LSP with chktex.
- `lua/config/autocmds.lua` — `<localleader>b` / `<localleader>i` smart bold/italic toggles that query `vimtex#cmd#get_current()` to decide between wrapping the word and unwrapping the surrounding command.
- `lua/config/options.lua` — `maplocalleader = "º"`.
- `telescope_latex.lua` and `editor.lua` filter the *same* list of LaTeX build artifacts (`.aux`, `.bbl`, `.synctex.gz`, …) in Telescope and neo-tree respectively. Keep the two lists in sync.
- `zotero.lua` / `bibtex-telescope.lua` for citations, `img-clip.lua` for pasting figures. telescope-bibtex is set to `context = true` so it reads `\addbibresource{}` from the buffer instead of only scanning the cwd.
- `latex.lua` also sets `vimtex_quickfix_ignore_filters` (over/underfull boxes, font-shape noise) and registers `latexindent` with conform. Undefined-`\ref` warnings are deliberately left unfiltered. `latexindent` needs the Perl modules `YAML::Tiny` and `File::HomeDir` (`pacman -S perl-yaml-tiny perl-file-homedir`). It does more than re-indent: it pads `&` alignment columns in `align`/`tabular`, which inflated `RTI_SND/models/base_new.tex` from 29KB to 48KB. Changes are whitespace-only (verified by stripping all whitespace and diffing; neither thesis uses verbatim-like environments), so rendered output is unaffected.
- **Format-on-save is off for `tex`** (`vim.b.autoformat = false` in the `tex` FileType autocmd). latexindent takes ~5s on a 30KB math-heavy file, well past LazyVim's 3s default, so saves would block and time out. Format on demand with `<leader>cf`; the conform timeout is raised to 15s in `latex.lua` for that.
- **Completion in `.tex` comes from texlab + VimTeX's omnifunc, not from `latex_symbols`.** `lang.julia` registers `cmp-latex-symbols` as a *global* blink source; it answers with ~200 unicode entries in any context, which buried real completions at `\ac{`, `\cite{` and friends. `latex.lua` disables it for `tex`/`plaintex` and, elsewhere, restricts it to a `\command` context. It also adds blink's built-in `omni` source for `tex` (VimTeX only exposes its completion through `omnifunc`, which blink otherwise ignores) -- that is what supplies `\cite{` keys and package-aware command completion. Acronym *keys* at `\ac{` come from texlab, which parses the `acronym` package's `\acro{}`; VimTeX's own glossary completer only knows the glossaries-package macros.
- **Spell is on for `tex`, English.** LazyVim's `wrap_spell` autocmd covers `text`/`plaintex`/`markdown`/`typst`/`gitcommit` but *not* `tex`, so `.tex` buffers get neither spell nor wrap by default. `autocmds.lua` sets `spell` + `spelllang=en` for them; wrap is deliberately left off.
- `lua/bibutils.lua` — standalone BibTeX parser (brace-counting, not line regexes) used only by `zotero.lua`. Also holds `from_zotero`, which replaces the plugin's `entry_to_bib_entry` so appended entries use biblatex types and fields (`@article`, `journal`) instead of Zotero's (`@journalArticle`, `publicationTitle`). See *Citation upsert* below.

**Citation upsert.** telescope-zotero.nvim only appends to the `.bib`, and it *skips* the append when it thinks the citekey is already present, so a re-cited entry never picks up edits made in Zotero. `zotero.lua` works around this by hooking `insert_key_formatter` — which the plugin calls *before* it reads or writes the `.bib` — to delete the stale entry first, turning the append into an upsert. Two things to know before changing it:
- The workaround depends on that call order inside the plugin's `insert_entry`. If a plugin update reorders it, citations stop refreshing; `:BibTidy` is the fallback (it collapses duplicates, keeping the last).
- The plugin's own guard is `string.match(line, citekey)` — an unanchored Lua *pattern*, not a literal. A new key that is a substring of an existing one (`smith2020` vs `smith2020a`) is still wrongly skipped. `bibutils.remove_entry` matches keys exactly and does not mask this.

`remove_entry` splices exact byte ranges, so comments survive; `dedupe` (only `:BibTidy`) re-serialises and **drops anything that is not an `@type{...}` entry**.

**Two competing cursor-centering implementations.** `centerer.lua` installs `stay-centered.nvim` but with `enabled = false`. The live one is the hand-rolled `StayAtRatio` in `autocmds.lua` (0.25 ratio, `scrolloff = 0`, toggled by `<leader>ut` / `:StayAtRatioToggle`). Both carry the same `skip_filetypes` list — change both or neither.

**Sioyek's synctex mode is a toggle, off by default.** `~/.config/sioyek/prefs_user.config` enables it per-session via `startup_commands toggle_custom_color;toggle_synctex` (semicolon-separated). Its `inverse_search_command` uses VimTeX's headless form (`nvim --headless -c "VimtexInverseSearch %2 '%1'"`), which needs no fixed socket and routes to whichever nvim has the file open — do not point it at a hardcoded `--server` path.

**Multi-file projects need a `.latexmain` marker.** VimTeX resolves the root document per-buffer; without a marker it treats the *current* chapter as the root, so `ºll` from `Introduction.tex` tries to compile that file standalone and fails. Drop an empty `main.tex.latexmain` next to `main.tex` in each project (done for the RTI thesis).

**Citation keymaps live under `<localleader>s`.** VimTeX owns all 22 of its mappings under `<localleader>l`, so `<localleader>s` was claimed as a sibling namespace for citations: `ºsz` (Zotero library) and `ºsb` (project `.bib`); `ºw` is `:VimtexCountWords`. Both are buffer-local, set in the `tex` FileType autocmd in `autocmds.lua` next to `ºb`/`ºi`. Check `<localleader>l*` for collisions before adding more.

**Non-obvious keymaps.** `'` and `` ` `` are swapped globally in `keymaps.lua`. `flash.lua` claims `s`/`S` but explicitly removes `s` from operator-pending mode (`{ "s", mode = "o", false }`) so nvim-surround's `ds`/`cs` keep working.

## Conventions and known rough edges

- **Extend LazyVim-managed plugins with `opts`, not `config`.** A bare `config` replaces lazy.nvim's default handler and silently drops all merged `opts`. `zotero.lua` used to do this to `telescope.nvim` — it never called `telescope.setup()`, so `file_ignore_patterns` from `telescope_latex.lua` were silently dropped. It now registers the extension from its *own* spec with `telescope.nvim` as a `dependencies` entry, which is the correct pattern. Don't reintroduce a `config` on `telescope.nvim`.
- **lazy.nvim uses `dependencies`, not packer's `requires`.** `bibtex-telescope.lua` uses `requires`, which lazy.nvim silently ignores (no warning). It happens to work here only because the plugin is named directly, but the dependency it declares is not enforced.
- **Indentation is inconsistent with `stylua.toml`** (2 spaces, 120 cols). `transparency.lua`, `omarchy-theme-hotreload.lua`, `disable-news-alert.lua`, and `snacks-animated-scrolling-off.lua` are tab-indented. Match the file you are editing rather than reformatting the repo.
- `lua/plugins/example.lua` is the stock LazyVim sample and short-circuits with `if true then return {} end`. Reference material, not active config.
- `latex.lua` hardcodes a machine-specific viewer path (`/home/jj/.local/bin/sioyek`).
