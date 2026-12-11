return {
  "mrcjkb/rustaceanvim",
  version = "^9",
  lazy = false,

  init = function()
    local dap_opts = {
      autoload_configurations = true,
    }

    -- Prefer GDB if available.
    local gdb = vim.fn.exepath("rust-gdb")

    if gdb == "" then
      gdb = vim.fn.exepath("gdb")
    end

    if gdb ~= "" then
      dap_opts.adapter = {
        type = "executable",
        command = gdb,
        args = { "--interpreter=dap" },
      }

      dap_opts.configuration = {
        name = "Rust (GDB)",
        type = "gdb",
        request = "launch",
      }

      -- Disable LLDB-specific functionality for GDB.
      dap_opts.load_rust_types = false
      dap_opts.auto_generate_source_map = false
      dap_opts.add_dynamic_library_paths = false
    end

    -- If GDB isn't available, rustaceanvim uses
    -- its built-in CodeLLDB/LLDB autodetection.
    vim.g.rustaceanvim = {
      dap = dap_opts,
    }
  end,

  config = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "rust",
      callback = function(event)
        vim.keymap.set("n", "<leader>dd", "<cmd>RustLsp debug<CR>", {
          buffer = event.buf,
          desc = "Debug nearest Rust target",
        })
      end,
    })
  end,
}

-- return {
--   "mrcjkb/rustaceanvim",
--   version = "^9",
--   lazy = false,
--
--   -- init = function()
--   --   vim.g.rustaceanvim = {
--   --     dap = {
--   --       autoload_configurations = true,
--   --     },
--   --   }
--   -- end,
--
--   init = function()
--     local dap_opts = {
--       autoload_configurations = true,
--     }
--
--     local gdb = vim.fn.exepath("rust-gdb")
--     if gdb == "" then
--       gdb = vim.fn.exepath("gdb")
--     end
--
--     if gdb ~= "" then
--       dap_opts.adapter = {
--         type = "executable",
--         command = gdb,
--         args = { "-i", "dap" },
--       }
--
--       dap_opts.configuration = {
--         name = "Rust (GDB)",
--         type = "gdb",
--         request = "launch",
--       }
--
--       -- Disable LLDB-specific handling.
--       dap_opts.load_rust_types = false
--       dap_opts.auto_generate_source_map = false
--       dap_opts.add_dynamic_library_paths = false
--     end
--
--     -- Without GDB, rustaceanvim uses its default
--     -- CodeLLDB / LLDB autodetection.
--     vim.g.rustaceanvim = {
--       dap = dap_opts,
--     }
--   end,
--
--   config = function()
--     vim.g.rustaceanvim = {
--       dap = {
--         -- Force configurations to load when the LSP client attaches
--         autoload_configurations = true,
--       },
--     }
--     vim.api.nvim_create_autocmd("FileType", {
--       pattern = "rust",
--       callback = function()
--         vim.keymap.set("n", "<leader>dd", ":RustLsp debug<CR>", { desc = "Debug nearest target in Rust" })
--       end,
--     })
--
--     -- vim.g.rustaceanvim = function()
--     --   -- Exact native path mappings managed by the Arch Linux package layout
--     --   local codelldb_path = "/usr/bin/codelldb"
--     --   local liblldb_path = "/usr/lib/codelldb/lldb/lib/liblldb.so"
--     --
--     --   return {
--     --     dap = {
--     --       -- Passes the native system binaries straight to the DAP client engine
--     --       adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb_path, liblldb_path),
--     --       autoload_configurations = true, -- Prevents the Neotest nil value error
--     --     },
--     --     -- server = {
--     --     --   on_attach = function(client, bufnr)
--     --     --     -- Your custom LSP keymaps go here
--     --     --   end,
--     --     -- },
--     --   }
--     -- end
--   end,
-- }
