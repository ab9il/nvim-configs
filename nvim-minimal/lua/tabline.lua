-- Custom highlight groups matching your mini.nvim palette
vim.api.nvim_set_hl(0, "BufTabVisible",        { fg = "#606070", bg = "#202020" })
vim.api.nvim_set_hl(0, "BufTabCurrent",        { fg = "#00DDDD", bg = "#202020" })
vim.api.nvim_set_hl(0, "BufTabModifiedVisible", { fg = "#976300", bg = "#202020" })
vim.api.nvim_set_hl(0, "BufTabModifiedCurrent", { fg = "#DD9100", bg = "#202020" })

-- Also set the background for the whole tabline area
vim.api.nvim_set_hl(0, "TabLine",       { fg = "#606070", bg = "#202020" })
vim.api.nvim_set_hl(0, "TabLineSel",    { fg = "#00DDDD", bg = "#202020" })
vim.api.nvim_set_hl(0, "TabLineFill",   { fg = "#202020", bg = "#202020" })

function _G.tabline()
  local current = vim.api.nvim_get_current_buf()
  local parts = {}
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buflisted then
      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
      if name == "" then name = "[No Name]" end

      local is_current  = (bufnr == current)
      local is_modified = vim.bo[bufnr].modified

      local hl
      if is_current and is_modified then
        hl = "BufTabModifiedCurrent"
      elseif is_current then
        hl = "BufTabCurrent"
      elseif is_modified then
        hl = "BufTabModifiedVisible"
      else
        hl = "BufTabVisible"
      end

      local mod = is_modified and "" or ""
      table.insert(parts, "%#" .. hl .. "# " .. name .. mod .. " ")
    end
  end
  return table.concat(parts, "") .. "%#TabLineFill#%="
end
