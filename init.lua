vim.env.MYCLANGD = 'C:/Users/User/AppData/Local/clangd/config.yaml'
vim.env.MYWEZTERM = 'C:/Users/User/.wezterm.lua'
vim.env.MYCLINK = 'C:/Users/User/AppData/Local/clink/my_config.lua'

vim.o.guifont = "JetBrainsMonoNL NFM:h12"
vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,localoptions"

-- Needed for nvim.notify
vim.opt.termguicolors = true

vim.diagnostic.config({
	virtual_text = false,
	float = {
		border = '',
	},
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = '󰅚',
			[vim.diagnostic.severity.WARN] = '󰀪',
			[vim.diagnostic.severity.INFO] = '󰋽',
			[vim.diagnostic.severity.HINT] = '󰌶',
		},
	},
})

vim.g.fsync = false

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true
vim.g.tagbar_width = 26

-- [[ Setting options ]]
vim.o.number = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 0

vim.o.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.o.showmode = false

-- Sync clipboard between OS and Neovim.
vim.schedule(function()
	vim.o.clipboard = 'unnamedplus'
end)

vim.o.breakindent = true

vim.o.undofile = true

vim.o.signcolumn = 'yes'

vim.o.updatetime = 400
vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = true

vim.opt.listchars = { tab = '» ' }
vim.o.list = false

vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 5
vim.o.confirm = true

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Leader keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>r', ":AutoSession search<CR>", {desc = '[R]estore sessions'})

vim.keymap.set('n', '<leader>gb', function()
	vim.cmd('cd ' .. vim.fn.expand '%:p:h')
end, { desc = '[G]oto [b]uffer' })

vim.keymap.set('n', '<leader>gd', function()
	vim.lsp.buf.definition()
end, { desc = '[ ]oto [d]efinition' })

vim.keymap.set('n', '<leader>c', ':bp<bar>sp<bar>bn<bar>bd<CR>', { desc = '[C]lose current buffer' })
vim.keymap.set('n', '<leader>st', ':TagbarOpenAutoClose<CR>', { desc = '[S]earch in [t]ags' })

vim.keymap.set('n', '<tab>', ':bn<CR>')
vim.keymap.set('n', '<s-tab>', ':bp<CR>')
vim.keymap.set('n', '<M-o>', '<c-i>')

vim.keymap.set('n', '<leader>tf', function() vim.cmd('silent! :NvimTreeToggle<CR>') end, { desc = '[T]oggle [f]iles' })
vim.keymap.set('n', '<leader>tt', function() vim.cmd('silent! :TagbarToggle<CR>') end, { desc = '[T]oggle [t]ags' })
vim.keymap.set('n', '<F2>', function() vim.cmd('silent! :NvimTreeToggle<CR>') end, { desc = '[T]oggle [f]iles' })
vim.keymap.set('n', '<F3>', function() vim.cmd('silent! :TagbarToggle<CR>') end, { desc = '[T]oggle [t]ags' })
vim.keymap.set('n', '<F4>', function()
	vim.diagnostic.open_float(nil, { focus = false })
end)

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

local is_terminal_open = false
local terminal_id = -1
local last_buf = -1
vim.keymap.set({'n', 't'}, '<C-t>', function()
	local terminal_valid = terminal_id ~= -1 and vim.fn.bufexists(terminal_id) == 1
	local buffer_valid = last_buf ~= -1 and vim.fn.bufexists(last_buf) == 1

	if not terminal_valid then
		last_buf = vim.fn.bufnr()
		vim.cmd(":terminal")
		terminal_id = vim.fn.bufnr()
		vim.bo[terminal_id].buflisted = false
		is_terminal_open = true
	elseif not is_terminal_open then
		last_buf = vim.fn.bufnr()
		vim.cmd(":buffer " .. terminal_id)
		is_terminal_open = true
	else
		if not buffer_valid then
			local bufs = vim.api.nvim_list_bufs()
			if #bufs == 0 then
				return
			end
			last_buf = bufs[1]
		end
		terminal_id = vim.fn.bufnr()
		vim.cmd(":buffer " .. last_buf)
		is_terminal_open = false
	end
end)

vim.api.nvim_create_autocmd('BufEnter', {
	callback = function (args)
		if args == nil then return end

		is_terminal_open = (args[0] == terminal_id)
	end
})

vim.keymap.set('n', '<Up>', '<C-w>+')
vim.keymap.set('n', '<Down>', '<C-w>-')
vim.keymap.set('n', '<Left>', '<C-w><')
vim.keymap.set('n', '<Right>', '<C-w>>')

