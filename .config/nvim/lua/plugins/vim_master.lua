return {
  dir = "~/work/vim-master",
  name = "vim-master",
  cmd = { "VimMaster" },
  config = function()
    require("vim-master").setup({})
  end,
}
