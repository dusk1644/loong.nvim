-- loong.nvim 高亮组
-- 结构：base（编辑器/语法/诊断） + links（treesitter / LSP） + plugins（常用插件）
local base_palette = require("loong.palette")
local util = require("loong.util")

local M = {}

local function set(groups)
  for name, spec in pairs(groups) do
    if type(spec) == "string" then
      spec = { link = spec }
    end
    vim.api.nvim_set_hl(0, name, spec)
  end
end

function M.apply(opts, palette)
  opts = opts or {}
  local p = palette or base_palette
  -- 子主题 UI 与语法角色（若调用方传入精简自定义色板则安全回退到基础语义色）
  local ui_primary = p.ui_primary or p.gold
  local ui_secondary = p.ui_secondary or p.gold_soft
  local ui_emblem = p.ui_emblem or p.red_bright
  local ui_heading1 = p.ui_heading1 or p.red_deep
  local ui_scope = p.ui_scope or p.cyan
  local syn_function = p.syn_function or p.gold
  local syn_keyword = p.syn_keyword or p.purple
  local syn_type = p.syn_type or p.blue
  local syn_string = p.syn_string or p.green
  local syn_operator = p.syn_operator or p.rose
  local syn_special = p.syn_special or p.gold_soft
  local syn_constant = p.syn_constant or p.amber

  local bg = opts.transparent and "NONE" or p.bg
  -- 带线框浮窗统一使用纯净墨底 p.bg：非透明下与主画布完全融合（消除 1:2 单元格导致的四边外溢不等宽），
  -- 透明模式下仍保持不透明底色确保浮窗正文清晰可读。
  local float_bg = p.bg
  local float_border_fg = p.float_border or p.border
  -- transparent 模式下非活动窗与侧栏也保持透明，避免分屏出现一半透明一半实底。
  local nc_bg = (not opts.transparent and opts.dim_inactive) and p.gutter or bg
  -- 侧栏与次级面板使用 bg_alt（比主画布抬升一档），目录项使用 surface，搜索框使用 surface2，活动标签使用 dousha 色块
  local sb_bg = opts.transparent and "NONE" or p.bg_alt
  local sb_nc_bg = opts.transparent and "NONE" or p.bg_alt
  local dir_bg = opts.transparent and "NONE" or p.surface
  local input_bg = opts.transparent and "NONE" or p.surface2
  local tab_fill_bg = opts.transparent and "NONE" or p.gutter
  local tab_vis_bg = opts.transparent and "NONE" or p.surface
  local tab_sel_bg = opts.transparent and "NONE" or p.dousha
  local tab_sep_fg = opts.transparent and p.border_dim or tab_fill_bg
  local md_h1_bg = opts.transparent and "NONE" or util.blend(ui_heading1, p.bg, 0.14)
  local md_h2_bg = opts.transparent and "NONE" or util.blend(ui_primary, p.bg, 0.12)
  local md_h3_bg = opts.transparent and "NONE" or util.blend(syn_string, p.bg, 0.12)
  local md_h4_bg = opts.transparent and "NONE" or util.blend(syn_type, p.bg, 0.11)
  local md_h5_bg = opts.transparent and "NONE" or util.blend(syn_keyword, p.bg, 0.11)
  local md_h6_bg = opts.transparent and "NONE" or util.blend(p.muted, p.bg, 0.10)

  -- styles{} 优先级高于旧的 italic_comments / bold_keywords；
  -- 旧键保留兼容，只有新表里显式给了同名字段才覆盖。
  local styles = type(opts.styles) == "table" and opts.styles or {}
  local function style(group, name, default)
    local s = styles[group]
    if type(s) == "table" and type(s[name]) == "boolean" then
      return s[name]
    end
    return default
  end

  local comment = { fg = p.muted }
  if style("comments", "italic", opts.italic_comments ~= false) then
    comment.italic = true
  end

  -- 关键字默认用绛紫（子主题可按气韵覆盖为石绿等），把红让给 Error / 点睛
  local keyword = { fg = syn_keyword }
  if style("keywords", "bold", opts.bold_keywords == true) then
    keyword.bold = true
  end

  local function_style = style("functions", "bold", false)
  local function_italic = style("functions", "italic", false)
  local variable_style = style("variables", "bold", false)
  local variable_italic = style("variables", "italic", false)

  ---------------------------------------------------------------
  -- 基础 UI
  ---------------------------------------------------------------
  local base = {
    Normal = { fg = p.fg, bg = bg },
    NormalNC = { fg = p.fg, bg = nc_bg },
    NormalFloat = { fg = p.fg, bg = float_bg },
    FloatBorder = { fg = float_border_fg, bg = float_bg },
    FloatTitle = { fg = ui_primary, bg = float_bg, bold = true },
    FloatFooter = { fg = p.muted, bg = float_bg },

    -- 点睛处 #1：光标（accent 随时辰，默认午时同银朱）
    Cursor = { fg = p.bg, bg = p.accent },
    lCursor = { link = "Cursor" },
    CursorIM = { link = "Cursor" },
    TermCursor = { link = "Cursor" },
    TermCursorNC = { fg = p.bg, bg = p.muted },

    CursorLine = { bg = p.bg_alt },
    CursorColumn = { bg = p.bg_alt },
    ColorColumn = { bg = p.bg_alt },
    CursorLineNr = { fg = ui_primary, bold = true },
    LineNr = { fg = p.muted },
    LineNrAbove = { link = "LineNr" },
    LineNrBelow = { link = "LineNr" },
    SignColumn = { bg = bg },
    FoldColumn = { fg = p.muted, bg = bg },
    Folded = { fg = p.muted, bg = p.surface },

    VertSplit = { fg = p.border, bg = bg },
    WinSeparator = { fg = p.border, bg = bg },

    StatusLine = { fg = p.fg, bg = p.surface },
    StatusLineNC = { fg = p.muted, bg = p.bg_alt },
    StatusLineTerm = { link = "StatusLine" },
    StatusLineTermNC = { link = "StatusLineNC" },
    WinBar = { fg = p.muted, bg = p.bg_alt },
    WinBarNC = { fg = p.muted2, bg = p.bg_alt },
    TabLine = { fg = p.muted, bg = p.bg_alt },
    TabLineFill = { bg = tab_fill_bg },
    TabLineSel = { fg = ui_primary, bg = tab_sel_bg, bold = true },

    Pmenu = { fg = p.fg, bg = p.surface },
    PmenuShadow = { bg = p.gutter },
    FloatShadow = { bg = p.gutter },
    NormalSB = { fg = p.fg, bg = sb_bg },
    PmenuSel = { fg = p.fg, bg = p.dousha, bold = true },
    PmenuSbar = { bg = p.bg_alt },
    PmenuThumb = { bg = p.border },
    PmenuKind = { fg = ui_primary, bg = p.surface },
    PmenuKindSel = { fg = ui_primary, bg = p.dousha },
    PmenuExtra = { fg = p.muted, bg = p.surface },
    PmenuExtraSel = { fg = p.muted, bg = p.dousha },
    PmenuMatch = { fg = ui_secondary, bg = p.surface },
    PmenuMatchSel = { fg = ui_primary, bg = p.dousha, bold = true },

    Visual = { bg = p.selection },
    VisualNOS = { bg = p.selection },
    Search = { fg = p.bg, bg = p.amber },
    IncSearch = { fg = p.bg, bg = p.ochre },
    CurSearch = { fg = p.bg, bg = p.amber, bold = true },
    Substitute = { fg = p.bg, bg = p.red, bold = true },
    MatchParen = { fg = ui_primary, bg = p.dousha, bold = true },
    SnippetTabstop = { link = "Search" },
    -- flash.nvim 自己只建 link（default = true），不需要为它单独建组：
    -- FlashLabel → Substitute、FlashMatch → Search、FlashCurrent → IncSearch、
    -- FlashBackdrop → Comment、FlashPrompt → MsgArea、FlashCursor → Cursor。
    -- 上面这些组都已定义，标签出来就是「夕阳红底 + 墨字」，跟主题一致。

    NonText = { fg = p.muted2 },
    EndOfBuffer = { fg = p.bg },
    Whitespace = { fg = p.muted2 },
    SpecialKey = { fg = p.muted2 },
    Conceal = { fg = p.muted },
    Directory = { fg = syn_type },

    Title = { fg = ui_primary, bold = true },
    Question = { fg = ui_primary },
    MoreMsg = { fg = ui_primary },
    ModeMsg = { fg = ui_secondary, bold = true },
    MsgArea = { fg = p.fg, bg = bg },
    MsgSeparator = { fg = p.border, bg = bg },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.amber },
    WildMenu = { fg = ui_primary, bg = p.surface2 },
    QuickFixLine = { bg = p.selection, bold = true },

    Bold = { bold = true },
    Italic = { italic = true },

    -- 拼写
    SpellBad = { undercurl = true, sp = p.red },
    SpellCap = { undercurl = true, sp = p.amber },
    SpellRare = { undercurl = true, sp = p.cyan },
    SpellLocal = { undercurl = true, sp = p.blue },

    -- diff
    DiffAdd = { bg = p.diff_add },
    DiffChange = { bg = p.diff_change },
    DiffDelete = { bg = p.diff_delete },
    DiffText = { bg = p.diff_text },
    Added = { fg = p.green_bright },
    Changed = { fg = p.gold },
    Removed = { fg = p.red },
  }

  ---------------------------------------------------------------
  -- 基础语法（给 treesitter 做 link 目标）
  ---------------------------------------------------------------
  local syntax = {
    Comment = comment,
    Constant = { fg = syn_constant },
    String = { fg = syn_string },
    Character = { fg = syn_string },
    Number = { fg = syn_constant },
    Boolean = { fg = syn_constant },
    Float = { fg = syn_constant },
    Identifier = { fg = p.fg, bold = variable_style or nil, italic = variable_italic or nil },
    Function = { fg = syn_function, bold = function_style or nil, italic = function_italic or nil },
    Statement = { fg = syn_keyword },
    Conditional = { fg = syn_keyword },
    Repeat = { fg = syn_keyword },
    Label = { fg = syn_keyword },
    Operator = { fg = syn_operator },
    Keyword = keyword,
    Exception = { fg = syn_keyword },
    PreProc = { fg = syn_keyword },
    Include = { fg = syn_keyword },
    Define = { fg = syn_keyword },
    Macro = { fg = syn_keyword },
    PreCondit = { fg = syn_keyword },
    Type = { fg = syn_type },
    StorageClass = { fg = syn_type },
    Structure = { fg = syn_type },
    Typedef = { fg = syn_type },
    Special = { fg = syn_special },
    SpecialChar = { fg = syn_operator },
    Tag = { fg = syn_type },
    Delimiter = { fg = p.fg_cool },
    SpecialComment = comment,
    Debug = { fg = p.ochre },
    Underlined = { fg = syn_type, underline = true },
    Ignore = { fg = p.muted },
    Error = { fg = p.red },
    Todo = { fg = p.bg, bg = p.amber, bold = true },
  }

  ---------------------------------------------------------------
  -- diagnostics / LSP
  ---------------------------------------------------------------
  local diag = {
    DiagnosticError = { fg = p.red },
    DiagnosticWarn = { fg = p.amber },
    DiagnosticInfo = { fg = p.info },
    DiagnosticHint = { fg = p.cyan },
    DiagnosticOk = { fg = p.green },
    DiagnosticSignError = { fg = p.red },
    DiagnosticSignWarn = { fg = p.amber },
    DiagnosticSignInfo = { fg = p.info },
    DiagnosticSignHint = { fg = p.cyan },
    DiagnosticSignOk = { fg = p.green },
    DiagnosticUnderlineError = { undercurl = true, sp = p.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = p.amber },
    DiagnosticUnderlineInfo = { undercurl = true, sp = p.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan },
    DiagnosticUnderlineOk = { undercurl = true, sp = p.green },
    DiagnosticVirtualTextError = { fg = p.red, bg = p.diff_delete },
    DiagnosticVirtualTextWarn = { fg = p.amber, bg = p.diff_change },
    DiagnosticVirtualTextInfo = { fg = p.info, bg = p.surface2 },
    DiagnosticVirtualTextHint = { fg = p.cyan, bg = p.surface2 },
    DiagnosticVirtualTextOk = { fg = p.green, bg = p.diff_add },
    DiagnosticFloatingError = { fg = p.red, bg = p.surface },
    DiagnosticFloatingWarn = { fg = p.amber, bg = p.surface },
    DiagnosticFloatingInfo = { fg = p.info, bg = p.surface },
    DiagnosticFloatingHint = { fg = p.cyan, bg = p.surface },
    DiagnosticFloatingOk = { fg = p.green, bg = p.surface },

    LspReferenceText = { bg = p.selection },
    LspReferenceRead = { bg = p.selection },
    LspReferenceWrite = { bg = p.dousha, underline = true },
    LspSignatureActiveParameter = { bg = p.dousha },
    LspInlayHint = { fg = p.muted, bg = p.bg_alt, italic = true },
    LspCodeLens = { fg = p.muted },
    LspCodeLensSeparator = { fg = p.muted2 },
    DiagnosticUnnecessary = { link = "Comment" },
    DiagnosticDeprecated = { strikethrough = true, sp = p.amber },
    HealthError = { link = "DiagnosticError" },
    HealthWarning = { link = "DiagnosticWarn" },
    HealthInfo = { link = "DiagnosticInfo" },
    HealthSuccess = { link = "DiagnosticOk" },
    debugPC = { bg = p.diff_text },
    debugBreakpoint = { fg = p.red, bold = true },
  }

  ---------------------------------------------------------------
  -- treesitter / LSP semantic token（link）
  ---------------------------------------------------------------
  local links = {
    -- comment / errors
    ["@comment"] = "Comment",
    ["@comment.documentation"] = "SpecialComment",
    ["@comment.error"] = "DiagnosticError",
    ["@comment.warning"] = "DiagnosticWarn",
    ["@comment.todo"] = "Todo",
    ["@comment.note"] = "DiagnosticInfo",
    ["@error"] = "Error",

    -- keywords
    ["@keyword"] = "Keyword",
    ["@keyword.function"] = "Keyword",
    ["@keyword.operator"] = "Operator",
    ["@keyword.import"] = "Include",
    ["@keyword.storage"] = "StorageClass",
    ["@keyword.repeat"] = "Repeat",
    ["@keyword.return"] = "Keyword",
    ["@keyword.conditional"] = "Conditional",
    ["@keyword.exception"] = "Exception",
    ["@keyword.debug"] = "Debug",
    ["@keyword.directive"] = "PreProc",
    ["@keyword.directive.define"] = "Define",
    ["@conditional"] = "Conditional",
    ["@repeat"] = "Repeat",
    ["@label"] = "Label",
    ["@include"] = "Include",
    ["@exception"] = "Exception",
    ["@preproc"] = "PreProc",
    ["@define"] = "Define",
    ["@operator"] = "Operator",

    -- punctuation
    ["@punctuation"] = "Delimiter",
    ["@punctuation.bracket"] = "Delimiter",
    ["@punctuation.delimiter"] = "Delimiter",
    ["@punctuation.special"] = "Special",

    -- literals
    ["@string"] = "String",
    ["@string.regex"] = "String",
    ["@string.escape"] = "SpecialChar",
    ["@string.special"] = "SpecialChar",
    ["@string.special.symbol"] = "Special",
    ["@string.special.path"] = "Directory",
    ["@string.special.url"] = "Underlined",
    ["@character"] = "Character",
    ["@character.special"] = "SpecialChar",
    ["@boolean"] = "Boolean",
    ["@number"] = "Number",
    ["@float"] = "Float",

    -- functions / types
    ["@function"] = "Function",
    ["@function.builtin"] = "Special",
    ["@function.call"] = "Function",
    ["@function.macro"] = "Macro",
    ["@function.method"] = "Function",
    ["@function.method.call"] = "Function",
    ["@constructor"] = "Special",
    ["@parameter"] = "Identifier",
    ["@parameter.reference"] = "Identifier",
    ["@type"] = "Type",
    ["@type.builtin"] = "Type",
    ["@type.definition"] = "Typedef",
    ["@type.qualifier"] = "StorageClass",
    ["@attribute"] = "PreProc",
    ["@field"] = "Identifier",
    ["@property"] = "Identifier",
    ["@method"] = "Function",

    -- variables / constants / modules
    ["@variable"] = "Identifier",
    ["@variable.builtin"] = "Special",
    ["@variable.parameter"] = "Identifier",
    ["@variable.parameter.builtin"] = "Special",
    ["@variable.member"] = "Identifier",
    ["@constant"] = "Constant",
    ["@constant.builtin"] = "Special",
    ["@constant.macro"] = "Macro",
    ["@module"] = "Structure",
    ["@namespace"] = "Structure",

    -- tags
    ["@tag"] = "Tag",
    ["@tag.attribute"] = "Identifier",
    ["@tag.delimiter"] = "Delimiter",

    -- diff
    ["@diff.plus"] = "Added",
    ["@diff.minus"] = "Removed",
    ["@diff.delta"] = "Changed",

    -- markup (markdown 等)
    ["@markup.strong"] = "Bold",
    ["@markup.emphasis"] = "Italic",
    ["@markup.italic"] = "Italic",
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    -- 六色标题梯度：h1/h2 跟随子主题，h3..h5 跟随当前子主题语法色，h6 苍
    ["@markup.heading"] = { fg = ui_primary, bold = true },
    ["@markup.heading.1"] = { fg = ui_heading1, bold = true },
    ["@markup.heading.2"] = { fg = ui_primary, bold = true },
    ["@markup.heading.3"] = { fg = syn_string, bold = true },
    ["@markup.heading.4"] = { fg = syn_type, bold = true },
    ["@markup.heading.5"] = { fg = syn_keyword, bold = true },
    ["@markup.heading.6"] = { fg = p.muted, bold = true },
    ["@markup.quote"] = { fg = p.muted, italic = true },
    ["@markup.math"] = { fg = ui_secondary },
    ["@markup.link"] = { fg = syn_type, underline = true },
    ["@markup.link.label"] = { fg = ui_secondary },
    ["@markup.link.url"] = { fg = p.blue_deep, underline = true },
    ["@markup.raw"] = { fg = ui_secondary, bg = p.surface },
    ["@markup.raw.block"] = { fg = p.fg },
    ["@markup.list"] = { fg = ui_primary },
    ["@markup.list.checked"] = { fg = p.green_bright },
    ["@markup.list.unchecked"] = { fg = p.muted },
    ["@markup.environment"] = { fg = syn_keyword },
    ["@markup.environment.name"] = { fg = syn_type },
    ["@text"] = "Normal",
    ["@text.literal"] = { fg = ui_secondary },
    ["@text.reference"] = { fg = p.blue },
    ["@text.title"] = { fg = ui_primary, bold = true },
    ["@text.uri"] = { fg = p.blue_deep, underline = true },

    -- LSP semantic tokens
    ["@lsp.type.class"] = "@type",
    ["@lsp.type.enum"] = "@type",
    ["@lsp.type.enumMember"] = "@constant",
    ["@lsp.type.interface"] = "@type",
    ["@lsp.type.struct"] = "@type",
    ["@lsp.type.type"] = "@type",
    ["@lsp.type.typeParameter"] = "@type",
    ["@lsp.type.function"] = "@function",
    ["@lsp.type.method"] = "@function.method",
    ["@lsp.type.variable"] = "@variable",
    ["@lsp.type.property"] = "@property",
    ["@lsp.type.parameter"] = "@parameter",
    ["@lsp.type.keyword"] = "@keyword",
    ["@lsp.type.comment"] = "@comment",
    ["@lsp.type.string"] = "@string",
    ["@lsp.type.number"] = "@number",
    ["@lsp.type.operator"] = "@operator",
    ["@lsp.type.namespace"] = "@namespace",
    ["@lsp.type.macro"] = "@constant.macro",
    ["@lsp.type.decorator"] = "@attribute",
  }

  ---------------------------------------------------------------
  -- 常用插件
  ---------------------------------------------------------------
  local plugins = {
    -- snacks dashboard
    SnacksDashboardHeader = { fg = ui_emblem, bold = true },
    SnacksDashboardIcon = { fg = p.purple },
    SnacksDashboardKey = { fg = ui_primary, bold = true },
    SnacksDashboardDesc = { fg = p.fg },
    SnacksDashboardDir = { fg = p.muted },
    SnacksDashboardFile = { fg = p.fg },
    SnacksDashboardFooter = { fg = p.muted, italic = true },
    SnacksDashboardTitle = { fg = ui_primary, bold = true },
    SnacksDashboardSpecial = { fg = ui_primary },
    SnacksDashboardNormal = { fg = p.fg, bg = bg },
    SnacksDashboardTerminal = { fg = p.fg, bg = bg },
    SnacksDashboardSel = { fg = ui_primary, bg = p.dousha },
    SnacksDim = { fg = p.muted2 },

    -- snacks picker / explorer 窗口壳（搜索框置于顶部使用 surface2，列表用 bg_alt，文件夹整行用 surface 与文件区分背景）
    SnacksPicker = { fg = p.fg, bg = sb_bg },
    SnacksPickerBox = { fg = p.fg, bg = dir_bg },
    SnacksPickerBorder = { fg = p.border, bg = dir_bg },
    SnacksPickerTitle = { fg = ui_primary, bg = dir_bg, bold = true },
    SnacksPickerInput = { fg = p.fg, bg = input_bg },
    SnacksPickerInputBorder = { fg = p.border, bg = input_bg },
    SnacksPickerInputTitle = { fg = ui_primary, bg = input_bg, bold = true },
    SnacksPickerInputSearch = { fg = ui_secondary, bg = input_bg, bold = true },
    SnacksPickerTotals = { fg = p.muted, bg = input_bg },
    SnacksPickerSpinner = { fg = ui_primary, bg = input_bg },
    SnacksPickerList = { fg = p.fg, bg = sb_bg },
    SnacksPickerListBorder = { fg = p.border, bg = sb_bg },
    SnacksPickerListTitle = { fg = ui_primary, bg = sb_bg, bold = true },
    SnacksPickerListCursorLine = { bg = p.dousha },
    SnacksPickerPreview = { fg = p.fg, bg = bg },
    SnacksPickerPreviewBorder = { fg = p.border, bg = bg },
    SnacksPickerPreviewTitle = { fg = ui_primary, bg = bg, bold = true },
    SnacksPickerTree = { fg = p.border },
    SnacksPickerMatch = { fg = ui_secondary, bold = true },
    SnacksPickerDirectory = { fg = ui_secondary, bold = true },
    SnacksPickerDir = { fg = p.muted },
    SnacksPickerFile = { fg = p.fg },
    SnacksPickerIcon = { fg = ui_primary },
    SnacksPickerIconDirectory = { fg = ui_primary },
    SnacksPickerPrompt = { fg = ui_primary, bg = input_bg, bold = true },
    SnacksPickerSearch = { fg = p.bg, bg = p.amber },
    SnacksPickerPathHidden = { fg = p.muted2 },
    SnacksPickerPathIgnored = { fg = p.muted2 },
    SnacksPickerGitStatusAdded = { fg = p.green },
    SnacksPickerGitStatusModified = { fg = p.amber },
    SnacksPickerGitStatusUntracked = { fg = p.cyan },
    SnacksPickerGitStatusDeleted = { fg = p.red },
    SnacksPickerGitStatusRenamed = { fg = p.purple },

    -- snacks notifier（LazyVim 的 vim.notify 走它；nvim-notify 的 Notify* 在这套配置下不生效）
    -- snacks 默认把正文链到 `Normal`（墨底）、边框/标题链到 `Diagnostic*`（石青），
    -- 底色比其它浮窗暗一档，边框色平时几乎不出现，看着和主题不搭。这里按浮窗惯例
    -- 统一：surface 底 + 子主题边框 + 子主题主标题色；只有图标按 level 上语义色（见下方循环）。
    SnacksNotifierMinimal = { fg = p.fg, bg = float_bg },
    SnacksNotifierHistory = { fg = p.fg, bg = float_bg },
    SnacksNotifierHistoryTitle = { fg = ui_primary, bold = true },
    SnacksNotifierHistoryDateTime = { fg = p.muted },

    -- which-key（纯净墨底 + 清亮线框 + 泥金分组点睛，彻底消除四边外溢阴影）
    WhichKey = { fg = ui_primary, bg = float_bg, bold = true },
    WhichKeyNormal = { fg = p.fg, bg = float_bg },
    WhichKeyGroup = { fg = syn_constant, bg = float_bg },
    WhichKeyDesc = { fg = p.fg, bg = float_bg },
    WhichKeySeparator = { fg = p.muted, bg = float_bg },
    WhichKeyFloat = { fg = p.fg, bg = float_bg },
    WhichKeyBorder = { fg = float_border_fg, bg = float_bg },
    WhichKeyValue = { fg = p.muted, bg = float_bg },
    WhichKeyTitle = { fg = ui_primary, bg = float_bg, bold = true },
    WhichKeyFooter = { fg = p.muted, bg = float_bg },
    WhichKeyIcon = { bg = float_bg },

    -- lazy.nvim
    LazyNormal = { fg = p.fg, bg = bg },
    LazyButton = { fg = p.fg, bg = p.surface },
    LazyButtonActive = { fg = ui_primary, bg = p.surface2, bold = true },
    LazyH1 = { fg = ui_secondary, bg = p.surface2, bold = true },
    LazyH2 = { fg = ui_secondary, bold = true },
    LazySpecial = { fg = p.green_bright },
    LazyCommit = { fg = ui_primary },
    LazyDimmed = { fg = p.muted },
    LazyProp = { fg = p.rose },
    LazyNoCond = { fg = p.purple },
    LazyProgressDone = { fg = ui_primary, bold = true },
    LazyProgressTodo = { fg = p.muted2 },
    LazyUrl = { fg = p.blue, underline = true },
    LazyLocal = { fg = p.amber },

    -- bufferline（Chrome 式满涂色块标签条：凹槽底色 gutter -> 非活动卡 bg_alt -> 可见卡 surface -> 活动卡满涂 dousha 色块）
    BufferLineFill = { bg = tab_fill_bg },
    BufferLineBackground = { fg = p.muted, bg = sb_bg },
    BufferLineBuffer = { fg = p.muted, bg = sb_bg },
    BufferLineBufferVisible = { fg = p.fg, bg = tab_vis_bg },
    BufferLineBufferSelected = { fg = ui_primary, bg = tab_sel_bg, bold = true },
    BufferLineModified = { fg = p.amber, bg = sb_bg },
    BufferLineModifiedSelected = { fg = p.amber, bg = tab_sel_bg },
    BufferLineModifiedVisible = { fg = p.amber, bg = tab_vis_bg },
    BufferLineIndicatorSelected = { fg = ui_primary, bg = tab_sel_bg },
    BufferLineIndicatorVisible = { fg = p.border, bg = tab_vis_bg },
    BufferLineSeparator = { fg = tab_sep_fg, bg = sb_bg },
    BufferLineSeparatorSelected = { fg = tab_sep_fg, bg = tab_sel_bg },
    BufferLineSeparatorVisible = { fg = tab_sep_fg, bg = tab_vis_bg },
    BufferLineCloseButton = { fg = p.muted, bg = sb_bg },
    BufferLineCloseButtonSelected = { fg = p.fg, bg = tab_sel_bg },
    BufferLineCloseButtonVisible = { fg = p.muted, bg = tab_vis_bg },
    BufferLineTab = { fg = p.muted, bg = sb_bg },
    BufferLineTabSelected = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLineTabClose = { fg = p.muted, bg = sb_bg },
    BufferLineTabSeparator = { fg = tab_sep_fg, bg = sb_bg },
    BufferLineTabSeparatorSelected = { fg = tab_sep_fg, bg = ui_primary },
    BufferLinePick = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLinePickSelected = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLinePickVisible = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLineDuplicate = { fg = p.muted, bg = sb_bg, italic = true },
    BufferLineDuplicateSelected = { fg = p.fg_cool, bg = tab_sel_bg, italic = true },
    BufferLineDuplicateVisible = { fg = p.muted, bg = tab_vis_bg, italic = true },
    BufferLineDiagnostic = { fg = p.amber, bg = sb_bg },
    BufferLineDiagnosticSelected = { fg = p.amber, bg = tab_sel_bg, bold = true },
    BufferLineDiagnosticVisible = { fg = p.amber, bg = tab_vis_bg },
    BufferLineError = { fg = p.red, bg = sb_bg },
    BufferLineErrorSelected = { fg = p.red, bg = tab_sel_bg, bold = true },
    BufferLineErrorVisible = { fg = p.red, bg = tab_vis_bg },
    BufferLineErrorDiagnostic = { fg = p.red, bg = sb_bg },
    BufferLineErrorDiagnosticSelected = { fg = p.red, bg = tab_sel_bg, bold = true },
    BufferLineErrorDiagnosticVisible = { fg = p.red, bg = tab_vis_bg },
    BufferLineWarning = { fg = p.amber, bg = sb_bg },
    BufferLineWarningSelected = { fg = p.amber, bg = tab_sel_bg, bold = true },
    BufferLineWarningVisible = { fg = p.amber, bg = tab_vis_bg },
    BufferLineWarningDiagnostic = { fg = p.amber, bg = sb_bg },
    BufferLineWarningDiagnosticSelected = { fg = p.amber, bg = tab_sel_bg, bold = true },
    BufferLineWarningDiagnosticVisible = { fg = p.amber, bg = tab_vis_bg },
    BufferLineInfo = { fg = p.info, bg = sb_bg },
    BufferLineInfoSelected = { fg = p.info, bg = tab_sel_bg, bold = true },
    BufferLineInfoVisible = { fg = p.info, bg = tab_vis_bg },
    BufferLineInfoDiagnostic = { fg = p.info, bg = sb_bg },
    BufferLineInfoDiagnosticSelected = { fg = p.info, bg = tab_sel_bg, bold = true },
    BufferLineInfoDiagnosticVisible = { fg = p.info, bg = tab_vis_bg },
    BufferLineHint = { fg = p.cyan, bg = sb_bg },
    BufferLineHintSelected = { fg = p.cyan, bg = tab_sel_bg, bold = true },
    BufferLineHintVisible = { fg = p.cyan, bg = tab_vis_bg },
    BufferLineHintDiagnostic = { fg = p.cyan, bg = sb_bg },
    BufferLineHintDiagnosticSelected = { fg = p.cyan, bg = tab_sel_bg, bold = true },
    BufferLineHintDiagnosticVisible = { fg = p.cyan, bg = tab_vis_bg },
    BufferLineNumbers = { fg = p.muted, bg = sb_bg },
    BufferLineNumbersSelected = { fg = ui_primary, bg = tab_sel_bg, bold = true },
    BufferLineNumbersVisible = { fg = p.muted, bg = tab_vis_bg },
    BufferLineOffsetSeparator = { fg = p.border, bg = bg },
    BufferLineOffsetTitle = { fg = ui_secondary, bg = dir_bg, bold = true },
    BufferLineTruncMarker = { fg = p.muted, bg = tab_fill_bg },

    -- gitsigns
    GitSignsAdd = { fg = p.green },
    GitSignsChange = { fg = p.gold },
    GitSignsDelete = { fg = p.red },
    GitSignsTopdelete = { fg = p.red },
    GitSignsChangedelete = { fg = p.amber },
    GitSignsUntracked = { fg = p.muted },
    GitSignsAddNr = { fg = p.green },
    GitSignsChangeNr = { fg = p.gold },
    GitSignsDeleteNr = { fg = p.red },
    GitSignsAddLn = { bg = p.diff_add },
    GitSignsChangeLn = { bg = p.diff_change },
    GitSignsDeleteLn = { bg = p.diff_delete },

    -- trouble（侧栏/底部面板使用 bg_alt 区分代码主画布）
    TroubleNormal = { fg = p.fg, bg = sb_bg },
    TroubleNormalNC = { fg = p.fg, bg = sb_nc_bg },
    TroubleText = { fg = p.fg },
    TroubleCount = { fg = ui_primary, bg = p.dousha },
    TroubleIndent = { fg = p.muted2 },
    TroubleFile = { fg = p.fg, bold = true },
    TroubleSource = { fg = p.muted },
    TroubleCode = { fg = p.muted },
    TroubleFoldIcon = { fg = p.purple },
    TroubleIconError = { fg = p.red },
    TroubleIconWarning = { fg = p.amber },
    TroubleIconInformation = { fg = p.info },
    TroubleIconHint = { fg = p.cyan },
    TroubleIconFile = { fg = p.blue },
    TroubleIconModule = { fg = p.gold },
    TroubleIconNamespace = { fg = p.gold },
    TroubleIconFunction = { fg = p.gold },
    TroubleIconMethod = { fg = p.gold },
    TroubleIconVariable = { fg = p.fg },
    TroubleIconConstant = { fg = p.amber },
    TroubleIconClass = { fg = p.blue },
    TroubleIconStruct = { fg = p.blue },
    TroubleIconInterface = { fg = p.blue },
    TroubleIconEnum = { fg = p.blue },

    -- ibl (indent-blankline)：indent 用暗边框色、scope 跟随子主题
    IblIndent = { fg = p.border_dim },
    IblScope = { fg = ui_scope },
    IblWhitespace = { fg = p.muted2 },

    -- noice（统一纯净浮窗底色 + 清亮线框，四边零外溢阴影）
    NoiceCmdline = { fg = p.fg, bg = float_bg },
    NoiceCmdlineIcon = { fg = ui_primary, bg = float_bg },
    NoiceCmdlineIconSearch = { fg = p.amber, bg = float_bg },
    NoiceCmdlineIconLua = { fg = p.blue, bg = float_bg },
    NoiceCmdlineIconFilter = { fg = p.amber, bg = float_bg },
    NoiceCmdlineIconHelp = { fg = p.cyan, bg = float_bg },
    NoiceCmdlinePopup = { fg = p.fg, bg = float_bg },
    NoiceCmdlinePopupBorder = { fg = float_border_fg, bg = float_bg },
    NoiceCmdlinePopupBorderSearch = { fg = p.amber, bg = float_bg },
    NoiceCmdlinePopupTitle = { fg = ui_primary, bg = float_bg, bold = true },
    NoiceConfirm = { fg = p.fg, bg = float_bg },
    NoiceConfirmBorder = { fg = float_border_fg, bg = float_bg },
    NoicePopup = { fg = p.fg, bg = float_bg },
    NoicePopupBorder = { fg = float_border_fg, bg = float_bg },
    NoicePopupmenu = { fg = p.fg, bg = float_bg },
    NoicePopupmenuBorder = { fg = float_border_fg, bg = float_bg },
    NoicePopupmenuSelected = { fg = p.fg, bg = p.dousha, bold = true },
    NoicePopupmenuMatch = { fg = ui_secondary, bg = float_bg, bold = true },
    NoiceMini = { fg = p.muted, bg = p.bg_alt },
    NoiceFormatProgressDone = { fg = ui_primary, bg = p.bg_alt },
    NoiceFormatProgressTodo = { fg = p.muted2, bg = p.bg_alt },

    -- lazygit.nvim / snacks.lazygit
    LazyGitFloat = { fg = p.fg, bg = float_bg },
    LazyGitBorder = { fg = float_border_fg, bg = float_bg },

    -- snacks input（居中悬浮输入框，纯净浮窗底色 + 清亮线框）
    SnacksInputNormal = { fg = p.fg, bg = float_bg },
    SnacksInputBorder = { fg = float_border_fg, bg = float_bg },
    SnacksInputTitle = { fg = ui_primary, bg = float_bg, bold = true },
    SnacksInputIcon = { fg = ui_primary, bg = float_bg, bold = true },
    SnacksInputPrompt = { fg = ui_primary, bg = float_bg, bold = true },

    -- agent-powers.nvim 角色编排浮窗
    AgentPowersCompBorderActive = { fg = ui_primary, bg = float_bg },
    AgentPowersCompBorderDim = { fg = float_border_fg, bg = float_bg },
    AgentPowersCompTitleActive = { fg = ui_primary, bg = float_bg, bold = true },
    AgentPowersCompTitleDim = { fg = p.muted, bg = float_bg },
    AgentPowersCompSelected = { fg = ui_primary, bold = true },
    AgentPowersCompMuted = { fg = p.muted },
    AgentPowersCompFooter = { fg = p.muted, bg = p.bg_alt },
    AgentPowersCompFooterKey = { fg = ui_primary, bg = p.bg_alt, bold = true },
    AgentPowersCompReady = { fg = p.green_bright, bold = true },
    AgentPowersCompWarn = { fg = p.amber, bold = true },

    -- nvim-notify
    NotifyERRORBorder = { fg = p.red },
    NotifyWARNBorder = { fg = p.amber },
    NotifyINFOBorder = { fg = p.info },
    NotifyDEBUGBorder = { fg = p.muted },
    NotifyTRACEBorder = { fg = p.purple },
    NotifyERRORIcon = { fg = p.red },
    NotifyWARNIcon = { fg = p.amber },
    NotifyINFOIcon = { fg = p.info },
    NotifyDEBUGIcon = { fg = p.muted },
    NotifyTRACEIcon = { fg = p.purple },
    NotifyERRORTitle = { fg = p.red, bold = true },
    NotifyWARNTitle = { fg = p.amber, bold = true },
    NotifyINFOTitle = { fg = p.info, bold = true },
    NotifyDEBUGTitle = { fg = p.muted, bold = true },
    NotifyTRACETitle = { fg = p.purple, bold = true },
    NotifyERRORBody = { fg = p.fg },
    NotifyWARNBody = { fg = p.fg },
    NotifyINFOBody = { fg = p.fg },
    NotifyDEBUGBody = { fg = p.fg },
    NotifyTRACEBody = { fg = p.fg },

    -- blink.cmp（补全）
    BlinkCmpMenu = { fg = p.fg, bg = p.surface },
    BlinkCmpMenuBorder = { fg = p.border, bg = p.surface },
    BlinkCmpMenuSelection = { fg = p.fg, bg = p.dousha, bold = true },
    BlinkCmpDocWindow = { fg = p.fg, bg = p.surface },
    BlinkCmpDocWindowBorder = { fg = p.border, bg = p.surface },
    BlinkCmpDoc = { fg = p.fg, bg = p.surface },
    BlinkCmpSignature = { fg = p.fg, bg = p.surface },
    BlinkCmpSignatureBorder = { fg = p.border, bg = p.surface },
    BlinkCmpSignatureActiveParameter = { fg = ui_primary, bg = p.dousha, bold = true },
    BlinkCmpGhostText = { fg = p.muted2, italic = true },
    BlinkCmpLabel = { fg = p.muted },
    BlinkCmpLabelDescription = { fg = p.muted2 },
    BlinkCmpLabelMatch = { fg = ui_secondary, bold = true },
    BlinkCmpKind = { fg = ui_primary },
    BlinkCmpKindBuiltin = { fg = p.gold_soft },
    BlinkCmpKindClass = { fg = p.blue },
    BlinkCmpKindColor = { fg = p.rose },
    BlinkCmpKindConstant = { fg = p.amber },
    BlinkCmpKindEnum = { fg = p.blue },
    BlinkCmpKindEnumMember = { fg = p.amber },
    BlinkCmpKindEvent = { fg = p.purple },
    BlinkCmpKindField = { fg = p.fg },
    BlinkCmpKindFile = { fg = p.blue },
    BlinkCmpKindFolder = { fg = p.blue },
    BlinkCmpKindFunction = { fg = p.gold },
    BlinkCmpKindInterface = { fg = p.blue },
    BlinkCmpKindKeyword = { fg = p.purple },
    BlinkCmpKindMethod = { fg = p.gold },
    BlinkCmpKindModule = { fg = p.blue },
    BlinkCmpKindNamespace = { fg = p.blue },
    BlinkCmpKindProperty = { fg = p.fg },
    BlinkCmpKindSnippet = { fg = p.cyan },
    BlinkCmpKindText = { fg = p.fg },
    BlinkCmpKindUnit = { fg = p.amber },
    BlinkCmpKindValue = { fg = p.amber },
    BlinkCmpKindVariable = { fg = p.fg },

    -- snacks explorer 侧栏扩展组（主画布外侧栏底色与文件夹整行底色）
    SnacksExplorerNormal = { fg = p.fg, bg = sb_bg },
    SnacksExplorerDirLine = { bg = dir_bg },

    -- telescope / fzf-lua
    TelescopeNormal = { fg = p.fg, bg = bg },
    TelescopeBorder = { fg = p.border, bg = bg },
    TelescopeTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    TelescopePromptNormal = { fg = p.fg, bg = p.bg_alt },
    TelescopePromptBorder = { fg = p.border, bg = p.bg_alt },
    TelescopePromptPrefix = { fg = ui_primary, bg = p.bg_alt },
    TelescopePromptTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    TelescopeResultsNormal = { fg = p.fg, bg = bg },
    TelescopeResultsBorder = { fg = p.border, bg = bg },
    TelescopeResultsTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    TelescopePreviewNormal = { fg = p.fg, bg = bg },
    TelescopePreviewBorder = { fg = p.border, bg = bg },
    TelescopePreviewTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    TelescopeSelection = { fg = p.fg, bg = p.dousha, bold = true },
    TelescopeSelectionCaret = { fg = ui_primary, bg = p.dousha },
    TelescopeMatching = { fg = ui_secondary, bold = true },
    TelescopeMultiSelection = { fg = ui_primary },
    TelescopeMultiIcon = { fg = p.blue },

    FzfLuaNormal = { fg = p.fg, bg = bg },
    FzfLuaBorder = { fg = p.border, bg = bg },
    FzfLuaTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    FzfLuaCursor = { fg = ui_primary, bold = true },
    FzfLuaCursorLine = { bg = p.dousha },
    FzfLuaCursorLineNr = { fg = ui_primary, bg = p.dousha },
    FzfLuaSearch = { fg = p.bg, bg = p.amber },
    FzfLuaHeaderBind = { fg = ui_primary },
    FzfLuaHeaderText = { fg = p.muted },
    FzfLuaPathColNr = { fg = p.muted },
    FzfLuaFilesFileName = { fg = p.fg },
    FzfLuaBufName = { fg = p.fg },
    FzfLuaBufNr = { fg = p.amber },
    FzfLuaPreviewNormal = { fg = p.fg, bg = p.bg_alt },
    FzfLuaPreviewBorder = { fg = p.border, bg = p.bg_alt },
    FzfLuaScrollBorderEmpty = { fg = p.border },
    FzfLuaScrollBorderFull = { fg = ui_primary },

    -- neo-tree / nvim-tree（侧栏使用 bg_alt 与代码区拉开背景层级，缩进线用结构边框色保证清晰）
    NeoTreeNormal = { fg = p.fg, bg = sb_bg },
    NeoTreeNormalNC = { fg = p.muted, bg = sb_nc_bg },
    NeoTreeEndOfBuffer = { fg = p.bg_alt, bg = sb_bg },
    NeoTreeFloatBorder = { fg = p.border, bg = p.surface },
    NeoTreeFloatTitle = { fg = ui_primary, bg = p.surface, bold = true },
    NeoTreeDirectoryName = { fg = p.blue, bg = dir_bg, bold = true },
    NeoTreeDirectoryIcon = { fg = ui_primary, bg = dir_bg },
    NeoTreeFileName = { fg = p.fg },
    NeoTreeFileIcon = { fg = ui_primary },
    NeoTreeFileNameOpened = { fg = ui_primary },
    NeoTreeIndentMarker = { fg = p.border },
    NeoTreeRootName = { fg = ui_primary, bold = true },
    NeoTreeGitAdded = { fg = p.green },
    NeoTreeGitModified = { fg = p.amber },
    NeoTreeGitDeleted = { fg = p.red },
    NeoTreeGitUntracked = { fg = p.cyan },
    NeoTreeSuccess = { fg = p.green },
    NeoTreeWarning = { fg = p.amber },
    NeoTreeError = { fg = p.red },
    NeoTreeInfo = { fg = p.info },
    NeoTreeCursorLine = { bg = p.dousha },

    NvimTreeNormal = { fg = p.fg, bg = sb_bg },
    NvimTreeNormalNC = { fg = p.muted, bg = sb_nc_bg },
    NvimTreeEndOfBuffer = { fg = p.bg_alt, bg = sb_bg },
    NvimTreeSignColumn = { bg = sb_bg },
    NvimTreeWinSeparator = { fg = p.border, bg = sb_bg },
    NvimTreeRootFolder = { fg = ui_primary, bold = true },
    NvimTreeFolderName = { fg = p.blue, bg = dir_bg },
    NvimTreeFolderIcon = { fg = ui_primary, bg = dir_bg },
    NvimTreeOpenedFolderName = { fg = ui_primary, bg = dir_bg, bold = true },
    NvimTreeEmptyFolderName = { fg = p.muted, bg = dir_bg },
    NvimTreeFileName = { fg = p.fg, bg = sb_bg },
    NvimTreeExecFile = { fg = p.green_bright, bold = true },
    NvimTreeSpecialFile = { fg = ui_primary },
    NvimTreeSymlink = { fg = p.cyan, italic = true },
    NvimTreeIndentMarker = { fg = p.border },
    NvimTreeLiveFilterPrefix = { fg = ui_primary, bg = p.surface, bold = true },
    NvimTreeLiveFilterValue = { fg = p.fg, bg = p.surface, bold = true },
    NvimTreeGitDirty = { fg = p.amber },
    NvimTreeGitStaged = { fg = p.green },
    NvimTreeGitDeleted = { fg = p.red },
    NvimTreeGitMerged = { fg = p.purple },
    NvimTreeGitNew = { fg = p.cyan },
    NvimTreeCursorLine = { bg = p.dousha },

    -- nvim-cmp（仍有人用；blink 已覆盖）
    CmpItemMenu = { fg = p.muted },
    CmpItemKind = { fg = ui_primary },
    CmpItemAbbr = { fg = p.fg },
    CmpItemAbbrMatch = { fg = ui_secondary, bold = true },
    CmpItemAbbrMatchFuzzy = { fg = ui_secondary },
    CmpItemKindDefault = { fg = ui_secondary },
    CmpItemKindClass = { fg = p.blue },
    CmpItemKindFunction = { fg = p.gold },
    CmpItemKindKeyword = { fg = p.purple },
    CmpItemKindVariable = { fg = p.fg },
    CmpItemKindField = { fg = p.fg },
    CmpItemKindProperty = { fg = p.fg },
    CmpItemKindMethod = { fg = p.gold },
    CmpItemKindModule = { fg = p.blue },
    CmpItemKindSnippet = { fg = p.cyan },
    CmpItemKindEnum = { fg = p.blue },
    CmpItemKindConstant = { fg = p.amber },
    CmpItemKindInterface = { fg = p.blue },
    CmpItemKindReference = { fg = p.fg_cool },
    CmpItemKindValue = { fg = p.amber },
    CmpItemKindText = { fg = p.fg },
    CmpItemKindColor = { fg = p.rose },
    CmpItemKindFile = { fg = p.blue },
    CmpItemKindFolder = { fg = p.blue },
    CmpItemKindOperator = { fg = p.rose },
    CmpItemKindEvent = { fg = p.purple },
    CmpItemKindType = { fg = p.blue },
    CmpItemKindParameter = { fg = p.fg },
    CmpItemKindStruct = { fg = p.blue },

    -- treesitter-context / render-markdown
    TreesitterContext = { fg = p.fg, bg = p.bg_alt },
    TreesitterContextLineNumber = { fg = p.muted2, bg = p.bg_alt },
    TreesitterContextBottom = { underline = true, sp = p.border },
    RenderMarkdownH1 = { fg = ui_heading1, bold = true },
    RenderMarkdownH2 = { fg = ui_primary, bold = true },
    RenderMarkdownH3 = { fg = syn_string, bold = true },
    RenderMarkdownH4 = { fg = syn_type, bold = true },
    RenderMarkdownH5 = { fg = syn_keyword, bold = true },
    RenderMarkdownH6 = { fg = p.muted, bold = true },
    RenderMarkdownH1Bg = { fg = ui_heading1, bg = md_h1_bg, bold = true },
    RenderMarkdownH2Bg = { fg = ui_primary, bg = md_h2_bg, bold = true },
    RenderMarkdownH3Bg = { fg = syn_string, bg = md_h3_bg, bold = true },
    RenderMarkdownH4Bg = { fg = syn_type, bg = md_h4_bg, bold = true },
    RenderMarkdownH5Bg = { fg = syn_keyword, bg = md_h5_bg, bold = true },
    RenderMarkdownH6Bg = { fg = p.muted, bg = md_h6_bg, bold = true },
    RenderMarkdownCode = { fg = p.fg, bg = p.bg_alt },
    RenderMarkdownCodeBorder = { fg = p.border, bg = p.bg_alt },
    RenderMarkdownCodeInline = { fg = ui_secondary, bg = p.surface },
    RenderMarkdownBold = { fg = ui_secondary, bold = true },
    RenderMarkdownItalic = { italic = true },
    RenderMarkdownLink = { fg = p.blue, underline = true },
    RenderMarkdownUrl = { fg = p.blue_deep },
    RenderMarkdownBullet = { fg = ui_primary },
    RenderMarkdownQuote = { fg = p.muted, italic = true },
    RenderMarkdownTableHead = { fg = ui_primary, bg = p.bg_alt, bold = true },
    RenderMarkdownTableRow = { fg = p.fg },
    RenderMarkdownDash = { fg = p.border },
    RenderMarkdownHeader = { fg = p.muted },
    RenderMarkdownMath = { fg = ui_secondary },
    RenderMarkdownChecked = { fg = p.green_bright },
    RenderMarkdownUnchecked = { fg = p.muted },
    RenderMarkdownTodo = { fg = p.amber },
    RenderMarkdownInfo = { fg = p.info },
    RenderMarkdownSuccess = { fg = p.green_bright },
    RenderMarkdownHint = { fg = p.cyan },
    RenderMarkdownWarn = { fg = p.amber },
    RenderMarkdownError = { fg = p.red },

    -- todo-comments：批注
    TodoBgTODO = { fg = p.bg, bg = ui_emblem, bold = true },
    TodoFgTODO = { fg = ui_emblem },
    TodoSignTODO = { fg = ui_emblem },
    TodoBgFIX = { fg = p.bg, bg = p.red, bold = true },
    TodoFgFIX = { fg = p.red },
    TodoSignFIX = { fg = p.red },
    TodoBgHACK = { fg = p.bg, bg = p.purple, bold = true },
    TodoFgHACK = { fg = p.purple },
    TodoSignHACK = { fg = p.purple },
    TodoBgNOTE = { fg = p.bg, bg = p.info, bold = true },
    TodoFgNOTE = { fg = p.info },
    TodoSignNOTE = { fg = p.info },
    TodoBgWARN = { fg = p.bg, bg = p.amber, bold = true },
    TodoFgWARN = { fg = p.amber },
    TodoSignWARN = { fg = p.amber },
    TodoBgPERF = { fg = p.bg, bg = p.green, bold = true },
    TodoFgPERF = { fg = p.green },
    TodoSignPERF = { fg = p.green },
    TodoBgTEST = { fg = p.bg, bg = p.blue, bold = true },
    TodoFgTEST = { fg = p.blue },
    TodoSignTEST = { fg = p.blue },

    -- 五色（青赤黄白黑）：rainbow-delimiters 与 mini.icons
    RainbowDelimiterGreen = { fg = p.green },
    RainbowDelimiterRed = { fg = p.red_deep },
    RainbowDelimiterYellow = { fg = p.gold },
    RainbowDelimiterBlue = { fg = p.blue },
    RainbowDelimiterViolet = { fg = p.purple },
    RainbowDelimiterOrange = { fg = p.ochre },
    RainbowDelimiterCyan = { fg = p.cyan },
    MiniIconsAzure = { fg = p.blue },
    MiniIconsBlue = { fg = p.blue_deep },
    MiniIconsCyan = { fg = p.cyan },
    MiniIconsGreen = { fg = p.green },
    MiniIconsGrey = { fg = p.muted },
    MiniIconsOrange = { fg = p.ochre },
    MiniIconsPurple = { fg = p.purple },
    MiniIconsRed = { fg = p.red_deep },
    MiniIconsYellow = { fg = p.gold },
  }

  -- bufferline 动态生成的图标组（BufferLineMiniIcons{Color}{,Inactive,Selected}）在 themable=true 下
  -- 若未预定义会回退到 bufferline 按 Normal.bg 推算的纯黑背景，导致色块标签图标处出现黑底缺口；
  -- 这里统一按三种标签态补齐底色，确保图标与满涂标签无缝融合。
  for _, entry in ipairs({
    { "Azure", p.blue },
    { "Blue", p.blue_deep },
    { "Cyan", p.cyan },
    { "Green", p.green },
    { "Grey", p.muted },
    { "Orange", p.ochre },
    { "Purple", p.purple },
    { "Red", p.red_deep },
    { "Yellow", p.gold },
  }) do
    local name, fg = entry[1], entry[2]
    plugins["BufferLineMiniIcons" .. name] = { fg = fg, bg = sb_bg }
    plugins["BufferLineMiniIcons" .. name .. "Inactive"] = { fg = fg, bg = tab_vis_bg }
    plugins["BufferLineMiniIcons" .. name .. "Selected"] = { fg = fg, bg = tab_sel_bg }
  end

  -- 通知正文 / 边框 / 标题 / 底栏按 level 分组：SnacksNotifier{,Border,Title,Footer,Icon} + 级别。
  -- 图标保留语义色（error 夕阳红 / warn 琥珀 / info 石青 / debug·trace 苍），其余统一浮窗色。
  for _, lv in ipairs({
    { "Error", p.red },
    { "Warn", p.amber },
    { "Info", p.info },
    { "Debug", p.muted2 },
    { "Trace", p.muted2 },
  }) do
    local suffix, icon = lv[1], lv[2]
    plugins["SnacksNotifier" .. suffix] = { fg = p.fg, bg = float_bg }
    plugins["SnacksNotifierBorder" .. suffix] = { fg = float_border_fg, bg = float_bg }
    plugins["SnacksNotifierTitle" .. suffix] = { fg = ui_primary, bg = float_bg, bold = true }
    plugins["SnacksNotifierFooter" .. suffix] = { fg = p.muted, bg = float_bg }
    plugins["SnacksNotifierIcon" .. suffix] = { fg = icon, bg = float_bg }
  end

  -- 合并成一张表，跑 on_highlights 钩子后再一次性 set。
  -- 钩子签名：on_highlights(groups, palette)，可直接改 groups[name]。
  local groups = vim.tbl_deep_extend("force", base, syntax, diag, links, plugins)
  if type(opts.on_highlights) == "function" then
    local ok, err = pcall(opts.on_highlights, groups, p)
    if not ok then
      vim.notify("loong: on_highlights 出错: " .. tostring(err), vim.log.levels.ERROR)
    end
  end
  set(groups)
end

--- 时辰换色时只更新光标高亮（其余组不动）。
---@param palette table
function M.set_accent(palette)
  vim.api.nvim_set_hl(0, "Cursor", { fg = palette.bg, bg = palette.accent })
end

return M
