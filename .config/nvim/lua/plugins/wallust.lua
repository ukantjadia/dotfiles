-- Wallust-driven colorscheme (mini.base16) with a transparent background,
-- so foot's alpha/blur shows through.

-- Highlight groups whose background is cleared. Popups (Pmenu) keep theirs
-- so completion menus stay readable.
local transparent_groups = {
  "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle",
  "SignColumn", "LineNr", "LineNrAbove", "LineNrBelow", "CursorLineNr",
  "CursorLineSign", "CursorLineFold", "FoldColumn", "EndOfBuffer",
  "StatusLine", "StatusLineNC", "TabLine", "TabLineFill", "WinSeparator",
  "WinBar", "WinBarNC", "MsgArea",
  "GitSignsAdd", "GitSignsChange", "GitSignsDelete",
  "DiagnosticSignError", "DiagnosticSignWarn", "DiagnosticSignInfo", "DiagnosticSignHint",
  "SnacksNormal", "SnacksNormalNC", "SnacksDashboardNormal",
  "SnacksPickerBorder", "SnacksPickerNormal", "SnacksPicker",
  "WhichKeyNormal", "NoiceCmdlinePopup",
  "BufferLineFill", "BufferLineBackground",
}

local function make_transparent()
  for _, group in ipairs(transparent_groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok and hl then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
  -- current line number: bright + bold so you can find the cursor without a coloured bar
  local ok, cur = pcall(vim.api.nvim_get_hl, 0, { name = "CursorLineNr", link = false })
  if ok and cur then
    cur.bold = true
    vim.api.nvim_set_hl(0, "CursorLineNr", cur)
  end
end

-- Re-apply whenever any colorscheme loads (e.g. :colorscheme habamax).
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("wallust_transparent", { clear = true }),
  callback = make_transparent,
})

return {
  {
    "LazyVim/LazyVim",
    dependencies = { "nvim-mini/mini.base16" },
    opts = {
      colorscheme = function()
        local palette = vim.fn.stdpath("config") .. "/lua/wallust_palette.lua"

        if vim.fn.filereadable(palette) == 0 then
          vim.cmd.colorscheme("habamax")
          return
        end

        vim.opt.termguicolors = true
        require("mini.base16").setup({ palette = dofile(palette) })
        -- mini.base16.setup() doesn't fire ColorScheme, so apply directly.
        make_transparent()
      end,
    },
  },
}
