---@diagnostic disable: undefined-global
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.highlight = opts.highlight or {}
      local disable = opts.highlight.disable
      if type(disable) ~= "table" then
        disable = {}
      end
      local want = { asm = true, nasm = true }
      for _, lang in ipairs(disable) do
        want[lang] = nil
      end
      for lang, _ in pairs(want) do
        table.insert(disable, lang)
      end
      opts.highlight.disable = disable
    end,
  },
  {
    "LazyVim/LazyVim",
    init = function()
      vim.filetype.add({
        extension = {
          asm = "nasm",
          inc = "nasm",
          s = "nasm",
        },
      })
      local function apply_nasm_colors()
        local groups = vim.fn.getcompletion("nasm", "highlight")

        local opcode = { fg = "#ff7272", bold = false }
        local symbol = { fg = "#ffca58", bold = false }
        local register = { fg = "#c6e472", bold = false }
        local number = { fg = "#a093e2", bold = false }
        local comment = { fg = "#545452", italic = true }
        local string = { fg = "#fcfcfa", bold = false }
        local register_groups = {
          "nasmGen08Register",
          "nasmGen16Register",
          "nasmGen32Register",
          "nasmGen64Register",
          "nasmExtRegister",
          "nasmSegRegister",
          "nasmSpcRegister",
          "nasmFpuRegister",
          "nasmMmxRegister",
          "nasmAvxRegister",
          "nasmCtrlRegister",
          "nasmDebugRegister",
          "nasmTestRegister",
        }

        for _, g in ipairs(groups) do
          if g:match("^nasmInstruction") then
            vim.api.nvim_set_hl(0, g, opcode)
          elseif g:match("^nasmDirective") or g:match("^nasmStdDirective") or g:match("^nasmFmtDirective") then
            vim.api.nvim_set_hl(0, g, opcode)
          end
        end

        for _, g in ipairs(register_groups) do
          vim.api.nvim_set_hl(0, g, register)
        end

        vim.api.nvim_set_hl(0, "nasmLabel", symbol)
        vim.api.nvim_set_hl(0, "nasmLocalLabel", { fg = "#aee8f4", bold = false })
        vim.api.nvim_set_hl(0, "nasmSpecialLabel", symbol)
        vim.api.nvim_set_hl(0, "nasmHexNumber", number)
        vim.api.nvim_set_hl(0, "nasmDecNumber", number)
        vim.api.nvim_set_hl(0, "nasmOctNumber", number)
        vim.api.nvim_set_hl(0, "nasmBinNumber", number)
        vim.api.nvim_set_hl(0, "nasmString", string)
        vim.api.nvim_set_hl(0, "nasmCString", string)
        vim.api.nvim_set_hl(0, "nasmCStringEscape", string)
        vim.api.nvim_set_hl(0, "nasmCStringFormat", string)
        vim.api.nvim_set_hl(0, "nasmComment", comment)
      end
      local grp = vim.api.nvim_create_augroup("AsmPerfectColors", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = grp,
        pattern = "*",
        callback = function()
          vim.schedule(apply_nasm_colors)
        end,
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = grp,
        pattern = "nasm",
        callback = function()
          vim.schedule(apply_nasm_colors)
        end,
      })
    end,
  },
}
