return {
    --------------------------------------------------
    -- MASON
    --------------------------------------------------
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup({
                ui = {
                    border = "rounded",
                },
            })
        end,
    },

    --------------------------------------------------
    -- MASON LSPCONFIG
    --------------------------------------------------
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = {
            "williamboman/mason.nvim",
        },
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "jdtls",
                    "gopls",
                },
            })
        end,
    },

    --------------------------------------------------
    -- LSP CONFIG
    --------------------------------------------------
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
        },

        config = function()
            local lspconfig = require("lspconfig")
            local configs = require("lspconfig.configs")
            local util = require("lspconfig.util")

            local capabilities =
                require("cmp_nvim_lsp").default_capabilities()

            --------------------------------------------------
            -- COMMON KEYMAP
            --------------------------------------------------
            local function on_attach(client, bufnr)
                local opts = {
                    noremap = true,
                    silent = true,
                    buffer = bufnr,
                }

                vim.keymap.set("n", "gd",
                    vim.lsp.buf.definition, opts)

                vim.keymap.set("n", "gD",
                    vim.lsp.buf.declaration, opts)

                vim.keymap.set("n", "gi",
                    vim.lsp.buf.implementation, opts)

                vim.keymap.set("n", "gr", function ()
                     vim.lsp.buf.references()
                end, opts)

                vim.keymap.set("n", "K",
                    vim.lsp.buf.hover, opts)

                vim.keymap.set("n", "<leader>e",
                    vim.diagnostic.open_float, opts)

                vim.keymap.set("n", "<leader>ca",
                    vim.lsp.buf.code_action, opts)

                vim.keymap.set("n", "<leader>rn",
                    vim.lsp.buf.rename, opts)
            end

            --------------------------------------------------
            -- LUA LSP
            --------------------------------------------------
            lspconfig.lua_ls.setup({
                capabilities = capabilities,
                on_attach = on_attach,

                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim" },
                        },

                        workspace = {
                            checkThirdParty = false,
                        },
                    },
                },
            })

            --------------------------------------------------
            -- GO LSP
            --------------------------------------------------
            lspconfig.gopls.setup({
                capabilities = capabilities,
                on_attach = on_attach,

                cmd = { "gopls" },

                filetypes = {
                    "go",
                    "gomod",
                    "gowork",
                    "gotmpl",
                },

                root_dir = util.root_pattern(
                    "go.work",
                    "go.mod",
                    ".git"
                ),

                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                        },
                        staticcheck = true,
                    },
                },
            })

            --------------------------------------------------
            -- TYPESCRIPT 7 NATIVE LSP
            --------------------------------------------------
            -- Neovim 0.9.5 does not have vim.lsp.config().
            -- Register a custom server using legacy lspconfig.
            --
            -- TypeScript 7 provides native LSP:
            -- tsc --lsp --stdio
            --
            -- Prefer project-local TypeScript.
            -- Fall back to globally installed TypeScript.

            if not configs.tsc then
                configs.tsc = {
                    default_config = {
                        cmd = {
                            "bash",
                            "-c",
                            [[
                                if [ -x ./node_modules/.bin/tsc ]; then
                                    exec ./node_modules/.bin/tsc --lsp --stdio
                                else
                                    exec tsc --lsp --stdio
                                fi
                            ]],
                        },

                        filetypes = {
                            "javascript",
                            "javascriptreact",
                            "typescript",
                            "typescriptreact",
                        },

                        root_dir = util.root_pattern(
                            "tsconfig.json",
                            "jsconfig.json",
                            "package.json",
                            "package-lock.json",
                            "pnpm-lock.yaml",
                            "yarn.lock",
                            "bun.lock",
                            "bun.lockb",
                            ".git"
                        ),

                        single_file_support = false,
                    },
                }
            end

            lspconfig.tsc.setup({
                capabilities = capabilities,
                on_attach = on_attach,
            })
        end,
    },

    --------------------------------------------------
    -- JAVA LSP
    --------------------------------------------------
    {
        "mfussenegger/nvim-jdtls",
        ft = { "java" },
    },

    --------------------------------------------------
    -- NVIM CMP
    --------------------------------------------------
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
        },

        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },

                mapping = {
                    ["<Tab>"] = cmp.mapping.select_next_item(),
                    ["<S-Tab>"] = cmp.mapping.select_prev_item(),

                    ["<CR>"] = cmp.mapping.confirm({
                        select = true,
                    }),

                    ["<C-Space>"] = cmp.mapping.complete(),
                },

                sources = {
                    { name = "nvim_lsp" },
                    { name = "buffer" },
                    { name = "path" },
                    { name = "luasnip" },
                },

                experimental = {
                    ghost_text = true,
                },
            })
        end,
    },

    --------------------------------------------------
    -- COMPLETION SOURCES
    --------------------------------------------------
    { "hrsh7th/cmp-nvim-lsp" },
    { "hrsh7th/cmp-buffer" },
    { "hrsh7th/cmp-path" },

    --------------------------------------------------
    -- SNIPPETS
    --------------------------------------------------
    {
        "L3MON4D3/LuaSnip",
    },
}

