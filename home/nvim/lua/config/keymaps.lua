local snacks = require("snacks")

local function map(mode, lhs, rhs, desc, opt)
    local opts = vim.tbl_extend("force", { desc = desc }, opt or {})
    vim.keymap.set(mode, lhs, rhs, opts)
end

map("n", "Q", "@q")

-- better up/down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true, silent = true })

-- move selected lines
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- better indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- buffers
map({ "n", "i", "v" }, "<A-l>", vim.cmd.bnext, "Switch to next Buffer")
map({ "n", "i", "v" }, "<A-h>", vim.cmd.bprev, "Switch to prev Buffer")
map("n", "L", vim.cmd.bnext, "Switch to next Buffer")
map("n", "H", vim.cmd.bprev, "Switch to prev Buffer")
map("n", "<C-q>", vim.cmd.bwipe, "Close Buffer")

-- selection
map("n", "<C-a>", "ggVG")

-- save
map("", "<C-s>", vim.cmd.write)

-- tmux
map({ "n", "i", "v" }, "<C-h>", vim.cmd.TmuxNavigateLeft)
map({ "n", "i", "v" }, "<C-j>", vim.cmd.TmuxNavigateDown)
map({ "n", "i", "v" }, "<C-k>", vim.cmd.TmuxNavigateUp)
map({ "n", "i", "v" }, "<C-l>", vim.cmd.TmuxNavigateRight)

-- todo list
map("n", "<leader>T", vim.cmd.Todolist, "Open todolist")

-- picker
map("n", "<leader>t", || -> snacks.terminal.toggle("nu"), "Open Terminal")
map("n", "<leader>ft", || -> snacks.terminal.toggle("nu"), "Open Terminal")
map("n", "<leader>pp", || -> snacks.picker(), "Open Picker")
map("n", "<leader>e", || -> snacks.picker.explorer({ auto_close = true }), "File Explorer")
map("n", "<leader><space>", || -> snacks.picker.smart({ layout = "select" }), "Find Files")
map("n", "<leader>ff", || -> snacks.picker.smart({ layout = "default" }), "Find Files")
map("n", "<leader>fg", || -> snacks.picker.grep({ layout = "dropdown" }), "Grep")
map("n", "<leader>gg", || -> snacks.lazygit(), "Git Status")
map("n", "<leader>fs", || -> snacks.picker.lsp_symbols(), "LSP Symbols")
map("n", "<leader>fd", || -> snacks.picker.diagnostics_buffer(), "Diagnostics")

-- toggles
local function toggle_format()
    vim.g.format_on_save = not vim.g.format_on_save
    local status = vim.g.format_on_save and "Enabled" or "Disabled"
    vim.notify(status .. " auto format on save")
end

local function toggle_diagnostics()
    local enabled = not vim.diagnostic.is_enabled()
    vim.diagnostic.enable(enabled)
    local status = enabled and "Enabled" or "Disabled"
    vim.notify(status .. " diagnostics")
end

local function toggle_minimal()
    vim.g.minimal = not vim.g.minimal
    vim.o.signcolumn = vim.g.minimal and "no" or "yes"
    vim.o.number = not vim.g.minimal
    vim.o.relativenumber = not vim.g.minimal
end

map("n", "<leader>uf", toggle_format, "Toggle Format on Save")
map("n", "<leader>ud", toggle_diagnostics, "Toggle Diagnostics")
map("n", "<leader>um", toggle_minimal, "Toggle Minimal")
map("n", "<leader>uc", require("nvim-highlight-colors").toggle, "Toggle Color Highlight")

-- lsp
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("my.keymaps-lsp-attach", { clear = true }),
    callback = function (event)
        local function bufmap(mode, keys, func, desc)
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = desc })
        end

        local function action(name)
            return function ()
                vim.lsp.buf.code_action({
                    apply = true,
                    context = {
                        only = { name },
                        diagnostics = {},
                    },
                })
            end
        end

        bufmap("n", "<leader>cr", vim.lsp.buf.rename, "[C]ode Action [R]ename")
        bufmap("n", "<leader>co", action("source.organizeImports"), "[C]ode [O]rganize imports")
        bufmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
        bufmap({ "n", "x" }, "<leader>cd", vim.diagnostic.open_float, "[C]ode [D]iagnostics")

        bufmap("n", "grr", || -> snacks.picker.lsp_references(), "[G]oto [R]eferences")
        bufmap("n", "gri", || -> snacks.picker.lsp_implementations(), "[G]oto [I]mplementation")
        bufmap("n", "gd", || -> snacks.picker.lsp_definitions(), "[G]oto [D]efinition")
        bufmap("n", "gD", || -> snacks.picker.lsp_declarations(), "[G]oto [D]eclaration")
    end,
})

-- git
local gitsigns = require("gitsigns")

map("n", "<leader>ghS", || -> gitsigns.stage_buffer(), "Stage Buffer")
map("n", "<leader>ghR", || -> gitsigns.reset_buffer(), "Reset Buffer")
map("n", "<leader>ghb", || -> gitsigns.blame_line({ full = true }), "Blame Line")
