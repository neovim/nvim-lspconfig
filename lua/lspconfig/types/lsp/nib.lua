---@meta

---@class _.lspconfig.settings.nib.Nib.Configuration
---Nix evaluation.
---@field eval? any
---The formatter for Nix files.
---@field format? any
---Inlay hints in the editor.
---@field hints? any
---Rule selection and fixes.
---@field lint? any

---@class _.lspconfig.settings.nib.Nib
---@field configuration? _.lspconfig.settings.nib.Nib.Configuration

---@class lspconfig.settings.nib
---@field nib? _.lspconfig.settings.nib.Nib
