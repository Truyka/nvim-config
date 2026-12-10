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
