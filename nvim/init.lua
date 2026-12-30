--vim.cmd('source ~/.config/nvim/init.vim') -- to use init.vim
--vim.cmd('set nocompatible') -- disable compatility to old-time vi
vim.opt.showmatch = false -- show matching
vim.opt.ignorecase = true -- case-insensitive
vim.opt.mouse = 'v' -- middle-click paste with
vim.opt.hlsearch = false -- highlight search
vim.opt.incsearch = false -- incremental search
--vim.opt.tabstop = 4 -- number of columns occupied by a tab
--vim.opt.softtabstop = 4 -- see multiple spaces as tabstops so <BS> does the right thing
vim.opt.expandtab = false -- converts tabs to whitespace
vim.opt.shiftwidth = 4 -- width for autoindents
vim.opt.autoindent = true -- indent a new line the same amount as the line just typed
vim.opt.number = true -- add line numbers
--vim.opt.wildmode = 'longest,list' -- get bash-like tab completions
--vim.opt.cc = 80 -- set an 80 column border for good coding style
vim.cmd('filetype plugin indent on') -- allow auto-indenting depending on filetype
vim.cmd('syntax on') -- syntax highlighting
vim.opt.mouse = 'a' -- enable mouse click
--vim.opt.clipboard = 'unnnamedplus' -- using system clipboard
vim.opt.cursorline = false -- highlight current cursorline
--vim.cmd('set ttyfast') -- speed up scrolling in Vim
vim.opt.spell = false -- enable spell check (may need to download language package)
vim.opt.swapfile = true -- disable creating swap file
--vim.opt.backupdir = '~/.cache/vim' -- directory to store backup files
vim.g.have_nerd_font = true -- to get various nerd font icons



--=====================
--- SETTING KEYMAPS ---
--=====================

local map = vim.keymap.set

-- In the NORMAL mode
map("n", "<C-S-Tab>", ":tabprevious<CR>")
map("n", "<C-Tab>",   ":tabnext<CR>")
map("n", "<C-t>",     ":tabnew<CR>")

-- In the INSERT mode
map("i", "<C-S-Tab>", "<Esc>:tabprevious<CR>i")
map("i", "<C-Tab>",   "<Esc>:tabnext<CR>i")
map("i", "<C-t>",     "<Esc>:tabnew<CR>")

--=====================



--============================================
--- SETTING UP Vim PLUGINS USING vim-plug? ---
--- (I've to get more context-knowledge    ---
--- regarding the same.)                   ---
--============================================

vim.cmd([[
	call plug#begin('~/.local/share/nvim/plugged')
	Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}
	Plug 'vim-airline/vim-airline'
	Plug 'vim-airline/vim-airline-themes'
	Plug 'DavyJonesStockings/iceclimber.nvim'
	call plug#end()
]])

-- Setting-up iceclimber
require("iceclimber").setup({})

--============================================



--===============================
--- FLOATING Ranger IN Neovim ---
--===============================

local function open_floating_ranger()
	local tmpfile = vim.fn.tempname()

-- Floating window size --
local width = math.floor(vim.o.columns * 0.8)
local height = math.floor(vim.o.lines * 0.8)
local row = math.floor((vim.o.lines - height) / 2)
local col = math.floor((vim.o.columns - width) / 2)

-- Create buffer
local buf = vim.api.nvim_create_buf(false, true)

-- Window options
local win = vim.api.nvim_open_win(buf, true, {
	relative = "editor",
	width = width,
	height = height,
	row = row,
	col = col,
	style = "minimal",
	border = "rounded"
})

-- Open Ranger in terminal
vim.fn.termopen({'ranger', '--choosefile='.. tmpfile})

-- Enter the terminal's INSERT mode 
vim.cmd('startinsert')

-- Start ranger
vim.api.nvim_create_autocmd("TermClose", {
	buffer = buf,
	once = true,
	callback = function()
		vim.api.nvim_win_close(win, true)

		if vim.fn.filereadable(tmpfile) == 1 then
			local file = vim.fn.readfile(tmpfile)[1]
			if file ~= nil and file ~= "" then
				vim.cmd("edit " .. vim.fn.fnameescape(file))
			end
		end
	end,
})
end

-- User command
vim.api.nvim_create_user_command('Ranger', open_floating_ranger, {})

-- Keybinding 
vim.keymap.set('n', '<leader>r', open_floating_ranger, { silent = true })
vim.cmd.colorscheme("morning")
vim.cmd.colorscheme("evening") -- to toggle evening colorscheme

--===============================



--==============================
--- reStructuredText PREVIEW ---
--==============================

local function rst_preview()
    -- Save the current buffer before rendering.
    vim.cmd("update")

    local source = vim.fn.expand("%:p")

    if source == "" then
	vim.notify("No file is currently open.", vim.log.levels.ERROR)
	return
    end

    if vim.fn.executable("rst2html") == 0 then
	vim.notify(
	    "Docutils is not installed. Install `python3-docutils`.",
	    vim.log.levels.ERROR
	)
	return
    end

    -- Generate HTML in a temporary location.
    local output = vim.fn.tempname() .. ".html"

    vim.fn.jobstart({
	"rst2html",
	source,
	output
    }, {
	on_exit = function(_, code)
	    vim.schedule(function()
		if code ~= 0 then
		    vim.notify(
			"RST rendering failed.",
			vim.log.levels.ERROR
		    )
		    return
		end

		-- Open rendered HTML in the default browser.
		vim.fn.jobstart({
		    "xdg-open",
		    output
		}, {
		    detach = true
		})

		vim.notify("RST preview generated.")
	    end)
	end
    })
end

-- User commmand
vim.api.nvim_create_user_command(
    "RSTPreview",
    rst_preview,
    {}
)

-- Keybinding
vim.keymap.set(
    "n",
    "<leader>p",
    rst_preview,
    { desc = "Preview reStructuredText" }
)

--==============================