vim.keymap.set('n', '<C-n>', 'o<Esc>')

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
	desc = 'Highlight when yanking (copying) text',
	group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
	callback = function()
		vim.hl.on_yank {
			timeout = 100,
		}
	end,
})

local Plug = vim.fn['plug#']
vim.call('plug#begin')

-- Themes
Plug('folke/tokyonight.nvim')
Plug('rose-pine/neovim')
Plug('morhetz/gruvbox')
Plug('Alexis12119/nightly.nvim')

Plug('folke/lazydev.nvim')
Plug('shellRaining/hlchunk.nvim')
Plug('folke/which-key.nvim')

-- Java config
Plug('MunifTanjim/nui.nvim')
Plug('mfussenegger/nvim-dap')
Plug('nvim-java/nvim-java')

Plug('saghen/blink.cmp', {['branch'] = 'v1'})
Plug('rcarriga/nvim-notify')
Plug('nvim-telescope/telescope-fzf-native.nvim')
Plug('nvim-lua/plenary.nvim')

Plug('nvim-telescope/telescope-fzf-native.nvim', { ['do'] = 'make' })
Plug('nvim-telescope/telescope-ui-select.nvim')
Plug('nvim-tree/nvim-web-devicons')
Plug('nvim-telescope/telescope.nvim')

-- Plug('ibhagwan/fzf-lua')
Plug('rmagatti/auto-session')

Plug('nvim-lualine/lualine.nvim')
Plug('neovim/nvim-lspconfig')

Plug('mason-org/mason.nvim')
Plug('mason-org/mason-lspconfig.nvim')

Plug("MunifTanjim/nui.nvim")
Plug('kawre/leetcode.nvim', { ['do'] = ":TSUpdate html" })

Plug('nvim-tree/nvim-tree.lua')
Plug('akinsho/bufferline.nvim', { ['tag'] = '*' })


vim.call('plug#end')

local function prequire(...)
  local status, lib = pcall(require, ...)
  if(status) then return lib end
  return nil
end

local function setup_plugin(name, obj)
	local pkg = prequire(name)
	if(pkg) then
		pkg.setup(obj)
	else
		require('notify')("Failed to setup '" .. name .. "'")
	end
end

setup_plugin('lazydev', {
	ft = "lua",
	library = {
		"nvim-dap-ui",
		"nvim-nio",
	},
})

setup_plugin('rose-pine', {
	styles = { italic = false }
})

vim.cmd('silent! colorscheme tokyonight-night')
-- vim.cmd('silent! colorscheme rose-pine-moon')

setup_plugin("hlchunk", {
	indent = {
		enable = true
	},
	chunk = {
		enable = false,
		delay = 0,
	  chars = {
	    horizontal_line = "─",
	    vertical_line = "│",
	    left_top = "┌",
	    left_bottom = "└",
	    right_arrow = "─",
	  },
	  style = "#00ffff",
	},
})

setup_plugin("which-key", {
	delay = 0,
	icons = {
			mappings = vim.g.have_nerd_font,
		},

	spec = {
		{ '<leader>s', group = '[S]earch' },
		{ '<leader>t', group = '[T]oggle' },
		{ '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
	},
})

setup_plugin("telescope", {
	extensions = {
		['ui-select'] = {
			require('telescope.themes').get_dropdown(),
		},
	},
	pickers = {
		colorscheme = {
			enable_preview = true,
		},
	},
})

pcall(require('telescope').load_extension, 'fzf')
pcall(require('telescope').load_extension, 'ui-select')

local builtin = require 'telescope.builtin'
vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>/', function()
	builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
		winblend = 10,
		previewer = false,
	})
end, { desc = '[/] Fuzzily search in current buffer' })

vim.keymap.set('n', '<leader>s/', function()
	builtin.live_grep {
		grep_open_files = true,
		prompt_title = 'Live Grep in Open Files',
	}
end, { desc = '[S]earch [/] in Open Files' })

vim.keymap.set('n', '<leader>sn', function()
	builtin.find_files { cwd = vim.fn.stdpath 'config' }
end, { desc = '[S]earch [N]eovim files' })

setup_plugin('mason')
setup_plugin('mason-lspconfig')
setup_plugin('java', {
	spring_boot_tools = {
		enable = false,
	},
	jdk = {
		path = "C:\\Progra~1\\Java\\jdk-21\\"
	}
})


setup_plugin('lualine', {
	sections = {
	  lualine_a = {'mode'},
	  lualine_b = {'branch', 'diagnostics'},
	  lualine_c = {'filename'},
	  lualine_x = {'encoding', 'lsp_status', 'filetype'},
	  lualine_y = {'progress'},
	  lualine_z = {'location'}
	}
})

