-- loong.nvim 子主题（中国古典色精选集）：在统一底色与语法语义上切换界面气质与框饰配色。
-- 十二时辰点缀色（accent = "shichen"）独立于子主题，不受此处影响。
--
--   · 封狼居胥（漢）：红暗金亮 — 暗胭脂结构框 + 亮缃金高亮 + 银朱龙印（默认）
--   · 只此青綠（宋）：青暗绿亮 — 暗青绿结构框 + 松花青绿高亮 + 石绿龙印
--   · 昭昭日月（明）：黄暗红亮 — 暗明黄结构框 + 亮朱红高亮 + 大明黄龙印
local M = {}

M.DEFAULT = "封狼居胥"
M.ORDER = { "封狼居胥", "只此青綠", "昭昭日月" }

-- 英文环境下的 ASCII 别名，统一归一化到繁体正式名
M.ALIASES = {
  han = "封狼居胥",
  song = "只此青綠",
  ming = "昭昭日月",
}

M.definitions = {
  -- 封狼居胥（漢）：沿用基础色板与各变体自身的红金搭配，不额外覆盖。
  ["封狼居胥"] = {},

  -- 只此青綠（宋）：石绿 #12A182 与松花 #BCE672 为魂，青暗绿亮。
  ["只此青綠"] = {
    default = {
      border = "#1A4E43", -- 暗青绿：结构边框，安静退后
      border_dim = "#12352E", -- 深暗青绿：缩进缝线
      selection = "#182B27", -- 黛绿：Visual 选区
      dousha = "#1F3D36", -- 深碧黛：菜单高亮底
      ui_primary = "#BCE672", -- 松花：标题 / 活动标签 / 行号 / 提示符
      ui_secondary = "#12A182", -- 石绿：匹配高亮 / 内联装饰
      ui_emblem = "#12A182", -- 石绿：玄龙启动页 / Normal 模式印章
      ui_heading1 = "#12A182", -- 石绿：Markdown 一级标题
      ui_scope = "#BCE672", -- 松花：缩进作用域线
      ui_terminal = "#5CE0C8", -- 碧玉：Terminal 印章改色，避免与石绿 Normal 印章撞色
    },
    blade = {
      border = "#19B592", -- 高对比青绿框
      border_dim = "#153D35",
      selection = "#152925",
      dousha = "#1D3B34",
      ui_primary = "#D2F585", -- 亮松花
      ui_secondary = "#19C29D", -- 亮石绿
      ui_emblem = "#19C29D",
      ui_heading1 = "#19C29D",
      ui_scope = "#D2F585",
      ui_terminal = "#6FF2DA",
    },
    paper = {
      border = "#4A8575", -- 青瓷：浅底结构边框
      border_dim = "#B5C9BE", -- 淡青缝边
      selection = "#CFE0D6", -- 淡青宣
      dousha = "#BED4C7", -- 青瓷选区
      ui_primary = "#255B34", -- 深松花青（宣纸 ≥ 4.5:1）
      ui_secondary = "#13705E", -- 深石绿（宣纸 ≥ 4.5:1）
      ui_emblem = "#13705E",
      ui_heading1 = "#13705E",
      ui_scope = "#2E6B3B",
      ui_terminal = "#0F6B7A",
    },
  },

  -- 昭昭日月（明）：大明黄 #EACD76 与朱红 #FF4C00，与汉朝反转——黄暗红亮。
  ["昭昭日月"] = {
    default = {
      border = "#5C4B22", -- 暗明黄：结构边框，沉稳退后
      border_dim = "#3C3117", -- 深暗明黄：缩进缝线
      selection = "#201C15", -- 暗赭墨：Visual 选区
      dousha = "#2B2316", -- 深琥珀黛：菜单高亮底（朱红前景 ≥ 4.5:1）
      ui_primary = "#FF4C00", -- 朱红：标题 / 活动标签 / 行号 / 提示符（红亮）
      ui_secondary = "#EACD76", -- 大明黄：匹配高亮 / 内联装饰
      ui_emblem = "#EACD76", -- 大明黄：玄龙启动页 / Normal 模式印章
      ui_heading1 = "#FF4C00", -- 朱红：Markdown 一级标题
      ui_scope = "#EACD76", -- 大明黄：缩进作用域线
      ui_visual = "#B06A80", -- 绛紫：Visual 印章改色，既避开大明黄 Normal，也与夕阳红 Replace 明确区分
    },
    blade = {
      border = "#D4AC42", -- 高对比明黄框
      border_dim = "#4A3C1C",
      selection = "#221D12",
      dousha = "#312817", -- 深琥珀黛（亮朱红前景 ≥ 4.5:1）
      ui_primary = "#FF5C1A", -- 亮朱红
      ui_secondary = "#F2D98A", -- 亮大明黄
      ui_emblem = "#F2D98A",
      ui_heading1 = "#FF5C1A",
      ui_scope = "#F2D98A",
      ui_visual = "#B06A80",
    },
    paper = {
      border = "#9A8040", -- 古明黄：浅底结构边框
      border_dim = "#CFC29E", -- 淡黄缝边
      selection = "#E7DCC0", -- 淡明黄选区
      dousha = "#DFD2B0", -- 明黄选区（深朱红前景 ≥ 4.5:1）
      ui_primary = "#963210", -- 深朱红（宣纸与选区均 ≥ 4.5:1）
      ui_secondary = "#755C14", -- 深明黄（宣纸 ≥ 4.5:1）
      ui_emblem = "#755C14",
      ui_heading1 = "#963210",
      ui_scope = "#755C14",
      ui_visual = "#8C4A5F",
    },
  },
}

--- 解析子主题正式名（支持繁体正式名与 han/song/ming 别名）；未知值返回 nil。
---@param name any
---@return string?
function M.resolve_name(name)
  if type(name) ~= "string" then
    return nil
  end
  if M.definitions[name] ~= nil then
    return name
  end
  local mapped = M.ALIASES[name]
  if mapped and M.definitions[mapped] ~= nil then
    return mapped
  end
  return nil
end

--- 规范化子主题名：未知值回退为默认子主题「封狼居胥」。
---@param name? string
---@return string
function M.normalize(name)
  return M.resolve_name(name) or M.DEFAULT
end

--- 把子主题的 UI 角色与框饰覆盖叠加到已按变体解析好的 palette 上（原地修改）。
--- 先用当前变体自身的语义色初始化 ui_* 角色，再叠加目标子主题对应变体的覆盖，
--- 不触碰语法语义色、terminal 16 色与十二时辰点缀色源。
---@param palette table
---@param theme? string "封狼居胥" | "只此青綠" | "昭昭日月"（也接受 han/song/ming）
---@param variant? string "default" | "blade" | "paper"
---@return table
function M.apply(palette, theme, variant)
  -- 先按当前变体自身色值补齐默认 UI 角色（即「封狼居胥」）
  palette.ui_primary = palette.gold
  palette.ui_secondary = palette.gold_soft
  palette.ui_emblem = palette.red_bright
  palette.ui_heading1 = palette.red_deep
  palette.ui_scope = palette.cyan
  palette.ui_visual = palette.gold
  palette.ui_terminal = palette.cyan

  local def = M.definitions[M.normalize(theme)]
  if not def then
    return palette
  end
  local override = def[variant or "default"] or def.default
  if type(override) == "table" then
    for k, v in pairs(override) do
      palette[k] = v
    end
  end
  return palette
end

return M
