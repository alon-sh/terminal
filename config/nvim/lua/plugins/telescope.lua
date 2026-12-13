return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    {
      "<leader>gs",
      mode = "n",
      desc = "Grep string",
      function() require("telescope.builtin").grep_string() end,
    },
    {
      "<leader>pf",
      mode = "n",
      desc = "Find files",
      function() require("telescope.builtin").find_files() end,
    },
    {
      "<C-p>",
      mode = "n",
      desc = "Git files",
      function() require("telescope.builtin").git_files() end,
    },
    {
      "<leader>ps",
      mode = "n",
      desc = "Grep search",
      function()
        require("telescope.builtin").grep_string({
          search = vim.fn.input("Grep > "),
        })
      end,
    },
  },
}
