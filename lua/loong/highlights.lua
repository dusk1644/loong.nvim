-- loong.nvim 高亮组
-- 结构：base（编辑器/语法/诊断） + links（treesitter / LSP） + plugins（常用插件）
local base_palette = require("loong.palette")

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
  -- 子主题 UI 角色（若调用方传入精简自定义色板则安全回退到基础语义色）
  local ui_primary = p.ui_primary or p.gold
  local ui_secondary = p.ui_secondary or p.gold_soft
  local ui_emblem = p.ui_emblem or p.red_bright
  local ui_heading1 = p.ui_heading1 or p.red_deep
  local ui_scope = p.ui_scope or p.cyan

  local bg = opts.transparent and "NONE" or p.bg
  -- transparent 模式下非活动窗也保持透明，避免分屏出现一半透明一半实底。
  local nc_bg = (not opts.transparent and opts.dim_inactive) and p.gutter or bg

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

  -- 关键字用绛紫，把红让给 Error / 点睛
  local keyword = { fg = p.purple }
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
    NormalFloat = { fg = p.fg, bg = p.surface },
    FloatBorder = { fg = p.border, bg = p.surface },
    FloatTitle = { fg = ui_primary, bg = p.surface, bold = true },
    FloatFooter = { fg = p.muted, bg = p.surface },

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
    TabLineFill = { bg = p.bg_alt },
    TabLineSel = { fg = ui_primary, bg = p.surface, bold = true },

    Pmenu = { fg = p.fg, bg = p.surface },
    PmenuShadow = { bg = p.gutter },
    FloatShadow = { bg = p.gutter },
    NormalSB = { bg = p.bg_alt },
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
    Directory = { fg = p.blue },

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
    Constant = { fg = p.amber },
    String = { fg = p.green },
    Character = { fg = p.green },
    Number = { fg = p.amber },
    Boolean = { fg = p.amber },
    Float = { fg = p.amber },
    Identifier = { fg = p.fg, bold = variable_style or nil, italic = variable_italic or nil },
    Function = { fg = p.gold, bold = function_style or nil, italic = function_italic or nil },
    Statement = { fg = p.purple },
    Conditional = { fg = p.purple },
    Repeat = { fg = p.purple },
    Label = { fg = p.purple },
    Operator = { fg = p.rose },
    Keyword = keyword,
    Exception = { fg = p.purple },
    PreProc = { fg = p.purple },
    Include = { fg = p.purple },
    Define = { fg = p.purple },
    Macro = { fg = p.purple },
    PreCondit = { fg = p.purple },
    Type = { fg = p.blue },
    StorageClass = { fg = p.blue },
    Structure = { fg = p.blue },
    Typedef = { fg = p.blue },
    Special = { fg = p.gold_soft },
    SpecialChar = { fg = p.rose },
    Tag = { fg = p.blue },
    Delimiter = { fg = p.fg_cool },
    SpecialComment = comment,
    Debug = { fg = p.ochre },
    Underlined = { fg = p.blue, underline = true },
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
    -- 六色标题梯度：h1/h2 跟随子主题，h3 竹青 → h4 群青 → h5 绛紫 → h6 苍
    ["@markup.heading"] = { fg = ui_primary, bold = true },
    ["@markup.heading.1"] = { fg = ui_heading1, bold = true },
    ["@markup.heading.2"] = { fg = ui_primary, bold = true },
    ["@markup.heading.3"] = { fg = p.green, bold = true },
    ["@markup.heading.4"] = { fg = p.blue, bold = true },
    ["@markup.heading.5"] = { fg = p.purple, bold = true },
    ["@markup.heading.6"] = { fg = p.muted, bold = true },
    ["@markup.quote"] = { fg = p.muted, italic = true },
    ["@markup.math"] = { fg = ui_secondary },
    ["@markup.link"] = { fg = p.blue, underline = true },
    ["@markup.link.label"] = { fg = ui_secondary },
    ["@markup.link.url"] = { fg = p.blue_deep, underline = true },
    ["@markup.raw"] = { fg = ui_secondary },
    ["@markup.raw.block"] = { fg = p.fg },
    ["@markup.list"] = { fg = ui_primary },
    ["@markup.list.checked"] = { fg = p.green_bright },
    ["@markup.list.unchecked"] = { fg = p.muted },
    ["@markup.environment"] = { fg = p.purple },
    ["@markup.environment.name"] = { fg = p.blue },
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

    -- snacks picker 的窗口壳（主画布随 transparent，弹层保持 surface）
    SnacksPicker = { fg = p.fg, bg = bg },
    SnacksPickerBox = { fg = p.fg, bg = p.surface },
    SnacksPickerBorder = { fg = p.border, bg = p.surface },
    SnacksPickerTitle = { fg = ui_primary, bg = p.surface, bold = true },
    SnacksPickerInput = { fg = p.fg, bg = p.bg_alt },
    SnacksPickerInputBorder = { fg = p.border, bg = p.bg_alt },
    SnacksPickerListCursorLine = { bg = p.dousha },
    SnacksPickerMatch = { fg = ui_secondary, bold = true },
    SnacksPickerDir = { fg = p.muted },
    SnacksPickerFile = { fg = p.fg },
    SnacksPickerIcon = { fg = ui_primary },
    SnacksPickerPrompt = { fg = ui_primary },
    SnacksPickerSearch = { fg = p.bg, bg = p.amber },

    -- snacks notifier（LazyVim 的 vim.notify 走它；nvim-notify 的 Notify* 在这套配置下不生效）
    -- snacks 默认把正文链到 `Normal`（墨底）、边框/标题链到 `Diagnostic*`（石青），
    -- 底色比其它浮窗暗一档，边框色平时几乎不出现，看着和主题不搭。这里按浮窗惯例
    -- 统一：surface 底 + 子主题边框 + 子主题主标题色；只有图标按 level 上语义色（见下方循环）。
    SnacksNotifierMinimal = { fg = p.fg, bg = p.surface },
    SnacksNotifierHistory = { fg = p.fg, bg = p.surface },
    SnacksNotifierHistoryTitle = { fg = ui_primary, bold = true },
    SnacksNotifierHistoryDateTime = { fg = p.muted },

    -- which-key
    WhichKey = { fg = ui_primary },
    WhichKeyGroup = { fg = p.purple },
    WhichKeyDesc = { fg = p.fg },
    WhichKeySeparator = { fg = p.muted2 },
    WhichKeyFloat = { bg = p.surface },
    WhichKeyBorder = { fg = p.border, bg = p.surface },
    WhichKeyValue = { fg = p.muted },
    WhichKeyTitle = { fg = ui_primary, bg = p.surface, bold = true },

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

    -- bufferline
    BufferLineFill = { bg = p.bg_alt },
    BufferLineBackground = { fg = p.muted, bg = p.bg_alt },
    BufferLineBuffer = { fg = p.muted, bg = p.bg_alt },
    BufferLineBufferVisible = { fg = p.fg, bg = p.surface },
    BufferLineBufferSelected = { fg = ui_primary, bg = p.bg, bold = true },
    BufferLineModified = { fg = p.amber, bg = p.bg_alt },
    BufferLineModifiedSelected = { fg = p.amber, bg = p.bg },
    BufferLineModifiedVisible = { fg = p.amber, bg = p.surface },
    BufferLineIndicatorSelected = { fg = ui_primary, bg = p.bg },
    BufferLineIndicatorVisible = { fg = p.border, bg = p.surface },
    BufferLineSeparator = { fg = p.bg_alt, bg = p.bg_alt },
    BufferLineSeparatorSelected = { fg = p.bg, bg = p.bg },
    BufferLineSeparatorVisible = { fg = p.surface, bg = p.surface },
    BufferLineCloseButton = { fg = p.muted, bg = p.bg_alt },
    BufferLineCloseButtonSelected = { fg = p.fg, bg = p.bg },
    BufferLineCloseButtonVisible = { fg = p.muted, bg = p.surface },
    BufferLineTab = { fg = p.muted, bg = p.bg_alt },
    BufferLineTabSelected = { fg = ui_primary, bg = p.surface },
    BufferLineTabClose = { fg = p.muted, bg = p.bg_alt },
    BufferLineTabSeparator = { fg = p.bg_alt, bg = p.bg_alt },
    BufferLinePick = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLinePickSelected = { fg = p.bg, bg = ui_primary, bold = true },
    BufferLineDuplicate = { fg = p.muted, italic = true },
    BufferLineDuplicateSelected = { fg = p.muted, italic = true },
    BufferLineDiagnostic = { fg = p.amber },
    BufferLineDiagnosticSelected = { fg = p.amber, bold = true },
    BufferLineError = { fg = p.red },
    BufferLineErrorSelected = { fg = p.red, bold = true },
    BufferLineWarning = { fg = p.amber },
    BufferLineWarningSelected = { fg = p.amber, bold = true },
    BufferLineInfo = { fg = p.info },
    BufferLineInfoSelected = { fg = p.info, bold = true },
    BufferLineHint = { fg = p.cyan },
    BufferLineHintSelected = { fg = p.cyan, bold = true },
    BufferLineOffsetSeparator = { fg = p.border, bg = p.bg_alt },
    BufferLineTruncMarker = { fg = p.muted, bg = p.bg_alt },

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

    -- trouble
    TroubleNormal = { fg = p.fg, bg = bg },
    TroubleNormalNC = { fg = p.fg, bg = nc_bg },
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

    -- noice
    NoiceCmdline = { fg = p.fg, bg = p.surface },
    NoiceCmdlineIcon = { fg = ui_primary },
    NoiceCmdlineIconSearch = { fg = ui_primary },
    NoiceCmdlinePopup = { fg = p.fg, bg = p.surface },
    NoiceCmdlinePopupBorder = { fg = p.border, bg = p.surface },
    NoiceCmdlinePopupTitle = { fg = ui_primary, bg = p.surface, bold = true },
    NoiceConfirm = { fg = p.fg, bg = p.surface },
    NoiceConfirmBorder = { fg = p.border, bg = p.surface },
    NoicePopup = { fg = p.fg, bg = p.surface },
    NoicePopupBorder = { fg = p.border, bg = p.surface },
    NoicePopupmenu = { fg = p.fg, bg = p.surface },
    NoicePopupmenuBorder = { fg = p.border, bg = p.surface },
    NoicePopupmenuMatch = { fg = ui_secondary, bold = true },
    NoiceMini = { fg = p.muted, bg = p.bg_alt },
    NoiceFormatProgressDone = { fg = ui_primary, bg = p.bg_alt },
    NoiceFormatProgressTodo = { fg = p.muted2, bg = p.bg_alt },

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

    -- snacks explorer（文件树，主画布随 transparent）
    SnacksExplorerNormal = { fg = p.fg, bg = bg },
    SnacksExplorerWin = { fg = p.fg, bg = bg },
    SnacksExplorerBorder = { fg = p.border, bg = bg },
    SnacksExplorerTitle = { fg = ui_primary, bg = bg, bold = true },
    SnacksExplorerSlashes = { fg = p.muted2 },
    SnacksExplorerHidden = { fg = p.muted2 },
    SnacksExplorerIndent = { fg = p.muted2 },
    SnacksExplorerGuide = { fg = p.muted2 },
    SnacksExplorerOpen = { fg = ui_primary },
    SnacksExplorerClose = { fg = p.muted },
    SnacksExplorerFile = { fg = p.fg },
    SnacksExplorerDir = { fg = p.blue, bold = true },
    SnacksExplorerDirOpen = { fg = p.blue, bold = true },
    SnacksExplorerGitAdded = { fg = p.green },
    SnacksExplorerGitUntracked = { fg = p.cyan },
    SnacksExplorerGitModified = { fg = p.amber },
    SnacksExplorerGitDeleted = { fg = p.red },
    SnacksExplorerGitRenamed = { fg = p.purple },
    SnacksExplorerDiagnosticError = { fg = p.red },
    SnacksExplorerDiagnosticWarn = { fg = p.amber },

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

    -- neo-tree / nvim-tree
    NeoTreeNormal = { fg = p.fg, bg = bg },
    NeoTreeNormalNC = { fg = p.muted, bg = nc_bg },
    NeoTreeFloatBorder = { fg = p.border, bg = bg },
    NeoTreeFloatTitle = { fg = ui_primary, bg = p.bg_alt, bold = true },
    NeoTreeDirectoryName = { fg = p.blue, bold = true },
    NeoTreeDirectoryIcon = { fg = ui_primary },
    NeoTreeFileName = { fg = p.fg },
    NeoTreeFileIcon = { fg = ui_primary },
    NeoTreeFileNameOpened = { fg = ui_primary },
    NeoTreeIndentMarker = { fg = p.muted2 },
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

    NvimTreeNormal = { fg = p.fg, bg = bg },
    NvimTreeNormalNC = { fg = p.muted, bg = nc_bg },
    NvimTreeRootFolder = { fg = ui_primary, bold = true },
    NvimTreeFolderName = { fg = p.blue },
    NvimTreeFolderIcon = { fg = ui_primary },
    NvimTreeOpenedFolderName = { fg = p.blue, bold = true },
    NvimTreeEmptyFolderName = { fg = p.muted },
    NvimTreeFileName = { fg = p.fg },
    NvimTreeExecFile = { fg = p.green_bright, bold = true },
    NvimTreeSpecialFile = { fg = ui_primary },
    NvimTreeSymlink = { fg = p.cyan, italic = true },
    NvimTreeIndentMarker = { fg = p.muted2 },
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
    RenderMarkdownH3 = { fg = p.green, bold = true },
    RenderMarkdownH4 = { fg = p.blue, bold = true },
    RenderMarkdownH5 = { fg = p.purple, bold = true },
    RenderMarkdownH6 = { fg = p.muted, bold = true },
    RenderMarkdownCode = { fg = p.fg, bg = p.surface },
    RenderMarkdownCodeInline = { fg = ui_secondary },
    RenderMarkdownBold = { fg = ui_secondary, bold = true },
    RenderMarkdownItalic = { italic = true },
    RenderMarkdownLink = { fg = p.blue, underline = true },
    RenderMarkdownUrl = { fg = p.blue_deep },
    RenderMarkdownBullet = { fg = ui_primary },
    RenderMarkdownQuote = { fg = p.muted, italic = true },
    RenderMarkdownTableHead = { fg = ui_primary, bold = true },
    RenderMarkdownTableRow = { fg = p.fg },
    RenderMarkdownDash = { fg = p.border },
    RenderMarkdownHeader = { fg = p.muted },
    RenderMarkdownMath = { fg = ui_secondary },
    RenderMarkdownChecked = { fg = p.green_bright },
    RenderMarkdownUnchecked = { fg = p.muted },
    RenderMarkdownTodo = { fg = p.amber },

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
    plugins["SnacksNotifier" .. suffix] = { fg = p.fg, bg = p.surface }
    plugins["SnacksNotifierBorder" .. suffix] = { fg = p.border, bg = p.surface }
    plugins["SnacksNotifierTitle" .. suffix] = { fg = ui_primary, bg = p.surface, bold = true }
    plugins["SnacksNotifierFooter" .. suffix] = { fg = p.muted, bg = p.surface }
    plugins["SnacksNotifierIcon" .. suffix] = { fg = icon }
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
