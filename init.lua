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
    { src = "https://github.com/neovim/nvim-lspconfig", name = "lspconfig" },

    -- Treesitter for syntax/highlighting/parsing
    -- { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },

    -- Mason
    { src = "https://github.com/williamboman/mason.nvim" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim" },

    -- Completion engine and sources
    { src = "https://github.com/hrsh7th/nvim-cmp" },     -- main completion plugin
    { src = "https://github.com/hrsh7th/cmp-nvim-lsp" }, -- LSP source for nvim-cmp
    { src = "https://github.com/hrsh7th/cmp-buffer" },   -- (opt) buffer words source
    { src = "https://github.com/hrsh7th/cmp-path" },     -- (opt) filesystem path source

    -- (Optional) Icons for UI: uncomment if you want file icons in snacks (requires nerd-fonts)
    -- { src = 'https://github.com/kyazdani42/nvim-web-devicons' },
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
    -- indent   = {},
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
require("mason").setup({})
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
-- ║                 CMP                  ║
-- ╚══════════════════════════════════════╝
local cmp = require('cmp')
cmp.setup({
    -- snippet = {
    --   expand = function(args)
    --     -- If using a snippet engine, expand here.
    --     -- With no snippet engine, we do nothing.
    --   end,
    -- },
    mapping = cmp.mapping.preset.insert({
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }),
        ['<C-e>'] = cmp.mapping.abort(),
    }),
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'buffer' },
        { name = 'path' },
    }),
})

-- ╔══════════════════════════════════════╗
-- ║       LUA vim.* & require SETUP      ║
-- ╚══════════════════════════════════════╝
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim", "require" } },
            workspace = { library = vim.api.nvim_get_runtime_file("", true) },
            telemetry = { enable = false },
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

-- ╔══════════════════════════════════════╗
-- ║                 OPT                  ║
-- ╚══════════════════════════════════════╝
vim.o.confirm = true

vim.opt.expandtab = true -- use spaces instead of tabs
vim.opt.tabstop = 4      -- a tab is 4 spaces
vim.opt.shiftwidth = 4   -- indent is 4 spaces
vim.opt.softtabstop = 4  -- tab key inserts 4 spaces

vim.o.number = true
vim.o.relativenumber = true

vim.o.cursorline = true
vim.o.cursorlineopt = "both"

vim.o.signcolumn = "yes:1"

vim.o.undodir = "~/.local/state/nvim/undo"
vim.o.undofile = true

vim.opt.termguicolors = true
vim.opt.encoding = "utf-8"
