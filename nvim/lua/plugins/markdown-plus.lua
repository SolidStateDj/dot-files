-- WhichKey skips the built-in mark prefix. Swallow unknown suffixes like mx.
local function show_lists()
  if vim.fn.getchar(0) == 0 then
    require("which-key").show({ keys = "m" })
  end
end

-- Toggle the current line into a task
local function toggle_task()
  if vim.fn.mode() == "n" and vim.api.nvim_get_current_line():match("^%s*$") then
    return "A- [ ] "
  end
  return "<Plug>(MarkdownPlusToggleListTask)"
end

-- Markdown Plus appends an item when Enter is pressed at or before the
-- first content character. Split there too, without duplicating a moved marker.
local function list_enter()
  local list = require("markdown-plus.list")
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local item = col < #line and list.parse_list_line(line, row)
  if not item then
    return list.handle_enter()
  end

  local prefix = ""
  if col >= #item.indent + #item.marker then
    local marker = require("markdown-plus.list.parser").get_next_marker(item)
    local checkbox = col >= #item.indent + #item.full_marker and item.checkbox
    prefix = require("markdown-plus.list.handler_utils").build_list_prefix(item.indent, marker, checkbox)
  end
  vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { "", prefix })
  vim.api.nvim_win_set_cursor(0, { row + 1, #prefix })
end

-- Keybinds
local lists = { "n", "x" }
local keys = {
  { "m", show_lists, mode = lists, desc = "Markdown lists" },
  { "mb", "<Plug>(MarkdownPlusToggleListUnordered)", mode = lists, desc = "Toggle bullet list" },
  { "mc", toggle_task, mode = lists, expr = true, desc = "Toggle task list" },
  { "mo", "<Plug>(MarkdownPlusToggleListOrdered)", mode = lists, desc = "Toggle numbered list" },
  { "mr", "<Plug>(MarkdownPlusToggleListClear)", mode = lists, desc = "Clear list markers" },
  { "mt", "<Plug>(MarkdownPlusToggleCheckbox)", mode = lists, desc = "Toggle checkbox" },
  { "g<CR>", "<Plug>(MarkdownPlusFollowLink)", mode = { "n" }, desc = "Follow TOC link" },
}
for _, key in ipairs(keys) do
  key.ft = "markdown"
end

local function clean_mappings()
  if vim.bo.filetype == "markdown" then
    vim.b.markdown_list_keys = true
    -- Keep LazyVim's default mappings.
    for _, lhs in ipairs({ "[b", "]b", "gd" }) do
      local map = vim.fn.maparg(lhs, "n", false, true)
      if map.buffer == 1 and vim.startswith(map.rhs or "", "<Plug>(MarkdownPlus") then
        vim.keymap.del("n", lhs, { buffer = true })
      end
    end
  elseif vim.b.markdown_list_keys then
    vim.b.markdown_list_keys = nil
    -- Remove filetype keys on `set ft=`
    for _, key in ipairs(keys) do
      for _, mode in ipairs(key.mode) do
        local map = vim.fn.maparg(key[1], mode, false, true)
        if map.buffer == 1 and map.desc == key.desc then
          vim.keymap.del(mode, key[1], { buffer = true })
        end
      end
    end
  end
end

return {
  {
    "YousefHadder/markdown-plus.nvim",
    ft = "markdown",
    keys = keys,
    opts = {
      code_block = {
        languages = {
          "bash",
          "css",
          "html",
          "javascript",
          "json",
          "lua",
          "markdown",
          "python",
          "rust",
          "toml",
          "typescript",
          "yaml",
        },
      },
    },
    config = function(_, opts)
      require("markdown-plus").setup(opts)

      -- Fix newline handling
      local handlers = require("markdown-plus.list.handlers")
      vim.keymap.set("i", "<Plug>(MarkdownPlusListEnter)", handlers.skip_in_codeblock(list_enter, "<CR>"))

      vim.api.nvim_create_autocmd("FileType", { callback = clean_mappings })
      clean_mappings()
    end,
  },
}
