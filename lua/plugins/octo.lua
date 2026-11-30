-- ~/.config/nvim/lua/plugins/octo.lua
-- GitHub issues/PRs in Neovim via Octo (uses the `gh` CLI login).
-- Octo handles browsing too, so everything opens as an octo:// buffer
-- (where \ keys, comment delete and review work).
return {
  -- Turn off LazyVim's Snacks GitHub pickers on these keys; Octo takes them over.
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>gi", false },
      { "<leader>gI", false },
      { "<leader>gp", false },
      { "<leader>gP", false },
    },
  },

  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    event = { { event = "BufReadCmd", pattern = "octo://*" } },
    dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
    keys = {
      { "<leader>gi", "<cmd>Octo issue list<cr>", desc = "List Issues (Octo)" },
      { "<leader>gI", "<cmd>Octo issue search<cr>", desc = "Search Issues (Octo)" },
      { "<leader>gp", "<cmd>Octo pr list<cr>", desc = "List PRs (Octo)" },
      { "<leader>gP", "<cmd>Octo pr search<cr>", desc = "Search PRs (Octo)" },
      { "<leader>gn", "<cmd>Octo issue create<cr>", desc = "New Issue (Octo)" },
      { "<leader>gN", "<cmd>Octo pr create<cr>", desc = "New PR (Octo)" },
      { "<leader>gv", "<cmd>Octo review<cr>", desc = "Review PR (Octo)" },
      { "<leader>gO", "<cmd>Octo actions<cr>", desc = "Octo Actions" },
    },
    opts = {
      picker = "snacks",
      enable_builtin = true,
      default_merge_method = "squash",
      -- Octo's own default; LazyVim's extra turned this on, which needs the
      -- `read:project` token scope and caused "token has not been granted" errors.
      default_to_projects_v2 = false,
    },
    config = function(_, opts)
      require("octo").setup(opts)

      -- Workaround for an Octo bug: the issue-template menu (shown by `Octo issue create`
      -- in repos with templates) builds items without a `text` field, so typing to
      -- filter crashes Snacks ("Unhandled async error ... matcher.lua: attempt to index").
      -- Fill in `text` for that one menu only. Delete this once Octo fixes it upstream.
      local picker = require("octo.picker")
      local orig = picker.issue_templates
      picker.issue_templates = function(...)
        local pick = Snacks.picker.pick
        Snacks.picker.pick = function(o, ...)
          Snacks.picker.pick = pick
          for _, item in ipairs(type(o) == "table" and o.items or {}) do
            item.text = item.text or item.ordinal or item.value
          end
          return pick(o, ...)
        end
        local ok, err = pcall(orig, ...)
        Snacks.picker.pick = pick
        if not ok then
          error(err)
        end
      end
    end,
  },
}
