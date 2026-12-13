return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",

  config = function()
    require("nvim-treesitter").setup()

    require("nvim-treesitter").install(require("langs"))

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
    })
  end,
}
