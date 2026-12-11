-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- Below are different themes commented out
    --{ "rebelot/kanagawa.nvim", config = function() vim.cmd("colorscheme kanagawa-lotus") end },
    --{ "rebelot/kanagawa.nvim", config = function() vim.cmd("colorscheme kanagawa-dragon") end },
    --{ "rebelot/kanagawa.nvim", config = function() vim.cmd("colorscheme kanagawa-wave") end },
    --{ "glepnir/zephyr-nvim", config = function() vim.cmd("colorscheme zephyr") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-night") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-moonlight") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-midnight") end },
    { "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-abyss") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-starlight") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-desert") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-sol") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-scorpion") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-canyon") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-dune") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-cactus") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-mirage") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-lagoon") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-luna") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-twilight") end },
    --{ "uhs-robert/oasis.nvim", config = function() vim.cmd("colorscheme oasis-rose") end },

    { import = "plugins" },
    { "neovim/nvim-lspconfig" },
  },
})
