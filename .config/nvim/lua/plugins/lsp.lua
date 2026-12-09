-- ★言語追加時はここにサーバー名を追加するだけ
local servers = { "clangd", "marksman", "csharp_ls", "lemminx", "pyright", "ruff" }

-- ★フォーマッター・リンター追加時はここに追加
local tools = { "prettier" }

return {
  {
    "williamboman/mason.nvim",
    event = "VeryLazy",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = tools,
      })
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    event = "VeryLazy",
    dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = servers,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = "VeryLazy",
    dependencies = { "hrsh7th/cmp-nvim-lsp", "williamboman/mason-lspconfig.nvim" },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      require("lspconfig") -- Load default configurations into vim.lsp.config

      for _, server in ipairs(servers) do
        local opts = { capabilities = capabilities }

        if server == "csharp_ls" then
          opts.filetypes = { "cs" }
          opts.root_markers = { "*.sln", "*.csproj", ".git" }
        end

        local default_cfg = vim.lsp.config[server]
        if default_cfg then
          vim.lsp.config(server, vim.tbl_deep_extend("force", default_cfg, opts))
        else
          vim.lsp.config(server, opts)
        end
      end

      -- LSPキーマッピング設定
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover Documentation" }))
          vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, { desc = "Signature Help" }))
        end,
      })

      -- mason-lspconfig v2+ automatically enables installed servers,
      -- but we can explicitly enable them here just in case.
      vim.lsp.enable(servers)

      -- VeryLazy 読み込み前にすでに開かれているバッファにも LSP をアタッチする
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= "" then
          pcall(vim.api.nvim_exec_autocmds, "FileType", {
            buffer = buf,
            group = "nvim.lsp.enable",
          })
        end
      end
    end,
  }
}
