-- return {
--   "mfussenegger/nvim-dap",
--   dependencies = {
--     -- Creates a beautiful graphical UI for debugging variables, stacks, etc.
--     "rcarriga/nvim-dap-ui",
--     "nvim-neotest/nvim-nio",
--   },
--   config = function()
--     local dap, dapui = require("dap"), require("dapui")
--     -- local gdb = vim.fn.exepath("rust-gdb")
--     -- if gdb == "" then
--     --   gdb = vim.fn.exepath("gdb")
--     -- end
--     --
--     -- if gdb ~= "" then
--     --   dap.adapters.gdb = {
--     --     type = "executable",
--     --     command = gdb,
--     --     args = { "-i", "dap" },
--     --   }
--     -- end
--
--     local gdb = vim.fn.exepath("rust-gdb")
--     if gdb == "" then
--       gdb = vim.fn.exepath("gdb")
--     end
--
--     if gdb ~= "" then
--       local sysroot = vim.fn.trim(vim.fn.system({ "rustc", "--print", "sysroot" }))
--
--       local printers = sysroot .. "/lib/rustlib/etc/gdb_load_rust_pretty_printers.py"
--
--       local args = {
--         "--interpreter=dap",
--         "--eval-command",
--         "set print pretty on",
--         -- "--eval-command",
--         -- "skip -gfile library/*/src/*",
--       }
--
--       if vim.fn.filereadable(printers) == 1 then
--         vim.list_extend(args, {
--           "--eval-command",
--           "source " .. printers,
--         })
--       else
--         vim.notify("Rust GDB pretty-printers not found: " .. printers, vim.log.levels.WARN)
--       end
--
--       dap.adapters.gdb = {
--         type = "executable",
--         command = gdb,
--         args = args,
--       }
--     end
--
--     dapui.setup()
--
--     -- dap.adapters.codelldb = {
--     --   type = "executable",
--     --   command = "codelldb",
--     -- }
--
--     -- Open/close DAP UI automatically when debugging starts/ends
--     dap.listeners.before.attach.dapui_config = function()
--       dapui.open()
--     end
--     dap.listeners.before.launch.dapui_config = function()
--       dapui.open()
--     end
--     dap.listeners.before.event_terminated.dapui_config = function()
--       dapui.close()
--     end
--     dap.listeners.before.event_exited.dapui_config = function()
--       dapui.close()
--     end
--
--     -- Toggle breakpoint on the current line
--     vim.keymap.set("n", "<Leader>db", dap.toggle_breakpoint, { desc = "DAP Toggle Breakpoint" })
--     -- Start or continue debugging
--     vim.keymap.set("n", "<F1>", dap.continue, { desc = "DAP Continue" })
--     -- Step Into (Go inside the function on the current line)
--     vim.keymap.set("n", "<F2>", dap.step_into, { desc = "DAP Step Into" })
--     -- Step Over (Execute current line and jump to the next line)
--     vim.keymap.set("n", "<F3>", dap.step_over, { desc = "DAP Step Over" })
--     -- Step Out (Finish current function and go back up a scope)
--     vim.keymap.set("n", "<F4>", dap.step_out, { desc = "DAP Step Out" })
--     -- Step Out (Finish current function and go back up a scope)
--     vim.keymap.set("n", "<F5>", dap.step_back, { desc = "DAP Step Back" })
--     -- Step Out (Finish current function and go back up a scope)
--     vim.keymap.set("n", "<F6>", dap.restart, { desc = "DAP Restart" })
--     vim.keymap.set("n", "<F7>", dap.terminate, { desc = "DAP Stop" })
--     vim.keymap.set("n", "<F8>", dap.disconnect, { desc = "DAP Disconnect" })
--     vim.keymap.set("n", "<Leader>d?", function()
--       dapui.eval(nil, { enter = true })
--     end, { desc = "DAP Eval under cursor" })
--     vim.keymap.set("n", "<Leader>dq", dap.terminate, { desc = "DAP Terminate Session" })
--   end,
-- }

