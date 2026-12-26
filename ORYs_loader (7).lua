-- ORYs hub loader : charge le script Fun Reborn puis applique le theme gris fonce + renomme l'interface a l'execution
local SRC     = "https://raw.githubusercontent.com/k2xxopoulr-pixel/fun-hub/main/Fun_Reborn_-_nexyra_in_noxhub.txt"
local NAME    = "ORYs hub"
local INVITE  = "JDa57cvaR"

local Players  = game:GetService("Players")
local CoreGui  = game:GetService("CoreGui")
local roots = {}
pcall(function() if gethui then roots[#roots+1] = gethui() end end)
roots[#roots+1] = CoreGui
local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

-- ecrans deja presents avant le hub : on n'y touche pas
local before = {}
for _, r in ipairs(roots) do for _, g in ipairs(r:GetChildren()) do before[g] = true end end
if pg then for _, g in ipairs(pg:GetChildren()) do before[g] = true end end

-- ---------- texte ----------
local function fixText(s)
    if type(s) ~= "string" or s == "" then return s end
    local o = s
    -- nom : "Fun Hub" / "FunHub" -> "ORYs hub", puis le mot "Fun" seul -> "ORYs" (Fun AP Spammer -> ORYs AP Spammer)
    o = o:gsub("[Ff][Uu][Nn]%s*[Hh][Uu][Bb]", "ORYs hub")
    o = o:gsub("%f[%a][Ff][Uu][Nn]%f[%A]", "ORYs")
    -- discord : tout ".gg/xxxx" -> ".gg/JDa57cvaR"
    o = o:gsub("%.[Gg][Gg]/[%w_%-]+", ".gg/" .. INVITE)
    o = o:gsub("[Dd][Ii][Ss][Cc][Oo][Rr][Dd]%.[Cc][Oo][Mm]/[Ii][Nn][Vv][Ii][Tt][Ee]/[%w_%-]+", "discord.gg/" .. INVITE)
    return o
end

-- ---------- couleurs (themes au choix) ----------
local THEMES = {
    {name = "Gris fonce",   h = 0.00, s = 0.00},
    {name = "Bleu fonce",   h = 0.60, s = 0.60},
    {name = "Vert fonce",   h = 0.38, s = 0.55},
    {name = "Jaune fonce",  h = 0.13, s = 0.65},
    {name = "Rouge fonce",  h = 0.99, s = 0.60},
    {name = "Violet fonce", h = 0.77, s = 0.55},
    {name = "Blanc",        h = 0.00, s = 0.03, light = true},
    {name = "Clair",        h = 0.58, s = 0.18, light = true},
}
local theme = THEMES[1]
pcall(function()
    if isfile and readfile and isfile("ORYs_theme.txt") then
        local saved = readfile("ORYs_theme.txt")
        for _, t in ipairs(THEMES) do if t.name == saved then theme = t end end
    end
end)

local function lum(c) return 0.299*c.R + 0.587*c.G + 0.114*c.B end
local function greyBg(c)
    local l = lum(c)
    if theme.light then return Color3.fromHSV(theme.h, theme.s, 0.70 + l*0.28) end
    return Color3.fromHSV(theme.h, theme.s, 0.07 + l*0.30)
end
local function greyText(c)
    local l = lum(c)
    if theme.light then return Color3.fromHSV(theme.h, theme.s * 0.8, 0.05 + (1 - l)*0.35) end
    return Color3.fromHSV(theme.h, theme.s * 0.15, 0.45 + l*0.55)
end
local function same(a, b) return math.abs(a.R-b.R) < 0.004 and math.abs(a.G-b.G) < 0.004 and math.abs(a.B-b.B) < 0.004 end

local applies = {}
local function reapplyAll()
    for i = #applies, 1, -1 do
        local ent = applies[i]
        if not ent.inst.Parent then table.remove(applies, i) else pcall(ent.fn) end
    end
end

local function bind(inst, prop, fn)
    local busy = false
    local function apply()
        if busy then return end
        local ok, cur = pcall(function() return inst[prop] end)
        if not ok then return end
        local new = fn(cur)
        if new ~= nil and ((typeof(cur) == "Color3" and not same(cur, new)) or (typeof(cur) == "string" and cur ~= new)) then
            busy = true
            pcall(function() inst[prop] = new end)
            busy = false
        end
    end
    apply()
    applies[#applies+1] = {inst = inst, fn = apply}
    pcall(function() inst:GetPropertyChangedSignal(prop):Connect(apply) end)
end

local function seq(cs, f)
    local k = {}
    for i, p in ipairs(cs.Keypoints) do k[i] = ColorSequenceKeypoint.new(p.Time, f(p.Value)) end
    return ColorSequence.new(k)
end

-- masque la petite photo/logo du hub (image ou viewport carre, 28-260px)
local DEBUG = true
local function dbg(...) if DEBUG then warn("[ORYs]", ...) end end

local function tryLogo(d)
    local function check()
        if not d.Parent or d:GetAttribute("ORYsHidden") then return end
        local sz = d.AbsoluteSize
        if sz.X < 28 or sz.X > 260 or math.abs(sz.X - sz.Y) > sz.X * 0.3 then return end
        local img = d:IsA("ViewportFrame") and "(viewport)" or tostring(d.Image)
        dbg("photo masquee :", d:GetFullName(), math.floor(sz.X) .. "x" .. math.floor(sz.Y), img)
        d:SetAttribute("ORYsHidden", true)
        d.Visible = false
        d:GetPropertyChangedSignal("Visible"):Connect(function()
            if d.Visible then d.Visible = false end
        end)
    end
    task.delay(0.5, check)
    task.delay(2, check)
    task.delay(5, check)
end

local function handle(d)
    if d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("ViewportFrame") then tryLogo(d) end
    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
        bind(d, "Text", fixText)
        bind(d, "TextColor3", greyText)
        bind(d, "BackgroundColor3", greyBg)
        if d:IsA("TextBox") then bind(d, "PlaceholderText", fixText) end
    elseif d:IsA("Frame") or d:IsA("ScrollingFrame") or d:IsA("CanvasGroup") or d:IsA("ImageLabel") or d:IsA("ImageButton") then
        bind(d, "BackgroundColor3", greyBg)
    end
    if d:IsA("ScrollingFrame") then bind(d, "ScrollBarImageColor3", greyText) end
    if d:IsA("UIStroke") then bind(d, "Color", greyBg) end
    if d:IsA("UIGradient") then
        local busy = false
        local function apply()
            if busy then return end
            busy = true
            pcall(function() d.Color = seq(d.Color, greyBg) end)
            busy = false
        end
        apply()
        applies[#applies+1] = {inst = d, fn = apply}
        pcall(function() d:GetPropertyChangedSignal("Color"):Connect(apply) end)
    end
end

local function take(gui)
    if not gui:IsA("ScreenGui") or before[gui] then return end
    for _, d in ipairs(gui:GetDescendants()) do handle(d) end
    gui.DescendantAdded:Connect(function(d) task.defer(handle, d) end)
end

for _, r in ipairs(roots) do
    for _, g in ipairs(r:GetChildren()) do take(g) end
    r.ChildAdded:Connect(function(g) task.defer(take, g) end)
end
if pg then
    local t0 = os.clock()
    pg.ChildAdded:Connect(function(g) if os.clock() - t0 < 15 then task.defer(take, g) end end)
end

-- ---------- panneau "Couleurs" (bouton en haut a droite) ----------
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ORYsThemePicker"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.IgnoreGuiInset = true
    before[gui] = true
    gui.Parent = roots[1]

    local function corner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o end

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(1, 0)
    btn.Position = UDim2.new(1, -12, 0, 12)
    btn.Size = UDim2.fromOffset(86, 28)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
    btn.TextColor3 = Color3.fromRGB(235, 235, 235)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Text = "Couleurs"
    btn.AutoButtonColor = true
    btn.Parent = gui
    corner(btn, 8)

    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(1, 0)
    panel.Position = UDim2.new(1, -12, 0, 46)
    panel.Size = UDim2.fromOffset(170, 8 * 30 + 12)
    panel.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
    panel.Visible = false
    panel.Parent = gui
    corner(panel, 10)

    for i, t in ipairs(THEMES) do
        local row = Instance.new("TextButton")
        row.Position = UDim2.fromOffset(6, 6 + (i - 1) * 30)
        row.Size = UDim2.new(1, -12, 0, 26)
        row.BackgroundColor3 = t.light and Color3.fromHSV(t.h, t.s, 0.88) or Color3.fromHSV(t.h, t.s, 0.30)
        row.TextColor3 = t.light and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(240, 240, 240)
        row.Font = Enum.Font.GothamMedium
        row.TextSize = 13
        row.Text = t.name
        row.AutoButtonColor = true
        row.Parent = panel
        corner(row, 6)
        row.Activated:Connect(function()
            theme = t
            reapplyAll()
            pcall(function() if writefile then writefile("ORYs_theme.txt", t.name) end end)
        end)
    end
    btn.Activated:Connect(function() panel.Visible = not panel.Visible end)
end)

-- message de kick (quitter avec le keybind) : "Fun Hub" -> "ORYs hub"
local lp = Players.LocalPlayer
pcall(function()
    local kick = lp.Kick
    local orig
    orig = hookfunction(kick, newcclosure(function(self, msg, ...)
        if self == lp then msg = fixText(msg) end
        return orig(self, msg, ...)
    end))
end)
pcall(function()
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if self == lp and getnamecallmethod() == "Kick" then
            local a = {...}
            if type(a[1]) == "string" then a[1] = fixText(a[1]) end
            return old(self, table.unpack(a))
        end
        return old(self, ...)
    end))
end)
-- ecran de kick affiche par Roblox : on corrige aussi le texte s'il apparait
pcall(function()
    local rp = CoreGui:WaitForChild("RobloxPromptGui", 5)
    if rp then
        local function fixLabel(d)
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                bind(d, "Text", fixText)
            end
        end
        for _, d in ipairs(rp:GetDescendants()) do fixLabel(d) end
        rp.DescendantAdded:Connect(function(d) task.defer(fixLabel, d) end)
    end
end)

loadstring(game:HttpGet(SRC))()
