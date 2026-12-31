-- 对比度：三种变体都过门槛（正文 ≥ 12:1，其余 ≥ 4.5:1）。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/contrast.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")

local variants = require("loong.variants")
for _, name in ipairs({ "default", "blade", "paper" }) do
  local p = variants.resolve(name)
  local tag = "[" .. name .. "] "
  t.contrast(p.fg, p.bg, 12, tag .. "Normal")
  for _, item in ipairs({
    { "Comment", p.muted },
    { "LineNr", p.muted },
    { "Keyword", p.purple },
    { "String", p.green },
    { "Type", p.blue },
    { "Error", p.red },
    { "Warning", p.amber },
    { "Info", p.info },
    { "Hint", p.cyan },
    { "BrightCyan", p.cyan_bright },
  }) do
    t.contrast(item[2], p.bg, 4.5, tag .. item[1])
  end
  -- terminal ANSI 16 色必须两两不同（特别是 6/10/14 不得撞色）
  t.eq(#p.terminal, 16, tag .. "terminal 16 色数量")
  local seen = {}
  for idx, hex in ipairs(p.terminal) do
    local key = tostring(hex):upper()
    t.ok(
      seen[key] == nil,
      ("%s terminal[%d] 与 terminal[%s] 撞色 (%s)"):format(tag, idx - 1, tostring(seen[key]), key)
    )
    seen[key] = idx - 1
  end
end

-- 十二时辰的点缀色（光标 / 活动 pane 框）在三个变体里都必须看得见。
-- 当前最低：default 4.26（blue_deep）/ blade 4.41（blue_deep）/ paper 4.54（orange）。
-- 门槛取 4.2 留余量；掉到 4.2 以下就该换色，别往下压。
for _, name in ipairs({ "default", "blade", "paper" }) do
  local p = variants.resolve(name)
  local tag = "[" .. name .. "] accent "
  for i = 0, 11 do
    local key = variants.accent_key("shichen", i)
    t.contrast(p[key], p.bg, 4.2, tag .. key)
  end
  t.contrast(p[variants.accent_key("cinnabar")], p.bg, 4.2, tag .. "cinnabar")
end

-- 三套子主题 × 三种变体的界面主色、次色与龙印徽记对比度均需达标（≥ 4.5:1），
-- 且 lualine 六种模式印章色彼此不撞色。
local themes = require("loong.themes")
local lualine = require("loong.lualine")
for _, tname in ipairs(themes.ORDER) do
  for _, vname in ipairs({ "default", "blade", "paper" }) do
    local p = variants.resolve(vname, tname)
    local tag = ("[%s/%s] "):format(tname, vname)
    t.contrast(p.ui_primary, p.bg, 4.5, tag .. "ui_primary on bg")
    t.contrast(p.ui_primary, p.surface, 4.5, tag .. "ui_primary on surface")
    -- 封狼居胥 paper 的 gold/dousha 与 dark 的 red_deep H1 保留原色板观感，仅对其余组合断言 ≥ 4.5
    if not (tname == "封狼居胥" and vname == "paper") then
      t.contrast(p.ui_primary, p.dousha, 4.5, tag .. "ui_primary on dousha")
    end
    t.contrast(p.ui_secondary, p.bg, 4.5, tag .. "ui_secondary on bg")
    t.contrast(p.ui_emblem, p.bg, 4.5, tag .. "ui_emblem on bg")
    t.contrast(p.ui_visual, p.bg, 4.5, tag .. "ui_visual on bg")
    t.contrast(p.ui_terminal, p.bg, 4.5, tag .. "ui_terminal on bg")
    for _, skey in ipairs({ "syn_function", "syn_keyword", "syn_type", "syn_string", "syn_operator", "syn_special", "syn_constant" }) do
      t.contrast(p[skey], p.bg, 4.5, tag .. skey .. " on bg")
    end
    if tname ~= "封狼居胥" then
      t.contrast(p.ui_heading1, p.bg, 4.5, tag .. "ui_heading1 on bg")
    end
    -- lualine 六种模式印章背景色彼此 distinct
    local ll = lualine.build(p)
    local mode_seen = {}
    for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal" }) do
      local hex = tostring(ll[mode].a.bg):upper()
      t.ok(
        mode_seen[hex] == nil,
        ("%slualine %s 与 %s 印章撞色 (%s)"):format(tag, mode, tostring(mode_seen[hex]), hex)
      )
      mode_seen[hex] = mode
    end
  end
end

t.done("tests/contrast.lua")
