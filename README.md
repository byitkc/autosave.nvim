# Autosave

This is my attempt to make a minimal autosave plugin for Neovim. It's tailored for my use, so isn't a whole lot of
instruction at this time.

## Loading with Lazy

```autosave.lua
return {
  "byitkc/autosave.nvim",
  config = function()
    require("autosave").setup({
      enabled = true,
      events = { "WinLeave", "FocusLost" },
      exclude_filetypes = { "gitcommit", "gitrebase", "oil"},
    })
  end,
}
```
