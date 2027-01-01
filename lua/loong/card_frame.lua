-- loong.nvim 侧栏卡片边框：为文件树与自定义侧栏窗口绘制带嵌入标题的四边盒框，
-- 并以窗口级空白间隙替代竖向分割线。风格与配色统一跟随 loong 的 frame_corner 与色板。
local M = {}

local TITLE_NS = vim.api.nvim_create_namespace("loong_card_frame")

local CORNERS = {
  round = { tl = "╭", tr = "╮", bl = "╰", br = "╯", h = "─", v = "│" },
  square = { tl = "┌", tr = "┐", bl = "└", br = "┘", h = "─", v = "│" },
  meander = { tl = "╔", tr = "╗", bl = "╚", br = "╝", h = "─", v = "│" },
}

-- 内置常见文件树侧栏规格；外部配置/发行版可通过 M.register(ft, spec) 注册更多侧栏。
-- anchor: "top"（居顶按内容动态高度）| "bottom"（居底按内容动态高度）| "full"（铺满整列）
local specs = {
  NvimTree = {
    title = "Explorer",
    icon = "󰙅",
    icon_unicode = "☰",
    anchor = "top",
    min_height = 8,
    reserve_left_gutter = true,
  },
  ["neo-tree"] = {
    title = "Explorer",
    icon = "󰙅",
    icon_unicode = "☰",
    anchor = "top",
    min_height = 8,
    reserve_left_gutter = true,
  },
}

local state = {
  active = false,
  enabled = true,
  suspended = false,
  corner = "meander",
  palette = nil,
  creating = false,
  scheduled = false,
  mine = {}, -- 浮窗 winid -> true
  tab_frames = {}, -- tabpage -> { [target_win] = { bufs = {4}, wins = {up,down,left,right}, ns = integer } }
  saved_fillchars = {}, -- winid -> 原局部 fillchars
  saved_foldcolumn = {}, -- winid -> 原 foldcolumn
}

local GROUP = "LoongCardFrame"

local function use_nerd()
  return vim.g.have_nerd_font ~= false
end

local function resolve_icon(spec)
  if not use_nerd() and spec.icon_unicode then
    return spec.icon_unicode
  end
  return spec.icon or ""
end

local function parse_fillchars(s)
  local map = {}
  for item in tostring(s or ""):gmatch("[^,]+") do
    local k, v = item:match("^([^:]+):(.*)$")
    if k then
      map[k] = v
    end
  end
  return map
end

local function encode_fillchars(map)
  local keys = vim.tbl_keys(map)
  table.sort(keys)
  local out = {}
  for _, k in ipairs(keys) do
    out[#out + 1] = k .. ":" .. map[k]
  end
  return table.concat(out, ",")
end

--- 窗口级隐藏分割线（不改全局 vim.go.fillchars）。
---@param win integer
---@param hide_horiz? boolean
local function hide_vert_sep(win, hide_horiz)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  if state.saved_fillchars[win] == nil then
    state.saved_fillchars[win] = vim.api.nvim_get_option_value("fillchars", { win = win })
  end
  local base = state.saved_fillchars[win] ~= "" and state.saved_fillchars[win] or vim.go.fillchars
  local map = parse_fillchars(base)
  map.vert = " "
  map.vertleft = " "
  map.vertright = " "
  map.verthoriz = " "
  if hide_horiz then
    map.horiz = " "
    map.horizup = " "
    map.horizdown = " "
  end
  local encoded = encode_fillchars(map)
  if vim.api.nvim_get_option_value("fillchars", { win = win }) ~= encoded then
    pcall(vim.api.nvim_set_option_value, "fillchars", encoded, { win = win })
  end
end

local function restore_vert_sep(win)
  local orig = state.saved_fillchars[win]
  if orig == nil then
    return
  end
  state.saved_fillchars[win] = nil
  if vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_set_option_value, "fillchars", orig, { win = win })
  end
end

