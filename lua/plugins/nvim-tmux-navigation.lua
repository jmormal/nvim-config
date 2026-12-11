-- Ctrl+h/j/k/l moves between Neovim splits and tmux/Herdr panes.
-- In tmux this is vim-tmux-navigator. In Herdr (no $TMUX), move between
-- splits and, at the edge, ask Herdr to focus the neighboring pane.
local function navigate(tmux_cmd, wincmd, direction)
  return function()
    if vim.env.TMUX or not vim.env.HERDR_PANE_ID then
      vim.cmd(tmux_cmd)
      return
    end
    local win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. wincmd)
    if vim.api.nvim_get_current_win() == win then
      vim.system({ "herdr", "pane", "focus", "--pane", vim.env.HERDR_PANE_ID, "--direction", direction })
    end
  end
end

return {
  "christoomey/vim-tmux-navigator",
  init = function()
    -- Keep the plugin from replacing the mappings below with its tmux-only ones
    vim.g.tmux_navigator_no_mappings = 1
  end,
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  keys = {
    { "<c-h>", navigate("TmuxNavigateLeft", "h", "left") },
    { "<c-j>", navigate("TmuxNavigateDown", "j", "down") },
    { "<c-k>", navigate("TmuxNavigateUp", "k", "up") },
    { "<c-l>", navigate("TmuxNavigateRight", "l", "right") },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
  },
}
