local vim = vim -- suppress lsp warnings
local o = vim.opt
o.tabstop = 2
o.shiftwidth = 2
o.softtabstop = 2
o.expandtab = true
o.smartindent = true
o.wrap = false
o.autoread = true
o.cursorline = true
o.smoothscroll = true
if vim.fn.executable("fish") == 1 then
  o.shell = "fish"
end
o.wildmode = { "lastused", "full" }
o.autocomplete = true
o.completeopt = { "menu", "noinsert" }
o.pumheight = 5
-- o.number = true
-- o.relativenumber = true
o.signcolumn = "yes"
o.statuscolumn = "%C%s%=%{v:relnum == 0 ? v:lnum : v:relnum} "
o.cmdheight = 0
o.laststatus = 3
o.winborder = "rounded"
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.swapfile = false
o.foldmethod = "indent"
o.foldlevelstart = 99
o.termguicolors = true
o.grepformat = "%f:%l:%c:%m"
o.grepprg = "rg --vimgrep"
o.smartcase = true
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.loaded_netrwPlugin = 1
vim.opt.clipboard:append("unnamedplus")

-- User Commands

-- Create a new buffer and run shell command
vim.api.nvim_create_user_command("ShellOut", function(opts)
  local cmd = table.concat(opts.fargs, " ")

  -- create and switch to a new buffer
  vim.cmd("enew")
  local buf = vim.api.nvim_get_current_buf()

  -- buffer options
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].swapfile = false

  -- set buffer name
  vim.api.nvim_buf_set_name(buf, "[shell] " .. cmd)

  -- start async job
  vim.fn.jobstart(cmd, {
    stdout_buffered = true,
    stderr_buffered = true,

    on_stdout = function(_, data)
      if data and #data > 0 then
        vim.api.nvim_buf_set_lines(buf, -1, -1, false, data)
      end
    end,

    on_stderr = function(_, data)
      if data and #data > 0 then
        vim.api.nvim_buf_set_lines(buf, -1, -1, false, data)
      end
    end,
  })
end, { nargs = "+" })

-- Keymaps

local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Save file
keymap.set('n', '<C-s>', '<cmd>w<CR>', opts)
keymap.set('i', '<C-s>', '<Esc><cmd>w<CR>', opts)

-- Increment/decrement
keymap.set("n", "+", "<C-a>")
keymap.set("n", "-", "<C-x>")

-- Delete a word backwards
keymap.set("n", "dw", "vb_d")

-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G")

-- Jumplist
keymap.set("n", "<C-m>", "<C-i>", opts)

-- New tab
keymap.set("n", "te", ":tabedit", opts)
keymap.set("n", "<tab>", ":tabnext<Return>", opts)
keymap.set("n", "<s-tab>", ":tabprev<Return>", opts)

-- Buffers
keymap.set("n", "<leader>bd", "<cmd>bdelete<CR>", opts)
keymap.set("n", "H", "<cmd>bprevious<CR>", opts)
keymap.set("n", "L", "<cmd>bnext<CR>", opts)

-- Split window
keymap.set("n", "ss", ":split<Return>", opts)
keymap.set("n", "sv", ":vsplit<Return>", opts)

-- Move window
keymap.set("n", "sh", "<C-w>h")
keymap.set("n", "sk", "<C-w>k")
keymap.set("n", "sj", "<C-w>j")
keymap.set("n", "sl", "<C-w>l")

-- Resize window
keymap.set("n", "<C-w><left>", "<C-w><")
keymap.set("n", "<C-w><right>", "<C-w>>")
keymap.set("n", "<C-w><up>", "C-w>+")
keymap.set("n", "<C-w><down>", "C-w>-")

-- Diagnostics
keymap.set("n", "<C-j>", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, opts)

keymap.set("n", "<C-k>", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, opts)