setup_plugin('blink.cmp', {
	fuzzy = { implementation = 'lua' },
	keymap = {
		preset = 'super-tab',
		['<C-s>'] = { 'show' },
	},
	completion = {
		documentation = {
			auto_show = true,
		},
	},
    signature = { enabled = true }
})

vim.keymap.set("i", "<C-k>", function()
    local cmp = require("blink.cmp")
    if cmp.is_signature_visible() then
        cmp.hide_signature()
    else
        cmp.show_signature()
    end
end)


setup_plugin('notify', {
	render = "compact"
})

local function explode(str, pattern)
	local list = {}

	local idx, pidx = 0, 0
	repeat
		pidx = idx
		idx = string.find(str, pattern, idx + 1) or 0

 		--If idx equals 0, then idx-1 will be -1 and we'll go to the end of our string
		local ss = string.sub(str, pidx + 1, idx - 1)
		if string.len(ss) ~= 0 then
			table.insert(list, ss)
		end
	until idx == 0

	return list
end

local function label(path)
	path = vim.fn.getcwd()
	local list = explode(path, '[/\\]')
	return ' ' .. list[#list]
end

setup_plugin('nvim-tree', {
	sync_root_with_cwd = true,
	disable_netrw = false,
	hijack_netrw = true,
	renderer = {
		root_folder_label = label,
		group_empty = label,
	},
})

setup_plugin('bufferline', {
	options = {
		custom_filter = function(buf_number, buf_numbers)
			if vim.bo[buf_number].buftype ~= "terminal" then
				return true
			end
		end
	}
})

setup_plugin('auto-session', {
	auto_restore_last_session = false
})


if vim.fn.argv(0) ~= nil and vim.fn.argv(0) == 'leetcode.nvim' then
	setup_plugin('leetcode', {
		storage = {
			home = "C:\\Users\\User\\Desktop\\programowanie\\leetcode"
		},
		picker = {
			provider = "telescope"
		},
		injector = {
			["cpp"] = {
				imports = function()
					-- return a different list to omit default imports
					return { "#include <bits/stdc++.h>", "using namespace std;" }
				end,
				after = "int main() {}",
			}
		}
	})
end

vim.lsp.config('jdtls', {
  settings = {
    java = {
      configuration = {
        runtimes = {
          {
            name = "JavaSE-21",
            path = "C:\\Progra~1\\Java\\jdk-21\\",
            default = true,
          }
        }
      },
	  compile = {
		  nullAnalysis = {
			  mode = "automatic"
		  }
	  }
    }
  }
})

vim.lsp.config('dartls', {
	cmd = { "dart", "language-server", "--protocol=lsp" },
})

vim.api.nvim_create_autocmd('BufEnter', {
	pattern = { '*.dart' },
	callback = function ()
		vim.lsp.enable('dartls')
	end
})

--[==[
require('lazy').setup({
	{
	  "folke/tokyonight.nvim",
	  lazy = false,
	  priority = 1000,
		config = function ()
			vim.cmd.colorscheme = "tokyonight-night"
		end
	},
	{
	  "shellRaining/hlchunk.nvim",
	  event = { "BufReadPre", "BufNewFile" },
	  config = function()
	    require("hlchunk").setup({
				indent = {
					enable = true
				},
				chunk = {
					enable = false,
					delay = 0,
				  chars = {
				    horizontal_line = "─",
				    vertical_line = "│",
				    left_top = "┌",
				    left_bottom = "└",
				    right_arrow = "─",
				  },
				  style = "#00ffff",
				},
			})
	  end
	},
	{
		'folke/which-key.nvim',
		event = 'VimEnter',
		opts = {
			delay = 0,
			icons = {
					mappings = vim.g.have_nerd_font,
				},
	
			spec = {
				{ '<leader>s', group = '[S]earch' },
				{ '<leader>t', group = '[T]oggle' },
				{ '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
			},
		},
	},
	{ -- Fuzzy Finder (files, lsp, etc)
		'nvim-telescope/telescope.nvim',
		event = 'VimEnter',
		dependencies = {
			'nvim-lua/plenary.nvim',
			{ -- If encountering errors, see telescope-fzf-native README for installation instructions
				'nvim-telescope/telescope-fzf-native.nvim',

				-- `build` is used to run some command when the plugin is installed/updated.
				-- This is only run then, not every time Neovim starts up.
				build = 'make',

				-- `cond` is a condition used to determine whether this plugin should be
				-- installed and loaded.
				cond = function()
					return vim.fn.executable 'make' == 1
				end,
			},
			{ 'nvim-telescope/telescope-ui-select.nvim' },

			-- Useful for getting pretty icons, but requires a Nerd Font.
			{ 'nvim-tree/nvim-web-devicons',            enabled = vim.g.have_nerd_font },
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
			require('telescope').setup {
				-- You can put your default mappings / updates / etc. in here
				--  All the info you're looking for is in `:help telescope.setup()`
				--
				-- defaults = {
				--   mappings = {
				--     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
				--   },
				-- },
				-- pickers = {}
				extensions = {
					['ui-select'] = {
						require('telescope.themes').get_dropdown(),
					},
				},
				pickers = {
					colorscheme = {
						enable_preview = true,
					},
				},
			}

			-- Enable Telescope extensions if they are installed
			pcall(require('telescope').load_extension, 'fzf')
			pcall(require('telescope').load_extension, 'ui-select')

			-- See `:help telescope.builtin`
			local builtin = require 'telescope.builtin'
			vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
			vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
			vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
			vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
			vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
			vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
			vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
			vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
			vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
			vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

			-- Slightly advanced example of overriding default behavior and theme
			vim.keymap.set('n', '<leader>/', function()
				-- You can pass additional configuration to Telescope to change the theme, layout, etc.
				builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
					winblend = 10,
					previewer = false,
				})
			end, { desc = '[/] Fuzzily search in current buffer' })

			-- It's also possible to pass additional configuration options.
			--  See `:help telescope.builtin.live_grep()` for information about particular keys
			vim.keymap.set('n', '<leader>s/', function()
				builtin.live_grep {
					grep_open_files = true,
					prompt_title = 'Live Grep in Open Files',
				}
			end, { desc = '[S]earch [/] in Open Files' })

			-- Shortcut for searching your Neovim configuration files
			vim.keymap.set('n', '<leader>sn', function()
				builtin.find_files { cwd = vim.fn.stdpath 'config' }
			end, { desc = '[S]earch [N]eovim files' })
		end,
	},
	{
		"neovim/nvim-lspconfig", -- REQUIRED: for native Neovim LSP integration
	  lazy = false, -- REQUIRED: tell lazy.nvim to start this plugin at startup
	  dependencies = {
	    -- main one
	    { "ms-jpq/coq_nvim", branch = "coq" },

	    -- 9000+ Snippets
	    { "ms-jpq/coq.artifacts", branch = "artifacts" },

	    -- lua & third party sources -- See https://github.com/ms-jpq/coq.thirdparty
	    -- Need to **configure separately**
	    { 'ms-jpq/coq.thirdparty', branch = "3p" }
	    -- - shell repl
	    -- - nvim lua api
	    -- - scientific calculator
	    -- - comment banner
	    -- - etc
	  },
	  init = function()
	    vim.g.coq_settings = {
	      auto_start = 'shut-up', -- if you want to start COQ at startup
				display = { icons = { mode = 'short' }}
	      -- Your COQ settings here
	    }
	  end,
	  config = function()
	    -- Your LSP settings here
	  end,
	},
	{
	  "mason-org/mason.nvim",
	  opts = {}
	},
	{
	  "mason-org/mason-lspconfig.nvim",
	  opts = {},
	  dependencies = {
	    { "mason-org/mason.nvim", opts = {} },
	    "neovim/nvim-lspconfig",
	  },
	},
	{
	  "folke/lazydev.nvim",
	  ft = "lua", -- only load on lua files
	  opts = {
	    library = {
	    	-- See the configuration section for more details
	      -- Load luvit types when the `vim.uv` word is found
	      { path = "${3rd}/luv/library", words = { "vim%.uv" } },
	    },
	  },
	},
	{ -- You can easily change to a different colorscheme.
		-- Change the name of the colorscheme plugin below, and then
		-- change the command in the config to whatever the name of that colorscheme is.
		--
		-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
		'folke/tokyonight.nvim',
		priority = 1000, -- Make sure to load this before all the other start plugins.
		config = function()
			---@diagnostic disable-next-line: missing-fields
			require('tokyonight').setup {
				styles = {
					comments = { italic = false }, -- Disable italics in comments
				},
			}

			-- Load the colorscheme here.
			-- Like many other themes, this one has different styles, and you could load
			-- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
			vim.cmd.colorscheme 'tokyonight-night'
		end,
	},
})
--]==]
--

vim.o.background = 'dark'
vim.cmd('cd ' .. vim.fn.expand '%:p:h')
