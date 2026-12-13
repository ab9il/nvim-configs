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