return {
  "mfussenegger/nvim-dap",
  config = function()
    local dap = require("dap")
    local dv = require("dap-view")

    local gdb = vim.fn.exepath("rust-gdb")
    if gdb == "" then
      gdb = vim.fn.exepath("gdb")
    end

    if gdb ~= "" then
      local sysroot = vim.fn.trim(vim.fn.system({ "rustc", "--print", "sysroot" }))
      local printers = sysroot .. "/lib/rustlib/etc/gdb_load_rust_pretty_printers.py"

      local args = {
        "--interpreter=dap",
        "--eval-command",
        "set print pretty on",
        -- "--eval-command",
        -- "skip -gfile library/*/src/*",
      }

      if vim.fn.filereadable(printers) == 1 then
        vim.list_extend(args, {
          "--eval-command",
          "source " .. printers,
        })
      else
        vim.notify("Rust GDB pretty-printers not found: " .. printers, vim.log.levels.WARN)
      end

      dap.adapters.gdb = {
        type = "executable",
        command = gdb,
        args = args,
      }
    end

    -- Listeners
    -- Auto-open on session start; auto-close only on clean exit (stay open on errors)
    local had_error = false

    dap.listeners.before.attach.dapview_config = function()
      had_error = false
      dv.open()
    end

    dap.listeners.before.launch.dapview_config = function()
      had_error = false
      dv.open()
    end

    dap.listeners.before.event_stopped.dapview_config = function(_, body)
      if body and (body.reason == "signal" or body.reason == "exception") then
        had_error = true
      end
    end

    dap.listeners.before.event_exited.dapview_config = function(_, body)
      local code = body and body.exitCode or 0
      if code ~= 0 or had_error then
        dv.show_view("repl")
        vim.notify(string.format("Debugged process exited abnormally (code %d)", code), vim.log.levels.WARN)
      else
        dv.close()
      end
    end
    -- /Listeners

    -- dap.adapters.codelldb = {
    --   type = "executable",
    --   command = "codelldb",
    -- }

    -- Toggle breakpoint on the current line
    vim.keymap.set("n", "<Leader>db", dap.toggle_breakpoint, { desc = "DAP Toggle Breakpoint" })
    -- Start or continue debugging
    vim.keymap.set("n", "<F1>", dap.continue, { desc = "DAP Continue" })
    vim.keymap.set("n", "<Leader>dc", dap.run_to_cursor, { desc = "DAP Run to Cursor" })
    -- Step Into (Go inside the function on the current line)
    vim.keymap.set("n", "<F2>", dap.step_into, { desc = "DAP Step Into" })
    -- Step Over (Execute current line and jump to the next line)
    vim.keymap.set("n", "<F3>", dap.step_over, { desc = "DAP Step Over" })
    -- Step Out (Finish current function and go back up a scope)
    vim.keymap.set("n", "<F4>", dap.step_out, { desc = "DAP Step Out" })
    -- Step Back (Reverse execution by one step, if supported by adapter)
    vim.keymap.set("n", "<F5>", dap.step_back, { desc = "DAP Step Back" })
    -- Restart current debugging session
    vim.keymap.set("n", "<F6>", dap.restart, { desc = "DAP Restart" })
    vim.keymap.set("n", "<F7>", dap.terminate, { desc = "DAP Stop" })
    vim.keymap.set("n", "<F8>", dap.disconnect, { desc = "DAP Disconnect" })

    -- Inspect expression under cursor in a floating hover window (replaces dapui.eval)
    vim.keymap.set({ "n", "v" }, "<Leader>d?", "<cmd>DapViewHover!<cr>", { desc = "DAP Hover/Eval under cursor" })
    -- Toggle the DAP View window manually
    vim.keymap.set("n", "<Leader>du", "<cmd>DapViewToggle<cr>", { desc = "DAP Toggle View" })
    -- Add expression under cursor (or visual selection) to the Watches view
    vim.keymap.set({ "n", "v" }, "<Leader>dw", "<cmd>DapViewWatch<cr>", { desc = "DAP Watch expression" })
    vim.keymap.set("n", "<Leader>dq", dap.terminate, { desc = "DAP Terminate Session" })

    -- Assembly next instruction
    vim.keymap.set("n", "<F11>", function()
      dap.step_into({ granularity = "instruction" })
    end, { desc = "DAP: Step into (1 instruction)" })
    vim.keymap.set("n", "<F12>", function()
      dap.step_over({ granularity = "instruction" })
    end, { desc = "DAP: Step over (1 instruction)" })
  end,
}