local function ensure_left_gutter(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  if state.saved_foldcolumn[win] == nil then
    state.saved_foldcolumn[win] = vim.api.nvim_get_option_value("foldcolumn", { win = win })
  end
  if vim.api.nvim_get_option_value("foldcolumn", { win = win }) == "0" then
    pcall(vim.api.nvim_set_option_value, "foldcolumn", "1", { win = win })
  end
end

local function restore_left_gutter(win)
  local orig = state.saved_foldcolumn[win]
  if orig == nil then
    return
  end
  state.saved_foldcolumn[win] = nil
  if vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_set_option_value, "foldcolumn", orig, { win = win })
  end
end

local function destroy_entry(entry)
  if type(entry) ~= "table" then
    return
  end
  state.creating = true
  for _, w in pairs(entry.wins or {}) do
    if w and vim.api.nvim_win_is_valid(w) then
      state.mine[w] = nil
      pcall(vim.api.nvim_win_close, w, true)
    end
  end
  for _, b in pairs(entry.bufs or {}) do
    if b and vim.api.nvim_buf_is_valid(b) then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  end
  state.creating = false
end

local function ensure_entry(tab, target_win)
  state.tab_frames[tab] = state.tab_frames[tab] or {}
  local entry = state.tab_frames[tab][target_win]
  if entry then
    local ok = true
    for i = 1, 4 do
      if not (entry.bufs[i] and vim.api.nvim_buf_is_valid(entry.bufs[i])) then
        ok = false
        break
      end
    end
    if ok then
      return entry
    end
    destroy_entry(entry)
  end
  local bufs = {}
  for i = 1, 4 do
    local b = vim.api.nvim_create_buf(false, true)
    vim.bo[b].buftype = "nofile"
    vim.bo[b].bufhidden = "hide"
    vim.bo[b].swapfile = false
    bufs[i] = b
  end
  entry = {
    bufs = bufs,
    wins = {},
    ns = TITLE_NS,
  }
  state.tab_frames[tab][target_win] = entry
  return entry
end

local function show_edge(buf, winid, row, col, width, height, hl_group)
  local cfg = {
    relative = "editor",
    style = "minimal",
    border = "none",
    focusable = false,
    mouse = false,
    zindex = 45,
    width = math.max(1, width),
    height = math.max(1, height),
    row = row,
    col = col,
  }
  local id
  if winid and vim.api.nvim_win_is_valid(winid) then
    pcall(vim.api.nvim_win_set_config, winid, cfg)
    id = winid
  else
    local ok, opened = pcall(vim.api.nvim_open_win, buf, false, cfg)
    if not ok then
      return nil
    end
    id = opened
  end
  state.mine[id] = true
  pcall(
    vim.api.nvim_set_option_value,
    "winhighlight",
    ("Normal:%s,NormalFloat:%s"):format(hl_group, hl_group),
    { win = id }
  )
  return id
end

