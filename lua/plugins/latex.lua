return {
  -- 1. VimTeX Configuration
  {
    "lervag/vimtex",
    lazy = false, -- VimTeX is an exception; it needs to load immediately
    init = function()
      -- Use Zathura as the PDF viewer
      -- vim.g.vimtex_view_method = "zathura"

      -- Compile continuously with latexmk
      vim.g.vimtex_compiler_method = "latexmk"

      vim.g.vimtex_view_method = "sioyek"
      vim.g.vimtex_view_sioyek_exe = "/home/jj/.local/bin/sioyek" -- your nixGL wrapper
      -- Enable shell-escape
      vim.g.vimtex_compiler_latexmk = {
        options = {
          "-verbose",
          "-file-line-error",
          "-synctex=1",
          "-interaction=nonstopmode",
          "-shell-escape", -- Here is the magic flag
        },
      } -- <--- THIS was the missing brace causing the error!

      -- Keep the quickfix list readable. main.log currently carries 32 overfull
      -- \\hbox warnings, which bury real errors. Undefined \\ref warnings are
      -- deliberately NOT filtered -- those are genuine breakage.
      vim.g.vimtex_quickfix_ignore_filters = {
        "Overfull \\\\hbox",
        "Underfull \\\\hbox",
        "Overfull \\\\vbox",
        "Underfull \\\\vbox",
        "Font shape .* undefined",
      }

      -- (Optional) Hide the scratch buffer if you don't like clutter
      -- vim.g.vimtex_quickfix_mode = 0
    end,
  },

  -- 2. Formatting. latexindent re-indents and aligns tabular rows at `&`, which
  -- can split long table rows across lines. Verified whitespace-only on the RTI
  -- thesis (no verbatim-like environments), so rendered output is unaffected.
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      -- latexindent needs ~5s on a 30KB math-heavy file, over LazyVim's 3s
      -- default. Raising the ceiling costs nothing for fast formatters.
      default_format_opts = { timeout_ms = 15000 },
      formatters_by_ft = {
        tex = { "latexindent" },
        plaintex = { "latexindent" },
      },
      -- `-m` + latexindent.yaml (next to init.lua): one sentence per line.
      formatters = {
        latexindent = {
          prepend_args = { "-m", "-g=/dev/null", "-l=" .. vim.fn.stdpath("config") .. "/latexindent.yaml" },
        },
      },
    },
  },

  -- 3. LSP Configuration (TexLab)
  -- LazyVim uses nvim-lspconfig, so we extend it here
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        texlab = {
          settings = {
            texlab = {
              build = {
                onSave = false, -- Auto-build on save if you prefer that over VimTeX's continuous mode
              },
              chktex = {
                onOpenAndSave = true, -- Check for linting errors
              },
            },
          },
        },
      },
    },
  },

  -- 4. Completion. Two problems conspired to make `\ac{` useless:
  --
  -- (a) The `lang.julia` extra registers `latex_symbols` (cmp-latex-symbols via
  --     blink.compat) as a *global* blink source. It answers with ~200 unicode
  --     symbol entries regardless of context, so `\ac{` drowned the three real
  --     acronyms under `\acute`, `\acwopencirclearrow`, ... Gate it on being in
  --     a `\command` context, which is the only place symbol completion makes
  --     sense; argument lists (`\ac{`, `\cite{`, `\ref{`) are left to texlab.
  --
  -- (b) VimTeX exposes its completion through `omnifunc`, and blink does not
  --     read omnifunc unless the `omni` source is enabled. Adding it for tex
  --     brings back command completion from the packages the root document
  --     loads -- `\ac`, `\acs`, `\acl`, `\acf`, `\acp` for the `acronym`
  --     package here -- alongside texlab's LSP items.
  --
  -- The acronym *keys* themselves come from texlab, which parses `\acro{}` /
  -- `\acrodef{}` / `\newacronym{}`. VimTeX's own glossary completer only knows
  -- the glossaries-package macros, so it contributes nothing at `\ac{`.
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      sources = {
        per_filetype = {
          tex = { inherit_defaults = true, "omni" },
          plaintex = { inherit_defaults = true, "omni" },
        },
        providers = {
          omni = { name = "VimTeX" },
          latex_symbols = {
            -- Off entirely in LaTeX: texlab and VimTeX already complete LaTeX
            -- commands, package-aware, so the symbol list only buries them.
            enabled = function()
              return not vim.tbl_contains({ "tex", "plaintex" }, vim.bo.filetype)
            end,
            -- Elsewhere (julia, markdown, ...) keep it, but only while typing
            -- a `\command` -- it otherwise leaks into every other buffer too.
            should_show_items = function(ctx)
              return ctx.line:sub(1, ctx.cursor[2]):match("\\%a*$") ~= nil
            end,
          },
        },
      },
    },
  },
}
