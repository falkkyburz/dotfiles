-- vim: set foldmethod=marker foldlevel=0:

-- {{{ Map Leader

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- This config does not use remote plugins from these language ecosystems.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Let Neovim's native dir.lua handle directories instead of legacy netrw.
vim.g.loaded_netrwPlugin = 1

-- }}}

-- {{{ Font

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- }}}

-- {{{ Options
--
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.o.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
-- vim.o.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.o.mouse = "a"

-- Don't show the mode, since it's already in the status line
vim.o.showmode = false
vim.o.showtabline = 0
vim.o.termguicolors = true

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

-- Enable break indent
vim.o.breakindent = true

-- Enable undo/redo changes even after closing and reopening a file
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.o.signcolumn = "yes"

-- Decrease update time
vim.o.updatetime = 250

-- Decrease mapped sequence wait time
vim.o.timeoutlen = 300

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
--
--  Notice listchars is set using `vim.opt` instead of `vim.o`.
--  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
--   See `:help lua-options`
--   and `:help lua-guide-options`
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Preview substitutions live, as you type!
vim.o.inccommand = "split"

-- Show which line your cursor is on
vim.o.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 10

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
-- See `:help 'confirm'`
vim.o.confirm = true

-- Tab key behavior
-- `tabstop` controls the visual width of a real tab character.
-- `shiftwidth` controls how many columns are used for auto-indentation and `>>`/`<<`.
-- `softtabstop` controls how many columns are inserted when pressing <Tab> in insert mode.
-- Without setting `shiftwidth`, Neovim uses its default of 8, so indentation
-- commands like `>>` or automatic indentation could use 8 spaces.
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.smarttab = true

-- Turn off autoformat on startup
vim.g.disable_autoformat = true

-- }}}

-- {{{ Basic Keymaps
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Diagnostic Config & Keymaps
-- See :help vim.diagnostic.Opts
vim.diagnostic.config({
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	underline = { severity = { min = vim.diagnostic.severity.WARN } },

	-- Can switch between these as you prefer
	virtual_text = true, -- Text shows up at the end of the line
	virtual_lines = false, -- Text shows up underneath the line, with virtual lines

	-- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
})

vim.keymap.set("n", "<leader>dq", vim.diagnostic.setloclist, { desc = "Open diagnostic location list" })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- Move lines
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })

vim.keymap.set("i", "<A-j>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down" })
vim.keymap.set("i", "<A-k>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up" })

vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Use the current file's Git root, falling back to the working directory.
local function project_root()
	local name = vim.api.nvim_buf_get_name(0)
	local start = vim.bo.buftype == "" and name ~= "" and name or vim.fn.getcwd()
	return vim.fs.root(start, ".git") or vim.fn.getcwd()
end

-- Hide the terminal window without stopping its shell or losing scrollback.
local terminal_buf
local function toggle_terminal()
	if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
		local win = vim.fn.bufwinid(terminal_buf)
		if win ~= -1 then
			if #vim.api.nvim_tabpage_list_wins(0) == 1 then
				vim.cmd("enew")
			else
				vim.api.nvim_win_close(win, false)
			end
			return
		end
	end
	local cwd = project_root()
	vim.cmd("botright 12split")
	if terminal_buf and vim.api.nvim_buf_is_valid(terminal_buf) then
		vim.api.nvim_win_set_buf(0, terminal_buf)
	else
		vim.cmd("enew")
		terminal_buf = vim.api.nvim_get_current_buf()
		local buf = terminal_buf
		vim.fn.jobstart(vim.o.shell, {
			term = true,
			cwd = cwd,
			on_exit = function()
				if terminal_buf == buf then terminal_buf = nil end
			end,
		})
	end
	vim.cmd("startinsert")
end
vim.keymap.set("n", "<leader>k", toggle_terminal, { desc = "Toggle terminal" })
vim.keymap.set({ "n", "t" }, "<C-\\>", toggle_terminal, { desc = "Toggle terminal" })

-- Buffers / Files
vim.keymap.set("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bd", function()
	require("mini.bufremove").delete(0, false)
end, { desc = "Close file, keep split" })

vim.keymap.set("n", "<leader>-", "<cmd>vertical resize -4<cr>", { desc = "Decrease width" })
vim.keymap.set("n", "<leader>=", "<cmd>vertical resize +4<cr>", { desc = "Increase width" })
vim.keymap.set("n", "<leader>x", function()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		vim.notify("Buffer has no file", vim.log.levels.WARN)
		return
	end

	vim.system({ "chmod", "+x", file }, { text = true }, function(result)
		vim.schedule(function()
			if result.code == 0 then
				vim.notify("Made executable: " .. vim.fn.fnamemodify(file, ":~:."))
			else
				local message = vim.trim(result.stderr or "")
				vim.notify(message ~= "" and message or "chmod failed", vim.log.levels.ERROR)
			end
		end)
	end)
end, { desc = "Make file executable" })

vim.g.gruvbox_contrast_dark = "hard"
vim.g.gruvbox_contrast_light = "hard"

local function set_gruvbox(background)
	local contrast = vim.g["gruvbox_contrast_" .. background]
	-- gruvbox.nvim represents medium contrast with an empty string.
	contrast = contrast == "medium" and "" or contrast
	require("gruvbox").setup({
		contrast = contrast,
		transparent_mode = false,
	})
	vim.o.background = background
	vim.cmd.colorscheme("gruvbox")