-- Stop search and clear highlighting on escape
keymap.set("i", "<Esc>", "<cmd>noh<CR><Esc>", opts)
keymap.set("n", "<Esc>", "<cmd>noh<CR><Esc>", opts)
keymap.set("s", "<Esc>", "<cmd>noh<CR><Esc>", opts)

-- Auto commands

-- Redraw statuscolumn on CursorMoved with a slight debounce
vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
  callback = function()
    o.statuscolumn = o.statuscolumn
  end,
})

-- Resize splits when window is resized
vim.api.nvim_create_autocmd("VimResized", {
  pattern = "*",
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*",
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then
      return
    end
    vim.b[buf].lazyvim_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Fix conceal level for json files
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Auto create directories when saving a file
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Disable autocomplete on snacks
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    if vim.bo.buftype == "prompt" then
      vim.opt_local.autocomplete = false
      vim.opt_local.completeopt = ""
      return
    end
  end,
})

-- Plugins

vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/akinsho/bufferline.nvim",
  "https://github.com/nvim-mini/mini.pairs",
  "https://github.com/nvim-mini/mini.surround",
  "https://github.com/zbirenbaum/copilot.lua",
  "https://github.com/AndreM222/copilot-lualine",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/mikavilpas/yazi.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/edeneast/nightfox.nvim"
})

require("plugins.snacks")
require("plugins.lsp")
require("tokyonight").setup({
  transparent = true,
})
require("nightfox").setup({
  options = {
    transparent = true,
  },
})
-- vim.cmd("colorscheme tokyonight-night")
vim.cmd("colorscheme carbonfox")
for _, g in ipairs({ "Normal", "NormalFloat", "NormalNC", "TabLineFill", "StatusLine", "StatusLineNC" }) do
  vim.api.nvim_set_hl(0, g, { bg = "none" })
end

local lualine_theme = vim.deepcopy(require("lualine.themes.carbonfox"))
for _, mode in pairs(lualine_theme) do
  if mode.a then mode.a.fg, mode.a.gui = mode.a.bg, "bold" end
  for _, section in pairs(mode) do section.bg = "none" end
end

require("lualine").setup({
  options = {
    theme = lualine_theme,
    section_separators = "",
  },
  sections = {
    lualine_x = {
      {
        function() return "recording @" .. vim.fn.reg_recording() end,
        cond = function() return vim.fn.reg_recording() ~= "" end,
        color = { fg = "#ee5396", gui = "bold" },
      },
      'copilot', 'encoding', 'fileformat', 'filetype',
    },
    lualine_y = {
      { "progress", separator = " ",                  padding = { left = 1, right = 0 } },
      { "location", padding = { left = 0, right = 1 } },
    },
    lualine_z = {},
  },
})
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  callback = function() vim.schedule(require("lualine").refresh) end,
})
require("bufferline").setup({
  options = {
    always_show_bufferline = false,
    offsets = {
      {
        filetype = "snacks_layout_box",
        separator = true,
      },
    },
  },
  highlights = function(defaults)
    return vim.tbl_map(function() return { bg = "none" } end, defaults.highlights)
  end,
})
require("copilot").setup({
  suggestion = {
    auto_trigger = true,
    hide_during_completion = false,
    keymap = {
      accept = false,
      accept_word = "<C-l>"
    }
  }
})
keymap.set("i", "<Tab>", function()
  if require("copilot.suggestion").is_visible() then
    return require("copilot.suggestion").accept()
  else
    return "<Tab>"
  end
end, { expr = true, noremap = true })

require("mini.pairs").setup()
require("mini.surround").setup({
  mappings = { highlight = "" }
})
require("plugins.competitest")
require("plugins.dap")

require("yazi").setup({
  open_for_directories = true,
})
keymap.set("n", "<leader>-", "<cmd>Yazi<cr>")
keymap.set("v", "<leader>-", "<cmd>Yazi<cr>")
keymap.set("n", "<leader>cw", "<cmd>Yazi cwd<cr>")