--- 应用卡片边框高亮组（theme 模式跟随 loong 色板与时辰，components 模式适配当前 colorscheme）。
---@param palette? table
function M.set_hl(palette)
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false }) or {}
  local is_transparent = normal.bg == nil
  if palette then
    -- 侧栏卡片采用 bg_alt（次级面板底色），与代码主画布形成清晰空间层级；
    -- 动态高度（top/bottom）卡片保留主画布对齐高亮供外沿零色差过渡。
    local canvas_bg = is_transparent and "NONE" or palette.bg
    local sb_bg = is_transparent and "NONE" or (palette.bg_alt or palette.bg)
    vim.api.nvim_set_hl(0, "LoongCardNormal", { fg = palette.fg, bg = sb_bg })
    vim.api.nvim_set_hl(0, "LoongCardNormalNC", { fg = palette.muted, bg = sb_bg })
    vim.api.nvim_set_hl(0, "LoongCardEndOfBuffer", { fg = palette.bg_alt or palette.bg, bg = sb_bg })
    vim.api.nvim_set_hl(0, "LoongCardFrame", { fg = palette.border, bg = sb_bg })
    vim.api.nvim_set_hl(0, "LoongCardFrameActive", {
      fg = palette.border_active or palette.ui_primary or palette.accent,
      bg = sb_bg,
      bold = true,
    })
    vim.api.nvim_set_hl(0, "LoongCardTitle", { fg = palette.muted, bg = sb_bg, bold = true })
    vim.api.nvim_set_hl(0, "LoongCardTitleActive", {
      fg = palette.ui_primary or palette.gold or palette.fg,
      bg = sb_bg,
      bold = true,
    })
    vim.api.nvim_set_hl(0, "LoongCardFrameCanvas", { fg = palette.border, bg = canvas_bg })
    vim.api.nvim_set_hl(0, "LoongCardFrameCanvasActive", {
      fg = palette.border_active or palette.ui_primary or palette.accent,
      bg = canvas_bg,
      bold = true,
    })
    return
  end

  local util = require("loong.util")
  local border_spec = util.resolve_theme_fg()
  local title_spec = util.resolve_theme_fg({ "Title", "Directory", "Normal" })
  local muted_spec = util.resolve_theme_fg({ "Comment", "NonText", "Normal" })
  vim.api.nvim_set_hl(0, "LoongCardNormal", { link = "NormalSB" })
  vim.api.nvim_set_hl(0, "LoongCardNormalNC", { link = "NormalSB" })
  vim.api.nvim_set_hl(0, "LoongCardEndOfBuffer", { link = "EndOfBuffer" })
  vim.api.nvim_set_hl(0, "LoongCardFrame", border_spec)
  vim.api.nvim_set_hl(0, "LoongCardFrameActive", vim.tbl_extend("force", {}, title_spec, { bold = true }))
  vim.api.nvim_set_hl(0, "LoongCardTitle", vim.tbl_extend("force", {}, muted_spec, { bold = true }))
  vim.api.nvim_set_hl(0, "LoongCardTitleActive", vim.tbl_extend("force", {}, title_spec, { bold = true }))
  vim.api.nvim_set_hl(0, "LoongCardFrameCanvas", border_spec)
  vim.api.nvim_set_hl(0, "LoongCardFrameCanvasActive", vim.tbl_extend("force", {}, title_spec, { bold = true }))
end

--- 时辰跨档时仅刷新激活态边框颜色。
---@param palette table
function M.refresh_accent(palette)
  if not (state.active and state.enabled) or type(palette) ~= "table" then
    return
  end
  state.palette = palette
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false }) or {}
  local is_transparent = normal.bg == nil
  local sb_bg = is_transparent and "NONE" or (palette.bg_alt or palette.bg)
  local canvas_bg = is_transparent and "NONE" or palette.bg
  local active_fg = palette.border_active or palette.ui_primary or palette.accent
  vim.api.nvim_set_hl(0, "LoongCardFrameActive", { fg = active_fg, bg = sb_bg, bold = true })
  vim.api.nvim_set_hl(0, "LoongCardFrameCanvasActive", { fg = active_fg, bg = canvas_bg, bold = true })
end

local function build_top_border(width, spec, focused)
  local c = CORNERS[state.corner] or CORNERS.meander
  if width <= 2 then
    return string.rep(c.h, math.max(1, width)), nil
  end
  local icon = resolve_icon(spec)
  local label = icon ~= "" and (" " .. icon .. " " .. spec.title .. " ") or (" " .. spec.title .. " ")
  local label_w = vim.fn.strdisplaywidth(label)
  if width < label_w + 4 then
    return c.tl .. string.rep(c.h, width - 2) .. c.tr, nil
  end
  local right_dashes = width - 3 - label_w
  local prefix = c.tl .. c.h
  local suffix = string.rep(c.h, math.max(1, right_dashes)) .. c.tr
  local line = prefix .. label .. suffix
  local active_hl = (type(spec.title_hl) == "string" and spec.title_hl ~= "") and spec.title_hl or "LoongCardTitleActive"
  local span = {
    hl = focused and active_hl or "LoongCardTitle",
    start_col = #prefix,
    end_col = #prefix + #label,
  }
  return line, span
