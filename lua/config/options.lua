-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Configure clipboard for both local and SSH usage
-- Support both X11 and Wayland
local function setup_clipboard()
  -- Check for Wayland first
  if os.getenv("WAYLAND_DISPLAY") and vim.fn.executable("wl-copy") == 1 then
    vim.g.clipboard = {
      name = "wl-clipboard",
      copy = {
        ["+"] = "wl-copy",
        ["*"] = "wl-copy --primary",
      },
      paste = {
        ["+"] = "wl-paste --no-newline",
        ["*"] = "wl-paste --no-newline --primary",
      },
      cache_enabled = 0,
    }
  -- Then check for X11 (works for both local and SSH with X11 forwarding)
  elseif os.getenv("DISPLAY") then
    if vim.fn.executable("xclip") == 1 then
      vim.g.clipboard = {
        name = "xclip",
        copy = {
          ["+"] = "xclip -selection clipboard",
          ["*"] = "xclip -selection primary",
        },
        paste = {
          ["+"] = "xclip -selection clipboard -o",
          ["*"] = "xclip -selection primary -o",
        },
        cache_enabled = 0,
      }
    elseif vim.fn.executable("xsel") == 1 then
      vim.g.clipboard = {
        name = "xsel",
        copy = {
          ["+"] = "xsel --clipboard --input",
          ["*"] = "xsel --primary --input",
        },
        paste = {
          ["+"] = "xsel --clipboard --output",
          ["*"] = "xsel --primary --output",
        },
        cache_enabled = 0,
      }
    end
  end
end

-- Setup clipboard
setup_clipboard()

-- Auto-copy to system clipboard when yanking (works for X11, Wayland, and SSH)
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    if vim.v.event.operator == "y" and vim.v.event.regname == "" then
      vim.fn.setreg("+", vim.fn.getreg("0"))
    end
  end,
})

-- Ensure clipboard is set to use system clipboard
vim.opt.clipboard = "unnamedplus"
vim.opt.scrolloff = 25
vim.g.autoformat = false
