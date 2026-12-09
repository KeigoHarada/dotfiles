return {
  "ray-x/lsp_signature.nvim",
  event = "VeryLazy",
  opts = {
    bind = true,
    doc_lines = 10,
    max_height = 12,
    max_width = 80,
    floating_window = true, -- ポップアップウィンドウで引数ヘルプを表示
    hint_enable = false,    -- 行末の仮想テキスト表示（不要な場合はfalse）
    handler_opts = {
      border = "rounded",
    },
  },
  config = function(_, opts)
    require("lsp_signature").setup(opts)
  end,
}
