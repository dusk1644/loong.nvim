-- loong.nvim 入口：协调配色层（colorscheme）与组件层（components）的三种运行模式。
--   · "theme"       （默认）colorscheme + components 完整整体
--   · "colorscheme" 纯配色，不触碰 UI 组件
--   · "components"  纯组件，不覆盖用户当前 colorscheme
local M = {}

M.palette = require("loong.palette")

local config = require("loong.config")
local colorscheme = require("loong.colorscheme")
local components = require("loong.components")

-- ColorSchemePre 已经清理过、但之后没有一次成功的 load() 把它补回来。
-- `:colorscheme 不存在的名字` 会在发完 ColorSchemePre 后直接报错（E185 等），
-- ColorScheme 不再触发，界面还停在 loong 上却已经被收干净了。
local cleaned = false
-- 防止运行时补发 ColorScheme 时外部回调重入 M.load() 引起死循环。
local emitting_colorscheme = false

local COLORSCHEME_GROUP = "LoongColorscheme"

local function unwatch_colorscheme()
  pcall(vim.api.nvim_del_augroup_by_name, COLORSCHEME_GROUP)
end

--- 切到别的配色时收掉 loong 留在界面上的组件与时辰监视（仅非 components 模式）。
--- 用 ColorSchemePre 在**新配色加载之前**清理，新配色自己设置的 fillchars / winborder
--- 才不会被这里恢复的旧值覆盖。切回 loong 时也会先清一遍，再由 load() 重新应用。
local function watch_colorscheme()
  local group = vim.api.nvim_create_augroup(COLORSCHEME_GROUP, { clear = true })
  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function()
      if config.normalize_mode(config.get().mode) == "components" then
        return
      end
      cleaned = true
      local prev_variant = M.active()
      colorscheme.stop_accent_watch()
      colorscheme.clear_active()
      components.teardown()
      -- 成功切走时 colors_name 已经是新配色，这里什么也不做；切回 loong 时 load()
      -- 已经把 cleaned 复位了。只有「清理了但没换成别的配色」才需要补回来。
      vim.schedule(function()
        if not cleaned then
          return
        end
        if colorscheme.is_active() and config.normalize_mode(config.get().mode) ~= "components" then
          M.load({ variant = prev_variant })
        end
        cleaned = false
      end)
    end,
  })
end

--- 进入纯组件模式：撤掉 loong 配色监视与时辰刷新，清空残留色板，按当前 colorscheme 应用组件。
local function enter_components_mode()
  cleaned = false
  unwatch_colorscheme()
  colorscheme.stop_accent_watch()
  colorscheme.clear_active()
  components.apply(config.get(), nil)
end

--- 统一模式分发（供 setup / set_mode / reload 复用，避免三条入口行为漂移）。
---@param mode "theme" | "colorscheme" | "components"
---@param opts? { via_cmd?: boolean, variant?: string }
local function apply_mode(mode, opts)
  opts = opts or {}
  mode = config.normalize_mode(mode)
  if mode == "components" then
    enter_components_mode()
    return
  end
  if mode == "colorscheme" then
    components.teardown()
  end
  if not opts.via_cmd and colorscheme.is_active() then
    M.load({ variant = opts.variant or colorscheme.active() })
    return
  end
  local variant = opts.variant or config.get().variant or "default"
  local name = variant == "default" and "loong" or ("loong-" .. variant)
  vim.cmd.colorscheme(name)
end

--- 保存配置并注册 `:Loong` 命令，但不主动切换当前 colorscheme（供由宿主统筹加载时机的场景使用）。
---@param opts? table
---@return table
function M.configure(opts)
  local result = config.setup(opts)
  require("loong.command").setup()
  return vim.deepcopy(result)
end

--- 重置配置为默认值；若传入 `opts` 则在其上叠加，并按生效模式重新应用。
---@param opts? table
---@return table
function M.reset(opts)
  config.reset()
  local result = type(opts) == "table" and config.setup(opts) or config.get()
  require("loong.command").setup()
  apply_mode(result.mode, { via_cmd = true, variant = result.variant })
  return vim.deepcopy(result)
end

--- 返回内置古典子主题有序列表副本。
---@return string[]
function M.themes()
  return vim.deepcopy(require("loong.themes").ORDER)
end

--- 注册一个需要绘制带标题四边卡片框的侧栏 filetype。
---@param ft string
---@param spec table
function M.register_card_frame(ft, spec)
  require("loong.card_frame").register(ft, spec)
end

--- 判断指定 filetype 当前是否启用了侧栏卡片框。
---@param ft string
---@return boolean
function M.is_card_framed(ft)
  return require("loong.card_frame").is_framed_ft(ft)
end

--- 判断指定 filetype 的卡片框是否需要通过 winbar 预留顶框行。
---@param ft string
---@return boolean
function M.card_frame_needs_winbar(ft)
  return require("loong.card_frame").needs_winbar_spacer(ft)
