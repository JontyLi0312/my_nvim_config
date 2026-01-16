return {
  "stevearc/overseer.nvim",
  ---@module 'overseer'
  ---@type overseer.SetupOpts
  opts = {
    templates = { "user.embedded_task" },
  },
  keys = {
    { "<leader>or", "<cmd>OverseerRun<cr>" },
    { "<leader>ot", "<cmd>OverseerToggle<cr>" },
    { "<leader>oc", "<cmd>OverseerClose<cr>" },
  },
}