end

local function draw_card_frame(tab, target_win, spec, focused)
  local pos = vim.api.nvim_win_get_position(target_win)
  local win_row, col = pos[1], pos[2]
  local w = vim.api.nvim_win_get_width(target_win)
  local h = vim.api.nvim_win_get_height(target_win)
  local has_wb = vim.api.nvim_get_option_value("winbar", { win = target_win }) ~= ""
  local total_h = h + (has_wb and 1 or 0)
  local max_row = vim.o.lines - vim.o.cmdheight - 1 - (vim.o.laststatus > 0 and 1 or 0)
  local full_bottom = math.min(win_row + total_h - 1, max_row)
  local max_span_h = full_bottom - win_row + 1
  local function clear_target()
    local existing = state.tab_frames[tab] and state.tab_frames[tab][target_win]
    if existing then
      destroy_entry(existing)
      state.tab_frames[tab][target_win] = nil
    end
  end

  if w < 4 or max_span_h < 3 then
    clear_target()
    return
  end

  local anchor = spec.anchor or "full"
  local top_row = win_row
  local bottom_row = full_bottom

  if anchor == "top" then
    local buf = vim.api.nvim_win_get_buf(target_win)
    local line_count = vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_line_count(buf) or max_span_h
    -- top border (row 0 / winbar) + content lines + bottom border (+1 breathing row)
    local desired_h = math.max(spec.min_height or 8, line_count + 2)
    local card_h = math.min(max_span_h, desired_h)
    top_row = win_row
    bottom_row = win_row + card_h - 1
  elseif anchor == "bottom" then
    local buf = vim.api.nvim_win_get_buf(target_win)
    local top_off = (vim.api.nvim_buf_is_valid(buf) and tonumber(vim.b[buf].loong_card_top_offset)) or 0
    if top_off > 0 then
      top_row = math.min(full_bottom - 2, win_row + top_off)
    end
    bottom_row = full_bottom
  end

  local span_h = bottom_row - top_row + 1
  if span_h < 3 then
    clear_target()
    return
  end

  local entry = ensure_entry(tab, target_win)
  local use_canvas = (anchor ~= "full")
  local hl = use_canvas
      and (focused and "LoongCardFrameCanvasActive" or "LoongCardFrameCanvas")
    or (focused and "LoongCardFrameActive" or "LoongCardFrame")
  local c = CORNERS[state.corner] or CORNERS.round

  local top_line, title_span = build_top_border(w, spec, focused)
  local bot_line = c.bl .. string.rep(c.h, w - 2) .. c.br
  local vlines = {}
  local mid_h = math.max(1, span_h - 2)
  for i = 1, mid_h do
    vlines[i] = c.v
  end

  vim.api.nvim_buf_set_lines(entry.bufs[1], 0, -1, false, { top_line })
  vim.api.nvim_buf_clear_namespace(entry.bufs[1], entry.ns, 0, -1)
  if title_span then
    vim.api.nvim_buf_add_highlight(entry.bufs[1], entry.ns, title_span.hl, 0, title_span.start_col, title_span.end_col)
  end
  vim.api.nvim_buf_set_lines(entry.bufs[2], 0, -1, false, { bot_line })
  vim.api.nvim_buf_set_lines(entry.bufs[3], 0, -1, false, vlines)
  vim.api.nvim_buf_set_lines(entry.bufs[4], 0, -1, false, vlines)

  state.creating = true
  entry.wins.up = show_edge(entry.bufs[1], entry.wins.up, top_row, col, w, 1, hl)
  entry.wins.down = show_edge(entry.bufs[2], entry.wins.down, bottom_row, col, w, 1, hl)
  entry.wins.left = show_edge(entry.bufs[3], entry.wins.left, top_row + 1, col, 1, mid_h, hl)
  entry.wins.right = show_edge(entry.bufs[4], entry.wins.right, top_row + 1, col + w - 1, 1, mid_h, hl)
  state.creating = false
