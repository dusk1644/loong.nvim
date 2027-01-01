-- loong.nvim 原生状态栏样式组件：印章 Mode 旗帜、时辰旗帜、三级底色与旗帜形状。
-- 零外部依赖：供不使用 lualine 的配置或发行版直接消费，并与 loong 配色/子主题/时辰实时联动。
local M = {}

local FLAG_GLYPHS = {
  arrow = { left = "", right = "" },
  round = { left = "", right = "" },
  slant = { left = "", right = "" },
  none = { left = "", right = "" },
}

-- 单字印章与模式名映射（与 loong.lualine 保持同一事实源）
M.SEAL = {
  n = "常",
  i = "挿",
  v = "視",
  V = "視",
  ["\22"] = "視",
  c = "令",
  R = "替",
  t = "擇",
}

local MODE_META = {
  n = { label = "NORMAL", hl = "LoongFlagModeNormal" },
  i = { label = "INSERT", hl = "LoongFlagModeInsert" },
  v = { label = "VISUAL", hl = "LoongFlagModeVisual" },
  V = { label = "V-LINE", hl = "LoongFlagModeVisual" },
  ["\22"] = { label = "V-BLOCK", hl = "LoongFlagModeVisual" },
  c = { label = "COMMAND", hl = "LoongFlagModeCommand" },
  R = { label = "REPLACE", hl = "LoongFlagModeReplace" },
  t = { label = "TERMINAL", hl = "LoongFlagModeTerminal" },
}

local state = {
  active = false,
  flag = "arrow",
  seal = true,
  clock = true,
  offset = 8,
  palette = nil,
}

local function use_nerd()
  return vim.g.have_nerd_font ~= false
end

--- 返回当前生效的旗帜左右分隔字符（无 Nerd Font 或 flag = "none" 时返回空串）。
---@param style? "arrow" | "round" | "slant" | "none"
---@return { left: string, right: string }
function M.flag_chars(style)
  local key = style or state.flag or "arrow"
  if not use_nerd() or key == "none" then
    return FLAG_GLYPHS.none
  end
  return FLAG_GLYPHS[key] or FLAG_GLYPHS.arrow
end

--- 原始 mode 字符串归一为印章单字。
---@param mode string
---@return string
function M.seal_of(mode)
  if M.SEAL[mode] then
    return M.SEAL[mode]
  end
  if mode:sub(1, 1) == "n" then
    return M.SEAL.n
  end
  return M.SEAL[mode:sub(1, 1)] or mode
end

local function resolve_mode_meta(mode)
  if MODE_META[mode] then
    return MODE_META[mode], M.seal_of(mode)
  end
  local head = mode:sub(1, 1)
  if head == "n" then
    return MODE_META.n, M.SEAL.n
  end
  return MODE_META[head] or { label = mode:upper(), hl = "LoongFlagModeNormal" }, M.seal_of(mode)
end

local function fallback_palette()
  local is_light = vim.o.background == "light"
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false }) or {}
  local stl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false }) or {}
  local title = vim.api.nvim_get_hl(0, { name = "Title", link = false }) or {}
  local diag_ok = vim.api.nvim_get_hl(0, { name = "DiagnosticOk", link = false }) or {}
  local diag_warn = vim.api.nvim_get_hl(0, { name = "DiagnosticWarn", link = false }) or {}
  local diag_err = vim.api.nvim_get_hl(0, { name = "DiagnosticError", link = false }) or {}
  local diag_info = vim.api.nvim_get_hl(0, { name = "DiagnosticInfo", link = false }) or {}
  return {
    bg = normal.bg or (is_light and "#F5F2EB" or "#0B0B0D"),
    bg_alt = stl.bg or (is_light and "#E2E8F0" or "#121114"),
    surface = stl.bg or (is_light and "#CBD5E1" or "#24283B"),
    ui_emblem = title.fg or (is_light and "#0F766E" or "#12A182"),
    green_bright = diag_ok.fg or "#34D17F",
    ui_visual = diag_warn.fg or "#F0C239",
    ui_terminal = diag_info.fg or "#38BDF8",
    blue = diag_info.fg or "#4C8DAE",
    red = diag_err.fg or "#F0432A",
    accent = title.fg or (is_light and "#0F766E" or "#F43E06"),
  }
end

