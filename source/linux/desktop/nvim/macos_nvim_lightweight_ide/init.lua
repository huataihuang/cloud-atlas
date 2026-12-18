-- =============================================================================
-- 1. 基础编辑器体验与跨平台兼容性设置
-- =============================================================================
vim.g.mapleader = " "              -- 将空格键设为全局前缀键 (Leader Key)
vim.opt.number = true              -- 显示当前行的绝对行号
vim.opt.relativenumber = true      -- 显示其他行的相对行号（方便配合 5j / 10k 跳转）
vim.opt.termguicolors = true       -- 开启 24 位真彩色，确保 Tokyo Night 主题色彩准确
vim.opt.shiftwidth = 4             -- 自动缩进时的空格宽度为 4
vim.opt.tabstop = 4                -- 一个 Tab 键在视觉上等于 4 个空格
vim.opt.expandtab = true           -- 按 Tab 键时自动转换为空格（Python/Rust/YAML 必备）
vim.opt.signcolumn = "yes"         -- 始终显示左侧符号列（防止 LSP 出现警告图标时画面左右抖动）
vim.opt.mouse = ""                 -- 禁用 Neovim 内部鼠标接管，方便直接用 iTerm2 鼠标划选复制
vim.opt.clipboard = "unnamedplus"  -- 打通 macOS 系统剪贴板（键盘 yy 复制可直接 Cmd+V 粘贴）
vim.opt.ignorecase = true          -- 搜索时默认忽略大小写
vim.opt.smartcase = true           -- 搜索词包含大写字母时自动转为精确区分大小写
vim.opt.updatetime = 250           -- 缩短光标停留触发悬停提示的响应时间（默认 4000ms 太慢）

-- 实用基础快捷键：按 Esc 键一键清除搜索后残留的高亮色块
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { silent = true })

-- 自动记忆并恢复上次打开文件时的光标位置
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"') -- 读取上次退出时的位置标记 '"'
    local lcount = vim.api.nvim_buf_line_count(0)  -- 获取当前文件总行数
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)  -- 安全跳转（pcall 防止文件被外部截断时报错）
    end
  end,
})

-- =============================================================================
-- 2. 插件管理器 lazy.nvim 自动引导安装
-- =============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
-- 如果本地数据目录还没有 lazy.nvim，则自动通过 git 浅克隆下载
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "克隆 lazy.nvim 失败:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\n按任意键退出..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath) -- 将 lazy.nvim 加入 Neovim 运行时路径

local status_ok, lazy = pcall(require, "lazy")
if not status_ok then return end

