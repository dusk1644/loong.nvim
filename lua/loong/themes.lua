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

  -- 只此青綠（宋）：石青 #56B6E6、天青碧 #66D9CE 与石绿 #12A182 为魂，蓝绿相融（青绿山水）。
  ["只此青綠"] = {
    default = {
      bg_alt = "#0F161B", -- 深青墨：偏蓝青的侧栏与次级面板底色
      surface = "#152028", -- 黛青蓝：浮窗、标题栏与目录行背景
      surface2 = "#1D2C36", -- 青瓷蓝：搜索框与悬停态
      border = "#1D5466", -- 暗石青：分屏结构边框，安静退后
      float_border = "#2EC4A6", -- 翡翠青绿：浮窗描边，清亮灵动
      border_dim = "#133845", -- 深石青：缩进缝线
      selection = "#18303D", -- 花青：Visual 选区
      dousha = "#1B3E4B", -- 深碧青：活动标签与菜单高亮底
      ui_primary = "#66D9CE", -- 天青碧：标题 / 活动标签 / 行号 / 搜索图标
      ui_secondary = "#56B6E6", -- 石青蓝：侧栏标题 / 匹配高亮 / 内联装饰
      ui_emblem = "#12A182", -- 石绿：玄龙启动页 / Normal 模式印章
      ui_heading1 = "#56B6E6", -- 石青蓝：Markdown 一级标题
      ui_scope = "#56B6E6", -- 石青蓝：缩进作用域线
      ui_visual = "#56B6E6", -- 石青蓝：Visual 模式印章（替换暖黄，融入青绿体系）
      ui_terminal = "#7AA2F7", -- 群青：Terminal 印章，与石绿 Normal / 石青 Visual / 湖蓝 Command 明确区分
      -- 代码语法（以石青蓝 + 天青 + 石绿为主调，泥金仅克制点缀常量数字，去除冗余红黄）
      syn_function = "#56B6E6", -- 天青蓝：函数 / 方法
      syn_keyword = "#2DB89A", -- 石绿：关键字 / 控制流
      syn_type = "#7AA2F7", -- 群青蓝：类型 / 模块 / 类
      syn_string = "#88C999", -- 竹青绿：字符串
      syn_operator = "#68B8C8", -- 湖青：运算符 / 转义符
      syn_special = "#7ADCD0", -- 碧玉青：内建符号 / 构造器
      syn_constant = "#E6C46A", -- 泥金：数字 / 常量 / 浮窗分组点睛（如千里江山图的灵动金箔）
    },
    blade = {
      bg_alt = "#0A1015",
      surface = "#101B23",
      surface2 = "#172732",
      border = "#2898B8", -- 高对比石青框
      float_border = "#48E0C2", -- 亮翡翠青绿浮窗框
      border_dim = "#174252",
      selection = "#152F3D",
      dousha = "#183B4A",
      ui_primary = "#7AF0E4", -- 亮天青碧
      ui_secondary = "#6AC8F8", -- 亮石青蓝
      ui_emblem = "#19C29D",
      ui_heading1 = "#6AC8F8",
      ui_scope = "#6AC8F8",
      ui_visual = "#6AC8F8",
      ui_terminal = "#8EB4FF",
      syn_function = "#6AC8F8",
      syn_keyword = "#38D4B2",
      syn_type = "#8EB4FF",
      syn_string = "#9CE0AE",
      syn_operator = "#7CCCE0",
      syn_special = "#8CF0E4",
      syn_constant = "#F2D47E",
    },
    paper = {
      bg_alt = "#E4ECEF", -- 青瓷素笺：浅底侧栏
      surface = "#DCE7EC", -- 天青笺：浅底浮窗与目录行
      surface2 = "#CFE0E8", -- 青釉笺：浅底搜索框
      border = "#3E7A8F", -- 浅底石青边框
      float_border = "#188C76", -- 浅底清雅翡翠浮窗框
      border_dim = "#AFC8D2", -- 淡青缝边
      selection = "#CBE0E8", -- 淡天青选区
      dousha = "#C2DAE4", -- 青瓷选区（ui_primary ≥ 5:1）
      ui_primary = "#0B556B", -- 深天青（宣纸与选区均 ≥ 4.5:1）
      ui_secondary = "#145782", -- 深石青蓝（宣纸与选区均 ≥ 4.5:1）
      ui_emblem = "#13705E", -- 深石绿
      ui_heading1 = "#145782",
      ui_scope = "#145782",
      ui_visual = "#145782",
      ui_terminal = "#2B4F8C", -- 深群青
      syn_function = "#145782",
      syn_keyword = "#116B5D",
      syn_type = "#2B4F8C",
      syn_string = "#2E6B47",
      syn_operator = "#22657A",
      syn_special = "#0F6B72",
      syn_constant = "#7A5A18",
    },
  },

  -- 昭昭日月（明）：大明黄 #EACD76 与朱红 #FF4C00，与汉朝反转——黄暗红亮。
  ["昭昭日月"] = {
    default = {
      bg_alt = "#161410", -- 暗赭墨：侧栏与次级面板背景
      surface = "#1E1B16", -- 琥珀黛：浮窗与弹窗背景
      surface2 = "#29241D",
      border = "#5C4B22", -- 暗明黄：结构边框，沉稳退后
      float_border = "#B89232", -- 亮明黄：浮窗描边，清朗提神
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
      bg_alt = "#100E0A",
      surface = "#18150F",
      surface2 = "#221E16",
      border = "#D4AC42", -- 高对比明黄框
      float_border = "#E8BE4A", -- 亮明黄浮窗框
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
      bg_alt = "#EEE5D2",
      surface = "#E8DEC8",
      surface2 = "#DDD0B5",
      border = "#9A8040", -- 古明黄：浅底结构边框
      float_border = "#9A8040",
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
  -- 先按当前变体自身色值补齐默认 UI 与语法角色（即「封狼居胥」）
  palette.ui_primary = palette.gold
  palette.ui_secondary = palette.gold_soft
  palette.ui_emblem = palette.red_bright
  palette.ui_heading1 = palette.red_deep
  palette.ui_scope = palette.cyan
  palette.ui_visual = palette.gold
  palette.ui_terminal = palette.cyan
  palette.syn_function = palette.gold
  palette.syn_keyword = palette.purple
  palette.syn_type = palette.blue
  palette.syn_string = palette.green
  palette.syn_operator = palette.rose
  palette.syn_special = palette.gold_soft
  palette.syn_constant = palette.amber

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