--- 应用全部状态栏旗帜高亮组（theme 模式吃 loong 色板，components 模式适配当前 colorscheme）。
---@param palette? table
function M.set_hl(palette)
  local p = palette or fallback_palette()
  local fg = p.bg
  local tier_bg = p.surface or p.bg_alt
  local bar_bg = p.bg_alt or p.bg

  local modes = {
    LoongFlagModeNormal = p.ui_emblem or p.red_bright or p.accent,
    LoongFlagModeInsert = p.green_bright,
    LoongFlagModeVisual = p.ui_visual or p.gold,
    LoongFlagModeTerminal = p.ui_terminal or p.cyan,
    LoongFlagModeCommand = p.blue,
    LoongFlagModeReplace = p.red,
  }
  for name, bg in pairs(modes) do
    vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = true })
    vim.api.nvim_set_hl(0, name .. "Sep", { fg = bg, bg = tier_bg })
  end

  vim.api.nvim_set_hl(0, "LoongFlagTierRight", { fg = tier_bg, bg = bar_bg })
  vim.api.nvim_set_hl(0, "LoongFlagTierLeft", { fg = tier_bg, bg = bar_bg })

  local clock_bg = p.accent or p.red_bright or p.ui_emblem
  vim.api.nvim_set_hl(0, "LoongFlagClock", { fg = fg, bg = clock_bg, bold = true })
  vim.api.nvim_set_hl(0, "LoongFlagClockSep", { fg = clock_bg, bg = tier_bg })
end

--- 时辰跨档时仅刷新右侧时辰旗帜与过渡高亮。
---@param palette table
function M.refresh_accent(palette)
  if not state.active or type(palette) ~= "table" then
    return
  end
  state.palette = palette
  local fg = palette.bg
  local tier_bg = palette.surface or palette.bg_alt
  local clock_bg = palette.accent or palette.red_bright or palette.ui_emblem
  vim.api.nvim_set_hl(0, "LoongFlagClock", { fg = fg, bg = clock_bg, bold = true })
  vim.api.nvim_set_hl(0, "LoongFlagClockSep", { fg = clock_bg, bg = tier_bg })
  pcall(vim.cmd.redrawstatus)
end

--- 渲染左侧印章 / Mode 旗帜片段（可直接拼入 Vim 'statusline' 字符串）。
---@param opts? { mode?: string, seal?: boolean, flag?: string }
---@return string
function M.mode_flag(opts)
  opts = opts or {}
  local raw_mode = opts.mode or vim.api.nvim_get_mode().mode
  local meta, seal = resolve_mode_meta(raw_mode)
  local use_seal = state.seal
  if opts.seal ~= nil then
    use_seal = opts.seal
  end
  local text = use_seal and ("  " .. seal .. "  ") or (" " .. meta.label .. " ")
  local ch = M.flag_chars(opts.flag).left
  if ch ~= "" then
    return ("%%#%s#%s%%#%sSep#%s"):format(meta.hl, text, meta.hl, ch)
  end
  return ("%%#%s#%s"):format(meta.hl, text)
end

--- 渲染左侧二级段（如项目/分支）过渡到中间主栏的旗帜分隔符。
---@param style? string
---@return string
function M.tier_right_sep(style)
  local ch = M.flag_chars(style).left
  return ch ~= "" and ("%#LoongFlagTierRight#" .. ch) or ""
end

--- 渲染中间主栏过渡到右侧二级段（如行列进度）的旗帜分隔符。
---@param style? string
---@return string
function M.tier_left_sep(style)
  local ch = M.flag_chars(style).right
  return ch ~= "" and ("%#LoongFlagTierLeft#" .. ch) or ""
end

--- 渲染右侧中国时辰旗帜片段（clock 关闭时返回 nil）。
---@param opts? { half?: boolean, offset?: integer, flag?: string }
---@return string?
function M.clock_flag(opts)
  opts = opts or {}
  if not state.clock then
    return nil
  end
  local s = require("loong.clock").shichen_str({
    offset = opts.offset ~= nil and opts.offset or state.offset,
    half = opts.half,
  })
  if type(s) ~= "string" or s == "" then
    return nil
  end
  local esc = (s:gsub("%%", "%%%%"))
  local ch = M.flag_chars(opts.flag).right
  if ch ~= "" then
    return ("%%#LoongFlagClockSep#%s%%#LoongFlagClock# %s "):format(ch, esc)
  end
  return ("%%#LoongFlagClock# %s "):format(esc)
end

--- 组件层启用：同步配置并构建全部旗帜高亮组。
---@param opts? table
---@param palette? table
function M.apply(opts, palette)
  opts = opts or {}
  state.active = true
  state.flag = opts.flag or "arrow"
  state.seal = opts.seal ~= false
  state.clock = opts.clock ~= false
  state.offset = opts.offset ~= nil and opts.offset or 8
  state.palette = palette
  M.set_hl(palette)
  pcall(vim.cmd.redrawstatus)
end

function M.teardown()
  state.active = false
  state.palette = nil
end

function M.is_active()
  return state.active
end

return M