end

local function sync_gruvbox()
	set_gruvbox("dark")
	if vim.fn.executable("gsettings") ~= 1 then
		return
	end

	local schema = "org.gnome.desktop.interface"
	local key = "color-scheme"
	local stopped = false
	local pending = ""
	local function apply(value)
		if stopped then
			return
		end
		local mode = value:match("'([^']+)'")
		if mode ~= "prefer-light" and mode ~= "prefer-dark" and mode ~= "default" then
			return
		end
		local background = mode == "prefer-light" and "light" or "dark"
		if vim.o.background ~= background then
			set_gruvbox(background)
		end
	end

	local monitor = vim.fn.jobstart({ "gsettings", "monitor", schema, key }, {
		on_stdout = function(_, data)
			if stopped then
				return
			end
			for i, chunk in ipairs(data) do
				if i > 1 then
					apply(pending)
					pending = ""
				end
				pending = pending .. chunk
			end
		end,
	})
	if monitor > 0 then
		vim.api.nvim_create_autocmd("VimLeavePre", {
			once = true,
			callback = function()
				stopped = true
				vim.fn.jobstop(monitor)
			end,
		})
	end

	local result = vim.system({ "gsettings", "get", schema, key }, { text = true }):wait(1000)
	if result.code == 0 then
		apply(result.stdout or "")
	end
end

vim.keymap.set("n", "<leader>tn", function()
	set_gruvbox("dark")
end, { desc = "Gruvbox dark" })

vim.keymap.set("n", "<leader>tl", function()
	set_gruvbox("light")
end, { desc = "Gruvbox light" })

vim.keymap.set("n", "<leader>bq", "<cmd>bp | bd #<CR>", {
	desc = "Delete buffer, keep split",
})

vim.keymap.set("n", "<leader>td", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "[T]oggle [D]iagnostics" })

-- Show/hide the buffer tabline at the top of the screen.
vim.keymap.set("n", "<leader>l", function()
	vim.o.showtabline = vim.o.showtabline == 0 and 2 or 0
end, { desc = "Toggle buffer tabline" })

-- }}}

-- {{{ Autocommands
--  See `:help lua-guide-autocommands`

-- Retire unused [No Name] placeholders after opening a file. Defer until file
-- pickers have finished switching windows, and preserve scratch text and splits.
vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("retire-empty-buffers", { clear = true }),
	callback = function(event)
		if vim.bo[event.buf].buftype ~= "" or vim.api.nvim_buf_get_name(event.buf) == "" then return end
		vim.schedule(function()
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if
					vim.api.nvim_buf_is_loaded(buf)
					and vim.bo[buf].buflisted
					and vim.bo[buf].buftype == ""
					and not vim.bo[buf].modified
					and vim.api.nvim_buf_get_name(buf) == ""
					and #vim.fn.win_findbuf(buf) == 0
					and vim.api.nvim_buf_line_count(buf) == 1
					and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
				then
					vim.api.nvim_buf_delete(buf, {})
				end
			end
		end)
	end,
})

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function()
		vim.opt_local.modified = false
		vim.opt_local.bufhidden = "hide"
		vim.keymap.set("n", "<leader>q", "<cmd>quit!<cr>", { buffer = true, desc = "Close terminal" })
	end,
})

-- }}}