end

local function schedule_update()
  if state.suspended or state.scheduled then
    return
  end
  state.scheduled = true
  vim.schedule(function()
    state.scheduled = false
    if not state.suspended then
      M.update()
    end
  end)
end

--- 在批量切布局期间挂起卡片框刷新，避免绘制半成品中间态；解除挂起后可立即同步调用 `M.update()`。
---@param flag boolean
function M.suspend(flag)
  state.suspended = (flag == true)
end

--- 注册一个需要绘制带标题四边卡片框的侧栏 filetype。
---@param ft string
---@param spec { title: string, icon?: string, icon_unicode?: string, title_hl?: string, reserve_left_gutter?: boolean }
function M.register(ft, spec)
  if type(ft) ~= "string" or ft == "" or type(spec) ~= "table" then
    return
  end
  specs[ft] = vim.deepcopy(spec)
  if state.active and state.enabled then
    schedule_update()
  end
end

--- 注销已注册的侧栏 filetype。
---@param ft string
function M.unregister(ft)
  specs[ft] = nil
  if state.active and state.enabled then
    schedule_update()
  end
end

--- 判断某个 filetype 当前是否需要通过 winbar 预留顶框占位行（bottom 锚定卡片顶框落在内容上方，不占 winbar）。
---@param ft string
---@return boolean
function M.is_framed_ft(ft)
  return state.active and state.enabled and specs[ft] ~= nil
end

--- 返回该 filetype 卡片是否需要预留 row-0 winbar 占位（top / full 锚定需要，bottom 锚定不需要）。
---@param ft string
---@return boolean
function M.needs_winbar_spacer(ft)
  if not (state.active and state.enabled) then
    return false
  end
  local sp = specs[ft]
  return sp ~= nil and sp.anchor ~= "bottom"
end

--- 按当前 tab 真实窗口同步所有侧栏卡片框与空白分隔间隙。
function M.update()
  if not (state.active and state.enabled) or state.creating or state.suspended then
    return
  end

  for t, frames in pairs(state.tab_frames) do
    if not vim.api.nvim_tabpage_is_valid(t) then
      for _, entry in pairs(frames) do
        destroy_entry(entry)
      end
      state.tab_frames[t] = nil
    end
  end

  local tab = vim.api.nvim_get_current_tabpage()
  local cur_win = vim.api.nvim_get_current_win()
  local tab_wins = vim.api.nvim_tabpage_list_wins(tab)
  local tab_win_set = {}
  local sidebar_wins = {}
  local has_sidebar = false

  for _, w in ipairs(tab_wins) do
    if vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_config(w).relative == "" then
      tab_win_set[w] = true
      local b = vim.api.nvim_win_get_buf(w)
      local ft = vim.api.nvim_buf_is_valid(b) and vim.bo[b].filetype or ""
      if specs[ft] then
        sidebar_wins[w] = specs[ft]
        has_sidebar = true
      end
    end
  end

  local frames = state.tab_frames[tab]
  if not has_sidebar then
    if frames then
      for w, entry in pairs(frames) do
        destroy_entry(entry)
        frames[w] = nil
      end
      state.tab_frames[tab] = nil
    end
    for w in pairs(state.saved_fillchars) do
      if not vim.api.nvim_win_is_valid(w) or tab_win_set[w] then
        restore_vert_sep(w)
      end
    end
    for w in pairs(state.saved_foldcolumn) do
      if not vim.api.nvim_win_is_valid(w) or tab_win_set[w] then
        restore_left_gutter(w)
      end
    end
    return
  end

  local real_wins = {}
  for w in pairs(tab_win_set) do
    local pos = vim.api.nvim_win_get_position(w)
    real_wins[#real_wins + 1] = {
      win = w,
      row = pos[1],
      col = pos[2],
      w = vim.api.nvim_win_get_width(w),
      h = vim.api.nvim_win_get_height(w),
    }
  end

  frames = frames or {}
  for w, entry in pairs(frames) do
    if not sidebar_wins[w] then
      destroy_entry(entry)
      frames[w] = nil
    end
  end

  -- 隐藏侧栏自身右侧以及紧邻侧栏左侧的竖向分割线；同列上下叠放时同时隐藏横向分割线。
  local want_hidden_sep = {}
  local want_hidden_horiz = {}
  for _, info in ipairs(real_wins) do
    if sidebar_wins[info.win] then
      want_hidden_sep[info.win] = true
      for _, other in ipairs(real_wins) do
        if other.win ~= info.win then
          if other.col + other.w == info.col - 1 then
            want_hidden_sep[other.win] = true
          elseif sidebar_wins[other.win] and other.col == info.col and other.row > info.row then
            want_hidden_horiz[info.win] = true
          end
        end
      end
    end
  end

  for w in pairs(state.saved_fillchars) do
    if (not vim.api.nvim_win_is_valid(w) or tab_win_set[w]) and not want_hidden_sep[w] then
      restore_vert_sep(w)
    end
  end
  for w in pairs(want_hidden_sep) do
    hide_vert_sep(w, want_hidden_horiz[w] == true)
  end

  local want_gutter = {}
  for w, spec in pairs(sidebar_wins) do
    if spec.reserve_left_gutter then
      want_gutter[w] = true
    end
  end
  for w in pairs(state.saved_foldcolumn) do
    if (not vim.api.nvim_win_is_valid(w) or tab_win_set[w]) and not want_gutter[w] then
      restore_left_gutter(w)
    end
  end
  for w in pairs(want_gutter) do
    ensure_left_gutter(w)
  end

  for w, spec in pairs(sidebar_wins) do
    draw_card_frame(tab, w, spec, w == cur_win)
  end

  -- 聚焦在带卡片框的侧栏时收掉 pane_frame，避免双框叠压。
  if sidebar_wins[cur_win] then
    local winsep = package.loaded["loong.winsep"]
    if type(winsep) == "table" and type(winsep.clear) == "function" then
      pcall(winsep.clear)
    end
  end
