vim.g.mapleader = " "

-- Keep the Vim theme within the terminal's 16 colours.
vim.o.termguicolors = false
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "vim",
  callback = function()
    local ansi = { [121] = 10, [81] = 12, [224] = 9, [225] = 13, [159] = 14, [130] = 3, [242] = 8, [248] = 7 }
    for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
      local fg, bg = ansi[hl.ctermfg], ansi[hl.ctermbg]
      if fg or bg then
        hl.ctermfg, hl.ctermbg = fg or hl.ctermfg, bg or hl.ctermbg
        vim.api.nvim_set_hl(0, name, hl)
      end
    end
  end,
})
vim.cmd.colorscheme("vim")

vim.o.laststatus = 3
vim.o.statusline = " %f %m%r%=%{exists('*FugitiveHead') && !empty(FugitiveHead()) ? ' ' . FugitiveHead() . '  ' : ''}%l:%c "
vim.o.number = true
vim.o.relativenumber = true
vim.o.scrolloff = 5
vim.o.wrap = false

vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = -1
vim.o.tabstop = 4
vim.api.nvim_create_autocmd("FileType", {
  pattern = "nix",
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
  end,
})

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.clipboard = "unnamedplus"
vim.o.swapfile = false
vim.o.undofile = true

vim.diagnostic.config({ virtual_text = true })

vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })
vim.keymap.set("n", "<leader>kj", "<Cmd>%y<CR>", { desc = "Yank whole file" })
vim.keymap.set("n", "-", "<Cmd>Oil<CR>", { desc = "Open parent directory" })
vim.keymap.set("n", "<leader>ff", "<Cmd>Telescope find_files<CR>", { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", "<Cmd>Telescope live_grep<CR>", { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", "<Cmd>Telescope buffers<CR>", { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", "<Cmd>Telescope help_tags<CR>", { desc = "Help tags" })

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})
vim.lsp.enable({ "clangd", "gopls", "nixd", "pyright", "vtsls", "rust_analyzer", "zls" })

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})

require("blink.cmp").setup({
  keymap = {
    preset = "enter",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },
  completion = { list = { selection = { preselect = false } } },
})

require("oil").setup({
  columns = { "icon", "permissions", "size", "mtime" },
  view_options = { show_hidden = true },
  skip_confirm_for_simple_edits = true,
})

require("lean").setup({ mappings = true })