-- {{{ C/C++ helpers

local cpp = {}
local cpp_root_markers = { "CMakePresets.json", "CMakeLists.txt", "compile_commands.json", "Makefile", ".git" }

function cpp.root()
	local start = vim.api.nvim_buf_get_name(0)
	if start == "" then start = vim.uv.cwd() end
	local stat = vim.uv.fs_stat(start)
	if stat and stat.type == "file" then start = vim.fs.dirname(start) end
	local found = vim.fs.find(cpp_root_markers, { upward = true, path = start })[1]
	return found and vim.fs.dirname(found) or vim.uv.cwd()
end

local function cpp_build_dir()
	return cpp.root() .. "/build"
end

local function cpp_project_has(name)
	return vim.uv.fs_stat(cpp.root() .. "/" .. name) ~= nil
end

local cpp_errorformat = table.concat({
	"%f:%l:%c: %trror: %m",
	"%f:%l:%c: %tarning: %m",
	"%f:%l:%c: %m",
	"%f:%l: %trror: %m",
	"%f:%l: %tarning: %m",
	"%f:%l: %m",
	"%-G%.%#",
}, ",")

local function cpp_run(name, cmd, opts)
	opts = opts or {}
	vim.notify(name .. " started", vim.log.levels.INFO)
	vim.system(cmd, { cwd = opts.cwd or cpp.root(), text = true }, function(result)
		vim.schedule(function()
			local output = (result.stdout or "") .. (result.stderr or "")
			vim.fn.setqflist({}, " ", {
				title = name,
				lines = vim.split(output, "\n", { trimempty = true }),
				efm = opts.efm or cpp_errorformat,
			})
			if result.code == 0 then
				vim.notify(name .. " succeeded", vim.log.levels.INFO)
			else
				vim.notify(name .. " failed (exit " .. result.code .. ")", vim.log.levels.ERROR)
				vim.cmd.copen()
			end
		end)
	end)
end

function cpp.configure()
	if not cpp_project_has("CMakeLists.txt") then
		vim.notify("No CMakeLists.txt found in project root", vim.log.levels.WARN)
		return
	end
	cpp_run("CMake configure", {
		"cmake",
		"-S",
		cpp.root(),
		"-B",
		cpp_build_dir(),
		"-G",
		"Ninja",
		"-DCMAKE_BUILD_TYPE=Debug",
		"-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
	})
end

function cpp.build()
	if cpp_project_has("CMakeLists.txt") then
		cpp_run("CMake build", { "cmake", "--build", cpp_build_dir() })
	elseif cpp_project_has("Makefile") then
		cpp_run("Make build", { "make", "-j" .. tostring(vim.uv.available_parallelism()) })
	else
		vim.notify("No CMakeLists.txt or Makefile found", vim.log.levels.WARN)
	end
end

function cpp.clean()
	if cpp_project_has("CMakeLists.txt") then
		cpp_run("CMake clean", { "cmake", "--build", cpp_build_dir(), "--target", "clean" })
	elseif cpp_project_has("Makefile") then
		cpp_run("Make clean", { "make", "clean" })
	else
		vim.notify("No CMakeLists.txt or Makefile found", vim.log.levels.WARN)
	end
end

function cpp.test()
	if cpp_project_has("CMakeLists.txt") then
		cpp_run(
			"CTest",
			{ "ctest", "--test-dir", cpp_build_dir(), "--output-on-failure" },
			{ efm = "%f:%l: %m,%-G%.%#" }
		)
	elseif cpp_project_has("Makefile") then
		cpp_run("Make test", { "make", "test" })
	else
		vim.notify("No CMakeLists.txt or Makefile found", vim.log.levels.WARN)
	end
end

function cpp.tidy()
	local file = vim.api.nvim_buf_get_name(0)
	if not vim.tbl_contains({ "c", "cpp" }, vim.bo.filetype) or file == "" then
		vim.notify("Clang-tidy requires a C or C++ file", vim.log.levels.WARN)
		return
	end
	cpp_run("Clang-tidy", { "clang-tidy", "-p", cpp_build_dir(), file })
end

local function cpp_executables()
	local files = vim.fn.glob(cpp_build_dir() .. "/**/*", false, true)
	return vim.tbl_filter(function(path)
		return vim.fn.isdirectory(path) == 0
			and vim.fn.executable(path) == 1
			and not path:find("/CMakeFiles/")
	end, files)
end

function cpp.debug_program()
	local choices = cpp_executables()
	local default = choices[1] or (cpp_build_dir() .. "/")
	return vim.fn.input("Executable: ", default, "file")
end

local function cpp_switch_header()
	if vim.fn.exists(":LspClangdSwitchSourceHeader") == 2 then
		vim.cmd.LspClangdSwitchSourceHeader()
	else
		vim.notify("clangd is not attached", vim.log.levels.WARN)
	end
end

function cpp.setup()
	vim.api.nvim_create_user_command("CMakeConfigure", cpp.configure, {})
	vim.api.nvim_create_user_command("CMakeBuild", cpp.build, {})
	vim.api.nvim_create_user_command("CMakeClean", cpp.clean, {})
	vim.api.nvim_create_user_command("CTest", cpp.test, {})
	vim.api.nvim_create_user_command("ClangTidy", cpp.tidy, {})

	vim.keymap.set("n", "<leader>cc", cpp.configure, { desc = "CMake configure" })
	vim.keymap.set("n", "<leader>cb", cpp.build, { desc = "CMake build" })
	vim.keymap.set("n", "<leader>cx", cpp.clean, { desc = "CMake clean" })
	vim.keymap.set("n", "<leader>ct", cpp.test, { desc = "CTest" })
	vim.keymap.set("n", "<leader>ca", cpp.tidy, { desc = "Clang-tidy current file" })
	vim.keymap.set("n", "<leader>ch", cpp_switch_header, { desc = "C/C++ switch source/header" })

	local warned = {}
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("cpp-compilation-database", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if not client or client.name ~= "clangd" then return end
			local root = client.root_dir or cpp.root()
			local candidates = { root .. "/compile_commands.json", root .. "/build/compile_commands.json" }
			if
				not warned[root]
				and not vim.iter(candidates):any(function(path) return vim.uv.fs_stat(path) ~= nil end)
			then
				warned[root] = true
				vim.notify("clangd: no compile_commands.json found; run :CMakeConfigure", vim.log.levels.WARN)
			end
		end,
	})
end

-- }}}

-- {{{ Install `lazy.nvim` plugin manager
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		error("Error cloning lazy.nvim:\n" .. out)
	end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- }}}

