local g = vim.g
local o = vim.opt
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- set interface v2
require("vim._core.ui2").enable()

--Set leader key
vim.api.nvim_set_keymap("", "<Space>", "<Nop>", { noremap = true, silent = true })
g.mapleader = " "
g.maplocalleader = " "

--General Settings
o.backup = false
o.clipboard = "unnamedplus"
g.clipboard = {
    name = "wl-clipboard",
    copy = {
        ["+"] = "wl-copy --foreground --type text/plain",
        ["*"] = "wl-copy --foreground --primary --type text/plain",
    },
    paste = {
        ["+"] = function()
            -- The '1' as the third argument to systemlist preserves the final newline
            return vim.fn.systemlist("wl-paste --no-newline | sed -e 's/\\r$//'", {}, 1)
        end,
        ["*"] = function()
            return vim.fn.systemlist("wl-paste --primary --no-newline | sed -e 's/\\r$//'", {}, 1)
        end,
    },
    cache_enabled = true,
}
o.cmdheight = 0
o.colorcolumn = "80"
o.complete = ".,w,b,o"
o.completeopt = "menuone,noselect,fuzzy"
o.autocomplete = true
o.autocompletedelay = 250
o.conceallevel = 2
o.cursorcolumn = true
o.cursorline = true
o.encoding = "utf-8"
o.expandtab = true
o.fillchars = {
    diff = " ",
    eob = " ",
    fold = " ",
    horiz = "━",
    horizup = "┻",
    horizdown = "┳",
    vert = "┃",
    vertleft = "┫",
    vertright = "┣",
    verthoriz = "╋",
}
o.hidden = true
o.history = 500
o.hlsearch = true
o.ignorecase = true
o.inccommand = "nosplit"
o.incsearch = true
o.laststatus = 3
o.listchars = { tab = "▸ ", trail = "·" }
o.mouse = "a"
--vim.opt.pastetoggle='<F2>'
o.path = vim.opt.path + ".,**"
o.ruler = true
o.scrolloff = 8
o.shell = "/bin/bash"
o.shiftwidth = 4
o.showmode = false
o.shortmess = vim.opt.shortmess + "c"
o.showtabline = 1
o.smartcase = true
o.smarttab = true
o.softtabstop = 4
o.spelllang = { "en", "cjk" }
o.spell = false
o.splitbelow = true
o.splitright = true
o.tabstop = 4
o.textwidth = 0
o.title = true
o.undofile = true
o.undodir = vim.fn.stdpath("config") .. "/undo"
o.updatetime = 500
o.wildmode = "list:longest"
o.winborder = "rounded"
o.wrap = false
o.wrapmargin = 0

-- buffer-local
o.autoindent = true
o.expandtab = true
o.shiftround = true
o.shiftwidth = 4
o.smartindent = true
o.swapfile = false
o.tabstop = 4
o.undofile = true

-- window-local
o.termguicolors = true
o.breakindent = true
o.number = true
o.signcolumn = "yes"

--disable Perl provider
g.loaded_perl_provider = 0

--disable Ruby provider
g.loaded_ruby_provider = 0

-- Python version
g.python3_host_prog = "/usr/bin/python3"

--Map blankline
g.indent_blankline_char = "┊"
g.indent_blankline_filetype_exclude = { "help", "packer" }
g.indent_blankline_buftype_exclude = { "terminal", "nofile" }
g.indent_blankline_char_highlight = "LineNr"
g.indent_blankline_show_trailing_blankline_indent = false

--netrw file manager
g.netrw_banner = 0
g.netrw_winsize = 25

--general config commands
-- custom highlight on yank
local function set_yank_highlight()
    vim.api.nvim_set_hl(0, "YankHighlight", { bg = "#9CE342", default = true })
end
set_yank_highlight()
vim.api.nvim_create_autocmd("ColorScheme", {
    callback = set_yank_highlight,
})
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.hl_op({ higroup = "YankHighlight", timeout = 200 })
    end,
})

-- Restore cursor to file position in previous editing session
vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
			-- defer centering slightly so it's applied after render
			vim.schedule(function()
				vim.cmd("normal! zz")
			end)
		end
	end,
})

-- remove trailing whitespaces
local group = vim.api.nvim_create_augroup("TrimWhitespace", { clear = true })

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  pattern = "*",
  desc = "Remove trailing whitespace on save",
  callback = function()
    -- Skip buffers where trailing whitespace is meaningful
    local ft = vim.bo.filetype
    if ft == "markdown" or ft == "diff" or ft == "gitcommit" or ft == "mail" then
      return
    end
    if not vim.bo.modifiable then return end

    local view = vim.fn.winsaveview()
    vim.cmd("keepjumps keeppatterns %s/\\s\\+$//e")
    vim.fn.winrestview(view)
  end,
})

-- Set filetype syntax and behavior
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = { "*.txt", "*.text", "*.log" },
  command = "set ft=text wrap linebreak nolist",
})

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
    pattern = {
        "*.htm",
        "*.html",
    },
    command = "set ft=html",
})

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = { "conf", "config", "*.conf", "*.log", "*rc", "*.rc", "*.strm", "*.xspf" },
  command = "set ft=config",
})
