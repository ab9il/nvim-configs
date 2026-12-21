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

-- Toggleable zen mode using only Neovim built-ins
local zen_win = nil
local backdrop_win = nil
local bg_buf = nil

-- Helper: blend two hex colors
local function hex_to_rgb(hex)
  hex = hex:gsub("#", "")
  return tonumber(hex:sub(1,2), 16), tonumber(hex:sub(3,4), 16), tonumber(hex:sub(5,6), 16)
end

local function rgb_to_hex(r, g, b)
  return string.format("#%02x%02x%02x", r, g, b)
end

-- Mix `bg` toward `target` by `factor` (0 = bg, 1 = target)
local function blend_color(bg, target, factor)
  local br, bgc, bb = hex_to_rgb(bg)
  local tr, tg, tb = hex_to_rgb(target)
  return rgb_to_hex(
    math.floor(br + (tr - br) * factor),
    math.floor(bgc + (tg - bgc) * factor),
    math.floor(bb + (tb - bb) * factor)
  )
end

function _G.toggle_zen()
  if zen_win and vim.api.nvim_win_is_valid(zen_win) then
    -- Restore
    vim.api.nvim_win_close(zen_win, true)
    if backdrop_win and vim.api.nvim_win_is_valid(backdrop_win) then
      vim.api.nvim_win_close(backdrop_win, true)
    end
    zen_win = nil
    backdrop_win = nil
    bg_buf = nil
    vim.o.laststatus = 3
    vim.wo.number = true
    vim.wo.signcolumn = "yes"
    return
  end

  vim.o.laststatus = 0
  vim.wo.signcolumn = "no"
  vim.wo.relativenumber = false

  -- Compute backdrop color: blend Normal bg toward black
  local bg = vim.api.nvim_get_hl(0, { name = "Normal" }).bg or 0x1e1e2e
  local normal_bg = string.format("#%06x", bg)
  local dark = blend_color(normal_bg, "#202020", 0.85)

  vim.api.nvim_set_hl(0, "ZenBackdrop", { bg = dark })

  -- Fully opaque backdrop (NO winblend)
  bg_buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(bg_buf, "filetype", "zenmode-bg")
  backdrop_win = vim.api.nvim_open_win(bg_buf, false, {
    relative = "editor",
    width = vim.o.columns,
    height = vim.o.lines,
    row = 0,
    col = 0,
    zindex = 40,
    style = "minimal",
    border = false,
  })
  vim.api.nvim_set_option_value("winhighlight", "Normal:ZenBackdrop", { win = backdrop_win })

  -- Zen window on top
  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.9)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  zen_win = vim.api.nvim_open_win(0, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    zindex = 50,
    style = "minimal",
    border = false,
  })
end