-- {{{ Configure and install plugins
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require("lazy").setup({
	-- NOTE: Plugins can be added via a link or github org/name. To run setup automatically, use `opts = {}`
	-- Detect the indentation style of existing files and match it (e.g. 2 or 4 spaces).
	{ "NMAC427/guess-indent.nvim", opts = {} },
	{ "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

	-- Alternatively, use `config = function() ... end` for full control over the configuration.
	-- If you prefer to call `setup` explicitly, use:
	--    {
	--        'lewis6991/gitsigns.nvim',
	--        config = function()
	--            require('gitsigns').setup({
	--                -- Your gitsigns configuration here
	--            })
	--        end,
	--    }
	--
	-- Here is a more advanced example where we pass configuration
	-- options to `gitsigns.nvim`.
	--
	-- See `:help gitsigns` to understand what the configuration keys do
	{ -- Adds git related signs to the gutter, as well as utilities for managing changes
		"lewis6991/gitsigns.nvim",
		---@module 'gitsigns'
		---@type Gitsigns.Config
		---@diagnostic disable-next-line: missing-fields
		opts = {
			signs = {
				add = { text = "+" }, ---@diagnostic disable-line: missing-fields
				change = { text = "~" }, ---@diagnostic disable-line: missing-fields
				delete = { text = "_" }, ---@diagnostic disable-line: missing-fields
				topdelete = { text = "‾" }, ---@diagnostic disable-line: missing-fields
				changedelete = { text = "~" }, ---@diagnostic disable-line: missing-fields
			},
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
				end
				map("n", "]c", function()
					if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
				end, "Next Git hunk")
				map("n", "[c", function()
					if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
				end, "Previous Git hunk")
				map({ "n", "v" }, "<leader>hs", gs.stage_hunk, "Git stage hunk")
				map({ "n", "v" }, "<leader>hr", gs.reset_hunk, "Git reset hunk")
				map("n", "<leader>hu", gs.undo_stage_hunk, "Git undo staged hunk")
				map("n", "<leader>hp", gs.preview_hunk, "Git preview hunk")
				map("n", "<leader>hb", gs.blame_line, "Git blame line")
				map("n", "<leader>hd", gs.diffthis, "Git diff index")
			end,
		},
	},

	-- NOTE: Plugins can also be configured to run Lua code when they are loaded.
	--
	-- This is often very useful to both group configuration, as well as handle
	-- lazy loading plugins that don't need to be loaded immediately at startup.
	--
	-- For example, in the following configuration, we use:
	--  event = 'VimEnter'
	--
	-- which loads which-key before all the UI elements are loaded. Events can be
	-- normal autocommands events (`:help autocmd-events`).
	--
	-- Then, because we use the `opts` key (recommended), the configuration runs
	-- after the plugin has been loaded as `require(MODULE).setup(opts)`.

	{ -- Useful plugin to show you pending keybinds.
		"folke/which-key.nvim",
		event = "VimEnter",
		---@module 'which-key'
		---@type wk.Opts
		---@diagnostic disable-next-line: missing-fields
		opts = {
			-- delay between pressing a key and opening which-key (milliseconds)
			delay = 0,
			icons = { mappings = vim.g.have_nerd_font },

			-- Document existing key chains
			spec = {
				{ "<leader>b", group = "[B]uffer" },
				{ "<leader>c", group = "[C]/C++", mode = { "n", "v" } },
				{ "<leader>d", group = "[D]ebug/diagnostics", mode = { "n", "v" } },
				{ "<leader>s", group = "[S]earch", mode = { "n", "v" } },
				{ "<leader>t", group = "[T]oggle" },
				{ "<leader>g", group = "[G]it" },
				{ "<leader>h", group = "Git [H]unk", mode = { "n", "v" } }, -- Enable gitsigns recommended keymaps first
				{ "gr", group = "LSP Actions", mode = { "n" } },
			},
		},
	},

	-- NOTE: Plugins can specify dependencies.
	--
	-- The dependencies are proper plugin specifications as well - anything
	-- you do for a plugin at the top level, you can do for a dependency.
	--
	-- Use the `dependencies` key to specify the dependencies of a particular plugin

	{ -- Fuzzy Finder (files, lsp, etc)
		"nvim-telescope/telescope.nvim",
		-- By default, Telescope is included and acts as your picker for everything.

		-- If you would like to switch to a different picker (like snacks, or fzf-lua),
		-- disable Telescope and add your replacement's plugin spec here.

		-- Note: If you customize your config for yourself,
		-- it’s best to remove the Telescope plugin config entirely
		-- instead of just disabling it here, to keep your config clean.
		enabled = true,
		event = "VimEnter",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ -- If encountering errors, see telescope-fzf-native README for installation instructions
				"nvim-telescope/telescope-fzf-native.nvim",

				-- `build` is used to run some command when the plugin is installed/updated.
				-- This is only run then, not every time Neovim starts up.
				build = "make",

				-- `cond` is a condition used to determine whether this plugin should be
				-- installed and loaded.
				cond = function()
					return vim.fn.executable("make") == 1
				end,
			},
			{ "nvim-telescope/telescope-ui-select.nvim" },

			-- Useful for getting pretty icons, but requires a Nerd Font.
			{ "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
		},
		config = function()
			-- Telescope is a fuzzy finder that comes with a lot of different things that
			-- it can fuzzy find! It's more than just a "file finder", it can search
			-- many different aspects of Neovim, your workspace, LSP, and more!
			--
			-- The easiest way to use Telescope, is to start by doing something like:
			--  :Telescope help_tags
			--
			-- After running this command, a window will open up and you're able to
			-- type in the prompt window. You'll see a list of `help_tags` options and
			-- a corresponding preview of the help.
			--
			-- Two important keymaps to use while in Telescope are:
			--  - Insert mode: <c-/>
			--  - Normal mode: ?
			--
			-- This opens a window that shows you all of the keymaps for the current
			-- Telescope picker. This is really useful to discover what Telescope can
			-- do as well as how to actually do it!

			-- [[ Configure Telescope ]]
			-- See `:help telescope` and `:help telescope.setup()`
			require("telescope").setup({
				-- You can put your default mappings / updates / etc. in here
				--  All the info you're looking for is in `:help telescope.setup()`
				--
				-- defaults = {
				--   mappings = {
				--     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
				--   },
				-- },
				pickers = {
					find_files = {
						hidden = true,
						no_ignore = false,
					},
				},
				extensions = {
					["ui-select"] = { require("telescope.themes").get_dropdown() },
				},
			})

			-- Enable Telescope extensions if they are installed
			pcall(require("telescope").load_extension, "fzf")
			pcall(require("telescope").load_extension, "ui-select")

			-- See `:help telescope.builtin`
			local builtin = require("telescope.builtin")
			vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
			vim.keymap.set("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
			local function find_project_files()
				builtin.find_files({ cwd = project_root() })
			end
			vim.keymap.set("n", "<leader>sf", find_project_files, { desc = "[S]earch [F]iles" })
			vim.keymap.set("n", "<leader><CR>", find_project_files, { desc = "Find project files" })
			vim.keymap.set("n", "<leader><leader>", builtin.buffers, { desc = "Find open buffers" })
			vim.keymap.set("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
			vim.keymap.set({ "n", "v" }, "<leader>sw", function()
				builtin.grep_string({ cwd = project_root() })
			end, { desc = "[S]earch current [W]ord" })
			vim.keymap.set("n", "<leader>sg", function()
				builtin.live_grep({ cwd = project_root() })
			end, { desc = "[S]earch by [G]rep" })
			vim.keymap.set("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
			vim.keymap.set("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
			vim.keymap.set("n", "<leader>s.", builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
			vim.keymap.set("n", "<leader>sc", builtin.commands, { desc = "[S]earch [C]ommands" })
			vim.keymap.set("n", "<leader>sb", builtin.buffers, { desc = "[S]earch open [B]uffers" })

			-- This runs on LSP attach per buffer (see main LSP attach function in 'neovim/nvim-lspconfig' config for more info,
			-- it is better explained there). This allows easily switching between pickers if you prefer using something else!
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("telescope-lsp-attach", { clear = true }),
				callback = function(event)
					local buf = event.buf
					vim.keymap.set("n", "gd", builtin.lsp_definitions, { buffer = buf, desc = "Go to definition" })
					vim.keymap.set("n", "gi", builtin.lsp_implementations, { buffer = buf, desc = "Go to implementation" })
					vim.keymap.set("n", "gy", builtin.lsp_type_definitions, { buffer = buf, desc = "Go to type definition" })

					-- Find references for the word under your cursor.
					vim.keymap.set("n", "grr", builtin.lsp_references, { buffer = buf, desc = "[G]oto [R]eferences" })

					-- Jump to the implementation of the word under your cursor.
					-- Useful when your language has ways of declaring types without an actual implementation.
					vim.keymap.set(
						"n",
						"gri",
						builtin.lsp_implementations,
						{ buffer = buf, desc = "[G]oto [I]mplementation" }
					)

					-- Jump to the definition of the word under your cursor.
					-- This is where a variable was first declared, or where a function is defined, etc.
					-- To jump back, press <C-t>.
					vim.keymap.set("n", "grd", builtin.lsp_definitions, { buffer = buf, desc = "[G]oto [D]efinition" })

					-- Fuzzy find all the symbols in your current document.
					-- Symbols are things like variables, functions, types, etc.
					vim.keymap.set(
						"n",
						"gO",
						builtin.lsp_document_symbols,
						{ buffer = buf, desc = "Open Document Symbols" }
					)

					-- Fuzzy find all the symbols in your current workspace.
					-- Similar to document symbols, except searches over your entire project.
					vim.keymap.set(
						"n",
						"gW",
						builtin.lsp_dynamic_workspace_symbols,
						{ buffer = buf, desc = "Open Workspace Symbols" }
					)

					-- Jump to the type of the word under your cursor.
					-- Useful when you're not sure what type a variable is and you want to see
					-- the definition of its *type*, not where it was *defined*.
					vim.keymap.set(
						"n",
						"grt",
						builtin.lsp_type_definitions,
						{ buffer = buf, desc = "[G]oto [T]ype Definition" }
					)
				end,
			})

			-- Override default behavior and theme when searching
			vim.keymap.set("n", "<leader>/", function()
				-- You can pass additional configuration to Telescope to change the theme, layout, etc.
				builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
					winblend = 10,
					previewer = false,
				}))
			end, { desc = "[/] Fuzzily search in current buffer" })

			-- It's also possible to pass additional configuration options.
			--  See `:help telescope.builtin.live_grep()` for information about particular keys
			vim.keymap.set("n", "<leader>s/", function()
				builtin.live_grep({
					grep_open_files = true,
					prompt_title = "Live Grep in Open Files",
				})
			end, { desc = "[S]earch [/] in Open Files" })

			-- Shortcut for searching your Neovim configuration files
			vim.keymap.set("n", "<leader>sn", function()
				builtin.find_files({ cwd = vim.fn.stdpath("config") })
			end, { desc = "[S]earch [N]eovim files" })
		end,
	},

	-- LSP Plugins
	{
		-- Main LSP Configuration
		"neovim/nvim-lspconfig",
		dependencies = {
			-- Automatically install LSPs and related tools to stdpath for Neovim
			-- Mason must be loaded before its dependents so we need to set it up here.
			-- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
			{
				"mason-org/mason.nvim",
				---@module 'mason.settings'
				---@type MasonSettings
				---@diagnostic disable-next-line: missing-fields
				opts = {},
			},
			-- Maps LSP server names between nvim-lspconfig and Mason package names.
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",

			-- Useful status updates for LSP.
			{ "j-hui/fidget.nvim", opts = {} },
		},
		config = function()
			-- Brief aside: **What is LSP?**
			--
			-- LSP is an initialism you've probably heard, but might not understand what it is.
			--
			-- LSP stands for Language Server Protocol. It's a protocol that helps editors
			-- and language tooling communicate in a standardized fashion.
			--
			-- In general, you have a "server" which is some tool built to understand a particular
			-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
			-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
			-- processes that communicate with some "client" - in this case, Neovim!
			--
			-- LSP provides Neovim with features like:
			--  - Go to definition
			--  - Find references
			--  - Autocompletion
			--  - Symbol Search
			--  - and more!
			--
			-- Thus, Language Servers are external tools that must be installed separately from
			-- Neovim. This is where `mason` and related plugins come into play.
			--
			-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
			-- and elegantly composed help section, `:help lsp-vs-treesitter`

			--  This function gets run when an LSP attaches to a particular buffer.
			--    That is to say, every time a new file is opened that is associated with
			--    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
			--    function will be executed to configure the current buffer
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
				callback = function(event)
					-- NOTE: Remember that Lua is a real programming language, and as such it is possible
					-- to define small helper and utility functions so you don't have to repeat yourself.
					--
					-- In this case, we create a function that lets us more easily define mappings specific
					-- for LSP related items. It sets the mode, buffer and description for us each time.
					local map = function(keys, func, desc, mode)
						mode = mode or "n"
						vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end

					-- Rename the variable under your cursor.
					--  Most Language Servers support renaming across files, etc.
					map("grn", vim.lsp.buf.rename, "[R]e[n]ame")

					-- Execute a code action, usually your cursor needs to be on top of an error
					-- or a suggestion from your LSP for this to activate.
					map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })

					-- WARN: This is not Goto Definition, this is Goto Declaration.
					--  For example, in C this would take you to the header.
					map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
					map("gD", vim.lsp.buf.declaration, "Go to declaration")
					map("K", vim.lsp.buf.hover, "Hover documentation")

					-- The following two autocommands are used to highlight references of the
					-- word under your cursor when your cursor rests there for a little while.
					--    See `:help CursorHold` for information about when this is executed
					--
					-- When you move your cursor, the highlights will be cleared (the second autocommand).
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					if client and client:supports_method("textDocument/documentHighlight", event.buf) then
						local highlight_augroup =
							vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.document_highlight,
						})

						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = event.buf,
							group = highlight_augroup,
							callback = vim.lsp.buf.clear_references,
						})

						vim.api.nvim_create_autocmd("LspDetach", {
							group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
							callback = function(event2)
								vim.lsp.buf.clear_references()
								vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
							end,
						})
					end

					-- The following code creates a keymap to toggle inlay hints in your
					-- code, if the language server you are using supports them
					--
					-- This may be unwanted, since they displace some of your code
					if client and client:supports_method("textDocument/inlayHint", event.buf) then
						map("<leader>th", function()
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
						end, "[T]oggle Inlay [H]ints")
					end
				end,
			})

			-- Enable the following language servers
			--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
			--  See `:help lsp-config` for information about keys and how to configure
			---@type table<string, vim.lsp.Config>
			local servers = {
				clangd = {
					cmd = {
						"clangd",
						"--background-index",
						"--clang-tidy",
						"--completion-style=detailed",
						"--header-insertion=iwyu",
						"--query-driver=/usr/bin/g++,/usr/bin/gcc,/usr/bin/clang++,/usr/bin/clang",
					},
				},
				-- gopls = {},
				-- pyright = {},
				-- rust_analyzer = {},
				--
				-- Some languages (like typescript) have entire language plugins that can be useful:
				--    https://github.com/pmizio/typescript-tools.nvim
				--
				-- But for many setups, the LSP (`ts_ls`) will work just fine
				-- ts_ls = {},

				stylua = {}, -- Used to format Lua code

				-- Special Lua Config, as recommended by neovim help docs
				lua_ls = {
					on_init = function(client)
						if client.workspace_folders then
							local path = client.workspace_folders[1].name
							if
								path ~= vim.fn.stdpath("config")
								and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
							then
								return
							end
						end

						client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
							runtime = {
								version = "LuaJIT",
								path = { "lua/?.lua", "lua/?/init.lua" },
							},
							workspace = {
								checkThirdParty = false,
								-- NOTE: this is a lot slower and will cause issues when working on your own configuration.
								--  See https://github.com/neovim/nvim-lspconfig/issues/3189
								library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
									"${3rd}/luv/library",
									"${3rd}/busted/library",
									vim.fn.expand("/usr/share/hypr/stubs"),
								}),
							},
						})
					end,
					settings = {
						Lua = {},
					},
				},
			}

			-- Ensure the servers and tools above are installed
			--
			-- To check the current status of installed tools and/or manually install
			-- other tools, you can run
			--    :Mason
			--
			-- You can press `g?` for help in this menu.
			local ensure_installed = vim.tbl_keys(servers or {})
			vim.list_extend(ensure_installed, {
				-- You can add other tools here that you want Mason to install
			})

			require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

			for name, server in pairs(servers) do
				vim.lsp.config(name, server)
				vim.lsp.enable(name)
			end
		end,
	},

	{ -- Autoformat
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = "",
				desc = "[F]ormat buffer",
			},
			{
				"<leader>tf",
				function()
					vim.g.disable_autoformat = not vim.g.disable_autoformat
					if vim.g.disable_autoformat then
						vim.notify("Autoformat disabled")
					else
						vim.notify("Autoformat enabled")
					end
				end,
				mode = "n",
				desc = "[T]oggle auto[F]ormat",
			},
		},
		---@module 'conform'
		---@type conform.setupOpts
		opts = {
			notify_on_error = false,
			format_on_save = function(bufnr)
				if vim.g.disable_autoformat then
					return nil
				end

				return {
					timeout_ms = 500,
					lsp_format = "fallback",
				}
			end,
			formatters_by_ft = {
				c = { "clang-format" },
				cpp = { "clang-format" },
				lua = { "stylua" },
				-- python = { "isort", "black" },
				-- javascript = { "prettierd", "prettier", stop_after_first = true },
			},
		},
	},

	{ -- Autocompletion
		"saghen/blink.cmp",
		event = "VimEnter",
		version = "1.*",
		dependencies = {
			-- Snippet Engine
			{
				"L3MON4D3/LuaSnip",
				version = "2.*",
				build = (function()
					-- Build Step is needed for regex support in snippets.
					-- This step is not supported in many windows environments.
					-- Remove the below condition to re-enable on windows.
					if vim.fn.has("win32") == 1 or vim.fn.executable("make") == 0 then
						return
					end
					return "make install_jsregexp"
				end)(),
				dependencies = {
					-- `friendly-snippets` contains a variety of premade snippets.
					--    See the README about individual language/framework/plugin snippets:
					--    https://github.com/rafamadriz/friendly-snippets
					-- {
					--   'rafamadriz/friendly-snippets',
					--   config = function()
					--     require('luasnip.loaders.from_vscode').lazy_load()
					--   end,
					-- },
				},
				opts = {},
			},
			{
				"rafamadriz/friendly-snippets",
				config = function()
					require("luasnip.loaders.from_vscode").lazy_load()
				end,
			},
		},
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = {
				-- 'default' (recommended) for mappings similar to built-in completions
				--   <c-y> to accept ([y]es) the completion.
				--    This will auto-import if your LSP supports it.
				--    This will expand snippets if the LSP sent a snippet.
				-- 'super-tab' for tab to accept
				-- 'enter' for enter to accept
				-- 'none' for no mappings
				--
				-- For an understanding of why the 'default' preset is recommended,
				-- you will need to read `:help ins-completion`
				--
				-- No, but seriously. Please read `:help ins-completion`, it is really good!
				--
				-- All presets have the following mappings:
				-- <tab>/<s-tab>: move to right/left of your snippet expansion
				-- <c-space>: Open menu or open docs if already open
				-- <c-n>/<c-p> or <up>/<down>: Select next/previous item
				-- <c-e>: Hide menu
				-- <c-k>: Toggle signature help
				--
				-- See :h blink-cmp-config-keymap for defining your own keymap
				preset = "default",

				-- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
				--    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
			},

			appearance = {
				-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
				-- Adjusts spacing to ensure icons are aligned
				nerd_font_variant = "mono",
			},

			completion = {
				-- By default, you may press `<c-space>` to show the documentation.
				-- Optionally, set `auto_show = true` to show the documentation after a delay.
				documentation = { auto_show = false, auto_show_delay_ms = 500 },
			},

			sources = {
				default = { "lsp", "path", "snippets" },
			},

			snippets = { preset = "luasnip" },

			-- Blink.cmp includes an optional, recommended rust fuzzy matcher,
			-- which automatically downloads a prebuilt binary when enabled.
			--
			-- By default, we use the Lua implementation instead, but you may enable
			-- the rust implementation via `'prefer_rust_with_warning'`
			--
			-- See :h blink-cmp-config-fuzzy for more information
			fuzzy = { implementation = "lua" },

			-- Shows a signature help window while you type arguments for a function
			signature = { enabled = true },
		},
	},
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
		},
		keys = {
			{ "<F5>", function() require("dap").continue() end, desc = "Debug: start/continue" },
			{ "<F1>", function() require("dap").step_into() end, desc = "Debug: step into" },
			{ "<F2>", function() require("dap").step_over() end, desc = "Debug: step over" },
			{ "<F3>", function() require("dap").step_out() end, desc = "Debug: step out" },
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug breakpoint" },
			{
				"<leader>dB",
				function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
				desc = "Debug conditional breakpoint",
			},
			{ "<leader>du", function() require("dapui").toggle() end, desc = "Debug UI" },
			{ "<leader>dr", function() require("dap").repl.open() end, desc = "Debug REPL" },
			{ "<leader>dx", function() require("dap").terminate() end, desc = "Debug terminate" },
		},
		config = function()
			local dap, dapui = require("dap"), require("dapui")
			dap.adapters.gdb = {
				type = "executable",
				command = "gdb",
				args = { "--quiet", "--interpreter=dap" },
			}
			dap.configurations.cpp = {
				{
					name = "Launch executable",
					type = "gdb",
					request = "launch",
					program = cpp.debug_program,
					cwd = function() return cpp.root() end,
					stopAtBeginningOfMainSubprogram = false,
				},
				{
					name = "Attach to process",
					type = "gdb",
					request = "attach",
					pid = require("dap.utils").pick_process,
					cwd = function() return cpp.root() end,
				},
			}
			dap.configurations.c = dap.configurations.cpp
			dapui.setup()
			dap.listeners.after.event_initialized["cpp_dapui"] = dapui.open
			dap.listeners.before.event_terminated["cpp_dapui"] = dapui.close
			dap.listeners.before.event_exited["cpp_dapui"] = dapui.close
		end,
	},

	{
		"ellisonleao/gruvbox.nvim",
		priority = 1000,
		lazy = false,
		config = sync_gruvbox,
	},
	-- Highlight todo, notes, etc in comments
	{
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		---@module 'todo-comments'
		---@type TodoOptions
		---@diagnostic disable-next-line: missing-fields
		opts = { signs = false },
	},

	{ -- Collection of various small independent plugins/modules
		"nvim-mini/mini.nvim",
		config = function()
			-- Better Around/Inside textobjects
			--
			-- Examples:
			--  - va)  - [V]isually select [A]round [)]paren
			--  - yinq - [Y]ank [I]nside [N]ext [Q]uote
			--  - ci'  - [C]hange [I]nside [']quote
			require("mini.ai").setup({ n_lines = 500 })

			-- Add/delete/replace surroundings (brackets, quotes, etc.)
			--
			-- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
			-- - sd'   - [S]urround [D]elete [']quotes
			-- - sr)'  - [S]urround [R]eplace [)] [']
			require("mini.surround").setup()

			-- Simple and easy statusline.
			--  You could remove this setup call if you don't like it,
			--  and try some other statusline plugin
			local statusline = require("mini.statusline")
			-- set use_icons to true if you have a Nerd Font
			statusline.setup({ use_icons = vim.g.have_nerd_font })

			-- You can configure sections in the statusline by overriding their
			-- default behavior. For example, here we set the section for
			-- cursor location to LINE:COLUMN
			---@diagnostic disable-next-line: duplicate-set-field
			statusline.section_location = function()
				return "%2l:%-2v %P"
			end

			-- ... and there is more!
			--  Check out: https://github.com/nvim-mini/mini.nvim
		end,
	},

	{ -- Tabs for open buffers at the top of the screen.
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "VeryLazy",
		opts = {
			options = {
				mode = "buffers",
				diagnostics = "nvim_lsp",
				separator_style = "thin",
				show_close_icon = false,
				-- Manage visibility ourselves via <leader>bb instead of letting
				-- bufferline hide/show when the number of buffers changes.
				auto_toggle_bufferline = false,
				offsets = {
					{
						filetype = "neo-tree",
						text = "Files",
						text_align = "left",
						separator = true,
					},
				},
			},
		},
	},

	{ -- Highlight, edit, and navigate code
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		build = ":TSUpdate",
		branch = "main",
		-- [[ Configure Treesitter ]] See `:help nvim-treesitter-intro`
		config = function()
			local parsers = {
				"bash",
				"c",
				"cmake",
				"cpp",
				"diff",
				"html",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"query",
				"vim",
				"vimdoc",
			}
			require("nvim-treesitter").install(parsers)
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					local buf, filetype = args.buf, args.match

					local language = vim.treesitter.language.get_lang(filetype)
					if not language then
						return
					end

					-- check if parser exists and load it
					if not vim.treesitter.language.add(language) then
						return
					end
					-- enables syntax highlighting and other treesitter features
					vim.treesitter.start(buf, language)

					-- enables treesitter based folds
					-- for more info on folds see `:help folds`
					-- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
					-- vim.wo.foldmethod = 'expr'

					-- enables treesitter based indentation
					vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end,
			})
		end,
	},
	-- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
	-- init.lua. If you want these files, they are in the repository, so you can just download them and
	-- place them in the correct locations.

	-- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
	--
	--  Here are some example plugins that I've included in the Kickstart repository.
	--  Uncomment any of the lines below to enable them (you will need to restart nvim).
	--
	-- require 'kickstart.plugins.debug',
	-- require 'kickstart.plugins.indent_line',
	-- require 'kickstart.plugins.lint',
	-- require 'kickstart.plugins.autopairs',
	require("kickstart.plugins.neo-tree"),
	require("kickstart.plugins.git")(project_root),
	-- require 'kickstart.plugins.gitsigns', -- adds gitsigns recommended keymaps

	-- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
	-- Or use telescope!
	-- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
	-- you can continue same window with `<space>sr` which resumes last telescope search
}, { ---@diagnostic disable-line: missing-fields
	ui = {
		-- If you are using a Nerd Font: set icons to an empty table which will use the
		-- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
		icons = vim.g.have_nerd_font and {} or {
			cmd = "⌘",
			config = "🛠",
			event = "📅",
			ft = "📂",
			init = "⚙",
			keys = "🗝",
			plugin = "🔌",
			runtime = "💻",
			require = "🌙",
			source = "📄",
			start = "🚀",
			task = "📌",
			lazy = "💤 ",
		},
	},
})

cpp.setup()

-- }}}

-- vim: ts=2 sts=2 sw=2 et