-- =============================================================================
-- 3. 插件声明与性能优化配置
-- =============================================================================
lazy.setup({
  -- 【视觉主题】：Tokyo Night（启动时立即加载，保证第一帧画面不闪烁）
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd([[colorscheme tokyonight-night]])
    end,
  },

  -- 【左侧文件树】：neo-tree（改进：增加 keys 懒加载，按下快捷键才加载，提升启动速度）
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    keys = {
      { "<C-n>", "<cmd>Neotree toggle<CR>", desc = "切换文件树 (Ctrl+n)" },
      { "<leader>e", "<cmd>Neotree toggle<CR>", desc = "切换文件树 (空格+e)" },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- 需要终端使用 Nerd Font 才能正常显示文件图标
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("neo-tree").setup({
        close_if_last_window = true, -- 关闭所有代码窗口仅剩文件树时，自动退出 Neovim
        filesystem = {
          filtered_items = {
            visible = true,          -- 默认显示 .gitignore、.mise.toml 等隐藏文件
          },
          follow_current_file = {
            enabled = true,          -- 切换代码标签时，文件树自动展开并高亮对应文件
          },
        },
      })
    end,
  },

  -- 【精准语法高亮】：Treesitter（补充了 Go、JS/TS、Dockerfile 和 YAML 解析器）
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" }, -- 打开文件时才加载，加快冷启动
    config = function()
      local ts_ok, ts_configs = pcall(require, "nvim-treesitter.configs")
      if not ts_ok then return end
      ts_configs.setup({
        ensure_installed = {
          "c", "cpp", "rust", "go", "gomod", "python", "ruby",
          "javascript", "typescript", "astro", "html", "css",
          "markdown", "markdown_inline",
          "bash", "lua", "dockerfile", "yaml", "toml", "json"
        },
        highlight = { enable = true }, -- 开启基于语法树的精准高亮
        indent = { enable = true },    -- 开启基于语法树的智能缩进
      })
    end,
  },

  -- 【LSP 默认配置字典】：为各种语言服务器提供标准的启动命令与根目录识别规则
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
  },

  -- 【多源自动补全引擎】：nvim-cmp（改进：进入插入模式 InsertEnter 时才加载）
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",     -- 来源 1：语言服务器提供的函数/变量智能补全
      "hrsh7th/cmp-buffer",       -- 来源 2：当前已打开文件里的单词补全
      "hrsh7th/cmp-path",         -- 来源 3：输入文件路径时的目录自动补全
      "L3MON4D3/LuaSnip",         -- 代码片段展开引擎（LSP 返回函数模板时必需）
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args) require("luasnip").lsp_expand(args.body) end,
        },
        -- 插入模式下的补全菜单按键映射
        mapping = cmp.mapping.preset.insert({
          ["<C-k>"] = cmp.mapping.select_prev_item(),        -- Ctrl+k 向上选一项
          ["<C-j>"] = cmp.mapping.select_next_item(),        -- Ctrl+j 向下选一项
          ["<Tab>"] = cmp.mapping.select_next_item(),        -- Tab 向下选一项
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),      -- Shift+Tab 向上选一项
          ["<C-Space>"] = cmp.mapping.complete(),            -- Ctrl+Space 强制呼出补全菜单
          ["<CR>"] = cmp.mapping.confirm({ select = true }), -- 回车确认选中项
        }),
        -- 补全来源优先级排序（LSP 排第一，其次路径，最后当前文件文本）
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer" },
        }),
      })
    end,
  },

  -- 【底部状态栏】：lualine（展示当前模式、Git 分支、文件名、编码及 LSP 报错统计）
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy", -- 界面渲染完成后再加载，不阻塞首屏显示
    config = function() require("lualine").setup() end,
  },
}, {
  -- 关闭后台自动检查插件更新，避免启动时触发网络请求拖慢速度
  checker = { enabled = false },
  change_detection = { notify = false },
})

-- =============================================================================
-- 4. 语言服务器 (LSP) 绑定与交互快捷键（适配 mise 全语言工具链）
-- =============================================================================
-- 告诉各个 LSP 服务器：本客户端支持 nvim-cmp 的高级补全特性（如自动导入包）
local capabilities = {}
local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_lsp_ok then
  capabilities = cmp_nvim_lsp.default_capabilities()
end

-- 当任意语言服务器成功挂载到当前代码文件时，自动绑定以下快捷键
local on_attach = function(client, bufnr)
  local opts = { buffer = bufnr, silent = true }
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)          -- 跳转到变量/函数定义处
  vim.keymap.set("n", "K",  vim.lsp.buf.hover, opts)               -- 悬浮查看函数签名与文档说明
  vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)          -- 查找该函数/变量在全项目的引用
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)      -- 全局安全重命名变量/函数
  vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- 弹出自动修复建议（如自动导包）
  vim.keymap.set("n", "<leader>f", function()                      -- 空格+f 一键格式化当前文件
    vim.lsp.buf.format({ async = true })
  end, opts)
  vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)        -- 跳转到上一个语法报错/警告
  vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)        -- 跳转到下一个语法报错/警告
end

-- 对应你 mise 中安装的语言服务器 + macOS 原生 clangd
local servers = {
  "rust_analyzer", -- Rust
  "gopls",         -- Go
  "pyright",       -- Python 类型推导与补全
  "ruff",          -- Python 极速代码规范检查与格式化
  "ts_ls",         -- JavaScript / TypeScript
  "astro",         -- Astro 组件高亮、智能缩进与补全
  "ruby_lsp",      -- Ruby 4.0（Shopify 官方高速 LSP，替代较慢的 solargraph）
  "clangd",        -- C / C++（调用苹果 CLT 原生 /usr/bin/clangd）
}

-- 针对不同 Neovim 版本的双模式注册逻辑（兼顾 Neovim 0.11+ 与旧版 Alpine 容器）
for _, server in ipairs(servers) do
  if vim.lsp.config then
    -- Neovim 0.11+ 原生配置方式
    vim.lsp.config(server, {
      capabilities = capabilities,
      on_attach = on_attach,
    })
    vim.lsp.enable(server)
  else
    -- 兼容 Neovim 0.10 及更早版本的传统写法
    local lspconfig_ok, lspconfig = pcall(require, "lspconfig")
    if lspconfig_ok then
      lspconfig[server].setup({
        capabilities = capabilities,
        on_attach = on_attach,
      })
    end
  end
end

