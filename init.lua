-- Performance tip: Enable the experimental Lua module loader for caching.
-- (Removes need to re-parse modules on startup; requires 0.12+)
vim.loader.enable(true)

-- ╔══════════════════════════════════════╗
-- ║               PLUGINS                ║
-- ╚══════════════════════════════════════╝
vim.pack.add({
    -- Snacks: primary UI (dashboard, file explorer, fuzzy picker)
    { src = "https://github.com/folke/snacks.nvim" },

    -- Flash: faster navigation
    { src = "https://github.com/folke/flash.nvim" },

    -- LSPConfig: easy LSP server configurations
    { src = "https://github.com/neovim/nvim-lspconfig",            name = "lspconfig" },

    -- Mason: package manager
    { src = "https://github.com/williamboman/mason.nvim" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim" },

    -- Blink: faster auto-completion engine
    { src = "https://github.com/saghen/blink.lib" },
    { src = "https://github.com/saghen/blink.cmp" },

    -- Themes: tokyonight
    { src = "https://github.com/folke/tokyonight.nvim" },

    -- Git signs
    { src = "https://github.com/lewis6991/gitsigns.nvim" }
})

-- ╔══════════════════════════════════════╗
-- ║           THEME (TOKYONIGHT)         ║
-- ╚══════════════════════════════════════╝
require("tokyonight").setup({
    style = "storm", -- storm, night, moon, day
    transparent = false,
    terminal_colors = true,
})

vim.cmd.colorscheme("tokyonight")

-- ╔══════════════════════════════════════╗
-- ║                SNACKS                ║
-- ╚══════════════════════════════════════╝
local snacks = require("snacks")
snacks.setup({
    explorer = {},
    picker   = {
        sources = {
            explorer = {
                layout = { layout = { position = "right" } },
            }
        }
    },
    terminal = {},
    words    = {},
})

-- ╔══════════════════════════════════════╗
-- ║                FLASH                 ║
-- ╚══════════════════════════════════════╝
local flash = require("flash")
flash.setup({
    modes = {
        search = {
            enabled = true,
        },
    },
})

-- ╔══════════════════════════════════════╗
-- ║                MASON                 ║
-- ╚══════════════════════════════════════╝
require("mason").setup({
    firewall = {
        enabled = true,
    },
})
require("mason-lspconfig").setup({
    ensure_installed = {
        "lua_ls",
        "tsgo",
        "clangd",
        "pyright",
        "rust_analyzer",
    },
})

-- ╔══════════════════════════════════════╗
-- ║              BLINK CMP               ║
-- ╚══════════════════════════════════════╝
local blink = require('blink.cmp')
blink.build():pwait()
blink.setup({
    keymap = {
        ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<Tab>'] = { 'accept', 'fallback' },
    },
    signature = {
        enabled = true
    },
})

-- ╔══════════════════════════════════════╗
-- ║       LUA vim.* & require SETUP      ║
-- ╚══════════════════════════════════════╝
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime     = { version = "LuaJIT" },
            diagnostics = { globals = { "vim", "require" } },
            workspace   = { library = vim.api.nvim_get_runtime_file("", true) },
            telemetry   = { enable = false },
        },
    },
})

-- ╔══════════════════════════════════════╗
-- ║              DIAGNOSTICS             ║
-- ╚══════════════════════════════════════╝
vim.diagnostic.config({
    float = { border = "rounded" },
    signs = true,
    underline = true,
    virtual_text = true,
    severity_sort = true,
    update_in_insert = true,
})
vim.diagnostic.setqflist({
    severity = { min = vim.diagnostic.severity.WARN, },
})

-- ╔══════════════════════════════════════╗
-- ║                KEYMAP                ║
-- ╚══════════════════════════════════════╝
vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, { desc = "Format file" })
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })

vim.keymap.set("n", "<leader>e", snacks.explorer.open, { desc = "Format file" })

vim.keymap.set("n", "<leader>ff", snacks.picker.files, { desc = "Find Files" })
vim.keymap.set("n", "<leader>fg", snacks.picker.grep, { desc = "Grep Text" })
vim.keymap.set("n", "<leader>fb", snacks.picker.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", snacks.picker.help, { desc = "Help Tags" })
vim.keymap.set("n", "<leader>fr", snacks.picker.recent, { desc = "Recent Files" })

vim.keymap.set("n", "<leader>gb", snacks.picker.git_branches, { desc = "Git Branches" })
vim.keymap.set("n", "<leader>gl", snacks.picker.git_log, { desc = "Git Log" })
vim.keymap.set("n", "<leader>gL", snacks.picker.git_log_line, { desc = "Git Log Line" })
vim.keymap.set("n", "<leader>gs", snacks.picker.git_status, { desc = "Git Status" })
vim.keymap.set("n", "<leader>gS", snacks.picker.git_stash, { desc = "Git Stash" })
vim.keymap.set("n", "<leader>gd", snacks.picker.git_diff, { desc = "Git Diff (Hunks)" })
vim.keymap.set("n", "<leader>gf", snacks.picker.git_log_file, { desc = "Git Log File" })

vim.keymap.set("n", "gd", snacks.picker.lsp_definitions, { desc = "Goto Definition" })
vim.keymap.set("n", "gD", snacks.picker.lsp_declarations, { desc = "Goto Declaration" })
vim.keymap.set("n", "gr", snacks.picker.lsp_references, { desc = "References", nowait = true })
vim.keymap.set("n", "gI", snacks.picker.lsp_implementations, { desc = "Goto Implementation" })
vim.keymap.set("n", "gy", snacks.picker.lsp_type_definitions, { desc = "Goto Type Definition" })

vim.keymap.set("n", "<leader>sd", snacks.picker.diagnostics, { desc = "Diagnostic" })
vim.keymap.set("n", "<leader>sq", function()
    vim.diagnostic.setqflist({ open = false }); snacks.picker.qflist()
end, { desc = "Quickfix List" })

-- Move selected lines up and down visually
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move text down" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move text up" })

-- Keep cursor centered while jumping through files
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search match centered" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Prev search match centered" })

-- Window navigation
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window" })

-- ╔══════════════════════════════════════╗
-- ║                 OPT                  ║
-- ╚══════════════════════════════════════╝
vim.opt.confirm        = true

vim.opt.expandtab      = true -- use spaces instead of tabs
vim.opt.tabstop        = 4    -- a tab is x spaces
vim.opt.shiftwidth     = 4    -- indent is x spaces
vim.opt.softtabstop    = 4    -- tab key inserts x spaces

vim.opt.number         = true
vim.opt.relativenumber = true

vim.opt.cursorline     = true
vim.opt.cursorlineopt  = "both"

vim.opt.signcolumn     = "yes:1"

vim.opt.undodir        = "~/.local/state/nvim/undo"
vim.opt.undofile       = true

vim.opt.termguicolors  = true
vim.opt.encoding       = "utf-8"

vim.opt.updatetime     = 250  -- Fast response times for gitsigns and cursor hold events (Default is 4000ms!)
vim.opt.timeoutlen     = 300  -- Time to wait for a mapped sequence to complete (makes combo mappings feel Snappy)
vim.opt.smartindent    = true -- Smarter automatic code indentation matching your language blocks