end

local function clear_all()
  for _, frames in pairs(state.tab_frames) do
    for _, entry in pairs(frames) do
      destroy_entry(entry)
    end
  end
  state.tab_frames = {}
  state.mine = {}
  for w in pairs(state.saved_fillchars) do
    restore_vert_sep(w)
  end
  for w in pairs(state.saved_foldcolumn) do
    restore_left_gutter(w)
  end
end

--- 应用组件配置并挂接同步 autocmd。
---@param opts? table
---@param palette? table
function M.apply(opts, palette)
  opts = opts or {}
  state.active = true
  state.enabled = opts.card_frame ~= false
  state.corner = CORNERS[opts.frame_corner] and opts.frame_corner or "meander"
  state.palette = palette
  M.set_hl(palette)

  local group = vim.api.nvim_create_augroup(GROUP, { clear = true })
  if not state.enabled then
    clear_all()
    return
  end

  vim.api.nvim_create_autocmd(
    { "WinEnter", "WinNew", "WinClosed", "WinResized", "VimResized", "BufWinEnter", "BufEnter", "TextChanged", "TabEnter", "ColorScheme" },
    {
      group = group,
      callback = function(ev)
        if ev.event == "WinClosed" then
          local id = tonumber(ev.match)
          if id and state.mine[id] then
            state.mine[id] = nil
            return
          end
        elseif state.creating or state.suspended then
          return
        elseif ev.event == "TextChanged" then
          local b = ev.buf
          if not (b and vim.api.nvim_buf_is_valid(b) and specs[vim.bo[b].filetype]) then
            return
          end
        end
        if ev.event == "BufWinEnter" or ev.event == "WinResized" then
          M.update()
        else
          schedule_update()
        end
      end,
    }
  )
  schedule_update()
end

function M.teardown()
  state.active = false
  state.suspended = false
  state.scheduled = false
  state.palette = nil
  pcall(vim.api.nvim_del_augroup_by_name, GROUP)
  clear_all()
end

return M