end

--- 返回当前激活的状态栏原生段提供器（含 mode_flag / clock_flag / tier_*_sep）；未激活时返回 nil。
---@return table?
function M.statusline()
  local mod = require("loong.statusline")
  if type(mod) == "table" and type(mod.is_active) == "function" and mod.is_active() then
    return mod
  end
  return nil
end

--- 保存配置，并按 mode 应用：
---   · "theme" / "colorscheme"：应用 loong 配色；若已在 loong 配色下重跑 setup() 且未显式指定
---     variant，保留当前显示的变体与 background（例如 loong-paper 热重载不被顶回深色）
---   · "components"：仅启用组件层，不修改用户当前 colorscheme
---@param opts? table
function M.setup(opts)
  local explicit_variant = type(opts) == "table" and opts.variant ~= nil
  local result = config.setup(opts)
  require("loong.command").setup()
  if colorscheme.is_active() and not explicit_variant then
    apply_mode(result.mode)
  else
    apply_mode(result.mode, { via_cmd = true, variant = result.variant })
  end
  return result
end

--- 运行时切换模式（供 `:Loong mode` 使用）。
---@param mode "theme" | "colorscheme" | "components"
function M.set_mode(mode)
  mode = config.normalize_mode(mode)
  config.set("mode", mode)
  apply_mode(mode)
end

--- 按当前模式重载：components 模式只重载组件，不碰用户的 colorscheme。
function M.reload()
  apply_mode(config.get().mode)
end

--- 当前显示的变体名（`load` 之后才有值）。
---@return string?
function M.active()
  return colorscheme.active()
end

--- 当前正在显示的色板副本（`load` 之后且 loong 配色激活时才有值）。
--- 返回独立拷贝以防误改内部状态；要改色请用 `on_colors` 钩子。
---@return table?
function M.active_palette()
  local p = colorscheme.active_palette()
  return p and vim.deepcopy(p) or nil
end

--- 取当前生效配置（theme/colorscheme 模式叠加变体默认值；components 模式返回当前配置）。
---@return table
function M.opts()
  if config.normalize_mode(config.get().mode) == "components" then
    return vim.deepcopy(config.get())
  end
  return colorscheme.opts()
end

--- 组件层当前是否处于激活状态。
---@return boolean
function M.is_components_active()
  return components.is_active()
end

--- 批量布局切换期间挂起或恢复组件浮窗框刷新，避免绘制半成品中间态。
---@param flag boolean
function M.suspend_chrome(flag)
  components.suspend(flag)
end

--- 主动刷新组件浮窗框（如布局切换完成后立即同步）。
function M.refresh_chrome()
  components.refresh()
end

--- 返回与当前 `frame_corner`（square / round / meander）几何统一的浮窗 `border` 配置。
---@return string|table
function M.float_border()
  return require("loong.borders").float_border(config.get().frame_corner)
end

--- 时辰跨档后只重算并应用点缀色；theme 模式下同步刷新组件点缀色。
function M.refresh_accent()
  colorscheme.refresh_accent(components.refresh_accent)
end

--- 应用 loong 配色（供 `colors/loong*.lua` 或手动调用）。
--- mode = "theme" 时同步应用带 loong 色板的组件；mode = "colorscheme" 时不启组件；
--- mode = "components" 时若用户显式 `:colorscheme loong`，组件仍保持独立跟随模式。
---@param opts? table
function M.load(opts)
  local transient_variant = nil
  local from_colorscheme = false
  if opts then
    transient_variant = opts.variant
    from_colorscheme = opts.from_colorscheme == true
    local persist = vim.deepcopy(opts)
    persist.variant = nil
    persist.from_colorscheme = nil
    if next(persist) ~= nil then
      config.setup(persist)
    end
  end

  local mode = config.normalize_mode(config.get().mode)
  local effective, palette = colorscheme.load(transient_variant, components.refresh_accent)

  require("loong.command").setup()

  if mode == "theme" then
    watch_colorscheme()
    components.apply(effective, palette)
  elseif mode == "colorscheme" then
    watch_colorscheme()
    components.teardown()
  else
    enter_components_mode()
  end

  cleaned = false

  -- 运行时直接 load()（如 :Loong transparent / :Loong reload / setup 热重载）执行了 hi clear，
  -- 但 Neovim 不会自动发 ColorScheme；补发一次让依赖 ColorScheme 的第三方插件重建高亮组。
  -- 通过 :colorscheme 入口进入时由 Neovim 自己发，这里跳过避免重复触发。
  if not from_colorscheme and not emitting_colorscheme then
    emitting_colorscheme = true
    pcall(vim.api.nvim_exec_autocmds, "ColorScheme", {
      pattern = vim.g.colors_name,
      modeline = false,
    })
    emitting_colorscheme = false
  end

  return config.get()
end

return M
