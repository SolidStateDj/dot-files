return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      -- Gray strikethrough for checkboxes
      anti_conceal = { ignore = { check_scope = true } },
      checkbox = {
        enabled = true,
        bullet = true,
        unchecked = { icon = "[ ]", highlight = "@markup.list.unchecked.markdown" },
        checked = { icon = "[x]", highlight = "Comment", scope_highlight = "MarkdownTaskDone" },
        scope_priority = 150,
      },
    },
  },
}
