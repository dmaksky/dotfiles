---
name: neovim-lua-typecheck-vimopt
description: Fixing assign-type-mismatch errors from lua-language-server when using vim.opt.X = value in Neovim configs
source: auto-skill
extracted_at: '2026-11-05T00:00:00.000Z'
---

## Problem

lua-language-server reports `assign-type-mismatch` on every `vim.opt.number = true` line in Neovim config files:

```
Cannot assign `string` to `vim.Option`.
```

## Root cause

`vim.opt.<option>` is typed as a generic `vim.Option` object with methods (`get/append/prepend/remove`) but **no `set` method**. Per-field types are declared only on `vim.o.<option>` (e.g. `vim.o.number` → `boolean`). This is a Neovim type system limitation, not a config error.

## Investigation steps

1. Check `VIMRUNTIME` path: `nvim --headless -u NONE -c 'lua print(vim.env.VIMRUNTIME)' -c 'qa!'`
2. Inspect meta types: `ls $VIMRUNTIME/lua/vim/_meta/`
3. Confirm `vim.o` has per-field types but `vim.opt` does not:
   ```bash
   grep "vim.o.number" $VIMRUNTIME/lua/vim/_meta/options.gen.lua
   grep -rn "@field opt" $VIMRUNTIME/lua/vim/_meta/*.lua
   ```
4. Check `vim.Option` class: `grep -n "function Option:" $VIMRUNTIME/lua/vim/_core/options.lua`

## Solutions

### Option A: File-level diagnostic disable (recommended for config files)

Add at the top of the file (e.g. `options.lua`):

```lua
--- vim.opt.<опция> типизирован как vim.Option без метода set,
--- поэтому присваивание значений даёт assign-type-mismatch.
---@diagnostic disable: assign-type-mismatch
local opt = vim.opt
```

This suppresses the error only for this file and is safe because all assignments are known-valid `vim.opt.X = value` patterns.

### Option B: Rewrite to `vim.o`

Replace `vim.opt` with `vim.o` for simple scalar options. Benefits: strict per-field type checking without pragmas. Trade-offs:
- Lists must be written as comma-separated strings: `vim.o.completeopt = 'menu,menuone,noselect,popup'` (not a table)
- Methods `:append/:remove` become string concatenation: `vim.o.shortmess = vim.o.shortmess .. 'I'`
- `listchars` (a map option) stays as a table regardless of `vim.o` vs `vim.opt`

### Option C: Fix lua-language-server library path (separate issue)

If LSP also fails to resolve `vim` module types entirely (not just `vim.opt`), fix the `library` path in `lsp.lua`:

```lua
library = {
  vim.env.VIMRUNTIME .. '/lua',
  vim.env.VIMRUNTIME .. '/lua/vim/lsp',
},
```

This is needed for proper `vim` module resolution but does **not** fix the `vim.opt` `assign-type-mismatch` (that's a Neovim type system limitation).

## Notes

- `termguicolors` is deprecated since Neovim 0.10 — always enabled by default, remove from config.
- `vim.opt_local.formatoptions:remove({ 'r', 'o' })` in `FileType` autocmd is redundant in Neovim 0.10+ (Treesitter auto-starts).
- Autocmd groups with `clear = true` prevent duplicate autocmds on config reload — keep even with few autocmds.
