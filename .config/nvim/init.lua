-- ~/.config/nvim/init.lua

vim.opt.number = true
vim.opt.relativenumber = true

-- Render with the terminal's own 16-color palette (which wallust keeps in sync
-- with the wallpaper) instead of hardcoded truecolors. Every color below is an
-- ANSI index 0-15, so nvim recolors with the wallpaper just like foot does.
vim.opt.termguicolors = false

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"      -- highlight the line number, not the whole row

-- Nice-to-haves
vim.opt.signcolumn = "yes"            -- stable gutter, no text shifting
vim.opt.scrolloff = 8                 -- keep context around the cursor
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.fillchars = { eob = " " }     -- hide the ~ on empty lines
vim.opt.wrap = false
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- ── Theme: transparent background + wallust (ANSI 0-15) syntax colors ───────
-- Groups whose background is stripped so foot's translucent, wallpaper-tinted
-- background shows straight through.
local transparent_groups = {
  "Normal", "NormalNC", "NormalFloat", "FloatBorder",
  "SignColumn", "EndOfBuffer", "FoldColumn",
  "MsgArea", "MsgSeparator",
}

-- Colored groups. ctermfg/ctermbg are ANSI palette indices:
--   0 bg  1 red  2 green  3 yellow  4 blue  5 magenta  6 cyan  7 fg  8 grey ...
local highlights = {
  -- structural / UI
  LineNr       = { ctermfg = 8 },
  CursorLineNr = { ctermfg = 7, bold = true },
  Visual       = { reverse = true },
  Search       = { ctermfg = 0, ctermbg = 3 },
  IncSearch    = { ctermfg = 0, ctermbg = 1 },
  CurSearch    = { ctermfg = 0, ctermbg = 1 },
  Pmenu        = { ctermfg = 7, ctermbg = 8 },
  PmenuSel     = { ctermfg = 0, ctermbg = 4 },
  PmenuSbar    = { ctermbg = 8 },
  PmenuThumb   = { ctermbg = 7 },
  StatusLine   = { reverse = true, bold = true },
  StatusLineNC = { ctermfg = 8 },
  WinSeparator = { ctermfg = 8 },
  VertSplit    = { ctermfg = 8 },
  TabLineSel   = { ctermfg = 7, bold = true },
  TabLine      = { ctermfg = 8 },
  TabLineFill  = {},
  Folded       = { ctermfg = 8, italic = true },
  NonText      = { ctermfg = 8 },
  SpecialKey   = { ctermfg = 8 },
  Whitespace   = { ctermfg = 8 },
  MatchParen   = { ctermfg = 3, bold = true, underline = true },
  Directory    = { ctermfg = 4 },
  Title        = { ctermfg = 5, bold = true },
  ErrorMsg     = { ctermfg = 1, bold = true },
  WarningMsg   = { ctermfg = 3 },
  Question     = { ctermfg = 2 },
  MoreMsg      = { ctermfg = 2 },

  -- syntax
  Comment    = { ctermfg = 8, italic = true },
  Constant   = { ctermfg = 6 },
  String     = { ctermfg = 2 },
  Character  = { ctermfg = 2 },
  Number     = { ctermfg = 6 },
  Boolean    = { ctermfg = 6 },
  Float      = { ctermfg = 6 },
  Identifier = { ctermfg = 7 },
  Function   = { ctermfg = 4 },
  Statement  = { ctermfg = 5, bold = true },
  Keyword    = { ctermfg = 5, bold = true },
  Conditional= { ctermfg = 5, bold = true },
  Repeat     = { ctermfg = 5, bold = true },
  Operator   = { ctermfg = 7 },
  PreProc    = { ctermfg = 5 },
  Type       = { ctermfg = 3 },
  Special    = { ctermfg = 6 },
  Underlined = { ctermfg = 4, underline = true },
  Todo       = { ctermfg = 0, ctermbg = 3, bold = true },
  Error      = { ctermfg = 1 },

  -- diagnostics
  DiagnosticError = { ctermfg = 1 },
  DiagnosticWarn  = { ctermfg = 3 },
  DiagnosticInfo  = { ctermfg = 6 },
  DiagnosticHint  = { ctermfg = 5 },
  DiagnosticOk    = { ctermfg = 2 },

  -- diff
  DiffAdd    = { ctermfg = 2 },
  DiffChange = { ctermfg = 3 },
  DiffDelete = { ctermfg = 1 },
  DiffText   = { ctermfg = 3, bold = true },
}

local function apply_theme()
  for group, spec in pairs(highlights) do
    vim.api.nvim_set_hl(0, group, spec)
  end
  -- `:highlight` merges, so this only clears the background and keeps each
  -- group's foreground/attributes.
  for _, group in ipairs(transparent_groups) do
    vim.cmd(("silent! highlight %s guibg=NONE ctermbg=NONE"):format(group))
  end
end

-- Re-apply on every colorscheme load (including the one below) so our overrides
-- always sit on top.
vim.api.nvim_create_autocmd("ColorScheme", {
  desc = "wallust/ANSI theme + transparent background",
  callback = apply_theme,
})

vim.cmd("colorscheme default")   -- clean base; the autocmd layers our theme over it
