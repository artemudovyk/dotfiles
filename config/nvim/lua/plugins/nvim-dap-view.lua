-- return {
--   "igorlfs/nvim-dap-view",
--   -- Pin to 1.x releases (requires Neovim 0.11+)
--   version = "1.*",
--   ---@module 'dap-view'
--   ---@type dapview.Config
--   opts = {
--     -- Automatically open/close nvim-dap-view when a debug session starts/ends
--     auto_toggle = true,
--     winbar = {
--       controls = {
--         enabled = true,
--       },
--     },
--     windows = {
--       size = 0.3,
--       position = "below",
--       terminal = {
--         size = 0.5,
--         position = "left",
--         -- List of debug adapters for which the terminal should be ALWAYS hidden
--         -- Can also be set to "true" to never show the terminal
--         hide = {},
--       },
--     },
--   },
-- }

return {
  "igorlfs/nvim-dap-view",
  -- Pin to 1.x releases (requires Neovim 0.11+)
  version = "1.*",
  ---@module 'dap-view'
  ---@type dapview.Config
  opts = {
    -- Open automatically when a debug session starts and close when it ends
    auto_toggle = true,
    -- Reuse existing open windows when jumping to breakpoints or stack frames
    switchbuf = "useopen,uselast",
    winbar = {
      -- Ordered by frequency of use; add "console" here to merge the terminal into this window
      sections = { "scopes", "watches", "repl", "breakpoints", "threads", "exceptions", "disassembly" },
      -- Start on local variables immediately when hitting a breakpoint
      default_section = "scopes",
      show_keymap_hints = false,
      controls = {
        enabled = true,
      },
    },
    windows = {
      position = "below",
      size = 0.3,
      terminal = {
        -- Splits the bottom band horizontally: terminal on the left, views on the right
        position = "left",
        size = 0.4,
      },
    },
  },
  keys = {
    {
      "<Leader>dvs",
      function()
        require("dap-view").show_view("scopes")
      end,
      desc = "DAP View: Scopes",
    },
    {
      "<Leader>dvw",
      function()
        require("dap-view").show_view("watches")
      end,
      desc = "DAP View: Watches",
    },
    {
      "<Leader>dvr",
      function()
        require("dap-view").show_view("repl")
      end,
      desc = "DAP View: REPL",
    },
    {
      "<Leader>dvb",
      function()
        require("dap-view").show_view("breakpoints")
      end,
      desc = "DAP View: Breakpoints",
    },
    {
      "<Leader>dvt",
      function()
        require("dap-view").show_view("threads")
      end,
      desc = "DAP View: Threads",
    },
    {
      "<Leader>dve",
      function()
        require("dap-view").show_view("exceptions")
      end,
      desc = "DAP View: Exceptions",
    },
    {
      "<Leader>dvd",
      function()
        require("dap-view").show_view("disassembly")
      end,
      desc = "DAP View: Disassembly",
    },
  },
}
