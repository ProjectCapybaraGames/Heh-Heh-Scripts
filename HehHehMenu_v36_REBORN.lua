-- ============================================================
-- UPDATE CHECKER SETTINGS  (the only place you need to edit)
-- To release an update: raise version here, upload the file to GitHub.
-- Every copy running an older version then shows "New update available".
-- ============================================================
local HH_UPDATE = {
version = "39.99", -- << CHANGE THIS to the new version number (e.g. "39.01")
interval = 15, -- seconds between checks
host = "raw.githubusercontent." .. "com",
path = "/ProjectCapybaraGames/Heh-Heh-Scripts/main/HehHehMenu_v36_REBORN.lua",
}
-- ============================================================
-- HEH HEH MENU REBORN PC-ONLY (version number = HH_UPDATE.version at the top) (now with Grow a Garden) (keyboard + mouse layout, hotkeys F6 / F7 / F8, RightShift shows or hides the menu; per-game saved settings). Waits for the game to finish loading first (Bee Swarm Simulator loads slowly).
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer
do -- wait (max 15s) for the character; some games spawn it late
local t0 = os.clock()
while not player.Character and os.clock() - t0 < 15 do task.wait(0.2) end
end
local mouse = player:GetMouse()
local IS_TOUCH = false -- PC-only build: always use the desktop layout, even on a touchscreen laptop
local BTN_H = IS_TOUCH and 44 or 36
local FONT = Enum.Font.Arcade
local ANIMS = {
R15 = {
{ "Wave", 507770239 }, { "Point", 507770453 }, { "Cheer", 507770677 },
{ "Laugh", 507770818 }, { "Dance 1", 507771019 }, { "Dance 2", 507776043 },
{ "Dance 3", 507777268 }, { "Salute", 3360689775 }, { "Tilt", 3360692915 },
{ "Stadium", 3360686498 }, { "Shrug", 3576968026 },
},
R6 = {
{ "Wave", 128777973 }, { "Point", 128853357 }, { "Cheer", 129423030 },
{ "Laugh", 129423131 }, { "Dance 1", 182435998 }, { "Dance 2", 182491037 },
{ "Dance 3", 182491065 },
},
}
local BG = Color3.fromRGB(15, 15, 15)
local OFF = Color3.fromRGB(36, 36, 42)
local ON = Color3.fromRGB(16, 112, 52)
local ACCENT = Color3.fromRGB(255, 120, 0)
local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)
local store = {}
do
local env = getfenv()
local FILE = "HehHehMenu_data.json"
local data = {}
pcall(function()
if env.isfile and env.readfile and env.isfile(FILE) then
data = HttpService:JSONDecode(env.readfile(FILE))
end
end)
function store.get(k, default)
if data[k] == nil then return default end
return data[k]
end
function store.set(k, v)
data[k] = v
pcall(function()
if env.writefile then env.writefile(FILE, HttpService:JSONEncode(data)) end
end)
end
store.persistent = (env.writefile ~= nil)
end
local SFX = {}
do
local CLICK, SWITCH, PING, BTN = "rbxasset://sounds/clickfast.wav", "rbxasset://sounds/switch.wav", "rbxasset://sounds/electronicpingshort.wav", "rbxasset://sounds/button.wav"
SFX.click = { { CLICK, 1.05, 0.9, 0 }, { BTN, 1.5, 0.25, 0 } }
SFX.tab = { { SWITCH, 1.3, 0.8, 0 }, { CLICK, 1.6, 0.35, 0.03 } }
SFX.on = { { PING, 1.15, 0.7, 0 }, { PING, 1.5, 0.7, 0.07 }, { CLICK, 1.4, 0.4, 0 } }
SFX.off = { { PING, 1.0, 0.6, 0 }, { PING, 0.72, 0.6, 0.07 }, { CLICK, 0.8, 0.4, 0 } }
SFX.open = { { SWITCH, 0.95, 0.8, 0 }, { PING, 1.3, 0.4, 0.05 }, { PING, 1.75, 0.35, 0.11 } }
SFX.close = { { SWITCH, 0.75, 0.8, 0 }, { PING, 1.1, 0.4, 0.04 }, { PING, 0.8, 0.35, 0.1 } }
SFX.pop = { { PING, 1.0, 0.8, 0 }, { CLICK, 1.2, 0.3, 0 } }
SFX.ready = { { PING, 1.2, 0.7, 0 }, { PING, 1.5, 0.7, 0.08 }, { PING, 1.8, 0.7, 0.16 } }
SFX.error = { { PING, 0.55, 0.8, 0 }, { PING, 0.5, 0.8, 0.09 }, { BTN, 0.6, 0.4, 0 } }
local EXPL, LAND, SLASH, SNAP, BASS = "rbxasset://sounds/impact_explosion_03.mp3", "rbxasset://sounds/action_jump_land.mp3", "rbxasset://sounds/swordslash.wav", "rbxasset://sounds/snap.mp3", "rbxasset://sounds/bass.wav"
SFX.boom = { { EXPL, 1.15, 0.9, 0 }, { BASS, 0.8, 0.7, 0 } }
SFX.thud = { { LAND, 0.75, 1, 0 }, { BASS, 1.3, 0.5, 0 } }
SFX.whoosh = { { SLASH, 1.5, 0.7, 0 }, { SLASH, 2.0, 0.4, 0.04 } }
SFX.zap = { { PING, 2.3, 0.6, 0 }, { SNAP, 1.4, 0.7, 0 } }
SFX.blip = { { PING, 2.0, 0.35, 0 }, { PING, 2.7, 0.3, 0.04 } }
SFX.confirm = { { PING, 1.0, 0.7, 0 }, { PING, 1.33, 0.7, 0.08 }, { PING, 1.67, 0.7, 0.16 }, { PING, 2.0, 0.6, 0.24 } }
SFX.hover = { { PING, 2.8, 0.1, 0 } }
SFX.tick = { { CLICK, 2.3, 0.3, 0 } }
SFX.boot = { { BASS, 0.6, 0.8, 0 }, { PING, 0.8, 0.5, 0.05 }, { PING, 1.2, 0.5, 0.13 }, { PING, 1.7, 0.5, 0.21 }, { PING, 2.4, 0.5, 0.29 } }
SFX.slam = { { EXPL, 1.4, 0.8, 0 }, { BASS, 0.7, 0.9, 0 }, { SLASH, 0.9, 0.5, 0.02 } }
SFX.glitch = { { SNAP, 2.4, 0.45, 0 }, { PING, 3.0, 0.25, 0.03 }, { SNAP, 1.6, 0.4, 0.06 } }
SFX.swatch = { { PING, 1.8, 0.5, 0 }, { CLICK, 1.5, 0.4, 0 } }
SFX.minimize = { { SWITCH, 1.4, 0.7, 0 }, { PING, 0.9, 0.3, 0.04 } }
SFX.maximize = { { SWITCH, 0.9, 0.7, 0 }, { PING, 1.5, 0.35, 0.05 } }
SFX.theme = { { PING, 1.0, 0.5, 0 }, { PING, 1.26, 0.5, 0.06 }, { PING, 1.5, 0.5, 0.12 }, { PING, 2.0, 0.45, 0.18 } }
SFX.shutter = { { SLASH, 0.7, 0.8, 0 }, { BASS, 1.0, 0.6, 0 }, { EXPL, 1.6, 0.5, 0.25 } }
SFX.type = { { CLICK, 2.6, 0.18, 0 } }
SFX.whooshUp = { { SLASH, 1.2, 0.6, 0 }, { PING, 1.8, 0.25, 0.1 } }
SFX.toast = { { PING, 1.9, 0.25, 0 } }
SFX.sparkle = { { PING, 2.6, 0.16, 0 }, { PING, 3.4, 0.12, 0.05 }, { CLICK, 2.0, 0.2, 0 } } -- v37.75: button pixel burst
end
local SETTINGS = { sfx = store.get("sfx", true), vol = store.get("sfxVol", 0.6), toasts = store.get("toasts", true) }
local sfx
do
local group = Instance.new("SoundGroup")
group.Name = "HH_SFX"
group.Parent = SoundService
pcall(function()
local eq = Instance.new("EqualizerSoundEffect")
eq.LowGain, eq.MidGain, eq.HighGain = 1, -2, 3
eq.Parent = group
local rv = Instance.new("ReverbSoundEffect")
rv.DecayTime, rv.Density, rv.Diffusion, rv.DryLevel, rv.WetLevel = 0.9, 0.7, 0.8, 0, -14
rv.Parent = group
end)
local last = {}
local rng = Random.new()
sfx = function(name, speed)
if not SETTINGS.sfx then return end
local d = SFX[name]
if not d then return end
local now = os.clock()
if last[name] and now - last[name] < 0.03 then return end -- no stacking on rapid taps / hold-repeat
last[name] = now
local jitter = 1 + rng:NextNumber(-0.04, 0.04) -- tiny pitch variation
for _, l in ipairs(d) do
task.delay(l[4], function()
local snd = Instance.new("Sound")
snd.SoundId = l[1]
snd.Volume = SETTINGS.vol * l[3]
snd.PlaybackSpeed = l[2] * (speed or 1) * jitter
snd.SoundGroup = group
snd.Parent = SoundService
snd:Play()
Debris:AddItem(snd, 3)
end)
end
end
end
local unloaded = false
local respawnConn
local shutdownHooks = {}
local accented = {}
local function acc(inst)
inst.BackgroundColor3 = ACCENT
table.insert(accented, inst)
return inst
end
local function block(o, th, col)
local s = Instance.new("UIStroke")
s.LineJoinMode = Enum.LineJoinMode.Miter
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Thickness = th or 2
s.Color = col or BLACK
s.Parent = o
return s
end
local ghostChar = nil
local ghostToggle = nil
local noclipOn = false -- shared so Fly can skip wall collisions while Noclip is on
local GhostAPI = {
link = function(reason, on) end, -- keep the real body at the clone while a mod needs ownership
burst = function(cf, dur, fn) if fn then task.spawn(fn) end end, -- real body visits cf briefly
near = function(sec) end, -- pull the real body next to the clone for sec seconds (restores part ownership)
}
local MOB = { held = {}, btns = {}, add = function() end, show = function() end, searchOn = false }
MOB.limAllKey = store.get("hhLimAllKey", false) == true -- v37.93: keys are saved, so you never type them again
MOB.limExtraKey = store.get("hhLimExtraKey", false) == true
MOB.limAll = MOB.limAllKey and store.get("hhLimAllOn", false) == true
MOB.limOff = MOB.limExtraKey and store.get("hhLimExtraOn", false) == true
MOB.TS = game:GetService("TweenService")
do -- v38.02: Animation Speed. GUI tweens are scaled through this proxy; world tweens (parts, camera) and looping tweens are never touched
local real = MOB.TS
local sp = tonumber(store.get("animSpd", 1)) or 1
MOB.animK = (sp <= 0) and 0 or 1 / sp
MOB.TS = setmetatable({
Create = function(_, inst, info, props)
local k = MOB.animK or 1
if k ~= 1 and typeof(info) == "TweenInfo" and info.RepeatCount == 0 and typeof(inst) == "Instance" and (inst:IsA("GuiBase2d") or inst:IsA("UIComponent")) then
info = TweenInfo.new(info.Time * k, info.EasingStyle, info.EasingDirection, 0, info.Reverses, info.DelayTime * k)
end
return real:Create(inst, info, props)
end,
}, { __index = function(_, key)
local v = real[key]
if type(v) == "function" then return function(_, ...) return v(real, ...) end end
return v
end })
end
MOB.USE_GETHUI = true -- true: put the menu in the executor's hidden GUI folder (games can't delete it). false: PlayerGui.

do -- v36.3 CREDIT GUARD: if the credits are edited, the script kicks you EVERY time with "Dont change credits"
local function hsh(t)
local h = 5381
for i = 1, #t do h = (h * 33 + string.byte(t, i)) % 2147483629 end
return h
end
MOB.CREATOR = "Heh666_Heh777"
MOB.uiConns = {}
function MOB.uiSig(sig) -- v39.99: menu-only input connections are released when the menu is shut off
return { Connect = function(_, fn) local c = sig:Connect(fn) table.insert(MOB.uiConns, c) return c end }
end
MOB.dev = { list = {}, errors = 0, max = 60 }
function MOB.dev.add(msg)
local D = MOB.dev
table.insert(D.list, 1, { os.date("%H:%M:%S"), tostring(msg) })
D.errors += 1
while #D.list > D.max do table.remove(D.list) end
if D.refresh then task.defer(D.refresh) end
end
function MOB.dev.warn(msg) MOB.dev.add(msg) warn(msg) end
MOB.CREDIT = "Made by: " .. MOB.CREATOR
local H_CREATOR, H_CREDIT = 1723129586, 1480174270
local labels, stopped = {}, false
local function punish()
if MOB.kicked then return end
MOB.kicked = true
MOB.ready = false
task.spawn(function()
for _ = 1, 40 do
pcall(function() player:Kick("Dont change credits") end)
task.wait(0.25)
end
pcall(function() game:Shutdown() end)
end)
end
function MOB.regCredit(l, required)
table.insert(labels, { l, required })
return l
end
function MOB.creditCheck(strict)
if MOB.kicked then return false end
local ok = hsh(MOB.CREATOR) == H_CREATOR and hsh(MOB.CREDIT) == H_CREDIT and MOB.CREDIT == "Made by: " .. MOB.CREATOR
local req = 0
if ok then
for _, e in ipairs(labels) do
local l = e[1]
if l.Parent then
if hsh(l.Text) ~= H_CREDIT or l.TextTransparency >= 0.95 then ok = false break end
if e[2] then req += 1 end
elseif e[2] and not stopped then
ok = false
break
end
end
end
if ok and strict and req < 1 then ok = false end
if not ok then punish() end
return ok
end
table.insert(shutdownHooks, function() stopped = true end)
task.spawn(function()
task.wait(4)
while not stopped and not MOB.kicked do
MOB.creditCheck(false)
task.wait(2.5)
end
end)
if not MOB.creditCheck(false) then return end
end
MOB.userScale = store.get("menuSize", 1)
MOB.fxOn = store.get("uiFx", true) -- v36.3: ripples, open burst, tab sparks
MOB.fxK = tonumber(store.get("fxK", 1)) or 1 -- v38.02: UI Effect Intensity (0 - 2)
MOB.themeSpeed = store.get("themeSpeed", 1)

-- PER-GAME SAVED SETTINGS (v29): every switch / stepper / dropdown inside a game's section is saved under that game's own key
-- and is only loaded back while you are actually in that game ("MM2" = Murder Mystery 2, "BSS" = Bee Swarm Simulator).
-- Blox Fruits keeps its own saved-settings system (bfCfg) and is gated the same way.
MOB.GS = { page = nil, key = nil, current = nil, queue = {}, cache = {}, dirty = {}, names = {}, tok = 0, loading = false, restored = 0 }
do
local GS = MOB.GS
do
local pid = game.PlaceId
if pid == 142823291 then
GS.current = "MM2"
elseif pid == 1537690962 or (workspace:FindFirstChild("FlowerZones") and workspace:FindFirstChild("Honeycombs")) then
GS.current = "BSS"
elseif pid == 126884695634066 or pid == 110131870934371 or (game:GetService("ReplicatedStorage"):FindFirstChild("GameEvents") and workspace:FindFirstChild("Farm")) then
GS.current = "GAG"
end
end
function GS.id(prefix, name)
local base = prefix .. ":" .. name
GS.names[base] = (GS.names[base] or 0) + 1
if GS.names[base] == 1 then return base end
return base .. "#" .. GS.names[base]
end
function GS.saved(key)
if not GS.cache[key] then
local d = store.get("gs_" .. key, {})
if type(d) ~= "table" then d = {} end
GS.cache[key] = d
end
return GS.cache[key]
end
function GS.put(reg, v)
if not reg or GS.loading or unloaded then return end
if reg.key ~= GS.current then return end -- only save while you are in that game
GS.saved(reg.key)[reg.id] = v
GS.dirty[reg.key] = true
GS.tok += 1
local my = GS.tok
task.delay(0.6, function()
if my ~= GS.tok then return end
for k in pairs(GS.dirty) do store.set("gs_" .. k, GS.saved(k)) end
GS.dirty = {}
end)
end
function GS.add(reg, applyFn)
reg.apply = applyFn
if reg.key == GS.current and GS.saved(reg.key)[reg.id] ~= nil then table.insert(GS.queue, reg) end
return reg
end
function GS.custom(id, applyFn)
if not GS.key then return nil end
return GS.add({ key = GS.key, id = id, kind = "c" }, applyFn)
end
function GS.restoreAll()
if #GS.queue == 0 then return end
GS.loading = true
local n = 0
for pass = 1, 2 do -- steppers / dropdowns first, then the switches
for _, reg in ipairs(GS.queue) do
if (pass == 1) == (reg.kind ~= "t") then
local v = GS.saved(reg.key)[reg.id]
if v ~= nil and not unloaded then
if pcall(reg.apply, v) then n += 1 end
task.wait()
end
end
end
end
GS.loading = false
GS.restored = n
if MOB.toast and n > 0 then MOB.toast("Loaded " .. n .. " saved " .. tostring(GS.current) .. " settings", Color3.fromRGB(150, 220, 255)) end
end
function GS.clear()
for _, k in ipairs({ "MM2", "BSS", "GAG" }) do
GS.cache[k] = {}
store.set("gs_" .. k, {})
end
GS.dirty = {}
end
end
function MOB.vps()
local cam = workspace.CurrentCamera
local v = cam and cam.ViewportSize
if not v or v.X < 50 or v.Y < 50 then
local g = MOB.gui and MOB.gui.AbsoluteSize
if g and g.X > 50 and g.Y > 50 then return g end
return Vector2.new(1280, 720)
end
return v
end
function MOB.roots()
local list = {}
local env = getfenv()
pcall(function() if env.gethui then table.insert(list, env.gethui()) end end)
local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
if pg then table.insert(list, pg) end
return list
end
function MOB.guiRoot()
if MOB.root and MOB.root.Parent then return MOB.root end
local r
if MOB.USE_GETHUI then
pcall(function() local env = getfenv() if env.gethui then r = env.gethui() end end)
end
if not r then r = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15) end
MOB.root = r
return r
end
function MOB.cleanGuis()
for _, root in ipairs(MOB.roots()) do
for _, c in ipairs(root:GetChildren()) do
if c:IsA("ScreenGui") and (c.Name == "HehHehMenu" or string.sub(c.Name, 1, 3) == "HH_") then pcall(function() c:Destroy() end) end
end
end
end
function MOB.pe()
return Instance.new("ParticleEmitter")
end
function MOB.cubeEmitter(host, cfg)
local alive, acc = true, 0
local obj = {}
local conn
conn = RunService.Heartbeat:Connect(function(dt)
if not alive then return end
if not host.Parent then obj:Destroy() return end
acc += dt * cfg.rate
local n = 0
while acc >= 1 and n < 5 do
acc -= 1
n += 1
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = cfg.material or Enum.Material.Neon
p.Color = cfg.c0
p.Transparency = cfg.t0 or 0
local s0 = cfg.size0 * (0.7 + math.random() * 0.6)
p.Size = Vector3.new(s0, s0, s0)
local r = cfg.radius
local start = host.Position + Vector3.new((math.random() - 0.5) * 2 * r, (cfg.yOff or 0) + (math.random() - 0.5) * r, (math.random() - 0.5) * 2 * r)
p.CFrame = CFrame.new(start)
p.Parent = workspace
local d = cfg.drift or 0
local dest = start + Vector3.new((math.random() - 0.5) * 2 * d, cfg.rise * cfg.life, (math.random() - 0.5) * 2 * d)
local s1 = cfg.size1 or 0.05
MOB.TS:Create(p, TweenInfo.new(cfg.life, Enum.EasingStyle.Linear), {
Position = dest, Size = Vector3.new(s1, s1, s1), Transparency = 1, Color = cfg.c1,
}):Play()
Debris:AddItem(p, cfg.life + 0.1)
end
if acc > 5 then acc = 0 end
end)
function obj:Destroy()
alive = false
if conn then conn:Disconnect() conn = nil end
end
return obj
end
MOB.FIRE = { c0 = Color3.fromRGB(255, 220, 80), c1 = Color3.fromRGB(200, 40, 20), rate = 28, life = 0.9, rise = 7, drift = 1.2, size0 = 0.8, radius = 1.2, yOff = -1 }
MOB.SPARK = { c0 = Color3.fromRGB(255, 240, 130), c1 = Color3.fromRGB(255, 255, 255), rate = 14, life = 1.1, rise = 2.5, drift = 3, size0 = 0.45, radius = 3, yOff = 0 }
MOB.SMOKE = { c0 = Color3.fromRGB(150, 150, 150), c1 = Color3.fromRGB(60, 60, 60), rate = 8, life = 2, rise = 4, drift = 1.5, size0 = 1, size1 = 2.4, radius = 1, yOff = 0, t0 = 0.3, material = Enum.Material.SmoothPlastic }
function MOB.fireEmitter(parent, k)
k = k or 1
local cfg = table.clone(MOB.FIRE)
cfg.rate, cfg.size0, cfg.rise = cfg.rate * k, cfg.size0 * k, cfg.rise * (0.6 + 0.4 * k)
return MOB.cubeEmitter(parent, cfg)
end
function MOB.pixels(pos, normal, n, color, speed, life)
normal = normal or Vector3.yAxis
life = life or 0.6
for i = 1, n do
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = (i % 3 == 0) and Color3.new(1, 1, 1) or (color or ACCENT)
local sz = (i % 4 == 0) and (0.7 + math.random() * 0.5) or (0.25 + math.random() * 0.45)
p.Size = Vector3.new(sz, sz, sz)
p.CFrame = CFrame.new(pos) * CFrame.Angles(math.random() * 6.28, math.random() * 6.28, math.random() * 6.28)
p.Parent = workspace
local d = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
d = d - normal * d:Dot(normal) * 0.6 + normal * math.random() * 0.5
if d.Magnitude < 0.05 then d = normal end
local dest = pos + d.Unit * (speed or 10) * (0.4 + math.random() * 0.6) * life * 0.5 + Vector3.new(0, -life * 3, 0)
MOB.TS:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = dest, Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1,
Orientation = Vector3.new(math.random(-540, 540), math.random(-540, 540), math.random(-540, 540)),
}):Play()
Debris:AddItem(p, life + 0.1)
end
end
function MOB.uiPixels(host, col)
for i = 1, math.floor(8 * (MOB.fxK or 1) + 0.5) do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.new(1, -29, 0.5, 0)
local sz = math.random(3, 6)
f.Size = UDim2.fromOffset(sz, sz)
f.BackgroundColor3 = (i % 2 == 0) and Color3.new(1, 1, 1) or (col or ON)
f.BorderSizePixel = 0
f.ZIndex = 20
f.Parent = host:FindFirstChild("Deco") or host
MOB.TS:Create(f, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.new(1, -29 + math.random(-34, 34), 0.5, math.random(-18, 18)), BackgroundTransparency = 1,
}):Play()
Debris:AddItem(f, 0.5)
end
end
function MOB.ripple(host, pos) -- v36.3: a block ripple that grows out from where you press
if not MOB.fxOn or not host or not host.Parent then return end
local as = host.AbsoluteSize
if as.X < 4 then return end
local px = math.clamp((pos.X - host.AbsolutePosition.X) / as.X, 0, 1)
local r = Instance.new("Frame")
r.AnchorPoint = Vector2.new(0.5, 0.5)
r.Position = UDim2.new(px, 0, 0.5, 0)
r.Size = UDim2.fromOffset(6, 6)
r.BackgroundColor3 = Color3.new(1, 1, 1)
r.BackgroundTransparency = math.clamp(1 - 0.3 * (MOB.fxK or 1), 0.4, 1)
r.BorderSizePixel = 0
r.Active = false
r.ZIndex = 3
r.Parent = host
MOB.TS:Create(r, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(440, 440), BackgroundTransparency = 1 }):Play()
Debris:AddItem(r, 0.45)
end
function MOB.shine(b)
local sh = Instance.new("Frame")
sh.Name = "Shine"
sh.Size = UDim2.fromScale(1, 1)
sh.BackgroundColor3 = Color3.new(1, 1, 1)
sh.BackgroundTransparency = 1
sh.BorderSizePixel = 0
sh.Active = false
sh.ZIndex = b.ZIndex + 1
sh.Parent = b
b.ClipsDescendants = true
local hover = false
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
b.InputBegan:Connect(function(i)
if isPress(i) then
sh.BackgroundTransparency = 0.8
MOB.ripple(sh.Parent, i.Position)
elseif i.UserInputType == Enum.UserInputType.MouseMovement then
hover = true
sh.BackgroundTransparency = 0.92
end
end)
b.InputEnded:Connect(function(i)
if isPress(i) then
sh.BackgroundTransparency = hover and 0.92 or 1 -- v36.3 fix: keep the hover tint after a click
elseif i.UserInputType == Enum.UserInputType.MouseMovement then
hover = false
sh.BackgroundTransparency = 1
end
end)
end
function MOB.bevel(b)
local lo = Instance.new("Frame")
lo.Name = "Bevel"
lo.Size = UDim2.new(1, 0, 0, 3)
lo.Position = UDim2.new(0, 0, 1, -3)
lo.BackgroundColor3 = Color3.new(0, 0, 0)
lo.BackgroundTransparency = 0.6
lo.BorderSizePixel = 0
lo.Active = false
lo.ZIndex = b.ZIndex + 1
lo.Parent = b
local hi = Instance.new("Frame")
hi.Name = "BevelHi"
hi.Size = UDim2.new(1, 0, 0, 1)
hi.BackgroundColor3 = Color3.new(1, 1, 1)
hi.BackgroundTransparency = 0.82
hi.BorderSizePixel = 0
hi.Active = false
hi.ZIndex = b.ZIndex + 1
hi.Parent = b
end
function MOB.unpad(b, l, r)
local deco = Instance.new("Frame")
deco.Name = "Deco"
deco.BackgroundTransparency = 1
deco.BorderSizePixel = 0
deco.Active = false
deco.Position = UDim2.fromOffset(-l, 0)
deco.Size = UDim2.new(1, l + r, 1, 0)
for _, c in ipairs(b:GetChildren()) do
if c.Name == "Shine" or c.Name == "Bevel" or c.Name == "BevelHi" or c.Name == "Notch" or c.Name == "Gloss" or c.Name == "HoverBar" then c.Parent = deco end -- v37.78: gloss + hover bar now cover the padded edge too
end
deco.Parent = b
return deco
end
function MOB.layoutPage(p)
p.Position = UDim2.fromOffset(124, MOB.searchOn and 38 or 4)
p.Size = UDim2.new(1, -128, 1, MOB.searchOn and -42 or -8)
end
local function activeChar()
return ghostChar or player.Character
end
local function getHum()
local c = activeChar()
return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
local c = activeChar()
return c and c:FindFirstChild("HumanoidRootPart")
end
local function charParts()
local out = {}
local c = activeChar()
if c then
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") then table.insert(out, p) end
end
end
return out
end
local function setGhost(a)
for _, p in ipairs(charParts()) do
if p.Name ~= "HumanoidRootPart" then p.Transparency = a end
end
end
do
pcall(function() if _G.HH_UNLOAD then _G.HH_UNLOAD() end end)
MOB.cleanGuis()
end
local gui = Instance.new("ScreenGui")
gui.Name = "HehHehMenu"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = MOB.guiRoot()
MOB.gui = gui
function MOB.square(root) -- v36 SQUARE: no rounded corners anywhere, every stroke gets sharp mitered joints
local function fix(o)
if o:IsA("UICorner") then o:Destroy()
elseif o:IsA("UIStroke") then o.LineJoinMode = Enum.LineJoinMode.Miter end
end
for _, o in ipairs(root:GetDescendants()) do pcall(fix, o) end
root.DescendantAdded:Connect(function(o) pcall(fix, o) end)
end
MOB.square(gui)
local DESIGN_W, DESIGN_H = 520, 460 -- v36: wider window (sidebar layout)
function MOB.fit() -- auto scale: the window grows / shrinks to fit any screen (phone, tablet, small or huge monitor)
local v = MOB.vps()
local fitS = math.min((v.X - 16) / DESIGN_W, (v.Y - 56) / DESIGN_H) -- never bigger than the screen
local refS = math.min(v.X / 1920, v.Y / 1080) * 1.4 -- v36: scales with the screen's resolution (1080p = 1.4, 4K = 2.2+, small laptops shrink)
local s = math.min(math.min(fitS, refS) * (MOB.userScale or 1), fitS) -- the window can never be sized past the screen
return math.clamp(s, 0.4, IS_TOUCH and 1.4 or 2.4)
end
local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(DESIGN_W, DESIGN_H)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Parent = gui
main.Active = true
local stroke = block(main, 4)
do -- hard pixel drop shadow behind the window (created first so it sits underneath)
local sdw = Instance.new("Frame")
sdw.Name = "HH_Shadow"
sdw.AnchorPoint = Vector2.new(0.5, 0.5)
sdw.BackgroundColor3 = Color3.new(0, 0, 0)
sdw.BackgroundTransparency = 0.45
sdw.BorderSizePixel = 0
sdw.Active = false
sdw.Visible = false
sdw.Parent = gui
MOB.shadow = sdw
main.Parent = nil
main.Parent = gui -- re-parent so the window draws above the shadow
end
do
local mg = Instance.new("UIGradient")
mg.Rotation = 90
mg.Color = ColorSequence.new(Color3.fromRGB(24, 24, 24), Color3.fromRGB(11, 11, 11))
mg.Parent = main
end
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 40)
bar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
bar.BorderSizePixel = 0
bar.Active = true
bar.Parent = main
do
local bgGrad = Instance.new("UIGradient")
bgGrad.Rotation = 90
bgGrad.Color = ColorSequence.new(Color3.fromRGB(44, 44, 44), Color3.fromRGB(22, 22, 22))
bgGrad.Parent = bar
end
do -- rounded title bar with an accent underline
local ln = Instance.new("Frame")
ln.Size = UDim2.new(1, 0, 0, 2)
ln.Position = UDim2.new(0, 0, 1, -2)
acc(ln)
ln.BorderSizePixel = 0
ln.Active = false
ln.Parent = bar
end
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -150, 1, 0)
title.Position = UDim2.fromOffset(8, 0)
title.BackgroundTransparency = 1
title.Text = "REBORN V" .. HH_UPDATE.version .. "  //  HEH HEH MENU"
title.Font = FONT
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = WHITE
title.TextScaled = true
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 18, 9 c.Parent = title end
title.Parent = bar
title.Position = UDim2.fromOffset(46, 3)
title.Size = UDim2.new(1, -216, 0, 22)
do -- v36.1: emblem + credit line in the title bar
local em = Instance.new("Frame")
em.Position = UDim2.fromOffset(9, 6)
em.Size = UDim2.fromOffset(28, 28)
acc(em)
em.BorderSizePixel = 0
em.Active = false
em.ZIndex = 3
em.Parent = bar
local inn = Instance.new("Frame")
inn.Position = UDim2.fromOffset(2, 2)
inn.Size = UDim2.fromOffset(24, 24)
inn.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
inn.BorderSizePixel = 0
inn.Active = false
inn.ZIndex = 4
inn.Parent = em
for r, row in ipairs({ "11110", "10001", "10001", "11110", "10100", "10010", "10001" }) do
for c = 1, 5 do
if string.sub(row, c, c) == "1" then
local px = Instance.new("Frame")
px.Position = UDim2.fromOffset(4 + (c - 1) * 3, 2 + (r - 1) * 3)
px.Size = UDim2.fromOffset(3, 3)
if c == 1 then acc(px) else px.BackgroundColor3 = WHITE end
px.BorderSizePixel = 0
px.Active = false
px.ZIndex = 5
px.Parent = inn
end
end
end
local sub = Instance.new("TextLabel")
sub.Position = UDim2.fromOffset(46, 25)
sub.Size = UDim2.new(1, -216, 0, 12)
sub.BackgroundTransparency = 1
sub.Font = FONT
sub.TextSize = 11
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = Color3.fromRGB(150, 150, 168)
sub.Text = MOB.CREDIT
MOB.regCredit(sub, true)
sub.ZIndex = 3
sub.Parent = bar
end
local function barBtn(text, x, color)
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(30, 30)
b.Position = UDim2.new(1, x, 0, 5)
b.BackgroundColor3 = color
b.BorderSizePixel = 0
b.Text = text
b.Font = FONT
b.TextSize = 20
b.TextColor3 = WHITE
b.Parent = bar
block(b, 2)
return b
end
local minBtn = barBtn("-", -70, OFF)
local closeBtn = barBtn("X", -36, Color3.fromRGB(200, 30, 30))
MOB.findBtn = barBtn("SEARCH", -144, OFF)
MOB.findBtn.Size = UDim2.fromOffset(68, 30)
MOB.findBtn.TextSize = 13
MOB.findBtn.TextScaled = true
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 13, 7 c.Parent = MOB.findBtn end
do -- v36 REBORN window dressing (all blocky, all theme-aware)
bar.ClipsDescendants = true
for k = 0, -1 do -- (slanted hazard stripes removed: flat bar)
local st = Instance.new("Frame")
st.Size = UDim2.fromOffset(9, 80)
st.AnchorPoint = Vector2.new(0.5, 0.5)
st.Position = UDim2.fromOffset(k * 34 + 6, 20)
st.Rotation = 30
st.BackgroundColor3 = Color3.new(1, 1, 1)
st.BackgroundTransparency = 0.94
st.BorderSizePixel = 0
st.Active = false
st.ZIndex = 0
st.Parent = bar
end
local sc = Instance.new("Frame") -- a bright block that sweeps along the accent line forever
sc.Size = UDim2.fromOffset(56, 2)
sc.Position = UDim2.new(0, -60, 1, -2)
sc.BackgroundColor3 = Color3.new(1, 1, 1)
sc.BorderSizePixel = 0
sc.Active = false
sc.ZIndex = 4
sc.Parent = bar
MOB.TS:Create(sc, TweenInfo.new(2.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.new(1, 4, 1, -2) }):Play()
local inner = Instance.new("Frame") -- thin inner frame line = double border
inner.Name = "HH_Inner"
inner.Size = UDim2.new(1, -8, 1, -8)
inner.Position = UDim2.fromOffset(4, 4)
inner.BackgroundTransparency = 1
inner.BorderSizePixel = 0
inner.Active = false
inner.ZIndex = 6
inner.Parent = main
block(inner, 1, Color3.fromRGB(70, 70, 70))
for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do -- chunky corner brackets
for j = 1, 2 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(c[1], c[2])
f.Position = UDim2.new(c[1], c[1] == 0 and 2 or -2, c[2], c[2] == 0 and 2 or -2)
f.Size = j == 1 and UDim2.fromOffset(18, 4) or UDim2.fromOffset(4, 18)
acc(f)
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 8
f.Name = "HH_Bracket"
f.Parent = main
end
end
end
local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -40)
body.Position = UDim2.fromOffset(0, 40)
body.BackgroundTransparency = 1
body.Parent = main
local side = Instance.new("Frame") -- v36 REBORN: sidebar navigation
side.Name = "HH_Side"
side.Position = UDim2.fromOffset(4, 4)
side.Size = UDim2.new(0, 112, 1, -8)
side.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
side.BorderSizePixel = 0
side.ClipsDescendants = true
side.Parent = body
block(side, 2)
do
local sg = Instance.new("UIGradient")
sg.Rotation = 90
sg.Color = ColorSequence.new(Color3.fromRGB(26, 26, 26), Color3.fromRGB(12, 12, 12))
sg.Parent = side
for k = 1, 7 do -- data-stream blocks drifting up behind the tabs
local dq = Instance.new("Frame")
local sz = 3 + (k % 3) * 2
dq.Size = UDim2.fromOffset(sz, sz)
acc(dq)
dq.BackgroundTransparency = 0.72
dq.BorderSizePixel = 0
dq.Active = false
dq.ZIndex = 0
dq.Rotation = 0
dq.Parent = side
task.spawn(function()
task.wait(k * 0.45)
while side.Parent do
local x = 0.08 + ((k * 0.137 + math.random() * 0.2) % 0.84)
dq.Position = UDim2.new(x, 0, 1, 6)
local tw = MOB.TS:Create(dq, TweenInfo.new(5 + k * 0.6, Enum.EasingStyle.Linear), { Position = UDim2.new(x, 0, 0, -8) })
tw:Play()
tw.Completed:Wait()
end
end)
end
end
do
local hdr = Instance.new("Frame")
hdr.Size = UDim2.new(1, -8, 0, 26)
hdr.Position = UDim2.fromOffset(4, 4)
acc(hdr)
hdr.BorderSizePixel = 0
hdr.ClipsDescendants = true
hdr.ZIndex = 2
hdr.Parent = side
block(hdr, 2)
local ht = Instance.new("TextLabel")
ht.Size = UDim2.fromScale(1, 1)
ht.BackgroundTransparency = 1
ht.Font = FONT
ht.Text = "REBORN"
ht.TextColor3 = BLACK
ht.TextScaled = true
ht.ZIndex = 3
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 18, 8 c.Parent = ht end
ht.Parent = hdr
local shn = Instance.new("Frame")
shn.Size = UDim2.new(0, 22, 1, 0)
shn.Position = UDim2.new(0, -26, 0, 0)
shn.BackgroundColor3 = WHITE
shn.BackgroundTransparency = 0.55
shn.BorderSizePixel = 0
shn.Rotation = 0
shn.ZIndex = 4
shn.Parent = hdr
MOB.TS:Create(shn, TweenInfo.new(1.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.new(1, 4, 0, 0) }):Play()
end
local tabBar = Instance.new("ScrollingFrame")
tabBar.Size = UDim2.new(1, -8, 1, -98)
tabBar.Position = UDim2.fromOffset(4, 34)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 3
tabBar.ScrollBarImageColor3 = Color3.fromRGB(200, 200, 200)
tabBar.ScrollingDirection = Enum.ScrollingDirection.Y
tabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabBar.CanvasSize = UDim2.new()
tabBar.ZIndex = 2
tabBar.Parent = side
local tl = Instance.new("UIListLayout")
tl.FillDirection = Enum.FillDirection.Vertical
tl.SortOrder = Enum.SortOrder.LayoutOrder
tl.Padding = UDim.new(0, 3)
tl.Parent = tabBar
do -- live stats footer: FPS / ping / username
local ft = Instance.new("Frame")
ft.Position = UDim2.new(0, 4, 1, -60)
ft.Size = UDim2.new(1, -8, 0, 56)
ft.BackgroundColor3 = Color3.fromRGB(9, 9, 9)
ft.Name = "HH_Foot"
ft.BorderSizePixel = 0
ft.ZIndex = 2
ft.Parent = side
block(ft, 2)
local function ftl(y, size)
local l = Instance.new("TextLabel")
l.Position = UDim2.fromOffset(6, y)
l.Size = UDim2.new(1, -10, 0, 16)
l.BackgroundTransparency = 1
l.Font = FONT
l.TextSize = size
l.TextXAlignment = Enum.TextXAlignment.Left
l.TextColor3 = Color3.fromRGB(190, 190, 200)
l.TextTruncate = Enum.TextTruncate.AtEnd
l.ZIndex = 3
l.Parent = ft
return l
end
local fpsL, pingL, userL = ftl(3, 14), ftl(20, 14), ftl(37, 13)
local lp = game:GetService("Players").LocalPlayer
userL.Text = "> " .. tostring(lp and lp.Name or "player")
userL.TextColor3 = Color3.fromRGB(140, 140, 155)
fpsL.Text, pingL.Text = "FPS --", "PING --"
local beats = 0
local hbc = RunService.Heartbeat:Connect(function() beats += 1 end)
gui.Destroying:Connect(function() hbc:Disconnect() end)
task.spawn(function()
while gui.Parent do
task.wait(0.5)
local fps = beats * 2
beats = 0
fpsL.Text = "FPS " .. fps
fpsL.TextColor3 = fps >= 50 and Color3.fromRGB(110, 255, 140) or (fps >= 30 and Color3.fromRGB(255, 220, 90) or Color3.fromRGB(255, 100, 100))
local ok, ping = pcall(function() return math.floor(lp:GetNetworkPing() * 2000 + 0.5) end)
if ok then
pingL.Text = "PING " .. ping .. "ms"
pingL.TextColor3 = ping <= 90 and Color3.fromRGB(110, 255, 140) or (ping <= 180 and Color3.fromRGB(255, 220, 90) or Color3.fromRGB(255, 100, 100))
end
end
end)
end
MOB.search = Instance.new("TextBox")
MOB.search.Position = UDim2.fromOffset(124, 4)
MOB.search.Size = UDim2.new(1, -128, 0, 30)
MOB.search.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MOB.search.BorderSizePixel = 0
MOB.search.PlaceholderText = "> search everything in the menu..."
MOB.search.Text = ""
MOB.search.ClearTextOnFocus = false
MOB.search.Font = FONT
MOB.search.TextSize = 16
MOB.search.TextColor3 = WHITE
MOB.search.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
MOB.search.Visible = false
MOB.search.Parent = body
block(MOB.search, 2)
local pages, tabButtons = {}, {}
local showRigPrompt
local currentTab = "Move"
local function selectTab(name)
if MOB.clearSearch then MOB.clearSearch() end
currentTab = name
if name == "Command Center" and MOB.CC and MOB.CC.build then task.defer(MOB.CC.build) end -- v36.43: always shows fresh favorites / recents
for n, p in pairs(pages) do
local was = p.Visible
p.Visible = (n == name)
if n == name and not was then
p.CanvasPosition = Vector2.zero
local py = p.Position.Y.Offset
p.Position = UDim2.fromOffset(140, py)
MOB.TS:Create(p, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(124, py) }):Play()
end
end
for n, b in pairs(tabButtons) do
if MOB.tabHover and MOB.tabHover[n] then MOB.tabHover[n]() end -- v36.3 fix: a running hover tween used to repaint the tab you just selected
b.BackgroundColor3 = (n == name) and ACCENT or Color3.fromRGB(30, 30, 35)
local sk = b:FindFirstChildOfClass("UIStroke")
if sk then sk.Color = BLACK sk.Thickness = 2 end
b.TextColor3 = (n == name) and BLACK or WHITE
local ar = b:FindFirstChild("TabArrow", true)
if ar then
local on = (n == name)
if on and not ar.Visible and MOB.fxOn and (MOB.fxK or 1) > 0 then
ar.Position = UDim2.new(1, 8, 0.5, 0)
MOB.TS:Create(ar, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -4, 0.5, 0) }):Play()
elseif not on or not ar.Visible then
ar.Position = UDim2.new(1, -4, 0.5, 0)
end
ar.Visible = on
end
end
if MOB.tabFlash then MOB.tabFlash(tabButtons[name]) end
if MOB.pageSweep then MOB.pageSweep() end
if name == "Anims" and showRigPrompt then showRigPrompt(false) end
if name == "Notifications" and MOB.NC and MOB.NC.open then MOB.NC.open() end
if name == "Dev Console" and MOB.dev and MOB.dev.refresh then MOB.dev.refresh() end
end
local function newTab(name)
local b = Instance.new("TextButton")
b.Size = UDim2.new(1, -6, 0, 28)
b.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
b.BorderSizePixel = 0
b.Text = name
b.Font = FONT
b.TextSize = 15
b.TextColor3 = WHITE
b.TextScaled = true
b.ZIndex = 2
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 15, 7 c.Parent = b end
b.Parent = tabBar
block(b, 2)
MOB.shine(b)
MOB.bevel(b)
b.MouseEnter:Connect(function() sfx("hover") end)
b.Activated:Connect(function() sfx("tab") selectTab(name) if MOB.fxOn then MOB.uiPixels(b, ACCENT) end end)
tabButtons[name] = b
do -- v36.1 look: left-aligned tab, hover tint, arrow marker on the selected tab
b.TextXAlignment = Enum.TextXAlignment.Left
local tp = Instance.new("UIPadding")
tp.PaddingLeft = UDim.new(0, 8)
tp.PaddingRight = UDim.new(0, 20) -- v39.00: the arrow / badge live in this strip, the text never reaches it
tp.Parent = b
local tabDeco = MOB.unpad(b, 8, 20) -- v36.32: shine / bevel frames now cover the whole tab (the padding used to shrink them)
local ar = Instance.new("TextLabel")
ar.Name = "TabArrow"
ar.AnchorPoint = Vector2.new(1, 0.5)
ar.Position = UDim2.new(1, -4, 0.5, 0)
ar.Size = UDim2.fromOffset(12, 16)
ar.BackgroundTransparency = 1
ar.Font = FONT
ar.TextSize = 16
ar.Text = ">"
ar.TextColor3 = BLACK
ar.Visible = false
ar.ZIndex = b.ZIndex + 3
ar.Parent = tabDeco -- v39.00: UIPadding shifted the arrow onto the text; the unpadded Deco layer keeps it at the true right edge
local htw
local function hov(c, t)
if htw then htw:Cancel() end
htw = MOB.TS:Create(b, TweenInfo.new(t), { BackgroundColor3 = c })
htw:Play()
end
MOB.tabHover = MOB.tabHover or {}
MOB.tabHover[name] = function() if htw then htw:Cancel() htw = nil end end
b.MouseEnter:Connect(function()
if currentTab ~= name then hov(Color3.fromRGB(48, 48, 58), 0.12) end
end)
b.MouseLeave:Connect(function()
if currentTab ~= name then hov(Color3.fromRGB(30, 30, 35), 0.15) end
end)
end
local p = Instance.new("ScrollingFrame")
p.Size = UDim2.new(1, -16, 1, -50)
p.Position = UDim2.fromOffset(8, 44)
p.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
p.BorderSizePixel = 0
p.ScrollBarThickness = 6
p.ScrollBarImageColor3 = ACCENT
p.ScrollBarThickness = 8
do local pg = Instance.new("UIGradient") pg.Rotation = 90 pg.Color = ColorSequence.new(Color3.fromRGB(34, 34, 34), Color3.fromRGB(20, 20, 20)) pg.Parent = p end
p.AutomaticCanvasSize = Enum.AutomaticSize.Y
p.ScrollingDirection = Enum.ScrollingDirection.Y -- v37.96: no sideways wobble
p.CanvasSize = UDim2.new()
p.Visible = false
p.Parent = body
block(p, 2)
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 4)
pad.PaddingLeft = UDim.new(0, 4)
pad.PaddingBottom = UDim.new(0, 4)
pad.Parent = p
local l = Instance.new("UIListLayout")
l.Padding = UDim.new(0, 5)
l.SortOrder = Enum.SortOrder.LayoutOrder
l.Parent = p
do -- keep widgets in the order they were created (rebuilt rows keep their slot)
local ROWS = { SongRow = true, PlayerRow = true, ScriptRow = true, TrollRow = true }
local cnt, slots = 0, {}
p.ChildAdded:Connect(function(c)
if not c:IsA("GuiObject") then return end
if ROWS[c.Name] then
local sl = slots[c.Name]
if not sl then
cnt += 1
sl = { cnt, 0 }
slots[c.Name] = sl
end
sl[2] += 1
c.LayoutOrder = sl[1] * 100000 + sl[2]
else
cnt += 1
c.LayoutOrder = cnt * 100000
end
end)
end
pages[name] = p
MOB.layoutPage(p)
return p
end
MOB.ccP = newTab("Command Center") -- v36.43: favorites, recently used, PC controls
local moveP = newTab("Move")
local visualP = newTab("Visual")
MOB.espP = newTab("ESP")
local funP = newTab("Fun")
local destrP = newTab("Destructive Fun")
local toolsP = newTab("Tools")
local shaderP = newTab("Shaders")
local musicP = newTab("Music")
local playersP = newTab("Players")
local trollP = newTab("Troll")
local animP = newTab("Anims")
local execP = newTab("Exec")
local gamesP = newTab("Games")
MOB.extraGP = newTab("Extra Games") -- v37.79: more game tools (Damage Aura)
MOB.opP = newTab("VERY OP") -- v37.97: three very strong mods the server can see
MOB.srvP = newTab("Server Finder") -- v37.98: find / join servers by ping, players, FPS, or join a user
local extraP = newTab("Extra")
MOB.perfP = newTab("Performance") -- v37.64: third from the bottom (RAM, FPS, ping and more)
MOB.profileP = newTab("Profile Manager") -- v36.32: second from the bottom
MOB.ncP = newTab("Notifications")
local settingsP = newTab("Settings")
MOB.devP = newTab("Dev Console")
MOB.logP = newTab("Update Log") -- v37.74: the very last tab
local THEMES = {
{ "Red", Color3.fromRGB(230, 40, 40) },
{ "Orange", Color3.fromRGB(255, 120, 0) },
{ "Yellow", Color3.fromRGB(255, 210, 0) },
{ "Green", Color3.fromRGB(0, 200, 70) },
{ "Blue", Color3.fromRGB(40, 120, 255) },
{ "Purple", Color3.fromRGB(150, 60, 230) },
{ "Pink", Color3.fromRGB(255, 130, 190) },
{ "Hot Pink", Color3.fromRGB(255, 50, 140) },
{ "Magenta", Color3.fromRGB(220, 60, 220) },
{ "Lavender", Color3.fromRGB(180, 160, 255) },
{ "Sky Blue", Color3.fromRGB(110, 200, 255) },
{ "Cyan", Color3.fromRGB(0, 230, 230) },
{ "Teal", Color3.fromRGB(0, 190, 160) },
{ "Mint", Color3.fromRGB(130, 255, 190) },
{ "Lime", Color3.fromRGB(160, 240, 40) },
{ "Gold", Color3.fromRGB(255, 185, 30) },
{ "Coral", Color3.fromRGB(255, 110, 90) },
{ "Peach", Color3.fromRGB(255, 180, 140) },
{ "White", Color3.fromRGB(235, 235, 235) },
{ "Crimson", Color3.fromRGB(190, 20, 40) }, { "Blood", Color3.fromRGB(150, 0, 20) },
{ "Ember", Color3.fromRGB(255, 80, 20) }, { "Lava", Color3.fromRGB(255, 60, 0) },
{ "Sunset", Color3.fromRGB(255, 95, 110) }, { "Amber", Color3.fromRGB(255, 160, 0) },
{ "Banana", Color3.fromRGB(255, 240, 120) }, { "Cyberpunk", Color3.fromRGB(252, 238, 10) },
{ "Neon Green", Color3.fromRGB(57, 255, 20) }, { "Toxic", Color3.fromRGB(140, 255, 0) },
{ "Matrix", Color3.fromRGB(0, 255, 65) }, { "Emerald", Color3.fromRGB(20, 170, 100) },
{ "Ocean", Color3.fromRGB(0, 110, 200) }, { "Neon Blue", Color3.fromRGB(0, 160, 255) },
{ "Ice", Color3.fromRGB(170, 235, 255) }, { "Arctic", Color3.fromRGB(200, 245, 255) },
{ "Royal", Color3.fromRGB(65, 60, 220) }, { "Indigo", Color3.fromRGB(90, 70, 200) },
{ "Violet", Color3.fromRGB(170, 90, 255) }, { "Void", Color3.fromRGB(110, 0, 255) },
{ "Grape", Color3.fromRGB(120, 40, 160) }, { "Rose", Color3.fromRGB(255, 90, 130) },
{ "Sakura", Color3.fromRGB(255, 170, 200) }, { "Bubblegum", Color3.fromRGB(255, 120, 220) },
{ "Vaporwave", Color3.fromRGB(255, 113, 206) }, { "Silver", Color3.fromRGB(190, 195, 205) },
{ "Steel", Color3.fromRGB(120, 140, 160) },
{ "Sapphire", Color3.fromRGB(15, 82, 186) }, { "Jade", Color3.fromRGB(0, 168, 107) }, { "Ruby Red", Color3.fromRGB(224, 17, 95) },
{ "Copper", Color3.fromRGB(205, 127, 50) }, { "Bronze", Color3.fromRGB(176, 120, 60) }, { "Rust", Color3.fromRGB(183, 65, 14) },
{ "Neon Pink", Color3.fromRGB(255, 20, 200) }, { "Electric Purple", Color3.fromRGB(191, 0, 255) }, { "Orchid", Color3.fromRGB(218, 112, 214) },
{ "Peacock", Color3.fromRGB(0, 140, 160) }, { "Seafoam", Color3.fromRGB(120, 230, 200) }, { "Cotton Candy", Color3.fromRGB(255, 188, 217) },
{ "Lemonade", Color3.fromRGB(255, 250, 90) }, { "Smoke", Color3.fromRGB(150, 150, 160) }, { "Midnight Blue", Color3.fromRGB(30, 50, 160) },
{ "Rainbow" },
}
do -- v36.3: Custom colour + animated palette themes (they cycle through their colours; speed is adjustable)
local C = Color3.fromRGB
MOB.customT = { "Custom", C(store.get("customR", 255), store.get("customG", 120), store.get("customB", 0)) }
table.insert(THEMES, MOB.customT)
local function pal(name, ...) table.insert(THEMES, { name, nil, { ... } }) end
pal("Fire", C(255, 230, 80), C(255, 120, 0), C(220, 30, 10))
pal("Aurora", C(60, 255, 150), C(40, 220, 255), C(160, 90, 255))
pal("Ocean Wave", C(0, 110, 200), C(0, 230, 230), C(170, 235, 255))
pal("Candy", C(255, 120, 220), C(110, 200, 255), C(255, 235, 120))
pal("Galaxy", C(110, 0, 255), C(255, 50, 140), C(40, 120, 255))
pal("Gold Shine", C(255, 185, 30), C(255, 245, 170), C(255, 185, 30))
pal("Toxic Pulse", C(57, 255, 20), C(20, 120, 10))
pal("Sakura Fade", C(255, 170, 200), C(255, 255, 255), C(255, 90, 130))
pal("Ice Fire", C(0, 200, 255), C(255, 80, 20))
pal("Synthwave", C(255, 50, 200), C(80, 60, 255), C(0, 230, 255))
pal("Sunset Drive", C(255, 200, 60), C(255, 90, 110), C(150, 60, 230))
pal("Deep Space", C(30, 40, 160), C(150, 60, 230), C(255, 90, 200))
pal("Emerald Flow", C(0, 200, 110), C(130, 255, 190), C(0, 140, 120))
pal("Electric Storm", C(255, 255, 255), C(80, 140, 255), C(150, 60, 255))
pal("Lava Lamp", C(255, 60, 0), C(255, 170, 0), C(220, 30, 120))
pal("Pastel Dream", C(255, 188, 217), C(190, 170, 255), C(150, 235, 255), C(190, 255, 200))
pal("Blood Moon", C(150, 0, 20), C(255, 60, 40), C(90, 0, 10))
pal("Neon City", C(255, 20, 147), C(0, 255, 255), C(252, 238, 10))
pal("Toxic Rain", C(140, 255, 0), C(0, 200, 120), C(20, 90, 30))
pal("Neon Lights", C(255, 0, 170), C(0, 255, 200), C(120, 0, 255)) -- v38.02: neon / futuristic / clean / colorful additions
pal("Tron", C(0, 238, 255), C(0, 120, 255), C(220, 255, 255))
pal("Holo", C(120, 255, 255), C(180, 140, 255), C(255, 160, 230))
pal("Rainbow Pastel", C(255, 170, 170), C(255, 230, 150), C(170, 255, 190), C(160, 210, 255), C(220, 170, 255))
pal("Chrome", C(255, 255, 255), C(150, 155, 165), C(225, 230, 240))
table.insert(THEMES, { "Clean Blue", C(96, 165, 250) })
table.insert(THEMES, { "Clean Mint", C(110, 231, 183) })
table.insert(THEMES, { "Clean Slate", C(148, 163, 184) })
local tokens = {}
function MOB.saveSoon(k, v) -- one disk write after you stop holding a stepper
tokens[k] = (tokens[k] or 0) + 1
local my = tokens[k]
task.delay(0.5, function() if tokens[k] == my then store.set(k, v) end end)
end
end
local themeName = store.get("menuColor", "Orange")
local themeLabel
local function applyAccent(c)
ACCENT = c
for i = #accented, 1, -1 do
local o = accented[i]
if o.Parent then o.BackgroundColor3 = c else table.remove(accented, i) end
end
if tabButtons[currentTab] then tabButtons[currentTab].BackgroundColor3 = c end
if MOB.findBtn and MOB.searchOn then MOB.findBtn.BackgroundColor3 = c end -- v36.3 fix: SEARCH kept the old colour
for _, sp in pairs(pages) do sp.ScrollBarImageColor3 = c end
end
local function setBorder(c)
stroke.Color = c
title.TextColor3 = c
end
local function setTheme(name)
local found = false
for _, t in ipairs(THEMES) do
if t[1] == name then
found = true
MOB.curPal = nil
if t[2] then applyAccent(t[2]) setBorder(t[2])
elseif t[3] then MOB.curPal = t[3] applyAccent(t[3][1]) setBorder(t[3][1]) end
end
end
if not found then name = "Orange" applyAccent(THEMES[2][2]) setBorder(THEMES[2][2]) end
themeName = name
if themeLabel then themeLabel.Text = "Menu Color: " .. name .. " (tap to change)" end
store.set("menuColor", name)
end
task.spawn(function()
local h, f, ph = 0, 0, 0
while gui.Parent do
local dt = task.wait()
local c
local spd = MOB.themeSpeed or 1
if themeName == "Rainbow" then
h = (h + dt * 0.24 * spd) % 1
c = Color3.fromHSV(h, 0.8, 1)
elseif MOB.curPal then
local p = MOB.curPal
ph = (ph + dt * 0.18 * spd) % 1
local x = ph * #p
local i0 = math.floor(x)
c = p[i0 % #p + 1]:Lerp(p[(i0 + 1) % #p + 1], x - i0)
end
if c then
f += 1
if main.Visible or f % 8 == 0 then setBorder(c) end -- v38.02: no per-frame repaint while hidden
if f % (main.Visible and 4 or 8) == 0 then applyAccent(c) end
end
end
end)

do -- v36.1: window tone, background picture, breathing border, orbiting spark, tab flash
local TS = MOB.TS
local TONES = {
{ "Carbon", Color3.fromRGB(15, 15, 15) }, { "Abyss", Color3.fromRGB(5, 5, 6) },
{ "Slate", Color3.fromRGB(22, 25, 30) }, { "Steel", Color3.fromRGB(30, 34, 40) },
{ "Midnight", Color3.fromRGB(10, 12, 28) }, { "Navy", Color3.fromRGB(8, 20, 42) },
{ "Wine", Color3.fromRGB(32, 8, 14) }, { "Forest", Color3.fromRGB(8, 24, 14) },
{ "Violet Night", Color3.fromRGB(22, 10, 36) }, { "Mocha", Color3.fromRGB(30, 20, 12) },
{ "Ruby", Color3.fromRGB(36, 6, 10) }, { "Plum", Color3.fromRGB(30, 10, 30) }, { "Deep Teal", Color3.fromRGB(6, 26, 28) },
{ "Graphite", Color3.fromRGB(38, 38, 40) }, { "Olive", Color3.fromRGB(24, 26, 10) }, { "Ink Blue", Color3.fromRGB(8, 10, 40) },
{ "Neon Black", Color3.fromRGB(3, 3, 10) }, { "Cyber Blue", Color3.fromRGB(4, 16, 34) }, { "Hologram", Color3.fromRGB(8, 24, 32) },
{ "Frost", Color3.fromRGB(36, 42, 52) }, { "Cloud", Color3.fromRGB(40, 44, 50) },
}
function MOB.hexToC3(hx) -- v38.02: 3 or 6 digit hex -> Color3 (nil if invalid)
hx = string.gsub(tostring(hx or ""), "[^%x]", "")
if #hx == 3 then hx = string.gsub(hx, "(%x)", "%1%1") end
local r, g, b = tonumber(string.sub(hx, 1, 2), 16), tonumber(string.sub(hx, 3, 4), 16), tonumber(string.sub(hx, 5, 6), 16)
if #hx ~= 6 or not r or not g or not b then return nil end
return Color3.fromRGB(r, g, b)
end
function MOB.toneCap(c) -- keep window tones dark enough that white text stays readable
return Color3.new(math.min(c.R, 44 / 255), math.min(c.G, 44 / 255), math.min(c.B, 44 / 255))
end
MOB.customTone = { "Custom Tone", MOB.toneCap(MOB.hexToC3(store.get("toneHex", "14141E")) or Color3.fromRGB(20, 20, 30)) }
table.insert(TONES, MOB.customTone)
MOB.TONES = TONES
MOB.tone = store.get("menuTone", "Carbon")
MOB.bgId = tostring(store.get("bgImageId", ""))
MOB.bgVis = store.get("bgImageVis", 60)
local function tint(c, k) return Color3.new(math.clamp(c.R * k, 0, 1), math.clamp(c.G * k, 0, 1), math.clamp(c.B * k, 0, 1)) end
local img = Instance.new("ImageLabel")
img.Name = "HH_BgImage"
img.Size = UDim2.fromScale(1, 1)
img.BackgroundTransparency = 1
img.BorderSizePixel = 0
img.ScaleType = Enum.ScaleType.Crop
img.ImageTransparency = 1 - MOB.bgVis / 100
img.ZIndex = 0
img.Active = false
img.Visible = false
img.Parent = main
MOB.bgImg = img
function MOB.applyLook()
local base = TONES[1][2]
for _, t in ipairs(TONES) do if t[1] == MOB.tone then base = t[2] end end
local has = img.Visible
main.BackgroundColor3 = WHITE
bar.BackgroundColor3 = WHITE
side.BackgroundColor3 = WHITE
local g = main:FindFirstChildOfClass("UIGradient")
if g then g.Color = ColorSequence.new(tint(base, 1.6), tint(base, 0.73)) end
g = bar:FindFirstChildOfClass("UIGradient")
if g then g.Color = ColorSequence.new(tint(base, 2.9), tint(base, 1.45)) end
g = side:FindFirstChildOfClass("UIGradient")
if g then g.Color = ColorSequence.new(tint(base, 1.73), tint(base, 0.8)) end
side.BackgroundTransparency = has and 0.35 or 0
for _, pg in pairs(pages) do
pg.BackgroundColor3 = WHITE
pg.BackgroundTransparency = has and 0.3 or 0
local pgg = pg:FindFirstChildOfClass("UIGradient")
if pgg then pgg.Color = ColorSequence.new(tint(base, 2.27), tint(base, 1.33)) end
end
local ft = side:FindFirstChild("HH_Foot")
if ft then ft.BackgroundColor3 = tint(base, 0.6) end
end
function MOB.setTone(name)
local found = false
for _, t in ipairs(TONES) do if t[1] == name then found = true end end
if not found then name = "Carbon" end
MOB.tone = name
store.set("menuTone", name)
if MOB.toneLabel then MOB.toneLabel.Text = "Window Tone: " .. name .. " (tap to change)" end
MOB.applyLook()
end
function MOB.setBgVis(v)
MOB.bgVis = v
store.set("bgImageVis", v)
img.ImageTransparency = 1 - v / 100
end
function MOB.setBgImage(id)
local s = string.gsub(tostring(id or ""), "%D", "")
MOB.bgId = s
store.set("bgImageId", s)
if s == "" then
img.Visible = false
img.Image = ""
else
img.Image = "rbxassetid://" .. s
img.Visible = true
task.delay(3, function() -- decal ids need the thumbnail route; fall back if the direct id never loaded
if MOB.bgId == s and img.Parent and not img.IsLoaded then
img.Image = "rbxthumb://type=Asset&id=" .. s .. "&w=420&h=420"
end
end)
end
MOB.applyLook()
end
function MOB.tabFlash(b)
if not b then return end
local f = Instance.new("Frame")
f.Size = UDim2.fromScale(1, 1)
f.BackgroundColor3 = WHITE
f.BackgroundTransparency = 0.35
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = b.ZIndex + 3
f.Parent = b:FindFirstChild("Deco") or b
TS:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
Debris:AddItem(f, 0.35)
end
TS:Create(stroke, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.45 }):Play()
local W, H = DESIGN_W, DESIGN_H
local PER = 2 * (W + H)
local trail = {}
for i = 1, 8 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Size = UDim2.fromOffset(11 - i, 11 - i)
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 9
f.Name = "HH_Spark"
f.BackgroundTransparency = (i - 1) * 0.11
if i == 1 then f.BackgroundColor3 = WHITE else acc(f) end
f.Parent = main
trail[i] = f
end
local function perim(d)
d = d % PER
if d < W then return d, 3 end
if d < W + H then return W - 3, d - W end
if d < 2 * W + H then return W - (d - W - H), H - 3 end
return 3, H - (d - 2 * W - H)
end
task.spawn(function()
local dist = 0
while gui.Parent do
local dt = task.wait()
if main.Visible and MOB.sparkOn ~= false then
dist += dt * 380
for i, f in ipairs(trail) do
local x, y = perim(dist - (i - 1) * 9)
f.Position = UDim2.fromOffset(x, y)
end
end
end
end)
end
do -- v36.1: accent glow behind the window + a sweep line whenever you change tab
local sdw = MOB.shadow
if sdw then
local gl = Instance.new("Frame")
gl.Name = "HH_Glow"
gl.AnchorPoint = Vector2.new(0.5, 0.5)
gl.Position = UDim2.fromScale(0.5, 0.5)
gl.BorderSizePixel = 0
gl.Active = false
gl.ZIndex = 0
acc(gl)
gl.Parent = sdw
MOB.glow = gl
function MOB.setGlow(v) -- v36.3: adjustable window glow (0 = off)
v = math.clamp(v, 0, 100)
MOB.glowV = v
if MOB.glowTw then MOB.glowTw:Cancel() end
local k = v / 35
local lo, hi = math.clamp(1 - 0.14 * k, 0, 1), math.clamp(1 - 0.05 * k, 0, 1)
gl.Size = UDim2.new(1, 10 + v * 0.3, 1, 10 + v * 0.3)
gl.BackgroundTransparency = lo
MOB.glowTw = MOB.TS:Create(gl, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = hi })
MOB.glowTw:Play()
end
MOB.setGlow(store.get("glowV", 35))
end
function MOB.pageSweep()
local f = Instance.new("Frame")
f.Position = UDim2.fromOffset(124, 40)
f.Size = UDim2.fromOffset(0, 3)
f.BackgroundColor3 = ACCENT
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 5
f.Parent = body
MOB.TS:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(1, -132, 0, 3) }):Play()
task.delay(0.3, function() MOB.TS:Create(f, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play() end)
Debris:AddItem(f, 0.65)
end
end
do
local dragging, startIn, startC
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
bar.InputBegan:Connect(function(i)
if isPress(i) then
dragging, startIn = i, i.Position
startC = main.AbsolutePosition + main.AbsoluteSize / 2
end
end)
MOB.uiSig(UIS.InputChanged):Connect(function(i)
if not dragging then return end
if i == dragging or (dragging.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
local d = i.Position - startIn
local v = gui.AbsoluteSize
local sx, sy = main.AbsoluteSize.X, main.AbsoluteSize.Y
local cx = math.clamp(startC.X + d.X, 80 - sx / 2, math.max(80 - sx / 2, v.X - 80 + sx / 2))
local cy = math.clamp(startC.Y + d.Y, sy / 2, math.max(sy / 2, v.Y - 50 + sy / 2))
main.Position = UDim2.fromScale(cx / v.X, cy / v.Y)
end
end)
MOB.uiSig(UIS.InputEnded):Connect(function(i)
if dragging and (i == dragging or (isPress(i) and dragging.UserInputType == Enum.UserInputType.MouseButton1)) then
dragging = nil
end
end)
end
local fullSize = main.Size
local minimized = false
minBtn.Activated:Connect(function()
minimized = not minimized
sfx(minimized and "minimize" or "maximize")
body.Visible = not minimized
local v = gui.AbsoluteSize
local k = main:FindFirstChildOfClass("UIScale")
local dy = ((fullSize.Y.Offset - 40) / 2) * (k and k.Scale or 1)
main.Size = minimized and UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 40) or fullSize
main.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset, main.Position.Y.Scale + (minimized and -dy or dy) / v.Y, main.Position.Y.Offset)
minBtn.Text = minimized and "+" or "-"
end)
local hh = Instance.new("TextButton")
hh.Size = UDim2.fromOffset(46, 46)
hh.Position = UDim2.fromOffset(10, 10)
acc(hh)
hh.BorderSizePixel = 0
hh.Text = "HH"
hh.Font = FONT
hh.TextSize = 22
hh.TextColor3 = WHITE
hh.TextScaled = true
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 22, 10 c.Parent = hh end
hh.Parent = gui
do -- v36: the HH button gets a spinning black/white checker border
local hst = block(hh, 3, WHITE)
local hg2 = Instance.new("UIGradient")
hg2.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.249, WHITE),
ColorSequenceKeypoint.new(0.25, BLACK), ColorSequenceKeypoint.new(0.499, BLACK),
ColorSequenceKeypoint.new(0.5, WHITE), ColorSequenceKeypoint.new(0.749, WHITE),
ColorSequenceKeypoint.new(0.75, BLACK), ColorSequenceKeypoint.new(1, BLACK),
})
hg2.Parent = hst
task.spawn(function()
while gui.Parent do
hg2.Rotation = (hg2.Rotation + 2) % 360
task.wait()
end
end)
end
function MOB.hhFit(k) -- the HH button grows / shrinks with the menu
local s = math.floor(46 * math.clamp(k, 0.85, 1.3) + 0.5)
hh.Size = UDim2.fromOffset(s, s)
end
MOB.hhFit(MOB.fit())
hh.Activated:Connect(function()
if MOB.hhMoved then MOB.hhMoved = false return end
MOB.setMenu(not main.Visible)
end)
do -- the HH button can be dragged anywhere (a tap still opens the menu)
local d
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
hh.InputBegan:Connect(function(i)
if isPress(i) then
MOB.hhMoved = false
d = { s = i.Position, x = hh.Position.X.Offset, y = hh.Position.Y.Offset, moved = false }
end
end)
MOB.uiSig(UIS.InputChanged):Connect(function(i)
if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
local delta = i.Position - d.s
if delta.Magnitude > 10 then d.moved = true MOB.hhMoved = true end
if d.moved then
local v = MOB.vps()
local hs = hh.AbsoluteSize.X
hh.Position = UDim2.fromOffset(math.clamp(d.x + delta.X, 0, math.max(0, v.X - hs)), math.clamp(d.y + delta.Y, 0, math.max(0, v.Y - hs - 44)))
end
end
end)
MOB.uiSig(UIS.InputEnded):Connect(function(i)
if d and isPress(i) then d = nil end
end)
end
closeBtn.Activated:Connect(function() MOB.setMenu(false) end)
MOB.uiSig(UIS.InputBegan):Connect(function(i, gp)
if not gp and MOB.ready and i.KeyCode == Enum.KeyCode.RightShift then MOB.setMenu(not main.Visible) end
end)
do
local box = MOB.search
-- v36.4 SEARCH: looks through EVERYTHING in the menu (every tab: buttons, toggles, steppers, dropdowns, labels, boxes), not just the open tab.
-- Matches show up as a list "TAB > item"; tapping one opens that tab, scrolls to the item and flashes it.
local res = Instance.new("ScrollingFrame")
res.Name = "HH_SearchResults"
res.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
res.BorderSizePixel = 0
res.ScrollBarThickness = 8
res.ScrollBarImageColor3 = ACCENT
res.AutomaticCanvasSize = Enum.AutomaticSize.Y
res.CanvasSize = UDim2.new()
res.ZIndex = 30
res.Visible = false
res.Parent = body
block(res, 2)
do
local rp = Instance.new("UIPadding")
rp.PaddingTop, rp.PaddingLeft, rp.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4)
rp.Parent = res
local rl = Instance.new("UIListLayout")
rl.Padding = UDim.new(0, 4)
rl.SortOrder = Enum.SortOrder.LayoutOrder
rl.Parent = res
end
MOB.results = res
MOB.layoutPage(res)
MOB.empty = Instance.new("TextLabel")
MOB.empty.Position = UDim2.fromOffset(124, 60)
MOB.empty.Size = UDim2.new(1, -140, 0, 70)
MOB.empty.TextWrapped = true
MOB.empty.TextYAlignment = Enum.TextYAlignment.Top
MOB.empty.BackgroundTransparency = 1
MOB.empty.Font = FONT
MOB.empty.TextSize = 16
MOB.empty.TextColor3 = Color3.fromRGB(160, 160, 170)
MOB.empty.Text = "Nothing in the menu matches that"
MOB.empty.ZIndex = 40
MOB.empty.Visible = false
MOB.empty.Parent = body
local function esc(t) return (string.gsub(string.gsub(string.gsub(t, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")) end
local function tidy(t) -- single line, no ": ON" / ": OFF" tail
t = string.gsub(t, "%s+", " ")
t = string.gsub(t, ": [OoNnFf][NnFf]?[Ff]?$", "")
t = string.gsub(t, "^%s+", "")
t = string.gsub(t, "%s+$", "")
if #t > 70 then t = string.sub(t, 1, 67) .. "..." end
return t
end
local function flash(row)
if not (row and row.Parent) then return end
local hl = Instance.new("Frame")
hl.Size = UDim2.fromScale(1, 1)
hl.BackgroundTransparency = 1
hl.BorderSizePixel = 0
hl.Active = false
hl.ZIndex = 50
local st = Instance.new("UIStroke")
st.Color = WHITE
st.Thickness = 3
st.Parent = hl
hl.Parent = row
MOB.TS:Create(st, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
Debris:AddItem(hl, 1.5)
end
local function jump(tabName, row)
selectTab(tabName) -- also clears the search box and hides the results
if not row then return end
task.delay(0.15, function()
local p = pages[tabName]
if not (p and row.Parent) then return end
local k = main:FindFirstChildOfClass("UIScale")
k = k and k.Scale or 1
local y = (row.AbsolutePosition.Y - p.AbsolutePosition.Y) / k + p.CanvasPosition.Y - 8
p.CanvasPosition = Vector2.new(0, math.max(0, y))
flash(row)
end)
end
local function tabList() -- visible tabs, top to bottom
local list = {}
for n, b in pairs(tabButtons) do
if b.Parent and b.Visible and pages[n] then table.insert(list, { n = n, y = b.AbsolutePosition.Y, o = b.LayoutOrder }) end
end
table.sort(list, function(a, b)
if a.o ~= b.o then return a.o < b.o end
if a.y ~= b.y then return a.y < b.y end
return a.n < b.n
end)
return list
end
local token = 0
local function runSearchCore()
for _, c in ipairs(res:GetChildren()) do
if c:IsA("GuiObject") then c:Destroy() end
end
local q = string.lower(box.Text or "")
q = string.gsub(q, "^%s+", "")
q = string.gsub(q, "%s+$", "")
if q == "" then
res.Visible = false
MOB.empty.Visible = false
return
end
local words = {}
for w in string.gmatch(q, "%S+") do table.insert(words, w) end
local function hit(low)
for _, w in ipairs(words) do
if not string.find(low, w, 1, true) then return false end
end
return true
end
local hex = string.format("rgb(%d,%d,%d)", math.floor(ACCENT.R * 255), math.floor(ACCENT.G * 255), math.floor(ACCENT.B * 255))
local found, CAP = 0, 80
local function add(tabName, label, row)
if found >= CAP then return end
found += 1
local b = Instance.new("TextButton")
b.Size = UDim2.new(1, -12, 0, 30)
b.BackgroundColor3 = OFF
b.BorderSizePixel = 0
b.Font = FONT
b.TextSize = 14
b.RichText = true
b.TextColor3 = WHITE
b.TextXAlignment = Enum.TextXAlignment.Left
b.TextTruncate = Enum.TextTruncate.AtEnd
b.Text = '<font color="' .. hex .. '">' .. esc(string.upper(tabName)) .. '</font>  >  ' .. esc(label)
b.LayoutOrder = found
b.ZIndex = 31 -- stays on top of the tab pages whatever the ZIndex mode is
local pd = Instance.new("UIPadding")
pd.PaddingLeft, pd.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
pd.Parent = b
b.Parent = res
block(b, 2)
b.MouseEnter:Connect(function() sfx("hover") end)
b.Activated:Connect(function() sfx("click") jump(tabName, row) end)
end
for _, t in ipairs(tabList()) do
local page, seen = pages[t.n], {}
if hit(string.lower(t.n)) then add(t.n, "(open this tab)", nil) end
for _, d in ipairs(page:GetDescendants()) do
if found >= CAP then break end
if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Name ~= "TabArrow" then
local row = d
while row and row.Parent ~= page do row = row.Parent end
if row and row:IsA("GuiObject") and row.Visible and not seen[row] then
local raw = d.Text or ""
if #raw < 2 and d:IsA("TextBox") then raw = d.PlaceholderText or "" end
if #raw >= 2 and hit(string.lower(raw)) then
seen[row] = true
add(t.n, tidy(raw), row)
elseif d:IsA("TextBox") and d.PlaceholderText ~= "" and hit(string.lower(d.PlaceholderText)) then
seen[row] = true
add(t.n, tidy(d.PlaceholderText), row)
end
end
end
end
end
res.CanvasPosition = Vector2.zero
res.Visible = true
MOB.empty.Visible = (found == 0)
res.Visible = (found > 0)
end
local function runSearch() -- v36.32: any error is shown in the panel instead of silently showing nothing
local ok, err = pcall(runSearchCore)
if ok then
MOB.empty.Text = "Nothing in the menu matches that"
else
res.Visible = false
MOB.empty.Text = "Search error: " .. tostring(err)
MOB.empty.Visible = true
end
end
box:GetPropertyChangedSignal("Text"):Connect(function()
token += 1
local my = token
task.delay(0.12, function() if my == token then runSearch() end end)
end)
function MOB.clearSearch()
token += 1
if box.Text ~= "" then box.Text = "" end
runSearch()
end
MOB.findBtn.Activated:Connect(function()
sfx("tab")
MOB.searchOn = not MOB.searchOn
box.Visible = MOB.searchOn
for _, pg in pairs(pages) do MOB.layoutPage(pg) end
MOB.layoutPage(res)
if MOB.searchOn then
box:CaptureFocus()
else
MOB.clearSearch()
end
MOB.findBtn.BackgroundColor3 = MOB.searchOn and ACCENT or OFF
end)
local toastHost = Instance.new("Frame") -- v36.3: stacked toasts (up to 3), slide in with an accent bar, no more stuck fades
toastHost.Name = "HH_Toasts"
toastHost.AnchorPoint = Vector2.new(0.5, 0)
toastHost.Position = UDim2.new(0.5, 0, 0, 56)
toastHost.Size = UDim2.fromOffset(10, 10)
toastHost.BackgroundTransparency = 1
toastHost.BorderSizePixel = 0
toastHost.Active = false
toastHost.ZIndex = 50
toastHost.Parent = gui
MOB.toastHost = toastHost
local toasts = {}
local function toastLayout()
for i, t in ipairs(toasts) do
MOB.TS:Create(t.f, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, (i - 1) * 34) }):Play()
end
end
local function toastKill(t)
if t.dead then return end
t.dead = true
for i, x in ipairs(toasts) do
if x == t then table.remove(toasts, i) break end
end
local fade = TweenInfo.new(0.3)
MOB.TS:Create(t.f, fade, { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
MOB.TS:Create(t.st, fade, { Transparency = 1 }):Play()
MOB.TS:Create(t.bar, fade, { BackgroundTransparency = 1 }):Play()
Debris:AddItem(t.f, 0.4)
toastLayout()
end
local NC = { list = {}, rows = {}, unread = 0, max = 40, dirty = false,
dur = math.clamp(tonumber(store.get("ncDur", 1.5)) or 1.5, 0.5, 10), sound = store.get("ncSound", true) ~= false, alert = store.get("ncAlert", true) ~= false }
MOB.NC = NC
local NC_KEYS = { "saved", "loaded", "setting", "profile", "theme", "preset", "reset", "cleared", "import", "export", "hex", "error", "picture", "auto save", "favorite", "type a" }
function NC.viewing() return main.Visible and currentTab == "Notifications" end
function NC.touch()
if not NC.dirty then
NC.dirty = true
task.defer(function()
NC.dirty = false
if NC.refresh then NC.refresh() end
end)
end
end
function NC.add(text, color) -- menu notices only (saved settings, profile actions, errors); gameplay toasts are not recorded
text = tostring(text)
local low = string.lower(text)
local menu = false
for _, k in ipairs(NC_KEYS) do
if string.find(low, k, 1, true) then menu = true break end
end
if not menu then return end
local now = os.clock()
color = color or ACCENT
for i, e in ipairs(NC.list) do
if e.text == text and now - e.t < 3 then -- same notice again: merge, no new sound
e.n += 1
e.t, e.time, e.color = now, os.date("%H:%M:%S"), color
if e.seen and not NC.viewing() and NC.alert then e.seen = false NC.unread += 1 end
table.remove(NC.list, i)
table.insert(NC.list, 1, e)
NC.touch()
return
end
end
local seen = NC.viewing() or not NC.alert
table.insert(NC.list, 1, { text = text, color = color, n = 1, t = now, time = os.date("%H:%M:%S"), seen = seen })
if not seen then NC.unread += 1 end
while #NC.list > NC.max do table.remove(NC.list) end
if NC.sound and NC.alert then sfx("toast") end
NC.touch()
end
function MOB.toast(text, color)
NC.add(text, color)
if not SETTINGS.toasts then return end
if MOB.placeToasts then MOB.placeToasts() end
local sk = color or ACCENT -- stroke + bar colour
color = color or WHITE
local top = toasts[1]
if top and not top.dead and top.text == text then -- same notice again: just keep it alive
top.tok += 1
local my = top.tok
top.f.TextColor3 = color
task.delay(NC.dur, function() if top.tok == my then toastKill(top) end end)
return
end
local f = Instance.new("TextLabel")
f.AnchorPoint = Vector2.new(0.5, 0)
f.Position = UDim2.fromOffset(0, -22)
f.Size = UDim2.fromOffset(0, 28)
f.AutomaticSize = Enum.AutomaticSize.X
f.BackgroundColor3 = BG
f.BackgroundTransparency = 0.08
f.BorderSizePixel = 0
f.Font = FONT
f.TextSize = 16
f.Text = text
f.TextColor3 = color
f.TextTransparency = 1
f.ZIndex = 50
do local tc = Instance.new("UISizeConstraint") tc.MaxSize = Vector2.new(640, 28) tc.Parent = f end -- v37.96: a long notice can no longer grow past the screen
local pd = Instance.new("UIPadding")
pd.PaddingLeft = UDim.new(0, 18)
pd.PaddingRight = UDim.new(0, 12)
pd.Parent = f
local st = block(f, 2, sk)
local bar = Instance.new("Frame")
bar.Position = UDim2.fromOffset(-18, 0)
bar.Size = UDim2.new(0, 5, 1, 0)
bar.BackgroundColor3 = sk
bar.BorderSizePixel = 0
bar.Active = false
bar.ZIndex = 51
bar.Parent = f
f.Parent = toastHost
local t = { f = f, st = st, bar = bar, text = text, tok = 0 }
table.insert(toasts, 1, t)
while #toasts > 3 do toastKill(toasts[#toasts]) end
MOB.TS:Create(f, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
toastLayout()
task.delay(NC.dur, function() if t.tok == 0 then toastKill(t) end end)
end
local ms = Instance.new("UIScale")
ms.Scale = MOB.fit()
ms.Parent = main
do -- keep the shadow glued to the window
local sdw = MOB.shadow
local function sync()
local p = main.Position
sdw.Position = UDim2.new(p.X.Scale, p.X.Offset * ms.Scale + 6, p.Y.Scale, p.Y.Offset * ms.Scale + 6)
sdw.Size = UDim2.new(main.Size.X.Scale, main.Size.X.Offset * ms.Scale, main.Size.Y.Scale, main.Size.Y.Offset * ms.Scale)
sdw.Visible = main.Visible
end
main:GetPropertyChangedSignal("Position"):Connect(sync)
main:GetPropertyChangedSignal("Size"):Connect(sync)
main:GetPropertyChangedSignal("Visible"):Connect(sync)
ms:GetPropertyChangedSignal("Scale"):Connect(sync)
sync()
end
do -- v36.4: every on-screen HUD piece (fly pad, quick buttons, speed HUD, prompts, mini HUD) now auto scales with the screen too
local SKIP = { HH_Shadow = true, HH_Toasts = true }
local function hudS() return math.clamp(MOB.fit() / 1.4, 0.6, 1.8) end -- a 1080p screen = 1.0
local function hook(o)
if not o:IsA("GuiObject") or o == main or o == hh or SKIP[o.Name] then return end
if o.Size.X.Scale ~= 0 or o.Size.Y.Scale ~= 0 then return end -- full-screen overlays stay as they are
if o:FindFirstChild("HH_AutoScale") then return end
local u = Instance.new("UIScale")
u.Name = "HH_AutoScale"
u.Scale = hudS()
u.Parent = o
end
function MOB.hudFit()
local k = hudS()
for _, o in ipairs(gui:GetChildren()) do
local u = o:FindFirstChild("HH_AutoScale")
if u and u:IsA("UIScale") then u.Scale = k end
end
end
for _, o in ipairs(gui:GetChildren()) do pcall(hook, o) end
gui.ChildAdded:Connect(function(o) task.defer(function() pcall(hook, o) end) end)
end
local mk, busyUntil = 0, 0
function MOB.afterFit() -- keep the window fully on screen and park the notices beside it, never on top of it
local v = gui.AbsoluteSize
local k = ms.Scale
local sx, sy = main.Size.X.Offset * k, main.Size.Y.Offset * k
if v.X > 0 and v.Y > 0 then
local px, py = main.Position.X.Scale * v.X + main.Position.X.Offset, main.Position.Y.Scale * v.Y + main.Position.Y.Offset
px = math.clamp(px, math.min(sx / 2, v.X / 2), math.max(v.X - sx / 2, v.X / 2))
py = math.clamp(py, math.min(sy / 2, v.Y / 2), math.max(v.Y - sy / 2, v.Y / 2))
main.Position = UDim2.fromScale(px / v.X, py / v.Y)
end
if MOB.placeToasts then MOB.placeToasts() end
end
function MOB.placeToasts()
local th = MOB.toastHost
if not th then return end
local v = gui.AbsoluteSize
local k = ms.Scale
local sx, sy = main.Size.X.Offset * k, main.Size.Y.Offset * k
local cx = main.Position.X.Scale * v.X + main.Position.X.Offset
local cy = main.Position.Y.Scale * v.Y + main.Position.Y.Offset
local y = 56
if main.Visible then
local top, bot = cy - sy / 2, cy + sy / 2
if top >= 106 then y = top - 104
elseif v.Y - bot >= 106 then y = bot + 6
else y = 4 end
end
th.Position = UDim2.new(0, math.clamp(cx, math.min(320, v.X / 2), math.max(v.X - 320, v.X / 2)), 0, y)
end
local function refit()
if os.clock() < busyUntil then return end
ms.Scale = MOB.fit()
if MOB.onFit then MOB.onFit(ms.Scale) end
if MOB.hhFit then MOB.hhFit(ms.Scale) end
if MOB.hudFit then MOB.hudFit() end
MOB.afterFit()
end
local function watchCam()
local cam = workspace.CurrentCamera
if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(refit) end
end
watchCam()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() watchCam() refit() end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit) -- also fires on rotate / resize when the camera signal doesn't
MOB.forceFit = function() ms.Scale = MOB.fit() if MOB.onFit then MOB.onFit(ms.Scale) end if MOB.hhFit then MOB.hhFit(ms.Scale) end
if MOB.hudFit then MOB.hudFit() end MOB.afterFit() end
function MOB.openFx() -- v36.3: pixel burst off the edges, a scan sweep and a border pulse
if not MOB.fxOn or (MOB.fxK or 1) <= 0 then return end
local W, H = DESIGN_W, DESIGN_H
do -- v39.00: a soft accent bloom ring that expands past the window edge
local rg = Instance.new("Frame")
rg.AnchorPoint = Vector2.new(0.5, 0.5)
rg.Position = UDim2.fromScale(0.5, 0.5)
rg.Size = UDim2.fromScale(1, 1)
rg.BackgroundTransparency = 1
rg.BorderSizePixel = 0
rg.Active = false
rg.ZIndex = 29
local rs = Instance.new("UIStroke")
rs.LineJoinMode = Enum.LineJoinMode.Miter
rs.Thickness = 3
rs.Color = ACCENT
rs.Transparency = 0.25
rs.Parent = rg
rg.Parent = main
MOB.TS:Create(rg, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(1, 26, 1, 26) }):Play()
MOB.TS:Create(rs, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
Debris:AddItem(rg, 0.6)
end
for i = 1, math.floor(16 * math.min(MOB.fxK or 1, 1.5) + 0.5) do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
local sz = math.random(3, 7)
f.Size = UDim2.fromOffset(sz, sz)
f.BackgroundColor3 = (i % 3 == 0) and WHITE or ACCENT
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 30
local e, x, y = math.random(1, 4), 0, 0
if e == 1 then x, y = math.random() * W, 0 elseif e == 2 then x, y = W, math.random() * H elseif e == 3 then x, y = math.random() * W, H else x, y = 0, math.random() * H end
f.Position = UDim2.fromOffset(x, y)
f.Parent = main
MOB.TS:Create(f, TweenInfo.new(0.5 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.fromOffset(x + (x - W / 2) * 0.14 + math.random(-10, 10), y + (y - H / 2) * 0.14 + math.random(-10, 10)),
BackgroundTransparency = 1,
}):Play()
Debris:AddItem(f, 0.9)
end
local sc = Instance.new("Frame")
sc.Size = UDim2.new(1, 0, 0, 3)
sc.BackgroundColor3 = ACCENT
sc.BackgroundTransparency = 0.2
sc.BorderSizePixel = 0
sc.Active = false
sc.ZIndex = 30
sc.Parent = main
MOB.TS:Create(sc, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0, 0, 1, -3), BackgroundTransparency = 1 }):Play()
Debris:AddItem(sc, 0.5)
MOB.TS:Create(stroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { Thickness = stroke.Thickness + 4 }):Play()
end
function MOB.setMenu(v)
if v ~= main.Visible then sfx(v and "open" or "close") end
if MOB.slideTw then MOB.slideTw:Cancel() MOB.slideTw = nil if MOB.slideHome then main.Position = MOB.slideHome end end -- v39.00: never leave the window stuck mid-slide
if v and not main.Visible then task.defer(MOB.openFx) end
mk += 1
local my = mk
busyUntil = os.clock() + 0.45
task.delay(0.5, refit)
local fit = MOB.fit()
if v then
main.Visible = true
ms.Scale = fit * 0.92
MOB.TS:Create(ms, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
if MOB.fxOn and (MOB.fxK or 1) > 0 and (MOB.animK or 1) > 0 then -- v39.00: the window also rises into place
local home = main.Position
MOB.slideHome = home
main.Position = home + UDim2.fromOffset(0, 14)
local st = MOB.TS:Create(main, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = home })
MOB.slideTw = st
st.Completed:Connect(function() if MOB.slideTw == st then MOB.slideTw = nil end end)
st:Play()
end
elseif main.Visible then
if MOB.onClose then MOB.onClose() end
local tw = MOB.TS:Create(ms, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = fit * 0.9 })
tw.Completed:Connect(function()
if mk == my then
main.Visible = false
ms.Scale = MOB.fit()
end
end)
tw:Play()
end
end
end
do -- v36.3: a bright band sweeps across the title text
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(175, 175, 175)), ColorSequenceKeypoint.new(0.5, WHITE), ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 175, 175)) })
tg.Offset = Vector2.new(-1, 0)
tg.Parent = title
MOB.TS:Create(tg, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = Vector2.new(1, 0) }):Play()
end
MOB.glossStr = store.get("glossStr", 4)
MOB.glossOn = false; store.set("glossUI", false)
MOB.glossObjs = {}
function MOB.glossAmtOf() return 0.97 - MOB.glossStr * 0.045 end
function MOB.setGloss(on) -- v37.77: shiny sheen on every button, strength is adjustable
if on ~= nil then MOB.glossOn = on end
local ns = NumberSequence.new({ NumberSequenceKeypoint.new(0, MOB.glossAmtOf()), NumberSequenceKeypoint.new(0.5, math.min(1, MOB.glossAmtOf() + 0.1)), NumberSequenceKeypoint.new(1, 1) })
for i = #MOB.glossObjs, 1, -1 do
local g = MOB.glossObjs[i]
if g[1].Parent then
g[1].Visible = MOB.glossOn
g[2].Transparency = ns
else
table.remove(MOB.glossObjs, i)
end
end
end
local function makeButton(page, text, silent)
local b = Instance.new("TextButton")
b.Size = UDim2.new(1, -12, 0, BTN_H)
b.BackgroundColor3 = OFF
b.BorderSizePixel = 0
b.Text = text
b.Font = FONT
b.TextSize = 17
b.TextColor3 = WHITE
b.Parent = page
b.TextScaled = true
b.TextWrapped = true
do
local tsc = Instance.new("UITextSizeConstraint")
tsc.MaxTextSize, tsc.MinTextSize = 17, 8
tsc.Parent = b
end
block(b, 2)
b:SetAttribute("S", string.lower(text))
MOB.shine(b)
MOB.bevel(b)
do -- v36: accent notch on the left edge of every button / toggle
local nt = Instance.new("Frame")
nt.Name = "Notch"
nt.Size = UDim2.new(0, 4, 1, 0)
acc(nt)
nt.BorderSizePixel = 0
nt.Active = false
nt.ZIndex = b.ZIndex + 1
nt.Parent = b
b.MouseEnter:Connect(function() MOB.TS:Create(nt, TweenInfo.new(0.12), { Size = UDim2.new(0, 8, 1, 0) }):Play() end)
b.MouseLeave:Connect(function() MOB.TS:Create(nt, TweenInfo.new(0.15), { Size = UDim2.new(0, 4, 1, 0) }):Play() end)
end
b:GetPropertyChangedSignal("Text"):Connect(function()
b:SetAttribute("S", (string.gsub(string.lower(b.Text), ": o[nf]+$", "")))
end)
b.MouseEnter:Connect(function() sfx("hover") end)
if not silent then b.Activated:Connect(function() sfx("click") end) end
do -- v37.77: glossy sheen across the top half of every button
local gl = Instance.new("Frame")
gl.Name = "Gloss"
gl.Size = UDim2.new(1, 0, 0.55, 0)
gl.BackgroundColor3 = Color3.new(1, 1, 1)
gl.BorderSizePixel = 0
gl.Active = false
gl.ZIndex = b.ZIndex + 1
gl.Visible = MOB.glossOn
local gg = Instance.new("UIGradient")
gg.Rotation = 90
gg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, MOB.glossAmtOf()), NumberSequenceKeypoint.new(0.5, math.min(1, MOB.glossAmtOf() + 0.1)), NumberSequenceKeypoint.new(1, 1) })
gg.Parent = gl
gl.Parent = b
table.insert(MOB.glossObjs, { gl, gg })
end
do -- v37.75: blocky hover underline that slides in + a pixel burst and flash when you click
local hb = Instance.new("Frame")
hb.Name = "HoverBar"
hb.AnchorPoint = Vector2.new(0, 1)
hb.Position = UDim2.new(0, 0, 1, 0)
hb.Size = UDim2.new(0, 0, 0, 2)
hb.BorderSizePixel = 0
hb.Active = false
hb.ZIndex = b.ZIndex + 1
acc(hb)
hb.Parent = b
b.MouseEnter:Connect(function() MOB.TS:Create(hb, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 2) }):Play() end)
b.MouseLeave:Connect(function() MOB.TS:Create(hb, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 2) }):Play() end)
do -- v39.00: pressed feedback, the underline thickens while the button is held
local over = false
b.MouseEnter:Connect(function() over = true end)
b.MouseLeave:Connect(function() over = false end)
b.MouseButton1Down:Connect(function() if over then MOB.TS:Create(hb, TweenInfo.new(0.06), { Size = UDim2.new(1, 0, 0, 5) }):Play() end end)
b.MouseButton1Up:Connect(function() if over then MOB.TS:Create(hb, TweenInfo.new(0.12), { Size = UDim2.new(1, 0, 0, 2) }):Play() end end)
end
b.Activated:Connect(function()
if not MOB.fxOn or not b.Parent or (MOB.fxK or 1) <= 0 then return end
sfx("sparkle")
local fl = Instance.new("Frame")
fl.Name = "ClickFlash"
fl.Size = UDim2.fromScale(1, 1)
fl.BackgroundColor3 = WHITE
fl.BackgroundTransparency = 0.78
fl.BorderSizePixel = 0
fl.Active = false
fl.ZIndex = b.ZIndex + 2
fl.Parent = b:FindFirstChild("Deco") or b -- v37.78: full width, even with padding
MOB.TS:Create(fl, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
Debris:AddItem(fl, 0.3)
for k = 1, math.floor(6 * math.min(MOB.fxK or 1, 1.5) + 0.5) do
local sq = Instance.new("Frame")
local sz = math.random(3, 5)
sq.AnchorPoint = Vector2.new(0.5, 0.5)
sq.Size = UDim2.fromOffset(sz, sz)
sq.Position = UDim2.fromScale(0.5, 0.5)
sq.BackgroundColor3 = (k % 3 == 0) and WHITE or ACCENT
sq.BorderSizePixel = 0
sq.Active = false
sq.ZIndex = b.ZIndex + 3
sq.Parent = b:FindFirstChild("Deco") or b
local a = math.random() * math.pi * 2
local d = math.random(24, 70)
MOB.TS:Create(sq, TweenInfo.new(0.35 + math.random() * 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.new(0.5, math.cos(a) * d * 1.6, 0.5, math.sin(a) * d * 0.4),
BackgroundTransparency = 1,
}):Play()
Debris:AddItem(sq, 0.6)
end
end)
end
return b
end
-- v36.32 PROFILE MANAGER: every switch + stepper in the menu registers here; v36.43: 9 profiles (all renameable) hold their values.
-- Auto save writes changes into the ACTIVE profile, clicking a profile loads it, and the active profile loads again on join.
MOB.PM = { auto = store.get("pmAuto", true), active = store.get("pmActive", 1), labels = store.get("pmLabels", {}), regs = {}, order = {}, names = {}, data = {}, dirty = {}, loading = false, open = true, tok = 0 }
do
local PM = MOB.PM
if type(PM.active) ~= "number" or PM.active < 1 or PM.active > 9 then PM.active = 1 end
if type(PM.labels) ~= "table" then PM.labels = {} end
PM.COUNT = 9
function PM.label(n) -- v36.43: custom name of a profile (or "Profile N")
local l = PM.labels[tostring(n)]
if type(l) == "string" and l ~= "" then return l end
return "Profile " .. n
end
function PM.rename(n, text) -- v36.43: blank text = back to the default name
local t = string.gsub(tostring(text or ""), "[%c]", "")
t = string.gsub(t, "^%s+", "")
t = string.gsub(t, "%s+$", "")
t = string.sub(t, 1, 20)
if t == "" then PM.labels[tostring(n)] = nil else PM.labels[tostring(n)] = t end
store.set("pmLabels", PM.labels)
PM.refresh()
return PM.label(n)
end
local SKIP_TABS = { ["Profile Manager"] = true } -- v38.01: the Settings tab is saved in profiles too
local function tabOf(p)
for n, pg in pairs(pages) do
if pg == p then return n end
end
return nil
end
function PM.reg(page, kind, name, getFn, applyFn, default)
if not PM.open then return nil end -- only widgets built during start-up are part of a profile
local tn = tabOf(page)
if not tn or SKIP_TABS[tn] then return nil end
local base = tn .. ":" .. kind .. ":" .. name
PM.names[base] = (PM.names[base] or 0) + 1
local id = PM.names[base] == 1 and base or (base .. "#" .. PM.names[base])
local reg = { id = id, kind = kind, get = getFn, apply = applyFn, default = default }
PM.regs[id] = reg
table.insert(PM.order, reg)
return reg
end
function PM.prof(n)
if not PM.data[n] then
local d = store.get("pm_p" .. n, {})
if type(d) ~= "table" then d = {} end
PM.data[n] = d
end
return PM.data[n]
end
function PM.refresh() end
function PM.flush()
for n in pairs(PM.dirty) do store.set("pm_p" .. n, PM.prof(n)) end
PM.dirty = {}
PM.refresh()
end
function PM.put(reg, v, now) -- v36.43: now = write to disk right away (used when a switch changes, on OR off)
if not reg or PM.open or PM.loading or unloaded or not PM.auto then return end
PM.prof(PM.active)[reg.id] = v
PM.dirty[PM.active] = true
if now then PM.flush() return end
PM.tok += 1
local my = PM.tok
task.delay(0.6, function() if my == PM.tok then PM.flush() end end)
end
function PM.saveNow()
local d = PM.prof(PM.active)
local n = 0
for _, reg in ipairs(PM.order) do
local ok, v = pcall(reg.get)
if ok and v ~= nil then d[reg.id] = v n += 1 end
end
PM.dirty[PM.active] = true
PM.flush()
return n
end
function PM.sweep() -- v36.43: catches switches that turned OFF (or changed) without a click, e.g. turned off by an error or by another feature
if PM.open or PM.loading or PM.busy or unloaded or not PM.auto then return end
local d = PM.prof(PM.active)
local changed = false
for _, reg in ipairs(PM.order) do
local ok, v = pcall(reg.get)
if ok and v ~= nil then
local saved = d[reg.id]
if saved == nil then
if v ~= reg.default then d[reg.id] = v changed = true end
elseif saved ~= v then
d[reg.id] = v
changed = true
end
end
end
if changed then
PM.dirty[PM.active] = true
PM.flush()
end
end
function PM.startSweep()
if PM.sweeping then return end
PM.sweeping = true
task.spawn(function()
while not unloaded do
task.wait(1.5)
pcall(PM.sweep)
end
end)
end
function PM.clear(n)
PM.data[n] = {}
PM.dirty[n] = true
PM.flush()
end
function PM.load(n, full) -- full = a profile click: anything the profile has not saved goes back to its default
if PM.busy then return end
PM.busy = true
PM.loading = true
local d = PM.prof(n)
local applied = 0
for pass = 1, 2 do -- steppers first, then the switches
for _, reg in ipairs(PM.order) do
if (pass == 1) == (reg.kind ~= "t") then
local v = d[reg.id]
if v == nil and full then v = reg.default end
if v ~= nil and not unloaded then
local ok, cur = pcall(reg.get)
if not ok or cur ~= v then
if pcall(reg.apply, v) then applied += 1 end
if applied % 6 == 0 then task.wait() end
end
end
end
end
end
PM.loading = false
PM.busy = false
if MOB.toast and not unloaded then MOB.toast(PM.label(n) .. " loaded (" .. applied .. " changed)", Color3.fromRGB(150, 220, 255)) end
PM.refresh()
end
function PM.switch(n)
if PM.busy then return end
PM.flush()
PM.active = n
store.set("pmActive", n)
PM.refresh()
task.spawn(function()
pcall(PM.load, n, true)
PM.loading, PM.busy = false, false
end)
end
function PM.boot() -- on join: bring the active profile's saved values back
local d = PM.prof(PM.active)
if next(d) then PM.load(PM.active, false) end
end
local function hash36(t) -- short id for a setting (same on every copy of this script)
local h = 5381
for i = 1, #t do h = (h * 33 + string.byte(t, i)) % 4294967296 end
local out = ""
repeat
local d = h % 36
out = string.sub("0123456789abcdefghijklmnopqrstuvwxyz", d + 1, d + 1) .. out
h = math.floor(h / 36)
until h == 0
return out
end
function PM.makeCode() -- only settings that differ from their default go into the code, so it stays short
local parts = {}
for _, reg in ipairs(PM.order) do
local ok, v = pcall(reg.get)
if ok and v ~= nil then
if reg.kind == "t" then
if v == true then table.insert(parts, hash36(reg.id) .. "=1") end
elseif type(v) == "number" and v ~= reg.default then
table.insert(parts, hash36(reg.id) .. "=" .. tostring(v))
end
end
end
local payload = table.concat(parts, ",")
return "HH1_" .. payload .. "_" .. hash36("hh" .. payload)
end
function PM.parseCode(code)
code = string.gsub(tostring(code or ""), "%s", "")
local payload, chk = string.match(code, "^HH1_([%w=,%.%-%+]*)_(%w+)$")
if not payload or hash36("hh" .. payload) ~= chk then return nil end
local out = {}
for item in string.gmatch(payload, "[^,]+") do
local h, v = string.match(item, "^(%w+)=(.+)$")
if h then out[h] = v end
end
return out
end
function PM.import(code) -- sets the ACTIVE profile to the settings inside the code, then loads it
if PM.busy then return false, "Still loading a profile, try again in a second" end
local vals = PM.parseCode(code)
if not vals then return false, "That code isn't valid (make sure you copied all of it)" end
local d, known, total = {}, 0, 0
for _ in pairs(vals) do total += 1 end
for _, reg in ipairs(PM.order) do
local raw = vals[hash36(reg.id)]
if raw ~= nil then known += 1 end
if reg.kind == "t" then
d[reg.id] = (raw == "1")
elseif reg.kind == "c" then -- v38.01: choice buttons are not inside share codes, keep what this profile already has
local old = PM.prof(PM.active)[reg.id]
if old ~= nil then d[reg.id] = old end
else
local n = raw and tonumber(raw)
if n == nil then n = reg.default end
d[reg.id] = n
end
end
PM.data[PM.active] = d
PM.dirty[PM.active] = true
PM.flush()
task.spawn(function()
pcall(PM.load, PM.active, true)
PM.loading, PM.busy = false, false
end)
return true, known, total
end
table.insert(shutdownHooks, function() pcall(PM.flush) end)
end
-- v36.43 COMMAND CENTER core: every switch / button built at start-up can be starred (favorite). Favorites + recently used live in the Command Center tab.
MOB.CC = { items = {}, counts = {}, favs = store.get("ccFavs", {}), recent = store.get("ccRecent", {}), binds = store.get("ccBinds", {}), byCombo = {}, stars = {}, rows = {} }
do
local CC = MOB.CC
if type(CC.favs) ~= "table" then CC.favs = {} end
if type(CC.recent) ~= "table" then CC.recent = {} end
local SKIP = { ["Settings"] = true, ["Profile Manager"] = true, ["Command Center"] = true, ["Dev Console"] = true, ["Notifications"] = true }
local GOLD, DARK, GREY = Color3.fromRGB(255, 200, 40), Color3.fromRGB(25, 25, 25), Color3.fromRGB(120, 120, 120)
local function tabOf(p)
for n, pg in pairs(pages) do
if pg == p then return n end
end
return nil
end
function CC.visible() return MOB.ccP and MOB.ccP.Visible end
function CC.isFav(id)
for _, v in ipairs(CC.favs) do
if v == id then return true end
end
return false
end
function CC.saveLater()
CC.tok = (CC.tok or 0) + 1
local my = CC.tok
task.delay(1, function()
if my == CC.tok then
store.set("ccFavs", CC.favs)
store.set("ccRecent", CC.recent)
end
end)
end
function CC.reg(page, kind, name, obj, btn) -- only widgets built during start-up count (same rule as the Profile Manager)
if not MOB.PM.open then return nil end
local tn = tabOf(page)
if not tn or SKIP[tn] then return nil end
local base = tn .. ":" .. kind .. ":" .. tostring(name)
CC.counts[base] = (CC.counts[base] or 0) + 1
local id = CC.counts[base] == 1 and base or (base .. "#" .. CC.counts[base])
local it = { id = id, tab = tn, name = tostring(name), kind = kind, obj = obj, btn = btn }
CC.items[id] = it
return it
end
function CC.paintStars(id)
local fav = CC.isFav(id)
local list = CC.stars[id]
if not list then return end
for i = #list, 1, -1 do
local d = list[i]
if d.Parent then
d.BackgroundColor3 = fav and GOLD or DARK
local sk = d:FindFirstChildOfClass("UIStroke")
if sk then sk.Color = fav and BLACK or GREY end
else
table.remove(list, i)
end
end
end
function CC.setFav(id, on)
local idx
for i, v in ipairs(CC.favs) do
if v == id then idx = i break end
end
if on and not idx then table.insert(CC.favs, id) elseif (not on) and idx then table.remove(CC.favs, idx) end
CC.paintStars(id)
CC.saveLater()
if CC.refresh then CC.refresh() end
end
function CC.star(deco, id, xoff) -- gold diamond at the right of a button: tap = favorite / unfavorite
local st = Instance.new("TextButton")
st.Name = "FavStar"
st.AnchorPoint = Vector2.new(1, 0.5)
st.Position = UDim2.new(1, xoff, 0.5, 0)
st.Size = UDim2.fromOffset(24, 24)
st.BackgroundTransparency = 1
st.Text = ""
st.AutoButtonColor = false
st.ZIndex = deco.Parent.ZIndex + 4
st.Parent = deco
local dm = Instance.new("Frame")
dm.AnchorPoint = Vector2.new(0.5, 0.5)
dm.Position = UDim2.fromScale(0.5, 0.5)
dm.Size = UDim2.fromOffset(11, 11)
dm.Rotation = 45
dm.BorderSizePixel = 0
dm.Active = false
dm.ZIndex = st.ZIndex + 1
dm.Parent = st
local sk = Instance.new("UIStroke")
sk.Thickness = 2
sk.LineJoinMode = Enum.LineJoinMode.Miter
sk.Parent = dm
CC.stars[id] = CC.stars[id] or {}
table.insert(CC.stars[id], dm)
CC.paintStars(id)
st.Activated:Connect(function()
local on = not CC.isFav(id)
sfx(on and "on" or "off")
CC.setFav(id, on)
local it = CC.items[id]
if MOB.toast then MOB.toast((it and it.name or "Mod") .. (on and "  added to Favorites" or "  removed from Favorites"), on and GOLD or Color3.fromRGB(200, 200, 200)) end
end)
return st
end
function CC.used(id)
for i, v in ipairs(CC.recent) do
if v == id then table.remove(CC.recent, i) break end
end
table.insert(CC.recent, 1, id)
while #CC.recent > 10 do table.remove(CC.recent) end
CC.saveLater()
if CC.refresh then CC.refresh() end
end
function CC.paint(id) -- keeps the switch rows in the Command Center in step with the real switch
local list = CC.rows[id]
local it = CC.items[id]
if not list or not it or it.kind ~= "t" then return end
for i = #list, 1, -1 do
local b = list[i]
if b.Parent then
b.Text = (b:GetAttribute("CCtxt") or it.name) .. (it.obj.on and ": ON" or ": OFF")
b.BackgroundColor3 = it.obj.on and ON or OFF
else
table.remove(list, i)
end
end
end
function CC.run(it) -- same as pressing the real switch / button
if not it then return end
CC.used(it.id)
if it.kind == "t" then
local t = it.obj
t.failed = false
sfx(not t.on and "on" or "off")
t.set(not t.on)
if t.failed then sfx("error") return end
if MOB.toast then MOB.toast(it.name .. (t.on and "  ON" or "  OFF"), t.on and Color3.fromRGB(110, 255, 140) or Color3.fromRGB(200, 200, 200)) end
else
sfx("click")
local ok, err = pcall(it.obj)
if not ok then
MOB.dev.warn("[HehHehMenu] " .. it.name .. " failed: " .. tostring(err))
if MOB.toast then MOB.toast(it.name .. " hit an error", Color3.fromRGB(255, 120, 120)) end
end
end
end
table.insert(shutdownHooks, function() pcall(store.set, "ccFavs", CC.favs) pcall(store.set, "ccRecent", CC.recent) end)

-- v36.43 SHORTCUTS: right-click a mod (anything with a diamond) -> press the key you want
if type(CC.binds) ~= "table" then CC.binds = {} end
local MODK = { LeftShift = true, RightShift = true, LeftControl = true, RightControl = true, LeftAlt = true, RightAlt = true, LeftMeta = true, RightMeta = true }
local DIG = { One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0" }
function CC.display(combo)
return (string.gsub(combo, "%w+$", function(k) return DIG[k] or k end))
end
function CC.rebuildBinds()
CC.byCombo = {}
for id, combo in pairs(CC.binds) do
if type(combo) == "string" then CC.byCombo[combo] = id end
end
end
CC.rebuildBinds()
function CC.comboOf(i) -- the key being pressed + any Ctrl / Alt / Shift held, e.g. "Alt+K"
if i.UserInputType ~= Enum.UserInputType.Keyboard then return nil end
local k = i.KeyCode
if k == Enum.KeyCode.Unknown or MODK[k.Name] then return nil end
local c = ""
if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl) then c = c .. "Ctrl+" end
if UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt) then c = c .. "Alt+" end
if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) then c = c .. "Shift+" end
return c .. k.Name
end
function CC.setBind(id, combo) -- combo nil = remove the shortcut
local it = CC.items[id]
CC.capturing = nil
local note = ""
if combo then
for k, v in pairs(CC.binds) do
if v == combo and k ~= id then
CC.binds[k] = nil
local o = CC.items[k]
note = "  (moved from " .. (o and o.name or "another mod") .. ")"
end
end
CC.binds[id] = combo
else
CC.binds[id] = nil
end
CC.rebuildBinds()
store.set("ccBinds", CC.binds)
if MOB.toast then
if combo then MOB.toast((it and it.name or "Mod") .. "  shortcut: " .. CC.display(combo) .. note, GOLD)
else MOB.toast((it and it.name or "Mod") .. "  shortcut removed", Color3.fromRGB(200, 200, 200)) end
end
if CC.refresh then CC.refresh() end
end
function CC.capture(id) -- starts listening for the next key press
local it = CC.items[id]
if not it then return end
CC.capTok = (CC.capTok or 0) + 1
local my = CC.capTok
CC.capturing = id
sfx("click")
if MOB.toast then MOB.toast("Press a key for " .. it.name .. "  (Ctrl / Alt / Shift + key works too).  Esc = cancel, Backspace = remove", GOLD) end
task.delay(10, function()
if CC.capturing == id and CC.capTok == my then CC.capturing = nil end
end)
end
function CC.rclick(btn, id) -- right-click on a button starts the shortcut capture
btn.MouseButton2Click:Connect(function() CC.capture(id) end)
end
end
local activeToggles = {}
local function addToggle(page, name, onFn, offFn)
local GS = MOB.GS
local btn = makeButton(page, name .. ": OFF", true)
local t = { on = false, onFn = onFn, offFn = offFn }
btn.TextSize = 15
btn.TextWrapped = true
do local c = btn:FindFirstChildOfClass("UITextSizeConstraint") if c then c.MaxTextSize = 15 end end
btn.TextXAlignment = Enum.TextXAlignment.Left
local bpad = Instance.new("UIPadding")
bpad.PaddingLeft = UDim.new(0, 10)
local ccIt = MOB.CC.reg(page, "t", name, t, btn) -- v36.43: favorite star
t.cc = ccIt
local rpad = ccIt and 80 or 56
bpad.PaddingRight = UDim.new(0, rpad)
bpad.Parent = btn
local pill = Instance.new("Frame")
pill.AnchorPoint = Vector2.new(1, 0.5)
pill.Position = UDim2.new(1, -10, 0.5, 0)
pill.Size = UDim2.fromOffset(38, 20)
pill.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
pill.BorderSizePixel = 0
pill.Active = false
pill.ZIndex = btn.ZIndex + 2
local deco = MOB.unpad(btn, 10, rpad)
if ccIt then
MOB.CC.star(deco, ccIt.id, -52)
MOB.CC.rclick(btn, ccIt.id)
end
pill.Parent = deco
local knob = Instance.new("Frame")
knob.AnchorPoint = Vector2.new(0, 0.5)
knob.Position = UDim2.new(0, 3, 0.5, 0)
knob.Size = UDim2.fromOffset(14, 14)
knob.BackgroundColor3 = Color3.fromRGB(190, 190, 190)
knob.BorderSizePixel = 0
knob.Active = false
knob.ZIndex = pill.ZIndex + 1
knob.Parent = pill
local function apply(state)
t.on = state
btn.Text = name .. (t.on and ": ON" or ": OFF")
MOB.TS:Create(btn, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { BackgroundColor3 = t.on and ON or OFF }):Play()
MOB.TS:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = t.on and Color3.fromRGB(0, 210, 90) or Color3.fromRGB(14, 14, 18) }):Play()
MOB.TS:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
Position = t.on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
BackgroundColor3 = t.on and Color3.new(1, 1, 1) or Color3.fromRGB(190, 190, 190),
}):Play()
local ok, err = pcall(function()
if t.on then onFn() elseif offFn then offFn() end
end)
if not ok then
MOB.dev.warn("[HehHehMenu] " .. name .. " failed: " .. tostring(err))
if t.on then
t.on = false
btn.Text = name .. ": OFF"
MOB.TS:Create(btn, TweenInfo.new(0.16), { BackgroundColor3 = OFF }):Play()
MOB.TS:Create(knob, TweenInfo.new(0.18), { Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = Color3.fromRGB(190, 190, 190) }):Play()
MOB.TS:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = Color3.fromRGB(14, 14, 18) }):Play() -- v36.3 fix: the pill stayed green after an error
t.failed = true
if t.pm then MOB.PM.put(t.pm, false, true) end -- v36.43: a switch that was turned off by an error is saved as OFF too
pcall(function() if offFn then offFn() end end)
if MOB.toast then MOB.toast(name .. " hit an error and was turned off", Color3.fromRGB(255, 120, 120)) end
return
end
end
if t.gs then GS.put(t.gs, t.on) end
if t.pm then MOB.PM.put(t.pm, t.on, true) end -- v36.43: saves right away, ON or OFF
if t.cc then MOB.CC.paint(t.cc.id) end
if MOB.toggleFx then pcall(MOB.toggleFx, page, name, state) end
end
btn.Activated:Connect(function()
t.failed = false
sfx(not t.on and "on" or "off")
apply(not t.on)
if t.failed then sfx("error") return end -- v36.3 fix: the error notice is no longer overwritten by an "OFF" notice
if t.cc then MOB.CC.used(t.cc.id) end -- v36.43: recently used
if t.on then MOB.uiPixels(deco) end
if MOB.toast then MOB.toast(name .. (t.on and "  ON" or "  OFF"), t.on and Color3.fromRGB(110, 255, 140) or Color3.fromRGB(200, 200, 200)) end
end)
t.set = function(state)
if t.on ~= state then apply(state) end
end
t.pm = MOB.PM.reg(page, "t", name, function() return t.on end, function(v) t.set(v and true or false) end, false)
if GS.key and page == GS.page then
t.gs = GS.add({ key = GS.key, id = GS.id("t", name), kind = "t" }, function(v) t.set(v and true or false) end)
end
table.insert(activeToggles, t)
return t
end
local function reapplyToggles(skip)
for _, t in ipairs(activeToggles) do
if t.on and t ~= skip and not t.keepAlive then pcall(t.onFn) end -- keepAlive: bots with their own loop that already read player.Character live
end
end
local function pmCurChoice(txt) -- v38.01: the value shown on a "Name: Value (tap)" or "Name: ON / OFF" button
return string.match(txt, "^.-: (.+) %(tap[^%)]*%)$") or string.match(txt, "^.-: (O[NF]+)$")
end
local function addAction(page, text, fn)
local b = makeButton(page, text)
local pmC -- v38.01: choice buttons (modes, presets, ON / OFF) are saved in profiles too
do
local nm = string.match(text, "^(.-): .+ %(tap[^%)]*%)$") or string.match(text, "^(.-): O[NF]+$")
if nm and nm ~= "" then
pmC = MOB.PM.reg(page, "c", nm, function() return pmCurChoice(b.Text) end, function(v)
local start = pmCurChoice(b.Text)
if start == v then return end
for i = 1, 40 do
if not pcall(fn) then break end
local c = pmCurChoice(b.Text)
if c == v or (i > 1 and c == start) then break end
end
end, nil)
end
end
local ccIt = MOB.CC.reg(page, "a", text, fn, b) -- v36.43: favorite star
if ccIt then
local apad = Instance.new("UIPadding")
apad.PaddingRight = UDim.new(0, 28)
apad.Parent = b
MOB.CC.star(MOB.unpad(b, 0, 28), ccIt.id, -4)
MOB.CC.rclick(b, ccIt.id)
end
b.Activated:Connect(function(...)
if ccIt then MOB.CC.used(ccIt.id) end
local ok, err = pcall(fn, ...)
if pmC then MOB.PM.put(pmC, pmCurChoice(b.Text)) end
if not ok then
MOB.dev.warn("[HehHehMenu] " .. text .. " failed: " .. tostring(err))
if MOB.toast then MOB.toast(text .. " hit an error", Color3.fromRGB(255, 120, 120)) end
end
end)
return b
end
local function addHeader(page, text)
for _, c in ipairs(page:GetChildren()) do
if c:IsA("GuiObject") then
local sp = Instance.new("Frame")
sp.Size = UDim2.new(1, -12, 0, 6)
sp.BackgroundTransparency = 1
sp.BorderSizePixel = 0
sp.Active = false
sp:SetAttribute("H", true)
sp.Parent = page
break
end
end
local l = Instance.new("TextLabel")
l.Size = UDim2.new(1, -12, 0, 24)
l.BorderSizePixel = 0
l.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
l.Text = text
l.Font = FONT
l.TextSize = 16
l.TextColor3 = WHITE
l.TextScaled = true
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 16, 8 c.Parent = l end
l.Parent = page
block(l, 2)
l:SetAttribute("H", true)
for _, px in ipairs({ UDim2.new(0, 7, 0.5, -4), UDim2.new(1, -15, 0.5, -4) }) do -- v36: block diamonds on both ends
local dm = Instance.new("Frame")
dm.Size = UDim2.fromOffset(8, 8)
dm.Position = px
dm.Rotation = 0
acc(dm)
dm.BorderSizePixel = 0
dm.Active = false
dm.Parent = l
end
local hg = Instance.new("UIGradient")
hg.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205))
hg.Rotation = 90
hg.Parent = l
do
local ln = Instance.new("Frame")
ln.Size = UDim2.new(1, 0, 0, 2)
ln.Position = UDim2.new(0, 0, 1, -2)
acc(ln)
ln.BorderSizePixel = 0
ln.Active = false
ln.Parent = l
local lb = Instance.new("Frame")
lb.Size = UDim2.new(0, 4, 1, 0)
acc(lb)
lb.BorderSizePixel = 0
lb.Active = false
lb.Parent = l
end
return l
end
local function addGameBanner(page, text, spaceBefore)
if spaceBefore then
local sp = Instance.new("Frame")
sp.Size = UDim2.new(1, -12, 0, 10)
sp.BackgroundTransparency = 1
sp.BorderSizePixel = 0
sp.Parent = page
end
local l = Instance.new("TextLabel")
l.Size = UDim2.new(1, -12, 0, 38)
l.BorderSizePixel = 0
acc(l)
l.Text = "== " .. text .. " =="
l.Font = FONT
l.TextSize = 20
l.TextColor3 = WHITE
l.TextScaled = true
do local c = Instance.new("UITextSizeConstraint") c.MaxTextSize, c.MinTextSize = 20, 9 c.Parent = l end
l.Parent = page
block(l, 3)
return l
end
local function addLabel(page, text)
local l = Instance.new("TextLabel")
l.Size = UDim2.new(1, -12, 0, 0)
l.AutomaticSize = Enum.AutomaticSize.Y
l.BackgroundTransparency = 1
l.TextWrapped = true
l.TextXAlignment = Enum.TextXAlignment.Left
l.Font = FONT
l.TextSize = 14
l.TextColor3 = Color3.fromRGB(220, 220, 235)
l.Text = text
l.Parent = page
l:SetAttribute("H", true)
return l
end
local function makeBox(page, placeholder)
local tb = Instance.new("TextBox")
tb.Size = UDim2.new(1, -12, 0, BTN_H)
tb.BackgroundColor3 = OFF
tb.BorderSizePixel = 0
tb.PlaceholderText = placeholder
tb.Text = ""
tb.ClearTextOnFocus = false
tb.Font = Enum.Font.Code
tb.TextSize = 15
tb.TextColor3 = WHITE
tb.TextXAlignment = Enum.TextXAlignment.Left -- v37.96: text no longer touches the edge or overlaps the border
tb.TextTruncate = Enum.TextTruncate.AtEnd
tb.PlaceholderColor3 = Color3.fromRGB(150, 150, 165)
tb.ClipsDescendants = true
do local bp = Instance.new("UIPadding") bp.PaddingLeft = UDim.new(0, 8) bp.PaddingRight = UDim.new(0, 8) bp.Parent = tb end
tb.Parent = page
block(tb, 2)
return tb
end
do -- v36.3 fix: steppers kept repeating if you let go outside the button (one shared release counter)
MOB.stepRel = 0
local rc = UIS.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then MOB.stepRel += 1 end
end)
table.insert(shutdownHooks, function() rc:Disconnect() end)
end
local function addStepper(page, name, min, max, step, default, onChange)
local GS = MOB.GS
local gsReg
if GS.key and page == GS.page then gsReg = { key = GS.key, id = GS.id("s", name), kind = "s" } end
local pmReg
local row = Instance.new("Frame")
row.Size = UDim2.new(1, -12, 0, BTN_H)
row.BackgroundColor3 = OFF
row.BorderSizePixel = 0
row.Parent = page
row:SetAttribute("S", string.lower(name))
block(row, 2)
MOB.bevel(row)
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -104, 1, 0) -- v37.96: more room so long names never run under the - button
label.Position = UDim2.fromOffset(8, 0)
label.BackgroundTransparency = 1
label.TextXAlignment = Enum.TextXAlignment.Left
label.Font = FONT
label.TextSize = 15
label.TextScaled = true
label.TextWrapped = true
label.ClipsDescendants = true
do
local tsc = Instance.new("UITextSizeConstraint")
tsc.MaxTextSize, tsc.MinTextSize = 15, 8
tsc.Parent = label
end
label.TextColor3 = WHITE
label.Text = name .. ": " .. default
label.Parent = row
local value = default
local minV, maxV = min, max -- v37.93: Overwrite Limits (Extra Games tab) can lift these
local function set(v)
value = math.clamp(math.floor(v * 100 + 0.5) / 100, minV, maxV)
label.Text = name .. ": " .. value
onChange(value)
if gsReg then GS.put(gsReg, value) end
if pmReg then MOB.PM.put(pmReg, value) end
end
for idx, sym in ipairs({ "-", "+" }) do
local b = Instance.new("TextButton")
b.Size = UDim2.new(0, 40, 1, -8)
b.Position = UDim2.new(1, idx == 1 and -90 or -46, 0, 4)
acc(b)
b.BorderSizePixel = 0
b.Text = sym
b.Font = FONT
b.TextSize = 22
b.TextColor3 = WHITE
b.Parent = row
block(b, 2)
MOB.shine(b)
local tok = 0
local holding = false
b.InputBegan:Connect(function(i)
if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
holding = true
tok += 1
local my = tok
local rel = MOB.stepRel
local function pitch() return 0.8 + 0.8 * math.clamp((value - min) / math.max(1e-6, max - min), 0, 1) end
set(value + (idx == 1 and -step or step))
sfx("click", pitch())
task.spawn(function()
task.wait(0.4)
local k = 0
while holding and tok == my and b.Parent and MOB.stepRel == rel do
k += 1
local mult = (maxV == math.huge) and math.min(2 ^ math.floor(k / 12), 4096) or 1 -- v37.93: no limit = holding speeds up
set(value + (idx == 1 and -step or step) * mult)
sfx("tick", pitch())
task.wait(0.07)
end
end)
end)
b.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
holding = false
end
end)
end
local setter = function(v) set(v) end
do -- v37.93: Overwrite Limits (Extra Games tab) + Unlimited (Settings tab) hook
local isExtra = page == MOB.extraGP
local lifted = false
MOB.limHooks = MOB.limHooks or {}
local function refresh()
local off = MOB.limAll or (isExtra and MOB.limOff) or false
if page == settingsP and (name == "Menu Size" or name == "Menu Transparency") then off = false end -- v37.96: these two keep their limits so the menu itself can never break
if off == lifted then return end
lifted = off
if off then minV, maxV = -math.huge, math.huge else minV, maxV = min, max set(value) end
end
table.insert(MOB.limHooks, refresh)
refresh()
end
pmReg = MOB.PM.reg(page, "s", name, function() return value end, function(v) if type(v) == "number" then set(v) end end, default)
if gsReg then GS.add(gsReg, function(v) if type(v) == "number" then set(v) end end) end
return setter
end
local S = { walk = 16, jump = 50, fly = 60 }
local G = { grav = 196.2 }
local statsDirty = false
local freecamOn = false
local function applyStats()
local h = getHum()
if h then
h.WalkSpeed = S.walk
h.UseJumpPower = true
h.JumpPower = S.jump
end
end
do
local pad = Instance.new("Frame")
pad.Name = "HH_MobilePad"
pad.AnchorPoint = Vector2.new(1, 0)
pad.Position = UDim2.new(1, -160, 0, 70)
pad.Size = UDim2.fromOffset(196, 130)
pad.BackgroundTransparency = 1
pad.Parent = gui
local lay = Instance.new("UIListLayout")
lay.FillDirection = Enum.FillDirection.Horizontal
lay.Wraps = true
lay.Padding = UDim.new(0, 6)
lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
lay.SortOrder = Enum.SortOrder.LayoutOrder
lay.Parent = pad
local order = 0
function MOB.add(key, text, onDown, onUp)
order += 1
local b = Instance.new("TextButton")
b.LayoutOrder = order
b.Size = UDim2.fromOffset(60, 60)
acc(b)
b.BorderSizePixel = 0
b.Text = text
b.Font = Enum.Font.GothamBlack
b.TextSize = 13
b.TextColor3 = WHITE
b.Visible = false
b.Parent = pad
block(b, 3)
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
MOB.held[key] = true
if onDown then task.spawn(onDown) end
end
end)
b.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
if MOB.held[key] then
MOB.held[key] = false
if onUp then task.spawn(onUp) end
end
end
end)
MOB.btns[key] = b
return b
end
function MOB.show(key, v)
local b = MOB.btns[key]
if b then
b.Visible = v and true or false
if not v then MOB.held[key] = false end
end
end
end
addHeader(moveP, "FLIGHT")
local flyConn, bv, bg
local flyUp, flyDown, flyBoost = false, false, false
local controls
task.spawn(function() -- never block the load: some games (Bee Swarm) have no / a replaced PlayerModule
pcall(function()
local ps = player:FindFirstChild("PlayerScripts") or player:WaitForChild("PlayerScripts", 5)
local pm = ps and (ps:FindFirstChild("PlayerModule") or ps:WaitForChild("PlayerModule", 5))
if pm then controls = require(pm):GetControls() end
end)
end)
local flyPad = Instance.new("Frame")
flyPad.Size = UDim2.fromOffset(130, 200)
flyPad.AnchorPoint = Vector2.new(1, 1)
flyPad.Position = UDim2.new(1, -20, 1, -120)
flyPad.BackgroundTransparency = 1
flyPad.Visible = false
flyPad.Parent = gui
local function holdButton(text, y, setter)
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(60, 60)
b.Position = UDim2.fromOffset(0, y)
acc(b)
b.BorderSizePixel = 0
b.Text = text
b.Font = Enum.Font.GothamBlack
b.TextSize = 24
b.TextColor3 = WHITE
b.Parent = flyPad
block(b, 3)
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then setter(true) end
end)
b.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then setter(false) end
end)
end
local startFly, stopFly
do -- v10 flight + extras (scoped to stay under the 200-local limit)
holdButton("\u{25B2}", 0, function(v) flyUp = v end)
holdButton("\u{25BC}", 70, function(v) flyDown = v end)
holdButton(">>", 140, function(v) flyBoost = v end)
local TS = game:GetService("TweenService")
local FLYCFG = { boost = 2.5, lite = false, cruise = false, aura = false, rainbow = false, style = 1, lines = true, shared = false, anim = 1, track = nil, trackChar = nil }
FLYCFG.poses = {
{ "Float", { R15 = 507785072, R6 = 180436148 } },
{ "Swim Fly", { R15 = 507784897, R6 = 180436148 } },
{ "Skydive", { R15 = 507767968, R6 = 180436148 } },
{ "Climb Up", { R15 = 507765644, R6 = 180436334 } },
}
function FLYCFG.sharedStop()
if FLYCFG.track then pcall(function() FLYCFG.track:Stop(0.2) end) FLYCFG.track = nil end
FLYCFG.trackChar = nil
end
function FLYCFG.sharedPlay(h)
if FLYCFG.trackChar ~= h.Parent or not FLYCFG.track then
FLYCFG.sharedStop()
local an = h:FindFirstChildOfClass("Animator")
if not an then an = Instance.new("Animator") an.Parent = h end
local a = Instance.new("Animation")
local rig = (h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
a.AnimationId = "rbxassetid://" .. FLYCFG.poses[FLYCFG.anim][2][rig]
local ok, tr = pcall(function() return an:LoadAnimation(a) end)
if not ok or not tr then return end
tr.Priority = Enum.AnimationPriority.Action4
tr.Looped = true
tr:Play(0.2)
FLYCFG.track, FLYCFG.trackChar = tr, h.Parent
end
end
function FLYCFG.gust(vol, rate, dur) -- a soft rush of wind that swells and fades (start / stop / boost / sonic)
if not SETTINGS.sfx then return end
local w = Instance.new("Sound")
w.SoundId = "rbxasset://sounds/action_falling.ogg"
w.Looped = true
w.Volume = 0
w.PlaybackSpeed = rate * (0.94 + math.random() * 0.12)
w.Parent = SoundService
w:Play()
TS:Create(w, TweenInfo.new(dur * 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = SETTINGS.vol * vol }):Play()
task.delay(dur * 0.35, function()
if w.Parent then TS:Create(w, TweenInfo.new(dur * 0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0 }):Play() end
end)
Debris:AddItem(w, dur + 0.2)
end
local flyFx = {}
local flyVel = Vector3.zero
local flyActive = false
MOB.isFlying = function() return flyActive end -- v37.79: lets Damage Aura know when you fly
local flyBrake = false
local flyMotors = {}
local flyBaseFov = nil
local poseA = 0.2
local function padButton(text, x, y, onDown, onUp)
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(60, 60)
b.Position = UDim2.fromOffset(x, y)
acc(b)
b.BorderSizePixel = 0
b.Text = text
b.Font = Enum.Font.GothamBlack
b.TextSize = 16
b.TextColor3 = WHITE
b.Parent = flyPad
block(b, 3)
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then onDown() end
end)
b.InputEnded:Connect(function(i)
if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and onUp then onUp() end
end)
end
local function flySmooth(x)
return x * x * (3 - 2 * x)
end
local function flyRing(pos, normal, size, color, life)
life = life or 0.5
color = color or ACCENT
local r = Instance.new("Part")
r.Anchored = true
r.CanCollide = false
r.CanQuery = false
r.CanTouch = false
r.CastShadow = false
r.Material = Enum.Material.Neon
r.Color = color
r.Transparency = 0.35
r.Size = Vector3.new(1, 1, 0.25)
r.CFrame = CFrame.lookAt(pos, pos + normal)
r.Parent = workspace
TS:Create(r, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = Vector3.new(size, size, 0.25),
Transparency = 1,
}):Play()
Debris:AddItem(r, life + 0.1)
do -- bright inner ring that expands a little slower, plus a soft flash
local r2 = Instance.new("Part")
r2.Anchored, r2.CanCollide, r2.CanQuery, r2.CanTouch, r2.CastShadow = true, false, false, false, false
r2.Material = Enum.Material.Neon
r2.Color = Color3.new(1, 1, 1)
r2.Transparency = 0.15
r2.Size = Vector3.new(0.6, 0.6, 0.12)
r2.CFrame = CFrame.lookAt(pos, pos + normal)
r2.Parent = workspace
TS:Create(r2, TweenInfo.new(life * 0.85, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
Size = Vector3.new(size * 0.62, size * 0.62, 0.12),
Transparency = 1,
}):Play()
Debris:AddItem(r2, life + 0.1)
local fl = Instance.new("PointLight")
fl.Color, fl.Range, fl.Brightness = color, math.clamp(size, 8, 30), 3
fl.Parent = r
TS:Create(fl, TweenInfo.new(life), { Brightness = 0 }):Play()
end
MOB.pixels(pos, normal, math.clamp(math.floor(size / 2.0), 6, 18), color, size * 1.4, life + 0.3)
end
local function flyStreak(center, dir, speed)
local side = dir:Cross(Vector3.yAxis)
if side.Magnitude < 0.1 then side = dir:Cross(Vector3.xAxis) end
side = side.Unit
local up2 = side:Cross(dir).Unit
local ang = math.random() * math.pi * 2
local rad = 5 + math.random() * 9
local off = (side * math.cos(ang) + up2 * math.sin(ang)) * rad + dir * (math.random() * 34 - 6)
local s = Instance.new("Part")
s.Anchored = true
s.CanCollide = false
s.CanQuery = false
s.CanTouch = false
s.CastShadow = false
s.Material = Enum.Material.Neon
s.Color = (math.random() < 0.5) and WHITE or ACCENT
s.Transparency = 0.35
s.Size = Vector3.new(0.1, 0.1, 4 + math.random() * 6 + speed * 0.04)
s.CFrame = CFrame.lookAt(center + off, center + off + dir)
s.Parent = workspace
TS:Create(s, TweenInfo.new(0.4, Enum.EasingStyle.Linear), { Transparency = 1 }):Play()
Debris:AddItem(s, 0.5)
end
local function flyAddTrail(part, a, b, life, color)
if not part then return nil end
local a0 = Instance.new("Attachment")
a0.Position = a
a0.Parent = part
local a1 = Instance.new("Attachment")
a1.Position = b
a1.Parent = part
local tr = Instance.new("Trail")
tr.Attachment0 = a0
tr.Attachment1 = a1
tr.Lifetime = life
tr.LightEmission = 1
tr.FaceCamera = true
tr.Color = color or ColorSequence.new(ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.3, 1)
tr.Enabled = false
tr.Parent = part
table.insert(flyFx, a0)
table.insert(flyFx, a1)
table.insert(flyFx, tr)
return tr
end
local function flyGetMotors(char, rig)
local want = (rig == "R6")
and { "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" }
or { "Neck", "Waist", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "RightWrist", "LeftWrist", "RightHip", "LeftHip", "RightKnee", "LeftKnee", "RightAnkle", "LeftAnkle" }
local lookup = {}
for _, n in ipairs(want) do lookup[n] = true end
local M = {}
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("Motor6D") and lookup[d.Name] and not M[d.Name] then
M[d.Name] = { motor = d, cur = CFrame.new() }
end
end
return M
end
local FLY_RIGHT_ARM = { ["Right Shoulder"] = true, RightShoulder = true, RightElbow = true, RightWrist = true }
local function fset(M, name, cf)
local m = M[name]
if m and m.motor.Parent then
if FLY_RIGHT_ARM[name] then -- v37.79: while a tool is held, leave the right arm alone so sword grip / swing animations still work while flying
local ch = m.motor:FindFirstAncestorOfClass("Model")
if ch and ch:FindFirstChildOfClass("Tool") then
m.cur = m.motor.Transform
return
end
end
m.cur = m.cur:Lerp(cf, poseA)
m.motor.Transform = m.cur
end
end
local function flyLerp(a, b, x)
return a + (b - a) * x
end
local function flyPose(rig, M, t, s, lean, bank, boosting, dt, bfrac, pitch, vy, accel, brake)
poseA = 1 - math.exp(-12 * dt)
local sw = math.sin(t * 1.7)
local sw2 = math.sin(t * 2.3 + 1)
local breathe = math.sin(t * 2.1)
local ph = t * (7 + s * 6 + bfrac * 6)
local flutter = math.sin(ph)
local head = math.min(lean * 0.55, 1.0)
local dive = math.clamp(-pitch / 0.9, 0, 1) * s -- skydiver spread
local climb = math.clamp(pitch / 0.9, 0, 1) * s -- arms up, legs together
local jet = bfrac -- boost: streamlined
local flare = brake -- braking: arms wide, legs forward, like landing
local shake = math.sin(t * 43) * 0.035 * jet -- boost turbulence
local st = FLYCFG.style
if st == 2 then jet = math.max(jet, 0.9) end -- Jet: always streamlined, arms swept back
if st == 3 then dive = math.max(dive, s) end -- Skydiver: belly-down spread
local armLift = flyLerp(0.2, math.pi * 0.9, s)
armLift = flyLerp(armLift, 0.12, jet)
armLift = flyLerp(armLift, math.pi * 0.5, dive * 0.85)
armLift = flyLerp(armLift, 0.75, flare)
armLift = armLift - accel * 0.18 * s -- arms get pulled back when you surge forward
local spread = flyLerp(0.38, 0.12, s)
spread = spread * (1 - 0.7 * jet) + 0.95 * dive
spread = flyLerp(spread, 1.1, flare)
local armSway = 0.06 * sw * (1 - s) + 0.05 * math.sin(ph * 0.5) * s
if st == 4 then -- Wingsuit: arms held wide like wings, gentle ripple
armLift = math.pi * 0.5 - accel * 0.1 * s
spread = flyLerp(spread, 1.3 + 0.08 * math.sin(ph * 0.4), s)
end
local armR = armLift - bank * 0.45 * s + armSway + shake
local armL = armLift + bank * 0.45 * s + armSway - shake
local kickAmp = 0.26 * s * (1 - 0.8 * jet) * (1 - 0.5 * climb) * (1 - flare)
if st == 4 then kickAmp = kickAmp * 0.2 end
local kick = flutter * kickAmp
local hip = -0.14 * s + 0.1 * (1 - s) + 0.06 * sw * (1 - s) - 0.12 * dive + 0.04 * climb
hip = hip - accel * 0.12 * s + flare * 0.55
local kneeBase = 0.28 * (1 - s) + 0.1 * jet + 0.45 * flare
if rig == "R15" then
fset(M, "Neck", CFrame.Angles(head + 0.04 * sw * (1 - s) + 0.2 * dive - 0.15 * flare, 0, bank * 0.2))
fset(M, "Waist", CFrame.Angles(0.14 * s + 0.03 * sw + 0.1 * climb + 0.025 * breathe - 0.2 * flare, 0.03 * sw2, -bank * 0.2))
fset(M, "RightShoulder", CFrame.Angles(armR, 0, spread))
fset(M, "LeftShoulder", CFrame.Angles(armL, 0, -spread))
local el = flyLerp(0.5, 0.06, s) * (1 - jet) + 0.2 * dive + 0.25 * flare
fset(M, "RightElbow", CFrame.Angles(el + shake, 0, 0))
fset(M, "LeftElbow", CFrame.Angles(el - shake, 0, 0))
local wr = 0.12 * (1 - s) + 0.12 * sw2 * s * (1 - jet) - 0.3 * flare
fset(M, "RightWrist", CFrame.Angles(wr, 0, 0))
fset(M, "LeftWrist", CFrame.Angles(wr, 0, 0))
fset(M, "RightHip", CFrame.Angles(hip + kick, 0, -0.04 - 0.08 * dive - 0.1 * flare))
fset(M, "LeftHip", CFrame.Angles(hip - kick, 0, 0.04 + 0.08 * dive + 0.1 * flare))
fset(M, "RightKnee", CFrame.Angles(-(kneeBase + (0.12 + 0.3 * (0.5 + 0.5 * flutter)) * s * (1 - jet)), 0, 0))
fset(M, "LeftKnee", CFrame.Angles(-(kneeBase + (0.12 + 0.3 * (0.5 - 0.5 * flutter)) * s * (1 - jet)), 0, 0))
fset(M, "RightAnkle", CFrame.Angles(-(0.15 + 0.55 * s) * (1 - flare) + flutter * 0.2 * s, 0, 0))
fset(M, "LeftAnkle", CFrame.Angles(-(0.15 + 0.55 * s) * (1 - flare) - flutter * 0.2 * s, 0, 0))
else
fset(M, "Neck", CFrame.Angles(-head - 0.04 * sw * (1 - s) - 0.2 * dive + 0.15 * flare, 0, 0))
fset(M, "Right Shoulder", CFrame.Angles(-spread, 0, armR))
fset(M, "Left Shoulder", CFrame.Angles(-spread, 0, -armL))
fset(M, "Right Hip", CFrame.Angles(0, 0, hip + kick))
fset(M, "Left Hip", CFrame.Angles(0, 0, -(hip - kick)))
end
end
local function flyKillTracks(h)
local an = h:FindFirstChildOfClass("Animator")
if an then
local tool = h.Parent and h.Parent:FindFirstChildOfClass("Tool") -- v38.02: with a tool held, only stop the default walk/idle/fall tracks so swings keep playing
for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
local pr = tr.Priority
if not tool or pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Movement then
pcall(function() tr:Stop(0.1) end)
end
end
end
end
padButton("STOP", 70, 0, function() flyBrake = true end, function() flyBrake = false end)
function stopFly()
FLYCFG.sharedStop()
if flyActive then FLYCFG.gust(0.35, 0.75, 0.8) end -- v38.02
do
local w = FLYCFG.wind
FLYCFG.wind = nil
if w then
pcall(function() TS:Create(w, TweenInfo.new(0.35), { Volume = 0 }):Play() end)
task.delay(0.4, function() pcall(function() w:Stop() w:Destroy() end) end)
end
end
if flyConn then flyConn:Disconnect() flyConn = nil end
if bv then bv:Destroy() bv = nil end
if bg then bg:Destroy() bg = nil end
for _, m in pairs(flyMotors) do
pcall(function() m.motor.Transform = CFrame.new() end)
end
flyMotors = {}
for _, o in ipairs(flyFx) do pcall(function() o:Destroy() end) end
flyFx = {}
local cam = workspace.CurrentCamera
if flyBaseFov and cam then
TS:Create(cam, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { FieldOfView = flyBaseFov }):Play()
end
flyBaseFov = nil
flyPad.Visible = freecamOn
flyUp, flyDown, flyBoost, flyBrake = false, false, false, false
local h, r = getHum(), getRoot()
if h then
h.PlatformStand = false
h.CameraOffset = Vector3.zero
end
if r and flyActive then
local look = r.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
local p = r.Position
r.AssemblyAngularVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(p, p + flat)
if h and h.Health > 0 then -- v38.02: keep some momentum so flight ends in a glide instead of a dead stop
local lv = flyVel * 0.45
if lv.Magnitude > 60 then lv = lv.Unit * 60 end
r.AssemblyLinearVelocity = lv
end
if h then h:ChangeState(Enum.HumanoidStateType.Freefall) end
end
flyActive = false
flyVel = Vector3.zero
end
function startFly()
stopFly()
local root, h = getRoot(), getHum()
local char = activeChar()
if not root or not h or not char then return end
flyActive = true
local cam0 = workspace.CurrentCamera
flyBaseFov = cam0.FieldOfView
local rig = (h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.Velocity = Vector3.zero
bv.Parent = root
bg = Instance.new("BodyGyro")
bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
bg.P = 2.5e4
bg.D = 1200
bg.CFrame = root.CFrame
bg.Parent = root
h.PlatformStand = true
flyPad.Visible = true
flyKillTracks(h)
flyMotors = flyGetMotors(char, rig)
local light = Instance.new("PointLight")
light.Color = ACCENT
light.Range = 18
light.Brightness = 0
light.Parent = root
table.insert(flyFx, light)
local aura = Instance.new("Highlight")
aura.FillColor = ACCENT
aura.FillTransparency = 0.65
aura.OutlineColor = WHITE
aura.OutlineTransparency = 0.2
aura.Enabled = false
aura.Parent = char
table.insert(flyFx, aura)
local wasRb, sonic = false, false
local bodyTrail = flyAddTrail(root, Vector3.new(-1.6, 0, 0.8), Vector3.new(1.6, 0, 0.8), 0.5)
local limbTrails = {}
local limbNames = (rig == "R6")
and { "Right Arm", "Left Arm", "Right Leg", "Left Leg" }
or { "RightHand", "LeftHand", "RightFoot", "LeftFoot" }
for _, n in ipairs(limbNames) do
local part = char:FindFirstChild(n)
local tr = flyAddTrail(part, Vector3.new(0, 0, 0.3), Vector3.new(0, 0, -0.3), 0.35)
if tr then table.insert(limbTrails, tr) end
end
local wind = MOB.pe()
wind.Texture = "rbxasset://textures/particles/sparkles_main.dds"
wind.Rate = 0
wind.Lifetime = NumberRange.new(0.4, 0.8)
wind.Speed = NumberRange.new(0)
wind.SpreadAngle = Vector2.new(180, 180)
wind.LightEmission = 1
wind.Color = ColorSequence.new(ACCENT, WHITE)
wind.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
wind.Transparency = NumberSequence.new(0.2, 1)
wind.Parent = root
table.insert(flyFx, wind)
local exAtt = Instance.new("Attachment")
exAtt.Position = Vector3.new(0, -2.4, 0)
exAtt.Parent = root
table.insert(flyFx, exAtt)
local exhaust = MOB.pe()
exhaust.Rate = 0
exhaust.Lifetime = NumberRange.new(0.25, 0.5)
exhaust.Speed = NumberRange.new(6, 12)
exhaust.SpreadAngle = Vector2.new(8, 8)
exhaust.EmissionDirection = Enum.NormalId.Bottom
exhaust.LightEmission = 1
exhaust.Color = ColorSequence.new(WHITE, ACCENT)
exhaust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0) })
exhaust.Transparency = NumberSequence.new(0.1, 1)
exhaust.Parent = exAtt
table.insert(flyFx, exhaust)
local dustPart = Instance.new("Part")
dustPart.Anchored = true
dustPart.CanCollide = false
dustPart.CanQuery = false
dustPart.CanTouch = false
dustPart.Transparency = 1
dustPart.Size = Vector3.new(1, 1, 1)
dustPart.Parent = workspace
table.insert(flyFx, dustPart)
local dust = MOB.pe()
dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
dust.Rate = 0
dust.Lifetime = NumberRange.new(0.6, 1.1)
dust.Speed = NumberRange.new(6, 14)
dust.SpreadAngle = Vector2.new(90, 90)
dust.EmissionDirection = Enum.NormalId.Top
dust.Color = ColorSequence.new(Color3.fromRGB(205, 195, 175))
dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6) })
dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
dust.Parent = dustPart
table.insert(flyFx, dust)
local lineBox = Instance.new("Frame")
lineBox.Name = "HH_SpeedLines"
lineBox.Size = UDim2.fromScale(1, 1)
lineBox.BackgroundTransparency = 1
lineBox.BorderSizePixel = 0
lineBox.Active = false
lineBox.ZIndex = -5
lineBox.Visible = false
lineBox.Parent = gui
table.insert(flyFx, lineBox)
local lineFrames = {}
do
local vps = MOB.vps()
for k = 0, 17 do
local th = (k / 18) * math.pi * 2 + math.random() * 0.15
local rr = 0.34 + math.random() * 0.1
local ln = Instance.new("Frame")
ln.AnchorPoint = Vector2.new(0.5, 0.5)
ln.Position = UDim2.new(0.5, math.sin(th) * rr * vps.X, 0.5, -math.cos(th) * rr * vps.Y)
ln.Size = UDim2.fromOffset(3, 70 + math.random() * 90)
ln.Rotation = math.deg(th)
ln.BackgroundColor3 = WHITE
ln.BackgroundTransparency = 1
ln.BorderSizePixel = 0
ln.ZIndex = -5
ln.Parent = lineBox
table.insert(lineFrames, ln)
end
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { char, player.Character }
rp.RespectCanCollide = true
flyVel = root.AssemblyLinearVelocity * 0.5 + Vector3.new(0, 24, 0)
flyRing(root.Position - Vector3.new(0, 3, 0), Vector3.yAxis, 18, ACCENT, 0.55)
task.delay(0.12, function()
if flyActive and root.Parent then
flyRing(root.Position - Vector3.new(0, 3, 0), Vector3.yAxis, 28, WHITE, 0.6)
end
end)
FLYCFG.gust(0.5, 0.9, 0.9)
if not FLYCFG.lite then -- v38.02: one looping wind bed, volume/pitch follow speed, faded out + destroyed in stopFly
local ws = Instance.new("Sound")
ws.Name = "HH_FlyWind"
ws.SoundId = "rbxasset://sounds/action_falling.ogg"
ws.Looped = true
ws.Volume = 0
ws.PlaybackSpeed = 0.8
ws.Parent = SoundService
ws:Play()
FLYCFG.wind = ws
end
local lean, bank, pitchS = 0, 0, 0
local faceFlat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
if faceFlat.Magnitude < 0.05 then faceFlat = Vector3.new(0, 0, -1) end
faceFlat = faceFlat.Unit
local t, killT, streakAcc, landCd = 0, 0, 0, 0
local boostPrev = false
local prevSpd, accS, brS = 0, 0, 0
local pitchV, bankV, dustAcc = 0, 0, 0
local inputS = Vector3.zero -- smoothed stick / key input (no snapping)
flyConn = RunService.RenderStepped:Connect(function(dt)
if not root.Parent or not char.Parent or h.Health <= 0 then -- v38.02: death / respawn used to leave this loop, the pad and the effects running
if flyActive then task.defer(stopFly) end
return
end
if freecamOn then
bv.Velocity = Vector3.zero
flyVel = Vector3.zero
return
end
t += dt
local cam = workspace.CurrentCamera
local move = controls and controls:GetMoveVector() or Vector3.zero
local dir = cam.CFrame:VectorToWorldSpace(move)
local up = 0
if flyUp or UIS:IsKeyDown(Enum.KeyCode.Space) then up += 1 end
if flyDown or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then up -= 1 end
local want = dir + Vector3.new(0, up, 0)
if FLYCFG.cruise and move.Magnitude < 0.1 and up == 0 then want = cam.CFrame.LookVector end
local braking = flyBrake or (UIS:IsKeyDown(Enum.KeyCode.B) and not UIS:GetFocusedTextBox())
if braking then want = Vector3.zero end
if want.Magnitude > 1 then want = want.Unit end
local moving = want.Magnitude > 0.05
local boosting = moving and (flyBoost or UIS:IsKeyDown(Enum.KeyCode.LeftShift))
local cap = S.fly * (boosting and FLYCFG.boost or 1)
inputS = inputS:Lerp(want, 1 - math.exp(-14 * dt))
local spdFrac = math.clamp(flyVel.Magnitude / math.max(S.fly, 1), 0, 2.5)
if moving and inputS.Magnitude > 0.03 then
local wd = inputS.Unit
local along = flyVel:Dot(wd)
local lateral = flyVel - wd * along
local targetAlong = cap * math.min(inputS.Magnitude, 1)
local rateA
if along > targetAlong then
local over = along / math.max(targetAlong, 1)
rateA = 1.1 + 0.9 * over * over
elseif along < 0 then
rateA = 11 -- reversing: strong thrust against your motion
else
rateA = boosting and 8 or 5.5
end
along += (targetAlong - along) * (1 - math.exp(-rateA * dt))
local carve = 8.5 - 3.5 * math.min(spdFrac, 1.5) / 1.5
lateral *= math.exp(-carve * dt)
flyVel = wd * along + lateral
else
local drag = braking and 10 or (1.4 + 0.5 * math.min(spdFrac, 2))
flyVel *= math.exp(-drag * dt)
if flyVel.Magnitude < 0.05 then flyVel = Vector3.zero end
end
if math.abs(want.Y) < 0.05 and not braking then
flyVel = Vector3.new(flyVel.X, flyVel.Y * math.exp(-1.6 * dt), flyVel.Z)
end
if boosting then
flyVel += Vector3.new(
math.noise(t * 5, 0.31, 0.77),
math.noise(0.13, t * 5, 0.52),
math.noise(0.91, 0.27, t * 5)
) * 40 * dt
end
local groundHit = workspace:Raycast(root.Position, Vector3.new(0, -9, 0), rp)
if groundHit and flyVel.Y < 0 and up >= 0 then
local cushion = 1 - math.clamp(groundHit.Distance / 9, 0, 1)
flyVel = Vector3.new(flyVel.X, flyVel.Y + (-flyVel.Y) * cushion * (1 - math.exp(-6 * dt)), flyVel.Z)
end
for _ = 1, 2 do
local sp0 = flyVel.Magnitude
if sp0 > 2 and not noclipOn then
local d0 = flyVel.Unit
local ok, res = pcall(workspace.Spherecast, workspace, root.Position, 1.7, d0 * (sp0 * dt + 1.2), rp)
if ok and res and res.Normal.Magnitude > 0.5 then
local n = res.Normal
local into = flyVel:Dot(n)
if into < 0 then
flyVel = flyVel - n * into * 1.04
end
else
break
end
else
break
end
end
local spd = flyVel.Magnitude
local frac = math.clamp(spd / math.max(S.fly, 1), 0, 1)
local bfrac = (FLYCFG.boost > 1) and math.clamp((spd - S.fly) / (S.fly * (FLYCFG.boost - 1)), 0, 1) or 0
local sm = flySmooth(math.clamp(frac * 2.2, 0, 1))
accS += (math.clamp((spd - prevSpd) / math.max(dt, 1e-3) / 60, -1, 1) - accS) * (1 - math.exp(-8 * dt))
prevSpd = spd
brS += ((braking and spd > 4) and 1 - brS or -brS) * (1 - math.exp(-8 * dt))
local bob = math.sin(t * 2.4) * 1.2 * (1 - frac)
bv.Velocity = flyVel + Vector3.new(0, bob, 0)
if char:FindFirstChildOfClass("Tool") then -- v37.79: a held tool (sword lunge etc.) must not override flight
if bv.Parent ~= root then bv.Parent = root end
if bg and bg.Parent ~= root then bg.Parent = root end
if h and not h.PlatformStand then h.PlatformStand = true end
for _, pn in ipairs({ root, char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") }) do -- v38.02: a nil entry made ipairs skip the R15 torso
for _, d in ipairs(pn:GetChildren()) do
if d ~= bv and d:IsA("BodyVelocity") and d.MaxForce.Magnitude < 1e6 then d:Destroy() end -- the lunge's weak upward force
end
end
root.AssemblyLinearVelocity = bv.Velocity -- cancels the lunge's server velocity kick
end
if boosting and not boostPrev and spd > 1 then
local d = flyVel.Unit
if not FLYCFG.lite then flyRing(root.Position - d * 2, d, 22, WHITE, 0.45) end
if t - (FLYCFG.bsT or -9) > 0.5 then FLYCFG.bsT = t FLYCFG.gust(0.55, 1.2, 0.7) end
end
boostPrev = boosting
local flat = Vector3.new(flyVel.X, 0, flyVel.Z)
local hs = flat.Magnitude
local camLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
local wantFace = faceFlat
if hs > 3 then
wantFace = flat.Unit
elseif spd < 6 and camLook.Magnitude > 0.01 then
wantFace = camLook.Unit
end
local prev = faceFlat
local blended = faceFlat:Lerp(wantFace, 1 - math.exp(-9 * dt))
if blended.Magnitude > 0.01 then faceFlat = blended.Unit end
local p = (spd > 3) and math.asin(math.clamp(flyVel.Y / spd, -1, 1)) or 0
do -- underdamped spring: pitch settles with a tiny overshoot instead of a flat ease
local sdt = math.min(dt, 0.033)
pitchV += ((p - pitchS) * 81 - 2 * 0.75 * 9 * pitchV) * sdt
pitchS += pitchV * sdt
end
local leanTarget = math.clamp(math.rad(90) - pitchS * 0.6, math.rad(18), math.rad(108)) * sm * (FLYCFG.style == 5 and 0.12 or 1)
lean += (leanTarget - lean) * (1 - math.exp(-8 * dt))
local turn = prev:Cross(faceFlat).Y / math.max(dt, 1e-3)
local bankTarget = math.clamp(-turn * 0.14, -0.75, 0.75) * sm * (0.5 + frac * 0.5)
bankTarget += math.sin(t * 1.3) * 0.05 * (1 - sm)
do -- bank spring: rolls into a turn, overshoots a touch, settles back
local sdt = math.min(dt, 0.033)
bankV += ((bankTarget - bank) * 49 - 2 * 0.6 * 7 * bankV) * sdt
bank += bankV * sdt
end
local pos = root.Position
bg.CFrame = CFrame.lookAt(pos, pos + faceFlat) * CFrame.Angles(-lean, 0, 0) * CFrame.Angles(0, bank, 0)
if FLYCFG.shared then
FLYCFG.sharedPlay(h)
else
if FLYCFG.track then FLYCFG.sharedStop() end
killT += dt
if killT > 0.25 then killT = 0 flyKillTracks(h) end
flyPose(rig, flyMotors, t, (FLYCFG.style == 5) and sm * 0.12 or sm, lean, bank, boosting, dt, bfrac, pitchS, flyVel.Y, accS, brS)
end
if FLYCFG.lite then
if bodyTrail then bodyTrail.Enabled = false end
for _, tr in ipairs(limbTrails) do tr.Enabled = false end
wind.Rate = 0
else
if bodyTrail then bodyTrail.Enabled = frac > 0.4 end
for _, tr in ipairs(limbTrails) do tr.Enabled = frac > 0.3 end
wind.Rate = frac * frac * 40 + bfrac * 60
if spd > 1 then
streakAcc += dt * ((frac > 0.55) and (10 + bfrac * 35) or 0)
local n = 0
while streakAcc >= 1 and n < 4 do
streakAcc -= 1
n += 1
flyStreak(pos, flyVel.Unit, spd)
end
if streakAcc > 4 then streakAcc = 0 end
end
end
exhaust.Rate = FLYCFG.lite and 0 or (frac * frac * 30 + bfrac * 90)
if groundHit and not FLYCFG.lite and spd > 25 then
dustPart.CFrame = CFrame.new(groundHit.Position + groundHit.Normal * 0.3)
dustAcc += dt * spd * 0.25
local nEm = 0
while dustAcc >= 1 and nEm < 3 do
dustAcc -= 1
nEm += 1
dust:Emit(1)
end
if dustAcc > 3 then dustAcc = 0 end
end
local lineI = (FLYCFG.lines and not FLYCFG.lite) and math.clamp((frac - 0.55) * 1.6 + bfrac, 0, 1) * 0.9 or 0
lineBox.Visible = lineI > 0.02
if lineBox.Visible then
for _, ln in ipairs(lineFrames) do
ln.BackgroundTransparency = 1 - lineI * (0.25 + math.random() * 0.55)
end
end
if bodyTrail and not FLYCFG.lite then
bodyTrail.WidthScale = NumberSequence.new(0.4 + frac * 0.9, 0)
end
do
local ws = FLYCFG.wind
if ws then
local tv = (SETTINGS.sfx and not FLYCFG.lite) and SETTINGS.vol * 0.3 * math.clamp(frac * 1.6 + bfrac * 0.6, 0, 1.4) or 0
ws.Volume += (tv - ws.Volume) * (1 - math.exp(-5 * dt))
ws.PlaybackSpeed = 0.8 + frac * 0.5 + bfrac * 0.4
end
end
light.Brightness = FLYCFG.aura and (1 + frac * 4 + bfrac * 3) or 0
aura.Enabled = FLYCFG.aura
if FLYCFG.rainbow and not FLYCFG.lite then
wasRb = true
local hue = (t * 0.4) % 1
local cs = ColorSequence.new(Color3.fromHSV(hue, 1, 1), Color3.fromHSV((hue + 0.2) % 1, 1, 1))
if bodyTrail then bodyTrail.Color = cs end
for _, tr in ipairs(limbTrails) do tr.Color = cs end
wind.Color = cs
light.Color = Color3.fromHSV(hue, 0.8, 1)
elseif wasRb then
wasRb = false
local cs = ColorSequence.new(ACCENT, WHITE)
if bodyTrail then bodyTrail.Color = cs end
for _, tr in ipairs(limbTrails) do tr.Color = cs end
wind.Color = cs
light.Color = ACCENT
end
if not FLYCFG.rainbow and bodyTrail and not FLYCFG.lite then
bodyTrail.Color = ColorSequence.new(WHITE:Lerp(ACCENT, math.clamp(frac, 0, 1)), ACCENT)
end
if spd > S.fly * 1.8 and not sonic then
sonic = true
if not FLYCFG.lite and spd > 1 then flyRing(pos, flyVel.Unit, 30, WHITE, 0.5) end
FLYCFG.gust(0.65, 0.65, 1.0)
elseif spd < S.fly * 1.4 then
sonic = false
end
local targetFov = flyBaseFov + 14 * frac + 16 * bfrac
cam.FieldOfView += (targetFov - cam.FieldOfView) * (1 - math.exp(-6 * dt))
h.CameraOffset = (bfrac > 0.2) and (Vector3.new(math.noise(t * 18, 0.37, 0.71), math.noise(0.29, t * 18, 0.53), 0) * 0.6 * bfrac) or Vector3.zero
landCd = math.max(0, landCd - dt)
if landCd <= 0 and flyVel.Y < -6 and not FLYCFG.lite then
local hit = workspace:Raycast(pos, Vector3.new(0, -7, 0), rp)
if hit then
flyRing(hit.Position + hit.Normal * 0.2, hit.Normal, 12, WHITE, 0.45)
landCd = 0.6
end
end
end)
end
addToggle(moveP, "Fly", startFly, stopFly)
addStepper(moveP, "Fly Speed", 10, 300, 10, S.fly, function(v) S.fly = v end)
addStepper(moveP, "Boost Multiplier", 1.5, 6, 0.5, FLYCFG.boost, function(v) FLYCFG.boost = v end)
addToggle(moveP, "Fly Lite Mode (no effects)", function() FLYCFG.lite = true end, function() FLYCFG.lite = false end)
addToggle(moveP, "Fly Cruise Control (auto-forward)", function() FLYCFG.cruise = true end, function() FLYCFG.cruise = false end)
addToggle(moveP, "Fly Aura (glow + light)", function() FLYCFG.aura = true end, function() FLYCFG.aura = false end)
addToggle(moveP, "Fly Rainbow Trails", function() FLYCFG.rainbow = true end, function() FLYCFG.rainbow = false end)
local linesT = addToggle(moveP, "Fly Screen Speed Lines", function() FLYCFG.lines = true end, function() FLYCFG.lines = false end)
linesT.set(true)
addToggle(moveP, "Fly Animation: Everyone Sees It", function() FLYCFG.shared = true end, function() FLYCFG.shared = false end)
do
local sharedBtn
sharedBtn = addAction(moveP, "Shared Fly Pose: Float (tap to change)", function()
FLYCFG.anim = FLYCFG.anim % #FLYCFG.poses + 1
FLYCFG.trackChar = nil
sharedBtn.Text = "Shared Fly Pose: " .. FLYCFG.poses[FLYCFG.anim][1] .. " (tap to change)"
sharedBtn:SetAttribute("S", string.lower(sharedBtn.Text))
end)
end
addLabel(moveP, "Everyone Sees It: plays a real Roblox animation through your Animator, which Roblox replicates to every player. Your body tilt and banking already replicate because they move your root part. The custom limb poses of the normal fly stay local-only, so this mode replaces them.")
local FLY_STYLES = { "Superman", "Jet", "Skydiver", "Wingsuit", "Float" }
local styleBtn
styleBtn = addAction(moveP, "Fly Style: Superman (tap to change)", function()
FLYCFG.style = FLYCFG.style % #FLY_STYLES + 1
styleBtn.Text = "Fly Style: " .. FLY_STYLES[FLYCFG.style] .. " (tap to change)"
styleBtn:SetAttribute("S", string.lower(styleBtn.Text))
end)
addLabel(moveP, "Fly: move with the stick / WASD (you fly where the camera looks), Space or the up arrow to rise, Ctrl or the down arrow to sink. Hold Shift (or >>) to boost, hold B (or STOP) to brake, You pitch into climbs and dives, bank into turns, glide when you let go, and the camera shakes at boost speed.")
local ModAnim = {}
do
local IDS = {
R15 = { climb = 507765644, jump = 507765000, fall = 507767968 },
R6 = { climb = 180436334, jump = 125750702, fall = 180436148 },
}
local tracks = {}
local trackChar
local tiltState = {}
local rotToken = 0
local function rigOf(h)
return (h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
end
function ModAnim.play(name, speed, looped)
local h = getHum()
if not h then return nil end
if trackChar ~= h.Parent then
tracks = {}
trackChar = h.Parent
end
local tr = tracks[name]
if not tr then
local animator = h:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = h
end
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. IDS[rigOf(h)][name]
local ok, t = pcall(function() return animator:LoadAnimation(a) end)
if not ok or not t then return nil end
t.Priority = Enum.AnimationPriority.Action
tracks[name] = t
tr = t
end
tr.Looped = looped and true or false
if not tr.IsPlaying then tr:Play(0.1) end
tr:AdjustSpeed(speed or 1)
return tr
end
function ModAnim.stop(name)
local tr = tracks[name]
if tr and tr.IsPlaying then tr:Stop(0.15) end
end
function ModAnim.restart(name, speed)
local tr = tracks[name]
if tr and tr.IsPlaying then tr:Stop(0) end
return ModAnim.play(name, speed, false)
end
function ModAnim.tilt(key, on, pitchDeg, rollDeg, dt, rate)
local s = tiltState[key]
if not s then
s = { p = 0, r = 0 }
tiltState[key] = s
end
if not on and s.p == 0 and s.r == 0 then return end
local k = 1 - math.exp(-(rate or 8) * dt)
s.p += ((on and pitchDeg or 0) - s.p) * k
s.r += ((on and (rollDeg or 0) or 0) - s.r) * k
if not on and math.abs(s.p) < 0.4 and math.abs(s.r) < 0.4 then s.p, s.r = 0, 0 end
local r = getRoot()
if not r then return end
local rv = r.CFrame.RightVector
local rflat = Vector3.new(rv.X, 0, rv.Z)
if rflat.Magnitude < 0.05 then return end
local fwd = Vector3.yAxis:Cross(rflat.Unit)
local pos = r.Position
r.AssemblyAngularVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(pos, pos + fwd) * CFrame.Angles(-math.rad(s.p), 0, math.rad(s.r))
end
function ModAnim.rot(dur, angleFn)
local r0 = getRoot()
if not r0 then return end
rotToken += 1
local token = rotToken
local look = r0.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
local t0 = os.clock()
local conn
conn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if not r or token ~= rotToken then conn:Disconnect() return end
local a = math.clamp((os.clock() - t0) / dur, 0, 1)
local pos = r.Position
r.AssemblyAngularVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(pos, pos + flat) * CFrame.Angles(-angleFn(a), 0, 0)
if a >= 1 then conn:Disconnect() end
end)
end
function ModAnim.flip(dur, dir)
ModAnim.rot(dur or 0.55, function(a)
return (a * a * (3 - 2 * a)) * 2 * math.pi * (dir or 1)
end)
end
function ModAnim.lean(dur, peakDeg)
ModAnim.rot(dur or 0.4, function(a)
return math.rad(peakDeg or 50) * math.sin(math.pi * a)
end)
end
function ModAnim.trail(life, color)
local r = getRoot()
if not r then return end
local a0 = Instance.new("Attachment")
a0.Position = Vector3.new(-1.4, 0, 0.4)
a0.Parent = r
local a1 = Instance.new("Attachment")
a1.Position = Vector3.new(1.4, 0, 0.4)
a1.Parent = r
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.35
tr.LightEmission = 1
tr.FaceCamera = true
tr.Color = ColorSequence.new(color or ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = r
task.delay(life or 0.5, function()
tr.Enabled = false
Debris:AddItem(tr, 0.5)
Debris:AddItem(a0, 0.5)
Debris:AddItem(a1, 0.5)
end)
end
function ModAnim.flash(dur)
local parts = {}
for _, p in ipairs(charParts()) do table.insert(parts, p) end
local t0 = os.clock()
local conn
conn = RunService.RenderStepped:Connect(function()
local a = (os.clock() - t0) / (dur or 0.25)
local v = a >= 1 and 0 or math.sin(a * math.pi)
for _, p in ipairs(parts) do
if p.Parent then p.LocalTransparencyModifier = v end
end
if a >= 1 then conn:Disconnect() end
end)
end
end
do -- Extra tab scope
addHeader(extraP, "THEMES")
themeLabel = addAction(extraP, "Menu Color: " .. themeName .. " (tap to change)", function()
local idx = 1
for i, t in ipairs(THEMES) do if t[1] == themeName then idx = i end end
setTheme(THEMES[idx % #THEMES + 1][1])
end)
addAction(extraP, "Previous Menu Color", function()
local idx = 1
for i, t in ipairs(THEMES) do if t[1] == themeName then idx = i end end
setTheme(THEMES[(idx - 2) % #THEMES + 1][1])
end)
do -- swatch grids: tap a square to pick it
local function grid()
local wrap = Instance.new("Frame")
wrap.Size = UDim2.new(1, -12, 0, 0)
wrap.AutomaticSize = Enum.AutomaticSize.Y
wrap.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
wrap.BorderSizePixel = 0
wrap.Parent = extraP
block(wrap, 2)
local gl = Instance.new("UIGridLayout")
gl.CellSize = UDim2.fromOffset(26, 26)
gl.CellPadding = UDim2.fromOffset(5, 5)
gl.SortOrder = Enum.SortOrder.LayoutOrder
gl.Parent = wrap
local pd = Instance.new("UIPadding")
pd.PaddingTop, pd.PaddingBottom, pd.PaddingLeft, pd.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
pd.Parent = wrap
return wrap
end
local function swatch(wrap, i, color, fn)
local b = Instance.new("TextButton")
b.Text = ""
b.AutoButtonColor = false
b.BackgroundColor3 = color or WHITE
b.BorderSizePixel = 0
b.LayoutOrder = i
b.Parent = wrap
block(b, 2)
b.MouseEnter:Connect(function() sfx("hover") end)
b.Activated:Connect(function() sfx("swatch") fn() end)
return b
end
local aw = grid()
for i, t in ipairs(THEMES) do
local b = swatch(aw, i, t[2], function() setTheme(t[1]) end)
if t[1] == "Custom" then MOB.customSw = b end
if not t[2] then
local g = Instance.new("UIGradient")
if t[3] then
local kp = {}
for pi, pc in ipairs(t[3]) do kp[pi] = ColorSequenceKeypoint.new((pi - 1) / (#t[3] - 1), pc) end
g.Color = ColorSequence.new(kp)
else
g.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 220, 40)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(60, 255, 90)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(40, 220, 255)),
ColorSequenceKeypoint.new(0.8, Color3.fromRGB(110, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 200)),
})
end
g.Parent = b
end
end
end
addHeader(extraP, "THEME STUDIO")
addLabel(extraP, "Mix your own accent colour with the Red / Green / Blue steppers (applies live) or type a hex code. 'Custom' and the animated themes (Fire, Aurora, Ocean Wave, Candy, Galaxy ...) are the last swatches in the colour grid above.")
MOB.cust = { store.get("customR", 255), store.get("customG", 120), store.get("customB", 0) }
local function customApply()
local c = Color3.fromRGB(MOB.cust[1], MOB.cust[2], MOB.cust[3])
MOB.customT[2] = c
if MOB.customSw then MOB.customSw.BackgroundColor3 = c end
if themeName ~= "Custom" then
setTheme("Custom")
else
applyAccent(c)
setBorder(c)
end
MOB.saveSoon("customR", MOB.cust[1])
MOB.saveSoon("customG", MOB.cust[2])
MOB.saveSoon("customB", MOB.cust[3])
end
local sR = addStepper(extraP, "Custom Red", 0, 255, 5, MOB.cust[1], function(v) MOB.cust[1] = v customApply() end)
local sG = addStepper(extraP, "Custom Green", 0, 255, 5, MOB.cust[2], function(v) MOB.cust[2] = v customApply() end)
local sB = addStepper(extraP, "Custom Blue", 0, 255, 5, MOB.cust[3], function(v) MOB.cust[3] = v customApply() end)
MOB.hexBox = makeBox(extraP, "Hex colour, e.g. FF3C78")
addAction(extraP, "Apply Hex Colour", function()
local hx = string.gsub(MOB.hexBox.Text, "[^%x]", "")
if #hx == 3 then hx = string.gsub(hx, "(%x)", "%1%1") end
local r, g, b = tonumber(string.sub(hx, 1, 2), 16), tonumber(string.sub(hx, 3, 4), 16), tonumber(string.sub(hx, 5, 6), 16)
if #hx ~= 6 or not r or not g or not b then
sfx("error")
if MOB.toast then MOB.toast("Type a 3 or 6 digit hex code", Color3.fromRGB(255, 120, 120)) end
return
end
sR(r) sG(g) sB(b)
sfx("theme")
end)
local sSpd = addStepper(extraP, "Animated Theme Speed", 0.2, 3, 0.2, MOB.themeSpeed, function(v) MOB.themeSpeed = v MOB.saveSoon("themeSpeed", v) end)
stroke.Thickness = store.get("borderTh", 4)
local sTh = addStepper(extraP, "Border Thickness", 2, 8, 1, stroke.Thickness, function(v) stroke.Thickness = v MOB.saveSoon("borderTh", v) end)
local sGl = addStepper(extraP, "Window Glow", 0, 100, 5, MOB.glowV or 35, function(v) MOB.setGlow(v) MOB.saveSoon("glowV", v) end)
MOB.FONTS = { { "Arcade", Enum.Font.Arcade }, { "SciFi", Enum.Font.SciFi }, { "Gotham Black", Enum.Font.GothamBlack }, { "Bangers", Enum.Font.Bangers } }
MOB.fontName = store.get("menuFont", "Arcade")
function MOB.setFont(name, save)
local nf
for _, f in ipairs(MOB.FONTS) do
if f[1] == name then nf = f[2] end
end
if not nf then
name = "Arcade"
nf = Enum.Font.Arcade
end
local old = FONT
if nf ~= old then
for _, o in ipairs(gui:GetDescendants()) do
if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Font == old then o.Font = nf end
end
FONT = nf
end
MOB.fontName = name
if save then store.set("menuFont", name) end
if MOB.fontLabel then MOB.fontLabel.Text = "Menu Font: " .. name .. " (tap to change)" end
end
MOB.fontLabel = addAction(extraP, "Menu Font: " .. MOB.fontName .. " (tap to change)", function()
local idx = 1
for i, f in ipairs(MOB.FONTS) do
if f[1] == MOB.fontName then idx = i end
end
MOB.setFont(MOB.FONTS[idx % #MOB.FONTS + 1][1], true)
sfx("swatch")
end)
function MOB.setScan(on) -- CRT scanlines over the whole window
MOB.scanOn = on
if on and not MOB.scanF then
local f = Instance.new("Frame")
f.Name = "HH_Scan"
f.Size = UDim2.fromScale(1, 1)
f.BackgroundTransparency = 1
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 12
local ly = Instance.new("UIListLayout")
ly.Padding = UDim.new(0, 2)
ly.Parent = f
for _ = 1, 170 do
local l = Instance.new("Frame")
l.Size = UDim2.new(1, 0, 0, 1)
l.BackgroundColor3 = BLACK
l.BackgroundTransparency = 0.82
l.BorderSizePixel = 0
l.Active = false
l.ZIndex = 12
l.Parent = f
end
f.Parent = main
MOB.scanF = f
end
if MOB.scanF then MOB.scanF.Visible = on end
end
local function optToggle(label, key, default, apply)
local on = store.get(key, default)
local b
local function refresh() b.Text = label .. ": " .. (on and "ON" or "OFF") .. " (tap to change)" end
b = addAction(extraP, label, function()
on = not on
store.set(key, on)
refresh()
apply(on)
sfx(on and "on" or "off")
end)
refresh()
apply(on)
return function(v) on = v store.set(key, v) refresh() apply(v) end
end
local fxSet = optToggle("UI Effects", "uiFx", true, function(v) MOB.fxOn = v end)
do -- v37.77: glossy UI + loader music options
optToggle("Glossy UI (shine on every button)", "glossUI", false, function(v) MOB.setGloss(v) end)
addStepper(extraP, "Gloss Strength", 1, 10, 1, MOB.glossStr, function(v) MOB.glossStr = v MOB.setGloss() MOB.saveSoon("glossStr", v) end)
optToggle("Loading Screen Music", "loadMusicOn", true, function() end)
addStepper(extraP, "Loading Music Volume", 0, 1, 0.1, store.get("loadMusicVol", 0.6), function(v) store.set("loadMusicVol", v) end)
end
local scanSet = optToggle("CRT Scanlines", "scanOn", false, function(v) MOB.setScan(v) end)
local brSet = optToggle("Corner Brackets", "bracketsOn", true, function(v)
for _, c in ipairs(main:GetChildren()) do
if c.Name == "HH_Bracket" then c.Visible = v end
end
end)
local spSet = optToggle("Orbiting Spark", "sparkOn", true, function(v)
MOB.sparkOn = v
for _, c in ipairs(main:GetChildren()) do
if c.Name == "HH_Spark" then c.Visible = v end
end
end)
addHeader(extraP, "UI TUNING") -- v38.02
MOB.sAnim = addStepper(extraP, "Animation Speed (0 = instant)", 0, 2, 0.25, tonumber(store.get("animSpd", 1)) or 1, function(v)
MOB.animK = (v <= 0) and 0 or 1 / v
MOB.saveSoon("animSpd", v)
end)
MOB.sFx = addStepper(extraP, "UI Effect Intensity", 0, 2, 0.25, MOB.fxK, function(v)
MOB.fxK = v
MOB.saveSoon("fxK", v)
end)
addAction(extraP, "Reset Theme Studio to Default", function()
setTheme("Orange")
MOB.setTone("Carbon")
sSpd(1) sTh(4) sGl(35)
if MOB.sAnim then MOB.sAnim(1) end
if MOB.sFx then MOB.sFx(1) end
if MOB.sTr then MOB.sTr(0) end
MOB.setFont("Arcade", true)
fxSet(true) scanSet(false) brSet(true) spSet(true)
sfx("confirm")
if MOB.toast then MOB.toast("Theme Studio reset", ACCENT) end
end)
MOB.setFont(MOB.fontName)
addHeader(extraP, "WINDOW TONE")
MOB.toneLabel = addAction(extraP, "Window Tone: " .. MOB.tone .. " (tap to change)", function()
local idx = 1
for i, t in ipairs(MOB.TONES) do if t[1] == MOB.tone then idx = i end end
MOB.setTone(MOB.TONES[idx % #MOB.TONES + 1][1])
end)
do
local wrap = Instance.new("Frame")
wrap.Size = UDim2.new(1, -12, 0, 0)
wrap.AutomaticSize = Enum.AutomaticSize.Y
wrap.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
wrap.BorderSizePixel = 0
wrap.Parent = extraP
block(wrap, 2)
local gl = Instance.new("UIGridLayout")
gl.CellSize = UDim2.fromOffset(38, 26)
gl.CellPadding = UDim2.fromOffset(5, 5)
gl.SortOrder = Enum.SortOrder.LayoutOrder
gl.Parent = wrap
local pd = Instance.new("UIPadding")
pd.PaddingTop, pd.PaddingBottom, pd.PaddingLeft, pd.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
pd.Parent = wrap
for i, t in ipairs(MOB.TONES) do
local b = Instance.new("TextButton")
b.Text = ""
b.AutoButtonColor = false
b.BackgroundColor3 = Color3.new(math.min(1, t[2].R * 3.2), math.min(1, t[2].G * 3.2), math.min(1, t[2].B * 3.2))
b.BorderSizePixel = 0
b.LayoutOrder = i
b.Parent = wrap
block(b, 2, WHITE)
b.MouseEnter:Connect(function() sfx("hover") end)
b.Activated:Connect(function() sfx("swatch") MOB.setTone(t[1]) end)
end
end
MOB.toneBox = makeBox(extraP, "Window colour hex, e.g. 1A1F2E (kept dark)")
addAction(extraP, "Apply Custom Window Tone", function()
local c = MOB.hexToC3(MOB.toneBox.Text)
if not c then
sfx("error")
if MOB.toast then MOB.toast("Type a 3 or 6 digit hex code", Color3.fromRGB(255, 120, 120)) end
return
end
MOB.customTone[2] = MOB.toneCap(c)
local hx = string.gsub(MOB.toneBox.Text, "[^%x]", "")
store.set("toneHex", hx)
MOB.setTone("Custom Tone")
MOB.applyLook()
sfx("theme")
end)
addHeader(extraP, "THEME PRESETS")
for _, pr in ipairs({
{ "Dark: Obsidian", "Silver", "Abyss" }, { "Dark: Ember", "Ember", "Carbon" }, { "Dark: Graphite", "Steel", "Graphite" },
{ "Neon: Tubes", "Neon Lights", "Neon Black" }, { "Neon: Green", "Neon Green", "Neon Black" }, { "Neon: Pink", "Neon Pink", "Neon Black" },
{ "Futuristic: Tron", "Tron", "Cyber Blue" }, { "Futuristic: Holo", "Holo", "Hologram" }, { "Futuristic: Chrome", "Chrome", "Cyber Blue" },
{ "Clean: Frost", "Clean Blue", "Frost" }, { "Clean: Mint", "Clean Mint", "Cloud" }, { "Clean: Slate", "Clean Slate", "Frost" },
{ "Colorful: Pastel Rainbow", "Rainbow Pastel", "Plum" }, { "Colorful: Rainbow", "Rainbow", "Graphite" }, { "Colorful: Candy", "Candy", "Violet Night" },
{ "Cyberpunk", "Cyberpunk", "Midnight" }, { "Blood Moon", "Crimson", "Wine" }, { "Ocean Deep", "Neon Blue", "Navy" },
{ "Toxic Waste", "Toxic", "Forest" }, { "Sakura Night", "Sakura", "Violet Night" }, { "Matrix", "Matrix", "Abyss" },
{ "Vaporwave", "Vaporwave", "Violet Night" }, { "Gold Rush", "Gold", "Mocha" }, { "Arctic", "Arctic", "Slate" },
{ "Lava", "Lava", "Carbon" }, { "Void", "Void", "Abyss" }, { "Classic Orange", "Orange", "Carbon" },
{ "Fire Storm", "Fire", "Ruby" }, { "Aurora Night", "Aurora", "Midnight" }, { "Candy Pop", "Candy", "Plum" },
{ "Deep Sea", "Ocean Wave", "Navy" }, { "Galaxy", "Galaxy", "Violet Night" }, { "Golden Hour", "Gold Shine", "Mocha" },
{ "Synthwave Night", "Synthwave", "Violet Night" }, { "Sunset Drive", "Sunset Drive", "Wine" }, { "Deep Space", "Deep Space", "Abyss" },
{ "Emerald Dream", "Emerald Flow", "Forest" }, { "Thunder", "Electric Storm", "Midnight" }, { "Lava Lamp", "Lava Lamp", "Carbon" },
{ "Pastel Sky", "Pastel Dream", "Slate" }, { "Blood Pulse", "Blood Moon", "Ruby" }, { "Neon City", "Neon City", "Midnight" },
{ "Toxic Rain", "Toxic Rain", "Forest" }, { "Copper Forge", "Copper", "Mocha" }, { "Sapphire Vault", "Sapphire", "Navy" },
}) do
addAction(extraP, "Preset: " .. pr[1], function()
setTheme(pr[2])
MOB.setTone(pr[3])
sfx("confirm")
end)
end
addHeader(extraP, "BACKGROUND PICTURE")
addLabel(extraP, "Paste a Roblox image or decal ID (numbers only), press Apply, and it becomes the menu background.")
MOB.idBox = makeBox(extraP, "Roblox image ID")
MOB.idBox.Text = MOB.bgId
addAction(extraP, "Apply Picture ID", function()
local s = string.gsub(MOB.idBox.Text, "%D", "")
if s == "" then
sfx("error")
if MOB.toast then MOB.toast("Type a number ID first", Color3.fromRGB(255, 120, 120)) end
return
end
MOB.setBgImage(s)
sfx("confirm")
end)
addAction(extraP, "Clear Picture", function()
MOB.idBox.Text = ""
MOB.setBgImage("")
end)
addStepper(extraP, "Picture Visibility %", 10, 100, 10, MOB.bgVis, function(v) MOB.setBgVis(v) end)
addHeader(extraP, "QUICK ACTIONS")
local quickPad = Instance.new("Frame")
quickPad.AnchorPoint = Vector2.new(0, 1)
quickPad.Position = UDim2.new(0, 16, 1, -250)
quickPad.Size = UDim2.fromOffset(130, 60)
quickPad.BackgroundTransparency = 1
quickPad.Parent = gui
local quickBtns = {}
local function quickButton(key, text, x, onDown, onUp)
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(60, 60)
b.Position = UDim2.fromOffset(x, 0)
acc(b)
b.BorderSizePixel = 0
b.Text = text
b.Font = Enum.Font.GothamBlack
b.TextSize = 16
b.TextColor3 = WHITE
b.Visible = false
b.Parent = quickPad
block(b, 3)
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then onDown() end
end)
b.InputEnded:Connect(function(i)
if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and onUp then onUp() end
end)
quickBtns[key] = b
end
local EX = { dash = 90, zoomFov = 25, dashCd = 0 }
local dashOn, zoomHeld = false, false
local dashKeyConn, zoomConn, zoomBase
local function doDash()
if not dashOn or freecamOn then return end
local now = os.clock()
if now < EX.dashCd then return end
local root = getRoot()
if not root then return end
EX.dashCd = now + 0.8
local cam = workspace.CurrentCamera
local mv = controls and controls:GetMoveVector() or Vector3.zero
local d = cam.CFrame:VectorToWorldSpace(mv)
d = Vector3.new(d.X, 0, d.Z)
if d.Magnitude < 0.1 then
local lv = root.CFrame.LookVector
d = Vector3.new(lv.X, 0, lv.Z)
end
if d.Magnitude < 0.05 then d = Vector3.new(0, 0, -1) end
d = d.Unit
local v = root.AssemblyLinearVelocity
root.AssemblyLinearVelocity = d * EX.dash + Vector3.new(0, math.max(v.Y, 12), 0)
flyRing(root.Position - Vector3.new(0, 2, 0), d, 10, ACCENT, 0.35)
sfx("whoosh")
ModAnim.lean(0.4, 55) -- lean into the dash
ModAnim.trail(0.5, ACCENT)
end
quickButton("dash", "DASH", 0, doDash)
quickButton("zoom", "ZOOM", 70, function() zoomHeld = true end, function() zoomHeld = false end)
addToggle(extraP, "Dash (press Q / DASH button)", function()
dashOn = true
quickBtns.dash.Visible = true
if dashKeyConn then dashKeyConn:Disconnect() end
dashKeyConn = UIS.InputBegan:Connect(function(i, gp)
if not gp and i.KeyCode == Enum.KeyCode.Q then doDash() end
end)
end, function()
dashOn = false
quickBtns.dash.Visible = false
if dashKeyConn then dashKeyConn:Disconnect() dashKeyConn = nil end
end)
addStepper(extraP, "Dash Power", 40, 250, 10, EX.dash, function(v) EX.dash = v end)
addToggle(extraP, "Zoom (hold C / ZOOM button)", function()
quickBtns.zoom.Visible = true
if zoomConn then zoomConn:Disconnect() end
zoomConn = RunService.RenderStepped:Connect(function(dt)
if flyActive or freecamOn then return end
local cam = workspace.CurrentCamera
local held = zoomHeld or (UIS:IsKeyDown(Enum.KeyCode.C) and not UIS:GetFocusedTextBox())
if held then
if not zoomBase then zoomBase = cam.FieldOfView end
cam.FieldOfView += (EX.zoomFov - cam.FieldOfView) * (1 - math.exp(-12 * dt))
elseif zoomBase then
cam.FieldOfView += (zoomBase - cam.FieldOfView) * (1 - math.exp(-12 * dt))
if math.abs(cam.FieldOfView - zoomBase) < 0.3 then
cam.FieldOfView = zoomBase
zoomBase = nil
end
end
end)
end, function()
quickBtns.zoom.Visible = false
zoomHeld = false
if zoomConn then zoomConn:Disconnect() zoomConn = nil end
if zoomBase then
workspace.CurrentCamera.FieldOfView = zoomBase
zoomBase = nil
end
end)
addStepper(extraP, "Zoom FOV", 10, 60, 5, EX.zoomFov, function(v) EX.zoomFov = v end)
addHeader(extraP, "HUD & UTILITY")
local speedHud = Instance.new("TextLabel")
speedHud.AnchorPoint = Vector2.new(0, 0)
speedHud.Position = UDim2.new(0, 10, 0, 64)
speedHud.Size = UDim2.fromOffset(240, 28)
speedHud.BackgroundColor3 = BG
speedHud.BackgroundTransparency = 0.3
speedHud.BorderSizePixel = 0
speedHud.Font = FONT
speedHud.TextSize = 18
speedHud.TextColor3 = WHITE
speedHud.Visible = false
speedHud.Parent = gui
block(speedHud, 2)
local hudConn
addToggle(extraP, "Speedometer HUD", function()
speedHud.Visible = true
if hudConn then hudConn:Disconnect() end
hudConn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if r then
local v = r.AssemblyLinearVelocity
speedHud.Text = string.format("%d studs/s   alt %d", math.floor(v.Magnitude + 0.5), math.floor(r.Position.Y + 0.5))
end
end)
end, function()
speedHud.Visible = false
if hudConn then hudConn:Disconnect() hudConn = nil end
end)
local function setTags(hidden)
for _, pl in ipairs(Players:GetPlayers()) do
local c = pl.Character
local hm = c and c:FindFirstChildOfClass("Humanoid")
if hm then
hm.DisplayDistanceType = hidden and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
end
end
end
local tagConn
addToggle(extraP, "Hide All Nametags", function()
setTags(true)
if tagConn then tagConn:Disconnect() end
local last = 0
tagConn = RunService.Heartbeat:Connect(function()
if os.clock() - last > 1 then
last = os.clock()
setTags(true)
end
end)
end, function()
if tagConn then tagConn:Disconnect() tagConn = nil end
setTags(false)
end)
local autoId = 0
addToggle(extraP, "Auto Use Tool (equipped tool)", function()
autoId += 1
local my = autoId
task.spawn(function()
while autoId == my and not unloaded do
local c = player.Character
local tool = c and c:FindFirstChildOfClass("Tool")
if tool then pcall(function() tool:Activate() end) end
task.wait(0.12)
end
end)
end, function()
autoId += 1
end)
addHeader(extraP, "PLAYERS")
local tpIdx = 0
local function otherPlayers()
local out = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
table.insert(out, p)
end
end
return out
end
local function tpTo(p)
local r = getRoot()
local tr = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
end
addAction(extraP, "Teleport to Next Player", function()
local l = otherPlayers()
if #l == 0 then return end
tpIdx = tpIdx % #l + 1
tpTo(l[tpIdx])
end)
addAction(extraP, "Teleport to Random Player", function()
local l = otherPlayers()
if #l == 0 then return end
tpTo(l[math.random(1, #l)])
end)
addLabel(extraP, "Quick buttons (DASH / ZOOM) appear on the left of the screen when their toggle is on. On PC: Q = dash, hold C = zoom. Fly extra: hold B = brake (or the STOP button).")
end -- Extra tab scope
do -- v10.1: two new mods (Glow Footprints = visual, Orbit Nearest Player = troll)
local fpConn
addToggle(visualP, "Glow Footprints", function()
if fpConn then fpConn:Disconnect() end
local acc2, hue, side = 0, 0, 1
fpConn = RunService.Heartbeat:Connect(function(dt)
local root, hum = getRoot(), getHum()
if not root or not hum then return end
acc2 += dt
local v = root.AssemblyLinearVelocity
local hv = Vector3.new(v.X, 0, v.Z)
if acc2 < 0.14 or hv.Magnitude < 3 or hum.FloorMaterial == Enum.Material.Air then return end
acc2 = 0
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { activeChar(), player.Character }
local hit = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), rp)
if not hit then return end
hue = (hue + 0.03) % 1
side = -side
local fwd = v - hit.Normal * v:Dot(hit.Normal)
if fwd.Magnitude < 0.1 then return end
local rightV = fwd.Unit:Cross(hit.Normal)
local pos = hit.Position + hit.Normal * 0.08 + rightV * side * 0.6
local p = Instance.new("Part")
p.Anchored = true
p.CanCollide = false
p.CanQuery = false
p.CanTouch = false
p.CastShadow = false
p.Material = Enum.Material.Neon
p.Color = Color3.fromHSV(hue, 0.8, 1)
p.Transparency = 0.2
p.Size = Vector3.new(1, 0.15, 1.6)
p.CFrame = CFrame.lookAt(pos, pos + fwd.Unit, hit.Normal)
p.Parent = workspace
TS:Create(p, TweenInfo.new(1.4, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
Debris:AddItem(p, 1.5)
end)
end, function()
if fpConn then fpConn:Disconnect() fpConn = nil end
end)
local ORB = { radius = 7, speed = 3 }
local orbConn
addToggle(trollP, "Orbit Nearest Player", function()
if orbConn then orbConn:Disconnect() end
local ang, target, refresh = 0, nil, 0
orbConn = RunService.Heartbeat:Connect(function(dt)
local root = getRoot()
if not root then return end
refresh -= dt
if refresh <= 0 or not (target and target.Parent) then
refresh = 1
target = nil
local best = math.huge
for _, p in ipairs(Players:GetPlayers()) do
local c = p ~= player and p.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
if r then
local d = (r.Position - root.Position).Magnitude
if d < best then
best = d
target = r
end
end
end
end
if not target then return end
ang += dt * ORB.speed
local c = target.Position
local pos = c + Vector3.new(math.cos(ang) * ORB.radius, 1, math.sin(ang) * ORB.radius)
root.CFrame = CFrame.lookAt(pos, Vector3.new(c.X, pos.Y, c.Z))
root.AssemblyLinearVelocity = Vector3.zero
end)
end, function()
if orbConn then orbConn:Disconnect() orbConn = nil end
end)
addStepper(trollP, "Orbit Radius", 3, 30, 1, ORB.radius, function(v) ORB.radius = v end)
addStepper(trollP, "Orbit Speed", 1, 12, 1, ORB.speed, function(v) ORB.speed = v end)
addLabel(trollP, "Orbit Nearest Player: your character circles the closest player (it never touches them). Turn it off to stop.")
end
do -- v12: 3 new mods (Headlamp, Rainbow World, Landing Shockwave) + 2 trolls (Shadow, Stare)
local function nearestRoot(from)
local best, bestR = math.huge, nil
for _, p in ipairs(Players:GetPlayers()) do
local c = p ~= player and p.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
if r then
local d = (r.Position - from.Position).Magnitude
if d < best then
best = d
bestR = r
end
end
end
return bestR
end
local lamp
local LAMP = { b = 3 }
addToggle(visualP, "Headlamp", function()
if lamp then lamp:Destroy() lamp = nil end
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if not head then return end
lamp = Instance.new("SpotLight")
lamp.Face = Enum.NormalId.Front
lamp.Range = 60
lamp.Angle = 75
lamp.Brightness = LAMP.b
lamp.Shadows = false
lamp.Parent = head
end, function()
if lamp then lamp:Destroy() lamp = nil end
end)
addStepper(visualP, "Headlamp Brightness", 1, 10, 1, LAMP.b, function(v)
LAMP.b = v
if lamp then lamp.Brightness = v end
end)
local rbConn, rbSave
addToggle(visualP, "Rainbow World", function()
if rbConn then rbConn:Disconnect() end
if not rbSave then rbSave = { Lighting.OutdoorAmbient, Lighting.ColorShift_Top } end
rbConn = RunService.Heartbeat:Connect(function()
local hue = (os.clock() * 0.08) % 1
Lighting.OutdoorAmbient = Color3.fromHSV(hue, 0.5, 0.85)
Lighting.ColorShift_Top = Color3.fromHSV((hue + 0.5) % 1, 0.6, 1)
end)
end, function()
if rbConn then rbConn:Disconnect() rbConn = nil end
if rbSave then
Lighting.OutdoorAmbient = rbSave[1]
Lighting.ColorShift_Top = rbSave[2]
rbSave = nil
end
end)
local swConn
addToggle(funP, "Landing Shockwave", function()
if swConn then swConn:Disconnect() end
local wasAir, peak = false, 0
swConn = RunService.Heartbeat:Connect(function()
local root, hum = getRoot(), getHum()
if not root or not hum then return end
local vy = root.AssemblyLinearVelocity.Y
local grounded = hum.FloorMaterial ~= Enum.Material.Air
if not grounded then
peak = math.min(peak, vy)
wasAir = true
else
if wasAir and peak < -35 then
local power = math.clamp(-peak / 120, 0.3, 1.5)
local base = root.Position - Vector3.new(0, 2.8, 0)
flyRing(base, Vector3.yAxis, 14 + 20 * power, ACCENT, 0.5)
if power > 0.8 then flyRing(base, Vector3.yAxis, 40 + 20 * power, WHITE, 0.7) end
sfx("thud")
end
wasAir = false
peak = 0
end
end)
end, function()
if swConn then swConn:Disconnect() swConn = nil end
end)
local SH = { dist = 5 }
local shConn
addToggle(trollP, "Shadow Nearest Player", function()
if shConn then shConn:Disconnect() end
local target, refresh = nil, 0
shConn = RunService.Heartbeat:Connect(function(dt)
local root = getRoot()
if not root then return end
refresh -= dt
if refresh <= 0 or not (target and target.Parent) then
refresh = 1
target = nearestRoot(root)
end
if not target then return end
root.CFrame = target.CFrame * CFrame.new(0, 0, SH.dist)
root.AssemblyLinearVelocity = Vector3.zero
end)
end, function()
if shConn then shConn:Disconnect() shConn = nil end
end)
addStepper(trollP, "Shadow Distance", 3, 20, 1, SH.dist, function(v) SH.dist = v end)
local stConn
addToggle(trollP, "Stare at Nearest Player", function()
if stConn then stConn:Disconnect() end
local hum0 = getHum()
if hum0 then hum0.AutoRotate = false end
local target, refresh = nil, 0
stConn = RunService.Heartbeat:Connect(function(dt)
local root = getRoot()
if not root then return end
refresh -= dt
if refresh <= 0 or not (target and target.Parent) then
refresh = 0.5
target = nearestRoot(root)
end
if not target then return end
local p, tp = root.Position, target.Position
if (Vector3.new(tp.X, p.Y, tp.Z) - p).Magnitude > 0.5 then
root.CFrame = CFrame.lookAt(p, Vector3.new(tp.X, p.Y, tp.Z))
end
end)
end, function()
if stConn then stConn:Disconnect() stConn = nil end
local hum1 = getHum()
if hum1 then hum1.AutoRotate = true end
end)
addLabel(trollP, "Shadow: you follow right behind the closest player. Stare: your character always turns to face the closest player. Neither touches them. Turn off to stop.")
end
MOB.ModAnim, MOB.flyRing = ModAnim, flyRing -- exported so mods outside this scope can use them
end -- v10 flight + extras scope
addHeader(moveP, "STATS")
addStepper(moveP, "WalkSpeed", 16, 300, 8, S.walk, function(v) S.walk = v statsDirty = true applyStats() end)
addStepper(moveP, "JumpPower", 50, 400, 25, S.jump, function(v) S.jump = v statsDirty = true applyStats() end)
addStepper(moveP, "Gravity", 0, 400, 20, G.grav, function(v) G.grav = v workspace.Gravity = v end)
addHeader(moveP, "MOVEMENT MODS")
local ijConn
addToggle(moveP, "Infinite Jump", function()
if ijConn then ijConn:Disconnect() end
ijConn = UIS.JumpRequest:Connect(function()
local h, r = getHum(), getRoot()
if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
if h and r and h.FloorMaterial == Enum.Material.Air then
MOB.ModAnim.restart("jump", 1.15)
MOB.flyRing(r.Position - Vector3.new(0, 2.8, 0), Vector3.yAxis, 7, WHITE, 0.3)
end
end)
end, function()
if ijConn then ijConn:Disconnect() ijConn = nil end
end)
local ajConn
addToggle(moveP, "Auto Jump (bhop)", function()
if ajConn then ajConn:Disconnect() end
ajConn = RunService.Heartbeat:Connect(function()
local h = getHum()
if h then h.Jump = true end
end)
end, function()
if ajConn then ajConn:Disconnect() ajConn = nil end
end)
local ncConn
addToggle(moveP, "Noclip", function()
if ncConn then ncConn:Disconnect() end
noclipOn = true
ncConn = RunService.Stepped:Connect(function()
for _, p in ipairs(charParts()) do p.CanCollide = false end
end)
end, function()
noclipOn = false
if ncConn then ncConn:Disconnect() ncConn = nil end
end)
local spinConn
addToggle(moveP, "Spin", function()
if spinConn then spinConn:Disconnect() end
spinConn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if r then r.CFrame *= CFrame.Angles(0, math.rad(20), 0) end
end)
end, function()
if spinConn then spinConn:Disconnect() spinConn = nil end
end)
local function setStates(on)
local h = getHum()
if not h then return end
h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, on)
h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, on)
end
addToggle(moveP, "No Ragdoll", function() setStates(false) end, function() setStates(true) end)
local avConn, lastSafe
addToggle(moveP, "Anti-Void", function()
if avConn then avConn:Disconnect() end
avConn = RunService.Heartbeat:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h then return end
if h.FloorMaterial ~= Enum.Material.Air then lastSafe = r.CFrame end
if lastSafe and r.Position.Y < workspace.FallenPartsDestroyHeight + 50 then
r.AssemblyLinearVelocity = Vector3.zero
r.CFrame = lastSafe + Vector3.new(0, 5, 0)
end
end)
end, function()
if avConn then avConn:Disconnect() avConn = nil end
end)
local ctpConn
addToggle(moveP, "Click TP", function()
if ctpConn then ctpConn:Disconnect() end
ctpConn = UIS.InputBegan:Connect(function(i, gp)
if gp then return end
if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
local root = getRoot()
if not root then return end
local ray = workspace.CurrentCamera:ScreenPointToRay(i.Position.X, i.Position.Y)
local params = RaycastParams.new()
params.FilterDescendantsInstances = { activeChar(), player.Character }
params.FilterType = Enum.RaycastFilterType.Exclude
local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
if hit then root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) end
end)
end, function()
if ctpConn then ctpConn:Disconnect() ctpConn = nil end
end)
local afkConn
addToggle(moveP, "Anti-AFK", function()
if afkConn then afkConn:Disconnect() end
afkConn = player.Idled:Connect(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end, function()
if afkConn then afkConn:Disconnect() afkConn = nil end
end)
do -- Slow Fall
local conn
addToggle(moveP, "Slow Fall", function()
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function(dt)
local r, h = getRoot(), getHum()
if r then
local v = r.AssemblyLinearVelocity
if v.Y < -20 then r.AssemblyLinearVelocity = Vector3.new(v.X, -20, v.Z) end
local drifting = h and h.FloorMaterial == Enum.Material.Air and v.Y < -12
MOB.ModAnim.tilt("slowfall", drifting, 0, math.sin(os.clock() * 1.6) * 9, dt, 5)
end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
end)
end
do -- Sprint (hold LeftShift)
local c1, c2
local function setSprint(on)
local h = getHum()
if h then h.WalkSpeed = on and S.walk * 1.6 or S.walk end
end
MOB.add("sprint", "SPRINT", function() setSprint(true) end, function() setSprint(false) end)
addToggle(moveP, "Sprint (hold Shift / SPRINT btn)", function()
MOB.show("sprint", true)
if c1 then c1:Disconnect() end
if c2 then c2:Disconnect() end
c1 = UIS.InputBegan:Connect(function(i, gp)
if not gp and i.KeyCode == Enum.KeyCode.LeftShift then setSprint(true) end
end)
c2 = UIS.InputEnded:Connect(function(i)
if i.KeyCode == Enum.KeyCode.LeftShift then setSprint(false) end
end)
end, function()
MOB.show("sprint", false)
if c1 then c1:Disconnect() c1 = nil end
if c2 then c2:Disconnect() c2 = nil end
setSprint(false)
end)
end
do -- Glide (hold Space in the air)
local conn
MOB.add("glide", "GLIDE")
addToggle(moveP, "Glide (hold Space / GLIDE btn)", function()
MOB.show("glide", true)
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function(dt)
local h, r = getHum(), getRoot()
if not h or not r or freecamOn then return end
local gliding = h.FloorMaterial == Enum.Material.Air and (UIS:IsKeyDown(Enum.KeyCode.Space) or MOB.held.glide)
and r.AssemblyLinearVelocity.Y < -8
MOB.ModAnim.tilt("glide", gliding, 62, math.sin(os.clock() * 1.3) * 6, dt, 7)
if h.FloorMaterial == Enum.Material.Air and (UIS:IsKeyDown(Enum.KeyCode.Space) or MOB.held.glide) then
local v = r.AssemblyLinearVelocity
if v.Y < -8 then
local look = r.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
flat = flat.Magnitude > 0.05 and flat.Unit * 45 or Vector3.zero
r.AssemblyLinearVelocity = Vector3.new(flat.X, -8, flat.Z)
end
end
end)
end, function()
MOB.show("glide", false)
if conn then conn:Disconnect() conn = nil end
end)
end
do -- Fast Fall (hold Ctrl)
local conn
MOB.add("dive", "DIVE")
addToggle(moveP, "Fast Fall (hold Ctrl / DIVE btn)", function()
MOB.show("dive", true)
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function(dt)
local h, r = getHum(), getRoot()
if not h or not r then return end
local diving = h.FloorMaterial == Enum.Material.Air and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or MOB.held.dive)
MOB.ModAnim.tilt("fastfall", diving, 150, 0, dt, 9)
if diving then
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, -120, v.Z)
end
end)
end, function()
MOB.show("dive", false)
if conn then conn:Disconnect() conn = nil end
end)
end
do -- Auto Walk (keeps walking where the camera faces)
local conn
addToggle(moveP, "Auto Walk Forward", function()
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function()
local h = getHum()
if h and not freecamOn then h:Move(Vector3.new(0, 0, -1), true) end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
local h = getHum()
if h then h:Move(Vector3.zero, true) end
end)
end
do -- Blink (press F / BLINK button)
local conn
local function doBlink()
local r = getRoot()
if r then
MOB.flyRing(r.Position, Vector3.yAxis, 9, ACCENT, 0.35) -- where you left
MOB.ModAnim.flash(0.28)
r.CFrame += r.CFrame.LookVector * 30
MOB.flyRing(r.Position, Vector3.yAxis, 9, WHITE, 0.4) -- where you land
sfx("whoosh", 1.2)
end
end
MOB.add("blink", "BLINK", doBlink)
addToggle(moveP, "Blink (press F / BLINK btn)", function()
MOB.show("blink", true)
if conn then conn:Disconnect() end
conn = UIS.InputBegan:Connect(function(i, gp)
if gp or i.KeyCode ~= Enum.KeyCode.F then return end
doBlink()
end)
end, function()
MOB.show("blink", false)
if conn then conn:Disconnect() conn = nil end
end)
end
addHeader(moveP, "WALL & AIR MODS")
do -- Walk on Walls v9: surface-relative gravity (fall upside down / sideways), camera-relative controls
local conn, jumpConn, gyro, vf, vfAtt
local upV = Vector3.yAxis
local jumpTimer = 0
local airTime = 0
local stuck = false
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true -- ignore parts you can walk through
local WALL_MAGNET_RANGE = 7.5
local WALL_MAGNET_SPEED = 22 -- max approach speed (studs/sec); lower = slower, softer landing
local magnetDelay = 0 -- after a jump the magnet waits so you can actually leave the surface
local magnet = nil -- { pos = Vector3, normal = Vector3 } surface point we are drawn to
local magnetScan = 0
local magnetDirs = {}
do -- evenly spread directions around you (fibonacci sphere)
local N = 96
local golden = math.pi * (3 - math.sqrt(5))
for i = 0, N - 1 do
local y = 1 - (i / (N - 1)) * 2
local r = math.sqrt(math.max(0, 1 - y * y))
local th = golden * i
table.insert(magnetDirs, Vector3.new(math.cos(th) * r, y, math.sin(th) * r))
end
end
local function slerpDir(a, b, t)
local d = math.clamp(a:Dot(b), -1, 1)
if d > 0.9995 then return b end
if d < -0.999 then
local p = a:Cross(Vector3.xAxis)
if p.Magnitude < 0.1 then p = a:Cross(Vector3.zAxis) end
b = p.Unit
d = 0
end
local ang = math.acos(d)
local s = math.sin(ang)
local out = a * (math.sin((1 - t) * ang) / s) + b * (math.sin(t * ang) / s)
return out.Magnitude > 0.001 and out.Unit or b
end
local function scanSurfaces(pos, vel)
local best, bestScore
local vdir = vel.Magnitude > 6 and vel.Unit or nil
for _, d in ipairs(magnetDirs) do
local res = workspace:Raycast(pos, d * WALL_MAGNET_RANGE, params)
if res and res.Instance then
local model = res.Instance:FindFirstAncestorOfClass("Model")
if not (model and model:FindFirstChildOfClass("Humanoid")) then
local score = (res.Position - pos).Magnitude
if vdir then score -= 1.5 * math.max(0, vdir:Dot(d)) end
if not bestScore or score < bestScore then
best = res
bestScore = score
end
end
end
end
return best
end
local WALL_ANIMS = {
R15 = { idle = 507766666, walk = 507777826, jump = 507765000, fall = 507767968 },
R6 = { idle = 180435571, walk = 180426354, jump = 125750702, fall = 180436148 },
}
local tracks = {}
local curAnim
local function stopAnims()
for _, t in pairs(tracks) do pcall(function() t:Stop(0.1) end) end
tracks = {}
curAnim = nil
end
local function loadAnims(hum)
stopAnims()
local rig = (hum.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
local animator = hum:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = hum
end
for name, id in pairs(WALL_ANIMS[rig]) do
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. id
local ok, t = pcall(function() return animator:LoadAnimation(a) end)
if ok and t then
t.Looped = (name ~= "jump")
t.Priority = Enum.AnimationPriority.Action -- beats the default Animate script
tracks[name] = t
end
end
end
local function setAnim(name, speed)
if curAnim ~= name then
if curAnim and tracks[curAnim] then tracks[curAnim]:Stop(0.15) end
curAnim = name
if tracks[name] then tracks[name]:Play(0.15) end
end
if name == "walk" and tracks.walk then
tracks.walk:AdjustSpeed(math.clamp((speed or 16) / 16, 0.3, 4))
end
end
local function standHeight(root, hum)
local legs = (hum.RigType == Enum.HumanoidRigType.R6) and 2 or hum.HipHeight
return legs + root.Size.Y / 2 + 0.05
end
local function onPlane(v, n)
return v - n * v:Dot(n)
end
local function stop()
if conn then conn:Disconnect() conn = nil end
if jumpConn then jumpConn:Disconnect() jumpConn = nil end
if gyro then gyro:Destroy() gyro = nil end
if vf then vf:Destroy() vf = nil end
if vfAtt then vfAtt:Destroy() vfAtt = nil end
stopAnims()
stuck = false
magnet = nil
local r, h = getRoot(), getHum()
if h then h.PlatformStand = false end
if r then
local look = r.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
local p = r.Position + Vector3.new(0, 2, 0)
r.AssemblyAngularVelocity = Vector3.zero
r.CFrame = CFrame.lookAt(p, p + flat)
end
end
local function start()
stop()
local r, h = getRoot(), getHum()
if not r or not h then return end
upV = Vector3.yAxis
jumpTimer = 0
airTime = 0
magnet = nil
magnetDelay = 0
magnetScan = 0
h.PlatformStand = true
loadAnims(h)
gyro = Instance.new("BodyGyro")
gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
gyro.P = 2e4
gyro.D = 800
gyro.CFrame = r.CFrame
gyro.Parent = r
vfAtt = Instance.new("Attachment")
vfAtt.Parent = r
vf = Instance.new("VectorForce")
vf.Attachment0 = vfAtt
vf.RelativeTo = Enum.ActuatorRelativeTo.World
vf.ApplyAtCenterOfMass = true
vf.Force = Vector3.zero
vf.Parent = r
jumpConn = UIS.JumpRequest:Connect(function()
local root = getRoot()
if root and stuck then
jumpTimer = 0.2
magnetDelay = 0.55
magnet = nil
root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + upV * (S.jump * 0.9)
end
end)
conn = RunService.Heartbeat:Connect(function(dt)
local root, hum = getRoot(), getHum()
if not root or not hum or not gyro or not gyro.Parent then return end
hum.PlatformStand = true
params.FilterDescendantsInstances = { activeChar(), player.Character }
local stand = standHeight(root, hum)
local cf = workspace.CurrentCamera.CFrame
local move = (controls and not freecamOn) and controls:GetMoveVector() or Vector3.zero
local l = onPlane(cf.LookVector, upV)
local u = onPlane(cf.UpVector, upV)
local t = math.clamp((0.6 - l.Magnitude) / 0.4, 0, 1) -- looking steeply at the surface
local fw = l + u * t
local rt = onPlane(cf.RightVector, upV)
fw = fw.Magnitude > 0.05 and fw.Unit or Vector3.zero
rt = rt.Magnitude > 0.05 and rt.Unit or Vector3.zero
local planar = fw * -move.Z + rt * move.X
local moving = planar.Magnitude > 0.1
if planar.Magnitude > 1 then planar = planar.Unit end
local dirUnit = moving and planar.Unit or Vector3.zero
local pos = root.Position
jumpTimer = math.max(0, jumpTimer - dt)
magnetDelay = math.max(0, magnetDelay - dt)
local fallSpeed = math.max(0, root.AssemblyLinearVelocity:Dot(-upV))
local reach = stand + 1.5 + fallSpeed * dt * 2
local approaching = false -- true while the magnet is drawing you to a surface
local normal
local mpos -- point on the surface we are heading to (magnet only)
if jumpTimer <= 0 then
local hit
if moving then hit = workspace:Raycast(pos, dirUnit * (stand + 0.6), params) end -- wall ahead
if not hit then hit = workspace:Raycast(pos, -upV * reach, params) end -- surface below
if not hit and moving then -- wrap around a convex edge
hit = workspace:Raycast(pos + dirUnit * (stand + 0.6) - upV * stand, -dirUnit * (stand + 1), params)
end
if hit then
normal = hit.Normal
magnet = nil
elseif airTime > 0.12 and magnetDelay <= 0 then
magnetScan -= dt
if magnetScan <= 0 or not magnet then
magnetScan = 0.07
local m = scanSurfaces(pos, root.AssemblyLinearVelocity)
magnet = m and { pos = m.Position, normal = m.Normal } or nil
end
if magnet then
if (magnet.pos - pos).Magnitude > WALL_MAGNET_RANGE + 3 then
magnet = nil
else
normal = magnet.normal
mpos = magnet.pos
approaching = true
end
end
else
magnet = nil
end
end
stuck = normal ~= nil
if normal then
airTime = approaching and airTime or 0
upV = slerpDir(upV, normal, math.min(1, dt * (approaching and 5 or 12)))
local vel = planar * hum.WalkSpeed
if approaching then
local d = (pos - mpos):Dot(normal)
local gap = math.max(0, d - stand)
local speed = math.clamp(gap * 3, 4, WALL_MAGNET_SPEED)
local target = -normal * speed + planar * hum.WalkSpeed * 0.2
local cur = root.AssemblyLinearVelocity
local rate = cur.Magnitude > WALL_MAGNET_SPEED * 1.5 and 12 or 8
vel = cur:Lerp(target, math.min(1, dt * rate))
if gap < 0.35 then magnet = nil end -- touched down: normal surface walking takes over
else
local below = workspace:Raycast(pos, -upV * (stand + 3), params)
if below then
local d = (pos - below.Position):Dot(below.Normal)
local err = stand - d
if err > 0.4 then
root.CFrame = root.CFrame + upV * (err * 0.6)
end
vel += upV * math.clamp(err * 20, -40, 40)
else
vel -= upV * 10
end
end
root.AssemblyLinearVelocity = vel
else
airTime += dt
if airTime > 3.5 then
upV = slerpDir(upV, Vector3.yAxis, math.min(1, dt * 1.5))
end
if jumpTimer <= 0 and moving then
root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + planar * 40 * dt
end
end
if vf then
local mass = root.AssemblyMass
local g = workspace.Gravity
if stuck then
vf.Force = Vector3.yAxis * (g * mass)
else
vf.Force = (Vector3.yAxis - upV) * (g * mass)
end
end
if jumpTimer > 0 then
setAnim("jump")
elseif (not stuck and airTime > 0.15) or approaching then
setAnim("fall")
elseif moving then
setAnim("walk", hum.WalkSpeed * planar.Magnitude)
else
setAnim("idle")
end
local face = moving and dirUnit or root.CFrame.LookVector
face = face - upV * face:Dot(upV)
if face.Magnitude < 0.05 then
local rv = root.CFrame.RightVector
face = rv - upV * rv:Dot(upV)
end
if face.Magnitude >= 0.05 then
gyro.CFrame = CFrame.lookAt(pos, pos + face.Unit, upV)
end
end)
end
addToggle(moveP, "Walk on Walls", start, stop)
addLabel(moveP, "Walk on Walls: gravity follows the surface you stand on. Walk upside down on a ceiling and if you jump or step off you fall upside down (toward that ceiling); on a side wall you fall sideways, and so on. WALL MAGNET: while you fall in ANY direction, if a wall, floor or ceiling is within 7.5 studs of you, you are eased in and drawn to it (slowed a little, not stopped), then land on it feet first. Every surface direction works (walls, floors, ceilings, slopes). Walk into a wall to climb it, look at it and push forward to go up. If you fall for 3+ seconds without hitting anything, gravity drifts back to normal. Turn it off to return to normal. Don't use with Fly or Wall Climb.")
end
do -- Wall Climb (simple)
local conn
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
addToggle(moveP, "Wall Climb (walk into wall)", function()
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h or freecamOn then return end
if h.MoveDirection.Magnitude < 0.1 then MOB.ModAnim.stop("climb") return end
local look = r.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude < 0.05 then return end
params.FilterDescendantsInstances = { activeChar(), player.Character }
local hit = workspace:Raycast(r.Position, flat.Unit * 3, params)
if hit and math.abs(hit.Normal.Y) < 0.5 then
r.AssemblyLinearVelocity = Vector3.new(0, 35, 0) - hit.Normal * 4
MOB.ModAnim.play("climb", 1.4, true) -- real climbing animation
else
MOB.ModAnim.stop("climb")
end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
MOB.ModAnim.stop("climb")
end)
end
do -- Air Walk (invisible platform under your feet)
local conn, plat, y
local function stop()
if conn then conn:Disconnect() conn = nil end
if plat then plat:Destroy() plat = nil end
flyUp, flyDown = false, false
flyPad.Visible = (flyConn ~= nil) or freecamOn
end
addToggle(moveP, "Air Walk (Space up / Ctrl down)", function()
stop()
local r = getRoot()
if not r then return end
y = r.Position.Y - 3.5
plat = Instance.new("Part")
plat.Name = "HH_AirWalk"
plat.Anchored = true
plat.Size = Vector3.new(12, 1, 12)
plat.Transparency = 0.85
plat.Material = Enum.Material.Neon
plat.Color = Color3.fromRGB(80, 200, 255)
plat.CFrame = CFrame.new(r.Position.X, y, r.Position.Z)
plat.Parent = workspace
flyPad.Visible = true
MOB.flyRing(Vector3.new(r.Position.X, y + 0.6, r.Position.Z), Vector3.yAxis, 14, ACCENT, 0.5)
local rippleCd = 0
local airT = 0
conn = RunService.Heartbeat:Connect(function(dt)
local root = getRoot()
if not root or not plat then return end
airT += dt
local rising = flyUp or UIS:IsKeyDown(Enum.KeyCode.Space)
local sinking = flyDown or UIS:IsKeyDown(Enum.KeyCode.LeftControl)
if rising then y += 30 * dt end
if sinking then y -= 30 * dt end
plat.Position = Vector3.new(root.Position.X, y, root.Position.Z)
plat.Transparency = 0.8 + math.sin(airT * 3) * 0.08
plat.Color = Color3.fromHSV(0.52 + math.sin(airT * 0.8) * 0.06, 0.65, 1)
rippleCd -= dt
local h = getHum()
if rippleCd <= 0 and (rising or sinking or (h and h.MoveDirection.Magnitude > 0.1)) then
rippleCd = 0.45
MOB.flyRing(Vector3.new(root.Position.X, y + 0.6, root.Position.Z), Vector3.yAxis, 8, plat.Color, 0.45)
end
end)
end, stop)
end
do -- Double Jump
local c1, c2
local used = false
addToggle(moveP, "Double Jump", function()
if c1 then c1:Disconnect() end
if c2 then c2:Disconnect() end
used = false
c1 = UIS.JumpRequest:Connect(function()
local h, r = getHum(), getRoot()
if h and r and h.FloorMaterial == Enum.Material.Air and not used then
used = true
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, S.jump, v.Z)
MOB.ModAnim.flip(0.55, 1)
MOB.ModAnim.restart("jump", 1.3)
MOB.flyRing(r.Position - Vector3.new(0, 2.8, 0), Vector3.yAxis, 12, WHITE, 0.4)
MOB.flyRing(r.Position - Vector3.new(0, 2.8, 0), Vector3.yAxis, 8, ACCENT, 0.3)
sfx("pop", 1.2)
end
end)
c2 = RunService.Heartbeat:Connect(function()
local h = getHum()
if h and h.FloorMaterial ~= Enum.Material.Air then used = false end
end)
end, function()
if c1 then c1:Disconnect() c1 = nil end
if c2 then c2:Disconnect() c2 = nil end
end)
end
do -- Anti-Fling (other players can't push you)
local conn
addToggle(moveP, "Anti-Fling (turn off to use Fling)", function()
if conn then conn:Disconnect() end
conn = RunService.Stepped:Connect(function()
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character then
for _, d in ipairs(p.Character:GetDescendants()) do
if d:IsA("BasePart") then d.CanCollide = false end
end
end
end
local r = getRoot()
if r then
if r.AssemblyAngularVelocity.Magnitude > 50 then r.AssemblyAngularVelocity = Vector3.zero end
if r.AssemblyLinearVelocity.Magnitude > 400 then r.AssemblyLinearVelocity = Vector3.zero end
end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
end)
end
addHeader(moveP, "POSITION")
local savedPos
addAction(moveP, "Save Position", function()
local r = getRoot()
if r then savedPos = r.CFrame end
end)
addAction(moveP, "Teleport to Saved", function()
local r = getRoot()
if r and savedPos then r.CFrame = savedPos end
end)
addAction(moveP, "Teleport to Spawn", function()
local r = getRoot()
local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
if r and sp then r.CFrame = sp.CFrame + Vector3.new(0, 5, 0) end
end)
addAction(moveP, "Reset Character", function()
local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if h then h.Health = 0 end
end)
addAction(moveP, "Rejoin Server", function()
pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
end)
addHeader(visualP, "LIGHTING")
local lightOrig = {
Brightness = Lighting.Brightness, Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient, GlobalShadows = Lighting.GlobalShadows,
FogEnd = Lighting.FogEnd,
}
addToggle(visualP, "Fullbright", function()
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(190, 190, 190)
Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
Lighting.GlobalShadows = false
end, function()
Lighting.Brightness = lightOrig.Brightness
Lighting.Ambient = lightOrig.Ambient
Lighting.OutdoorAmbient = lightOrig.OutdoorAmbient
Lighting.GlobalShadows = lightOrig.GlobalShadows
end)
addToggle(visualP, "No Fog", function() Lighting.FogEnd = 1e6 end, function() Lighting.FogEnd = lightOrig.FogEnd end)
addStepper(visualP, "Time of Day", 0, 24, 1, math.floor(Lighting.ClockTime), function(v) Lighting.ClockTime = v end)
do -- Time Cycle (day/night spins by itself)
local conn, origClock
addToggle(visualP, "Time Cycle (day/night)", function()
if conn then conn:Disconnect() end
origClock = origClock or Lighting.ClockTime
conn = RunService.Heartbeat:Connect(function(dt)
Lighting.ClockTime = (Lighting.ClockTime + dt * 0.6) % 24
end)
end, function()
if conn then conn:Disconnect() conn = nil end
if origClock then Lighting.ClockTime = origClock origClock = nil end
end)
end
local cc = Instance.new("ColorCorrectionEffect")
cc.Enabled = false
cc.Parent = Lighting
local tints = {
{ "Off" },
{ "Sepia", Color3.fromRGB(255, 220, 170), 0, 0 },
{ "Night Vision", Color3.fromRGB(120, 255, 120), 0, 0.2 },
{ "Ice", Color3.fromRGB(170, 210, 255), 0, 0 },
{ "Black & White", WHITE, -1, 0.1 },
{ "Vivid", WHITE, 0.8, 0.2 },
}
local tintIdx = 1
local tintBtn
tintBtn = addAction(visualP, "Color Tint: Off", function()
tintIdx = tintIdx % #tints + 1
local t = tints[tintIdx]
tintBtn.Text = "Color Tint: " .. t[1]
if t[2] then
cc.TintColor, cc.Saturation, cc.Contrast = t[2], t[3], t[4]
cc.Enabled = true
else
cc.Enabled = false
end
end)
addHeader(MOB.espP, "PLAYER ESP")
local espOn = false
local espObjs = {}
local function refreshESP()
for _, o in ipairs(espObjs) do o:Destroy() end
espObjs = {}
if not espOn then return end
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character then
local h = Instance.new("Highlight")
h.FillColor = Color3.fromRGB(255, 60, 120)
h.OutlineColor = WHITE
h.FillTransparency = 0.6
h.Parent = p.Character
table.insert(espObjs, h)
local head = p.Character:FindFirstChild("Head")
if head then
local bb = Instance.new("BillboardGui")
bb.Size = UDim2.fromOffset(120, 22)
bb.StudsOffset = Vector3.new(0, 2.5, 0)
bb.AlwaysOnTop = true
bb.Adornee = head
bb.Parent = head
local tx = Instance.new("TextLabel")
tx.Size = UDim2.fromScale(1, 1)
tx.BackgroundColor3 = BLACK
tx.BackgroundTransparency = 0.3
tx.BorderSizePixel = 0
tx.Text = p.DisplayName
tx.Font = FONT
tx.TextSize = 14
tx.TextColor3 = WHITE
tx.Parent = bb
table.insert(espObjs, bb)
end
end
end
end
addToggle(MOB.espP, "Player ESP", function() espOn = true refreshESP() end, function() espOn = false refreshESP() end)
do -- Tracers (glowing beams from you to every player)
local objs = {}
local on = false
local token = 0
local function clear()
for _, o in ipairs(objs) do o:Destroy() end
objs = {}
end
local function build()
clear()
local r = getRoot()
if not r then return end
local a0 = Instance.new("Attachment")
a0.Parent = r
table.insert(objs, a0)
for _, p in ipairs(Players:GetPlayers()) do
local tr = p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if tr then
local a1 = Instance.new("Attachment")
a1.Parent = tr
local b = Instance.new("Beam")
b.Attachment0, b.Attachment1 = a0, a1
b.Width0, b.Width1 = 0.15, 0.15
b.FaceCamera = true
b.LightEmission = 1
b.Color = ColorSequence.new(ACCENT)
b.Transparency = NumberSequence.new(0.2)
b.Parent = r
table.insert(objs, a1)
table.insert(objs, b)
end
end
end
addToggle(MOB.espP, "Tracers", function()
on = true
token += 1
local my = token
task.spawn(function()
while on and my == token and not unloaded do
build()
task.wait(1)
end
end)
end, function()
on = false
token += 1
clear()
end)
end
local function isCharPart(p)
return p.Parent and p.Parent:FindFirstChildOfClass("Humanoid") ~= nil
end
addToggle(MOB.espP, "X-Ray", function()
for _, p in ipairs(workspace:GetDescendants()) do
if p:IsA("BasePart") and not p:IsA("Terrain") and not isCharPart(p) then p.LocalTransparencyModifier = 0.65 end
end
end, function()
for _, p in ipairs(workspace:GetDescendants()) do
if p:IsA("BasePart") and not p:IsA("Terrain") then p.LocalTransparencyModifier = 0 end
end
end)
do -- ================= ESP TAB EXTRAS: HITBOX ESP + INFO TAGS =================
addHeader(MOB.espP, "HITBOX ESP")
addLabel(MOB.espP, "Draws boxes through walls around other players' hitboxes. All Body Parts boxes every limb, Root Part Only shows the main hitbox part, Full Bounding Box wraps the whole character in one box. Boxes follow respawns automatically.")
local HB = { mode = 1, trans = 0.75, own = false }
local MODES = { "All Body Parts", "Root Part Only", "Full Bounding Box" }
local hbOn, hbToken = false, 0
local tracked = {}
local function killList(list)
for _, o in ipairs(list) do pcall(function() o:Destroy() end) end
end
local function clearHB()
for _, list in pairs(tracked) do killList(list) end
tracked = {}
end
local function boxOf(part, size, color, cf)
local a = Instance.new("BoxHandleAdornment")
a.Adornee = part
a.Size = size
a.Color3 = color
a.Transparency = HB.trans
a.AlwaysOnTop = true
a.ZIndex = 5
if cf then a.CFrame = cf end
a.Parent = part
return a
end
local function outlineOf(part, color)
local sb = Instance.new("SelectionBox")
sb.Adornee = part
sb.Color3 = color
sb.LineThickness = 0.03
sb.SurfaceTransparency = 1
sb.Parent = part
return sb
end
local RED, ORANGE = Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 150, 40)
local function buildHB(ch)
local list = {}
local root = ch:FindFirstChild("HumanoidRootPart")
if not root then return list end
if HB.mode == 1 then
for _, p in ipairs(ch:GetChildren()) do
if p:IsA("BasePart") then
local isRoot = p == root
table.insert(list, boxOf(p, p.Size, isRoot and RED or ORANGE))
table.insert(list, outlineOf(p, isRoot and RED or ORANGE))
end
end
elseif HB.mode == 2 then
table.insert(list, boxOf(root, root.Size, RED))
table.insert(list, outlineOf(root, RED))
else
local ok, cf, size = pcall(function() return ch:GetBoundingBox() end)
if ok then
table.insert(list, boxOf(root, size, RED, root.CFrame:Inverse() * cf))
end
end
return list
end
local function syncHB()
local want = {}
for _, p in ipairs(Players:GetPlayers()) do
if (p ~= player or HB.own) and p.Character then want[p.Character] = true end
end
for ch, list in pairs(tracked) do
if not want[ch] or not ch.Parent then
killList(list)
tracked[ch] = nil
end
end
for ch in pairs(want) do
if not tracked[ch] and ch:FindFirstChild("HumanoidRootPart") then tracked[ch] = buildHB(ch) end
end
end
addToggle(MOB.espP, "Hitbox ESP", function()
hbOn = true
hbToken += 1
local my = hbToken
clearHB()
task.spawn(function()
while hbOn and my == hbToken and not unloaded do
syncHB()
task.wait(0.5)
end
end)
end, function()
hbOn = false
hbToken += 1
clearHB()
end)
local modeBtn
modeBtn = addAction(MOB.espP, "Hitbox Mode: All Body Parts (tap to change)", function()
HB.mode = HB.mode % #MODES + 1
modeBtn.Text = "Hitbox Mode: " .. MODES[HB.mode] .. " (tap to change)"
modeBtn:SetAttribute("S", string.lower(modeBtn.Text))
if hbOn then clearHB() syncHB() end
end)
addStepper(MOB.espP, "Hitbox Fill Transparency", 0.3, 0.95, 0.05, HB.trans, function(v)
HB.trans = v
if hbOn then clearHB() syncHB() end
end)
addToggle(MOB.espP, "Show My Own Hitbox", function()
HB.own = true
if hbOn then syncHB() end
end, function()
HB.own = false
if hbOn then clearHB() syncHB() end
end)
addHeader(MOB.espP, "INFO TAGS")
addLabel(MOB.espP, "Floating tags over every other player showing their name, distance in studs and health. The tag color shifts from green to red as health drops.")
local itOn, itToken = false, 0
local tags = {}
local function clearTags()
for _, t in pairs(tags) do pcall(function() t.gui:Destroy() end) end
tags = {}
end
local function syncTags()
local myRoot = getRoot()
local want = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character then want[p.Character] = p end
end
for ch, t in pairs(tags) do
if not want[ch] or not ch.Parent or not t.gui.Parent then
pcall(function() t.gui:Destroy() end)
tags[ch] = nil
end
end
for ch, p in pairs(want) do
if not tags[ch] then
local head = ch:FindFirstChild("Head")
if head then
local bb = Instance.new("BillboardGui")
bb.Size = UDim2.fromOffset(150, 40)
bb.StudsOffset = Vector3.new(0, 3, 0)
bb.AlwaysOnTop = true
bb.Adornee = head
bb.Parent = head
local tl = Instance.new("TextLabel")
tl.Size = UDim2.fromScale(1, 1)
tl.BackgroundColor3 = BLACK
tl.BackgroundTransparency = 0.35
tl.BorderSizePixel = 0
tl.Font = FONT
tl.TextSize = 13
tl.TextColor3 = WHITE
tl.TextStrokeTransparency = 0.5
tl.Parent = bb
tags[ch] = { gui = bb, label = tl, name = p.DisplayName }
end
end
end
for ch, t in pairs(tags) do
local hum = ch:FindFirstChildOfClass("Humanoid")
local r = ch:FindFirstChild("HumanoidRootPart")
local hp = hum and math.floor(hum.Health) or 0
local frac = hum and hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
local dist = (myRoot and r) and math.floor((r.Position - myRoot.Position).Magnitude) or 0
t.label.Text = t.name .. "\n" .. dist .. " studs | " .. hp .. " HP"
t.label.TextColor3 = Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(90, 255, 120), frac)
end
end
addToggle(MOB.espP, "Info Tags (name / distance / health)", function()
itOn = true
itToken += 1
local my = itToken
clearTags()
task.spawn(function()
while itOn and my == itToken and not unloaded do
syncTags()
task.wait(0.25)
end
end)
end, function()
itOn = false
itToken += 1
clearTags()
end)
end
local origMats = {}
addToggle(visualP, "Low Graphics", function()
Lighting.GlobalShadows = false
for _, p in ipairs(workspace:GetDescendants()) do
if p:IsA("BasePart") and not p:IsA("Terrain") then
origMats[p] = origMats[p] or p.Material
p.Material = Enum.Material.SmoothPlastic
end
end
end, function()
Lighting.GlobalShadows = lightOrig.GlobalShadows
for p, m in pairs(origMats) do
if p.Parent then p.Material = m end
end
origMats = {}
end)
addHeader(visualP, "HUD")
do -- FPS counter
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.fromOffset(96, 24)
lbl.AnchorPoint = Vector2.new(1, 0)
lbl.Position = UDim2.new(1, -10, 0, 10)
lbl.BackgroundColor3 = BLACK
lbl.BackgroundTransparency = 0.3
lbl.BorderSizePixel = 0
lbl.Font = FONT
lbl.TextSize = 16
lbl.TextColor3 = WHITE
lbl.Text = "-- FPS"
lbl.Visible = false
lbl.Parent = gui
local conn
addToggle(visualP, "FPS Counter", function()
if conn then conn:Disconnect() end
lbl.Visible = true
local t, n = 0, 0
conn = RunService.RenderStepped:Connect(function(dt)
t += dt
n += 1
if t >= 0.5 then
lbl.Text = math.floor(n / t + 0.5) .. " FPS"
t, n = 0, 0
end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
lbl.Visible = false
end)
end
do -- Clock HUD
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.fromOffset(110, 24)
lbl.AnchorPoint = Vector2.new(1, 0)
lbl.Position = UDim2.new(1, -10, 0, 38)
lbl.BackgroundColor3 = BLACK
lbl.BackgroundTransparency = 0.3
lbl.BorderSizePixel = 0
lbl.Font = FONT
lbl.TextSize = 16
lbl.TextColor3 = WHITE
lbl.Text = "--:--:--"
lbl.Visible = false
lbl.Parent = gui
local on, token = false, 0
addToggle(visualP, "Clock HUD", function()
on = true
token += 1
local my = token
lbl.Visible = true
task.spawn(function()
while on and my == token and lbl.Parent do
lbl.Text = os.date("%H:%M:%S")
task.wait(0.5)
end
end)
end, function()
on = false
token += 1
lbl.Visible = false
end)
end
do -- Crosshair
local sg = Instance.new("ScreenGui")
sg.Name = "HH_Crosshair"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.Enabled = false
sg.Parent = MOB.guiRoot()
for _, sz in ipairs({ UDim2.fromOffset(16, 2), UDim2.fromOffset(2, 16) }) do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.fromScale(0.5, 0.5)
f.Size = sz
f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
f.BorderSizePixel = 0
f.Parent = sg
block(f, 1)
end
addToggle(visualP, "Crosshair", function() sg.Enabled = true end, function() sg.Enabled = false end)
end
addHeader(visualP, "CAMERA / BODY")
addStepper(visualP, "FOV", 30, 120, 10, 70, function(v) workspace.CurrentCamera.FieldOfView = v end)
addToggle(visualP, "Unlock Zoom", function() player.CameraMaxZoomDistance = 1000 end, function() player.CameraMaxZoomDistance = 128 end)
addToggle(visualP, "First Person Lock", function() player.CameraMode = Enum.CameraMode.LockFirstPerson end, function() player.CameraMode = Enum.CameraMode.Classic end)
do -- Ghost (clone mode)
local GH = { dist = 2000, orbitFar = true }
local GH_ANIMS = {
R15 = { idle = 507766666, walk = 507777826, jump = 507765000, fall = 507767968 },
R6 = { idle = 180435571, walk = 180426354, jump = 125750702, fall = 180436148 },
}
local conns, tracks = {}, {}
local links, burstCF, burstQ, bursting = {}, nil, {}, false
local GH_TOUCH, GH_AUTO_PROMPT = false, false
local TOUCH = { everything = false }
local touchToggle, touchInit
local nearPrompt
local touchCd = {}
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.MaxParts = 80
function GhostAPI.link(reason, on)
links[reason] = on and true or nil
end
local nearUntil, nearCool = 0, 0
local ghostBase -- the real character the current clone was made from
function GhostAPI.near(sec)
if os.clock() < nearCool then return end
nearUntil = os.clock() + sec
nearCool = os.clock() + sec + 8
end
function GhostAPI.burst(cf, dur, fn)
if not ghostChar then
if fn then task.spawn(fn) end
return
end
table.insert(burstQ, { cf = cf, dur = dur or 0.3, fn = fn })
if bursting then return end
bursting = true
task.spawn(function()
while #burstQ > 0 and ghostChar do
local job = table.remove(burstQ, 1)
burstCF = job.cf
task.wait(0.14) -- let the server see your body there
if job.fn then pcall(job.fn) end
task.wait(job.dur)
end
burstCF = nil
burstQ = {}
bursting = false
end)
end
local HAZARD = { "kill", "lava", "damage", "death", "void", "spike", "trap", "acid", "poison", "laser", "zap", "hurt", "deadly", "fire", "magma" }
local COLLECT = { "coin", "cash", "gem", "orb", "collect", "pickup", "pick", "item", "loot", "drop", "token", "star", "fruit", "crystal", "treasure", "gold", "money", "diamond", "key", "powerup", "heart", "candy", "egg" }
local function nameHas(n, list)
n = string.lower(n or "")
for _, w in ipairs(list) do
if string.find(n, w, 1, true) then return true end
end
return false
end
local function hasTouch(p)
local ok, r = pcall(function() return p:FindFirstChildOfClass("TouchTransmitter") end)
if ok and r then return true end
local ok2, r2 = pcall(function() return p:FindFirstChild("TouchInterest") end)
return ok2 and r2 ~= nil
end
local function scanTouch(pos, clone)
ovp.FilterDescendantsInstances = { clone, player.Character }
local parts = workspace:GetPartBoundsInRadius(pos, 5.5, ovp)
local n = 0
local now = os.clock()
for _, p in ipairs(parts) do
if n >= 5 then break end
if p.CanTouch and (touchCd[p] or 0) < now then
local model = p:FindFirstAncestorOfClass("Model")
local isChar = model and model:FindFirstChildOfClass("Humanoid")
local parent = p.Parent
if not isChar and not nameHas(p.Name, HAZARD) and not (parent and nameHas(parent.Name, HAZARD)) then
local tool = parent and parent:IsA("Tool") and p.Name == "Handle"
local want = tool or hasTouch(p) or nameHas(p.Name, COLLECT) or (parent and nameHas(parent.Name, COLLECT))
if not want and TOUCH.everything and p.Size.Magnitude < 40 then want = true end
if want then
touchCd[p] = now + 2.5
n += 1
GhostAPI.burst(CFrame.new(p.Position), 0.3)
end
end
end
end
end
local function promptPos(p)
local par = p.Parent
if par and par:IsA("BasePart") then return par.Position end
if par and par:IsA("Attachment") then return par.WorldPosition end
return nil
end
local function triggerPrompt(p)
local pos = promptPos(p)
if not pos then return end
local hold = p.HoldDuration or 0
GhostAPI.burst(CFrame.new(pos), 0.35, function()
local okF = pcall(function() fireproximityprompt(p) end) -- works if your environment has it
if not okF then
pcall(function() p:InputHoldBegin() end)
task.wait(hold + 0.05)
pcall(function() p:InputHoldEnd() end)
end
end)
end
local promptBtn = Instance.new("TextButton")
promptBtn.AnchorPoint = Vector2.new(0.5, 1)
promptBtn.Position = UDim2.new(0.5, 0, 1, -130)
promptBtn.Size = UDim2.fromOffset(250, 46)
acc(promptBtn)
promptBtn.BorderSizePixel = 0
promptBtn.Text = ""
promptBtn.Font = Enum.Font.GothamBlack
promptBtn.TextSize = 15
promptBtn.TextColor3 = WHITE
promptBtn.Visible = false
promptBtn.Parent = gui
block(promptBtn, 3)
promptBtn.Activated:Connect(function()
if nearPrompt and nearPrompt.Parent then triggerPrompt(nearPrompt) end
end)
local function stop()
if flyActive and ghostChar then pcall(stopFly) end
promptBtn.Visible = false
nearPrompt = nil
burstQ = {}
burstCF = nil
for _, c in ipairs(conns) do c:Disconnect() end
conns = {}
for _, t in pairs(tracks) do pcall(function() t:Stop(0) end) end
tracks = {}
local clone = ghostChar
ghostChar = nil
ghostBase = nil
nearUntil = 0
local char = player.Character
local rr = char and char:FindFirstChild("HumanoidRootPart")
local rh = char and char:FindFirstChildOfClass("Humanoid")
local cr = clone and clone:FindFirstChild("HumanoidRootPart")
if rr and cr then
rr.AssemblyLinearVelocity = Vector3.zero
rr.AssemblyAngularVelocity = Vector3.zero
rr.CFrame = cr.CFrame
end
if rh then
rh.PlatformStand = false
workspace.CurrentCamera.CameraSubject = rh
end
if clone then clone:Destroy() end
end
local function start()
stop()
local char = player.Character
local rr = char and char:FindFirstChild("HumanoidRootPart")
local rh = char and char:FindFirstChildOfClass("Humanoid")
if not rr or not rh or rh.Health <= 0 then return end
if flyActive then pcall(stopFly) end
char.Archivable = true
local ok, clone = pcall(function() return char:Clone() end)
if not ok or not clone then return end
clone.Name = "HH_Ghost"
for _, d in ipairs(clone:GetDescendants()) do
if d:IsA("BaseScript") or d:IsA("Tool") or d:IsA("BodyMover") or d:IsA("VectorForce")
or d:IsA("AlignPosition") or d:IsA("AlignOrientation") or d:IsA("Highlight")
or d:IsA("Trail") or d:IsA("PointLight") then
pcall(function() d:Destroy() end)
elseif d:IsA("Motor6D") then
pcall(function() d.Transform = CFrame.new() end)
end
end
local ch = clone:FindFirstChildOfClass("Humanoid")
local cr = clone:FindFirstChild("HumanoidRootPart")
if not ch or not cr then clone:Destroy() return end
ch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
ch.UseJumpPower = true
ch.WalkSpeed = S.walk
ch.JumpPower = S.jump
ch.PlatformStand = false
clone.Parent = workspace
cr.Anchored = false
cr.CFrame = rr.CFrame
ghostChar = clone
ghostBase = char
nearUntil, nearCool = 0, 0
local cam = workspace.CurrentCamera
cam.CameraSubject = ch
local farCF = CFrame.new(rr.Position + Vector3.new(0, GH.dist, 0))
rh.PlatformStand = true
for _, p in ipairs(char:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = false end
end
rr.CFrame = farCF
local rig = (ch.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
local animator = ch:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = ch
end
for name, id in pairs(GH_ANIMS[rig]) do
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. id
local okA, t = pcall(function() return animator:LoadAnimation(a) end)
if okA and t then
t.Looped = (name ~= "jump")
t.Priority = (name == "idle") and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Core
tracks[name] = t
end
end
local state
local function setAnim(name, speed)
if state ~= name then
if state and tracks[state] then tracks[state]:Stop(0.2) end
state = name
if tracks[name] then tracks[name]:Play(0.2) end
end
if name == "walk" and tracks.walk then
tracks.walk:AdjustSpeed(math.clamp((speed or 16) / 16, 0.3, 4))
end
end
table.insert(conns, RunService.RenderStepped:Connect(function()
if not clone.Parent then return end
if freecamOn then
ch:Move(Vector3.zero, false)
return
end
local move = controls and controls:GetMoveVector() or Vector3.zero
ch:Move(move, true)
end))
table.insert(conns, UIS.JumpRequest:Connect(function()
if clone.Parent and not freecamOn then ch.Jump = true end
end))
if not touchInit then
touchInit = true
if touchToggle and not touchToggle.on then touchToggle.set(true) end
end
local promptSet = {}
local function addP(d)
if d:IsA("ProximityPrompt") then promptSet[d] = true end
end
table.insert(conns, workspace.DescendantAdded:Connect(addP))
table.insert(conns, workspace.DescendantRemoving:Connect(function(d) promptSet[d] = nil end))
task.spawn(function()
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
addP(d)
n += 1
if n % 3000 == 0 then task.wait() end
end
end)
local scanAcc, autoCd = 0, {}
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
if not clone.Parent then return end
scanAcc += dt
if scanAcc < 0.12 then return end
scanAcc = 0
local pos = cr.Position
local best, bestD
for p in pairs(promptSet) do
if p.Parent and p.Enabled then
local pp = promptPos(p)
if pp then
local d = (pp - pos).Magnitude
if d <= p.MaxActivationDistance + 1 and (not bestD or d < bestD) then
best, bestD = p, d
end
end
end
end
nearPrompt = best
if best then
local key = best.KeyboardKeyCode ~= Enum.KeyCode.Unknown and best.KeyboardKeyCode.Name or "TAP"
promptBtn.Text = "[" .. key .. "] " .. (best.ActionText ~= "" and best.ActionText or "Interact")
.. (best.ObjectText ~= "" and (" - " .. best.ObjectText) or "")
promptBtn.Visible = true
if GH_AUTO_PROMPT and (autoCd[best] or 0) < os.clock() and not bursting then
autoCd[best] = os.clock() + 3
triggerPrompt(best)
end
else
promptBtn.Visible = false
end
if GH_TOUCH then
scanTouch(pos, clone)
local cnt = 0
for _ in pairs(touchCd) do cnt += 1 end
if cnt > 600 then touchCd = {} end
end
end))
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
if gp or not nearPrompt or not nearPrompt.Parent then return end
if i.KeyCode ~= Enum.KeyCode.Unknown and i.KeyCode == nearPrompt.KeyboardKeyCode then
triggerPrompt(nearPrompt)
end
end))
local lastSafeCF
local colAcc = 0
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
local c = player.Character
local r2 = c and c:FindFirstChild("HumanoidRootPart")
if r2 then
local linked = next(links) ~= nil
if burstCF then
r2.CFrame = burstCF
elseif linked and clone.Parent then
if GH.orbitFar and os.clock() > nearUntil then
r2.CFrame = CFrame.new(cr.Position + Vector3.new(0, GH.dist, 0))
else
r2.CFrame = cr.CFrame
end
else
r2.CFrame = farCF
end
r2.AssemblyLinearVelocity = Vector3.zero
r2.AssemblyAngularVelocity = Vector3.zero
colAcc += dt
if colAcc > 0.3 and (burstCF or linked) then
colAcc = 0
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = false end
end
end
end
if not clone.Parent then return end
local onFloor = ch.FloorMaterial ~= Enum.Material.Air
if onFloor then lastSafeCF = cr.CFrame end
if lastSafeCF and cr.Position.Y < workspace.FallenPartsDestroyHeight + 50 then
cr.AssemblyLinearVelocity = Vector3.zero
cr.CFrame = lastSafeCF + Vector3.new(0, 5, 0)
end
if flyActive then
if state then
if tracks[state] then pcall(function() tracks[state]:Stop(0.1) end) end
state = nil
end
return
end
if ch.PlatformStand or ch.Sit then
setAnim("idle")
elseif not onFloor then
setAnim(cr.AssemblyLinearVelocity.Y > 2 and "jump" or "fall")
elseif ch.MoveDirection.Magnitude > 0.1 then
setAnim("walk", ch.WalkSpeed)
else
setAnim("idle")
end
end))
end
ghostToggle = addToggle(visualP, "Ghost (clone mode)", function()
start()
reapplyToggles(ghostToggle)
end, function()
stop()
reapplyToggles(ghostToggle)
end)
do
local wdAcc = 0
local wdConn = RunService.Heartbeat:Connect(function(dt)
wdAcc += dt
if wdAcc < 0.2 or unloaded then return end
wdAcc = 0
if not ghostToggle or not ghostToggle.on then return end
local c = player.Character
if not c then return end
if ghostChar and ghostChar.Parent and ghostBase == c then return end
local hrp = c:FindFirstChild("HumanoidRootPart")
local hum = c:FindFirstChildOfClass("Humanoid")
if not hrp or not hum or hum.Health <= 0 then return end
pcall(function()
start()
reapplyToggles(ghostToggle)
end)
end)
table.insert(shutdownHooks, function() wdConn:Disconnect() end)
end
touchToggle = addToggle(visualP, "Ghost Touch Sync (auto collect)", function() GH_TOUCH = true end, function() GH_TOUCH = false end)
addToggle(visualP, "Ghost Auto Prompts", function() GH_AUTO_PROMPT = true end, function() GH_AUTO_PROMPT = false end)
addToggle(visualP, "Ghost Touch Everything (not hazards)", function() TOUCH.everything = true end, function() TOUCH.everything = false end)
addStepper(visualP, "Ghost Distance", 500, 5000, 500, GH.dist, function(v) GH.dist = v end)
local farT = addToggle(visualP, "Orbit Link: Far Above (parts under real body)", function() GH.orbitFar = true end, function() GH.orbitFar = false end)
farT.set(true)
addLabel(visualP, "Ghost: your real avatar is parked far UP in the sky (set the distance, then toggle Ghost on) and you control a local-only clone where you were. Other players can't see the clone and your camera stays put. Anything the game does to your real body happens at the parked spot, not at the clone. Fling needs Ghost off. GHOST SYNC: near a ProximityPrompt a button appears at the bottom (tap it or press its key) and your real body hops over to trigger it; Ghost Touch Sync (auto-on) hops your real body onto pickups near the clone so you collect them; Part Orbit: your real body hangs high above the clone (Ghost Distance, default 2000 studs) and follows it up and down, so the parts orbit under it and it looks like an orbit around the clone; turn off 'Orbit Link: Far Above' to make the real body follow right at the clone instead (more reliable physics ownership). While the real body visits or follows, other players can see it there.")
end
do -- v36.1: SHIFT LOCK FIX (mouse no longer stays stuck in the centre after you un-shiftlock)
local ctrl
local function getCtrl() -- Roblox's own mouse-lock controller, so we always know if shift lock is REALLY on
if ctrl then return ctrl end
pcall(function()
local ps = player:FindFirstChild("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
if pm then
local cams = require(pm):GetCameras()
ctrl = cams and cams.activeMouseLockController
end
end)
return ctrl
end
local function shiftLockOn() -- true / false, or nil when it can't be read
local c = getCtrl()
if c and c.GetIsMouseLocked then
local ok, v = pcall(function() return c:GetIsMouseLocked() end)
if ok then return v and true or false end
end
return nil
end
local function legitLock() -- first person, freecam or a right-mouse drag are allowed to lock the mouse
if freecamOn then return true end
if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return true end
if player.CameraMode == Enum.CameraMode.LockFirstPerson then return true end
local cam = workspace.CurrentCamera
if cam and cam.CameraType == Enum.CameraType.Custom and (cam.Focus.Position - cam.CFrame.Position).Magnitude < 1.2 then return true end
return false
end
local slHold = false -- v37.75: true = you pressed Shift to Shift Lock, the fixer stays OFF until you press Shift again (works forever)
function MOB.fixMouse(fromUser)
if fromUser then slHold = false end -- pressing Z / the fix button is you asking for a free mouse
UIS.MouseBehavior = Enum.MouseBehavior.Default
pcall(function() UIS.MouseIconEnabled = true end) -- v37.74: a hidden cursor is part of the glitch
pcall(function() if string.find(string.lower(mouse.Icon), "mouselock") then mouse.Icon = "" end end)
end
local lastToggle, stuckSince, released = -100, nil, false
task.spawn(function() -- listen for the shift lock toggle so we know the exact moment you un-shiftlock
local c
for _ = 1, 40 do
c = getCtrl()
if c then break end
task.wait(0.5)
end
if not c then return end
local ok, ev = pcall(function() return c:GetBindableToggleEvent() end)
if ok and ev then ev:Connect(function() lastToggle = os.clock() released = false end) end
end)
UIS.InputBegan:Connect(function(i) -- the shift keys / lock button can also be used without the event firing
if i.KeyCode == Enum.KeyCode.LeftShift or i.KeyCode == Enum.KeyCode.RightShift then
lastToggle = os.clock() released = false
if not UIS:GetFocusedTextBox() then slHold = not slHold end -- v37.75: Shift on = fixer paused, Shift off = fixer armed again
end
end)
pcall(function() RunService:UnbindFromRenderStep("HH_ShiftLockFix") end)
pcall(function() -- v37.74: a Modal button inside the menu frees the mouse even while Shift Lock is on
local md = Instance.new("TextButton")
md.Name = "HH_ModalFree"
md.Text = ""
md.Modal = true
md.BackgroundTransparency = 1
md.BorderSizePixel = 0
md.Size = UDim2.fromOffset(1, 1)
md.ZIndex = 0
md.Parent = main
end)
local fixHist, backoffUntil = {}, 0
-- v37.74 SHIFT LOCK FIX, every frame (after the camera script):
-- 1) the menu and the loading screen ALWAYS get a free cursor, even while Shift Lock is really on
-- 2) if the mouse is stuck locked in the centre (or pinned in place with no button held) and Shift Lock is not really on,
--    it is released after 0.2s, whatever caused it. If a game re-locks the mouse on purpose over and over, the fix backs off for 20s.
RunService:BindToRenderStep("HH_ShiftLockFix", Enum.RenderPriority.Camera.Value + 2, function()
if unloaded then return end
local beh = UIS.MouseBehavior
if beh ~= Enum.MouseBehavior.LockCenter and beh ~= Enum.MouseBehavior.LockCurrentPosition then
stuckSince = nil
return
end
local m1 = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
local m2 = UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
local loading = MOB.loadGui ~= nil and MOB.loadGui.Parent ~= nil
if main.Visible or loading then
if beh == Enum.MouseBehavior.LockCenter or (not m1 and not m2) then
stuckSince = nil
UIS.MouseBehavior = Enum.MouseBehavior.Default
pcall(function() UIS.MouseIconEnabled = true end)
end
return
end
if slHold then -- v37.75: you turned Shift Lock on yourself, so the fixer leaves the mouse alone until you press Shift again
stuckSince = nil
return
end
local stuck
if beh == Enum.MouseBehavior.LockCenter then
local sl = shiftLockOn()
if sl == nil then sl = not (os.clock() - lastToggle < 3) end -- can't read Roblox's controller: only step in right after a shift press
stuck = sl ~= true and not legitLock()
else
stuck = not m1 and not m2 and not freecamOn
end
if not stuck then
stuckSince = nil
return
end
local now = os.clock()
stuckSince = stuckSince or now
if now - stuckSince < 0.2 or now < backoffUntil then return end
stuckSince = nil
MOB.fixMouse()
fixHist[#fixHist + 1] = now
while fixHist[1] and now - fixHist[1] > 4 do table.remove(fixHist, 1) end
if #fixHist >= 5 then
backoffUntil = now + 20
fixHist = {}
end
end)
table.insert(shutdownHooks, function() pcall(function() RunService:UnbindFromRenderStep("HH_ShiftLockFix") end) end)
addAction(settingsP, "Fix Stuck Mouse (Shift Lock glitch)  [Press Z]", function() MOB.fixMouse(true) sfx("confirm") end)
local zc = UIS.InputBegan:Connect(function(i, gp) -- v36.42: Z key = Fix Stuck Mouse (ignored while typing in a box)
if gp or unloaded then return end
if i.KeyCode == Enum.KeyCode.Z and not UIS:GetFocusedTextBox() then
MOB.fixMouse(true)
sfx("confirm")
if MOB.toast then MOB.toast("Mouse fixed (Z)", Color3.fromRGB(110, 255, 140)) end
end
end)
table.insert(shutdownHooks, function() zc:Disconnect() end)
end
do -- Freecam
local fc = { speed = 1, yaw = 0, pitch = 0, pos = Vector3.zero }
local conn, inConn, sv
local function stop()
if conn then conn:Disconnect() conn = nil end
if inConn then inConn:Disconnect() inConn = nil end
UIS.MouseBehavior = Enum.MouseBehavior.Default
freecamOn = false
flyPad.Visible = flyConn ~= nil
local cam = workspace.CurrentCamera
local h = getHum()
if h then
if sv then
h.UseJumpPower = sv.use
h.JumpPower = sv.jp
h.JumpHeight = sv.jh
h.WalkSpeed = sv.ws
sv = nil
end
cam.CameraSubject = h
end
cam.CameraType = Enum.CameraType.Custom
end
local function start()
stop()
local cam = workspace.CurrentCamera
local rx, ry = cam.CFrame:ToOrientation()
fc.pitch, fc.yaw, fc.pos = rx, ry, cam.CFrame.Position
freecamOn = true
flyPad.Visible = true
local h = getHum()
if h then
sv = { use = h.UseJumpPower, jp = h.JumpPower, jh = h.JumpHeight, ws = h.WalkSpeed }
h.WalkSpeed = 0
h.UseJumpPower = true
h.JumpPower = 0
end
cam.CameraType = Enum.CameraType.Scriptable
inConn = UIS.InputChanged:Connect(function(i, gp)
if i.UserInputType == Enum.UserInputType.MouseMovement then
if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
fc.yaw -= i.Delta.X * 0.004
fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.004, -1.5, 1.5)
end
elseif i.UserInputType == Enum.UserInputType.Touch and not gp then
fc.yaw -= i.Delta.X * 0.006
fc.pitch = math.clamp(fc.pitch - i.Delta.Y * 0.006, -1.5, 1.5)
end
end)
conn = RunService.RenderStepped:Connect(function(dt)
if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
and UIS.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
UIS.MouseBehavior = Enum.MouseBehavior.Default
end
local move = controls and controls:GetMoveVector() or Vector3.zero
local rot = CFrame.Angles(0, fc.yaw, 0) * CFrame.Angles(fc.pitch, 0, 0)
local up = 0
if flyUp or UIS:IsKeyDown(Enum.KeyCode.E) then up += 1 end
if flyDown or UIS:IsKeyDown(Enum.KeyCode.Q) then up -= 1 end
local boost = (UIS:IsKeyDown(Enum.KeyCode.LeftShift) or flyBoost) and 3 or 1
fc.pos += (rot:VectorToWorldSpace(move) + Vector3.new(0, up, 0)) * (fc.speed * 40 * boost) * dt
workspace.CurrentCamera.CFrame = CFrame.new(fc.pos) * rot
end)
end
addToggle(visualP, "Freecam", start, stop)
addStepper(visualP, "Freecam Speed", 0.25, 5, 0.25, 1, function(v) fc.speed = v end)
addLabel(visualP, "Freecam: WASD/stick to move, Q/E or the arrow pads for down/up, hold Right Mouse (PC) or drag the screen (mobile) to look. Shift or the >> pad button = fast. Your character is frozen while it's on.")
end
local function auraToggle(page, name, class, props)
local inst
addToggle(page, name, function()
if inst then inst:Destroy() inst = nil end
local r = getRoot()
if r then
inst = Instance.new(class)
for k, v in pairs(props) do inst[k] = v end
inst.Parent = r
end
end, function()
if inst then inst:Destroy() inst = nil end
end)
end
addHeader(funP, "EFFECTS")
do
local fe
addToggle(funP, "Fire Aura", function()
if fe then fe:Destroy() fe = nil end
local r = getRoot()
if r then fe = MOB.fireEmitter(r, 1) end
end, function()
if fe then fe:Destroy() fe = nil end
end)
end
do
local function cubeAura(name, cfg)
local em
addToggle(funP, name, function()
if em then em:Destroy() em = nil end
local r = getRoot()
if r then em = MOB.cubeEmitter(r, cfg) end
end, function()
if em then em:Destroy() em = nil end
end)
end
cubeAura("Sparkles", MOB.SPARK)
cubeAura("Smoke", MOB.SMOKE)
end
auraToggle(funP, "Light Aura", "PointLight", { Range = 24, Brightness = 3, Color = Color3.fromRGB(255, 230, 160) })
local origMat = {}
addToggle(funP, "Neon Body", function()
for _, p in ipairs(charParts()) do
if p.Name ~= "HumanoidRootPart" then
origMat[p] = origMat[p] or p.Material
p.Material = Enum.Material.Neon
end
end
end, function()
for p, m in pairs(origMat) do
if p.Parent then p.Material = m end
end
origMat = {}
end)
local rbConn
local origCol = {}
addToggle(funP, "Rainbow Body", function()
if rbConn then rbConn:Disconnect() end
local h = 0
rbConn = RunService.Heartbeat:Connect(function()
h = (h + 0.01) % 1
local c = Color3.fromHSV(h, 1, 1)
for _, p in ipairs(charParts()) do
if p.Name ~= "HumanoidRootPart" then
origCol[p] = origCol[p] or p.Color
p.Color = c
end
end
end)
end, function()
if rbConn then rbConn:Disconnect() rbConn = nil end
for p, c in pairs(origCol) do
if p.Parent then p.Color = c end
end
origCol = {}
end)
local trailObjs = {}
local function clearTrail()
for _, o in ipairs(trailObjs) do o:Destroy() end
trailObjs = {}
end
addToggle(funP, "Rainbow Trail", function()
clearTrail()
local r = getRoot()
if not r then return end
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position = Vector3.new(0, 1, 0)
a1.Position = Vector3.new(0, -1, 0)
a0.Parent, a1.Parent = r, r
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.7
tr.LightEmission = 1
tr.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
})
tr.Parent = r
trailObjs = { a0, a1, tr }
end, clearTrail)
do -- Big Head
local old = {}
addToggle(funP, "Big Head", function()
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if head and head:IsA("BasePart") and not old[head] then
old[head] = head.Size
head.Size = head.Size * 3
end
end, function()
for h, s in pairs(old) do
if h.Parent then h.Size = s end
end
old = {}
end)
end
do -- Headless
local hidden = {}
addToggle(funP, "Headless", function()
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if not head then return end
if not hidden[head] then hidden[head] = head.Transparency end
head.Transparency = 1
for _, d in ipairs(head:GetChildren()) do
if d:IsA("Decal") and not hidden[d] then
hidden[d] = d.Transparency
d.Transparency = 1
end
end
end, function()
for o, t in pairs(hidden) do
if o.Parent then o.Transparency = t end
end
hidden = {}
end)
end
do -- Pet Orb (glowing orb that circles you)
local orb, conn
local function stop()
if conn then conn:Disconnect() conn = nil end
if orb then orb:Destroy() orb = nil end
end
addToggle(funP, "Pet Orb", function()
stop()
local r0 = getRoot()
orb = Instance.new("Part")
orb.Name = "HH_Orb"
orb.Shape = Enum.PartType.Block
orb.Size = Vector3.new(1.5, 1.5, 1.5)
orb.Anchored = true
orb.CanCollide, orb.CanQuery, orb.CanTouch = false, false, false
orb.Material = Enum.Material.Neon
orb.Color = ACCENT
orb.Position = r0 and r0.Position or Vector3.zero
local l = Instance.new("PointLight")
l.Range = 14
l.Brightness = 2
l.Color = ACCENT
l.Parent = orb
orb.Parent = workspace
MOB.petSats = {}
do -- v19 model: glass shell, glowing core, 3 orbiting satellites and a trail
local glass = Instance.new("Part")
glass.Size = Vector3.new(2.5, 2.5, 2.5)
glass.Material = Enum.Material.Glass
glass.Color = ACCENT
glass.Transparency = 0.55
glass.CanCollide, glass.CanQuery, glass.CanTouch, glass.Massless, glass.CastShadow = false, false, false, true, false
local gw = Instance.new("Weld")
gw.Part0, gw.Part1 = orb, glass
gw.C0 = CFrame.Angles(math.rad(45), math.rad(45), 0)
gw.Parent = glass
glass.Parent = orb
for i = 1, 3 do
local sat = Instance.new("Part")
sat.Size = Vector3.new(0.45, 0.45, 0.45)
sat.Material = Enum.Material.Neon
sat.Color = (i == 2) and Color3.new(1, 1, 1) or ACCENT:Lerp(Color3.new(1, 1, 1), 0.4)
sat.CanCollide, sat.CanQuery, sat.CanTouch, sat.Massless, sat.CastShadow = false, false, false, true, false
local w = Instance.new("Weld")
w.Part0, w.Part1 = orb, sat
w.Parent = sat
sat.Parent = orb
MOB.petSats[i] = w
end
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 0.6, 0), Vector3.new(0, -0.6, 0)
a0.Parent, a1.Parent = orb, orb
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.7
tr.LightEmission = 1
tr.Color = ColorSequence.new(ACCENT, Color3.new(1, 1, 1))
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = orb
end
conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not orb then return end
local t = os.clock()
for i, w in ipairs(MOB.petSats or {}) do
if w.Parent then
w.C0 = CFrame.Angles(0, t * 2.2 + i * 2.094, 0) * CFrame.new(1.7, math.sin(t * 3 + i) * 0.5, 0)
end
end
local target = r.Position + Vector3.new(math.cos(t) * 4, 3 + math.sin(t * 2), math.sin(t) * 4)
orb.CFrame = CFrame.new(orb.Position:Lerp(target, math.min(1, dt * 5))) * CFrame.Angles(t, t * 1.3, 0)
end)
end, stop)
end
addHeader(funP, "ACTIONS")
addAction(funP, "Sit", function()
local h = getHum()
if h then h.Sit = true end
end)
do
local OR = { dist = 15, speed = 2, range = 80, max = 60, height = 0, mode = 1, tilt = 0, wobble = 0, spin = 0, trails = false, glow = false, dir = 1, follow = false, auto = false, autoAt = 0, boom = false, boomDist = 22, boomSpeed = 0.6, burstT = -99, boomMode = 1, breathe = false, rainbow = false, overdrive = false, freeze = false, turbo = false, mouseC = false, barT = -99, barAuto = false, barAt = 0, ph = 0 }
local ORBIT_MODE_COUNT = 28
local orbiting = {}
local inOrbit = {}
local ignoreUntil = {} -- launched parts are not re-grabbed for a few seconds
local hbConn
local scanAcc = 0
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.MaxParts = 500
addHeader(destrP, "PART ORBIT")
local countLbl = addLabel(destrP, "Orbiting: 0 parts")
addLabel(destrP, "Grabs unanchored parts/models near you and spins them around you. Other players only see them move if YOU have physics ownership of those parts (Roblox gives it automatically for unanchored parts near your character). Anchored parts and anything the server controls won't move.")
local function inHumanoidModel(p)
local m = p:FindFirstAncestorOfClass("Model")
while m do
if m:FindFirstChildOfClass("Humanoid") then return true end
m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
end
return false
end
local function release(e)
e.barCC = nil
inOrbit[e.part] = nil
if e.trail then for _, o in ipairs(e.trail) do o:Destroy() end e.trail = nil end
if e.hl then e.hl:Destroy() e.hl = nil end
if e.align then e.align:Destroy() end
if e.att then e.att:Destroy() end
for q, v in pairs(e.cc) do
if q.Parent then q.CanCollide = v end
end
if e.part and e.part.Parent and not e.part.Anchored then -- v35.1: no more flinging when parts are let go
pcall(function()
e.part.AssemblyLinearVelocity = e.part.AssemblyLinearVelocity * 0.15
e.part.AssemblyAngularVelocity = Vector3.zero
end)
end
end
local function setFx(e)
if OR.trails and not e.trail and e.part.Parent then
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Name, a1.Name = "HH_OTa0", "HH_OTa1"
a0.Position, a1.Position = Vector3.new(0, 0.4, 0), Vector3.new(0, -0.4, 0)
a0.Parent, a1.Parent = e.part, e.part
local tr = Instance.new("Trail")
tr.Name = "HH_OTrail"
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.6
tr.LightEmission = 1
tr.FaceCamera = true
local hue = (e.part.Name:len() * 0.137 + #e.part:GetFullName() * 0.011) % 1
tr.Color = ColorSequence.new(Color3.fromHSV(hue, 0.8, 1), Color3.fromHSV((hue + 0.3) % 1, 0.8, 1))
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = e.part
e.trail = { a0, a1, tr }
elseif not OR.trails and e.trail then
for _, o in ipairs(e.trail) do o:Destroy() end
e.trail = nil
end
if OR.glow and not e.hl and e.part.Parent then
local hl = Instance.new("Highlight")
hl.Name = "HH_OHl"
hl.FillColor = Color3.fromRGB(120, 200, 255)
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.55
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Adornee = e.part
hl.Parent = e.part
e.hl = hl
elseif not OR.glow and e.hl then
e.hl:Destroy()
e.hl = nil
end
end
local function grab(root)
local att = Instance.new("Attachment")
att.Name = "HH_OrbitAtt"
att.Parent = root
local al = Instance.new("AlignPosition")
al.Name = "HH_Orbit"
al.Mode = Enum.PositionAlignmentMode.OneAttachment
al.Attachment0 = att
al.ApplyAtCenterOfMass = true
al.MaxForce = math.huge
al.MaxVelocity = 450 -- v35.1: capped so far parts fly in smoothly instead of teleport-flinging
al.Responsiveness = 60
al.RigidityEnabled = false
al.Position = root.Position
al.Parent = root
local cc = {}
for _, q in ipairs(root:GetConnectedParts(true)) do
cc[q] = q.CanCollide
q.CanCollide = false
end
root.AssemblyAngularVelocity = Vector3.zero
inOrbit[root] = true
table.insert(orbiting, { part = root, att = att, align = al, cc = cc })
end
local function scan()
local r = getRoot()
if not r then return end
params.FilterDescendantsInstances = { activeChar(), player.Character }
local found = workspace:GetPartBoundsInRadius(r.Position, OR.range * (OR.turbo and 2 or 1), params)
for _, p in ipairs(found) do
if #orbiting >= OR.max then break end
local root = p.AssemblyRootPart
if root and not root.Anchored and not inOrbit[root] and (ignoreUntil[root] or 0) < os.clock() and not inHumanoidModel(root) then
grab(root)
end
end
end
local mcRP = RaycastParams.new() -- v37.76: cursor ray (Orbit Around Mouse + Barrage)
mcRP.FilterType = Enum.RaycastFilterType.Exclude
local function orbitMousePoint()
local cam = workspace.CurrentCamera
if not cam then return nil end
mcRP.FilterDescendantsInstances = { activeChar(), player.Character }
local m = UIS:GetMouseLocation()
local ray = cam:ViewportPointToRay(m.X, m.Y)
local hit = workspace:Raycast(ray.Origin, ray.Direction * 700, mcRP)
return hit and hit.Position or (ray.Origin + ray.Direction * 80)
end
local noRootT = 0
local hadRoot, boostAcc, boostUntil = true, 0, 0
local function orbitSimBoost() -- v37.75: Roblox shrinks your physics range when you die; put it back so parts are yours straight away
pcall(function() if setsimulationradius then setsimulationradius(1e9, 1e9) end end)
pcall(function()
if sethiddenproperty then
sethiddenproperty(player, "SimulationRadius", 1e9)
sethiddenproperty(player, "MaximumSimulationRadius", 1e9)
end
end)
pcall(function() player.MaximumSimulationRadius = 1e9 end)
end
local function step(dt)
local r = getRoot()
if not r then
noRootT += dt
hadRoot = false
if noRootT > 1.5 and #orbiting > 0 then -- v37.75: was 3s, parts are released the moment you die -- v35.1: character gone (reset/death): let the parts go instead of freezing them in the air
for i = #orbiting, 1, -1 do release(orbiting[i]) table.remove(orbiting, i) end
countLbl.Text = "Orbiting: 0 parts"
end
return
end
noRootT = 0
if not hadRoot then -- v37.75: new character after death/reset: start fresh instead of waiting for old cooldowns
hadRoot = true
for k in pairs(ignoreUntil) do ignoreUntil[k] = nil end
scanAcc = 1
boostUntil = os.clock() + 12
orbitSimBoost()
if GhostAPI and GhostAPI.near then pcall(GhostAPI.near, 2) end
end
boostAcc += dt
if boostAcc >= (os.clock() < boostUntil and 0.25 or 2) then -- keep the range up (fast for 12s after respawning)
boostAcc = 0
orbitSimBoost()
end
scanAcc += dt
for i = #orbiting, 1, -1 do
local e = orbiting[i]
if not e.part.Parent or e.part.Anchored then
release(e)
table.remove(orbiting, i)
end
end
if scanAcc >= (OR.turbo and 0.15 or 0.5) then
scanAcc = 0
scan()
for q, tm in pairs(ignoreUntil) do if (not q.Parent) or tm < os.clock() - 5 then ignoreUntil[q] = nil end end -- v35.1: stop the ignore list growing forever
end
countLbl.Text = "Orbiting: " .. #orbiting .. " parts" -- v35.1: counter now also drops to 0 when parts vanish
local n = #orbiting
if n == 0 then return end
if OR.auto and os.clock() > OR.autoAt then
OR.autoAt = os.clock() + 7
OR.mode = OR.mode % ORBIT_MODE_COUNT + 1
if OR.onMode then OR.onMode() end
end
local ovd = 1
if OR.overdrive then ovd = 1 + 1.5 * (1 + math.sin(os.clock() * 1.3)) end -- pulses between x1 and x4 speed
OR.ph = (OR.ph or 0) + dt * OR.speed * OR.dir * ovd
local t = OR.ph
local center = r.Position + Vector3.new(0, OR.height, 0)
if OR.mouseC then -- orbit around your cursor instead of yourself
local mp = orbitMousePoint()
if mp then
OR.mcPos = OR.mcPos and OR.mcPos:Lerp(mp, math.min(1, dt * 8)) or mp
center = OR.mcPos + Vector3.new(0, OR.height + 3, 0)
end
else
OR.mcPos = nil
end
local D = OR.dist
if OR.breathe then D = D * (1 + 0.35 * math.sin(os.clock() * 2)) end
local cf = r.CFrame
local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
fwd = fwd.Magnitude > 0.05 and fwd.Unit or Vector3.new(0, 0, -1)
local rgt = Vector3.new(-fwd.Z, 0, fwd.X) -- fwd rotated 90 degrees, flat
local mode = OR.mode
local lagging = false
local lagLim = 15 + OR.speed * OR.dist * 0.15
for i, e in ipairs(orbiting) do
local f = (i - 1) / n -- 0..1 position in the ring
local a = t + f * 2 * math.pi
local pos
if mode == 1 then -- Flat Circle
pos = center + Vector3.new(math.cos(a), 0, math.sin(a)) * D
elseif mode == 2 then -- Sphere
local y = 1 - 2 * (i - 0.5) / n
local rad = math.sqrt(math.max(0, 1 - y * y))
local th = i * 2.399963 + t
pos = center + Vector3.new(math.cos(th) * rad, y, math.sin(th) * rad) * D
elseif mode == 3 then -- Tornado: wide at the top, tight at the bottom, spinning up
local h = (f * 2 - 1) -- -1..1
local rad = D * (0.25 + 0.75 * (h + 1) / 2)
local th = a * 3
pos = center + Vector3.new(math.cos(th) * rad, h * D, math.sin(th) * rad)
elseif mode == 4 then -- Double Ring: two rings turning opposite ways
local inner = i % 2 == 0
local ang = inner and (-a * 1.4) or a
local rad = inner and D * 0.55 or D
pos = center + Vector3.new(math.cos(ang) * rad, inner and 2 or -2, math.sin(ang) * rad)
elseif mode == 5 then -- Saturn Rings: a tilted ring with a flat inner ring
if i % 3 == 0 then
pos = center + Vector3.new(math.cos(a) * D * 0.5, 0, math.sin(a) * D * 0.5)
else
local v = Vector3.new(math.cos(a), 0, math.sin(a)) * D
local tilt = CFrame.Angles(0, 0, math.rad(35))
pos = center + tilt:VectorToWorldSpace(v)
end
elseif mode == 6 then -- Helix: two strands twisting up and down
local strand = i % 2 == 0 and 0 or math.pi
local h = math.sin(f * math.pi * 4 + t * 0.5) * D * 0.8
pos = center + Vector3.new(math.cos(a * 2 + strand) * D * 0.6, h, math.sin(a * 2 + strand) * D * 0.6)
elseif mode == 7 then -- Figure 8 (lemniscate)
local s = math.sin(a)
local c = math.cos(a)
local den = 1 + s * s
pos = center + Vector3.new(c / den, 0, s * c / den) * D * 1.4
elseif mode == 8 then -- Halo: tight ring over your head
pos = center + Vector3.new(math.cos(a) * D * 0.35, D * 0.45 + 3, math.sin(a) * D * 0.35)
elseif mode == 9 then -- Shield Wall: an arc in front of you that sweeps side to side
local sweep = math.sin(t * 0.6) * 0.35
local ang = (f - 0.5) * math.rad(150) + sweep
pos = center + (fwd * math.cos(ang) + rgt * math.sin(ang)) * D + Vector3.new(0, math.sin(a * 3) * 2, 0)
elseif mode == 10 then -- Wings: two flapping fans behind you
local side = i % 2 == 0 and 1 or -1
local k = math.ceil(i / 2) / math.ceil(n / 2) -- 0..1 along the wing
local flap = math.sin(t * 1.2) * 0.45
local spread = math.rad(25) + k * math.rad(70)
local up = k * D * (0.5 + flap)
pos = center - fwd * (D * 0.3 + k * D * 0.4) + rgt * side * (math.sin(spread) * D * k * 1.1) + Vector3.new(0, up, 0)
elseif mode == 11 then -- Galaxy: flat spiral arms
local arm = (i % 3) * (2 * math.pi / 3)
local rad = D * (0.15 + 0.85 * f)
local th = a * 0.5 + arm + rad * 0.12
pos = center + Vector3.new(math.cos(th) * rad, math.sin(th * 2) * 1.5, math.sin(th) * rad)
elseif mode == 12 then -- Pulse: sphere shell that breathes in and out
local y = 1 - 2 * (i - 0.5) / n
local rad = math.sqrt(math.max(0, 1 - y * y))
local th = i * 2.399963 + t
local breathe = D * (0.5 + 0.5 * (0.5 + 0.5 * math.sin(t * 1.5)))
pos = center + Vector3.new(math.cos(th) * rad, y, math.sin(th) * rad) * breathe
elseif mode == 13 then -- DNA: two strands twisting up a column
local strand = i % 2 == 0 and 0 or math.pi
pos = center + Vector3.new(math.cos(f * 12.566 + t + strand) * D * 0.5, (f * 2 - 1) * D, math.sin(f * 12.566 + t + strand) * D * 0.5)
elseif mode == 14 then -- Atom: three tilted rings crossing like electron shells
local k = i % 3
local v = Vector3.new(math.cos(a * (1 + k * 0.3)), 0, math.sin(a * (1 + k * 0.3))) * D
local tilt = CFrame.Angles(math.rad(60 * k), math.rad(40 * k), math.rad(30 * k) + t * 0.2)
pos = center + tilt:VectorToWorldSpace(v)
elseif mode == 15 then -- Cube Shell: parts sit on the surface of a spinning cube
local y = 1 - 2 * (i - 0.5) / n
local rad = math.sqrt(math.max(0, 1 - y * y))
local th = i * 2.399963
local d = Vector3.new(math.cos(th) * rad, y, math.sin(th) * rad)
local m = math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z), 0.01)
pos = center + CFrame.Angles(t * 0.15, t * 0.3, 0):VectorToWorldSpace(d / m) * D * 0.8
elseif mode == 16 then -- Spiral Staircase: parts climb a spiral and loop back to the bottom
local ph = (f + t * 0.04) % 1
pos = center + Vector3.new(math.cos(ph * 25.13 + t * 0.5) * D * 0.7, (ph * 2 - 1) * D, math.sin(ph * 25.13 + t * 0.5) * D * 0.7)
elseif mode == 17 then -- Fountain: parts shoot up and rain back down
local ph = (t * 0.15 + f) % 1
local rr = ph * D * 0.8
local ang = f * 31.4
pos = center + Vector3.new(math.cos(ang) * rr, (1 - (2 * ph - 1) ^ 2) * D - D * 0.4, math.sin(ang) * rr)
elseif mode == 18 then -- Rose Curve: flower petals (4 petals)
local rr = D * math.cos(2 * a)
pos = center + Vector3.new(math.cos(a) * rr, math.sin(t * 0.7) * 2, math.sin(a) * rr)
elseif mode == 19 then -- Lissajous: a 3D knot
pos = center + Vector3.new(math.sin(3 * a + t * 0.2), math.sin(2 * a + 1.57), math.sin(5 * a)) * D * 0.9
elseif mode == 20 then -- Black Hole: parts spiral inward and get re-launched at the rim
local ph = (t * 0.12 + f) % 1
local rr = D * (1 - ph) + 1.5
local th = ph * 18 + f * 6.283
pos = center + Vector3.new(math.cos(th) * rr, (1 - ph) * math.sin(f * 40) * 3, math.sin(th) * rr)
elseif mode == 21 then -- Crown: zig-zag spikes on a ring over your head
pos = center + Vector3.new(math.cos(a) * D * 0.4, D * 0.35 + 3 + (i % 2 == 0 and 4 or 0), math.sin(a) * D * 0.4)
elseif mode == 22 then -- Gyroscope: three big rings spinning on different axes
local k = i % 3
local v = Vector3.new(math.cos(a), math.sin(a), 0) * D
local rot = (k == 0) and CFrame.Angles(0, t * 0.3, 0) or (k == 1) and CFrame.Angles(0, t * 0.3 + 1.5708, 0) or CFrame.Angles(1.5708, 0, t * 0.3)
pos = center + rot:VectorToWorldSpace(v)
elseif mode == 23 then -- Wave Carpet: a rippling grid under you
local side = math.max(1, math.ceil(math.sqrt(n)))
local gx = (i - 1) % side
local gz = math.floor((i - 1) / side)
local x = (gx / math.max(1, side - 1) * 2 - 1) * D
local z = (gz / math.max(1, side - 1) * 2 - 1) * D
pos = center + Vector3.new(x, -3 + math.sin(x * 0.35 + t) * math.cos(z * 0.35 + t) * 3, z)
elseif mode == 24 then -- Heart: a heart that slowly turns in front of you
local th = f * 6.283
local hx = 16 * math.sin(th) ^ 3
local hy = 13 * math.cos(th) - 5 * math.cos(2 * th) - 2 * math.cos(3 * th) - math.cos(4 * th)
local s = D / 16
pos = center + CFrame.Angles(0, t * 0.3, 0):VectorToWorldSpace(Vector3.new(hx * s, hy * s + D * 0.2, 0))
elseif mode == 25 then -- Butterfly: flapping wings made from a butterfly curve, behind you
local th = f * 12.566
local rr = math.exp(math.cos(th)) - 2 * math.cos(4 * th) - math.sin(th / 12) ^ 5
local flap = 0.6 + 0.4 * math.sin(t * 2)
pos = center - fwd * (D * 0.3) + rgt * (math.sin(th) * rr * D * 0.18 * flap) + Vector3.new(0, math.cos(th) * rr * D * 0.18, 0)
elseif mode == 26 then -- Clock: parts form a ring with a sweeping "hand" line from the middle
if i % 4 == 0 then
local hand = ((i // 4) / math.max(1, n // 4))
pos = center + Vector3.new(math.cos(t * 0.5), 0, math.sin(t * 0.5)) * D * hand
else
pos = center + Vector3.new(math.cos(a), 0, math.sin(a)) * D
end
elseif mode == 27 then -- Orbit Swarm: loose chaotic bees around you
local s1, s2 = i * 12.9898, i * 78.233
pos = center + Vector3.new(math.sin(t * 0.9 + s1), math.sin(t * 1.3 + s2) * 0.7, math.cos(t * 1.1 + s1 * 0.5)) * D * (0.5 + 0.5 * math.abs(math.sin(s1)))
else -- 28: Pendulum Wall: parts swing like a row of pendulums in front of you
local x = (f * 2 - 1) * D
local swing = math.sin(t * 0.8 + f * 6.283) * 0.7
pos = center + fwd * (D * 0.6 * math.cos(swing)) + rgt * x + Vector3.new(0, D * 0.6 - math.sin(swing) * D * 0.6 - D * 0.4, 0)
end
local bph -- v35.2: Part Orbit boomerang: parts fly out from their orbit and swing back
if OR.boom then
bph = (os.clock() * OR.boomSpeed + f) % 1
else
local bt = (os.clock() - OR.burstT) / 1.6 - f * 0.4
if bt > 0 and bt < 1 then bph = bt end
end
e.boomOn = bph ~= nil
if bph then
local outv = math.sin(bph * math.pi)
local dv = pos - center
local dm = dv.Magnitude
dv = dm > 0.1 and dv / dm or Vector3.yAxis
local cr = dv:Cross(Vector3.yAxis)
cr = cr.Magnitude > 0.1 and cr.Unit or rgt
local lat, upv = math.sin(bph * 2 * math.pi) * 0.35, 0 -- v37.76: how the parts come back depends on the Return Mode
local bm = OR.boomMode or 1
if bm == 2 then -- Straight Snap: drifts out in a line, then snaps back almost instantly, no curve
outv = bph < 0.75 and math.sqrt(bph / 0.75) or math.max(0, 1 - (bph - 0.75) / 0.06)
lat = 0
elseif bm == 3 then -- Spiral In: corkscrews back around the outgoing line
local ang = bph * math.pi * 8
lat, upv = math.cos(ang) * 0.5 * outv, math.sin(ang) * 0.5 * outv
elseif bm == 4 then -- Zigzag Dash: sharp left / right dashes on the way back
local tri = math.abs((bph * 6) % 2 - 1) * 2 - 1
lat = tri * 0.6 * outv
elseif bm == 5 then -- Bounce Slingshot: pulls back first, then bounces out and in twice
if bph < 0.25 then outv = -0.5 * math.sin(bph / 0.25 * math.pi) else outv = math.abs(math.sin((bph - 0.25) / 0.75 * math.pi * 2)) end
lat = 0
end
pos = pos + dv * (outv * OR.boomDist) + cr * (lat * OR.boomDist) + Vector3.yAxis * (upv * OR.boomDist)
end
if e.boomOn and not OR.mouseC and (e.part.Position - r.Position).Magnitude > (OR.dist + OR.boomDist + 30) then -- v37.79: real range, not a flat 25
e.farT = (e.farT or 0) + dt
if e.farT > 8 then e.giveUp = true end
else
e.farT = 0
end
if pos == nil or pos ~= pos or pos.X ~= pos.X or math.abs(pos.X) > 1e6 then pos = center end -- v35.1: bad-math guard
if OR.tilt ~= 0 then
pos = center + CFrame.Angles(0, 0, math.rad(OR.tilt)):VectorToWorldSpace(pos - center)
end
if OR.wobble > 0 then
pos += Vector3.new(0, math.sin(t * 1.7 + i) * OR.wobble, 0)
end
if OR.follow then pos += r.AssemblyLinearVelocity * 0.05 end
if OR.spin ~= 0 then
e.part.AssemblyAngularVelocity = Vector3.new(OR.spin, OR.spin * 0.7, 0)
end
if OR.barAuto and os.clock() > OR.barAt then OR.barAt = os.clock() + 3 OR.barT = os.clock() end
do -- v37.76 BARRAGE: every part flies to the spot under your cursor (staggered), hits it, then returns
local bt = (os.clock() - OR.barT) / 1.6 - f * 0.35
if bt > 0 and bt < 1 then
local tp = orbitMousePoint()
if tp then
local out = math.sin(bt * math.pi)
pos = pos + (tp - pos) * out
end
if not e.barCC and (e.part.Position - r.Position).Magnitude > 7 then -- solid while flying so it actually hits things
e.barCC = true
for q in pairs(e.cc) do if q.Parent then q.CanCollide = true end end
end
elseif e.barCC then
e.barCC = nil
for q in pairs(e.cc) do if q.Parent then q.CanCollide = false end end
end
end
if OR.freeze then e.fz = e.fz or e.part.Position pos = e.fz else e.fz = nil end -- parts hover where they are
if OR.rainbow then
local hh = (os.clock() * 0.35 + f) % 1
if e.hl then e.hl.FillColor = Color3.fromHSV(hh, 0.8, 1) end
if e.trail and e.trail[3] then e.trail[3].Color = ColorSequence.new(Color3.fromHSV(hh, 0.8, 1), Color3.fromHSV((hh + 0.3) % 1, 0.8, 1)) end
end
e.align.Position = pos
if e.tgt and (e.part.Position - e.tgt).Magnitude > lagLim then e.lagT = (e.lagT or 0) + dt else e.lagT = 0 end
if e.lagT > 0.4 then lagging = true end
if e.lagT > 20 then e.giveUp = true end
e.tgt = pos
if (OR.trails ~= (e.trail ~= nil)) or (OR.glow ~= (e.hl ~= nil)) then setFx(e) end
end
if lagging then GhostAPI.near(3) orbitSimBoost() end
for i = #orbiting, 1, -1 do
local e = orbiting[i]
if e.giveUp then
ignoreUntil[e.part] = os.clock() + 8
release(e)
table.remove(orbiting, i)
end
end
end
local orbitToggle = addToggle(destrP, "Part Orbit", function()
if hbConn then hbConn:Disconnect() end
scanAcc = 1
orbitSimBoost()
GhostAPI.link("orbit", true) -- while ghosting, the real body follows the clone so you own the parts
hbConn = RunService.Heartbeat:Connect(step)
end, function()
GhostAPI.link("orbit", false)
if hbConn then hbConn:Disconnect() hbConn = nil end
for _, e in ipairs(orbiting) do release(e) end
orbiting = {}
inOrbit = {}
countLbl.Text = "Orbiting: 0 parts"
end)
local ORBIT_MODES = {
"Flat Circle", "Sphere", "Tornado", "Double Ring", "Saturn Rings", "Helix",
"Figure 8", "Halo", "Shield Wall", "Wings", "Galaxy", "Pulse",
"DNA", "Atom", "Cube Shell", "Spiral Staircase", "Fountain", "Rose Curve",
"Lissajous Knot", "Black Hole", "Crown", "Gyroscope", "Wave Carpet", "Heart",
"Butterfly", "Clock", "Swarm", "Pendulum Wall",
}
local shapeBtn
local function refreshMode()
if shapeBtn then shapeBtn.Text = "Mode " .. OR.mode .. "/" .. #ORBIT_MODES .. ": " .. ORBIT_MODES[OR.mode] .. " (tap = next)" end
end
OR.onMode = refreshMode
shapeBtn = addAction(destrP, "Mode 1/28: Flat Circle (tap = next)", function()
OR.mode = OR.mode % #ORBIT_MODES + 1
refreshMode()
end)
addAction(destrP, "Previous Mode", function()
OR.mode = (OR.mode - 2) % #ORBIT_MODES + 1
refreshMode()
end)
addAction(destrP, "Random Mode", function()
OR.mode = math.random(1, #ORBIT_MODES)
refreshMode()
end)
addToggle(destrP, "Auto Cycle Modes (every 7s)", function() OR.auto = true OR.autoAt = 0 end, function() OR.auto = false end)
addLabel(destrP, "28 orbit modes: Flat Circle, Sphere, Tornado, Double Ring, Saturn Rings, Helix, Figure 8, Halo, Shield Wall, Wings, Galaxy, Pulse, DNA, Atom, Cube Shell, Spiral Staircase, Fountain, Rose Curve, Lissajous Knot, Black Hole, Crown, Gyroscope, Wave Carpet, Heart, Butterfly, Clock, Swarm, Pendulum Wall. Distance, Speed, Height, Tilt and Wobble work in every mode.")
addStepper(destrP, "Orbit Distance", 5, 150, 5, OR.dist, function(v) OR.dist = v end)
addStepper(destrP, "Orbit Speed", 0.5, 20, 0.5, OR.speed, function(v) OR.speed = v end)
addStepper(destrP, "Orbit Height", -20, 40, 2, OR.height, function(v) OR.height = v end)
addStepper(destrP, "Grab Range", 20, 600, 20, OR.range, function(v) OR.range = v end)
addStepper(destrP, "Max Parts", 10, 400, 10, OR.max, function(v) OR.max = v end)
addStepper(destrP, "Orbit Tilt (deg)", -90, 90, 15, OR.tilt, function(v) OR.tilt = v end)
addStepper(destrP, "Orbit Wobble", 0, 10, 1, OR.wobble, function(v) OR.wobble = v end)
addToggle(destrP, "Orbit Boomerang (parts fly out and back)", function() OR.boom = true end, function() OR.boom = false end)
addAction(destrP, "Orbit Boomerang Burst (one throw, then back)", function() OR.burstT = os.clock() end)
addStepper(destrP, "Orbit Boomerang Reach", 5, 60, 5, OR.boomDist, function(v) OR.boomDist = v end)
addStepper(destrP, "Orbit Boomerang Speed", 0.4, 2, 0.1, OR.boomSpeed, function(v) OR.boomSpeed = v end)
local ORBOOM_MODES = { "Curve Swing", "Straight Snap", "Spiral In", "Zigzag Dash", "Bounce Slingshot" }
local boomModeBtn
boomModeBtn = addAction(destrP, "Boomerang Return Mode 1/5: " .. ORBOOM_MODES[OR.boomMode] .. " (tap = next)", function()
OR.boomMode = OR.boomMode % #ORBOOM_MODES + 1
boomModeBtn.Text = "Boomerang Return Mode " .. OR.boomMode .. "/5: " .. ORBOOM_MODES[OR.boomMode] .. " (tap = next)"
if MOB.toast then MOB.toast("Boomerang return: " .. ORBOOM_MODES[OR.boomMode], ACCENT) end
end)
addLabel(destrP, "Return modes: Curve Swing (classic arc), Straight Snap (drifts out, snaps back instantly), Spiral In (corkscrews back), Zigzag Dash (sharp left/right dashes), Bounce Slingshot (pulls back, then bounces out and in twice).")
addHeader(destrP, "PART ORBIT OP EXTRAS")
addAction(destrP, "Orbit BARRAGE (all parts slam your cursor spot, then return)", function() OR.barT = os.clock() sfx("boom") end)
addToggle(destrP, "Orbit Auto Barrage (every 3s)", function() OR.barAuto = true OR.barAt = 0 end, function() OR.barAuto = false end)
addToggle(destrP, "Orbit Around Mouse (ring follows your cursor)", function() OR.mouseC = true end, function() OR.mouseC = false end)
addToggle(destrP, "Orbit Overdrive (speed pulses x1 to x4)", function() OR.overdrive = true end, function() OR.overdrive = false end)
addToggle(destrP, "Orbit Breathing (ring grows and shrinks)", function() OR.breathe = true end, function() OR.breathe = false end)
addToggle(destrP, "Orbit Rainbow (trails + glow cycle colours)", function() OR.rainbow = true end, function() OR.rainbow = false end)
addToggle(destrP, "Orbit Freeze (parts hover in place, build walls)", function() OR.freeze = true end, function() OR.freeze = false end)
addToggle(destrP, "Orbit Turbo Magnet (grabs 3x faster, 2x range)", function() OR.turbo = true end, function() OR.turbo = false end)
addLabel(destrP, "Tips: Max Parts now goes to 400 and Grab Range to 600. Barrage follows your cursor while the parts are flying, so you can steer it. Around Mouse + Boomerang + Rainbow looks great. Freeze keeps parts where they are; turn it off to resume the orbit.")
addLabel(destrP, "Boomerang orbit: parts swing out past the ring and curve back. Any boomerang part that stays more than 25 studs from you for 2 seconds is released, so keep Orbit Distance + Reach reasonable and Speed at 0.5 or more.")
addStepper(destrP, "Part Spin", 0, 20, 2, OR.spin, function(v) OR.spin = v end)
addToggle(destrP, "Reverse Direction", function() OR.dir = -1 end, function() OR.dir = 1 end)
addToggle(destrP, "Orbit Trails (color streaks)", function() OR.trails = true end, function() OR.trails = false end)
addToggle(destrP, "Orbit Glow (outline parts)", function() OR.glow = true end, function() OR.glow = false end)
addToggle(destrP, "Lead Movement (shape leans into your motion)", function() OR.follow = true end, function() OR.follow = false end)
local OPRESETS = {
{ "Calm Halo", 8, 15, 1.5, 0, 1 },
{ "Storm", 3, 35, 6, 0, 3 },
{ "Galaxy Show", 11, 60, 2, 20, 2 },
{ "Love", 24, 25, 2, 0, 0 },
}
local opIdx = 0
local opBtn
opBtn = addAction(destrP, "Orbit Preset: tap to change", function()
opIdx = opIdx % #OPRESETS + 1
local p = OPRESETS[opIdx]
OR.mode, OR.dist, OR.speed, OR.tilt, OR.wobble = p[2], p[3], p[4], p[5], p[6]
refreshMode()
opBtn.Text = "Orbit Preset: " .. p[1] .. " (tap to change)"
end)
addHeader(destrP, "LAUNCH PART")
local launchLbl = addLabel(destrP, "Launch: OFF")
addLabel(destrP, "Use the Click Launches button to pick what a click throws: one Orbit Part, ALL Loose Parts, or ALL Loose Models (every unanchored part of each model near you). Orbit mode also turns on Part Orbit, so parts start circling you. Click (PC) or tap the world (mobile) and the closest orbiting part winds up and flies to that spot, with a trail. Dragging the screen to look around will NOT launch.")
local TweenService = game:GetService("TweenService")
local LA = { speed = 140, count = 1, windup = 0.22 }
local launches = {}
local launchBegan, launchEnded
local touches = {}
local function setLaunchText()
if launchBegan then
launchLbl.Text = "Launch: ON - click/tap to throw (" .. #orbiting .. " in orbit, " .. #launches .. " flying)"
else
launchLbl.Text = "Launch: OFF"
end
end
local function aimPoint(screenPos)
local cam = workspace.CurrentCamera
local ray = cam:ScreenPointToRay(screenPos.X, screenPos.Y)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local ex = { activeChar(), player.Character }
for _, e in ipairs(orbiting) do table.insert(ex, e.part) end
for _, l in ipairs(launches) do table.insert(ex, l) end
rp.FilterDescendantsInstances = ex
local res = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
if res then return res.Position end
return ray.Origin + ray.Direction * 300
end
local function fxBall(pos, size0, size1, trans0, dur, color)
local b = Instance.new("Part")
b.Shape = Enum.PartType.Block
b.Anchored = true
b.CanCollide = false
b.CanQuery = false
b.CanTouch = false
b.Material = Enum.Material.Neon
b.Color = color or ACCENT
b.Transparency = trans0
b.Size = Vector3.new(size0, size0, size0)
b.Position = pos
b.Parent = workspace
TweenService:Create(b, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = Vector3.new(size1, size1, size1),
Transparency = 1,
}):Play()
Debris:AddItem(b, dur + 0.1)
return b
end
local function makeTrail(part)
local s = math.clamp(part.Size.Magnitude / 3, 0.5, 3)
local a0 = Instance.new("Attachment")
a0.Position = Vector3.new(0, s, 0)
a0.Parent = part
local a1 = Instance.new("Attachment")
a1.Position = Vector3.new(0, -s, 0)
a1.Parent = part
local tr = Instance.new("Trail")
tr.Attachment0 = a0
tr.Attachment1 = a1
tr.Lifetime = 0.5
tr.LightEmission = 1
tr.FaceCamera = true
tr.Color = ColorSequence.new(ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.1, 1)
tr.WidthScale = NumberSequence.new(1, 0)
tr.Parent = part
return a0, a1, tr
end
local function launchPart(e, target)
for i, v in ipairs(orbiting) do
if v == e then table.remove(orbiting, i) break end
end
local root = e.part
table.insert(launches, root)
ignoreUntil[root] = os.clock() + 999
task.spawn(function()
local away = root.Position - target
away = (away.Magnitude > 0.1) and away.Unit or Vector3.yAxis
if e.align and e.align.Parent then
e.align.Position = root.Position + away * 6 + Vector3.new(0, 3, 0)
e.align.Responsiveness = 90
end
local w0 = os.clock()
while os.clock() - w0 < LA.windup and root.Parent and not unloaded do
root.AssemblyAngularVelocity = Vector3.new(0, 40, 0)
if not e.align then root.AssemblyLinearVelocity = Vector3.new(0, 30, 0) end
RunService.Heartbeat:Wait()
end
if e.align then e.align:Destroy() end
if e.att then e.att:Destroy() end
inOrbit[root] = nil
local a0, a1, tr = makeTrail(root)
sfx("pop", 1.5)
fxBall(root.Position, 1, 7, 0.3, 0.25, WHITE)
local marker = Instance.new("Part")
marker.Shape = Enum.PartType.Block
marker.Anchored = true
marker.CanCollide = false
marker.CanQuery = false
marker.CanTouch = false
marker.Material = Enum.Material.Neon
marker.Color = Color3.fromRGB(255, 60, 60)
marker.Transparency = 0.4
marker.Size = Vector3.new(5, 5, 5)
marker.Position = target
marker.Parent = workspace
TweenService:Create(marker, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {
Size = Vector3.new(1.5, 1.5, 1.5),
}):Play()
local t0 = os.clock()
local reach = math.max(4, root.Size.Magnitude * 0.5 + 1)
while root.Parent and not unloaded do
local el = os.clock() - t0
local d = target - root.Position
if d.Magnitude < reach or el > 4 then break end
root.AssemblyLinearVelocity = d.Unit * LA.speed * math.clamp(0.3 + el / 0.25, 0, 1)
root.AssemblyAngularVelocity = Vector3.new(15, 25, 10)
RunService.Heartbeat:Wait()
end
marker:Destroy()
if root.Parent then
for q, v in pairs(e.cc) do
if q.Parent then q.CanCollide = v end
end
root.AssemblyLinearVelocity = root.AssemblyLinearVelocity * 0.2
end
tr.Enabled = false
Debris:AddItem(a0, 1)
Debris:AddItem(a1, 1)
Debris:AddItem(tr, 1)
ignoreUntil[root] = os.clock() + 4
for i, v in ipairs(launches) do
if v == root then table.remove(launches, i) break end
end
setLaunchText()
end)
end
local function pickPart(target)
local best, bd = nil, math.huge
for _, e in ipairs(orbiting) do
if e.part.Parent then
local d = (e.part.Position - target).Magnitude
if d < bd then best, bd = e, d end
end
end
return best
end
local MODES = { "Orbit Part", "ALL Loose Parts", "ALL Loose Models" }
LA.mode = 1
LA.allRange = 150
LA.allMax = 60
local function orbitEntry(root)
for _, e in ipairs(orbiting) do
if e.part == root then return e end
end
end
local function gatherLoose(models)
local r = getRoot()
if not r then return {} end
params.FilterDescendantsInstances = { activeChar(), player.Character }
local found = workspace:GetPartBoundsInRadius(r.Position, LA.allRange, params)
local roots, seen = {}, {}
local function addRoot(root)
if root and not seen[root] and not root.Anchored and (ignoreUntil[root] or 0) < os.clock()
and not inHumanoidModel(root) then
seen[root] = true
table.insert(roots, root)
end
end
local doneModel = {}
for _, part in ipairs(found) do
if models then
local m = part:FindFirstAncestorOfClass("Model")
local top = nil
while m do
top = m
m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
end
if top and top ~= workspace and not doneModel[top] then
doneModel[top] = true
for _, d in ipairs(top:GetDescendants()) do
if d:IsA("BasePart") then addRoot(d.AssemblyRootPart) end
end
elseif not top then
addRoot(part.AssemblyRootPart)
end
else
addRoot(part.AssemblyRootPart)
end
end
table.sort(roots, function(a, b)
return (a.Position - r.Position).Magnitude < (b.Position - r.Position).Magnitude
end)
local out = {}
for i = 1, math.min(#roots, LA.allMax) do
local root = roots[i]
local e = orbitEntry(root)
if not e then
local cc = {}
for _, q in ipairs(root:GetConnectedParts(true)) do
cc[q] = q.CanCollide
q.CanCollide = false
end
e = { part = root, cc = cc }
end
table.insert(out, e)
end
return out
end
local function launchEverything(target, models)
local list = gatherLoose(models)
if #list == 0 then
launchLbl.Text = "Launch: no loose (unanchored) " .. (models and "models" or "parts") .. " within " .. LA.allRange .. " studs"
return
end
sfx("ready", 1.4)
launchLbl.Text = "Launching " .. #list .. (models and " model parts" or " parts") .. "!"
task.spawn(function()
for i, e in ipairs(list) do
if unloaded then break end
local spread = math.clamp(#list * 0.15, 0, 12)
local jitter = Vector3.new(math.random(-100, 100) / 100 * spread, 0, math.random(-100, 100) / 100 * spread)
launchPart(e, target + jitter)
if i % 3 == 0 then task.wait(0.03) end
end
setLaunchText()
end)
end
local function fireAt(screenPos, forceAll)
local mode = LA.mode
if forceAll and mode == 1 then mode = 2 end
if mode ~= 1 then
launchEverything(aimPoint(screenPos), mode == 3)
return
end
if not orbitToggle.on then orbitToggle.set(true) end
if #orbiting == 0 then scan() end
if #orbiting == 0 then
launchLbl.Text = "Launch: no loose (unanchored) parts within Grab Range - move closer to some"
return
end
local target = aimPoint(screenPos)
sfx("ready", 1.4)
task.spawn(function()
for _ = 1, LA.count do
local e = pickPart(target)
if not e then break end
local jitter = (LA.count > 1) and Vector3.new(math.random(-30, 30) / 10, 0, math.random(-30, 30) / 10) or Vector3.zero
launchPart(e, target + jitter)
task.wait(0.07)
end
setLaunchText()
end)
end
local function disconnectLaunch()
if launchBegan then launchBegan:Disconnect() launchBegan = nil end
if launchEnded then launchEnded:Disconnect() launchEnded = nil end
touches = {}
end
addToggle(destrP, "Launch Part (click/tap)", function()
disconnectLaunch()
if LA.mode == 1 and not orbitToggle.on then orbitToggle.set(true) end
launchBegan = UIS.InputBegan:Connect(function(i, gp)
if gp then return end
if i.UserInputType == Enum.UserInputType.MouseButton1 then
fireAt(i.Position, false)
elseif i.UserInputType == Enum.UserInputType.Touch then
touches[i] = { pos = i.Position, t = os.clock() }
end
end)
launchEnded = UIS.InputEnded:Connect(function(i)
local d = touches[i]
if d then
touches[i] = nil
if (i.Position - d.pos).Magnitude < 14 and os.clock() - d.t < 0.4 then
fireAt(i.Position, false)
end
end
end)
setLaunchText()
end, function()
disconnectLaunch()
setLaunchText()
end)
table.insert(shutdownHooks, disconnectLaunch)
local modeBtn
modeBtn = addAction(destrP, "Click Launches: " .. MODES[LA.mode], function()
LA.mode = LA.mode % #MODES + 1
modeBtn.Text = "Click Launches: " .. MODES[LA.mode]
setLaunchText()
end)
addAction(destrP, "Launch ALL Loose Parts (screen center)", function()
local vpSize = MOB.vps()
launchEverything(aimPoint(Vector2.new(vpSize.X / 2, vpSize.Y / 2)), false)
end)
addAction(destrP, "Launch ALL Loose Models (screen center)", function()
local vpSize = MOB.vps()
launchEverything(aimPoint(Vector2.new(vpSize.X / 2, vpSize.Y / 2)), true)
end)
addStepper(destrP, "Launch-All Range", 20, 500, 20, LA.allRange, function(v) LA.allRange = v end)
addStepper(destrP, "Launch-All Max Parts", 10, 200, 10, LA.allMax, function(v) LA.allMax = v end)
addStepper(destrP, "Launch Speed", 40, 400, 20, LA.speed, function(v) LA.speed = v end)
addStepper(destrP, "Parts Per Click", 1, 10, 1, LA.count, function(v) LA.count = v end)
addStepper(destrP, "Wind-up Time", 0, 1, 0.1, LA.windup, function(v) LA.windup = v end)
end
local deleted = {}
local owned, ownedOrder = {}, {}
local function aim()
mouse.TargetFilter = activeChar()
return mouse.Hit.Position, mouse.Target
end
local function boom(pos, radius)
radius = radius or 8
sfx("boom", math.clamp(12 / radius, 0.6, 1.5))
local e = Instance.new("Explosion")
e.Position = pos
e.BlastRadius = radius
e.BlastPressure = 0
e.DestroyJointRadiusPercent = 0
e.ExplosionType = Enum.ExplosionType.NoCraters
e.Parent = workspace
for i = 1, 2 do
local sw = Instance.new("Part")
sw.Anchored, sw.CanCollide, sw.CanQuery, sw.CanTouch, sw.CastShadow = true, false, false, false, false
sw.Material = Enum.Material.Neon
sw.Color = (i == 1) and ACCENT or Color3.new(1, 1, 1)
sw.Transparency = (i == 1) and 0.35 or 0.1
sw.Size = Vector3.one
sw.CFrame = CFrame.new(pos)
sw.Parent = workspace
local k = (i == 1) and 2.4 or 1.1
MOB.TS:Create(sw, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
Size = Vector3.one * radius * k,
Transparency = 1,
Orientation = Vector3.new(45 * i, 90 * i, 45),
}):Play()
if i == 2 then
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness = ACCENT, radius * 3, 6
l.Parent = sw
MOB.TS:Create(l, TweenInfo.new(0.5), { Brightness = 0 }):Play()
end
Debris:AddItem(sw, 0.6)
end
MOB.pixels(pos, Vector3.yAxis, math.clamp(math.floor(radius * 2.5), 10, 36), ACCENT, radius * 3.2, 0.85)
end
local function beam(a, b, color, thick, life)
local d = (b - a).Magnitude
if d < 0.1 then return end
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
p.Material = Enum.Material.Neon
p.Color = color
p.Size = Vector3.new(thick, thick, d)
p.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
p.Parent = workspace
Debris:AddItem(p, life or 0.15)
end
local TOOLS = {}
local TOOL_ORDER = {
"TP Tool", "Blink", "Dash", "Grapple Hook", "Jetpack", "Speed Coil", "Gravity Coil",
"Rocket Launcher", "Lightning Staff", "Fire Wand", "Sky Platform", "Block Placer",
"Launch Pad", "Ice Wall", "Delete Tool", "Cloak", "Zoom Scope", "Recall",
"Flashlight", "Glow Stick", "Confetti Cannon", "Firework", "Bubble Shield", "Rainbow Bridge", "Meteor",
}
TOOLS["TP Tool"] = function(tool)
tool.Activated:Connect(function()
local p = aim()
local r = getRoot()
if r then r.CFrame = CFrame.new(p + Vector3.new(0, 3, 0)) end
end)
end
TOOLS["Blink"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if r then r.CFrame += r.CFrame.LookVector * 40 end
end)
end
TOOLS["Dash"] = function(tool)
local cd = false
tool.Activated:Connect(function()
local r = getRoot()
if not r or cd then return end
cd = true
r.AssemblyLinearVelocity = r.CFrame.LookVector * 130 + Vector3.new(0, 20, 0)
task.delay(0.8, function() cd = false end)
end)
end
TOOLS["Grapple Hook"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local target = aim()
if (target - r.Position).Magnitude > 300 then return end
task.spawn(function()
local t0 = os.clock()
while os.clock() - t0 < 1.2 do
local root = getRoot()
if not root then break end
local diff = target - root.Position
if diff.Magnitude < 6 then break end
root.AssemblyLinearVelocity = diff.Unit * 120
beam(root.Position, target, Color3.fromRGB(200, 200, 200), 0.2, 0.05)
task.wait()
end
end)
end)
end
TOOLS["Jetpack"] = function(tool)
local conn, fire
local function stop()
if conn then conn:Disconnect() conn = nil end
if fire then fire:Destroy() fire = nil end
end
tool.Activated:Connect(function()
stop()
local r = getRoot()
if not r then return end
fire = MOB.fireEmitter(r, 0.8)
conn = RunService.Heartbeat:Connect(function()
local root = getRoot()
if root then
local v = root.AssemblyLinearVelocity
root.AssemblyLinearVelocity = Vector3.new(v.X, 70, v.Z)
end
end)
end)
tool.Deactivated:Connect(stop)
tool.Unequipped:Connect(stop)
end
TOOLS["Speed Coil"] = function(tool)
tool.Equipped:Connect(function()
local h = getHum()
if h then h.WalkSpeed = math.max(S.walk, 16) * 2 end
end)
tool.Unequipped:Connect(applyStats)
end
TOOLS["Gravity Coil"] = function(tool)
tool.Equipped:Connect(function() workspace.Gravity = G.grav * 0.3 end)
tool.Unequipped:Connect(function() workspace.Gravity = G.grav end)
end
TOOLS["Rocket Launcher"] = function(tool)
local cd = false
tool.Activated:Connect(function()
local r = getRoot()
if not r or cd then return end
cd = true
task.delay(0.6, function() cd = false end)
local p = aim()
beam(r.Position, p, Color3.fromRGB(255, 80, 40), 0.5, 0.2)
boom(p, 10)
local d = (r.Position - p).Magnitude
if d < 18 then
r.AssemblyLinearVelocity += (r.Position - p).Unit * (130 * (1 - d / 18) + 30)
end
end)
end
TOOLS["Lightning Staff"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local target = aim()
local from = r.Position + Vector3.new(0, 2, 0)
local prev = from
local segs = 8
for i = 1, segs do
local pt = from:Lerp(target, i / segs)
if i < segs then
pt += Vector3.new(math.random(-3, 3), math.random(-3, 3), math.random(-3, 3))
end
beam(prev, pt, Color3.fromRGB(150, 220, 255), 0.5, 0.2)
prev = pt
end
boom(target, 5)
end)
end
TOOLS["Fire Wand"] = function(tool)
tool.Activated:Connect(function()
local p = aim()
local part = Instance.new("Part")
part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
part.Transparency = 1
part.Size = Vector3.new(2, 2, 2)
part.Position = p
part.Parent = workspace
local f = MOB.fireEmitter(part, 1.6)
Debris:AddItem(part, 6)
end)
end
TOOLS["Sky Platform"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local p = Instance.new("Part")
p.Anchored = true
p.Material = Enum.Material.Neon
p.Color = Color3.fromRGB(80, 200, 255)
p.Size = Vector3.new(14, 1, 14)
p.Position = r.Position - Vector3.new(0, 3.5, 0)
p.Parent = workspace
Debris:AddItem(p, 12)
end)
end
TOOLS["Block Placer"] = function(tool)
tool.Activated:Connect(function()
local p = aim()
local b = Instance.new("Part")
b.Anchored = true
b.Size = Vector3.new(4, 4, 4)
b.Material = Enum.Material.Neon
b.Color = Color3.fromHSV(math.random(), 0.9, 1)
b.Position = Vector3.new(math.floor(p.X / 4 + 0.5) * 4, math.floor(p.Y / 4 + 0.5) * 4 + 2, math.floor(p.Z / 4 + 0.5) * 4)
b.Parent = workspace
end)
end
TOOLS["Launch Pad"] = function(tool)
tool.Activated:Connect(function()
local p = aim()
local pad = Instance.new("Part")
pad.Name = "HH_LaunchPad"
pad.Anchored = true
pad.Size = Vector3.new(8, 1, 8)
pad.Material = Enum.Material.Neon
pad.Color = Color3.fromRGB(0, 255, 120)
pad.Position = p + Vector3.new(0, 0.5, 0)
pad.Parent = workspace
local cd = false
pad.Touched:Connect(function(hit)
local ch = activeChar()
local r = getRoot()
if cd or not r or not ch or not hit:IsDescendantOf(ch) then return end
cd = true
r.AssemblyLinearVelocity = Vector3.new(0, 130, 0)
task.delay(0.5, function() cd = false end)
end)
Debris:AddItem(pad, 40)
end)
end
TOOLS["Ice Wall"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local p = aim()
local face = Vector3.new(r.Position.X, p.Y, r.Position.Z)
if (face - p).Magnitude < 0.5 then face = p + Vector3.new(0, 0, 1) end
local w = Instance.new("Part")
w.Name = "HH_IceWall"
w.Anchored = true
w.Material = Enum.Material.Ice
w.Color = Color3.fromRGB(170, 220, 255)
w.Transparency = 0.3
w.Size = Vector3.new(16, 10, 2)
w.CFrame = CFrame.lookAt(p, face) * CFrame.new(0, 5, 0)
w.Parent = workspace
Debris:AddItem(w, 10)
end)
end
TOOLS["Delete Tool"] = function(tool)
tool.Activated:Connect(function()
local _, tgt = aim()
if tgt and tgt:IsA("BasePart") and not tgt:IsA("Terrain") and not isCharPart(tgt) then
table.insert(deleted, { tgt, tgt.Transparency, tgt.CanCollide })
tgt.Transparency = 1
tgt.CanCollide = false
end
end)
end
TOOLS["Cloak"] = function(tool)
tool.Equipped:Connect(function() setGhost(0.9) end)
tool.Unequipped:Connect(function() setGhost(0) end)
end
TOOLS["Zoom Scope"] = function(tool)
local old = 70
tool.Equipped:Connect(function()
old = workspace.CurrentCamera.FieldOfView
workspace.CurrentCamera.FieldOfView = 20
end)
tool.Unequipped:Connect(function() workspace.CurrentCamera.FieldOfView = old end)
end
TOOLS["Recall"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if r and savedPos then r.CFrame = savedPos end
end)
end
TOOLS["Flashlight"] = function(tool)
local lamp
tool.Equipped:Connect(function()
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if not head then return end
lamp = Instance.new("SpotLight")
lamp.Face = Enum.NormalId.Front
lamp.Range, lamp.Angle, lamp.Brightness, lamp.Shadows = 70, 60, 4, false
lamp.Parent = head
end)
tool.Unequipped:Connect(function()
if lamp then lamp:Destroy() lamp = nil end
end)
end
TOOLS["Glow Stick"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local p = Instance.new("Part")
p.Size = Vector3.new(0.3, 0.3, 2)
p.Material = Enum.Material.Neon
p.Color = Color3.fromHSV(math.random(), 0.9, 1)
p.CFrame = r.CFrame * CFrame.new(0, 1, -3)
p.CanCollide = true
p.Parent = workspace
p.AssemblyLinearVelocity = r.CFrame.LookVector * 40 + Vector3.new(0, 25, 0)
local l = Instance.new("PointLight")
l.Range, l.Brightness, l.Color = 22, 3, p.Color
l.Parent = p
Debris:AddItem(p, 30)
end)
end
TOOLS["Confetti Cannon"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
p.CFrame = r.CFrame * CFrame.new(0, 1.5, -3)
p.Parent = workspace
local pe = MOB.pe()
pe.Rate = 0
pe.Lifetime = NumberRange.new(2, 3.5)
pe.Speed = NumberRange.new(30, 55)
pe.Size = NumberSequence.new(0.5)
pe.Acceleration = Vector3.new(0, -30, 0)
pe.SpreadAngle = Vector2.new(35, 35)
pe.RotSpeed = NumberRange.new(-300, 300)
pe.EmissionDirection = Enum.NormalId.Front
pe.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 60)),
ColorSequenceKeypoint.new(0.66, Color3.fromRGB(70, 220, 130)), ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 150, 255)),
})
pe.Parent = p
pe:Emit(80)
Debris:AddItem(p, 4)
end)
end
TOOLS["Firework"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local p = Instance.new("Part")
p.Shape = Enum.PartType.Block
p.Size = Vector3.new(1, 1, 1)
p.Material = Enum.Material.Neon
p.Color = Color3.fromHSV(math.random(), 0.8, 1)
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
p.Position = r.Position + Vector3.new(0, 3, 0)
p.Parent = workspace
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 0.4, 0), Vector3.new(0, -0.4, 0)
a0.Parent, a1.Parent = p, p
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.6
tr.LightEmission = 1
tr.Color = ColorSequence.new(p.Color)
tr.Parent = p
task.spawn(function()
local t0 = os.clock()
local start = p.Position
while os.clock() - t0 < 1.1 and p.Parent do
p.Position = start + Vector3.new(0, (os.clock() - t0) * 60, 0)
task.wait()
end
if not p.Parent then return end
local pe = MOB.pe()
pe.Rate = 0
pe.Lifetime = NumberRange.new(0.8, 1.4)
pe.Speed = NumberRange.new(25, 45)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
pe.LightEmission = 1
pe.Color = ColorSequence.new(p.Color, Color3.fromHSV(math.random(), 0.8, 1))
pe.SpreadAngle = Vector2.new(180, 180)
pe.Acceleration = Vector3.new(0, -12, 0)
pe.Parent = p
p.Transparency = 1
tr:Destroy()
pe:Emit(120)
Debris:AddItem(p, 2)
end)
end)
end
TOOLS["Bubble Shield"] = function(tool)
local cd = false
tool.Activated:Connect(function()
local r = getRoot()
if not r or cd then return end
cd = true
local s = Instance.new("Part")
s.Shape = Enum.PartType.Block
s.Size = Vector3.new(9, 9, 9)
s.Material = Enum.Material.ForceField
s.Color = Color3.fromRGB(100, 190, 255)
s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch, s.CastShadow = true, false, false, false, false
s.Parent = workspace
local t0 = os.clock()
local conn
conn = RunService.Heartbeat:Connect(function()
local root = getRoot()
if not root or os.clock() - t0 > 6 then
conn:Disconnect()
s:Destroy()
cd = false
return
end
s.CFrame = CFrame.new(root.Position)
end)
end)
end
TOOLS["Rainbow Bridge"] = function(tool)
tool.Activated:Connect(function()
local r = getRoot()
if not r then return end
local base = r.Position - Vector3.new(0, 3.5, 0)
local dir = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
if dir.Magnitude < 0.05 then return end
dir = dir.Unit
task.spawn(function()
for i = 1, 16 do
local p = Instance.new("Part")
p.Anchored = true
p.Size = Vector3.new(6, 1, 3)
p.Material = Enum.Material.Neon
p.Color = Color3.fromHSV(i / 16, 0.9, 1)
p.CFrame = CFrame.lookAt(base + dir * (i * 3), base + dir * (i * 3 + 1))
p.Parent = workspace
Debris:AddItem(p, 12)
task.wait(0.03)
end
end)
end)
end
TOOLS["Meteor"] = function(tool)
tool.Activated:Connect(function()
local target = aim()
local m = Instance.new("Part")
m.Shape = Enum.PartType.Block
m.Size = Vector3.new(6, 6, 6)
m.Material = Enum.Material.Neon
m.Color = Color3.fromRGB(255, 120, 30)
m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch = true, false, false, false
m.Position = target + Vector3.new(0, 140, 0)
m.Parent = workspace
local f = MOB.fireEmitter(m, 1.8)
task.spawn(function()
local t0 = os.clock()
local startPos = m.Position
while os.clock() - t0 < 1.2 and m.Parent do
local k = (os.clock() - t0) / 1.2
m.Position = startPos:Lerp(target, k * k)
task.wait()
end
if m.Parent then
boom(target, 14)
beam(target, target + Vector3.new(0, 30, 0), Color3.fromRGB(255, 180, 60), 3, 0.25)
m:Destroy()
end
end)
end)
end
local function giveTool(name)
local bp = player:FindFirstChildOfClass("Backpack")
if not bp or not TOOLS[name] then return end
if bp:FindFirstChild(name) or (player.Character and player.Character:FindFirstChild(name)) then return end
local tool = Instance.new("Tool")
tool.Name = name
tool.ToolTip = name
tool.RequiresHandle = false
tool.CanBeDropped = false
TOOLS[name](tool)
tool.Activated:Connect(function() sfx("blip", 0.8 + math.random() * 0.5) end)
tool.Parent = bp
if not owned[name] then
owned[name] = true
table.insert(ownedOrder, name)
end
end
addHeader(toolsP, "TAP TO ADD TO BACKPACK")
for _, name in ipairs(TOOL_ORDER) do
addAction(toolsP, "+ " .. name, function() giveTool(name) end)
end
addHeader(toolsP, "MANAGE")
addAction(toolsP, "Give ALL Tools", function()
for _, n in ipairs(TOOL_ORDER) do giveTool(n) end
end)
addAction(toolsP, "Clear Tools", function()
local bp = player:FindFirstChildOfClass("Backpack")
for _, n in ipairs(ownedOrder) do
if bp and bp:FindFirstChild(n) then bp[n]:Destroy() end
if player.Character and player.Character:FindFirstChild(n) then player.Character[n]:Destroy() end
end
owned, ownedOrder = {}, {}
workspace.Gravity = G.grav
applyStats()
setGhost(0)
end)
addAction(toolsP, "Undo Deletes", function()
for _, d in ipairs(deleted) do
if d[1] and d[1].Parent then
d[1].Transparency = d[2]
d[1].CanCollide = d[3]
end
end
deleted = {}
end)
do
local function ensure(class, name)
local o = Lighting:FindFirstChild(name)
if not o then
o = Instance.new(class)
o.Name = name
o.Enabled = false
o.Parent = Lighting
end
return o
end
local bloom = ensure("BloomEffect", "HH_Bloom")
local rays = ensure("SunRaysEffect", "HH_Rays")
local grade = ensure("ColorCorrectionEffect", "HH_Grade")
local dof = ensure("DepthOfFieldEffect", "HH_DOF")
local atm, atmMade, atmOrig
local function getAtm()
if atm and atm.Parent then return atm end
atm = Lighting:FindFirstChildOfClass("Atmosphere")
if atm then
atmMade = false
atmOrig = { Density = atm.Density, Offset = atm.Offset, Color = atm.Color, Decay = atm.Decay, Glare = atm.Glare, Haze = atm.Haze }
else
atm = Instance.new("Atmosphere")
atm.Name = "HH_Atmosphere"
atm.Parent = Lighting
atmMade = true
end
return atm
end
local origLight = {
ExposureCompensation = Lighting.ExposureCompensation,
EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
ClockTime = Lighting.ClockTime,
}
origLight.Brightness = Lighting.Brightness
origLight.ShadowSoftness = Lighting.ShadowSoftness
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local PRESETS = {
Cinematic = {
bloom = { Intensity = 0.5, Size = 30, Threshold = 0.9 },
rays = { Intensity = 0.12, Spread = 0.7 },
grade = { Brightness = 0, Contrast = 0.2, Saturation = 0.1, TintColor = C(255, 240, 225) },
dof = { FarIntensity = 0.2, FocusDistance = 70, InFocusRadius = 45, NearIntensity = 0 },
atm = { Density = 0.3, Offset = 0.1, Color = C(199, 170, 140), Decay = C(106, 90, 70), Glare = 0.2, Haze = 1.2 },
light = { ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Vibrant = {
bloom = { Intensity = 0.8, Size = 24, Threshold = 0.8 },
rays = { Intensity = 0.2, Spread = 0.8 },
grade = { Brightness = 0, Contrast = 0.15, Saturation = 0.5, TintColor = C(255, 255, 255) },
atm = { Density = 0.25, Offset = 0, Color = C(190, 215, 255), Decay = C(120, 140, 190), Glare = 0.1, Haze = 0.8 },
light = { ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Realistic = {
bloom = { Intensity = 0.3, Size = 20, Threshold = 1.1 },
rays = { Intensity = 0.08, Spread = 0.6 },
grade = { Brightness = 0, Contrast = 0.1, Saturation = 0.05, TintColor = C(255, 250, 242) },
dof = { FarIntensity = 0.1, FocusDistance = 100, InFocusRadius = 80, NearIntensity = 0 },
atm = { Density = 0.35, Offset = 0.15, Color = C(190, 200, 215), Decay = C(110, 115, 125), Glare = 0.15, Haze = 1.5 },
light = { ExposureCompensation = 0, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Sunset = {
bloom = { Intensity = 0.7, Size = 30, Threshold = 0.85 },
rays = { Intensity = 0.3, Spread = 0.9 },
grade = { Brightness = 0, Contrast = 0.2, Saturation = 0.25, TintColor = C(255, 200, 160) },
atm = { Density = 0.4, Offset = 0.25, Color = C(255, 180, 120), Decay = C(180, 100, 70), Glare = 0.6, Haze = 2 },
light = { ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 17.7 },
},
Dreamy = {
bloom = { Intensity = 1.4, Size = 40, Threshold = 0.6 },
rays = { Intensity = 0.1, Spread = 1 },
grade = { Brightness = 0.03, Contrast = -0.05, Saturation = 0.3, TintColor = C(255, 225, 245) },
dof = { FarIntensity = 0.4, FocusDistance = 30, InFocusRadius = 20, NearIntensity = 0.1 },
atm = { Density = 0.45, Offset = 0.2, Color = C(240, 210, 255), Decay = C(180, 150, 210), Glare = 0.3, Haze = 2.2 },
light = { ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
NeonNight = {
bloom = { Intensity = 1.5, Size = 42, Threshold = 0.65 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = -0.03, Contrast = 0.3, Saturation = 0.7, TintColor = C(225, 200, 255) },
atm = { Density = 0.4, Offset = 0.1, Color = C(90, 60, 160), Decay = C(40, 20, 90), Glare = 0, Haze = 1.6 },
light = { ExposureCompensation = 0.4, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 0 },
},
Noir = {
bloom = { Intensity = 0.3, Size = 20, Threshold = 1 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = -0.02, Contrast = 0.35, Saturation = -1, TintColor = C(255, 255, 255) },
atm = { Density = 0.3, Offset = 0, Color = C(170, 170, 170), Decay = C(90, 90, 90), Glare = 0, Haze = 1 },
light = { ExposureCompensation = 0, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Vintage = {
bloom = { Intensity = 0.5, Size = 26, Threshold = 0.9 },
rays = { Intensity = 0.1, Spread = 0.6 },
grade = { Brightness = 0.02, Contrast = 0.1, Saturation = -0.3, TintColor = C(255, 225, 185) },
atm = { Density = 0.35, Offset = 0.2, Color = C(220, 190, 150), Decay = C(150, 120, 90), Glare = 0.1, Haze = 1.4 },
light = { ExposureCompensation = 0.1, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Arctic = {
bloom = { Intensity = 0.6, Size = 30, Threshold = 0.85 },
rays = { Intensity = 0.15, Spread = 0.8 },
grade = { Brightness = 0.02, Contrast = 0.15, Saturation = -0.05, TintColor = C(200, 230, 255) },
atm = { Density = 0.45, Offset = 0.1, Color = C(210, 235, 255), Decay = C(150, 190, 230), Glare = 0.2, Haze = 2 },
light = { ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
Toxic = {
bloom = { Intensity = 0.9, Size = 30, Threshold = 0.8 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = 0, Contrast = 0.25, Saturation = 0.3, TintColor = C(190, 255, 170) },
atm = { Density = 0.5, Offset = 0.2, Color = C(120, 200, 80), Decay = C(40, 90, 30), Glare = 0, Haze = 2.2 },
light = { ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
},
GoldenHour = {
bloom = { Intensity = 0.9, Size = 34, Threshold = 0.8 },
rays = { Intensity = 0.35, Spread = 0.95 },
grade = { Brightness = 0.01, Contrast = 0.18, Saturation = 0.3, TintColor = C(255, 215, 150) },
atm = { Density = 0.4, Offset = 0.3, Color = C(255, 200, 130), Decay = C(200, 120, 60), Glare = 0.7, Haze = 2 },
light = { ExposureCompensation = 0.25, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 17 },
},
Cyberpunk = {
bloom = { Intensity = 1.8, Size = 46, Threshold = 0.6 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = -0.04, Contrast = 0.35, Saturation = 0.9, TintColor = C(255, 190, 255) },
atm = { Density = 0.45, Offset = 0.1, Color = C(255, 70, 200), Decay = C(40, 10, 90), Glare = 0, Haze = 2.2 },
light = { ExposureCompensation = 0.4, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 22 },
},
Horror = {
bloom = { Intensity = 0.4, Size = 24, Threshold = 1 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = -0.1, Contrast = 0.4, Saturation = -0.55, TintColor = C(210, 235, 210) },
dof = { FarIntensity = 0.5, FocusDistance = 25, InFocusRadius = 15, NearIntensity = 0.2 },
atm = { Density = 0.6, Offset = 0, Color = C(60, 70, 60), Decay = C(20, 25, 20), Glare = 0, Haze = 3 },
light = { ExposureCompensation = -0.3, EnvironmentDiffuseScale = 0.6, EnvironmentSpecularScale = 0.6, ClockTime = 23 },
},
AnimePop = {
bloom = { Intensity = 1.0, Size = 28, Threshold = 0.75 },
rays = { Intensity = 0.25, Spread = 0.9 },
grade = { Brightness = 0.03, Contrast = 0.1, Saturation = 0.8, TintColor = C(255, 245, 250) },
atm = { Density = 0.2, Offset = 0, Color = C(200, 225, 255), Decay = C(150, 170, 230), Glare = 0.3, Haze = 0.6 },
light = { ExposureCompensation = 0.4, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 14 },
},
Desert = {
bloom = { Intensity = 0.7, Size = 30, Threshold = 0.85 },
rays = { Intensity = 0.3, Spread = 0.9 },
grade = { Brightness = 0.03, Contrast = 0.2, Saturation = 0.1, TintColor = C(255, 225, 175) },
dof = { FarIntensity = 0.25, FocusDistance = 80, InFocusRadius = 60, NearIntensity = 0 },
atm = { Density = 0.38, Offset = 0.2, Color = C(235, 200, 150), Decay = C(200, 150, 100), Glare = 0.5, Haze = 2.4 },
light = { ExposureCompensation = 0.35, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 13 },
},
Underwater = {
bloom = { Intensity = 0.8, Size = 34, Threshold = 0.8 },
rays = { Intensity = 0.35, Spread = 1 },
grade = { Brightness = -0.02, Contrast = 0.1, Saturation = 0.2, TintColor = C(150, 220, 255) },
dof = { FarIntensity = 0.55, FocusDistance = 35, InFocusRadius = 25, NearIntensity = 0.1 },
atm = { Density = 0.6, Offset = 0.1, Color = C(60, 150, 200), Decay = C(20, 70, 120), Glare = 0, Haze = 3 },
light = { ExposureCompensation = 0.1, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 13 },
},
Moonlight = {
bloom = { Intensity = 0.6, Size = 28, Threshold = 0.8 },
rays = { Intensity = 0, Spread = 0.5 },
grade = { Brightness = -0.02, Contrast = 0.25, Saturation = -0.1, TintColor = C(170, 200, 255) },
atm = { Density = 0.35, Offset = 0.1, Color = C(70, 90, 140), Decay = C(30, 40, 70), Glare = 0, Haze = 1.2 },
light = { ExposureCompensation = 0.5, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ClockTime = 0 },
},
}
local function setProps(o, t)
for k, v in pairs(t) do o[k] = v end
end
local st = {}
MOB.fx = (function()
local fx = {}
fx.FADE = TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
function fx.grab(o, t)
local r = {}
for k in pairs(t) do r[k] = o[k] end
return r
end
local gui2 = Instance.new("ScreenGui")
gui2.Name = "HH_ShaderFx"
gui2.IgnoreGuiInset = true
gui2.ResetOnSpawn = false
gui2.DisplayOrder = 1
gui2.Parent = MOB.guiRoot()
fx.gui = gui2
local grads = {}
local edges = {
{ Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.28), 90 },
{ Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.28), -90 },
{ Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.2, 1), 0 },
{ Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.2, 1), 180 },
}
for _, e in ipairs(edges) do
local f = Instance.new("Frame")
f.AnchorPoint, f.Position, f.Size = e[1], e[2], e[3]
f.BackgroundColor3 = BLACK
f.BorderSizePixel = 0
f.Active = false
local g = Instance.new("UIGradient")
g.Rotation = e[4]
g.Transparency = NumberSequence.new(1)
g.Parent = f
f.Parent = gui2
table.insert(grads, g)
end
fx.VIG = { Cinematic = 0.55, Noir = 0.65, Horror = 0.85, Vintage = 0.6, Moonlight = 0.5, Cyberpunk = 0.5, NeonNight = 0.45, Underwater = 0.5 }
local val = Instance.new("NumberValue")
val.Value = 0
val.Changed:Connect(function(v)
for _, g in ipairs(grads) do
g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - v), NumberSequenceKeypoint.new(1, 1) })
end
end)
function fx.vignette(v)
MOB.TS:Create(val, fx.FADE, { Value = v }):Play()
end
return fx
end)()
table.insert(shutdownHooks, function() MOB.fx.gui:Destroy() end)
local function glossPreset(name, bl, rays, gr, atm, light, vig)
PRESETS[name] = { bloom = bl, rays = rays, grade = gr, atm = atm, light = light }
MOB.fx.VIG[name] = vig
end
-- v37.77 GLOSSY + HIGH-END PRESETS (big specular reflections, soft bloom, rich colour grade)
glossPreset("GlossyChrome", { Intensity = 0.9, Size = 30, Threshold = 0.75 }, { Intensity = 0.18, Spread = 0.8 },
{ Brightness = 0.02, Contrast = 0.25, Saturation = 0.25, TintColor = C(235, 245, 255) },
{ Density = 0.22, Offset = 0.1, Color = C(190, 210, 235), Decay = C(90, 110, 140), Glare = 0.4, Haze = 0.8 },
{ ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.4, Brightness = 2.5, ShadowSoftness = 0.3 }, 0.35)
glossPreset("WetNeon", { Intensity = 1.2, Size = 36, Threshold = 0.7 }, { Intensity = 0.15, Spread = 0.9 },
{ Brightness = 0, Contrast = 0.3, Saturation = 0.5, TintColor = C(255, 225, 255) },
{ Density = 0.35, Offset = 0.1, Color = C(120, 60, 200), Decay = C(40, 10, 90), Glare = 0.5, Haze = 1.5 },
{ ExposureCompensation = 0.1, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.8, Brightness = 2, ShadowSoftness = 0.2 }, 0.5)
glossPreset("CrystalClear", { Intensity = 0.4, Size = 22, Threshold = 0.95 }, { Intensity = 0.1, Spread = 0.6 },
{ Brightness = 0.02, Contrast = 0.15, Saturation = 0.35, TintColor = C(245, 255, 255) },
{ Density = 0.1, Offset = 0, Color = C(210, 235, 255), Decay = C(150, 190, 220), Glare = 0, Haze = 0.3 },
{ ExposureCompensation = 0.15, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2, Brightness = 3, ShadowSoftness = 0.4 }, 0.15)
glossPreset("CandyGloss", { Intensity = 1, Size = 32, Threshold = 0.75 }, { Intensity = 0.2, Spread = 0.9 },
{ Brightness = 0.02, Contrast = 0.18, Saturation = 0.7, TintColor = C(255, 230, 245) },
{ Density = 0.18, Offset = 0.1, Color = C(255, 200, 230), Decay = C(230, 140, 190), Glare = 0.3, Haze = 0.6 },
{ ExposureCompensation = 0.25, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.2, Brightness = 2.5, ShadowSoftness = 0.5 }, 0.2)
glossPreset("LuxeGold", { Intensity = 0.8, Size = 30, Threshold = 0.8 }, { Intensity = 0.25, Spread = 0.8 },
{ Brightness = 0, Contrast = 0.25, Saturation = 0.2, TintColor = C(255, 235, 200) },
{ Density = 0.28, Offset = 0.1, Color = C(230, 190, 120), Decay = C(130, 90, 40), Glare = 0.5, Haze = 1 },
{ ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.2, Brightness = 2.5, ShadowSoftness = 0.3 }, 0.45)
glossPreset("FrozenGlass", { Intensity = 0.7, Size = 28, Threshold = 0.85 }, { Intensity = 0.15, Spread = 0.7 },
{ Brightness = 0.02, Contrast = 0.2, Saturation = -0.1, TintColor = C(210, 235, 255) },
{ Density = 0.32, Offset = 0.1, Color = C(200, 225, 245), Decay = C(120, 150, 190), Glare = 0.2, Haze = 1.4 },
{ ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.6, Brightness = 2.5, ShadowSoftness = 0.3 }, 0.35)
glossPreset("SunsetGlass", { Intensity = 1.1, Size = 34, Threshold = 0.75 }, { Intensity = 0.35, Spread = 1 },
{ Brightness = 0, Contrast = 0.22, Saturation = 0.45, TintColor = C(255, 215, 190) },
{ Density = 0.3, Offset = 0.1, Color = C(255, 160, 120), Decay = C(150, 70, 60), Glare = 0.6, Haze = 1.1 },
{ ExposureCompensation = 0.2, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2, Brightness = 2.2, ShadowSoftness = 0.3, ClockTime = 17.5 }, 0.4)
glossPreset("MidnightGloss", { Intensity = 1, Size = 32, Threshold = 0.75 }, { Intensity = 0.08, Spread = 0.6 },
{ Brightness = -0.03, Contrast = 0.3, Saturation = 0.2, TintColor = C(200, 215, 255) },
{ Density = 0.3, Offset = 0.1, Color = C(40, 50, 110), Decay = C(10, 15, 40), Glare = 0.3, Haze = 1 },
{ ExposureCompensation = 0.4, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 2.4, Brightness = 1.5, ShadowSoftness = 0.2, ClockTime = 0 }, 0.5)
glossPreset("UltraVivid", { Intensity = 1.4, Size = 40, Threshold = 0.65 }, { Intensity = 0.3, Spread = 1 },
{ Brightness = 0.03, Contrast = 0.35, Saturation = 0.9, TintColor = C(255, 250, 245) },
{ Density = 0.15, Offset = 0.1, Color = C(200, 220, 255), Decay = C(120, 140, 180), Glare = 0.4, Haze = 0.6 },
{ ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1.2, EnvironmentSpecularScale = 2.2, Brightness = 3, ShadowSoftness = 0.3 }, 0.3)
glossPreset("Dreamscape", { Intensity = 1.3, Size = 44, Threshold = 0.7 }, { Intensity = 0.3, Spread = 1 },
{ Brightness = 0.04, Contrast = 0.05, Saturation = 0.4, TintColor = C(255, 235, 255) },
{ Density = 0.4, Offset = 0.2, Color = C(230, 200, 255), Decay = C(170, 130, 220), Glare = 0.6, Haze = 1.6 },
{ ExposureCompensation = 0.4, EnvironmentDiffuseScale = 1.2, EnvironmentSpecularScale = 1.8, Brightness = 2.5, ShadowSoftness = 0.8 }, 0.3)
local function applyPreset(name)
local p = PRESETS[name]
if not p then return end
local fx = MOB.fx
local a = getAtm()
bloom.Enabled, rays.Enabled, grade.Enabled = true, true, true
local oldB, oldR, oldG, oldL, oldA = fx.grab(bloom, p.bloom), fx.grab(rays, p.rays), fx.grab(grade, p.grade), fx.grab(Lighting, p.light), fx.grab(a, p.atm)
if p.dof then
local oldD = fx.grab(dof, p.dof)
dof.Enabled = true
for k, v in pairs(oldD) do dof[k] = v end
MOB.TS:Create(dof, fx.FADE, p.dof):Play()
else
dof.Enabled = false
end
setProps(bloom, p.bloom) setProps(rays, p.rays) setProps(grade, p.grade) setProps(Lighting, p.light) setProps(a, p.atm)
st.bloom(bloom.Intensity)
st.rays(rays.Intensity)
st.contrast(grade.Contrast)
st.sat(grade.Saturation)
st.exp(Lighting.ExposureCompensation)
st.fog(a.Density)
for k, v in pairs(oldB) do bloom[k] = v end
for k, v in pairs(oldR) do rays[k] = v end
for k, v in pairs(oldG) do grade[k] = v end
for k, v in pairs(oldL) do Lighting[k] = v end
for k, v in pairs(oldA) do a[k] = v end
MOB.TS:Create(bloom, fx.FADE, p.bloom):Play()
MOB.TS:Create(rays, fx.FADE, p.rays):Play()
MOB.TS:Create(grade, fx.FADE, p.grade):Play()
MOB.TS:Create(Lighting, fx.FADE, p.light):Play()
MOB.TS:Create(a, fx.FADE, p.atm):Play()
fx.vignette(fx.VIG[name] or 0.3)
end
local function shadersOff()
MOB.fx.vignette(0)
bloom.Enabled, rays.Enabled, grade.Enabled, dof.Enabled = false, false, false, false
setProps(Lighting, origLight)
if atm and atm.Parent then
if atmMade then
atm:Destroy()
elseif atmOrig then
setProps(atm, atmOrig)
end
end
atm, atmMade, atmOrig = nil, nil, nil
end
table.insert(shutdownHooks, shadersOff)
addHeader(shaderP, "PRESETS")
addLabel(shaderP, "Roblox's full 'Future' lighting can't be switched on from a LocalScript, so true custom GLSL shaders aren't possible here. These presets stack every post effect Roblox allows (bloom, sun rays, color grading, depth of field, atmosphere, vignette, film grain, auto focus) and blend smoothly between looks. Try Future Lighting on executors that support it.")
local SHADER_LIST = { "Off", "Cinematic", "Vibrant", "Realistic", "Sunset", "Dreamy", "Moonlight", "NeonNight", "Noir", "Vintage", "Arctic", "Toxic", "GoldenHour", "Cyberpunk", "Horror", "AnimePop", "Desert", "Underwater", "GlossyChrome", "WetNeon", "CrystalClear", "CandyGloss", "LuxeGold", "FrozenGlass", "SunsetGlass", "MidnightGloss", "UltraVivid", "Dreamscape" }
local shIdx = 1
local shBtn
shBtn = addAction(shaderP, "Shader: Off (tap to change)", function()
shIdx = shIdx % #SHADER_LIST + 1
local name = SHADER_LIST[shIdx]
if name == "Off" then shadersOff() else applyPreset(name) end
shBtn.Text = "Shader: " .. name .. " (tap to change)"
sfx(name == "Off" and "off" or "confirm")
end)
addAction(shaderP, "Previous Shader", function()
shIdx = (shIdx - 2) % #SHADER_LIST + 1
local name = SHADER_LIST[shIdx]
if name == "Off" then shadersOff() else applyPreset(name) end
shBtn.Text = "Shader: " .. name .. " (tap to change)"
end)
addHeader(shaderP, "FINE TUNE")
st.bloom = addStepper(shaderP, "Bloom", 0, 3, 0.1, 0, function(v) bloom.Enabled = true bloom.Intensity = v end)
st.rays = addStepper(shaderP, "Sun Rays", 0, 1, 0.05, 0, function(v) rays.Enabled = true rays.Intensity = v end)
st.contrast = addStepper(shaderP, "Contrast", -1, 1, 0.05, 0, function(v) grade.Enabled = true grade.Contrast = v end)
st.sat = addStepper(shaderP, "Saturation", -1, 2, 0.1, 0, function(v) grade.Enabled = true grade.Saturation = v end)
st.exp = addStepper(shaderP, "Exposure", -2, 3, 0.25, 0, function(v) Lighting.ExposureCompensation = v end)
st.fog = addStepper(shaderP, "Haze Density", 0, 1, 0.05, 0, function(v) getAtm().Density = v end)
addToggle(shaderP, "Depth of Field", function()
dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius = 0.25, 60, 40
dof.Enabled = true
end, function() dof.Enabled = false end)
-- v37.77: glossy world + lots more shader customisation
;(function()
local GL = { on = false, amt = 0.18, orig = setmetatable({}, { __mode = "k" }), tok = 0 }
local glConn
local function glossPart(d)
if d:IsA("BasePart") and not d:IsA("Terrain") then
if GL.orig[d] == nil then GL.orig[d] = d.Reflectance end
d.Reflectance = math.max(GL.orig[d], GL.amt) -- never makes an already shiny part duller
end
end
local function glossAll()
GL.tok += 1
local my, n = GL.tok, 0
for _, d in ipairs(workspace:GetDescendants()) do
if my ~= GL.tok or not GL.on then return end
glossPart(d)
n += 1
if n % 400 == 0 then task.wait() end
end
end
local function glossOff()
GL.on = false
GL.tok += 1
if glConn then glConn:Disconnect() glConn = nil end
for d, v in pairs(GL.orig) do if d.Parent then d.Reflectance = v end end
GL.orig = setmetatable({}, { __mode = "k" })
end
table.insert(shutdownHooks, glossOff)
addHeader(shaderP, "GLOSSY LOOK")
addLabel(shaderP, "Glossy World gives every part in the map a shiny reflective coat (only you see it, and it never makes a part duller). Combine it with the GlossyChrome / WetNeon / CrystalClear presets and the Gloss (Specular) slider below.")
addToggle(shaderP, "Glossy World (parts reflect light)", function()
GL.on = true
if glConn then glConn:Disconnect() end
glConn = workspace.DescendantAdded:Connect(function(d) if GL.on then glossPart(d) end end)
task.spawn(glossAll)
end, glossOff)
addStepper(shaderP, "Gloss Amount (world)", 0.05, 0.6, 0.05, GL.amt, function(v)
GL.amt = v
if GL.on then task.spawn(glossAll) end
end)
local pulseConn, rbConn
addToggle(shaderP, "Bloom Pulse (glow breathes)", function()
if pulseConn then pulseConn:Disconnect() end
bloom.Enabled = true
local base = bloom.Intensity
if base < 0.3 then base = 0.8 end
pulseConn = RunService.RenderStepped:Connect(function() bloom.Intensity = base * (0.75 + 0.5 * math.sin(os.clock() * 2.2)) end)
end, function() if pulseConn then pulseConn:Disconnect() pulseConn = nil end end)
addToggle(shaderP, "Rainbow Tint (colour grade cycles)", function()
if rbConn then rbConn:Disconnect() end
grade.Enabled = true
rbConn = RunService.RenderStepped:Connect(function() grade.TintColor = Color3.fromHSV((os.clock() * 0.1) % 1, 0.3, 1) end)
end, function()
if rbConn then rbConn:Disconnect() rbConn = nil end
grade.TintColor = Color3.new(1, 1, 1)
end)
table.insert(shutdownHooks, function()
if pulseConn then pulseConn:Disconnect() end
if rbConn then rbConn:Disconnect() end
end)
addHeader(shaderP, "CUSTOMISE MORE")
local tint = { 255, 255, 255 }
local function applyTint() grade.Enabled = true grade.TintColor = Color3.fromRGB(tint[1], tint[2], tint[3]) end
addStepper(shaderP, "Colour Brightness", -0.5, 0.5, 0.05, 0, function(v) grade.Enabled = true grade.Brightness = v end)
addStepper(shaderP, "Tint Red", 0, 255, 15, 255, function(v) tint[1] = v applyTint() end)
addStepper(shaderP, "Tint Green", 0, 255, 15, 255, function(v) tint[2] = v applyTint() end)
addStepper(shaderP, "Tint Blue", 0, 255, 15, 255, function(v) tint[3] = v applyTint() end)
addStepper(shaderP, "Bloom Size", 0, 56, 2, 24, function(v) bloom.Enabled = true bloom.Size = v end)
addStepper(shaderP, "Bloom Threshold (low = more glow)", 0, 2, 0.05, 0.9, function(v) bloom.Enabled = true bloom.Threshold = v end)
addStepper(shaderP, "Sun Ray Spread", 0, 1, 0.05, 0.7, function(v) rays.Enabled = true rays.Spread = v end)
addStepper(shaderP, "Gloss (specular reflections)", 0, 3, 0.1, Lighting.EnvironmentSpecularScale, function(v) Lighting.EnvironmentSpecularScale = v end)
addStepper(shaderP, "Ambient Light (diffuse)", 0, 2, 0.1, Lighting.EnvironmentDiffuseScale, function(v) Lighting.EnvironmentDiffuseScale = v end)
addStepper(shaderP, "World Brightness", 0, 6, 0.25, Lighting.Brightness, function(v) Lighting.Brightness = v end)
addStepper(shaderP, "Shadow Softness", 0, 1, 0.1, Lighting.ShadowSoftness, function(v) Lighting.ShadowSoftness = v end)
addStepper(shaderP, "Time of Day", 0, 24, 0.5, Lighting.ClockTime, function(v) Lighting.ClockTime = v end)
addStepper(shaderP, "Vignette (dark edges)", 0, 1, 0.05, 0, function(v) MOB.fx.vignette(v) end)
end)()
;(function() -- v17 extras in their own scope (keeps the main chunk under the local limit)
local afConn
addToggle(shaderP, "Auto Focus DOF (follows crosshair)", function()
if afConn then afConn:Disconnect() end
dof.Enabled = true
dof.FarIntensity, dof.NearIntensity = 0.35, 0.12
afConn = RunService.RenderStepped:Connect(function(dt)
local cam = workspace.CurrentCamera
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { activeChar(), player.Character }
local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 400, rp)
local d = hit and hit.Distance or 400
local k = 1 - math.exp(-5 * dt)
dof.FocusDistance += (d - dof.FocusDistance) * k
dof.InFocusRadius += (math.clamp(d * 0.35, 8, 80) - dof.InFocusRadius) * k
end)
end, function()
if afConn then afConn:Disconnect() afConn = nil end
dof.Enabled = false
end)
local grainConn, grainFrame
addToggle(shaderP, "Film Grain", function()
if grainConn then grainConn:Disconnect() end
if grainFrame then grainFrame:Destroy() end
grainFrame = Instance.new("Frame")
grainFrame.Size = UDim2.fromScale(1, 1)
grainFrame.BackgroundTransparency = 1
grainFrame.Active = false
grainFrame.Parent = MOB.fx.gui
local cells = {}
local COLS, ROWS = 20, 12
for y = 0, ROWS - 1 do
for x = 0, COLS - 1 do
local c = Instance.new("Frame")
c.Position = UDim2.fromScale(x / COLS, y / ROWS)
c.Size = UDim2.fromScale(1 / COLS, 1 / ROWS)
c.BorderSizePixel = 0
c.Active = false
c.BackgroundTransparency = 1
c.Parent = grainFrame
table.insert(cells, c)
end
end
local t = 0
grainConn = RunService.RenderStepped:Connect(function(dt)
t += dt
if t < 1 / 14 then return end
t = 0
for _, c in ipairs(cells) do
c.BackgroundColor3 = math.random() > 0.5 and WHITE or BLACK
c.BackgroundTransparency = 0.94 + math.random() * 0.06
end
end)
end, function()
if grainConn then grainConn:Disconnect() grainConn = nil end
if grainFrame then grainFrame:Destroy() grainFrame = nil end
end)
local techOrig
addToggle(shaderP, "Future Lighting (executor only)", function()
local env = getfenv()
local ok = pcall(function()
techOrig = env.gethiddenproperty and env.gethiddenproperty(Lighting, "Technology") or Enum.Technology.ShadowMap
env.sethiddenproperty(Lighting, "Technology", Enum.Technology.Future)
end)
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level21 end)
if MOB.toast then
MOB.toast(ok and "Future lighting on" or "Not supported here", ok and Color3.fromRGB(110, 255, 140) or Color3.fromRGB(255, 120, 120))
end
if not ok then sfx("error") end
end, function()
local env = getfenv()
pcall(function() env.sethiddenproperty(Lighting, "Technology", techOrig or Enum.Technology.ShadowMap) end)
end)
end)()
end
do
local snd = Instance.new("Sound")
snd.Name = "HH_Music"
snd.Volume = 1
snd.Parent = SoundService
local token = 0
local current = ""
local list = store.get("playlist", {})
local HH_SONG = { name = "HH loading screen music", id = "95362043847473", builtin = true } -- v37.77: always first in the playlist
local function fmt(s)
s = math.floor(s)
return string.format("%d:%02d", s // 60, s % 60)
end
addHeader(musicP, "NOW PLAYING")
local status = addLabel(musicP, "Enter an audio ID and press Play. Only you hear this. Roblox only plays audio that is public or owned by you / this game.")
local timeLbl = addLabel(musicP, "0:00 / 0:00")
local idBox = makeBox(musicP, "Audio ID (numbers)")
local nameBox = makeBox(musicP, "Song name (for playlist)")
idBox.Text = HH_SONG.id -- v37.77: the box starts with the HH loading screen music
local function play(id, name)
id = tostring(id):match("%d+")
if not id then status.Text = "Type an audio ID first." return end
token += 1
local my = token
snd:Stop()
snd.SoundId = "rbxassetid://" .. id
current = name or id
status.Text = "Loading " .. current .. "..."
snd:Play()
task.spawn(function()
local t0 = os.clock()
while not snd.IsLoaded and os.clock() - t0 < 6 do task.wait(0.1) end
if my ~= token then return end
if snd.IsLoaded and snd.TimeLength > 0 then
status.Text = "Playing: " .. current
else
status.Text = "Couldn't load that ID (private, removed, or not audio)."
end
end)
end
addAction(musicP, "Play", function() play(idBox.Text) end)
addAction(musicP, "Pause / Resume", function()
if snd.IsPlaying then snd:Pause() elseif snd.IsPaused then snd:Resume() end
end)
addAction(musicP, "Stop", function()
token += 1
snd:Stop()
status.Text = "Stopped."
end)
addAction(musicP, "Back 10s", function()
snd.TimePosition = math.max(0, snd.TimePosition - 10)
end)
addAction(musicP, "Forward 10s", function()
snd.TimePosition = math.min(snd.TimeLength, snd.TimePosition + 10)
end)
local autoNext = false
local function cycle(dir)
local combined = { HH_SONG }
for _, s0 in ipairs(list) do combined[#combined + 1] = s0 end
local idx = 0
for ci, s0 in ipairs(combined) do if s0.name == current or s0.id == current then idx = ci end end
idx = (idx - 1 + dir) % #combined + 1
play(combined[idx].id, combined[idx].name)
end
snd.Ended:Connect(function() if autoNext and not snd.Looped then cycle(1) end end)
addAction(musicP, "Play: HH loading screen music", function() play(HH_SONG.id, HH_SONG.name) end)
addAction(musicP, "Previous Song", function() cycle(-1) end)
addAction(musicP, "Next Song", function() cycle(1) end)
addToggle(musicP, "Autoplay Next Song (playlist keeps going)", function() autoNext = true end, function() autoNext = false end)
addToggle(musicP, "Loop", function() snd.Looped = true end, function() snd.Looped = false end)
addStepper(musicP, "Volume", 0, 5, 0.25, 1, function(v) snd.Volume = v end)
addStepper(musicP, "Speed", 0.25, 3, 0.25, 1, function(v) snd.PlaybackSpeed = v end)
addHeader(musicP, "PLAYLIST")
local function rebuild()
for _, c in ipairs(musicP:GetChildren()) do
if c.Name == "SongRow" then c:Destroy() end
end
local combined = { HH_SONG }
for _, s0 in ipairs(list) do combined[#combined + 1] = s0 end
for ci, s in ipairs(combined) do
local i = ci - 1
local row = Instance.new("Frame")
row.Name = "SongRow"
row.Size = UDim2.new(1, -12, 0, BTN_H)
row.BackgroundTransparency = 1
row.Parent = musicP
local pb = Instance.new("TextButton")
pb.Size = UDim2.new(1, -50, 1, 0)
pb.BackgroundColor3 = OFF
pb.BorderSizePixel = 0
pb.Text = (s.builtin and "[HH] " or "> ") .. s.name
pb.Font = FONT
pb.TextSize = 15
pb.TextColor3 = WHITE
pb.Parent = row
block(pb, 2)
local xb = Instance.new("TextButton")
xb.Size = UDim2.new(0, 44, 1, 0)
xb.Position = UDim2.new(1, -44, 0, 0)
xb.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
xb.BorderSizePixel = 0
xb.Text = "X"
xb.Font = FONT
xb.TextSize = 16
xb.TextColor3 = WHITE
xb.Parent = row
block(xb, 2)
pb.Activated:Connect(function() play(s.id, s.name) end)
if s.builtin then
xb.Text = "HH"
xb.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
end
xb.Activated:Connect(function()
if s.builtin then return end -- the HH song is permanent
table.remove(list, i)
store.set("playlist", list)
rebuild()
end)
end
end
addAction(musicP, "Save ID to Playlist", function()
local id = idBox.Text:match("%d+")
if not id then status.Text = "Type an audio ID first." return end
local nm = nameBox.Text ~= "" and nameBox.Text or ("Song " .. (#list + 1))
table.insert(list, { name = nm, id = id })
store.set("playlist", list)
nameBox.Text = ""
rebuild()
end)
rebuild()
task.spawn(function()
while gui.Parent do
timeLbl.Text = fmt(snd.TimePosition) .. " / " .. fmt(snd.TimeLength)
task.wait(0.5)
end
end)
end
addAction(playersP, "Stop Viewing (back to me)", function()
local h = getHum()
if h then workspace.CurrentCamera.CameraSubject = h end
end)
do -- View next / previous player
local idx = 0
local function cycle(d)
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character and p.Character:FindFirstChildOfClass("Humanoid") then
table.insert(list, p)
end
end
if #list == 0 then return end
idx = (idx - 1 + d) % #list + 1
workspace.CurrentCamera.CameraSubject = list[idx].Character:FindFirstChildOfClass("Humanoid")
end
addAction(playersP, "View Next Player", function() cycle(1) end)
addAction(playersP, "View Previous Player", function() cycle(-1) end)
end
local function rebuildPlayerList()
if unloaded then return end
for _, c in ipairs(playersP:GetChildren()) do
if c.Name == "PlayerRow" then c:Destroy() end
end
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player then
local row = Instance.new("Frame")
row.Name = "PlayerRow"
row.Size = UDim2.new(1, -12, 0, BTN_H)
row.BackgroundTransparency = 1
row.Parent = playersP
local tp = Instance.new("TextButton")
tp.Size = UDim2.new(1, -60, 1, 0)
tp.BackgroundColor3 = OFF
tp.BorderSizePixel = 0
tp.Text = "TP > " .. p.DisplayName
tp.Font = FONT
tp.TextSize = 15
tp.TextColor3 = WHITE
tp.Parent = row
block(tp, 2)
local view = Instance.new("TextButton")
view.Size = UDim2.new(0, 54, 1, 0)
view.Position = UDim2.new(1, -54, 0, 0)
acc(view)
view.BorderSizePixel = 0
view.Text = "View"
view.Font = FONT
view.TextSize = 15
view.TextColor3 = WHITE
view.Parent = row
block(view, 2)
tp.Activated:Connect(function()
local mine = getRoot()
local theirs = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if mine and theirs then mine.CFrame = theirs.CFrame * CFrame.new(0, 0, 3) end
end)
view.Activated:Connect(function()
local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if h then workspace.CurrentCamera.CameraSubject = h end
end)
end
end
end
local function hookPlayer(p)
p.CharacterAdded:Connect(function()
task.wait(0.5)
if unloaded then return end
refreshESP()
end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(function(p) hookPlayer(p) rebuildPlayerList() end)
Players.PlayerRemoving:Connect(function() task.delay(0.2, rebuildPlayerList) end)
rebuildPlayerList()
local animRig
local animSpeed = 1
local currentTrack
local function stopAnim()
if currentTrack then currentTrack:Stop(0.2) currentTrack = nil end
end
local statusLabel = addLabel(animP, "Pick your rig to load animations.")
local function playAnim(id)
stopAnim()
local h = getHum()
if not h then return end
local animator = h:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = h
end
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. tostring(id)
local ok, track = pcall(function() return animator:LoadAnimation(a) end)
if not ok or not track then
statusLabel.Text = "Couldn't load that animation."
return
end
track.Priority = Enum.AnimationPriority.Action4
track.Looped = true
track:Play(0.2)
track:AdjustSpeed(animSpeed)
currentTrack = track
end
local function rebuildAnimButtons()
for _, c in ipairs(animP:GetChildren()) do
if c.Name == "AnimBtn" then c:Destroy() end
end
if not animRig then return end
for _, a in ipairs(ANIMS[animRig]) do
local b = makeButton(animP, a[1])
b.Name = "AnimBtn"
b.Activated:Connect(function() playAnim(a[2]) end)
end
end
addAction(animP, "Change Rig (R6 / R15)", function() showRigPrompt(true) end)
addAction(animP, "Stop Animation", stopAnim)
addStepper(animP, "Anim Speed", 0.25, 3, 0.25, 1, function(v)
animSpeed = v
if currentTrack then currentTrack:AdjustSpeed(v) end
end)
local customBox = makeBox(animP, "Custom animation ID")
addAction(animP, "Play Custom ID", function()
local id = customBox.Text:match("%d+")
if id then playAnim(id) else statusLabel.Text = "Type an animation ID first." end
end)
local prompt = Instance.new("Frame")
prompt.AnchorPoint = Vector2.new(0.5, 0.5)
prompt.Position = UDim2.fromScale(0.5, 0.5)
prompt.Size = UDim2.fromOffset(280, 170)
prompt.BackgroundColor3 = BG
prompt.BorderSizePixel = 0
prompt.Visible = false
prompt.ZIndex = 5
prompt.Parent = gui
block(prompt, 4, ACCENT)
do
local ps = Instance.new("UIScale")
ps.Parent = prompt
MOB.onFit = function(sc) ps.Scale = math.clamp(sc, 0.45, 1.25) end
MOB.onFit(MOB.fit())
MOB.onClose = function() prompt.Visible = false end
end
local pq = Instance.new("TextLabel")
pq.Size = UDim2.new(1, -20, 0, 50)
pq.Position = UDim2.fromOffset(10, 8)
pq.BackgroundTransparency = 1
pq.TextWrapped = true
pq.Font = FONT
pq.TextSize = 18
pq.TextColor3 = WHITE
pq.Text = "What are you using for the animations?"
pq.ZIndex = 5
pq.Parent = prompt
local detect = Instance.new("TextLabel")
detect.Size = UDim2.new(1, -20, 0, 20)
detect.Position = UDim2.fromOffset(10, 58)
detect.BackgroundTransparency = 1
detect.Font = FONT
detect.TextSize = 14
detect.TextColor3 = Color3.fromRGB(180, 180, 200)
detect.ZIndex = 5
detect.Parent = prompt
local function chooseRig(r)
animRig = r
prompt.Visible = false
statusLabel.Text = "Rig: " .. r
rebuildAnimButtons()
end
for idx, r in ipairs({ "R6", "R15" }) do
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(120, 50)
b.Position = UDim2.fromOffset(idx == 1 and 15 or 145, 95)
acc(b)
b.BorderSizePixel = 0
b.Text = r
b.Font = FONT
b.TextSize = 24
b.TextColor3 = WHITE
b.ZIndex = 5
b.Parent = prompt
block(b, 3)
b.Activated:Connect(function() chooseRig(r) end)
end
showRigPrompt = function(force)
if animRig and not force then return end
local h = getHum()
local det = (h and h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
detect.Text = "Your character looks like: " .. det
prompt.Visible = true
end
addLabel(execP, "Runs on your client only. Normal Roblox blocks loadstring on the client, so this only works where the environment allows it.")
local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(1, -12, 0, 150)
codeBox.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
codeBox.BorderSizePixel = 0
codeBox.MultiLine = true
codeBox.ClearTextOnFocus = false
codeBox.TextWrapped = true
codeBox.TextXAlignment = Enum.TextXAlignment.Left
codeBox.TextYAlignment = Enum.TextYAlignment.Top
codeBox.Font = Enum.Font.Code
codeBox.TextSize = 14
codeBox.TextColor3 = Color3.fromRGB(180, 255, 180)
codeBox.PlaceholderText = "print('heh heh')"
codeBox.Text = ""
codeBox.Parent = execP
block(codeBox, 2)
local outLabel = addLabel(execP, "Output shows here.")
local function showOut(ok, msg)
outLabel.TextColor3 = ok and Color3.fromRGB(120, 255, 150) or Color3.fromRGB(255, 120, 120)
outLabel.Text = (ok and "OK: " or "Error: ") .. tostring(msg)
end
local function runCode(code)
if not code or code == "" then return end
local ok, fn, err = pcall(loadstring, code)
if not ok then
showOut(false, "loadstring isn't available on the client here.")
return
end
if not fn then showOut(false, err) return end
local ok2, res = pcall(fn)
showOut(ok2, res == nil and "done" or res)
end
addAction(execP, "Run Local", function() runCode(codeBox.Text) end)
addAction(execP, "Clear", function()
codeBox.Text = ""
outLabel.Text = "Output shows here."
end)
do -- Saved scripts
local saved = store.get("scripts", {})
addHeader(execP, "SAVED SCRIPTS")
addLabel(execP, store.persistent
and "Saved scripts are stored to a file and kept between sessions."
or "Saved scripts last until you leave the game (this environment can't write files).")
local nameBox = makeBox(execP, "Script name")
local function rebuild()
for _, c in ipairs(execP:GetChildren()) do
if c.Name == "ScriptRow" then c:Destroy() end
end
for i, s in ipairs(saved) do
local row = Instance.new("Frame")
row.Name = "ScriptRow"
row.Size = UDim2.new(1, -12, 0, BTN_H)
row.BackgroundTransparency = 1
row.Parent = execP
local load = Instance.new("TextButton")
load.Size = UDim2.new(1, -98, 1, 0)
load.BackgroundColor3 = OFF
load.BorderSizePixel = 0
load.Text = s.name
load.TextTruncate = Enum.TextTruncate.AtEnd
load.Font = FONT
load.TextSize = 15
load.TextColor3 = WHITE
load.Parent = row
block(load, 2)
local run = Instance.new("TextButton")
run.Size = UDim2.new(0, 44, 1, 0)
run.Position = UDim2.new(1, -94, 0, 0)
run.BackgroundColor3 = ON
run.BorderSizePixel = 0
run.Text = "RUN"
run.Font = FONT
run.TextSize = 14
run.TextColor3 = WHITE
run.Parent = row
block(run, 2)
local del = Instance.new("TextButton")
del.Size = UDim2.new(0, 44, 1, 0)
del.Position = UDim2.new(1, -44, 0, 0)
del.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
del.BorderSizePixel = 0
del.Text = "X"
del.Font = FONT
del.TextSize = 16
del.TextColor3 = WHITE
del.Parent = row
block(del, 2)
load.Activated:Connect(function()
codeBox.Text = s.code
nameBox.Text = s.name
end)
run.Activated:Connect(function() runCode(s.code) end)
del.Activated:Connect(function()
table.remove(saved, i)
store.set("scripts", saved)
rebuild()
end)
end
end
addAction(execP, "Save Script", function()
if codeBox.Text == "" then showOut(false, "Nothing to save - the code box is empty.") return end
local nm = nameBox.Text ~= "" and nameBox.Text or ("Script " .. (#saved + 1))
local replaced = false
for _, s in ipairs(saved) do
if s.name == nm then s.code = codeBox.Text replaced = true end
end
if not replaced then table.insert(saved, { name = nm, code = codeBox.Text }) end
store.set("scripts", saved)
showOut(true, "saved '" .. nm .. "'")
rebuild()
end)
rebuild()
end
do
local GREEN = Color3.fromRGB(0, 255, 80)
local BLUE = Color3.fromRGB(40, 120, 255)
local RED = Color3.fromRGB(255, 40, 40)
local GOLD = Color3.fromRGB(255, 220, 0)
local fti = getfenv().firetouchinterest
local function hasTool(p, name)
local c = p.Character
local bp = p:FindFirstChildOfClass("Backpack")
local t = (c and c:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
return t ~= nil and t:IsA("Tool")
end
local function isAlive(p)
local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
return h ~= nil and h.Health > 0
end
local function heldTool(name)
local c = player.Character
local t = c and c:FindFirstChild(name)
if t and t:IsA("Tool") then return t end
return nil
end
local function findMurderer()
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and isAlive(p) and hasTool(p, "Knife") then return p end
end
return nil
end
local function distTo(pos)
local r = getRoot()
return r and math.floor((r.Position - pos).Magnitude + 0.5) or 0
end
MOB.GS.page = gamesP
MOB.GS.key = "MM2"
addGameBanner(gamesP, "MURDER MYSTERY 2")
addLabel(gamesP, "Role ESP: Blue = has Gun, Red = has Knife, Green = neither.")
do
local lights = {}
local running = false
local token = 0
local function clear()
for _, h in pairs(lights) do h:Destroy() end
lights = {}
end
local function update()
for p, h in pairs(lights) do
if not p.Parent or not p.Character or h.Parent ~= p.Character then
h:Destroy()
lights[p] = nil
end
end
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character then
local h = lights[p]
if not h then
h = Instance.new("Highlight")
h.Name = "HH_MM2"
h.FillTransparency = 0.4
h.OutlineColor = WHITE
h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
h.Parent = p.Character
lights[p] = h
end
if hasTool(p, "Knife") then
h.FillColor = RED
elseif hasTool(p, "Gun") then
h.FillColor = BLUE
else
h.FillColor = GREEN
end
end
end
end
addToggle(gamesP, "MM2 Role ESP", function()
token += 1
local my = token
running = true
task.spawn(function()
while running and my == token do
update()
task.wait(0.25)
end
end)
end, function()
running = false
token += 1
clear()
end)
end
addHeader(gamesP, "MURDERER DISTANCE")
do
local lbl = Instance.new("TextLabel")
lbl.AnchorPoint = Vector2.new(0.5, 0)
lbl.Position = UDim2.new(0.5, 0, 0, 10)
lbl.Size = UDim2.fromOffset(260, 28)
lbl.BackgroundColor3 = BLACK
lbl.BackgroundTransparency = 0.3
lbl.BorderSizePixel = 0
lbl.Font = FONT
lbl.TextSize = 18
lbl.TextColor3 = RED
lbl.Text = "Murderer: ?"
lbl.Visible = false
lbl.Parent = gui
block(lbl, 2)
local conn
addToggle(gamesP, "Show Murderer Distance", function()
if conn then conn:Disconnect() end
lbl.Visible = true
local timer = 0
conn = RunService.Heartbeat:Connect(function(dt)
timer += dt
if timer < 0.1 then return end
timer = 0
if hasTool(player, "Knife") then
lbl.Text = "You are the murderer"
return
end
local m = findMurderer()
local r = m and m.Character and m.Character:FindFirstChild("HumanoidRootPart")
if m and r then
lbl.Text = m.DisplayName .. ": " .. distTo(r.Position) .. " studs"
else
lbl.Text = "Murderer: unknown"
end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
lbl.Visible = false
end)
end
addHeader(gamesP, "GUN DROP ESP")
addLabel(gamesP, "Marks the gun when the sheriff dies and stops marking once somebody picks it up.")
do
local marks = {}
local deathMarker
local lastGunPos = {}
local addedConn
local gToken = 0
local on = false
local function unmark(part)
local m = marks[part]
if m then
for _, o in ipairs(m.objs) do o:Destroy() end
marks[part] = nil
end
end
local function mark(part)
if marks[part] then return end
local h = Instance.new("Highlight")
h.Name = "HH_GunESP"
h.Adornee = part
h.FillColor = GOLD
h.FillTransparency = 0.2
h.OutlineColor = WHITE
h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
h.Parent = part
local bb = Instance.new("BillboardGui")
bb.Name = "HH_GunTag"
bb.Size = UDim2.fromOffset(150, 24)
bb.StudsOffset = Vector3.new(0, 2.5, 0)
bb.AlwaysOnTop = true
bb.Adornee = part
bb.Parent = part
local tx = Instance.new("TextLabel")
tx.Size = UDim2.fromScale(1, 1)
tx.BackgroundColor3 = BLACK
tx.BackgroundTransparency = 0.3
tx.BorderSizePixel = 0
tx.Font = FONT
tx.TextSize = 14
tx.TextColor3 = GOLD
tx.Text = "GUN"
tx.Parent = bb
marks[part] = { objs = { h, bb }, label = tx }
part.AncestryChanged:Connect(function(_, parent)
if not parent then unmark(part) end
end)
end
local function clearDeathMarker()
if deathMarker then
deathMarker:Destroy()
deathMarker = nil
end
end
local function makeDeathMarker(pos)
clearDeathMarker()
local p = Instance.new("Part")
p.Name = "HH_GunMarker"
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
p.Transparency = 1
p.Size = Vector3.new(2, 2, 2)
p.Position = pos
p.Parent = workspace
deathMarker = p
mark(p)
end
local function stop()
on = false
gToken += 1
if addedConn then addedConn:Disconnect() addedConn = nil end
for part in pairs(marks) do unmark(part) end
clearDeathMarker()
lastGunPos = {}
end
addToggle(gamesP, "Gun Drop ESP", function()
stop()
on = true
gToken += 1
local my = gToken
for _, d in ipairs(workspace:GetDescendants()) do
if d.Name == "GunDrop" and d:IsA("BasePart") then mark(d) end
end
addedConn = workspace.DescendantAdded:Connect(function(d)
if d.Name == "GunDrop" and d:IsA("BasePart") then mark(d) end
end)
task.spawn(function()
while on and my == gToken do
local anyGun = false
for _, p in ipairs(Players:GetPlayers()) do
local alive = isAlive(p)
if alive and hasTool(p, "Gun") then
anyGun = true
local r = p.Character:FindFirstChild("HumanoidRootPart")
if r then lastGunPos[p] = r.Position end
elseif lastGunPos[p] and not alive then
local pos = lastGunPos[p]
lastGunPos[p] = nil
task.delay(1.5, function()
if on and my == gToken and next(marks) == nil then
makeDeathMarker(pos)
end
end)
end
end
if anyGun then clearDeathMarker() end
for part, m in pairs(marks) do
if part.Parent then
m.label.Text = "GUN - " .. distTo(part.Position) .. " studs"
end
end
task.wait(0.25)
end
end)
end, stop)
end
addHeader(gamesP, "AIMBOT (GUN)")
addLabel(gamesP, "While you are holding the Gun, your camera locks onto the murderer.")
do
local NAME = "HH_Aimbot"
local function unbind()
pcall(function() RunService:UnbindFromRenderStep(NAME) end)
end
addToggle(gamesP, "Gun Aimbot", function()
unbind()
RunService:BindToRenderStep(NAME, Enum.RenderPriority.Camera.Value + 1, function()
if freecamOn or not heldTool("Gun") then return end
local m = findMurderer()
local c = m and m.Character
local head = c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart"))
if not head then return end
local root = c:FindFirstChild("HumanoidRootPart")
local lead = root and root.AssemblyLinearVelocity * 0.08 or Vector3.zero
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position + lead)
end)
end, unbind)
end
addHeader(gamesP, "KILL AURA (KNIFE)")
addLabel(gamesP, "While you are holding the Knife, it swings at every living player within range. Range starts at 50 studs. Needs an executor with firetouchinterest, and the server may still reject it.")
do
local range = 50
local on = false
local kToken = 0
addStepper(gamesP, "Aura Range", 50, 300, 10, 50, function(v) range = v end)
addToggle(gamesP, "Knife Kill Aura", function()
kToken += 1
local my = kToken
on = true
task.spawn(function()
while on and my == kToken do
local knife = heldTool("Knife")
local r = getRoot()
if knife and r then
local handle = knife:FindFirstChild("Handle")
local swung = false
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and isAlive(p) then
local tr = p.Character:FindFirstChild("HumanoidRootPart")
if tr and (tr.Position - r.Position).Magnitude <= range then
swung = true
if handle and fti then
pcall(fti, handle, tr, 0)
pcall(fti, handle, tr, 1)
end
end
end
end
if swung then pcall(function() knife:Activate() end) end
end
task.wait(0.15)
end
end)
end, function()
on = false
kToken += 1
end)
end
addHeader(gamesP, "AUTO SHOOT MURDERER")
addLabel(gamesP, "Needs the Gun (in your hand or backpack). Equips it, teleports behind the murderer, aims at him and shoots instantly, then teleports you back. Turn Ghost off first. The server may still reject the shot.")
do
local on = false
local aToken = 0
local AIM = "HH_AutoShootAim"
local function unbindAim()
pcall(function() RunService:UnbindFromRenderStep(AIM) end)
end
addToggle(gamesP, "Auto Shoot Murderer", function()
aToken += 1
local my = aToken
on = true
unbindAim()
RunService:BindToRenderStep(AIM, Enum.RenderPriority.Camera.Value + 2, function()
if freecamOn or not heldTool("Gun") then return end
local m = findMurderer()
local ch = m and m.Character
local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
if not head then return end
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position)
end)
task.spawn(function()
local origin
local lastShot = 0
while on and my == aToken and not unloaded do
local c = player.Character
local hum = c and c:FindFirstChildOfClass("Humanoid")
local root = c and c:FindFirstChild("HumanoidRootPart")
local bp = player:FindFirstChildOfClass("Backpack")
local gun = (c and c:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun"))
if gun and not gun:IsA("Tool") then gun = nil end
local m = findMurderer()
local mr = m and m.Character and m.Character:FindFirstChild("HumanoidRootPart")
if gun and hum and root and hum.Health > 0 and mr and not hasTool(player, "Knife") and not ghostChar then
origin = origin or root.CFrame
if gun.Parent ~= c then pcall(function() hum:EquipTool(gun) end) end
local behind = mr.Position - mr.CFrame.LookVector * 6
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.lookAt(behind, mr.Position)
local held = heldTool("Gun")
if held and os.clock() - lastShot > 0.35 then
lastShot = os.clock()
pcall(function() held:Activate() end)
pcall(function() VirtualUser:ClickButton1(Vector2.new(0.5, 0.5)) end)
end
elseif origin then
if root then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = origin
end
origin = nil
end
task.wait(0.05)
end
end)
end, function()
on = false
aToken += 1
unbindAim()
end)
end
addHeader(gamesP, "AUTO GET GUN")
addLabel(gamesP, "When the sheriff's gun drops, teleports you to it, grabs it, and teleports you back. Won't run if you're the murderer or already have the Gun. If you die, it stops going for the gun (until you respawn and a new gun drops). Turn Ghost off first.")
do
local on = false
local gToken = 0
local drops = {}
local dConn
local deadChar -- v36.43: the character that died: no more trips to the gun for it
local function track(d)
if d.Name == "GunDrop" and d:IsA("BasePart") then drops[d] = true end
end
addToggle(gamesP, "Auto Get Gun", function()
gToken += 1
local my = gToken
on = true
drops = {}
deadChar = nil
for _, d in ipairs(workspace:GetDescendants()) do track(d) end
if dConn then dConn:Disconnect() end
dConn = workspace.DescendantAdded:Connect(track)
task.spawn(function()
while on and my == gToken and not unloaded do
local c = player.Character
local root = c and c:FindFirstChild("HumanoidRootPart")
local hum = c and c:FindFirstChildOfClass("Humanoid")
local target
if c and hum and hum.Health <= 0 and c ~= deadChar then -- v36.43: you died: quit trying to get the gun
deadChar = c
drops = {}
end
for d in pairs(drops) do
if d.Parent then target = d break else drops[d] = nil end
end
if target and c ~= deadChar and root and hum and hum.Health > 0 and not ghostChar
and not hasTool(player, "Gun") and not hasTool(player, "Knife") then
local origin = root.CFrame
local t0 = os.clock()
while on and my == gToken and target.Parent and not hasTool(player, "Gun") and os.clock() - t0 < 3
and hum.Parent and hum.Health > 0 and root.Parent and player.Character == c do
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(target.Position + Vector3.new(0, 2, 0))
if fti then
pcall(fti, root, target, 0)
pcall(fti, root, target, 1)
end
task.wait(0.05)
end
if (not hum.Parent) or hum.Health <= 0 or (not root.Parent) or player.Character ~= c then
deadChar = c -- v36.43: died (or reset) on the way: give up on the gun
drops = {}
else
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = origin
if not hasTool(player, "Gun") then task.wait(1.5) end -- couldn't grab it, don't spam
end
end
task.wait(0.15)
end
end)
end, function()
on = false
gToken += 1
if dConn then dConn:Disconnect() dConn = nil end
drops = {}
deadChar = nil
end)
end
end
do
local FL = { time = 2.5, power = 5 }
local busy = false
local stopFling = false
addHeader(trollP, "FLING")
local statusLbl = addLabel(trollP, "Ready.")
addLabel(trollP, "Fling: locks on with a beam + red glow, predicts where the target is moving, hits from changing angles, keeps your camera on them (no spinning screen), stops as soon as they fly off, then puts you back exactly where you were. Turn Noclip, Anti-Fling and Ghost off first. It only works on players whose physics your client can affect, and the server may still stop it.")
local function setStatus(t)
if statusLbl.Parent then statusLbl.Text = t end
end
local function lockOn(root, tChar, tRoot)
local objs = {}
local function keep(o) table.insert(objs, o) return o end
local a0 = keep(Instance.new("Attachment"))
a0.Parent = root
local a1 = keep(Instance.new("Attachment"))
a1.Parent = tRoot
local beam = keep(Instance.new("Beam"))
beam.Attachment0 = a0
beam.Attachment1 = a1
beam.Color = ColorSequence.new(ACCENT, Color3.fromRGB(255, 40, 40))
beam.LightEmission = 1
beam.FaceCamera = true
beam.Width0 = 0.6
beam.Width1 = 0.2
beam.Parent = root
local hl = keep(Instance.new("Highlight"))
hl.FillColor = Color3.fromRGB(255, 40, 40)
hl.FillTransparency = 0.6
hl.OutlineColor = WHITE
hl.Adornee = tChar
hl.Parent = tChar
local ta0 = keep(Instance.new("Attachment"))
ta0.Position = Vector3.new(0, 2, 0)
ta0.Parent = root
local ta1 = keep(Instance.new("Attachment"))
ta1.Position = Vector3.new(0, -2, 0)
ta1.Parent = root
local tr = keep(Instance.new("Trail"))
tr.Attachment0 = ta0
tr.Attachment1 = ta1
tr.Lifetime = 0.35
tr.LightEmission = 1
tr.Color = ColorSequence.new(Color3.fromRGB(255, 60, 60), ACCENT)
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = root
local pulse = RunService.RenderStepped:Connect(function()
local s = 0.5 + 0.3 * math.sin(os.clock() * 18)
beam.Width0 = s
beam.Width1 = s * 0.4
end)
return function()
pulse:Disconnect()
for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
end
end
local function flingOne(p)
if ghostChar then return false end
local root, hum = getRoot(), getHum()
local char = player.Character
local tChar = p.Character
local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
if not root or not hum or not char or hum.Health <= 0 then return false end
if not tRoot or not tHum or tHum.Health <= 0 then return false end
local origin = root.CFrame
local startPos = tRoot.Position
local oldCollide = root.CanCollide
local oldPlatform = hum.PlatformStand
local cam = workspace.CurrentCamera
local oldType = cam.CameraType
local flung = false
cam.CameraSubject = tHum
hum.PlatformStand = true
local cleanFx = lockOn(root, tChar, tRoot)
local power = 1e4 * FL.power
local ok = pcall(function()
local t0 = os.clock()
local step = 0
local fast = 0
while os.clock() - t0 < FL.time and not stopFling and not unloaded do
if not root.Parent or not tRoot.Parent or tHum.Health <= 0 then break end
local tv = tRoot.AssemblyLinearVelocity
if (tRoot.Position - startPos).Magnitude > 300 then flung = true break end
if tv.Magnitude > 220 then fast += 1 else fast = 0 end
if fast >= 4 then flung = true break end
step += 1
local flip = (step % 2 == 0) and 1 or -1
local predicted = tRoot.CFrame + tv * 0.12
local k = step % 4
local off = Vector3.zero
if k == 1 then off = Vector3.new(0, 0, -1.5)
elseif k == 2 then off = Vector3.new(1.5, 0, 0)
elseif k == 3 then off = Vector3.new(-1.5, -0.5, 0) end
root.CanCollide = true
root.CFrame = predicted * CFrame.new(off) * CFrame.Angles(math.rad((step * 37) % 360), 0, 0)
root.AssemblyLinearVelocity = Vector3.new(power * flip, power, -power * flip)
root.AssemblyAngularVelocity = Vector3.new(power * 10, power * 10 * flip, power * 10)
RunService.Heartbeat:Wait()
end
end)
cleanFx()
for _ = 1, 8 do
if not root.Parent then break end
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = origin
RunService.Heartbeat:Wait()
end
if root.Parent then root.CanCollide = oldCollide end
if hum.Parent then
hum.PlatformStand = oldPlatform
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
cam.CameraSubject = hum
end
cam.CameraType = oldType
return flung and ok
end
local function nameOf(p)
if p.DisplayName ~= p.Name then
return p.DisplayName .. " (@" .. p.Name .. ")"
end
return "@" .. p.Name
end
local function flingPlayer(p)
if ghostChar then setStatus("Turn Ghost off first (Fling needs your real body).") return end
if busy then setStatus("Already flinging, wait or press Stop Fling.") return end
busy = true
stopFling = false
setStatus("Locked on " .. p.Name .. "...")
local ok, flung = pcall(flingOne, p)
busy = false
if not ok then setStatus("Fling failed.")
elseif flung then setStatus(p.Name .. " got flung!")
else setStatus("Finished with " .. p.Name .. " (they may not have moved).") end
end
local function flingAll()
if ghostChar then setStatus("Turn Ghost off first (Fling needs your real body).") return end
if busy then setStatus("Already flinging, wait or press Stop Fling.") return end
busy = true
stopFling = false
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player then table.insert(list, p) end
end
local count = 0
for i, p in ipairs(list) do
if stopFling or unloaded then break end
if p.Parent then
setStatus("Flinging " .. p.Name .. " (" .. i .. "/" .. #list .. ")")
local ok, flung = pcall(flingOne, p)
if ok and flung then count += 1 end
task.wait(0.2)
end
end
busy = false
setStatus(stopFling and "Stopped." or ("Fling All done. " .. count .. " flung."))
end
local function flingNearest()
local r = getRoot()
if not r then return end
local best, bd = nil, math.huge
for _, p in ipairs(Players:GetPlayers()) do
local tr = p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if tr then
local d = (tr.Position - r.Position).Magnitude
if d < bd then best, bd = p, d end
end
end
if best then flingPlayer(best) else setStatus("No players found.") end
end
addAction(trollP, "Fling Nearest", function() task.spawn(flingNearest) end)
addAction(trollP, "Fling All", function() task.spawn(flingAll) end)
addAction(trollP, "Stop Fling", function() stopFling = true end)
addStepper(trollP, "Fling Time", 1, 8, 0.5, FL.time, function(v) FL.time = v end)
addStepper(trollP, "Fling Power", 1, 10, 1, FL.power, function(v) FL.power = v end)
table.insert(shutdownHooks, function() stopFling = true end)
addHeader(trollP, "PLAYERS")
local function rebuildTrollList()
if unloaded then return end
for _, c in ipairs(trollP:GetChildren()) do
if c.Name == "TrollRow" then c:Destroy() end
end
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player then
local row = Instance.new("Frame")
row.Name = "TrollRow"
row.Size = UDim2.new(1, -12, 0, BTN_H)
row.BackgroundTransparency = 1
row.Parent = trollP
local nameLbl = Instance.new("TextLabel")
nameLbl.Size = UDim2.new(1, -66, 1, 0)
nameLbl.BackgroundColor3 = OFF
nameLbl.BorderSizePixel = 0
nameLbl.Text = nameOf(p)
nameLbl.Font = FONT
nameLbl.TextSize = 14
nameLbl.TextColor3 = WHITE
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
nameLbl.Parent = row
block(nameLbl, 2)
local fb = Instance.new("TextButton")
fb.Size = UDim2.new(0, 60, 1, 0)
fb.Position = UDim2.new(1, -60, 0, 0)
acc(fb)
fb.BorderSizePixel = 0
fb.Text = "Fling"
fb.Font = FONT
fb.TextSize = 15
fb.TextColor3 = WHITE
fb.Parent = row
block(fb, 2)
fb.Activated:Connect(function()
sfx("click")
task.spawn(flingPlayer, p)
end)
end
end
end
local addConn = Players.PlayerAdded:Connect(function() task.delay(0.2, rebuildTrollList) end)
local remConn = Players.PlayerRemoving:Connect(function() task.delay(0.2, rebuildTrollList) end)
table.insert(shutdownHooks, function() addConn:Disconnect() remConn:Disconnect() end)
rebuildTrollList()
end
do -- Dev Console page (read-only diagnostics)
local P, D = MOB.devP, MOB.dev
addHeader(P, "DEV CONSOLE")
addLabel(P, "Read-only diagnostics. Nothing here runs code or changes any mod.")
local info = addLabel(P, "")
addAction(P, "Refresh Status", function() D.refresh() end)
addAction(P, "Clear Log", function()
D.list, D.errors = {}, 0
D.refresh()
end)
addHeader(P, "UI ERRORS")
local empty = addLabel(P, "No errors logged.")
local rows = {}
function D.refresh()
if not P.Visible then return end
local on = 0
for _, t in ipairs(activeToggles) do if t.on then on += 1 end end
local sc = main:FindFirstChildOfClass("UIScale")
local v = gui.AbsoluteSize
info.Text = table.concat({
"Menu version: " .. tostring(HH_UPDATE.version),
"Theme: " .. tostring(themeName) .. "  |  Tone: " .. tostring(MOB.tone),
"Switches ON: " .. on .. " of " .. #activeToggles,
"Fly active: " .. tostring(MOB.isFlying and MOB.isFlying() or false),
"Menu scale: " .. string.format("%.2f", sc and sc.Scale or 1) .. "  |  Screen: " .. math.floor(v.X) .. "x" .. math.floor(v.Y),
"Settings saved to disk: " .. tostring(store.persistent == true),
"UI sounds: " .. (SETTINGS.sfx and "ON" or "OFF") .. "  |  Popups: " .. (SETTINGS.toasts and "ON" or "OFF"),
"Notifications kept: " .. #MOB.NC.list,
"Logged UI errors: " .. D.errors,
}, "\n")
for _, r in ipairs(rows) do r:Destroy() end
rows = {}
empty.Visible = #D.list == 0
for _, e in ipairs(D.list) do
local f = Instance.new("TextLabel")
f.Name = "DevRow"
f.Size = UDim2.new(1, -12, 0, 0)
f.AutomaticSize = Enum.AutomaticSize.Y
f.BackgroundColor3 = BG
f.BackgroundTransparency = 0.1
f.BorderSizePixel = 0
f.Font = FONT
f.TextSize = 13
f.TextWrapped = true
f.TextXAlignment = Enum.TextXAlignment.Left
f.TextColor3 = Color3.fromRGB(255, 150, 150)
f.Text = e[1] .. "  " .. e[2]
local pd = Instance.new("UIPadding")
pd.PaddingLeft, pd.PaddingRight, pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 4), UDim.new(0, 4)
pd.Parent = f
block(f, 2, Color3.fromRGB(255, 120, 120))
f:SetAttribute("H", true)
f.Parent = P
table.insert(rows, f)
end
end
end
do -- Notifications Center page
local P, N = MOB.ncP, MOB.NC
addHeader(P, "NOTIFICATIONS")
addLabel(P, "Menu notices (saved settings, profile actions, errors) are kept here. Gameplay alerts are not recorded.")
local alBtn
alBtn = addAction(P, "Notification Alerts: " .. (N.alert and "ON" or "OFF"), function()
N.alert = not N.alert
store.set("ncAlert", N.alert)
alBtn.Text = "Notification Alerts: " .. (N.alert and "ON" or "OFF")
if not N.alert then
for _, e in ipairs(N.list) do e.seen = true end
N.unread = 0
end
N.refresh()
end)
local sndBtn
sndBtn = addAction(P, "Notification Sound: " .. (N.sound and "ON" or "OFF"), function()
N.sound = not N.sound
store.set("ncSound", N.sound)
sndBtn.Text = "Notification Sound: " .. (N.sound and "ON" or "OFF")
end)
MOB.sNcDur = addStepper(P, "Display Duration (sec)", 0.5, 10, 0.5, N.dur, function(v) N.dur = v MOB.saveSoon("ncDur", v) end)
addAction(P, "Clear All Notifications", function()
N.list, N.unread = {}, 0
N.refresh()
end)
addHeader(P, "HISTORY")
local empty = addLabel(P, "Nothing yet.")
local tint, badge
do -- v39.99: the whole Notifications tab gets a red tint and the count sits where the selected arrow would be
local tb = tabButtons["Notifications"]
if tb then
local host = tb:FindFirstChild("Deco") or tb
tint = Instance.new("Frame")
tint.Name = "NCTint"
tint.Size = UDim2.fromScale(1, 1)
tint.BackgroundColor3 = Color3.fromRGB(230, 50, 50)
tint.BackgroundTransparency = 0.55
tint.BorderSizePixel = 0
tint.Active = false
tint.Visible = false
tint.ZIndex = tb.ZIndex + 1
tint.Parent = host
badge = Instance.new("TextLabel")
badge.Name = "NCBadge"
badge.AnchorPoint = Vector2.new(1, 0.5)
badge.Position = UDim2.new(1, -2, 0.5, 0)
badge.Size = UDim2.fromOffset(18, 16)
badge.BackgroundTransparency = 1
badge.Font = FONT
badge.TextScaled = true
badge.Text = ""
badge.TextColor3 = WHITE
badge.Active = false
badge.Visible = false
badge.ZIndex = tb.ZIndex + 5
local bsz = Instance.new("UITextSizeConstraint")
bsz.MaxTextSize, bsz.MinTextSize = 13, 8
bsz.Parent = badge
badge.Parent = host
end
end
local pulse
function N.refresh()
if badge then
local n = N.alert and N.unread or 0
local txt = n > 99 and "99+" or (n > 0 and tostring(n) or "")
if pulse then pulse:Cancel() pulse = nil end
tint.BackgroundTransparency = 0.55
if n > 0 and badge.Text ~= txt and MOB.fxOn and (MOB.fxK or 1) > 0 then
tint.BackgroundTransparency = 0.25
pulse = MOB.TS:Create(tint, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.55 })
pulse:Play()
end
tint.Visible, badge.Visible = n > 0, n > 0
badge.Text = txt
end
if not P.Visible then return end
for _, r in ipairs(N.rows) do r:Destroy() end
N.rows = {}
empty.Visible = #N.list == 0
for _, e in ipairs(N.list) do
local f = Instance.new("TextLabel")
f.Name = "NCRow"
f.Size = UDim2.new(1, -12, 0, 0)
f.AutomaticSize = Enum.AutomaticSize.Y
f.BackgroundColor3 = BG
f.BackgroundTransparency = 0.1
f.BorderSizePixel = 0
f.Font = FONT
f.TextSize = 14
f.TextWrapped = true
f.TextXAlignment = Enum.TextXAlignment.Left
f.TextColor3 = WHITE
f.Text = e.time .. "  " .. e.text .. (e.n > 1 and ("  (x" .. e.n .. ")") or "")
local pd = Instance.new("UIPadding")
pd.PaddingLeft, pd.PaddingRight, pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 14), UDim.new(0, 8), UDim.new(0, 5), UDim.new(0, 5)
pd.Parent = f
block(f, 2, e.color)
local bar = Instance.new("Frame")
bar.Position = UDim2.fromOffset(-14, -5)
bar.Size = UDim2.new(0, 4, 1, 10)
bar.BackgroundColor3 = e.color
bar.BorderSizePixel = 0
bar.Active = false
bar.Parent = f
f:SetAttribute("H", true)
f.Parent = P
table.insert(N.rows, f)
end
end
function N.open()
for _, e in ipairs(N.list) do e.seen = true end
N.unread = 0
N.refresh()
end
end
do
addHeader(settingsP, "SOUND")
local sfxBtn
sfxBtn = addAction(settingsP, "UI Sounds: " .. (SETTINGS.sfx and "ON" or "OFF"), function()
SETTINGS.sfx = not SETTINGS.sfx
store.set("sfx", SETTINGS.sfx)
sfxBtn.Text = "UI Sounds: " .. (SETTINGS.sfx and "ON" or "OFF")
sfx("click")
end)
local toastBtn
toastBtn = addAction(settingsP, "Toasts: " .. (SETTINGS.toasts and "ON" or "OFF"), function()
SETTINGS.toasts = not SETTINGS.toasts
store.set("toasts", SETTINGS.toasts)
toastBtn.Text = "Toasts: " .. (SETTINGS.toasts and "ON" or "OFF")
end)
addStepper(settingsP, "SFX Volume", 0, 1, 0.1, SETTINGS.vol, function(v)
SETTINGS.vol = v
store.set("sfxVol", v)
end)
addHeader(settingsP, "MENU")
MOB.sTr = addStepper(settingsP, "Menu Transparency", 0, 0.8, 0.1, store.get("menuTrans", 0), function(v)
main.BackgroundTransparency = v
MOB.saveSoon("menuTrans", v) -- v38.02: now saved
end)
main.BackgroundTransparency = store.get("menuTrans", 0)
addStepper(settingsP, "Menu Size", 0.6, 1.5, 0.1, store.get("menuSize", 1), function(v)
MOB.userScale = v
store.set("menuSize", v)
if MOB.forceFit then MOB.forceFit() end
end)
addAction(settingsP, "Reset Menu Position", function()
main.Position = UDim2.fromScale(0.5, 0.5)
end)
do -- v37.93 UNLIMITED (Settings tab): enter the key, then every slider in the whole menu has no limit
MOB.limHooks = MOB.limHooks or {}
local KEY = "HHRC_CAUTION"
local unlocked = MOB.limAllKey
local ubtn
local function uApply(on, quiet)
MOB.limAll = on
store.set("hhLimAllOn", on)
for _, h in ipairs(MOB.limHooks) do pcall(h) end
ubtn.Text = "Unlimited Mods: " .. (on and "ON (no limits anywhere)" or (unlocked and "OFF" or "LOCKED (enter key below)"))
if not quiet and MOB.toast then MOB.toast(on and "CAUTION: every mod is unlimited now" or "Limits back to normal", on and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(255, 200, 120)) end
end
addHeader(settingsP, "UNLIMITED")
addLabel(settingsP, "CAUTION: removes the limit on every slider in the whole menu (every mod, every tab). Type the key in the box and press Enter to turn it on. How to get key? In the discord at \"Extra Games Overwrite\". After that the button switches it on / off. Hold + or - and it speeds up. Turning it off puts everything back inside the normal limits. Crazy values can break mods, kick you or crash the game, so use it carefully.")
ubtn = addAction(settingsP, "Unlimited Mods: LOCKED (enter key below)", function()
if not unlocked then
if MOB.toast then MOB.toast("Key needed. How to get key? In the discord at \"Extra Games Overwrite\".", Color3.fromRGB(255, 200, 120)) end
return
end
uApply(not MOB.limAll)
end)
local ubox = makeBox(settingsP, "Enter key, then press Enter")
if unlocked then uApply(MOB.limAll, true) end -- v37.93: restore the saved state (button text)
ubox.FocusLost:Connect(function(enter)
if not enter then return end
if (ubox.Text:gsub("%s", "")) == KEY then
unlocked = true
MOB.limAllKey = true
store.set("hhLimAllKey", true) -- v37.93: key saved
ubox.Text = ""
uApply(true)
else
ubox.Text = ""
if MOB.toast then MOB.toast("Wrong key", Color3.fromRGB(255, 120, 120)) end
end
end)
end
addHeader(settingsP, "SCRIPT")
addLabel(settingsP, "Shut Off Script turns every toggle off, undoes the changes the menu made, and removes the menu completely. To use it again, run the script again.")
local function unload(keepGui) -- v36.43: keepGui = update lock: everything is shut off but the window stays up
if unloaded then return end
unloaded = true
sfx("close")
for _, t in ipairs(activeToggles) do
if t.on and t.offFn then pcall(t.offFn) end
t.on = false
end
for _, fn in ipairs(shutdownHooks) do pcall(fn) end
pcall(stopAnim)
pcall(stopFly)
pcall(function() RunService:UnbindFromRenderStep("HH_Aimbot") end)
pcall(function() RunService:UnbindFromRenderStep("HH_AutoShootAim") end)
if respawnConn then respawnConn:Disconnect() respawnConn = nil end
if ghostChar then
pcall(function() ghostChar:Destroy() end)
ghostChar = nil
end
local bp = player:FindFirstChildOfClass("Backpack")
for _, n in ipairs(ownedOrder) do
if bp and bp:FindFirstChild(n) then bp[n]:Destroy() end
if player.Character and player.Character:FindFirstChild(n) then player.Character[n]:Destroy() end
end
workspace.Gravity = 196.2
setGhost(0)
local h = getHum()
if h then
h.UseJumpPower = true
h.WalkSpeed = 16
h.JumpPower = 50
h.PlatformStand = false
end
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CameraType = Enum.CameraType.Custom
if h then cam.CameraSubject = h end
player.CameraMaxZoomDistance = 128
player.CameraMode = Enum.CameraMode.Classic
Lighting.Brightness = lightOrig.Brightness
Lighting.Ambient = lightOrig.Ambient
Lighting.OutdoorAmbient = lightOrig.OutdoorAmbient
Lighting.GlobalShadows = lightOrig.GlobalShadows
Lighting.FogEnd = lightOrig.FogEnd
for _, c in ipairs(Lighting:GetChildren()) do
if c.Name:sub(1, 3) == "HH_" then c:Destroy() end
end
cc:Destroy()
local snd = SoundService:FindFirstChild("HH_Music")
if snd then snd:Destroy() end
if keepGui then
gui.Name = "HehUpdate" -- renamed so cleanGuis leaves it alone
MOB.cleanGuis()
else
MOB.cleanGuis()
for _, c in ipairs(MOB.uiConns) do pcall(function() c:Disconnect() end) end
MOB.uiConns = {}
gui:Destroy()
end
end
_G.HH_UNLOAD = unload
MOB.unload = unload
local armed = false
local offBtn
offBtn = addAction(settingsP, "Shut Off Script", function()
if not armed then
armed = true
sfx("error", 1)
offBtn.Text = "Tap again to confirm"
offBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
task.delay(3, function()
if not unloaded and armed then
armed = false
offBtn.Text = "Shut Off Script"
offBtn.BackgroundColor3 = OFF
end
end)
return
end
unload()
end)
end
do -- MORE VISUAL
local TS = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local function getCam() return workspace.CurrentCamera end
local function fx(class, name, props)
local o = Lighting:FindFirstChild(name)
if not o then
o = Instance.new(class)
o.Name = name
o.Parent = Lighting
end
for k, v in pairs(props or {}) do o[k] = v end
return o
end
local function killFx(name)
local o = Lighting:FindFirstChild(name)
if o then o:Destroy() end
end
addHeader(visualP, "COLOR FILTERS")
addToggle(visualP, "Night Vision", function()
fx("ColorCorrectionEffect", "HH_NightVision", { TintColor = Color3.fromRGB(120, 255, 130), Brightness = 0.22, Contrast = 0.35, Saturation = -0.4 })
fx("BloomEffect", "HH_NightVisionBloom", { Intensity = 0.8, Size = 24, Threshold = 0.9 })
end, function()
killFx("HH_NightVision") killFx("HH_NightVisionBloom")
end)
addToggle(visualP, "Noir (black & white)", function()
fx("ColorCorrectionEffect", "HH_Noir", { Saturation = -1, Contrast = 0.3, Brightness = -0.02 })
end, function() killFx("HH_Noir") end)
addToggle(visualP, "Sepia", function()
fx("ColorCorrectionEffect", "HH_Sepia", { TintColor = Color3.fromRGB(255, 220, 165), Saturation = -0.45, Contrast = 0.12 })
end, function() killFx("HH_Sepia") end)
addToggle(visualP, "Neon Night Glow", function()
fx("ColorCorrectionEffect", "HH_NeonNight", { Saturation = 0.7, Contrast = 0.25, Brightness = -0.03, TintColor = Color3.fromRGB(230, 210, 255) })
fx("BloomEffect", "HH_NeonNightBloom", { Intensity = 1.3, Size = 40, Threshold = 0.7 })
end, function() killFx("HH_NeonNight") killFx("HH_NeonNightBloom") end)
addToggle(visualP, "Inverted Colors", function()
fx("ColorCorrectionEffect", "HH_Invert", { TintColor = Color3.fromRGB(80, 255, 255), Saturation = -0.2, Contrast = 0.6, Brightness = 0.1 })
end, function() killFx("HH_Invert") end)
addToggle(visualP, "Rainbow Screen Tint", function()
local c = fx("ColorCorrectionEffect", "HH_RainbowTint", { Saturation = 0.2 })
RunService:BindToRenderStep("HH_RainbowTint", Enum.RenderPriority.Last.Value, function()
c.TintColor = Color3.fromHSV((os.clock() * 0.1) % 1, 0.35, 1)
end)
end, function()
pcall(function() RunService:UnbindFromRenderStep("HH_RainbowTint") end)
killFx("HH_RainbowTint")
end)
local mbConn
addToggle(visualP, "Motion Blur (speed based)", function()
local blur = fx("BlurEffect", "HH_MotionBlur", { Size = 0 })
if mbConn then mbConn:Disconnect() end
mbConn = RunService.RenderStepped:Connect(function()
local r = getRoot()
if not r then return end
local want = math.clamp((r.AssemblyLinearVelocity.Magnitude - 30) * 0.18, 0, 22)
blur.Size = blur.Size + (want - blur.Size) * 0.15
end)
end, function()
if mbConn then mbConn:Disconnect() mbConn = nil end
killFx("HH_MotionBlur")
end)
addHeader(visualP, "SCREEN OVERLAYS")
local overlay = Instance.new("Frame")
overlay.Name = "HH_Overlays"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundTransparency = 1
overlay.Active = false
overlay.ZIndex = 0
overlay.Parent = gui
local vigFrames = {}
local function vigEdge(anchor, pos, size, rot)
local f = Instance.new("Frame")
f.AnchorPoint, f.Position, f.Size = anchor, pos, size
f.BackgroundColor3 = BLACK
f.BorderSizePixel = 0
f.Active = false
local g = Instance.new("UIGradient")
g.Rotation = rot
g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
g.Parent = f
f.Parent = overlay
table.insert(vigFrames, f)
end
addToggle(visualP, "Vignette (dark edges)", function()
for _, f in ipairs(vigFrames) do f:Destroy() end
vigFrames = {}
vigEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.22), 90)
vigEdge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.22), -90)
vigEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), 0)
vigEdge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.16, 1), 180)
end, function()
for _, f in ipairs(vigFrames) do f:Destroy() end
vigFrames = {}
end)
local bars = {}
addToggle(visualP, "Cinematic Bars (letterbox)", function()
for _, f in ipairs(bars) do f:Destroy() end
bars = {}
for i = 1, 2 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0, i - 1)
f.Position = UDim2.fromScale(0, i - 1)
f.Size = UDim2.fromScale(1, 0)
f.BackgroundColor3 = BLACK
f.BorderSizePixel = 0
f.Active = false
f.Parent = overlay
TS:Create(f, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, 0.11) }):Play()
bars[i] = f
end
end, function()
for _, f in ipairs(bars) do f:Destroy() end
bars = {}
end)
local flashFrame
local flashConn
addToggle(visualP, "Thunderstorm (lightning flashes)", function()
if flashFrame then flashFrame:Destroy() end
flashFrame = Instance.new("Frame")
flashFrame.Size = UDim2.fromScale(1, 1)
flashFrame.BackgroundColor3 = Color3.fromRGB(235, 240, 255)
flashFrame.BackgroundTransparency = 1
flashFrame.BorderSizePixel = 0
flashFrame.Active = false
flashFrame.Parent = overlay
local nextAt = os.clock() + 3
if flashConn then flashConn:Disconnect() end
flashConn = RunService.Heartbeat:Connect(function()
if os.clock() < nextAt or not flashFrame then return end
nextAt = os.clock() + 4 + math.random() * 7
task.spawn(function()
for _ = 1, math.random(1, 3) do
flashFrame.BackgroundTransparency = 0.45
TS:Create(flashFrame, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
task.wait(0.1 + math.random() * 0.15)
end
end)
end)
end, function()
if flashConn then flashConn:Disconnect() flashConn = nil end
if flashFrame then flashFrame:Destroy() flashFrame = nil end
end)
addHeader(visualP, "WEATHER")
local WEATHERS = { "Off", "Rain", "Snow", "Fireflies", "Sakura Petals", "Embers", "Confetti" }
local wIdx = 1
local wPart, wConn
local function stopWeather()
if wConn then wConn:Disconnect() wConn = nil end
if wPart then wPart:Destroy() wPart = nil end
end
local function startWeather(kind)
stopWeather()
if kind == "Off" then return end
wPart = Instance.new("Part")
wPart.Name = "HH_Weather"
wPart.Anchored, wPart.CanCollide, wPart.CanQuery, wPart.CanTouch = true, false, false, false
wPart.Transparency = 1
wPart.Size = Vector3.new(90, 1, 90)
wPart.Parent = workspace
local pe = MOB.pe()
pe.Parent = wPart
local yOff = 40
if kind == "Rain" then
pe.Rate, pe.Lifetime, pe.Speed = 700, NumberRange.new(0.9, 1.1), NumberRange.new(85, 95)
pe.Size = NumberSequence.new(0.35)
pe.Color = ColorSequence.new(Color3.fromRGB(170, 200, 255))
pe.Transparency = NumberSequence.new(0.35)
pe.EmissionDirection = Enum.NormalId.Bottom
pe.Orientation = Enum.ParticleOrientation.VelocityParallel
pe.Acceleration = Vector3.new(0, -40, 0)
elseif kind == "Snow" then
pe.Rate, pe.Lifetime, pe.Speed = 260, NumberRange.new(7, 9), NumberRange.new(5, 9)
pe.Size = NumberSequence.new(0.35)
pe.Color = ColorSequence.new(Color3.new(1, 1, 1))
pe.EmissionDirection = Enum.NormalId.Bottom
pe.SpreadAngle = Vector2.new(25, 25)
pe.RotSpeed = NumberRange.new(-60, 60)
pe.Acceleration = Vector3.new(2, 0, 1)
elseif kind == "Fireflies" then
yOff = 6
wPart.Size = Vector3.new(70, 14, 70)
pe.Rate, pe.Lifetime, pe.Speed = 22, NumberRange.new(4, 7), NumberRange.new(0.5, 2)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(220, 255, 110), Color3.fromRGB(120, 255, 160))
pe.LightEmission = 1
pe.LightInfluence = 0
pe.SpreadAngle = Vector2.new(180, 180)
elseif kind == "Sakura Petals" then
pe.Rate, pe.Lifetime, pe.Speed = 70, NumberRange.new(8, 11), NumberRange.new(3, 6)
pe.Size = NumberSequence.new(0.45)
pe.Color = ColorSequence.new(Color3.fromRGB(255, 185, 215), Color3.fromRGB(255, 220, 235))
pe.EmissionDirection = Enum.NormalId.Bottom
pe.SpreadAngle = Vector2.new(35, 35)
pe.RotSpeed = NumberRange.new(-120, 120)
pe.Rotation = NumberRange.new(0, 360)
pe.Acceleration = Vector3.new(4, 0, 2)
elseif kind == "Embers" then
yOff = 2
wPart.Size = Vector3.new(80, 2, 80)
pe.Rate, pe.Lifetime, pe.Speed = 90, NumberRange.new(3, 5), NumberRange.new(6, 12)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 70, 20))
pe.LightEmission = 1
pe.EmissionDirection = Enum.NormalId.Top
pe.SpreadAngle = Vector2.new(30, 30)
else -- Confetti
pe.Rate, pe.Lifetime, pe.Speed = 120, NumberRange.new(6, 8), NumberRange.new(4, 9)
pe.Size = NumberSequence.new(0.4)
pe.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 210, 60)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 220, 120)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 160, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 90, 255)),
})
pe.EmissionDirection = Enum.NormalId.Bottom
pe.SpreadAngle = Vector2.new(30, 30)
pe.RotSpeed = NumberRange.new(-200, 200)
pe.Rotation = NumberRange.new(0, 360)
end
wConn = RunService.RenderStepped:Connect(function()
local c = getCam()
if c and wPart then wPart.CFrame = CFrame.new(c.CFrame.Position + Vector3.new(0, yOff, 0)) end
end)
end
local weatherBtn
weatherBtn = addAction(visualP, "Weather: Off (tap to change)", function()
wIdx = wIdx % #WEATHERS + 1
weatherBtn.Text = "Weather: " .. WEATHERS[wIdx] .. " (tap to change)"
startWeather(WEATHERS[wIdx])
end)
table.insert(shutdownHooks, stopWeather)
addHeader(visualP, "WORLD MOOD")
local fogOrig = { Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd, Lighting.Ambient, Lighting.OutdoorAmbient }
local MOODS = {
{ "Off" },
{ "Toxic", Color3.fromRGB(110, 255, 90), Color3.fromRGB(40, 90, 30) },
{ "Blood Moon", Color3.fromRGB(255, 50, 40), Color3.fromRGB(90, 15, 15) },
{ "Frozen", Color3.fromRGB(170, 235, 255), Color3.fromRGB(60, 90, 120) },
{ "Dusk Purple", Color3.fromRGB(190, 120, 255), Color3.fromRGB(60, 30, 100) },
{ "Golden", Color3.fromRGB(255, 205, 110), Color3.fromRGB(110, 80, 30) },
}
local mIdx = 1
local function resetMood()
Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = fogOrig[1], fogOrig[2], fogOrig[3]
Lighting.Ambient, Lighting.OutdoorAmbient = fogOrig[4], fogOrig[5]
end
local moodBtn
moodBtn = addAction(visualP, "World Mood: Off (tap to change)", function()
mIdx = mIdx % #MOODS + 1
local m = MOODS[mIdx]
moodBtn.Text = "World Mood: " .. m[1] .. " (tap to change)"
if m[1] == "Off" then
resetMood()
else
Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = m[2], 20, 350
Lighting.Ambient, Lighting.OutdoorAmbient = m[3], m[3]
end
end)
table.insert(shutdownHooks, resetMood)
local TIMES = { { "Dawn", 6 }, { "Noon", 12 }, { "Sunset", 18 }, { "Midnight", 0 } }
local tIdx = 0
local timeBtn
timeBtn = addAction(visualP, "Quick Time: tap to cycle", function()
tIdx = tIdx % #TIMES + 1
Lighting.ClockTime = TIMES[tIdx][2]
timeBtn.Text = "Quick Time: " .. TIMES[tIdx][1] .. " (tap to cycle)"
end)
local starSave
addToggle(visualP, "Starry Sky (more stars)", function()
local sky = Lighting:FindFirstChildOfClass("Sky")
if not sky then
sky = Instance.new("Sky")
sky.Name = "HH_Sky"
sky.Parent = Lighting
end
starSave = { sky = sky, n = sky.StarCount }
sky.StarCount = 5000
Lighting.ClockTime = 0
end, function()
if starSave and starSave.sky and starSave.sky.Parent then starSave.sky.StarCount = starSave.n end
starSave = nil
local made = Lighting:FindFirstChild("HH_Sky")
if made then made:Destroy() end
end)
addHeader(visualP, "BODY / LIGHT SHOW")
local hlObj, hlConn
addToggle(visualP, "Rainbow Outline (self)", function()
if hlConn then hlConn:Disconnect() end
if hlObj then hlObj:Destroy() end
local c = activeChar()
if not c then return end
hlObj = Instance.new("Highlight")
hlObj.Name = "HH_SelfOutline"
hlObj.FillTransparency = 1
hlObj.OutlineTransparency = 0
hlObj.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hlObj.Parent = c
hlConn = RunService.Heartbeat:Connect(function()
if hlObj then hlObj.OutlineColor = Color3.fromHSV((os.clock() * 0.3) % 1, 1, 1) end
end)
end, function()
if hlConn then hlConn:Disconnect() hlConn = nil end
if hlObj then hlObj:Destroy() hlObj = nil end
end)
local discoPart, discoConn
addToggle(visualP, "Disco Lights", function()
if discoConn then discoConn:Disconnect() end
if discoPart then discoPart:Destroy() end
discoPart = Instance.new("Part")
discoPart.Name = "HH_Disco"
discoPart.Anchored, discoPart.CanCollide, discoPart.CanQuery, discoPart.CanTouch = true, false, false, false
discoPart.Transparency = 1
discoPart.Size = Vector3.new(1, 1, 1)
discoPart.Parent = workspace
local lights = {}
for i = 1, 3 do
local a = Instance.new("Attachment")
a.Parent = discoPart
local l = Instance.new("PointLight")
l.Range, l.Brightness, l.Shadows = 32, 4, false
l.Parent = a
lights[i] = { a = a, l = l }
end
discoConn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if not r or not discoPart then return end
discoPart.CFrame = CFrame.new(r.Position)
local t = os.clock()
for i, v in ipairs(lights) do
local ang = t * (1.4 + i * 0.35) + i * 2.1
v.a.Position = Vector3.new(math.cos(ang) * 9, 5 + math.sin(t * 2 + i) * 2, math.sin(ang) * 9)
v.l.Color = Color3.fromHSV((t * 0.4 + i / 3) % 1, 1, 1)
end
end)
end, function()
if discoConn then discoConn:Disconnect() discoConn = nil end
if discoPart then discoPart:Destroy() discoPart = nil end
end)
local ringPart, ringConn
addToggle(visualP, "Glow Ring Under Feet", function()
if ringConn then ringConn:Disconnect() end
if ringPart then ringPart:Destroy() end
ringPart = Instance.new("Part")
ringPart.Name = "HH_FeetRing"
ringPart.Shape = Enum.PartType.Cylinder
ringPart.Anchored, ringPart.CanCollide, ringPart.CanQuery, ringPart.CanTouch = true, false, false, false
ringPart.CastShadow = false
ringPart.Material = Enum.Material.Neon
ringPart.Transparency = 0.25
ringPart.Size = Vector3.new(0.15, 6, 6)
ringPart.Parent = workspace
ringConn = RunService.Heartbeat:Connect(function()
local r, h = getRoot(), getHum()
if not r or not ringPart then return end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { activeChar(), player.Character, ringPart }
local hit = workspace:Raycast(r.Position, Vector3.new(0, -12, 0), rp)
local y = hit and hit.Position.Y + 0.1 or (r.Position.Y - (h and h.HipHeight or 2) - 2.9)
ringPart.CFrame = CFrame.new(r.Position.X, y, r.Position.Z) * CFrame.Angles(0, os.clock() * 2, math.rad(90))
ringPart.Color = Color3.fromHSV((os.clock() * 0.25) % 1, 0.9, 1)
end)
end, function()
if ringConn then ringConn:Disconnect() ringConn = nil end
if ringPart then ringPart:Destroy() ringPart = nil end
end)
addHeader(visualP, "CAMERA FX")
local CAM = { tilt = 0, bob = false, sway = 0 }
local camBound = false
local function camBind()
if camBound then return end
camBound = true
RunService:BindToRenderStep("HH_CamFx", Enum.RenderPriority.Camera.Value + 1, function()
local c = getCam()
local r = getRoot()
if not c then return end
local roll = math.rad(CAM.tilt)
local px, py = 0, 0
if CAM.bob and r then
local sp = Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z).Magnitude
local k = math.clamp(sp / 16, 0, 2)
local t = os.clock() * 9
px, py = math.sin(t * 0.5) * 0.06 * k, math.abs(math.sin(t * 0.5)) * 0.08 * k
end
if CAM.sway > 0 then
roll += math.sin(os.clock() * 0.8) * math.rad(CAM.sway)
end
c.CFrame = c.CFrame * CFrame.new(px, py, 0) * CFrame.Angles(0, 0, roll)
end)
end
local function camUnbindIfIdle()
if CAM.tilt == 0 and not CAM.bob and CAM.sway == 0 and camBound then
pcall(function() RunService:UnbindFromRenderStep("HH_CamFx") end)
camBound = false
end
end
addStepper(visualP, "Camera Tilt (deg)", -45, 45, 5, 0, function(v) CAM.tilt = v camBind() camUnbindIfIdle() end)
addStepper(visualP, "Camera Sway (deg)", 0, 10, 1, 0, function(v) CAM.sway = v camBind() camUnbindIfIdle() end)
addToggle(visualP, "Head Bob (walking)", function() CAM.bob = true camBind() end, function() CAM.bob = false camUnbindIfIdle() end)
table.insert(shutdownHooks, function()
pcall(function() RunService:UnbindFromRenderStep("HH_CamFx") end)
pcall(function() RunService:UnbindFromRenderStep("HH_RainbowTint") end)
camBound = false
if overlay then overlay:Destroy() end
end)
end
do -- MORE FUN
local TS = game:GetService("TweenService")
local function emitterToggle(name, build)
local pe
addToggle(funP, name, function()
if pe then pe:Destroy() end
local r = getRoot()
if not r then return end
pe = MOB.pe()
pe.Name = "HH_Aura"
build(pe)
pe.Parent = r
end, function()
if pe then pe:Destroy() pe = nil end
end)
end
addHeader(funP, "AURAS")
emitterToggle("Ice Aura", function(pe)
pe.Rate, pe.Lifetime, pe.Speed = 40, NumberRange.new(1.2, 2), NumberRange.new(1, 3)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(110, 190, 255))
pe.LightEmission = 0.6
pe.SpreadAngle = Vector2.new(180, 180)
pe.RotSpeed = NumberRange.new(-90, 90)
end)
emitterToggle("Electric Sparks", function(pe)
pe.Rate, pe.Lifetime, pe.Speed = 60, NumberRange.new(0.2, 0.45), NumberRange.new(10, 22)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(150, 220, 255), Color3.fromRGB(255, 255, 255))
pe.LightEmission = 1
pe.SpreadAngle = Vector2.new(180, 180)
pe.Orientation = Enum.ParticleOrientation.VelocityParallel
end)
emitterToggle("Galaxy Dust", function(pe)
pe.Rate, pe.Lifetime, pe.Speed = 50, NumberRange.new(2, 3.5), NumberRange.new(0.5, 2)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(160, 90, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(70, 130, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 220)) })
pe.LightEmission = 1
pe.SpreadAngle = Vector2.new(180, 180)
end)
emitterToggle("Floating Hearts", function(pe)
pe.Rate, pe.Lifetime, pe.Speed = 6, NumberRange.new(2, 3), NumberRange.new(2, 4)
pe.Size = NumberSequence.new(0.9)
pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
pe.Color = ColorSequence.new(Color3.fromRGB(255, 90, 150), Color3.fromRGB(255, 160, 200))
pe.LightEmission = 0.6
pe.EmissionDirection = Enum.NormalId.Top
pe.SpreadAngle = Vector2.new(25, 25)
pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
end)
emitterToggle("Bubbles", function(pe)
pe.Rate, pe.Lifetime, pe.Speed = 14, NumberRange.new(2.5, 4), NumberRange.new(1.5, 3)
pe.Size = NumberSequence.new(0.7)
pe.Color = ColorSequence.new(Color3.fromRGB(190, 235, 255))
pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
pe.EmissionDirection = Enum.NormalId.Top
pe.SpreadAngle = Vector2.new(40, 40)
pe.Acceleration = Vector3.new(0, 1.5, 0)
end)
addHeader(funP, "ACCESSORIES")
local halo
addToggle(funP, "Halo", function()
if halo then halo:Destroy() end
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if not head then return end
halo = Instance.new("Part")
halo.Name = "HH_Halo"
halo.Shape = Enum.PartType.Cylinder
halo.Size = Vector3.new(0.15, 2.6, 2.6)
halo.Material = Enum.Material.Neon
halo.Color = Color3.fromRGB(255, 230, 120)
halo.CanCollide, halo.CanQuery, halo.CanTouch, halo.Massless = false, false, false, true
halo.CastShadow = false
local w = Instance.new("Weld")
w.Part0, w.Part1 = head, halo
w.C0 = CFrame.new(0, 1.35, 0) * CFrame.Angles(0, 0, math.rad(90))
w.Parent = halo
halo.Parent = c
local gl = Instance.new("PointLight")
gl.Color, gl.Range, gl.Brightness = Color3.fromRGB(255, 230, 120), 10, 1.5
gl.Parent = halo
local sp = MOB.pe()
sp.Rate = 10
sp.Lifetime = NumberRange.new(0.6, 1)
sp.Speed = NumberRange.new(0.5, 1.5)
sp.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
sp.Color = ColorSequence.new(Color3.fromRGB(255, 240, 160))
sp.LightEmission = 1
sp.Parent = halo
local stars = {}
for i = 1, 4 do
local st = Instance.new("Part")
st.Size = Vector3.new(0.28, 0.28, 0.28)
st.Material = Enum.Material.Neon
st.Color = Color3.new(1, 1, 1)
st.CanCollide, st.CanQuery, st.CanTouch, st.Massless, st.CastShadow = false, false, false, true, false
local sw = Instance.new("Weld")
sw.Part0, sw.Part1 = halo, st
sw.Parent = st
st.Parent = halo
stars[i] = sw
end
if MOB.haloConn then MOB.haloConn:Disconnect() end
MOB.haloConn = RunService.Heartbeat:Connect(function()
if not halo or not halo.Parent then return end
local t = os.clock()
w.C0 = CFrame.new(0, 1.35 + math.sin(t * 2) * 0.1, 0) * CFrame.Angles(math.sin(t * 1.3) * 0.06, 0, math.rad(90))
for i, sw in ipairs(stars) do
sw.C0 = CFrame.Angles(t * 2 + i * 1.571, 0, 0) * CFrame.new(0, 0, 1.3)
end
end)
end, function()
if MOB.haloConn then MOB.haloConn:Disconnect() MOB.haloConn = nil end
if halo then halo:Destroy() halo = nil end
end)
local wingParts, wingConn = {}, nil
local function clearWings()
if wingConn then wingConn:Disconnect() wingConn = nil end
for _, p in ipairs(wingParts) do p.part:Destroy() end
wingParts = {}
end
addToggle(funP, "Neon Wings (flapping)", function()
clearWings()
local c = activeChar()
local torso = c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso"))
if not torso then return end
for side = -1, 1, 2 do
for k = 1, 7 do
local p = Instance.new("Part")
p.Name = "HH_Wing"
p.Size = Vector3.new(0.12, 0.5, 1.2 + k * 0.25)
p.Material = Enum.Material.Neon
p.Color = ACCENT:Lerp(Color3.new(1, 1, 1), (k - 1) / 7)
p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
local w = Instance.new("Weld")
w.Part0, w.Part1 = torso, p
w.Parent = p
p.Parent = c
table.insert(wingParts, { part = p, weld = w, side = side, k = k })
end
end
wingConn = RunService.Heartbeat:Connect(function()
local flap = math.sin(os.clock() * 6) * 0.4
for _, v in ipairs(wingParts) do
if v.part.Parent then
local base = CFrame.new(v.side * 0.45, 0.4, 0.55) * CFrame.Angles(0, v.side * math.rad(35), v.side * (flap + 0.25))
v.weld.C0 = base * CFrame.new(v.side * v.k * 0.55, v.k * 0.12, 0) * CFrame.Angles(0, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
end
end
end)
end, clearWings)
local CUBE = { n = 6, radius = 5 }
local cubes, cubeConn = {}, nil
local function clearCubes()
if cubeConn then cubeConn:Disconnect() cubeConn = nil end
for _, p in ipairs(cubes) do p:Destroy() end
cubes = {}
end
local function startCubes()
clearCubes()
for i = 1, CUBE.n do
local p = Instance.new("Part")
p.Name = "HH_Cube"
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Size = Vector3.new(0.8, 0.8, 0.8)
p.Parent = workspace
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 0.3, 0), Vector3.new(0, -0.3, 0)
a0.Parent, a1.Parent = p, p
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.5
tr.LightEmission = 1
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = p
cubes[i] = p
end
cubeConn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if not r then return end
local t = os.clock()
for i, p in ipairs(cubes) do
local a = t * 1.8 + (i / #cubes) * math.pi * 2
local pos = r.Position + Vector3.new(math.cos(a) * CUBE.radius, math.sin(t * 2 + i) * 1.2, math.sin(a) * CUBE.radius)
p.CFrame = CFrame.new(pos) * CFrame.Angles(t, t * 1.3, 0)
p.Color = Color3.fromHSV((t * 0.2 + i / #cubes) % 1, 0.85, 1)
end
end)
end
local cubeT = addToggle(funP, "Orbiting Cubes (cosmetic)", startCubes, clearCubes)
addStepper(funP, "Cube Count", 2, 24, 2, CUBE.n, function(v) CUBE.n = v if cubeT.on then startCubes() end end)
addStepper(funP, "Cube Radius", 3, 20, 1, CUBE.radius, function(v) CUBE.radius = v end)
addHeader(funP, "JUMP / BODY")
local jumpConn, jumpHum
addToggle(funP, "Firework on Jump", function()
if jumpConn then jumpConn:Disconnect() end
jumpHum = getHum()
if not jumpHum then return end
jumpConn = jumpHum.Jumping:Connect(function(active)
if not active then return end
local r = getRoot()
if not r then return end
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
p.Size = Vector3.one
p.Position = r.Position - Vector3.new(0, 2.5, 0)
p.Parent = workspace
local pe = MOB.pe()
pe.Rate = 0
pe.Lifetime = NumberRange.new(0.5, 0.9)
pe.Speed = NumberRange.new(10, 22)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromHSV(math.random(), 0.8, 1), Color3.fromHSV(math.random(), 0.8, 1))
pe.LightEmission = 1
pe.SpreadAngle = Vector2.new(180, 180)
pe.Parent = p
pe:Emit(36)
Debris:AddItem(p, 1.5)
end)
end, function()
if jumpConn then jumpConn:Disconnect() jumpConn = nil end
end)
addStepper(funP, "Body Transparency", 0, 1, 0.1, 0, function(v) setGhost(v) end)
end
do -- MORE MOVE (non-mobile)
addHeader(moveP, "GRAVITY / SPEED / HOVER")
local gBtn
local GRAVS = { { "Moon", 32 }, { "Mars", 74 }, { "Earth", 196.2 }, { "Heavy", 400 } }
local gIdx = 3
gBtn = addAction(moveP, "Gravity Preset: Earth (tap to change)", function()
gIdx = gIdx % #GRAVS + 1
G.grav = GRAVS[gIdx][2]
workspace.Gravity = G.grav
gBtn.Text = "Gravity Preset: " .. GRAVS[gIdx][1] .. " (tap to change)"
end)
local MJ = { n = 3 }
local mjConn, mjLand, mjCount = nil, nil, 0
addToggle(moveP, "Multi Jump (extra air jumps)", function()
if mjConn then mjConn:Disconnect() end
mjCount = 0
mjConn = UIS.JumpRequest:Connect(function()
local h = getHum()
if not h then return end
if h.FloorMaterial ~= Enum.Material.Air then
mjCount = 0
elseif mjCount < MJ.n then
mjCount += 1
h:ChangeState(Enum.HumanoidStateType.Jumping)
local r = getRoot()
if r then
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, h.JumpPower, v.Z)
end
end
end)
end, function()
if mjConn then mjConn:Disconnect() mjConn = nil end
end)
addStepper(moveP, "Extra Jumps", 1, 10, 1, MJ.n, function(v) MJ.n = v end)
local hoverConn
addToggle(moveP, "Hover (freeze in air, keep walking)", function()
if hoverConn then hoverConn:Disconnect() end
hoverConn = RunService.Heartbeat:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h then return end
if h.FloorMaterial == Enum.Material.Air then
local v = r.AssemblyLinearVelocity
if v.Y < 0 then r.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z) end
end
end)
end, function()
if hoverConn then hoverConn:Disconnect() hoverConn = nil end
end)
local slideConn
addToggle(moveP, "Ice Skating (slippery ground)", function()
if slideConn then slideConn:Disconnect() end
local vel = Vector3.zero
slideConn = RunService.Heartbeat:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h or h.FloorMaterial == Enum.Material.Air then return end
local want = h.MoveDirection * h.WalkSpeed
vel = vel:Lerp(want, 0.04)
local cur = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(vel.X, cur.Y, vel.Z)
end)
end, function()
if slideConn then slideConn:Disconnect() slideConn = nil end
end)
local speedBtn
local SPEEDS = { 16, 24, 40, 70, 120, 200 }
local sIdx = 1
speedBtn = addAction(moveP, "Speed Preset: 16 (tap to change)", function()
sIdx = sIdx % #SPEEDS + 1
S.walk = SPEEDS[sIdx]
statsDirty = true
applyStats()
speedBtn.Text = "Speed Preset: " .. S.walk .. " (tap to change)"
end)
end
do -- MORE EXTRA (mini HUDs)
local Stats = game:GetService("Stats")
local hud = Instance.new("Frame")
hud.Name = "HH_MiniHud"
hud.AnchorPoint = Vector2.new(0, 0)
hud.Position = UDim2.new(0, 10, 0, 98)
hud.Size = UDim2.fromOffset(240, 0)
hud.AutomaticSize = Enum.AutomaticSize.Y
hud.BackgroundTransparency = 1
hud.Active = false
hud.ZIndex = 0
hud.Parent = gui
local lay = Instance.new("UIListLayout")
lay.Padding = UDim.new(0, 2)
lay.HorizontalAlignment = Enum.HorizontalAlignment.Left
lay.SortOrder = Enum.SortOrder.LayoutOrder
lay.Parent = hud
table.insert(shutdownHooks, function() hud:Destroy() end)
local order = 0
local function hudToggle(name, getText, interval)
local lbl, conn
order += 1
local myOrder = order
addToggle(extraP, name, function()
if lbl then lbl:Destroy() end
lbl = Instance.new("TextLabel")
lbl.LayoutOrder = myOrder
lbl.Size = UDim2.fromOffset(240, 20)
lbl.BackgroundColor3 = BLACK
lbl.BackgroundTransparency = 0.45
lbl.BorderSizePixel = 0
lbl.Font = FONT
lbl.TextSize = 15
lbl.TextColor3 = WHITE
lbl.Text = "..."
lbl.ZIndex = 0
lbl.Parent = hud
local acc = interval
if conn then conn:Disconnect() end
conn = RunService.Heartbeat:Connect(function(dt)
acc += dt
if acc < interval then return end
acc = 0
local ok, txt = pcall(getText)
if lbl and ok then lbl.Text = txt end
end)
end, function()
if conn then conn:Disconnect() conn = nil end
if lbl then lbl:Destroy() lbl = nil end
end)
end
addHeader(extraP, "MINI HUDS")
hudToggle("Coordinates HUD", function()
local r = getRoot()
if not r then return "XYZ: -" end
local p = r.Position
return string.format("XYZ  %d  %d  %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
end, 0.1)
hudToggle("Compass HUD", function()
local c = workspace.CurrentCamera
local look = c.CFrame.LookVector
local deg = (math.deg(math.atan2(-look.X, -look.Z)) + 360) % 360
local dirs = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
return string.format("%s  %d deg", dirs[math.floor((deg + 22.5) / 45) % 8 + 1], math.floor(deg))
end, 0.1)
hudToggle("Ping HUD", function()
local item = Stats.Network.ServerStatsItem["Data Ping"]
return string.format("Ping: %d ms", math.floor(item:GetValue()))
end, 0.5)
hudToggle("Player Count HUD", function()
return "Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers
end, 1)
local swStart = os.clock()
hudToggle("Stopwatch HUD", function()
local e = os.clock() - swStart
return string.format("Time %02d:%02d.%d", math.floor(e / 60), math.floor(e % 60), math.floor((e * 10) % 10))
end, 0.1)
addAction(extraP, "Reset Stopwatch", function() swStart = os.clock() end)
hudToggle("Height HUD (studs above ground)", function()
local r = getRoot()
if not r then return "Height: -" end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { activeChar(), player.Character }
local hit = workspace:Raycast(r.Position, Vector3.new(0, -2000, 0), rp)
return hit and string.format("Height: %d studs", math.floor(r.Position.Y - hit.Position.Y - 3)) or "Height: no ground"
end, 0.2)
addHeader(extraP, "UTILITY")
addAction(extraP, "Copy My Position", function()
local r = getRoot()
if not r then return end
local p = r.Position
local txt = string.format("Vector3.new(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
local env = getfenv()
local ok = pcall(function() env.setclipboard(txt) end)
if MOB.toast then MOB.toast(ok and "Position copied" or txt, Color3.fromRGB(110, 255, 140)) end
end)
addAction(extraP, "Sit Down / Stand Up", function()
local h = getHum()
if h then h.Sit = not h.Sit end
end)
addAction(extraP, "Face Camera Direction", function()
local r = getRoot()
local c = workspace.CurrentCamera
if r then
local look = Vector3.new(c.CFrame.LookVector.X, 0, c.CFrame.LookVector.Z)
if look.Magnitude > 0.01 then r.CFrame = CFrame.lookAt(r.Position, r.Position + look) end
end
end)
end
do -- MORE SETTINGS
addHeader(settingsP, "QUICK TOOLS")
addAction(settingsP, "Turn ALL Mods OFF", function()
for _, t in ipairs(activeToggles) do
if t.on and t.set then pcall(t.set, false) end
end
if MOB.toast then MOB.toast("All mods off", Color3.fromRGB(255, 200, 80)) end
end)
addAction(settingsP, "Reset Lighting + Camera", function()
pcall(function()
Lighting.Brightness = lightOrig.Brightness
Lighting.Ambient = lightOrig.Ambient
Lighting.OutdoorAmbient = lightOrig.OutdoorAmbient
Lighting.FogEnd = lightOrig.FogEnd
workspace.CurrentCamera.FieldOfView = 70
end)
end)
end
;(function()
local op = newTab("OP Mods")
do -- put the tab right after "Move"
local n, moveOrder = 0, 0
for _, c in ipairs(tabBar:GetChildren()) do
if c:IsA("TextButton") then
n += 2
c.LayoutOrder = n
if c.Name ~= "OP Mods" and c.Text == "Move" then moveOrder = n end
end
end
tabButtons["OP Mods"].Name = "OP Mods"
tabButtons["OP Mods"].LayoutOrder = moveOrder + 1
end
addHeader(op, "OP MODS")
addLabel(op, "Six heavy hitters. God Mode, Hero Mode and Eagle Vision are client-side: they change what your game shows and what your client does, and a server that checks damage or speed can still override them.")
addHeader(op, "1. GOD MODE")
addLabel(op, "Locks your health at max, blocks the Dead state and restores health the instant it drops. Works on games that deal damage on your client; server-side damage can still get through.")
local gConn, gHc, gHum
local function godStop()
if gConn then gConn:Disconnect() gConn = nil end
if gHc then gHc:Disconnect() gHc = nil end
if gHum and gHum.Parent then pcall(function() gHum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end) end
gHum = nil
end
addToggle(op, "God Mode", function()
godStop()
local c = player.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
if not h then return end
gHum = h
pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
gHc = h.HealthChanged:Connect(function()
if h.Health < h.MaxHealth then h.Health = h.MaxHealth end
end)
gConn = RunService.Heartbeat:Connect(function()
if h.Parent and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
end)
h.Health = h.MaxHealth
end, godStop)
addHeader(op, "2. HERO MODE")
addLabel(op, "One tap power-up: much faster running, higher jumps, a glowing aura and shockwave rings when you land from a big fall. Your old speed and jump come back when you turn it off.")
local HERO = { speed = 80, jump = 120 }
local heroPrev, heroPe, heroLight, heroConn
local function heroStop()
if heroConn then heroConn:Disconnect() heroConn = nil end
if heroPe then heroPe:Destroy() heroPe = nil end
if heroLight then heroLight:Destroy() heroLight = nil end
if heroPrev then
S.walk, S.jump = heroPrev[1], heroPrev[2]
heroPrev = nil
statsDirty = true
applyStats()
end
end
addToggle(op, "Hero Mode", function()
if heroConn then heroConn:Disconnect() heroConn = nil end
if heroPe then heroPe:Destroy() heroPe = nil end
if heroLight then heroLight:Destroy() heroLight = nil end
local r = getRoot()
if not r then return end
if not heroPrev then heroPrev = { S.walk, S.jump } end
S.walk, S.jump = HERO.speed, HERO.jump
statsDirty = true
applyStats()
heroPe = MOB.pe()
heroPe.Rate = 35
heroPe.Lifetime = NumberRange.new(0.6, 1.1)
heroPe.Speed = NumberRange.new(1, 4)
heroPe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
heroPe.Color = ColorSequence.new(ACCENT, WHITE)
heroPe.LightEmission = 1
heroPe.SpreadAngle = Vector2.new(180, 180)
heroPe.Parent = r
heroLight = Instance.new("PointLight")
heroLight.Color = ACCENT
heroLight.Range = 20
heroLight.Brightness = 2
heroLight.Parent = r
local wasAir, peak = false, 0
heroConn = RunService.Heartbeat:Connect(function()
local root, hum = getRoot(), getHum()
if not root or not hum then return end
local vy = root.AssemblyLinearVelocity.Y
if hum.FloorMaterial == Enum.Material.Air then
peak = math.min(peak, vy)
wasAir = true
else
if wasAir and peak < -45 then
local base = root.Position - Vector3.new(0, 2.8, 0)
MOB.flyRing(base, Vector3.yAxis, 22, ACCENT, 0.5)
MOB.flyRing(base, Vector3.yAxis, 38, WHITE, 0.65)
sfx("thud")
end
wasAir, peak = false, 0
end
end)
end, heroStop)
addStepper(op, "Hero Speed", 30, 200, 10, HERO.speed, function(v)
HERO.speed = v
if heroPrev then S.walk = v statsDirty = true applyStats() end
end)
addStepper(op, "Hero Jump Power", 80, 300, 20, HERO.jump, function(v)
HERO.jump = v
if heroPrev then S.jump = v statsDirty = true applyStats() end
end)
addHeader(op, "3. GROUND SLAM")
addLabel(op, "Press G (or the SLAM button): on the ground you leap up and crash down, in the air you dive straight down. The landing sends out shockwave rings, shakes the camera and throws loose parts around you. Parts only fly for other players if you own them.")
local SL = { power = 60, radius = 35 }
local slState, slT, slCd = 0, 0, 0
local slConn, slKey
local function slamShake(h)
task.spawn(function()
local t0 = os.clock()
while os.clock() - t0 < 0.35 and h.Parent do
h.CameraOffset = Vector3.new((math.random() - 0.5) * 1.4, (math.random() - 0.5) * 1.4, 0)
task.wait()
end
if h.Parent then h.CameraOffset = Vector3.zero end
end)
end
local function slamImpact(r, h)
local base = r.Position - Vector3.new(0, 2.8, 0)
MOB.flyRing(base, Vector3.yAxis, 18 + SL.radius * 0.6, ACCENT, 0.5)
MOB.flyRing(base, Vector3.yAxis, 10 + SL.radius * 0.3, WHITE, 0.35)
boom(base, 8)
slamShake(h)
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { activeChar(), player.Character }
ovp.MaxParts = 80
for _, p in ipairs(workspace:GetPartBoundsInRadius(base, SL.radius, ovp)) do
if not p.Anchored then
local m = p:FindFirstAncestorOfClass("Model")
if not (m and m:FindFirstChildOfClass("Humanoid")) then
local d = p.Position - base
d = d.Magnitude > 0.1 and d.Unit or Vector3.yAxis
pcall(function() p:ApplyImpulse((d + Vector3.new(0, 0.8, 0)) * p.AssemblyMass * SL.power) end)
end
end
end
end
local function slamPress()
local r, h = getRoot(), getHum()
if not r or not h or slState ~= 0 or os.clock() < slCd then return end
if h.FloorMaterial ~= Enum.Material.Air then
r.AssemblyLinearVelocity = Vector3.new(0, 95, 0)
slState, slT = 1, os.clock()
else
slState, slT = 2, os.clock()
end
sfx("ready", 0.8)
end
MOB.add("slam", "SLAM", slamPress)
addToggle(op, "Ground Slam (G / SLAM button)", function()
MOB.show("slam", true)
slState = 0
if slConn then slConn:Disconnect() end
if slKey then slKey:Disconnect() end
slKey = UIS.InputBegan:Connect(function(i, gp)
if not gp and i.KeyCode == Enum.KeyCode.G then slamPress() end
end)
slConn = RunService.Heartbeat:Connect(function(dt)
local r, h = getRoot(), getHum()
if not r or not h then return end
if slState == 1 and os.clock() - slT > 0.4 then slState, slT = 2, os.clock() end
if slState == 2 then
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X * 0.3, -230, v.Z * 0.3)
MOB.ModAnim.tilt("slam", true, 150, 0, dt, 9)
if h.FloorMaterial ~= Enum.Material.Air and os.clock() - slT > 0.12 then
slState, slCd = 0, os.clock() + 0.5
slamImpact(r, h)
end
else
MOB.ModAnim.tilt("slam", false, 0, 0, dt, 9)
end
end)
end, function()
MOB.show("slam", false)
slState = 0
if slConn then slConn:Disconnect() slConn = nil end
if slKey then slKey:Disconnect() slKey = nil end
end)
addStepper(op, "Slam Power", 20, 150, 10, SL.power, function(v) SL.power = v end)
addStepper(op, "Slam Radius", 15, 80, 5, SL.radius, function(v) SL.radius = v end)
addHeader(op, "4. EAGLE VISION")
addLabel(op, "Gold-tinted hawk sight: highlights every player through walls with name tags, boosts contrast and widens your view a little. Your old ESP setting and field of view come back when you turn it off.")
local EV = {}
local function eagleStop()
if EV.conn then EV.conn:Disconnect() EV.conn = nil end
if EV.cc then EV.cc:Destroy() EV.cc = nil end
if EV.fov then
workspace.CurrentCamera.FieldOfView = EV.fov
EV.fov = nil
end
if EV.esp ~= nil then
espOn = EV.esp
EV.esp = nil
refreshESP()
end
end
addToggle(op, "Eagle Vision", function()
if EV.conn then EV.conn:Disconnect() EV.conn = nil end
if EV.cc then EV.cc:Destroy() EV.cc = nil end
if EV.esp == nil then EV.esp = espOn end
if not EV.fov then EV.fov = workspace.CurrentCamera.FieldOfView end
espOn = true
refreshESP()
EV.cc = Instance.new("ColorCorrectionEffect")
EV.cc.Name = "HH_Eagle"
EV.cc.TintColor = Color3.fromRGB(255, 235, 190)
EV.cc.Saturation = -0.35
EV.cc.Contrast = 0.3
EV.cc.Parent = Lighting
local t = 0
EV.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
if t > 3 then
t = 0
refreshESP() -- picks up players who joined or respawned
end
local cam = workspace.CurrentCamera
cam.FieldOfView += (EV.fov + 10 - cam.FieldOfView) * (1 - math.exp(-6 * dt))
end)
end, eagleStop)
addHeader(op, "5. TELEKINESIS")
addLabel(op, "Click/tap loose parts to grab them, as many as you want: click another part to ADD it to your hold. Click the ground, sky or any fixed spot to THROW everything there. PC: scroll = push/pull, F = freeze, R = drop, G = formation, V = throw mode. Mobile: use the TK buttons. Throw modes: Throw, Smash (blast), Rail (pierces walls), Boomerang (flies back and you hold it again), Seeker (homes on your crosshair), Meteor (drops from the sky), Gravity Bomb (sucks in, then explodes), Shotgun (wide spread). Rapid Fire streams parts while you hold click. Force Orbit / Blast / Pull work on everything loose around you. Only unanchored parts that YOU own (your client has physics ownership, usually parts that are near you or that you touched) can be grabbed, pushed or floated.")
addLabel(op, "BOOMERANG UPGRADE: turn on \"TK Boomerang on every throw\" (or press N) and EVERY throw mode (Throw, Smash, Rail, Seeker, Meteor, Gravity Bomb, Shotgun, Volley, Homing Swarm) flies out, does its effect, then curves back to you and re-joins your hold or orbit with a gold trail. Press J (or the Recall button) to snap every part in flight back to you instantly. Boom Out Time = how long it flies before returning, Boomerang Curve = how wide the return arc swings, Catch Radius = how close counts as caught.")
addLabel(op, "Extras: parts now glide smoothly after your camera (Follow Speed), spread out for big parts, and fly straight instead of dropping (Gravity Drop toggle). Aim Assist snaps throws onto the NPC nearest your crosshair and leads moving targets, Aim Marker shows where the throw will land, Auto Grab pulls loose parts to you like a magnet. New throw modes: Volley (parts fire one after another) and Homing Swarm (every part chases the nearest NPC). New formations: Blade Fan, Twin Spire, Zigzag Bolt. v35.2 ADDS: BOOMERANG OP (always on: boomerangs sweep loose parts aside, home on NPCs on the way out, return 40% faster and pulse gold when caught; a returning part that is not within Return Distance (25 studs) of you for Return Timeout (2s) is released), Boomerang Storm throw mode, boomerang formations (Boomerang Loop / Storm / Twin / Halo), FOLLOW MOUSE (held parts and T-throws follow your cursor), and BUILD MODE (Q anchors + snaps what you hold, E unanchors the built part under your cursor or all built parts and picks them back up; Build Wall / Build Floor formations; Build Grid snaps). Anchoring is done on your client, so in most games only you will see anchored parts stay put. v35.1 ADDED: throw modes Chain Lightning (arcs between loose parts), Black Hole (pulls then explodes), Shockwave (3 expanding rings), Cluster Bomb (ring of mini blasts); formations Vortex, DNA Strand, Dragon, Orbital Rings, Sword Rain; and the TK MEGA POWER toggle (x2.5 throw speed). PC hotkeys: T = throw all, Y = Force Orbit on/off, U = Force Blast, H = grab everything in front.")
local TK = { dist = 20, cur = 20, power = 160, spin = 1.5, orbitR = 14, orbitRange = 60, orbitMax = 40, frozen = false, modeIdx = 1, formIdx = 1, lastCenter = Vector3.zero, center = Vector3.zero, follow = 16, assist = false, marker = false, auto = false, autoT = 0, straight = true, volleyGap = 0.05, boomAll = false, boomOut = 0.8, boomCurve = 0.5, catchR = 8, mega = false, chain = 6, mouse = false, build = false, grid = 4, built = {}, boomOP = true, retDist = 25, retTime = 2, retMode = 1, turret = false }
local TK_MODES = { "Throw", "Smash", "Rail", "Boomerang", "Seeker", "Meteor", "Gravity Bomb", "Shotgun", "Volley", "Homing Swarm", "Chain Lightning", "Black Hole", "Shockwave", "Cluster Bomb", "Boomerang Storm" }
local TK_RET = { "Curve Swing", "Straight Snap", "Spiral In", "Zigzag Dash", "Bounce Slingshot" }
local TK_FORMS = { "Cluster", "Ring", "Shield Wall", "Lance", "Halo", "Helix", "Tornado", "Cube", "Serpent", "Guardian Shell", "Angel Wings", "Crown", "Heart", "Infinity", "Atom", "Galaxy", "Rain Cloud", "Blade Fan", "Twin Spire", "Zigzag Bolt", "Vortex", "DNA Strand", "Dragon", "Orbital Rings", "Sword Rain", "Boomerang Loop", "Boomerang Storm", "Twin Boomerangs", "Boomerang Halo", "Build Wall", "Build Floor" }
local tkItems, tkFly, tkMode, tkT = {}, {}, "none", 0
local tkConn, tkBegan, tkEnded, tkWheel, tkHover, tkTag, tkA0, tkOrb
local tkTouches = {}
local tkZG = nil
local function tkZeroGOff()
if not tkZG then return end
for _, z in ipairs(tkZG) do pcall(function() z.vf:Destroy() z.att:Destroy() end) end
tkZG = nil
end
local function tkIgnore()
local l = {}
if player.Character then table.insert(l, player.Character) end
local a = activeChar()
if a and a ~= player.Character then table.insert(l, a) end
return l
end
local function tkIsChar(inst)
local m = inst
while m and m ~= workspace do
if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then return true end
m = m.Parent
end
return false
end
local tkNPCcache, tkNPCt = {}, 0
local function tkNPCs()
if os.clock() - tkNPCt < 0.35 then return tkNPCcache end
tkNPCt = os.clock()
local list, seen = {}, {}
local cam = workspace.CurrentCamera
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local ef = workspace:FindFirstChild("Enemies")
if ef then
for _, m in ipairs(ef:GetChildren()) do
local h = m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
local hrp = h and m:FindFirstChild("HumanoidRootPart")
if h and hrp and h.Health > 0 and (hrp.Position - cam.CFrame.Position).Magnitude < 600 then
seen[m] = true
table.insert(list, { hrp = hrp, hum = h })
end
end
end
for _, p in ipairs(workspace:GetPartBoundsInRadius(cam.CFrame.Position, 300, ovp)) do
local m = p.Parent
if m and m:IsA("Model") and not seen[m] then
seen[m] = true
local h = m:FindFirstChildOfClass("Humanoid")
local hrp = m:FindFirstChild("HumanoidRootPart")
if h and hrp and h.Health > 0 and not Players:GetPlayerFromCharacter(m) then
table.insert(list, { hrp = hrp, hum = h })
end
end
end
tkNPCcache = list
return list
end
local function tkNearestNPC(pos, range)
local best, bd = nil, range
for _, e in ipairs(tkNPCs()) do
if e.hrp.Parent and e.hum.Health > 0 then
local d = (e.hrp.Position - pos).Magnitude
if d < bd then best, bd = e.hrp, d end
end
end
return best
end
local function tkAssistAim(ray, aim)
if not TK.assist then return aim end
local best, bestAng = nil, math.rad(10)
local dir = ray.Direction.Unit
for _, e in ipairs(tkNPCs()) do
if e.hrp.Parent and e.hum.Health > 0 then
local v = e.hrp.Position - ray.Origin
if v.Magnitude > 3 then
local ang = math.acos(math.clamp(v.Unit:Dot(dir), -1, 1))
if ang < bestAng then best, bestAng = e.hrp, ang end
end
end
end
if best then
local fly = math.clamp((best.Position - ray.Origin).Magnitude / math.max(TK.power, 40), 0.05, 0.6)
return best.Position + best.AssemblyLinearVelocity * fly
end
return aim
end
local function tkPrep()
pcall(function() if setsimulationradius then setsimulationradius(1e9, 1e9) end end)
pcall(function()
if sethiddenproperty then
sethiddenproperty(player, "SimulationRadius", 1e9)
sethiddenproperty(player, "MaximumSimulationRadius", 1e9)
end
end)
pcall(function() player.MaximumSimulationRadius = 1e9 end)
end
local function tkOwned(root)
local ok, res = pcall(function()
if isnetworkowner then return isnetworkowner(root) end
return root.ReceiveAge == 0
end)
return ok and res == true
end
local function tkPickRay(ray)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = tkIgnore()
local res = workspace:Raycast(ray.Origin, ray.Direction * 2000, rp)
local part = res and res.Instance
local root = part and part.AssemblyRootPart
if not root or root.Anchored or tkIsChar(root) or root.Size.Magnitude > 150 or not tkOwned(root) then return nil, res end
return root, res
end
local function tkAimFromRay(ray)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = tkIgnore()
local res = workspace:Raycast(ray.Origin, ray.Direction * 2000, rp)
return tkAssistAim(ray, res and res.Position or (ray.Origin + ray.Direction * 400))
end
local function tkCenterRay()
local cam = workspace.CurrentCamera
if TK.mouse and UIS.MouseEnabled then -- v35.2: Follow Mouse aims at the cursor
local m = UIS:GetMouseLocation()
return cam:ViewportPointToRay(m.X, m.Y)
end
local vs = cam.ViewportSize
return cam:ViewportPointToRay(vs.X / 2, vs.Y / 2)
end
local function tkMarkerUpdate(show)
if not show then
if TK.mk then pcall(function() TK.mk:Destroy() end) TK.mk = nil end
return
end
local aim = tkAimFromRay(tkCenterRay())
if not (TK.mk and TK.mk.Parent) then
local p = Instance.new("Part")
p.Shape = Enum.PartType.Ball
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material, p.Color, p.Transparency = Enum.Material.Neon, ACCENT, 0.3
p.Size = Vector3.one
p.Position = aim
p.Parent = workspace
TK.mk = p
end
TK.mk.Position = TK.mk.Position:Lerp(aim, 0.6)
TK.mk.Size = Vector3.one * (1.1 + math.sin(tkT * 8) * 0.2)
end
local function tkShake(mag, dur)
local t0, c = os.clock(), nil
c = RunService.RenderStepped:Connect(function()
local a = 1 - (os.clock() - t0) / dur
if a <= 0 then c:Disconnect() return end
local cam = workspace.CurrentCamera
cam.CFrame = cam.CFrame * CFrame.Angles(math.rad((math.random() - 0.5) * mag * a), math.rad((math.random() - 0.5) * mag * a), 0)
end)
end
local function tkDome(pos, radius, col)
local p = Instance.new("Part")
p.Shape = Enum.PartType.Ball
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material, p.Color, p.Transparency = Enum.Material.Neon, col, 0.35
p.Size = Vector3.one
p.Position = pos
p.Parent = workspace
TS:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.one * radius * 2, Transparency = 1 }):Play()
Debris:AddItem(p, 0.6)
end
local function tkBlast(center, radius, power, inward)
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local seen, n = {}, 0
for _, p in ipairs(workspace:GetPartBoundsInRadius(center, radius, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not seen[root] and not tkIsChar(root) and tkOwned(root) then
seen[root] = true
n += 1
local d = root.Position - center
local dir = d.Magnitude > 0.5 and d.Unit or Vector3.yAxis
if inward then dir = -dir end
root.AssemblyLinearVelocity = dir * power + Vector3.new(0, power * 0.25, 0)
if n >= 150 then break end
end
end
return n
end
local function tkImpact(root, mode)
local pos = root.Position
if MOB.rip21 then MOB.rip21(pos, 16, 0.45, ACCENT) end
MOB.pixels(pos, Vector3.yAxis, 12, ACCENT, 30, 0.6)
sfx("pop", 0.9)
if mode == "Smash" or mode == "Meteor" then
local big = mode == "Meteor"
tkBlast(pos, big and 42 or 28, TK.power * (big and 1.1 or 0.7), false)
tkDome(pos, big and 45 or 30, big and Color3.fromRGB(255, 130, 60) or ACCENT)
if MOB.rip21 then MOB.rip21(pos, 40, 0.6, WHITE) end
MOB.pixels(pos, Vector3.yAxis, 24, WHITE, 60, 0.8)
tkShake(5, 0.35)
end
if mode == "Chain Lightning" then -- v35.1: zaps to nearby loose parts, blasting each one, then the next
local seen, cur = {}, pos
seen[root] = true
task.spawn(function()
for _ = 1, TK.chain do
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local best, bd
for _, p in ipairs(workspace:GetPartBoundsInRadius(cur, 36, ovp)) do
local rt = p.AssemblyRootPart
if rt and not seen[rt] and not rt.Anchored and not tkIsChar(rt) then
local dd = (rt.Position - cur).Magnitude
if not bd or dd < bd then best, bd = rt, dd end
end
end
if not best then break end
seen[best] = true
local a0p = Instance.new("Part")
a0p.Anchored, a0p.CanCollide, a0p.CanQuery, a0p.CanTouch, a0p.CastShadow = true, false, false, false, false
a0p.Material, a0p.Color, a0p.Transparency = Enum.Material.Neon, Color3.fromRGB(150, 220, 255), 0.1
local len = (best.Position - cur).Magnitude
a0p.Size = Vector3.new(0.35, 0.35, len)
a0p.CFrame = CFrame.lookAt(cur, best.Position) * CFrame.new(0, 0, -len / 2)
a0p.Parent = workspace
TS:Create(a0p, TweenInfo.new(0.3), { Transparency = 1 }):Play()
Debris:AddItem(a0p, 0.4)
if tkOwned(best) then
best.AssemblyLinearVelocity = (best.Position - cur).Unit * TK.power * 0.6 + Vector3.new(0, TK.power * 0.3, 0)
end
tkDome(best.Position, 8, Color3.fromRGB(150, 220, 255))
sfx("pop", 1.4)
cur = best.Position
task.wait(0.07)
end
end)
tkShake(3, 0.25)
end
if mode == "Black Hole" then -- v35.1: long strong pull, then a huge explosion
tkDome(pos, 20, Color3.fromRGB(120, 60, 220))
task.spawn(function()
for _ = 1, 14 do
tkBlast(pos, 60, TK.power * 0.45, true)
task.wait(0.08)
end
tkBlast(pos, 70, TK.power * 1.6, false)
tkDome(pos, 70, Color3.fromRGB(190, 120, 255))
if MOB.rip21 then MOB.rip21(pos, 70, 0.8, WHITE) end
tkShake(8, 0.5)
sfx("pop", 0.4)
end)
end
if mode == "Shockwave" then -- v35.1: three expanding rings that launch everything outward and up
task.spawn(function()
for k = 1, 3 do
tkBlast(pos, 25 + k * 14, TK.power * (0.5 + k * 0.2), false)
tkDome(pos, 25 + k * 14, k == 2 and WHITE or ACCENT)
if MOB.rip21 then MOB.rip21(pos, 30 + k * 16, 0.5, ACCENT) end
task.wait(0.12)
end
tkShake(6, 0.4)
end)
end
if mode == "Cluster Bomb" then -- v35.1: bursts into a ring of mini blasts
for k = 1, 6 do
local ang = k / 6 * math.pi * 2
local sp = pos + Vector3.new(math.cos(ang) * 14, 2, math.sin(ang) * 14)
task.delay(k * 0.07, function()
tkBlast(sp, 16, TK.power * 0.6, false)
tkDome(sp, 14, Color3.fromRGB(255, 150, 60))
sfx("pop", 1 + k * 0.1)
end)
end
tkShake(4, 0.3)
end
if mode == "Gravity Bomb" then
tkDome(pos, 26, WHITE)
task.spawn(function()
for _ = 1, 6 do
tkBlast(pos, 40, TK.power * 0.5, true)
task.wait(0.1)
end
tkBlast(pos, 40, TK.power * 1.2, false)
tkDome(pos, 42, ACCENT)
if MOB.rip21 then MOB.rip21(pos, 50, 0.7, WHITE) end
tkShake(6, 0.4)
sfx("pop", 0.5)
end)
end
end
local function tkAssist(it, target, dt)
local root = it.root
local dist = (target - root.Position).Magnitude
it.t = (it.t or 0) + dt
if it.t >= 0.3 then
it.t = 0
if it.lastDist and dist > 3 and dist > it.lastDist - 0.5 then
it.stuck = (it.stuck or 0) + 1
else
it.stuck = 0
end
it.lastDist = dist
end
if (it.stuck or 0) >= 2 or dist > 150 then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(root.Position:Lerp(target, math.min(1, dt * 14))) * root.CFrame.Rotation
end
end
local function tkClearShared()
if #tkItems > 0 then return end
if tkA0 then tkA0:Destroy() tkA0 = nil end
if tkOrb then for _, o in ipairs(tkOrb) do o:Destroy() end tkOrb = nil end
end
local function tkGrabRoot(root, idx, ccs)
local it = { root = root, fx = {}, ccs = ccs }
if not ccs then
it.ccs = { [root] = root.CanCollide }
local ok, parts = pcall(function() return root:GetConnectedParts(true) end)
if ok then
for _, q in ipairs(parts) do it.ccs[q] = q.CanCollide end
end
end
for q in pairs(it.ccs) do
if q.Parent then q.CanCollide = false end
end
local att = Instance.new("Attachment")
att.Name = "HH_TKAtt"
att.Parent = root
local al = Instance.new("AlignPosition")
al.Mode = Enum.PositionAlignmentMode.OneAttachment
al.Attachment0 = att
al.ApplyAtCenterOfMass = true
al.MaxForce = math.huge
al.MaxVelocity = 260
al.Responsiveness = 90
al.RigidityEnabled = false
al.Position = root.Position
al.Parent = root
task.delay(0.35, function()
if al.Parent then
al.MaxVelocity = math.huge
al.Responsiveness = 200
al.RigidityEnabled = true
end
end)
it.att, it.al = att, al
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = ACCENT, 12, 2
pl.Parent = root
table.insert(it.fx, pl)
local e = MOB.pe()
e.Rate = idx <= 10 and 30 or 8
e.Lifetime = NumberRange.new(0.4, 0.9)
e.Speed = NumberRange.new(1, 4)
e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
e.Color = ColorSequence.new(ACCENT, WHITE)
e.LightEmission = 1
e.Parent = root
table.insert(it.fx, e)
if idx <= 10 then
local hl = Instance.new("Highlight")
hl.Adornee = root
hl.FillColor, hl.OutlineColor = ACCENT, WHITE
hl.FillTransparency, hl.OutlineTransparency = 0.6, 0
hl.Parent = workspace
table.insert(it.fx, hl)
end
if idx <= 12 then
local ch = activeChar()
local torso = ch and (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"))
if torso and not (tkA0 and tkA0.Parent) then
tkA0 = Instance.new("Attachment")
tkA0.Position = Vector3.new(0, 0.3, 0)
tkA0.Parent = torso
end
if tkA0 and tkA0.Parent then
local bm = Instance.new("Beam")
bm.Attachment0, bm.Attachment1 = tkA0, att
bm.Width0, bm.Width1 = 0.3, 0.6
bm.Segments = 24
bm.FaceCamera = true
bm.LightEmission = 1
bm.Color = ColorSequence.new(WHITE, ACCENT)
bm.Transparency = NumberSequence.new(0.2, 0.35)
bm.Parent = tkA0.Parent
table.insert(it.fx, bm)
it.beam = bm
end
end
return it
end
local function tkCleanup(it)
for _, o in ipairs({ it.al, it.att }) do pcall(function() o:Destroy() end) end
for _, o in ipairs(it.fx) do pcall(function() o:Destroy() end) end
end
local function tkRestoreCC(f)
if f.ccs then
for q, v in pairs(f.ccs) do
if q.Parent then q.CanCollide = v end
end
end
end
local function tkRelease()
TK.vtok = (TK.vtok or 0) + 1
for _, it in ipairs(tkItems) do
tkCleanup(it)
tkRestoreCC(it)
end
tkItems, tkMode, TK.frozen = {}, "none", false
TK.sc = nil
tkMarkerUpdate(false)
tkClearShared()
end
local function tkLaunch(aim, only)
local mode = TK_MODES[TK.modeIdx]
local boom = TK.boomAll or mode == "Boomerang" or mode == "Boomerang Storm"
local list = only and { only } or tkItems
local n = #list
if mode == "Volley" and not only and n > 1 then
local q = {}
for _, it in ipairs(tkItems) do table.insert(q, it) end
tkItems, tkMode, TK.frozen = {}, "none", false
TK.sc = nil
TK.vtok = (TK.vtok or 0) + 1
local vt = TK.vtok
task.spawn(function()
for _, it in ipairs(q) do
if unloaded or TK.vtok ~= vt then break end
if it.root.Parent then
it.launched = true
tkLaunch(TK.assist and tkAimFromRay(tkCenterRay()) or aim, it)
task.wait(TK.volleyGap)
else
it.launched = true
tkCleanup(it)
end
end
for _, it in ipairs(q) do
if not it.launched then
tkCleanup(it)
tkRestoreCC(it)
end
end
end)
return
end
for _, it in ipairs(list) do
local root = it.root
tkCleanup(it)
if root.Parent then
local d = aim - root.Position
local dir = d.Magnitude > 1 and d.Unit or workspace.CurrentCamera.CFrame.LookVector
if mode == "Meteor" then
local start = aim + Vector3.new(math.random(-10, 10), 70, math.random(-10, 10))
root.CFrame = CFrame.new(start)
dir = (aim - start).Unit
if MOB.rip21 then MOB.rip21(aim + Vector3.new(0, 0.2, 0), 26, 0.9, Color3.fromRGB(255, 80, 60)) end
end
local vel = dir * TK.power * (TK.mega and 2.5 or 1) * (mode == "Rail" and 3 or mode == "Meteor" and 2.2 or 1)
if n > 1 or mode == "Shotgun" then
vel += Vector3.new(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100)) / 100 * (TK.power * (mode == "Shotgun" and 0.25 or mode == "Boomerang Storm" and 0.35 or 0.06))
end
root.AssemblyLinearVelocity = vel
root.AssemblyAngularVelocity = Vector3.new(math.random(-8, 8), math.random(-8, 8), math.random(-8, 8))
if TK.straight and mode ~= "Meteor" then
local ga = Instance.new("Attachment")
ga.Parent = root
local vf = Instance.new("VectorForce")
vf.Attachment0 = ga
vf.RelativeTo = Enum.ActuatorRelativeTo.World
vf.ApplyAtCenterOfMass = true
vf.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
vf.Parent = root
Debris:AddItem(vf, 1.8)
Debris:AddItem(ga, 1.8)
end
local s = math.clamp(math.max(root.Size.X, root.Size.Y, root.Size.Z), 1, 6) / 2
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, s, 0), Vector3.new(0, -s, 0)
a0.Parent, a1.Parent = root, root
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime, tr.LightEmission = mode == "Rail" and 0.9 or 0.5, 1
tr.Color = ColorSequence.new(boom and Color3.fromRGB(255, 215, 90) or ((mode == "Smash" or mode == "Meteor") and Color3.fromRGB(255, 150, 60) or ACCENT), WHITE)
tr.Transparency = NumberSequence.new(0.15, 1)
tr.Parent = root
Debris:AddItem(tr, boom and 12 or 4)
Debris:AddItem(a0, boom and 12 or 4)
Debris:AddItem(a1, boom and 12 or 4)
local outT = (mode == "Boomerang Storm" and TK.boomOut * 1.4) or (mode == "Seeker" and 1.5) or (mode == "Homing Swarm" and 3.1) or (mode == "Meteor" and 1.4) or TK.boomOut
local f = { root = root, mode = mode, t0 = os.clock(), aim = aim, ccs = it.ccs, boom = boom, outT = outT }
if mode == "Rail" then
root.CanCollide = false
task.delay(0.8, function() tkRestoreCC(f) end)
pcall(flyRing, root.Position, dir, 22, WHITE, 0.5)
elseif mode == "Boomerang" or mode == "Boomerang Storm" then
root.CanCollide = false
else
task.delay(0.25, function() tkRestoreCC(f) end)
end
if mode ~= "Rail" and mode ~= "Boomerang" and mode ~= "Boomerang Storm" then
local conn
conn = root.Touched:Connect(function(hit)
if os.clock() - f.t0 < 0.15 or tkIsChar(hit) then return end
if conn then conn:Disconnect() conn = nil end
f.hitT = os.clock()
tkImpact(root, mode)
end)
task.delay(4, function() if conn then conn:Disconnect() conn = nil end end)
end
table.insert(tkFly, f)
end
end
if not only then
tkItems, tkMode, TK.frozen = {}, "none", false
TK.sc = nil
elseif #tkItems == 0 then
tkMode, TK.frozen = "none", false
TK.sc = nil
end
tkClearShared()
end
local function tkOrbit()
local r = getRoot()
if not r then return end
tkRelease()
tkPrep()
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local seen, n = {}, 0
for _, p in ipairs(workspace:GetPartBoundsInRadius(r.Position, TK.orbitRange, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not seen[root] and not tkIsChar(root) and tkOwned(root) and root.Size.Magnitude < 40 then
seen[root] = true
n += 1
table.insert(tkItems, tkGrabRoot(root, n))
if n >= TK.orbitMax then break end
end
end
if n == 0 then
if MOB.toast then MOB.toast("No loose parts nearby", Color3.fromRGB(255, 200, 120)) end
return
end
tkMode = "orbit"
sfx("ready", 1.4)
if MOB.rip21 then MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), 30, 0.6, ACCENT) end
end
local function tkClick(pos)
local ray = workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y)
if tkMode == "orbit" and not TK.rapid then
tkLaunch(tkAimFromRay(ray))
sfx("pop", 1.3)
return
end
local root, hit = tkPickRay(ray)
if not root and tkMode == "none" and hit and hit.Instance then
local c = hit.Instance.AssemblyRootPart
if c and not c.Anchored and not tkIsChar(c) and not tkOwned(c) and MOB.toast then
MOB.toast("You don't own that part", Color3.fromRGB(255, 200, 120))
end
end
local held = false
if root then
for _, it in ipairs(tkItems) do
if it.root == root then held = true end
end
end
if root and not held then
if #tkItems < TK.orbitMax then
tkPrep()
if tkMode == "none" then TK.cur, TK.frozen = TK.dist, false end
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1))
tkMode = "hold"
sfx("ready", 1.2)
end
elseif tkMode == "hold" and not TK.rapid and not TK.build then
tkLaunch(held and (ray.Origin + ray.Direction * 400) or tkAimFromRay(ray))
sfx("pop", 1.3)
end
end
local function tkLayout(i, n, cam, rootCF)
local form = TK_FORMS[TK.formIdx]
local C = cam.CFrame
if form == "Guardian Shell" or form == "Angel Wings" or form == "Crown" or form == "Rain Cloud" then
if not rootCF then return Vector3.zero, 1, false end
if form == "Guardian Shell" then
local ring = i % 3
local a = tkT * (1 + ring * 0.4) * (ring == 1 and -1 or 1) + i / n * math.pi * 2
local rad = 7 + ring * 2
return CFrame.Angles(ring * 0.9, 0, ring * 0.6):VectorToWorldSpace(Vector3.new(math.cos(a) * rad, 0, math.sin(a) * rad)) + Vector3.new(0, 1, 0), 1, true
elseif form == "Angel Wings" then
local side = (i % 2 == 0) and 1 or -1
local k = math.ceil(i / 2)
local phi = 0.25 + (k - 1) * 0.28 + math.sin(tkT * 2.5) * 0.12
return rootCF.RightVector * side * (1.5 + math.sin(phi) * k * 1.7) + Vector3.new(0, 1 + math.cos(phi) * k * 1.7, 0) - rootCF.LookVector * (2 + k * 0.15), 0.3, true
elseif form == "Rain Cloud" then
local cols = math.ceil(math.sqrt(n))
local rows = math.ceil(n / cols)
return Vector3.new(((i - 1) % cols - (cols - 1) / 2) * 3.6, 17, (math.floor((i - 1) / cols) - (rows - 1) / 2) * 3.6), 0.2, true
end
local a = tkT * 2 + i / n * math.pi * 2
return Vector3.new(math.cos(a) * 5, 5.5, math.sin(a) * 5), 1, true
end
if n == 1 then return Vector3.zero, 1, false end
if form == "Ring" then
local a = tkT * 1.5 + i / n * math.pi * 2
return (C.RightVector * math.cos(a) + C.UpVector * math.sin(a)) * (3 + n * 0.35), 1, false
elseif form == "Shield Wall" then
local cols = math.ceil(math.sqrt(n) * 1.4)
local rows = math.ceil(n / cols)
local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
return C.RightVector * ((col - (cols - 1) / 2) * 3.4) + C.UpVector * ((row - (rows - 1) / 2) * 3.4), 0.2, false
elseif form == "Lance" then
return C.LookVector * ((i - (n + 1) / 2) * 3.6), 0.4, false
elseif form == "Halo" then
local a = tkT * 1.8 + i / n * math.pi * 2
local rad = 3 + n * 0.3
return Vector3.new(math.cos(a) * rad, 0, math.sin(a) * rad), 1, false
elseif form == "Helix" then
local a = tkT * 2 + i * 0.55 + (i % 2) * math.pi
return C.LookVector * ((i - (n + 1) / 2) * 1.5) + (C.RightVector * math.cos(a) + C.UpVector * math.sin(a)) * 3, 1, false
elseif form == "Tornado" then
local a = tkT * 3 + i * 0.7
local rad = 2 + i / n * 5
return Vector3.new(math.cos(a) * rad, (i / n - 0.5) * math.min(n * 1.2, 30), math.sin(a) * rad), 1, false
elseif form == "Cube" then
local side = math.ceil(n ^ (1 / 3))
local ix, iy, iz = (i - 1) % side, math.floor((i - 1) / side) % side, math.floor((i - 1) / (side * side))
local v = Vector3.new(ix - (side - 1) / 2, iy - (side - 1) / 2, iz - (side - 1) / 2) * 3.4
return CFrame.Angles(0, tkT * 0.6, 0):VectorToWorldSpace(v), 0.3, false
elseif form == "Heart" then
local t = i / n * math.pi * 2
local sc = 0.22 * (1 + math.sin(tkT * 4) * 0.08)
local x = 16 * math.sin(t) ^ 3
local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
return C.RightVector * x * sc * (1 + n * 0.05) + C.UpVector * y * sc * (1 + n * 0.05), 0.5, false
elseif form == "Infinity" then
local t = tkT * 1.2 + i / n * math.pi * 2
local dn = 1 + math.sin(t) ^ 2
return C.RightVector * (math.cos(t) / dn) * 7 + C.UpVector * (math.sin(t) * math.cos(t) / dn) * 7, 1, false
elseif form == "Atom" then
local ring = i % 3
local a = tkT * 2 * (ring + 1) * 0.7 + i / n * math.pi * 2
return CFrame.Angles(ring * 1.05, ring * 0.6, 0):VectorToWorldSpace(Vector3.new(math.cos(a) * 5, 0, math.sin(a) * 5)), 1, false
elseif form == "Galaxy" then
local a = i * 0.35 + (i % 3) * math.pi * 2 / 3 + tkT * 0.8
local rad = math.min(1.5 + i * 0.5, 16)
return Vector3.new(math.cos(a) * rad, math.sin(tkT + i) * 0.5, math.sin(a) * rad), 1, false
elseif form == "Blade Fan" then
local a = ((i - 0.5) / n - 0.5) * math.rad(150)
local rad = 4 + n * 0.3
return C.RightVector * math.sin(a) * rad + C.LookVector * (math.cos(a) * rad * 0.6) + C.UpVector * (math.abs(math.sin(a)) * 1.2), 0.3, false
elseif form == "Twin Spire" then
local side = (i % 2 == 0) and 0 or math.pi
local a = tkT * 2.4 + i * 0.45 + side
return Vector3.new(math.cos(a) * 3.5, (i / n - 0.5) * math.min(n * 1.6, 30), math.sin(a) * 3.5), 1, false
elseif form == "Zigzag Bolt" then
local zz = (i % 2 == 0) and 2.4 or -2.4
return C.LookVector * ((i - (n + 1) / 2) * 3.2) + C.RightVector * zz * (1 + math.sin(tkT * 6 + i) * 0.15) + C.UpVector * math.sin(tkT * 3 + i * 0.8) * 1.2, 1, false
elseif form == "Boomerang Loop" then -- parts sweep out in a curved loop and swing back, over and over
local ph = (tkT * 0.55 + (i - 1) / n) % 1
local o = math.sin(ph * math.pi)
return C.LookVector * (o * 22) + C.RightVector * (math.sin(ph * math.pi * 2) * o * 14) + C.UpVector * (math.cos(ph * math.pi * 2) * o * 3), 2, false
elseif form == "Boomerang Storm" then -- a sphere that bursts outward and snaps back in waves
local ph = (tkT * 0.6 + (i - 1) / n * 0.5) % 1
local o = math.sin(ph * math.pi)
local y = 1 - 2 * (i - 0.5) / n
local r = math.sqrt(math.max(0, 1 - y * y))
local th = i * 2.399963
return Vector3.new(math.cos(th) * r, y, math.sin(th) * r) * (2 + o * 20), 2.5, false
elseif form == "Twin Boomerangs" then -- two arcs, one each side, throwing out and back
local side = (i % 2 == 0) and 1 or -1
local ph = (tkT * 0.7 + math.floor((i - 1) / 2) / math.max(1, math.ceil(n / 2))) % 1
local o = math.sin(ph * math.pi)
local ang = ph * math.pi * 2
return C.RightVector * side * (o * 18) + C.LookVector * (math.sin(ang) * o * 10) + C.UpVector * (math.cos(ang) * o * 4), 2, false
elseif form == "Boomerang Halo" then -- a ring around YOU that flies out and returns
if not rootCF then return Vector3.zero, 1, false end
local ph = (tkT * 0.5 + (i - 1) / n) % 1
local o = math.sin(ph * math.pi)
local a = i / n * math.pi * 2 + tkT * 1.5
local rad = 5 + o * 20
return Vector3.new(math.cos(a) * rad, 2 + math.sin(ph * math.pi * 2) * 3 * o, math.sin(a) * rad), 2, true
elseif form == "Build Wall" or form == "Build Floor" then -- flat grid for building (use with TK Build Mode)
local fl = Vector3.new(C.LookVector.X, 0, C.LookVector.Z)
fl = fl.Magnitude > 0.05 and fl.Unit or Vector3.new(0, 0, -1)
local fr = Vector3.new(-fl.Z, 0, fl.X)
local side = math.max(1, math.ceil(math.sqrt(n)))
local gx, gy = (i - 1) % side, math.floor((i - 1) / side)
if form == "Build Wall" then
return fr * (gx - (side - 1) / 2) * 4 + Vector3.new(0, (gy - (side - 1) / 2) * 4, 0), 0, false
end
return fr * (gx - (side - 1) / 2) * 4 + fl * (gy - (side - 1) / 2) * 4, 0, false
elseif form == "Vortex" then
local h = (i - 1) / math.max(1, n - 1)
local a = tkT * 3 + h * 14
local rad = 1.5 + h * 7
return C.LookVector * (6 + h * 14) + C.RightVector * math.cos(a) * rad + C.UpVector * math.sin(a) * rad, 1, false
elseif form == "DNA Strand" then
local side = (i % 2 == 0) and 0 or math.pi
local a = tkT * 2 + i * 0.7 + side
return C.LookVector * ((i - (n + 1) / 2) * 2.2 + 8) + C.RightVector * math.cos(a) * 3 + C.UpVector * math.sin(a) * 3, 1, false
elseif form == "Dragon" then
local w = tkT * 2.2 - i * 0.55
local wing = (i > 3 and i < n - 2) and math.sin(tkT * 5) * 3 or 0
return C.LookVector * (i * 2.8 - 2) + C.RightVector * math.sin(w) * 3.5 + C.UpVector * (math.cos(w * 1.3) * 2 + math.abs(wing)), 1, false
elseif form == "Orbital Rings" then
local ring = i % 3
local a = tkT * (1.2 + ring * 0.5) + i / n * math.pi * 2
local v = Vector3.new(math.cos(a), 0, math.sin(a)) * (5 + ring * 2.5)
local rot = ring == 0 and CFrame.Angles(0, 0, 0) or ring == 1 and CFrame.Angles(1.0472, tkT * 0.3, 0) or CFrame.Angles(-1.0472, -tkT * 0.3, 0.5)
return C.LookVector * 12 + rot:VectorToWorldSpace(v), 1, false
elseif form == "Sword Rain" then
local col = (i - 1) % 5
local row = math.floor((i - 1) / 5)
return C.LookVector * 10 + C.RightVector * (col - 2) * 3.2 + C.UpVector * (7 + math.sin(tkT * 2 + i) * 0.8 + row * 2.2), 1, false
elseif form == "Serpent" then
local w = tkT * 3 + i * 0.6
return C.LookVector * (i * 3.2 - 3) + C.RightVector * math.sin(w) * 3 + C.UpVector * math.cos(w) * 1.5, 1, false
end
local y = 1 - 2 * (i - 0.5) / n
local r = math.sqrt(math.max(0, 1 - y * y))
local phi = i * 2.399963 + tkT * 0.9
return Vector3.new(math.cos(phi) * r, y, math.sin(phi) * r) * (1.5 + n ^ (1 / 3) * 1.4), 1, false
end
local function tkOrbUpdate(center)
if not tkOrb then
local function mkp(shape, size, col, tr)
local p = Instance.new("Part")
p.Shape = shape
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material, p.Color, p.Size, p.Transparency = Enum.Material.Neon, col, size, tr
p.Parent = workspace
return p
end
local core = mkp(Enum.PartType.Ball, Vector3.one, WHITE, 0.1)
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = ACCENT, 16, 2.5
pl.Parent = core
tkOrb = { core, mkp(Enum.PartType.Cylinder, Vector3.new(0.08, 3, 3), ACCENT, 0.3), mkp(Enum.PartType.Cylinder, Vector3.new(0.08, 4.4, 4.4), WHITE, 0.5) }
end
local base = CFrame.new(center)
tkOrb[1].Size = Vector3.one * (0.9 + math.sin(tkT * 6) * 0.12)
tkOrb[1].CFrame = base
tkOrb[2].CFrame = base * CFrame.Angles(tkT * 1.3, tkT * 0.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
tkOrb[3].CFrame = base * CFrame.Angles(-tkT * 0.9, tkT * 1.1, 0.5) * CFrame.Angles(0, 0, math.pi / 2)
end
local function tkStop()
for _, c in ipairs({ tkConn, tkBegan, tkEnded, tkWheel }) do pcall(function() c:Disconnect() end) end
tkConn, tkBegan, tkEnded, tkWheel = nil, nil, nil, nil
tkTouches = {}
tkRelease()
for _, f in ipairs(tkFly) do tkRestoreCC(f) end
tkFly = {}
if tkHover then tkHover:Destroy() tkHover = nil end
if tkTag then tkTag:Destroy() tkTag = nil end
tkZeroGOff()
tkMarkerUpdate(false)
TK.sc = nil
end
local tkModeBtn, tkFormBtn, tkBoomBtn
local function tkCycleMode()
TK.modeIdx = TK.modeIdx % #TK_MODES + 1
if tkModeBtn then tkModeBtn.Text = "TK Throw Mode: " .. TK_MODES[TK.modeIdx] end
if MOB.toast then MOB.toast("TK mode: " .. TK_MODES[TK.modeIdx], ACCENT) end
end
local function tkBoomText()
return "TK Boomerang on every throw: " .. (TK.boomAll and "ON" or "OFF")
end
local function tkToggleBoom()
TK.boomAll = not TK.boomAll
if tkBoomBtn then tkBoomBtn.Text = tkBoomText() end
if MOB.toast then MOB.toast("TK boomerang: " .. (TK.boomAll and "ON" or "OFF"), TK.boomAll and Color3.fromRGB(255, 215, 90) or Color3.fromRGB(200, 200, 200)) end
end
local function tkRecall()
local n = 0
for _, f in ipairs(tkFly) do
if not f.boom then
f.boom, f.ret = true, nil
f.t0 = os.clock()
end
f.recall = true
n += 1
end
if n == 0 then
if MOB.toast then MOB.toast("Nothing in flight to recall", Color3.fromRGB(255, 200, 120)) end
else
sfx("ready", 1.1)
end
end
local function tkSnapCF(cf)
local g = TK.grid
local pp = cf.Position
if g > 0 then pp = Vector3.new(math.floor(pp.X / g + 0.5) * g, math.floor(pp.Y / g + 0.5) * g, math.floor(pp.Z / g + 0.5) * g) end
local rx, ry, rz = cf:ToOrientation()
local q = math.pi / 2
return CFrame.new(pp) * CFrame.fromOrientation(math.floor(rx / q + 0.5) * q, math.floor(ry / q + 0.5) * q, math.floor(rz / q + 0.5) * q)
end
local function tkBuildAnchor() -- Q: snap + anchor everything you are holding where it is
if #tkItems == 0 then
if MOB.toast then MOB.toast("Hold some parts first (build mode)", Color3.fromRGB(255, 200, 120)) end
return
end
local n = 0
for _, it in ipairs(tkItems) do
local root = it.root
if root.Parent then
pcall(function()
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = tkSnapCF(root.CFrame)
root.Anchored = true
end)
if root.Anchored then
n += 1
for q in pairs(it.ccs or { [root] = true }) do TK.built[q] = root end
TK.built[root] = root
end
end
end
tkRelease()
sfx("pop", 1.1)
if MOB.toast then MOB.toast("Anchored " .. n .. " part(s)  (E = unanchor)", ACCENT) end
end
local function tkBuildUnanchor() -- E: unanchor the built part under your cursor (or ALL built parts) and pick them back up
local cam = workspace.CurrentCamera
local ray
if UIS.MouseEnabled then
local m = UIS:GetMouseLocation()
ray = cam:ViewportPointToRay(m.X, m.Y)
else
ray = tkCenterRay()
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = tkIgnore()
local res = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
local list, seen = {}, {}
local one = res and res.Instance and TK.built[res.Instance]
if one then
list = { one }
else
for _, r in pairs(TK.built) do
if not seen[r] then seen[r] = true table.insert(list, r) end
end
end
if #list == 0 then
if MOB.toast then MOB.toast("No built parts to unanchor", Color3.fromRGB(255, 200, 120)) end
return
end
tkPrep()
local n = 0
for _, r in ipairs(list) do
for q, rr in pairs(TK.built) do if rr == r then TK.built[q] = nil end end
if r.Parent then
pcall(function() r.Anchored = false end)
if not r.Anchored then
n += 1
local root = r.AssemblyRootPart or r
if #tkItems < TK.orbitMax then
if tkMode == "none" then TK.cur, TK.frozen = TK.dist, false end
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1))
tkMode = "hold"
end
end
end
end
sfx("ready", 1.2)
if MOB.toast then MOB.toast("Unanchored " .. n .. " part(s)", ACCENT) end
end
local function tkCycleForm()
TK.formIdx = TK.formIdx % #TK_FORMS + 1
if tkFormBtn then tkFormBtn.Text = "TK Formation: " .. TK_FORMS[TK.formIdx] end
if MOB.toast then MOB.toast("TK formation: " .. TK_FORMS[TK.formIdx], ACCENT) end
end
local function tkFreeze()
if tkMode ~= "hold" then return end
TK.frozen = not TK.frozen
if TK.frozen then TK.center = TK.lastCenter end
end
local function tkAutoGrab()
local r = getRoot()
if not r or tkMode == "orbit" then return end
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local have = {}
for _, it in ipairs(tkItems) do have[it.root] = true end
for _, f in ipairs(tkFly) do have[f.root] = true end
tkPrep()
for _, p in ipairs(workspace:GetPartBoundsInRadius(r.Position, TK.orbitRange, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not have[root] and not tkIsChar(root) and root.Size.Magnitude < 40 and tkOwned(root) then
if #tkItems >= TK.orbitMax then break end
have[root] = true
if tkMode == "none" then TK.cur, TK.frozen, TK.sc = TK.dist, false, nil end
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1))
tkMode = "hold"
end
end
end
local function tkForceBlast()
local r = getRoot()
if not r then return end
local n = tkBlast(r.Position, TK.orbitRange, TK.power * 0.9, false)
tkDome(r.Position, math.min(TK.orbitRange, 60), ACCENT)
if MOB.rip21 then MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), TK.orbitRange * 2, 0.7, WHITE) end
tkShake(4, 0.4)
sfx("pop", 0.6)
if n == 0 and MOB.toast then MOB.toast("No loose parts in range", Color3.fromRGB(255, 200, 120)) end
end
local function tkGrabCone()
local cam = workspace.CurrentCamera
if tkMode == "orbit" then tkRelease() end
tkPrep()
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local look = cam.CFrame.LookVector
local reach = TK.orbitRange
local have = {}
for _, it in ipairs(tkItems) do have[it.root] = true end
local n0 = #tkItems
for _, p in ipairs(workspace:GetPartBoundsInRadius(cam.CFrame.Position + look * reach * 0.5, reach * 0.5, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not have[root] and not tkIsChar(root) and tkOwned(root) and root.Size.Magnitude < 40 then
local d = root.Position - cam.CFrame.Position
if d.Magnitude > 2 and d.Unit:Dot(look) > 0.75 and #tkItems < TK.orbitMax then
have[root] = true
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1))
end
end
end
if #tkItems == n0 then
if MOB.toast then MOB.toast("Nothing loose in front of you", Color3.fromRGB(255, 200, 120)) end
return
end
if tkMode == "none" then TK.cur, TK.frozen, TK.sc = TK.dist, false, nil end
if tkMode ~= "orbit" then tkMode = "hold" end
sfx("ready", 1.3)
end
addToggle(op, "Telekinesis (click / tap a part)", function()
tkStop()
tkHover = Instance.new("Highlight")
tkHover.FillColor, tkHover.OutlineColor = ACCENT, WHITE
tkHover.FillTransparency, tkHover.OutlineTransparency = 0.78, 0.15
tkHover.Parent = workspace
tkTag = Instance.new("BillboardGui")
tkTag.Size = UDim2.fromOffset(170, 22)
tkTag.AlwaysOnTop = true
tkTag.Enabled = false
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.fromScale(1, 1)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
lbl.TextColor3 = WHITE
lbl.TextStrokeTransparency = 0.4
lbl.Parent = tkTag
tkTag.Parent = MOB.guiRoot()
tkBegan = UIS.InputBegan:Connect(function(i, gp)
if gp then return end
local ut = i.UserInputType
if ut == Enum.UserInputType.MouseButton1 then
tkClick(i.Position)
elseif ut == Enum.UserInputType.Touch then
tkTouches[i] = { pos = i.Position, t = os.clock() }
elseif ut == Enum.UserInputType.Keyboard then
local k = i.KeyCode
if k == Enum.KeyCode.R and tkMode ~= "none" then tkRelease()
elseif k == Enum.KeyCode.F and tkMode ~= "none" then tkFreeze()
elseif k == Enum.KeyCode.G and tkMode ~= "none" then tkCycleForm()
elseif k == Enum.KeyCode.V and tkMode ~= "none" then tkCycleMode()
elseif k == Enum.KeyCode.T and tkMode ~= "none" then
tkLaunch(tkAimFromRay(tkCenterRay()))
sfx("pop", 1.3)
elseif k == Enum.KeyCode.Y then
if tkMode == "orbit" then tkRelease() else tkOrbit() end
elseif k == Enum.KeyCode.U then tkForceBlast()
elseif k == Enum.KeyCode.H then tkGrabCone()
elseif k == Enum.KeyCode.N then tkToggleBoom()
elseif k == Enum.KeyCode.J then tkRecall()
elseif k == Enum.KeyCode.Q and TK.build then tkBuildAnchor()
elseif k == Enum.KeyCode.E and TK.build then tkBuildUnanchor() end
end
end)
tkEnded = UIS.InputEnded:Connect(function(i)
local d = tkTouches[i]
if d then
tkTouches[i] = nil
if (i.Position - d.pos).Magnitude < 14 and os.clock() - d.t < 0.4 then tkClick(i.Position) end
end
end)
tkWheel = UIS.InputChanged:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseWheel and tkMode == "hold" then
TK.cur = math.clamp(TK.cur + i.Position.Z * 4, 6, 120)
end
end)
local function tkHoldCenter(cam, dist)
if TK.mouse and UIS.MouseEnabled then
local m = UIS:GetMouseLocation()
local ray = cam:ViewportPointToRay(m.X, m.Y)
return ray.Origin + ray.Direction * dist
end
return cam.CFrame.Position + cam.CFrame.LookVector * dist
end
local function tkSweep(pos, radius, power) -- boomerang sweep: shoves loose parts out of the way (never your own held / flying parts)
local skip = {}
for _, fl in ipairs(tkFly) do skip[fl.root] = true end
for _, it in ipairs(tkItems) do skip[it.root] = true end
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local n = 0
for _, pt in ipairs(workspace:GetPartBoundsInRadius(pos, radius, ovp)) do
local rt = pt.AssemblyRootPart
if rt and not rt.Anchored and not skip[rt] and not tkIsChar(rt) and tkOwned(rt) then
local d = rt.Position - pos
rt.AssemblyLinearVelocity = (d.Magnitude > 0.5 and d.Unit or Vector3.yAxis) * power + Vector3.new(0, power * 0.3, 0)
n += 1
if n >= 40 then break end
end
end
return n
end
local hoverT, prepT, rapidT, turretT = 0, 0, 0, 0
local function tkStep(dt)
tkT += dt
if TK.auto then
TK.autoT += dt
if TK.autoT >= 0.5 then
TK.autoT = 0
tkAutoGrab()
end
end
if tkMode ~= "none" then
prepT += dt
if prepT >= 0.5 then
prepT = 0
tkPrep()
end
end
local cam = workspace.CurrentCamera
if TK.rapid and (tkMode == "hold" or tkMode == "orbit") and #tkItems > 0 and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
rapidT += dt
if rapidT >= 0.12 then
rapidT = 0
local m = UIS:GetMouseLocation()
tkLaunch(tkAimFromRay(cam:ViewportPointToRay(m.X, m.Y)), table.remove(tkItems))
end
end
if TK.turret and (tkMode == "hold" or tkMode == "orbit") and #tkItems > 0 then -- v37.76 AUTO TURRET: fires held parts at the nearest NPC, caught boomerangs get re-fired
turretT += dt
if turretT >= math.max(TK.volleyGap or 0.05, 0.08) then
turretT = 0
local rr = getRoot()
local tg = rr and tkNearestNPC(rr.Position, TK.orbitRange * 2.5)
if tg then tkLaunch(tg.Position + tg.AssemblyLinearVelocity * 0.15, table.remove(tkItems)) end
end
end
for i = #tkFly, 1, -1 do
local f = tkFly[i]
local root = f.root
local age = os.clock() - f.t0
if f.boom and not f.ret and (f.recall or age >= f.outT or (f.hitT and os.clock() - f.hitT > 0.35)) then
f.ret = true
f.retAt = os.clock()
f.farT = 0
f.sgn = math.random(2) == 1 and 1 or -1
for q in pairs(f.ccs or { [root] = true }) do
if q.Parent then q.CanCollide = false end
end
end
if not root.Parent then
table.remove(tkFly, i)
elseif age > (f.boom and 12 or 4) then
tkRestoreCC(f)
table.remove(tkFly, i)
elseif f.boom and f.ret and (f.farT or 0) > TK.retTime then -- v35.2: didn't get back within range in time: stop telekinesing it
table.remove(tkFly, i)
tkRestoreCC(f)
elseif f.boom and f.ret then
local rrp = getRoot()
if rrp and (root.Position - rrp.Position).Magnitude > TK.retDist then f.farT = (f.farT or 0) + dt else f.farT = 0 end
local target
if tkMode == "orbit" then
local rr = getRoot()
target = rr and (rr.Position + Vector3.new(0, 4, 0)) or cam.CFrame.Position
else
target = tkHoldCenter(cam, tkMode == "hold" and TK.cur or TK.dist)
end
local d = target - root.Position
if d.Magnitude < TK.catchR then
table.remove(tkFly, i)
if root.Parent and #tkItems < TK.orbitMax then
if tkMode == "none" then TK.cur, TK.frozen = TK.dist, false end
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1, f.ccs))
if tkMode == "none" then tkMode = "hold" end
else
tkRestoreCC(f)
end
if MOB.rip21 then MOB.rip21(root.Position, 10, 0.35, WHITE) end
if TK.boomOP then tkDome(root.Position, 16, Color3.fromRGB(255, 215, 90)) tkSweep(root.Position, 18, TK.power * 0.45) end
sfx("ready", 1.5)
else
local dirv = d.Unit
local side = dirv:Cross(Vector3.yAxis)
local rm, kMul = TK.retMode or 1, 1 -- v37.76: 5 ways to come back
local rt0 = os.clock() - (f.retAt or os.clock())
local spd = math.min(math.max(TK.power * 0.9, d.Magnitude * 6) * (TK.boomOP and 1.4 or 1), 1100)
local su = side.Magnitude > 0.1 and side.Unit or Vector3.xAxis
if rm == 1 then -- Curve Swing (classic arc)
if side.Magnitude > 0.1 then
dirv = (dirv + su * (f.sgn or 1) * TK.boomCurve * math.clamp(d.Magnitude / 50, 0, 1)).Unit
end
elseif rm == 2 then -- Straight Snap: dead straight line, much faster
spd = math.min(spd * 1.7, 1400)
kMul = 3
elseif rm == 3 then -- Spiral In: corkscrews around the line back to you
local ang = rt0 * 11
local upv = dirv:Cross(su)
dirv = (dirv + (su * math.cos(ang) + upv * math.sin(ang)) * math.clamp(d.Magnitude / 25, 0, 1) * 1.1).Unit
elseif rm == 4 then -- Zigzag Dash: sharp left / right dashes
local z = (math.floor(rt0 * 6) % 2 == 0) and 1 or -1
dirv = (dirv + su * z * 1.2 * math.clamp(d.Magnitude / 30, 0, 1)).Unit
spd *= 1.25
elseif rm == 5 then -- Bounce Slingshot: pulls back for 0.3s, then rockets in
if rt0 < 0.3 then
dirv = (-dirv + Vector3.yAxis * 0.5).Unit
spd *= 0.55
kMul = 0
else
spd = math.min(spd * 2.4, 1500)
kMul = 2
end
end
root.AssemblyLinearVelocity = dirv * spd
root.AssemblyAngularVelocity = Vector3.new(0, TK.boomOP and 40 or 22, 0)
if TK.boomOP then
f.sw = (f.sw or 0) + dt
if f.sw > 0.1 then f.sw = 0 tkSweep(root.Position, 12, TK.power * 0.3) end
end
f.st = (f.st or 0) + dt
if f.st >= 0.3 then
f.st = 0
if f.ld and d.Magnitude > 3 and d.Magnitude > f.ld - 0.5 then f.stk = (f.stk or 0) + 1 else f.stk = 0 end
f.ld = d.Magnitude
end
local k = ((f.stk or 0) >= 2 and 14 or 1.2) * kMul
root.CFrame = CFrame.new(root.Position:Lerp(target, math.min(1, dt * k))) * root.CFrame.Rotation
end
elseif f.mode == "Seeker" and age < 1.4 then
local d = f.aim - root.Position
if d.Magnitude > 3 then
root.AssemblyLinearVelocity = root.AssemblyLinearVelocity:Lerp(d.Unit * TK.power * 1.2, math.min(1, dt * 5))
end
elseif f.mode == "Homing Swarm" and age < 3 then
local htgt = tkNearestNPC(root.Position, 260)
local aimP = htgt and (htgt.Position + htgt.AssemblyLinearVelocity * 0.1) or f.aim
local hd = aimP - root.Position
if hd.Magnitude > 2.5 and age > 0.25 then
root.AssemblyLinearVelocity = root.AssemblyLinearVelocity:Lerp(hd.Unit * TK.power * 1.3, math.min(1, dt * 6))
end
elseif f.boom and not f.ret and TK.boomOP and age > 0.12 then -- v35.2: OP boomerang: sweeps things aside and homes on NPCs on the way out
f.sw = (f.sw or 0) + dt
if f.sw > 0.1 then f.sw = 0 tkSweep(root.Position, 12, TK.power * 0.3) end
if f.mode ~= "Rail" then
local htgt = tkNearestNPC(root.Position, 90)
if htgt then
local hd = htgt.Position - root.Position
if hd.Magnitude > 3 then root.AssemblyLinearVelocity = root.AssemblyLinearVelocity:Lerp(hd.Unit * TK.power * 1.2, math.min(1, dt * 4)) end
end
end
end
end
if tkMode == "hold" then
for i = #tkItems, 1, -1 do
local rt = tkItems[i].root
if not rt.Parent or rt.Anchored then
local gone = table.remove(tkItems, i)
tkCleanup(gone)
tkRestoreCC(gone)
end
end
if #tkItems == 0 then tkRelease() return end
local center = tkHoldCenter(cam, TK.cur)
if TK.frozen then
center = TK.center
else
if TK.follow > 0 and TK.sc then
center = TK.sc:Lerp(center, 1 - math.exp(-TK.follow * dt))
end
TK.sc = center
TK.lastCenter = center
end
local rr = getRoot()
local rootCF = rr and rr.CFrame
local n = #tkItems
local orbAt = center
local szSum = 0
for _, it in ipairs(tkItems) do
local s = it.root.Size
szSum += math.max(s.X, s.Y, s.Z)
end
local spacing = math.clamp(szSum / n / 2.4, 1, 3)
for i, it in ipairs(tkItems) do
local off, mul, pl = tkLayout(i, n, cam, rootCF)
off = off * spacing
local base = center
if pl and rr then
base = rr.Position
orbAt = rr.Position + Vector3.new(0, 1, 0)
end
local tp = base + off + Vector3.new(0, TK.build and 0 or math.sin(tkT * 2.2 + i) * 0.3, 0)
if TK.build and TK.grid > 0 then
local g = TK.grid
tp = Vector3.new(math.floor(tp.X / g + 0.5) * g, math.floor(tp.Y / g + 0.5) * g, math.floor(tp.Z / g + 0.5) * g)
end
it.al.Position = tp
tkAssist(it, tp, dt)
it.root.AssemblyAngularVelocity = Vector3.new(math.sin(tkT), 1, math.cos(tkT)) * TK.spin * (TK.build and 0 or mul)
if it.beam then
it.beam.CurveSize0, it.beam.CurveSize1 = math.sin(tkT * 5 + i) * 2, math.cos(tkT * 4 + i) * 2
end
end
tkOrbUpdate(orbAt)
elseif tkMode == "orbit" then
local r = getRoot()
if not r then return end
for i = #tkItems, 1, -1 do
if not tkItems[i].root.Parent then tkCleanup(table.remove(tkItems, i)) end
end
local n = #tkItems
if n == 0 then tkRelease() return end
for i, it in ipairs(tkItems) do
local layer = i % 3
local a = tkT * (0.9 + layer * 0.25) * (layer == 1 and -1 or 1) + (i / n) * math.pi * 2
local rad = TK.orbitR + layer * 3
local tp = r.Position + Vector3.new(math.cos(a) * rad, 3 + layer * 2.5 + math.sin(tkT * 2 + i) * 1.2, math.sin(a) * rad)
it.al.Position = tp
tkAssist(it, tp, dt)
it.root.AssemblyAngularVelocity = Vector3.new(0, 4, 0)
if it.beam then
it.beam.CurveSize0, it.beam.CurveSize1 = math.sin(tkT * 3 + i) * 3, math.cos(tkT * 3 + i) * 3
end
end
end
tkMarkerUpdate(TK.marker and (tkMode == "hold" or tkMode == "orbit"))
if tkMode ~= "orbit" then
hoverT += dt
if hoverT >= 0.08 and tkHover then
hoverT = 0
local root
if UIS.MouseEnabled and not UIS.TouchEnabled then
local m = UIS:GetMouseLocation()
root = tkPickRay(cam:ViewportPointToRay(m.X, m.Y))
for _, it in ipairs(tkItems) do
if it.root == root then root = nil end
end
end
tkHover.Adornee = root
if tkTag then
tkTag.Adornee = root
tkTag.Enabled = root ~= nil
if root then
tkTag.StudsOffset = Vector3.new(0, root.Size.Y / 2 + 2, 0)
local lb = tkTag:FindFirstChildOfClass("TextLabel")
if lb then lb.Text = root.Name .. "  |  " .. math.floor(root.Size.Magnitude) .. " studs" end
end
end
end
else
if tkHover then tkHover.Adornee = nil end
if tkTag then tkTag.Enabled = false end
end
end
tkConn = RunService.Heartbeat:Connect(function(dt)
local okS, errS = pcall(tkStep, dt)
if not okS and not TK.warned then
TK.warned = true
MOB.dev.warn("[HehHehMenu] Telekinesis frame error: " .. tostring(errS))
end
end)
end, tkStop)
addStepper(op, "Hold Distance", 8, 60, 4, TK.dist, function(v) TK.dist = v if tkMode == "hold" then TK.cur = v end end)
addStepper(op, "Throw Power", 40, 2000, 20, TK.power, function(v) TK.power = v end)
addStepper(op, "Orbit Radius", 8, 40, 2, TK.orbitR, function(v) TK.orbitR = v end)
addStepper(op, "Pickup / Blast Range", 20, 500, 10, TK.orbitRange, function(v) TK.orbitRange = v end)
addStepper(op, "Max Held Parts", 5, 300, 5, TK.orbitMax, function(v) TK.orbitMax = v end)
tkModeBtn = addAction(op, "TK Throw Mode: " .. TK_MODES[TK.modeIdx], tkCycleMode)
tkFormBtn = addAction(op, "TK Formation: " .. TK_FORMS[TK.formIdx], tkCycleForm)
tkBoomBtn = addAction(op, tkBoomText(), tkToggleBoom)
local tkRetBtn
tkRetBtn = addAction(op, "TK Boomerang Return Mode 1/5: " .. TK_RET[TK.retMode] .. " (tap = next)", function()
TK.retMode = TK.retMode % #TK_RET + 1
tkRetBtn.Text = "TK Boomerang Return Mode " .. TK.retMode .. "/5: " .. TK_RET[TK.retMode] .. " (tap = next)"
if MOB.toast then MOB.toast("TK boomerang return: " .. TK_RET[TK.retMode], Color3.fromRGB(255, 215, 90)) end
end)
addLabel(op, "Return modes: Curve Swing (classic arc), Straight Snap (dead straight and fast), Spiral In (corkscrews back), Zigzag Dash (sharp left/right dashes), Bounce Slingshot (pulls back, then rockets in).")
addToggle(op, "TK AUTO TURRET (held parts auto-fire at the nearest NPC)", function() TK.turret = true end, function() TK.turret = false end)
addLabel(op, "Auto Turret + Boomerang on every throw (N) + Auto Grab = an endless loop: parts fire at the nearest NPC, come back, get caught and fire again. Max Held Parts now goes to 300, Throw Power to 2000, Range to 500.")
addAction(op, "TK: Recall all flying parts (J)", tkRecall)
addStepper(op, "TK Boom Out Time (s)", 0.2, 3, 0.2, TK.boomOut, function(v) TK.boomOut = v end)
addStepper(op, "TK Boomerang Curve", 0, 1.5, 0.25, TK.boomCurve, function(v) TK.boomCurve = v end)
addStepper(op, "TK Catch Radius", 4, 20, 2, TK.catchR, function(v) TK.catchR = v end)
addToggle(op, "TK Aim Assist (snaps to NPC near crosshair)", function() TK.assist = true end, function() TK.assist = false end)
addToggle(op, "TK Aim Marker (shows where it will land)", function() TK.marker = true end, function() TK.marker = false end)
addToggle(op, "TK Auto Grab (magnet pulls loose parts in)", function() TK.auto = true TK.autoT = 0 end, function() TK.auto = false end)
addToggle(op, "TK FOLLOW MOUSE (parts follow your cursor)", function() TK.mouse = true TK.sc = nil end, function() TK.mouse = false TK.sc = nil end)
addToggle(op, "TK BUILD MODE (Q = anchor held, E = unanchor + regrab)", function() TK.build = true end, function() TK.build = false end)
addStepper(op, "TK Build Grid (0 = off)", 0, 16, 1, TK.grid, function(v) TK.grid = v end)
addAction(op, "TK Build: anchor held parts (Q)", function() tkBuildAnchor() end)
addAction(op, "TK Build: unanchor / regrab (E)", function() tkBuildUnanchor() end)
addStepper(op, "TK Boomerang Return Distance", 10, 60, 5, TK.retDist, function(v) TK.retDist = v end)
addStepper(op, "TK Boomerang Return Timeout (s)", 1, 6, 0.5, TK.retTime, function(v) TK.retTime = v end)
addToggle(op, "TK MEGA POWER (throws x2.5 harder)", function() TK.mega = true end, function() TK.mega = false end)
addStepper(op, "TK Chain Lightning Jumps", 2, 15, 1, TK.chain, function(v) TK.chain = v end)
addToggle(op, "TK Gravity Drop (thrown parts fall)", function() TK.straight = false end, function() TK.straight = true end)
addStepper(op, "TK Follow Speed (0 = instant)", 0, 40, 2, TK.follow, function(v) TK.follow = v TK.sc = nil end)
addStepper(op, "TK Volley Gap (ms)", 10, 300, 10, 50, function(v) TK.volleyGap = v / 1000 end)
addAction(op, "TK: Pull closer", function() TK.cur = math.clamp(TK.cur - 6, 6, 120) end)
addAction(op, "TK: Push away", function() TK.cur = math.clamp(TK.cur + 6, 6, 120) end)
addAction(op, "TK: Freeze / unfreeze", tkFreeze)
addAction(op, "TK: Throw / launch at crosshair", function()
if tkMode ~= "none" then
tkLaunch(tkAimFromRay(tkCenterRay()))
sfx("pop", 1.3)
end
end)
addAction(op, "TK: Drop", tkRelease)
addAction(op, "TK: Force Orbit (grab nearby loose parts)", tkOrbit)
addAction(op, "TK: Force Blast (push all loose parts away)", function()
local r = getRoot()
if not r then return end
local n = tkBlast(r.Position, TK.orbitRange, TK.power * 0.9, false)
tkDome(r.Position, math.min(TK.orbitRange, 60), ACCENT)
if MOB.rip21 then
MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), TK.orbitRange * 2, 0.7, WHITE)
MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), TK.orbitRange, 0.5, ACCENT)
end
tkShake(4, 0.4)
sfx("pop", 0.6)
if n == 0 and MOB.toast then MOB.toast("No loose parts in range", Color3.fromRGB(255, 200, 120)) end
end)
addStepper(op, "Spin Speed", 0, 10, 0.5, TK.spin, function(v) TK.spin = v end)
addToggle(op, "TK Rapid Fire (hold click = stream parts)", function() TK.rapid = true end, function() TK.rapid = false end)
addAction(op, "TK: Throw ONE part at crosshair", function()
if #tkItems > 0 then
tkLaunch(tkAimFromRay(tkCenterRay()), table.remove(tkItems))
sfx("pop", 1.3)
end
end)
addAction(op, "TK: Grab all in front (cone)", function()
local cam = workspace.CurrentCamera
if tkMode == "orbit" then tkRelease() end
tkPrep()
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
local look = cam.CFrame.LookVector
local reach = TK.orbitRange
local have = {}
for _, it in ipairs(tkItems) do have[it.root] = true end
local n0 = #tkItems
for _, p in ipairs(workspace:GetPartBoundsInRadius(cam.CFrame.Position + look * reach * 0.5, reach * 0.5, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not have[root] and not tkIsChar(root) and tkOwned(root) and root.Size.Magnitude < 40 then
local d = root.Position - cam.CFrame.Position
if d.Magnitude > 2 and d.Unit:Dot(look) > 0.75 and #tkItems < TK.orbitMax then
have[root] = true
table.insert(tkItems, tkGrabRoot(root, #tkItems + 1))
end
end
end
if #tkItems == n0 then
if MOB.toast then MOB.toast("Nothing loose in front of you", Color3.fromRGB(255, 200, 120)) end
return
end
if tkMode == "none" then TK.cur, TK.frozen = TK.dist, false end
if tkMode ~= "orbit" then tkMode = "hold" end
sfx("ready", 1.3)
end)
addAction(op, "TK: Zero-G field on/off (loose parts float)", function()
if tkZG then
tkZeroGOff()
if MOB.toast then MOB.toast("Zero-G field OFF", Color3.fromRGB(200, 200, 200)) end
return
end
local r = getRoot()
if not r then return end
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = tkIgnore()
tkPrep()
tkZG = {}
local seen = {}
for _, p in ipairs(workspace:GetPartBoundsInRadius(r.Position, TK.orbitRange, ovp)) do
local root = p.AssemblyRootPart
if root and not root.Anchored and not seen[root] and not tkIsChar(root) and tkOwned(root) and #tkZG < 150 then
seen[root] = true
local att = Instance.new("Attachment")
att.Parent = root
local vf = Instance.new("VectorForce")
vf.Attachment0 = att
vf.RelativeTo = Enum.ActuatorRelativeTo.World
vf.ApplyAtCenterOfMass = true
vf.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 1.02, 0)
vf.Parent = root
root.AssemblyAngularVelocity = Vector3.new(math.random(-2, 2), math.random(-2, 2), math.random(-2, 2))
table.insert(tkZG, { vf = vf, att = att })
end
end
if MOB.rip21 then MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), TK.orbitRange * 2, 0.8, ACCENT) end
sfx("ready", 1.1)
if #tkZG == 0 then
tkZG = nil
if MOB.toast then MOB.toast("No loose parts in range", Color3.fromRGB(255, 200, 120)) end
end
end)
addAction(op, "TK: Force Pull (vortex all loose parts)", function()
local r = getRoot()
if not r then return end
local n = tkBlast(r.Position, TK.orbitRange, TK.power * 0.7, true)
tkDome(r.Position, math.min(TK.orbitRange, 60), WHITE)
if MOB.rip21 then MOB.rip21(r.Position - Vector3.new(0, 2.9, 0), TK.orbitRange, 0.6, ACCENT) end
sfx("ready", 1.3)
if n == 0 and MOB.toast then MOB.toast("No loose parts in range", Color3.fromRGB(255, 200, 120)) end
end)
end)()
;(function()
local TextChatService = game:GetService("TextChatService")
function MOB.sendChat(msg)
local ok = pcall(function()
local ch = TextChatService:FindFirstChild("TextChannels")
local gen = ch and ch:FindFirstChild("RBXGeneral")
if gen then gen:SendAsync(msg) else error("no channel") end
end)
if ok then return true end
return pcall(function()
local ev = game:GetService("ReplicatedStorage"):WaitForChild("DefaultChatSystemChatEvents", 3)
ev.SayMessageRequest:FireServer(msg, "All")
end)
end
local op = pages["OP Mods"]
local function ray(origin, dir, ignore)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ignore
return workspace:Raycast(origin, dir, rp)
end
local function groundAt(x, z, y)
local hit = ray(Vector3.new(x, y + 150, z), Vector3.new(0, -400, 0), { player.Character, activeChar() })
return hit and hit.Position or Vector3.new(x, y - 3, z)
end
local function seg(a, b, w, col, tr)
local d = (b - a).Magnitude
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = col
p.Transparency = tr or 0
p.Size = Vector3.new(w, w, d)
p.CFrame = CFrame.lookAt((a + b) / 2, b)
p.Parent = workspace
return p
end
local function strike(pos)
local top = pos + Vector3.new(0, 150, 0)
local pts = { top }
local n = 10
for i = 1, n - 1 do
local f = i / n
local j = 18 * (1 - f * 0.5)
pts[#pts + 1] = top:Lerp(pos, f) + Vector3.new((math.random() - 0.5) * j, 0, (math.random() - 0.5) * j)
end
pts[#pts + 1] = pos
local parts = {}
for i = 1, #pts - 1 do
table.insert(parts, seg(pts[i], pts[i + 1], 3.4, Color3.fromRGB(110, 170, 255), 0.65))
table.insert(parts, seg(pts[i], pts[i + 1], 1.3, Color3.fromRGB(215, 235, 255), 0))
if i > 2 and math.random() < 0.45 then
local e = pts[i] + Vector3.new((math.random() - 0.5) * 46, -math.random(12, 34), (math.random() - 0.5) * 46)
table.insert(parts, seg(pts[i], e, 0.7, Color3.fromRGB(170, 205, 255), 0.1))
end
end
local lp = Instance.new("Part")
lp.Anchored, lp.CanCollide, lp.CanQuery, lp.CanTouch, lp.Transparency = true, false, false, false, 1
lp.Size = Vector3.one
lp.Position = pos + Vector3.new(0, 6, 0)
lp.Parent = workspace
local fl = Instance.new("PointLight")
fl.Range, fl.Brightness, fl.Color = 80, 12, Color3.fromRGB(190, 220, 255)
fl.Parent = lp
MOB.TS:Create(fl, TweenInfo.new(0.45), { Brightness = 0 }):Play()
Debris:AddItem(lp, 0.6)
for _, p in ipairs(parts) do
MOB.TS:Create(p, TweenInfo.new(0.1 + math.random() * 0.3), { Transparency = 1 }):Play()
Debris:AddItem(p, 0.6)
end
MOB.flyRing(pos + Vector3.new(0, 0.3, 0), Vector3.yAxis, 40, WHITE, 0.6)
boom(pos, 6)
end
addHeader(op, "6. LIGHTNING STRIKE")
addLabel(op, "Press the button to call a lightning bolt on the spot you are looking at: flash, bolt, thunder and shockwave. It is a visual effect on your screen.")
addAction(op, "Strike Where I Look", function()
local cam = workspace.CurrentCamera
local hit = ray(cam.CFrame.Position, cam.CFrame.LookVector * 800, { player.Character, activeChar() })
strike(hit and hit.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 120))
sfx("thud")
end)
addHeader(op, "SSS+ RANK")
addLabel(op, "The top-tier mods. All of them change only YOUR character and YOUR screen: no pushing, flinging or touching other players. Visual effects (bolts, meteors, shadows) are local; a server that checks speed or damage can still override the stats.")
local GOLD = Color3.fromRGB(255, 205, 60)
addHeader(op, "SSS+ ASCENSION")
addLabel(op, "One toggle for the full rank: locked max health, 110 speed, 130 jump, a floating SSS+ RANK title, golden aura, light and pulsing shockwave rings. Your old speed and jump come back when you turn it off.")
local AS = { conn = nil, objs = {}, prev = nil }
local function asStop()
if AS.conn then AS.conn:Disconnect() AS.conn = nil end
for _, o in ipairs(AS.objs) do pcall(function() o:Destroy() end) end
AS.objs = {}
local h = getHum()
if h then pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end) end
if AS.prev then
S.walk, S.jump = AS.prev[1], AS.prev[2]
AS.prev = nil
statsDirty = true
applyStats()
end
end
addToggle(op, "SSS+ Ascension", function()
asStop()
local char, r, h = activeChar(), getRoot(), getHum()
if not char or not r or not h then return end
AS.prev = AS.prev or { S.walk, S.jump }
S.walk, S.jump = 110, 130
statsDirty = true
applyStats()
pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
local hl = Instance.new("Highlight")
hl.FillColor, hl.OutlineColor = GOLD, WHITE
hl.FillTransparency, hl.OutlineTransparency = 0.7, 0.1
hl.Parent = char
local light = Instance.new("PointLight")
light.Color, light.Range, light.Brightness = GOLD, 24, 2.5
light.Parent = r
local pe = MOB.pe()
pe.Rate = 30
pe.Lifetime = NumberRange.new(0.8, 1.4)
pe.Speed = NumberRange.new(2, 6)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(GOLD, WHITE)
pe.LightEmission = 1
pe.SpreadAngle = Vector2.new(180, 180)
pe.Parent = r
local head = char:FindFirstChild("Head")
if head then
local bb = Instance.new("BillboardGui")
bb.Size = UDim2.fromOffset(190, 44)
bb.StudsOffset = Vector3.new(0, 3.4, 0)
bb.AlwaysOnTop = true
bb.Adornee = head
bb.Parent = head
local tl = Instance.new("TextLabel")
tl.Size = UDim2.fromScale(1, 1)
tl.BackgroundTransparency = 1
tl.Font = FONT
tl.TextScaled = true
tl.Text = "SSS+ RANK"
tl.TextColor3 = GOLD
tl.TextStrokeTransparency = 0
tl.Parent = bb
table.insert(AS.objs, bb)
end
table.insert(AS.objs, hl)
table.insert(AS.objs, light)
table.insert(AS.objs, pe)
local ringT, t = 0, 0
AS.conn = RunService.Heartbeat:Connect(function(dt)
local rr, hh = getRoot(), getHum()
if not rr or not hh then return end
t += dt
ringT += dt
if hh.Health < hh.MaxHealth then hh.Health = hh.MaxHealth end
hl.FillTransparency = 0.7 + math.sin(t * 4) * 0.12
if ringT > 1.4 then
ringT = 0
MOB.flyRing(rr.Position - Vector3.new(0, 2.8, 0), Vector3.yAxis, 18, GOLD, 0.7)
end
end)
end, asStop)
addHeader(op, "THUNDER GOD")
addLabel(op, "A storm follows you. Lightning keeps crashing down in a ring around you (never on you), with flashes, thunder and shockwaves.")
local TG = { rate = 0.5, radius = 35 }
local tgConn
local function tgStop() if tgConn then tgConn:Disconnect() tgConn = nil end end
addToggle(op, "Thunder God", function()
tgStop()
local acc = 0
tgConn = RunService.Heartbeat:Connect(function(dt)
acc += dt
if acc < TG.rate then return end
acc = 0
local r = getRoot()
if not r then return end
local a, d = math.random() * math.pi * 2, TG.radius * (0.45 + math.random() * 0.55)
local x, z = r.Position.X + math.cos(a) * d, r.Position.Z + math.sin(a) * d
strike(groundAt(x, z, r.Position.Y))
end)
end, tgStop)
addStepper(op, "Storm Interval (s)", 0.1, 2, 0.1, TG.rate, function(v) TG.rate = v end)
addStepper(op, "Storm Radius", 15, 90, 5, TG.radius, function(v) TG.radius = v end)
addHeader(op, "METEOR STORM")
addLabel(op, "Flaming meteors rain down around the spot you are looking at and explode on impact. Visual only on your screen.")
local MS = { rate = 0.3, radius = 40 }
local msConn
local function msStop() if msConn then msConn:Disconnect() msConn = nil end end
addToggle(op, "Meteor Storm", function()
msStop()
local acc = 0
msConn = RunService.Heartbeat:Connect(function(dt)
acc += dt
if acc < MS.rate then return end
acc = 0
local cam = workspace.CurrentCamera
local hit = ray(cam.CFrame.Position, cam.CFrame.LookVector * 600, { player.Character, activeChar() })
local aim = hit and hit.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 100)
local a, d = math.random() * math.pi * 2, math.random() * MS.radius
local target = groundAt(aim.X + math.cos(a) * d, aim.Z + math.sin(a) * d, aim.Y)
local rock = Instance.new("Part")
rock.Shape = Enum.PartType.Block
rock.Size = Vector3.one * (3 + math.random() * 3)
rock.Material = Enum.Material.Neon
rock.Color = Color3.fromRGB(255, 110, 30)
rock.Anchored, rock.CanCollide, rock.CanQuery, rock.CanTouch = true, false, false, false
rock.Position = target + Vector3.new(math.random(-40, 40), 170, math.random(-40, 40))
rock.Parent = workspace
local pe = MOB.pe()
pe.Rate = 80
pe.Lifetime = NumberRange.new(0.4, 0.8)
pe.Speed = NumberRange.new(1, 4)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 60, 20))
pe.LightEmission = 1
pe.Parent = rock
local tw = MOB.TS:Create(rock, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = target, Orientation = Vector3.new(720, 540, 360) })
tw.Completed:Connect(function()
MOB.flyRing(target + Vector3.new(0, 0.3, 0), Vector3.yAxis, 26, Color3.fromRGB(255, 140, 40), 0.55)
boom(target, 10)
rock:Destroy()
end)
tw:Play()
Debris:AddItem(rock, 3)
end)
end, msStop)
addStepper(op, "Meteor Interval (s)", 0.1, 1.5, 0.1, MS.rate, function(v) MS.rate = v end)
addStepper(op, "Meteor Spread", 10, 100, 5, MS.radius, function(v) MS.radius = v end)
addHeader(op, "SHADOW ARMY")
addLabel(op, "Dark copies of your avatar follow you in formation, smoothly trailing behind. They are frozen statues for show: they don't fight and aren't visible to other players.")
local SA = { count = 4 }
local saConn, saList = nil, {}
local function saStop()
if saConn then saConn:Disconnect() saConn = nil end
for _, c in ipairs(saList) do pcall(function() c:Destroy() end) end
saList = {}
end
addToggle(op, "Shadow Army", function()
saStop()
local char = player.Character
local r = getRoot()
if not char or not r then return end
char.Archivable = true
for i = 1, SA.count do
local cl = char:Clone()
if cl then
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("BasePart") then
d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
d.Color = Color3.fromRGB(20, 10, 35)
d.Material = Enum.Material.Neon
if d.Name ~= "HumanoidRootPart" then d.Transparency = math.max(d.Transparency, 0.15) end
elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Decal") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
d:Destroy()
end
end
local hh = cl:FindFirstChildOfClass("Humanoid")
if hh then hh.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
local hl = Instance.new("Highlight")
hl.FillColor, hl.OutlineColor = Color3.fromRGB(120, 40, 220), Color3.fromRGB(190, 120, 255)
hl.FillTransparency, hl.OutlineTransparency = 0.5, 0
hl.Parent = cl
cl.Parent = workspace
table.insert(saList, cl)
end
end
local t = 0
saConn = RunService.Heartbeat:Connect(function(dt)
local rr = getRoot()
if not rr then return end
t += dt
local n = #saList
for i, cl in ipairs(saList) do
if cl.Parent then
local row, col = math.ceil(i / 2), (i % 2 == 0) and 1 or -1
local off = CFrame.new(col * (3 + row * 1.5), math.sin(t * 2 + i) * 0.3, 4 + row * 3.5)
local goal = rr.CFrame * off
local cur = cl:GetPivot()
cl:PivotTo(cur:Lerp(goal, math.clamp(dt * (9 - row), 0.02, 1)))
end
end
end)
end, saStop)
addStepper(op, "Shadow Count", 2, 8, 2, SA.count, function(v)
SA.count = v
end)
addLabel(op, "Change Shadow Count, then switch Shadow Army off and on to rebuild the formation.")
addHeader(op, "BLACK HOLE")
addLabel(op, "A dark singularity floats in front of you and sucks nearby loose parts into a spinning vortex. Only parts your client owns will move, and it never touches players.")
local BH = { radius = 60, pull = 70 }
local bhConn, bhPart
local function bhStop()
if bhConn then bhConn:Disconnect() bhConn = nil end
if bhPart then bhPart:Destroy() bhPart = nil end
end
addToggle(op, "Black Hole", function()
bhStop()
local p = Instance.new("Part")
p.Shape = Enum.PartType.Ball
p.Size = Vector3.one * 7
p.Color = Color3.new(0, 0, 0)
p.Material = Enum.Material.SmoothPlastic
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
p.Parent = workspace
bhPart = p
local pe = MOB.pe()
pe.Rate = 120
pe.Lifetime = NumberRange.new(0.6, 1)
pe.Speed = NumberRange.new(-14, -8)
pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0) })
pe.Color = ColorSequence.new(Color3.fromRGB(170, 90, 255), Color3.fromRGB(40, 0, 80))
pe.LightEmission = 1
pe.SpreadAngle = Vector2.new(180, 180)
pe.Parent = p
local ring = Instance.new("Part")
ring.Shape = Enum.PartType.Cylinder
ring.Size = Vector3.new(0.5, 20, 20)
ring.Material = Enum.Material.Neon
ring.Color = Color3.fromRGB(170, 90, 255)
ring.Transparency = 0.35
ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow = true, false, false, false, false
ring.Parent = p
local ring2 = ring:Clone()
ring2.Size = Vector3.new(0.3, 28, 28)
ring2.Color = Color3.fromRGB(255, 140, 40)
ring2.Transparency = 0.6
ring2.Parent = p
local acc, t = 0, 0
bhConn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not p.Parent then return end
t += dt
ring.CFrame = CFrame.new(p.Position) * CFrame.Angles(0, t * 3, 0) * CFrame.Angles(0, 0, math.rad(90))
ring2.CFrame = CFrame.new(p.Position) * CFrame.Angles(math.rad(12), -t * 2, 0) * CFrame.Angles(0, 0, math.rad(90))
local center = r.Position + r.CFrame.LookVector * 22 + Vector3.new(0, 8, 0)
p.Position = center + Vector3.new(0, math.sin(t * 2) * 0.8, 0)
acc += dt
if acc < 0.1 then return end
acc = 0
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { player.Character, activeChar(), p }
ovp.MaxParts = 80
for _, q in ipairs(workspace:GetPartBoundsInRadius(center, BH.radius, ovp)) do
if not q.Anchored then
local m = q:FindFirstAncestorOfClass("Model")
if not (m and m:FindFirstChildOfClass("Humanoid")) then
local d = center - q.Position
if d.Magnitude > 3 then
local tang = Vector3.new(-d.Z, 0, d.X).Unit
q.AssemblyLinearVelocity = d.Unit * BH.pull + tang * (BH.pull * 0.8)
end
end
end
end
end)
end, bhStop)
addStepper(op, "Hole Radius", 20, 150, 10, BH.radius, function(v) BH.radius = v end)
addStepper(op, "Hole Pull", 20, 200, 10, BH.pull, function(v) BH.pull = v end)
addHeader(trollP, "MORE TROLLS")
addLabel(trollP, "These only move or change YOUR character. They never push, fling or touch other players.")
local SB = { speed = 20 }
local sbConn
local function sbStop() if sbConn then sbConn:Disconnect() sbConn = nil end end
addToggle(trollP, "Spin Bot", function()
sbStop()
sbConn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if r then r.CFrame = r.CFrame * CFrame.Angles(0, SB.speed * dt, 0) end
end)
end, sbStop)
addStepper(trollP, "Spin Speed", 2, 60, 2, SB.speed, function(v) SB.speed = v end)
local mwConn
local function mwStop()
if mwConn then mwConn:Disconnect() mwConn = nil end
local h = getHum()
if h then h.AutoRotate = true end
end
addToggle(trollP, "Moonwalk (face backwards)", function()
mwStop()
mwConn = RunService.RenderStepped:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h then return end
h.AutoRotate = false
local mv = h.MoveDirection
if mv.Magnitude > 0.1 then r.CFrame = CFrame.lookAt(r.Position, r.Position - Vector3.new(mv.X, 0, mv.Z)) end
end)
end, mwStop)
local hcConn, hcBv
local function hcStop()
if hcConn then hcConn:Disconnect() hcConn = nil end
if hcBv then hcBv:Destroy() hcBv = nil end
end
addToggle(trollP, "Helicopter (spin + hover up)", function()
hcStop()
local r = getRoot()
if not r then return end
hcBv = Instance.new("BodyVelocity")
hcBv.MaxForce = Vector3.new(0, 1e6, 0)
hcBv.Velocity = Vector3.new(0, 18, 0)
hcBv.Parent = r
hcConn = RunService.Heartbeat:Connect(function(dt)
local rr = getRoot()
if rr then rr.CFrame = rr.CFrame * CFrame.Angles(0, 25 * dt, 0) end
end)
end, hcStop)
local decoys = {}
addAction(trollP, "Place Decoy Statue", function()
local c = player.Character
if not c then return end
c.Archivable = true
local cl = c:Clone()
if not cl then return end
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false
elseif d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
end
local h = cl:FindFirstChildOfClass("Humanoid")
if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
cl.Parent = workspace
table.insert(decoys, cl)
sfx("pop", 1)
end)
addAction(trollP, "Remove Decoy Statues", function()
for _, d in ipairs(decoys) do pcall(function() d:Destroy() end) end
decoys = {}
end)
addAction(trollP, "Ragdoll Myself (3s)", function()
local h = getHum()
if not h then return end
h:ChangeState(Enum.HumanoidStateType.Ragdoll)
h.PlatformStand = true
task.delay(3, function()
if h.Parent then
h.PlatformStand = false
h:ChangeState(Enum.HumanoidStateType.GettingUp)
end
end)
end)
addAction(trollP, "Say Menu Credit In Chat", function()
MOB.sendChat("HEH HEH MENU REBORN V" .. HH_UPDATE.version .. " LOADED - Creator: " .. MOB.CREATOR)
end)
end)()
;(function()
local function disc(c) if c then c:Disconnect() end return nil end
addHeader(moveP, "BUNNY HOP / RAMP / RESPAWN")
local bhConn
addToggle(moveP, "Bunny Hop (auto-jump while moving)", function()
bhConn = disc(bhConn)
bhConn = RunService.Heartbeat:Connect(function()
local h = getHum()
if h and h.MoveDirection.Magnitude > 0.1 and h.FloorMaterial ~= Enum.Material.Air then
h:ChangeState(Enum.HumanoidStateType.Jumping)
end
end)
end, function() bhConn = disc(bhConn) end)
local SR = { max = 3, base = nil, cur = nil, conn = nil }
local function srStop()
SR.conn = disc(SR.conn)
if SR.base then
S.walk = SR.base
SR.base, SR.cur = nil, nil
statsDirty = true
applyStats()
end
end
addToggle(moveP, "Speed Ramp (faster the longer you run)", function()
srStop()
SR.base = S.walk
SR.cur = S.walk
local acc = 0
SR.conn = RunService.Heartbeat:Connect(function(dt)
local h = getHum()
if not h or not SR.base then return end
if h.MoveDirection.Magnitude > 0.1 then
SR.cur = math.min(SR.base * SR.max, SR.cur + dt * SR.base * 0.6)
else
SR.cur = math.max(SR.base, SR.cur - dt * SR.base * 3)
end
acc += dt
if acc > 0.1 then
acc = 0
S.walk = SR.cur
statsDirty = true
applyStats()
end
end)
end, srStop)
addStepper(moveP, "Ramp Max Multiplier", 1.5, 6, 0.5, SR.max, function(v) SR.max = v end)
local rdConn, deathCF
local function rdHook(c)
local h = c:WaitForChild("Humanoid", 5)
local r = c:WaitForChild("HumanoidRootPart", 5)
if h and r then h.Died:Connect(function() deathCF = r.CFrame end) end
end
addToggle(moveP, "Respawn Where I Died", function()
rdConn = disc(rdConn)
if player.Character then task.spawn(rdHook, player.Character) end
rdConn = player.CharacterAdded:Connect(function(c)
local r = c:WaitForChild("HumanoidRootPart", 5)
task.wait(0.4)
if r and deathCF then
r.CFrame = deathCF + Vector3.new(0, 3, 0)
deathCF = nil
end
rdHook(c)
end)
end, function() rdConn = disc(rdConn) end)
local CR = { prev = nil }
local function crStop()
local h = getHum()
if h then h.CameraOffset = Vector3.zero end
if CR.prev then
S.walk = CR.prev
CR.prev = nil
statsDirty = true
applyStats()
end
end
addToggle(moveP, "Crouch Walk (slow + low camera)", function()
local h = getHum()
if not h then return end
if not CR.prev then CR.prev = S.walk end
S.walk = 8
statsDirty = true
applyStats()
h.CameraOffset = Vector3.new(0, -1.6, 0)
end, crStop)
addToggle(moveP, "Anti Stumble (no tripping or ragdoll)", function()
local h = getHum()
if not h then return end
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
end)
end, function()
local h = getHum()
if not h then return end
pcall(function()
h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
end)
end)
addAction(moveP, "Respawn Now (reset character)", function()
local h = getHum()
if h then h.Health = 0 end
end)
addHeader(funP, "AFK DANCE")
local AF = { conn = nil, track = nil, last = os.clock(), inputConn = nil }
local function afStop()
AF.conn = disc(AF.conn)
AF.inputConn = disc(AF.inputConn)
if AF.track then pcall(function() AF.track:Stop(0.3) end) AF.track = nil end
end
addToggle(funP, "AFK Dance (dance when idle 8s)", function()
afStop()
AF.last = os.clock()
AF.inputConn = UIS.InputBegan:Connect(function() AF.last = os.clock() end)
AF.conn = RunService.Heartbeat:Connect(function()
local h = getHum()
if not h then return end
if h.MoveDirection.Magnitude > 0.1 then AF.last = os.clock() end
local idle = os.clock() - AF.last > 8
if idle and not AF.track then
local an = h:FindFirstChildOfClass("Animator")
if not an then an = Instance.new("Animator") an.Parent = h end
local rig = (h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
local list = ANIMS[rig]
local pick = list[math.random(5, math.min(7, #list))]
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. pick[2]
local ok, tr = pcall(function() return an:LoadAnimation(a) end)
if ok and tr then
tr.Looped = true
tr.Priority = Enum.AnimationPriority.Action
tr:Play(0.3)
AF.track = tr
end
elseif not idle and AF.track then
pcall(function() AF.track:Stop(0.3) end)
AF.track = nil
end
end)
end, afStop)
addHeader(visualP, "BLOOM / FOG / WATER")
local function fx(class, name, props)
local o = Lighting:FindFirstChild(name)
if o then o:Destroy() end
o = Instance.new(class)
o.Name = name
for k, v in pairs(props) do o[k] = v end
o.Parent = Lighting
return o
end
local function kill(name)
local o = Lighting:FindFirstChild(name)
if o then o:Destroy() end
end
local BL = { i = 1.2 }
addToggle(visualP, "Bloom Glow", function()
fx("BloomEffect", "HH_Bloom2", { Intensity = BL.i, Size = 40, Threshold = 0.8 })
end, function() kill("HH_Bloom2") end)
addStepper(visualP, "Bloom Intensity", 0.2, 4, 0.2, BL.i, function(v)
BL.i = v
local o = Lighting:FindFirstChild("HH_Bloom2")
if o then o.Intensity = v end
end)
addToggle(visualP, "Sun Rays", function()
fx("SunRaysEffect", "HH_Sun2", { Intensity = 0.3, Spread = 1 })
end, function() kill("HH_Sun2") end)
addToggle(visualP, "Depth of Field (blur far away)", function()
fx("DepthOfFieldEffect", "HH_Dof2", { FarIntensity = 0.5, FocusDistance = 35, InFocusRadius = 30, NearIntensity = 0 })
end, function() kill("HH_Dof2") end)
addToggle(visualP, "Dream Glow (soft bloom + warm tint)", function()
fx("BloomEffect", "HH_Dream1", { Intensity = 1.6, Size = 56, Threshold = 0.7 })
fx("BlurEffect", "HH_Dream2", { Size = 4 })
fx("ColorCorrectionEffect", "HH_Dream3", { TintColor = Color3.fromRGB(255, 232, 245), Saturation = 0.25, Brightness = 0.03 })
end, function()
kill("HH_Dream1") kill("HH_Dream2") kill("HH_Dream3")
end)
local FG = { dist = 300, ci = 1, startOrig = Lighting.FogStart, endOrig = Lighting.FogEnd, colOrig = Lighting.FogColor, on = false }
local FOG_COLS = {
{ "Gray", Color3.fromRGB(160, 160, 170) }, { "Blue", Color3.fromRGB(110, 150, 230) },
{ "Purple", Color3.fromRGB(150, 90, 220) }, { "Red", Color3.fromRGB(220, 60, 60) },
{ "Green", Color3.fromRGB(90, 200, 120) }, { "Black", Color3.fromRGB(10, 10, 14) },
}
local function fogApply()
if not FG.on then return end
Lighting.FogStart = 0
Lighting.FogEnd = FG.dist
Lighting.FogColor = FOG_COLS[FG.ci][2]
end
addToggle(visualP, "Custom Fog", function()
FG.on = true
FG.startOrig, FG.endOrig, FG.colOrig = Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor
fogApply()
end, function()
FG.on = false
Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = FG.startOrig, FG.endOrig, FG.colOrig
end)
addStepper(visualP, "Fog Distance", 50, 1500, 50, FG.dist, function(v) FG.dist = v fogApply() end)
local fogBtn
fogBtn = addAction(visualP, "Fog Color: Gray (tap to change)", function()
FG.ci = FG.ci % #FOG_COLS + 1
fogBtn.Text = "Fog Color: " .. FOG_COLS[FG.ci][1] .. " (tap to change)"
fogBtn:SetAttribute("S", string.lower(fogBtn.Text))
fogApply()
end)
local WC = { ci = 0, orig = nil }
local WATER = {
{ "Turquoise", Color3.fromRGB(40, 220, 200) }, { "Pink", Color3.fromRGB(255, 110, 190) },
{ "Toxic Green", Color3.fromRGB(120, 255, 60) }, { "Purple", Color3.fromRGB(150, 70, 230) },
{ "Blood Red", Color3.fromRGB(190, 20, 30) },
}
local waterBtn
waterBtn = addAction(visualP, "Water Color: Default (tap to change)", function()
local t = workspace.Terrain
if not WC.orig then WC.orig = t.WaterColor end
WC.ci += 1
if WC.ci > #WATER then
WC.ci = 0
t.WaterColor = WC.orig
waterBtn.Text = "Water Color: Default (tap to change)"
else
t.WaterColor = WATER[WC.ci][2]
waterBtn.Text = "Water Color: " .. WATER[WC.ci][1] .. " (tap to change)"
end
waterBtn:SetAttribute("S", string.lower(waterBtn.Text))
end)
local SF = { conn = nil, base = nil }
local function sfStop()
SF.conn = disc(SF.conn)
if SF.base then workspace.CurrentCamera.FieldOfView = SF.base SF.base = nil end
end
addToggle(visualP, "Speed FOV (view widens when fast)", function()
sfStop()
SF.base = workspace.CurrentCamera.FieldOfView
SF.conn = RunService.RenderStepped:Connect(function(dt)
local r = getRoot()
if not r then return end
local cam = workspace.CurrentCamera
local goal = SF.base + math.clamp(r.AssemblyLinearVelocity.Magnitude - 20, 0, 80) * 0.4
cam.FieldOfView += (goal - cam.FieldOfView) * (1 - math.exp(-6 * dt))
end)
end, sfStop)
end)()
;(function()
local TS = MOB.TS
local conns = {}
local function bind(sig, fn)
local c = sig:Connect(fn)
table.insert(conns, c)
return c
end
table.insert(shutdownHooks, function()
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end)
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, WHITE),
ColorSequenceKeypoint.new(0.5, ACCENT:Lerp(WHITE, 0.3)),
ColorSequenceKeypoint.new(1, WHITE),
})
tg.Offset = Vector2.new(-1, 0)
tg.Parent = title
TS:Create(tg, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(1, 0) }):Play()
local sh = Instance.new("Frame")
sh.Size = UDim2.new(0.25, 0, 0, 2)
sh.Position = UDim2.new(-0.3, 0, 1, -2)
sh.BackgroundColor3 = WHITE
sh.BackgroundTransparency = 0.3
sh.BorderSizePixel = 0
sh.Active = false
sh.ZIndex = 5
sh.Parent = bar
local sg = Instance.new("UIGradient")
sg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
sg.Parent = sh
TS:Create(sh, TweenInfo.new(2.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.new(1.05, 0, 1, -2) }):Play()
local brackets = {}
for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
for i = 1, 2 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(c[1], c[2])
f.Position = UDim2.new(c[1], c[1] == 0 and 3 or -3, c[2], c[2] == 0 and 3 or -3)
f.Size = (i == 1) and UDim2.fromOffset(16, 2) or UDim2.fromOffset(2, 16)
f.BackgroundColor3 = ACCENT
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 20
f.Parent = main
table.insert(brackets, f)
end
end
local t0, acc = 0, 0
bind(RunService.Heartbeat, function(dt)
if unloaded then return end
t0 += dt
if stroke and stroke.Parent then
stroke.Transparency = 0.05 + (math.sin(t0 * 2.2) + 1) * 0.12
end
acc += dt
if acc > 0.25 then
acc = 0
for _, f in ipairs(brackets) do f.BackgroundColor3 = ACCENT end
tg.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, WHITE),
ColorSequenceKeypoint.new(0.5, ACCENT:Lerp(WHITE, 0.3)),
ColorSequenceKeypoint.new(1, WHITE),
})
end
end)
local function press(b)
if b:FindFirstChild("HH_Press") then return end
local sc = Instance.new("UIScale")
sc.Name = "HH_Press"
sc.Parent = b
local function to(v, t, st)
TS:Create(sc, TweenInfo.new(t, st or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = v }):Play()
end
b.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then to(0.95, 0.07) end
end)
b.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then to(1, 0.2, Enum.EasingStyle.Back) end
end)
b.MouseLeave:Connect(function() to(1, 0.12) end)
end
for _, d in ipairs(gui:GetDescendants()) do
if d:IsA("TextButton") then press(d) end
end
bind(gui.DescendantAdded, function(d)
if d:IsA("TextButton") then task.defer(press, d) end
end)
bind(main:GetPropertyChangedSignal("Visible"), function()
if main.Visible and MOB.ready then
local us = main:FindFirstChildOfClass("UIScale")
if us then
local f = MOB.fit()
us.Scale = f * 0.9
TS:Create(us, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = f }):Play()
end
end
end)
for i = 1, 7 do
task.spawn(function()
local f = Instance.new("Frame")
local sz = 3 + (i % 3) * 2
f.Size = UDim2.fromOffset(sz, sz)
f.BackgroundColor3 = ACCENT
f.BackgroundTransparency = 0.88
f.BorderSizePixel = 0
f.Active = false
f.ZIndex = 0
f.Parent = main
task.wait(i * 0.7)
while f.Parent and not unloaded do
local x = math.random()
f.Position = UDim2.fromScale(x, 1.02)
f.BackgroundColor3 = ACCENT
local tw = TS:Create(f, TweenInfo.new(7 + math.random() * 5, Enum.EasingStyle.Linear), {
Position = UDim2.fromScale(x, -0.02), Rotation = 120,
})
tw:Play()
tw.Completed:Wait()
f.Rotation = 0
end
end)
end
end)()
;(function()
local TS = MOB.TS
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local WH = Color3.new(1, 1, 1)
do
local F, Sp, Sm = MOB.FIRE, MOB.SPARK, MOB.SMOKE
F.c0, F.c1, F.rate, F.size0, F.rise, F.drift, F.life, F.radius = C(255, 240, 120), C(210, 40, 15), 42, 0.95, 9, 1.8, 1.05, 1.5
Sp.c0, Sp.c1, Sp.rate, Sp.radius, Sp.rise, Sp.drift, Sp.size0 = C(255, 235, 120), C(255, 255, 255), 24, 4, 3.5, 4, 0.5
Sm.rate, Sm.size1, Sm.life, Sm.radius, Sm.rise = 12, 3.2, 2.4, 1.4, 5
end
local fxGui = Instance.new("ScreenGui")
fxGui.Name = "HH_FX"
fxGui.IgnoreGuiInset = true
fxGui.ResetOnSpawn = false
fxGui.DisplayOrder = 90
fxGui.Parent = MOB.guiRoot()
local running = {}
local function stopFx(key)
local r = running[key]
if not r then return end
running[key] = nil
for _, c in ipairs(r.conns) do pcall(function() c:Disconnect() end) end
for _, o in ipairs(r.objs) do pcall(function() o:Destroy() end) end
end
table.insert(shutdownHooks, function()
for k in pairs(running) do stopFx(k) end
pcall(function() fxGui:Destroy() end)
end)
local function newRun(key)
stopFx(key)
local r = { conns = {}, objs = {}, key = key }
running[key] = r
return r
end
local function bind(r, sig, fn) table.insert(r.conns, sig:Connect(fn)) end
local function ui(r, class, props)
local o = Instance.new(class)
local par = props.Parent or fxGui
props.Parent = nil
for k, v in pairs(props) do o[k] = v end
if o:IsA("GuiObject") then o.Active = false o.BorderSizePixel = 0 end
o.Parent = par
table.insert(r.objs, o)
return o
end
local function motes(r, o)
local acc = 0
bind(r, RunService.Heartbeat, function(dt)
local root = getRoot()
if not root then return end
acc += dt * o.rate
local n = 0
while acc >= 1 and n < 3 do
acc -= 1
n += 1
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = o.rainbow and Color3.fromHSV((os.clock() * 0.3 + math.random() * 0.3) % 1, 0.85, 1) or o.colors[math.random(#o.colors)]
local sz = o.size * (0.6 + math.random() * 0.8)
p.Size = Vector3.new(sz, sz, sz)
local a, d = math.random() * math.pi * 2, math.random() * o.radius
local start = root.Position + Vector3.new(math.cos(a) * d, (o.y or 0) + (math.random() - 0.5) * (o.h or 4), math.sin(a) * d)
p.CFrame = CFrame.new(start) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
p.Parent = workspace
TS:Create(p, TweenInfo.new(o.life, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
Position = start + Vector3.new((math.random() - 0.5) * o.drift, o.rise, (math.random() - 0.5) * o.drift),
Size = Vector3.new(0.05, 0.05, 0.05),
Transparency = 1,
Orientation = Vector3.new(math.random(-360, 360), math.random(-360, 360), 0),
}):Play()
Debris:AddItem(p, o.life + 0.1)
end
if acc > 4 then acc = 0 end
end)
end
local function orbit(r, o)
local list = {}
for i = 1, o.n do
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Size = Vector3.new(o.size, o.size, o.size)
p.Color = o.colors and o.colors[(i - 1) % #o.colors + 1] or ACCENT
p.Parent = workspace
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, o.size * 0.5, 0), Vector3.new(0, -o.size * 0.5, 0)
a0.Parent, a1.Parent = p, p
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.45
tr.LightEmission = 1
tr.Color = ColorSequence.new(p.Color, WH)
tr.Transparency = NumberSequence.new(0.15, 1)
tr.Parent = p
list[i] = p
table.insert(r.objs, p)
end
local t = 0
bind(r, RunService.Heartbeat, function(dt)
local root = getRoot()
if not root then return end
t += dt * o.speed
for i, p in ipairs(list) do
if p.Parent then
local a = t + (i / #list) * math.pi * 2
local y = (o.y or 0) + math.sin(t * 1.3 + i) * (o.bob or 0.6)
p.CFrame = CFrame.new(root.Position + Vector3.new(math.cos(a) * o.radius, y, math.sin(a) * o.radius)) * CFrame.Angles(t, t * 1.2, 0)
if o.rainbow then p.Color = Color3.fromHSV((t * 0.15 + i / #list) % 1, 0.85, 1) end
end
end
end)
end
local function glow(r, o)
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness, l.Shadows = o.col, o.range, o.br, false
l.Parent = getRoot()
table.insert(r.objs, l)
local t = 0
bind(r, RunService.Heartbeat, function(dt)
t += dt
local root = getRoot()
if root and l.Parent ~= root then l.Parent = root end
l.Brightness = o.br * (1 + (o.flick and math.noise(t * 8, 0.5, 0.1) * 0.7 or math.sin(t * 3) * 0.2))
end)
end
local function arcs(r, o)
local acc = 0
bind(r, RunService.Heartbeat, function(dt)
local root = getRoot()
if not root then return end
acc += dt
if acc < o.rate then return end
acc = 0
local prev = root.Position + Vector3.new((math.random() - 0.5) * 2, (math.random() - 0.5) * 4, (math.random() - 0.5) * 2)
local dir = Vector3.new(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5)
dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.yAxis
for _ = 1, 4 do
local nxt = prev + dir * 1.7 + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.4
local len = (nxt - prev).Magnitude
if len > 0.05 then
local s = Instance.new("Part")
s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch, s.CastShadow = true, false, false, false, false
s.Material = Enum.Material.Neon
s.Color = o.colors[math.random(#o.colors)]
s.Size = Vector3.new(0.12, 0.12, len)
s.CFrame = CFrame.lookAt((prev + nxt) / 2, nxt)
s.Parent = workspace
TS:Create(s, TweenInfo.new(0.25), { Transparency = 1 }):Play()
Debris:AddItem(s, 0.3)
end
prev = nxt
end
end)
end
local function ping(color, size, life)
local root = getRoot()
if not root then return end
local p = Instance.new("Part")
p.Shape = Enum.PartType.Cylinder
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = color
p.Transparency = 0.25
p.Size = Vector3.new(0.25, 2, 2)
p.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
p.Parent = workspace
TS:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = Vector3.new(0.25, size, size), Transparency = 1,
}):Play()
Debris:AddItem(p, life + 0.1)
end
local function pulse(r, o)
task.spawn(function()
while running[r.key] == r and not unloaded do
ping(o.col, o.size or 40, 1.3)
task.wait(0.12)
ping(WH, (o.size or 40) * 0.6, 0.9)
task.wait(o.every)
end
end)
end
local function edge(r, col, base)
local fr = {}
local defs = {
{ UDim2.new(1, 0, 0.2, 0), UDim2.fromScale(0, 0), 90 },
{ UDim2.new(1, 0, 0.2, 0), UDim2.fromScale(0, 0.8), 270 },
{ UDim2.new(0.12, 0, 1, 0), UDim2.fromScale(0, 0), 0 },
{ UDim2.new(0.12, 0, 1, 0), UDim2.fromScale(0.88, 0), 180 },
}
for _, d in ipairs(defs) do
local f = ui(r, "Frame", { Size = d[1], Position = d[2], BackgroundColor3 = col, BackgroundTransparency = base })
local g = Instance.new("UIGradient")
g.Rotation = d[3]
g.Transparency = NumberSequence.new(0.2, 1)
g.Parent = f
fr[#fr + 1] = f
end
local t = 0
bind(r, RunService.RenderStepped, function(dt)
t += dt
local v = base + math.sin(t * 2) * 0.07
for _, f in ipairs(fr) do f.BackgroundTransparency = v end
end)
end
local function burst(col)
local edges = {
{ UDim2.new(1, 0, 0.2, 0), UDim2.fromScale(0, 0), 90 },
{ UDim2.new(1, 0, 0.2, 0), UDim2.fromScale(0, 0.8), 270 },
{ UDim2.new(0.12, 0, 1, 0), UDim2.fromScale(0, 0), 0 },
{ UDim2.new(0.12, 0, 1, 0), UDim2.fromScale(0.88, 0), 180 },
}
for _, e in ipairs(edges) do
local f = Instance.new("Frame")
f.Size, f.Position = e[1], e[2]
f.BackgroundColor3 = col
f.BorderSizePixel = 0
f.Active = false
local g = Instance.new("UIGradient")
g.Rotation = e[3]
g.Transparency = NumberSequence.new(0.25, 1)
g.Parent = f
f.Parent = fxGui
TS:Create(f, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
Debris:AddItem(f, 0.7)
end
local root = getRoot()
if not root then return end
local base = root.Position - Vector3.new(0, 2.6, 0)
MOB.flyRing(base, Vector3.yAxis, 14, col, 0.5)
task.delay(0.08, function() MOB.flyRing(base, Vector3.yAxis, 26, WH, 0.6) end)
task.delay(0.16, function() MOB.flyRing(base, Vector3.yAxis, 38, col, 0.7) end)
local colm = Instance.new("Part")
colm.Shape = Enum.PartType.Cylinder
colm.Anchored, colm.CanCollide, colm.CanQuery, colm.CanTouch, colm.CastShadow = true, false, false, false, false
colm.Material = Enum.Material.Neon
colm.Color = col
colm.Transparency = 0.35
colm.Size = Vector3.new(26, 3.5, 3.5)
colm.CFrame = CFrame.new(base + Vector3.new(0, 12, 0)) * CFrame.Angles(0, 0, math.rad(90))
colm.Parent = workspace
TS:Create(colm, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = Vector3.new(60, 0.3, 0.3), Transparency = 1,
CFrame = CFrame.new(base + Vector3.new(0, 28, 0)) * CFrame.Angles(0, 0, math.rad(90)),
}):Play()
Debris:AddItem(colm, 0.7)
MOB.pixels(base + Vector3.new(0, 2, 0), Vector3.yAxis, 22, col, 22, 0.8)
end
MOB.fxKit = { burst = burst, newRun = newRun, bind = bind }
local function rain() local t = {} for i = 0, 5 do t[#t + 1] = Color3.fromHSV(i / 6, 0.8, 1) end return t end
local PROFILES = {
{ "fire aura", function() return { col = C(255, 130, 30), motes = { colors = { C(255, 200, 60), C(255, 90, 20) }, rate = 14, radius = 3, y = -1, h = 4, rise = 7, drift = 2, size = 0.35, life = 1.2 }, glow = { col = C(255, 140, 50), range = 22, br = 2.5, flick = true }, edge = { C(255, 110, 20), 0.93 } } end },
{ "sparkles", function() return { col = C(255, 225, 120), motes = { colors = { C(255, 235, 130), WH }, rate = 16, radius = 6, y = 0, h = 6, rise = 3, drift = 3, size = 0.3, life = 1.6 }, orbit = { n = 5, radius = 4, y = 0.5, size = 0.3, speed = 1.6, colors = { C(255, 230, 120), WH } } } end },
{ "smoke", function() return { col = C(150, 150, 160), motes = { colors = { C(130, 130, 140), C(80, 80, 90) }, rate = 7, radius = 3, y = 0, h = 4, rise = 5, drift = 3, size = 0.7, life = 2.4 }, edge = { C(20, 20, 25), 0.94 } } end },
{ "light aura", function() return { col = C(255, 235, 170), motes = { colors = { C(255, 240, 190), WH }, rate = 10, radius = 5, y = 0, h = 6, rise = 4, drift = 2, size = 0.3, life = 1.7 }, glow = { col = C(255, 235, 170), range = 30, br = 3 }, pulse = { col = C(255, 235, 170), every = 2.2, size = 44 } } end },
{ "neon body", function() return { col = ACCENT, orbit = { n = 6, radius = 3.5, y = 0, size = 0.35, speed = 1.8, rainbow = true }, glow = { col = ACCENT, range = 20, br = 2 }, motes = { colors = { ACCENT, WH }, rate = 8, radius = 3, y = 0, h = 5, rise = 3, drift = 2, size = 0.28, life = 1.4 } } end },
{ "rainbow body", function() return { col = C(255, 120, 220), motes = { rainbow = true, rate = 18, radius = 4, y = 0, h = 6, rise = 4, drift = 3, size = 0.35, life = 1.6 }, orbit = { n = 8, radius = 4.2, y = 0, size = 0.32, speed = 2.2, rainbow = true } } end },
{ "rainbow trail", function() return { col = C(255, 200, 80), motes = { rainbow = true, rate = 24, radius = 1.6, y = -2.4, h = 1, rise = 1.2, drift = 1.5, size = 0.35, life = 1.3 } } end },
{ "big head", function() return { col = ACCENT, motes = { colors = { ACCENT, WH }, rate = 9, radius = 2.2, y = 2.8, h = 2, rise = 2.5, drift = 1.5, size = 0.3, life = 1.3 }, pulse = { col = ACCENT, every = 2.6, size = 26 } } end },
{ "headless", function() return { col = C(160, 90, 255), motes = { colors = { C(160, 90, 255), C(60, 20, 120) }, rate = 12, radius = 1.2, y = 2.6, h = 1, rise = 4, drift = 1.5, size = 0.3, life = 1.4 }, glow = { col = C(160, 90, 255), range = 12, br = 1.5, flick = true } } end },
{ "pet orb", function() return { col = ACCENT, orbit = { n = 3, radius = 5, y = 3, size = 0.4, speed = 1.5, colors = { ACCENT, WH } }, glow = { col = ACCENT, range = 18, br = 1.8 } } end },
{ "landing shockwave", function() return { col = ACCENT, pulse = { col = ACCENT, every = 2.4, size = 48 }, motes = { colors = { ACCENT, WH }, rate = 7, radius = 5, y = -2.4, h = 1, rise = 3, drift = 3, size = 0.3, life = 1.1 } } end },
{ "ice aura", function() return { col = C(150, 215, 255), motes = { colors = { C(210, 240, 255), C(120, 190, 255) }, rate = 14, radius = 5, y = 4, h = 3, rise = -6, drift = 3, size = 0.3, life = 1.8 }, pulse = { col = C(150, 215, 255), every = 2.4, size = 36 }, edge = { C(130, 200, 255), 0.92 } } end },
{ "electric", function() return { col = C(130, 210, 255), arcs = { rate = 0.12, colors = { C(150, 220, 255), WH } }, glow = { col = C(150, 220, 255), range = 20, br = 2.5, flick = true }, edge = { C(100, 180, 255), 0.94 } } end },
{ "galaxy", function() return { col = C(150, 100, 255), orbit = { n = 7, radius = 5, y = 0.5, size = 0.3, speed = 1, colors = { C(160, 90, 255), C(70, 130, 255), C(255, 120, 220) } }, motes = { colors = { C(160, 90, 255), C(70, 130, 255), C(255, 120, 220) }, rate = 10, radius = 6, y = 0, h = 6, rise = 2, drift = 3, size = 0.28, life = 2 }, edge = { C(110, 60, 220), 0.94 } } end },
{ "hearts", function() return { col = C(255, 100, 160), motes = { colors = { C(255, 90, 150), C(255, 170, 205) }, rate = 9, radius = 3, y = 0, h = 3, rise = 6, drift = 2, size = 0.45, life = 2 }, glow = { col = C(255, 120, 170), range = 14, br = 1.5 } } end },
{ "bubbles", function() return { col = C(160, 225, 255), motes = { colors = { C(190, 235, 255), WH }, rate = 9, radius = 4, y = -1, h = 3, rise = 5, drift = 2, size = 0.55, life = 2.4 }, pulse = { col = C(160, 225, 255), every = 3, size = 30 } } end },
{ "halo", function() return { col = C(255, 225, 120), orbit = { n = 4, radius = 1.6, y = 3.2, size = 0.28, speed = 3, bob = 0.1, colors = { C(255, 235, 140), WH } }, glow = { col = C(255, 230, 120), range = 16, br = 2 } } end },
{ "wings", function() return { col = ACCENT, motes = { colors = { ACCENT, WH }, rate = 14, radius = 3.5, y = 1, h = 3, rise = 3, drift = 3, size = 0.3, life = 1.5 }, orbit = { n = 6, radius = 3, y = 1, size = 0.28, speed = 2, colors = { ACCENT, WH } } } end },
{ "orbiting cubes", function() return { col = C(255, 120, 220), orbit = { n = 8, radius = 6.5, y = 0, size = 0.4, speed = 1.8, rainbow = true }, pulse = { col = ACCENT, every = 3, size = 40 } } end },
{ "firework", function() return { col = C(255, 180, 70), motes = { rainbow = true, rate = 10, radius = 3, y = 0, h = 6, rise = 12, drift = 6, size = 0.35, life = 1.4 } } end },
{ "afk", function() return { col = C(255, 120, 220), motes = { rainbow = true, rate = 12, radius = 5, y = 0, h = 5, rise = 3, drift = 3, size = 0.3, life = 1.6 }, edge = { C(255, 120, 220), 0.95 } } end },
{ "jetpack", function() return { col = C(255, 150, 50), motes = { colors = { C(255, 210, 80), C(255, 80, 20) }, rate = 12, radius = 1.2, y = -1.5, h = 2, rise = -6, drift = 2, size = 0.35, life = 0.9 }, glow = { col = C(255, 150, 60), range = 16, br = 1.8, flick = true } } end },
{ "cape", function() return { col = ACCENT, motes = { colors = { ACCENT, WH }, rate = 10, radius = 2.5, y = 0, h = 4, rise = 2, drift = 4, size = 0.3, life = 1.6 }, glow = { col = ACCENT, range = 12, br = 1.2 } } end },
{ "crown", function() return { col = C(255, 205, 60), orbit = { n = 5, radius = 1.4, y = 3.4, size = 0.26, speed = 2.6, bob = 0.15, colors = { C(255, 210, 70), WH, C(255, 90, 120) } }, motes = { colors = { C(255, 215, 90), WH }, rate = 8, radius = 1.5, y = 3, h = 1, rise = 3, drift = 1.5, size = 0.28, life = 1.3 }, glow = { col = C(255, 205, 60), range = 16, br = 1.8 } } end },
{ "sword", function() return { col = ACCENT, arcs = { rate = 0.18, colors = { ACCENT, WH } }, glow = { col = ACCENT, range = 20, br = 2.2, flick = true }, motes = { colors = { ACCENT, WH }, rate = 8, radius = 2.5, y = 0, h = 4, rise = 3, drift = 2, size = 0.26, life = 1.2 } } end },
{ "serpent", function() return { col = ACCENT, orbit = { n = 5, radius = 7, y = 4, size = 0.4, speed = 1.2, bob = 1, colors = { ACCENT, WH } }, motes = { colors = { ACCENT, WH }, rate = 8, radius = 5, y = 3, h = 3, rise = 2, drift = 3, size = 0.28, life = 1.5 } } end },
{ "blades", function() return { col = C(255, 255, 255), orbit = { n = 3, radius = 6, y = 0, size = 0.3, speed = 2.6, colors = { WH, ACCENT } }, arcs = { rate = 0.2, colors = { WH, ACCENT } }, glow = { col = WH, range = 14, br = 1.5, flick = true } } end },
}
local function defaultProfile()
return { col = ACCENT, motes = { colors = { ACCENT, WH }, rate = 7, radius = 4, y = 0, h = 5, rise = 4, drift = 2, size = 0.3, life = 1.5 } }
end
MOB.toggleFx = function(page, name, state)
if page ~= funP then return end -- Fun tab only
local key = "f:" .. name
if not state then stopFx(key) return end
if MOB.uniqueFx and MOB.uniqueFx(name) then return end
local ln = string.lower(name)
local cfg
for _, p in ipairs(PROFILES) do
if ln:find(p[1], 1, true) then cfg = p[2]() break end
end
cfg = cfg or defaultProfile()
burst(cfg.col)
local r = newRun(key)
if cfg.edge then edge(r, cfg.edge[1], cfg.edge[2]) end
if cfg.motes then motes(r, cfg.motes) end
if cfg.orbit then orbit(r, cfg.orbit) end
if cfg.glow then glow(r, cfg.glow) end
if cfg.arcs then arcs(r, cfg.arcs) end
if cfg.pulse then pulse(r, cfg.pulse) end
end
end)()
;(function()
local TS = MOB.TS
local K = MOB.fxKit
local rng = math.random
local V3, CF = Vector3.new, CFrame.new
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local WH = Color3.new(1, 1, 1)
local function hue(h, s) return Color3.fromHSV(h % 1, s or 0.85, 1) end
local function A() return ACCENT end
local function bit(o)
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Shape = o.shape or Enum.PartType.Block
p.Material = o.mat or Enum.Material.Neon
p.Color = o.col
p.Size = o.size
p.CFrame = o.cf
p.Transparency = o.t or 0.1
p.Parent = workspace
if o.goal then
TS:Create(p, TweenInfo.new(o.life, o.style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), o.goal):Play()
end
if not o.keep then Debris:AddItem(p, (o.life or 1) + (o.hold or 0) + 0.1) end
return p
end
local function solid(r, o) o.keep = true local p = bit(o) table.insert(r.objs, p) return p end
local function frame(r, fn)
local t = 0
K.bind(r, RunService.Heartbeat, function(dt)
local root = getRoot()
if not root then return end
t += dt
fn(root, t, dt)
end)
end
local function tick(r, iv, fn)
local acc = 0
K.bind(r, RunService.Heartbeat, function(dt)
local root = getRoot()
if not root then return end
acc += dt
if acc < iv then return end
acc = acc > iv * 3 and 0 or acc - iv
fn(root)
end)
end
local function lamp(r, col, range, br)
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness, l.Shadows = col, range, br, false
l.Parent = getRoot()
table.insert(r.objs, l)
K.bind(r, RunService.Heartbeat, function()
local root = getRoot()
if root and l.Parent ~= root then l.Parent = root end
end)
return l
end
local function ring(pos, d0, d1, col, life, up)
bit{ shape = Enum.PartType.Cylinder, size = V3(0.2, d0, d0), col = col, t = 0.25, life = life,
cf = CF(pos) * CFrame.Angles(0, 0, math.rad(90)),
goal = { Size = V3(0.2, d1, d1), CFrame = CF(pos + V3(0, up or 0, 0)) * CFrame.Angles(0, 0, math.rad(90)), Transparency = 1 } }
end
local function bolt(a, b, segs, w, col, life)
local prev = a
for i = 1, segs do
local nxt = (i == segs) and b or a:Lerp(b, i / segs) + V3((rng() - 0.5) * 2.2, (rng() - 0.5) * 1.2, (rng() - 0.5) * 2.2)
local len = (nxt - prev).Magnitude
if len > 0.05 then
bit{ size = V3(w, w, len), col = col, cf = CFrame.lookAt((prev + nxt) / 2, nxt), t = 0.05, life = life, goal = { Transparency = 1 } }
end
prev = nxt
end
end
local function parked() return CF(0, -999, 0) end
local SIG = {}
local function sig(key, col, fn) table.insert(SIG, { key, col, fn }) end
sig("fire aura", C(255, 130, 30), function(r)
lamp(r, C(255, 140, 50), 22, 2.5)
tick(r, 0.04, function(root)
local a, d = rng() * 6.283, 0.8 + rng() * 1.8
local base = root.Position + V3(math.cos(a) * d, -2.6, math.sin(a) * d)
local h = 2.5 + rng() * 3.5
bit{ size = V3(0.55, 0.55, 0.55), col = C(255, 205, 70), cf = CF(base), t = 0.05, life = 0.6 + rng() * 0.4,
goal = { Size = V3(0.08, h, 0.08), Position = base + V3((rng() - 0.5) * 1.5, h * 0.8, (rng() - 0.5) * 1.5), Color = C(220, 40, 10), Transparency = 1 } }
end)
end)
sig("sparkles", C(255, 230, 120), function(r)
tick(r, 0.08, function(root)
local pos = root.Position + V3((rng() - 0.5) * 9, (rng() - 0.3) * 6, (rng() - 0.5) * 9)
local base = CF(pos) * CFrame.Angles(0, rng() * 6.28, rng() * 6.28)
for i = 1, 2 do
bit{ size = (i == 1) and V3(1.7, 0.1, 0.1) or V3(0.1, 1.7, 0.1), col = (i == 1) and C(255, 235, 130) or WH, cf = base,
t = 0, life = 0.5, goal = { Size = V3(0.03, 0.03, 0.03), Transparency = 1 } }
end
bit{ size = V3(0.3, 0.3, 0.3), col = WH, cf = base, t = 0, life = 0.4, goal = { Size = V3(0.8, 0.8, 0.8), Transparency = 1 } }
end)
end)
sig("smoke", C(150, 150, 160), function(r)
tick(r, 0.1, function(root)
local p0 = root.Position + V3((rng() - 0.5) * 2, -1, (rng() - 0.5) * 2)
bit{ shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, size = V3(1, 1, 1), col = C(115, 115, 122), cf = CF(p0), t = 0.45, life = 2.4,
goal = { Size = V3(4.8, 4.8, 4.8), Position = p0 + V3((rng() - 0.5) * 4, 6.5, (rng() - 0.5) * 4), Color = C(55, 55, 60), Transparency = 1 } }
end)
end)
sig("light aura", C(255, 235, 170), function(r)
lamp(r, C(255, 235, 170), 30, 3)
local rays = {}
for i = 1, 6 do rays[i] = solid(r, { size = V3(0.18, 0.18, 15), col = C(255, 240, 190), cf = parked(), t = 0.7 }) end
frame(r, function(root, t)
for i, p in ipairs(rays) do
p.CFrame = CF(root.Position) * CFrame.Angles(0, t * 0.8 + i * math.pi / 3, 0) * CF(0, 0.4 * math.sin(t * 2 + i), -7.5)
p.Transparency = 0.7 + 0.15 * math.sin(t * 3 + i)
end
end)
end)
sig("neon body", A, function(r)
lamp(r, ACCENT, 20, 2)
tick(r, 0.9, function(root)
local base = root.Position - V3(0, 2.8, 0)
ring(base, 4.5, 3.2, ACCENT, 0.8, 5.8)
task.delay(0.12, function() ring(base, 4.5, 3.2, WH, 0.7, 5.8) end)
end)
end)
sig("rainbow body", C(255, 120, 220), function(r)
local parts = {}
for i = 1, 28 do parts[i] = solid(r, { size = V3(0.35, 0.35, 0.35), col = WH, cf = parked(), t = 0 }) end
frame(r, function(root, t)
for i, p in ipairs(parts) do
local k = (i - 1) / 28
local strand = (i % 2 == 0) and 0 or math.pi
local a = t * 2.2 + k * 10 + strand
local y = ((k + t * 0.25) % 1) * 7 - 3.2
p.CFrame = CF(root.Position + V3(math.cos(a) * 2.3, y, math.sin(a) * 2.3)) * CFrame.Angles(t, t, 0)
p.Color = hue(k + t * 0.2)
end
end)
end)
sig("rainbow trail", C(255, 200, 80), function(r)
local h = 0
tick(r, 0.05, function(root)
local v = root.AssemblyLinearVelocity
if Vector3.new(v.X, 0, v.Z).Magnitude < 3 then return end
h += 0.04
bit{ size = V3(3.4, 0.15, 3.4), col = hue(h), cf = CF(root.Position - V3(0, 2.85, 0)) * CFrame.Angles(0, rng() * 6.28, 0), t = 0.1, life = 1.4,
goal = { Size = V3(0.4, 0.15, 0.4), Transparency = 1 } }
end)
end)
sig("big head", A, function(r)
tick(r, 0.55, function(root)
local hp = root.Position + V3(0, 2.7, 0)
ring(hp, 2, 9, ACCENT, 0.8, 0)
bit{ shape = Enum.PartType.Cylinder, size = V3(0.2, 2, 2), col = WH, cf = CF(hp), t = 0.3, life = 0.8, goal = { Size = V3(0.2, 9, 9), Transparency = 1 } }
end)
end)
sig("headless", C(160, 90, 255), function(r)
lamp(r, C(160, 90, 255), 12, 1.5)
tick(r, 0.04, function(root)
local neck = root.Position + V3(0, 2.2, 0)
local a = rng() * 6.283
local start = neck + V3(math.cos(a) * 4, 1 + rng() * 2, math.sin(a) * 4)
bit{ size = V3(0.4, 0.4, 0.4), col = (rng() < 0.5) and C(160, 90, 255) or C(60, 20, 120), cf = CF(start), t = 0, life = 0.6, style = Enum.EasingStyle.Sine,
goal = { Position = neck, Size = V3(0.05, 0.05, 0.05), Transparency = 0.8 } }
end)
end)
sig("pet orb", A, function(r)
lamp(r, ACCENT, 18, 1.8)
local stars, links, pos = {}, {}, {}
for i = 1, 6 do
stars[i] = solid(r, { shape = Enum.PartType.Ball, size = V3(0.5, 0.5, 0.5), col = WH, cf = parked(), t = 0 })
links[i] = solid(r, { size = V3(0.08, 0.08, 1), col = ACCENT, cf = parked(), t = 0.35 })
end
frame(r, function(root, t)
for i = 1, 6 do
local a = t * 1.1 + i / 6 * math.pi * 2
pos[i] = root.Position + V3(math.cos(a) * 4.5, 3.2 + math.sin(t * 1.7 + i * 2) * 0.9, math.sin(a) * 4.5)
stars[i].Position = pos[i]
end
for i = 1, 6 do
local a, b = pos[i], pos[i % 6 + 1]
local len = (b - a).Magnitude
links[i].Size = V3(0.08, 0.08, math.max(len, 0.1))
links[i].CFrame = CFrame.lookAt((a + b) / 2, b)
links[i].Color = ACCENT
end
end)
end)
sig("landing shockwave", A, function(r)
tick(r, 2.2, function(root)
local base = root.Position - V3(0, 2.8, 0)
ring(base, 3, 40, ACCENT, 0.9, 0)
for i = 1, 8 do
local a = i / 8 * math.pi * 2 + rng() * 0.3
local d = V3(math.cos(a), 0, math.sin(a))
bit{ size = V3(0.25, 0.12, 2), col = (i % 2 == 0) and WH or ACCENT, t = 0.05, life = 0.8,
cf = CFrame.lookAt(base + d * 2, base + d * 3),
goal = { Size = V3(0.25, 0.12, 12), CFrame = CFrame.lookAt(base + d * 10, base + d * 11), Transparency = 1 } }
end
end)
end)
sig("ice aura", C(150, 215, 255), function(r)
tick(r, 0.22, function(root)
local a, d = rng() * 6.283, 3 + rng() * 4
local g = root.Position + V3(math.cos(a) * d, -2.8, math.sin(a) * d)
local h = 2.5 + rng() * 3.5
local p = bit{ mat = Enum.Material.Ice, size = V3(0.5, 0.4, 0.5), col = C(190, 235, 255), t = 0.2, life = 0.3, hold = 1.4,
cf = CF(g) * CFrame.Angles(rng() * 0.4 - 0.2, rng() * 6, rng() * 0.4 - 0.2),
goal = { Size = V3(0.7, h, 0.7), Position = g + V3(0, h / 2, 0) } }
task.delay(1.4, function()
if p.Parent then
MOB.pixels(p.Position, Vector3.yAxis, 6, C(190, 235, 255), 9, 0.5)
p:Destroy()
end
end)
end)
end)
sig("electric", C(130, 210, 255), function(r)
lamp(r, C(150, 220, 255), 20, 2.5)
tick(r, 0.14, function(root)
local a, d = rng() * 6.283, 4 + rng() * 5
local g = root.Position + V3(math.cos(a) * d, -2.8, math.sin(a) * d)
bolt(g, root.Position + V3((rng() - 0.5) * 1.5, (rng() - 0.5) * 3, (rng() - 0.5) * 1.5), 5, 0.22, (rng() < 0.5) and C(150, 220, 255) or WH, 0.22)
bit{ shape = Enum.PartType.Ball, size = V3(0.5, 0.5, 0.5), col = WH, cf = CF(g), t = 0, life = 0.25, goal = { Size = V3(2.2, 2.2, 2.2), Transparency = 1 } }
end)
end)
sig("galaxy", C(150, 100, 255), function(r)
local dust = {}
for arm = 0, 2 do
for k = 1, 10 do
dust[#dust + 1] = { arm = arm, k = k, p = solid(r, { size = V3(0.25, 0.25, 0.25), col = WH, cf = parked(), t = 0 }) }
end
end
local core = solid(r, { shape = Enum.PartType.Ball, size = V3(1.2, 1.2, 1.2), col = WH, cf = parked(), t = 0.05 })
frame(r, function(root, t)
for _, d in ipairs(dust) do
local rad = 1.5 + d.k * 0.55
local ang = t * 0.9 + d.arm * 2.094 + d.k * 0.42
d.p.Position = root.Position + V3(math.cos(ang) * rad, -0.5 + math.sin(t + d.k) * 0.25, math.sin(ang) * rad)
d.p.Color = C(160, 90, 255):Lerp(C(255, 120, 220), d.k / 10)
end
core.Position = root.Position + V3(0, -0.5, 0)
local s = 1.2 + math.sin(t * 4) * 0.25
core.Size = V3(s, s, s)
end)
end)
sig("hearts", C(255, 100, 160), function(r)
lamp(r, C(255, 120, 170), 14, 1.5)
tick(r, 0.8, function(root)
local cam = workspace.CurrentCamera.CFrame
local c = root.Position + V3((rng() - 0.5) * 4, 4.5, (rng() - 0.5) * 4)
for i = 0, 15 do
local th = i / 16 * 6.2832
local hx = 16 * math.sin(th) ^ 3
local hy = 13 * math.cos(th) - 5 * math.cos(2 * th) - 2 * math.cos(3 * th) - math.cos(4 * th)
local p0 = c + cam.RightVector * hx * 0.11 + V3(0, hy * 0.11, 0)
bit{ size = V3(0.3, 0.3, 0.3), col = (i % 2 == 0) and C(255, 90, 150) or C(255, 170, 205), cf = CF(p0), t = 0, life = 1.7,
goal = { Position = p0 + V3(0, 5, 0), Size = V3(0.05, 0.05, 0.05), Transparency = 1 } }
end
end)
end)
sig("bubbles", C(160, 225, 255), function(r)
tick(r, 0.18, function(root)
local p0 = root.Position + V3((rng() - 0.5) * 6, -2 + rng() * 2, (rng() - 0.5) * 6)
local s = 0.8 + rng() * 0.9
local p = bit{ shape = Enum.PartType.Ball, mat = Enum.Material.Glass, size = V3(s, s, s), col = C(180, 230, 255), t = 0.35, life = 2.2,
cf = CF(p0), goal = { Position = p0 + V3((rng() - 0.5) * 3, 7, (rng() - 0.5) * 3) }, hold = 0.2 }
task.delay(2.2, function()
if p.Parent then
MOB.pixels(p.Position, Vector3.yAxis, 5, C(190, 235, 255), 6, 0.4)
p:Destroy()
end
end)
end)
end)
sig("halo", C(255, 225, 120), function(r)
lamp(r, C(255, 230, 120), 16, 2)
local parts = {}
for i = 1, 20 do parts[i] = solid(r, { size = V3(0.26, 0.26, 0.26), col = (i <= 10) and C(255, 230, 120) or WH, cf = parked(), t = 0 }) end
frame(r, function(root, t)
for i, p in ipairs(parts) do
local ring2 = i > 10
local a = (i % 10) / 10 * math.pi * 2 + (ring2 and -t * 2.4 or t * 2)
local tilt = ring2 and CFrame.Angles(math.rad(55), t * 0.6, 0) or CFrame.Angles(math.rad(-10), 0, 0)
p.Position = root.Position + V3(0, 3.4, 0) + tilt:VectorToWorldSpace(V3(math.cos(a), 0, math.sin(a)) * (ring2 and 2 or 1.6))
end
end)
end)
sig("wings", A, function(r)
tick(r, 0.07, function(root)
local cf = root.CFrame
local side = (rng() < 0.5) and 1 or -1
local p0 = root.Position - cf.LookVector * 1.1 + cf.RightVector * side * (1.2 + rng() * 1.8) + V3(0, rng() * 2.5 - 0.5, 0)
bit{ size = V3(0.12, 0.9, 0.32), col = (rng() < 0.4) and ACCENT or WH, cf = CF(p0) * CFrame.Angles(rng() * 3, rng() * 3, rng() * 3), t = 0.1, life = 1.9,
goal = { Position = p0 + cf.RightVector * side * 2 + V3(0, -6, 0) - cf.LookVector * 1.5, Orientation = V3(rng(-360, 360), rng(-360, 360), rng(-360, 360)), Transparency = 1 } }
end)
end)
sig("orbiting cubes", C(255, 120, 220), function(r)
local corners, edges = {}, {}
local links = { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
for i = 1, 8 do corners[i] = solid(r, { size = V3(0.5, 0.5, 0.5), col = WH, cf = parked(), t = 0 }) end
for i = 1, 12 do edges[i] = solid(r, { size = V3(0.1, 0.1, 1), col = ACCENT, cf = parked(), t = 0.3 }) end
frame(r, function(root, t)
local s = 3.4 + math.sin(t * 2) * 0.5
local rot = CFrame.Angles(t * 0.8, t * 1.1, t * 0.5)
local pts = {}
for i = 1, 8 do
local x, y, z = (i - 1) % 2 * 2 - 1, math.floor((i - 1) / 2) % 2 * 2 - 1, math.floor((i - 1) / 4) * 2 - 1
pts[i] = root.Position + rot:VectorToWorldSpace(V3(x, y, z) * s)
corners[i].Position = pts[i]
corners[i].Color = hue(t * 0.2 + i / 8)
end
for i, l in ipairs(links) do
local a, b = pts[l[1]], pts[l[2]]
edges[i].Size = V3(0.1, 0.1, (b - a).Magnitude)
edges[i].CFrame = CFrame.lookAt((a + b) / 2, b)
edges[i].Color = hue(t * 0.2 + i / 12)
end
end)
end)
sig("firework", C(255, 180, 70), function(r)
tick(r, 0.9, function(root)
local base = root.Position + V3((rng() - 0.5) * 20, -2.6, (rng() - 0.5) * 20)
local col = hue(rng())
local top = base + V3(0, 22 + rng() * 8, 0)
bit{ size = V3(0.35, 2, 0.35), col = WH, cf = CF(base), t = 0, life = 0.6, goal = { Position = top, Transparency = 0.6 } }
task.delay(0.6, function()
bit{ shape = Enum.PartType.Ball, size = V3(2, 2, 2), col = WH, cf = CF(top), t = 0, life = 0.4, goal = { Size = V3(9, 9, 9), Transparency = 1 } }
for i = 1, 14 do
local d = V3(rng() - 0.5, rng() - 0.5, rng() - 0.5)
d = d.Magnitude > 0.05 and d.Unit or V3(0, 1, 0)
bit{ size = V3(0.14, 0.14, 2.4), col = (i % 3 == 0) and WH or col, cf = CFrame.lookAt(top, top + d), t = 0, life = 1,
goal = { CFrame = CFrame.lookAt(top + d * 9 - V3(0, 2, 0), top + d * 10 - V3(0, 2, 0)), Transparency = 1 } }
end
end)
end)
end)
sig("afk", C(255, 120, 220), function(r)
local tiles = {}
for ix = -2, 2 do
for iz = -2, 2 do
tiles[#tiles + 1] = { ix = ix, iz = iz, p = solid(r, { size = V3(3.6, 0.2, 3.6), col = WH, cf = parked(), t = 0.3 }) }
end
end
frame(r, function(root, t)
local ox, oz = math.floor(root.Position.X / 4 + 0.5) * 4, math.floor(root.Position.Z / 4 + 0.5) * 4
for _, d in ipairs(tiles) do
d.p.Position = V3(ox + d.ix * 4, root.Position.Y - 2.95, oz + d.iz * 4)
d.p.Color = hue(t * 0.5 + (d.ix + d.iz) * 0.12)
d.p.Transparency = 0.25 + 0.4 * (0.5 + 0.5 * math.sin(t * 5 + d.ix * 1.3 + d.iz * 0.9))
end
end)
end)
sig("jetpack", C(255, 150, 50), function(r)
lamp(r, C(255, 150, 60), 16, 1.8)
tick(r, 0.1, function(root)
local p0 = root.Position - V3(0, 2.2, 0)
ring(p0, 1.5, 5, C(255, 160, 60), 0.7, -5)
bit{ shape = Enum.PartType.Ball, mat = Enum.Material.SmoothPlastic, size = V3(0.8, 0.8, 0.8), col = C(120, 120, 125), cf = CF(p0), t = 0.4, life = 0.9,
goal = { Size = V3(2.4, 2.4, 2.4), Position = p0 - V3(0, 6, 0), Transparency = 1 } }
end)
end)
sig("cape", A, function(r)
tick(r, 0.05, function(root)
local v = root.AssemblyLinearVelocity
local hv = Vector3.new(v.X, 0, v.Z)
if hv.Magnitude > 3 then
local dir = hv.Unit
local p0 = root.Position - dir * 1.4 + V3((rng() - 0.5) * 1.5, (rng() - 0.3) * 3, (rng() - 0.5) * 1.5)
bit{ size = V3(0.1, 0.1, 3 + rng() * 2), col = (rng() < 0.5) and ACCENT or WH, cf = CFrame.lookAt(p0, p0 + dir), t = 0.1, life = 0.5,
goal = { CFrame = CFrame.lookAt(p0 - dir * 6, p0 - dir * 5), Transparency = 1 } }
elseif rng() < 0.3 then
local p0 = root.Position + V3((rng() - 0.5) * 3, 0, (rng() - 0.5) * 3)
bit{ size = V3(0.3, 0.05, 0.3), col = ACCENT, cf = CF(p0), t = 0.1, life = 1.6,
goal = { Position = p0 + V3((rng() - 0.5) * 3, 3, (rng() - 0.5) * 3), Orientation = V3(rng(-300, 300), rng(-300, 300), 0), Transparency = 1 } }
end
end)
end)
sig("crown", C(255, 205, 60), function(r)
lamp(r, C(255, 205, 60), 16, 1.8)
local beams = {}
for i = 1, 5 do beams[i] = solid(r, { size = V3(0.15, 14, 0.15), col = C(255, 215, 90), cf = parked(), t = 0.55 }) end
frame(r, function(root, t)
for i, b in ipairs(beams) do
local a = t * 0.7 + i / 5 * math.pi * 2
b.Position = root.Position + V3(math.cos(a) * 1.3, 10.6, math.sin(a) * 1.3)
b.Transparency = 0.5 + 0.2 * math.sin(t * 3 + i)
end
end)
tick(r, 0.3, function(root)
local p0 = root.Position + V3((rng() - 0.5) * 2.6, 4, (rng() - 0.5) * 2.6)
bit{ size = V3(0.22, 0.22, 0.22), col = ({ C(255, 60, 90), C(80, 160, 255), C(90, 255, 140), C(190, 90, 255) })[rng(4)], cf = CF(p0), t = 0, life = 1.2,
goal = { Position = p0 - V3((rng() - 0.5) * 3, 6, (rng() - 0.5) * 3), Orientation = V3(rng(-360, 360), rng(-360, 360), 0), Transparency = 1 } }
end)
end)
sig("sword", A, function(r)
lamp(r, ACCENT, 20, 2.2)
tick(r, 0.6, function(root)
local look = root.CFrame.LookVector
local pos = root.Position + look * 4 + V3(0, 1, 0)
local base = CFrame.lookAt(pos, pos + look)
local roll = math.rad(rng(-50, 50))
local a0 = base * CFrame.Angles(0, 0, roll) * CFrame.Angles(math.rad(80), 0, 0)
local a1 = base * CFrame.Angles(0, 0, roll) * CFrame.Angles(math.rad(-80), 0, 0)
bit{ size = V3(0.18, 0.18, 8), col = ACCENT:Lerp(WH, 0.6), cf = a0, t = 0, life = 0.28, goal = { CFrame = a1, Transparency = 1 } }
bit{ size = V3(0.5, 0.5, 8), col = ACCENT, cf = a0, t = 0.4, life = 0.3, goal = { CFrame = a1, Transparency = 1 } }
end)
end)
sig("serpent", A, function(r)
local segs = {}
for i = 1, 14 do
local s = 0.95 - i * 0.04
segs[i] = solid(r, { size = V3(s, s, s), col = (i == 1) and WH or ACCENT:Lerp(WH, (i - 1) / 20), cf = parked(), t = 0 })
end
frame(r, function(root, t)
for i, p in ipairs(segs) do
local s = t * 1.4 - i * 0.16
local den = 1 + math.sin(s) ^ 2
p.CFrame = CF(root.Position + V3(5.5 * math.cos(s) / den, 1.5 + math.sin(s * 2) * 0.6, 5.5 * math.sin(s) * math.cos(s) / den)) * CFrame.Angles(s, s, 0)
if i > 1 then p.Color = ACCENT:Lerp(WH, (i - 1) / 20) end
end
end)
end)
sig("blades", WH, function(r)
lamp(r, WH, 14, 1.5)
tick(r, 0.3, function(root)
local a, d = rng() * 6.283, 3 + rng() * 3
local pos = root.Position + V3(math.cos(a) * d, rng() * 4 - 1.5, math.sin(a) * d)
local base = CFrame.lookAt(pos, workspace.CurrentCamera.CFrame.Position)
for i = 1, 2 do
bit{ size = V3(4, 0.12, 0.12), col = (i == 1) and WH or ACCENT, cf = base * CFrame.Angles(0, 0, math.rad(i == 1 and 45 or -45)), t = 0, life = 0.4,
goal = { Size = V3(0.1, 0.12, 0.12), Transparency = 1 } }
end
end)
end)
MOB.uniqueFx = function(name)
local ln = string.lower(name)
for _, s in ipairs(SIG) do
if ln:find(s[1], 1, true) then
K.burst(type(s[2]) == "function" and s[2]() or s[2])
local run = K.newRun("f:" .. name)
s[3](run)
return true
end
end
return false
end
end)()
;(function()
local TS = MOB.TS
local kp = NumberSequenceKeypoint.new
addHeader(funP, "MODELS")
addLabel(funP, "Upgraded cosmetic models (neon parts + real VFX). They are made on your client, so other players will not see them.")
local function dc(c) if c then c:Disconnect() end return nil end
local function mk(props, parent)
local p = Instance.new("Part")
p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
p.Massless = true
for k, v in pairs(props) do p[k] = v end
p.Parent = parent
return p
end
local function weld(a, b, c0)
local w = Instance.new("Weld")
w.Part0, w.Part1 = a, b
w.C0 = c0 or CFrame.new()
w.Parent = b
return w
end
local function torsoOf(c) return c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")) end
local function handOf(c) return c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm")) end
local function destroyAll(list) for _, o in ipairs(list) do pcall(function() o:Destroy() end) end end
local function emit(parent, o)
local e = MOB.pe()
e.Rate = o.rate or 10
e.Lifetime = NumberRange.new(o.l0 or 0.4, o.l1 or 0.8)
e.Speed = NumberRange.new(o.s0 or 1, o.s1 or 3)
e.Size = o.sizeSeq or NumberSequence.new({ kp(0, o.size or 0.4), kp(1, 0) })
e.Color = ColorSequence.new(o.c0 or ACCENT, o.c1 or o.c0 or WHITE)
e.LightEmission = o.le or 1
e.SpreadAngle = Vector2.new(o.sp or 180, o.sp or 180)
if o.dir then e.EmissionDirection = o.dir end
if o.acc then e.Acceleration = o.acc end
e.Transparency = NumberSequence.new({ kp(0, 0.1), kp(1, 1) })
e.Parent = parent
return e
end
function MOB.rip21(pos, size, life, col)
local p = Instance.new("Part")
p.Shape = Enum.PartType.Cylinder
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = col or ACCENT
p.Transparency = 0.3
p.Size = Vector3.new(0.15, 1, 1)
p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
p.Parent = workspace
TS:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.15, size, size), Transparency = 1 }):Play()
Debris:AddItem(p, life + 0.1)
end
local JP = { parts = {}, conn = nil, ems = {} }
local function jpStop()
JP.conn = dc(JP.conn)
destroyAll(JP.parts)
JP.parts, JP.ems = {}, {}
end
addToggle(funP, "Jetpack (thrust flames + smoke)", function()
jpStop()
local c = activeChar()
local torso = torsoOf(c)
if not torso then return end
local dark, steel = Color3.fromRGB(45, 45, 52), Color3.fromRGB(150, 155, 168)
local function add(o) table.insert(JP.parts, o) return o end
local body = add(mk({ Size = Vector3.new(1.7, 1.9, 0.5), Material = Enum.Material.Metal, Color = dark }, c))
weld(torso, body, CFrame.new(0, 0, 0.72))
local panel = add(mk({ Size = Vector3.new(1.1, 0.4, 0.1), Material = Enum.Material.Neon, Color = ACCENT }, c))
weld(body, panel, CFrame.new(0, 0.55, 0.28))
for side = -1, 1, 2 do
local tank = add(mk({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.6, 0.62, 0.62), Material = Enum.Material.Metal, Color = steel }, c))
weld(body, tank, CFrame.new(side * 0.5, -0.05, 0.38) * CFrame.Angles(0, 0, math.rad(90)))
for _, off in ipairs({ 0.45, -0.45 }) do
local ring = add(mk({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, 0.68, 0.68), Material = Enum.Material.Neon, Color = ACCENT }, c))
weld(tank, ring, CFrame.new(off, 0, 0))
end
local fin = add(mk({ Size = Vector3.new(0.1, 1.2, 0.7), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, 0.3), Transparency = 0.2 }, c))
weld(body, fin, CFrame.new(side * 1.05, 0, 0.1) * CFrame.Angles(0, 0, side * math.rad(-18)))
local nozzle = add(mk({ Size = Vector3.new(0.5, 0.3, 0.5), Material = Enum.Material.Metal, Color = dark }, c))
weld(body, nozzle, CFrame.new(side * 0.5, -1.1, 0.38))
local glow = add(mk({ Size = Vector3.new(0.38, 0.08, 0.38), Material = Enum.Material.Neon, Color = ACCENT }, c))
weld(nozzle, glow, CFrame.new(0, -0.18, 0))
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness, pl.Enabled = Color3.fromRGB(255, 150, 60), 12, 2, false
pl.Parent = glow
local d = Enum.NormalId.Bottom
local smoke = emit(glow, { rate = 0, l0 = 0.9, l1 = 1.5, s0 = 3, s1 = 7, c0 = Color3.fromRGB(160, 160, 165), c1 = Color3.fromRGB(70, 70, 75), le = 0, sp = 14, dir = d })
smoke.Size = NumberSequence.new({ kp(0, 0.5), kp(1, 2.2) })
table.insert(JP.ems, {
glow = glow, light = pl, smoke = smoke,
core = emit(glow, { rate = 0, l0 = 0.2, l1 = 0.35, s0 = 14, s1 = 20, size = 0.7, c0 = WHITE, c1 = Color3.fromRGB(120, 200, 255), sp = 4, dir = d }),
flame = emit(glow, { rate = 0, l0 = 0.35, l1 = 0.6, s0 = 10, s1 = 16, size = 1.3, c0 = Color3.fromRGB(255, 200, 80), c1 = Color3.fromRGB(255, 60, 20), sp = 10, dir = d }),
sparks = emit(glow, { rate = 0, l0 = 0.4, l1 = 0.9, s0 = 14, s1 = 26, size = 0.2, c0 = Color3.fromRGB(255, 230, 150), sp = 25, dir = d, acc = Vector3.new(0, -30, 0) }),
})
end
local wasAir = false
JP.conn = RunService.Heartbeat:Connect(function()
local h, r = getHum(), getRoot()
if not h or not r then return end
local air = h.FloorMaterial == Enum.Material.Air
local up = r.AssemblyLinearVelocity.Y
local thrust = air and (up > 4 and 1 or 0.45) or 0
if air and UIS:IsKeyDown(Enum.KeyCode.Space) then thrust = 1.4 end
for _, e in ipairs(JP.ems) do
e.core.Rate, e.flame.Rate, e.smoke.Rate, e.sparks.Rate = thrust * 70, thrust * 90, thrust * 35, thrust * 40
e.light.Enabled = thrust > 0
e.light.Brightness = thrust * (1.8 + math.random() * 1.2)
e.glow.Color = thrust > 0 and Color3.fromRGB(255, 170, 70):Lerp(WHITE, math.random() * 0.5) or ACCENT
end
if air and not wasAir and up > 8 then
MOB.rip21(r.Position - Vector3.new(0, 3, 0), 14, 0.45, Color3.fromRGB(255, 170, 70))
end
wasAir = air
end)
end, jpStop)
local CP = { parts = {}, conn = nil, cols = 7, rows = 11, len = 4.6, flutter = 1 }
local function cpStop()
CP.conn = dc(CP.conn)
destroyAll(CP.parts)
CP.parts = {}
end
local function cpStart()
cpStop()
local c = activeChar()
local torso = torsoOf(c)
if not c or not torso then return end
local W, H = CP.cols, CP.rows
local halfW = torso.Size.X * 0.5
local topY = torso.Size.Y * 0.5 - 0.12
local backZ = torso.Size.Z * 0.5 + 0.08
local dy = CP.len / (H - 1)
local function idx(i, j) return (j - 1) * W + i end
local function flare(j) return 1 + 0.35 * (j - 1) / (H - 1) end
local function dxOf(j) return (halfW * 2 * flare(j)) / (W - 1) end
local function anchor(i)
local dx = dxOf(1)
return torso.CFrame:PointToWorldSpace(Vector3.new(-halfW + (i - 1) * dx, topY, backZ))
end
local P, Q, fixed = {}, {}, {}
for j = 1, H do
local dx = dxOf(j)
local hw = halfW * flare(j)
for i = 1, W do
local p = torso.CFrame:PointToWorldSpace(Vector3.new(-hw + (i - 1) * dx, topY - (j - 1) * dy, backZ + 0.04 * (j - 1)))
local k = idx(i, j)
P[k], Q[k], fixed[k] = p, p, (j == 1)
end
end
local cons = {}
local function con(a, b, rest, k) cons[#cons + 1] = { a, b, rest, k } end
for j = 1, H do
local dx = dxOf(j)
local diag = math.sqrt(dx * dx + dy * dy)
for i = 1, W do
if i < W then con(idx(i, j), idx(i + 1, j), dx, 1) end
if j < H then con(idx(i, j), idx(i, j + 1), dy, 1) end
if i < W and j < H then
con(idx(i, j), idx(i + 1, j + 1), diag, 0.6)
con(idx(i + 1, j), idx(i, j + 1), diag, 0.6)
end
if i + 2 <= W then con(idx(i, j), idx(i + 2, j), dx * 2, 0.2) end
if j + 2 <= H then con(idx(i, j), idx(i, j + 2), dy * 2, 0.2) end
end
end
local gold = Color3.fromRGB(255, 205, 80)
local quads, hemParts = {}, {}
local mid = math.floor((W - 1) / 2)
for j = 1, H - 1 do
for i = 1, W - 1 do
local part = Instance.new("Part")
part.Name = "HH_CapeCloth"
part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
local f = (j - 1) / (H - 2 > 0 and H - 2 or 1)
if j == 1 then
part.Material, part.Color = Enum.Material.Neon, gold
elseif j == H - 1 then
part.Material, part.Color = Enum.Material.Neon, ACCENT:Lerp(WHITE, 0.55)
if i == 1 or i == W - 1 then table.insert(hemParts, part) end
elseif i == 1 or i == W - 1 then
part.Material, part.Color = Enum.Material.Neon, gold:Lerp(ACCENT, 0.4 + f * 0.4)
elseif (j == 4 or j == 5) and (i == mid or i == mid + 1) then
part.Material, part.Color = Enum.Material.Neon, WHITE
elseif j % 3 == 0 then
part.Material, part.Color = Enum.Material.Fabric, ACCENT:Lerp(WHITE, 0.15)
else
part.Material, part.Color = Enum.Material.Fabric, ACCENT:Lerp(Color3.new(0, 0, 0), 0.15 + f * 0.5)
end
part.Size = Vector3.new(dxOf(j), 0.07, dy)
part.Parent = workspace
table.insert(CP.parts, part)
quads[#quads + 1] = { idx(i, j), idx(i + 1, j), idx(i, j + 1), idx(i + 1, j + 1), part }
end
end
for side = -1, 1, 2 do
local clasp = mk({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.38, 0.38, 0.38), Material = Enum.Material.Neon, Color = gold }, c)
weld(torso, clasp, CFrame.new(side * halfW * 0.92, topY + 0.05, backZ - 0.06))
table.insert(CP.parts, clasp)
end
local hemEms = {}
for _, hp in ipairs(hemParts) do
table.insert(hemEms, emit(hp, { rate = 0, l0 = 0.4, l1 = 0.9, s0 = 0.5, s1 = 2, size = 0.3, c0 = ACCENT, c1 = WHITE, sp = 180 }))
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local BODY_X, BODY_Z = halfW + 0.15, backZ - 0.06
local clock = 0
CP.conn = RunService.RenderStepped:Connect(function(dt)
local root = getRoot()
if not root or not torso.Parent then cpStop() return end
dt = math.clamp(dt, 1 / 120, 1 / 30)
clock += dt
rp.FilterDescendantsInstances = { player.Character, activeChar(), unpack(CP.parts) }
local gh = workspace:Raycast(root.Position, Vector3.new(0, -40, 0), rp)
local groundY = gh and gh.Position.Y + 0.07 or -1e9
local rcf = root.CFrame
local speed = root.AssemblyLinearVelocity.Magnitude
local air = flyActive or speed > 35
local g = Vector3.new(0, -workspace.Gravity * (air and 0.3 or 0.55), 0)
local gust = CP.flutter * (1 + math.clamp(speed / 40, 0, 2))
for i = 1, W do
local a = anchor(i)
P[idx(i, 1)], Q[idx(i, 1)] = a, a
end
for j = 2, H do
for i = 1, W do
local k = idx(i, j)
local p, q = P[k], Q[k]
local vel = p - q
local l = P[idx(math.max(i - 1, 1), j)]
local r = P[idx(math.min(i + 1, W), j)]
local u = P[idx(i, j - 1)]
local d = P[idx(i, math.min(j + 1, H))]
local n = (r - l):Cross(d - u)
n = n.Magnitude > 1e-4 and n.Unit or Vector3.zAxis
local v = vel / dt
local wind = Vector3.new(
math.noise(clock * 0.9, i * 0.37, j * 0.21),
math.noise(clock * 0.7, j * 0.3, 5.5),
math.noise(clock * 1.1, i * 0.4, 9.1)
) * 16 * gust
local rel = wind - v
local acc = g + n * (n:Dot(rel) * 1.6) + rel * 0.12
Q[k] = p
P[k] = p + vel * 0.993 + acc * dt * dt
end
end
for it = 1, 5 do
for _, cn in ipairs(cons) do
local a, b = cn[1], cn[2]
local pa, pb = P[a], P[b]
local dv = pb - pa
local m = dv.Magnitude
if m > 1e-5 then
local wa, wb = fixed[a] and 0 or 1, fixed[b] and 0 or 1
local s = wa + wb
if s > 0 then
local diff = (m - cn[3]) / m * cn[4]
P[a] = pa + dv * (diff * wa / s)
P[b] = pb - dv * (diff * wb / s)
end
end
end
for j = 2, H do
for i = 1, W do
local k = idx(i, j)
local p = P[k]
if p.Y < groundY then p = Vector3.new(p.X, groundY, p.Z) end
local lp = rcf:PointToObjectSpace(p)
if math.abs(lp.X) < BODY_X and lp.Y > -3.4 and lp.Y < 1.6 and lp.Z < BODY_Z then
local toBack = BODY_Z - lp.Z
local toSide = BODY_X - math.abs(lp.X)
if toSide < toBack then
lp = Vector3.new((lp.X >= 0 and 1 or -1) * BODY_X, lp.Y, lp.Z)
else
lp = Vector3.new(lp.X, lp.Y, BODY_Z)
end
p = rcf:PointToWorldSpace(lp)
end
P[k] = p
end
end
end
for _, qd in ipairs(quads) do
local a, b, c2, d2 = P[qd[1]], P[qd[2]], P[qd[3]], P[qd[4]]
local wv = ((b - a) + (d2 - c2)) * 0.5
local hv = ((c2 - a) + (d2 - b)) * 0.5
local lw, lh = wv.Magnitude, hv.Magnitude
if lw > 1e-3 and lh > 1e-3 then
local wd = wv.Unit
local nv = hv:Cross(wd)
if nv.Magnitude > 1e-4 then
qd[5].Size = Vector3.new(lw + 0.07, 0.07, lh + 0.07)
qd[5].CFrame = CFrame.fromMatrix((a + b + c2 + d2) * 0.25, wd, nv.Unit)
end
end
end
local rate = math.clamp((speed - 14) * 0.7, 0, 26)
for _, e in ipairs(hemEms) do e.Rate = rate end
end)
end
local cpT = addToggle(funP, "Flowing Cape (cloth physics, trim + sparks)", cpStart, cpStop)
addStepper(funP, "Cape Length", 2, 8, 0.5, CP.len, function(v) CP.len = v if cpT.on then cpStart() end end)
addStepper(funP, "Cape Flutter (wind)", 0, 3, 0.25, CP.flutter, function(v) CP.flutter = v end)
local CR = { parts = {}, conn = nil }
local function crStop()
CR.conn = dc(CR.conn)
destroyAll(CR.parts)
CR.parts = {}
end
addToggle(funP, "Royal Crown (jewels + halo glow)", function()
crStop()
local c = activeChar()
local head = c and c:FindFirstChild("Head")
if not head then return end
local gold = Color3.fromRGB(255, 205, 60)
local function add(o) table.insert(CR.parts, o) return o end
local band = add(mk({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.35, 1.5, 1.5), Material = Enum.Material.Neon, Color = gold }, c))
weld(head, band, CFrame.new(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)))
local rim = add(mk({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 1.62, 1.62), Material = Enum.Material.Metal, Color = Color3.fromRGB(255, 240, 200) }, c))
weld(head, rim, CFrame.new(0, 0.46, 0) * CFrame.Angles(0, 0, math.rad(90)))
local gems = {}
local gcols = { Color3.fromRGB(255, 60, 90), Color3.fromRGB(80, 160, 255), Color3.fromRGB(90, 255, 140), Color3.fromRGB(190, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 140, 40) }
for i = 1, 8 do
local a = (i / 8) * math.pi * 2
local tall = (i % 2 == 0) and 0.95 or 0.6
local spike = add(mk({ Size = Vector3.new(0.22, tall, 0.22), Material = Enum.Material.Neon, Color = gold }, c))
weld(head, spike, CFrame.new(math.cos(a) * 0.66, 0.8 + tall * 0.5, math.sin(a) * 0.66) * CFrame.Angles(math.sin(a) * 0.18, 0, -math.cos(a) * 0.18))
local tip = add(mk({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.2, 0.2, 0.2), Material = Enum.Material.Neon, Color = WHITE }, c))
weld(head, tip, CFrame.new(math.cos(a) * 0.7, 0.8 + tall + 0.08, math.sin(a) * 0.7))
end
for i = 1, 6 do
local g = add(mk({ Size = Vector3.new(0.24, 0.24, 0.24), Material = Enum.Material.Neon, Color = gcols[i] }, c))
gems[i] = { w = weld(head, g), a = (i / 6) * math.pi * 2, part = g }
end
local jewel = add(mk({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 60, 90) }, c))
weld(head, jewel, CFrame.new(0, 0.62, -0.78))
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = gold, 14, 1.8
pl.Parent = band
emit(band, { rate = 10, l0 = 0.6, l1 = 1.1, s0 = 0.5, s1 = 1.8, size = 0.28, c0 = gold, c1 = WHITE, acc = Vector3.new(0, 2, 0) })
local t = 0
CR.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
for i, g in ipairs(gems) do
g.w.C0 = CFrame.new(math.cos(g.a + t * 1.2) * 0.9, 1.75 + math.sin(t * 3 + i) * 0.08, math.sin(g.a + t * 1.2) * 0.9) * CFrame.Angles(t * 2, t * 3, 0)
g.part.Color = Color3.fromHSV((t * 0.2 + i / 6) % 1, 0.8, 1)
end
jewel.Size = Vector3.one * (0.5 + math.sin(t * 4) * 0.06)
pl.Brightness = 1.6 + math.sin(t * 5) * 0.5
end)
end, crStop)
local SW = { parts = {}, conn = nil }
local function swStop()
SW.conn = dc(SW.conn)
destroyAll(SW.parts)
SW.parts = {}
end
addToggle(funP, "Energy Sword (embers + slash sparks)", function()
swStop()
local c = activeChar()
local hand = handOf(c)
if not hand then return end
local function add(o) table.insert(SW.parts, o) return o end
local grip = add(mk({ Size = Vector3.new(0.22, 0.95, 0.22), Material = Enum.Material.Metal, Color = Color3.fromRGB(35, 35, 40) }, c))
weld(hand, grip, CFrame.new(0, -0.35, -0.2) * CFrame.Angles(math.rad(-90), 0, 0))
for k = -1, 1 do
local wrap = add(mk({ Size = Vector3.new(0.26, 0.08, 0.26), Material = Enum.Material.Neon, Color = ACCENT }, c))
weld(grip, wrap, CFrame.new(0, k * 0.28, 0))
end
local pommel = add(mk({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.38, 0.38, 0.38), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, 0.4) }, c))
weld(grip, pommel, CFrame.new(0, -0.55, 0))
local guard = add(mk({ Size = Vector3.new(1.3, 0.16, 0.34), Material = Enum.Material.Neon, Color = ACCENT }, c))
weld(grip, guard, CFrame.new(0, 0.52, 0))
for side = -1, 1, 2 do
local wing = add(mk({ Size = Vector3.new(0.5, 0.14, 0.3), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, 0.3) }, c))
weld(guard, wing, CFrame.new(side * 0.65, 0.18, 0) * CFrame.Angles(0, 0, side * math.rad(-35)))
end
local blade = add(mk({ Size = Vector3.new(0.34, 3.4, 0.1), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, 0.5) }, c))
weld(grip, blade, CFrame.new(0, 2.28, 0))
local tip = add(mk({ Size = Vector3.new(0.24, 0.24, 0.1), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, 0.5) }, c))
weld(blade, tip, CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.rad(45)))
local core = add(mk({ Size = Vector3.new(0.12, 3.5, 0.14), Material = Enum.Material.Neon, Color = WHITE }, c))
weld(blade, core)
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 1.8, 0), Vector3.new(0, -1.5, 0)
a0.Parent, a1.Parent = blade, blade
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.45
tr.LightEmission = 1
tr.Color = ColorSequence.new(ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.05, 1)
tr.Parent = blade
table.insert(SW.parts, tr)
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = ACCENT, 14, 2.5
pl.Parent = blade
local embers = emit(blade, { rate = 14, l0 = 0.6, l1 = 1.2, s0 = 0.5, s1 = 2, size = 0.22, c0 = WHITE, c1 = ACCENT, acc = Vector3.new(0, 3, 0) })
local sparks = emit(blade, { rate = 0, l0 = 0.3, l1 = 0.6, s0 = 8, s1 = 16, size = 0.25, c0 = WHITE, c1 = ACCENT, sp = 60 })
local t = 0
SW.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
local hs = hand.AssemblyLinearVelocity.Magnitude
pl.Brightness = 2.2 + math.sin(t * 9) * 0.5 + math.clamp(hs / 20, 0, 2)
blade.Transparency = 0.05 + (math.sin(t * 14) + 1) * 0.04
sparks.Rate = math.clamp((hs - 12) * 3, 0, 60)
embers.Rate = 14 + math.clamp(hs, 0, 30)
end)
end, swStop)
local SP = { segs = {}, conn = nil }
local function spStop()
SP.conn = dc(SP.conn)
destroyAll(SP.segs)
SP.segs = {}
end
addToggle(funP, "Cube Serpent (horns, spines, ember tail)", function()
spStop()
local r0 = getRoot()
if not r0 then return end
local N = 14
for i = 1, N do
local sz = 1.5 - i * 0.07
local p = mk({ Size = Vector3.new(sz, sz, sz), Material = Enum.Material.Neon, Color = ACCENT:Lerp(WHITE, (i - 1) / N * 0.8), Anchored = true }, workspace)
p.Position = r0.Position + Vector3.new(0, 4, i * 1.2)
if i == 1 then
for side = -1, 1, 2 do
local eye = mk({ Size = Vector3.new(0.28, 0.28, 0.28), Material = Enum.Material.Neon, Color = WHITE }, p)
weld(p, eye, CFrame.new(side * 0.34, 0.18, -0.62))
local pupil = mk({ Size = Vector3.new(0.12, 0.2, 0.1), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 40, 40) }, p)
weld(p, pupil, CFrame.new(side * 0.34, 0.18, -0.72))
local horn = mk({ Size = Vector3.new(0.18, 0.7, 0.18), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 230, 160) }, p)
weld(p, horn, CFrame.new(side * 0.45, 0.85, 0.1) * CFrame.Angles(0, 0, side * math.rad(-22)))
end
local jaw = mk({ Size = Vector3.new(1, 0.25, 0.8), Material = Enum.Material.Neon, Color = ACCENT:Lerp(Color3.new(0, 0, 0), 0.3) }, p)
weld(p, jaw, CFrame.new(0, -0.55, -0.35))
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness = ACCENT, 16, 2.2
l.Parent = p
emit(p, { rate = 14, l0 = 0.4, l1 = 0.8, s0 = 1, s1 = 3, size = 0.5, c0 = ACCENT, c1 = WHITE })
else
if i % 2 == 0 and i < N then
local spine = mk({ Size = Vector3.new(0.2, 0.55, 0.2), Material = Enum.Material.Neon, Color = WHITE }, p)
weld(p, spine, CFrame.new(0, sz * 0.5 + 0.2, 0))
end
if i == N then
for side = -1, 1, 2 do
local fin = mk({ Size = Vector3.new(0.9, 0.12, 0.7), Material = Enum.Material.Neon, Color = ACCENT }, p)
weld(p, fin, CFrame.new(side * 0.55, 0, 0.2) * CFrame.Angles(0, side * math.rad(30), 0))
end
emit(p, { rate = 24, l0 = 0.6, l1 = 1.1, s0 = 0.5, s1 = 2, size = 0.35, c0 = Color3.fromRGB(255, 180, 60), c1 = Color3.fromRGB(255, 60, 20), acc = Vector3.new(0, 3, 0) })
end
end
SP.segs[i] = p
end
local t = 0
SP.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not SP.segs[1] or not SP.segs[1].Parent then return end
t += dt
local tgt = r.Position + Vector3.new(math.cos(t * 0.9) * 5.5, 4.4 + math.sin(t * 2) * 0.9, math.sin(t * 0.9) * 5.5)
local head = SP.segs[1]
head.CFrame = CFrame.lookAt(head.Position:Lerp(tgt, math.min(1, dt * 5)), tgt)
for i = 2, #SP.segs do
local prev, cur = SP.segs[i - 1], SP.segs[i]
local dir = cur.Position - prev.Position
local want = prev.Position + (dir.Magnitude > 0.01 and dir.Unit or Vector3.zAxis) * 1.15
want += Vector3.new(0, math.sin(t * 5 - i * 0.7) * 0.08, 0)
cur.CFrame = CFrame.lookAt(cur.Position:Lerp(want, math.min(1, dt * 16)), prev.Position)
cur.Color = Color3.fromHSV(0, 0, 1):Lerp(ACCENT, 0.5 + math.sin(t * 4 - i * 0.5) * 0.5)
end
end)
end, spStop)
local OB = { blades = {}, conn = nil, n = 3 }
local function obStop()
OB.conn = dc(OB.conn)
destroyAll(OB.blades)
OB.blades = {}
end
addToggle(funP, "Orbiting Blades (2 rings, spark tips)", function()
obStop()
for i = 1, OB.n * 2 do
local b = mk({ Size = Vector3.new(0.22, 0.22, 2.8), Material = Enum.Material.Neon, Color = (i % 2 == 0) and ACCENT or WHITE, Anchored = true }, workspace)
local guard = mk({ Size = Vector3.new(0.9, 0.18, 0.3), Material = Enum.Material.Neon, Color = ACCENT }, b)
weld(b, guard, CFrame.new(0, 0, 0.95))
local tipP = mk({ Size = Vector3.new(0.16, 0.16, 0.5), Material = Enum.Material.Neon, Color = WHITE }, b)
weld(b, tipP, CFrame.new(0, 0, -1.5))
emit(b, { rate = 10, l0 = 0.3, l1 = 0.6, s0 = 1, s1 = 4, size = 0.25, c0 = WHITE, c1 = ACCENT })
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 0, -1.4), Vector3.new(0, 0, 1.4)
a0.Parent, a1.Parent = b, b
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.45
tr.LightEmission = 1
tr.Color = ColorSequence.new(b.Color, ACCENT)
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = b
OB.blades[i] = b
end
local t = 0
OB.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r then return end
t += dt
local fast = math.clamp(r.AssemblyLinearVelocity.Magnitude / 30, 0, 1)
for i, b in ipairs(OB.blades) do
if b.Parent then
local outer = i > OB.n
local k = outer and (i - OB.n) or i
local dir = outer and -1 or 1
local rad = (outer and 7 or 4.5) + fast * 1.5
local a = dir * t * (outer and 1.8 or 3) + (k / OB.n) * math.pi * 2
local pos = r.Position + Vector3.new(math.cos(a) * rad, (outer and 1.2 or -0.4) + math.sin(t * 2 + i) * 0.7, math.sin(a) * rad)
local tan = Vector3.new(-math.sin(a), 0, math.cos(a)) * dir
b.CFrame = CFrame.lookAt(pos, pos + tan) * CFrame.Angles(0, 0, t * 4)
end
end
end)
end, obStop)
table.insert(shutdownHooks, jpStop)
table.insert(shutdownHooks, cpStop)
table.insert(shutdownHooks, crStop)
table.insert(shutdownHooks, swStop)
table.insert(shutdownHooks, spStop)
table.insert(shutdownHooks, obStop)
end)()
;(function()
local TS = MOB.TS
local kp = NumberSequenceKeypoint.new
local op = pages["OP Mods"]
local rip = MOB.rip21
local function dc(c) if c then c:Disconnect() end return nil end
local function destroyAll(list) for _, o in ipairs(list) do pcall(function() o:Destroy() end) end end
local function ign()
local l = {}
if player.Character then table.insert(l, player.Character) end
local a = activeChar()
if a and a ~= player.Character then table.insert(l, a) end
return l
end
local function ray(origin, dir)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ign()
return workspace:Raycast(origin, dir, rp)
end
local function part(props, parent)
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
for k, v in pairs(props) do p[k] = v end
p.Parent = parent or workspace
return p
end
local function fadeOut(p, life)
TS:Create(p, TweenInfo.new(life, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
Debris:AddItem(p, life + 0.1)
end
local function weldTo(a, b, c0)
local w = Instance.new("Weld")
w.Part0, w.Part1, w.C0 = a, b, c0 or CFrame.new()
w.Parent = b
return w
end
local CYAN = Color3.fromRGB(90, 200, 255)
addHeader(moveP, "FLY VFX")
local FV = { on = true, wings = {}, parts = {}, trails = {}, built = false, t = 0, ringT = 0, last = 0, conn = nil }
local function fvClean()
destroyAll(FV.parts)
FV.parts, FV.wings, FV.trails, FV.built = {}, {}, {}, false
end
local function fvBuild(char, root)
fvClean()
local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
if not torso then return end
local lens = { 3.0, 3.8, 4.4, 4.0, 3.1 }
for side = -1, 1, 2 do
for k = 1, #lens do
local f = part({ Anchored = false, Massless = true, Size = Vector3.new(0.5, lens[k], 0.07), Color = ACCENT:Lerp(WHITE, (k - 1) / (#lens - 1) * 0.7), Transparency = 0.25 }, char)
local w = weldTo(torso, f)
table.insert(FV.parts, f)
table.insert(FV.wings, { w = w, side = side, k = k, len = lens[k] })
if k == 3 then
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, lens[k] / 2, 0), Vector3.new(0, lens[k] / 2 - 1.2, 0)
a0.Parent, a1.Parent = f, f
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.LightEmission, tr.FaceCamera, tr.Lifetime = 1, true, 0.5
tr.Color = ColorSequence.new(ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Enabled = false
tr.Parent = f
table.insert(FV.trails, tr)
local sp = MOB.pe()
sp.Rate, sp.Lifetime, sp.Speed = 12, NumberRange.new(0.5, 1), NumberRange.new(0.5, 2)
sp.Size = NumberSequence.new({ kp(0, 0.3), kp(1, 0) })
sp.Color = ColorSequence.new(WHITE, ACCENT)
sp.LightEmission = 1
sp.Parent = f
end
end
end
local limbs = { "RightHand", "LeftHand", "RightFoot", "LeftFoot", "Right Arm", "Left Arm", "Right Leg", "Left Leg" }
for _, n in ipairs(limbs) do
local l = char:FindFirstChild(n)
if l then
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(-0.25, 0, 0), Vector3.new(0.25, 0, 0)
a0.Parent, a1.Parent = l, l
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.LightEmission, tr.FaceCamera, tr.Lifetime = 1, true, 0.4
tr.Color = ColorSequence.new(ACCENT, WHITE)
tr.Transparency = NumberSequence.new(0.35, 1)
tr.Enabled = false
tr.Parent = l
table.insert(FV.parts, a0) table.insert(FV.parts, a1) table.insert(FV.parts, tr)
table.insert(FV.trails, tr)
end
end
local gp = root.Position - Vector3.new(0, 3, 0)
rip(gp, 24, 0.6, ACCENT)
rip(gp, 14, 0.45, WHITE)
MOB.pixels(gp, Vector3.yAxis, 14, ACCENT, 30, 0.8)
FV.built = true
end
FV.conn = RunService.RenderStepped:Connect(function(dt)
local char, r = activeChar(), getRoot()
if not (FV.on and flyActive and char and r) then
if FV.built then fvClean() FV.last = 0 end
return
end
if not FV.built or (FV.parts[1] and not FV.parts[1].Parent) then
fvBuild(char, r)
if not FV.built then return end
end
FV.t += dt
local vel = r.AssemblyLinearVelocity
local speed = vel.Magnitude
local dir = speed > 1 and vel.Unit or r.CFrame.LookVector
local spread = math.clamp(1.05 - speed / 160, 0.45, 1.05)
local sweep = math.clamp(speed / 120, 0, 1) * 55
local flap = math.sin(FV.t * (6 + speed * 0.05)) * (14 - math.clamp(speed / 12, 0, 10))
for _, wg in ipairs(FV.wings) do
local ang = math.rad((18 + (wg.k - 1) * 17) * spread + flap)
wg.w.C0 = CFrame.new(wg.side * 0.4, 0.3, 0.55) * CFrame.Angles(math.rad(sweep * 0.8), 0, 0) * CFrame.Angles(0, 0, -wg.side * ang) * CFrame.new(0, wg.len / 2, 0)
end
for _, tr in ipairs(FV.trails) do
tr.Enabled = speed > 8
tr.Lifetime = math.clamp(0.25 + speed / 200, 0.25, 0.8)
end
FV.ringT -= dt
if speed > 55 and FV.ringT <= 0 then
FV.ringT = 0.24
flyRing(r.Position - dir * 3, dir, 10 + speed * 0.12, ACCENT, 0.45)
end
if speed > 95 and FV.last <= 95 then
flyRing(r.Position + dir * 2, dir, 36, WHITE, 0.7)
flyRing(r.Position, dir, 26, ACCENT, 0.6)
MOB.pixels(r.Position, -dir, 18, WHITE, 60, 0.9)
end
FV.last = speed
end)
local fvT = addToggle(moveP, "Fly VFX (energy wings + sonic boom)", function() FV.on = true end, function() FV.on = false fvClean() end)
fvT.set(true)
table.insert(shutdownHooks, function() FV.conn = dc(FV.conn) fvClean() end)
addHeader(moveP, "BOOTS / PARACHUTE / STEPS")
local BB = { conn = nil, power = 75 }
local function bbStop() BB.conn = dc(BB.conn) end
addToggle(moveP, "Boost Boots (super jump + fire burst)", function()
bbStop()
BB.conn = UIS.JumpRequest:Connect(function()
local h, r = getHum(), getRoot()
if not (h and r) or h.FloorMaterial == Enum.Material.Air then return end
task.delay(0.03, function()
if not r.Parent then return end
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, BB.power, v.Z)
local fp = r.Position - Vector3.new(0, 3, 0)
rip(fp, 18, 0.45, Color3.fromRGB(255, 160, 60))
rip(fp, 9, 0.3, WHITE)
MOB.pixels(fp, Vector3.yAxis, 14, Color3.fromRGB(255, 140, 40), 30, 0.7)
end)
end)
end, bbStop)
addStepper(moveP, "Boot Power", 30, 160, 10, BB.power, function(v) BB.power = v end)
local GP = { conn = nil, parts = {} }
local function gpHide() destroyAll(GP.parts) GP.parts = {} end
local function gpStop() GP.conn = dc(GP.conn) gpHide() end
addToggle(moveP, "Glide Parachute (auto-opens when falling)", function()
gpStop()
GP.conn = RunService.Heartbeat:Connect(function(dt)
local h, r = getHum(), getRoot()
if not (h and r) then return end
local v = r.AssemblyLinearVelocity
local falling = h.FloorMaterial == Enum.Material.Air and (v.Y < -32 or (#GP.parts > 0 and v.Y < -3))
if falling then
r.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, -14), v.Z)
if #GP.parts == 0 then
local canopy = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 8, 8), Color = ACCENT, Transparency = 0.15 }, workspace)
local rimP = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.7, 8.4, 8.4), Color = WHITE, Transparency = 0.5 }, workspace)
GP.parts = { canopy, rimP }
for k = 1, 4 do
table.insert(GP.parts, part({ Size = Vector3.new(0.06, 0.06, 1), Color = WHITE }, workspace))
end
MOB.rip21(r.Position, 14, 0.5, ACCENT)
end
local t = os.clock()
local top = r.Position + Vector3.new(math.sin(t * 2) * 0.6, 7, 0)
local base = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
GP.parts[1].CFrame, GP.parts[2].CFrame = base, base * CFrame.new(-0.35, 0, 0)
for k = 1, 4 do
local a = (k / 4) * math.pi * 2
local edge = top + Vector3.new(math.cos(a) * 3.8, -0.4, math.sin(a) * 3.8)
local from = r.Position + Vector3.new(0, 1, 0)
local len = (edge - from).Magnitude
GP.parts[2 + k].Size = Vector3.new(0.06, 0.06, len)
GP.parts[2 + k].CFrame = CFrame.lookAt((edge + from) / 2, edge)
end
elseif #GP.parts > 0 then
gpHide()
end
end)
end, gpStop)
local AS = { conn = nil, tiles = {}, last = 0 }
local function asStop()
AS.conn = dc(AS.conn)
destroyAll(AS.tiles)
AS.tiles = {}
end
addToggle(moveP, "Air Steps (jump in air = neon tile)", function()
asStop()
AS.conn = UIS.JumpRequest:Connect(function()
local h, r = getHum(), getRoot()
if not (h and r) or h.FloorMaterial ~= Enum.Material.Air or os.clock() - AS.last < 0.3 then return end
AS.last = os.clock()
local tile = part({ Anchored = true, CanCollide = true, Size = Vector3.new(7, 0.5, 7), Color = ACCENT, Transparency = 0.25 })
tile.Position = r.Position - Vector3.new(0, 3.4, 0)
table.insert(AS.tiles, tile)
if #AS.tiles > 5 then
local old = table.remove(AS.tiles, 1)
if old then old:Destroy() end
end
r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, 6, r.AssemblyLinearVelocity.Z)
rip(tile.Position + Vector3.new(0, 0.3, 0), 12, 0.4, ACCENT)
task.delay(4, function()
if tile.Parent then
tile.CanCollide = false
TS:Create(tile, TweenInfo.new(0.6), { Transparency = 1 }):Play()
Debris:AddItem(tile, 0.7)
end
end)
end)
end, asStop)
addHeader(visualP, "FOOTSTEP RIPPLES")
local FR = { conn = nil, t = 0 }
local function frStop() FR.conn = dc(FR.conn) end
addToggle(visualP, "Footstep Ripples (neon rings per step)", function()
frStop()
FR.conn = RunService.Heartbeat:Connect(function(dt)
local h, r = getHum(), getRoot()
if not (h and r) then return end
FR.t -= dt
if FR.t <= 0 and h.FloorMaterial ~= Enum.Material.Air and h.MoveDirection.Magnitude > 0.1 then
FR.t = 0.3
rip(r.Position - Vector3.new(0, 2.9, 0), 6, 0.55, ACCENT)
end
end)
end, frStop)
addHeader(op, "BLINK DASH + REWIND")
addLabel(op, "Visual / movement tricks on your own character only. No pushing, flinging or touching other players.")
local PD = { conn = nil, charges = 3, max = 3, dist = 40 }
local function pdDash()
local r, h = getRoot(), getHum()
if not r or PD.charges < 1 then return end
PD.charges -= 1
task.delay(2.5, function() PD.charges = math.min(PD.max, PD.charges + 1) end)
local cam = workspace.CurrentCamera
local dir = (h and h.MoveDirection.Magnitude > 0.1) and h.MoveDirection or Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
if dir.Magnitude < 0.1 then dir = r.CFrame.LookVector end
dir = Vector3.new(dir.X, 0, dir.Z)
dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 0, -1)
local a = r.Position
local hit = ray(a, dir * PD.dist)
local b = hit and (hit.Position - dir * 2) or (a + dir * PD.dist)
for k = 0, 8 do
local g = part({ Size = Vector3.new(2, 5, 1), Color = CYAN, Transparency = 0.4, CFrame = CFrame.lookAt(a:Lerp(b, k / 8), a:Lerp(b, k / 8) + dir) })
TS:Create(g, TweenInfo.new(0.35 + k * 0.03), { Transparency = 1, Size = Vector3.new(0.2, 5, 0.2) }):Play()
Debris:AddItem(g, 0.7)
end
local len = (b - a).Magnitude
local beam = part({ Size = Vector3.new(0.35, 0.35, math.max(len, 0.5)), Color = WHITE, Transparency = 0.1, CFrame = CFrame.lookAt((a + b) / 2, b) })
fadeOut(beam, 0.3)
r.CFrame = CFrame.lookAt(b, b + dir)
r.AssemblyLinearVelocity = dir * 30
rip(a - Vector3.new(0, 2.9, 0), 14, 0.4, CYAN)
rip(b - Vector3.new(0, 2.9, 0), 18, 0.5, WHITE)
MOB.pixels(b, -dir, 14, CYAN, 30, 0.6)
sfx("pop", 1.4)
end
local function pdStop() PD.conn = dc(PD.conn) end
addToggle(op, "Blink Dash (press Q, 3 charges)", function()
pdStop()
PD.conn = UIS.InputBegan:Connect(function(i, gpe)
if not gpe and i.KeyCode == Enum.KeyCode.Q then pdDash() end
end)
end, pdStop)
addAction(op, "Blink Dash now (mobile button)", pdDash)
addStepper(op, "Blink Distance", 15, 90, 5, PD.dist, function(v) PD.dist = v end)
local TR = { conn = nil, rew = nil, hist = {}, secs = 5, busy = false }
local function trStop()
TR.conn = dc(TR.conn)
TR.rew = dc(TR.rew)
TR.hist = {}
if TR.busy then
TR.busy = false
local r = getRoot()
if r then r.Anchored = false end
end
end
local trT = addToggle(op, "Time Rewind (records your last seconds)", function()
trStop()
TR.conn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if not r or TR.busy then return end
local now = os.clock()
table.insert(TR.hist, { t = now, cf = r.CFrame })
while TR.hist[1] and TR.hist[1].t < now - TR.secs do table.remove(TR.hist, 1) end
end)
end, trStop)
addStepper(op, "Rewind Seconds", 2, 10, 1, TR.secs, function(v) TR.secs = v end)
addAction(op, "REWIND NOW", function()
local r = getRoot()
if not trT.on then trT.set(true) return end
if TR.busy or not r or #TR.hist < 6 then return end
TR.busy = true
r.Anchored = true
local i, n = #TR.hist, #TR.hist
local step = math.max(1, math.ceil(n / 70))
local f = 0
sfx("pop", 0.6)
TR.rew = RunService.Heartbeat:Connect(function()
i -= step
f += 1
if i <= 1 or not r.Parent then
TR.rew = dc(TR.rew)
r.Anchored = false
r.AssemblyLinearVelocity = Vector3.zero
TR.hist, TR.busy = {}, false
rip(r.Position - Vector3.new(0, 2.9, 0), 24, 0.6, CYAN)
MOB.pixels(r.Position, Vector3.yAxis, 16, CYAN, 30, 0.8)
return
end
r.CFrame = TR.hist[i].cf
if f % 3 == 0 then
local g = part({ Size = Vector3.new(2, 5, 1), Color = CYAN, Transparency = 0.45, CFrame = TR.hist[i].cf })
fadeOut(g, 0.5)
end
end)
end)
addHeader(op, "SHADOW CLONES")
local SC = { conn = nil, clones = {}, n = 4, gap = 9 }
local function scStop()
SC.conn = dc(SC.conn)
destroyAll(SC.clones)
SC.clones = {}
end
local function scStart()
scStop()
local c = activeChar()
if not c then return end
local old = c.Archivable
c.Archivable = true
local real = {}
for _, d in ipairs(c:GetDescendants()) do
if d:IsA("BasePart") then table.insert(real, d) end
end
local sets = {}
for k = 1, SC.n do
local cl = c:Clone()
if cl then
cl.Name = "HH_ShadowClone"
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Humanoid") or d:IsA("Sound") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("BillboardGui") or d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("ForceField") then
pcall(function() d:Destroy() end)
end
end
local cps = {}
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("BasePart") then
table.insert(cps, d)
local hidden = d.Transparency >= 0.95
d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
d.Material = Enum.Material.Neon
d.Color = ACCENT:Lerp(WHITE, (k - 1) / SC.n * 0.7)
d.Transparency = hidden and 1 or (0.5 + k * 0.05)
if d:IsA("MeshPart") then d.TextureID = "" end
elseif d:IsA("SpecialMesh") then
d.TextureId = ""
end
end
cl.Parent = workspace
table.insert(SC.clones, cl)
sets[k] = cps
end
end
c.Archivable = old
local hist = {}
SC.conn = RunService.RenderStepped:Connect(function()
if not real[1] or not real[1].Parent then return end
local frame = {}
for idx, p in ipairs(real) do frame[idx] = p.CFrame end
table.insert(hist, 1, frame)
local cap = SC.n * SC.gap + 3
while #hist > cap do table.remove(hist) end
for k, cps in pairs(sets) do
local fr = hist[math.min(#hist, 1 + k * SC.gap)]
for idx, p in ipairs(cps) do
if fr[idx] then p.CFrame = fr[idx] end
end
end
end)
end
local scT = addToggle(op, "Shadow Clones (trailing neon copies)", scStart, scStop)
addStepper(op, "Clone Count", 2, 8, 1, SC.n, function(v) SC.n = v if scT.on then scStart() end end)
addStepper(op, "Clone Gap (frames)", 4, 20, 1, SC.gap, function(v) SC.gap = v if scT.on then scStart() end end)
addHeader(op, "ORB / AEGIS / LIGHTNING")
local SG = { conn = nil, parts = {} }
local function sgStop()
SG.conn = dc(SG.conn)
destroyAll(SG.parts)
SG.parts = {}
end
addToggle(op, "Singularity Orb (black hole companion)", function()
sgStop()
local core = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(3.2, 3.2, 3.2), Material = Enum.Material.SmoothPlastic, Color = Color3.new(0, 0, 0) })
local d1 = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.25, 8, 8), Color = Color3.fromRGB(190, 100, 255), Transparency = 0.3 })
local d2 = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, 11, 11), Color = ACCENT, Transparency = 0.55 })
local host = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(14, 14, 14), Transparency = 1 })
SG.parts = { core, d1, d2, host }
local e = MOB.pe()
e.Rate, e.Lifetime, e.Speed = 70, NumberRange.new(0.9, 1.2), NumberRange.new(6, 8)
e.Size = NumberSequence.new({ kp(0, 0.4), kp(1, 0) })
e.Color = ColorSequence.new(Color3.fromRGB(190, 100, 255), ACCENT)
e.LightEmission = 1
e.Shape, e.ShapeInOut, e.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeInOut.Inward, Enum.ParticleEmitterShapeStyle.Surface
e.Parent = host
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = Color3.fromRGB(190, 100, 255), 18, 2
pl.Parent = core
local t, pos = 0, nil
SG.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not core.Parent then return end
t += dt
local tgt = r.Position + Vector3.new(math.cos(t * 0.8) * 8, 6 + math.sin(t * 1.5), math.sin(t * 0.8) * 8)
pos = pos and pos:Lerp(tgt, math.min(1, dt * 3)) or tgt
core.CFrame, host.CFrame = CFrame.new(pos), CFrame.new(pos)
d1.CFrame = CFrame.new(pos) * CFrame.Angles(0.35 + math.sin(t) * 0.1, t * 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
d2.CFrame = CFrame.new(pos) * CFrame.Angles(-0.5, -t * 0.4, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
end)
end, sgStop)
local AG = { conn = nil, parts = {} }
local function agStop()
AG.conn = dc(AG.conn)
destroyAll(AG.parts)
AG.parts = {}
end
addToggle(op, "Aegis Dome (hex shield + orbit rings)", function()
agStop()
local dome = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(13, 13, 13), Material = Enum.Material.ForceField, Color = ACCENT, Transparency = 0.45 })
AG.parts = { dome }
local rings = {}
for k = 1, 3 do
local rg = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, 13.4, 13.4), Color = (k == 2) and WHITE or ACCENT, Transparency = 0.35 })
table.insert(AG.parts, rg)
rings[k] = rg
end
local e = MOB.pe()
e.Rate, e.Lifetime, e.Speed = 24, NumberRange.new(0.6, 1.1), NumberRange.new(0.2, 0.8)
e.Size = NumberSequence.new({ kp(0, 0.35), kp(1, 0) })
e.Color = ColorSequence.new(ACCENT, WHITE)
e.LightEmission = 1
e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Sphere, Enum.ParticleEmitterShapeStyle.Surface
e.Parent = dome
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = ACCENT, 20, 1.2
pl.Parent = dome
local t = 0
AG.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not dome.Parent then return end
t += dt
local p = CFrame.new(r.Position)
dome.Size = Vector3.one * (13 + math.sin(t * 2) * 0.35)
dome.CFrame = p
for k, rg in ipairs(rings) do
rg.CFrame = p * CFrame.Angles(k * 0.9, t * (0.6 + k * 0.4) * (k % 2 == 0 and -1 or 1), k * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
end
pl.Brightness = 1.1 + math.sin(t * 3) * 0.3
end)
end, agStop)
local LC = { conn = nil, conn2 = nil, start = nil, armed = false }
local function bolt(a, b, w, col, life)
local len = (b - a).Magnitude
local s = part({ Size = Vector3.new(w, w, math.max(len, 0.2)), Color = col, CFrame = CFrame.lookAt((a + b) / 2, b) })
TS:Create(s, TweenInfo.new(life), { Transparency = 1 }):Play()
Debris:AddItem(s, life + 0.1)
end
local function strike(target)
local top = target + Vector3.new(math.random(-12, 12), 110, math.random(-12, 12))
local pts = { top }
for k = 1, 13 do
local f = k / 14
local p = top:Lerp(target, f)
table.insert(pts, p + Vector3.new(math.random(-50, 50) / 10, 0, math.random(-50, 50) / 10))
end
table.insert(pts, target)
for k = 1, #pts - 1 do
bolt(pts[k], pts[k + 1], 0.35, WHITE, 0.35)
bolt(pts[k], pts[k + 1], 1, CYAN, 0.45)
if k % 4 == 0 then
local from = pts[k]
local to = from + Vector3.new(math.random(-18, 18), -math.random(10, 22), math.random(-18, 18))
bolt(from, to, 0.25, CYAN, 0.3)
end
end
rip(target + Vector3.new(0, 0.2, 0), 26, 0.5, CYAN)
rip(target + Vector3.new(0, 0.2, 0), 12, 0.35, WHITE)
MOB.pixels(target, Vector3.yAxis, 16, WHITE, 40, 0.7)
local fl = part({ Size = Vector3.one * 0.5, Transparency = 1, CFrame = CFrame.new(target + Vector3.new(0, 4, 0)) })
local lt = Instance.new("PointLight")
lt.Color, lt.Range, lt.Brightness = CYAN, 40, 8
lt.Parent = fl
TS:Create(lt, TweenInfo.new(0.4), { Brightness = 0 }):Play()
Debris:AddItem(fl, 0.5)
sfx("pop", 0.7)
end
local function lcStop()
LC.conn = dc(LC.conn)
LC.conn2 = dc(LC.conn2)
end
addToggle(op, "Lightning Strike (tap / click the world)", function()
lcStop()
LC.conn = UIS.InputBegan:Connect(function(i, gpe)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
LC.armed = not gpe
LC.start = { pos = i.Position, t = os.clock() }
end
end)
LC.conn2 = UIS.InputEnded:Connect(function(i)
if not LC.armed or not LC.start then return end
if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
LC.armed = false
local moved = (Vector2.new(i.Position.X, i.Position.Y) - Vector2.new(LC.start.pos.X, LC.start.pos.Y)).Magnitude
if moved > 14 or os.clock() - LC.start.t > 0.35 then return end
local cam = workspace.CurrentCamera
local ur = cam:ViewportPointToRay(i.Position.X, i.Position.Y)
local hit = ray(ur.Origin, ur.Direction * 600)
strike(hit and hit.Position or (ur.Origin + ur.Direction * 150))
end)
end, lcStop)
addHeader(trollP, "POGO / GIRAFFE / DISCO")
local PG = { conn = nil, parts = {}, power = 55, last = 0 }
local function pgStop()
PG.conn = dc(PG.conn)
destroyAll(PG.parts)
PG.parts = {}
end
addToggle(trollP, "Pogo Stick (nonstop bouncing)", function()
pgStop()
local c, r0 = activeChar(), getRoot()
if not c or not r0 then return end
local function add(o) o.Anchored, o.Massless = false, true table.insert(PG.parts, o) return o end
local pole = add(part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.2, 0.28, 0.28), Material = Enum.Material.Metal, Color = Color3.fromRGB(190, 190, 200) }, c))
weldTo(r0, pole, CFrame.new(0, -1.9, 0) * CFrame.Angles(0, 0, math.rad(90)))
for k = 0, 2 do
local sp = add(part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.14, 0.55, 0.55), Color = ACCENT }, c))
weldTo(r0, sp, CFrame.new(0, -1.3 - k * 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)))
end
local plate = add(part({ Size = Vector3.new(1.5, 0.15, 1.5), Color = WHITE }, c))
weldTo(r0, plate, CFrame.new(0, -2.95, 0))
PG.conn = RunService.Heartbeat:Connect(function()
local h, r = getHum(), getRoot()
if not (h and r) then return end
if h.FloorMaterial ~= Enum.Material.Air and os.clock() - PG.last > 0.12 then
PG.last = os.clock()
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X, PG.power, v.Z)
rip(r.Position - Vector3.new(0, 2.9, 0), 8, 0.35, ACCENT)
end
end)
end, pgStop)
addStepper(trollP, "Pogo Height", 25, 100, 5, PG.power, function(v) PG.power = v end)
local GN = { conn = nil, neck = nil, c0 = nil, parts = {}, base = 3 }
local function gnStop()
GN.conn = dc(GN.conn)
if GN.neck and GN.neck.Parent and GN.c0 then GN.neck.C0 = GN.c0 end
GN.neck, GN.c0 = nil, nil
destroyAll(GN.parts)
GN.parts = {}
end
addToggle(trollP, "Giraffe Neck (stretchy wobble)", function()
gnStop()
local c = activeChar()
local head = c and c:FindFirstChild("Head")
local torso = c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso"))
if not (head and torso) then return end
local neck = head:FindFirstChild("Neck") or torso:FindFirstChild("Neck")
if not neck then return end
GN.neck, GN.c0 = neck, neck.C0
local baseY = neck.C0.Position.Y
local np = part({ Anchored = false, Massless = true, Size = Vector3.new(0.55, 1, 0.55), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(240, 190, 70) }, c)
local nw = weldTo(torso, np)
table.insert(GN.parts, np)
local spots = {}
for k = 1, 3 do
local s = part({ Anchored = false, Massless = true, Size = Vector3.new(0.18, 0.18, 0.06), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(120, 70, 30) }, c)
table.insert(GN.parts, s)
spots[k] = weldTo(np, s)
end
local t = 0
GN.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
if not neck.Parent then return end
local len = GN.base + math.sin(t * 2.2) * GN.base * 0.4
neck.C0 = CFrame.new(0, len, 0) * GN.c0
np.Size = Vector3.new(0.55, len + 0.2, 0.55)
nw.C0 = CFrame.new(0, baseY + len / 2 - 0.1, 0)
for k, w in ipairs(spots) do
w.C0 = CFrame.new((k % 2 == 0) and 0.12 or -0.12, (k - 2) * len * 0.28, -0.28)
end
end)
end, gnStop)
addStepper(trollP, "Neck Length", 1, 6, 0.5, GN.base, function(v) GN.base = v end)
local LG = { conn = nil, hist = {}, back = 0.35, nextT = 0 }
local function lgStop() LG.conn = dc(LG.conn) LG.hist = {} end
addToggle(trollP, "Laggy Rubberband (fake lag snap-back)", function()
lgStop()
LG.nextT = os.clock() + 1
LG.conn = RunService.Heartbeat:Connect(function()
local r = getRoot()
if not r then return end
local now = os.clock()
table.insert(LG.hist, { t = now, cf = r.CFrame })
while LG.hist[1] and LG.hist[1].t < now - 1.5 do table.remove(LG.hist, 1) end
if now >= LG.nextT then
LG.nextT = now + 0.9 + math.random() * 0.8
local want = now - LG.back
for _, e in ipairs(LG.hist) do
if e.t >= want then
if (e.cf.Position - r.Position).Magnitude > 2 then
MOB.pixels(r.Position, Vector3.yAxis, 6, Color3.fromRGB(255, 70, 70), 12, 0.4)
r.CFrame = e.cf
end
break
end
end
end
end)
end, lgStop)
addStepper(trollP, "Snap-back Time (s)", 0.2, 1, 0.1, LG.back, function(v) LG.back = v end)
local DF = { conn = nil, tiles = {} }
local function dfStop()
DF.conn = dc(DF.conn)
destroyAll(DF.tiles)
DF.tiles = {}
end
addToggle(trollP, "Disco Floor (color tiles under you)", function()
dfStop()
local N, S = 3, 4
for ix = -N, N do
for iz = -N, N do
table.insert(DF.tiles, part({ Size = Vector3.new(S - 0.15, 0.15, S - 0.15), Transparency = 0.3 }))
end
end
local t, acc = 0, 0
DF.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r then return end
t += dt
acc += dt
if acc < 0.05 then return end
acc = 0
local gh = ray(r.Position, Vector3.new(0, -30, 0))
local gy = gh and gh.Position.Y + 0.12 or (r.Position.Y - 3)
local cx, cz = math.floor(r.Position.X / S) * S + S / 2, math.floor(r.Position.Z / S) * S + S / 2
local k = 0
for ix = -N, N do
for iz = -N, N do
k += 1
local tile = DF.tiles[k]
if tile and tile.Parent then
tile.Position = Vector3.new(cx + ix * S, gy, cz + iz * S)
tile.Color = Color3.fromHSV((t * 0.5 + (ix + iz) * 0.09) % 1, 1, 1)
local d = math.sqrt(ix * ix + iz * iz) / (N * 1.4)
tile.Transparency = math.clamp(0.2 + d * 0.7 + (math.sin(t * 8 + ix * iz) * 0.1), 0, 1)
end
end
end
end)
end, dfStop)
local IC = { conn = nil, vel = Vector3.zero, grip = 1.2, tt = 0 }
local function icStop() IC.conn = dc(IC.conn) IC.vel = Vector3.zero end
addToggle(trollP, "Ice Skater (slippery glide + ice trail)", function()
icStop()
IC.conn = RunService.Heartbeat:Connect(function(dt)
local h, r = getHum(), getRoot()
if not (h and r) then return end
local v = r.AssemblyLinearVelocity
if h.FloorMaterial == Enum.Material.Air then
IC.vel = Vector3.new(v.X, 0, v.Z)
return
end
local target = h.MoveDirection * h.WalkSpeed
IC.vel = IC.vel:Lerp(target, math.clamp(dt * IC.grip, 0, 1))
r.AssemblyLinearVelocity = Vector3.new(IC.vel.X, v.Y, IC.vel.Z)
IC.tt -= dt
if IC.tt <= 0 and IC.vel.Magnitude > 3 then
IC.tt = 0.06
local tile = part({ Size = Vector3.new(1.6, 0.12, 1.6), Color = Color3.fromRGB(170, 230, 255), Transparency = 0.2, CFrame = CFrame.new(r.Position - Vector3.new(0, 2.95, 0)) })
TS:Create(tile, TweenInfo.new(0.7), { Transparency = 1, Size = Vector3.new(2.6, 0.12, 2.6) }):Play()
Debris:AddItem(tile, 0.8)
end
end)
end, icStop)
addStepper(trollP, "Ice Grip (low = slippery)", 0.3, 4, 0.1, IC.grip, function(v) IC.grip = v end)
local JW = { conn = nil, orig = {} }
local function jwStop()
JW.conn = dc(JW.conn)
for v, o in pairs(JW.orig) do
if v.Parent then v.Value = o end
end
JW.orig = {}
end
addToggle(trollP, "Jelly Wobble (R15 squash + stretch)", function()
jwStop()
local h = getHum()
if not h then return end
local vals = {}
for _, n in ipairs({ "BodyWidthScale", "BodyHeightScale", "BodyDepthScale" }) do
local v = h:FindFirstChild(n)
if v then JW.orig[v] = v.Value vals[n] = v end
end
if not (vals.BodyWidthScale and vals.BodyHeightScale) then return end
local t = 0
JW.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
local s = math.sin(t * 7)
local w, hh, d = JW.orig[vals.BodyWidthScale], JW.orig[vals.BodyHeightScale], vals.BodyDepthScale and JW.orig[vals.BodyDepthScale]
if vals.BodyWidthScale.Parent then vals.BodyWidthScale.Value = w * (1 + 0.22 * s) end
if vals.BodyHeightScale.Parent then vals.BodyHeightScale.Value = hh * (1 - 0.16 * s) end
if d and vals.BodyDepthScale.Parent then vals.BodyDepthScale.Value = d * (1 + 0.22 * s) end
end)
end, jwStop)
for _, f in ipairs({ bbStop, gpStop, asStop, frStop, pdStop, trStop, scStop, sgStop, agStop, lcStop, pgStop, gnStop, lgStop, dfStop, icStop, jwStop }) do
table.insert(shutdownHooks, f)
end
end)()
;(function()
local TS = MOB.TS
local function dc(c) if c then c:Disconnect() end return nil end
local function rayDown(pos, ignore)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ignore
return workspace:Raycast(pos, Vector3.new(0, -300, 0), rp)
end
local function rayDir(origin, dir, ignore)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ignore
return workspace:Raycast(origin, dir, rp)
end
local function ign() return { player.Character, activeChar() } end
local function cube(pos, size, color, life, trans)
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = color
p.Transparency = trans or 0.2
p.Size = size
p.CFrame = CFrame.new(pos)
p.Parent = workspace
TS:Create(p, TweenInfo.new(life), { Transparency = 1 }):Play()
Debris:AddItem(p, life + 0.1)
return p
end
addHeader(moveP, "FEATHER FALL / STEP / TELEPORT")
local FF = { cap = 22, conn = nil }
local function ffStop() FF.conn = dc(FF.conn) end
addToggle(moveP, "Feather Fall (slow falling)", function()
ffStop()
local acc = 0
FF.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r then return end
local v = r.AssemblyLinearVelocity
if v.Y < -FF.cap then
r.AssemblyLinearVelocity = Vector3.new(v.X, -FF.cap, v.Z)
acc += dt
if acc > 0.12 then
acc = 0
MOB.pixels(r.Position - Vector3.new(0, 2.6, 0), Vector3.yAxis, 3, Color3.new(1, 1, 1), 6, 0.5)
end
end
end)
end, ffStop)
addStepper(moveP, "Fall Speed Cap", 6, 80, 4, FF.cap, function(v) FF.cap = v end)
local SU = { add = 2 }
addToggle(moveP, "Step Up (taller body, steps over ledges)", function()
local h = getHum()
if h then
SU.orig = SU.orig or h.HipHeight
h.HipHeight = SU.orig + SU.add
end
end, function()
local h = getHum()
if h and SU.orig then h.HipHeight = SU.orig SU.orig = nil end
end)
addStepper(moveP, "Step Height", 1, 8, 1, SU.add, function(v)
SU.add = v
local h = getHum()
if h and SU.orig then h.HipHeight = SU.orig + v end
end)
local SL = { conn = nil }
local function slStop()
SL.conn = dc(SL.conn)
local h = getHum()
if h then h.AutoRotate = true end
end
addToggle(moveP, "Face Camera (shift-lock style)", function()
slStop()
SL.conn = RunService.RenderStepped:Connect(function()
local r, h = getRoot(), getHum()
if not r or not h then return end
h.AutoRotate = false
local look = workspace.CurrentCamera.CFrame.LookVector
r.CFrame = CFrame.lookAt(r.Position, r.Position + Vector3.new(look.X, 0, look.Z))
end)
end, slStop)
local TF = { dist = 30 }
addStepper(moveP, "Teleport Distance", 10, 150, 10, TF.dist, function(v) TF.dist = v end)
addAction(moveP, "Teleport Forward", function()
local r = getRoot()
if not r then return end
local dir = r.CFrame.LookVector * TF.dist
local hit = rayDir(r.Position, dir, ign())
local dest = hit and (hit.Position - r.CFrame.LookVector * 2) or (r.Position + dir)
MOB.flyRing(r.Position - Vector3.new(0, 2.6, 0), Vector3.yAxis, 12, ACCENT, 0.4)
r.CFrame = CFrame.new(dest, dest + r.CFrame.LookVector)
r.AssemblyLinearVelocity = Vector3.zero
MOB.flyRing(dest - Vector3.new(0, 2.6, 0), Vector3.yAxis, 16, Color3.new(1, 1, 1), 0.5)
sfx("ready", 1.3)
end)
addAction(moveP, "Back To Spawn", function()
local r = getRoot()
if not r then return end
local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
local dest = sp and (sp.Position + Vector3.new(0, 5, 0)) or Vector3.new(0, 15, 0)
MOB.flyRing(r.Position - Vector3.new(0, 2.6, 0), Vector3.yAxis, 14, ACCENT, 0.4)
r.CFrame = CFrame.new(dest)
r.AssemblyLinearVelocity = Vector3.zero
MOB.flyRing(dest - Vector3.new(0, 2.6, 0), Vector3.yAxis, 18, Color3.new(1, 1, 1), 0.5)
sfx("ready", 1.1)
end)
local op = pages["OP Mods"]
addHeader(op, "BLINK / BERSERK / GRAPPLE")
addLabel(op, "All of these affect only YOUR character and screen. Nothing here pushes, flings or touches other players.")
local PB = { dist = 45, conn = nil }
local function blink()
local r = getRoot()
if not r then return end
local cam = workspace.CurrentCamera
local look = cam.CFrame.LookVector
local dir = Vector3.new(look.X, 0, look.Z)
if dir.Magnitude < 0.1 then dir = r.CFrame.LookVector end
dir = dir.Unit
local from = r.Position
local dest = from + dir * PB.dist
for i = 0, 6 do
local pos = from:Lerp(dest, i / 6)
local g = cube(pos, Vector3.new(2, 4.5, 1), ACCENT:Lerp(Color3.new(1, 1, 1), i / 8), 0.5 + i * 0.05, 0.35)
g.CFrame = CFrame.new(pos, pos + dir)
end
MOB.flyRing(from - Vector3.new(0, 2.6, 0), Vector3.yAxis, 16, ACCENT, 0.45)
r.CFrame = CFrame.new(dest, dest + dir)
r.AssemblyLinearVelocity = Vector3.zero
MOB.flyRing(dest - Vector3.new(0, 2.6, 0), Vector3.yAxis, 20, Color3.new(1, 1, 1), 0.5)
sfx("ready", 1.6)
end
addAction(op, "Phantom Blink (dash through walls)", blink)
addStepper(op, "Blink Distance", 15, 120, 5, PB.dist, function(v) PB.dist = v end)
addToggle(op, "Blink Key (press B)", function()
PB.conn = dc(PB.conn)
PB.conn = UIS.InputBegan:Connect(function(i, gp)
if not gp and i.KeyCode == Enum.KeyCode.B then blink() end
end)
end, function() PB.conn = dc(PB.conn) end)
addAction(op, "Cannon Launch (fire yourself forward)", function()
local r = getRoot()
if not r then return end
local look = workspace.CurrentCamera.CFrame.LookVector
MOB.flyRing(r.Position - Vector3.new(0, 2.6, 0), Vector3.yAxis, 22, Color3.fromRGB(255, 160, 40), 0.5)
boom(r.Position - Vector3.new(0, 2.6, 0), 8)
r.AssemblyLinearVelocity = look * 150 + Vector3.new(0, 80, 0)
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 1.5, 0), Vector3.new(0, -1.5, 0)
a0.Parent, a1.Parent = r, r
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.6
tr.LightEmission = 1
tr.Color = ColorSequence.new(Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 60, 20))
tr.Transparency = NumberSequence.new(0, 1)
tr.WidthScale = NumberSequence.new(3, 0)
tr.Parent = r
Debris:AddItem(tr, 3)
Debris:AddItem(a0, 3)
Debris:AddItem(a1, 3)
sfx("boom", 1.2)
end)
local SD = { conn = nil, objs = {} }
local function sdStop()
SD.conn = dc(SD.conn)
for _, o in ipairs(SD.objs) do pcall(function() o:Destroy() end) end
SD.objs = {}
end
addToggle(op, "Shield Dome (heals you inside it)", function()
sdStop()
local dome = Instance.new("Part")
dome.Shape = Enum.PartType.Ball
dome.Size = Vector3.one * 15
dome.Material = Enum.Material.ForceField
dome.Color = ACCENT
dome.Transparency = 0.45
dome.Anchored, dome.CanCollide, dome.CanQuery, dome.CanTouch, dome.CastShadow = true, false, false, false, false
dome.Parent = workspace
local inner = dome:Clone()
inner.Size = Vector3.one * 11
inner.Material = Enum.Material.Neon
inner.Transparency = 0.93
inner.Parent = dome
table.insert(SD.objs, dome)
local t, pt, ht = 0, 0, 0
SD.conn = RunService.Heartbeat:Connect(function(dt)
local r, h = getRoot(), getHum()
if not r or not dome.Parent then return end
t += dt
pt += dt
ht += dt
dome.CFrame = CFrame.new(r.Position) * CFrame.Angles(t * 0.4, t * 0.7, 0)
inner.CFrame = dome.CFrame
dome.Size = Vector3.one * (15 + math.sin(t * 3) * 0.5)
if pt > 1.6 then
pt = 0
MOB.flyRing(r.Position - Vector3.new(0, 2.7, 0), Vector3.yAxis, 18, ACCENT, 0.7)
end
if ht > 0.2 and h then
ht = 0
if h.Health < h.MaxHealth then h.Health = h.MaxHealth end
end
end)
end, sdStop)
local BK = { conn = nil, objs = {}, prev = nil }
local function bkStop()
BK.conn = dc(BK.conn)
for _, o in ipairs(BK.objs) do pcall(function() o:Destroy() end) end
BK.objs = {}
local cc = Lighting:FindFirstChild("HH_Berserk")
if cc then cc:Destroy() end
if BK.prev then
S.walk, S.jump = BK.prev[1], BK.prev[2]
BK.prev = nil
statsDirty = true
applyStats()
end
end
addToggle(op, "Berserk Mode (red aura + speed)", function()
bkStop()
local char, r = activeChar(), getRoot()
if not char or not r then return end
BK.prev = { S.walk, S.jump }
S.walk, S.jump = 85, 100
statsDirty = true
applyStats()
local hl = Instance.new("Highlight")
hl.FillColor, hl.OutlineColor = Color3.fromRGB(255, 30, 30), Color3.fromRGB(255, 200, 60)
hl.FillTransparency, hl.OutlineTransparency = 0.6, 0
hl.Parent = char
table.insert(BK.objs, hl)
local fire = MOB.fireEmitter(r, 1.4)
table.insert(BK.objs, { Destroy = function() fire:Destroy() end })
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "HH_Berserk"
cc.TintColor = Color3.fromRGB(255, 190, 190)
cc.Parent = Lighting
local t, rt = 0, 0
BK.conn = RunService.Heartbeat:Connect(function(dt)
local rr = getRoot()
if not rr then return end
t += dt
rt += dt
hl.FillTransparency = 0.6 + math.sin(t * 8) * 0.12
cc.TintColor = Color3.fromRGB(255, 190, 190):Lerp(Color3.fromRGB(255, 120, 120), (math.sin(t * 6) + 1) / 2)
if rt > 0.7 then
rt = 0
MOB.flyRing(rr.Position - Vector3.new(0, 2.7, 0), Vector3.yAxis, 14, Color3.fromRGB(255, 50, 30), 0.5)
end
end)
end, bkStop)
local RB = { conn = nil }
local function rbStop() RB.conn = dc(RB.conn) end
addToggle(op, "Rainbow Bridge (tiles appear in mid-air)", function()
rbStop()
local acc, hue = 0, 0
local last
RB.conn = RunService.Heartbeat:Connect(function(dt)
local r, h = getRoot(), getHum()
if not r or not h then return end
acc += dt
if acc < 0.08 then return end
acc = 0
if h.FloorMaterial == Enum.Material.Air then
local pos = r.Position - Vector3.new(0, 3.4, 0)
if last and (pos - last).Magnitude < 3.5 then return end
last = pos
hue = (hue + 0.04) % 1
local tile = Instance.new("Part")
tile.Anchored, tile.CanQuery, tile.CastShadow = true, false, false
tile.Material = Enum.Material.Neon
tile.Color = Color3.fromHSV(hue, 0.85, 1)
tile.Size = Vector3.new(7, 0.6, 7)
tile.CFrame = CFrame.new(pos)
tile.Transparency = 0.15
tile.Parent = workspace
TS:Create(tile, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(7.5, 0.6, 7.5) }):Play()
task.delay(3.2, function()
TS:Create(tile, TweenInfo.new(0.7), { Transparency = 1 }):Play()
task.delay(0.35, function() tile.CanCollide = false end)
Debris:AddItem(tile, 0.8)
end)
else
last = nil
end
end)
end, rbStop)
local GH2 = { busy = false }
addAction(op, "Grapple Hook (pull to where I look)", function()
if GH2.busy then return end
local r = getRoot()
if not r then return end
local cam = workspace.CurrentCamera
local hit = rayDir(cam.CFrame.Position, cam.CFrame.LookVector * 300, ign())
if not hit then return end
GH2.busy = true
local target = hit.Position
local rope = Instance.new("Part")
rope.Anchored, rope.CanCollide, rope.CanQuery, rope.CanTouch, rope.CastShadow = true, false, false, false, false
rope.Material = Enum.Material.Neon
rope.Color = ACCENT:Lerp(Color3.new(1, 1, 1), 0.4)
rope.Parent = workspace
MOB.flyRing(target + hit.Normal * 0.3, hit.Normal, 14, ACCENT, 0.5)
sfx("pop", 1.4)
task.spawn(function()
local t0 = os.clock()
local conn
conn = RunService.Heartbeat:Connect(function()
local rr = getRoot()
if not rr or os.clock() - t0 > 1.6 or (target - rr.Position).Magnitude < 7 then
conn:Disconnect()
rope:Destroy()
GH2.busy = false
if rr then rr.AssemblyLinearVelocity = rr.AssemblyLinearVelocity * 0.4 end
return
end
local d = target - rr.Position
rr.AssemblyLinearVelocity = d.Unit * 130
local mid = (rr.Position + target) / 2
rope.Size = Vector3.new(0.25, 0.25, d.Magnitude)
rope.CFrame = CFrame.lookAt(mid, target)
end)
end)
end)
addHeader(trollP, "DEAD / GLITCH / CUBE RAIN")
addLabel(trollP, "Harmless pranks: they only change how YOUR character behaves or looks. They never push, fling or touch other players.")
local PD = { conn = nil, gui = nil }
local function pdStop()
PD.conn = dc(PD.conn)
if PD.gui then PD.gui:Destroy() PD.gui = nil end
local r, h = getRoot(), getHum()
if h then h.PlatformStand = false end
if r then r.CFrame = CFrame.new(r.Position + Vector3.new(0, 2, 0)) end
end
addToggle(trollP, "Play Dead (lie flat)", function()
pdStop()
local c, h = activeChar(), getHum()
local head = c and c:FindFirstChild("Head")
if head then
local bb = Instance.new("BillboardGui")
bb.Size = UDim2.fromOffset(80, 30)
bb.StudsOffset = Vector3.new(0, 2.2, 0)
bb.AlwaysOnTop = true
bb.Parent = head
local tl = Instance.new("TextLabel")
tl.Size = UDim2.fromScale(1, 1)
tl.BackgroundTransparency = 1
tl.Font = FONT
tl.TextScaled = true
tl.Text = "X_X"
tl.TextColor3 = Color3.fromRGB(255, 80, 80)
tl.TextStrokeTransparency = 0
tl.Parent = bb
PD.gui = bb
end
local acc = 0
PD.conn = RunService.Heartbeat:Connect(function(dt)
local r, hh = getRoot(), getHum()
if not r or not hh then return end
hh.PlatformStand = true
local look = r.CFrame.LookVector
r.CFrame = CFrame.new(r.Position, r.Position + Vector3.new(look.X, 0, look.Z)) * CFrame.Angles(math.rad(-90), 0, 0)
acc += dt
if acc > 0.4 then
acc = 0
MOB.pixels(r.Position, Vector3.yAxis, 3, Color3.fromRGB(150, 150, 150), 4, 0.8)
end
end)
end, pdStop)
local GL = { amt = 0.8, conn = nil }
local function glStop() GL.conn = dc(GL.conn) end
addToggle(trollP, "Glitch Mode (jitter + pixels)", function()
glStop()
local acc = 0
GL.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r then return end
r.CFrame = r.CFrame + Vector3.new((math.random() - 0.5) * GL.amt, (math.random() - 0.5) * GL.amt * 0.5, (math.random() - 0.5) * GL.amt)
acc += dt
if acc > 0.1 then
acc = 0
MOB.pixels(r.Position, Vector3.yAxis, 2, (math.random() < 0.5) and Color3.fromRGB(0, 255, 255) or Color3.fromRGB(255, 40, 200), 8, 0.4)
end
end)
end, glStop)
addStepper(trollP, "Glitch Strength", 0.2, 3, 0.2, GL.amt, function(v) GL.amt = v end)
local CRN = { conn = nil, rate = 14 }
local function crnStop() CRN.conn = dc(CRN.conn) end
addToggle(trollP, "Cube Rain (colorful cubes fall around you)", function()
crnStop()
local acc = 0
CRN.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r then return end
acc += dt * CRN.rate
local n = 0
while acc >= 1 and n < 4 do
acc -= 1
n += 1
local a, d = math.random() * math.pi * 2, math.random() * 28
local top = r.Position + Vector3.new(math.cos(a) * d, 45, math.sin(a) * d)
local hit = rayDown(top, ign())
local ground = hit and hit.Position or (top - Vector3.new(0, 48, 0))
local sz = 0.8 + math.random() * 1.6
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
p.Color = Color3.fromHSV(math.random(), 0.8, 1)
p.Size = Vector3.one * sz
p.CFrame = CFrame.new(top)
p.Parent = workspace
local col = p.Color
local tw = TS:Create(p, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
Position = ground + Vector3.new(0, sz / 2, 0), Orientation = Vector3.new(360, 360, 180),
})
tw.Completed:Connect(function()
MOB.pixels(p.Position, Vector3.yAxis, 5, col, 8, 0.5)
p:Destroy()
end)
tw:Play()
Debris:AddItem(p, 3)
end
if acc > 4 then acc = 0 end
end)
end, crnStop)
addStepper(trollP, "Cube Rain Rate", 4, 30, 2, CRN.rate, function(v) CRN.rate = v end)
local ER = { run = 0, track = nil }
local function erStop()
ER.run += 1
if ER.track then pcall(function() ER.track:Stop(0.3) end) ER.track = nil end
end
addToggle(trollP, "Emote Roulette (random emote every 4s)", function()
erStop()
local my = ER.run
task.spawn(function()
while ER.run == my and not unloaded do
local h = getHum()
if h then
local an = h:FindFirstChildOfClass("Animator")
if not an then an = Instance.new("Animator") an.Parent = h end
local rig = (h.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
local pick = ANIMS[rig][math.random(#ANIMS[rig])]
local a = Instance.new("Animation")
a.AnimationId = "rbxassetid://" .. pick[2]
local ok, tr = pcall(function() return an:LoadAnimation(a) end)
if ok and tr then
if ER.track then pcall(function() ER.track:Stop(0.2) end) end
tr.Priority = Enum.AnimationPriority.Action
tr:Play(0.2)
ER.track = tr
local r = getRoot()
if r then MOB.pixels(r.Position + Vector3.new(0, 2, 0), Vector3.yAxis, 6, ACCENT, 8, 0.6) end
end
end
task.wait(4)
end
end)
end, erStop)
local SF2 = { conn = nil, orig = nil, objs = {} }
local function sfStop2()
SF2.conn = dc(SF2.conn)
local h = getHum()
if h and SF2.orig then h.HipHeight = SF2.orig end
SF2.orig = nil
local c = activeChar()
if c then
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") and p:GetAttribute("HHGhost") ~= nil then
p.Transparency = p:GetAttribute("HHGhost")
p:SetAttribute("HHGhost", nil)
end
end
end
for _, o in ipairs(SF2.objs) do pcall(function() o:Destroy() end) end
SF2.objs = {}
end
addToggle(trollP, "Spooky Float (ghostly hover)", function()
sfStop2()
local c, h, r = activeChar(), getHum(), getRoot()
if not c or not h or not r then return end
SF2.orig = h.HipHeight
h.HipHeight = SF2.orig + 3
for _, p in ipairs(c:GetDescendants()) do
if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
p:SetAttribute("HHGhost", p.Transparency)
p.Transparency = math.max(p.Transparency, 0.55)
end
end
local pl = Instance.new("PointLight")
pl.Color, pl.Range, pl.Brightness = Color3.fromRGB(150, 200, 255), 12, 1.5
pl.Parent = r
table.insert(SF2.objs, pl)
local acc = 0
SF2.conn = RunService.Heartbeat:Connect(function(dt)
local rr = getRoot()
if not rr then return end
acc += dt
if acc > 0.15 then
acc = 0
cube(rr.Position + Vector3.new((math.random() - 0.5) * 2, -1 + math.random() * 3, (math.random() - 0.5) * 2), Vector3.one * 0.4, Color3.fromRGB(170, 215, 255), 0.9, 0.3)
end
end)
end, sfStop2)
end)()
;(function()
local op = pages["OP Mods"]
local TS = MOB.TS
local V3, CF = Vector3.new, CFrame.new
local function dc(c) if c then c:Disconnect() end return nil end
local function rayTo(o, d)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { player.Character, activeChar() }
return workspace:Raycast(o, d, rp)
end
local function neon(props, parent)
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
p.Material = Enum.Material.Neon
for k, v in pairs(props) do p[k] = v end
p.Parent = parent or workspace
return p
end
addHeader(op, "UNIQUE OP MODS")
addLabel(op, "Six one-of-a-kind mods. All of them only change YOUR character and YOUR screen. Nothing here pushes, flings or touches other players.")
addHeader(op, "QUANTUM REWIND")
addLabel(op, "Turn it on and it records your last 6 seconds of movement. Press Rewind Now and you are pulled backwards along your own path with a blue time-warp trail.")
local RW = { buf = {}, conn = nil, busy = false }
local function rwStop() RW.conn = dc(RW.conn) RW.buf = {} end
addToggle(op, "Quantum Rewind (records last 6s)", function()
rwStop()
local acc = 0
RW.conn = RunService.Heartbeat:Connect(function(dt)
if RW.busy then return end
local r = getRoot()
if not r then return end
acc += dt
if acc < 0.05 then return end
acc = 0
table.insert(RW.buf, r.CFrame)
if #RW.buf > 120 then table.remove(RW.buf, 1) end
end)
end, rwStop)
addAction(op, "Rewind Now", function()
local r, h = getRoot(), getHum()
if RW.busy or not r or not h or #RW.buf < 6 then
if MOB.toast then MOB.toast("Turn Quantum Rewind on and move first", Color3.fromRGB(255, 200, 80)) end
return
end
RW.busy = true
local frames = RW.buf
RW.buf = {}
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "HH_Rewind"
cc.TintColor, cc.Saturation, cc.Contrast = Color3.fromRGB(150, 190, 255), -0.3, 0.2
cc.Parent = Lighting
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = V3(0, 2.5, 0), V3(0, -2.5, 0)
a0.Parent, a1.Parent = r, r
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.5
tr.LightEmission = 1
tr.Color = ColorSequence.new(Color3.fromRGB(120, 200, 255), Color3.new(1, 1, 1))
tr.Transparency = NumberSequence.new(0.1, 1)
tr.Parent = r
MOB.flyRing(r.Position - V3(0, 2.7, 0), Vector3.yAxis, 18, Color3.fromRGB(120, 200, 255), 0.5)
sfx("whoosh", 0.7)
h.PlatformStand = true
task.spawn(function()
local dur = math.clamp(#frames * 0.012, 0.5, 1.6)
local t0, n = os.clock(), 0
while not unloaded do
local k = (os.clock() - t0) / dur
if k >= 1 then break end
local rr = getRoot()
if not rr then break end
local idx = math.max(1, #frames - math.floor(k * #frames))
rr.CFrame = frames[idx]
rr.AssemblyLinearVelocity = Vector3.zero
rr.AssemblyAngularVelocity = Vector3.zero
n += 1
if n % 3 == 0 then MOB.pixels(rr.Position, Vector3.yAxis, 2, Color3.fromRGB(120, 200, 255), 6, 0.4) end
RunService.Heartbeat:Wait()
end
local rr, hh = getRoot(), getHum()
if rr then MOB.flyRing(rr.Position - V3(0, 2.7, 0), Vector3.yAxis, 22, Color3.new(1, 1, 1), 0.5) end
if hh then hh.PlatformStand = false end
tr.Enabled = false
Debris:AddItem(tr, 1) Debris:AddItem(a0, 1) Debris:AddItem(a1, 1)
cc:Destroy()
RW.busy = false
sfx("ready", 1.4)
end)
end)
addHeader(op, "PORTAL PAIR")
addLabel(op, "Place Portal drops portal A, then B, then A again and so on. Walk into one and you come out of the other (1.3s cooldown). Portals only work for you.")
local PT = { slots = {}, conn = nil, cd = 0, nextSlot = 1, tg = nil }
local function ptKill(i)
local s = PT.slots[i]
if s then pcall(function() s.model:Destroy() end) PT.slots[i] = nil end
end
local function ptClear() ptKill(1) ptKill(2) end
local function ptStop() PT.conn = dc(PT.conn) ptClear() end
local function ptStart()
PT.conn = dc(PT.conn)
local t = 0
PT.conn = RunService.Heartbeat:Connect(function(dt)
t += dt
local root = getRoot()
for i = 1, 2 do
local s = PT.slots[i]
if s and s.ring.Parent then
s.ring.CFrame = s.base * CFrame.Angles(t * 2 * (i == 1 and 1 or -1), 0, 0)
s.inner.Transparency = 0.55 + math.sin(t * 4 + i) * 0.1
end
end
if root and PT.slots[1] and PT.slots[2] and os.clock() > PT.cd then
for i = 1, 2 do
local p, q = PT.slots[i], PT.slots[3 - i]
if (root.Position - p.base.Position).Magnitude < 4 then
local out = q.base.RightVector
local dest = q.base.Position + out * 5
PT.cd = os.clock() + 1.3
MOB.flyRing(p.base.Position, p.base.RightVector, 14, p.col, 0.4)
root.CFrame = CFrame.lookAt(dest, dest + out)
root.AssemblyLinearVelocity = out * 25
MOB.flyRing(q.base.Position, q.base.RightVector, 18, q.col, 0.5)
sfx("ready", 1.5)
break
end
end
end
end)
end
PT.tg = addToggle(op, "Portals Active", ptStart, ptStop)
addAction(op, "Place Portal (A, then B)", function()
local r = getRoot()
if not r then return end
local look = r.CFrame.LookVector
local flat = V3(look.X, 0, look.Z)
if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
flat = flat.Unit
local i = PT.nextSlot
PT.nextSlot = i % 2 + 1
ptKill(i)
local col = (i == 1) and Color3.fromRGB(60, 160, 255) or Color3.fromRGB(255, 140, 40)
local pos = r.Position + flat * 7 + V3(0, 0.6, 0)
local base = CFrame.fromMatrix(pos, flat, Vector3.yAxis)
local model = Instance.new("Folder")
model.Name = "HH_Portal"
model.Parent = workspace
local ringP = neon({ Shape = Enum.PartType.Cylinder, Size = V3(0.5, 7.5, 7.5), Color = col, Transparency = 0.15, CFrame = base }, model)
local inner = neon({ Shape = Enum.PartType.Cylinder, Size = V3(0.2, 6.4, 6.4), Color = Color3.new(1, 1, 1), Transparency = 0.55, CFrame = base }, model)
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness = col, 18, 2
l.Parent = inner
PT.slots[i] = { model = model, ring = ringP, inner = inner, base = base, col = col }
MOB.flyRing(pos, flat, 16, col, 0.5)
sfx("pop", 1.2)
if PT.tg and not PT.tg.on then PT.tg.set(true) end
end)
addAction(op, "Remove Portals", ptClear)
table.insert(shutdownHooks, ptStop)
addHeader(op, "SPEED FORCE")
addLabel(op, "Run at 100 speed while glowing afterimages of your avatar are left behind and fade out. Your old speed comes back when you turn it off.")
local SFC = { conn = nil, prev = nil }
local function sfcStop()
SFC.conn = dc(SFC.conn)
if SFC.prev then
S.walk = SFC.prev
SFC.prev = nil
statsDirty = true
applyStats()
end
end
addToggle(op, "Speed Force (afterimages)", function()
sfcStop()
SFC.prev = S.walk
S.walk = 100
statsDirty = true
applyStats()
local acc = 0
SFC.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
local c = activeChar()
if not r or not c then return end
acc += dt
if acc < 0.11 then return end
local v = r.AssemblyLinearVelocity
if Vector3.new(v.X, 0, v.Z).Magnitude < 25 then return end
acc = 0
c.Archivable = true
local ok, cl = pcall(function() return c:Clone() end)
if not ok or not cl then return end
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("Humanoid") or d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("Decal") or d:IsA("Texture") then
pcall(function() d:Destroy() end)
end
end
local col = ACCENT:Lerp(Color3.new(1, 1, 1), math.random() * 0.4)
for _, d in ipairs(cl:GetDescendants()) do
if d:IsA("BasePart") then
d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
d.Material = Enum.Material.Neon
d.Color = col
d.Transparency = (d.Name == "HumanoidRootPart") and 1 or 0.35
if d.Name ~= "HumanoidRootPart" then
TS:Create(d, TweenInfo.new(0.55), { Transparency = 1 }):Play()
end
end
end
cl.Parent = workspace
Debris:AddItem(cl, 0.65)
end)
end, sfcStop)
addHeader(op, "ORBITAL STRIKE")
addLabel(op, "A red target ring closes in where you are looking, then a huge beam of light slams down from the sky with a shockwave. It is a visual effect on your screen.")
addAction(op, "Orbital Strike (laser where I look)", function()
local cam = workspace.CurrentCamera
local hit = rayTo(cam.CFrame.Position, cam.CFrame.LookVector * 600)
local pos = hit and hit.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 120)
local mark = neon({ Shape = Enum.PartType.Cylinder, Size = V3(0.2, 30, 30), Color = Color3.fromRGB(255, 50, 50), Transparency = 0.4,
CFrame = CF(pos + V3(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)) })
TS:Create(mark, TweenInfo.new(1.2, Enum.EasingStyle.Linear), { Size = V3(0.2, 6, 6) }):Play()
sfx("ready", 0.6)
task.delay(1.2, function()
mark:Destroy()
local rot = CFrame.Angles(0, 0, math.rad(90))
local core = neon({ Shape = Enum.PartType.Cylinder, Size = V3(500, 9, 9), Color = Color3.new(1, 1, 1), Transparency = 0, CFrame = CF(pos + V3(0, 250, 0)) * rot })
local outer = neon({ Shape = Enum.PartType.Cylinder, Size = V3(500, 18, 18), Color = ACCENT, Transparency = 0.5, CFrame = CF(pos + V3(0, 250, 0)) * rot })
local flashP = neon({ Transparency = 1, Size = V3(1, 1, 1), CFrame = CF(pos + V3(0, 4, 0)) })
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 230, 190), 90, 15
l.Parent = flashP
TS:Create(l, TweenInfo.new(0.9), { Brightness = 0 }):Play()
TS:Create(core, TweenInfo.new(0.9), { Size = V3(500, 0.5, 0.5), Transparency = 1 }):Play()
TS:Create(outer, TweenInfo.new(0.9), { Size = V3(500, 1, 1), Transparency = 1 }):Play()
Debris:AddItem(core, 1) Debris:AddItem(outer, 1) Debris:AddItem(flashP, 1)
MOB.flyRing(pos + V3(0, 0.3, 0), Vector3.yAxis, 50, ACCENT, 0.7)
MOB.flyRing(pos + V3(0, 0.3, 0), Vector3.yAxis, 30, Color3.new(1, 1, 1), 0.5)
boom(pos, 18)
local h = getHum()
if h then
task.spawn(function()
local t0 = os.clock()
while os.clock() - t0 < 0.45 and h.Parent do
h.CameraOffset = V3((math.random() - 0.5) * 1.2, (math.random() - 0.5) * 1.2, 0)
task.wait()
end
if h.Parent then h.CameraOffset = Vector3.zero end
end)
end
end)
end)
addHeader(op, "CHARGE JUMP")
addLabel(op, "Hold Space (or the CHARGE button) on the ground: you crouch, energy gathers and a ring builds. Let go to rocket upward - the longer you charge, the higher you go. Normal jumping is disabled while this is on.")
local CJ = { conn = nil, charge = 0, was = false, light = nil }
local function cjStop()
CJ.conn = dc(CJ.conn)
CJ.charge, CJ.was = 0, false
MOB.show("charge", false)
if CJ.light then CJ.light:Destroy() CJ.light = nil end
local h = getHum()
if h then h.CameraOffset = Vector3.zero end
applyStats()
end
MOB.add("charge", "CHARGE")
addToggle(op, "Charge Jump (hold Space / CHARGE)", function()
cjStop()
MOB.show("charge", true)
local acc = 0
CJ.conn = RunService.Heartbeat:Connect(function(dt)
local r, h = getRoot(), getHum()
if not r or not h then return end
h.UseJumpPower = true
h.JumpPower = 0
local held = (UIS:IsKeyDown(Enum.KeyCode.Space) and not UIS:GetFocusedTextBox()) or MOB.held.charge
local ground = h.FloorMaterial ~= Enum.Material.Air
if held and ground then
CJ.charge = math.min(1, CJ.charge + dt / 1.2)
CJ.was = true
h.CameraOffset = V3(0, -1.3 * CJ.charge, 0)
if not CJ.light then
CJ.light = Instance.new("PointLight")
CJ.light.Color, CJ.light.Range = ACCENT, 20
CJ.light.Parent = r
end
CJ.light.Brightness = 1 + CJ.charge * 5
acc += dt
if acc > 0.06 then
acc = 0
local a = math.random() * math.pi * 2
local d = 5 - 3 * CJ.charge
local p0 = r.Position + V3(math.cos(a) * d, -2.4, math.sin(a) * d)
local p = neon({ Size = V3(0.35, 0.35, 0.35), Color = ACCENT:Lerp(Color3.new(1, 1, 1), CJ.charge), Transparency = 0, CFrame = CF(p0) })
TS:Create(p, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = r.Position - V3(0, 2.4, 0), Transparency = 1 }):Play()
Debris:AddItem(p, 0.5)
end
if CJ.charge >= 1 and acc == 0 then MOB.flyRing(r.Position - V3(0, 2.7, 0), Vector3.yAxis, 8, Color3.new(1, 1, 1), 0.3) end
else
if CJ.was and not held and CJ.charge > 0.12 and ground then
local c = CJ.charge
r.AssemblyLinearVelocity = V3(0, 70 + c * 200, 0)
MOB.flyRing(r.Position - V3(0, 2.7, 0), Vector3.yAxis, 14 + 26 * c, ACCENT, 0.5)
MOB.flyRing(r.Position - V3(0, 2.7, 0), Vector3.yAxis, 8 + 14 * c, Color3.new(1, 1, 1), 0.4)
sfx("boom", 1.4)
end
if not held then
CJ.charge, CJ.was = 0, false
h.CameraOffset = Vector3.zero
if CJ.light then CJ.light:Destroy() CJ.light = nil end
end
end
end)
end, cjStop)
addHeader(op, "HOVERBOARD")
addLabel(op, "A glowing neon board appears under your feet, tilts as you move and throws sparks. Speed is boosted to 60 while you ride. Your old speed comes back when you turn it off.")
local HV = { conn = nil, parts = {}, prev = nil }
local function hvStop()
HV.conn = dc(HV.conn)
for _, p in ipairs(HV.parts) do pcall(function() p:Destroy() end) end
HV.parts = {}
if HV.prev then
S.walk = HV.prev
HV.prev = nil
statsDirty = true
applyStats()
end
end
addToggle(op, "Hoverboard", function()
hvStop()
local r0 = getRoot()
if not r0 then return end
HV.prev = S.walk
S.walk = 60
statsDirty = true
applyStats()
local board = neon({ Size = V3(2.6, 0.35, 6), Color = ACCENT, Transparency = 0.05, CFrame = r0.CFrame })
local stripe = neon({ Size = V3(1.2, 0.4, 5.6), Color = Color3.new(1, 1, 1), Transparency = 0.1, CFrame = r0.CFrame })
local l = Instance.new("PointLight")
l.Color, l.Range, l.Brightness = ACCENT, 14, 2
l.Parent = board
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = V3(-1.2, 0, 3), V3(1.2, 0, 3)
a0.Parent, a1.Parent = board, board
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.6
tr.LightEmission = 1
tr.Color = ColorSequence.new(ACCENT, Color3.new(1, 1, 1))
tr.Transparency = NumberSequence.new(0.2, 1)
tr.Parent = board
HV.parts = { board, stripe }
local t, sp = 0, 0
HV.conn = RunService.Heartbeat:Connect(function(dt)
local r = getRoot()
if not r or not board.Parent then return end
t += dt
local v = r.AssemblyLinearVelocity
local hv = V3(v.X, 0, v.Z)
local lk = r.CFrame.LookVector
local flat = V3(lk.X, 0, lk.Z)
if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
local pos = r.Position - V3(0, 3.15 - math.sin(t * 3) * 0.05, 0)
local tilt = -math.clamp(v.Y * 0.008, -0.35, 0.35)
local target = CFrame.lookAt(pos, pos + flat.Unit) * CFrame.Angles(tilt, 0, math.sin(t * 2) * 0.03)
board.CFrame = board.CFrame:Lerp(target, 1 - math.exp(-18 * dt))
stripe.CFrame = board.CFrame * CF(0, 0.05, 0)
board.Color = ACCENT
l.Color = ACCENT
sp += dt
if hv.Magnitude > 8 and sp > 0.07 then
sp = 0
MOB.pixels(board.Position - flat.Unit * 2.8, Vector3.yAxis, 2, ACCENT, 7, 0.4)
end
end)
end, hvStop)
addHeader(trollP, "TEXT SPAM")
addLabel(trollP, "Sends your text in chat 5 times, one message every 0.05 seconds. Leave the box empty to use the default. Roblox's chat can rate limit or filter fast messages, so some may not show.")
local spamBox = makeBox(trollP, "Text to spam (default: HEH HEH)")
local spamBusy = false
addAction(trollP, "Text Spam (5x, 0.05s apart)", function()
if spamBusy then return end
spamBusy = true
local msg = spamBox.Text ~= "" and string.sub(spamBox.Text, 1, 200) or "HEH HEH"
task.spawn(function()
for _ = 1, 5 do
if unloaded then break end
if MOB.sendChat then pcall(MOB.sendChat, msg) end
task.wait(0.05)
end
spamBusy = false
end)
end)
end)()
;(function()
local TS = MOB.TS
local fti
pcall(function() fti = getfenv().firetouchinterest end)
addHeader(gamesP, "AUTO COLLECT COINS")
addLabel(gamesP, "Glides (or teleports) you from coin to coin and collects them for you. It stops at your coin cap, can keep away from the murderer, and resets its counter when a new round puts coins back on the map. With firetouchinterest it also forces the touch; without it, standing on the coin is enough. Turn Ghost off first. The server may still limit how many coins you can carry.")
local C = { mode = 1, speed = 70, cap = 40, avoid = 40, collected = 0, on = false, token = 0, lastN = 0 }
local coins, bad = {}, {}
local trailObjs = {}
local function isCoin(d)
if not d:IsA("BasePart") then return false end
if d.Name == "Coin_Server" then return true end
local par = d.Parent
return par ~= nil and par.Name == "CoinContainer" and d:FindFirstChildOfClass("TouchTransmitter") ~= nil
end
local coinConn
local function scan()
coins = {}
for _, d in ipairs(workspace:GetDescendants()) do
if isCoin(d) then coins[d] = true end
end
end
local function hasKnife(p)
local c, bp = p.Character, p:FindFirstChild("Backpack")
return (c and c:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife"))
end
local function murdererPos()
local list = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and hasKnife(p) then
local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if h and h.Health > 0 and r then table.insert(list, r.Position) end
end
end
return list
end
local status = addLabel(gamesP, "Collected: 0 / 40  |  Coins on map: 0")
local function setStatus(extra)
if status and status.Parent then
local n = 0
for d in pairs(coins) do if d.Parent then n += 1 end end
status.Text = "Collected: " .. C.collected .. " / " .. C.cap .. "  |  Coins on map: " .. n .. (extra and ("  |  " .. extra) or "")
end
end
local function trailOn(root)
for _, o in ipairs(trailObjs) do pcall(function() o:Destroy() end) end
trailObjs = {}
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
a0.Position, a1.Position = Vector3.new(0, 1.4, 0), Vector3.new(0, -1.4, 0)
a0.Parent, a1.Parent = root, root
local tr = Instance.new("Trail")
tr.Attachment0, tr.Attachment1 = a0, a1
tr.Lifetime = 0.5
tr.LightEmission = 1
tr.Color = ColorSequence.new(Color3.fromRGB(255, 225, 90), Color3.fromRGB(255, 150, 30))
tr.Transparency = NumberSequence.new(0.1, 1)
tr.Parent = root
trailObjs = { a0, a1, tr }
end
local function trailOff()
for _, o in ipairs(trailObjs) do pcall(function() o:Destroy() end) end
trailObjs = {}
end
local function pickCoin(root)
local mur = (C.avoid > 0) and murdererPos() or {}
local best, bd
for d in pairs(coins) do
if not d.Parent then
coins[d] = nil
elseif not (bad[d] and bad[d] > os.clock()) then
local dist = (d.Position - root.Position).Magnitude
local ok = true
for _, mp in ipairs(mur) do
if (mp - d.Position).Magnitude < C.avoid then ok = false break end
end
if ok and (not bd or dist < bd) then best, bd = d, dist end
end
end
return best
end
local function goTo(root, coin, my)
local target = coin.Position
if C.mode == 2 then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(target)
else
while C.on and my == C.token and coin.Parent do
local d = target - root.Position
local dist = d.Magnitude
if dist < 2.5 then break end
local dt = task.wait()
local step = math.min(dist, C.speed * dt)
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.lookAt(root.Position + d.Unit * step, target)
end
if root.Parent and coin.Parent then root.CFrame = CFrame.new(target) end
end
end
local function loop(my)
while C.on and my == C.token and not unloaded do
local root, hum = getRoot(), getHum()
local n = 0
for d in pairs(coins) do if d.Parent then n += 1 end end
if n > 0 and C.lastN == 0 then C.collected = 0 end
C.lastN = n
if not root or not hum or hum.Health <= 0 or ghostChar then
setStatus("waiting for your character")
task.wait(0.5)
elseif C.collected >= C.cap then
trailOff()
setStatus("bag full")
task.wait(0.6)
else
local coin = pickCoin(root)
if not coin then
trailOff()
setStatus(n > 0 and "avoiding murderer" or "no coins yet")
task.wait(0.4)
else
trailOn(root)
setStatus("collecting")
goTo(root, coin, my)
if C.on and my == C.token and root.Parent then
if fti and coin.Parent then
pcall(fti, root, coin, 0)
pcall(fti, root, coin, 1)
end
local t0 = os.clock()
while coin.Parent and os.clock() - t0 < 0.45 and C.on and my == C.token do
task.wait(0.05)
end
if coin.Parent then
bad[coin] = os.clock() + 8
else
C.collected += 1
coins[coin] = nil
local pos = root.Position - Vector3.new(0, 2.4, 0)
MOB.flyRing(pos, Vector3.yAxis, 9, Color3.fromRGB(255, 215, 60), 0.4)
sfx("click", 1.5 + math.min(C.collected, 20) * 0.03)
end
end
end
end
end
trailOff()
end
addToggle(gamesP, "Auto Collect Coins", function()
C.token += 1
local my = C.token
C.on = true
bad = {}
scan()
C.lastN = 0
if coinConn then coinConn:Disconnect() end
coinConn = workspace.DescendantAdded:Connect(function(d)
if isCoin(d) then coins[d] = true end
end)
task.spawn(loop, my)
end, function()
C.on = false
C.token += 1
if coinConn then coinConn:Disconnect() coinConn = nil end
trailOff()
setStatus("off")
end)
local modeBtn
local coinReg
local function coinModeLabel()
modeBtn.Text = "Coin Mode: " .. (C.mode == 1 and "Glide" or "Teleport") .. " (tap to change)"
modeBtn:SetAttribute("S", string.lower(modeBtn.Text))
end
modeBtn = addAction(gamesP, "Coin Mode: Glide (tap to change)", function()
C.mode = C.mode % 2 + 1
coinModeLabel()
MOB.GS.put(coinReg, C.mode)
end)
coinReg = MOB.GS.custom("a:coinMode", function(v)
if v == 1 or v == 2 then
C.mode = v
coinModeLabel()
end
end)
addStepper(gamesP, "Glide Speed", 30, 200, 10, C.speed, function(v) C.speed = v end)
addStepper(gamesP, "Coin Cap (stop at)", 5, 60, 5, C.cap, function(v) C.cap = v setStatus() end)
addStepper(gamesP, "Avoid Murderer Radius (0 = off)", 0, 100, 5, C.avoid, function(v) C.avoid = v end)
addAction(gamesP, "Reset Coin Counter", function()
C.collected = 0
bad = {}
setStatus()
end)
end)()
task.wait()
MOB.GS.key = nil -- end of the Murder Mystery 2 section
MOB.gt0 = #activeToggles + 1
;(function()
local okBF, errBF = pcall(function()
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local RS = game:GetService("ReplicatedStorage")
addGameBanner(gamesP, "BLOX FRUITS", true)
local SEA_IDS = {
[2753915549] = 1, [85211729168715] = 1,
[4442272183] = 2, [79091703265657] = 2,
[7449423635] = 3, [100117331123089] = 3,
}
local function getLevel()
local d = player:FindFirstChild("Data")
local l = d and d:FindFirstChild("Level")
return l and tonumber(l.Value) or nil
end
local function getSea()
local s = SEA_IDS[game.PlaceId]
if s then return s end
local lv = getLevel() or 1
return lv < 700 and 1 or (lv < 1500 and 2 or 3)
end
local isBF = SEA_IDS[game.PlaceId] ~= nil or (workspace:FindFirstChild("Enemies") ~= nil and player:FindFirstChild("Data") ~= nil)
addLabel(gamesP, isBF
and ("Detected: Blox Fruits, Sea " .. getSea() .. ". Quest, aura and grind tools are ready. Turn Ghost off first. The server checks damage, cooldowns and movement, so it can still reject or rubber-band some of this, and fast gliding or bring-mobs can get flagged. Use at your own risk.")
or "This does not look like Blox Fruits (no Enemies folder / Data.Level). The cooldown, aura and grind tools still run on any game with NPC mobs, but Auto Quest only works in Blox Fruits.")
local BF = {
cd = false, auto = false, rate = 0.03,
grind = false, token = 0, kills = 0,
range = 600, height = 8, speed = 220, travel = 300, retreat = 25,
wIdx = 1, skills = false, bring = false,
state = "off", target = "-",
aura = false, auraRange = 60, auraMax = 6, auraRate = 0.1, auraW = 1,
auraNet = true, auraBring = false, auraPlayers = false, auraFace = false, auraEquip = true,
quest = false, qToken = 0, questMob = nil, questPos = nil, questPhase = nil, questTravel = nil, qText = "off",
buso = false, killsPerQuest = 6, acceptKills = {},
skyOn = true, skyUntil = 300, qHave = nil, qNeed = nil, qEst = false, bossOn = true, buyEvery = 15,
}
local WEAPONS = { "Any", "Melee", "Sword", "Blox Fruit", "Gun" }
local AURA_W = { "Melee", "Sword", "Any" }
-- saved settings (stored through the menu's store, HehHehMenu_data.json)
local CFG = store.get("bfCfg", {})
if type(CFG) ~= "table" then CFG = {} end
local restoreOn = store.get("bfRestore", true)
local cfgTok = 0
local function cfgSave()
cfgTok += 1
local my = cfgTok
task.delay(0.6, function()
if my == cfgTok and isBF then store.set("bfCfg", CFG) end
end)
end
local function bfToggle(page, name, onFn, offFn, defaultOn, isSetting)
local key = "t:" .. name
local t
t = addToggle(page, name, function()
CFG[key] = true
cfgSave()
onFn()
end, function()
CFG[key] = false
cfgSave()
if offFn then offFn() end
end)
local saved
if isBF then saved = CFG[key] end -- saved Blox Fruits switches only load inside Blox Fruits
local want
if saved ~= nil then
want = saved and (isSetting or restoreOn)
else
want = defaultOn
end
if want then
task.delay(2.5, function()
if not unloaded then pcall(t.set, true) end
end)
elseif defaultOn and offFn then
task.delay(2.5, function()
if not unloaded then pcall(offFn) end
end)
end
return t
end
local function bfStepper(page, name, mn, mx, step, default, onChange)
local key = "s:" .. name
local v
if isBF then v = CFG[key] end
if type(v) ~= "number" then v = default end
v = math.clamp(v, mn, mx)
if v ~= default then pcall(onChange, v) end
return addStepper(page, name, mn, mx, step, v, function(x)
CFG[key] = x
cfgSave()
onChange(x)
end)
end
BF.wIdx = math.clamp(math.floor(tonumber(isBF and CFG.wIdx or nil) or 1), 1, #WEAPONS)
BF.auraW = math.clamp(math.floor(tonumber(isBF and CFG.auraW or nil) or 1), 1, #AURA_W)
BF.skyArea = math.clamp(math.floor(tonumber(isBF and CFG.skyArea or nil) or 2), 1, 3)
BF.countMode = math.clamp(math.floor(tonumber(isBF and CFG.countMode or nil) or 1), 1, 3)
local status, qStatus
local function setStatus(extra)
if status and status.Parent then
if extra then
status.Text = "Auto Grind: " .. extra .. "  |  Kills: " .. BF.kills
else
status.Text = "Auto Grind: " .. BF.state .. "  |  Target: " .. BF.target .. "  |  Kills: " .. BF.kills
end
end
if qStatus and qStatus.Parent then qStatus.Text = "Auto Quest: " .. BF.qText end
end
local function swing(tool)
if tool and tool.Parent == player.Character then
pcall(function() tool:Activate() end)
end
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton1(Vector2.new(0.5, 0.5))
end)
end
local function lowerHas(name, word)
return string.find(string.lower(name), word, 1, true) ~= nil
end
local function isCDName(n)
return lowerHas(n, "cooldown") or lowerHas(n, "debounce")
end
local function isBusyBool(n)
return lowerHas(n, "debounce") or lowerHas(n, "oncooldown") or lowerHas(n, "incooldown") or lowerHas(n, "iscooldown")
end
local function clearCD(inst)
for k, v in pairs(inst:GetAttributes()) do
if type(v) == "number" and isCDName(k) then
pcall(inst.SetAttribute, inst, k, 0)
elseif type(v) == "boolean" and v and isBusyBool(k) then
pcall(inst.SetAttribute, inst, k, false)
end
end
if inst:IsA("NumberValue") or inst:IsA("IntValue") then
if isCDName(inst.Name) and inst.Value ~= 0 then pcall(function() inst.Value = 0 end) end
elseif inst:IsA("BoolValue") then
if isBusyBool(inst.Name) and inst.Value then pcall(function() inst.Value = false end) end
end
end
local function clearTree(root)
clearCD(root)
for _, d in ipairs(root:GetDescendants()) do clearCD(d) end
end
local function clearCDs(tool)
if tool then clearTree(tool) end
local ch = player.Character
if ch then clearTree(ch) end
local bp = player:FindFirstChildOfClass("Backpack")
if bp then
for _, t in ipairs(bp:GetChildren()) do clearTree(t) end
end
clearCD(player)
local d = player:FindFirstChild("Data")
if d then clearTree(d) end
end
local function findWeaponOf(ch, want)
local held = ch:FindFirstChildOfClass("Tool")
local function match(t)
if not t:IsA("Tool") then return false end
if want == "Any" then return true end
return t.ToolTip == want
end
if held and match(held) then return held end
local bp = player:FindFirstChildOfClass("Backpack")
if bp then
for _, t in ipairs(bp:GetChildren()) do
if match(t) then return t end
end
end
return nil
end
local function findWeapon(ch) return findWeaponOf(ch, WEAPONS[BF.wIdx]) end
local touches, nTouch = {}, 0
local inBegan, inEnded
local function holdingInput()
return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or nTouch > 0
end
local function overGameButton(pos)
local pg = player:FindFirstChild("PlayerGui")
if not pg then return false end
local ok, objs = pcall(function() return pg:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
if not ok then return false end
for _, o in ipairs(objs) do
if o:IsA("GuiButton") and not o:IsDescendantOf(gui) then return true end
end
return false
end
local function inputOn()
if inBegan then return end
inBegan = UIS.InputBegan:Connect(function(i, gp)
if i.UserInputType ~= Enum.UserInputType.Touch then return end
if gp and not overGameButton(i.Position) then return end
if not touches[i] then
touches[i] = true
nTouch += 1
end
end)
inEnded = UIS.InputEnded:Connect(function(i)
if touches[i] then
touches[i] = nil
nTouch = math.max(0, nTouch - 1)
end
end)
end
local function inputOff()
if inBegan then inBegan:Disconnect() inBegan = nil end
if inEnded then inEnded:Disconnect() inEnded = nil end
touches, nTouch = {}, 0
end
local cdConn
local function combatStop()
if cdConn then cdConn:Disconnect() cdConn = nil end
end
local function combatRefresh()
combatStop()
if unloaded or not (BF.cd or BF.auto) then
inputOff()
return
end
inputOn()
local accS, accC = 0, 0
cdConn = RunService.Heartbeat:Connect(function(dt)
if unloaded then combatStop() return end
local ch = player.Character
local tool = ch and ch:FindFirstChildOfClass("Tool")
if BF.cd then
accC += dt
if accC >= 0.12 then
accC = 0
pcall(clearCDs, tool)
end
end
if not tool then return end
if BF.grind or BF.aura then return end -- those swing by themselves
accS += dt
local rate = BF.cd and BF.rate or 0.09
local k = math.min(3, math.floor(accS / rate))
if k > 0 then
accS = accS - k * rate
if accS > rate * 3 then accS = 0 end
if BF.auto or holdingInput() then
if BF.cd then pcall(clearCDs, tool) end
for _ = 1, k do swing(tool) end
end
end
end)
end
addHeader(gamesP, "NO COOLDOWN COMBAT / SWORD")
addLabel(gamesP, "While ON, hold the attack button (mouse or on-screen button) with a melee or sword equipped and it swings as fast as Swing Rate allows. Every cooldown / debounce value the client keeps (on your tools, backpack, character, player and Data folder) is reset about 8 times a second and again before each swing. Auto Swing keeps swinging without holding anything. Fruit and skill cooldowns the SERVER tracks can't be removed from here.")
bfToggle(gamesP, "No Cooldown Combat / Sword", function()
BF.cd = true
combatRefresh()
end, function()
BF.cd = false
combatRefresh()
end)
bfToggle(gamesP, "Auto Swing (no holding needed)", function()
BF.auto = true
combatRefresh()
end, function()
BF.auto = false
combatRefresh()
end)
bfStepper(gamesP, "Swing Rate (ms, lower = faster)", 10, 250, 10, 30, function(v) BF.rate = v / 1000 end)
local function simPrep()
pcall(function() if setsimulationradius then setsimulationradius(1e9, 1e9) end end)
pcall(function()
if sethiddenproperty then
sethiddenproperty(player, "SimulationRadius", 1e9)
sethiddenproperty(player, "MaximumSimulationRadius", 1e9)
end
end)
end
local function listEnemies(pos, range)
local out = {}
local folder = workspace:FindFirstChild("Enemies")
if folder then
for _, m in ipairs(folder:GetChildren()) do
if m:IsA("Model") then table.insert(out, m) end
end
elseif pos then
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { player.Character }
local seen = {}
for _, p in ipairs(workspace:GetPartBoundsInRadius(pos, math.min(range or BF.range, 2000), ovp)) do
local m = p.Parent
if m and m:IsA("Model") and not seen[m] then
seen[m] = true
if m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
table.insert(out, m)
end
end
end
end
return out
end
local function baseName(n)
n = string.lower(n)
n = string.gsub(n, "%s*%b[]", "")
n = string.gsub(n, "%s*%d+$", "")
return n
end
local function mobMatches(n, mob)
local b = baseName(n)
if type(mob) == "table" then
for _, x in ipairs(mob) do
if b == string.lower(x) then return true end
end
return false
end
return b == string.lower(mob)
end
local function mobLabel(mob)
if type(mob) == "table" then return mob.label or "sky mobs" end
return tostring(mob)
end
local netAtk, netHit
local function netFind()
if netAtk and netAtk.Parent and netHit and netHit.Parent then return true end
local m = RS:FindFirstChild("Modules")
local net = m and m:FindFirstChild("Net")
if net then
netAtk = net:FindFirstChild("RE/RegisterAttack")
netHit = net:FindFirstChild("RE/RegisterHit")
end
return netAtk ~= nil and netHit ~= nil
end
local function auraTargets(root)
local out = {}
local pos = root.Position
local function consider(m)
local h = m:FindFirstChildOfClass("Humanoid")
local r = m:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 then
local d = (r.Position - pos).Magnitude
if d <= BF.auraRange then table.insert(out, { m = m, r = r, h = h, d = d }) end
end
end
for _, m in ipairs(listEnemies(pos, BF.auraRange)) do consider(m) end
if BF.auraPlayers then
for _, p in ipairs(Players:GetPlayers()) do
if p ~= player and p.Character then consider(p.Character) end
end
end
table.sort(out, function(a, b) return a.d < b.d end)
return out
end
local function netFire(list)
if #list == 0 or not netFind() then return end
local hits = {}
for _, t in ipairs(list) do
table.insert(hits, { t.m, t.m:FindFirstChild("Head") or t.r })
end
pcall(function() netAtk:FireServer(0) end)
pcall(function() netHit:FireServer(hits[1][2], hits) end)
end
local auraConn
local function auraStop()
BF.aura = false
if auraConn then auraConn:Disconnect() auraConn = nil end
end
local function auraStart()
auraStop()
BF.aura = true
combatRefresh()
simPrep()
local acc, equipT, bringT = 0, 0, 0
auraConn = RunService.Heartbeat:Connect(function(dt)
if unloaded then auraStop() return end
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if not hum or not root or hum.Health <= 0 or ghostChar then return end
acc += dt
if acc < BF.auraRate then return end
acc = 0
local tool = ch:FindFirstChildOfClass("Tool")
if BF.auraEquip then
equipT += BF.auraRate
if equipT >= 0.6 then
equipT = 0
local want = AURA_W[BF.auraW]
if not (tool and (want == "Any" or tool.ToolTip == want)) then
local w = findWeaponOf(ch, want)
if w and w.Parent ~= ch then
pcall(function() hum:EquipTool(w) end)
end
end
end
end
local targets = auraTargets(root)
if #targets == 0 then return end
for i = #targets, BF.auraMax + 1, -1 do table.remove(targets, i) end
if BF.auraBring then
bringT += BF.auraRate
if bringT >= 0.25 then
bringT = 0
simPrep()
local spot = (root.CFrame * CFrame.new(0, 0, -7)).Position
for _, t in ipairs(targets) do
pcall(function()
t.r.CFrame = CFrame.new(spot)
t.r.AssemblyLinearVelocity = Vector3.zero
end)
end
end
end
if BF.auraFace then
local p = targets[1].r.Position
local flat = Vector3.new(p.X - root.Position.X, 0, p.Z - root.Position.Z)
if flat.Magnitude > 0.5 then
root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
end
end
if BF.cd then pcall(clearCDs, tool) end
if tool then swing(tool) end
if BF.auraNet then netFire(targets) end
if tool and firetouchinterest and not workspace:FindFirstChild("Enemies") then
local handle = tool:FindFirstChild("Handle")
if handle then
for _, t in ipairs(targets) do
pcall(function()
firetouchinterest(handle, t.r, 0)
firetouchinterest(handle, t.r, 1)
end)
end
end
end
end)
end
addHeader(gamesP, "DAMAGE AURA (COMBAT / SWORD)")
addLabel(gamesP, "Hits every mob inside Aura Range without aiming: it equips your Melee or Sword, swings, and in Blox Fruits also sends the game's own attack / hit remotes for all targets at once (up to Max Targets). Works together with No Cooldown. Pull Targets drags the group in front of you. Hit Players is OFF by default. The remote format is a best guess for the current update and may need changing after a game update.")
bfToggle(gamesP, "Damage Aura", function() auraStart() end, function() auraStop() combatRefresh() end)
local awBtn
awBtn = addAction(gamesP, "Aura Weapon: " .. AURA_W[BF.auraW] .. " (tap to change)", function()
BF.auraW = BF.auraW % #AURA_W + 1
CFG.auraW = BF.auraW
cfgSave()
awBtn.Text = "Aura Weapon: " .. AURA_W[BF.auraW] .. " (tap to change)"
awBtn:SetAttribute("S", string.lower(awBtn.Text))
end)
bfStepper(gamesP, "Aura Range (studs)", 10, 400, 10, BF.auraRange, function(v) BF.auraRange = v end)
bfStepper(gamesP, "Aura Max Targets", 1, 20, 1, BF.auraMax, function(v) BF.auraMax = v end)
bfStepper(gamesP, "Aura Speed (ms per hit, lower = faster)", 20, 500, 10, 100, function(v) BF.auraRate = v / 1000 end)
bfToggle(gamesP, "Aura: Use game remotes (Blox Fruits)", function() BF.auraNet = true end, function() BF.auraNet = false end)
bfToggle(gamesP, "Aura: Pull targets in front of me", function() BF.auraBring = true end, function() BF.auraBring = false end)
bfToggle(gamesP, "Aura: Face nearest target", function() BF.auraFace = true end, function() BF.auraFace = false end)
bfToggle(gamesP, "Aura: Hit other players too", function() BF.auraPlayers = true end, function() BF.auraPlayers = false end)
local UG -- forward declaration: the grind engine below reads UG, the table is filled in by the Ultra section later
local gConn, gStep
local questT
local bad = {}
local function grindStop()
BF.grind = false
BF.token += 1
if gConn then gConn:Disconnect() gConn = nil end
if gStep then gStep:Disconnect() gStep = nil end
BF.questPhase = nil
setStatus("off")
end
local function grindStart()
grindStop()
BF.grind = true
bad = {}
combatRefresh()
local my = BF.token
local tgt, tHum, tRoot, lastHP, lastChange, safePos
local equipT, skillT, statT, swingA, bringT, prepT = 0, 0, 0, 0, 0, 0
local skillIdx = 0
local fastA, snapAt = 0, 0
local retreating = false
local cache, cacheT = {}, 1
local brought = setmetatable({}, { __mode = "k" }) -- mobs already pulled this spawn
local KEYS = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }
gStep = RunService.Stepped:Connect(function()
if my ~= BF.token or unloaded then return end
local ch = player.Character
if not ch then return end
for _, p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = false end
end
end)
gConn = RunService.Heartbeat:Connect(function(dt)
if unloaded then grindStop() return end
if my ~= BF.token then return end
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if not hum or not root or hum.Health <= 0 then
BF.state, BF.target = "waiting for respawn", "-"
tgt = nil
return
end
if ghostChar then
BF.state = "turn Ghost off first"
return
end
if UG.errand then -- Ultra shop trip: no fighting, just fly to the seller
local goal = UG.errand.pos + Vector3.new(0, 3, 0)
local cur = root.Position
local dv = goal - cur
local stp = BF.travel * dt
local np = (dv.Magnitude <= math.max(stp, 1.5)) and goal or (cur + dv.Unit * stp)
root.CFrame = CFrame.new(np) * root.CFrame.Rotation
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
BF.state, BF.target = "shopping: " .. UG.errand.label, "-"
tgt = nil
return
end
local questMode = BF.quest and BF.questMob ~= nil
local travelNPC = questMode and BF.questPhase == "npc" and BF.questTravel ~= nil
local hpPct = hum.Health / math.max(1, hum.MaxHealth) * 100
if BF.retreat > 0 then
if hpPct < BF.retreat then
retreating = true
elseif hpPct >= math.min(100, BF.retreat + 35) then
retreating = false
end
else
retreating = false
end
equipT += dt
if equipT >= 0.6 then
equipT = 0
local w = findWeapon(ch)
if w and w.Parent ~= ch then pcall(function() hum:EquipTool(w) end) end
end
cacheT += dt
if cacheT >= 0.25 or (#cache == 0 and cacheT >= 0.1) then
cacheT = 0
cache = listEnemies(root.Position, BF.range)
end
if tgt then
if not tgt.Parent or not tRoot.Parent or tHum.Health <= 0 then
if tHum.Health <= 0 then BF.kills += 1 end
tgt = nil
elseif os.clock() - lastChange > 10 then
bad[tgt] = os.clock() + 30
tgt = nil
elseif questMode and not mobMatches(tgt.Name, BF.questMob) then
tgt = nil
end
end
if not tgt and not travelNPC then
local best, bd = nil, questMode and math.huge or BF.range
local now = os.clock()
for _, m in ipairs(cache) do
local h = m:FindFirstChildOfClass("Humanoid")
local r = m:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 and not (bad[m] and bad[m] > now)
and (not questMode or mobMatches(m.Name, BF.questMob)) then
local d = (r.Position - root.Position).Magnitude
if d < bd then best, bd = m, d end
end
end
if best then
tgt = best
tHum = best:FindFirstChildOfClass("Humanoid")
tRoot = best:FindFirstChild("HumanoidRootPart")
lastHP, lastChange = tHum.Health, os.clock()
end
end
if tgt then
BF.target = tgt.Name
if tHum.Health < lastHP - 0.01 then
lastHP, lastChange = tHum.Health, os.clock()
elseif tHum.Health > lastHP then
lastHP = tHum.Health
end
else
BF.target = "-"
end
local desired, faceAt
if retreating then
if not safePos then safePos = root.Position + Vector3.new(0, 220, 0) end
desired = safePos
BF.state = "retreating (low HP)"
elseif travelNPC then
safePos = nil
desired = BF.questTravel + Vector3.new(0, 3, 0)
BF.state = "going to quest giver"
elseif tgt then
safePos = nil
desired = tRoot.Position + Vector3.new(0, BF.height, 0)
faceAt = tRoot.Position
BF.state = "attacking"
elseif questMode and BF.questPos then
safePos = nil
desired = BF.questPos + Vector3.new(0, BF.height, 0)
BF.state = "heading to " .. mobLabel(BF.questMob) .. " spawn"
elseif UG.on and questMode and BF.areaHint then
safePos = nil
desired = BF.areaHint + Vector3.new(0, BF.height, 0)
BF.state = "flying to the quest area (mobs not loaded yet)"
else
safePos = nil
BF.state = questMode and ("waiting for " .. mobLabel(BF.questMob) .. " to spawn") or "searching for mobs"
end
if desired then
local cur = root.Position
local d = desired - cur
local snapped = false
if UG.on and UG.tp and not retreating and d.Magnitude > 150 and os.clock() - snapAt > 1.5 then
snapAt = os.clock() -- v30: Ultra + teleport: jump to the quest giver / mobs instead of gliding (falls back to gliding if the server pulls you back)
snapped = true
end
local spd = (d.Magnitude > 120) and BF.travel or BF.speed
local step = spd * dt
local np = (snapped or d.Magnitude <= math.max(step, 1.5)) and desired or (cur + d.Unit * step)
local rot = root.CFrame.Rotation
if faceAt then
local flat = Vector3.new(faceAt.X - np.X, 0, faceAt.Z - np.Z)
if flat.Magnitude > 0.05 then rot = CFrame.lookAt(np, np + flat).Rotation end
end
root.CFrame = CFrame.new(np) * rot
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
if tgt and not retreating and not travelNPC then
local tool = ch:FindFirstChildOfClass("Tool")
local dist = (root.Position - tRoot.Position).Magnitude
if tool and dist <= BF.height + 16 then
swingA += dt
local rate = BF.cd and BF.rate or 0.09
local k = math.min(3, math.floor(swingA / rate))
if k > 0 then
swingA = swingA - k * rate
if swingA > rate * 3 then swingA = 0 end
for _ = 1, k do swing(tool) end
end
if BF.fast then -- group hit runs on its own faster timer (v30), not tied to the swing rate
fastA += dt
local frate = BF.fastRate or 0.06
if fastA >= frate then
fastA = (fastA > frate * 3) and 0 or (fastA - frate)
local grp = {}
for _, m in ipairs(cache) do
local r = m:FindFirstChild("HumanoidRootPart")
local h = m:FindFirstChildOfClass("Humanoid")
if r and h and h.Health > 0 and (r.Position - root.Position).Magnitude <= 65
and (not questMode or mobMatches(m.Name, BF.questMob)) then
table.insert(grp, { m = m, r = r })
if #grp >= 12 then break end
end
end
netFire(grp)
end
end
if BF.skills and VIM then
skillT += dt
if skillT >= 1.2 then
skillT = 0
skillIdx = skillIdx % #KEYS + 1
local key = KEYS[skillIdx]
task.spawn(function()
pcall(function()
VIM:SendKeyEvent(true, key, false, game)
task.wait(0.05)
VIM:SendKeyEvent(false, key, false, game)
end)
end)
end
end
end
end
if BF.bring and tgt and not retreating and not travelNPC then
bringT += dt
prepT += dt
if prepT >= 1 then
prepT = 0
simPrep()
end
if bringT >= 0.15 then
bringT = 0
-- forget mobs that died, so a respawned one gets pulled again (once)
local aliveBrought = 0
for _, m in ipairs(cache) do
local h = m:FindFirstChildOfClass("Humanoid")
if h and h.Health <= 0 then
brought[m] = nil
elseif h and brought[m] then
aliveBrought += 1
end
end
-- only pull once we are standing over the fight (never drag mobs across the map)
local spot
if (root.Position - tRoot.Position).Magnitude <= BF.height + 40 then
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local ef = workspace:FindFirstChild("Enemies")
rp.FilterDescendantsInstances = ef and { ch, ef } or { ch }
local hit = workspace:Raycast(root.Position, Vector3.new(0, -800, 0), rp)
spot = hit and hit.Position
end
if spot then
-- how many we may pull: what the quest still needs (read from the quest window)
local cap = 10
if questMode and BF.qNeed and BF.qHave then
cap = math.max(1, BF.qNeed - BF.qHave)
end
local allowed = cap - aliveBrought
local ref = tRoot.Position
local n = 0
for _, m in ipairs(cache) do
if allowed <= 0 then break end
local r = m:FindFirstChild("HumanoidRootPart")
local h = m:FindFirstChildOfClass("Humanoid")
if r and h and h.Health > 0 and not brought[m]
and (not questMode or mobMatches(m.Name, BF.questMob))
and (r.Position - ref).Magnitude < 250 then
n += 1
allowed -= 1
local ang = n * 2.4
local off = n > 1 and Vector3.new(math.cos(ang) * 3, 0, math.sin(ang) * 3) or Vector3.zero
local lift = h.HipHeight + r.Size.Y / 2 + 0.3
brought[m] = true
pcall(function()
r.CFrame = CFrame.new(spot + off + Vector3.new(0, lift, 0))
r.AssemblyLinearVelocity = Vector3.zero
r.AssemblyAngularVelocity = Vector3.zero
end)
end
end
end
end
end
statT += dt
if statT >= 0.3 then
statT = 0
setStatus()
end
end)
end
addHeader(gamesP, "AUTO GRIND")
addLabel(gamesP, "Finds the nearest living mob (Blox Fruits keeps them in workspace.Enemies; in other games it uses loose NPCs near you), equips your weapon, glides above it, faces it and attacks until it dies, then moves on. Mobs that stop taking damage for 10 seconds are skipped. If your health drops under the retreat limit you float up and stop fighting until it recovers. For quests use Auto Quest below, which runs this same engine only on your quest mob.")
status = addLabel(gamesP, "Auto Grind: off  |  Kills: 0")
BF.grindTog = bfToggle(gamesP, "Auto Grind (farm nearby mobs)", function()
if BF.raidTog and BF.raidTog.on then BF.raidTog.set(false) end
if questT and questT.on then questT.set(false) end
BF.quest = false
BF.qToken += 1
BF.questMob, BF.questPos, BF.questPhase = nil, nil, nil
grindStart()
end, function()
grindStop()
end)
local wBtn
wBtn = addAction(gamesP, "Grind Weapon: " .. WEAPONS[BF.wIdx] .. " (tap to change)", function()
BF.wIdx = BF.wIdx % #WEAPONS + 1
CFG.wIdx = BF.wIdx
cfgSave()
wBtn.Text = "Grind Weapon: " .. WEAPONS[BF.wIdx] .. " (tap to change)"
wBtn:SetAttribute("S", string.lower(wBtn.Text))
end)
bfStepper(gamesP, "Mob Search Range", 100, 3000, 100, BF.range, function(v) BF.range = v end)
bfStepper(gamesP, "Stand Height Above Mob", 0, 30, 1, BF.height, function(v) BF.height = v end)
bfStepper(gamesP, "Grind Glide Speed (near mobs)", 40, 400, 10, BF.speed, function(v) BF.speed = v end)
bfStepper(gamesP, "Travel Speed (long trips)", 60, 500, 20, BF.travel, function(v) BF.travel = v end)
bfStepper(gamesP, "Retreat Below HP % (0 = never)", 0, 60, 5, BF.retreat, function(v) BF.retreat = v end)
bfToggle(gamesP, "Auto Skills (taps Z X C V while fighting)", function()
BF.skills = true
if not VIM and MOB.toast then MOB.toast("Skills need an executor with VirtualInputManager access", Color3.fromRGB(255, 200, 120)) end
end, function()
BF.skills = false
end)
MOB.keepOn = MOB.keepOn or {}
do
local tb = bfToggle(gamesP, "Bring Mobs (once per spawn, set on the ground)", function()
BF.bring = true
end, function()
BF.bring = false
end, true, true)
table.insert(MOB.keepOn, tb)
local tf = bfToggle(gamesP, "Fast Attack in Grind (hit the whole group with the game's remotes)", function()
BF.fast = true
end, function()
BF.fast = false
end, true, true)
table.insert(MOB.keepOn, tf)
end
addAction(gamesP, "Reset Kill Counter", function()
BF.kills = 0
setStatus()
end)
local QUESTS = {
[1] = {
{ 1, "BanditQuest1", 1, "Bandit" }, { 10, "JungleQuest", 1, "Monkey" }, { 15, "JungleQuest", 2, "Gorilla" },
{ 30, "BuggyQuest1", 1, "Pirate" }, { 40, "BuggyQuest1", 2, "Brute" }, { 60, "DesertQuest", 1, "Desert Bandit" },
{ 75, "DesertQuest", 2, "Desert Officer" }, { 90, "SnowQuest", 1, "Snow Bandit" }, { 100, "SnowQuest", 2, "Snowman" },
{ 120, "MarineQuest2", 1, "Chief Petty Officer" }, { 150, "SkyQuest", 1, "Sky Bandit" }, { 175, "SkyQuest", 2, "Dark Master" },
{ 190, "PrisonerQuest", 1, "Prisoner" }, { 210, "PrisonerQuest", 2, "Dangerous Prisoner" },
{ 250, "ColosseumQuest", 1, "Toga Warrior" }, { 275, "ColosseumQuest", 2, "Gladiator" },
{ 300, "MagmaQuest", 1, "Military Soldier" }, { 325, "MagmaQuest", 2, "Military Spy" },
{ 375, "FishmanQuest", 1, "Fishman Warrior" }, { 400, "FishmanQuest", 2, "Fishman Commando" },
{ 450, "SkyExp1Quest", 1, "God's Guard" }, { 475, "SkyExp1Quest", 2, "Shanda" },
{ 525, "SkyExp2Quest", 1, "Royal Squad" }, { 550, "SkyExp2Quest", 2, "Royal Soldier" },
{ 625, "FountainQuest", 1, "Galley Pirate" }, { 650, "FountainQuest", 2, "Galley Captain" },
},
[2] = {
{ 700, "Area1Quest", 1, "Raider" }, { 725, "Area1Quest", 2, "Mercenary" }, { 775, "Area2Quest", 1, "Swan Pirate" },
{ 800, "Area2Quest", 2, "Factory Staff" }, { 875, "MarineQuest3", 1, "Marine Lieutenant" }, { 900, "MarineQuest3", 2, "Marine Captain" },
{ 950, "ZombieQuest", 1, "Zombie" }, { 975, "ZombieQuest", 2, "Vampire" },
{ 1000, "SnowMountainQuest", 1, "Snow Trooper" }, { 1050, "SnowMountainQuest", 2, "Winter Warrior" },
{ 1100, "IceSideQuest", 1, "Lab Subordinate" }, { 1125, "IceSideQuest", 2, "Horned Warrior" },
{ 1175, "FireSideQuest", 1, "Magma Ninja" }, { 1200, "FireSideQuest", 2, "Lava Pirate" },
{ 1250, "ShipQuest1", 1, "Ship Deckhand" }, { 1275, "ShipQuest1", 2, "Ship Engineer" },
{ 1300, "ShipQuest2", 1, "Ship Steward" }, { 1325, "ShipQuest2", 2, "Ship Officer" },
{ 1350, "FrostQuest", 1, "Arctic Warrior" }, { 1375, "FrostQuest", 2, "Snow Lurker" },
{ 1425, "ForgottenQuest", 1, "Sea Soldier" }, { 1450, "ForgottenQuest", 2, "Water Fighter" },
},
[3] = {
{ 1500, "PiratePortQuest", 1, "Pirate Millionaire" }, { 1525, "PiratePortQuest", 2, "Pistol Billionaire" },
{ 1575, "AmazonQuest", 1, "Dragon Crew Warrior" }, { 1600, "AmazonQuest", 2, "Dragon Crew Archer" },
{ 1625, "AmazonQuest2", 1, "Female Islander" }, { 1650, "AmazonQuest2", 2, "Giant Islander" },
{ 1700, "MarineTreeIsland", 1, "Marine Commodore" }, { 1725, "MarineTreeIsland", 2, "Marine Rear Admiral" },
{ 1775, "DeepForestIsland3", 1, "Fishman Raider" }, { 1800, "DeepForestIsland3", 2, "Fishman Captain" },
{ 1825, "DeepForestIsland", 1, "Forest Pirate" }, { 1850, "DeepForestIsland", 2, "Mythological Pirate" },
{ 1900, "DeepForestIsland2", 1, "Jungle Pirate" }, { 1925, "DeepForestIsland2", 2, "Musketeer Pirate" },
{ 1975, "HauntedQuest1", 1, "Reborn Skeleton" }, { 2000, "HauntedQuest1", 2, "Living Zombie" },
{ 2025, "HauntedQuest2", 1, "Demonic Soul" }, { 2050, "HauntedQuest2", 2, "Posessed Mummy" },
{ 2075, "NutsIslandQuest", 1, "Peanut Scout" }, { 2100, "NutsIslandQuest", 2, "Peanut President" },
{ 2125, "IceCreamIslandQuest", 1, "Ice Cream Chef" }, { 2150, "IceCreamIslandQuest", 2, "Ice Cream Commander" },
{ 2200, "CakeQuest1", 1, "Cookie Crafter" }, { 2225, "CakeQuest1", 2, "Cake Guard" },
{ 2250, "CakeQuest2", 1, "Baking Staff" }, { 2275, "CakeQuest2", 2, "Head Baker" },
{ 2300, "ChocQuest1", 1, "Cocoa Warrior" }, { 2325, "ChocQuest1", 2, "Chocolate Bar Battler" },
{ 2350, "ChocQuest2", 1, "Sweet Thief" }, { 2375, "ChocQuest2", 2, "Candy Rebel" },
{ 2400, "CandyQuest1", 1, "Candy Pirate" }, { 2425, "CandyQuest1", 2, "Snow Demon" },
{ 2450, "TikiQuest1", 1, "Isle Outlaw" }, { 2475, "TikiQuest1", 2, "Island Boy" },
{ 2500, "TikiQuest2", 1, "Sun-kissed Warrior" }, { 2525, "TikiQuest2", 2, "Isle Champion" },
{ 2550, "TikiQuest3", 1, "Serpent Hunter" }, { 2575, "TikiQuest3", 2, "Skull Slayer" },
},
}
local QUEST_NPC = {
BanditQuest1 = Vector3.new(1059.4, 15.4, 1550.4), JungleQuest = Vector3.new(-1598.1, 35.6, 153.4),
BuggyQuest1 = Vector3.new(-1141.1, 4.1, 3831.5), DesertQuest = Vector3.new(896.5, 6.4, 4390.1),
SnowQuest = Vector3.new(1386.8, 87.3, -1298.4), MarineQuest2 = Vector3.new(-5035.1, 28.7, 4325.3),
SkyQuest = Vector3.new(-4842.1, 717.7, -2623.0), PrisonerQuest = Vector3.new(5308.9, 1.7, 475.1),
ColosseumQuest = Vector3.new(-1576.1, 7.4, -2983.3), MagmaQuest = Vector3.new(-5316.6, 12.2, 8517.0),
FishmanQuest = Vector3.new(61122.7, 18.5, 1568.2), SkyExp1Quest = Vector3.new(-4721.9, 843.9, -1950.0),
FountainQuest = Vector3.new(5259.8, 37.4, 4050.0), SkyExp2Quest = Vector3.new(-7894.6, 5547.1, -380.3),
Area1Quest = Vector3.new(-427.7, 73.0, 1835.9), Area2Quest = Vector3.new(638.4, 71.8, 918.3),
MarineQuest3 = Vector3.new(-2440.8, 71.7, -3216.1), ZombieQuest = Vector3.new(-5492.8, 48.5, -793.7),
SnowMountainQuest = Vector3.new(609.9, 400.1, -5372.3), IceSideQuest = Vector3.new(-6064.1, 15.2, -4903.0),
FireSideQuest = Vector3.new(-5429.0, 16.0, -5298.0), ForgottenQuest = Vector3.new(-3054.4, 235.5, -10142.8),
}
local function pickQuest(lv)
local list = QUESTS[getSea()]
local best = list[1]
for _, q in ipairs(list) do
if lv >= q[1] then best = q end
end
return { name = best[2], idx = best[3], mob = best[4], lo = best[1] }
end
local function commF()
local r = RS:FindFirstChild("Remotes")
return r and r:FindFirstChild("CommF_")
end
local function invoke(...)
local rf = commF()
if not rf then return false end
local args = { ... }
local ok, res = pcall(function() return rf:InvokeServer(table.unpack(args)) end)
return ok, res
end
local function stripRich(s)
return (string.gsub(s or "", "<[^>]+>", ""))
end
local function questTexts()
local out = {}
local pg = player:FindFirstChild("PlayerGui")
local main = pg and pg:FindFirstChild("Main")
local qf = main and main:FindFirstChild("Quest")
if qf then
for _, d in ipairs(qf:GetDescendants()) do
if d:IsA("TextLabel") or d:IsA("TextButton") then
local t = stripRich(d.Text)
if t ~= "" then table.insert(out, t) end
end
end
end
return out
end
local function questState()
local pg = player:FindFirstChild("PlayerGui")
local main = pg and pg:FindFirstChild("Main")
local qf = main and main:FindFirstChild("Quest")
if not qf then return nil end
local title
pcall(function() title = stripRich(qf.Container.QuestTitle.Title.Text) end)
if not title or title == "" then
title = nil
for _, t in ipairs(questTexts()) do
if lowerHas(t, "defeat") then title = t break end
end
end
return qf.Visible, title
end
local function titleHasMob(title, mob)
if not title then return true end -- can't tell, trust the window
local m = string.lower(mob)
m = string.sub(m, 1, math.max(3, #m - 1)) -- "Zombie" matches "Zombies"
return string.find(string.lower(title), m, 1, true) ~= nil
end
local function findMobPos(mob, from)
local best, bd = nil, math.huge
local function try(pos)
local d = (pos - from).Magnitude
if d < bd then best, bd = pos, d end
end
local ef = workspace:FindFirstChild("Enemies")
if ef then
for _, m in ipairs(ef:GetChildren()) do
if mobMatches(m.Name, mob) then
local r = m:FindFirstChild("HumanoidRootPart")
if r then try(r.Position) end
end
end
end
if best then return best end
local wo = workspace:FindFirstChild("_WorldOrigin")
local sp = wo and wo:FindFirstChild("EnemySpawns")
if sp then
for _, p in ipairs(sp:GetChildren()) do
if mobMatches(p.Name, mob) then
if p:IsA("BasePart") then try(p.Position)
elseif p:IsA("Model") then try(p:GetPivot().Position) end
end
end
end
return best
end
local function questStop()
BF.quest = false
BF.qToken += 1
BF.questMob, BF.questPos, BF.questPhase, BF.questTravel = nil, nil, nil, nil
BF.qHave, BF.qNeed = nil, nil
BF.qText = "off"
setStatus()
end
BF.npcSaved = {}
BF.curQuest = nil
local function questProgress()
local pg = player:FindFirstChild("PlayerGui")
local main = pg and pg:FindFirstChild("Main")
local qf = main and main:FindFirstChild("Quest")
if not qf then return nil end
for _, t in ipairs(questTexts()) do
local x, y = string.match(t, "(%d+)%s*/%s*(%d+)")
if x then return tonumber(x), tonumber(y) end
end
return nil
end
local function questFinished(title)
if title then
local x, y = string.match(title, "%((%d+)%s*/%s*(%d+)%)")
if x and tonumber(x) >= tonumber(y) then return true end
end
local px, py = questProgress()
return px ~= nil and px >= py
end
local function questCounts(title)
local x, y
if title then x, y = string.match(title, "(%d+)%s*/%s*(%d+)") end
if not x then x, y = questProgress() end
if x then return tonumber(x), tonumber(y), false end
-- no x/y anywhere: read the "Defeat N ..." number from the quest text
local n = title and string.match(title, "[Dd]efeat%s+(%d+)")
if not n then
for _, t in ipairs(questTexts()) do
n = string.match(t, "[Dd]efeat%s+(%d+)")
if n then break end
end
end
if n then return nil, tonumber(n), true end
return nil, nil, true
end
-- How many of each mob a quest wants, keyed by lowercase mob name (boss quests = 1).
-- Checked against the Blox Fruits wiki and the Pro Game Guides island list (Dec 2026): Sea 1 and Sea 2 counts vary
-- (5 to 10), every regular Sea 3 quest is 8. The game's quest window is still read first; this table is the backup.
local QUEST_KILLS = {
-- Sea 1
["trainee"] = 5, ["bandit"] = 5, ["monkey"] = 6, ["gorilla"] = 8, ["gorilla king"] = 1, ["pirate"] = 8,
["brute"] = 8, ["chef"] = 1, ["bobby"] = 1, ["desert bandit"] = 10, ["desert officer"] = 6,
["snow bandit"] = 7, ["snowman"] = 10, ["yeti"] = 1, ["chief petty officer"] = 8, ["vice admiral"] = 1,
["sky bandit"] = 7, ["dark master"] = 8, ["prisoner"] = 8, ["dangerous prisoner"] = 8, ["warden"] = 1,
["chief warden"] = 1, ["swan"] = 1, ["toga warrior"] = 7, ["gladiator"] = 8, ["military soldier"] = 9,
["military spy"] = 8, ["magma admiral"] = 1, ["fishman warrior"] = 8, ["fishman commando"] = 7,
["fishman lord"] = 1, ["god's guard"] = 7, ["shanda"] = 9, ["wysper"] = 1, ["royal squad"] = 8,
["royal soldier"] = 8, ["thunder god"] = 1, ["galley pirate"] = 8, ["galley captain"] = 9, ["cyborg"] = 1,
-- Sea 2
["raider"] = 8, ["mercenary"] = 8, ["diamond"] = 1, ["swan pirate"] = 8, ["factory staff"] = 8,
["jeremy"] = 1, ["marine lieutenant"] = 8, ["marine captain"] = 9, ["fajita"] = 1, ["zombie"] = 8,
["vampire"] = 8, ["snow trooper"] = 8, ["winter warrior"] = 9, ["lab subordinate"] = 8,
["horned warrior"] = 9, ["smoke admiral"] = 1, ["magma ninja"] = 8, ["lava pirate"] = 9,
["ship deckhand"] = 8, ["ship engineer"] = 8, ["ship steward"] = 8, ["ship officer"] = 8,
["arctic warrior"] = 8, ["snow lurker"] = 8, ["awakened ice admiral"] = 1, ["sea soldier"] = 8,
["water fighter"] = 8, ["tide keeper"] = 1,
-- Sea 3
["pirate millionaire"] = 8, ["pistol billionaire"] = 8, ["stone"] = 1, ["dragon crew warrior"] = 8,
["dragon crew archer"] = 8, ["female islander"] = 8, ["giant islander"] = 8, ["island empress"] = 1,
["marine commodore"] = 8, ["marine rear admiral"] = 8, ["kilo admiral"] = 1, ["fishman raider"] = 8,
["fishman captain"] = 8, ["forest pirate"] = 8, ["mythological pirate"] = 8, ["captain elephant"] = 1,
["jungle pirate"] = 8, ["musketeer pirate"] = 8, ["beautiful pirate"] = 1, ["reborn skeleton"] = 8,
["living zombie"] = 8, ["demonic soul"] = 8, ["posessed mummy"] = 8, ["longma"] = 1, ["peanut scout"] = 8,
["peanut president"] = 8, ["ice cream chef"] = 8, ["ice cream commander"] = 8, ["cookie crafter"] = 8,
["cake guard"] = 8, ["baking staff"] = 8, ["head baker"] = 8, ["cake queen"] = 1, ["cocoa warrior"] = 8,
["chocolate bar battler"] = 8, ["sweet thief"] = 8, ["candy rebel"] = 8, ["candy pirate"] = 8,
["snow demon"] = 8, ["isle outlaw"] = 8, ["island boy"] = 8, ["sun-kissed warrior"] = 8,
["isle champion"] = 8, ["serpent hunter"] = 8, ["skull slayer"] = 8, ["reef bandit"] = 8,
["coral pirate"] = 8, ["sea chanter"] = 8, ["ocean prophet"] = 8,
}
-- EXP the quest itself pays (wiki / bloxodes, Dec 2026), keyed by mob name. A kill drops only about 1% of this, so the quest
-- reward is what Ultra Fast Grind ranks on. Treat the numbers as the wiki's: the game can change them in an update.
local QUEST_EXP = {
["trainee"] = 300, ["bandit"] = 300, ["monkey"] = 2300, ["gorilla"] = 4500, ["pirate"] = 13000,
["brute"] = 22000, ["desert bandit"] = 45000, ["desert officer"] = 65000, ["snow bandit"] = 90000,
["snowman"] = 150000, ["chief petty officer"] = 225000, ["sky bandit"] = 315000, ["dark master"] = 450000,
["prisoner"] = 550000, ["dangerous prisoner"] = 780000, ["toga warrior"] = 1100000, ["gladiator"] = 1300000,
["military soldier"] = 1700000, ["military spy"] = 2000000, ["fishman warrior"] = 3050000,
["fishman commando"] = 3350000, ["god's guard"] = 4250000, ["shanda"] = 5000000, ["royal squad"] = 5800000,
["royal soldier"] = 6300000, ["galley pirate"] = 7500000, ["galley captain"] = 8500000, ["raider"] = 8750000,
["mercenary"] = 9750000, ["swan pirate"] = 11500000, ["factory staff"] = 13000000,
["marine lieutenant"] = 15000000, ["marine captain"] = 16500000, ["zombie"] = 19000000,
["vampire"] = 20500000, ["snow trooper"] = 22500000, ["winter warrior"] = 24000000,
["lab subordinate"] = 25500000, ["horned warrior"] = 27000000, ["magma ninja"] = 29000000,
["lava pirate"] = 31000000, ["ship deckhand"] = 33000000, ["ship engineer"] = 35500000,
["ship steward"] = 37500000, ["ship officer"] = 39500000, ["arctic warrior"] = 41000000,
["snow lurker"] = 43000000, ["sea soldier"] = 47000000, ["water fighter"] = 49000000,
["pirate millionaire"] = 53000000, ["pistol billionaire"] = 55500000, ["dragon crew warrior"] = 58000000,
["dragon crew archer"] = 60500000, ["female islander"] = 62500000, ["giant islander"] = 64500000,
["marine commodore"] = 68000000, ["marine rear admiral"] = 70500000, ["fishman raider"] = 73000000,
["fishman captain"] = 75500000, ["forest pirate"] = 78000000, ["mythological pirate"] = 81000000,
["jungle pirate"] = 85000000, ["musketeer pirate"] = 87500000, ["reborn skeleton"] = 90000000,
["living zombie"] = 93500000, ["demonic soul"] = 96000000, ["posessed mummy"] = 98500000,
["peanut scout"] = 100000000, ["peanut president"] = 102500000, ["ice cream chef"] = 105000000,
["ice cream commander"] = 107500000, ["cookie crafter"] = 110000000, ["cake guard"] = 112500000,
["baking staff"] = 115000000, ["head baker"] = 117500000, ["cocoa warrior"] = 120000000,
["chocolate bar battler"] = 122500000, ["sweet thief"] = 125000000, ["candy rebel"] = 127500000,
["candy pirate"] = 129000000, ["snow demon"] = 131000000, ["isle outlaw"] = 133000000,
["island boy"] = 135000000, ["sun-kissed warrior"] = 137000000, ["isle champion"] = 139000000,
["serpent hunter"] = 141000000, ["skull slayer"] = 143000000,
}
-- reads the quest TEXT first ("Defeat 8 Brutes" -> brute), then falls back to the mob name
local function tableCount(title, mob)
local best, bl = nil, 0
local t = title and string.lower(title)
if t then
for k, n in pairs(QUEST_KILLS) do
local stem = string.sub(k, 1, math.max(3, #k - 1))
if #stem > bl and string.find(t, stem, 1, true) then best, bl = n, #stem end
end
end
if best then return best end
local m = type(mob) == "string" and string.lower(mob) or nil
return m and QUEST_KILLS[m] or nil
end
-- returns have, need, estimated. Source depends on BF.countMode:
-- 1 = quest window first, then the table; 2 = table only; 3 = quest window only.
-- When only the total is known, "have" is your own kills since you accepted the quest.
local function readCounts(active, title, key, mob)
if not active then return nil, nil, false end
local mode = BF.countMode or 1
local x, y
if mode ~= 3 then
-- table is the backup in mode 1, the only source in mode 2
end
if mode ~= 2 then x, y = questCounts(title) end
if x and y then return x, y, false end
local base = BF.acceptKills[key]
local mine = base and math.max(0, BF.kills - base) or 0
local need = y
if not need and mode ~= 3 then need = tableCount(title, mob) end
if need then return math.min(mine, need), need, true end
return mine, BF.killsPerQuest, true
end
local function progText()
if BF.qNeed and BF.qHave then
return " | kill " .. (BF.qEst and "~" or "") .. BF.qHave .. "/" .. BF.qNeed
end
return ""
end
-- { boss name, level needed, quest name (nil = no quest), quest number (default 3) }
local BOSSES = {
[1] = {
{ "Gorilla King", 20, "JungleQuest" }, { "Chef", 55, "BuggyQuest1" }, { "Bobby", 55, "BuggyQuest1" },
{ "The Saw", 100 }, { "Yeti", 105, "SnowQuest" }, { "Mob Leader", 120 }, { "Vice Admiral", 130, "MarineQuest2" },
{ "Saber Expert", 200 }, { "Warden", 220, "ImpelQuest", 1 }, { "Chief Warden", 230, "ImpelQuest", 2 },
{ "Swan", 240, "ImpelQuest", 3 }, { "Magma Admiral", 350, "MagmaQuest" }, { "Fishman Lord", 425, "FishmanQuest" },
{ "Wysper", 500, "SkyExp1Quest" }, { "Thunder God", 575, "SkyExp2Quest" }, { "Cyborg", 675, "FountainQuest" },
},
[2] = {
{ "Diamond", 750, "Area1Quest" }, { "Jeremy", 850, "Area2Quest" }, { "Fajita", 925, "MarineQuest3" },
{ "Don Swan", 1000 }, { "Smoke Admiral", 1150, "IceSideQuest" }, { "Cursed Captain", 1325 },
{ "Awakened Ice Admiral", 1400, "FrostQuest" }, { "Tide Keeper", 1475, "ForgottenQuest" },
},
[3] = {
{ "Stone", 1550, "PiratePortQuest" }, { "Island Empress", 1675, "AmazonQuest2" }, { "Kilo Admiral", 1750, "MarineTreeIsland" },
{ "Captain Elephant", 1875, "DeepForestIsland" }, { "Beautiful Pirate", 1950, "DeepForestIsland2" },
{ "Longma", 2000 }, { "Cake Queen", 2175, "IceCreamIslandQuest" },
},
}
local function findBoss(lv)
local ef = workspace:FindFirstChild("Enemies")
local list = BOSSES[getSea()]
if not ef or not list then return nil end
local best
for _, b in ipairs(list) do
if math.abs(lv - b[2]) <= (BF.bossWin or 25) and (b[3] == nil or lv >= b[2]) and (not best or b[2] > best[2]) then -- v30: only bosses within 25 levels of you (quest bosses still need their level)
for _, m in ipairs(ef:GetChildren()) do
if mobMatches(m.Name, b[1]) then
local h = m:FindFirstChildOfClass("Humanoid")
if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then
best = b
break
end
end
end
end
end
if best then return { name = best[1], lo = best[2], quest = best[3], idx = best[4] or 3 } end
return nil
end
local SKY_AREAS = {
{ "Sky Bandit", "Dark Master", short = "Skylands", label = "Skylands mobs", npc = "SkyQuest" },
{ "God's Guard", "Shanda", short = "Upper Skylands", label = "Upper Skylands mobs", npc = "SkyExp1Quest" },
{ "Royal Squad", "Royal Soldier", short = "Upper Upper Skylands", label = "Upper Upper Skylands mobs", npc = "SkyExp2Quest" },
}
-- ===== ULTRA FAST GRIND (added in v29.1) =====
-- Reuses Auto Quest's own engine. Adds: quest scoring (estimated XP per minute), a sticky island/quest choice,
-- an arrival check + ONE reset after a long trip, and affordability-checked purchases.
UG = {
on = false, buy = true, resetOn = true, tp = true, floor = 0.6, costPerLv = 36694,
killBy = {}, cycleBy = {}, acceptAt = {}, pickAt = 0, pickLv = nil, pickRes = nil, errand = nil, buyTok = 0,
cur = nil, since = 0, killT = 3, lastKills = 0, lastKillAt = 0,
fail = {}, hops = {}, cool = 0, hopDist = 1200, hopId = 0, resetFor = 0, lastReset = 0,
note = "off", label = nil, bought = {}, tries = {}, nextTry = {},
overtime = 8.5, hardOn = true, hardSecs = 120, minStay = 30, margin = 1.1, estBy = {}, expect = {},
}
local function ugNote(t, hold)
UG.note = t
if hold then UG.holdUntil = os.clock() + hold end
if UG.label and UG.label.Parent then UG.label.Text = "Ultra: " .. t end
end
-- measures how long one kill really takes you (smoothed), so the scoring uses your real combat speed
local function ugSampleKills()
local now = os.clock()
if BF.kills > UG.lastKills then
local n = BF.kills - UG.lastKills
if UG.lastKillAt > 0 then
local per = (now - UG.lastKillAt) / n
if per > 0.2 and per < 20 then
UG.killT = UG.killT * 0.8 + per * 0.2
local k = UG.cur and (UG.cur.name .. UG.cur.idx)
if k then UG.killBy[k] = UG.killBy[k] and (UG.killBy[k] * 0.8 + per * 0.2) or per end
end
end
UG.lastKills, UG.lastKillAt = BF.kills, now
elseif BF.kills < UG.lastKills then
UG.lastKills = BF.kills
end
end
-- how long a full quest round really took you (accept to next accept), smoothed
local function ugNoteAccept(key, name)
local now = os.clock()
local last = UG.acceptAt[key]
UG.acceptAt[key] = now
if last then
local d = now - last
if d > 4 and d < 400 then
UG.cycleBy[key] = UG.cycleBy[key] and (UG.cycleBy[key] * 0.7 + d * 0.3) or d
-- the round took much longer than predicted when it was accepted: drop this quest for 3 min so the next best one is picked
local ex = UG.expect[key]
if ex and name and d > ex + UG.overtime and now >= UG.cool then
UG.fail[name] = now + 180
UG.pickRes = nil
ugNote(string.format("%s took %.0fs (expected %.0fs), switching quest", name, d, ex), 8)
end
end
end
UG.expect[key] = UG.estBy[key] -- what this round is expected to take
end
-- EXP needed for one level: read from the game when it exposes it, else a fit to the in-game bar (about 4.07M at Lv 553)
local function ugLvCost(lv)
local d = player:FindFirstChild("Data")
if d then
for _, n in ipairs({ "MaxExp", "NextExp", "ExpNeeded", "ExpToLevel" }) do
local v = d:FindFirstChild(n)
local x = v and v:IsA("ValueBase") and tonumber(v.Value)
if x and x > 1000 then return x end
end
end
return 13.3 * math.max(1, lv) ^ 2
end
local function ugLeg(d)
return d / ((d > 120) and BF.travel or BF.speed)
end
-- estimated XP per minute over the next 5 minutes: real quest EXP (QUEST_EXP), real kill counts (QUEST_KILLS),
-- travel time, and how fast YOU kill (measured). Unknown mobs fall back to a level-based guess.
local function ugScore(q, from, lv)
local npc = BF.npcSaved[q.name] or QUEST_NPC[q.name]
local mp = findMobPos(q.mob, npc or from)
local kills = tableCount(nil, q.mob) or BF.killsPerQuest
local steady = (npc and mp) and 2 * ugLeg((mp - npc).Magnitude) or 0
local key = q.name .. q.idx
local cycle = steady + kills * (UG.killBy[key] or UG.killT) + 2.5
UG.estBy[key] = cycle
if UG.cycleBy[key] then cycle = (cycle + UG.cycleBy[key]) / 2 end -- blend the estimate with what really happened
local sw = npc and ugLeg((npc - from).Magnitude) or 0
local horizon = 300
local xp = QUEST_EXP[string.lower(q.mob)] or (q.lo * (kills + 3))
return (xp / math.max(1, ugLvCost(lv))) / cycle * math.max(0, horizon - sw) / horizon * 60, xp -- levels per minute, quest EXP
end
local function ugPick(lv, from)
ugSampleKills()
local list = QUESTS[getSea()]
if not list then ugNote("no quest list for this sea") return nil end
local now = os.clock()
if UG.pickRes and UG.pickLv == lv and now - UG.pickAt < 3 then return UG.pickRes end
local cands = {}
for i = #list, 1, -1 do
local e = list[i]
if lv >= e[1] then
table.insert(cands, { name = e[2], idx = e[3], mob = e[4], lo = e[1] })
if #cands >= 3 then break end
end
end
if #cands == 0 then ugNote("no quest unlocked at level " .. lv) return nil end
-- v33: score everything first, so a slow round only forces a switch when staying is really the worse deal
for _, c in ipairs(cands) do c.score, c.xp = ugScore(c, from, lv) end
if UG.cur and now >= UG.cool then
local ck = UG.cur.name .. UG.cur.idx
local at, ex = UG.acceptAt[ck], UG.expect[ck]
local hard = UG.hardOn and at and now - at > UG.hardSecs -- v34: OVERWRITE: past the hard limit it switches no matter how good the levels per minute look
if at and (hard or (ex and now - at > ex + UG.overtime)) and not (UG.fail[UG.cur.name] and UG.fail[UG.cur.name] > now)
and BF.qNeed and BF.qHave and BF.qNeed - BF.qHave > 1 then
local curC, bestOther
for _, c in ipairs(cands) do
if c.name == UG.cur.name and c.idx == UG.cur.idx then
curC = c
elseif not (UG.fail[c.name] and UG.fail[c.name] > now) and (not bestOther or c.score > bestOther) then
bestOther = c.score
end
end
-- real levels per minute since you settled on this quest (needs a couple of minutes to mean anything)
local actual
if UG.lv0 and UG.t0 and now - UG.t0 >= 120 and lv > UG.lv0 then
actual = (lv - UG.lv0) / ((now - UG.t0) / 60)
end
local stay = false
if curC and not hard then
if not bestOther then
stay = true
elseif actual then
stay = actual >= bestOther
else
stay = curC.score >= bestOther
end
end
if stay then
ugNote(string.format("%s is running long (%.0fs vs %.0fs) but still gives the best levels per minute (%s), staying", UG.cur.name, now - at, ex, actual and string.format("%.2f real", actual) or string.format("%.2f est", curC.score)), 8)
else
UG.fail[UG.cur.name] = now + 180
if hard then
ugNote(string.format("%s hit the hard time limit (%.0fs), switching quest no matter what", UG.cur.name, now - at), 8)
else
ugNote(string.format("%s is taking too long (%.0fs, expected %.0fs) and something else pays more per minute, switching quest", UG.cur.name, now - at, ex), 8)
end
end
end
end
-- 1) score every quest, 2) drop any that pay too little EXP compared with the best one (even if it is fast and close),
-- 3) among the rest pick the best XP per minute, 4) keep the current one unless the new one is clearly better
local valid, maxXp = {}, 0
for _, c in ipairs(cands) do
if not (UG.fail[c.name] and UG.fail[c.name] > now) then
table.insert(valid, c)
if c.xp > maxXp then maxXp = c.xp end
end
end
if #valid == 0 then valid = cands end
local bestC, bestS
local pool = {}
for _, c in ipairs(valid) do
if c.xp >= maxXp * UG.floor then
table.insert(pool, c)
if not bestS or c.score > bestS then bestC, bestS = c, c.score end
end
end
if not bestC then bestC = valid[1] end
local keep
if UG.cur then
for _, c in ipairs(pool) do -- a current quest that fell under the EXP floor is not in the pool, so it gets dropped right away
if c.name == UG.cur.name and c.idx == UG.cur.idx then keep = c break end
end
end
-- don't flip-flop between quests that are about as good: only switch when clearly better, after a minute, and not during a hop cooldown
if keep and keep ~= bestC then
if now < UG.cool or now - UG.since < UG.minStay or keep.score * UG.margin >= bestC.score then bestC = keep end
end
if not UG.cur or UG.cur.name ~= bestC.name or UG.cur.idx ~= bestC.idx then
UG.cur = { name = bestC.name, idx = bestC.idx }
UG.since = now
UG.lv0, UG.t0 = lv, now -- baseline for the real levels-per-minute check
end
local lvCost = ugLvCost(lv)
UG.base = string.format("%s #%d (%s) | ~%.2f lvl/quest, ~%.2f lvl/min | %.1fs per kill", bestC.name, bestC.idx, bestC.mob, bestC.xp / lvCost, bestC.score, UG.killBy[bestC.name .. bestC.idx] or UG.killT)
UG.pickRes = { name = bestC.name, idx = bestC.idx, mob = bestC.mob, lo = bestC.lo }
UG.pickAt, UG.pickLv = now, lv
return UG.pickRes
end
local function ugSafePick(lv, from)
local ok, r = pcall(ugPick, lv, from)
if ok then
if r and UG.base and not UG.errand and os.clock() >= (UG.holdUntil or 0) then ugNote(UG.base .. " | now: " .. tostring(BF.state)) end
return r
end
ugNote("pick error (using the normal quest): " .. tostring(r))
return nil
end
-- ONE reset, only after a long trip has really finished and you are standing at the destination.
-- You respawn at the island's spawn, so the new character is put back at the arrival spot (same idea as Respawn Where I Died).
-- waits until the NEW character, the Quest window, Data.Level and the remote are all there
local function ugReady(timeout)
local t0 = os.clock()
while os.clock() - t0 < timeout and not unloaded do
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local pg = player:FindFirstChild("PlayerGui")
local main = pg and pg:FindFirstChild("Main")
if hum and root and hum.Health > 0 and main and main:FindFirstChild("Quest") and getLevel() and commF() then return true end
task.wait(0.2)
end
return false
end
local function ugResetOnce(dest)
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if not hum or not root or hum.Health <= 0 then return end
if (root.Position - dest).Magnitude > 40 then return end
UG.lastReset = os.clock()
local back = root.CFrame
local done = false
local conn
conn = player.CharacterAdded:Connect(function(c)
local r = c:WaitForChild("HumanoidRootPart", 8)
local h = c:WaitForChild("Humanoid", 8)
if r and h and not unloaded then
task.wait(0.5)
r.CFrame = back + Vector3.new(0, 3, 0)
end
done = true
end)
ugNote("arrived, resetting once")
hum.Health = 0
local t0 = os.clock()
while not done and os.clock() - t0 < 15 and not unloaded do task.wait(0.2) end
conn:Disconnect()
if done then ugReady(8) end
UG.pickRes = nil
ugNote(done and "respawned, farming again" or "respawn took too long, carrying on")
end
local function ugAfterTravel(fromPos, dest, arrived, name)
if not UG.on then return end
if not arrived then
UG.fail[name] = os.clock() + 120
UG.pickRes = nil
ugNote("trip to " .. name .. " didn't finish, skipping it for 2 min (no reset)")
return
end
if (dest - fromPos).Magnitude < UG.hopDist then return end -- short walk, not an island change
local now = os.clock()
UG.acceptAt = {}
UG.pickRes = nil
for i = #UG.hops, 1, -1 do
if now - UG.hops[i] > 180 then table.remove(UG.hops, i) end
end
table.insert(UG.hops, now)
if #UG.hops >= 4 then
UG.cool = now + 120
ugNote("too many island hops, holding this island for 2 min")
end
UG.hopId += 1
if UG.resetOn and UG.resetFor ~= UG.hopId and now - UG.lastReset > 25 then
UG.resetFor = UG.hopId
ugResetOnce(dest)
end
end
-- SHOP TRIPS: when you can afford something that helps farming, grinding pauses, you fly to the seller, buy, equip, and fly back.
-- Prices are approximate (from memory). The seller is found by name in workspace.NPCs, and a buy only counts when your Beli really drops.
local UG_BUYS = {
{ name = "Buso Haki", cost = 25000, npc = { "ability teacher" }, call = function() return invoke("BuyHaki", "Buso") end },
{ name = "Black Leg", cost = 150000, kind = "melee", tool = "Black Leg", npc = { "dark step teacher" }, call = function() return invoke("BuyBlackLeg") end },
{ name = "Katana", cost = 1000, kind = "sword", tool = "Katana", npc = { "sword dealer" }, call = function() return invoke("BuyItem", "Katana") end },
{ name = "Iron Mace", cost = 25000, kind = "sword", tool = "Iron Mace", npc = { "sword dealer" }, call = function() return invoke("BuyItem", "Iron Mace") end },
{ name = "Triple Katana", cost = 60000, kind = "sword", tool = "Triple Katana", npc = { "sword dealer" }, call = function() return invoke("BuyItem", "Triple Katana") end },
{ name = "Electro", cost = 500000, kind = "melee", tool = "Electro", npc = { "mad scientist" }, call = function() return invoke("BuyElectro") end },
{ name = "Fishman Karate", cost = 750000, kind = "melee", tool = "Fishman Karate", npc = { "water kung fu teacher" }, call = function() return invoke("BuyFishmanKarate") end },
{ name = "Dual-Headed Blade", cost = 400000, kind = "sword", tool = "Dual-Headed Blade", npc = { "sword dealer" }, call = function() return invoke("BuyItem", "Dual-Headed Blade") end },
{ name = "Bisento", cost = 1200000, kind = "sword", tool = "Bisento", npc = { "sword dealer" }, call = function() return invoke("BuyItem", "Bisento") end },
{ name = "Superhuman", cost = 3000000, kind = "melee", tool = "Superhuman", npc = { "martial arts master" }, call = function() return invoke("BuySuperhuman") end },
{ name = "Air Jump (Geppo)", cost = 10000, npc = { "ability teacher" }, call = function() return invoke("BuyHaki", "Geppo") end },
{ name = "Flash Step (Soru)", cost = 100000, npc = { "ability teacher" }, call = function() return invoke("BuyHaki", "Soru") end },
{ name = "Instinct (Ken)", cost = 750000, npc = { "instinct teacher" }, call = function() return invoke("KenTalk", "Buy") end },
}
local function ugBeli()
local d = player:FindFirstChild("Data")
local b = d and d:FindFirstChild("Beli")
return b and tonumber(b.Value) or nil
end
local function ugOwns(name)
local ch, bp = player.Character, player:FindFirstChildOfClass("Backpack")
return ((ch and ch:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))) and true or false
end
local function ugNpcPos(names, from)
local f = workspace:FindFirstChild("NPCs")
if not f then return nil end
local best, bd
for _, m in ipairs(f:GetChildren()) do
local ln = string.lower(m.Name)
for _, nm in ipairs(names) do
if string.find(ln, nm, 1, true) then
local ok, pv = pcall(function() return m:GetPivot().Position end)
if ok and pv then
local d = (pv - from).Magnitude
if not bd or d < bd then best, bd = pv, d end
end
break
end
end
end
return best
end
local function ugEquip(it)
if not it.tool then return end
for _ = 1, 10 do
local ch = player.Character
local bp = player:FindFirstChildOfClass("Backpack")
local tool = (bp and bp:FindFirstChild(it.tool)) or (ch and ch:FindFirstChild(it.tool))
if tool then
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hum and tool.Parent ~= ch then pcall(function() hum:EquipTool(tool) end) end
if BF.wIdx ~= 4 and BF.wIdx ~= 5 then -- leave Blox Fruit / Gun grinders alone
BF.wIdx = (it.kind == "sword") and 3 or 2
end
return
end
task.wait(0.3)
end
end
-- the grind loop sees UG.errand, stops fighting and flies to the seller; when it is cleared it flies back to the mobs by itself
local function ugErrand(it, pos)
UG.errand = { pos = pos, label = it.name }
UG.acceptAt = {}
ugNote("shopping: flying to buy " .. it.name)
local t0 = os.clock()
local arrived = false
while UG.on and UG.errand and not unloaded and os.clock() - t0 < 90 do
local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if r and (r.Position - pos).Magnitude < 16 then
arrived = true
break
end
task.wait(0.2)
end
if arrived then
local before = ugBeli()
pcall(it.call)
task.wait(2.5)
local after = ugBeli()
if before and after and after < before then
UG.bought[it.name] = true
ugNote("bought " .. it.name .. ", equipping", 8)
ugEquip(it)
else
ugNote(it.name .. " wasn't sold (level, mastery or price?), back to grinding", 8)
end
else
ugNote("couldn't reach the " .. it.name .. " seller, back to grinding", 8)
end
end
local function ugBuyStep()
if UG.errand or BF.questPhase ~= nil then return end
local ch = player.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if not root or not hum or hum.Health <= 0 or ghostChar then return end
local beli = ugBeli()
if not beli then return end
local now = os.clock()
for _, it in ipairs(UG_BUYS) do
if not UG.bought[it.name] and (UG.tries[it.name] or 0) < 2 and (UG.nextTry[it.name] or 0) <= now
and beli >= it.cost and not (it.tool and ugOwns(it.tool)) then
local pos = ugNpcPos(it.npc, root.Position)
if pos then
UG.tries[it.name] = (UG.tries[it.name] or 0) + 1
UG.nextTry[it.name] = now + 120
pcall(ugErrand, it, pos)
UG.errand = nil
return
end
UG.nextTry[it.name] = now + 60 -- seller not found or not loaded yet, look again later
end
end
end
local function ugStartLoop()
UG.buyTok += 1
local my = UG.buyTok
task.spawn(function()
while UG.on and my == UG.buyTok and not unloaded do
if not BF.quest and not UG.errand and questT and not (BF.raidTog and BF.raidTog.on) and not (BF.grindTog and BF.grindTog.on) then -- watchdog: Ultra is on but the quest loop died
pcall(questT.set, false)
ugNote("quest loop had stopped, restarting it")
pcall(questT.set, true)
end
if UG.buy then pcall(ugBuyStep) end
task.wait(8)
end
end)
end
local function questStart()
BF.quest = true
BF.qToken += 1
local my = BF.qToken
BF.qText = "starting..."
BF.acceptKills = {}
grindStart()
local nextTry = {}
local function tick()
local ch = player.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if not root or not hum or hum.Health <= 0 then return end
local lv = getLevel()
if not lv then
BF.qText = "can't read your level (Data.Level missing, is this Blox Fruits?)"
setStatus()
return
end
local boss = BF.bossOn and findBoss(lv) or nil
if boss and not boss.quest then
BF.curQuest = nil
BF.questPhase, BF.questTravel = nil, nil
BF.qHave, BF.qNeed = nil, nil
BF.questMob = { boss.name, label = boss.name .. " (boss)" }
BF.questPos = findMobPos(boss.name, root.Position)
BF.qText = "Lv " .. lv .. " | BOSS: " .. boss.name .. " (no quest)"
if UG.on then ugNote("boss " .. boss.name .. " is up, fighting it first") end
setStatus()
return
end
if BF.skyOn and not UG.on and getSea() == 1 and lv < BF.skyUntil and not boss then -- Ultra skips Sky farm and ranks real quests instead
BF.curQuest = nil
BF.questPhase, BF.questTravel = nil, nil
BF.qHave, BF.qNeed = nil, nil
local area = SKY_AREAS[BF.skyArea] or SKY_AREAS[2]
BF.questMob = area
BF.questPos = findMobPos(area, root.Position) or QUEST_NPC[area.npc]
BF.qText = "Lv " .. lv .. " | " .. area.short .. " farm (no quest) until Lv " .. BF.skyUntil
setStatus()
return
end
local q = (boss and boss.quest) and { name = boss.quest, idx = boss.idx, mob = boss.name, boss = true }
or (UG.on and ugSafePick(lv + (BF.lvOffset or 0), UG.anchor or root.Position)) -- v32: distances are measured from the mobs you were farming, not from wherever you happen to stand
or pickQuest(lv + (BF.lvOffset or 0))
BF.curQuest = q
BF.questMob = q.mob
BF.questPos = findMobPos(q.mob, root.Position)
BF.areaHint = BF.npcSaved[q.name] or QUEST_NPC[q.name] -- Ultra flies here when the mobs are too far away to be loaded
local key = q.name .. q.idx
local active, title = questState()
BF.qHave, BF.qNeed, BF.qEst = readCounts(active ~= false, title, key, q.mob)
local good = (active == true) and titleHasMob(title, q.mob) and not questFinished(title)
and not (BF.qEst and BF.qNeed and BF.qHave and BF.qHave >= BF.qNeed)
if UG.on and good and BF.questPos then UG.anchor = BF.questPos end -- v32: you already hold this quest, so its mob spot is where 'home' is, even if you are standing somewhere else right now
local needs
if active == nil then
local base = BF.acceptKills[key]
needs = (base == nil) or (BF.kills - base >= (BF.qNeed or BF.killsPerQuest))
else
needs = not good
end
if needs and (nextTry[key] or 0) <= os.clock() then
local npc = BF.npcSaved[q.name] or QUEST_NPC[q.name]
if npc then
BF.qText = "Lv " .. lv .. " | going to quest giver (" .. q.name .. ")"
setStatus()
BF.questTravel = npc
BF.questPhase = "npc"
local t0 = os.clock()
local fromPos = root.Position
local hopFrom = UG.anchor or fromPos -- a 'long trip' is measured from the last mobs you farmed, not from your own position
local arrived = false
if UG.on and UG.tp and (npc - fromPos).Magnitude >= UG.hopDist then
-- island change: jump straight to the quest giver (2 tries). If the server pulls you back, the normal glide below takes over.
for _ = 1, 2 do
local r0 = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if not r0 then break end
ugNote("teleporting to " .. q.name .. " island")
r0.CFrame = CFrame.new(npc + Vector3.new(0, 3, 0))
r0.AssemblyLinearVelocity = Vector3.zero
task.wait(1.2)
local r1 = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if r1 and (r1.Position - npc).Magnitude < 14 then break end
end
end
while BF.quest and my == BF.qToken and BF.grind and os.clock() - t0 < 200 do
local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if r and (r.Position - npc).Magnitude < 14 then
arrived = true
break
end
task.wait(0.2)
end
BF.questPhase = nil
if not (BF.quest and my == BF.qToken) then return end
task.wait(0.3)
if UG.on then pcall(ugAfterTravel, hopFrom, npc, arrived, q.name) end
if not (BF.quest and my == BF.qToken) or unloaded then return end -- loop was restarted or stopped during the reset
else
BF.qText = "Lv " .. lv .. " | no quest giver spot for " .. q.name .. ": stand next to the giver and tap 'Set Quest Giver Here'"
setStatus()
end
active, title = questState()
if active and (not titleHasMob(title, q.mob) or questFinished(title)) then
invoke("AbandonQuest")
task.wait(0.35)
end
local accepted = false
for _ = 1, 3 do
invoke("StartQuest", q.name, q.idx)
task.wait(0.5)
active, title = questState()
if active == nil or (active and titleHasMob(title, q.mob) and not questFinished(title)) then
accepted = true
break
end
invoke("AbandonQuest")
task.wait(0.5)
end
if accepted then
BF.acceptKills[key] = BF.kills
if UG.on then pcall(ugNoteAccept, key, q.name) end
else
nextTry[key] = os.clock() + (UG.on and 4 or 15)
end
end
active, title = questState()
if active == nil then
BF.qText = "Lv " .. lv .. " | " .. q.name .. " #" .. q.idx .. " | mob: " .. q.mob .. progText() .. " (quest window not found, re-taking every " .. BF.killsPerQuest .. " kills)"
else
local ok = active and titleHasMob(title, q.mob) and not questFinished(title)
BF.qHave, BF.qNeed, BF.qEst = readCounts(active ~= false, title, key, q.mob)
local prog = progText()
BF.qText = "Lv " .. lv .. " | " .. (q.boss and "BOSS " or "") .. q.name .. " #" .. q.idx .. " | mob: " .. q.mob .. prog
.. (ok and "" or "  (getting a new quest...)")
end
setStatus()
end
task.spawn(function()
while BF.quest and my == BF.qToken and not unloaded do
task.wait(0.25)
if not BF.grind then grindStart() end
local ok, err = true, nil
if not UG.errand then ok, err = pcall(tick) end -- quest loop waits while Ultra is shopping
if not ok then
BF.questPhase = nil
BF.qText = "error, retrying: " .. tostring(err)
setStatus()
task.wait(1)
end
end
if my == BF.qToken then BF.questPhase = nil end
end)
end
addHeader(gamesP, "AUTO QUEST (FARM YOUR LEVEL)")
addLabel(gamesP, "Reads your level (Data.Level), works out which Blox Fruits quest and mob match it for the sea you are in, takes the quest (swapping an old one if your level moved on), glides to the mob spawn and fights only those mobs until the quest is done, then repeats and moves up to the next quest as you level. It also starts Auto Grind by itself, so turn it on from anywhere. The quest giver spots are from memory: if one is off, it skips the quest and still farms the mob. Needs the Quest window and Remotes.CommF_ of the real game.")
qStatus = addLabel(gamesP, "Auto Quest: off")
questT = bfToggle(gamesP, "Auto Quest + Farm", function()
if BF.raidTog and BF.raidTog.on then BF.raidTog.set(false) end
questStart()
end, function()
questStop()
grindStop()
end)
addHeader(gamesP, "ULTRA FAST GRIND")
addLabel(gamesP, "Switch on to let Auto Quest choose by estimated XP per minute: it scores the quests you qualify for (distance, kills needed, how fast YOU kill), keeps the current one unless another is clearly better, and walks to the new island when it wins. After a long trip finishes and you are standing at the quest giver it resets ONCE (never before the trip) and puts you back at that spot. It measures how fast you really kill and finish each quest and blends that into the ranking. When you can afford something useful (Haki, fighting styles, swords) it pauses grinding, flies to the seller, buys it, equips it and flies back. It turns Auto Quest on by itself. It ranks quests by the wiki's quest EXP, and skips any that pay too little compared with the best one you can take, even if it is the fastest and closest (the shown levels-per-quest is an estimate) (a kill itself drops only about 1% of that, so finishing quests fast is what levels you). It also times every quest round: if one runs 5 to 15 seconds (default 8.5) longer than predicted, or another quest would give clearly more levels per minute, it switches. If your real levels per minute on the current quest beat the other quests' estimates it stays put even when a round runs long. It cannot buy Robux boosts, and no level-per-hour speed is guaranteed: it depends on the game and the server.")
UG.label = addLabel(gamesP, "Ultra: off")
UG.tog = bfToggle(gamesP, "⚡ ULTRA FAST GRIND", function()
UG.on = true
UG.cur, UG.since, UG.hops, UG.cool = nil, 0, {}, 0
UG.anchor = nil
UG.lastKills, UG.lastKillAt = BF.kills, 0
UG.pickRes, UG.acceptAt = nil, {}
ugNote("on, picking the best quest...")
if questT and not questT.on then pcall(questT.set, true) end
ugStartLoop()
end, function()
UG.on = false
UG.buyTok += 1
UG.errand = nil
ugNote("off")
end)
UG.tog.keepAlive = true -- respawn must not restart Ultra / Auto Quest / Auto Grind
if questT then questT.keepAlive = true end
if BF.grindTog then BF.grindTog.keepAlive = true end
addLabel(gamesP, "PC hotkeys: F6 = Auto Grind, F7 = Auto Quest + Farm, F8 = ULTRA FAST GRIND (RightShift hides / shows the menu).")
do
UIS.InputBegan:Connect(function(i, gp)
if gp or unloaded then return end
local function flip(t) if t then pcall(t.set, not t.on) end end
if i.KeyCode == Enum.KeyCode.F6 then flip(BF.grindTog)
elseif i.KeyCode == Enum.KeyCode.F7 then flip(questT)
elseif i.KeyCode == Enum.KeyCode.F8 then flip(UG.tog) end
end)
end
bfToggle(gamesP, "Ultra: teleport to the island (instead of gliding)", function() UG.tp = true end, function() UG.tp = false end, true, true)
bfStepper(gamesP, "Ultra: skip quests paying under this % of the best quest's EXP", 20, 100, 5, 60, function(v) UG.floor = v / 100 end)
bfStepper(gamesP, "Ultra: switch quest when a round runs this many seconds over its estimate", 5, 15, 0.5, 8.5, function(v) UG.overtime = v end)
bfToggle(gamesP, "Ultra: HARD LIMIT overwrite (always switch quest when one round takes too long, even if it is the best levels per minute)", function() UG.hardOn = true end, function() UG.hardOn = false end, true, true)
bfStepper(gamesP, "Ultra: hard limit, seconds per quest round", 30, 600, 10, 120, function(v) UG.hardSecs = v end)
bfToggle(gamesP, "Ultra: reset once after arriving on a new island", function() UG.resetOn = true end, function() UG.resetOn = false end, true, true)
bfToggle(gamesP, "Ultra: shop trips (fly to the seller, buy, equip, come back)", function() UG.buy = true end, function() UG.buy = false end, true, true)
bfStepper(gamesP, "Kills Per Quest (only used if the quest window can't be read)", 2, 30, 1, 6, function(v) BF.killsPerQuest = v end)
do
local ts = bfToggle(gamesP, "Sky farm (no quest) until the level below, then real quests", function()
BF.skyOn = true
end, function()
BF.skyOn = false
end, true, true)
table.insert(MOB.keepOn, ts)
end
bfStepper(gamesP, "Sky Farm Until Level", 10, 1000, 10, 300, function(v) BF.skyUntil = v end)
local skyBtn
skyBtn = addAction(gamesP, "Sky Farm Area: " .. SKY_AREAS[BF.skyArea].short .. " (tap to change)", function()
BF.skyArea = BF.skyArea % #SKY_AREAS + 1
CFG.skyArea = BF.skyArea
cfgSave()
skyBtn.Text = "Sky Farm Area: " .. SKY_AREAS[BF.skyArea].short .. " (tap to change)"
skyBtn:SetAttribute("S", string.lower(skyBtn.Text))
end)
bfToggle(gamesP, "Auto Quest: do bosses when they spawn (needs the level)", function()
BF.bossOn = true
end, function()
BF.bossOn = false
end, true, true)
bfStepper(gamesP, "Boss: only fight bosses within this many levels of you", 5, 150, 5, 25, function(v) BF.bossWin = v end)
bfStepper(gamesP, "Fast Attack: ms between group hits (lower = faster, too low may kick)", 30, 200, 10, 60, function(v) BF.fastRate = v / 1000 end)
addAction(gamesP, "Redeem 2x EXP codes (stacks, skips expired ones)", function()
local rem = RS:FindFirstChild("Remotes")
local rd = rem and rem:FindFirstChild("Redeem")
if not rd then
if MOB.toast then MOB.toast("Redeem remote not found", Color3.fromRGB(255, 200, 120)) end
return
end
task.spawn(function()
local codes = { "SUB2GAMERROBOT_EXP1", "EASTEREXP", "Sub2Fer999", "Sub2CaptainMaui", "Sub2OfficialNoobie", "TheGreatAce", "Sub2NoobMaster123", "StarcodeHEO", "MagicBUS", "KittGaming", "JCWK", "Axiore", "Bluxxy", "TantaiGaming", "LIGHTNINGABUSE", "1LOSTADMIN" }
for _, c in ipairs(codes) do
pcall(function() rd:InvokeServer(c) end)
task.wait(0.6)
end
if MOB.toast then MOB.toast("Tried " .. #codes .. " EXP codes (expired ones are ignored by the game)", Color3.fromRGB(160, 255, 160)) end
end)
end)
bfStepper(gamesP, "Quest Level Offset (-100 .. +100)", -100, 100, 5, 0, function(v)
BF.lvOffset = v
end)
addAction(gamesP, "Show My Quest Now", function()
local lv = getLevel()
if not lv then
if MOB.toast then MOB.toast("Level not found, is this Blox Fruits?", Color3.fromRGB(255, 200, 120)) end
return
end
local q = pickQuest(lv + (BF.lvOffset or 0))
if MOB.toast then MOB.toast("Lv " .. lv .. ": " .. q.name .. " #" .. q.idx .. " (" .. q.mob .. ")", ACCENT) end
end)
local COUNT_MODES = { "Quest window, then built-in table", "Built-in table only", "Quest window only" }
local countBtn
countBtn = addAction(gamesP, "Kill Count Source: " .. COUNT_MODES[BF.countMode] .. " (tap to change)", function()
BF.countMode = BF.countMode % #COUNT_MODES + 1
CFG.countMode = BF.countMode
cfgSave()
countBtn.Text = "Kill Count Source: " .. COUNT_MODES[BF.countMode] .. " (tap to change)"
countBtn:SetAttribute("S", string.lower(countBtn.Text))
end)
addAction(gamesP, "Show Quest Window Text (debug, see console F9)", function()
local active, title = questState()
local x, y, est = questCounts(title)
local texts = questTexts()
warn("[HehHehMenu] quest window visible=" .. tostring(active) .. " title=" .. tostring(title)
.. " | count=" .. tostring(x) .. "/" .. tostring(y) .. " | table=" .. tostring(tableCount(title, BF.curQuest and BF.curQuest.mob)) .. " | texts: " .. table.concat(texts, " || "))
if MOB.toast then
MOB.toast("Quest: " .. tostring(title) .. " | count " .. tostring(x) .. "/" .. tostring(y), ACCENT)
end
end)
addAction(gamesP, "Set Quest Giver Here (stand next to the NPC)", function()
local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local lv = getLevel() or 1
local q = BF.curQuest or pickQuest(lv + (BF.lvOffset or 0))
if not r then return end
BF.npcSaved[q.name] = r.Position
if MOB.toast then MOB.toast("Saved quest giver spot for " .. q.name, ACCENT) end
end)
local function getPoints()
local d = player:FindFirstChild("Data")
local p = d and d:FindFirstChild("Points")
return p and tonumber(p.Value) or nil
end
local STAT_LIST = { { "Melee", "Melee" }, { "Defense", "Defense" }, { "Sword", "Sword" }, { "Gun", "Gun" }, { "Blox Fruit", "Demon Fruit" } }
BF.stat = { Melee = false, Defense = false, Sword = false, Gun = false, ["Demon Fruit"] = false }
local statToken = 0
addHeader(gamesP, "AUTO STATS")
addLabel(gamesP, "Spends your unspent stat points one at a time, taking turns between the stats you switch on below (Melee + Defense if you switch none on). So each level's points go 1 into Melee, 1 into Defense, then back to Melee. Uses the game's AddPoint remote.")
bfToggle(gamesP, "Auto Stats", function()
statToken += 1
local my = statToken
task.spawn(function()
local turn = 0
while my == statToken and not unloaded do
local picks = {}
for _, s in ipairs(STAT_LIST) do
if BF.stat[s[2]] then table.insert(picks, s[2]) end
end
if #picks == 0 then picks = { "Melee", "Defense" } end
local pts = getPoints()
local n = 0
while my == statToken and (pts == nil and n < 1 or pts ~= nil and pts > 0) and n < 60 do
turn = turn % #picks + 1
invoke("AddPoint", picks[turn], 1)
n += 1
if pts then pts -= 1 end
task.wait(0.12)
if pts then
local fresh = getPoints()
if fresh then pts = fresh end
end
end
task.wait(1.5)
end
end)
end, function()
statToken += 1
end)
for _, s in ipairs(STAT_LIST) do
bfToggle(gamesP, "Stats: put points in " .. s[1], function() BF.stat[s[2]] = true end, function() BF.stat[s[2]] = false end)
end
local SWORDS = { "Cutlass", "Katana", "Iron Mace", "Duel Katana", "Triple Katana", "Pipe", "Dual-Headed Blade", "Bisento", "Soul Cane" }
local MELEES = {
{ "BuyBlackLeg", "Black Leg" }, { "BuyElectro", "Electro" }, { "BuyFishmanKarate", "Fishman Karate" },
{ "BuySuperhuman", "Superhuman" }, { "BuyDeathStep", "Death Step" }, { "BuySharkmanKarate", "Sharkman Karate" },
{ "BuyElectricClaw", "Electric Claw" }, { "BuyDragonTalon", "Dragon Talon" }, { "BuyGodhuman", "Godhuman" },
}
local function ownsTool(name)
local ch, bp = player.Character, player:FindFirstChildOfClass("Backpack")
return (ch and ch:FindFirstChild(name)) or (bp and bp:FindFirstChild(name)) or false
end
local buyToken, lastBuy = 0, {}
local function buyLoopStart()
buyToken += 1
local my = buyToken
task.spawn(function()
while my == buyToken and not unloaded and (BF.buySword or BF.buyMelee) do
local now = os.clock()
if BF.buyMelee then
for _, m in ipairs(MELEES) do
if not ownsTool(m[2]) and (lastBuy[m[1]] or 0) < now then
lastBuy[m[1]] = now + 8
invoke(m[1])
task.wait(0.4)
end
end
end
if BF.buySword then
for _, s in ipairs(SWORDS) do
if not ownsTool(s) and (lastBuy[s] or 0) < now then
lastBuy[s] = now + 8
invoke("BuyItem", s)
task.wait(0.4)
end
end
end
task.wait(3)
end
end)
end
addHeader(gamesP, "AUTO BUY")
addLabel(gamesP, "Keeps trying to buy, cheapest first, every item you don't own yet: swords from the sword dealer (Cutlass up to Soul Cane) and fighting styles (Black Leg, Electro, Fishman Karate, Superhuman, Death Step, Sharkman Karate, Electric Claw, Dragon Talon, Godhuman). The server only accepts a buy when you have the Beli, the level and the mastery, so most tries just fail until you can afford them. Needs Remotes.CommF_.")
bfToggle(gamesP, "Auto Buy Swords", function() BF.buySword = true buyLoopStart() end, function() BF.buySword = false end)
bfToggle(gamesP, "Auto Buy Combat (fighting styles)", function() BF.buyMelee = true buyLoopStart() end, function() BF.buyMelee = false end)
local CS = game:GetService("CollectionService")
local colTok = 0
local colText = "off"
local colLabel
local function colSet(t)
colText = t
if colLabel and colLabel.Parent then colLabel.Text = "Collector: " .. t end
end
local chestCache, chestT, chestBusy = {}, 0, false
local function refreshChests()
if chestBusy then return end
chestBusy = true
task.spawn(function()
local list, seen, n = {}, {}, 0
local function add(inst)
local part = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart", true)
if part and not seen[part] then
local m = part:FindFirstAncestorOfClass("Model")
if not (m and m:FindFirstChildOfClass("Humanoid")) then
seen[part] = true
table.insert(list, part)
end
end
end
pcall(function()
for _, c in ipairs(CS:GetTagged("_ChestTagged")) do add(c) end
end)
pcall(function()
local root = workspace:FindFirstChild("Map") or workspace
for _, d in ipairs(root:GetDescendants()) do
n += 1
if n % 3000 == 0 then task.wait() end
if d:IsA("BasePart") and string.find(d.Name, "Chest", 1, true) then add(d) end
end
end)
chestCache = list
chestT = os.clock()
chestBusy = false
end)
end
local function chestTargets()
if chestT == 0 or os.clock() - chestT > 40 then refreshChests() end
return chestCache
end
local function fruitTargets()
local list = {}
for _, c in ipairs(workspace:GetChildren()) do
if lowerHas(c.Name, "fruit") and (c:IsA("Tool") or c:IsA("Model")) then
local h = c:FindFirstChild("Handle") or c:FindFirstChildWhichIsA("BasePart", true)
if h then table.insert(list, h) end
end
end
return list
end
local function collectStart(label, getTargets, revisit)
colTok += 1
local my = colTok
task.spawn(function()
local skip = {}
while my == colTok and not unloaded do
task.wait(0.2)
local ch = player.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if BF.grind then
colSet(label .. ": waiting, turn Auto Grind / Auto Quest off first")
elseif ghostChar then
colSet(label .. ": turn Ghost off first")
elseif root and hum and hum.Health > 0 then
local best, bd
for _, p in ipairs(getTargets()) do
if p.Parent and (skip[p] or 0) < os.clock() then
local d = (p.Position - root.Position).Magnitude
if not bd or d < bd then best, bd = p, d end
end
end
if not best then
colSet(label .. ": none found yet (scanning the whole map), waiting")
if label == "Chests" then chestT = 0 end
task.wait(1.5)
else
colSet(label .. ": collecting (" .. math.floor(bd) .. " studs)")
local t0 = os.clock()
while my == colTok and best.Parent and os.clock() - t0 < 90 do
local dt = RunService.Heartbeat:Wait()
local c2 = player.Character
local r = c2 and c2:FindFirstChild("HumanoidRootPart")
if not r then break end
for _, bp in ipairs(c2:GetDescendants()) do
if bp:IsA("BasePart") then bp.CanCollide = false end
end
local d = best.Position - r.Position
if d.Magnitude < 3 then break end
local np = (d.Magnitude <= BF.travel * dt) and best.Position or (r.Position + d.Unit * BF.travel * dt)
r.CFrame = CFrame.new(np) * r.CFrame.Rotation
r.AssemblyLinearVelocity = Vector3.zero
end
if my == colTok then
local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if r and best.Parent then
pcall(function()
if firetouchinterest then
firetouchinterest(r, best, 0)
firetouchinterest(r, best, 1)
end
end)
end
skip[best] = os.clock() + (revisit or 45) -- chests respawn after ~3-6 min
task.wait(0.35)
end
end
end
end
end)
end
addHeader(gamesP, "AUTO CHEST / AUTO FRUIT")
addLabel(gamesP, "Scans the whole map for chests (every island, all seas) and glides to the nearest one you haven't visited, touches it, then goes to the next, so it sweeps island after island. Chests respawn after about 3 to 6 minutes, so each one is skipped for 4 minutes after you collect it. The Auto Fruit toggle does the same for spawned fruits. It won't run while Auto Grind / Auto Quest is on, since both control your movement. Fruits that spawn on the map get picked up when you have room; chests give Beli and sometimes items. Gliding fast across the map can get flagged, so lower Travel Speed if you get kicked.")
colLabel = addLabel(gamesP, "Collector: off")
bfToggle(gamesP, "Auto Chest", function() collectStart("Chests", chestTargets, 240) end, function() colTok += 1 colSet("off") end)
bfToggle(gamesP, "Auto Collect Fruits (spawned on the map)", function() collectStart("Fruits", fruitTargets) end, function() colTok += 1 colSet("off") end)
local busoToken = 0
bfToggle(gamesP, "Auto Buso Haki", function()
busoToken += 1
local my = busoToken
task.spawn(function()
while my == busoToken and not unloaded do
local ch = player.Character
if ch and not ch:FindFirstChild("HasBuso") then invoke("Buso") end
task.wait(2)
end
end)
end, function()
busoToken += 1
end)
addHeader(gamesP, "EXTRAS")
addLabel(gamesP, "Fruit ESP draws a tag and distance on every fruit spawned on the map and pops a notice when a new one appears. Auto Buy Random Fruit buys from the Fruit Dealer on a timer (it spends Beli). Auto Store Fruits puts fruits from your backpack into your inventory so they are safe (skipped while your Grind Weapon is set to Blox Fruit). The buy and store remote names are my best guess for the current game version.")
do
local espTok, espObjs = 0, {}
local announced = setmetatable({}, { __mode = "k" })
local GENERIC = { fruit = true, handle = true, effect = true, effects = true, fruitmodel = true, model = true,
mesh = true, part = true, hitbox = true, glow = true, light = true, pointlight = true, weld = true }
local function cleanFruit(n)
n = string.gsub(n, "^%s+", "")
n = string.gsub(n, "%s+$", "")
return n
end
local function fruitNameOf(h)
local c = h.Parent
if not c then return "Fruit" end
for _, k in ipairs({ "OriginalName", "FruitName", "DisplayName", "Name" }) do
local v = c:GetAttribute(k) or h:GetAttribute(k)
if type(v) == "string" and v ~= "" then return cleanFruit(v) end
end
for _, d in ipairs(c:GetChildren()) do
if d:IsA("StringValue") and d.Value ~= "" and lowerHas(d.Name, "name") then return cleanFruit(d.Value) end
end
local n = cleanFruit(c.Name)
if n ~= "" and not GENERIC[string.lower(n)] then return n end
for _, d in ipairs(c:GetChildren()) do
if not GENERIC[string.lower(d.Name)] and (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder")) then
return cleanFruit(d.Name)
end
end
for _, d in ipairs(h:GetChildren()) do
if not GENERIC[string.lower(d.Name)] and (d:IsA("Model") or d:IsA("BasePart")) then
return cleanFruit(d.Name)
end
end
return "Unknown fruit"
end
local function espClear()
for h, o in pairs(espObjs) do
pcall(function() o:Destroy() end)
espObjs[h] = nil
end
end
bfToggle(gamesP, "Fruit ESP (spawned fruits + distance)", function()
espTok += 1
local my = espTok
task.spawn(function()
while my == espTok and not unloaded do
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
for _, h in ipairs(fruitTargets()) do
local o = espObjs[h]
if not o then
local bb = Instance.new("BillboardGui")
bb.Name = "HH_FruitESP"
bb.AlwaysOnTop = true
bb.Size = UDim2.fromOffset(190, 36)
bb.StudsOffset = Vector3.new(0, 3, 0)
bb.Adornee = h
local tl = Instance.new("TextLabel")
tl.Name = "T"
tl.Size = UDim2.fromScale(1, 1)
tl.BackgroundTransparency = 1
tl.Font = FONT
tl.TextSize = 16
tl.TextColor3 = ACCENT
tl.TextStrokeTransparency = 0
tl.Parent = bb
bb.Parent = h
espObjs[h] = bb
o = bb
if not announced[h] then
announced[h] = true
if MOB.toast then MOB.toast("Fruit spawned: " .. fruitNameOf(h), ACCENT) end
pcall(function()
local names = {}
for _, d in ipairs(h.Parent:GetChildren()) do table.insert(names, d.Name .. ":" .. d.ClassName) end
warn("[HehHehMenu] fruit found: " .. fruitNameOf(h) .. " | container " .. h.Parent.Name .. " | children " .. table.concat(names, ", "))
end)
end
end
local tl = o:FindFirstChild("T")
if tl then
local dist = root and (" " .. math.floor((h.Position - root.Position).Magnitude) .. "m") or ""
tl.Text = fruitNameOf(h) .. dist
end
end
for h, o in pairs(espObjs) do
if not h.Parent then
pcall(function() o:Destroy() end)
espObjs[h] = nil
end
end
task.wait(0.5)
end
end)
end, function()
espTok += 1
espClear()
end)
end
do
local rfTok = 0
bfStepper(gamesP, "Random Fruit Every (seconds)", 10, 600, 10, 60, function(v) BF.rfEvery = v end)
bfToggle(gamesP, "Auto Buy Random Fruit (Fruit Dealer, costs Beli)", function()
rfTok += 1
local my = rfTok
task.spawn(function()
while my == rfTok and not unloaded do
invoke("Cousin", "Buy")
task.wait(BF.rfEvery or 60)
end
end)
end, function()
rfTok += 1
end)
end
do
local stTok = 0
bfToggle(gamesP, "Auto Store Fruits (backpack to inventory)", function()
stTok += 1
local my = stTok
task.spawn(function()
while my == stTok and not unloaded do
if WEAPONS[BF.wIdx] ~= "Blox Fruit" then
local bp = player:FindFirstChildOfClass("Backpack")
if bp then
for _, t in ipairs(bp:GetChildren()) do
if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then
invoke("StoreFruit", t:GetAttribute("OriginalName") or t.Name, t)
task.wait(0.5)
end
end
end
end
task.wait(4)
end
end)
end, function()
stTok += 1
end)
end
addHeader(gamesP, "AUTO BUY ABILITIES")
addLabel(gamesP, "Each switch keeps trying its purchase on a timer. The server only accepts it when you have the Beli and the level, and ignores it once you own it, so most tries just fail until you can afford it. Haki and Instinct teachers: Buso Haki, Instinct (Observation), Air Jump (Geppo) and Flash Step (Soru). Coats / Capes buys the cheap wearables. The remote names are my best guess for the current game version.")
bfStepper(gamesP, "Buy Retry Every (seconds)", 5, 120, 5, 15, function(v) BF.buyEvery = v end)
do
local function abilityToggle(label, call)
local tok = 0
bfToggle(gamesP, label, function()
tok += 1
local my = tok
task.spawn(function()
while my == tok and not unloaded do
pcall(call)
task.wait(BF.buyEvery or 15)
end
end)
end, function()
tok += 1
end)
end
abilityToggle("Auto Buy Buso Haki", function() invoke("BuyHaki", "Buso") end)
abilityToggle("Auto Buy Instinct (Observation / Ken)", function() invoke("KenTalk", "Buy") end)
abilityToggle("Auto Buy Air Jump (Geppo)", function() invoke("BuyHaki", "Geppo") end)
abilityToggle("Auto Buy Flash Step (Soru)", function() invoke("BuyHaki", "Soru") end)
abilityToggle("Auto Buy Coats / Capes", function()
for _, nm in ipairs({ "Black Cape", "Pink Coat", "Tomoe Ring" }) do
invoke("BuyItem", nm)
task.wait(0.5)
end
end)
end
addHeader(gamesP, "MORE TOOLS")
addLabel(gamesP, "Session Stats shows time, levels, kills per hour and Beli gained since you pressed reset. FPS Boost for Farming turns off particles, trails and beams (also new ones) and lowers graphics so a long farm runs smoother. Auto Rejoin teleports you back into the game if you get kicked or disconnected.")
do
local sessLabel = addLabel(gamesP, "Session: starting...")
local function getBeli()
local d = player:FindFirstChild("Data")
local b = d and d:FindFirstChild("Beli")
return b and tonumber(b.Value) or nil
end
local t0, lv0, beli0, kills0 = os.clock(), getLevel(), getBeli(), BF.kills
addAction(gamesP, "Reset Session Stats", function()
t0, lv0, beli0, kills0 = os.clock(), getLevel(), getBeli(), BF.kills
end)
task.spawn(function()
while not unloaded do
task.wait(2)
if sessLabel and sessLabel.Parent then
local secs = math.max(1, os.clock() - t0)
local lv, beli = getLevel(), getBeli()
if lv and not lv0 then lv0 = lv end
if beli and not beli0 then beli0 = beli end
local k = math.max(0, BF.kills - kills0)
sessLabel.Text = string.format("Session %d:%02d | Level %s%s | Kills %d (%d/h) | Beli %s%s",
math.floor(secs / 60), math.floor(secs % 60),
lv and lv0 and (lv - lv0 >= 0 and "+" or "") or "", lv and lv0 and tostring(lv - lv0) or "?",
k, math.floor(k / secs * 3600),
beli and beli0 and (beli - beli0 >= 0 and "+" or "") or "", beli and beli0 and tostring(beli - beli0) or "?")
end
end
end)
end
do
local fpsTok = 0
local fpsConn
local fpsOff = setmetatable({}, { __mode = "k" })
local shadowsWas
local function fpsKill(d)
if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
if d.Enabled then
fpsOff[d] = true
d.Enabled = false
end
end
end
bfToggle(gamesP, "FPS Boost for Farming (no particles / trails)", function()
fpsTok += 1
local my = fpsTok
shadowsWas = Lighting.GlobalShadows
pcall(function() Lighting.GlobalShadows = false end)
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
if fpsConn then fpsConn:Disconnect() end
fpsConn = workspace.DescendantAdded:Connect(fpsKill)
task.spawn(function()
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
if my ~= fpsTok then return end
fpsKill(d)
n += 1
if n % 1500 == 0 then task.wait() end
end
end)
end, function()
fpsTok += 1
if fpsConn then fpsConn:Disconnect() fpsConn = nil end
pcall(function() if shadowsWas ~= nil then Lighting.GlobalShadows = shadowsWas end end)
for d in pairs(fpsOff) do
if d.Parent then pcall(function() d.Enabled = true end) end
fpsOff[d] = nil
end
end)
end
do
local GS = game:GetService("GuiService")
local rjConn
bfToggle(gamesP, "Auto Rejoin if kicked / disconnected", function()
if rjConn then rjConn:Disconnect() end
rjConn = GS.ErrorMessageChanged:Connect(function()
local msg = ""
pcall(function() msg = GS:GetErrorMessage() end)
if msg ~= "" and not unloaded then
task.delay(3, function()
pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
end)
end
end)
end, function()
if rjConn then rjConn:Disconnect() rjConn = nil end
end)
end
addHeader(gamesP, "AUTO REDEEM CODES")
addLabel(gamesP, "Redeems every known working code (2x EXP, Beli, titles) one after another. Codes are one-time per account, so already-used or expired ones are just ignored. Stat refund / reset codes are left out unless you switch them on, because they wipe your stat points. The code list is from the web as of December 2026 and the redeem remote is my best guess, so check the console (F9) if nothing happens.")
do
local CODES = {
"EASTEREXP", "SUB2GAMERROBOT_EXP1", "LIGHTNINGABUSE", "Axiore", "Bluxxy", "Enyu_is_Pro", "JCWK", "NEWJCWK",
"kittgaming", "Magicbus", "Starcodeheo", "StrawHatMaine", "Sub2CaptainMaui", "Sub2Daigrock", "Sub2Fer999",
"Sub2NoobMaster123", "SUB2NOOBMASTER123", "Sub2OfficialNoobie", "TantaiGaming", "TheGreatAce", "THEGREATACE",
"1lostadmin ", "Fudd10", "Fudd10_v2", "Bignews", "BIGNEWS", "Chandler",
}
local RESET_CODES = { "SUB2GAMERROBOT_RESET1", "KITT_RESET", "Sub2UncleKizaru" }
local redeeming = false
local function redeemAll()
if redeeming then return end
local rem = RS:FindFirstChild("Remotes")
local rf = rem and rem:FindFirstChild("Redeem")
if not rf then
if MOB.toast then MOB.toast("Couldn't find the Redeem remote", Color3.fromRGB(255, 200, 120)) end
return
end
redeeming = true
task.spawn(function()
local list = {}
for _, c in ipairs(CODES) do table.insert(list, c) end
if BF.redeemResets then
for _, c in ipairs(RESET_CODES) do table.insert(list, c) end
end
local tried, ok = 0, 0
for _, code in ipairs(list) do
if unloaded then break end
local res
local good = pcall(function()
if rf:IsA("RemoteFunction") then res = rf:InvokeServer(code) else rf:FireServer(code) end
end)
tried += 1
local txt = tostring(res)
if good and not (lowerHas(txt, "invalid") or lowerHas(txt, "expired") or lowerHas(txt, "already")) then ok += 1 end
task.wait(0.7)
end
redeeming = false
if MOB.toast then MOB.toast("Tried " .. tried .. " codes (" .. ok .. " not rejected)", ACCENT) end
end)
end
local didAuto = false
bfToggle(gamesP, "Auto Redeem All Codes (once when the menu loads)", function()
if didAuto then return end
didAuto = true
task.delay(4, redeemAll)
end, function() end, true, true)
bfToggle(gamesP, "Include stat reset codes (WIPES your stat points)", function()
BF.redeemResets = true
end, function()
BF.redeemResets = false
end, false, true)
addAction(gamesP, "Redeem All Codes Now", redeemAll)
end
if getSea() >= 2 then
addHeader(gamesP, "AUTO RAID (SEA 2 / SEA 3)")
addLabel(gamesP, "Picks your chip, flies to the raid button, starts a raid, then clears every island in order (it uses the Auto Grind fighting engine) and starts the next raid when it ends. Raid chips cost fragments or Beli, so it needs enough of those. It takes over from Auto Quest / Auto Grind while it is on. The raid remote and map names are my best guess for the current game version, so it may need a fix after an update.")
local CHIPS = { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble", "Magma", "Human: Buddha", "Sand", "Bird: Phoenix", "Dough" }
BF.chip = math.clamp(math.floor(tonumber(isBF and CFG.chip or nil) or 1), 1, #CHIPS)
local raidStatus = addLabel(gamesP, "Auto Raid: off")
local function setRaid(t)
if raidStatus and raidStatus.Parent then raidStatus.Text = "Auto Raid: " .. t end
end
local chipBtn
chipBtn = addAction(gamesP, "Raid Chip: " .. CHIPS[BF.chip] .. " (tap to change)", function()
BF.chip = BF.chip % #CHIPS + 1
CFG.chip = BF.chip
cfgSave()
chipBtn.Text = "Raid Chip: " .. CHIPS[BF.chip] .. " (tap to change)"
chipBtn:SetAttribute("S", string.lower(chipBtn.Text))
end)
local raidTok, raidGrind = 0, false
local function raidIslands()
local out = {}
local wo = workspace:FindFirstChild("_WorldOrigin")
local loc = wo and wo:FindFirstChild("Locations")
if loc then
for n = 1, 5 do
local p = loc:FindFirstChild("Island " .. n)
if p then
local pos
if p:IsA("BasePart") then pos = p.Position elseif p:IsA("Model") then pos = p:GetPivot().Position end
if pos then out[n] = pos end
end
end
end
return out
end
local function enemiesNear(pos, range)
local c = 0
local ef = workspace:FindFirstChild("Enemies")
if ef then
for _, m in ipairs(ef:GetChildren()) do
local h = m:FindFirstChildOfClass("Humanoid")
local r = m:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 and (r.Position - pos).Magnitude <= range then c += 1 end
end
end
return c
end
local function glideTo(pos, my, stopDist, abortOnTarget)
local t0 = os.clock()
while my == raidTok and not unloaded and os.clock() - t0 < 60 do
local dt = RunService.Heartbeat:Wait()
local ch = player.Character
local r = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if not r or not hum or hum.Health <= 0 then return false end
if abortOnTarget and BF.target ~= "-" then return true end
local d = pos - r.Position
if d.Magnitude <= (stopDist or 6) then return true end
local step = BF.travel * dt
local np = d.Magnitude <= step and pos or (r.Position + d.Unit * step)
for _, bp in ipairs(ch:GetDescendants()) do
if bp:IsA("BasePart") then bp.CanCollide = false end
end
r.CFrame = CFrame.new(np) * r.CFrame.Rotation
r.AssemblyLinearVelocity = Vector3.zero
end
return false
end
local function startRaid(my)
setRaid("selecting chip " .. CHIPS[BF.chip])
invoke("RaidsNpc", "Select", CHIPS[BF.chip])
task.wait(1)
local map = workspace:FindFirstChild("Map")
local sw = map and map:FindFirstChild("RaidSummon2", true)
local cd = sw and sw:FindFirstChildWhichIsA("ClickDetector", true)
if not cd then
setRaid("can't find the raid button on the map")
return false
end
local part = cd.Parent
if part and part:IsA("BasePart") then
setRaid("flying to the raid button")
glideTo(part.Position + Vector3.new(0, 4, 0), my, 8)
end
if my ~= raidTok then return false end
if not fireclickdetector then
setRaid("your executor has no fireclickdetector")
return false
end
setRaid("starting the raid")
pcall(fireclickdetector, cd)
return true
end
BF.raidTog = bfToggle(gamesP, "Auto Raid (start + clear all islands)", function()
if questT and questT.on then questT.set(false) end
if BF.grind and not raidGrind then grindStop() end
raidTok += 1
local my = raidTok
task.spawn(function()
local lastTry, idle, lastIsland = 0, 0, 1
while my == raidTok and not unloaded do
task.wait(0.5)
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if hum and root and hum.Health > 0 and not ghostChar then
local isl = raidIslands()
local anyEnemy = false
local pick
for n = 1, 5 do
if isl[n] and enemiesNear(isl[n], 450) > 0 then
anyEnemy = true
pick = pick or n
end
end
if anyEnemy then idle = 0 else idle += 0.5 end
if next(isl) ~= nil and idle < 60 then
if not BF.grind then
BF.questMob, BF.questPos = nil, nil
grindStart()
raidGrind = true
end
local n = pick or lastIsland
if not isl[n] then
for k = 1, 5 do if isl[k] then n = k break end end
end
lastIsland = n
setRaid("in raid, island " .. n .. (anyEnemy and " (fighting)" or " (waiting for mobs)"))
if BF.target == "-" and isl[n] and (isl[n] - root.Position).Magnitude > 120 then
glideTo(isl[n] + Vector3.new(0, 30, 0), my, 60, true)
end
else
if raidGrind then
grindStop()
raidGrind = false
end
if os.clock() - lastTry > 25 then
lastTry = os.clock()
idle = 0
if startRaid(my) then
for _ = 1, 24 do
task.wait(0.5)
if my ~= raidTok or next(raidIslands()) ~= nil then break end
end
end
else
setRaid("waiting before the next try")
end
end
end
end
end)
end, function()
raidTok += 1
if raidGrind then
grindStop()
raidGrind = false
end
setRaid("off")
end)
end
if BF.raidTog then BF.raidTog.keepAlive = true end
addHeader(gamesP, "SAVED SETTINGS")
addLabel(gamesP, store.persistent
and "Every switch, stepper and weapon / sky-area choice in the Blox Fruits section is saved to HehHehMenu_data.json and comes back next time. Switches for bots (Auto Quest, Grind, Aura, Chest...) only turn back on by themselves while the restore switch below is ON. Pressing STOP ALL GAME BOTS also saves those bots as off."
or "Your executor has no writefile, so settings only last until you leave the game.")
do
local rt = addToggle(gamesP, "Restore my Blox Fruits switches on load", function()
restoreOn = true
store.set("bfRestore", true)
end, function()
restoreOn = false
store.set("bfRestore", false)
end)
if restoreOn then task.delay(1, function() pcall(rt.set, true) end) end
table.insert(MOB.keepOn, rt)
end
addAction(gamesP, "Clear saved Blox Fruits settings (rejoin to apply)", function()
for k in pairs(CFG) do CFG[k] = nil end
cfgTok += 1
store.set("bfCfg", CFG)
if MOB.toast then MOB.toast("Saved Blox Fruits settings cleared", ACCENT) end
end)
end)
if not okBF then
MOB.dev.warn("[HehHehMenu] Blox Fruits tools failed to load: " .. tostring(errBF))
pcall(function() addLabel(gamesP, "Blox Fruits tools hit an error while loading: " .. tostring(errBF)) end)
end
end)()
task.wait()
;(function()
local okB, errB = pcall(function()
local RS = game:GetService("ReplicatedStorage")
addGameBanner(gamesP, "BEE SWARM SIMULATOR", true)
local GS = MOB.GS
GS.key = "BSS"
local function inBSS()
return game.PlaceId == 1537690962
or (workspace:FindFirstChild("FlowerZones") ~= nil and workspace:FindFirstChild("Honeycombs") ~= nil)
end
addLabel(gamesP, inBSS()
and "Detected: Bee Swarm Simulator. Auto Farm collects pollen in the field you pick, converts it at your hive when your bag is nearly full and grabs tokens. Auto Quest visits the bear you pick, tries to accept / hand in the quest, and moves the farm to the field the quest asks for. Remote and menu names are from memory of the game, so some steps may need tweaking after an update. HIVE AUTOMATION (below) buys gear and eggs, places bees and rolls Royal Jelly until your hive is the color you pick."
or "This does not look like Bee Swarm Simulator (no FlowerZones / Honeycombs), so these tools won't do anything here.")
local B = {
farm = false, tok = 0, pause = false, field = "Sunflower Field",
convert = true, convertAt = 98, tokens = true, claim = true,
travel = 100, wander = 45, swing = 0.1, inField = false, converting = false, lastEquipCheck = 0, clickMode = "Auto", swings = 0, toolName = nil, pressHoney = function() return false end, vim = nil, blindConvert = 120,
questOn = false, qTok = 0, qEvery = 90, bear = "Black Bear",
state = "off", qState = "off",
}
local bStatus, qStat, farmT, questT, fieldDD
local function setB(t)
if t then B.state = t end
if bStatus and bStatus.Parent then bStatus.Text = "Bee Farm: " .. B.state end
end
local function qSet(t)
B.qState = t
if qStat and qStat.Parent then qStat.Text = "Bee Quest: " .. t end
end
local function addDropdown(page, title, options, default, onPick)
local cur = default
local main, optBtns, open = nil, {}, false
local gsReg
if GS.key and page == GS.page then gsReg = { key = GS.key, id = GS.id("d", title), kind = "d" } end
local function label() main.Text = title .. ": " .. cur .. "   (tap to change)" end
main = addAction(page, title, function()
open = not open
for _, b in ipairs(optBtns) do b.Visible = open end
end)
label()
for _, o in ipairs(options) do
local b = addAction(page, "      " .. o, function()
cur = o
label()
open = false
for _, x in ipairs(optBtns) do x.Visible = false end
onPick(o)
if gsReg then GS.put(gsReg, o) end
end)
b.Visible = false
table.insert(optBtns, b)
end
if gsReg then
GS.add(gsReg, function(o)
if table.find(options, o) then
cur = o
label()
open = false
for _, x in ipairs(optBtns) do x.Visible = false end
onPick(o)
end
end)
end
return {
get = function() return cur end,
set = function(o)
cur = o
label()
end,
}
end
local function fire(name, ...)
local e = RS:FindFirstChild("Events")
local r = e and e:FindFirstChild(name)
if r and r:IsA("RemoteEvent") then
local a = { ... }
pcall(function() r:FireServer(table.unpack(a)) end)
return true
end
return false
end
local function pollen()
local cs = player:FindFirstChild("CoreStats")
local p = cs and cs:FindFirstChild("Pollen")
local c = cs and cs:FindFirstChild("Capacity")
local pv = p and tonumber(p.Value)
local cv = c and tonumber(c.Value)
if not cv or cv <= 0 then
local ch = player.Character
local lbl = ch and ch:FindFirstChild("ProgressLabel", true)
if lbl and lbl:IsA("TextLabel") then
local txt = string.gsub(lbl.Text, ",", "")
local a, b = string.match(txt, "(%d+%.?%d*)%s*/%s*(%d+%.?%d*)")
if b then cv = tonumber(b) end
if not pv and a then pv = tonumber(a) end
end
end
return pv, cv
end
local DEFAULT_FIELDS = {
"Sunflower Field", "Dandelion Field", "Mushroom Field", "Blue Flower Field", "Clover Field", "Spider Field",
"Bamboo Field", "Strawberry Field", "Pineapple Patch", "Stump Field", "Cactus Field", "Pumpkin Patch",
"Pine Tree Forest", "Rose Field", "Mountain Top Field", "Coconut Field", "Pepper Patch",
}
local function fieldList()
local fz = workspace:FindFirstChild("FlowerZones")
if fz then
local out = {}
for _, c in ipairs(fz:GetChildren()) do
if c:IsA("BasePart") then table.insert(out, c.Name) end
end
table.sort(out)
if #out > 0 then return out end
end
return DEFAULT_FIELDS
end
local function fieldPart(name)
local fz = workspace:FindFirstChild("FlowerZones")
return fz and fz:FindFirstChild(name)
end
local function groundY(x, y, z)
local ign = {}
if player.Character then table.insert(ign, player.Character) end
for _, n in ipairs({ "Collectibles", "Particles" }) do
local f = workspace:FindFirstChild(n)
if f then table.insert(ign, f) end
end
local gy
pcall(function()
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ign
local r = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -60, 0), rp)
if r then gy = r.Position.Y end
end)
return gy
end
local function fieldPoint(part)
local s = part.Size
local rx, rz = (math.random() - 0.5) * s.X * 0.85, (math.random() - 0.5) * s.Z * 0.85
local p = part.CFrame * Vector3.new(rx, 0, rz)
local gy = groundY(p.X, part.Position.Y + 6, p.Z) or part.Position.Y
return Vector3.new(p.X, gy + 3, p.Z)
end
local function myHive()
local hc = workspace:FindFirstChild("Honeycombs")
if not hc then return nil end
for _, h in ipairs(hc:GetChildren()) do
local o = h:FindFirstChild("Owner")
if o and o.Value == player then return h end
end
return nil
end
local function claimHive()
local hc = workspace:FindFirstChild("Honeycombs")
if not hc or myHive() then return end
for i, h in ipairs(hc:GetChildren()) do
local o = h:FindFirstChild("Owner")
if o and o.Value == nil then
local id = h:FindFirstChild("HiveID")
fire("ClaimHive", id and id.Value or i)
task.wait(1)
if myHive() then return end
end
end
end
local function hivePos()
local function fromVal(v)
if v and v:IsA("CFrameValue") then
local ok, cf = pcall(function() return v.Value end)
if ok and cf then return cf.Position + Vector3.new(0, 3, 0) end
elseif v and v:IsA("BasePart") then
return v.Position + Vector3.new(0, 4, 0)
end
return nil
end
local p = fromVal(player:FindFirstChild("SpawnPos"))
if p then return p end
local h = myHive()
if not h then return nil end
p = fromVal(h:FindFirstChild("SpawnPos"))
if p then return p end
local ok, cf = pcall(function() return h:GetPivot() end)
if ok then return cf.Position + Vector3.new(0, 6, 0) end
return nil
end
local function glideTo(pos, speed, alive, onTick, maxT)
local t0 = os.clock()
local parts, partsAt = {}, 0 -- cached so we don't scan the whole character every frame
while alive() and os.clock() - t0 < (maxT or 120) do
local dt = RunService.Heartbeat:Wait()
local ch = player.Character
local r = ch and ch:FindFirstChild("HumanoidRootPart")
if not r then return false end
local d = pos - r.Position
if d.Magnitude < 2.5 then return true end
if os.clock() - partsAt > 0.5 then
partsAt = os.clock()
parts = {}
for _, p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then table.insert(parts, p) end
end
end
for _, p in ipairs(parts) do
if p.Parent then p.CanCollide = false end
end
local step = speed * dt
local np = (d.Magnitude <= step) and pos or (r.Position + d.Unit * step)
r.CFrame = CFrame.new(np) * r.CFrame.Rotation
r.AssemblyLinearVelocity = Vector3.zero
if onTick then onTick(dt) end
end
return false
end
B.rank = { Scooper = 0, Rake = 1, Clippers = 2, Magnet = 3, Vacuum = 4, ["Super-Scooper"] = 5, Pulsar = 6, ["Electro-Magnet"] = 7, Scissors = 8, ["Honey Dipper"] = 9, ["Bubble Wand"] = 10, Scythe = 11, ["Golden Rake"] = 12 }
local function bestTool(ch)
local best, br = nil, -1
local function scan(c)
if not c then return end
for _, t in ipairs(c:GetChildren()) do
if t:IsA("Tool") then
local r = B.rank[t.Name] or 0.5
if r > br then best, br = t, r end
end
end
end
scan(player:FindFirstChildOfClass("Backpack"))
scan(ch)
return best, br
end
pcall(function() B.vim = game:GetService("VirtualInputManager") end)
local function useTool(ch)
local tool = ch:FindFirstChildOfClass("Tool")
if not tool then
local hum = ch:FindFirstChildOfClass("Humanoid")
local best = bestTool(ch)
if hum and best then
pcall(function() hum:EquipTool(best) end)
tool = best
end
end
if tool then
B.toolName = tool.Name
local ce = tool:FindFirstChild("ClickEvent", true)
if ce and ce:IsA("RemoteEvent") then pcall(function() ce:FireServer() end) end
pcall(function() tool:Activate() end)
end
fire("ToolCollect")
B.swings += 1
if B.clickMode == "Auto + screen click" and B.vim then
pcall(function()
local cam = workspace.CurrentCamera
local vs = cam and cam.ViewportSize or Vector2.new(800, 600)
local x, y = vs.X * 0.5, vs.Y * 0.18
B.vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
B.vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
end)
end
end
local function nearestToken(pos, maxD, bad)
local col = workspace:FindFirstChild("Collectibles")
if not col then return nil end
local best, bd = nil, maxD
for _, t in ipairs(col:GetChildren()) do
if t:IsA("BasePart") and (bad[t] or 0) < os.clock() then
local d = (t.Position - pos).Magnitude
if d < bd then best, bd = t, d end
end
end
return best
end
local function farmLoop(my)
local function running() return my == B.tok and B.farm and not unloaded end
local function alive() return running() and not B.pause end
local badTok = {}
local lastPol, lastGain, lastConv = nil, os.clock(), os.clock()
B.inField = false
-- separate swing thread: keeps collecting no matter what the movement loop is doing
task.spawn(function()
while running() do
if not B.pause and not B.converting then
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if ch and hum and hum.Health > 0 then pcall(useTool, ch) end
end
task.wait(math.max(B.swing, 0.03))
end
B.inField = false
end)
while running() do
task.wait(0.05)
if B.pause then
B.inField = false
task.wait(0.2)
else
local ch = player.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if root and hum and hum.Health > 0 then
if B.claim and not myHive() then claimHive() end
local pol, cap = pollen()
local hp = hivePos()
if pol and (not lastPol or pol > lastPol + 0.5) then lastGain = os.clock() end
lastPol = pol
local due = pol and cap and cap > 0 and pol >= cap * B.convertAt / 100
if (not pol or not cap) and os.clock() - lastConv > B.blindConvert then due = true end -- can't read the bag: convert on a timer
if B.convert and hp and due then
B.inField = false
B.converting = true
setB("going to hive" .. (pol and (" (" .. math.floor(pol) .. "/" .. math.floor(cap or 0) .. ")") or ""))
if glideTo(hp, B.travel, alive) then
task.wait(0.6)
local start = pol
local t0, lastTry, tries = os.clock(), 0, 0
setB("converting pollen")
while alive() and os.clock() - t0 < 150 do
local rr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
if rr and (rr.Position - hp).Magnitude > 12 then glideTo(hp, B.travel, alive, nil, 15) end
local p2 = pollen()
if p2 and ((cap and p2 <= cap * 0.02) or p2 <= 1) then break end
if not p2 and os.clock() - t0 > 25 then break end
if p2 and start and p2 < start - 1 then
start = p2
lastTry = os.clock()
setB("converting pollen (" .. math.floor(p2) .. "/" .. math.floor(cap or 0) .. ")")
elseif os.clock() - lastTry > 3 then
lastTry = os.clock()
tries += 1
if tries % 2 == 1 then
fire("PlayerHiveCommand", "ToggleHoneyMaking")
else
B.pressHoney()
end
end
task.wait(0.5)
end
task.wait(0.3)
end
B.converting = false
lastConv, lastGain = os.clock(), os.clock()
else
local fname = B.field
local part = fieldPart(fname)
if not part then
B.inField = false
setB("field '" .. fname .. "' not found, pick another")
task.wait(1)
else
local center = Vector3.new(part.Position.X, (groundY(part.Position.X, part.Position.Y + 6, part.Position.Z) or part.Position.Y) + 3, part.Position.Z)
local radius = math.max(part.Size.X, part.Size.Z) / 2
local flat = Vector3.new(root.Position.X - center.X, 0, root.Position.Z - center.Z).Magnitude
if flat > radius + 15 then
B.inField = false
setB("flying to " .. fname)
glideTo(center, B.travel, alive)
lastGain = os.clock()
else
B.inField = true
local target
if B.tokens then
local tk = nearestToken(root.Position, 45, badTok)
if tk then
local fd = Vector3.new(tk.Position.X - center.X, 0, tk.Position.Z - center.Z).Magnitude
if fd > radius + 12 then
badTok[tk] = os.clock() + 30 -- token is outside the field, ignore it
else
target = tk
end
end
end
local pt = pol and cap and (" (" .. math.floor(pol) .. "/" .. math.floor(cap) .. ")") or ""
if pol and cap and pol < cap * 0.995 and os.clock() - lastGain > 20 then
-- bag isn't filling: re-equip the best collector and re-centre on the field
setB("no pollen coming in, re-centering on the field")
lastGain = os.clock()
glideTo(center, B.travel, alive, nil, 20)
elseif target then
setB("grabbing a token" .. pt)
glideTo(target.Position + Vector3.new(0, 1, 0), B.wander * 1.6, alive, nil, 3)
if target.Parent then badTok[target] = os.clock() + 20 end
else
setB("farming " .. fname .. pt .. " [" .. (B.toolName or "no tool") .. ", " .. B.swings .. " swings]")
glideTo(fieldPoint(part), B.wander, alive, nil, 6)
end
end
end
end
else
B.inField = false
B.converting = false
setB("waiting for your character")
task.wait(1)
end
end
end
B.inField = false
end
local Q = {}
local BEAR_POS = {
["Black Bear"] = Vector3.new(-258.1, 5, 299.7), ["Brown Bear"] = Vector3.new(282, 46, 236),
["Panda Bear"] = Vector3.new(106.3, 35, 50.1), ["Polar Bear"] = Vector3.new(-106, 119, -77),
["Science Bear"] = Vector3.new(267, 103, 20), ["Mother Bear"] = Vector3.new(-183.9, 5.6, 83.5),
["Spirit Bear"] = Vector3.new(-363.9, 105.3, 485.9),
}
local BEARS = { "Black Bear", "Brown Bear", "Mother Bear", "Panda Bear", "Science Bear", "Polar Bear", "Dapper Bear", "Spirit Bear", "Gummy Bear", "Robo Bear", "Bucko Bee", "Riley Bee" }
local FIELD_WORDS = { "Sunflower", "Dandelion", "Mushroom", "Blue Flower", "Clover", "Spider", "Bamboo", "Strawberry", "Pineapple", "Stump", "Cactus", "Pumpkin", "Pine Tree", "Rose", "Mountain Top", "Coconut", "Pepper" }
local MOB_FIELD = { ladybug = "Clover Field", rhino = "Clover Field", spider = "Spider Field", mantis = "Pine Tree Forest", scorpion = "Rose Field" }
local COLOR_FIELDS = {
red = { "Mushroom Field", "Strawberry Field", "Rose Field" },
blue = { "Blue Flower Field", "Bamboo Field", "Pine Tree Forest" },
white = { "Sunflower Field", "Dandelion Field", "Pineapple Patch" },
}
local DIALOG_STRONG = { "accept", "complete", "claim", "turn in", "hand in", "thank" }
local DIALOG_WEAK = { "next", "continue", "okay", "sure", "yes", "got it", "let's go", "i'll", ">" }
local function resolveField(word)
local w = string.lower(word)
for _, n in ipairs(fieldList()) do
if string.sub(string.lower(n), 1, #w) == w then return n end
end
return nil
end
local function pickFrom(list)
for _, n in ipairs(list) do
local f = resolveField(n)
if f then return f end
end
return nil
end
local function underName(d, names)
local o = d.Parent
while o and o ~= game do
local n = string.lower(o.Name)
for _, w in ipairs(names) do
if string.find(n, w, 1, true) then return true end
end
o = o.Parent
end
return false
end
local function shown(d)
local o = d
while o and o ~= game do
if o:IsA("GuiObject") and not o.Visible then return false end
if o:IsA("LayerCollector") and not o.Enabled then return false end
o = o.Parent
end
return true
end
-- reads your quest text (also works when the Quests menu is closed) and returns the field to farm + the line it read
local function questScan()
local pg = player:FindFirstChild("PlayerGui")
if not pg then return nil, nil end
local colorHit, mobHit, txtHit
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("TextLabel") and #d.Text > 6 and #d.Text < 160 and not d:IsDescendantOf(gui) and shown(d) then
local t = d.Text
local lt = string.lower(t)
if string.find(lt, "collect", 1, true) or string.find(lt, "defeat", 1, true) or string.find(lt, "kill", 1, true) then
for _, w in ipairs(FIELD_WORDS) do
if string.find(t, w, 1, true) then
local f = resolveField(w)
if f then return f, t end
end
end
if not colorHit then
if string.find(lt, "red pollen", 1, true) then colorHit = "red"
elseif string.find(lt, "blue pollen", 1, true) then colorHit = "blue"
elseif string.find(lt, "white pollen", 1, true) then colorHit = "white" end
if colorHit then txtHit = t end
end
if not mobHit then
for k, fname in pairs(MOB_FIELD) do
if string.find(lt, k, 1, true) then
mobHit = fname
txtHit = txtHit or t
break
end
end
end
end
end
end
if colorHit then
local f = pickFrom(COLOR_FIELDS[colorHit])
if f then return f, txtHit end
end
if mobHit then
local f = pickFrom({ mobHit })
if f then return f, txtHit end
end
return nil, nil
end
local function npcModel(name)
local n = workspace:FindFirstChild("NPCs")
local m = n and n:FindFirstChild(name)
if not m then m = workspace:FindFirstChild(name, true) end
return m
end
-- bears open their quest dialog when you stand on their platform
local function npcStand(m)
local ok, cf = pcall(function() return m:GetPivot() end)
local base = ok and cf.Position or nil
local plat
for _, d in ipairs(m:GetDescendants()) do
if d:IsA("BasePart") then
local nm = string.lower(d.Name)
if nm == "platform" or nm == "circle" then
if not plat or (base and math.abs(d.Position.Y - base.Y) < math.abs(plat.Position.Y - base.Y)) then plat = d end
end
end
end
local x, z, y0
if plat then
x, z, y0 = plat.Position.X, plat.Position.Z, plat.Position.Y
elseif base then
x, z, y0 = base.X, base.Z + 5, base.Y
else
return nil, nil
end
-- find the real ground under the platform (ignores the bear's own parts and tall invisible hitboxes)
local ignore = {}
if player.Character then table.insert(ignore, player.Character) end
for _, d in ipairs(m:GetDescendants()) do
if d:IsA("BasePart") and d ~= plat then table.insert(ignore, d) end
end
local gy
pcall(function()
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ignore
local r = workspace:Raycast(Vector3.new(x, (base and base.Y or y0) + 8, z), Vector3.new(0, -90, 0), rp)
if r then gy = r.Position.Y end
end)
return Vector3.new(x, (gy or y0) + 3, z), plat
end
local function interact(model)
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("ProximityPrompt") then
pcall(function()
d.HoldDuration = 0
d.RequiresLineOfSight = false
d.MaxActivationDistance = math.max(d.MaxActivationDistance, 40)
end)
if fireproximityprompt then
pcall(fireproximityprompt, d)
else
task.spawn(function() -- phone executors without fireproximityprompt: hold the prompt the normal way
pcall(function()
d:InputHoldBegin()
task.wait(0.15)
d:InputHoldEnd()
end)
end)
end
elseif d:IsA("ClickDetector") and fireclickdetector then
pcall(fireclickdetector, d)
end
end
end
local function clickGui(b, real)
local done = false
pcall(function()
if getconnections then
for _, sig in ipairs({ b.MouseButton1Click, b.Activated }) do
for _, c in ipairs(getconnections(sig)) do
pcall(function() c:Fire() end)
done = true
end
end
elseif firesignal then
firesignal(b.MouseButton1Click)
done = true
end
end)
if B.vim and (real or not done) then
pcall(function()
local inset = game:GetService("GuiService"):GetGuiInset()
local p, sz = b.AbsolutePosition, b.AbsoluteSize
local x, y = p.X + sz.X / 2, p.Y + sz.Y / 2 + inset.Y
B.vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
B.vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
end)
end
end
local function pressDialog()
local pg = player:FindFirstChild("PlayerGui")
local n = 0
if not pg then return 0 end
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and shown(d) and d.AbsoluteSize.X > 4 then
local t = ""
if d:IsA("TextButton") then t = string.lower(d.Text) end
if t == "" then
for _, c in ipairs(d:GetDescendants()) do
if c:IsA("TextLabel") and c.Text ~= "" then
t = string.lower(c.Text)
break
end
end
end
local inDlg = underName(d, { "npc", "dialog", "quest" })
local hit = false
for _, w in ipairs(DIALOG_STRONG) do
if string.find(t, w, 1, true) then hit = true break end
end
if not hit and inDlg then
for _, w in ipairs(DIALOG_WEAK) do
if string.find(t, w, 1, true) then hit = true break end
end
if not hit and t == "" then
local nm = string.lower(d.Name)
hit = string.find(nm, "overlay", 1, true) ~= nil or string.find(nm, "dialog", 1, true) ~= nil or string.find(nm, "next", 1, true) ~= nil
end
end
if hit then
clickGui(d, true)
n += 1
end
end
end
return n
end
B.pressHoney = function()
local pg = player:FindFirstChild("PlayerGui")
if not pg then return false end
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and shown(d) then
local t = d:IsA("TextButton") and string.lower(d.Text) or ""
if t == "" then
for _, c in ipairs(d:GetDescendants()) do
if c:IsA("TextLabel") and c.Text ~= "" then
t = string.lower(c.Text)
break
end
end
end
if string.find(t, "make honey", 1, true) and not string.find(t, "stop", 1, true) then
clickGui(d)
return true
end
end
end
return false
end
-- opens the Quests menu (if it is closed) so the quest text can be read, then closes it again
function Q.readQuest()
local f, txt = questScan()
if f then return f, txt end
local pg = player:FindFirstChild("PlayerGui")
if not pg then return nil, nil end
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and shown(d) and not underName(d, { "npc", "dialog" }) then
local t = d:IsA("TextButton") and string.lower(d.Text) or ""
if string.lower(d.Name) == "quests" or t == "quests" then
clickGui(d, true)
task.wait(0.6)
f, txt = questScan()
clickGui(d, true)
return f, txt
end
end
end
return nil, nil
end
local function dumpTbl(t, depth, out, pre)
if depth > 2 then return end
local n = 0
for k, v in pairs(t) do
n += 1
if n > 25 then table.insert(out, pre .. "...") break end
if type(v) == "table" then
table.insert(out, pre .. tostring(k) .. " = {")
dumpTbl(v, depth + 1, out, pre .. "  ")
table.insert(out, pre .. "}")
else
table.insert(out, pre .. tostring(k) .. " = " .. tostring(v))
end
end
end
function Q.debug()
local out = {}
local function add(t) table.insert(out, t) end
add("== HH BSS DEBUG v36 ==")
add("PlaceId " .. game.PlaceId)
local ev = RS:FindFirstChild("Events")
if ev then
local names = {}
for _, e in ipairs(ev:GetChildren()) do table.insert(names, e.Name .. "(" .. string.sub(e.ClassName, 1, 2) .. ")") end
add("Events: " .. table.concat(names, ", "))
else
add("no ReplicatedStorage.Events")
end
local sp = player:FindFirstChild("SpawnPos")
add("player.SpawnPos: " .. (sp and sp.ClassName or "none"))
local hp = hivePos()
add("hivePos: " .. tostring(hp))
local pp, cc = pollen()
add("pollen " .. tostring(pp) .. " / " .. tostring(cc))
local pl = player.Character and player.Character:FindFirstChild("ProgressLabel", true)
add("ProgressLabel: " .. (pl and pl.Text or "none"))
local fz = fieldPart(B.field)
add("field " .. B.field .. ": " .. (fz and (tostring(fz.Position) .. " size " .. tostring(fz.Size)) or "not found"))
local h = myHive()
add("hive: " .. (h and h.Name or "none"))
if h then
for _, c in ipairs(h:GetChildren()) do add("  hive." .. c.Name .. " [" .. c.ClassName .. "]") end
end
local m = npcModel(B.bear)
add("NPC " .. B.bear .. ": " .. (m and m:GetFullName() or "not found"))
if m then
for _, d in ipairs(m:GetDescendants()) do
if d:IsA("BasePart") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
add("  " .. d.Name .. " [" .. d.ClassName .. "]" .. (d:IsA("BasePart") and (" pos " .. tostring(d.Position) .. " size " .. tostring(d.Size)) or ""))
end
end
local sp2, plat = npcStand(m)
add("stand point: " .. tostring(sp2) .. " platform: " .. (plat and plat.Name or "none"))
end
local tl = {}
local bp = player:FindFirstChildOfClass("Backpack")
for _, c in ipairs({ bp, player.Character }) do
if c then
for _, t in ipairs(c:GetChildren()) do
if t:IsA("Tool") then
local kids = {}
for _, k in ipairs(t:GetChildren()) do table.insert(kids, k.Name) end
table.insert(tl, t.Name .. "{" .. table.concat(kids, ",") .. "}")
end
end
end
end
add("tools: " .. table.concat(tl, " | "))
local pg = player:FindFirstChild("PlayerGui")
if pg then
local n = 0
for _, d in ipairs(pg:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and #d.Text < 120 and shown(d) and not d:IsDescendantOf(gui) then
n += 1
if n > 150 then break end
add("  UI " .. string.sub(d.ClassName, 1, 6) .. " " .. (d:GetFullName():gsub("^.-PlayerGui%.", "")) .. ": " .. d.Text)
end
end
end
pcall(function()
local c = RS:FindFirstChild("ClientStatCache")
if c then
local st = require(c):Get()
local keys = {}
for k in pairs(st) do table.insert(keys, tostring(k)) end
add("stat keys: " .. table.concat(keys, ", "))
if type(st.Quests) == "table" then
add("Quests = {")
dumpTbl(st.Quests, 1, out, "  ")
add("}")
end
end
end)
local txt = table.concat(out, "\n")
local ok = false
if setclipboard then ok = pcall(setclipboard, txt) end
pcall(function() if writefile then writefile("HH_BSS_debug.txt", txt) end end)
qSet("debug report " .. (ok and "copied to clipboard" or "saved to HH_BSS_debug.txt") .. " (" .. #out .. " lines)")
print(txt)
end
-- ===== AUTO QUEST v29: takes a quest when you have none, farms its field, turns it in when it is done, then takes the next one =====
Q.GIVE_WORDS = { "givequest", "acceptquest", "startquest", "getquest", "takequest" }
Q.DONE_WORDS = { "completequest", "turninquest", "claimquest", "finishquest", "handinquest" }
Q.BAD_WORDS = { "abandon", "cancel", "delete", "remove", "reset", "quit", "decline", "skip", "reroll", "refresh" }
Q.TASK_WORDS = { "collect", "defeat", "kill", "feed", "use ", "make ", "hatch", "gather", "deliver", "bring", "find", "win", "score", "reach", "convert", "play", "explore" }
Q.busy = false
-- every quest related remote the game actually has (names are looked up, not guessed)
function Q.remotes(words)
local out = {}
local ev = RS:FindFirstChild("Events")
if not ev then return out end
for _, r in ipairs(ev:GetChildren()) do
if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then
local n = string.lower(r.Name)
local bad = false
for _, w in ipairs(Q.BAD_WORDS) do
if string.find(n, w, 1, true) then bad = true break end
end
if not bad then
for _, w in ipairs(words) do
if string.find(n, w, 1, true) then
table.insert(out, r)
break
end
end
end
end
end
return out
end
function Q.send(r, ...)
local a = table.pack(...)
task.spawn(function() -- never blocks the bot, even if the server never answers
pcall(function()
if r:IsA("RemoteFunction") then
r:InvokeServer(table.unpack(a, 1, a.n))
else
r:FireServer(table.unpack(a, 1, a.n))
end
end)
end)
end
function Q.stat()
local c = RS:FindFirstChild("ClientStatCache")
if not c then return nil end
local ok, st = pcall(function() return require(c):Get() end)
if ok and type(st) == "table" then return st end
return nil
end
function Q.activeNames()
local out = {}
local st = Q.stat()
local qs = st and st.Quests
if type(qs) == "table" then
for k, v in pairs(qs) do
if #out >= 8 then break end
if type(v) == "table" and type(v.Name) == "string" then
table.insert(out, v.Name)
elseif type(k) == "string" then
table.insert(out, k)
elseif type(v) == "string" then
table.insert(out, v)
end
end
end
return out
end
function Q.fireWords(words)
local names = (words == Q.DONE_WORDS) and Q.activeNames() or {}
local sent = 0
for _, r in ipairs(Q.remotes(words)) do
Q.send(r, B.bear)
sent += 1
for _, qn in ipairs(names) do
Q.send(r, qn)
sent += 1
end
task.wait()
end
return sent
end
function Q.menuBtn()
local pg = player:FindFirstChild("PlayerGui")
if not pg then return nil end
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and shown(d) and not underName(d, { "npc", "dialog" }) then
local t = d:IsA("TextButton") and string.lower(d.Text) or ""
if string.lower(d.Name) == "quests" or t == "quests" then return d end
end
end
return nil
end
-- reads what the quest menu / tracker says: do I have a quest, is it finished, which field does it want
function Q.uiScan()
local r = { has = false, done = false, field = nil, text = nil }
local pg = player:FindFirstChild("PlayerGui")
if not pg then return r end
local progAll, progDone = 0, 0
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("TextLabel") then
local t = d.Text
if #t > 5 and #t < 200 and not d:IsDescendantOf(gui) then
local lt = string.lower(t)
local isTask = false
for _, w in ipairs(Q.TASK_WORDS) do
if string.find(lt, w, 1, true) then isTask = true break end
end
local isDone = (string.find(lt, "complete", 1, true) or string.find(lt, "turn in", 1, true) or string.find(lt, "return to", 1, true) or string.find(lt, "hand in", 1, true) or string.find(lt, "claim", 1, true))
and not string.find(lt, "incomplete", 1, true) and not string.find(lt, "not complete", 1, true)
local a, b = string.match(t, "([%d,%.]+)%s*/%s*([%d,%.]+)")
local pct = string.match(t, "(%d+)%%")
if (isTask or isDone or a or pct) and shown(d) and underName(d, { "quest" }) and not underName(d, { "npc", "dialog" }) then
if isTask then
r.has = true
r.text = r.text or t
end
if isDone then r.done = true end
if a and b then
local na, nb = tonumber((string.gsub(a, ",", ""))), tonumber((string.gsub(b, ",", "")))
if na and nb and nb > 0 then
progAll += 1
if na >= nb then progDone += 1 end
end
elseif pct then
progAll += 1
if tonumber(pct) >= 100 then progDone += 1 end
end
end
end
end
end
if progAll > 0 and progDone == progAll then r.done = true end
return r
end
function Q.snapshot(full)
local r = Q.uiScan()
local f, txt = questScan()
if f then
r.field, r.has = f, true
r.text = r.text or txt
end
if not r.has and full then -- quest menu closed? open it for a moment, read it, close it
local b = Q.menuBtn()
if b then
clickGui(b, true)
task.wait(0.7)
local r2 = Q.uiScan()
local f2, t2 = questScan()
if f2 then
r2.field, r2.has = f2, true
r2.text = r2.text or t2
end
clickGui(b, true)
r = r2
end
end
if not r.has then
local st = Q.stat()
local qs = st and st.Quests
if type(qs) == "table" and next(qs) ~= nil then r.has = true end
end
return r
end
-- stand on the bear's platform, press its prompt and every dialog button until nothing new shows up
function Q.talk(model, plat, root, alive2)
local function touch()
if plat and firetouchinterest then
pcall(firetouchinterest, root, plat, 0)
task.wait(0.1)
pcall(firetouchinterest, root, plat, 1)
end
if model then interact(model) end
end
touch()
local idle, hit = 0, false
for _ = 1, 14 do
if not alive2() then break end
task.wait(0.7)
if pressDialog() > 0 then
idle = 0
hit = true
else
idle += 1
if idle == 3 and not hit then touch() end
if idle >= (hit and 3 or 6) then break end
end
end
return hit
end
-- one trip to the bear: hand in a finished quest, take the next one, report what the quest menu says afterwards
function Q.visit(alive2)
local ch = player.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
local model = npcModel(B.bear)
local pos, plat
if model then pos, plat = npcStand(model) end
local known = BEAR_POS[B.bear]
if known and (not pos or (pos - known).Magnitude > 80) then pos, plat = known, nil end
if not (root and pos) then
qSet("can't find " .. B.bear .. " on this map")
return nil
end
qSet("walking to " .. B.bear)
if not glideTo(pos, B.travel, alive2, nil, 90) then
qSet("couldn't reach " .. B.bear)
return nil
end
local hum2 = ch:FindFirstChildOfClass("Humanoid")
if hum2 then
pcall(function() hum2:MoveTo(pos) end)
local tw = os.clock()
while alive2() and os.clock() - tw < 3 do
task.wait(0.2)
local rr = ch:FindFirstChild("HumanoidRootPart")
if rr and Vector3.new(rr.Position.X - pos.X, 0, rr.Position.Z - pos.Z).Magnitude < 3 then break end
end
end
task.wait(0.5)
local snap
for round = 1, 3 do
if not alive2() then break end
qSet("talking to " .. B.bear .. " (try " .. round .. ")")
Q.talk(model, plat, root, alive2)
qSet("handing in / taking a quest from " .. B.bear)
Q.fireWords(Q.DONE_WORDS) -- turn in first...
task.wait(0.6)
pressDialog()
Q.fireWords(Q.GIVE_WORDS) -- ...then take the next one
task.wait(0.8)
pressDialog()
snap = Q.snapshot(true)
if snap.has and not snap.done then break end
end
return snap
end
-- one manual trip (button), works with Auto Quest off too
function Q.once()
if Q.busy then
qSet("already on a trip to the bear")
return
end
Q.busy = true
task.spawn(function()
B.pause = true
B.inField = false
local ok, res = pcall(Q.visit, function() return not unloaded end)
if ok and res and res.field then
B.field = res.field
if fieldDD then fieldDD.set(res.field) end
end
if ok and res then
qSet(B.bear .. ": " .. ((res.has and not res.done) and "quest taken" or (res.done and "quest still shows complete" or "no quest showing")) .. (res.text and (" (" .. string.sub(res.text, 1, 40) .. ")") or ""))
elseif not ok then
qSet("trip error: " .. tostring(res))
end
B.pause = false
Q.busy = false
end)
end
local function questLoop(my)
local function active() return B.questOn and my == B.qTok and not unloaded end
local lastVisit, nextCheck, lastFull = 0, os.clock() + 2, 0
local periodic = os.clock() + B.qEvery
local doneStrikes, missStrikes = 0, 0
local snap = { has = false, done = false }
Q.busy = false
local first = true
while active() do
task.wait(0.5)
if B.farm and not B.pause and not Q.busy then
local now = os.clock()
if now >= nextCheck and not first then
nextCheck = now + 2
local full = (now - lastFull) > 15
if full then lastFull = now end
snap = Q.snapshot(full)
if snap.field and snap.field ~= B.field then
B.field = snap.field
if fieldDD then fieldDD.set(snap.field) end
end
if snap.has and not snap.done and snap.text then
doneStrikes, missStrikes = 0, 0
qSet("quest: " .. string.sub(snap.text, 1, 44) .. " | farming " .. B.field)
end
end
local reason
if first then
reason = "starting: getting a quest from " .. B.bear
elseif snap.done and now > lastVisit + 8 + doneStrikes * 25 then
reason = "quest is complete, turning it in"
elseif not snap.has and now > lastVisit + 20 + missStrikes * 20 then
reason = "no quest, getting one from " .. B.bear
elseif now >= periodic then
reason = "checking in with " .. B.bear
end
if reason then
first = false
Q.busy = true
B.pause = true
B.inField = false
qSet(reason)
local ok, res = pcall(Q.visit, function() return active() and B.farm end)
if ok and res then
snap = res
if res.field then
B.field = res.field
if fieldDD then fieldDD.set(res.field) end
end
if res.has and not res.done then
doneStrikes, missStrikes = 0, 0
qSet(B.bear .. ": quest taken, farming " .. B.field .. (res.text and (" (" .. string.sub(res.text, 1, 36) .. ")") or ""))
elseif res.done then
doneStrikes = math.min(doneStrikes + 1, 6)
qSet(B.bear .. ": quest still shows complete, trying again soon")
else
missStrikes = math.min(missStrikes + 1, 5)
qSet(B.bear .. ": no quest showing yet, trying again soon (keeping " .. B.field .. ")")
end
elseif not ok then
qSet("trip error: " .. tostring(res))
end
lastVisit = os.clock()
periodic = lastVisit + B.qEvery
nextCheck = lastVisit + 3
B.pause = false
Q.busy = false
end
end
end
B.pause = false
Q.busy = false
end
addHeader(gamesP, "BEE FARM (POLLEN)")
bStatus = addLabel(gamesP, "Bee Farm: off")
farmT = addToggle(gamesP, "Auto Farm (collect + convert)", function()
B.farm = true
B.tok += 1
local my = B.tok
setB("starting")
task.spawn(function() farmLoop(my) end)
end, function()
B.farm = false
B.tok += 1
B.pause = false
if questT and questT.on then questT.set(false) end
setB("off")
end)
local fl = fieldList()
local startField = table.find(fl, B.field) and B.field or fl[1]
B.field = startField
fieldDD = addDropdown(gamesP, "Field", fl, startField, function(o)
B.field = o
end)
local function defOn(t)
task.delay(2, function() t.set(true) end)
MOB.keepOn = MOB.keepOn or {}
table.insert(MOB.keepOn, t)
end
defOn(addToggle(gamesP, "Convert pollen at hive when full", function() B.convert = true end, function() B.convert = false end))
defOn(addToggle(gamesP, "Collect nearby tokens", function() B.tokens = true end, function() B.tokens = false end))
defOn(addToggle(gamesP, "Auto claim a hive", function() B.claim = true end, function() B.claim = false end))
addStepper(gamesP, "Convert when bag is at (%)", 50, 100, 5, B.convertAt, function(v) B.convertAt = v end)
addStepper(gamesP, "Field Walk Speed", 15, 120, 5, B.wander, function(v) B.wander = v end)
addStepper(gamesP, "Travel Speed (long trips)", 40, 200, 10, B.travel, function(v) B.travel = v end)
addStepper(gamesP, "Swing Rate (ms, lower = faster)", 30, 300, 10, 100, function(v) B.swing = v / 1000 end)
addDropdown(gamesP, "Collect Click Method", { "Auto", "Auto + screen click" }, B.clickMode, function(o) B.clickMode = o end)
addHeader(gamesP, "BEE QUEST (BEARS)")
addLabel(gamesP, "Pick a bear and turn on Auto Quest (it starts Auto Farm too). It walks to the bear right away and GETS a quest (presses the bear's prompt and dialog buttons and fires the game's own quest remotes), reads the quest and farms the field it names, then when the quest shows as complete it walks back, TURNS IT IN and takes the next one. If it can't tell the quest is done it still checks in with the bear on the timer below. Use the button under the toggle to make one trip by hand.")
qStat = addLabel(gamesP, "Bee Quest: off")
addDropdown(gamesP, "Quest Bear", BEARS, B.bear, function(o) B.bear = o end)
addStepper(gamesP, "Visit The Bear Every (seconds)", 30, 600, 30, B.qEvery, function(v) B.qEvery = v end)
addAction(gamesP, "Copy Bee Debug Report (send it to me)", function() Q.debug() end)
questT = addToggle(gamesP, "Auto Quest (farm for the bear's quest)", function()
B.questOn = true
B.qTok += 1
local my = B.qTok
if not B.farm and farmT then farmT.set(true) end
qSet("starting")
task.spawn(function() questLoop(my) end)
end, function()
B.questOn = false
B.qTok += 1
B.pause = false
qSet("off")
end)
addAction(gamesP, "Get Quest / Turn In Now (one trip to the bear)", function() Q.once() end)

addHeader(gamesP, "HIVE AUTOMATION")
addLabel(gamesP, "Auto Buy Gear, Auto Buy Bees, Auto Place Bees and Auto Jelly Bees use the game's own shop and hive remotes (the same ones its buttons use). Item, egg and bee names are from memory of the game: if something never buys or places, the status line under it says what happened. Auto Jelly spends your real Royal Jelly, one per roll.")
local H = {
gear = false, gearTok = 0, gearKind = "Everything", maskColor = "Auto (from hive)", bought = 0,
buy = false, buyTok = 0, buyEgg = "Basic", buyAmt = 1, buyEvery = 5, eggsBought = 0,
place = false, placeTok = 0, placeEgg = "Basic", placed = 0,
jelly = false, jellyTok = 0, color = "White Hive", keepGifted = true, keepTop = true, maxRolls = 100, rolls = 0,
}
local gLbl, bLbl, pLbl, jLbl, gearT, buyT, placeT, jellyT
local function setLbl(l, prefix, t)
if l and l.Parent then l.Text = prefix .. t end
end
local function setG(t) setLbl(gLbl, "Auto Buy Gear: ", t) end
local function setBuy(t) setLbl(bLbl, "Auto Buy Bees: ", t) end
local function setP(t) setLbl(pLbl, "Auto Place Bees: ", t) end
local function setJ(t) setLbl(jLbl, "Auto Jelly Bees: ", t) end
local function call(name, ...)
local e = RS:FindFirstChild("Events")
local r = e and e:FindFirstChild(name)
if not r then return false, "remote '" .. name .. "' not found" end
local a = table.pack(...)
local ok, res = pcall(function()
if r:IsA("RemoteFunction") then return r:InvokeServer(table.unpack(a, 1, a.n)) end
r:FireServer(table.unpack(a, 1, a.n))
return true
end)
return ok, res
end
local function honey()
local cs = player:FindFirstChild("CoreStats")
local h = cs and cs:FindFirstChild("Honey")
if not h then return nil end
local ok, v = pcall(function() return h.Value end)
return ok and tonumber(v) or nil
end
local function eggCount(name)
local f = player:FindFirstChild("Eggs")
local v = f and f:FindFirstChild(name)
if not v then return nil end
local ok, val = pcall(function() return v.Value end)
return ok and tonumber(val) or nil
end
local function hiveModel()
local hv = player:FindFirstChild("Honeycomb")
if hv and hv:IsA("ObjectValue") and hv.Value then return hv.Value end
return myHive()
end
local function cellAt(hive, x, y)
local cells = hive and hive:FindFirstChild("Cells")
return cells and cells:FindFirstChild("C" .. x .. "," .. y)
end
local function beeName(cell)
local ct = cell and cell:FindFirstChild("CellType")
if not ct then return nil end
local ok, v = pcall(function() return tostring(ct.Value) end)
if ok and string.sub(v, -3) == "Bee" then return v end
return nil
end
local function beeKey(v)
local s = string.gsub(v, "Bee$", "")
s = string.gsub(s, "%s", "")
return string.lower(s)
end
local BEE_COLOR, TOP_BEES = {}, {}
for _, n in ipairs({ "bumble", "cool", "bubble", "bucko", "frosty", "buoyant", "fuzzy", "tadpole", "cobalt" }) do BEE_COLOR[n] = "blue" end
for _, n in ipairs({ "rad", "rascal", "demo", "fire", "rage", "riley", "demon", "precise", "spicy", "crimson" }) do BEE_COLOR[n] = "red" end
for _, n in ipairs({ "baby", "carpenter", "demon", "diamond", "lion", "music", "ninja", "shy", "buoyant", "fuzzy", "precise", "spicy", "tadpole", "vector", "gummy", "photon", "puppy", "tabby", "vicious", "windy", "digital", "festive", "cobalt", "crimson" }) do TOP_BEES[n] = true end
local function wantColor(x, y)
local c = H.color
if c == "White Hive" then return "white" end
if c == "Blue Hive" then return "blue" end
if c == "Red Hive" then return "red" end
return ((x + y) % 2 == 0) and "blue" or "red" -- Mixed Hive: blue and red bees side by side
end
local function keepBee(cell, key)
if H.keepGifted and cell:FindFirstChild("GiftedCell") then return true end
if H.keepTop and TOP_BEES[key] then return true end
return false
end

-- AUTO BUY GEAR: buys the best collector / backpack / mask you can afford. Masks follow your hive color.
local GR = { owned = store.get("bssOwned", {}) }
if type(GR.owned) ~= "table" then GR.owned = {} end
-- cheapest first; the number is only a rough honey price hint (the server decides what you can really buy)
GR.COLLECTORS = { { "Rake", 800 }, { "Clippers", 2200 }, { "Magnet", 5500 }, { "Vacuum", 14000 }, { "Super-Scooper", 40000 }, { "Pulsar", 125000 }, { "Electro-Magnet", 500000 }, { "Scissors", 1500000 }, { "Honey Dipper", 4000000 }, { "Bubble Wand", 12000000 }, { "Scythe", 35000000 }, { "Golden Rake", 100000000 } }
GR.BACKPACKS = { { "Jar", 650 }, { "Backpack", 5500 }, { "Canister", 22000 }, { "Mega-Jug", 50000 }, { "Compressor", 160000 }, { "Elite Barrel", 650000 }, { "Port-O-Hive", 1250000 }, { "Coconut Canister", 7500000 } }
GR.MASKS = {
blue = { { "Bubble Mask", 1000000 }, { "Diamond Mask", 5000000000 } },
red = { { "Fire Mask", 1000000 }, { "Demon Mask", 5000000000 } },
white = { { "Honey Mask", 1000000 }, { "Gummy Mask", 5000000000 } },
}
function GR.maskColor()
local m = H.maskColor
if m == "Blue Hive" then return "blue" end
if m == "Red Hive" then return "red" end
if m == "White Hive" then return "white" end
local hive = hiveModel()
local b, r, w = 0, 0, 0
if hive then
for y = 1, 10 do
for x = 1, 5 do
local n = beeName(cellAt(hive, x, y))
if n then
local c = BEE_COLOR[beeKey(n)]
if c == "blue" then b += 1 elseif c == "red" then r += 1 else w += 1 end
end
end
end
end
local top = math.max(b, r)
if top == 0 or top * 2 < w then return "white" end
if b >= r then return "blue" end
return "red"
end
function GR.hasTool(name)
local bp = player:FindFirstChildOfClass("Backpack")
if bp and bp:FindFirstChild(name) then return true end
local ch = player.Character
return ch ~= nil and ch:FindFirstChild(name) ~= nil
end
function GR.fmt(n)
n = tonumber(n) or 0
for _, u in ipairs({ { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }) do
if n >= u[1] then return string.format("%.1f%s", n / u[1], u[2]) end
end
return tostring(math.floor(n))
end
function GR.buy(name, cats)
local h0 = honey()
for _, c in ipairs(cats) do
local ok, res = call("ItemPackageEvent", "Purchase", { Mute = true, Type = name, Category = c })
task.wait(0.8)
local h1 = honey()
if ok and ((h0 and h1 and h1 < h0) or GR.hasTool(name)) then return true end
if not ok then GR.err = tostring(res) end
end
return false
end
function GR.equipBest(list)
for i = 1, #list do
call("ItemPackageEvent", "Equip", { Mute = true, Type = list[i][1], Category = "Accessory" })
task.wait(0.3)
end
end
GR.hold = {}
-- the best tier of one line (collectors / backpacks / masks) that you do not own yet and can pay for right now
function GR.nextTier(tag, list, h, blind, nextTry)
local hold = GR.hold[tag]
local floor = (hold and hold.t > os.clock()) and hold.i or 0
for i = #list, floor + 1, -1 do
local nm, cost = list[i][1], list[i][2]
if GR.owned[nm] then return nil end -- you own this tier, so everything cheaper in the line is pointless
if tag == "col" and GR.hasTool(nm) then -- collectors are tools: if it is in your backpack you own it
GR.owned[nm] = true
store.set("bssOwned", GR.owned)
return nil
end
if (nextTry[nm] or 0) <= os.clock() and (blind or cost <= h) then return i end
end
return nil
end
local function gearLoop(my)
local function alive() return my == H.gearTok and H.gear and not unloaded end
local nextTry, lastAll = {}, os.clock()
while alive() do
local h = honey()
if not h then
setG("can't read your honey (CoreStats.Honey missing)")
task.wait(3)
else
local k = H.gearKind
local blind = os.clock() - lastAll > 360 -- every 6 min: try one item even if the price hint says no
local lines = {}
if k == "Everything" or k == "Collectors + Backpacks" or k == "Collectors only" then
table.insert(lines, { "col", GR.COLLECTORS, { "Collector" }, false })
end
if k == "Everything" or k == "Collectors + Backpacks" or k == "Backpacks only" then
table.insert(lines, { "bag", GR.BACKPACKS, { "Backpack", "Accessory" }, false })
end
local col
if k == "Everything" or k == "Masks only" then
col = GR.maskColor()
table.insert(lines, { "mask:" .. col, GR.MASKS[col], { "Accessory" }, true })
end
local function pick(blindMode)
local best
for _, ln in ipairs(lines) do
local i = GR.nextTier(ln[1], ln[2], h, blindMode, nextTry)
if i then
local cost = ln[2][i][2]
local better
if blindMode then better = not best or cost < best.cost else better = not best or cost > best.cost end
if better then best = { ln = ln, i = i, cost = cost } end
end
end
return best
end
-- ONE item per check: the best one you can already afford (never a collector AND a backpack together)
local choice = pick(false)
if not choice and blind then
lastAll = os.clock()
choice = pick(true)
end
if choice then
local ln = choice.ln
local nm = ln[2][choice.i][1]
setG("buying " .. nm .. " (" .. GR.fmt(choice.cost) .. ", you have " .. GR.fmt(h) .. ")")
if GR.buy(nm, ln[3]) then
GR.owned[nm] = true
store.set("bssOwned", GR.owned)
if ln[4] then GR.equipBest(ln[2]) end
H.bought += 1
setG("bought " .. nm .. " (" .. H.bought .. " this run)")
else
nextTry[nm] = os.clock() + 60
if h >= choice.cost * 1.2 then GR.hold[ln[1]] = { i = choice.i, t = os.clock() + 300 } end
setG(nm .. " didn't buy (you probably own it or better), skipping it for a while")
end
else
setG("checking your honey every second (" .. GR.fmt(h) .. ")" .. (col and (", mask line: " .. col) or "") .. " - buys one upgrade at a time, whichever you can afford")
end
end
local t0 = os.clock()
while alive() and os.clock() - t0 < 1 do task.wait(0.1) end -- honey is checked every second
end
end
addHeader(gamesP, "AUTO BUY GEAR")
gLbl = addLabel(gamesP, "Auto Buy Gear: off")
addLabel(gamesP, "Checks your honey every second and buys ONE upgrade at a time: whichever of the next collector, the next backpack (and the mask for your hive color) you can already afford, never several at once. Masks: Blue = Bubble Mask then Diamond Mask, Red = Fire Mask then Demon Mask, White = Honey Mask then Gummy Mask. Prices and item names are from memory, so every 6 minutes it also tries one item blind.")
gearT = addToggle(gamesP, "Auto Buy Gear (what you can afford)", function()
H.gear = true
H.gearTok += 1
local my = H.gearTok
H.bought = 0
setG("starting")
task.spawn(function() gearLoop(my) end)
end, function()
H.gear = false
H.gearTok += 1
setG("off")
end)
addDropdown(gamesP, "Gear To Buy", { "Everything", "Collectors + Backpacks", "Collectors only", "Backpacks only", "Masks only" }, H.gearKind, function(o) H.gearKind = o end)
addDropdown(gamesP, "Mask Hive Color", { "Auto (from hive)", "Blue Hive", "Red Hive", "White Hive" }, H.maskColor, function(o) H.maskColor = o end)
addAction(gamesP, "Forget Bought Gear List", function()
GR.owned = {}
store.set("bssOwned", GR.owned)
setG("bought-gear list cleared")
end)
addAction(gamesP, "Equip My Best Mask", function()
task.spawn(function()
local col = GR.maskColor()
GR.equipBest(GR.MASKS[col])
setG("tried to equip your best " .. col .. " mask")
end)
end)
H.disp, H.dispTok = false, 0
addToggle(gamesP, "Auto Use Free Dispensers (jelly, treats, glue...)", function()
H.disp = true
H.dispTok += 1
local my = H.dispTok
task.spawn(function()
while H.disp and my == H.dispTok and not unloaded do
for _, n in ipairs({ "Free Royal Jelly Dispenser", "Free Ant Pass Dispenser", "Treat Dispenser", "Blueberry Dispenser", "Strawberry Dispenser", "Coconut Dispenser", "Honey Dispenser", "Glue Dispenser", "Wealth Clock" }) do
fire("ToyEvent", n)
task.wait(0.3)
end
local t0 = os.clock()
while H.disp and my == H.dispTok and os.clock() - t0 < 60 do task.wait(0.5) end
end
end)
end, function()
H.disp = false
H.dispTok += 1
end)

-- AUTO BUY BEES (eggs)
local EGGS = { "Basic", "Silver", "Gold", "Diamond", "Mythic" }
local function buyLoop(my)
local function alive() return my == H.buyTok and H.buy and not unloaded end
while alive() do
local h0, e0 = honey(), eggCount(H.buyEgg)
setBuy("buying " .. H.buyAmt .. " " .. H.buyEgg .. " egg(s)")
local ok, res = call("ItemPackageEvent", "Purchase", { Mute = true, Type = H.buyEgg, Amount = H.buyAmt, Category = "Eggs" })
task.wait(0.9)
local h1, e1 = honey(), eggCount(H.buyEgg)
if not ok then
setBuy("remote error: " .. tostring(res))
elseif (h0 and h1 and h1 < h0) or (e0 and e1 and e1 > e0) then
H.eggsBought += H.buyAmt
setBuy("bought " .. H.eggsBought .. " " .. H.buyEgg .. " egg(s) this run")
else
setBuy("nothing bought (not enough honey, wrong egg name, or the shop needs you nearby)")
end
local t0 = os.clock()
while alive() and os.clock() - t0 < H.buyEvery do task.wait(0.25) end
end
end
addHeader(gamesP, "AUTO BUY BEES (EGGS)")
bLbl = addLabel(gamesP, "Auto Buy Bees: off")
buyT = addToggle(gamesP, "Auto Buy Bees (buys eggs)", function()
H.buy = true
H.buyTok += 1
local my = H.buyTok
H.eggsBought = 0
setBuy("starting")
task.spawn(function() buyLoop(my) end)
end, function()
H.buy = false
H.buyTok += 1
setBuy("off")
end)
addDropdown(gamesP, "Egg To Buy", EGGS, H.buyEgg, function(o) H.buyEgg = o end)
addStepper(gamesP, "Eggs Per Purchase", 1, 10, 1, H.buyAmt, function(v) H.buyAmt = math.floor(v) end)
addStepper(gamesP, "Buy Every (seconds)", 2, 60, 1, H.buyEvery, function(v) H.buyEvery = v end)

-- AUTO PLACE BEES
local function findEmpty(hive, bad)
for y = 1, 10 do
for x = 1, 5 do
local cell = cellAt(hive, x, y)
if cell and not beeName(cell) and (bad[x .. "," .. y] or 0) < os.clock() then return x, y end
end
end
return nil, nil
end
local function placeLoop(my)
local function alive() return my == H.placeTok and H.place and not unloaded end
local bad = {}
while alive() do
local hive = hiveModel()
if not hive then
setP("no hive found (claim one first)")
task.wait(2)
else
local x, y = findEmpty(hive, bad)
if not x then
setP("no empty hive slot right now")
task.wait(3)
else
local n = eggCount(H.placeEgg)
if n and n < 1 then
setP("no " .. H.placeEgg .. " eggs left in your inventory")
task.wait(3)
else
setP("placing a " .. H.placeEgg .. " egg in slot " .. x .. "," .. y)
local ok, res = call("ConstructHiveCellFromEgg", x, y, H.placeEgg, 1, false)
task.wait(1.2)
local c = cellAt(hive, x, y)
if ok and c and beeName(c) then
H.placed += 1
setP("placed " .. H.placed .. " bee(s) this run")
else
bad[x .. "," .. y] = os.clock() + 120
setP("slot " .. x .. "," .. y .. " didn't take a bee (" .. (ok and "locked slot or wrong egg name" or tostring(res)) .. "), skipping it for 2 min")
end
task.wait(0.4)
end
end
end
end
end
addHeader(gamesP, "AUTO PLACE BEES")
pLbl = addLabel(gamesP, "Auto Place Bees: off")
placeT = addToggle(gamesP, "Auto Place Bees (eggs into empty slots)", function()
H.place = true
H.placeTok += 1
local my = H.placeTok
H.placed = 0
setP("starting")
task.spawn(function() placeLoop(my) end)
end, function()
H.place = false
H.placeTok += 1
setP("off")
end)
addDropdown(gamesP, "Egg To Place", EGGS, H.placeEgg, function(o) H.placeEgg = o end)

-- AUTO JELLY BEES
local function rerollSlot(my, x, y)
for n = 1, H.maxRolls do
if my ~= H.jellyTok or not H.jelly or unloaded then return "stop" end
if H.rolls >= H.maxRolls then return "cap" end
local cell = cellAt(hiveModel(), x, y)
local bee = beeName(cell)
if not bee then return "empty" end
local key = beeKey(bee)
if keepBee(cell, key) then return "kept" end
local want = wantColor(x, y)
if (BEE_COLOR[key] or "white") == want then return "done" end
local jel = eggCount("RoyalJelly")
if jel and jel < 1 then return "nojelly" end
setJ("slot " .. x .. "," .. y .. ": " .. bee .. " -> wants " .. want .. " (roll " .. (H.rolls + 1) .. "/" .. H.maxRolls .. ")")
local ok = call("ConstructHiveCellFromEgg", x, y, "RoyalJelly", 1, false)
H.rolls += 1
task.wait(0.7)
if not ok then return "error" end
end
return "gaveup"
end
local function jellyLoop(my)
local function alive() return my == H.jellyTok and H.jelly and not unloaded end
local function finish(msg)
if jellyT and jellyT.on then jellyT.set(false) end
setJ(msg)
end
while alive() do
if not hiveModel() then
setJ("no hive found (claim one first)")
task.wait(2)
else
local changed = 0
for x = 1, 5 do
for y = 1, 10 do
if alive() then
local r = rerollSlot(my, x, y)
if r == "cap" then return finish("stopped: hit the Max Rolls limit (" .. H.rolls .. " rolls)") end
if r == "nojelly" then return finish("stopped: out of Royal Jelly") end
if r == "error" then return finish("stopped: the hive remote errored or isn't there") end
if r == "gaveup" then changed += 1 end
end
end
end
if not alive() then return end
if changed == 0 then
return finish("finished: every bee that isn't kept matches " .. H.color .. " (" .. H.rolls .. " rolls)")
end
end
end
end
addHeader(gamesP, "AUTO JELLY BEES")
addLabel(gamesP, "Rolls Royal Jelly on every bee that isn't the hive color you pick. White Hive = white bees, Blue Hive = blue bees, Red Hive = red bees, Mixed Hive = blue and red bees side by side. Gifted bees and Legendary / Mythic bees are kept unless you switch the Keep toggles off. It stops by itself when the hive matches, when you run out of Royal Jelly, or at Max Rolls.")
jLbl = addLabel(gamesP, "Auto Jelly Bees: off")
addDropdown(gamesP, "Hive Color", { "White Hive", "Blue Hive", "Red Hive", "Mixed Hive" }, H.color, function(o) H.color = o end)
defOn(addToggle(gamesP, "Keep Gifted bees", function() H.keepGifted = true end, function() H.keepGifted = false end))
defOn(addToggle(gamesP, "Keep Legendary + Mythic bees", function() H.keepTop = true end, function() H.keepTop = false end))
addStepper(gamesP, "Max Rolls This Run", 10, 500, 10, H.maxRolls, function(v) H.maxRolls = math.floor(v) end)
jellyT = addToggle(gamesP, "Auto Jelly Bees (roll to hive color)", function()
H.jelly = true
H.jellyTok += 1
local my = H.jellyTok
H.rolls = 0
setJ("starting")
task.spawn(function() jellyLoop(my) end)
end, function()
H.jelly = false
H.jellyTok += 1
setJ("off")
end)

-- AUTO LEVEL BEES: raises every bee in your hive to one level with treats (buys the treats it needs)
local LV = { on = false, tok = 0, target = 10, buyTreats = true, fed = 0, bought = 0, lbl = nil }
-- total bond a bee needs to REACH each level (index = level), from the Bee Swarm wiki. One treat = 10 bond.
LV.TOTAL = { [1] = 0, [2] = 10, [3] = 50, [4] = 250, [5] = 1000, [6] = 5000, [7] = 20000, [8] = 80000, [9] = 350000, [10] = 800000,
[11] = 2000000, [12] = 4000000, [13] = 8000000, [14] = 15000000, [15] = 30000000, [16] = 150000000, [17] = 600000000, [18] = 2500000000, [19] = 10000000000, [20] = 25000000000 }
LV.LEVEL_NAMES = { "CellLevel", "BeeLevel", "Level", "Lvl" }
LV.BOND_NAMES = { "TotalBond", "Bond", "CellBond", "BeeBond" }
local function setLv(t)
if LV.lbl and LV.lbl.Parent then LV.lbl.Text = "Auto Level: " .. t end
end
function LV.treats() return eggCount("Treat") or 0 end
function LV.num(inst, names)
for _, n in ipairs(names) do
local c = inst:FindFirstChild(n)
if c and c:IsA("ValueBase") then
local ok, v = pcall(function() return c.Value end)
if ok and tonumber(v) then return tonumber(v) end
end
local a = inst:GetAttribute(n)
if tonumber(a) then return tonumber(a) end
end
return nil
end
-- the level number printed on the hive slot
function LV.fromText(cell)
local named
local any = {}
for _, d in ipairs(cell:GetDescendants()) do
if d:IsA("TextLabel") then
local t = string.lower(d.Text)
local n = tonumber(string.match(t, "^%s*(%d+)%s*$") or string.match(t, "^%s*lv?l?%.?%s*(%d+)%s*$") or string.match(t, "^%s*level%s*(%d+)%s*$"))
if n and n >= 1 and n <= 25 then
table.insert(any, n)
local o = d
while o and o ~= cell do
local nm = string.lower(o.Name)
if string.find(nm, "level", 1, true) or string.find(nm, "lvl", 1, true) then
named = named or n
break
end
o = o.Parent
end
end
end
end
return named or (#any == 1 and any[1] or nil)
end
function LV.fromStat(x, y)
local st = Q.stat()
local hc = st and st.Honeycomb
if type(hc) ~= "table" then return nil end
local e = hc["C" .. x .. "," .. y] or hc[x .. "," .. y] or hc["x" .. x .. "y" .. y]
if e == nil and type(hc[x]) == "table" then e = hc[x][y] end
if type(e) ~= "table" then return nil end
local lvl, bond
for k, v in pairs(e) do
local lk = string.lower(tostring(k))
if type(v) == "number" then
if lk == "lvl" or lk == "level" or lk == "beelevel" or lk == "celllevel" then
lvl = v
elseif lk == "bond" or lk == "totalbond" then
bond = v
end
end
end
return lvl, bond
end
-- returns level, bond (bond only when the game exposes it)
function LV.read(cell, x, y)
if not cell then return nil, nil end
local lvl = LV.num(cell, LV.LEVEL_NAMES)
local bond = LV.num(cell, LV.BOND_NAMES)
if not lvl then lvl = LV.fromText(cell) end
if not lvl then lvl, bond = LV.fromStat(x, y) end
return lvl, bond
end
-- treats still needed to take a bee at `lvl` (holding `bond` total bond) up to `target`
function LV.treatsFor(lvl, bond, target)
lvl = math.clamp(math.floor(lvl), 1, 20)
if lvl >= target then return 0, false end
local have, exact = LV.TOTAL[lvl], false
if bond and bond >= LV.TOTAL[lvl] and bond < (LV.TOTAL[lvl + 1] or math.huge) then
have, exact = bond, true -- the game told us the bee's real bond
end
return math.max(1, math.ceil((LV.TOTAL[target] - have) / 10)), exact
end
-- buys up to n treats from the shop (1 / 10 / 100 / 1000 / 10000 per purchase, whatever your honey allows)
function LV.buy(n, alive)
local got = 0
for _, c in ipairs({ 10000, 1000, 100, 10, 1 }) do
while alive() and n - got >= c do
local e0 = LV.treats()
call("ItemPackageEvent", "Purchase", { Mute = true, Type = "Treat", Amount = c, Category = "Eggs" })
task.wait(0.5)
local e1 = LV.treats()
if e1 > e0 then
got += e1 - e0
LV.bought += e1 - e0
else
break -- can't afford this size, try a smaller one
end
end
end
return got
end
-- feeds one bee until it reaches the target level. Uses the real bond when the game shows it, otherwise a safe estimate that never overshoots.
function LV.feed(b, my)
local function alive() return my == LV.tok and LV.on and not unloaded end
local lvl, est = b.lvl, b.bond
for _ = 1, 16 do
if not alive() then return "stop" end
local remaining, exact = LV.treatsFor(lvl, est, LV.target)
if remaining <= 0 then return "done" end
local have = LV.treats()
if have < remaining and LV.buyTreats then
setLv("slot " .. b.x .. "," .. b.y .. " (lvl " .. lvl .. "): buying treats (needs " .. GR.fmt(remaining) .. ", have " .. GR.fmt(have) .. ")")
LV.buy(remaining - have, alive)
have = LV.treats()
end
if have <= 0 then return "notreats" end
local give = math.min(have, remaining)
if remaining > 40 and give == remaining then give = math.ceil(remaining * (exact and 0.9 or 0.5)) end
setLv("slot " .. b.x .. "," .. b.y .. " " .. b.name .. " lvl " .. lvl .. " -> " .. LV.target .. ": feeding " .. GR.fmt(give) .. " treats")
local before = have
call("ConstructHiveCellFromEgg", b.x, b.y, "Treat", give, false)
task.wait(1.1)
local after = LV.treats()
if after >= before then return "failed" end
local used = before - after
LV.fed += used
est = (exact and est or LV.TOTAL[math.clamp(math.floor(lvl), 1, 20)]) + used * 10
local l2, b2 = LV.read(cellAt(hiveModel(), b.x, b.y), b.x, b.y)
if not l2 then return "unreadable" end
if l2 ~= lvl then
lvl = l2
est = math.max(est, LV.TOTAL[math.clamp(math.floor(l2), 1, 20)])
end
est = math.min(est, (LV.TOTAL[math.clamp(math.floor(lvl), 1, 20) + 1] or math.huge) - 1)
if b2 and b2 >= LV.TOTAL[math.clamp(math.floor(lvl), 1, 20)] then est = b2 end
if lvl >= LV.target then return "done" end
end
return "rounds"
end
local function levelLoop(my)
local function alive() return my == LV.tok and LV.on and not unloaded end
while alive() do
local hive = hiveModel()
if not hive then
setLv("no hive found (claim one first)")
task.wait(2)
else
local need, bees, unreadable, lowest = {}, 0, 0, nil
for y = 1, 10 do
for x = 1, 5 do
local cell = cellAt(hive, x, y)
local nm = cell and beeName(cell)
if nm then
bees += 1
local lvl, bond = LV.read(cell, x, y)
if not lvl then
unreadable += 1
else
lowest = math.min(lowest or lvl, lvl)
if lvl < LV.target then table.insert(need, { x = x, y = y, lvl = lvl, bond = bond, name = nm }) end
end
end
end
end
if bees == 0 then
setLv("no bees in the hive yet")
task.wait(3)
elseif unreadable == bees then
setLv("can't read the bees' levels on this game version - press 'Copy Hive Debug Report' and send it")
task.wait(5)
elseif #need == 0 then
setLv("all " .. bees .. " bees are level " .. LV.target .. " or higher (" .. LV.fed .. " treats fed, " .. LV.bought .. " bought). Watching for new bees...")
task.wait(4)
else
table.sort(need, function(a, b) return a.lvl < b.lvl end)
local total = 0
for _, b in ipairs(need) do total += LV.treatsFor(b.lvl, b.bond, LV.target) end
setLv(#need .. " of " .. bees .. " bees below level " .. LV.target .. ", about " .. GR.fmt(total) .. " treats to go")
for _, b in ipairs(need) do
if not alive() then break end
local r = LV.feed(b, my)
if r == "notreats" then
setLv("out of treats" .. (LV.buyTreats and " and can't afford more honey right now, waiting..." or " (turn on 'Auto buy the treats it needs')"))
local t0 = os.clock()
while alive() and os.clock() - t0 < 8 do task.wait(0.25) end
break
elseif r == "failed" then
setLv("feeding didn't use any treats (is the Treat item name different on this version? press 'Copy Hive Debug Report')")
local t0 = os.clock()
while alive() and os.clock() - t0 < 8 do task.wait(0.25) end
break
elseif r == "unreadable" then
setLv("lost track of slot " .. b.x .. "," .. b.y .. "'s level, moving on")
end
end
end
end
end
end
addHeader(gamesP, "AUTO LEVEL BEES (TREATS)")
addLabel(gamesP, "Pick a target level and turn it on: it reads every bee's level (and bond when the game shows it), works out how many treats each bee needs, buys those treats with your honey and feeds them so every bee ends up on the SAME level. Bees already at or above the target are left alone. Level 20 is the highest it knows the bond numbers for.")
LV.lbl = addLabel(gamesP, "Auto Level: off")
addStepper(gamesP, "Target Bee Level", 2, 20, 1, LV.target, function(v) LV.target = math.floor(v) end)
defOn(addToggle(gamesP, "Auto buy the treats it needs", function() LV.buyTreats = true end, function() LV.buyTreats = false end))
LV.toggle = addToggle(gamesP, "Auto Level Hive Bees (to target level)", function()
LV.on = true
LV.tok += 1
local my = LV.tok
LV.fed, LV.bought = 0, 0
setLv("starting")
task.spawn(function() levelLoop(my) end)
end, function()
LV.on = false
LV.tok += 1
setLv("off")
end)
function LV.debug()
local out = {}
local function add(t) table.insert(out, t) end
add("== HH HIVE DEBUG v29 ==")
local hive = hiveModel()
add("hive: " .. (hive and hive:GetFullName() or "none"))
add("treats: " .. tostring(eggCount("Treat")) .. "  honey: " .. tostring(honey()) .. "  target: " .. LV.target)
local shownBees = 0
if hive then
for y = 1, 10 do
for x = 1, 5 do
local cell = cellAt(hive, x, y)
if cell and beeName(cell) and shownBees < 3 then
shownBees += 1
local lvl, bond = LV.read(cell, x, y)
add("cell " .. x .. "," .. y .. " = " .. beeName(cell) .. "  read level=" .. tostring(lvl) .. " bond=" .. tostring(bond))
for k, v in pairs(cell:GetAttributes()) do add("  @" .. k .. " = " .. tostring(v)) end
for _, d in ipairs(cell:GetDescendants()) do
local extra = ""
if d:IsA("ValueBase") then
extra = " = " .. tostring(d.Value)
elseif d:IsA("TextLabel") or d:IsA("TextButton") then
extra = " text=" .. d.Text
end
add("  " .. (d:GetFullName():gsub("^.-Cells%.", "")) .. " [" .. d.ClassName .. "]" .. extra)
for k, v in pairs(d:GetAttributes()) do add("    @" .. k .. " = " .. tostring(v)) end
end
end
end
end
end
pcall(function()
local st = Q.stat()
if st then
local keys = {}
for k in pairs(st) do table.insert(keys, tostring(k)) end
add("stat keys: " .. table.concat(keys, ", "))
if type(st.Honeycomb) == "table" then
add("Honeycomb = {")
dumpTbl(st.Honeycomb, 1, out, "  ")
add("}")
end
end
end)
local ev = {}
for _, r in ipairs(Q.remotes({ "quest" })) do table.insert(ev, r.Name .. "(" .. string.sub(r.ClassName, 1, 6) .. ")") end
add("quest remotes: " .. table.concat(ev, ", "))
local txt = table.concat(out, "\n")
local ok = false
if setclipboard then ok = pcall(setclipboard, txt) end
pcall(function() if writefile then writefile("HH_BSS_hive_debug.txt", txt) end end)
setLv("hive debug report " .. (ok and "copied to clipboard" or "saved to HH_BSS_hive_debug.txt") .. " (" .. #out .. " lines)")
print(txt)
end
addAction(gamesP, "Copy Hive Debug Report (bee levels / quests)", function() LV.debug() end)
GS.key = nil -- end of the Bee Swarm section
end)
MOB.GS.key = nil -- safety: never leave saving pointed at Bee Swarm if that section errored
if not okB then
MOB.dev.warn("[HehHehMenu] Bee Swarm tools failed to load: " .. tostring(errB))
pcall(function() addLabel(gamesP, "Bee Swarm tools hit an error while loading: " .. tostring(errB)) end)
end
end)()
task.wait()
;(function()
local okG, errG = pcall(function()
local RS = game:GetService("ReplicatedStorage")
local GS = MOB.GS
GS.key = "GAG"
addGameBanner(gamesP, "GROW A GARDEN", true)
local function events() return RS:FindFirstChild("GameEvents") end
local function inGAG()
return game.PlaceId == 126884695634066 or game.PlaceId == 110131870934371
or (events() ~= nil and workspace:FindFirstChild("Farm") ~= nil)
end
addLabel(gamesP, inGAG()
and "Detected: Grow a Garden. Auto Harvest hops to every ripe plant on YOUR farm and picks it, Auto Sell hops to the seller when your crop count hits the limit and sells everything, Auto Buy buys the seeds in stock, Auto Plant plants the seeds you hold on your farmland. The remote and folder names (GameEvents.Plant_RE / Sell_Inventory / BuySeedStock, workspace.Farm) come from a public auto-farm script, so if an update renames them a feature may stop working. Use at your own risk."
or "This does not look like Grow a Garden (no GameEvents / Farm), so these tools won't do anything here.")
local G = {
harvest = false, sell = false, buy = false, plant = false,
t = { harvest = 0, sell = 0, buy = 0, plant = 0 },
busy = false, sellAt = 30, buyEvery = 20, hDelay = 0.06, pDelay = 0.3,
seed = "All in stock", plantSeed = "All owned",
sellPos = Vector3.new(62, 4, -26),
harvested = 0, sold = 0, planted = 0, bought = 0, note = "off",
}
local gStatus
local function setG(t)
if t then G.note = t end
if gStatus and gStatus.Parent then
gStatus.Text = "Grow a Garden: " .. G.note .. "  |  picked " .. G.harvested .. "  sold " .. G.sold .. "x  planted " .. G.planted .. "  bought " .. G.bought
end
end
local function hrp()
local ch = player.Character
local h = ch and ch:FindFirstChildOfClass("Humanoid")
if not h or h.Health <= 0 then return nil end
return ch:FindFirstChild("HumanoidRootPart")
end
local function myFarm()
local farms = workspace:FindFirstChild("Farm")
if not farms then return nil end
for _, f in ipairs(farms:GetChildren()) do
local imp = f:FindFirstChild("Important")
local data = imp and imp:FindFirstChild("Data")
local owner = data and data:FindFirstChild("Owner")
if owner and owner.Value == player.Name then return f, imp end
end
return nil
end
local function withLock(fn)
local t0 = os.clock()
while G.busy and os.clock() - t0 < 15 and not unloaded do task.wait(0.1) end
G.busy = true
local ok, err = pcall(fn)
G.busy = false
if not ok then error(err, 0) end
end
local function toolsWith(childName)
local out = {}
for _, parent in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
if parent then
for _, t in ipairs(parent:GetChildren()) do
if t:IsA("Tool") and t:FindFirstChild(childName) then table.insert(out, t) end
end
end
end
return out
end
local function ownedSeeds()
local out = {}
for _, t in ipairs(toolsWith("Plant_Name")) do
local pn, num = t:FindFirstChild("Plant_Name"), t:FindFirstChild("Numbers")
if pn and num then table.insert(out, { tool = t, name = tostring(pn.Value), num = num }) end
end
return out
end
local function seedStock()
local out = {}
local pg = player:FindFirstChild("PlayerGui")
local shop = pg and pg:FindFirstChild("Seed_Shop")
local anchor = shop and shop:FindFirstChild("Blueberry", true)
local items = anchor and anchor.Parent
if not items then return out end
for _, it in ipairs(items:GetChildren()) do
local mf = it:FindFirstChild("Main_Frame")
local st = mf and mf:FindFirstChild("Stock_Text")
if st then
table.insert(out, { name = it.Name, stock = tonumber(string.match(st.Text, "%d+")) or 0, order = it.LayoutOrder })
end
end
table.sort(out, function(a, b) return a.order < b.order end)
return out
end
-- HARVEST: every enabled ProximityPrompt under your farm's Plants_Physical is a ripe plant / fruit
local function ripeList(imp)
local out = {}
local pp = imp:FindFirstChild("Plants_Physical")
if not pp then return out end
for _, d in ipairs(pp:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled then
local pos
local par = d.Parent
local ok, cf = pcall(function() return par:GetPivot() end)
if ok and cf then pos = cf.Position end
table.insert(out, { p = d, pos = pos })
end
end
return out
end
local function harvestCycle()
local _, imp = myFarm()
if not imp then setG("can't find your farm") return end
local list = ripeList(imp)
if #list == 0 then return end
if not fireproximityprompt then setG("this executor has no fireproximityprompt") return end
withLock(function()
local root = hrp()
if not root then return end
local back = root.CFrame
local n = 0
for _, it in ipairs(list) do
if not G.harvest or unloaded then break end
root = hrp()
if not root then break end
if it.pos and (root.Position - it.pos).Magnitude > 10 then
root.CFrame = CFrame.new(it.pos + Vector3.new(0, 3, 0))
task.wait(0.04)
end
if it.p.Parent and it.p.Enabled then
pcall(fireproximityprompt, it.p)
G.harvested += 1
n += 1
end
task.wait(G.hDelay)
if n >= 40 then break end
end
root = hrp()
if root then root.CFrame = back end
end)
setG("harvesting")
end
-- SELL
local function sellNow()
withLock(function()
local ev = events()
local rem = ev and ev:FindFirstChild("Sell_Inventory")
if not rem then setG("Sell_Inventory remote not found") return end
local ls = player:FindFirstChild("leaderstats")
local sh = ls and ls:FindFirstChild("Sheckles")
local root = hrp()
if not root then return end
local back = root.CFrame
local before = sh and sh.Value
root.CFrame = CFrame.new(G.sellPos)
task.wait(0.25)
local t0 = os.clock()
while os.clock() - t0 < 4 and not unloaded do
pcall(function() rem:FireServer() end)
task.wait(0.1)
if sh and sh.Value ~= before then break end
end
G.sold += 1
task.wait(0.1)
local r2 = hrp()
if r2 then r2.CFrame = back end
end)
setG("sold")
end
-- BUY
local function buyNow()
local ev = events()
local rem = ev and ev:FindFirstChild("BuySeedStock")
if not rem then setG("BuySeedStock remote not found") return end
for _, s in ipairs(seedStock()) do
if unloaded then return end
if s.stock > 0 and (G.seed == "All in stock" or G.seed == s.name) then
for _ = 1, s.stock do
pcall(function() rem:FireServer(s.name) end)
G.bought += 1
task.wait(0.05)
end
end
end
setG("buying seeds")
end
-- PLANT
local function plantPoint(imp)
local pl = imp:FindFirstChild("Plant_Locations")
if not pl then return nil end
local parts = {}
for _, c in ipairs(pl:GetChildren()) do
if c:IsA("BasePart") then table.insert(parts, c) end
end
if #parts == 0 then return nil end
local b = parts[math.random(1, #parts)]
local x1, x2 = math.ceil(b.Position.X - b.Size.X / 2), math.floor(b.Position.X + b.Size.X / 2)
local z1, z2 = math.ceil(b.Position.Z - b.Size.Z / 2), math.floor(b.Position.Z + b.Size.Z / 2)
if x2 < x1 or z2 < z1 then return nil end
return Vector3.new(math.random(x1, x2), 0.13, math.random(z1, z2))
end
local function plantCycle()
local _, imp = myFarm()
if not imp then setG("can't find your farm") return end
local ev = events()
local rem = ev and ev:FindFirstChild("Plant_RE")
if not rem then setG("Plant_RE remote not found") return end
for _, s in ipairs(ownedSeeds()) do
if not G.plant or unloaded then return end
if G.plantSeed == "All owned" or G.plantSeed == s.name then
local fails = 0
while G.plant and not unloaded and s.tool.Parent and s.num.Parent and s.num.Value > 0 and fails < 5 do
local ch = player.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if not hum then return end
if s.tool.Parent ~= ch then
pcall(function() hum:EquipTool(s.tool) end)
task.wait(0.15)
end
local pt = plantPoint(imp)
if not pt then break end
local before = s.num.Value
pcall(function() rem:FireServer(pt, s.name) end)
task.wait(G.pDelay)
if s.num.Parent and s.num.Value < before then
G.planted += 1
fails = 0
else
fails += 1
end
setG("planting " .. s.name)
end
end
end
end
local function loop(flag, wait_, fn)
G.t[flag] += 1
local my = G.t[flag]
task.spawn(function()
while G[flag] and my == G.t[flag] and not unloaded do
local ok, err = pcall(fn)
if not ok then setG("error in " .. flag .. ": " .. tostring(err)) task.wait(2) end
task.wait(wait_())
end
end)
end
local tH, tS, tB, tP
local master = addToggle(gamesP, "AUTO FARM EVERYTHING (harvest + sell + buy + plant)", function()
for _, t in ipairs({ tH, tS, tB, tP }) do if t then pcall(t.set, true) end end
end, function()
for _, t in ipairs({ tH, tS, tB, tP }) do if t then pcall(t.set, false) end end
setG("off")
end)
gStatus = addLabel(gamesP, "Grow a Garden: off")
tH = addToggle(gamesP, "Auto Harvest (hops to ripe plants on your farm)", function()
G.harvest = true
setG("harvesting")
loop("harvest", function() return 0.25 end, harvestCycle)
end, function() G.harvest = false G.t.harvest += 1 end)
tS = addToggle(gamesP, "Auto Sell (when crops reach the limit below)", function()
G.sell = true
loop("sell", function() return 1 end, function()
if #toolsWith("Item_String") >= G.sellAt then sellNow() end
end)
end, function() G.sell = false G.t.sell += 1 end)
tB = addToggle(gamesP, "Auto Buy Seeds (checks the shop every few seconds)", function()
G.buy = true
loop("buy", function() return G.buyEvery end, buyNow)
end, function() G.buy = false G.t.buy += 1 end)
tP = addToggle(gamesP, "Auto Plant (plants the seeds you hold)", function()
G.plant = true
loop("plant", function() return 2 end, plantCycle)
end, function() G.plant = false G.t.plant += 1 end)
addStepper(gamesP, "Sell when I hold this many crops", 1, 199, 5, 30, function(v) G.sellAt = v end)
addStepper(gamesP, "Harvest delay per plant (ms)", 0, 500, 10, 60, function(v) G.hDelay = v / 1000 end)
addStepper(gamesP, "Plant delay per seed (ms)", 100, 1000, 50, 300, function(v) G.pDelay = v / 1000 end)
addStepper(gamesP, "Shop check every (seconds)", 5, 300, 5, 20, function(v) G.buyEvery = v end)
local buyBtn
buyBtn = addAction(gamesP, "Buy: " .. G.seed .. " (tap to change)", function()
local names = { "All in stock" }
for _, s in ipairs(seedStock()) do table.insert(names, s.name) end
local i = table.find(names, G.seed) or 0
G.seed = names[i % #names + 1]
buyBtn.Text = "Buy: " .. G.seed .. " (tap to change)"
buyBtn:SetAttribute("S", string.lower(buyBtn.Text))
end)
local plantBtn
plantBtn = addAction(gamesP, "Plant: " .. G.plantSeed .. " (tap to change)", function()
local names = { "All owned" }
for _, s in ipairs(ownedSeeds()) do
if not table.find(names, s.name) then table.insert(names, s.name) end
end
local i = table.find(names, G.plantSeed) or 0
G.plantSeed = names[i % #names + 1]
plantBtn.Text = "Plant: " .. G.plantSeed .. " (tap to change)"
plantBtn:SetAttribute("S", string.lower(plantBtn.Text))
end)
addAction(gamesP, "Sell Everything Now", function() task.spawn(function() local ok, e = pcall(sellNow) if not ok then setG("error: " .. tostring(e)) end end) end)
addAction(gamesP, "Harvest Everything Ripe Now", function() task.spawn(function() local was = G.harvest G.harvest = true local ok, e = pcall(harvestCycle) G.harvest = was if not ok then setG("error: " .. tostring(e)) end end) end)
addAction(gamesP, "Buy Seeds Now", function() task.spawn(function() local ok, e = pcall(buyNow) if not ok then setG("error: " .. tostring(e)) end end) end)
task.spawn(function()
while not unloaded do
task.wait(1)
setG()
end
end)
GS.key = nil -- end of the Grow a Garden section
end)
MOB.GS.key = nil
if not okG then
MOB.dev.warn("[HehHehMenu] Grow a Garden tools failed to load: " .. tostring(errG))
pcall(function() addLabel(gamesP, "Grow a Garden tools hit an error while loading: " .. tostring(errG)) end)
end
end)()
task.wait()
;(function()
pcall(function()
local stopBtn = addAction(gamesP, "STOP ALL GAME BOTS (turns every Blox Fruits / Bee Swarm bot off)", function()
for i = (MOB.gt0 or 1), #activeToggles do
local t = activeToggles[i]
if t and t.on then pcall(t.set, false) end
end
for _, t in ipairs(MOB.keepOn or {}) do pcall(t.set, true) end
if MOB.toast then MOB.toast("All game bots stopped", Color3.fromRGB(255, 200, 120)) end
end)
stopBtn.LayoutOrder = -100 -- always at the top of the Games tab, even when a game section is hidden
local kids = {}
for _, c in ipairs(gamesP:GetChildren()) do
if c:IsA("GuiObject") then table.insert(kids, c) end
end
table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
local sections, cur = {}, nil
for _, c in ipairs(kids) do
if c:IsA("TextLabel") and string.sub(c.Text, 1, 3) == "== " then
cur = { banner = c, items = {}, base = c.Text, vis = {}, shown = true }
table.insert(sections, cur)
elseif cur then
table.insert(cur.items, c)
end
end
local pid = game.PlaceId
local detected
if pid == 142823291 then
detected = "MURDER"
elseif pid == 1537690962 or (workspace:FindFirstChild("FlowerZones") and workspace:FindFirstChild("Honeycombs")) then
detected = "BEE SWARM"
elseif pid == 126884695634066 or pid == 110131870934371 or (game:GetService("ReplicatedStorage"):FindFirstChild("GameEvents") and workspace:FindFirstChild("Farm")) then
detected = "GROW A GARDEN"
elseif workspace:FindFirstChild("Enemies") and player:FindFirstChild("Data") then
detected = "BLOX"
end
local function setShown(sec, show)
if show == sec.shown then return end
sec.shown = show
if not show then
for _, it in ipairs(sec.items) do
sec.vis[it] = it.Visible
it.Visible = false
end
else
for _, it in ipairs(sec.items) do
it.Visible = sec.vis[it] ~= false
end
end
sec.banner.Text = sec.base .. (show and "  [tap to hide]" or "  [tap to show]")
end
for _, sec in ipairs(sections) do
sec.banner.Text = sec.base .. "  [tap to hide]"
sec.banner.Active = true
local startPos
sec.banner.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
startPos = i.Position
end
end)
sec.banner.InputEnded:Connect(function(i)
if startPos and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
if (i.Position - startPos).Magnitude < 12 then setShown(sec, not sec.shown) end
startPos = nil
end
end)
if detected and not string.find(sec.base, detected, 1, true) then setShown(sec, false) end
end
end)
end)()
task.wait()
;(function() -- v37.93 OVERWRITE LIMITS (Extra Games tab): enter the code, then every stepper in the tab has no limit
pcall(function()
MOB.limHooks = MOB.limHooks or {}
local CODE = "HHRC"
local unlocked = MOB.limExtraKey
local btn
local function apply(off, quiet)
MOB.limOff = off
store.set("hhLimExtraOn", off)
for _, h in ipairs(MOB.limHooks) do pcall(h, off) end
btn.Text = "Overwrite Limits: " .. (off and "ON (no limits)" or (unlocked and "OFF" or "LOCKED (enter key below)"))
if not quiet and MOB.toast then MOB.toast(off and "Limits overwritten: no limits in this tab" or "Limits back to normal", off and Color3.fromRGB(120, 255, 140) or Color3.fromRGB(255, 200, 120)) end
end
addGameBanner(MOB.extraGP, "OVERWRITE LIMITS")
addLabel(MOB.extraGP, "Removes the limit on every slider in this tab (Aura Range, Direct Damage, Swing Delay, Click Delay). Type the key in the box and press Enter to turn it on. How to get key? In the discord at \"Extra Games Overwrite\". After that the button switches it on / off. Hold + or - and it speeds up. Turning it off puts values back inside the normal limits.")
btn = addAction(MOB.extraGP, "Overwrite Limits: LOCKED (enter key below)", function()
if not unlocked then
if MOB.toast then MOB.toast("Key needed. How to get key? In the discord at \"Extra Games Overwrite\".", Color3.fromRGB(255, 200, 120)) end
return
end
apply(not MOB.limOff)
end)
if unlocked then apply(MOB.limOff, true) end -- v37.93: restore the saved state (button text)
local box = makeBox(MOB.extraGP, "Enter key, then press Enter")
box.FocusLost:Connect(function(enter)
if not enter then return end
if string.upper((box.Text:gsub("%s", ""))) == CODE then
unlocked = true
MOB.limExtraKey = true
store.set("hhLimExtraKey", true) -- v37.93: key saved
box.Text = ""
apply(true)
else
box.Text = ""
if MOB.toast then MOB.toast("Wrong key", Color3.fromRGB(255, 120, 120)) end
end
end)
end)
end)()
task.wait()
;(function() -- v37.79: DAMAGE AURA, lives in the Extra Games tab (classic Roblox sword mechanics)
pcall(function()
local DA = { range = 50, dmg = 25, delay = 0.25, targets = 1, method = 1, token = 0, list = {}, scanAt = 0, remotes = {}, remAt = 0, remTool = nil, set = {}, conns = {}, lunge = false }
local TARGET_NAMES = { "Players + NPCs", "NPCs only", "Players only" }
local METHOD_NAMES = { "Classic Sword (touch + lunge + remotes)", "Classic Sword (touch + lunge only)", "Direct damage (client only)" }
local ftiD = getfenv().firetouchinterest
addGameBanner(MOB.extraGP, "DAMAGE AURA")
addLabel(MOB.extraGP, "Works like the classic Roblox Sword. That sword has no damage remote: the server damages whoever the Handle touches, and a second click within 0.2s is the lunge (30 damage instead of 10). The aura equips your sword, double-swings it, and fires the Handle's touch on every target in range (needs firetouchinterest). The first method also fires any RemoteEvent inside the sword (or in ReplicatedStorage named like Sword / Slash / Swing / Hit / Damage / Attack) with the target, which helps on custom swords, but each game expects its own arguments so it can miss. Direct damage only changes things on your client.")
DA.skipFriends = store.get("daSkipFriends", false) == true -- v37.93: skip list
DA.skipNames = {}
DA.friendC = {}
local function loadSkipNames(txt)
DA.skipNames = {}
for n in string.gmatch(string.lower(txt or ""), "[^,;%s]+") do DA.skipNames[n] = true end
end
loadSkipNames(store.get("daSkipNames", ""))
local function skipPlayer(pl)
if DA.skipNames[string.lower(pl.Name)] or DA.skipNames[string.lower(pl.DisplayName)] then return true end
if DA.skipFriends then
local f = DA.friendC[pl.UserId]
if f == nil then
local ok, res = pcall(function() return player:IsFriendsWith(pl.UserId) end)
f = ok and res == true
DA.friendC[pl.UserId] = f
end
return f
end
return false
end
MOB.skipPlayer = skipPlayer -- v37.97: the VERY OP tab uses the same skip list
local function rescan() -- v37.79: cheap rebuild from the tracked Humanoid set (no more full workspace scans, which made flying stutter)
local out = {}
local me = player.Character
for d in pairs(DA.set) do
local m = d.Parent
if m and m ~= me and d.Health > 0 and m:IsA("Model") then
local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
local pl = Players:GetPlayerFromCharacter(m)
if pl and skipPlayer(pl) then root = nil end -- v37.93: friends / names on the skip list are never hit
if root then
table.insert(out, { hum = d, root = root, model = m, isPlayer = pl ~= nil })
end
elseif not m then
DA.set[d] = nil
end
end
DA.list = out
DA.scanAt = os.clock()
end
local function stopTrack()
for _, c in ipairs(DA.conns) do c:Disconnect() end
DA.conns = {}
end
local function startTrack(my) -- one chunked scan (yields, never freezes a frame), then keep the set updated by events
stopTrack()
DA.set = {}
table.insert(DA.conns, workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") then DA.set[d] = true end end))
table.insert(DA.conns, workspace.DescendantRemoving:Connect(function(d) if DA.set[d] then DA.set[d] = nil end end))
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
if DA.token ~= my then return end
if d:IsA("Humanoid") then DA.set[d] = true end
n += 1
if n % 3000 == 0 then task.wait() end
end
end
table.insert(shutdownHooks, stopTrack)
local function collectRemotes(tool)
local out = {}
if tool then
for _, d in ipairs(tool:GetDescendants()) do
if d:IsA("RemoteEvent") then table.insert(out, d) end
end
end
for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
if d:IsA("RemoteEvent") then
local n = string.lower(d.Name)
if string.find(n, "sword", 1, true) or string.find(n, "slash", 1, true) or string.find(n, "swing", 1, true)
or string.find(n, "hit", 1, true) or string.find(n, "damage", 1, true) or string.find(n, "attack", 1, true) then
table.insert(out, d)
end
end
end
DA.remotes = out
DA.remTool = tool
DA.remAt = os.clock()
end
local function findSword(char)
local held = char:FindFirstChildOfClass("Tool")
if held then return held end
local bp = player:FindFirstChildOfClass("Backpack")
if not bp then return nil end
local pick
for _, t in ipairs(bp:GetChildren()) do
if t:IsA("Tool") and t:FindFirstChild("Handle") then
if string.find(string.lower(t.Name), "sword", 1, true) then return t end
pick = pick or t
end
end
return pick
end
local tgtBtn, mthBtn
tgtBtn = addAction(MOB.extraGP, "Aura Targets: " .. TARGET_NAMES[DA.targets] .. " (tap)", function()
DA.targets = DA.targets % #TARGET_NAMES + 1
tgtBtn.Text = "Aura Targets: " .. TARGET_NAMES[DA.targets] .. " (tap)"
end)
mthBtn = addAction(MOB.extraGP, "Aura Method: " .. METHOD_NAMES[DA.method] .. " (tap)", function()
DA.method = DA.method % #METHOD_NAMES + 1
mthBtn.Text = "Aura Method: " .. METHOD_NAMES[DA.method] .. " (tap)"
end)
addToggle(MOB.extraGP, "Aura: Skip my Roblox friends", function() DA.skipFriends = true store.set("daSkipFriends", true) DA.scanAt = 0 end, function() DA.skipFriends = false store.set("daSkipFriends", false) DA.scanAt = 0 end)
do
local sb = makeBox(MOB.extraGP, "Aura skip list: names, comma separated, Enter")
sb.Text = store.get("daSkipNames", "")
sb.FocusLost:Connect(function(enter)
if not enter then return end
loadSkipNames(sb.Text)
store.set("daSkipNames", sb.Text)
DA.scanAt = 0
if MOB.toast then MOB.toast("Aura skip list saved", Color3.fromRGB(120, 255, 140)) end
end)
end
addStepper(MOB.extraGP, "Aura Range (studs)", 50, 2000, 50, DA.range, function(v) DA.range = v end)
addStepper(MOB.extraGP, "Direct Damage Per Hit", 1, 100, 1, DA.dmg, function(v) DA.dmg = v end)
addStepper(MOB.extraGP, "Swing Delay (sec)", 0.1, 1, 0.05, DA.delay, function(v) DA.delay = v end)
addToggle(MOB.extraGP, "Lunge While Flying", function() DA.lunge = true end, function() DA.lunge = false end)
addToggle(MOB.extraGP, "Damage Aura", function()
DA.token += 1
local my = DA.token
task.spawn(function()
pcall(startTrack, my)
while DA.token == my and not unloaded do
local r = getRoot()
local char = player.Character
local hum = getHum()
if r and char and hum and hum.Health > 0 then
if os.clock() - DA.scanAt > 0.5 then pcall(rescan) end
local hits = {}
for _, t in ipairs(DA.list) do
if t.hum and t.hum.Parent and t.hum.Health > 0 and t.root and t.root.Parent then
local isP = t.isPlayer
if (isP and DA.targets ~= 2) or ((not isP) and DA.targets ~= 3) then
if (t.root.Position - r.Position).Magnitude <= DA.range then table.insert(hits, t) end
end
end
end
if #hits > 0 then
if DA.method == 3 then
for _, t in ipairs(hits) do pcall(function() t.hum:TakeDamage(DA.dmg) end) end
else
local tool = findSword(char)
if tool and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) task.wait(0.1) tool = char:FindFirstChildOfClass("Tool") end
local handle = tool and (tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart"))
if tool and handle then
if DA.method == 1 and (DA.remTool ~= tool or os.clock() - DA.remAt > 5) then pcall(collectRemotes, tool) end
local function strike()
for _, t in ipairs(hits) do
if ftiD then
pcall(ftiD, handle, t.root, 0)
pcall(ftiD, handle, t.root, 1)
end
if DA.method == 1 then
for _, rem in ipairs(DA.remotes) do
pcall(function() rem:FireServer(t.hum) end)
pcall(function() rem:FireServer(t.root) end)
end
end
end
end
pcall(function() tool:Activate() end) -- slash
strike()
if DA.lunge or not (MOB.isFlying and MOB.isFlying()) then -- v37.79: the lunge shoves your body and used to break Fly, so while flying only single slashes (turn on "Lunge While Flying" to allow it)
task.wait(0.06)
pcall(function() tool:Activate() end) -- second click inside 0.2s = lunge
strike()
end
end
end
end
end
task.wait(DA.delay)
end
end)
end, function()
DA.token += 1
stopTrack()
end)
end)
end)()
task.wait()
;(function() -- v37.79: AUTO CLICKER, lives in the Extra Games tab (can click every 0.01s)
pcall(function()
local AC = { delay = 0.05, method = 1, conn = nil, acc = 0 }
local METHOD_NAMES = { "Mouse click (at cursor)", "Equipped tool (Activate)" }
local GuiService = game:GetService("GuiService")
local mouseClick = getfenv().mouse1click
local vim = nil
pcall(function() vim = game:GetService("VirtualInputManager") end)
local function overMenu() -- never click the menu itself
if not (main and main.Parent and main.Visible) then return false end
local loc = UIS:GetMouseLocation()
if not gui.IgnoreGuiInset then loc = loc - GuiService:GetGuiInset() end
local p, s = main.AbsolutePosition, main.AbsoluteSize
return loc.X >= p.X and loc.X <= p.X + s.X and loc.Y >= p.Y and loc.Y <= p.Y + s.Y
end
local function clickOnce()
if AC.method == 2 then
local char = player.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if tool then tool:Activate() end
return
end
if overMenu() then return end
if mouseClick then mouseClick() return end
local loc = UIS:GetMouseLocation()
if vim then
vim:SendMouseButtonEvent(loc.X, loc.Y, 0, true, game, 0)
vim:SendMouseButtonEvent(loc.X, loc.Y, 0, false, game, 0)
return
end
VirtualUser:ClickButton1(Vector2.new(loc.X, loc.Y))
end
local function stop()
if AC.conn then AC.conn:Disconnect() AC.conn = nil end
end
table.insert(shutdownHooks, stop)
addGameBanner(MOB.extraGP, "AUTO CLICKER")
addLabel(MOB.extraGP, "Clicks automatically while switched on. Click Delay goes down to 0.01s. It runs off Heartbeat with a time accumulator, so at 0.01s it sends extra clicks on frames that are longer than 0.01s (up to 8 per frame). Mouse click mode clicks wherever your cursor is (it pauses while the cursor is over this menu). Equipped tool mode just activates the tool you are holding. The game itself may still ignore clicks that come faster than it allows.")
local mBtn
mBtn = addAction(MOB.extraGP, "Click Method: " .. METHOD_NAMES[AC.method] .. " (tap)", function()
AC.method = AC.method % #METHOD_NAMES + 1
mBtn.Text = "Click Method: " .. METHOD_NAMES[AC.method] .. " (tap)"
end)
addStepper(MOB.extraGP, "Click Delay (sec)", 0.01, 5, 0.01, AC.delay, function(v) AC.delay = MOB.limOff and v or math.max(0.01, v) end)
addToggle(MOB.extraGP, "Auto Clicker", function()
stop()
AC.acc = 0
AC.conn = RunService.Heartbeat:Connect(function(dt)
if unloaded then stop() return end
AC.acc = math.min(AC.acc + dt, 0.25)
local n = 0
while AC.acc >= AC.delay and n < 8 do
AC.acc -= AC.delay
n += 1
pcall(clickOnce)
end
if AC.acc >= AC.delay then AC.acc = 0 end -- hit the per-frame cap: drop the backlog
end)
end, stop)
end)
end)()
;(function() -- v37.97 VERY OP tab: three strong mods that work through things the server really sees (your character's position / physics, touch events, prompts, tool use)
pcall(function()
local P = MOB.opP
if not P then return end
local ftiV = getfenv().firetouchinterest
local fppV = getfenv().fireproximityprompt
local OP = { range = 150, sRange = 300, sDelay = 0.15, sBack = 4, sTargets = 1, prompts = true, set = { touch = {}, prompt = {}, hum = {} }, conns = {}, tracking = 0, token = 0, cTok = 0, sTok = 0, cT = false, sT = false }
local HAZ = { "kill", "lava", "damage", "death", "void", "spike", "trap", "acid", "poison", "laser", "zap", "hurt", "deadly", "fire", "magma" }
local function hazard(inst)
local n = string.lower(inst.Name)
local pn = inst.Parent and string.lower(inst.Parent.Name) or ""
for _, h in ipairs(HAZ) do
if string.find(n, h, 1, true) or string.find(pn, h, 1, true) then return true end
end
return false
end
local function track(d)
if d:IsA("TouchTransmitter") then OP.set.touch[d] = true
elseif d:IsA("ProximityPrompt") then OP.set.prompt[d] = true
elseif d:IsA("Humanoid") then OP.set.hum[d] = true end
end
local function untrack(d)
OP.set.touch[d] = nil
OP.set.prompt[d] = nil
OP.set.hum[d] = nil
end
local function trackStart() -- one shared scan + live updates for all three mods
OP.tracking += 1
if OP.tracking > 1 then return end
OP.token += 1
local my = OP.token
OP.set = { touch = {}, prompt = {}, hum = {} }
table.insert(OP.conns, workspace.DescendantAdded:Connect(track))
table.insert(OP.conns, workspace.DescendantRemoving:Connect(untrack))
task.spawn(function()
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
if OP.token ~= my then return end
track(d)
n += 1
if n % 3000 == 0 then task.wait() end
end
end)
end
local function trackStop()
OP.tracking = math.max(0, OP.tracking - 1)
if OP.tracking > 0 then return end
OP.token += 1
for _, c in ipairs(OP.conns) do c:Disconnect() end
OP.conns = {}
end
local function useTrack(flag, on)
if on and not OP[flag] then OP[flag] = true trackStart()
elseif (not on) and OP[flag] then OP[flag] = false trackStop() end
end

-- 1) OMNI COLLECT: touches every pickup / pad and presses every prompt in range from where you stand
local function collectStop() OP.cTok += 1 useTrack("cT", false) end
local function collectStart()
OP.cTok += 1
local my = OP.cTok
useTrack("cT", true)
task.spawn(function()
while OP.cTok == my and not unloaded do
local r = getRoot()
if r and ftiV then
local me = player.Character
local n = 0
for t in pairs(OP.set.touch) do
local part = t.Parent
if part and part:IsA("BasePart") and (part.Position - r.Position).Magnitude <= OP.range and not (me and part:IsDescendantOf(me)) and not hazard(part) then
local mdl = part:FindFirstAncestorOfClass("Model")
if not (mdl and mdl:FindFirstChildOfClass("Humanoid")) then
pcall(ftiV, r, part, 0)
pcall(ftiV, r, part, 1)
n += 1
if n >= 40 then break end
end
end
end
end
if r and fppV and OP.prompts then
local n = 0
for pr in pairs(OP.set.prompt) do
if pr.Enabled and pr.Parent then
local pp = pr.Parent
local pos = pp:IsA("BasePart") and pp.Position or (pp:IsA("Attachment") and pp.WorldPosition) or nil
if pos and (pos - r.Position).Magnitude <= OP.range then
pcall(fppV, pr)
n += 1
if n >= 10 then break end
end
end
end
end
task.wait(0.25)
end
end)
end
table.insert(shutdownHooks, collectStop)

-- 2) TELEPORT STRIKE: blinks behind the nearest target, swings your tool and fires its touch
local TNAMES = { "NPCs only", "Players + NPCs", "Players only" }
local function findTool(char)
local held = char:FindFirstChildOfClass("Tool")
if held then return held end
local bp = player:FindFirstChildOfClass("Backpack")
if not bp then return nil end
local pick
for _, t in ipairs(bp:GetChildren()) do
if t:IsA("Tool") then
if string.find(string.lower(t.Name), "sword", 1, true) then return t end
pick = pick or t
end
end
return pick
end
local function strikeStop() OP.sTok += 1 useTrack("sT", false) end
local function strikeStart()
OP.sTok += 1
local my = OP.sTok
useTrack("sT", true)
task.spawn(function()
while OP.sTok == my and not unloaded do
local r, char, hum = getRoot(), player.Character, getHum()
if r and char and hum and hum.Health > 0 then
local best, bd
for h in pairs(OP.set.hum) do
local m = h.Parent
if m and m ~= char and h.Health > 0 and m:IsA("Model") then
local tr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
if tr then
local pl = Players:GetPlayerFromCharacter(m)
local ok
if pl then ok = OP.sTargets ~= 1 and not (MOB.skipPlayer and MOB.skipPlayer(pl)) else ok = OP.sTargets ~= 3 end
if ok then
local d = (tr.Position - r.Position).Magnitude
if d <= OP.sRange and (not bd or d < bd) then best, bd = tr, d end
end
end
end
end
if best then
local tp = (best.CFrame * CFrame.new(0, 0, OP.sBack)).Position
r.CFrame = CFrame.lookAt(tp, Vector3.new(best.Position.X, tp.Y, best.Position.Z))
r.AssemblyLinearVelocity = Vector3.zero
local tool = findTool(char)
if tool then
if tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
pcall(function() tool:Activate() end)
local handle = tool:FindFirstChild("Handle")
if handle and ftiV then
pcall(ftiV, handle, best, 0)
pcall(ftiV, handle, best, 1)
end
end
end
end
task.wait(OP.sDelay)
end
end)
end
table.insert(shutdownHooks, strikeStop)

-- 3) UNSTOPPABLE BODY: no stun, no ragdoll, no knockback / fling, no forced spin
local uConn
local function unStop()
if uConn then uConn:Disconnect() uConn = nil end
end
local function unStart()
unStop()
uConn = RunService.Heartbeat:Connect(function()
if unloaded then unStop() return end
local hum, r = getHum(), getRoot()
if not (hum and r) or hum.Health <= 0 then return end
local flying = MOB.isFlying and MOB.isFlying()
if not flying then
if hum.PlatformStand then hum.PlatformStand = false end
local st = hum:GetState()
if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end
local v = r.AssemblyLinearVelocity
local lim = math.max(150, S.walk * 2 + 50)
if Vector3.new(v.X, 0, v.Z).Magnitude > lim then r.AssemblyLinearVelocity = Vector3.new(0, math.min(v.Y, 0), 0) end
if r.AssemblyAngularVelocity.Magnitude > 20 then r.AssemblyAngularVelocity = Vector3.zero end
end
if hum.WalkSpeed < S.walk then hum.WalkSpeed = S.walk end
if hum.UseJumpPower and hum.JumpPower < S.jump then hum.JumpPower = S.jump end
end)
end
table.insert(shutdownHooks, unStop)

addGameBanner(P, "VERY OP")
addLabel(P, "Three strong mods built to work on the server, not just on your screen. The server only believes what your own character does (where it is, how it moves, what it touches, what tool you use), so these all use exactly that. The game itself can still block or rubber-band some of it. Use at your own risk.")
addGameBanner(P, "OMNI COLLECT")
addLabel(P, "Touches every pickup, coin, orb and touch pad inside the range from where you stand, and presses every prompt too. It skips anything with a danger name (lava, kill, damage ...) and anything on a character. Needs firetouchinterest (prompts need fireproximityprompt).")
addStepper(P, "Collect Range (studs)", 20, 500, 10, OP.range, function(v) OP.range = v end)
addToggle(P, "Omni Collect: also press prompts", function() OP.prompts = true end, function() OP.prompts = false end).set(true)
addToggle(P, "Omni Collect", function() collectStart() end, function() collectStop() end)
addGameBanner(P, "TELEPORT STRIKE")
addLabel(P, "Blinks behind the nearest target again and again, equips your sword (or first tool), swings it and fires its touch on the target. Targets start on NPCs only. Players on your Damage Aura skip list (friends and names, Extra Games tab) are never hit.")
local tBtn
tBtn = addAction(P, "Strike Targets: " .. TNAMES[OP.sTargets] .. " (tap)", function()
OP.sTargets = OP.sTargets % #TNAMES + 1
tBtn.Text = "Strike Targets: " .. TNAMES[OP.sTargets] .. " (tap)"
end)
addStepper(P, "Strike Range (studs)", 50, 1000, 50, OP.sRange, function(v) OP.sRange = v end)
addStepper(P, "Strike Speed (sec per blink)", 0.05, 1, 0.05, OP.sDelay, function(v) OP.sDelay = v end)
addStepper(P, "Strike Distance Behind Target", 2, 10, 1, OP.sBack, function(v) OP.sBack = v end)
addToggle(P, "Teleport Strike", function() strikeStart() end, function() strikeStop() end)
addGameBanner(P, "UNSTOPPABLE BODY")
addLabel(P, "Stops stuns, ragdoll and knockback: it stands you back up, cancels fling-speed pushes and forced spinning, and puts your walk speed and jump back if the game lowers them. It pauses while Fly is on.")
addToggle(P, "Unstoppable Body", function() unStart() end, function() unStop() end)
end)
end)()
;(function() -- v37.98 SERVER FINDER tab: best ping / lowest players / most players / best FPS / random, Join User, Join Job ID
pcall(function()
local P = MOB.srvP
if not P then return end
local env = getfenv()
local reqF = env.request or env.http_request or (env.syn and env.syn.request) or (env.http and env.http.request)
local SF = { sort = store.get("srvSort", 1), pages = 3, minFree = 1, busy = false, rows = {}, err = false }
local SORTS = { "Best ping", "Lowest players", "Most players (not full)", "Best FPS", "Random" }
if type(SF.sort) ~= "number" or SF.sort < 1 or SF.sort > #SORTS then SF.sort = 1 end
local statusL
local function status(t) if statusL then statusL.Text = t end end
local function httpGet(url)
if reqF then
local ok, res = pcall(reqF, { Url = url, Method = "GET" })
if ok and type(res) == "table" then return res.StatusCode, res.Body end
end
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok then return 200, body end
return nil, nil
end
local function fetchServers()
local list, cursor = {}, nil
SF.err = false
for pg = 1, SF.pages do
status("Scanning servers... page " .. pg .. " of " .. SF.pages)
local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&excludeFullGames=false&limit=100" .. (cursor and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
local code, body = httpGet(url)
if code == 429 then status("Roblox says slow down (rate limit). Wait a minute and try again.") SF.err = true break end
if not body then status("Could not reach the Roblox server list. Your executor may block web requests.") SF.err = true break end
local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
if not (ok and type(data) == "table" and type(data.data) == "table") then status("Got an unexpected answer from Roblox.") SF.err = true break end
for _, sv in ipairs(data.data) do list[#list + 1] = sv end
cursor = data.nextPageCursor
if not cursor then break end
task.wait(0.5)
end
return list
end
local function pick(list)
local out = {}
for _, sv in ipairs(list) do
if sv.id ~= game.JobId and type(sv.playing) == "number" and type(sv.maxPlayers) == "number" and sv.maxPlayers - sv.playing >= SF.minFree then out[#out + 1] = sv end
end
local m = SF.sort
if m == 5 then
for i = #out, 2, -1 do
local j = math.random(i)
out[i], out[j] = out[j], out[i]
end
else
table.sort(out, function(a, b)
if m == 1 then return (a.ping or 1e9) < (b.ping or 1e9)
elseif m == 2 then return a.playing < b.playing
elseif m == 3 then return a.playing > b.playing
else return (a.fps or 0) > (b.fps or 0) end
end)
end
return out
end
local function joinId(placeId, jobId)
status("Joining the server... the screen will change in a moment.")
local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(placeId, jobId, player) end)
if not ok then status("Could not join: " .. tostring(err)) end
end
local tfc = TeleportService.TeleportInitFailed:Connect(function(_, _, msg) status("Teleport failed: " .. tostring(msg)) end)
table.insert(shutdownHooks, function() tfc:Disconnect() end)
local anchor
local function clearRows()
for _, b in ipairs(SF.rows) do b:Destroy() end
SF.rows = {}
end
local function showRows(list)
clearRows()
for i = 1, math.min(#list, 10) do
local sv = list[i]
local txt = string.format("#%d   Ping %s   |   %d/%d players   |   FPS %s", i, sv.ping and (math.floor(sv.ping) .. " ms") or "?", sv.playing, sv.maxPlayers, sv.fps and tostring(math.floor(sv.fps)) or "?")
local b = makeButton(P, txt)
b.LayoutOrder = (anchor and anchor.LayoutOrder or 0) + i
b.Activated:Connect(function() joinId(game.PlaceId, sv.id) end)
SF.rows[#SF.rows + 1] = b
end
end
local function search(joinFirst)
if SF.busy then status("Already scanning...") return end
SF.busy = true
task.spawn(function()
local list = fetchServers()
local picked = pick(list)
SF.busy = false
if #picked == 0 then
clearRows()
if not SF.err then status("No server matched (scanned " .. #list .. "). Try needing fewer free slots, or scan more pages.") end
return
end
if joinFirst then joinId(game.PlaceId, picked[1].id) return end
showRows(picked)
status("Found " .. #picked .. " matching servers out of " .. #list .. " scanned. The top 10 are listed under RESULTS: tap one to join it.")
end)
end
local function joinUser(name)
name = string.gsub(name or "", "%s", "")
if name == "" then status("Type a username first.") return end
if SF.busy then status("Already working...") return end
SF.busy = true
task.spawn(function()
status("Looking up " .. name .. "...")
local okU, uid = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
if not okU or type(uid) ~= "number" then SF.busy = false status("No Roblox user called " .. name .. ".") return end
local placeId, jobId
if reqF then -- Roblox's own presence lookup: it only returns a server when that player allows being joined
local ok, res = pcall(reqF, { Url = "https://presence.roblox.com/v1/presence/users", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode({ userIds = { uid } }) })
if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
local okJ, d = pcall(function() return HttpService:JSONDecode(res.Body) end)
local pr = okJ and type(d) == "table" and d.userPresences and d.userPresences[1]
if pr and pr.placeId and pr.gameId then placeId, jobId = pr.placeId, pr.gameId end
end
end
if not jobId then -- fallback: Roblox's join-a-friend lookup
local okT, a, b2, c = pcall(function() return TeleportService:GetPlayerPlaceInstanceAsync(uid) end)
if okT then
for _, v in ipairs({ a, b2, c }) do
if type(v) == "number" and v > 0 then placeId = placeId or v
elseif type(v) == "string" and #v == 36 and string.find(v, "-", 1, true) then jobId = v end
end
end
end
SF.busy = false
if placeId and jobId then
if jobId == game.JobId then status(name .. " is already in your server.") return end
joinId(placeId, jobId)
else
status("Could not find a server to join for " .. name .. ". They may be offline, in a private server, or have joins turned off (Roblox only lets you join friends or players who allow it), or your executor blocks the lookup.")
end
end)
end

addGameBanner(P, "SERVER FINDER")
statusL = addLabel(P, "Scans this game's public servers. Pick how to sort, then tap Find Servers. The ping and FPS numbers are Roblox's own numbers for each server (the average of its players), not measured from you.")
local sBtn
sBtn = addAction(P, "Sort By: " .. SORTS[SF.sort] .. " (tap)", function()
SF.sort = SF.sort % #SORTS + 1
store.set("srvSort", SF.sort)
sBtn.Text = "Sort By: " .. SORTS[SF.sort] .. " (tap)"
end)
addStepper(P, "Pages To Scan (100 servers each)", 1, 10, 1, SF.pages, function(v) SF.pages = math.floor(v) end)
addStepper(P, "Free Slots Needed", 1, 30, 1, SF.minFree, function(v) SF.minFree = math.floor(v) end)
addAction(P, "Find Servers (show top 10)", function() search(false) end)
addAction(P, "Join Best Server Now", function() search(true) end)
anchor = addGameBanner(P, "RESULTS")
addGameBanner(P, "JOIN ANYONE")
addLabel(P, "Type a username and press Enter (or tap Join User). It asks Roblox where that player is and joins their server. Roblox only gives this out for players you are allowed to join (friends, or players with joins on), so it will not work for everyone.")
local ub = makeBox(P, "Username, then press Enter")
ub.FocusLost:Connect(function(enter) if enter then joinUser(ub.Text) end end)
addAction(P, "Join User", function() joinUser(ub.Text) end)
addGameBanner(P, "OTHER")
local jb = makeBox(P, "Paste a Job ID to join that server")
addAction(P, "Join Job ID (this game)", function()
local id = string.gsub(jb.Text, "%s", "")
if id == "" then status("Paste a Job ID first.") return end
joinId(game.PlaceId, id)
end)
addAction(P, "Copy My Job ID", function()
local sc = env.setclipboard or env.toclipboard or (env.Clipboard and env.Clipboard.set)
if sc then
pcall(sc, game.JobId)
status("Copied this server's Job ID.")
else
status("This server's Job ID: " .. game.JobId)
end
end)
addAction(P, "Rejoin This Server", function() joinId(game.PlaceId, game.JobId) end)
end)
end)()
respawnConn = player.CharacterAdded:Connect(function()
task.wait(0.6)
if unloaded then return end
stopAnim()
workspace.Gravity = G.grav
if ghostToggle and ghostToggle.on then
pcall(ghostToggle.onFn)
else
reapplyToggles(nil)
end
if statsDirty then applyStats() end
for _, n in ipairs(ownedOrder) do giveTool(n) end
end)
setTheme(themeName)
MOB.setBgVis(MOB.bgVis)
MOB.setTone(MOB.tone)
if MOB.bgId ~= "" then MOB.setBgImage(MOB.bgId) end
selectTab("Move")
task.delay(3.5, function() -- after every section (and the default-on switches) has finished building
if not unloaded then pcall(MOB.GS.restoreAll) end
end)
task.delay(5, function() -- v36.32: Profile Manager: stop registering, then load the active profile
if unloaded then return end
MOB.PM.open = false
pcall(MOB.PM.refresh)
pcall(MOB.PM.boot)
MOB.PM.loading, MOB.PM.busy = false, false
MOB.PM.startSweep() -- v36.43
end)
pcall(function()
addHeader(settingsP, "SAVED GAME SETTINGS")
addLabel(settingsP, store.persistent
and ("Murder Mystery 2 and Bee Swarm Simulator settings (switches, steppers, dropdowns) save by themselves, each game under its own name, and only load back when you are in that game. Detected game right now: " .. tostring(MOB.GS.current or "none of the supported ones") .. ".")
or "Your executor has no writefile, so game settings only last until you leave the game.")
addAction(settingsP, "Clear saved MM2 + Bee Swarm settings", function()
MOB.GS.clear()
if MOB.toast then MOB.toast("Saved MM2 + Bee Swarm settings cleared", ACCENT) end
end)
end)
pcall(function() -- v36.32 Profile Manager page (v36.43: 9 profiles, rename, manual save)
local PM, pp = MOB.PM, MOB.profileP
local codeBox, nameBox
local renSel = PM.active
addHeader(pp, "PROFILE MANAGER")
addLabel(pp, store.persistent
and "Pick a profile and every switch, stepper and choice button (modes, presets, sort and target options, ON / OFF buttons) in the menu, including the Settings tab, changes to what that profile saved. The active profile loads by itself when you join. You have 9 profiles and every one can be renamed. Profiles are saved on this device."
or "Your executor has no writefile, so profiles only last until you leave the game.")
local autoT = addToggle(pp, "Auto save mod settings", function()
PM.auto = true
store.set("pmAuto", true)
local n = PM.saveNow() -- v36.43: turning auto save on saves everything once straight away
if MOB.toast then MOB.toast("Auto save ON - saved " .. n .. " settings to " .. PM.label(PM.active), Color3.fromRGB(110, 255, 140)) end
end, function()
PM.auto = false
store.set("pmAuto", false)
end)
if PM.auto then autoT.set(true) end
addHeader(pp, "MANUAL SAVE")
addAction(pp, "SAVE NOW (manual save to active profile)", function()
local n = PM.saveNow()
if MOB.toast then MOB.toast("Saved " .. n .. " settings to " .. PM.label(PM.active), Color3.fromRGB(110, 255, 140)) end
end)
addLabel(pp, "Manual save works whether auto save is on or off: it writes every switch (ON and OFF), stepper and choice button right now into the active profile.")
addHeader(pp, "PROFILES")
local pbtn = {}
local function count(n)
local c = 0
for _ in pairs(PM.prof(n)) do c += 1 end
return c
end
function PM.refresh()
for i = 1, PM.COUNT do
local b = pbtn[i]
if b and b.Parent then
local on = PM.active == i
b.Text = PM.label(i) .. (on and "  [ACTIVE]" or "") .. "  (" .. count(i) .. " saved)"
b.BackgroundColor3 = on and ON or OFF
end
end
if nameBox and nameBox.Parent then nameBox.PlaceholderText = "New name for slot " .. renSel .. " (now: " .. PM.label(renSel) .. ")" end
if codeBox and codeBox.Parent and not PM.open then codeBox.Text = PM.makeCode() end
end
for i = 1, PM.COUNT do
pbtn[i] = addAction(pp, "Profile " .. i, function() PM.switch(i) end)
end
addHeader(pp, "RENAME A PROFILE")
addLabel(pp, "Pick the slot (1-9) with the stepper, type a name (up to 20 letters), then press Rename or Enter. Leave the box empty and press Rename to go back to the default name.")
addStepper(pp, "Slot to rename (1-9)", 1, 9, 1, renSel, function(v)
renSel = math.clamp(math.floor(v + 0.5), 1, 9)
if nameBox and nameBox.Parent then nameBox.PlaceholderText = "New name for slot " .. renSel .. " (now: " .. PM.label(renSel) .. ")" end
end)
nameBox = makeBox(pp, "New name for slot " .. renSel)
local function doRename()
local nm = PM.rename(renSel, nameBox.Text)
nameBox.Text = ""
if MOB.toast then MOB.toast("Slot " .. renSel .. " is now called " .. nm, Color3.fromRGB(110, 255, 140)) end
end
addAction(pp, "Rename selected slot", doRename)
nameBox.FocusLost:Connect(function(enter) if enter then doRename() end end)
PM.refresh()
addHeader(pp, "ACTIONS")
addAction(pp, "Clear active profile's saved settings", function()
PM.clear(PM.active)
if MOB.toast then MOB.toast(PM.label(PM.active) .. " cleared", ACCENT) end
end)
addHeader(pp, "SHARE CODE")
addLabel(pp, "Your code is made from your current switches and steppers (choice buttons stay in your profile, not in the code). Send it to a friend: they paste it into the box below and their active profile becomes a copy of your settings.")
codeBox = makeBox(pp, "Your code (press Copy)")
codeBox.Text = ""
addAction(pp, "Copy my code", function()
local c = PM.makeCode()
codeBox.Text = c
local env = getfenv()
local cp = env.setclipboard or env.toclipboard
if cp and pcall(cp, c) then
if MOB.toast then MOB.toast("Code copied", Color3.fromRGB(110, 255, 140)) end
elseif MOB.toast then
MOB.toast("Can't copy here: select the code box and press Ctrl+C", Color3.fromRGB(255, 220, 90))
end
end)
local inBox = makeBox(pp, "Paste a friend's code here")
local function doImport()
local ok, a, b = PM.import(inBox.Text)
if ok then
inBox.Text = ""
if MOB.toast then MOB.toast("Code imported into " .. PM.label(PM.active) .. " (" .. a .. " of " .. b .. " settings found)", Color3.fromRGB(110, 255, 140)) end
elseif MOB.toast then
MOB.toast(a, Color3.fromRGB(255, 120, 120))
end
end
addAction(pp, "Import code into active profile", doImport)
inBox.FocusLost:Connect(function(enter) if enter then doImport() end end)
addLabel(pp, "Auto save ON: every change you make is saved into the active profile the moment you do it, including turning a switch OFF. Auto save OFF: changes are not saved until you press SAVE NOW. A new profile starts empty, so clicking it sets everything back to default. Switches inside a profile load in the same way as when you press them.")
end)
do -- v36.43 COMMAND CENTER page: favorites, recently used, PC controls
local CC = MOB.CC
local GOLD = Color3.fromRGB(255, 200, 40)
local KEYIDX = {
[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5,
[Enum.KeyCode.Six] = 6, [Enum.KeyCode.Seven] = 7, [Enum.KeyCode.Eight] = 8, [Enum.KeyCode.Nine] = 9,
}
function CC.refresh() -- rebuild once (debounced) when something changes while the tab is open
if CC.pending or not CC.visible() then return end
CC.pending = true
task.defer(function()
CC.pending = false
if CC.build then CC.build() end
end)
end
local function row(page, it, pfx, suffix)
local base = (pfx or "") .. it.name .. (suffix or "")
local b = makeButton(page, base .. (it.kind == "t" and (it.obj.on and ": ON" or ": OFF") or ""))
b:SetAttribute("CCtxt", base)
b.BackgroundColor3 = (it.kind == "t" and it.obj.on) and ON or OFF
local pad = Instance.new("UIPadding")
pad.PaddingRight = UDim.new(0, 30)
pad.Parent = b
CC.star(MOB.unpad(b, 0, 30), it.id, -6)
b.Activated:Connect(function() CC.run(it) end)
CC.rclick(b, it.id)
if it.kind == "t" then
CC.rows[it.id] = CC.rows[it.id] or {}
table.insert(CC.rows[it.id], b)
end
return b
end
function CC.build()
local page = MOB.ccP
if not page or CC.building then return end
CC.building = true
local keep = page.CanvasPosition
for _, c in ipairs(page:GetChildren()) do
if c:IsA("GuiObject") then c:Destroy() end
end
CC.rows = {}
local ok, err = pcall(function()
addHeader(page, "COMMAND CENTER")
addLabel(page, "Tap the diamond at the right of any switch or button in the menu to favorite it (gold = favorite). Your favorites and recently used mods show up here so you can run them from one place. Tap a diamond here to remove it. RIGHT-CLICK any mod to give it your own keyboard shortcut.")
local shown, hidden = 0, 0
local favItems = {}
for _, id in ipairs(CC.favs) do
local it = CC.items[id]
if it then table.insert(favItems, it) else hidden += 1 end
end
addHeader(page, "FAVORITES (" .. #favItems .. ")")
if #favItems == 0 then
addLabel(page, "No favorites yet. Open any tab and tap the diamond next to a mod.")
end
for i, it in ipairs(favItems) do
local bd = CC.binds[it.id]
row(page, it, bd and ("[" .. CC.display(bd) .. "] ") or (i <= 9 and ("[Alt+" .. i .. "] ") or nil), nil)
end
if hidden > 0 then
addLabel(page, hidden .. " favorite(s) are not available here (they belong to a game section that is not in this game).")
end
if #favItems > 0 then
addAction(page, "Turn all favorite switches OFF", function()
local n = 0
for _, it in ipairs(favItems) do
if it.kind == "t" and it.obj.on then pcall(it.obj.set, false) n += 1 end
end
if MOB.toast then MOB.toast(n .. " favorite switch(es) turned off", Color3.fromRGB(200, 200, 200)) end
end)
end
addHeader(page, "RECENTLY USED")
local rc = 0
for _, id in ipairs(CC.recent) do
local it = CC.items[id]
if it then
rc += 1
row(page, it, nil, "  [" .. it.tab .. "]")
end
end
if rc == 0 then addLabel(page, "Nothing used yet. Switches and buttons you press show up here (newest first, up to 10).") end
if rc > 0 then
addAction(page, "Clear recently used", function()
CC.recent = {}
store.set("ccRecent", CC.recent)
CC.build()
end)
end
local sc = {}
for id, combo in pairs(CC.binds) do
local it = CC.items[id]
if it then table.insert(sc, { it = it, combo = combo }) end
end
table.sort(sc, function(a, b) return a.it.name < b.it.name end)
addHeader(page, "YOUR SHORTCUTS (" .. #sc .. ")")
addLabel(page, "Right-click any mod (a switch or button with a diamond, in its own tab or here) and press the key you want. You can hold Ctrl, Alt or Shift while you press it. Esc cancels, Backspace removes the shortcut. A shortcut toggles a switch or runs a button. It does not work while you type in a box.")
for _, e in ipairs(sc) do
row(page, e.it, "[" .. CC.display(e.combo) .. "] ", "  [" .. e.it.tab .. "]")
end
if #sc > 0 then
addAction(page, "Remove all shortcuts", function()
CC.binds = {}
CC.rebuildBinds()
store.set("ccBinds", CC.binds)
if MOB.toast then MOB.toast("All shortcuts removed", Color3.fromRGB(200, 200, 200)) end
CC.build()
end)
end
addHeader(page, "PC CONTROLS")
addLabel(page, "MENU: Right Shift = show / hide the menu. Z = Fix Stuck Mouse. Alt + 1 to 9 = run your 1st to 9th favorite (the [Alt+N] tags above) unless you gave that mod its own shortcut. Right-click a mod to set your own shortcut.")
addLabel(page, "MOVE: Fly = W A S D, Space up, Left Ctrl down, Left Shift boost, B brake. Sprint = hold Left Shift. Glide = hold Space in the air. Fast Fall = hold Left Ctrl in the air. Blink = F. Blink Key = B. Charge Jump = hold Space on the ground, let go to launch.")
addLabel(page, "EXTRA: Dash = Q. Zoom = hold C. Blink Dash = Q (3 charges). Freecam = W A S D, Q / E down / up, hold Right Mouse to look, Shift = fast.")
addLabel(page, "OP MODS: Ground Slam = G. Telekinesis = click a part to grab it, then R drop, F freeze, G formation, V throw mode, T throw, Y orbit, U force blast, H grab cone, N boomerang on every throw, J recall, scroll = push / pull, Q / E build anchor / unanchor (Build mode).")
addLabel(page, "BLOX FRUITS: F6 = Auto Grind, F7 = Auto Quest + Farm, F8 = Ultra Fast Grind.")
end)
if not ok then MOB.dev.warn("[HehHehMenu] Command Center build failed: " .. tostring(err)) end
CC.building = false
task.defer(function() if page.Parent then page.CanvasPosition = keep end end)
end
local altc = UIS.InputBegan:Connect(function(i, gp)
if unloaded then return end
if CC.capturing then -- right-click started a capture: the next key is the shortcut
if i.UserInputType ~= Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
local id = CC.capturing
local k = i.KeyCode
if k == Enum.KeyCode.Escape then
CC.capturing = nil
if MOB.toast then MOB.toast("Shortcut cancelled", Color3.fromRGB(200, 200, 200)) end
elseif k == Enum.KeyCode.Backspace or k == Enum.KeyCode.Delete then
CC.setBind(id, nil)
else
local combo = CC.comboOf(i)
if combo then CC.setBind(id, combo) end
end
return
end
if gp or UIS:GetFocusedTextBox() then return end
local combo = CC.comboOf(i)
if combo then
local id = CC.byCombo[combo]
local it = id and CC.items[id]
if it then pcall(CC.run, it) return end
end
local n = KEYIDX[i.KeyCode]
if not n or not (UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)) then return end
local id = CC.favs[n]
local it = id and CC.items[id]
if it and not CC.binds[id] then pcall(CC.run, it) end
end)
table.insert(shutdownHooks, function() altc:Disconnect() end)
end
do -- v36.43: UPDATE CHECKER: every 15s it looks at the newest script on GitHub; if it is a newer version this one stops working and shows "New update available" + "Restart script"
local CUR = HH_UPDATE.version -- set at the very top of the script
local host, path = HH_UPDATE.host, HH_UPDATE.path
local function url() return "https://" .. host .. path .. "?t=" .. tostring(os.time()) end -- ?t= so GitHub's cache hands out the newest file
local function verParts(v)
local t = {}
for n in string.gmatch(tostring(v), "%d+") do t[#t + 1] = tonumber(n) end
return t
end
local function isNewer(a, b)
local x, y = verParts(a), verParts(b)
for i = 1, math.max(#x, #y) do
local p, q = x[i] or 0, y[i] or 0
if p ~= q then return p > q end
end
return false
end
local function fetchHead() -- only the first part of the file is needed (the version is on line 1)
local env = getfenv()
local req = env.request or env.http_request or (env.syn and env.syn.request) or (env.http and env.http.request)
if req then
local ok, res = pcall(req, { Url = url(), Method = "GET", Headers = { Range = "bytes=0-799" } })
if ok and type(res) == "table" and (res.StatusCode == 200 or res.StatusCode == 206) and type(res.Body) == "string" then
return string.sub(res.Body, 1, 800)
end
end
local ok, body = pcall(function() return game:HttpGet(url()) end)
if ok and type(body) == "string" then return string.sub(body, 1, 800) end
return nil
end
local function showLock(remote)
local mainF, guiF = main, gui
local ov = Instance.new("Frame")
ov.Name = "HH_UpdateLock"
ov.Position = UDim2.fromOffset(0, 40)
ov.Size = UDim2.new(1, 0, 1, -40)
ov.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
ov.BackgroundTransparency = 0
ov.BorderSizePixel = 0
ov.Active = true -- swallows every click so nothing underneath works
ov.ZIndex = 9000
ov.Parent = mainF
local lay = Instance.new("UIListLayout")
lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
lay.VerticalAlignment = Enum.VerticalAlignment.Center
lay.Padding = UDim.new(0, 14)
lay.SortOrder = Enum.SortOrder.LayoutOrder
lay.Parent = ov
local function lbl(text, h, maxSize, order, col)
local l = Instance.new("TextLabel")
l.Size = UDim2.new(0.9, 0, 0, h)
l.BackgroundTransparency = 1
l.Font = FONT
l.TextScaled = true
l.TextWrapped = true
l.Text = text
l.TextColor3 = col or WHITE
l.LayoutOrder = order
l.ZIndex = 9001
local c = Instance.new("UITextSizeConstraint")
c.MaxTextSize, c.MinTextSize = maxSize, 8
c.Parent = l
l.Parent = ov
return l
end
lbl("New update available", 44, 34, 1, Color3.fromRGB(255, 220, 90))
lbl("Version " .. tostring(remote) .. " is out (this one is " .. CUR .. "). This version has stopped working. Press Restart script to load the new one.", 56, 16, 2, Color3.fromRGB(200, 200, 200))
local btn = Instance.new("TextButton")
btn.Size = UDim2.fromOffset(260, 50)
btn.Font = FONT
btn.TextSize = 20
btn.Text = "Restart script"
btn.TextColor3 = WHITE
btn.BorderSizePixel = 0
btn.LayoutOrder = 3
btn.ZIndex = 9001
acc(btn)
btn.Parent = ov
block(btn, 2)
local busy = false
btn.Activated:Connect(function()
if busy then return end
busy = true
btn.Text = "Restarting..."
task.spawn(function()
local ok, body = pcall(function() return game:HttpGet(url()) end)
if not ok or type(body) ~= "string" or body == "" then
MOB.dev.warn("[HehHehMenu] Update download failed: " .. tostring(body))
btn.Text = "Download failed - tap to retry"
busy = false
return
end
local func, err = loadstring(body)
if not func then
warn("COMPILE ERROR:", err)
btn.Text = "Update has an error - tap to retry"
busy = false
return
end
pcall(function() guiF:Destroy() end)
func()
end)
end)
local cb = Instance.new("TextButton")
cb.Size = UDim2.fromOffset(160, 32)
cb.Font = FONT
cb.TextSize = 15
cb.Text = "Close menu"
cb.TextColor3 = WHITE
cb.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
cb.BorderSizePixel = 0
cb.LayoutOrder = 4
cb.ZIndex = 9001
cb.Parent = ov
block(cb, 2)
cb.Activated:Connect(function() pcall(function() guiF:Destroy() end) end)
end
local function lock(remote)
if MOB.updateAvail then return end
MOB.updateAvail = true
pcall(function() MOB.PM.flush() end)
MOB.PM.loading = true -- nothing gets saved while the menu is locked
pcall(function() MOB.unload(true) end) -- turns every toggle off, undoes the menu's changes, stops every loop and hotkey
pcall(showLock, remote)
pcall(function() MOB.setMenu(true) end)
if MOB.toast then pcall(MOB.toast, "New update available - open the menu and press Restart script", Color3.fromRGB(255, 220, 90)) end
end
MOB.checkUpdateNow = function() -- one check; returns the newer version number or nil
local head = fetchHead()
if not head then return nil, "failed" end -- v37.74: tell "could not reach GitHub" apart from "up to date"
local v = string.match(head, "version%s*=%s*\"([%d%.]+)\"") -- the version line at the top of the file
if v and isNewer(v, CUR) then return v end
return nil
end
-- v37.74: the check interval is a setting (Settings tab, saved)
MOB.updInterval = math.clamp(tonumber(store.get("updInterval", HH_UPDATE.interval or 15)) or 15, 5, 600)
MOB.updLast, MOB.updStatus = nil, "waiting for the first check"
local function doCheck()
local ok, v, why = pcall(MOB.checkUpdateNow)
MOB.updLast = os.clock()
if not ok or why == "failed" then
MOB.updStatus = "could not reach GitHub"
elseif v then
MOB.updStatus = "version " .. tostring(v) .. " found"
else
MOB.updStatus = "up to date"
end
if ok and v then lock(v) end
return ok and v
end
addHeader(settingsP, "UPDATE CHECKER")
local updLbl = addLabel(settingsP, "Checking soon...")
addStepper(settingsP, "Check For Updates Every (sec)", 5, 600, 5, MOB.updInterval, function(v)
MOB.updInterval = v
pcall(store.set, "updInterval", v)
end)
addAction(settingsP, "Check For Update Now", function()
if MOB.updateAvail then return end
if MOB.toast then MOB.toast("Checking for updates...") end
task.spawn(function()
doCheck()
if not MOB.updateAvail and MOB.toast then MOB.toast("Update check: " .. MOB.updStatus) end
end)
end)
addLabel(settingsP, "How often this version looks for a newer one on GitHub (5 - 600 seconds, saved). When a newer version exists this one stops working and shows Restart script.")
task.spawn(function() -- live status line
while not unloaded do
task.wait(1)
if main.Visible and settingsP.Visible then
local nxt = MOB.updLast and math.max(0, math.ceil(MOB.updInterval - (os.clock() - MOB.updLast))) or nil
updLbl.Text = string.format("This version: %s  |  last check: %s  |  result: %s  |  next check: %s",
CUR, MOB.updLast and (math.floor(os.clock() - MOB.updLast) .. "s ago") or "not yet", MOB.updStatus,
MOB.updateAvail and "stopped (update found)" or (nxt and ("in " .. nxt .. "s") or "in a few seconds"))
end
end
end)
task.spawn(function()
task.wait(8)
while not unloaded and not MOB.updateAvail do
if doCheck() then break end
local waited = 0
while not unloaded and not MOB.updateAvail and waited < MOB.updInterval do -- re-read the setting every half second so a change applies at once
task.wait(0.5)
waited += 0.5
if MOB.updLast and os.clock() - MOB.updLast >= MOB.updInterval then break end
end
end
end)
end
pcall(function() -- About text is built from what the menu actually contains
local names = {}
for _, c in ipairs(tabBar:GetChildren()) do
if c:IsA("TextButton") then table.insert(names, c.Text) end
end
addHeader(settingsP, "ABOUT")
MOB.regCredit(addLabel(settingsP, MOB.CREDIT), true)
addLabel(settingsP, "Heh Heh Menu REBORN V" .. HH_UPDATE.version .. " (PC + mobile). " .. #names .. " tabs: " .. table.concat(names, ", ") .. ". Tap the HH button (or press Right Shift) to open / close the menu. The window scales to your screen on its own; use Menu Size to make it bigger or smaller.")
end)
do -- v36.3 loader helpers: pixel shutters + text scramble
function MOB.shutterMake(parent, color, startScale)
local n = 16
local cols = {}
for k = 1, n do
local c = Instance.new("Frame")
c.Position = UDim2.new((k - 1) / n, 0, 0, 0)
c.Size = UDim2.new(1 / n, 1, startScale, 0)
c.BackgroundColor3 = color
c.BorderSizePixel = 0
c.Active = false
c.ZIndex = 90
c.Parent = parent
cols[k] = c
end
return cols
end
function MOB.shutterMove(cols, target, dur, dir)
local n = #cols
for k, c in ipairs(cols) do
task.delay(((k * 7) % n) * 0.025, function()
if c.Parent then
MOB.TS:Create(c, TweenInfo.new(dur, Enum.EasingStyle.Quad, dir), { Size = UDim2.new(1 / n, 1, target, 0) }):Play()
end
end)
end
end
function MOB.scramble(l, txt)
task.spawn(function()
local chars = "#%&@$ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
local n = #txt
for step = 1, 9 do
if not l.Parent then return end
local out = {}
for i = 1, n do
if i <= (step / 9) * n then
out[i] = string.sub(txt, i, i)
else
local r = math.random(1, #chars)
out[i] = string.sub(chars, r, r)
end
end
l.Text = table.concat(out)
if step % 3 == 1 then sfx("type", 0.9 + step / 9) end
task.wait(0.03)
end
if l.Parent then l.Text = txt end
end)
end
end
;(function() -- v37.74 UPDATE LOG tab
local page = MOB.logP
if not page then return end
addHeader(page, "Heh Heh Menu — REBORN")
addLabel(page, "REBORN has reached the end of its development. There won’t be any further updates, but this version will remain as a snapshot of the work and ideas that went into it.")
addLabel(page, "Thank you to everyone who tried REBORN and supported its development. This isn’t the end of Heh Heh Scripts—just the end of this version.")
addLabel(page, "BOUNDLESS is a separate project currently in development. If you’re interested, you can check it out when it’s ready. No rush, and thank you for being here.")
end)()
;(function() -- v37.64 PERFORMANCE TAB: RAM, FPS, ping, memory breakdown, physics, network, HUD and a few tools
local page = MOB.perfP
if not page then return end
local Stats = game:GetService("Stats")
local function try(fn, d)
local ok, v = pcall(fn)
if ok and v ~= nil then return v end
return d
end
local GREEN, YEL, RED = "#5CFF7A", "#FFD24A", "#FF5C5C"
local GREENC, YELC, REDC = Color3.fromRGB(92, 255, 122), Color3.fromRGB(255, 210, 74), Color3.fromRGB(255, 92, 92)
local function fcol(v) return (v >= 60 and GREEN) or (v >= 30 and YEL) or RED end
local function pcol(v) return (v <= 80 and GREEN) or (v <= 150 and YEL) or RED end
local function rcol(v) return (v < 1500 and GREEN) or (v < 3000 and YEL) or RED end
local P = {
dts = {}, n = 0, cap = 600, acc = 0, frames = 0,
fps = 0, avg = 0, low1 = 0, minFps = math.huge, maxFps = 0,
ping = 0, pingMin = math.huge, pingMax = 0, pingSum = 0, pingCnt = 0, jitter = 0,
ram = 0, ramPeak = 0, heap0 = collectgarbage("count"),
fpsH = {}, pingH = {}, ramH = {}, t0 = os.clock(), http = "not tested yet", memText = nil,
}
local function push(h, v)
h[#h + 1] = v
if #h > 60 then table.remove(h, 1) end
end
local function maxOf(h)
local m = 0
for _, v in ipairs(h) do if v > m then m = v end end
return m
end
local function num(v, f) return type(v) == "number" and string.format(f, v) or "N/A" end
local function clock(sec)
sec = math.floor(sec)
return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
end
local rc = RunService.RenderStepped:Connect(function(dt)
if dt <= 0 then return end
P.dts[(P.n % P.cap) + 1] = dt
P.n += 1
P.acc += dt
P.frames += 1
end)
table.insert(shutdownHooks, function() rc:Disconnect() end)

local function sample()
local acc, fr = P.acc, P.frames
P.acc, P.frames = 0, 0
if acc > 0 then
P.fps = fr / acc
if P.n > 90 then
P.minFps = math.min(P.minFps, P.fps)
P.maxFps = math.max(P.maxFps, P.fps)
end
push(P.fpsH, P.fps)
end
local cnt = math.min(P.n, P.cap)
if cnt >= 30 then
local c, tot = {}, 0
for i = 1, cnt do
c[i] = P.dts[i]
tot += P.dts[i]
end
table.sort(c, function(a, b) return a > b end)
local k = math.max(1, math.floor(cnt * 0.01))
local sm = 0
for i = 1, k do sm += c[i] end
P.low1 = k / sm
P.avg = cnt / tot
end
local ping = try(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end, 0)
if type(ping) ~= "number" or ping <= 0 then ping = try(function() return player:GetNetworkPing() * 1000 end, 0) end
if type(ping) == "number" and ping > 0 then
if P.ping > 0 then P.jitter = P.jitter * 0.8 + math.abs(ping - P.ping) * 0.2 end
P.ping = ping
P.pingMin = math.min(P.pingMin, ping)
P.pingMax = math.max(P.pingMax, ping)
P.pingSum += ping
P.pingCnt += 1
push(P.pingH, ping)
end
local ram = try(function() return Stats:GetTotalMemoryUsageMb() end, 0)
if type(ram) == "number" and ram > 0 then
P.ram = ram
P.ramPeak = math.max(P.ramPeak, ram)
push(P.ramH, ram)
end
end

local function breakdown()
local list = {}
for _, tag in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
local mb = try(function() return Stats:GetMemoryUsageMbForTag(tag) end, 0)
if type(mb) == "number" and mb >= 1 then list[#list + 1] = { tag.Name, mb } end
end
table.sort(list, function(a, b) return a[2] > b[2] end)
local lines = {}
for i = 1, math.min(8, #list) do lines[i] = string.format("%s: %.0f MB", list[i][1], list[i][2]) end
P.memText = #lines > 0 and table.concat(lines, "\n") or "No breakdown available in this game"
end

local function sysText()
local inst = try(function() return Stats.InstanceCount end, nil)
local prim = try(function() return Stats.PrimitivesCount end, nil)
local mov = try(function() return Stats.MovingPrimitivesCount end, nil)
local con = try(function() return Stats.ContactsCount end, nil)
local hb = try(function() return Stats.HeartbeatTimeMs end, nil)
local ph = try(function() return Stats.PhysicsStepTimeMs end, nil)
local pfps = try(function() return workspace:GetRealPhysicsFPS() end, nil)
local rx = try(function() return Stats.DataReceiveKbps end, nil)
local tx = try(function() return Stats.DataSendKbps end, nil)
local up = try(function() return workspace.DistributedGameTime end, 0)
local q = try(function() return (string.gsub(tostring(settings().Rendering.QualityLevel), "Enum.QualityLevel.", "")) end, "?")
return string.format(
"Instances: %s  |  Parts: %s  |  Moving: %s  |  Contacts: %s\nHeartbeat: %s ms  |  Physics step: %s ms  |  Physics FPS: %s\nNetwork IN: %s KB/s  |  OUT: %s KB/s\nPlayers: %d  |  Server uptime: %s  |  Session: %s\nGraphics quality: %s  |  Shadows: %s",
num(inst, "%.0f"), num(prim, "%.0f"), num(mov, "%.0f"), num(con, "%.0f"),
num(hb, "%.1f"), num(ph, "%.2f"), num(pfps, "%.0f"),
num(rx, "%.0f"), num(tx, "%.0f"),
#Players:GetPlayers(), clock(up), clock(os.clock() - P.t0),
q, Lighting.GlobalShadows and "on" or "off")
end

local function fmtAll(rich)
local function C(txt, hex)
if rich then return '<font color="' .. hex .. '">' .. txt .. "</font>" end
return txt
end
local out = {}
out.fps = string.format("FPS: %s  (%.1f ms per frame)\nAverage %.0f  |  1%% low %.0f  |  Min %s  |  Max %.0f",
C(string.format("%.0f", P.fps), fcol(P.fps)), P.fps > 0 and 1000 / P.fps or 0, P.avg, P.low1,
P.minFps == math.huge and "-" or string.format("%.0f", P.minFps), P.maxFps)
local q = (P.ping <= 0 and "N/A") or (P.ping <= 60 and "Excellent") or (P.ping <= 100 and "Good") or (P.ping <= 160 and "Okay") or (P.ping <= 250 and "Poor") or "Bad"
local pavg = P.pingCnt > 0 and P.pingSum / P.pingCnt or 0
out.ping = string.format("PING (you to the server): %s ms  [%s]\nAverage %.0f  |  Min %s  |  Max %.0f  |  Jitter %.1f ms",
C(string.format("%.0f", P.ping), pcol(P.ping)), q, pavg,
P.pingMin == math.huge and "-" or string.format("%.0f", P.pingMin), P.pingMax, P.jitter)
out.http = "Internet latency test (HTTP): " .. P.http
local heap = collectgarbage("count")
out.ram = string.format("RAM (Roblox client): %s MB  (%.2f GB)\nPeak %.0f MB  |  Script heap %.1f MB (%+.1f MB since start)",
C(string.format("%.0f", P.ram), rcol(P.ram)), P.ram / 1024, P.ramPeak, heap / 1024, (heap - P.heap0) / 1024)
return out
end

-- ---------- page layout
local function mkGraph(title)
local f = Instance.new("Frame")
f.Size = UDim2.new(1, -12, 0, 64)
f.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
f.BorderSizePixel = 0
f.ClipsDescendants = true
f.Parent = page
block(f, 2)
local N = 60
local bars = {}
for i = 1, N do
local b = Instance.new("Frame")
b.AnchorPoint = Vector2.new(0, 1)
b.Position = UDim2.new((i - 1) / N, 0, 1, 0)
b.Size = UDim2.new(1 / N, -1, 0, 0)
b.BackgroundColor3 = ACCENT
b.BorderSizePixel = 0
b.Visible = false
b.Parent = f
bars[i] = b
end
local cap = Instance.new("TextLabel")
cap.BackgroundTransparency = 1
cap.Position = UDim2.fromOffset(4, 1)
cap.Size = UDim2.new(1, -8, 0, 14)
cap.Font = FONT
cap.TextSize = 11
cap.TextXAlignment = Enum.TextXAlignment.Left
cap.TextColor3 = Color3.fromRGB(170, 170, 185)
cap.Text = title
cap.ZIndex = 3
cap.Parent = f
return { f = f, bars = bars, N = N, cap = cap, title = title }
end
local function drawGraph(g, hist, scaleMax, colorOf)
local n = #hist
for i = 1, g.N do
local v = hist[n - g.N + i]
local b = g.bars[i]
if v then
b.Size = UDim2.new(1 / g.N, -1, math.clamp(v / scaleMax, 0.03, 1), 0)
b.BackgroundColor3 = colorOf(v)
b.Visible = true
else
b.Visible = false
end
end
g.cap.Text = string.format("%s   (scale 0 - %.0f)", g.title, scaleMax)
end
local function richLabel(text)
local l = addLabel(page, text)
l.RichText = true
return l
end
local L, G = {}, {}
addHeader(page, "PERFORMANCE MONITOR")
L.fps = richLabel("FPS: ...")
G.fps = mkGraph("FPS, last 30 seconds")
L.ping = richLabel("PING: ...")
G.ping = mkGraph("PING (ms), last 30 seconds")
L.http = richLabel("Internet latency test (HTTP): not tested yet")
L.ram = richLabel("RAM: ...")
G.ram = mkGraph("RAM (MB), last 30 seconds")
addHeader(page, "MEMORY BREAKDOWN (TOP 8)")
L.mem = addLabel(page, "Collecting...")
addHeader(page, "SYSTEM")
L.sys = addLabel(page, "Collecting...")

local function render()
local t = fmtAll(true)
L.fps.Text = t.fps
L.ping.Text = t.ping
L.http.Text = t.http
L.ram.Text = t.ram
L.mem.Text = P.memText or "Collecting..."
L.sys.Text = sysText()
drawGraph(G.fps, P.fpsH, math.max(60, math.ceil(maxOf(P.fpsH) / 10) * 10), function(v) return (v >= 60 and GREENC) or (v >= 30 and YELC) or REDC end)
drawGraph(G.ping, P.pingH, math.max(100, math.ceil(maxOf(P.pingH) / 10) * 10), function(v) return (v <= 80 and GREENC) or (v <= 150 and YELC) or REDC end)
drawGraph(G.ram, P.ramH, math.max(500, math.ceil(maxOf(P.ramH) * 1.05 / 10) * 10), function() return ACCENT end)
end

-- ---------- on-screen HUD
local H = { on = false, conns = {} }
local function hudRender()
if not (H.lbl and H.lbl.Parent) then return end
H.lbl.Text = string.format('FPS <font color="%s">%.0f</font>  |  PING <font color="%s">%.0f</font>ms  |  RAM <font color="%s">%.0f</font>MB',
fcol(P.fps), P.fps, pcol(P.ping), P.ping, rcol(P.ram), P.ram)
end
local function hudOff()
H.on = false
for _, c in ipairs(H.conns) do pcall(function() c:Disconnect() end) end
H.conns = {}
if H.gui then pcall(function() H.gui:Destroy() end) end
H.gui, H.lbl = nil, nil
end
local function hudOn()
H.on = true
if H.gui and H.gui.Parent then return end
local g = Instance.new("ScreenGui")
g.Name = "HH_PerfHUD"
g.ResetOnSpawn = false
g.IgnoreGuiInset = true
g.DisplayOrder = 900
g.Parent = MOB.guiRoot()
pcall(MOB.square, g)
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0)
f.Position = UDim2.new(0.5, 0, 0, 8)
f.Size = UDim2.fromOffset(300, 26)
f.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
f.BackgroundTransparency = 0.15
f.BorderSizePixel = 0
f.Active = true
f.Parent = g
block(f, 2, ACCENT)
local l = Instance.new("TextLabel")
l.Size = UDim2.fromScale(1, 1)
l.BackgroundTransparency = 1
l.Font = FONT
l.TextSize = 14
l.RichText = true
l.TextColor3 = WHITE
l.Text = "..."
l.Parent = f
H.gui, H.lbl = g, l
local dragging, dragStart, startPos = false, nil, nil
f.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 then
dragging, dragStart, startPos = true, i.Position, f.Position
end
end)
H.conns[#H.conns + 1] = UIS.InputChanged:Connect(function(i)
if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
local d = i.Position - dragStart
f.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end)
H.conns[#H.conns + 1] = UIS.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
hudRender()
end
table.insert(shutdownHooks, hudOff)

-- ---------- FPS boost (everything it changes is restored when you turn it off)
local B = { saved = nil, tok = 0 }
local function boostOn()
if B.saved then return end
B.tok += 1
local tok = B.tok
local sv = {
q = try(function() return settings().Rendering.QualityLevel end, nil),
gs = Lighting.GlobalShadows,
dec = try(function() return workspace.Terrain.Decoration end, nil),
list = {},
}
B.saved = sv
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
pcall(function() Lighting.GlobalShadows = false end)
pcall(function() workspace.Terrain.Decoration = false end)
local function kill(d)
if d:IsA("PostEffect") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
if d.Enabled then
sv.list[#sv.list + 1] = d
d.Enabled = false
end
end
end
task.spawn(function()
local n = 0
for _, root in ipairs({ Lighting, workspace }) do
for _, d in ipairs(root:GetDescendants()) do
if tok ~= B.tok or B.saved ~= sv then return end
pcall(kill, d)
n += 1
if n % 2500 == 0 then task.wait() end
end
end
end)
end
local function boostOff()
local sv = B.saved
if not sv then return end
B.saved = nil
B.tok += 1
if sv.q then pcall(function() settings().Rendering.QualityLevel = sv.q end) end
pcall(function() Lighting.GlobalShadows = sv.gs end)
if sv.dec ~= nil then pcall(function() workspace.Terrain.Decoration = sv.dec end) end
for _, d in ipairs(sv.list) do
pcall(function() if d.Parent then d.Enabled = true end end)
end
end

-- ---------- tools
local function toast(text, bad)
if MOB.toast then MOB.toast(text, bad and Color3.fromRGB(255, 120, 120) or nil) end
end
local function report()
local t = fmtAll(false)
return table.concat({
"HEH HEH MENU PERFORMANCE REPORT (V" .. HH_UPDATE.version .. ")",
"PlaceId: " .. tostring(game.PlaceId),
t.fps, t.ping, t.http, t.ram,
"Memory breakdown:\n" .. (P.memText or "-"),
sysText(),
}, "\n\n")
end
addHeader(page, "TOOLS")
addToggle(page, "Performance HUD (FPS / ping / RAM on screen, drag it)", hudOn, hudOff)
addToggle(page, "FPS Boost (lower graphics, no particles / effects)", boostOn, boostOff)
local function dropdown(title, options, default, onPick) -- same look as the game tabs' dropdowns (theirs is not in scope here)
local cur, open, optBtns, mainB = default, false, {}, nil
local function label() mainB.Text = title .. ": " .. cur .. "   (tap to change)" end
mainB = addAction(page, title, function()
open = not open
for _, b in ipairs(optBtns) do b.Visible = open end
end)
label()
for _, o in ipairs(options) do
local b = addAction(page, "      " .. o, function()
cur = o
label()
open = false
for _, x in ipairs(optBtns) do x.Visible = false end
onPick(o)
end)
b.Visible = false
optBtns[#optBtns + 1] = b
end
end
dropdown("FPS Cap", { "30", "60", "90", "120", "144", "165", "240", "Unlimited" }, "Not changed", function(o)
local f = getfenv().setfpscap
if not f then
toast("Your executor has no setfpscap", true)
return
end
local v = (o == "Unlimited") and 0 or tonumber(o)
if pcall(f, v) then toast("FPS cap: " .. o) else toast("FPS cap failed", true) end
end)
addAction(page, "Run Internet Latency Test (HTTP)", function()
if P.testing then return end
P.testing = true
task.spawn(function()
local env = getfenv()
local req = env.request or env.http_request or (env.syn and env.syn.request) or (env.http and env.http.request)
local res = {}
for _ = 1, 4 do
local t0 = os.clock()
local ok
if req then
ok = pcall(req, { Url = "https://www.roblox.com/robots.txt", Method = "GET" })
else
ok = pcall(function() return game:HttpGet("https://www.roblox.com/robots.txt") end)
end
if ok then res[#res + 1] = (os.clock() - t0) * 1000 end
task.wait(0.2)
end
if #res > 0 then
local sm, mn, mx = 0, math.huge, 0
for _, v in ipairs(res) do
sm += v
mn = math.min(mn, v)
mx = math.max(mx, v)
end
P.http = string.format("avg %.0f ms  |  min %.0f  |  max %.0f  (%d requests)", sm / #res, mn, mx, #res)
else
P.http = "failed (your executor blocked the request)"
end
P.testing = false
toast("Latency test: " .. P.http)
pcall(render)
end)
end)
addAction(page, "Free Script Memory (garbage collect)", function()
local before = collectgarbage("count")
local ok = pcall(collectgarbage, "collect")
local after = collectgarbage("count")
if ok then
toast(string.format("Script memory %.1f MB -> %.1f MB", before / 1024, after / 1024))
else
toast("Garbage collect is blocked here", true)
end
end)
addAction(page, "Copy Performance Report", function()
local env = getfenv()
local f = env.setclipboard or env.toclipboard or (env.Clipboard and env.Clipboard.set)
if f and pcall(f, report()) then toast("Performance report copied") else toast("No clipboard function in your executor", true) end
end)
addAction(page, "Reset Min / Max / Averages", function()
P.minFps, P.maxFps = math.huge, 0
P.pingMin, P.pingMax, P.pingSum, P.pingCnt, P.jitter = math.huge, 0, 0, 0, 0
P.ramPeak = P.ram
toast("Performance stats reset")
end)

pcall(sample)
pcall(breakdown)
pcall(render)
task.spawn(function()
local k = 0
while not unloaded do
task.wait(0.5)
k += 1
pcall(sample)
local viewing = main.Visible and page.Visible
if viewing then
if k % 4 == 1 then pcall(breakdown) end
pcall(render)
end
if H.on then pcall(hudRender) end
end
end)
end)()
;(function()
local TweenService = game:GetService("TweenService")
local rng = Random.new()
local accent = ACCENT
local function loaderCalm() return MOB.fxOn == false or (MOB.fxK or 1) <= 0 or (MOB.animK or 1) == 0 end -- v39.99: UI Effects off, intensity 0 or animation speed 0
main.Visible = false
hh.Visible = false
local ls = Instance.new("ScreenGui")
ls.Name = "HH_Loading"
ls.IgnoreGuiInset = true
ls.ResetOnSpawn = false
ls.DisplayOrder = 1000
ls.Parent = MOB.guiRoot()
MOB.loadGui = ls -- v37.74: the mouse fix keeps the cursor free while the loading screen is up
MOB.square(ls)
local bgf = Instance.new("Frame")
bgf.Size = UDim2.fromScale(1, 1)
bgf.BackgroundColor3 = WHITE
bgf.BorderSizePixel = 0
bgf.Parent = ls
pcall(function() -- v37.74: a Modal button frees the mouse even while Shift Lock is on
local md = Instance.new("TextButton")
md.Name = "HH_ModalFree"
md.Text = ""
md.Modal = true
md.BackgroundTransparency = 1
md.BorderSizePixel = 0
md.Size = UDim2.fromOffset(1, 1)
md.ZIndex = 0
md.Parent = bgf
end)
table.insert(shutdownHooks, function()
if ls.Parent then ls:Destroy() end
end)
do -- v37.54: loading screen loop sound, plays until you leave the loading screen
local loadMusic = Instance.new("Sound")
loadMusic.Name = "HH_LoadingLoop"
loadMusic.SoundId = "rbxassetid://95362043847473"
loadMusic.Looped = true
loadMusic.Volume = store.get("loadMusicVol", 0.6)
loadMusic.Parent = SoundService
pcall(function() if store.get("loadMusicOn", true) then loadMusic:Play() end end)
MOB.loadSound = loadMusic -- v37.64: the loader's equalizer reads its loudness
function MOB.stopLoadMusic()
local m = loadMusic
loadMusic = nil
MOB.loadSound = nil
if m then pcall(function() m:Stop() m:Destroy() end) end
end
function MOB.fadeLoadMusic(dur) -- v37.64: fade the loop out instead of cutting it
local m = loadMusic
if not m then return end
dur = dur or 1.5
pcall(function() TweenService:Create(m, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play() end)
task.delay(dur + 0.1, function() if loadMusic == m then MOB.stopLoadMusic() end end)
end
ls.Destroying:Connect(MOB.stopLoadMusic) -- the loading screen is gone for any reason (exit, unload, kick)
table.insert(shutdownHooks, MOB.stopLoadMusic)
end
do -- v36.3: intro, black pixel shutters lift off the screen
MOB.creditCheck(false)
local intro = MOB.shutterMake(ls, BLACK, 1)
sfx("whooshUp")
MOB.shutterMove(intro, 0, 0.35, Enum.EasingDirection.In)
task.delay(1.2, function() for _, c in ipairs(intro) do c:Destroy() end end)
end
local grad = Instance.new("UIGradient")
grad.Rotation = 90
grad.Color = ColorSequence.new(Color3.fromRGB(6, 6, 9), accent:Lerp(BLACK, 0.82))
grad.Parent = bgf
for k = 0, 89 do -- v36: CRT scanlines over the whole screen
local sl = Instance.new("Frame")
sl.Size = UDim2.new(1, 0, 0, 1)
sl.Position = UDim2.new(0, 0, k / 90, 0)
sl.BackgroundColor3 = BLACK
sl.BackgroundTransparency = 0.8
sl.BorderSizePixel = 0
sl.Active = false
sl.ZIndex = 30
sl.Parent = bgf
end
for _ = 1, 38 do
local sq = Instance.new("Frame")
local sz = rng:NextInteger(3, 13)
sq.Size = UDim2.fromOffset(sz, sz)
sq.BackgroundColor3 = (rng:NextNumber() < 0.3) and WHITE or accent
sq.BackgroundTransparency = rng:NextNumber(0.45, 0.8)
sq.BorderSizePixel = 0
sq.Rotation = 0
sq.Parent = bgf
task.spawn(function()
task.wait(rng:NextNumber(0, 1.5))
while ls.Parent and sq.Parent do
local x = rng:NextNumber(0.02, 0.98)
sq.Position = UDim2.fromScale(x, 1.05)
local duration = rng:NextNumber(3, 5)
local tw = TweenService:Create(sq, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
Position = UDim2.fromScale(x, -0.05),
})
tw:Play()
tw.Completed:Wait()
end
end)
end
local holder = Instance.new("Frame")
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.4)
holder.Size = UDim2.fromOffset(400, 190)
holder.BackgroundTransparency = 1
holder.Parent = bgf
local function mkText(text, cx, cy, w, h, align, tsize, color)
local l = Instance.new("TextLabel")
l.AnchorPoint = Vector2.new(0.5, 0.5)
l.Position = UDim2.fromOffset(cx, cy)
l.Size = UDim2.fromOffset(w, h)
l.BackgroundTransparency = 1
l.Font = FONT
l.TextSize = tsize
l.TextColor3 = color
l.TextXAlignment = align
l.Text = text
l.Parent = holder
local st = Instance.new("UIStroke")
st.LineJoinMode = Enum.LineJoinMode.Miter
st.Thickness = 3
st.Color = BLACK
st.Parent = l
local sc = Instance.new("UIScale")
sc.Scale = 0
sc.Parent = l
return sc
end
local sc1 = mkText("Heh", 95, 35, 190, 70, Enum.TextXAlignment.Right, 64, accent)
local sc2 = mkText("Heh", 305, 35, 190, 70, Enum.TextXAlignment.Left, 64, accent)
local gA = mkText("Menu", 200, 110, 400, 70, Enum.TextXAlignment.Center, 64, Color3.fromRGB(255, 40, 80)) -- v36: RGB-split glitch layers
local gB = mkText("Menu", 200, 110, 400, 70, Enum.TextXAlignment.Center, 64, Color3.fromRGB(40, 220, 255))
for _, g in ipairs({ gA, gB }) do
local lb = g.Parent
lb.ZIndex = 0
lb.TextTransparency = 0.25
local sk = lb:FindFirstChildOfClass("UIStroke")
if sk then sk:Destroy() end
end
task.spawn(function()
while ls.Parent and not unloaded do
task.wait(rng:NextNumber(0.5, 1.5))
if rng:NextNumber() < 0.5 then sfx("glitch") end
for _ = 1, 4 do
if not ls.Parent then break end
local dx = rng:NextInteger(-9, 9)
gA.Parent.Position = UDim2.fromOffset(200 + dx, 110 + rng:NextInteger(-3, 3))
gB.Parent.Position = UDim2.fromOffset(200 - dx, 110 + rng:NextInteger(-3, 3))
task.wait(0.05)
end
gA.Parent.Position = UDim2.fromOffset(200, 110)
gB.Parent.Position = UDim2.fromOffset(200, 110)
end
end)
local sc3 = mkText("Menu", 200, 110, 400, 70, Enum.TextXAlignment.Center, 64, WHITE)
local sc4 = mkText("Heh Heh Menu REBORN V" .. HH_UPDATE.version, 200, 165, 400, 24, Enum.TextXAlignment.Center, 16, Color3.fromRGB(170, 170, 185))
local sc5 = mkText("Welcome, " .. tostring((game:GetService("Players").LocalPlayer or {}).Name or "Player"), 200, 205, 400, 30, Enum.TextXAlignment.Center, 24, accent)
local tagF = Instance.new("Frame") -- v36: REBORN stamp that slams onto the logo
tagF.AnchorPoint = Vector2.new(0.5, 0.5)
tagF.Position = UDim2.fromOffset(335, 88)
tagF.Size = UDim2.fromOffset(112, 28)
tagF.Rotation = 0
tagF.BackgroundColor3 = accent
tagF.BorderSizePixel = 0
tagF.ZIndex = 6
tagF.Parent = holder
block(tagF, 3)
do
local tt = Instance.new("TextLabel")
tt.Size = UDim2.fromScale(1, 1)
tt.BackgroundTransparency = 1
tt.Font = FONT
tt.TextSize = 20
tt.Text = "REBORN"
tt.TextColor3 = BLACK
tt.ZIndex = 7
tt.Parent = tagF
end
local sc7 = Instance.new("UIScale")
sc7.Scale = 0
sc7.Parent = tagF
local tagV = Instance.new("Frame") -- v36.3: version stamp, mirrors the REBORN stamp
tagV.AnchorPoint = Vector2.new(0.5, 0.5)
tagV.Position = UDim2.fromOffset(65, 88)
tagV.Size = UDim2.fromOffset(84, 28)
tagV.BackgroundColor3 = WHITE
tagV.BorderSizePixel = 0
tagV.ZIndex = 6
tagV.Parent = holder
block(tagV, 3)
do
local tvt = Instance.new("TextLabel")
tvt.Size = UDim2.fromScale(1, 1)
tvt.BackgroundTransparency = 1
tvt.Font = FONT
tvt.TextSize = 20
tvt.Text = "V" .. HH_UPDATE.version
tvt.TextColor3 = BLACK
tvt.ZIndex = 7
tvt.Parent = tagV
end
local sc9 = Instance.new("UIScale")
sc9.Scale = 0
sc9.Parent = tagV
local logo = Instance.new("Frame") -- v36.1: pixel "R" logo
logo.Name = "HH_Logo"
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.Position = UDim2.fromOffset(200, -50)
logo.Size = UDim2.fromOffset(68, 68)
logo.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
logo.BorderSizePixel = 0
logo.ClipsDescendants = true
logo.ZIndex = 5
logo.Parent = holder
local logoStroke = block(logo, 4, accent)
for r, row in ipairs({ "11110", "10001", "10001", "11110", "10100", "10010", "10001" }) do
for c = 1, 5 do
if string.sub(row, c, c) == "1" then
local px = Instance.new("Frame")
px.Position = UDim2.fromOffset(14 + (c - 1) * 8, 6 + (r - 1) * 8)
px.Size = UDim2.fromOffset(7, 7)
px.BackgroundColor3 = (c == 1) and accent or WHITE
px.BorderSizePixel = 0
px.ZIndex = 6
px.Parent = logo
end
end
end
local logoScan = Instance.new("Frame")
logoScan.Size = UDim2.new(1, 0, 0, 3)
logoScan.Position = UDim2.fromScale(0, -0.05)
logoScan.BackgroundColor3 = accent
logoScan.BackgroundTransparency = 0.3
logoScan.BorderSizePixel = 0
logoScan.ZIndex = 8
logoScan.Parent = logo
task.spawn(function()
while ls.Parent and not unloaded do
logoScan.Position = UDim2.fromScale(0, -0.05)
TweenService:Create(logoScan, TweenInfo.new(1.3, Enum.EasingStyle.Linear), { Position = UDim2.fromScale(0, 1.02) }):Play()
task.wait(1.7)
end
end)
TweenService:Create(logoStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.55 }):Play()
for _, side in ipairs({ -1, 1 }) do -- flat accent rails either side of the logo
local rail = Instance.new("Frame")
rail.AnchorPoint = Vector2.new(side == -1 and 1 or 0, 0.5)
rail.Position = UDim2.fromOffset(200 + side * 44, -50)
rail.Size = UDim2.fromOffset(120, 3)
rail.BackgroundColor3 = accent
rail.BorderSizePixel = 0
rail.ZIndex = 4
rail.Parent = holder
local rg = Instance.new("UIGradient")
rg.Transparency = NumberSequence.new(side == -1 and { NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) } or { NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
rg.Parent = rail
end
local sc8 = Instance.new("UIScale")
sc8.Scale = 0
sc8.Parent = logo
local line = Instance.new("Frame")
line.AnchorPoint = Vector2.new(0.5, 0.5)
line.Position = UDim2.fromOffset(200, 146)
line.Size = UDim2.fromOffset(0, 3)
line.BackgroundColor3 = accent
line.BorderSizePixel = 0
line.Parent = holder
local function pop(sc)
TweenService:Create(sc, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
local barBack = Instance.new("Frame")
barBack.AnchorPoint = Vector2.new(0.5, 0.5)
barBack.Position = UDim2.fromScale(0.5, 0.72)
barBack.Size = UDim2.fromOffset(340, 16)
barBack.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
barBack.BorderSizePixel = 0
barBack.Parent = bgf
block(barBack, 2)
do -- auto scale the loading logo on small / big screens
local hs = Instance.new("UIScale")
hs.Parent = holder
local function lsFit()
local v = MOB.vps()
hs.Scale = math.clamp(math.min(v.X / 460, v.Y / 470), 0.5, 1.4)
end
lsFit()
ls:GetPropertyChangedSignal("AbsoluteSize"):Connect(lsFit)
end
local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = accent
fill.BorderSizePixel = 0
fill.Parent = barBack
local fillGradient = Instance.new("UIGradient")
fillGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, accent:Lerp(BLACK, 0.12)),
ColorSequenceKeypoint.new(0.5, accent:Lerp(WHITE, 0.18)),
ColorSequenceKeypoint.new(1, accent),
})
fillGradient.Parent = fill
local function mkSmall(yOff)
local l = Instance.new("TextLabel")
l.AnchorPoint = Vector2.new(0.5, 0.5)
l.Position = UDim2.new(0.5, 0, 0.72, yOff)
l.Size = UDim2.fromOffset(300, 20)
l.BackgroundTransparency = 1
l.Font = FONT
l.TextSize = 16
l.TextColor3 = Color3.fromRGB(190, 190, 200)
l.Parent = bgf
return l
end
local status = mkSmall(-26)
local pct = mkSmall(24)
status.Text = "Starting..."
pct.Text = "0%"
do -- v37.77: the loading screen follows your menu theme LIVE (static colours, Rainbow and every animated theme)
MOB.loadReady = false
local cur = accent
local marked, grads = {}, {}
local function check(d)
if not d.Parent then return end
if d:IsA("GuiObject") and d ~= fill and d.BackgroundColor3 == cur then marked[#marked + 1] = { d, "BackgroundColor3", cur } end
if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.TextColor3 == cur then marked[#marked + 1] = { d, "TextColor3", cur } end
if d:IsA("UIStroke") and d.Color == cur then marked[#marked + 1] = { d, "Color", cur } end
if d:IsA("UIGradient") and d ~= grad and d ~= fillGradient then
for _, k in ipairs(d.Color.Keypoints) do
if k.Value == cur then grads[#grads + 1] = d break end
end
end
end
for _, d in ipairs(ls:GetDescendants()) do check(d) end
ls.DescendantAdded:Connect(function(d) task.defer(check, d) end)
local purgeT = 0
local rc = RunService.RenderStepped:Connect(function(dt)
if unloaded then return end
local nc = ACCENT
if nc ~= cur then
for i = #marked, 1, -1 do
local m = marked[i]
if m[1].Parent then
if m[1][m[2]] == m[3] then m[1][m[2]] = nc m[3] = nc end
else
table.remove(marked, i)
end
end
for i = #grads, 1, -1 do
local gd = grads[i]
if gd.Parent then
local kps, changed = {}, false
for j, k in ipairs(gd.Color.Keypoints) do
if k.Value == cur then kps[j] = ColorSequenceKeypoint.new(k.Time, nc) changed = true else kps[j] = k end
end
if changed then gd.Color = ColorSequence.new(kps) end
else
table.remove(grads, i)
end
end
grad.Color = ColorSequence.new(Color3.fromRGB(6, 6, 9), nc:Lerp(BLACK, 0.82))
fillGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, nc:Lerp(BLACK, 0.12)),
ColorSequenceKeypoint.new(0.5, nc:Lerp(WHITE, 0.18)),
ColorSequenceKeypoint.new(1, nc),
})
if not MOB.loadReady then fill.BackgroundColor3 = nc end
cur = nc
accent = nc -- everything the loader builds from now on uses the live colour too
end
if MOB.loadReady then fill.BackgroundColor3 = cur:Lerp(WHITE, 0.5 + 0.5 * math.sin(os.clock() * 6.3)) end
purgeT += dt
if purgeT > 1 then -- drop finished sparks from the list
purgeT = 0
for i = #marked, 1, -1 do if not marked[i][1].Parent then table.remove(marked, i) end end
end
end)
ls.Destroying:Connect(function() rc:Disconnect() end)
end
;(function(bgf, holder, barBack, fill, accent, ls, TS2)
local glow = Instance.new("Frame")
glow.AnchorPoint = Vector2.new(0.5, 0.5)
glow.Position = UDim2.fromOffset(200, 78)
glow.Size = UDim2.fromOffset(290, 290)
glow.BackgroundColor3 = accent
glow.BackgroundTransparency = 0.9
glow.BorderSizePixel = 0
glow.ZIndex = 0
glow.Parent = holder
glow.Rotation = 0 -- flat pulsing square
TS2:Create(glow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(350, 350) }):Play()
for _, d in ipairs({ { 200, 0.45, 14, 1 }, { 262, 0.72, 22, -1 } }) do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.fromOffset(200, 78)
f.Size = UDim2.fromOffset(d[1], d[1])
f.BackgroundTransparency = 1
f.BorderSizePixel = 0
f.ZIndex = 0
f.Parent = holder
local stl = Instance.new("UIStroke")
stl.LineJoinMode = Enum.LineJoinMode.Miter
stl.Thickness = 2
stl.Color = accent
stl.Transparency = d[2]
stl.Parent = f
TS2:Create(stl, TweenInfo.new(d[3] / 10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = math.min(1, d[2] + 0.25) }):Play()
end
for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
for i = 1, 2 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(c[1], c[2])
f.Position = UDim2.new(c[1], c[1] == 0 and 20 or -20, c[2], c[2] == 0 and 20 or -20)
f.Size = i == 1 and UDim2.fromOffset(34, 3) or UDim2.fromOffset(3, 34)
f.BackgroundColor3 = accent
f.BorderSizePixel = 0
f.Parent = bgf
end
end
fill.ClipsDescendants = true
bgf.Active = true -- the loading screen swallows every tap / click
for _, y in ipairs({ 0, 1 }) do -- v36 SQUARE: flat accent bars top and bottom, like a real menu loader
local eb = Instance.new("Frame")
eb.AnchorPoint = Vector2.new(0, y)
eb.Position = UDim2.fromScale(0, y)
eb.Size = UDim2.new(1, 0, 0, 6)
eb.BackgroundColor3 = accent
eb.BorderSizePixel = 0
eb.ZIndex = 31
eb.Parent = bgf
end
local verL = Instance.new("TextLabel")
verL.AnchorPoint = Vector2.new(1, 1)
verL.Position = UDim2.new(1, -26, 1, -30)
verL.Size = UDim2.fromOffset(340, 20)
verL.BackgroundTransparency = 1
verL.Font = FONT
verL.TextSize = 14
verL.TextXAlignment = Enum.TextXAlignment.Right
verL.TextColor3 = accent
verL.Text = "REBORN V" .. HH_UPDATE.version .. "  //  PC"
verL.ZIndex = 5
verL.Parent = bgf
MOB.verL = verL
local madeL = Instance.new("TextLabel")
madeL.AnchorPoint = Vector2.new(0.5, 1)
madeL.Position = UDim2.new(0.5, 0, 1, -22)
madeL.Size = UDim2.fromOffset(320, 22)
madeL.BackgroundTransparency = 1
madeL.Font = FONT
madeL.TextSize = 17
madeL.TextColor3 = WHITE
madeL.Text = MOB.CREDIT
MOB.regCredit(madeL, false)
madeL.ZIndex = 5
madeL.Parent = bgf
block(madeL, 2)
local drop = Instance.new("Frame") -- hard pixel shadow behind the bar
drop.AnchorPoint = Vector2.new(0.5, 0.5)
drop.Position = UDim2.new(0.5, 4, 0.72, 4)
drop.Size = barBack.Size
drop.BackgroundColor3 = BLACK
drop.BackgroundTransparency = 0.35
drop.ZIndex = 0
drop.BorderSizePixel = 0
drop.Parent = bgf
for k = 1, 19 do -- chunky segments across the bar
local seg = Instance.new("Frame")
seg.Position = UDim2.new(k / 20, -1, 0, 0)
seg.Size = UDim2.new(0, 2, 1, 0)
seg.BackgroundColor3 = BLACK
seg.BorderSizePixel = 0
seg.ZIndex = 3
seg.Parent = barBack
end
local sh = Instance.new("Frame")
sh.Size = UDim2.new(0.35, 0, 1, 0)
sh.Position = UDim2.fromScale(-0.4, 0)
sh.BackgroundColor3 = Color3.new(1, 1, 1)
sh.BackgroundTransparency = 0.5
sh.BorderSizePixel = 0
sh.ZIndex = 2
sh.Parent = fill
local sg = Instance.new("UIGradient")
sg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
sg.Parent = sh
TS2:Create(sh, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.fromScale(1.1, 0) }):Play()
local tip = Instance.new("TextLabel")
tip.AnchorPoint = Vector2.new(0.5, 0.5)
tip.Position = UDim2.new(0.5, 0, 0.9, 0)
tip.Size = UDim2.fromOffset(340, 22)
tip.BackgroundTransparency = 1
tip.Font = FONT
tip.TextSize = 14
tip.TextColor3 = Color3.fromRGB(150, 150, 165)
tip.TextWrapped = true
tip.Parent = bgf
local tips = {
"Tip: tap the HH button to open or close the menu",
"Tip: FIND searches the mods in the current tab",
"Tip: drag the HH button anywhere you like",
"Tip: the ESP tab has Hitbox ESP, Tracers and Info Tags",
"Tip: Settings has Turn ALL Mods OFF",
"Tip: Extra has themes and a picture background",
"Tip: Theme Studio makes custom colours, fonts and scanlines",
"Tip: RightShift opens and closes the menu",
"Tip: the Performance tab shows your FPS, ping and RAM",
}
task.spawn(function()
local i = 0
while ls.Parent and not unloaded do
i = i % #tips + 1
tip.Text = tips[i]
task.wait(1.4)
end
end)
end)(bgf, holder, barBack, fill, accent, ls, TweenService)
do -- v39.00 loader polish: edge vignette, live percent that follows the bar, glowing bar tip
local RS = game:GetService("RunService")
local calm = loaderCalm()
for _, e in ipairs({ { 0, 0, 1, 0.2, 90 }, { 0, 0.8, 1, 0.2, 270 }, { 0, 0, 0.14, 1, 0 }, { 0.86, 0, 0.14, 1, 180 } }) do
local v = Instance.new("Frame")
v.Position = UDim2.fromScale(e[1], e[2])
v.Size = UDim2.fromScale(e[3], e[4])
v.BackgroundColor3 = BLACK
v.BorderSizePixel = 0
v.Active = false
v.ZIndex = 1
local vg = Instance.new("UIGradient")
vg.Rotation = e[5]
vg.Transparency = NumberSequence.new(0.35, 1)
vg.Parent = v
v.Parent = bgf
end
local halo = Instance.new("Frame")
halo.AnchorPoint = Vector2.new(0.5, 0.5)
halo.Size = UDim2.fromOffset(16, 34)
halo.BackgroundTransparency = 0.8
halo.BorderSizePixel = 0
halo.Active = false
halo.ZIndex = 5
acc(halo)
halo.Parent = barBack
local tipF = Instance.new("Frame")
tipF.AnchorPoint = Vector2.new(0.5, 0.5)
tipF.Size = UDim2.fromOffset(4, 24)
tipF.BackgroundColor3 = WHITE
tipF.BorderSizePixel = 0
tipF.Active = false
tipF.ZIndex = 6
tipF.Parent = barBack
if not calm then
TweenService:Create(halo, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.92 }):Play()
end
local lastP = -1
local hbc
hbc = RS.Heartbeat:Connect(function()
if not ls.Parent or not barBack.Parent then hbc:Disconnect() return end
local bw = math.max(1, barBack.AbsoluteSize.X)
local r = math.clamp(fill.AbsoluteSize.X / bw, 0, 1)
local p = math.floor(r * 100 + 0.5)
if p ~= lastP then lastP = p pct.Text = p .. "%" end
tipF.Position = UDim2.new(r, 0, 0.5, 0)
halo.Position = tipF.Position
tipF.Visible = r > 0.01 and r < 0.995
halo.Visible = tipF.Visible
end)
end
do
local TS2 = TweenService
local lconns = {}
local function lbind(sig, fn)
local c = sig:Connect(fn)
table.insert(lconns, c)
end
ls.Destroying:Connect(function()
for _, c in ipairs(lconns) do pcall(function() c:Disconnect() end) end
end)
TS2:Create(grad, TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 450 }):Play()
local scan = Instance.new("Frame")
scan.Size = UDim2.new(1, 0, 0, 2)
scan.BackgroundColor3 = accent
scan.BackgroundTransparency = 0.75
scan.BorderSizePixel = 0
scan.ZIndex = 0
scan.Parent = bgf
scan.Visible = not loaderCalm()
task.spawn(function()
while ls.Parent and not unloaded and not loaderCalm() do
scan.Position = UDim2.fromScale(0, -0.02)
local tw = TS2:Create(scan, TweenInfo.new(2.6, Enum.EasingStyle.Linear), { Position = UDim2.fromScale(0, 1.02) })
tw:Play()
tw.Completed:Wait()
task.wait(0.4)
end
end)
for k = 1, 14 do -- v36.1: falling data columns behind the logo
task.spawn(function()
local col = Instance.new("TextLabel")
local lines = {}
for j = 1, 10 do lines[j] = tostring(math.random(0, 1)) end
col.BackgroundTransparency = 1
col.Font = Enum.Font.Code
col.TextSize = 12
col.TextColor3 = accent
col.TextTransparency = 0.7
col.TextYAlignment = Enum.TextYAlignment.Top
col.Size = UDim2.fromOffset(14, 150)
col.Text = table.concat(lines, "\n")
col.ZIndex = 1
col.Parent = bgf
local x = k / 15
task.wait(math.random() * 2)
while ls.Parent and not unloaded and not loaderCalm() do
col.Position = UDim2.new(x, 0, 0, -160)
local tw = TS2:Create(col, TweenInfo.new(3 + math.random() * 3, Enum.EasingStyle.Linear), { Position = UDim2.new(x, 0, 1, 10) })
tw:Play()
tw.Completed:Wait()
end
end)
end
local dots = {}
for i = 1, 10 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
local sz = 9 - i * 0.7
f.Size = UDim2.fromOffset(sz, sz)
f.BackgroundColor3 = (i == 1) and WHITE or accent
f.BackgroundTransparency = 0.1 + i * 0.07
f.BorderSizePixel = 0
f.ZIndex = 0
f.Parent = holder
dots[i] = f
end
local spin = {} -- v36.3: block spinner left of the progress bar + elapsed time
for i = 1, 8 do
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Size = UDim2.fromOffset(5, 5)
f.BackgroundColor3 = accent
f.BorderSizePixel = 0
f.ZIndex = 5
f.Parent = bgf
spin[i] = f
end
local sp0, t0 = 0, os.clock()
lbind(RunService.RenderStepped, function(dt)
sp0 += dt
for i, f in ipairs(spin) do
local a = (i / 8) * math.pi * 2
f.Position = UDim2.new(0.5, math.cos(a) * 14 - 205, 0.72, math.sin(a) * 14)
f.BackgroundTransparency = ((sp0 * 8 - i) % 8) / 8
end
if MOB.verL and MOB.verL.Parent then MOB.verL.Text = string.format("REBORN V%s  //  PC  //  T+%.1fs", HH_UPDATE.version, os.clock() - t0) end
end)
local ot = 0
lbind(RunService.RenderStepped, function(dt)
ot += dt
for i, f in ipairs(dots) do
local a = ot * 1.7 - i * 0.16
f.Position = UDim2.fromOffset(200 + math.cos(a) * 170, 78 + math.sin(a) * 98)
f.Rotation = 0
end
end)
lbind(RunService.RenderStepped, function()
local pv = math.floor(fill.Size.X.Scale * 100 + 0.5)
pct.Text = pv .. "%"
if pv >= (MOB.loadTick or 0) + 4 and pv < 100 then
MOB.loadTick = pv
sfx("tick", 0.8 + pv / 120)
end
end)
local sacc = 0
lbind(RunService.RenderStepped, function(dt)
sacc += dt
local s = fill.Size.X.Scale
if sacc < 0.035 or s <= 0.01 or s >= 0.999 then return end
sacc = 0
local sp = Instance.new("Frame")
local sz = math.random(3, 5)
sp.AnchorPoint = Vector2.new(0.5, 0.5)
sp.Size = UDim2.fromOffset(sz, sz)
sp.BackgroundColor3 = (math.random() < 0.4) and WHITE or accent
sp.BorderSizePixel = 0
sp.ZIndex = 5
local x = barBack.AbsolutePosition.X + fill.AbsoluteSize.X
local y = barBack.AbsolutePosition.Y + barBack.AbsoluteSize.Y / 2
sp.Position = UDim2.fromOffset(x, y)
sp.Parent = bgf
TS2:Create(sp, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.fromOffset(x + math.random(-8, 22), y - math.random(14, 38)),
BackgroundTransparency = 1,
}):Play()
Debris:AddItem(sp, 0.6)
end)
task.delay(1.9, function()
if not ls.Parent then return end
for _, l in ipairs(holder:GetChildren()) do
if l:IsA("TextLabel") and (l.Text == "Heh" or l.Text == "Menu") then
local sc = l:FindFirstChildOfClass("UIScale")
if sc then
TS2:Create(sc, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.05 }):Play()
end
end
end
end)
task.spawn(function()
task.wait(2.4)
while ls.Parent and not unloaded do
for _, l in ipairs(holder:GetChildren()) do
if l:IsA("TextLabel") and l.Text == "Menu" then
local p0, c0 = l.Position, l.TextColor3
for _ = 1, 4 do
l.Position = p0 + UDim2.fromOffset(math.random(-6, 6), math.random(-2, 2))
l.TextColor3 = (math.random() < 0.5) and accent or Color3.fromRGB(120, 220, 255)
task.wait(0.04)
end
l.Position, l.TextColor3 = p0, c0
end
end
task.wait(1.6 + math.random() * 1.6)
end
end)
MOB.loadBurst = function()
if not ls.Parent or loaderCalm() then return end
local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = WHITE
flash.BackgroundTransparency = 0.55
flash.BorderSizePixel = 0
flash.ZIndex = 50
flash.Parent = ls
TS2:Create(flash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
for i = 1, 2 do
local r = Instance.new("Frame")
r.AnchorPoint = Vector2.new(0.5, 0.5)
r.Position = UDim2.fromScale(0.5, 0.4)
r.Size = UDim2.fromOffset(20, 20)
r.BackgroundTransparency = 1
r.BorderSizePixel = 0
r.ZIndex = 49
r.Parent = ls
local st = Instance.new("UIStroke")
st.LineJoinMode = Enum.LineJoinMode.Miter
st.Thickness = 3
st.Color = (i == 1) and accent or WHITE
st.Parent = r
TS2:Create(r, TweenInfo.new(0.55 + i * 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = UDim2.fromOffset(700 * i, 700 * i),
}):Play()
TS2:Create(st, TweenInfo.new(0.55 + i * 0.1), { Transparency = 1 }):Play()
end
for _ = 1, 30 do
local f = Instance.new("Frame")
local sz = math.random(5, 11)
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.fromScale(0.5, 0.4)
f.Size = UDim2.fromOffset(sz, sz)
f.BackgroundColor3 = (math.random() < 0.35) and WHITE or accent
f.BorderSizePixel = 0
f.ZIndex = 48
f.Parent = ls
local a, d = math.random() * math.pi * 2, math.random(120, 360)
TS2:Create(f, TweenInfo.new(0.55 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.new(0.5, math.cos(a) * d, 0.4, math.sin(a) * d),
BackgroundTransparency = 1,
}):Play()
end
end
end
MOB.loadSlam = function() -- v36.1: logo slam: flash, flat shockwaves, screen shake
if not ls.Parent or loaderCalm() then return end
local fl = Instance.new("Frame")
fl.Size = UDim2.fromScale(1, 1)
fl.BackgroundColor3 = WHITE
fl.BackgroundTransparency = 0.7
fl.BorderSizePixel = 0
fl.ZIndex = 45
fl.Parent = ls
TweenService:Create(fl, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
Debris:AddItem(fl, 0.4)
for i = 1, 2 do
local r = Instance.new("Frame")
r.AnchorPoint = Vector2.new(0.5, 0.5)
r.Position = UDim2.fromScale(0.5, 0.4)
r.Size = UDim2.fromOffset(30, 30)
r.BackgroundTransparency = 1
r.BorderSizePixel = 0
r.ZIndex = 44
r.Parent = ls
local st = Instance.new("UIStroke")
st.LineJoinMode = Enum.LineJoinMode.Miter
st.Thickness = 4
st.Color = (i == 1) and WHITE or accent
st.Parent = r
TweenService:Create(r, TweenInfo.new(0.45 + i * 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(800 * i, 800 * i) }):Play()
TweenService:Create(st, TweenInfo.new(0.45 + i * 0.12), { Transparency = 1 }):Play()
Debris:AddItem(r, 0.8)
end
task.spawn(function()
local p0 = holder.Position
for _ = 1, 9 do
holder.Position = p0 + UDim2.fromOffset(math.random(-8, 8), math.random(-5, 5))
task.wait(0.03)
end
holder.Position = p0
end)
end
do -- v37.64 EXTRA LOADER VFX (same blocky style): music equalizer, neon floor grid, sonar squares, beat flash, cursor trail, title shimmer
local vconns = {}
ls.Destroying:Connect(function()
for _, c in ipairs(vconns) do pcall(function() c:Disconnect() end) end
end)
function MOB.loadSparks(x, y, n, spread) -- pixel burst (also used by the menu button)
if loaderCalm() then return end
for _ = 1, math.max(1, math.floor(n * math.min(MOB.fxK or 1, 1.5) + 0.5)) do
if not bgf.Parent then return end
local sz = rng:NextInteger(3, 7)
local sp = Instance.new("Frame")
sp.AnchorPoint = Vector2.new(0.5, 0.5)
sp.Size = UDim2.fromOffset(sz, sz)
sp.BackgroundColor3 = (rng:NextNumber() < 0.4) and WHITE or accent
sp.BorderSizePixel = 0
sp.ZIndex = 36
sp.Position = UDim2.fromOffset(x, y)
sp.Parent = bgf
local a = rng:NextNumber(0, math.pi * 2)
local d = rng:NextNumber(0.4, 1) * spread
TweenService:Create(sp, TweenInfo.new(rng:NextNumber(0.4, 0.8), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.fromOffset(x + math.cos(a) * d, y + math.sin(a) * d),
BackgroundTransparency = 1,
}):Play()
Debris:AddItem(sp, 0.9)
end
end
local function sonar(big) -- square rings that grow out from behind the logo
if loaderCalm() then return end
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.fromScale(0.5, 0.4)
f.Size = UDim2.fromOffset(60, 60)
f.BackgroundTransparency = 1
f.BorderSizePixel = 0
f.ZIndex = 0
f.Parent = bgf
local st = Instance.new("UIStroke")
st.LineJoinMode = Enum.LineJoinMode.Miter
st.Thickness = big and 4 or 2
st.Color = big and WHITE or accent
st.Transparency = big and 0.35 or 0.55
st.Parent = f
local e = big and 1300 or 900
TweenService:Create(f, TweenInfo.new(big and 1.1 or 1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(e, e) }):Play()
TweenService:Create(st, TweenInfo.new(big and 1.1 or 1.8), { Transparency = 1 }):Play()
Debris:AddItem(f, 2)
end
local flash = Instance.new("Frame") -- tiny accent flash on every beat
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = accent
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.Active = false
flash.ZIndex = 28
flash.Parent = bgf
local function beat()
if loaderCalm() then return end
flash.BackgroundTransparency = 0.9
TweenService:Create(flash, TweenInfo.new(0.28), { BackgroundTransparency = 1 }):Play()
sonar(true)
end
local hl = {} -- neon floor: horizontal lines rush toward you, vertical lines fan out from the horizon
for i = 1, 12 do
local g = Instance.new("Frame")
g.AnchorPoint = Vector2.new(0, 0.5)
g.Size = UDim2.new(1, 0, 0, 2)
g.BackgroundColor3 = accent
g.BackgroundTransparency = 0.85
g.BorderSizePixel = 0
g.ZIndex = 0
g.Parent = bgf
hl[i] = g
end
local vl = {}
for k = -4, 4 do
local g = Instance.new("Frame")
g.AnchorPoint = Vector2.new(0.5, 0.5)
g.Size = UDim2.fromOffset(2, 10)
g.BackgroundColor3 = accent
g.BackgroundTransparency = 0.88
g.BorderSizePixel = 0
g.ZIndex = 0
g.Parent = bgf
vl[#vl + 1] = { f = g, k = k }
end
local BARS = 44 -- music equalizer along the bottom (mirrored, dimmer, along the top)
local eqB, eqT = {}, {}
for i = 1, BARS do
local col = (i % 6 == 0) and WHITE or accent
local b = Instance.new("Frame")
b.AnchorPoint = Vector2.new(0, 1)
b.Position = UDim2.new((i - 1) / BARS, 0, 1, -6)
b.Size = UDim2.new(1 / BARS, -2, 0, 4)
b.BackgroundColor3 = col
b.BackgroundTransparency = 0.6
b.BorderSizePixel = 0
b.ZIndex = 0
b.Parent = bgf
local tp = Instance.new("Frame")
tp.AnchorPoint = Vector2.new(0, 0)
tp.Position = UDim2.new((i - 1) / BARS, 0, 0, 6)
tp.Size = UDim2.new(1 / BARS, -2, 0, 4)
tp.BackgroundColor3 = col
tp.BackgroundTransparency = 0.82
tp.BorderSizePixel = 0
tp.ZIndex = 0
tp.Parent = bgf
local o = { v = 0, ph = rng:NextNumber(0, 6.28), sp = rng:NextNumber(2, 5) }
eqB[i], eqT[i] = b, tp
eqB[-i] = o
end
local t, lvl, lastLoud, cd, trailAcc, lastM = 0, 0.3, 0, 0, 0, Vector2.zero
vconns[#vconns + 1] = RunService.RenderStepped:Connect(function(dt)
t += dt
cd -= dt
local abs = bgf.AbsoluteSize
local W, H = abs.X, abs.Y
local loud = 0
local m = MOB.loadSound
if m and m.Parent then loud = m.PlaybackLoudness end
local target = (loud > 2) and math.clamp(loud / 420, 0, 1) or (0.3 + 0.12 * math.sin(t * 3.1))
lvl += (target - lvl) * math.min(1, dt * 12)
if loud > 220 and loud - lastLoud > 70 and cd <= 0 then
cd = 0.3
beat()
end
lastLoud = loud
for i = 1, BARS do
local o = eqB[-i]
local wave = 0.5 + 0.5 * math.sin(t * o.sp + o.ph)
local goal = math.clamp(0.06 + lvl * (0.3 + 0.7 * wave), 0.03, 1)
o.v += (goal - o.v) * math.min(1, dt * 14)
local h = math.max(3, math.floor(H * 0.2 * o.v))
eqB[i].Size = UDim2.new(1 / BARS, -2, 0, h)
eqT[i].Size = UDim2.new(1 / BARS, -2, 0, math.floor(h * 0.6))
end
for i, g in ipairs(hl) do
local p = (i / 12 + t * 0.1) % 1
g.Position = UDim2.fromScale(0, 0.62 + 0.38 * p * p)
g.Size = UDim2.new(1, 0, 0, 1 + math.floor(p * 3))
g.BackgroundTransparency = 0.93 - 0.2 * p
end
local sway = math.sin(t * 0.6) * 0.03 * W
for _, v in ipairs(vl) do
local dx = v.k * 0.2 * W + sway * v.k * 0.25
local dy = 0.38 * H
local len = math.sqrt(dx * dx + dy * dy)
v.f.Position = UDim2.new(0.5, dx / 2, 0.62, dy / 2)
v.f.Size = UDim2.fromOffset(2, len)
v.f.Rotation = -math.deg(math.atan2(dx, dy))
end
trailAcc += dt
if trailAcc > 0.02 and not loaderCalm() then
trailAcc = 0
local mp = UIS:GetMouseLocation()
if (mp - lastM).Magnitude > 4 then
lastM = mp
local sz = rng:NextInteger(3, 7)
local sp = Instance.new("Frame")
sp.AnchorPoint = Vector2.new(0.5, 0.5)
sp.Size = UDim2.fromOffset(sz, sz)
sp.BackgroundColor3 = (rng:NextNumber() < 0.35) and WHITE or accent
sp.BorderSizePixel = 0
sp.ZIndex = 36
sp.Position = UDim2.fromOffset(mp.X, mp.Y)
sp.Parent = bgf
TweenService:Create(sp, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Position = UDim2.fromOffset(mp.X + rng:NextInteger(-10, 10), mp.Y + rng:NextInteger(6, 26)),
BackgroundTransparency = 1,
}):Play()
Debris:AddItem(sp, 0.6)
end
end
end)
task.spawn(function() -- steady sonar even when the music is quiet
task.wait(1)
while ls.Parent and not unloaded do
sonar(false)
task.wait(1.4)
end
end)
for _, sc in ipairs({ sc1, sc2 }) do -- a white band sweeps across the two "Heh" words
local lb = sc.Parent
lb.TextColor3 = WHITE
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, accent),
ColorSequenceKeypoint.new(0.45, accent),
ColorSequenceKeypoint.new(0.5, WHITE),
ColorSequenceKeypoint.new(0.55, accent),
ColorSequenceKeypoint.new(1, accent),
})
tg.Offset = Vector2.new(-1, 0)
tg.Parent = lb
TweenService:Create(tg, TweenInfo.new(2.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0.8), { Offset = Vector2.new(1, 0) }):Play()
end
end
local finished = false
local loadStart = os.clock() -- v37.75: the menu button appears 12s after this
local logL = Instance.new("TextLabel") -- v36: terminal style boot log, bottom left
logL.AnchorPoint = Vector2.new(0, 1)
logL.Position = UDim2.new(0, 64, 1, -28)
logL.Size = UDim2.fromOffset(280, 80)
logL.BackgroundTransparency = 1
logL.Font = FONT
logL.TextSize = 13
logL.TextXAlignment = Enum.TextXAlignment.Left
logL.TextYAlignment = Enum.TextYAlignment.Bottom
logL.TextColor3 = Color3.fromRGB(150, 150, 165)
logL.Text = ""
logL.ZIndex = 3
logL.Parent = bgf
local logLines = {}
local function logLine(t)
table.insert(logLines, t)
if #logLines > 5 then table.remove(logLines, 1) end
logL.Text = table.concat(logLines, "\n")
end
logLine("[..] booting Heh Heh Menu REBORN V" .. HH_UPDATE.version)
task.spawn(function()
local stages = {
{ "Forging blocks...", 0.25, "[OK] block engine online" },
{ "Stacking tabs...", 0.55, "[OK] tabs assembled" },
{ "Painting REBORN theme...", 0.8, "[OK] theme + saves loaded" },
{ "Final touches...", 0.95, "[OK] hotkeys armed" },
{ "REBORN!", 1, "[OK] Heh Heh Menu REBORN V" .. HH_UPDATE.version .. " ready" },
}
local stageWaits = { 2.6, 2.6, 2.6, 2.2, 1.0 } -- v37.75: bar finishes at 11s; the "Go to Heh Heh Menu" button shows at 12s and the loader waits for the click
for si, stage in ipairs(stages) do
if not ls.Parent or unloaded then break end
if MOB.scramble then MOB.scramble(status, stage[1]) else status.Text = stage[1] end
if stage[3] then logLine(stage[3]) end
TweenService:Create(fill, TweenInfo.new((stageWaits[si] or 1) * 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = UDim2.fromScale(stage[2], 1),
}):Play()
sfx("click", 0.8 + stage[2] * 0.8)
do
local fl = Instance.new("Frame")
fl.Size = UDim2.fromScale(1, 1)
fl.BackgroundColor3 = accent
fl.BackgroundTransparency = 0.85
fl.BorderSizePixel = 0
fl.ZIndex = 29
fl.Parent = bgf
TweenService:Create(fl, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
Debris:AddItem(fl, 0.45)
end
task.wait(stageWaits[si] or 0.6)
end
finished = true
end)
task.spawn(function()
sfx("boot")
sfx("pop", 0.8)
pop(sc1)
pop(sc8)
task.wait(1)
if not ls.Parent or unloaded then return end
sfx("pop", 1.3)
sfx("slam")
if MOB.loadSlam then MOB.loadSlam() end
pop(sc2)
pop(sc3)
pop(gA)
pop(gB)
pop(sc4)
pop(sc5)
task.delay(0.35, function()
if ls.Parent then
pop(sc7)
sfx("pop", 1.8)
end
end)
task.delay(0.55, function()
if ls.Parent then
pop(sc9)
sfx("pop", 1.5)
end
end)
TweenService:Create(line, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = UDim2.fromOffset(260, 3),
}):Play()
while not finished and ls.Parent and not unloaded do
task.wait(0.05)
end
if not ls.Parent or unloaded then return end
do -- v37.75: wait for 12s, then show the button and stay on the loading screen until it is clicked
local waitLeft = 12 - (os.clock() - loadStart)
if waitLeft > 0 then task.wait(waitLeft) end
if not ls.Parent or unloaded then return end
if MOB.scramble then MOB.scramble(status, "READY - CLICK TO ENTER") else status.Text = "READY - CLICK TO ENTER" end
pct.Text = "100%"
MOB.loadReady = true -- v37.77: the bar pulse is driven by the live theme loop now
local goBtn = Instance.new("TextButton")
goBtn.Name = "HH_GoToMenu"
goBtn.AnchorPoint = Vector2.new(0.5, 0.5)
goBtn.Position = UDim2.new(0.5, 0, 0.72, 78)
goBtn.Size = UDim2.fromOffset(280, 44)
goBtn.BackgroundColor3 = accent
goBtn.BorderSizePixel = 0
goBtn.AutoButtonColor = false
goBtn.Font = FONT
goBtn.TextSize = 18
goBtn.TextColor3 = BLACK
goBtn.Text = "Go to Heh Heh Menu"
goBtn.ClipsDescendants = true
goBtn.ZIndex = 40
goBtn.Parent = bgf
local gbStroke = block(goBtn, 3)
TweenService:Create(gbStroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Color = WHITE, Thickness = 5 }):Play()
local shine = Instance.new("Frame") -- white band sweeping across the button
shine.Size = UDim2.new(0.3, 0, 1, 0)
shine.Position = UDim2.fromScale(-0.4, 0)
shine.BackgroundColor3 = WHITE
shine.BackgroundTransparency = 0.55
shine.BorderSizePixel = 0
shine.ZIndex = 41
shine.Parent = goBtn
TweenService:Create(shine, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0.6), { Position = UDim2.fromScale(1.2, 0) }):Play()
local gbScale = Instance.new("UIScale")
gbScale.Scale = 0.6
gbScale.Parent = goBtn
TweenService:Create(gbScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
local arrows = {} -- >> and << bobbing toward the button
for _, side in ipairs({ -1, 1 }) do
local ar = Instance.new("TextLabel")
ar.AnchorPoint = Vector2.new(0.5, 0.5)
ar.Position = UDim2.new(0.5, side * 182, 0.72, 78)
ar.Size = UDim2.fromOffset(50, 30)
ar.BackgroundTransparency = 1
ar.Font = FONT
ar.TextSize = 26
ar.TextColor3 = accent
ar.Text = side == -1 and ">>" or "<<"
ar.ZIndex = 40
ar.Parent = bgf
local ast = Instance.new("UIStroke")
ast.LineJoinMode = Enum.LineJoinMode.Miter
ast.Thickness = 2
ast.Color = BLACK
ast.Parent = ar
TweenService:Create(ar, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.new(0.5, side * 168, 0.72, 78) }):Play()
arrows[#arrows + 1] = ar
end
sfx("pop", 1.4)
sfx("ready", 1.5)
if MOB.loadSparks then
local bp, bs = goBtn.AbsolutePosition, goBtn.AbsoluteSize
MOB.loadSparks(bp.X + bs.X / 2, bp.Y + bs.Y / 2, 22, 140)
end
task.spawn(function() -- sparks keep flying off the button while it waits
while goBtn.Parent and ls.Parent and not unloaded do
local bp, bs = goBtn.AbsolutePosition, goBtn.AbsoluteSize
if MOB.loadSparks then
MOB.loadSparks(bp.X + rng:NextNumber(0, bs.X), bp.Y + (rng:NextInteger(0, 1) == 0 and 0 or bs.Y), 1, 26)
end
task.wait(0.07)
end
end)
local clicked = false
goBtn.MouseEnter:Connect(function()
sfx("hover")
TweenService:Create(goBtn, TweenInfo.new(0.12), { BackgroundColor3 = accent:Lerp(WHITE, 0.3) }):Play()
TweenService:Create(gbScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.06 }):Play()
end)
goBtn.MouseLeave:Connect(function()
TweenService:Create(goBtn, TweenInfo.new(0.15), { BackgroundColor3 = accent }):Play()
TweenService:Create(gbScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end)
goBtn.MouseButton1Down:Connect(function()
TweenService:Create(gbScale, TweenInfo.new(0.07), { Scale = 0.94 }):Play()
end)
goBtn.MouseButton1Click:Connect(function() clicked = true end)
local kc = UIS.InputBegan:Connect(function(i, gp) -- Enter works too
if not gp and (i.KeyCode == Enum.KeyCode.Return or i.KeyCode == Enum.KeyCode.KeypadEnter) then clicked = true end
end)
while not clicked and ls.Parent and not unloaded do
task.wait(0.05)
end
kc:Disconnect()
if not ls.Parent or unloaded then return end
if MOB.fadeLoadMusic then MOB.fadeLoadMusic(1.5) end -- leaving the loading screen: the loop fades away
sfx("slam")
if MOB.loadSparks then
local bp, bs = goBtn.AbsolutePosition, goBtn.AbsoluteSize
MOB.loadSparks(bp.X + bs.X / 2, bp.Y + bs.Y / 2, 40, 180)
end
for _, ar in ipairs(arrows) do ar:Destroy() end
goBtn:Destroy()
end
sfx("confirm")
sfx("ready")
task.wait(0.12)
sfx("ready", 2)
task.wait(0.4)
if MOB.loadBurst then MOB.loadBurst() end
if not MOB.creditCheck(true) then return end
sfx("shutter")
local cov = MOB.shutterMake(ls, accent, 0)
MOB.shutterMove(cov, 1, 0.32, Enum.EasingDirection.Out)
task.wait(0.75)
if not ls.Parent or unloaded then return end
bgf.Visible = false
main.Visible = true
hh.Visible = true
MOB.ready = true
MOB.shutterMove(cov, 0, 0.32, Enum.EasingDirection.In)
task.delay(0.8, function() if ls.Parent then ls:Destroy() end end)
task.defer(MOB.openFx)
local us = main:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
us.Scale = MOB.fit() * 0.85
us.Parent = main
sfx("open")
sfx("whoosh")
MOB.TS:Create(stroke, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { Thickness = 9 }):Play()
TweenService:Create(us, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
Scale = MOB.fit(),
}):Play()
task.spawn(function()
task.wait(0.5)
if not unloaded and MOB.sendChat then
MOB.sendChat("HEH HEH MENU REBORN V" .. HH_UPDATE.version .. " LOADED - Creator: " .. MOB.CREATOR)
end
end)
end)
end)()
