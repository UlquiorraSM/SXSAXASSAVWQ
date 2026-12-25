--[[
    BERKSHA | Saber Showdown v4.4.43
    v4.2.8: Auto Slap without native movement lock; cached single animation track.
    v4.2.9: shared candidate cache; throttled Perfect Block/Auto Slap/Auto Push work.
    v4.3.1: rebuilt Fly with BodyMovers; restored supplied continuous Touch Fling pulse.
    v4.3.2: disk-persisted settings plus configurable Auto Slap / Perfect Block hotkeys.
    v4.3.4: Auto Half uses the game's real Q/Feint input path and an optional timed follow-up swing.
    v4.3.5: fixed Auto Half toggle UI assignment so the script parses cleanly.
    v4.3.6: Auto Half Feint works while blocking; optional server-confirmed multi-swing chain.
    v4.3.7: native Auto Swingblock.
    v4.3.8: restored Auto Half name; native follow-up processing; server-confirmed chain; Auto Disarm.
    v4.3.9: wait for the real 0.1s half-swing window; handle manual-block cleanup and chain confirmation.
    v4.4.0: protect asynchronous follow-up from timeout/rising-edge races; preserve Auto Half label and chain confirmation.
    v4.4.1: predictive Auto Disarm from the native Start keyframe; per-threat tracking, adaptive latency, early guard, and server confirmation.
    v4.4.2: repeated 100ms manual-block pulses with cooldown-safe reset; attack-priority queue; end-of-swing cleanup; faster opponent tracking.
    v4.4.3: stable per-swing pulse identity across EnableTrail refreshes; deduplicated cleanup and status updates.
    v4.4.4: side-aware Perfect Block; left/right swing sectors are filtered by target bearing; no all-direction fallback when direction is unknown.
    v4.4.5: project the attacker's actual movement/swing vector into the defender's camera frame; handle mirrored facing; keep the server's IsPerfectBlock matrix unchanged.
    v4.4.6: Perfect Block now respects the game's live native directionCache; no per-swing valid-direction sweep and no unknown-direction fallback.
    v4.4.7: Perfect Block maps each detected swing to its unique server BlockDirection; screen-right attacks and overhead only, no left-side guard or broad direction sweep.
    v4.4.8: remove attacker-world-vector gating; use the exact server matrix whitelist for the requested RIGHT + TOP guard (BlockDirection 5/7/9/11).
    v4.4.9: drive Perfect Block from native BlockDirectionCalc cursor projection; include right-side overlap cells 6/8/10 and validate each block/swing pair against ServerState matrix.
    v4.4.10: isolate the PerfectBlock/AutoDisarm controller in an IIFE scope to avoid Luau main-chunk local-register exhaustion.
    v4.4.11: restore native cursor blocking after removing competing BlockDirection writes.
    v4.4.12: add cursor-side guard profiles (screen-right or screen-left + overhead); use incoming swing animation to send the exact server-valid BlockDirection during the predicted hit window.
    v4.4.13: compute the cursor sector from the same native BlockDirectionCalc.GetDirections function for the current attacker; value 5 is not a left/right side. Remove the TOP fallback for side swings.
    v4.4.14: add session-wide Swing Diagnostics to Overview; log animation/keyframes, EnableTrail, direction/cursor state, Perfect Block decisions, remote sends, Auto Disarm pulses, server confirmations, and player damage.
    v4.4.15: fix cursor-side detection when ClientState.get() is unavailable; reconstruct the native cursor sector from the MouseLock focus point and screen projection; prevent stale side reuse across targets.
    v4.4.16: match native FindClosestCharacter arbitration; predict the actual Start keyframe without requiring IsPlaying; wait for Start markers when needed; restore the native cursor direction instead of clearing BlockDirection with nil.
    v4.4.17: gate Auto Disarm through the same native closest-target and cursor-side profiles as Perfect Block; send the exact side-matched BlockDirection and keep Overhead shared.
    v4.4.18: dedicated Overview Disarm Log; sync Auto Disarm to late Start keyframes; pre-arm only a valid native target/side even when timing is initially unavailable; event-driven server Disarmed confirmation; detailed attempt/pulse/stop telemetry; fail-safe native direction restore and active-pulse target revalidation.
    v4.4.19: fix Overview Swing Diagnostics updateCount calling missing GetStats; add bounded event-derived statistics and defensive UI fallback.
    v4.4.20: learn per-target/per-animation EnableTrail timing; predict server swing start before fallback; retry late keyframe reads; separate network latency from animation-to-server delay; tighten manual-disarm pulse cadence.
    v4.4.21: require server-confirmed local blocking before manual disarm; keep target/side gates retryable through the hit window; coalesce routine off-range telemetry so requests and confirmations remain visible; expose native-target wait status.
    v4.4.22: pre-lock the exact Perfect-Block BlockDirection before the 100ms ManualBlock pulse; refresh direction during the lead-in; preserve a 45ms same-target cursor-sector grace for transient center/no-sector frames; log prelock use and release.
    v4.4.23: extend the client manual-direction hold to the latency-budgeted 90ms server window (with 10ms cooldown reserve); keep 125ms pulse cadence; switch to single-attempt mode when latency leaves no safe repeat window; mirror native ServerState.CanHit in fallback target arbitration; log cooldown margin and latency-limited mode.
    v4.4.24: fix shared SaberModule probe throttling; make default module lookups non-yielding and preload combat modules asynchronously; require server-active Swinging before/while disarm pulses; stop pulses when the server swing ends; add reversible client graphics optimization (map/lobby/forge shadows, terrain decoration, non-combat post effects); skip idle ESP overlay polling and reduce idle damage tracker work.
    v4.4.25: suspend the movement-driven native ManualBlock writer only during Auto Disarm pulses and safely resume held block input; add persistent ON/OFF controls for every Overview log; avoid duplicate disarm snapshots and batch feed layout updates; include movement telemetry in disarm records.
    v4.4.26: Auto Disarm takes priority over Perfect Blocking; show only enabled combat features in the title bar; remove static helper paragraphs and non-functional UI copy.
    v4.4.29: configurable Auto Disarm hotkey; local persistent outfit library with in-game import; Hitbox reset; persisted window position/minimized state.
    v4.4.30: isolate the Protected Players roster UI in an IIFE to prevent Luau main-chunk local-register exhaustion.
    v4.4.31: isolate the complete Outfits page builder in an IIFE to prevent Luau main-chunk local-register exhaustion at outfitRefresh.
    v4.4.32: isolate final window/UI wiring to keep saved window offsets out of the main chunk local-register budget.
    v4.4.33: attempted scope-close adjustment; superseded by the corrected scope ordering in v4.4.34.
    v4.4.34: close the final UI builder IIFE before the original outer UI block; preserve Presence/Input and runtime startup at file scope.
    v4.4.35: asynchronously load the requested Emotes script at startup; report loader failures without interrupting Berksha initialization.
    v4.4.36: rebuild Teleport and NOTICE player lists with searchable Outfits-style avatar cards; disable unsafe high-force Touch Fling pulses.
    v4.4.37: add repeatable current-map KillParts removal with visible deleted/ready status and automatic map-change re-detection.
    v4.4.38: integrate the supplied Touch Fling velocity-pulse loop into MovementController and restore a functional persistent UI toggle.
    v4.4.39: add an optional one-shot 360-degree yaw spin on each server-confirmed Auto Half swing start; restore AutoRotate after the spin and on shutdown.
    v4.4.40: accelerate Auto Half spin to 0.10s and rotate camera position/view with the character after the native camera update.
    v4.4.41: harden Auto Disarm OFF cleanup/title badge; retry newly replicated style animation mappings; add saber-type/style outcome telemetry.
    v4.4.42: remove Auto Half spin; use native Feint first; detect animation restarts as new swings; start follow-up watcher immediately; re-arm only the native half window; never substitute a full swing.
    v4.4.43: remove automatic Emotes startup loader; add a guarded Utility button for manual Emotes script launch with retry-safe error reporting.
    Lightsaber-Game (Referenz-Dump: src/Hub/Game/Scripts.lua).
    Kein PlaceId-Gate: laeuft in jeder Place.

    PvP > Hitbox Expander:
      Local player-part sizing with optional visual display and RGB color.

    Entfernt gegenueber v3: Bosses, Taming, Fishing, Materials
    (gehoerten zum alten SAO-Game, nicht zu diesem Spiel).
]]

-- Kein PlaceId-Gate: laeuft in jeder Place, Remotes werden weich gesucht.
-- (Frueher: error bei falscher PlaceId — entfernt, weil Executor/CoreGui-
--  Kontexte sonst sofort mit "nur PlaceId ..." abbrechen.)

local ENV = _G
pcall(function()
    if typeof(getgenv) == "function" then
        ENV = getgenv()
    end
end)

if ENV.BerkshaUnload then
    pcall(ENV.BerkshaUnload)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local VirtualInputManager
pcall(function()
    VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LightsaberRemotes
pcall(function()
    LightsaberRemotes = ReplicatedStorage:WaitForChild("LightsaberRemotes", 10)
end)
if not LightsaberRemotes then
    pcall(function()
        LightsaberRemotes = ReplicatedStorage:FindFirstChild("LightsaberRemotes")
    end)
end
-- Absichtlich kein assert/error: in fremden Places oder wenn das Game die
-- Remotes (noch) nicht repliziert hat, laeuft die Suite trotzdem weiter
-- (Auto Half nutzt ClientState/ServerState/VIM statt direkter Remotes).

local alive = true
local connections = {}
local eventLog = {}
local espRecords = {}
local windowFocused = true
local lastUserInputAt = os.clock()
local afkNotified = false
local vimWarned = false

local Settings = {
    AutoHalf = false,
    AutoSwingblock = false,
    AutoDisarm = false,
    AutoDisarmHotkey = "F8",
    HalfDelayMs = 120,
    HalfAutoClick = true,
    HalfClickDelayMs = 350,
    AutoHalfMultiSwing = false,
    HalfMultiSwingCount = 3,
    HalfTimeoutMs = 1200,
    FocusRequired = true,
    PlayerESP = false,
    ESPHealth = true,
    ESPDistance = true,
    ESPHighlight = true,
    ESPBoxes = false,
    DamageNumbers = false,
    SaberRainbow = false,
    SaberSpeed = 0.4,
    SaberColor = { 15, 131, 255 },
    PermaBlock = false,
    AutoPush = false,
    PushStaticDummies = true,
    AutoSlap = false,
    AutoSlapHotkey = "F6",
    SlapPlayers = true,
    SlapDummies = true,
    SlapIgnoredUserIds = {},
    PerfectBlock = false,
    PerfectBlockHotkey = "F7",
    ReachAssist = false,
    ReachRadius = 6,
    ReachFrontOnly = true,
    -- Hitbox Expander: local-only enlargement of other players' HRP.
    -- Visual display is deliberately OFF by default.
    HitboxExpand = false,
    HitboxSize = 10,
    HitboxVisual = false,
    HitboxColor = { 55, 135, 255 },
    StealOutfits = false,
    ESPRange = 500,
    ESPMaxTargets = 40,
    ESPShowAllies = false,
    ESPShowEnemies = false,
    ClanRelations = {},
    PixelFonts = false,
    GamePerformanceOptimizer = false,
    OverviewActivityLog = true,
    OverviewSwingDiagnostics = true,
    OverviewDisarmLog = true,
    AntiAFK = false,
    Noclip = false,
    Fly = false,
    FlySpeed = 50,
    WalkSpeedEnabled = false,
    WalkSpeed = 32,
    FlingTouch = false,
    NoticeMarkedPlayers = {},
    TeleportTargetedPlayers = {},
}


--// Reversible local-only graphics optimization. It never changes combat,
--// hitboxes, character/saber models, particles, trails, or physics properties.
ENV.BerkshaPerformanceOptimizer = (function()
    local api = {}
    local active = false
    local partStates = setmetatable({}, { __mode = "k" })
    local meshFidelityStates = setmetatable({}, { __mode = "k" })
    local effectStates = setmetatable({}, { __mode = "k" })
    local rootConnections = setmetatable({}, { __mode = "k" })
    local connections = {}
    local lightingOriginals = {}
    local lightingCaptured = {}
    local terrainOriginal = nil
    local terrainCaptured = false
    local changedPartCount = 0
    local changedMeshCount = 0
    local changedEffectCount = 0
    local Lighting = game:GetService("Lighting")
    local Terrain = workspace:FindFirstChildOfClass("Terrain")

    local function isProtectedPart(instance)
        local node = instance
        while node and node ~= workspace do
            local name = node.Name
            if name == "Characters" or name == "Sabers" or name == "Particles"
                or name == "Assets" or name == "Hitbox" or name == "Hitboxes" then
                return true
            end
            node = node.Parent
        end
        return false
    end

    local function applyStaticPart(instance)
        if not active or not instance or not instance:IsA("BasePart") or isProtectedPart(instance) then
            return
        end
        local ok, current = pcall(function() return instance.CastShadow end)
        if not ok then return end
        if partStates[instance] == nil then
            partStates[instance] = current
        end
        if current == true then
            pcall(function() instance.CastShadow = false end)
            changedPartCount += 1
        end
        -- Static map MeshParts can use the engine's lower-cost rendering path.
        -- The original fidelity is preserved and restored exactly on Disable.
        if instance:IsA("MeshPart") then
            local okFidelity, fidelity = pcall(function() return instance.RenderFidelity end)
            if okFidelity then
                if meshFidelityStates[instance] == nil then
                    meshFidelityStates[instance] = fidelity
                end
                if fidelity ~= Enum.RenderFidelity.Performance then
                    local setOk = pcall(function()
                        instance.RenderFidelity = Enum.RenderFidelity.Performance
                    end)
                    if setOk then changedMeshCount += 1 end
                end
            end
        end
    end

    local function isNonCombatPostEffect(instance)
        -- Preserve Blur/ColorCorrection because the game may use them as
        -- combat feedback (stun, damage, or status effects). Only pause
        -- presentation-only bloom, depth-of-field, and sun rays.
        return instance:IsA("BloomEffect")
            or instance:IsA("DepthOfFieldEffect")
            or instance:IsA("SunRaysEffect")
    end

    local function applyPostEffect(instance)
        if not active or not instance or not isNonCombatPostEffect(instance) then return end
        local ok, current = pcall(function() return instance.Enabled end)
        if not ok then return end
        if effectStates[instance] == nil then
            effectStates[instance] = current
        end
        if current == true then
            pcall(function() instance.Enabled = false end)
            changedEffectCount += 1
        end
    end

    local function connectStaticRoot(root)
        if not active or not root or rootConnections[root] then return end
        local connection = root.DescendantAdded:Connect(applyStaticPart)
        rootConnections[root] = connection
        table.insert(connections, connection)
        task.spawn(function()
            local ok, descendants = pcall(function() return root:GetDescendants() end)
            if not ok or type(descendants) ~= "table" then return end
            for index, instance in ipairs(descendants) do
                if not active then break end
                applyStaticPart(instance)
                if index % 180 == 0 then task.wait() end
            end
        end)
    end

    local function saveAndSetLighting(property, value)
        if not lightingCaptured[property] then
            local ok, original = pcall(function() return Lighting[property] end)
            if ok then
                lightingOriginals[property] = original
                lightingCaptured[property] = true
            end
        end
        pcall(function() Lighting[property] = value end)
    end

    function api.Enable()
        if active then return true end
        active = true
        changedPartCount = 0
        changedMeshCount = 0
        changedEffectCount = 0

        saveAndSetLighting("GlobalShadows", false)
        saveAndSetLighting("ShadowSoftness", 0)

        if Terrain then
            local ok, original = pcall(function() return Terrain.Decoration end)
            if ok then
                terrainOriginal = original
                terrainCaptured = true
                pcall(function() Terrain.Decoration = false end)
            end
        end

        local function connectRootByName(child)
            if child and (child.Name == "Map" or child.Name == "Lobby" or child.Name == "Forge") then
                connectStaticRoot(child)
            end
        end

        for _, name in ipairs({ "Map", "Lobby", "Forge" }) do
            connectStaticRoot(workspace:FindFirstChild(name))
        end
        table.insert(connections, workspace.ChildAdded:Connect(connectRootByName))

        for _, instance in ipairs(Lighting:GetDescendants()) do
            applyPostEffect(instance)
        end
        table.insert(connections, Lighting.DescendantAdded:Connect(applyPostEffect))
        return true
    end

    function api.Disable()
        if not active and next(partStates) == nil and next(meshFidelityStates) == nil
            and next(effectStates) == nil and next(lightingCaptured) == nil and not terrainCaptured then
            return true
        end
        active = false

        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
        table.clear(rootConnections)

        for instance, original in pairs(partStates) do
            if instance then pcall(function() instance.CastShadow = original end) end
        end
        for instance, original in pairs(meshFidelityStates) do
            if instance then pcall(function() instance.RenderFidelity = original end) end
        end
        for instance, original in pairs(effectStates) do
            if instance then pcall(function() instance.Enabled = original end) end
        end
        for property, original in pairs(lightingOriginals) do
            pcall(function() Lighting[property] = original end)
        end
        if terrainCaptured and Terrain then
            pcall(function() Terrain.Decoration = terrainOriginal end)
        end

        table.clear(partStates)
        table.clear(meshFidelityStates)
        table.clear(effectStates)
        table.clear(lightingOriginals)
        table.clear(lightingCaptured)
        terrainOriginal = nil
        terrainCaptured = false
        changedPartCount = 0
        changedMeshCount = 0
        changedEffectCount = 0
        return true
    end

    function api.IsEnabled()
        return active
    end

    function api.GetStats()
        return {
            active = active,
            staticParts = changedPartCount,
            staticMeshes = changedMeshCount,
            postEffects = changedEffectCount,
            terrainDecorationDisabled = active and terrainCaptured and terrainOriginal == true or false,
        }
    end

    function api.GetStatus()
        if not active then return "OFF · original local graphics restored" end
        return string.format("ON · %d static shadows · %d static meshes · %d post effects",
            changedPartCount, changedMeshCount, changedEffectCount)
    end

    return api
end)()

pcall(function()
    if typeof(ENV.BerkshaSettings) == "table" then
        for key, value in pairs(ENV.BerkshaSettings) do
            if Settings[key] ~= nil and typeof(value) == typeof(Settings[key]) then
                Settings[key] = value
            end
        end
    end
end)

-- Disk persistence complements getgenv(): settings survive a full client/executor restart
-- when the executor exposes readfile/writefile. The ENV mirror remains as a fallback.
local SettingsRuntime = {
    settingsFile = "Berksha_SaberShowdown_Settings.json",
    windowStateFile = "Berksha_SaberShowdown_Window.json",
    saveRevision = 0,
    activeKeybindCapture = nil,
    lastCombatHotkeyAt = 0,
}
pcall(function()
    if type(readfile) == "function" then
        local shouldRead = true
        if type(isfile) == "function" then shouldRead = isfile(SettingsRuntime.settingsFile) end
        if shouldRead then
            local decoded = HttpService:JSONDecode(readfile(SettingsRuntime.settingsFile))
            if typeof(decoded) == "table" then
                for key, value in pairs(decoded) do
                    if Settings[key] ~= nil and typeof(value) == typeof(Settings[key]) then
                        Settings[key] = value
                    end
                end
            end
        end
    end
end)

-- Validate configurable keyboard bindings against Enum.KeyCode.
do
    local function validKeyName(name, fallback)
        if name == "None" then return "None" end
        if typeof(name) ~= "string" or #name < 1 or #name > 32 then return fallback end
        local ok, item = pcall(function() return Enum.KeyCode[name] end)
        if ok and item and item ~= Enum.KeyCode.Unknown then return name end
        return fallback
    end
    Settings.AutoSlapHotkey = validKeyName(Settings.AutoSlapHotkey, "F6")
    Settings.PerfectBlockHotkey = validKeyName(Settings.PerfectBlockHotkey, "F7")
    Settings.AutoDisarmHotkey = validKeyName(Settings.AutoDisarmHotkey, "F8")
end

Settings.HalfDelayMs = math.clamp(math.floor(tonumber(Settings.HalfDelayMs) or 120), 40, 260)
Settings.HalfClickDelayMs = math.clamp(math.floor(tonumber(Settings.HalfClickDelayMs) or 350), 180, 500)
Settings.HalfMultiSwingCount = math.clamp(math.floor(tonumber(Settings.HalfMultiSwingCount) or 3), 2, 10)
Settings.AutoHalfMultiSwing = Settings.AutoHalfMultiSwing == true
Settings.HalfTimeoutMs = math.clamp(math.floor(tonumber(Settings.HalfTimeoutMs) or 1200), 400, 2000)
Settings.HalfAutoClick = Settings.HalfAutoClick ~= false
-- The legacy high-force Touch Fling pulse is intentionally not restored from disk.
Settings.FlingTouch = false

-- Auto Disarm has priority; never start both directional controllers together.
if Settings.AutoDisarm == true then
    Settings.PerfectBlock = false
end

if typeof(Settings.SlapIgnoredUserIds) ~= "table" then
    Settings.SlapIgnoredUserIds = {}
end
-- Normalize older array-style or numeric-key ignore lists to string UserId keys.
do
    local normalizedIgnore = {}
    for key, value in pairs(Settings.SlapIgnoredUserIds) do
        if value == true then
            local id = tonumber(key)
            if id and id > 0 then normalizedIgnore[tostring(math.floor(id))] = true end
        else
            local id = tonumber(value)
            if id and id > 0 then normalizedIgnore[tostring(math.floor(id))] = true end
        end
    end
    Settings.SlapIgnoredUserIds = normalizedIgnore
end

if typeof(Settings.ClanRelations) ~= "table" then
    Settings.ClanRelations = {}
end
-- Keep only valid, uniquely keyed group relations from previously saved settings.
do
    local normalizedClans = {}
    for key, value in pairs(Settings.ClanRelations) do
        local groupId = tonumber(key) or (typeof(value) == "table" and tonumber(value.Id))
        if groupId and groupId > 0 and typeof(value) == "table" then
            local relation = value.Relation
            if relation == "Ally" or relation == "Enemy" then
                normalizedClans[tostring(math.floor(groupId))] = {
                    Name = tostring(value.Name or ("Group " .. tostring(math.floor(groupId)))),
                    Relation = relation,
                }
            end
        end
    end
    Settings.ClanRelations = normalizedClans
end

if ENV.BerkshaSettingsSchema ~= 72 then
    -- v4.4.29: add persistent teleport-on-spawn player targets.
    ENV.BerkshaSettingsSchema = 72
end
if typeof(Settings.NoticeMarkedPlayers) ~= "table" then Settings.NoticeMarkedPlayers = {} end
if typeof(Settings.TeleportTargetedPlayers) ~= "table" then Settings.TeleportTargetedPlayers = {} end
-- Retired PvP features stay disabled; Auto Half is an active, user-facing feature.
Settings.PermaBlock = false
Settings.AutoPush = false
Settings.ReachAssist = false
Settings.PushStaticDummies = false

local savedHubWindowState = typeof(ENV.BerkshaWindowState) == "table" and table.clone(ENV.BerkshaWindowState) or nil
pcall(function()
    if type(readfile) == "function" then
        local exists = type(isfile) ~= "function" or isfile(SettingsRuntime.windowStateFile)
        if exists then
            local state = HttpService:JSONDecode(readfile(SettingsRuntime.windowStateFile))
            if typeof(state) == "table" then savedHubWindowState = state end
        end
    end
end)

local saveHubWindowState

local function saveSettingsSnapshot()
    local snapshot = table.clone(Settings)
    snapshot.SlapIgnoredUserIds = table.clone(Settings.SlapIgnoredUserIds or {})
    snapshot.NoticeMarkedPlayers = table.clone(Settings.NoticeMarkedPlayers or {})
    snapshot.TeleportTargetedPlayers = table.clone(Settings.TeleportTargetedPlayers or {})
    snapshot.ClanRelations = {}
    for groupId, info in pairs(Settings.ClanRelations or {}) do
        if typeof(info) == "table" then
            snapshot.ClanRelations[groupId] = { Name = info.Name, Relation = info.Relation }
        end
    end
    ENV.BerkshaSettings = snapshot

    local diskSaved = false
    pcall(function()
        if type(writefile) ~= "function" then error("executor writefile is unavailable") end
        writefile(SettingsRuntime.settingsFile, HttpService:JSONEncode(snapshot))
        diskSaved = true
    end)
    ENV.BerkshaSettingsDiskSaved = diskSaved
    return diskSaved
end

SettingsRuntime.scheduleSave = function()
    SettingsRuntime.saveRevision += 1
    local revision = SettingsRuntime.saveRevision
    task.delay(0.45, function()
        if revision ~= SettingsRuntime.saveRevision or not alive then return end
        pcall(saveSettingsSnapshot)
    end)
end

-- Detect changes made by custom controls that do not use createToggle/createSlider.
-- The settings table is small; JSON is generated only once per second and written only on change.
task.spawn(function()
    local lastSignature = ""
    while alive do
        task.wait(1)
        if not alive then break end
        local ok, signature = pcall(function() return HttpService:JSONEncode(Settings) end)
        if ok and signature ~= lastSignature then
            lastSignature = signature
            pcall(saveSettingsSnapshot)
        end
    end
end)

-- Positive match-state check for this game's actual lobby flow.
-- Lobby.State.Reset() removes PlayerGui.LobbyUI when Play is pressed; the
-- cloned Lobby.Assets.Client LocalScript then initializes Client, which clones
-- PlayerGui.MainGui. Merely having a living Humanoid in the lobby is NOT enough.
ENV.BerkshaIsMatchActive = function()
    local character = LocalPlayer and LocalPlayer.Character
    if not character or not character.Parent then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return false end
    if playerGui:FindFirstChild("LobbyUI") then return false end

    local gameGui = playerGui:FindFirstChild("MainGui")
    local clientScript = character:FindFirstChild("Client")
    return gameGui ~= nil
        and clientScript ~= nil
        and clientScript:IsA("LocalScript")
        and clientScript.Enabled == true
end

-- Game-Module (ClientState / ServerState / Feint / PrimaryAction).
-- Bevorzugter Weg fuer Auto Half: direkt ueber diese Module, ohne Tasten-Input.
-- Alle Aktionen laufen als Game-Remotes raus (FinishSwing / Attack).
-- Alles per pcall: schlaegt require fehl, nutzt Auto Half den Remote-Fallback.
-- Wichtig: WaitForChild NUR mit Timeout + gedrosseltem Re-Probe, damit ein
-- fehlender Ordner den Heartbeat-Loop nicht einfrieen kann.
local SaberCache = { mods = {}, nextProbeAt = {}, nilSince = {}, deep = {}, err = {}, loading = {} }
-- A safe no-op exists before async scans can run; replaced by the real logger below.
local logEvent = function() end

-- Erwartete Modul-Namen + Form-Check: schuetzt die Tiefensuche vor fremden
-- gleichnamigen Modulen und erkennt kaputte Requires.
local SaberKindInfo = {
    ClientState = { name = "ClientState", check = function(mod) return type(mod) == "table" and type(mod.get) == "function" end },
    ServerState = { name = "ServerState", check = function(mod) return type(mod) == "table" and type(mod.Get) == "function" end },
    Feint = { name = "Feint", check = function(mod) return type(mod) == "function" end },
    Swing = { name = "Swing", check = function(mod) return type(mod) == "table" and type(mod.EnableHalfSwing) == "function" end },
    PrimaryAction = { name = "PrimaryAction", check = function(mod) return type(mod) == "table" and type(mod.Process) == "function" end },
    Block = { name = "Block", check = function(mod) return type(mod) == "table" and type(mod.Block) == "function" and type(mod.Unblock) == "function" end },
    ManualBlock = { name = "ManualBlock", check = function(mod) return type(mod) == "table" and type(mod.Stop) == "function" end },
}

-- Tiefensuche per Modul-NAME (async, einmalig je kind pro Einschalten):
-- findet die Module auch wenn der Ordner umbenannt/verschoben wurde oder
-- spaet repliziert. Jeder Kandidat wird per require + Form-Check validiert.
local function deepScanSaberModule(kind)
    if SaberCache.deep[kind] then return end
    SaberCache.deep[kind] = true
    task.spawn(function()
        local info = SaberKindInfo[kind]
        if not info then return end
        local containers = { ReplicatedStorage }
        pcall(function()
            local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
            if playerScripts then table.insert(containers, playerScripts) end
        end)
        for _, container in ipairs(containers) do
            local okList, descendants = pcall(function() return container:GetDescendants() end)
            if okList and type(descendants) == "table" then
                local tried = 0
                for _, inst in ipairs(descendants) do
                    if SaberCache.mods[kind] ~= nil then return end
                    if tried >= 8 then break end
                    if inst.ClassName == "ModuleScript" and inst.Name == info.name then
                        tried += 1
                        logEvent("Auto Half: candidate " .. kind .. ": " .. inst:GetFullName())
                        local okReq, mod = pcall(require, inst)
                        if okReq and info.check(mod) then
                            SaberCache.mods[kind] = mod
                            logEvent("Auto Half: " .. kind .. " found by scan (" .. inst:GetFullName() .. ")", "success")
                            return
                        elseif not okReq then
                            SaberCache.err[kind] = tostring(mod):sub(1, 300)
                        end
                    end
                end
            end
        end
        if SaberCache.mods[kind] == nil then
            logEvent("Auto Half: " .. kind .. " not found (including deep scan)", "danger")
        end
    end)
end

local function getSaberModuleScript(kind, waitForReplication)
    local function child(parent, name)
        if not parent then return nil end
        if waitForReplication then
            return parent:WaitForChild(name, 3)
        end
        return parent:FindFirstChild(name)
    end

    local LMS = child(ReplicatedStorage, "LightsaberModules")
    if not LMS then return nil end

    if kind == "ClientState" then
        local client = child(LMS, "Client")
        return child(client, "ClientState")
    elseif kind == "ServerState" then
        return child(LMS, "ServerState")
    elseif kind == "Feint" then
        return child(child(LMS, "SharedBehavior"), "Feint")
    elseif kind == "Swing" then
        return child(child(LMS, "SharedBehavior"), "Swing")
    elseif kind == "PrimaryAction" then
        return child(child(LMS, "SharedBehavior"), "PrimaryAction")
    elseif kind == "Block" then
        return child(child(LMS, "SharedBehavior"), "Block")
    elseif kind == "ManualBlock" then
        return child(child(LMS, "SharedBehavior"), "ManualBlock")
    end
    return nil
end

local function getSaberModule(kind, force)
    if SaberCache.mods[kind] ~= nil then
        return SaberCache.mods[kind]
    end

    local info = SaberKindInfo[kind]
    if not info then return nil end

    local now = os.clock()
    local nextProbe = SaberCache.nextProbeAt[kind] or 0

    -- Heartbeat/render callers never wait. A background force-preload may wait
    -- for an already-running require worker instead of incorrectly returning nil.
    if SaberCache.loading[kind] then
        if not force then return nil end
        local waitUntil = os.clock() + 4.0
        while SaberCache.loading[kind] and os.clock() < waitUntil do
            task.wait(0.02)
        end
        if SaberCache.mods[kind] ~= nil then
            return SaberCache.mods[kind]
        end
        if SaberCache.loading[kind] then
            return nil
        end
        now = os.clock()
        nextProbe = SaberCache.nextProbeAt[kind] or 0
    end

    if not force and now < nextProbe then
        return nil
    end

    if not force then
        -- Normal reads happen from Heartbeat/combat paths. Never yield there:
        -- inspect only already-replicated ModuleScripts and require them in a worker.
        SaberCache.nextProbeAt[kind] = now + 0.35
        local okPath, moduleScript = pcall(getSaberModuleScript, kind, false)
        if not okPath then
            SaberCache.err[kind] = tostring(moduleScript):sub(1, 300)
            deepScanSaberModule(kind)
            return nil
        end
        if not moduleScript or not moduleScript:IsA("ModuleScript") then
            deepScanSaberModule(kind)
            return nil
        end

        SaberCache.loading[kind] = true
        task.spawn(function()
            local okRequire, mod = pcall(require, moduleScript)
            if okRequire and info.check(mod) then
                SaberCache.mods[kind] = mod
                SaberCache.nextProbeAt[kind] = 0
            elseif okRequire then
                SaberCache.err[kind] = "unexpected module format"
                SaberCache.nextProbeAt[kind] = os.clock() + 5
                deepScanSaberModule(kind)
            else
                SaberCache.err[kind] = tostring(mod):sub(1, 300)
                SaberCache.nextProbeAt[kind] = os.clock() + 5
                deepScanSaberModule(kind)
            end
            SaberCache.loading[kind] = nil
        end)
        return nil
    end

    -- Explicit force-lookups are reserved for task.spawn/preload paths. They
    -- may wait for replication without freezing Heartbeat or RenderStepped.
    SaberCache.nextProbeAt[kind] = now + 1.0
    SaberCache.loading[kind] = true
    local lastPathError, lastRequireError = nil, nil
    for attempt = 1, 2 do
        local okPath, moduleScript = pcall(getSaberModuleScript, kind, true)
        if not okPath then
            lastPathError = moduleScript
        elseif moduleScript and moduleScript:IsA("ModuleScript") then
            local okRequire, mod = pcall(require, moduleScript)
            if okRequire and info.check(mod) then
                SaberCache.mods[kind] = mod
                SaberCache.nextProbeAt[kind] = 0
                SaberCache.err[kind] = nil
                SaberCache.loading[kind] = nil
                return mod
            elseif okRequire then
                lastRequireError = "unexpected module format"
            else
                lastRequireError = mod
            end
        else
            lastRequireError = "module script not found"
        end
        if attempt < 2 then task.wait(0.20) end
    end
    SaberCache.loading[kind] = nil
    SaberCache.nextProbeAt[kind] = os.clock() + 1.0

    if lastPathError ~= nil then
        SaberCache.err[kind] = tostring(lastPathError):sub(1, 300)
    else
        SaberCache.err[kind] = tostring(lastRequireError or "module script not found"):sub(1, 300)
    end
    deepScanSaberModule(kind)
    return nil
end

SaberCache.preloadWorkers = {}
SaberCache.preload = function(kinds, context)
    for _, requestedKind in ipairs(kinds or {}) do
        local kind = requestedKind
        if SaberCache.mods[kind] == nil and not SaberCache.preloadWorkers[kind] then
            SaberCache.preloadWorkers[kind] = true
            task.spawn(function()
                local loaded = false
                for attempt = 1, 3 do
                    if not alive then break end
                    local module = getSaberModule(kind, true)
                    if module ~= nil then
                        loaded = true
                        break
                    end
                    if attempt < 3 then task.wait(0.30 * attempt) end
                end
                SaberCache.preloadWorkers[kind] = nil
                if loaded then
                    logEvent("Game module ready: " .. kind .. (context and (" · " .. context) or ""), "success")
                elseif alive then
                    logEvent("Game module unavailable: " .. kind .. " · " .. tostring(SaberCache.err[kind] or "not replicated"),
                        "warning")
                end
            end)
        end
    end
end

local function getClientState()
    local ClientState = getSaberModule("ClientState")
    if not ClientState then return nil end
    local ok, state = pcall(function()
        return ClientState.get()
    end)
    if ok then return state end
    return nil
end

local function readSwinging(char)
    local ServerState = getSaberModule("ServerState")
    if ServerState and char then
        local ok, value = pcall(ServerState.Get, char, "Swinging")
        if ok and value ~= nil then return value == true end
    end
    return nil
end

local function trackConnection(connection)
    table.insert(connections, connection)
    return connection
end

local function safeCall(callback, ...)
    local ok, result = pcall(callback, ...)
    if not ok then
        return false, result
    end
    return true, result
end

local function serverNow()
    local ok, value = pcall(function()
        return workspace:GetServerTimeNow()
    end)
    return ok and value or os.clock()
end

local function getCharacter()
    return LocalPlayer.Character
end

local function getRoot(model)
    if not model or not model:IsA("Model") then
        return nil
    end
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if root and root:IsA("BasePart") then
        return root
    end
    for _, descendant in ipairs(model:GetDescendants()) do
        if descendant:IsA("BasePart") then
            return descendant
        end
    end
    return nil
end

local function getPosition(model)
    local root = getRoot(model)
    if root then
        return root.Position
    end
    local ok, pivot = pcall(function()
        return model:GetPivot()
    end)
    return ok and pivot.Position or nil
end

local function getDistance(model, cachedRoot, cachedPosition)
    local character = getCharacter()
    local myRoot = cachedRoot or (character and getRoot(character))
    local targetPosition = cachedPosition or getPosition(model)
    if not myRoot or not targetPosition then
        return math.huge
    end
    return (myRoot.Position - targetPosition).Magnitude
end

local function getHealth(model)
    if not model then
        return nil, nil
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid then
        return humanoid.Health, humanoid.MaxHealth
    end

    local health = model:GetAttribute("Health")
        or model:GetAttribute("HP")
        or model:GetAttribute("CurrentHealth")
    local maxHealth = model:GetAttribute("MaxHealth")
        or model:GetAttribute("MaxHP")
        or model:GetAttribute("HealthMax")

    if typeof(health) == "number" then
        return health, typeof(maxHealth) == "number" and maxHealth or nil
    end
    return nil, nil
end

--// Runtime logging / notifications + English Hub-Template UI
local screenGui
local mainFrame
local pageHolder
local pages = {}
local navButtons = {}
local activePage = "Overview"
local UIRefs = {}
local uiVisible = true
local minimised = false
local sidebar
local minimiseButton
local closeButton
local PageTitle

saveHubWindowState = function()
    if not mainFrame then return end
    local state = {
        xScale = mainFrame.Position.X.Scale,
        xOffset = mainFrame.Position.X.Offset,
        yScale = mainFrame.Position.Y.Scale,
        yOffset = mainFrame.Position.Y.Offset,
        minimised = minimised == true,
    }
    ENV.BerkshaWindowState = table.clone(state)
    pcall(function()
        if type(writefile) ~= "function" then error("executor writefile unavailable") end
        writefile(SettingsRuntime.windowStateFile, HttpService:JSONEncode(state))
    end)
end

-- The palette, geometry, controls and navigation below are intentionally
-- modelled on Hub-Template.txt. Berksha-specific gameplay features are built
-- into these controls; none of the template's unrelated gameplay features are
-- included.
local T = {
    BG = Color3.fromRGB(10, 10, 10),
    BG2 = Color3.fromRGB(14, 14, 14),
    Side = Color3.fromRGB(7, 7, 7),
    Elem = Color3.fromRGB(18, 18, 18),
    Hover = Color3.fromRGB(26, 26, 26),
    Acc = Color3.fromRGB(235, 235, 235),
    Acc2 = Color3.fromRGB(140, 140, 140),
    Text = Color3.fromRGB(220, 220, 220),
    Sub = Color3.fromRGB(110, 110, 110),
    Stroke = Color3.fromRGB(32, 32, 32),
    Green = Color3.fromRGB(105, 190, 135),
    Orange = Color3.fromRGB(205, 155, 95),
    Red = Color3.fromRGB(205, 95, 95),
}

-- Keep the existing combat/ESP renderer color contract while adopting the
-- template's neutral black interface palette.
local COLORS = {
    -- Keep Berksha's existing ESP/monitor colors unchanged; T is the
    -- independent template palette used only by the GUI.
    Background = Color3.fromRGB(13, 16, 23),
    Panel = Color3.fromRGB(20, 24, 34),
    Panel2 = Color3.fromRGB(27, 32, 45),
    Panel3 = Color3.fromRGB(34, 41, 57),
    Stroke = Color3.fromRGB(51, 61, 81),
    Text = Color3.fromRGB(238, 242, 250),
    Muted = Color3.fromRGB(143, 154, 174),
    Accent = Color3.fromRGB(105, 154, 224),
    Accent2 = Color3.fromRGB(125, 190, 219),
    Green = Color3.fromRGB(75, 220, 153),
    Orange = Color3.fromRGB(255, 177, 82),
    Red = Color3.fromRGB(255, 100, 116),
}

local PixelFontManager = {
    originals = setmetatable({}, { __mode = "k" }),
    watchers = {},
    arcadeFace = nil,
}

function PixelFontManager.isTextObject(object)
    return object and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox"))
end

function PixelFontManager.isInGameText(object)
    if not PixelFontManager.isTextObject(object) then return false end
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local current = object
    local worldGui = false
    while current and current ~= game do
        -- Keep the Berksha window in its normal font. PlayerGui game menus and ESP remain in scope.
        if current.Name == "BerkshaHub" then return false end
        if current:IsA("BillboardGui") or current:IsA("SurfaceGui") then worldGui = true end
        if playerGui and current == playerGui then return true end
        if current == workspace then return worldGui end
        current = current.Parent
    end
    return false
end

function PixelFontManager.force(object, record)
    if not Settings.PixelFonts or not object or not object.Parent or not record or record.applying then return end
    record.applying = true
    pcall(function() object.Font = Enum.Font.Arcade end)
    if PixelFontManager.arcadeFace then
        pcall(function() object.FontFace = PixelFontManager.arcadeFace end)
    end
    record.applying = false
end

function PixelFontManager.apply(object)
    if not PixelFontManager.isInGameText(object) then return end
    local record = PixelFontManager.originals[object]
    if not record then
        record = { font = object.Font, fontFace = nil, connections = {}, applying = false }
        pcall(function() record.fontFace = object.FontFace end)
        PixelFontManager.originals[object] = record
        local function reapply()
            if Settings.PixelFonts and not record.applying and object.Parent then
                PixelFontManager.force(object, record)
            end
        end
        pcall(function()
            table.insert(record.connections, object:GetPropertyChangedSignal("Font"):Connect(reapply))
            table.insert(record.connections, object:GetPropertyChangedSignal("FontFace"):Connect(reapply))
        end)
    end
    PixelFontManager.force(object, record)
end

function PixelFontManager.scanRoot(root)
    if not root then return end
    for _, descendant in ipairs(root:GetDescendants()) do
        PixelFontManager.apply(descendant)
    end
end

function PixelFontManager.setEnabled(enabled)
    Settings.PixelFonts = enabled == true
    if not PixelFontManager.arcadeFace then
        pcall(function() PixelFontManager.arcadeFace = Font.fromEnum(Enum.Font.Arcade) end)
    end
    if Settings.PixelFonts then
        for _, connection in ipairs(PixelFontManager.watchers) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(PixelFontManager.watchers)
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            PixelFontManager.scanRoot(playerGui)
            table.insert(PixelFontManager.watchers, playerGui.DescendantAdded:Connect(function(object)
                if Settings.PixelFonts then PixelFontManager.apply(object) end
            end))
        end
        PixelFontManager.scanRoot(workspace)
        table.insert(PixelFontManager.watchers, workspace.DescendantAdded:Connect(function(object)
            if Settings.PixelFonts then PixelFontManager.apply(object) end
        end))
    else
        for _, connection in ipairs(PixelFontManager.watchers) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(PixelFontManager.watchers)
        for object, record in pairs(PixelFontManager.originals) do
            if record then
                for _, connection in ipairs(record.connections or {}) do
                    pcall(function() connection:Disconnect() end)
                end
            end
            if object and object.Parent and record then
                record.applying = true
                pcall(function() object.Font = record.font end)
                if record.fontFace then
                    pcall(function() object.FontFace = record.fontFace end)
                end
                record.applying = false
            end
            PixelFontManager.originals[object] = nil
        end
    end
end

-- Restore fonts and detach listeners if the script is re-executed/unloaded.
if Settings.PixelFonts then
    task.defer(function()
        if alive then PixelFontManager.setEnabled(true) end
    end)
end

local function new(className, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        if property ~= "Parent" then
            object[property] = value
        end
    end
    if Settings.PixelFonts and PixelFontManager.isTextObject(object) then
        PixelFontManager.apply(object)
    end
    if properties and properties.Parent then
        object.Parent = properties.Parent
    end
    return object
end

-- Backwards-compatible constructor used by Berksha's ESP/overview routines.
local function make(className, properties, parent)
    local props = table.clone(properties or {})
    props.Parent = parent
    return new(className, props)
end

local function corner(object, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = object })
end

local function stroke(object, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or T.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = object,
    })
end

-- Existing ESP rendering expects the prior helper signature.
local function outline(object, color, transparency, thickness)
    return stroke(object, color, thickness or 1, transparency or 0)
end

local function tween(object, info, properties)
    local ok, animation = pcall(function()
        return TweenService:Create(object, info, properties)
    end)
    if ok and animation then
        animation:Play()
        return animation
    end
    return nil
end

local function addText(parent, text, size, color, height, bold)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or ((size or 12) + 8)),
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        Text = tostring(text or ""),
        TextColor3 = color or T.Text,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        Parent = parent,
    })
end

-- ACTIVITY zeigt NUR rote Markierungen (danger). Identische Meldungen werden
-- gestapelt statt gehaeuft: Wiederholung erhoeht nur den Zaehler ("Text x3").
-- Kein Zeitstempel.
logEvent = function(message, tone)
    if Settings.OverviewActivityLog == false then return end
    tone = tone or "normal"
    message = tostring(message)
    for _, entry in ipairs(eventLog) do
        if entry.text == message then
            entry.count = (entry.count or 1) + 1
            local oldRow = entry.row
            if oldRow then
                pcall(function()
                    if oldRow.Parent then
                        oldRow.Text = message .. "  x" .. tostring(entry.count)
                    end
                end)
            end
            return
        end
    end
    local entry = { text = message, tone = tone, count = 1 }
    table.insert(eventLog, 1, entry)
    while #eventLog > 50 do
        table.remove(eventLog)
    end

    if UIRefs.logFrame and UIRefs.logFrame.Parent then
        if UIRefs.logEmpty then UIRefs.logEmpty.Visible = false end
        local row = new("TextLabel", {
            Name = "LogEntry",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -8, 0, 20),
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = (tone == "success" and COLORS.Green) or (tone == "warning" and COLORS.Orange) or COLORS.Red,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = message,
            Parent = UIRefs.logFrame,
        })
        entry.row = row
        local children = {}
        for _, child in ipairs(UIRefs.logFrame:GetChildren()) do
            if child:IsA("TextLabel") and child.Name == "LogEntry" then
                table.insert(children, child)
            end
        end
        if #children > 14 then
            children[1]:Destroy()
        end
        if UIRefs.logLayout then
            UIRefs.logFrame.CanvasSize = UDim2.new(0, 0, 0, UIRefs.logLayout.AbsoluteContentSize.Y + 8)
            UIRefs.logFrame.CanvasPosition = Vector2.new(0, 0)
        end
    end
end

-- Template toggle component. The smaller variant is used for expanded options.
local function createToggle(parent, name, default, callback, isSub)
    local height = isSub and 24 or 32
    local bgColor = isSub and T.BG2 or T.Elem
    local row = new("Frame", {
        Size = UDim2.new(1, isSub and -12 or 0, 0, height),
        Position = UDim2.new(0, isSub and 12 or 0, 0, 0),
        BackgroundColor3 = bgColor,
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(row, 6)
    if not isSub then stroke(row, T.Stroke, 1, 0) end

    new("TextLabel", {
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = isSub and 10 or 12,
        TextColor3 = isSub and T.Sub or T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -50, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local button = new("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = T.BG,
        Size = UDim2.fromOffset(isSub and 28 or 34, isSub and 16 or 18),
        Position = UDim2.new(1, isSub and -34 or -42, 0.5, isSub and -8 or -9),
        Parent = row,
        ZIndex = 2,
    })
    corner(button, 10)
    stroke(button, T.Stroke, 1, 0)
    local knob = new("Frame", {
        BackgroundColor3 = Color3.fromRGB(90, 90, 90),
        Size = UDim2.fromOffset(isSub and 12 or 14, isSub and 12 or 14),
        Position = UDim2.new(0, 2, 0.5, isSub and -6 or -7),
        Parent = button,
        ZIndex = 3,
    })
    corner(knob, 7)

    local state = default == true
    local function apply(value, animate)
        state = value == true
        local background = state and T.Acc or T.BG
        local knobColor = state and Color3.fromRGB(30, 30, 30) or Color3.fromRGB(90, 90, 90)
        local position = state
            and UDim2.new(1, isSub and -14 or -16, 0.5, isSub and -6 or -7)
            or UDim2.new(0, 2, 0.5, isSub and -6 or -7)
        if animate then
            tween(button, TweenInfo.new(0.2), { BackgroundColor3 = background })
            tween(knob, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = position,
                BackgroundColor3 = knobColor,
            })
        else
            button.BackgroundColor3 = background
            knob.Position = position
            knob.BackgroundColor3 = knobColor
        end
    end
    apply(state, false)
    button.MouseButton1Click:Connect(function()
        apply(not state, true)
        if callback then
            task.spawn(function()
                pcall(callback, state)
                SettingsRuntime.scheduleSave()
            end)
        else
            SettingsRuntime.scheduleSave()
        end
    end)
    row.MouseEnter:Connect(function()
        tween(row, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover })
    end)
    row.MouseLeave:Connect(function()
        tween(row, TweenInfo.new(0.15), { BackgroundColor3 = bgColor })
    end)
    return {
        set = function(value)
            apply(value, true)
            if callback then
                task.spawn(function()
                    pcall(callback, state)
                    SettingsRuntime.scheduleSave()
                end)
            else
                SettingsRuntime.scheduleSave()
            end
        end,
        get = function() return state end,
        instance = row,
    }
end

local function createSlider(parent, name, minimum, maximum, default, callback, format)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(row, 6)
    stroke(row, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(0.5, -12, 0, 36),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = row,
    })
    local chip = new("Frame", {
        Size = UDim2.fromOffset(48, 20),
        Position = UDim2.new(1, -58, 0.5, -10),
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Parent = row,
        ZIndex = 2,
    })
    corner(chip, 5)
    local valueLabel = new("TextLabel", {
        Text = "",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = T.Acc,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = chip,
        ZIndex = 3,
    })
    local bar = new("Frame", {
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Size = UDim2.new(0.4, -30, 0, 4),
        Position = UDim2.new(0.5, 0, 0.5, -2),
        Parent = row,
        ZIndex = 2,
    })
    corner(bar, 2)
    local alpha = (default - minimum) / math.max(maximum - minimum, 0.0001)
    local fill = new("Frame", {
        BackgroundColor3 = T.Acc,
        BorderSizePixel = 0,
        Size = UDim2.new(alpha, 0, 1, 0),
        Parent = bar,
        ZIndex = 2,
    })
    corner(fill, 2)
    local knob = new("Frame", {
        BackgroundColor3 = T.BG,
        Size = UDim2.fromOffset(11, 11),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(alpha, 0, 0.5, 0),
        Parent = bar,
        ZIndex = 3,
    })
    corner(knob, 6)
    stroke(knob, T.Acc, 2, 0)
    local hitbox = new("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0.5, -12),
        Parent = bar,
        ZIndex = 4,
    })

    local value = default
    local dragging = false
    local function labelFor(number)
        if format then return format(number) end
        return tostring(math.floor(number + 0.5))
    end
    local function update(number, fire)
        value = math.clamp(number, minimum, maximum)
        local a = (value - minimum) / math.max(maximum - minimum, 0.0001)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        valueLabel.Text = labelFor(value)
        if fire and callback then
            callback(value)
            SettingsRuntime.scheduleSave()
        end
    end
    local function applyInput(input)
        local position, size = bar.AbsolutePosition, bar.AbsoluteSize
        if size.X <= 0 then return end
        local a = math.clamp((input.Position.X - position.X) / size.X, 0, 1)
        update(minimum + a * (maximum - minimum), true)
    end
    update(default, false)
    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            applyInput(input)
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applyInput(input)
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    row.MouseEnter:Connect(function() tween(row, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover }) end)
    row.MouseLeave:Connect(function() tween(row, TweenInfo.new(0.15), { BackgroundColor3 = T.Elem }) end)
    return {
        set = function(number) update(number, true) end,
        get = function() return value end,
        instance = row,
    }
end

local function createButton(parent, title, callback)
    local button = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = T.Elem,
        Text = "",
        AutoButtonColor = false,
        Parent = parent,
    })
    corner(button, 6)
    stroke(button, T.Stroke, 1, 0)
    local label = new("TextLabel", {
        Text = title,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -30, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = button,
    })
    button.MouseEnter:Connect(function()
        tween(button, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover })
        tween(label, TweenInfo.new(0.15), { TextColor3 = Color3.fromRGB(255, 255, 255) })
    end)
    button.MouseLeave:Connect(function()
        tween(button, TweenInfo.new(0.15), { BackgroundColor3 = T.Elem })
        tween(label, TweenInfo.new(0.15), { TextColor3 = T.Text })
    end)
    button.MouseButton1Click:Connect(function()
        if callback then task.spawn(function() pcall(callback) end) end
    end)
    return button
end

local function createKeybindRow(parent, title, settingKey)
    local row = new("Frame", {
        Name = "CombatHotkey_" .. settingKey,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(row, 6)
    stroke(row, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = title,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -104, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local button = new("TextButton", {
        Name = "KeybindButton",
        Text = "",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = T.Acc,
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(82, 22),
        Position = UDim2.new(1, -90, 0.5, -11),
        AutoButtonColor = false,
        Parent = row,
        ZIndex = 2,
    })
    corner(button, 5)
    stroke(button, T.Stroke, 1, 0)

    local api = {}
    function api.refresh(capturing)
        local keyName = tostring(Settings[settingKey] or "None")
        button.Text = capturing and "PRESS KEY..." or (keyName == "None" and "UNBOUND" or string.upper(keyName))
        button.TextColor3 = capturing and T.Text or T.Acc
        button.BackgroundColor3 = capturing and T.Hover or T.BG2
    end
    button.MouseButton1Click:Connect(function()
        if SettingsRuntime.activeKeybindCapture and SettingsRuntime.activeKeybindCapture.refresh then
            SettingsRuntime.activeKeybindCapture.refresh(false)
        end
        SettingsRuntime.activeKeybindCapture = { settingKey = settingKey, refresh = api.refresh }
        api.refresh(true)
    end)
    api.instance = row
    api.refresh(false)
    return api
end

local openDropdowns = {}
local function closeOtherDropdowns(keep)
    for _, dropdown in ipairs(openDropdowns) do
        if dropdown ~= keep then dropdown.close() end
    end
end

-- Dropdown klappt direkt UNTER der Zeile auf (inline, wie in der Preview).
-- Kein Overlay-Layer, kein Rendern "ueber allem": Die Zeile waechst in der
-- Hoehe, alle folgenden Controls rutschen nach unten (UIListLayout +
-- AutomaticCanvasSize der Page uebernehmen das). Dadurch identisches,
-- sauberes Verhalten auf PC und Mobile (Touch-Tap).
local function createDropdown(parent, name, options, default, callback)
    local HEADER_HEIGHT, ITEM_HEIGHT, ITEM_GAP = 32, 28, 3
    local MAX_VISIBLE_ITEMS = 5
    local MAX_LIST_HEIGHT = ITEM_HEIGHT * MAX_VISIBLE_ITEMS + ITEM_GAP * (MAX_VISIBLE_ITEMS - 1)
    local CONTROL_WIDTH, CONTROL_HEIGHT = 150, 22

    local row = new("Frame", {
        Name = "DD_" .. tostring(name),
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Parent = parent,
        ZIndex = 2,
        LayoutOrder = 0,
    })
    corner(row, 6)
    stroke(row, T.Stroke, 1, 0)

    local head = new("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        Parent = row,
        ZIndex = 3,
    })
    new("TextLabel", {
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -(CONTROL_WIDTH + 22), 0, HEADER_HEIGHT),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = head,
        ZIndex = 4,
    })

    local control = new("Frame", {
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(CONTROL_WIDTH, CONTROL_HEIGHT),
        Position = UDim2.new(1, -(CONTROL_WIDTH + 5), 0.5, -(CONTROL_HEIGHT / 2)),
        Parent = head,
        ZIndex = 4,
    })
    corner(control, 5)
    stroke(control, T.Stroke, 1, 0)
    local valueLabel = new("TextLabel", {
        Text = "",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 7, 0, 0),
        Size = UDim2.new(1, -28, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = control,
        ZIndex = 5,
    })
    local chevron = new("TextLabel", {
        Text = "▾",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -20, 0, 0),
        Size = UDim2.new(0, 16, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = control,
        ZIndex = 5,
    })

    -- Inline-Container direkt unter dem Header: Teil derselben Zeile,
    -- volle Zeilenbreite mit 6px Innenabstand (wie Preview .h-dd-pop).
    local dropWrap = new("Frame", {
        Name = "DropdownInline",
        Visible = false,
        BackgroundColor3 = T.BG2,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Size = UDim2.new(1, -12, 0, 48),
        Position = UDim2.new(0, 6, 0, HEADER_HEIGHT + 6),
        Parent = row,
        ZIndex = 3,
    })
    corner(dropWrap, 7)
    stroke(dropWrap, T.Stroke, 1, 0)
    new("Frame", {
        Name = "PopupAccent",
        BackgroundColor3 = T.Acc,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -14, 0, 2),
        Position = UDim2.fromOffset(7, 0),
        Parent = dropWrap,
        ZIndex = 3,
    })
    local list = new("ScrollingFrame", {
        Name = "Options",
        Size = UDim2.new(1, -12, 1, -12),
        Position = UDim2.fromOffset(6, 6),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Acc,
        ScrollBarImageTransparency = 0.25,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = dropWrap,
        ZIndex = 3,
    })
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, ITEM_GAP),
        Parent = list,
    })

    local normalized, optionButtons = {}, {}
    local currentValue, currentLabel = nil, ""
    local isOpen = false
    local api = {}

    local function normalize(source)
        local result = {}
        if type(source) ~= "table" then return result end
        for _, option in ipairs(source) do
            if type(option) == "table" then
                local label = option.Name or option.Label or option[1]
                local value = option.Value
                if value == nil then value = option[2] end
                if value == nil then value = label end
                result[#result + 1] = { label = tostring(label), value = value }
            else
                result[#result + 1] = { label = tostring(option), value = option }
            end
        end
        return result
    end

    local function fullListHeight()
        local count = #normalized
        if count == 0 then return ITEM_HEIGHT end
        return count * ITEM_HEIGHT + (count - 1) * ITEM_GAP
    end

    local function refreshOptionStyles()
        for index, button in ipairs(optionButtons) do
            local option = normalized[index]
            local selected = option ~= nil and option.value == currentValue
            button.BackgroundColor3 = selected and T.Hover or T.Elem
            button.BackgroundTransparency = selected and 0 or 0.18
            local label = button:FindFirstChild("OptionLabel")
            local check = button:FindFirstChild("SelectedMark")
            if label then label.TextColor3 = selected and T.Acc or T.Text end
            if check then check.Visible = selected end
        end
    end

    local function setValue(value, label, fire)
        currentValue = value
        currentLabel = label or tostring(value)
        valueLabel.Text = currentLabel
        refreshOptionStyles()
        if fire and callback then
            task.spawn(function() pcall(callback, value, currentLabel) end)
        end
    end

    local function updateInlineGeometry()
        local fullHeight = math.min(fullListHeight(), MAX_LIST_HEIGHT)
        local listHeight = math.max(fullHeight, ITEM_HEIGHT)
        if not isOpen then return end
        dropWrap.Size = UDim2.new(1, -12, 0, listHeight + 12)
        row.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT + 6 + listHeight + 12 + 6)
        list.CanvasSize = UDim2.new(0, 0, 0, fullListHeight())
    end

    local function buildList()
        for _, button in ipairs(optionButtons) do
            if button and button.Parent then button:Destroy() end
        end
        optionButtons = {}
        for index, option in ipairs(normalized) do
            local button = new("TextButton", {
                Name = "Option_" .. tostring(index),
                Text = "",
                AutoButtonColor = false,
                BackgroundColor3 = T.Elem,
                BackgroundTransparency = 0.18,
                Size = UDim2.new(1, -2, 0, ITEM_HEIGHT),
                LayoutOrder = index,
                Parent = list,
                ZIndex = 4,
            })
            corner(button, 5)
            local label = new("TextLabel", {
                Name = "OptionLabel",
                Text = option.label,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = T.Text,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 9, 0, 0),
                Size = UDim2.new(1, -34, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = button,
                ZIndex = 4,
            })
            local check = new("TextLabel", {
                Name = "SelectedMark",
                Text = "✓",
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = T.Acc,
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -25, 0, 0),
                Size = UDim2.fromOffset(18, ITEM_HEIGHT),
                TextXAlignment = Enum.TextXAlignment.Center,
                Visible = false,
                Parent = button,
                ZIndex = 5,
            })
            button.MouseEnter:Connect(function()
                if currentValue ~= option.value then
                    tween(button, TweenInfo.new(0.1), { BackgroundTransparency = 0, BackgroundColor3 = T.Hover })
                end
                tween(label, TweenInfo.new(0.1), { TextColor3 = T.Acc })
            end)
            button.MouseLeave:Connect(function()
                refreshOptionStyles()
                if currentValue ~= option.value then
                    tween(button, TweenInfo.new(0.1), { BackgroundTransparency = 0.18, BackgroundColor3 = T.Elem })
                end
                if currentValue ~= option.value then
                    tween(label, TweenInfo.new(0.1), { TextColor3 = T.Text })
                end
            end)
            button.MouseButton1Click:Connect(function()
                setValue(option.value, option.label, true)
                api.close()
            end)
            table.insert(optionButtons, button)
        end
        if #normalized == 0 then
            table.insert(optionButtons, new("TextLabel", {
                Name = "EmptyOptions",
                Text = "No options available",
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = T.Sub,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = list,
                ZIndex = 4,
            }))
        end
        list.CanvasSize = UDim2.new(0, 0, 0, fullListHeight())
        refreshOptionStyles()
        if isOpen then updateInlineGeometry() end
    end

    api.open = function()
        if isOpen then return end
        closeOtherDropdowns(api)
        isOpen = true
        dropWrap.Visible = true
        updateInlineGeometry()
        chevron.Text = "▴"
    end

    api.close = function()
        if not isOpen then
            dropWrap.Visible = false
            row.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
            return
        end
        isOpen = false
        chevron.Text = "▾"
        dropWrap.Visible = false
        row.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
    end

    api.get = function() return currentValue end
    api.getLabel = function() return currentLabel end
    api.set = function(value)
        for _, option in ipairs(normalized) do
            if option.value == value then
                setValue(option.value, option.label, true)
                return
            end
        end
    end
    api.setOptions = function(newOptions, keepSelection)
        normalized = normalize(newOptions)
        buildList()
        local found = false
        if keepSelection ~= false and currentValue ~= nil then
            for _, option in ipairs(normalized) do
                if option.value == currentValue then
                    setValue(option.value, option.label, false)
                    found = true
                    break
                end
            end
        end
        if not found then
            if normalized[1] then
                setValue(normalized[1].value, normalized[1].label, false)
            else
                setValue(nil, "None", false)
            end
        end
        if isOpen then updateInlineGeometry() end
    end
    api.instance = row

    normalized = normalize(options)
    buildList()
    local matchedDefault = false
    if default ~= nil then
        for _, option in ipairs(normalized) do
            if option.value == default then
                setValue(option.value, option.label, false)
                matchedDefault = true
                break
            end
        end
    end
    if not matchedDefault then
        if normalized[1] then
            setValue(normalized[1].value, normalized[1].label, false)
        else
            setValue(nil, "None", false)
        end
    end

    head.MouseButton1Click:Connect(function()
        if isOpen then api.close() else api.open() end
    end)
    head.MouseEnter:Connect(function()
        if not isOpen then tween(row, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover }) end
    end)
    head.MouseLeave:Connect(function()
        if not isOpen then tween(row, TweenInfo.new(0.15), { BackgroundColor3 = T.Elem }) end
    end)
    -- Klick/Tap ausserhalb der (aufgeklappten) Zeile schliesst. Da das Popup
    -- jetzt Teil der Zeile ist, reicht die Zeilen-BoundingBox (kein Layer).
    trackConnection(UserInputService.InputBegan:Connect(function(input)
        if not isOpen then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local point = input.Position
        local rowPosition, rowSize = row.AbsolutePosition, row.AbsoluteSize
        local insideRow = point.X >= rowPosition.X and point.X <= rowPosition.X + rowSize.X
            and point.Y >= rowPosition.Y and point.Y <= rowPosition.Y + rowSize.Y
        if not insideRow then api.close() end
    end))

    table.insert(openDropdowns, api)
    return api
end
local function createHeader(parent, text)
    local frame = new("Frame", {
        Name = "BerkshaSectionHeader",
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Parent = parent,
    })
    new("TextLabel", {
        Text = string.upper(text),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 4, 0, 0),
        Size = UDim2.new(1, -8, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame,
    })
    return frame
end

-- Expandable groups use the template's transparent, clipped child-panel pattern.
local function createExpandablePanel(parent, layoutOrder)
    local panel = new("Frame", {
        Name = "OptionsPanel",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = false,
        LayoutOrder = layoutOrder,
        Parent = parent,
    })
    local layout = new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = panel,
    })
    local isOpen = false
    local function updateHeight(animate)
        if not panel.Parent or not isOpen then return end
        local height = layout.AbsoluteContentSize.Y
        local target = UDim2.new(1, 0, 0, height)
        if animate then
            tween(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = target })
        else
            panel.Size = target
        end
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        updateHeight(false)
    end)
    return {
        instance = panel,
        setOpen = function(value)
            isOpen = value == true
            if not isOpen then closeOtherDropdowns(nil) end
            if isOpen then
                panel.Visible = true
                updateHeight(true)
                task.defer(function()
                    if panel.Parent and isOpen then
                        updateHeight(true)
                        task.wait()
                        updateHeight(true)
                    end
                end)
            else
                tween(panel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Size = UDim2.new(1, 0, 0, 0),
                })
                task.delay(0.16, function()
                    if panel.Parent and not isOpen then panel.Visible = false end
                end)
            end
        end,
    }
end

--// Window: dimensions, colors, spacing and visual structure match Hub-Template.
screenGui = new("ScreenGui", {
    Name = "BerkshaHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = LocalPlayer:WaitForChild("PlayerGui"),
})
UIRefs.dropdownLayer = new("Frame", {
    Name = "DropdownPopupLayer",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    ZIndex = 10,
    Parent = screenGui,
})
-- LightsaberRemotes (direkte Remote-Calls, ohne Umweg ueber Tasten-Input).
local SaberRemotes = nil

local function getRemotes()
    if SaberRemotes then return SaberRemotes end
    local ok, remotes = pcall(function()
        return ReplicatedStorage:WaitForChild("LightsaberRemotes", 3)
    end)
    if ok and remotes then
        SaberRemotes = remotes
        return remotes
    end
    return nil
end

--// Server-State-Spiegel (ohne require) -----------------------------------
-- Der Server repliziert pro Spieler ueber LightsaberRemotes.UpdateState.
-- Update<Key>-Remotes (UpdateSwinging, UpdateAttacking, UpdateBlocking,
-- UpdateWindupTime, ...). Wir spiegeln sie lokal: echter Swing-Verlauf
-- ganz ohne Game-Module.
local Mirror = {
    connected = false,
    nextTryAt = 0,
    Swinging = false,
    Attacking = false,
    Blocking = false,
    Equipped = false,
    WindupTime = 0.35,
    SwingSpeed = 1,
    MaxComboCount = 4,
}

local function connectMirror()
    if Mirror.connected then return end
    local nowM = os.clock()
    if nowM < Mirror.nextTryAt then return end
    Mirror.nextTryAt = nowM + 10
    task.spawn(function()
        local Remotes = getRemotes()
        if not Remotes then return end
        local okF, folder = pcall(function()
            return Remotes:WaitForChild("UpdateState", 5)
        end)
        if not okF or not folder then return end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("RemoteEvent") and child.Name:sub(1, 6) == "Update" then
                local key = child.Name:sub(7)
                child.OnClientEvent:Connect(function(value)
                    Mirror[key] = value
                end)
            end
        end
        Mirror.connected = true
        logEvent("Auto Half: server state mirror connected (UpdateState)", "success")
    end)
end

local function probeAllSaberModules()
    task.spawn(function()
        SaberCache.deep = {}
        connectMirror()
        for _, kind in ipairs({ "ClientState", "ServerState", "Feint", "Swing", "PrimaryAction", "Block" }) do
            getSaberModule(kind, true)
            task.wait(0.1)
        end
        getRemotes()
        task.wait(0.1)
        local missing = {}
        for _, kind in ipairs({ "ClientState", "ServerState", "Feint", "Swing", "PrimaryAction", "Block" }) do
            if SaberCache.mods[kind] == nil then
                table.insert(missing, kind)
            end
        end
        if getRemotes() == nil then
            table.insert(missing, "Remotes")
        end
        if #missing == 0 then
            logEvent("Auto Half: all game modules and remotes found (module mode)", "success")
        else
            local vim = "MISSING"
            pcall(function()
                if VirtualInputManager then vim = "OK" end
            end)
            logEvent("Auto Half: missing (" .. table.concat(missing, ", ") .. ") - VIM-Fallback: " .. vim, "warning")
            for _, kind in ipairs(missing) do
                if SaberCache.err[kind] then
                    logEvent("Auto Half: " .. kind .. " error: " .. SaberCache.err[kind], "danger")
                end
            end
        end
    end)
end

-- Windup-Schaetzung (Server-State, sonst Fallback): der Server setzt
-- "Swinging" erst am Start-Keyframe (~Windup nach Klick). Der Blind-Modus
-- misst ab Klick und muss den Windup daher aufschlagen, sonst feuert der
-- Feint zu frueh (Bounce-No-Op in der Windup-Phase).
local function getWindupEst(char)
    local ServerState = getSaberModule("ServerState")
    if ServerState and char then
        local ok, value = pcall(ServerState.GetWindupTime, char)
        if ok and typeof(value) == "number" and value > 0.05 and value < 1 then
            return value
        end
    end
    return 0.32
end

local function modMark(kind)
    return SaberCache.mods[kind] ~= nil and "✓" or "✗"
end

local function buildHalfDiag()
    local char = getCharacter()
    local state = getClientState()
    local swinging = readSwinging(char)
    local vim = VirtualInputManager ~= nil
    local mode = (state ~= nil or swinging ~= nil) and "MODUL" or (Mirror.connected and "NATUR" or "BLIND")
    local bounce = (state and state.bouncing == true) and 1 or 0
    local win = (state and state.canHalfSwing == true) and 1 or 0
    local msw = (Mirror.Swinging == true) and 1 or 0
    local mat = (Mirror.Attacking == true) and 1 or 0
    local mbl = (Mirror.Blocking == true) and 1 or 0
    local blk = 0
    pcall(function()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then blk = 1 end
    end)
    if state and (state.blocking == true or state.mblocking == true or state.secondaryDown == true) then blk = 1 end
    local rems = SaberRemotes ~= nil and "✓" or "?"
    local mcon = Mirror.connected and "✓" or "✗"
    return string.format("Mode %s | C%s S%s F%s P%s | R%s M%s | VIM %s | swing=%s bounce=%d win=%d blk=%d | mirror s%d a%d b%d | trigger=%s windows: %d confirmed: %d",
        mode, modMark("ClientState"), modMark("ServerState"), modMark("Feint"), modMark("PrimaryAction"), rems,
        mcon, vim and "✓" or "✗", tostring(swinging), bounce, win, blk, msw, mat, mbl, Half.lastTrigger, Half.stats.windows, Half.stats.confirmed)
end
--// Auto Half Kern -------------------------------------------------------
-- Auto Half uses the game's native Feint module (FinishSwing + local Bounce)
-- when available, with Q routed through the game as a compatibility fallback.
-- Follow-up attacks are only sent inside the native canHalfSwing window.

local Half = {
    phase = "idle",
    swingStart = 0,
    feintAt = 0,
    waitStart = 0,
    doneAt = 0,
    fired = false,
    clicked = false,
    clickAt = nil,
    synthAt = -math.huge,
    lastMethod = "-",
    retries = 0,
    verified = false,
    winSeen = false,
    clickId = 0,
    lastClickAt = -10,
    lastTapAt = -10,
    remoteAt = -10,
    prevAttacking = false,
    prevServerSwing = false,
    sawActive = false,
    lastCycleEnd = 0,
    lastTrigger = "-",
    lastCombo = nil,
    comboAtClick = 0,
    chainWarned = false,
    inputAtStart = nil,
    feintConfirmed = false,
    awaitingFollowupConfirm = false,
    followupAt = 0,
    chainCount = 0,
    chainWaitAt = 0,
    info = nil,
    stats = { swings = 0, feints = 0, halfs = 0, windows = 0, confirmed = 0 },
    followupInProgress = false,
    followupSwingSeen = false,
    followupSwingAt = 0,
    swingComboCount = nil,
    swingMaxComboCount = nil,
    feintDueAt = 0,
    mouseDownSuppressed = false,
    mouseDownState = nil,
    mouseDownCharacter = nil,
    pendingSwingAt = nil,
    bounceReturnedAt = nil,
    lastObservedTrack = nil,
    lastObservedTrackPlaying = false,
    lastObservedTrackPosition = nil,
    lastObservedTrackSpeed = nil,
    pendingAnimationEdgeAt = nil,
}

-- Auto Swingblock uses the game's own Block module. This keeps local state,
-- the server Block/Unblock remotes, block animation, and direction updates in sync.
local AutoSwingblockRuntime = {
    owned = false,
    suspended = 0,
    nextAttemptAt = 0,
    lastStatus = "",
}

local function userHoldingBlock()
    local held = false
    pcall(function()
        held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end)
    return held
end

local function autoSwingblockStatus(message)
    message = tostring(message or "")
    if AutoSwingblockRuntime.lastStatus == message then return end
    AutoSwingblockRuntime.lastStatus = message
    local label = UIRefs and UIRefs.autoSwingblockStatus
    if label and label.Parent then
        label.Text = "Auto Swingblock: " .. (message ~= "" and message or "OFF")
    end
end

local function nativeBlockModule()
    local module = getSaberModule("Block")
    if module and type(module.Block) == "function" and type(module.Unblock) == "function" then
        return module
    end
    SaberCache.preload({ "Block" }, "native Block requested")
    return nil
end

local function nativeManualBlockModule()
    local module = getSaberModule("ManualBlock")
    if module and type(module.Stop) == "function" then
        return module
    end
    SaberCache.preload({ "ManualBlock" }, "native ManualBlock requested")
    return nil
end

local function canNativeBlock(state)
    local serverState = getSaberModule("ServerState")
    if not serverState or type(serverState.CanBlock) ~= "function" then
        SaberCache.preload({ "ServerState" }, "native CanBlock check requested")
        return false, "block eligibility check unavailable"
    end
    local character = state and state.Character or getCharacter()
    if not character then return false, "character unavailable" end
    local ok, allowed = pcall(serverState.CanBlock, character)
    if not ok then return false, "block eligibility check failed" end
    return allowed == true, nil
end

local function halfSetStatus(statusText)
    local label = UIRefs and UIRefs.autoHalfStatus
    if not label then return end
    if statusText == nil or statusText == "" then
        label.Text = Settings.AutoHalf and "Auto Half: armed · waiting for your next swing" or "Auto Half: OFF"
    else
        label.Text = "Auto Half: " .. tostring(statusText)
    end
end

local function warnVimOnce(where)
    if vimWarned then return end
    vimWarned = true
    logEvent("Auto Half (" .. where .. "): keyboard fallback unavailable (VirtualInputManager missing)", "danger")
end

-- A held primary button makes the game's Bounce module auto-call PrimaryAction
-- before the short native half-window opens. Temporarily suppress that one
-- automatic repeat, then restore the physical held state after our follow-up.
local function suppressAutoHalfMouseDown(state)
    -- ClientState.mouseDown is the game's own input flag. Trust it even if
    -- UserInputService temporarily reports false during focus transitions;
    -- restoreAutoHalfMouseDown only re-enables it when the physical button is
    -- still held, so a stale local flag cannot create an unwanted full swing.
    if not state or state.mouseDown ~= true or Half.mouseDownSuppressed then return false end
    Half.mouseDownSuppressed = true
    Half.mouseDownState = state
    Half.mouseDownCharacter = state.Character
    pcall(function() state.mouseDown = false end)
    return true
end

local function restoreAutoHalfMouseDown()
    if not Half.mouseDownSuppressed then return end
    local state = getClientState() or Half.mouseDownState
    local character = Half.mouseDownCharacter
    local held = false
    pcall(function()
        held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end)
    if held and state and character and state.Character == character
        and LocalPlayer.Character == character then
        pcall(function() state.mouseDown = true end)
    end
    Half.mouseDownSuppressed = false
    Half.mouseDownState = nil
    Half.mouseDownCharacter = nil
end

-- Prefer the game's Feint module: it is exactly the same Q action (FinishSwing
-- plus the local Bounce), but avoids losing a short synthetic keyboard press.
-- Q through VirtualInputManager remains only a compatibility fallback.
local function doFeint(_state)
    local state = _state or getClientState()
    local character = (state and state.Character) or getCharacter()
    local serverSwinging = readSwinging(character)
    local swingConfirmed = serverSwinging == true or (serverSwinging == nil and Mirror.Swinging == true)
    if not swingConfirmed then return false end

    local matchActive = false
    pcall(function()
        matchActive = ENV.BerkshaIsMatchActive and ENV.BerkshaIsMatchActive() == true
    end)
    if not matchActive then return false end

    -- Keep the local Bounce from auto-starting an ordinary full swing while
    -- the half-window worker is waiting for the native canHalfSwing flag.
    if Settings.HalfAutoClick == true or Settings.AutoHalfMultiSwing == true then
        suppressAutoHalfMouseDown(state)
    end

    local Feint = getSaberModule("Feint")
    if Feint and state then
        local ok = pcall(Feint, state)
        if ok and state.bouncing == true then
            Half.lastMethod = "native Feint module"
            if Half.info then Half.info.feint = Half.lastMethod end
            return true
        end
    end

    -- If the native module is not ready or did not enter Bounce, restore the
    -- held input before trying the original in-game Q input route.
    restoreAutoHalfMouseDown()
    if not VirtualInputManager then
        warnVimOnce("Q/Feint")
        return false
    end
    local focused = windowFocused
    pcall(function()
        if UserInputService.GetFocusedTextBox then
            focused = focused and UserInputService:GetFocusedTextBox() == nil
        end
    end)
    if not focused then return false end

    suppressAutoHalfMouseDown(state)
    local okDown = pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
    end)
    if not okDown then
        restoreAutoHalfMouseDown()
        return false
    end
    Half.lastMethod = "Q → native Feint fallback"
    if Half.info then Half.info.feint = Half.lastMethod end
    task.delay(0.055, function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
        end)
    end)
    return true
end

-- Half = Attack-Remote mit Half-Flag ueber PrimaryAction.Process (spielt
-- zusaetzlich die lokale Animation + Client-Hitbox - ein reiner Remote ohne
-- Client-Aktion wuerde keinen Schaden machen). Dabei wird NUR lastMouseDown
-- frisch gestempelt (fuer IsClick); mouseDown wird NICHT angefasst, es gibt
-- keinen simulierten Klick und keinen Delay-Stop. VIM nur als letzter
-- Ausweg, wenn gar kein Modul laedt (Blind-Modus).
local function doHalfClick(state) -- legacy fallback; primary path uses the native half-window worker
    -- Prefer the game's own PrimaryAction.Process path. This is the same
    -- client action used by the normal click router and does not depend on a
    -- synthetic mouse event reaching the game window.
    local PrimaryAction = getSaberModule("PrimaryAction")
    if PrimaryAction and state and state.blocking ~= true and state.mblocking ~= true then
        local beforeAttacking = state.attacking == true
        local ok = pcall(function()
            state.lastMouseDown = os.clock()
            PrimaryAction.Process(state)
        end)
        if ok and not beforeAttacking and state.attacking == true then
            Half.lastMethod = (Half.lastMethod ~= "-" and Half.lastMethod or "native") .. "+PrimaryAction"
            if Half.info then Half.info.half = "native PrimaryAction accepted" end
            return true
        end
    end

    -- VIM remains a fallback when the native action module is absent or the
    -- game rejects the direct client-state action.
    if VirtualInputManager then
        local viewport = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(480, 360)
        local x = math.floor(viewport.X * 0.5)
        local y = math.floor(viewport.Y * 0.5)
        Half.synthAt = os.clock()
        local sent = pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
        end)
        task.delay(0.03, function()
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
            end)
        end)
        if sent then
            Half.synthAt = os.clock()
            if Half.info then Half.info.half = "sent (VIM fallback)" end
            return true
        end
    end
    warnVimOnce("follow-up")
    return false
end

-- Bestaetigung: Kurz nach dem Half-Klick muss clientseitig attacking=true
-- stehen (Process wurde akzeptiert). Token schuetzt vor spaeten Callbacks.
local function confirmHalfClick(state, id)
    if not state then return end
    task.delay(0.15, function()
        if id ~= Half.clickId then return end
        local attacking = false
        pcall(function()
            attacking = state.attacking == true
        end)
        if attacking then
            Half.stats.confirmed += 1
            if Half.info then Half.info.half = "confirmed ✓" end
            if Half.phase == "done" then
                halfSetStatus("FOLLOW-UP active ✓ (" .. Half.lastMethod .. ")")
            end
        elseif Half.phase == "done" then
            if Half.info then Half.info.half = "rejected" end
            halfSetStatus("Click rejected (window lost?) - adjust timing")
        end
    end)
end

-- Blind-Modus: ohne Game-Module (reine Timer ab eigenem Klick).
-- Ein Satz pro Zyklus in ACTIVITY: komplette Kette auf einen Blick
-- (Trigger, Feint-Weg, Bounce, Fenster, Half-Ergebnis).
local function logCycleSummary()
    local info = Half.info
    if not info then return end
    Half.info = nil
    logEvent(string.format("Cycle %s | feint=%s R%s | bounce=%s | window=%s | tap=%s | half=%s",
        tostring(info.trig), tostring(info.feint), tostring(info.ret or 0),
        tostring(info.bounce), tostring(info.win), tostring(info.tap or "-"), tostring(info.half)))
end
-- Feint per FinishSwing-Remote (serverseitig harmlos), zeitlich nach Windup,
-- damit er mit dem Client-Fenster zusammenpasst; genau EIN Klick danach
-- (jeder Klick < 0,2 s vor Fenster-Start wuerde das Fenster per
-- lastMouseDown-Sperre unterdruecken).
local function blindStep(now, char)
    if Half.phase == "idle" then
        if Half.clickAt and (now - Half.clickAt) < 1 then
            -- Blind-Modus: bei gedrueckter rechter Taste ist es ein Block,
            -- kein Swing - Klick verwerfen statt Zyklus starten.
            local rmbBlind = false
            pcall(function()
                rmbBlind = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            end)
            if rmbBlind then
                Half.clickAt = nil
                return
            end
            Half.phase = "swing"
            Half.swingStart = Half.clickAt
            Half.fired = false
            Half.clicked = false
            Half.feintAt = 0
            Half.stats.swings += 1
            halfSetStatus("SWING (blind) - Feint kommt ...")
            Half.info = { trig = "blind", feint = "-", ret = 0, bounce = "-", win = "-", half = "-" }
        end
        return
    end
    if Half.phase == "swing" then
        local feintDelay = getWindupEst(char) + (Settings.HalfDelayMs / 1000)
        if not Half.fired and (now - Half.swingStart) >= feintDelay then
            if doFeint(nil) then
                Half.stats.feints += 1
                halfSetStatus("FEINT (blind, " .. Half.lastMethod .. ") ...")
            else
                halfSetStatus("FEINT unavailable - remote missing")
            end
            Half.fired = true
            Half.feintAt = now
        end
        if Half.fired and Settings.HalfAutoClick and not Half.clicked
            and (now - Half.feintAt) >= (Settings.HalfClickDelayMs / 1000) then
            if doHalfClick(nil) then
                Half.stats.halfs += 1
                halfSetStatus("HALF triggered (unconfirmed)")
            end
            Half.clicked = true
            Half.phase = "done"
            Half.doneAt = now
        end
        if (now - Half.swingStart) > 2.5 then
            Half.phase = "idle"
            Half.clickAt = nil
            halfSetStatus("")
        end
        return
    end
    if Half.phase == "done" then
        if (now - Half.doneAt) > 0.8 then
            Half.phase = "idle"
            Half.clickAt = nil
            logCycleSummary()
            halfSetStatus("")
        end
    end
end

-- Echter Klickpfad (VIM): LEFT_CLICK.Begin = MouseDown.Start + Process.
-- lastMouseDown stempelt das Game selbst (IsClick ok). Druecken, nach
-- 0,03 s loslassen (Tappen, kein Halten).
local function getPingSec()
    local ping = 0.15
    pcall(function()
        ping = LocalPlayer:GetNetworkPing()
    end)
    if type(ping) ~= "number" or ping < 0 or ping > 5 then
        ping = 0.15
    end
    return ping
end

local function vimTapPoint()
    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(480, 360)
    local x, y = math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5)
    -- NIE auf unser eigenes Fenster tappen: dort wird der Klick von der GUI
    -- verbraucht (processed) und das Spiel ignoriert ihn - der Tap verpufft.
    pcall(function()
        if mainFrame and mainFrame.Visible then
            local pos, size = mainFrame.AbsolutePosition, mainFrame.AbsoluteSize
            local function inside(px, py)
                return px >= pos.X - 10 and px <= pos.X + size.X + 10
                    and py >= pos.Y - 10 and py <= pos.Y + size.Y + 10
            end
            if inside(x, y) then
                x = math.floor(vp.X * 0.5)
                y = math.floor(vp.Y - 30)
                if inside(x, y) then
                    x = math.floor(vp.X - 60)
                    y = math.floor(30)
                end
            end
        end
    end)
    x = math.clamp(x, 5, math.max(6, (vp.X or 480) - 5))
    y = math.clamp(y, 5, math.max(6, (vp.Y or 360) - 5))
    return x, y
end

local function vimTap(tag)
    if not VirtualInputManager then
        warnVimOnce("klick")
        return false
    end
    -- Ohne Fokus kommen Taps im Spiel nicht an: ueberspringen statt
    -- wirkungslos feuern (Status zeigt es im Zykluslog).
    if not windowFocused then
        if Half.info then Half.info.half = "Paused (focus)" end
        return false
    end
    -- Wer die Maustaste HAELT, kettet Combos: ein Tap unter gedrueckter
    -- Taste wuerde nur den naechsten Full-Swing starten, kein Half.
    -- Diesen Tap auslassen statt eine Kette zu provozieren.
    local held = false
    pcall(function()
        held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end)
    if held then
        if Half.info then Half.info.half = "held input (skip)" end
        return false
    end
    local x, y = vimTapPoint()
    Half.synthAt = os.clock()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
    end)
    task.delay(0.03, function()
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
    end)
    Half.synthAt = os.clock()
    Half.lastTapAt = os.clock()
    if Half.info then Half.info.half = "sent (VIM" .. tag .. ")" end
    Half.stats.halfs += 1
    return true
end

-- A normal PrimaryAction click while Block is held is routed to ManualBlock,
-- not Attack. Temporarily hand off the native block, wait for the game's real
-- 0.1s canHalfSwing window (or a fully recovered normal-swing state), then call
-- PrimaryAction.Process exactly once. This avoids fixed-delay clicks that land
-- outside the game's short half-swing window.
local function queueFollowupSwing(blocking, multiEnabled, canContinueMulti)
    if Half.followupInProgress then return end

    Half.clicked = true
    Half.followupInProgress = true
    Half.followupSwingSeen = false
    Half.followupSwingAt = 0
    Half.awaitingFollowupConfirm = true

    local currentState = getClientState()
    local blockWasActive = blocking == true or Settings.AutoSwingblock == true
        or (currentState ~= nil and (currentState.blocking == true
            or currentState.mblocking == true or currentState.secondaryDown == true))
        or userHoldingBlock()
    local needsBlockWindow = blockWasActive

    if needsBlockWindow then
        AutoSwingblockRuntime.suspended += 1
    end

    task.spawn(function()
        local state = getClientState()
        local blockModule = needsBlockWindow and nativeBlockModule() or nil
        local manualBlockModule = needsBlockWindow and nativeManualBlockModule() or nil
        local prepared = true

        if needsBlockWindow then
            if not state or not blockModule then
                prepared = false
                halfSetStatus("follow-up skipped · native Block module/state unavailable")
                logEvent("Auto Half follow-up skipped: native Block module/state unavailable", "warning")
            else
                -- If only the server mirror or a held input says Block is active,
                -- first synchronize the native client state so Unblock performs
                -- the game's complete local cleanup (animation + direction loop).
                local localBlockActive = state.blocking == true
                local mirroredBlockActive = Mirror.connected and Mirror.Blocking == true
                local manualBlockActive = state.mblocking == true

                if not localBlockActive and (mirroredBlockActive or userHoldingBlock()
                    or state.secondaryDown == true or manualBlockActive) then
                    local ok = pcall(blockModule.Block, state)
                    if ok then
                        local syncDeadline = os.clock() + 0.18
                        repeat
                            task.wait(0.01)
                            state = getClientState() or state
                        until state.blocking == true or os.clock() >= syncDeadline or not alive
                    else
                        prepared = false
                    end
                end

                if prepared and state.blocking == true then
                    local ok = pcall(blockModule.Unblock, state)
                    if not ok then
                        prepared = false
                        halfSetStatus("follow-up skipped · native unblock failed")
                    end
                elseif prepared and mirroredBlockActive then
                    -- Repair a rare local/server mirror mismatch without
                    -- changing unrelated client state.
                    local remotes = getRemotes()
                    local unblockRemote = remotes and remotes:FindFirstChild("Unblock")
                    if unblockRemote and unblockRemote:IsA("RemoteEvent") then
                        local ok = pcall(function() unblockRemote:FireServer() end)
                        if not ok then prepared = false end
                    else
                        prepared = false
                    end
                end

                -- Block.Unblock calls ManualBlock.Stop itself when Block was
                -- active. If the client reports mblocking without blocking,
                -- clean that state explicitly as the native input code does.
                state = getClientState() or state
                if prepared and state.mblocking == true then
                    if manualBlockModule then
                        local ok = pcall(manualBlockModule.Stop, state)
                        if not ok then prepared = false end
                    else
                        prepared = false
                    end
                end

                if prepared then
                    local unblockDeadline = os.clock() + 0.55
                    repeat
                        task.wait(0.01)
                        state = getClientState() or state
                    until (state.blocking ~= true and state.mblocking ~= true
                        and (not Mirror.connected or Mirror.Blocking ~= true))
                        or os.clock() >= unblockDeadline or not alive or not Settings.AutoHalf
                    if state.blocking == true or state.mblocking == true
                        or (Mirror.connected and Mirror.Blocking == true) then
                        prepared = false
                        halfSetStatus("follow-up skipped · server block did not release")
                    end
                end
            end
        end

        local tapped = false
        local attackConfirmed = false
        local attackMode = nil
        if prepared and alive and Settings.AutoHalf then
            local readyDeadline = os.clock() + math.clamp((Settings.HalfTimeoutMs or 1200) / 1000 + 0.75, 1.25, 3.0)
            local primaryAction = getSaberModule("PrimaryAction", true)

            -- The native half window is only 100ms. Observe it directly and
            -- never substitute a normal recovered swing: doing so looked like
            -- a missed Half to the user and could create an unintended full swing.
            -- If the game's delayed EnableHalfSwing callback was cancelled while
            -- the Bounce animation stopped, re-arm that same native helper once
            -- after Bounce recovery, but only for a combo below MaxComboCount.
            local bounceSeen = state and (state.bouncing == true or state.recovering == true) or false
            local bounceReturnedAt = Half.bounceReturnedAt
                or (state and state.recovering == true and state.bouncing ~= true and os.clock() or nil)
            local rearmAttempted = false
            local rearmResult = nil
            repeat
                state = getClientState() or state
                local pollNow = os.clock()
                local unblocked = state and state.blocking ~= true and state.mblocking ~= true
                if state and state.bouncing == true then
                    bounceSeen = true
                elseif state and state.recovering == true then
                    bounceSeen = true
                    bounceReturnedAt = bounceReturnedAt or pollNow
                    Half.bounceReturnedAt = Half.bounceReturnedAt or bounceReturnedAt
                elseif bounceSeen and not bounceReturnedAt and state then
                    -- Recovery may already have completed by the first poll.
                    bounceReturnedAt = pollNow
                    Half.bounceReturnedAt = Half.bounceReturnedAt or pollNow
                end

                if unblocked and state.canHalfSwing == true then
                    attackMode = "half-window"
                    break
                end

                if not rearmAttempted and bounceReturnedAt
                    and (pollNow - bounceReturnedAt) >= 0.205 then
                    local comboCount = tonumber(Half.swingComboCount)
                    local maxComboCount = tonumber(Half.swingMaxComboCount)
                    if comboCount and maxComboCount and comboCount >= maxComboCount then
                        rearmAttempted = true
                        rearmResult = "game max-combo restriction: no half window"
                        -- Release a held primary button before the game's 1s
                        -- combo cooldown ends; its native cooldown callback can
                        -- then start the next ordinary swing, which Auto Half can
                        -- process as a fresh server-confirmed cycle.
                        restoreAutoHalfMouseDown()
                        break
                    elseif unblocked and comboCount and maxComboCount and comboCount < maxComboCount then
                        -- Do not open the 100ms half window while a native block
                        -- handoff is still in flight. Wait until both client and
                        -- server block state are released, then start the window.
                        rearmAttempted = true
                        local swingModule = getSaberModule("Swing")
                        if swingModule and type(swingModule.EnableHalfSwing) == "function" then
                            local okRearm = pcall(swingModule.EnableHalfSwing, state)
                            state = getClientState() or state
                            if okRearm and state and state.canHalfSwing == true then
                                rearmResult = "native half-window restored"
                            else
                                rearmResult = "native half-window re-arm was rejected"
                            end
                        else
                            SaberCache.preload({ "Swing" }, "Auto Half half-window recovery")
                            rearmResult = "Swing helper unavailable"
                        end
                    elseif unblocked then
                        rearmAttempted = true
                        rearmResult = "combo state unavailable: native half-window only"
                    end
                end

                task.wait(0.005)
            until os.clock() >= readyDeadline or not alive or not Settings.AutoHalf

            state = getClientState() or state
            if attackMode == "half-window" and state and state.canHalfSwing == true
                and state.blocking ~= true and state.mblocking ~= true
                and primaryAction and type(primaryAction.Process) == "function" then
                if Half.info then Half.info.tap = "native PrimaryAction · " .. attackMode end
                local beforeAttack = state.attacking == true
                local ok = pcall(function()
                    -- ClientState:IsClick() reads this timestamp (10ms window).
                    state.lastMouseDown = os.clock()
                    primaryAction.Process(state)
                end)
                tapped = ok and not beforeAttack and state.attacking == true
                if tapped then
                    Half.lastMethod = "native PrimaryAction"
                    if Half.info then Half.info.half = attackMode .. " accepted" end
                    Half.stats.halfs += 1
                end
            elseif attackMode and state and not primaryAction then
                -- VIM is only a fallback when the native module is absent.
                tapped = vimTap("AUTO")
            end

            if tapped then
                local confirmUntil = os.clock() + 0.85
                repeat
                    -- Only the replicated server mirror counts as acceptance.
                    -- A local animation/state change alone can still be rejected
                    -- by the server's CanAttack / blocking checks.
                    local liveSwinging = readSwinging(getCharacter())
                    attackConfirmed = Mirror.Attacking == true or Mirror.Swinging == true or liveSwinging == true
                    if attackConfirmed then break end
                    task.wait(0.02)
                until os.clock() >= confirmUntil or not alive
            end
        end

        local latestState = getClientState() or state
        local manualBlockStillHeld = userHoldingBlock()
            or (latestState and (latestState.secondaryDown == true or latestState.mblocking == true))
        local shouldRestoreBlock = (Settings.AutoSwingblock == true or manualBlockStillHeld)
            and (blockWasActive or Settings.AutoSwingblock == true)

        if shouldRestoreBlock and alive and latestState and blockModule then
            local canBlock = canNativeBlock(latestState)
            if canBlock and latestState.blocking ~= true then
                local ok = pcall(blockModule.Block, latestState)
                if ok and Settings.AutoSwingblock then
                    AutoSwingblockRuntime.owned = true
                end
            end
        end

        if needsBlockWindow then
            AutoSwingblockRuntime.suspended = math.max(0, AutoSwingblockRuntime.suspended - 1)
        end
        Half.followupInProgress = false
        restoreAutoHalfMouseDown()

        if not Settings.AutoHalf then return end
        local now = os.clock()
        if tapped and (attackConfirmed or Half.followupSwingSeen) then
            -- The server Swinging edge is authoritative even if it arrived
            -- before the worker's Attacking mirror callback was processed.
            attackConfirmed = true
            Half.awaitingFollowupConfirm = not Half.followupSwingSeen
            Half.followupAt = now
            if multiEnabled and canContinueMulti then
                Half.phase = "chain_wait"
                Half.chainWaitAt = now
                if Half.info then Half.info.half = "multi follow-up server-confirmed" end
                halfSetStatus("follow-up confirmed · waiting for server swing start")
            else
                Half.phase = "done"
                Half.doneAt = now
                Half.followupSwingSeen = false
                Half.followupSwingAt = 0
                if Half.info then Half.info.half = "follow-up server-confirmed" end
                halfSetStatus("follow-up swing confirmed")
            end
        elseif tapped then
            Half.phase = multiEnabled and canContinueMulti and "chain_wait" or "done"
            Half.chainWaitAt = now
            Half.doneAt = now
            Half.followupAt = now
            Half.awaitingFollowupConfirm = true
            halfSetStatus("follow-up sent · waiting for server confirmation")
        else
            Half.phase = "done"
            Half.doneAt = now
            Half.awaitingFollowupConfirm = false
            Half.followupSwingSeen = false
            Half.followupSwingAt = 0
            local status = prepared and (attackMode and "native half action rejected by game"
                or (rearmResult or "native canHalfSwing window not reached · full-swing fallback disabled"))
                or "follow-up unavailable · block preserved"
            halfSetStatus(status)
            logEvent("Auto Half follow-up not accepted · " .. status, "warning")
        end
    end)
end

--// Natuerlicher Half (ohne Game-Module) ----------------------------------
-- Kein Feint (ohne Bounce-Modul wuerde er nur den Server-Swing frueh
-- beenden = weniger Schaden). Stattdessen: Swing laeuft natuerlich durch,
-- Stop = Mirror.Swinging false -> zwei VIM-Taps ins natuerliche Fenster
-- (oeffnet 0,2 s nach Stop, dauert 0,1 s). Bestaetigung per Mirror.Attacking.
local function naturalStep(now)
    connectMirror()
    if not Mirror.connected then
        halfSetStatus("Waiting for state mirror...")
        return
    end
    if Half.phase == "idle" then
        if Half.clickAt and (now - Half.clickAt) < 1 then
            local rmb = false
            pcall(function()
                rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            end)
            if rmb or Mirror.Blocking == true then
                Half.clickAt = nil
                return
            end
            Half.phase = "swing"
            Half.swingStart = Half.clickAt
            Half.sawSwing = false
            Half.swingingSince = 0
            Half.info = { trig = "natural", feint = "-", ret = 0, bounce = "-", win = "-", tap = "-", half = "-" }
            Half.lastTapAt = -10
            Half.remoteAt = -10
            Half.stats.swings += 1
            halfSetStatus("SWING - waiting for end...")
        end
        return
    end
    if Half.phase == "swing" then
        -- Neuer User-Klick = neuer Swing (Kette): neu scharf machen.
        if Half.clickAt and (Half.clickAt - Half.swingStart) > 0.3 then
            Half.swingStart = Half.clickAt
            Half.sawSwing = false
            Half.info = { trig = "natural", feint = "-", ret = 0, bounce = "-", win = "-", tap = "-", half = "-" }
            Half.lastTapAt = -10
            Half.remoteAt = -10
            Half.stats.swings += 1
            halfSetStatus("SWING - waiting for end...")
        end
        if Mirror.Swinging == true then
            if not Half.sawSwing then
                Half.sawSwing = true
                Half.swingingSince = now
            end
        elseif Half.sawSwing then
            local dur = now - (Half.swingingSince or now)
            if dur >= 0.25 then
                -- Natuerliches Swing-Ende (Stop-Keyframe). Der Server prueft
                -- KEIN Half-Fenster (StartAttack ueberspringt bei Half-Flag
                -- die Combo-Pruefung, CanStartSwing = angreifend + ruhig).
                -- Darum: Half DIREKT per Remote (Attack half=true + Swing
                -- fuer die Server-Hitbox) - ganz ohne VIM. VIM-Taps kommen
                -- in vielen Executors nicht an und sind nur Fallback, wenn
                -- die Remotes fehlen.
                Half.phase = "wait"
                Half.waitStart = now
                Half.stopAt = now
                if Half.info then Half.info.win = "yes" end
                Half.stats.windows += 1
                local remotesR = getRemotes()
                local attackEv = remotesR and remotesR:FindFirstChild("Attack")
                local swingEv = remotesR and remotesR:FindFirstChild("Swing")
                if attackEv and swingEv and Settings.HalfAutoClick then
                    if Half.info then Half.info.tap = "remote" end
                    halfSetStatus("Swing Ende - Remote-Half ...")
                    task.delay(0.05, function()
                        if Half.phase ~= "wait" then return end
                        if not windowFocused then
                            if Half.info then Half.info.half = "Paused (focus)" end
                            return
                        end
                        -- User kettet selbst (neuer Klick nach Stop): Finger
                        -- weg, sonst ueberschreiben wir seine Combo.
                        if Half.clickAt and Half.clickAt > (Half.stopAt or 0) then
                            if Half.info then Half.info.half = "Combo chain (held input?)" end
                            Half.phase = "done"
                            Half.doneAt = os.clock()
                            return
                        end
                        local blk = false
                        pcall(function()
                            blk = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                        end)
                        if blk or Mirror.Blocking == true then
                            if Half.info then Half.info.half = "Block (Skip)" end
                            Half.phase = "done"
                            Half.doneAt = os.clock()
                            return
                        end
                        local ok = pcall(function()
                            attackEv:FireServer(1, 1, true, false)
                        end)
                        if ok then
                            Half.remoteAt = os.clock()
                            if Half.info then Half.info.half = "remote sent" end
                            Half.stats.halfs += 1
                            halfSetStatus("HALF triggered (remote)...")
                            -- Perma Block: erst angreifen, DANN blocken
                            -- (Server lehnt Attack im Block ab).
                            task.delay(0.05, engagePermaBlock)
                            -- Swing braucht Attacking=true (CanStartSwing):
                            -- kleine Luecke, Reihenfolge bleibt erhalten.
                            -- Klickt der User dazwischen, Finger weg (sonst
                            -- wuerde unser Swing seinen echten ersticken).
                            task.delay(0.05, function()
                                if Half.phase ~= "wait" then return end
                                if Half.clickAt and Half.clickAt > (Half.stopAt or 0) then return end
                                pcall(function()
                                    swingEv:FireServer()
                                end)
                                -- Raeumt unseren Remote-Swing weg, falls er ins
                                -- Leere ging (kein Hit = kein Finish vom Server).
                                -- Nicht bei eigenem Nach-Klick (User schwingt).
                                task.delay(0.6, function()
                                    if Half.clickAt and Half.clickAt > Half.remoteAt then return end
                                    pcall(function()
                                        local r2 = getRemotes()
                                        local fin = r2 and r2:FindFirstChild("FinishSwingNoBounce")
                                        if fin then fin:FireServer() end
                                    end)
                                end)
                            end)
                        else
                            if Half.info then Half.info.half = "Remote error" end
                        end
                    end)
                else
                    if not Settings.HalfAutoClick then
                        if Half.info then Half.info.half = "AutoClick off" end
                        halfSetStatus("Swing Ende - AutoClick aus, Half manuell ...")
                        Half.phase = "done"
                        Half.doneAt = os.clock()
                        return
                    end
                    -- VIM-Fallback (Remotes fehlen):
                    -- Taps nur, wenn AutoClick an ist (oben schon geprueft).
                    local pingNow = getPingSec()
                    local lag = pingNow + 0.06
                    local d1 = math.max(0.02, 0.22 - lag)
                    local d2 = math.max(d1 + 0.03, 0.26 - lag)
                    if Half.info then Half.info.tap = string.format("%.2f/%.2f", d1, d2) end
                    halfSetStatus(string.format("Swing Ende - Taps in %.0f/%.0f ms (Ping %.0f) ...", d1 * 1000, d2 * 1000, pingNow * 1000))
                    task.delay(d1, function()
                        if Half.phase == "wait" then vimTap("N1") end
                    end)
                    task.delay(d2, function()
                        if Half.phase == "wait" then vimTap("N2") end
                    end)
                end
            else
                -- Kurz: manuelles Q / Clash - User hat selbst gefeintet.
                if Half.info then Half.info.feint = "manual" end
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("Manueller Feint - weiter ...")
            end
        elseif (now - Half.swingStart) > 3 then
            Half.phase = "idle"
            Half.clickAt = nil
            logCycleSummary()
            halfSetStatus("")
        end
        return
    end
    if Half.phase == "wait" then
        if Half.clickAt and (Half.clickAt - Half.swingStart) > 0.3 then
            Half.phase = "swing"
            Half.swingStart = Half.clickAt
            Half.sawSwing = false
            Half.info = { trig = "natural", feint = "-", ret = 0, bounce = "-", win = "-", tap = "-", half = "-" }
            Half.lastTapAt = -10
            Half.remoteAt = -10
            Half.stats.swings += 1
            halfSetStatus("SWING - waiting for end...")
        elseif Mirror.Attacking == true then
            -- Bestaetigt NUR, wenn der Angriff von UNS kommt: Remote-Half
            -- (remoteAt nach Stop, kein User-Klick danach) oder unser Tap.
            -- Sonst ist es eine Kette (User haelt/klickt).
            local tapAt = Half.lastTapAt or -10
            local clickAt = Half.clickAt or -10
            local rAt = Half.remoteAt or -10
            local stopAt = Half.stopAt or -10
            local remoteOwn = rAt > stopAt and (now - rAt) <= 1.0 and not (clickAt > rAt)
            local tapOwn = tapAt > clickAt and (now - tapAt) <= 0.9
            if remoteOwn or tapOwn then
                if Half.info then Half.info.half = "confirmed ✓" end
                Half.stats.confirmed += 1
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("FOLLOW-UP active ✓")
            else
                -- Angriff ohne unseren Tap = Kette (User haelt?) - kein Half.
                if Half.info then Half.info.half = "Combo chain (held input?)" end
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("Combo chain detected...")
            end
        elseif (now - (Half.stopAt or now)) > 1.2 then
            if Half.info and Half.info.half == "-" then
                Half.info.half = "missed"
            end
            Half.phase = "done"
            Half.doneAt = now
            halfSetStatus("Missed - no Half (timing?)")
        end
        return
    end
    if Half.phase == "done" then
        if (now - Half.doneAt) > 0.8 then
            Half.phase = "idle"
            Half.clickAt = nil
            logCycleSummary()
            halfSetStatus("")
        end
    end
end

local function stepAutoHalf()
    if not alive then return end
    if not Settings.AutoHalf then
        if Half.phase ~= "idle" then
            Half.phase = "idle"
            Half.fired = false
            Half.clicked = false
            Half.pendingSwingAt = nil
            Half.bounceReturnedAt = nil
            Half.pendingAnimationEdgeAt = nil
            Half.chainCount = 0
            Half.chainWaitAt = 0
            Half.awaitingFollowupConfirm = false
            halfSetStatus("OFF")
        end
        return
    end

    local now = os.clock()
    if Settings.FocusRequired and not windowFocused then
        halfSetStatus("paused · game window unfocused")
        return
    end

    local char = getCharacter()
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not humanoid or humanoid.Health <= 0 then
        restoreAutoHalfMouseDown()
        Half.pendingSwingAt = nil
        Half.bounceReturnedAt = nil
        Half.pendingAnimationEdgeAt = nil
        Half.phase = "idle"
        Half.prevServerSwing = false
        Half.chainCount = 0
        Half.chainWaitAt = 0
        halfSetStatus("waiting for a living character")
        return
    end

    local matchActive = false
    pcall(function()
        matchActive = ENV.BerkshaIsMatchActive and ENV.BerkshaIsMatchActive() == true
    end)
    if not matchActive then
        restoreAutoHalfMouseDown()
        Half.pendingSwingAt = nil
        Half.bounceReturnedAt = nil
        Half.pendingAnimationEdgeAt = nil
        Half.phase = "idle"
        Half.fired = false
        Half.clicked = false
        Half.prevServerSwing = Mirror.Swinging == true
        Half.awaitingFollowupConfirm = false
        Half.chainCount = 0
        Half.chainWaitAt = 0
        halfSetStatus("waiting for match start")
        return
    end

    connectMirror()
    local serverSwingState = readSwinging(char)
    if serverSwingState == nil and not Mirror.connected then
        halfSetStatus("waiting for native/server swing-state feed")
        return
    end

    -- Prefer the game's live ServerState value; the event mirror is the fallback
    -- when the module is unavailable or has not replicated yet.
    local swinging
    if serverSwingState ~= nil then
        swinging = serverSwingState == true
    else
        swinging = Mirror.Swinging == true
    end
    local blocking = Mirror.Blocking == true or Settings.AutoSwingblock == true
    local localClientState = getClientState()
    if Half.phase == "wait" and Half.fired and localClientState
        and localClientState.recovering == true and localClientState.bouncing ~= true then
        Half.bounceReturnedAt = Half.bounceReturnedAt or now
    end
    if localClientState then
        blocking = blocking or localClientState.blocking == true
            or localClientState.mblocking == true or localClientState.secondaryDown == true
    end
    blocking = blocking or userHoldingBlock()

    -- Some combo transitions can restart an AnimationTrack without an observed
    -- false->true ServerState.Swinging edge. Detect a new/restarted forward-play
    -- track as a second signal, but ignore reverse Bounce/recovery playback.
    local observedTrack = localClientState and localClientState.currentSwingAnim or nil
    local trackPlaying, trackPosition, trackSpeed = false, nil, nil
    if observedTrack then
        pcall(function()
            trackPlaying = observedTrack.IsPlaying == true
            trackPosition = observedTrack.TimePosition
            trackSpeed = observedTrack.Speed
        end)
    end
    local bounceOrRecovery = localClientState and (localClientState.bouncing == true
        or localClientState.recovering == true) or false
    local trackStarted = false
    if observedTrack and trackPlaying and (tonumber(trackSpeed) or 1) > 0 and not bounceOrRecovery then
        trackStarted = observedTrack ~= Half.lastObservedTrack
            or not Half.lastObservedTrackPlaying
            or (type(trackPosition) == "number" and type(Half.lastObservedTrackPosition) == "number"
                and trackPosition + 0.08 < Half.lastObservedTrackPosition)
            or ((tonumber(Half.lastObservedTrackSpeed) or 0) <= 0 and (tonumber(trackSpeed) or 1) > 0)
    end
    if trackStarted then
        Half.pendingAnimationEdgeAt = now
    end
    Half.lastObservedTrack = observedTrack
    Half.lastObservedTrackPlaying = trackPlaying
    Half.lastObservedTrackPosition = type(trackPosition) == "number" and trackPosition or nil
    Half.lastObservedTrackSpeed = tonumber(trackSpeed)
    if Half.pendingAnimationEdgeAt and now - Half.pendingAnimationEdgeAt > 0.30 then
        Half.pendingAnimationEdgeAt = nil
    end
    local animationEdge = swinging and Half.pendingAnimationEdgeAt ~= nil
        and (now - Half.pendingAnimationEdgeAt) <= 0.20
    local rising = swinging and (Half.prevServerSwing ~= true or animationEdge)
    if animationEdge then Half.pendingAnimationEdgeAt = nil end
    local multiEnabled = Settings.AutoHalfMultiSwing == true
    local maxMultiSwings = math.clamp(math.floor(tonumber(Settings.HalfMultiSwingCount) or 3), 2, 10)
    -- A server swing can begin before the asynchronous follow-up worker has
    -- finished its own confirmation/wrap-up. Capture that edge and return so
    -- the normal wait-state timeout cannot overwrite the worker's result.
    if rising and Half.followupInProgress then
        Half.followupSwingSeen = true
        Half.followupSwingAt = now
        Half.prevServerSwing = swinging
        halfSetStatus("follow-up swing detected · confirming native action")
        return
    end
    if rising and Half.awaitingFollowupConfirm then
        Half.followupSwingSeen = true
        Half.followupSwingAt = now
    end
    Half.prevServerSwing = swinging

    -- In single follow-up mode, consume the follow-up's own rising edge instead
    -- of treating it as a new manual trigger for another Auto Half cycle.
    if rising and Half.awaitingFollowupConfirm and not multiEnabled
        and (now - (Half.followupAt or now)) <= 0.9 then
        Half.awaitingFollowupConfirm = false
        Half.followupSwingSeen = false
        Half.followupSwingAt = 0
        Half.phase = "done"
        Half.doneAt = now
        halfSetStatus("follow-up server-confirmed")
        return
    elseif rising and Half.awaitingFollowupConfirm and not multiEnabled then
        -- A late, unrelated player swing must not be swallowed as our own
        -- follow-up if the previous tap never reached the server in time.
        Half.awaitingFollowupConfirm = false
        Half.followupSwingSeen = false
        Half.followupSwingAt = 0
    end

    if rising and Half.phase ~= "idle" and Half.phase ~= "done"
        and not Half.followupInProgress and not Half.awaitingFollowupConfirm then
        Half.pendingSwingAt = now
    end

    local function startCycle(trigger, continueChain, confirmedSwingAt)
        if not continueChain then
            Half.chainCount = 1
        else
            Half.chainCount = math.max(1, tonumber(Half.chainCount) or 1)
        end
        Half.phase = "swing"
        Half.swingStart = tonumber(confirmedSwingAt) or now
        Half.inputAtStart = Half.clickAt or Half.swingStart
        local liveState = getClientState() or localClientState
        Half.swingComboCount = liveState and tonumber(liveState.comboCount) or nil
        local serverStateModule = getSaberModule("ServerState")
        local maxComboCount = nil
        if serverStateModule and type(serverStateModule.Get) == "function" then
            pcall(function() maxComboCount = serverStateModule.Get(char, "MaxComboCount") end)
        end
        Half.swingMaxComboCount = tonumber(maxComboCount) or tonumber(Mirror.MaxComboCount)
        local requestedDelay = math.clamp((tonumber(Settings.HalfDelayMs) or 120) / 1000, 0.04, 0.26)
        local animation = liveState and liveState.currentSwingAnim
        if animation then
            pcall(function()
                local stopTime = animation:GetTimeOfKeyframe("Stop")
                local remaining = stopTime - animation.TimePosition
                if remaining > 0 then
                    requestedDelay = math.min(requestedDelay, math.max(0, remaining - 0.025))
                end
            end)
        end
        Half.feintDueAt = Half.swingStart + requestedDelay
        Half.fired = false
        Half.clicked = false
        Half.verified = false
        Half.feintConfirmed = false
        Half.winSeen = false
        Half.sawActive = true
        Half.retries = 0
        Half.feintAt = 0
        Half.doneAt = 0
        Half.chainWaitAt = 0
        Half.awaitingFollowupConfirm = false
        Half.followupSwingSeen = false
        Half.followupSwingAt = 0
        Half.pendingSwingAt = nil
        Half.bounceReturnedAt = nil
        Half.lastTrigger = trigger
        Half.info = { trig = trigger, feint = "-", ret = 0, bounce = "-", win = "-", tap = "-", half = "-" }
        Half.stats.swings += 1
        if multiEnabled then
            halfSetStatus("swing " .. tostring(Half.chainCount) .. "/" .. tostring(maxMultiSwings) .. " detected · waiting " .. tostring(Settings.HalfDelayMs) .. " ms before Feint")
        else
            halfSetStatus("swing detected · waiting " .. tostring(Settings.HalfDelayMs) .. " ms before Feint")
        end
    end

    -- A genuine new server edge that arrived while the previous cycle was busy
    -- must not be discarded. Generated follow-ups are tagged above separately.
    if Half.pendingSwingAt then
        local pendingAge = now - Half.pendingSwingAt
        if swinging and pendingAge <= 0.75 then
            local queuedAt = Half.pendingSwingAt
            startCycle("queued server swing", false, queuedAt)
            return
        elseif pendingAge > 0.75 then
            Half.pendingSwingAt = nil
            logEvent("Auto Half skipped a queued swing · it ended before the prior cycle cleared", "warning")
        end
    end

    -- Multi mode explicitly waits for the server to acknowledge each generated
    -- follow-up swing. No guessed timer starts the next Feint cycle.
    if Half.phase == "chain_wait" then
        if not multiEnabled then
            Half.phase = "done"
            Half.doneAt = now
            Half.awaitingFollowupConfirm = false
            Half.followupSwingSeen = false
            Half.followupSwingAt = 0
            halfSetStatus("multi swing chain disabled")
            return
        end
        if (Half.chainCount or 1) < maxMultiSwings
            and Half.followupSwingSeen and swinging then
            Half.chainCount += 1
            Half.awaitingFollowupConfirm = false
            Half.stats.confirmed += 1
            local confirmedAt = Half.followupSwingAt > 0 and Half.followupSwingAt or now
            Half.followupSwingSeen = false
            Half.followupSwingAt = 0
            startCycle("auto multi swing " .. tostring(Half.chainCount), true, confirmedAt)
            return
        end

        if Half.followupSwingSeen and not swinging then
            Half.phase = "done"
            Half.doneAt = now
            Half.awaitingFollowupConfirm = false
            Half.followupSwingSeen = false
            halfSetStatus("multi-swing stopped · confirmed swing already ended")
            return
        end

        local chainTimeout = math.max((Settings.HalfTimeoutMs or 1200) / 1000, 1.6)
        if (now - (Half.chainWaitAt or now)) > chainTimeout then
            Half.phase = "done"
            Half.doneAt = now
            Half.awaitingFollowupConfirm = false
            Half.followupSwingSeen = false
            halfSetStatus("multi-swing stopped · next swing was not server-confirmed")
        else
            halfSetStatus("multi swing " .. tostring((Half.chainCount or 1) + 1) .. "/" .. tostring(maxMultiSwings) .. " · waiting for server-confirmed swing")
        end
        return
    end

    -- Q/Feint is valid while the game reports both Swinging and Blocking.
    -- Blocking is therefore NOT a reason to ignore the swing or suppress Q.
    if rising and (Half.phase == "idle" or Half.phase == "done") then
        startCycle(Half.phase == "done" and "next server swing" or "server swing", false)
    end

    if Half.phase == "swing" then
        if not swinging then
            -- A manual Q or a natural end happened before the automatic Q.
            Half.phase = "done"
            Half.doneAt = now
            halfSetStatus("swing ended before Auto Half could feint")
        elseif not Half.fired and now >= (Half.feintDueAt or (Half.swingStart + (Settings.HalfDelayMs / 1000))) then
            if Half.clickAt and Half.inputAtStart and Half.clickAt > (Half.inputAtStart + 0.04) then
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("skipped · a newer manual swing was detected")
            elseif doFeint(localClientState) then
                Half.fired = true
                Half.stats.feints += 1
                Half.feintAt = now
                Half.phase = "wait"
                Half.feintConfirmed = false
                Half.info = Half.info or {}
                Half.info.feint = Half.lastMethod ~= "-" and Half.lastMethod or "native Feint"
                if blocking then
                    halfSetStatus("Q sent while blocking · waiting for the swing to return")
                else
                    halfSetStatus("Q sent · waiting for the swing to return")
                end
            else
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("Q unavailable · VirtualInputManager or swing-state missing")
            end
        end
        return
    end

    if Half.phase == "wait" then
        if not swinging and not Half.feintConfirmed then
            Half.feintConfirmed = true
            Half.stats.windows += 1
            if Half.info then Half.info.bounce = "server swing ended" end
        end

        local elapsed = now - (Half.feintAt or now)
        local timeout = (Settings.HalfTimeoutMs or 1200) / 1000
        local canContinueMulti = multiEnabled and (Half.chainCount or 1) < maxMultiSwings
        local wantsFollowup = multiEnabled and canContinueMulti or (not multiEnabled and Settings.HalfAutoClick == true)

        if wantsFollowup and not Half.clicked and Half.feintConfirmed then
            local manualAfterFeint = Half.clickAt and Half.clickAt > ((Half.feintAt or now) + 0.02)
            if manualAfterFeint then
                Half.clicked = true
                Half.phase = "done"
                Half.doneAt = now
                halfSetStatus("return confirmed · manual follow-up detected")
            else
                if Half.info then Half.info.tap = "native-window watcher" end
                queueFollowupSwing(blocking, multiEnabled, canContinueMulti)
                halfSetStatus(blocking and "opening block handoff · watching native half window" or "watching native half window")
            end
        elseif multiEnabled and Half.feintConfirmed and not canContinueMulti then
            Half.phase = "done"
            Half.doneAt = now
            halfSetStatus("multi-swing limit reached · " .. tostring(Half.chainCount) .. "/" .. tostring(maxMultiSwings))
        elseif not multiEnabled and not Settings.HalfAutoClick and Half.feintConfirmed and elapsed >= 0.45 then
            restoreAutoHalfMouseDown()
            Half.phase = "done"
            Half.doneAt = now
            halfSetStatus("swing returned · automatic follow-up is OFF")
        elseif elapsed > timeout and not Half.followupInProgress then
            restoreAutoHalfMouseDown()
            Half.phase = "done"
            Half.doneAt = now
            halfSetStatus(Half.feintConfirmed and "timeout · follow-up window missed" or "Q sent · no swing-return confirmation")
        end
        return
    end

    if Half.phase == "done" then
        if Half.awaitingFollowupConfirm and Mirror.Attacking == true
            and (now - (Half.followupAt or now)) <= 0.9 then
            Half.awaitingFollowupConfirm = false
            Half.stats.confirmed += 1
            if Half.info then Half.info.half = "confirmed ✓" end
        end
        if rising then
            startCycle("next server swing", false)
            return
        end
        if (now - (Half.doneAt or now)) > 0.75 then
            Half.phase = "idle"
            Half.fired = false
            Half.clicked = false
            Half.lastCycleEnd = now
            Half.chainCount = 0
            logCycleSummary()
            halfSetStatus("armed · waiting for your next swing")
        end
    elseif Half.phase == "idle" then
        if rising then
            startCycle("server swing", false)
        else
            halfSetStatus("armed · waiting for your next swing")
        end
    end
end

--// Auto Swingblock --------------------------------------------------------
-- Keep the game's native directional block active throughout a live match.
-- The game still enforces its normal angle, range, and BlockPoints rules.
local function releaseAutoSwingblock()
    if not AutoSwingblockRuntime.owned then return end
    local state = getClientState()
    local blockModule = nativeBlockModule()
    if state and state.blocking == true and blockModule
        and not userHoldingBlock() and state.secondaryDown ~= true and state.mblocking ~= true then
        pcall(blockModule.Unblock, state)
    end
    AutoSwingblockRuntime.owned = false
end

local function stepAutoSwingblock(now)
    if not alive then return end
    if not Settings.AutoSwingblock then
        releaseAutoSwingblock()
        autoSwingblockStatus("OFF")
        return
    end
    if AutoSwingblockRuntime.suspended > 0 then return end
    if now < AutoSwingblockRuntime.nextAttemptAt then return end
    AutoSwingblockRuntime.nextAttemptAt = now + 0.12

    local matchActive = false
    pcall(function()
        matchActive = ENV.BerkshaIsMatchActive and ENV.BerkshaIsMatchActive() == true
    end)
    if not matchActive then
        releaseAutoSwingblock()
        autoSwingblockStatus("waiting for match start")
        return
    end

    local state = getClientState()
    local blockModule = nativeBlockModule()
    if not state or not blockModule then
        autoSwingblockStatus("waiting for native Block module/state")
        return
    end

    if state.blocking == true then
        autoSwingblockStatus("BLOCKED · native guard active")
        return
    end

    local allowed, reason = canNativeBlock(state)
    if not allowed then
        autoSwingblockStatus(reason or "waiting for block availability")
        return
    end

    local ok = pcall(blockModule.Block, state)
    if ok then
        AutoSwingblockRuntime.owned = true
        autoSwingblockStatus("BLOCKED · native guard active")
    else
        autoSwingblockStatus("native block call failed")
    end
end

--// Perma Block (Swing = Block) -------------------------------------------
-- Serverseitig blocken, solange der eigene Swing laeuft: kein ForcePush,
-- kein Slap-Knockdown, weniger Drain (1.2 statt 1.6). Rein mechanisch ueber
-- die Block/Unblock-Remotes - KEINE lokale Animation, der Client merkt
-- nichts (stoert also weder Angriffs-Routing noch Combos).
-- Reihenfolge ist Pflicht: Server.StartAttack verlangt NOT Blocking, darum
-- wird der Block erst NACH Angriffs-Start gesetzt (Flanke / +0,05 s) und am
-- Swing-Ende wieder geloest. Ein eigener RMB-/Mobile-Block wird nie
-- entfernt (blockedBefore + Halten-Schutz).
local permaBlock = { active = false, since = 0, before = false, prevAtk = false, falseSince = nil, lastClick = nil }

local function fireBlockRemote()
    local r = getRemotes()
    local ev = r and r:FindFirstChild("Block")
    if ev then
        local ok = pcall(function() ev:FireServer() end)
        if ok then return true end
    end
    return false
end

local function fireUnblockRemote()
    local r = getRemotes()
    local ev = r and r:FindFirstChild("Unblock")
    if ev then
        local ok = pcall(function() ev:FireServer() end)
        if ok then return true end
    end
    return false
end

local function engagePermaBlock()
    if Settings.PermaBlock ~= true then return end
    if permaBlock.active then return end
    if not getCharacter() then return end
    local before = Mirror.connected and Mirror.Blocking == true
    if not before then
        local st = getClientState()
        if st and (st.blocking == true or st.mblocking == true or st.secondaryDown == true) then
            before = true
        end
    end
    permaBlock.before = before
    if fireBlockRemote() then
        permaBlock.active = true
        permaBlock.since = os.clock()
    end
end

local function releasePermaBlock()
    if not permaBlock.active then return end
    -- Eigenen Block nie klauen: war vorher schon geblockt oder haelt der
    -- User selbst, bleibt alles wie es ist (Flag trotzdem loeschen, der
    -- Block gehoert dann nicht uns).
    if permaBlock.before then
        permaBlock.active = false
        return
    end
    if userHoldingBlock() then return end
    if fireUnblockRemote() then
        permaBlock.active = false
    end
end

local function stepPermaBlock(now)
    if not Settings.PermaBlock or not alive then return end
    if not getCharacter() then return end
    if Mirror.connected then
        local atk = (Mirror.Attacking == true)
        -- Angriffs-Flanke (eigener Swing startet, egal ob manuell, Kette
        -- oder Remote-Half): Block kurz danach, Angriff zuerst!
        if atk and not permaBlock.prevAtk then
            task.delay(0.05, engagePermaBlock)
        end
        if not atk then
            if permaBlock.falseSince == nil then
                permaBlock.falseSince = now
            end
            -- Angriff laenger als 0,5 s vorbei + kein frischer Klick
            -- (Ketten laufen weiter) -> Block loesen.
            if permaBlock.active and (now - permaBlock.falseSince) > 0.5
                and not (Half.clickAt and (now - Half.clickAt) < 0.5) then
                releasePermaBlock()
            end
        else
            permaBlock.falseSince = nil
        end
        permaBlock.prevAtk = atk
    else
        -- Ohne Spiegel (Blind/keine Remotes): Klick-Flanke + Zeit-Release.
        if Half.clickAt and Half.clickAt ~= permaBlock.lastClick then
            permaBlock.lastClick = Half.clickAt
            task.delay(0.05, engagePermaBlock)
        end
        if permaBlock.active and (now - permaBlock.since) > 2.5
            and not (Half.clickAt and (now - Half.clickAt) < 0.6) then
            releasePermaBlock()
        end
    end
end

--// Auto Push (Push bei offenem Gegner) ----------------------------------
-- Der Server pusht nur, wenn das Opfer NICHT blockt (normaler Push) bzw.
-- rennt (HeavyPush = Knockdown). Fremdes Blocken wird nicht repliziert -
-- aber wer schwingt (EnableTrail-Broadcast an alle) oder rennt (Speed,
-- schliesst Blocken per Formel aus), blockt sicher nicht. Genau dann feuert
-- Auto Push Fokus + Push per Remote. Wir selbst duerfen dabei nicht
-- angreifen (Server-Pflicht, stiller Reject). ACHTUNG: Force-Kosten (20)
-- + 2 s CD zieht der Server schon beim Ausloesen ab - auch wenn das Opfer
-- danach doch blockt und der Push verpufft. Darum nur bei sicher offenen
-- Zielen feuern (Swing/Sprint).
-- Trail-Zeitstempel statt Anwesenheit: EnableTrail setzt ihn, DisableTrail
-- loescht ihn NICHT mehr (alter Bug: 2-s-Gnade starb beim Swing-Ende).
-- Speed wird positionsbasiert gemessen (AssemblyLinearVelocity ist bei
-- Remote-Chars auf dem Client meist 0 / unzuverlaessig).
local pushTrailAt = {} -- [charModel] = os.clock() des letzten EnableTrail
local pushSwinging = {} -- [charModel] = true solange der Swing laeuft
local pushPos = {} -- [charModel] = {p = Vector3, t = clock} Positions-Historie
local pushSpeed = {} -- [charModel] = studs/s (XZ, aus Positions-Deltas)
local pushState = { lastTry = -10, lastOk = -10, lastName = "-", attempts = 0, lastReason = "-", statusAt = 0, warnAt = 0, maintenanceAt = 0 }
local pushConnected = false
local PerfectBlock = {}

local function pushSetStatus(_text)
    -- Status text intentionally omitted from the UI.
end

local function pushBoxCheck(victimChar)
    local myChar = getCharacter()
    local myRoot = myChar and getRoot(myChar)
    local vRoot = victimChar and getRoot(victimChar)
    if not myRoot or not vRoot then return false end
    local rel = myRoot.CFrame:PointToObjectSpace(vRoot.Position)
    local ahead = -rel.Z
    return ahead >= 0 and ahead <= 60 and math.abs(rel.X) <= 7.5 and math.abs(rel.Y) <= 7.5
end

local function pushMeasureSpeed(model, now)
    local hrp = model and model:FindFirstChild("HumanoidRootPart")
    if not hrp then return pushSpeed[model] or 0 end
    local ok, pos = pcall(function() return hrp.Position end)
    if not ok or not pos then return pushSpeed[model] or 0 end
    local prev = pushPos[model]
    pushPos[model] = { p = pos, t = now }
    if prev and prev.p and (now - prev.t) > 0.01 then
        local d = Vector3.new(pos.X - prev.p.X, 0, pos.Z - prev.p.Z).Magnitude
        local sp = d / math.max(now - prev.t, 0.001)
        pushSpeed[model] = sp
        return sp
    end
    return pushSpeed[model] or 0
end

local function ensurePushTracking()
    if pushConnected then return end
    local r = getRemotes()
    if not r then return end
    local en = r:FindFirstChild("EnableTrail")
    local dis = r:FindFirstChild("DisableTrail")
    if not en or not dis then return end
    pushConnected = true
    trackConnection(en.OnClientEvent:Connect(function(char)
        if typeof(char) == "Instance" and char:IsA("Model") then
            pushTrailAt[char] = os.clock()
            pushSwinging[char] = true
            if PerfectBlock.noteThreat then
                pcall(PerfectBlock.noteThreat, char)
            end
        end
    end))
    trackConnection(dis.OnClientEvent:Connect(function(char)
        if typeof(char) == "Instance" then
            -- Zeitstempel BEHALTEN (2-s-Gnade nach Swing-Ende), nur das
            -- "laeuft gerade"-Flag loeschen. Wer Disable ohne Enable sieht,
            -- bekommt trotzdem einen Zeitstempel (Swing sicher erkannt).
            pushSwinging[char] = nil
            if char:IsA("Model") then
                if pushTrailAt[char] == nil then
                    pushTrailAt[char] = os.clock()
                end
                if PerfectBlock.finishThreat then
                    pcall(PerfectBlock.finishThreat, char)
                end
            end
        end
    end))
end

-- Block-Animations-IDs (alle Stile + Basis): wer eine davon abspielt, blockt
-- gerade - solche Ziele sind fuer Push UND Slap tabu (auch Swing-Blocker
-- und statische Block-Dummies). Lazy aufgebaut (kein Yield beim Laden),
-- danach nur noch Set-Lookup.
local blockAnimIds = {
    ["12625836165"] = true,
    ["12718481571"] = true,
    ["12734224297"] = true,
    ["12734473121"] = true,
    ["12780329339"] = true,
    ["12873417693"] = true,
    ["12873478721"] = true,
    ["12874294158"] = true,
    ["13306780628"] = true,
    ["13453730858"] = true,
    ["13540567511"] = true,
    ["13569826800"] = true,
    ["13781753423"] = true,
    ["14171424078"] = true,
    ["14330408211"] = true,
    ["15563991622"] = true,
    ["17372034905"] = true,
}
local nextBlockAnimProbeAt = 0

local function normalizeAnimId(value)
    local digits = tostring(value or ""):match("(%d+)")
    return digits
end

local function getBlockAnimIds()
    local now = os.clock()
    if blockAnimIds and now < nextBlockAnimProbeAt then return blockAnimIds end
    -- Keep discovered IDs and merge additional style IDs on a throttled
    -- refresh: the base AnimIds module may exist before style modules replicate.
    nextBlockAnimProbeAt = now + 15
    blockAnimIds = blockAnimIds or {}
    -- Nur die gehaltene Basis-Animation zaehlt. RightBlock/FrontBlock/... sind
    -- im Spiel auch kurze BlockReceive-Reaktionen nach einem Treffer und
    -- wuerden sonst normale, gerade getroffene Spieler faelschlich markieren.
    local function collect(t)
        if type(t) ~= "table" then return end
        for key, id in pairs(t) do
            if type(key) == "string" then
                local k = string.lower(key)
                if (k == "block" or k == "blocking" or k == "blockidle" or k == "blockloop") and id ~= nil then
                    local normalized = normalizeAnimId(id)
                    if normalized then blockAnimIds[normalized] = true end
                end
            end
        end
    end
    pcall(function()
        local LSM = ReplicatedStorage:FindFirstChild("LightsaberModules")
        if not LSM then return end
        local sb = LSM:FindFirstChild("SharedBehavior")
        local anims = sb and sb:FindFirstChild("Animations")
        local animIdsMod = anims and anims:FindFirstChild("AnimIds")
        if animIdsMod then
            local okB, base = pcall(require, animIdsMod)
            if okB then collect(base) end
        end
        local styles = LSM:FindFirstChild("Styles")
        if styles then
            for _, style in ipairs(styles:GetChildren()) do
                if style:IsA("ModuleScript") then
                    pcall(function()
                        local m = require(style)
                        if m then collect(m.Animations) end
                    end)
                end
            end
        end
    end)
    return blockAnimIds
end

local blockFilterReported = "unknown"
local blockFilterReportAt = -10
local function reportBlockFilter()
    local now = os.clock()
    local n = 0
    for _ in pairs(getBlockAnimIds()) do n = n + 1 end
    if n > 0 then
        if blockFilterReported ~= "ready" then
            logEvent("Block detector ready (" .. n .. " held-block animations)", "success")
        end
        blockFilterReported = "ready"
        blockFilterReportAt = now
    else
        if blockFilterReported ~= "missing" or (now - blockFilterReportAt) >= 30 then
            logEvent("Block detector LIMITED: no held-block animation IDs found; Auto Slap may not distinguish blockers", "warning")
        end
        blockFilterReported = "missing"
        blockFilterReportAt = now
    end
end

local function victimBlockingAnim(model)
    local found, checked = false, false
    local ok = pcall(function()
        local ids = getBlockAnimIds()
        if not next(ids) then return end
        local hum = model and model:FindFirstChildOfClass("Humanoid")
        local animator = (hum and hum:FindFirstChildOfClass("Animator"))
            or (model and model:FindFirstChildWhichIsA("Animator", true))
        if not animator then return end
        local okTracks, tracks = pcall(function()
            return animator:GetPlayingAnimationTracks()
        end)
        if not okTracks or type(tracks) ~= "table" then return end
        checked = true
        for _, track in ipairs(tracks) do
            -- Block can be deliberately reduced to SMALL_BUT_NOT_ZERO while the NPC/player
            -- is attacking. WeightCurrent may therefore be ~0.0001; IsPlaying + the
            -- exact held-block animation ID is the reliable local signal.
            if track and track.IsPlaying == true then
                local anim = track.Animation
                local id = normalizeAnimId(anim and anim.AnimationId)
                if id and ids[id] then
                    found = true
                    break
                end
                -- Fallback to exact held-loop names only. Directional BlockReceive
                -- reactions are deliberately not counted as a held block.
                local animName = string.lower(tostring((anim and anim.Name) or "") .. " " .. tostring(track.Name or ""))
                local compactName = animName:gsub("[%s_%-]", "")
                local looped = false
                pcall(function() looped = track.Looped == true end)
                if compactName == "block" or compactName == "blocking"
                    or compactName == "blockidle" or compactName == "blockloop"
                    or (looped and compactName:find("block", 1, true) ~= nil) then
                    found = true
                    break
                end
            end
        end
    end)
    if not ok then checked = false end
    return found, checked
end

-- Verhaltens-Probe nach einem Slap: Manche NPCs/Dummies replizieren ihren
-- Knockdown nur verzoegert oder bewegen ihren Root-Part kaum. Keine Bewegung
-- ist deshalb KEIN sicherer Block-Nachweis. Nach 1,2s ohne klare Verschiebung
-- folgt nur ein kurzer 2s-Recheck; dadurch ist die Anzeige vor dem normalen
-- 4,15s Slap-Cooldown wieder aktuell. Die Animationserkennung bleibt massgeblich.
local slapProbe = {} -- [model] = {t0=clock, p0=Vector3}
local blockSuspect = {} -- [model] = clock (Pause-Ende)

local function probeNoteFire(model)
    pcall(function()
        local hrp = model and model:FindFirstChild("HumanoidRootPart")
        if hrp then
            slapProbe[model] = { t0 = os.clock(), p0 = hrp.Position }
        end
    end)
end

local function stepProbes(now)
    for model, pr in pairs(slapProbe) do
        local hrp = (model and model.Parent) and model:FindFirstChild("HumanoidRootPart")
        local pos = nil
        if hrp then pcall(function() pos = hrp.Position end) end
        if not pos then
            slapProbe[model] = nil
        else
            local dt = now - pr.t0
            if dt >= 0.7 then
                local d = Vector3.new(pos.X - pr.p0.X, 0, pos.Z - pr.p0.Z).Magnitude
                if d >= 4 then
                    blockSuspect[model] = nil -- geflogen = offen
                    slapProbe[model] = nil
                elseif dt >= 1.2 then
                    blockSuspect[model] = now + 2.0 -- short recheck only; not a confirmed blocker
                    slapProbe[model] = nil
                end
            end
        end
    end
    for model, untilT in pairs(blockSuspect) do
        if not model or not model.Parent or now > untilT then
            blockSuspect[model] = nil
        end
    end
end

local function suspectPaused(model, now)
    local u = model and blockSuspect[model]
    return u ~= nil and u > now
end

-- Kandidaten: echte Spieler UND Trainings-Dummies (workspace.Characters,
-- GUID-Namen, keine Player; Fallback: Workspace-Root, falls Dummies mal
-- anderswo liegen). MUSS vor pushFindTarget/stepAutoPush stehen
-- (Lua-Upvalue: sonst nil). Im Haupt-Place gibt es den Ordner ggf. nicht,
-- dann kommen nur Spieler. Spieler-Chars werden nie doppelt genommen, der
-- eigene Char nie. Nur Modelle mit Humanoid + HumanoidRootPart zaehlen.
-- Shared candidate snapshot: Auto Push and Perfect Block used to rebuild
-- Players/GetChildren/GetTagged lists on nearly every Heartbeat. Refresh the
-- roster at a modest interval and let both systems consume the same snapshot.
local pushCandidateSnapshot = {}
local pushCandidateRefreshAt = 0
local pushCandidateRefreshInterval = 0.45
local function pushEachCandidate(fn)
    local now = os.clock()
    if now >= pushCandidateRefreshAt then
        local snapshot, seen = {}, {}
        local myChar = getCharacter()
        local function add(model, label)
            if not model or not model:IsA("Model") or model == myChar or not model.Parent or seen[model] then
                return
            end
            seen[model] = true
            local player = Players:GetPlayerFromCharacter(model)
            if player == LocalPlayer then return end
            if player then
                snapshot[#snapshot + 1] = { model, player.Name }
            else
                local hum = model:FindFirstChildOfClass("Humanoid")
                local hrp = model:FindFirstChild("HumanoidRootPart")
                if hum and hrp then
                    snapshot[#snapshot + 1] = { model, label or "Dummy" }
                end
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                add(player.Character, player.Name)
            end
        end
        local function scan(container)
            if not container then return end
            local ok, children = pcall(function() return container:GetChildren() end)
            if not ok or not children then return end
            for _, child in ipairs(children) do
                if child:IsA("Model") then add(child, "Dummy") end
            end
        end
        pcall(function() scan(workspace:FindFirstChild("Characters")) end)
        pcall(function() scan(workspace) end)
        -- Include nested/renamed training dummies carrying the game's tag.
        pcall(function()
            local collectionService = game:GetService("CollectionService")
            for _, taggedPart in ipairs(collectionService:GetTagged("Character")) do
                local model = taggedPart and taggedPart.Parent
                if model and model:IsA("Model") then add(model, "Dummy") end
            end
        end)
        pushCandidateSnapshot = snapshot
        pushCandidateRefreshAt = now + pushCandidateRefreshInterval
    end

    local myChar = getCharacter()
    for i = 1, #pushCandidateSnapshot do
        local entry = pushCandidateSnapshot[i]
        local model = entry[1]
        if model and model.Parent and model ~= myChar then
            fn(model, entry[2])
        end
    end
end

-- Zielwahl (nutzt gecachte Speed-Werte aus dem Heartbeat-Takt).
-- Liefert zusaetzlich: naechster STATISCHER Dummy in der Box (Training-
-- Fallback, egal ob offen) + Gesamtzahl lebender Kandidaten (Diagnose).
--// Perfect Blocking ---------------------------------------------------------
-- This controller is intentionally isolated in its own function scope. The
-- main CoreGui chunk already has many long-lived locals; keeping the combat
-- subsystem in that chunk can exceed Luau's 200-local-register limit when
-- the Auto Disarm pulse helpers are compiled. Referenced outer helpers remain
-- ordinary upvalues, while controller locals use this child function's slots.
-- Perfect Block is a native-direction pass-through monitor. The game itself
-- owns BlockDirectionCalc, MouseLock focus, directionCache and UpdateBlockDirection.
-- Berksha tracks server confirmations but never competes with the native updater.
;(function()
    local SwingKeyToDirection = {
        RightSwing = 1,
        FrontRightSwing = 2,
        OverheadSwing = 3,
        FrontLeftSwing = 4,
        LeftSwing = 5,
        BackLeftSwing = 6,
        BackRightSwing = 8,
    }
    -- ServerState.IsManualBlock maps ManualBlockDirection through this
    -- reverse table before comparing it with the opponent's SwingDirection.
    -- Auto Disarm uses these server-accepted direction candidates. Preserve
    -- the original ordering because its timed manual-block pulse is separate.
    local ValidBlockDirections = {
        [1] = { 2, 13, 1 },
        [2] = { 2, 4, 3 },
        [3] = { 4, 6, 5 },
        [4] = { 6, 8, 7 },
        [5] = { 8, 10, 9 },
        [6] = { 10, 11 },
        [8] = { 13, 12 },
    }
    local ManualDirectionForSwing = {
        [1] = 1, [2] = 8, [3] = 3, [4] = 6, [5] = 5, [6] = 4, [8] = 2,
    }
    -- Unknown/unmapped swings are intentionally skipped; there is no broad fallback sweep.
    local swingAnimById = {
        ["12625839385"] = 1,
        ["12625841878"] = 3,
        ["12625843823"] = 5,
        ["12625846167"] = 6,
        ["12625848489"] = 2,
        ["12625851115"] = 8,
        ["12625853257"] = 4,
        ["12718483984"] = 5,
        ["12718486016"] = 6,
        ["12718500875"] = 4,
        ["12718501806"] = 3,
        ["12718502938"] = 1,
        ["12718503706"] = 8,
        ["12718504431"] = 2,
        ["12734279804"] = 5,
        ["12734282359"] = 6,
        ["12734283312"] = 4,
        ["12734284724"] = 3,
        ["12734285787"] = 1,
        ["12734286808"] = 8,
        ["12734288411"] = 2,
        ["12734465074"] = 5,
        ["12734466257"] = 6,
        ["12734467243"] = 4,
        ["12734468200"] = 3,
        ["12734468945"] = 1,
        ["12734470075"] = 8,
        ["12734471179"] = 2,
        ["13304774028"] = 1,
        ["13304777249"] = 5,
        ["13304781510"] = 2,
        ["13304786458"] = 6,
        ["13304788013"] = 8,
        ["13306517941"] = 4,
        ["13306520673"] = 3,
        ["13453382299"] = 6,
        ["13453383921"] = 8,
        ["13453385141"] = 4,
        ["13453386109"] = 2,
        ["13453387454"] = 5,
        ["13453390619"] = 3,
        ["13453391958"] = 1,
        ["13540430226"] = 2,
        ["13540431378"] = 4,
        ["13540433400"] = 8,
        ["13540434005"] = 1,
        ["13540923116"] = 6,
        ["13540933153"] = 5,
        ["13564880014"] = 1,
        ["13565725049"] = 2,
        ["13566518265"] = 8,
        ["13568360345"] = 5,
        ["13568907848"] = 6,
        ["13569308951"] = 4,
        ["13569466383"] = 3,
        ["13781621647"] = 5,
        ["13781663786"] = 4,
        ["13781667793"] = 6,
        ["13783202348"] = 1,
        ["13783293417"] = 8,
        ["13783395464"] = 2,
        ["13783497920"] = 3,
        ["14167502905"] = 4,
        ["14167584256"] = 2,
        ["14167585544"] = 8,
        ["14167590501"] = 6,
        ["14167591876"] = 3,
        ["14167592684"] = 5,
        ["14167593691"] = 1,
        ["14329160019"] = 8,
        ["14329161930"] = 4,
        ["14329308611"] = 2,
        ["14329310837"] = 6,
        ["14329312618"] = 3,
        ["14329314419"] = 1,
        ["14355055371"] = 5,
        ["15563342470"] = 5,
        ["15563343338"] = 1,
        ["15563343960"] = 3,
        ["15563344914"] = 2,
        ["15563346027"] = 4,
        ["15563346564"] = 8,
        ["15564066873"] = 6,
        ["17372036678"] = 6,
        ["17372037456"] = 5,
        ["17372038496"] = 4,
        ["17372039079"] = 3,
        ["17372041039"] = 1,
        ["17566657634"] = 2,
        ["17566667400"] = 8,
    }
    local nextSwingMapProbeAt = 0
    local swingMapProbeRunning = false
    local swingMapRetryPending = setmetatable({}, { __mode = "k" })
    local tracked = {}
    local threats = {}
    local nextTrackScan = 0
    local nextPerfectStepAt = 0
    local directionRemote = nil
    local nextDirectionRemoteProbeAt = 0
    local manualDirectionRemote = nil
    local nextManualDirectionProbeAt = 0
    local autoDisarmGuardOwned = false
    local autoDisarmGuardReleaseAt = 0
    local trailAtByModel = {}
    local lastSentDirection = nil -- Auto Disarm only
    local statusText = "Perfect Block: waiting for block input"
    local matchSuspended = false
    local confirmedCount = 0
    local chanceState = { serial = 0 }

    -- Guard side is selected from the game's native cursor projection.
    -- ClientState.get() may be unavailable to an executor; in that case we
    -- reproduce the same MouseLock focus-point and GetDirections calculation.
    --
    -- These maps are exact single-cell server matches from ServerState's
    -- IsPerfectBlock matrix; the Overhead swing (3) is shared by both sides.
    local PerfectGuardBlockDirection = {
        right = { [3] = 5, [4] = 7, [5] = 9, [6] = 11 },
        left  = { [3] = 5, [1] = 1, [2] = 3, [8] = 12 },
        top   = { [3] = 5 },
    }
    local PerfectGuardSwingNames = {
        [1] = "attacker Right", [2] = "attacker FrontRight", [3] = "Overhead",
        [4] = "attacker FrontLeft", [5] = "attacker Left", [6] = "attacker BackLeft",
        [8] = "attacker BackRight",
    }
    local PerfectGuardRuntime = {
        side = nil,
        sideAt = 0,
        sideModel = nil,
        activeRecord = nil,
        override = nil,
        nextSendAt = 0,
        restoreAt = 0,
        lastDiagAt = 0,
        lastCursorDirection = nil,
        lastCursorAt = 0,
    }

    -- Map the game's GetDirections flags with the exact CacheAndSendDirection
    -- priority from SSD-Data. This is intentionally identical to the native client.
    local function encodeCursorFlags(flags)
        if type(flags) ~= "table" then return nil end
        if flags[1] and flags[2] then return 2 end
        if flags[2] and flags[3] then return 4 end
        if flags[3] and flags[4] then return 6 end
        if flags[4] and flags[5] then return 8 end
        if flags[5] and flags[6] then return 10 end
        if flags[8] and flags[1] then return 13 end
        if flags[1] then return 1 end
        if flags[2] then return 3 end
        if flags[3] then return 5 end
        if flags[4] then return 7 end
        if flags[5] then return 9 end
        if flags[6] then return 11 end
        if flags[8] then return 12 end
        return nil
    end

    local nativeBlockDirectionCalc = nil
    local nativeBlockDirectionProbeAt = 0
    local nativeTargetCache = nil
    local nativeTargetCacheAt = -math.huge
    local nativeTargetCacheSource = "unavailable"

    local function ensureNativeBlockDirectionCalc()
        if nativeBlockDirectionCalc and type(nativeBlockDirectionCalc.GetDirections) == "function" then
            return nativeBlockDirectionCalc
        end
        local now = os.clock()
        if now < nativeBlockDirectionProbeAt then return nil end
        nativeBlockDirectionProbeAt = now + 2
        pcall(function()
            local lsm = ReplicatedStorage:FindFirstChild("LightsaberModules")
            local shared = lsm and lsm:FindFirstChild("SharedBehavior")
            local moduleScript = shared and shared:FindFirstChild("BlockDirectionCalc")
            if moduleScript and moduleScript:IsA("ModuleScript") then
                local module = require(moduleScript)
                if type(module) == "table" and type(module.GetDirections) == "function" then
                    nativeBlockDirectionCalc = module
                end
            end
        end)
        return nativeBlockDirectionCalc
    end

    local function getNativeClosestBlockTarget()
        local now = os.clock()
        if now - nativeTargetCacheAt < 0.05 then
            return nativeTargetCache, nativeTargetCacheSource
        end
        nativeTargetCacheAt = now
        local character = getCharacter()
        if not character then
            nativeTargetCache = nil
            nativeTargetCacheSource = "no-local-character"
            return nil, nativeTargetCacheSource
        end

        local module = ensureNativeBlockDirectionCalc()
        if module and type(module.FindClosestCharacter) == "function" then
            local ok, target = pcall(module.FindClosestCharacter, character)
            if ok then
                nativeTargetCache = target
                nativeTargetCacheSource = "native-FindClosestCharacter"
                return target, nativeTargetCacheSource
            end
        end

        -- Fallback mirrors the game's radius=20 and front-cone=90 degrees.
        -- It only runs when the native helper cannot be loaded/called.
        local myRoot = getRoot(character)
        if not myRoot then
            nativeTargetCache = nil
            nativeTargetCacheSource = "fallback-no-root"
            return nil, nativeTargetCacheSource
        end
        local forward = Vector2.new(myRoot.CFrame.LookVector.X, myRoot.CFrame.LookVector.Z)
        if forward.Magnitude < 0.001 then
            nativeTargetCache = nil
            nativeTargetCacheSource = "fallback-no-forward"
            return nil, nativeTargetCacheSource
        end
        forward = forward.Unit
        local best, bestDistance = nil, 20
        local serverState = getSaberModule("ServerState")
        pushEachCandidate(function(model)
            if not model or not model.Parent or model == character then return end
            local root = getRoot(model)
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            if not root or not humanoid or humanoid.Health <= 0 then return end
            -- Mirror the native BlockDirectionCalc -> ServerState.CanHit gate.
            -- This matters in duels: a closer but non-duel opponent must not
            -- steal native target selection from the actual duel target.
            if serverState and type(serverState.CanHit) == "function" then
                local canHitOk, canHit = pcall(serverState.CanHit, character, model)
                if canHitOk and canHit ~= true then return end
            end
            local offset = root.Position - myRoot.Position
            local distance = offset.Magnitude
            if distance < 0.1 or distance >= bestDistance then return end
            local flat = Vector2.new(offset.X, offset.Z)
            if flat.Magnitude < 0.001 then return end
            if forward:Dot(flat.Unit) < 0 then return end
            best, bestDistance = model, distance
        end)
        nativeTargetCache = best
        nativeTargetCacheSource = "fallback-radius20-front90"
        return best, nativeTargetCacheSource
    end

    local function getNativeCursorDirection(model, clientState, cachedDirection)
        local head = model and model:FindFirstChild("Head")
        if not head then return nil, "no-head" end

        -- ClientState.get() is not guaranteed to be initialized in an executor
        -- context. GetDirections only reads state.mouseLock through
        -- MouseLock.GetFocusPoint, so a tiny proxy is sufficient.
        local mouseLocked = false
        if clientState then
            pcall(function() mouseLocked = clientState.mouseLock == true end)
        end
        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
            mouseLocked = true
        end

        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local mouseLockGui = playerGui and playerGui:FindFirstChild("MouseLock")
        local mainGui = mouseLockGui and mouseLockGui:FindFirstChild("Main")
        local cursorGui = mainGui and mainGui:FindFirstChild("Cursor")
        local focusPoint = nil
        local usedCursorGui = false
        if cursorGui and cursorGui:IsA("GuiObject") and cursorGui.Visible then
            mouseLocked = true
            focusPoint = cursorGui.AbsolutePosition + cursorGui.AbsoluteSize / 2
            usedCursorGui = true
        end

        ensureNativeBlockDirectionCalc()
        if nativeBlockDirectionCalc and type(nativeBlockDirectionCalc.GetDirections) == "function" then
            -- GetDirections only reads state.mouseLock; use the live mouse mode,
            -- not a potentially nil/stale ClientState object.
            local calcState = { mouseLock = mouseLocked }
            local ok, flags = pcall(nativeBlockDirectionCalc.GetDirections, head.CFrame, calcState)
            local direction = ok and encodeCursorFlags(flags) or nil
            if direction ~= nil then
                return direction, "native-mouselock-proxy"
            end
        end

        -- Exact fallback for this game's GetAngle + ToDirections:
        -- atan2(screenDelta.Y, -screenDelta.X), with BLOCK_THRESHOLD = 40.25°.
        local camera = workspace.CurrentCamera
        if not camera then return nil, "no-camera" end
        local screenPoint, onScreen = camera:WorldToScreenPoint(head.Position)
        if not onScreen then return nil, "target-offscreen" end

        if not focusPoint then
            if mouseLocked then
                local mouseLocation = UserInputService:GetMouseLocation()
                focusPoint = Vector2.new(mouseLocation.X, mouseLocation.Y)
            else
                local mouseObject = LocalPlayer:GetMouse()
                focusPoint = Vector2.new(mouseObject.X, mouseObject.Y)
            end
        end

        local delta = Vector2.new(screenPoint.X, screenPoint.Y) - focusPoint
        if delta.Magnitude < 0.001 then
            return nil, "cursor-center"
        end

        local angle = math.atan2(delta.Y, -delta.X)
        local threshold = math.rad(40.25)
        local function inSector(centerDegrees)
            local center = math.rad(centerDegrees)
            local difference = math.atan2(math.sin(angle - center), math.cos(angle - center))
            return math.abs(difference) <= threshold
        end

        local flags = {
            [1] = inSector(0),
            [2] = inSector(45),
            [3] = inSector(90),
            [4] = inSector(135),
            [5] = inSector(180),
            [6] = inSector(-135),
            [8] = inSector(-45),
        }
        local direction = encodeCursorFlags(flags)
        if direction ~= nil then
            return direction, usedCursorGui and "screen-projection-mouselock-ui" or "screen-projection-mouse"
        end
        return nil, "no-native-sector"
    end

    -- Auto Disarm uses the exact same target arbitration and cursor-sector
    -- classification as Perfect Block. This runs independently of the
    -- PerfectBlock toggle so Auto Disarm never falls back to all directions.
    local function getAutoDisarmGuardContext(model, swingDirection)
        local context = {
            model = model,
            swingDirection = tonumber(swingDirection),
            side = "none",
            blockDirection = nil,
            cursorDirection = "none",
            cursorSource = "unknown",
        }

        local nativeTarget, targetSource = getNativeClosestBlockTarget()
        context.nativeTarget = nativeTarget and nativeTarget.Name or "none"
        context.nativeTargetSource = targetSource or "unknown"
        if nativeTarget ~= model then
            return nil, "not native cursor target", context
        end

        -- Overhead is shared by the left and right Perfect Block profiles.
        -- It remains eligible even when the reticle is centered or vertical.
        if context.swingDirection == 3 then
            context.side = "top"
            context.blockDirection = PerfectGuardBlockDirection.top[3]
            context.cursorDirection = "shared-up"
            context.cursorSource = "overhead-always"
            return context
        end

        local clientState = getClientState()
        local cachedNativeDirection = nil
        pcall(function()
            cachedNativeDirection = clientState and clientState.directionCache
        end)
        local nativeDirection, cursorSource = getNativeCursorDirection(
            model, clientState, cachedNativeDirection
        )
        context.cursorDirection = nativeDirection or "none"
        context.cursorSource = cursorSource or "unknown"

        local side = nil
        if type(nativeDirection) == "number" then
            -- Keep the exact native CacheAndSendDirection interpretation used
            -- by Perfect Block: screen-right = 6..11; screen-left = 1..4,12,13.
            if nativeDirection >= 6 and nativeDirection <= 11 then
                side = "right"
            elseif nativeDirection == 1 or nativeDirection == 2 or nativeDirection == 3
                or nativeDirection == 4 or nativeDirection == 12 or nativeDirection == 13 then
                side = "left"
            end
        end
        context.side = side or "none"

        if not side then
            return nil, "no left/right cursor sector", context
        end

        local allowedMap = PerfectGuardBlockDirection[side]
        local blockDirection = allowedMap and allowedMap[context.swingDirection] or nil
        if type(blockDirection) ~= "number" then
            return nil, "swing outside selected cursor side", context
        end

        context.blockDirection = blockDirection
        return context
    end

    -- Dedicated Disarm-only log. It has its own buffer and pause/clear state,
    -- so disarm telemetry remains available even when general Swing Diagnostics
    -- is paused or its 800-record buffer is full.
    ENV.BerkshaDisarmLog = (function()
        local api = {}
        local entries = {}
        local listeners = {}
        local sequence = 0
        local listenerSerial = 0
        local enabled = Settings.OverviewDisarmLog ~= false
        local maxRecords = 900
        local stats = {
            requests = 0, confirmed = 0, skipEvents = 0, failed = 0,
            latencyTotalMs = 0, latencySamples = 0, coalescedEvents = 0,
            byStyle = {},
        }
        local targetSerials = setmetatable({}, { __mode = "k" })
        local targetSaberMetaCache = setmetatable({}, { __mode = "k" })
        local nextTargetSerial = 0

        local function getTargetSaberMetadata(model)
            if not model then return "Unknown", "Unknown" end
            local now = os.clock()
            local cached = targetSaberMetaCache[model]
            if cached and now - (cached.at or 0) < 0.50 then
                return cached.saberType, cached.saberStyle
            end

            local saberType, saberStyle = "Unknown", "Unknown"
            pcall(function()
                saberType = tostring(model:GetAttribute("Type") or model:GetAttribute("SaberType") or "Unknown")
            end)
            pcall(function()
                local serverState = getSaberModule("ServerState")
                local value = serverState and type(serverState.Get) == "function"
                    and serverState.Get(model, "CurrentStyle") or nil
                if value == nil or value == "" then
                    value = model:GetAttribute("CurrentStyle")
                end
                if value ~= nil and tostring(value) ~= "" then
                    saberStyle = tostring(value)
                end
            end)
            targetSaberMetaCache[model] = {
                at = now,
                saberType = saberType,
                saberStyle = saberStyle,
            }
            return saberType, saberStyle
        end
        local routineEventWindows = {
            AUTO_DISARM_RECORD_CREATED = 3.0,
            AUTO_DISARM_START_MARKER_SYNCED = 3.0,
            AUTO_DISARM_TIMING_PROFILE_UPDATED = 8.0,
            AUTO_DISARM_TIMING_PREDICTED = 4.0,
            AUTO_DISARM_TIMING_RECOVERED = 3.0,
            AUTO_DISARM_TRAIL_ENDED = 2.0,
            AUTO_DISARM_PREARM_SKIPPED = 3.0,
            AUTO_DISARM_SKIPPED = 3.0,
            AUTO_DISARM_DIRECTION_SKIP = 2.0,
            AUTO_DISARM_GATE_WAIT = 1.0,
            AUTO_DISARM_WAITING_FOR_NATIVE_TARGET = 2.0,
        }
        local routineLastAt = {}
        local routineAggregates = {}

        local function routineTargetKey(model)
            if not model then return "none" end
            if not targetSerials[model] then
                nextTargetSerial += 1
                targetSerials[model] = nextTargetSerial
            end
            return tostring(targetSerials[model])
        end

        local function routineEventKey(eventText, model, details)
            details = details or {}
            local reason = tostring(details.reason or details.result or details.timingMode or "")
            local animationId = tostring(details.animationId or "")
            local direction = tostring(details.swingDirection or "")
            local distance = tonumber(details.distance)
            local broadGate = eventText == "AUTO_DISARM_PREARM_SKIPPED"
                or eventText == "AUTO_DISARM_SKIPPED"
                or eventText == "AUTO_DISARM_DIRECTION_SKIP"
            if broadGate and (reason:find("outside disarm range", 1, true)
                or reason:find("not native cursor target", 1, true)
                or reason:find("no left/right cursor sector", 1, true)
                or reason:find("swing outside selected cursor side", 1, true)) then
                -- Group the same routine gate across off-target dummies; preserve
                -- repeat counts and latest target/distance in the export summary.
                return eventText .. "|gate|" .. reason .. "|" .. direction
            end
            return eventText .. "|target:" .. routineTargetKey(model)
                .. "|anim:" .. animationId .. "|dir:" .. direction .. "|reason:" .. reason
        end

        local function safeValue(value)
            if value == nil then return "nil" end
            local valueType = typeof(value)
            if valueType == "Instance" then
                local ok, name = pcall(function() return value:GetFullName() end)
                return ok and name or tostring(value)
            end
            if valueType == "Vector3" then
                return string.format("%.2f, %.2f, %.2f", value.X, value.Y, value.Z)
            end
            if type(value) == "number" then
                if value ~= value then return "NaN" end
                return string.format("%.4f", value)
            end
            return tostring(value):gsub("\n", " "):gsub("\r", " ")
        end

        function api.Add(eventName, model, details, level)
            if not enabled then return nil end
            local eventText = tostring(eventName or "DISARM_EVENT")
            details = details or {}
            local saberType, saberStyle = getTargetSaberMetadata(model)
            saberType = tostring(details.saberType or saberType or "Unknown")
            saberStyle = tostring(details.saberStyle or saberStyle or "Unknown")
            local styleKey = saberType .. " / " .. saberStyle
            local styleStats = stats.byStyle[styleKey]
            if not styleStats then
                styleStats = { requests = 0, confirmed = 0, skipEvents = 0, failed = 0 }
                stats.byStyle[styleKey] = styleStats
            end

            if eventText == "AUTO_DISARM_REQUEST_SENT" then
                stats.requests += 1
                styleStats.requests += 1
            end
            if eventText == "AUTO_DISARM_SERVER_CONFIRMED" then
                stats.confirmed += 1
                styleStats.confirmed += 1
                local latency = tonumber(details.latencyMs or details.confirmationLatencyMs)
                if latency and latency >= 0 and latency < 10000 then
                    stats.latencyTotalMs += latency
                    stats.latencySamples += 1
                end
            end
            if eventText:find("SKIP", 1, true) or eventText == "AUTO_DISARM_CONFIRMATION_TIMEOUT" then
                stats.skipEvents += 1
                styleStats.skipEvents += 1
            end
            if eventText:find("FAILED", 1, true) or eventText:find("BLOCKED", 1, true) then
                stats.failed += 1
                styleStats.failed += 1
            end

            local window = routineEventWindows[eventText]
            if window then
                local now = os.clock()
                local key = routineEventKey(eventText, model, details)
                local previousAt = routineLastAt[key] or -math.huge
                if now - previousAt < window then
                    stats.coalescedEvents += 1
                    local aggregate = routineAggregates[key]
                    if not aggregate then
                        aggregate = {
                            event = eventText,
                            key = key,
                            firstAt = previousAt,
                            lastAt = now,
                            repeats = 0,
                            target = model and model.Name or "none",
                            reason = tostring(details and (details.reason or details.result) or ""),
                            animationId = tostring(details and details.animationId or ""),
                            lastDistance = details and details.distance or "unknown",
                        }
                        routineAggregates[key] = aggregate
                    end
                    aggregate.repeats += 1
                    aggregate.lastAt = now
                    aggregate.target = model and model.Name or aggregate.target
                    aggregate.lastDistance = details and details.distance or aggregate.lastDistance
                    aggregate.lastDirection = details and details.swingDirection or aggregate.lastDirection
                    return nil
                end
                routineLastAt[key] = now
            end

            sequence += 1
            local targetName = "none"
            local targetPlayer = "NPC/Dummy"
            if model then
                pcall(function() targetName = model.Name end)
                local player = Players:GetPlayerFromCharacter(model)
                if player then targetPlayer = player.Name .. " / " .. player.DisplayName end
            end
            local record = {
                seq = sequence,
                elapsed = os.clock(),
                wall = os.date("%H:%M:%S"),
                event = eventText,
                level = tostring(level or "info"),
                target = targetName,
                targetPlayer = targetPlayer,
                place = tostring(game.PlaceId),
                pingMs = "unknown",
                details = {},
            }
            pcall(function() record.pingMs = string.format("%.1f", LocalPlayer:GetNetworkPing() * 1000) end)
            record.details.saberType = saberType
            record.details.saberStyle = saberStyle
            for key, value in pairs(details or {}) do
                record.details[tostring(key)] = safeValue(value)
            end

            -- Capture only data not already included by the caller. In
            -- particular, do not repeat the expensive native target arbitration
            -- for every Auto Disarm event when its gate details are already known.
            pcall(function()
                local character = LocalPlayer and LocalPlayer.Character
                local localRoot = character and getRoot(character)
                local targetRoot = model and getRoot(model)
                if localRoot then
                    if record.details.localPosition == nil then
                        record.details.localPosition = safeValue(localRoot.Position)
                    end
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        local moveDirection = humanoid.MoveDirection
                        local velocity = localRoot.AssemblyLinearVelocity
                        record.details.localMoving = record.details.localMoving
                            or safeValue(moveDirection.Magnitude >= 0.08 or Vector3.new(velocity.X, 0, velocity.Z).Magnitude >= 2.5)
                        record.details.localMoveDirection = record.details.localMoveDirection or safeValue(moveDirection)
                        record.details.localHorizontalSpeed = record.details.localHorizontalSpeed
                            or safeValue(Vector3.new(velocity.X, 0, velocity.Z).Magnitude)
                    end
                end
                if targetRoot and record.details.targetPosition == nil then
                    record.details.targetPosition = safeValue(targetRoot.Position)
                end
                if localRoot and targetRoot then
                    record.details.distance = record.details.distance
                        or string.format("%.2f", (targetRoot.Position - localRoot.Position).Magnitude)
                    if record.details.targetLocalOffset == nil then
                        record.details.targetLocalOffset = safeValue(localRoot.CFrame:PointToObjectSpace(targetRoot.Position))
                    end
                end
                local state = nil
                if record.details.localBlocking == nil or record.details.localManualBlocking == nil
                    or record.details.localDirectionCache == nil then
                    state = getClientState()
                end
                if state then
                    record.details.localBlocking = record.details.localBlocking or safeValue(state.blocking)
                    record.details.localManualBlocking = record.details.localManualBlocking or safeValue(state.mblocking)
                    record.details.localDirectionCache = record.details.localDirectionCache or safeValue(state.directionCache)
                end
                if model and record.details.targetDisarmed == nil then
                    record.details.targetDisarmed = safeValue(model:GetAttribute("Disarmed"))
                end
                if model and record.details.targetBlocking == nil then
                    local serverState = getSaberModule("ServerState")
                    local targetBlocking = nil
                    if serverState and type(serverState.Get) == "function" then
                        pcall(function() targetBlocking = serverState.Get(model, "Blocking") end)
                    end
                    if targetBlocking ~= nil then
                        record.details.targetBlocking = safeValue(targetBlocking)
                    end
                end
                if record.details.nativeClosestTarget == nil or record.details.nativeTargetSource == nil then
                    local nativeTarget, nativeSource = getNativeClosestBlockTarget()
                    record.details.nativeClosestTarget = record.details.nativeClosestTarget
                        or (nativeTarget and nativeTarget.Name or "none")
                    record.details.nativeTargetSource = record.details.nativeTargetSource or safeValue(nativeSource)
                end
            end)
            table.insert(entries, record)
            while #entries > maxRecords do table.remove(entries, 1) end
            for _, callback in pairs(listeners) do
                pcall(callback, record)
            end
            return record
        end

        function api.IsEnabled() return enabled end
        function api.SetEnabled(value)
            enabled = value == true
            Settings.OverviewDisarmLog = enabled
            if SettingsRuntime and type(SettingsRuntime.scheduleSave) == "function" then
                SettingsRuntime.scheduleSave()
            end
        end
        function api.GetRecords() return entries end
        function api.GetCount() return #entries end
        function api.GetMaxRecords() return maxRecords end
        function api.GetStats()
            local copy = table.clone(stats)
            copy.byStyle = {}
            for key, value in pairs(stats.byStyle or {}) do
                copy.byStyle[key] = table.clone(value)
            end
            return copy
        end
        function api.Clear()
            table.clear(entries)
            table.clear(routineLastAt)
            table.clear(routineAggregates)
            stats.requests = 0
            stats.confirmed = 0
            stats.skipEvents = 0
            stats.failed = 0
            stats.latencyTotalMs = 0
            stats.latencySamples = 0
            stats.coalescedEvents = 0
            table.clear(stats.byStyle)
            table.clear(targetSaberMetaCache)
        end

        function api.Subscribe(callback)
            listenerSerial += 1
            local id = listenerSerial
            listeners[id] = callback
            local connection = { Connected = true }
            function connection:Disconnect()
                if not self.Connected then return end
                self.Connected = false
                listeners[id] = nil
            end
            return connection
        end

        function api.FormatRecord(record)
            if not record then return "" end
            local keys, parts = {}, {}
            for key in pairs(record.details or {}) do table.insert(keys, key) end
            table.sort(keys)
            for _, key in ipairs(keys) do
                table.insert(parts, key .. "=" .. tostring(record.details[key]))
            end
            return string.format("#%04d [%s +%.3fs] %s | target=%s (%s) | ping=%sms\n%s",
                record.seq or 0, tostring(record.wall or "--:--:--"), tonumber(record.elapsed) or 0,
                tostring(record.event or "EVENT"), tostring(record.target or "none"),
                tostring(record.targetPlayer or "unknown"), tostring(record.pingMs or "?"),
                table.concat(parts, " | "))
        end

        function api.ExportText()
            local lines = {
                "BERKSHA DISARM LOG",
                "Place=" .. tostring(game.PlaceId) .. " | Player=" .. tostring(LocalPlayer.Name),
                "Records=" .. tostring(#entries) .. "/" .. tostring(maxRecords),
                "Stats=requests:" .. tostring(stats.requests) .. ", confirmed:" .. tostring(stats.confirmed)
                    .. ", skips:" .. tostring(stats.skipEvents) .. ", failures:" .. tostring(stats.failed)
                    .. ", coalescedRoutine:" .. tostring(stats.coalescedEvents)
                    .. ", avgConfirmMs:" .. (stats.latencySamples > 0 and string.format("%.1f", stats.latencyTotalMs / stats.latencySamples) or "n/a"),
                "------------------------------------------------------------",
            }
            for styleKey, styleStats in pairs(stats.byStyle or {}) do
                table.insert(lines, "Saber=" .. tostring(styleKey)
                    .. " | requests=" .. tostring(styleStats.requests or 0)
                    .. " | confirmed=" .. tostring(styleStats.confirmed or 0)
                    .. " | skips=" .. tostring(styleStats.skipEvents or 0)
                    .. " | failures=" .. tostring(styleStats.failed or 0))
            end
            for _, record in ipairs(entries) do
                table.insert(lines, api.FormatRecord(record))
                table.insert(lines, "------------------------------------------------------------")
            end
            if next(routineAggregates) then
                table.insert(lines, "COALESCED ROUTINE EVENTS (repetitive telemetry retained as counts)")
                local aggregates = {}
                for _, item in pairs(routineAggregates) do table.insert(aggregates, item) end
                table.sort(aggregates, function(a, b) return (a.lastAt or 0) > (b.lastAt or 0) end)
                for index, item in ipairs(aggregates) do
                    if index > 120 then break end
                    table.insert(lines, string.format("%s | target=%s | repeats=%d | reason=%s | animationId=%s | lastDistance=%s | lastDirection=%s",
                        tostring(item.event), tostring(item.target), tonumber(item.repeats) or 0,
                        tostring(item.reason), tostring(item.animationId), tostring(item.lastDistance), tostring(item.lastDirection)))
                end
            end
            return table.concat(lines, "\n")
        end
        return api
    end)()

    -- Session-wide swing recorder. Kept in a nested function scope so this
    -- diagnostics subsystem does not consume the already-tight main-chunk
    -- local-register budget. Records are bounded in memory and exportable.
    local SwingDiagnostics = (function()
        local api = {}
        local entries = {}
        local listeners = {}
        local listenerSerial = 0
        local sequence = 0
        local enabled = Settings.OverviewSwingDiagnostics ~= false
        local maxRecords = 800
        local seenTracks = setmetatable({}, { __mode = "k" })
        local latestTarget = nil
        local latestSwingId = nil
        local latestSwingAt = 0
        local lastHealth = nil
        local healthCharacter = nil

        local function vecText(value)
            if typeof(value) ~= "Vector3" then return tostring(value or "-") end
            return string.format("%.2f, %.2f, %.2f", value.X, value.Y, value.Z)
        end

        local function safeText(value)
            if value == nil then return "nil" end
            local valueType = typeof(value)
            if valueType == "Vector3" then return vecText(value) end
            if valueType == "CFrame" then return vecText(value.Position) end
            if valueType == "Instance" then
                local ok, result = pcall(function() return value:GetFullName() end)
                return ok and result or tostring(value)
            end
            if valueType == "EnumItem" then return tostring(value) end
            if type(value) == "number" then
                if value ~= value then return "NaN" end
                return string.format("%.4f", value)
            end
            return tostring(value)
        end

        local function getSnapshot(model)
            local snap = {}
            local now = os.clock()
            snap.elapsed = string.format("%.3fs", now)
            pcall(function() snap.wall = os.date("%H:%M:%S") end)
            snap.place = tostring(game.PlaceId)
            snap.windowFocused = tostring(windowFocused)
            snap.matchActive = "unknown"
            pcall(function()
                snap.matchActive = tostring(ENV.BerkshaIsMatchActive and ENV.BerkshaIsMatchActive() == true)
            end)
            snap.perfectBlock = tostring(Settings.PerfectBlock == true)
            snap.autoDisarm = tostring(Settings.AutoDisarm == true)
            snap.autoSwingblock = tostring(Settings.AutoSwingblock == true)
            snap.pingMs = "unknown"
            pcall(function() snap.pingMs = string.format("%.1f", LocalPlayer:GetNetworkPing() * 1000) end)

            local myCharacter = getCharacter()
            local myRoot = myCharacter and getRoot(myCharacter)
            local targetRoot = model and getRoot(model)
            snap.localCharacter = myCharacter and myCharacter.Name or "nil"
            snap.localRoot = myRoot and vecText(myRoot.Position) or "nil"
            snap.localLook = myRoot and vecText(myRoot.CFrame.LookVector) or "nil"
            if model then
                snap.target = model.Name
                snap.targetRoot = targetRoot and vecText(targetRoot.Position) or "nil"
                snap.targetLook = targetRoot and vecText(targetRoot.CFrame.LookVector) or "nil"
                if myRoot and targetRoot then
                    snap.distance = string.format("%.2f", (targetRoot.Position - myRoot.Position).Magnitude)
                    snap.targetLocal = vecText(myRoot.CFrame:PointToObjectSpace(targetRoot.Position))
                end
                local player = Players:GetPlayerFromCharacter(model)
                if player then
                    snap.targetPlayer = player.Name
                    snap.targetDisplay = player.DisplayName
                    snap.targetUserId = tostring(player.UserId)
                else
                    snap.targetPlayer = "NPC/Dummy"
                end
                pcall(function() snap.targetDisarmed = tostring(model:GetAttribute("Disarmed")) end)
                local targetHumanoid = model:FindFirstChildOfClass("Humanoid")
                if targetHumanoid then
                    snap.targetHealth = string.format("%.1f/%.1f", targetHumanoid.Health, targetHumanoid.MaxHealth)
                end
                local head = model:FindFirstChild("Head")
                local camera = workspace.CurrentCamera
                if head and camera then
                    local point, onScreen = camera:WorldToViewportPoint(head.Position)
                    snap.targetScreen = string.format("%.1f,%.1f,z=%.2f,onScreen=%s", point.X, point.Y, point.Z, tostring(onScreen))
                    snap.viewport = vecText(Vector3.new(camera.ViewportSize.X, camera.ViewportSize.Y, 0))
                end
            else
                snap.target = latestTarget and latestTarget.Name or "none"
            end

            local state
            pcall(function() state = getClientState() end)
            if state then
                pcall(function() snap.directionCache = safeText(state.directionCache) end)
                pcall(function() snap.blocking = safeText(state.blocking) end)
                pcall(function() snap.mblocking = safeText(state.mblocking) end)
                pcall(function() snap.secondaryDown = safeText(state.secondaryDown) end)
                pcall(function() snap.attacking = safeText(state.attacking) end)
                pcall(function() snap.swinging = safeText(state.swinging) end)
                pcall(function() snap.canHalfSwing = safeText(state.canHalfSwing) end)
                pcall(function() snap.bouncing = safeText(state.bouncing) end)
                pcall(function() snap.mouseLock = safeText(state.mouseLock) end)
            else
                snap.clientState = "unavailable"
            end
            snap.serverSwinging = tostring(Mirror.Swinging)
            snap.serverAttacking = tostring(Mirror.Attacking)
            snap.serverBlocking = tostring(Mirror.Blocking)
            snap.mouse = "unknown"
            pcall(function()
                local mouse = UserInputService:GetMouseLocation()
                snap.mouse = vecText(Vector3.new(mouse.X, mouse.Y, 0))
            end)
            snap.localHealth = "unknown"
            local localHumanoid = myCharacter and myCharacter:FindFirstChildOfClass("Humanoid")
            if localHumanoid then
                snap.localHealth = string.format("%.1f/%.1f", localHumanoid.Health, localHumanoid.MaxHealth)
            end
            return snap
        end

        function api.Add(eventName, model, details, level)
            local eventText = tostring(eventName or "EVENT")
            local isDisarmEvent = eventText:sub(1, 12) == "AUTO_DISARM_"
                or eventText:sub(1, 7) == "DISARM_"
            if isDisarmEvent then
                local disarmLog = ENV.BerkshaDisarmLog
                if disarmLog then disarmLog.Add(eventText, model, details, level) end
                -- The dedicated Disarm Log already contains the full disarm
                -- timeline. Avoid building a second, much heavier Swing snapshot.
                if Settings.OverviewDisarmLog ~= false then return nil end
            end
            if not enabled then return nil end
            sequence += 1
            if model then latestTarget = model end
            local record = {
                seq = sequence,
                event = tostring(eventName or "EVENT"),
                level = tostring(level or "info"),
                snapshot = getSnapshot(model or latestTarget),
                details = {},
            }
            for key, value in pairs(details or {}) do
                record.details[tostring(key)] = safeText(value)
            end
            table.insert(entries, record)
            while #entries > maxRecords do table.remove(entries, 1) end
            for _, callback in pairs(listeners) do
                pcall(callback, record)
            end
            return record
        end

        function api.AttachTrack(model, track)
            if not track or seenTracks[track] then return false end
            seenTracks[track] = true
            pcall(function()
                local keyframeConnection = track.KeyframeReached:Connect(function(keyframeName)
                    local playbackSpeed = "unknown"
                    pcall(function() playbackSpeed = track:GetSpeed() end)
                    if keyframeName == "Start" and type(PerfectBlock.noteSwingStart) == "function" then
                        pcall(PerfectBlock.noteSwingStart, model, track, os.clock())
                    end
                    api.Add("ANIMATION_KEYFRAME", model, {
                        keyframe = keyframeName,
                        timePosition = track.TimePosition,
                        trackLength = track.Length,
                        playbackSpeed = playbackSpeed,
                    })
                end)
                trackConnection(keyframeConnection)
            end)
            pcall(function()
                local stoppedConnection = track.Stopped:Connect(function()
                    local playbackSpeed = "unknown"
                    pcall(function() playbackSpeed = track:GetSpeed() end)
                    if type(PerfectBlock.noteSwingStopped) == "function" then
                        pcall(PerfectBlock.noteSwingStopped, model, track, os.clock())
                    end
                    api.Add("SWING_TRACK_STOPPED", model, {
                        animationId = track.Animation and track.Animation.AnimationId or "unknown",
                        timePosition = track.TimePosition,
                        trackLength = track.Length,
                        playbackSpeed = playbackSpeed,
                    })
                end)
                trackConnection(stoppedConnection)
            end)
            return true
        end

        function api.IsEnabled() return enabled end
        function api.SetEnabled(value)
            enabled = value == true
            Settings.OverviewSwingDiagnostics = enabled
            if SettingsRuntime and type(SettingsRuntime.scheduleSave) == "function" then
                SettingsRuntime.scheduleSave()
            end
        end
        function api.GetRecords() return entries end
        function api.GetCount() return #entries end
        function api.GetMaxRecords() return maxRecords end
        -- Overview's Swing Diagnostics counter reads this method. Keep the
        -- summary derived from the bounded session buffer so the UI never
        -- depends on a separate mutable counter that could drift on Clear.
        function api.GetStats()
            local result = { requests = 0, confirmed = 0, skipEvents = 0 }
            for _, record in ipairs(entries) do
                local eventName = string.upper(tostring(record.event or ""))
                if eventName == "AUTO_DISARM_REQUEST_SENT"
                    or eventName == "AUTO_DISARM_PULSE_STARTED"
                    or eventName == "PERFECT_BLOCK_DIRECTION_SENT" then
                    result.requests += 1
                end
                if string.find(eventName, "CONFIRMED", 1, true) then
                    result.confirmed += 1
                end
                if string.find(eventName, "SKIP", 1, true) then
                    result.skipEvents += 1
                end
            end
            return result
        end
        function api.Clear() table.clear(entries) end

        function api.Subscribe(callback)
            listenerSerial += 1
            local id = listenerSerial
            listeners[id] = callback
            local connection = { Connected = true }
            function connection:Disconnect()
                if not self.Connected then return end
                self.Connected = false
                listeners[id] = nil
            end
            return connection
        end

        function api.FormatRecord(record)
            if not record then return "" end
            local snapParts = {}
            local snapshotKeys = {}
            for key in pairs(record.snapshot or {}) do table.insert(snapshotKeys, key) end
            table.sort(snapshotKeys)
            for _, key in ipairs(snapshotKeys) do
                table.insert(snapParts, key .. "=" .. tostring(record.snapshot[key]))
            end
            local detailParts = {}
            local detailKeys = {}
            for key in pairs(record.details or {}) do table.insert(detailKeys, key) end
            table.sort(detailKeys)
            for _, key in ipairs(detailKeys) do
                table.insert(detailParts, key .. "=" .. tostring(record.details[key]))
            end
            local wall = record.snapshot and record.snapshot.wall or "--:--:--"
            local target = record.snapshot and record.snapshot.target or "none"
            return string.format("#%04d [%s +%s] %s | target=%s\nDETAILS: %s\nSTATE: %s",
                record.seq or 0, wall, record.snapshot and record.snapshot.elapsed or "?",
                tostring(record.event), tostring(target), table.concat(detailParts, " | "), table.concat(snapParts, " | "))
        end

        function api.ExportText()
            local lines = {
                "BERKSHA SWING DIAGNOSTICS",
                "Place=" .. tostring(game.PlaceId) .. " | Player=" .. tostring(LocalPlayer.Name),
                "Records=" .. tostring(#entries) .. "/" .. tostring(maxRecords),
                "------------------------------------------------------------",
            }
            for _, record in ipairs(entries) do
                table.insert(lines, api.FormatRecord(record))
                table.insert(lines, "------------------------------------------------------------")
            end
            return table.concat(lines, "\n")
        end

        local function attachHealth(character)
            if not character or character == healthCharacter then return end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if not humanoid then
                humanoid = character:WaitForChild("Humanoid", 5)
            end
            if not humanoid or not humanoid:IsA("Humanoid") then return end
            healthCharacter = character
            lastHealth = humanoid.Health
            local healthConnection = humanoid.HealthChanged:Connect(function(newHealth)
                local oldHealth = lastHealth
                lastHealth = newHealth
                if oldHealth and newHealth < oldHealth then
                    local age = os.clock() - (latestSwingAt or 0)
                    local correlated = latestSwingId ~= nil and age <= 1.25
                    api.Add(correlated and "PLAYER_DAMAGED_AFTER_SWING" or "PLAYER_DAMAGED_UNCORRELATED", latestTarget, {
                        oldHealth = oldHealth,
                        newHealth = newHealth,
                        damage = oldHealth - newHealth,
                        correlatedSwing = correlated and latestSwingId or "none",
                        correlationAgeMs = correlated and (age * 1000) or "stale/no swing",
                        latestAttacker = latestTarget and latestTarget.Name or "unknown",
                    }, "danger")
                elseif oldHealth and newHealth > oldHealth then
                    api.Add("PLAYER_HEALED", nil, { oldHealth = oldHealth, newHealth = newHealth, healing = newHealth - oldHealth })
                end
            end)
            trackConnection(healthConnection)
        end

        function api.SetLatestSwing(model, swingId)
            latestTarget = model or latestTarget
            latestSwingId = swingId or latestSwingId
            latestSwingAt = os.clock()
        end
        function api.GetLatestTarget()
            return latestTarget, latestSwingId
        end

        if LocalPlayer.Character then task.defer(attachHealth, LocalPlayer.Character) end
        trackConnection(LocalPlayer.CharacterAdded:Connect(function(character)
            task.defer(attachHealth, character)
        end))

        return api
    end)()
    ENV.BerkshaSwingDiagnostics = SwingDiagnostics

    -- Auto Disarm is driven by the attack animation's native "Start" keyframe,
    -- not by waiting for EnableTrail (which is broadcast only after the server
    -- starts the hitbox). The server's ManualBlockDisarm flag lasts 0.1 s and
    -- its cooldown lasts 1 s, so precise one-shot scheduling matters.
    local ensureAutoDisarmGuard
    local processAutoDisarmQueue
    local autoDisarmLockedDirection = nil
    local autoDisarmDirectionLockUntil = 0
    local autoDisarmDirectionNextSendAt = 0
    local autoDisarmAttemptCount = 0
    local autoDisarmConfirmedCount = 0
    local autoDisarmStatusText = "idle"
    local confirmAutoDisarm
    -- The server's ManualBlock.UpdateDirection opens a 100ms disarm pulse.
    -- A direction reset to -1 before its 100ms cooldown callback prevents the
    -- one-second ManualBlockCoolDown from starting. Re-arm only after that
    -- callback has observed -1; RemoteEvents are sent in reliable order.
    local disarmPulse = {
        active = false,
        phase = "idle",
        model = nil,
        record = nil,
        blockDirection = nil,
        manualDirection = nil,
        releaseAt = 0,
        lastManualSentAt = 0,
        nextAt = 0,
        endAt = 0,
        pulseCount = 0,
        cancelCooldown = true,
        nativeManualBlockSuspended = false,
        generation = 0,
    }
    -- Stage the exact side-matched BlockDirection before opening ManualBlockDisarm.
    -- The native Block updater writes its own cursor direction every 100ms; this
    -- short lead-in removes the same-frame UpdateBlockDirection/UpdateManualBlock
    -- race observed in diagnostics without changing the user's cursor cache.
    local disarmDirectionPrelock = {
        model = nil,
        record = nil,
        blockDirection = nil,
        side = nil,
        startedAt = 0,
        lastSentAt = 0,
        nextSendAt = 0,
        refreshCount = 0,
        failureLogged = false,
    }
    local lastDisarmGuardContextByModel = setmetatable({}, { __mode = "k" })

    local function setDisarmStatus(message)
        autoDisarmStatusText = tostring(message or "")
        local label = UIRefs and UIRefs.autoDisarmStatus
        if label and label.Parent then
            label.Text = "Auto Disarm: " .. (autoDisarmStatusText ~= "" and autoDisarmStatusText or "idle")
        end
    end

    local function getAutoDisarmOneWayLatency()
        local roundTrip = 0.08
        pcall(function()
            roundTrip = LocalPlayer:GetNetworkPing()
        end)
        if type(roundTrip) ~= "number" or roundTrip <= 0 then roundTrip = 0.08 end
        -- Keep transport latency independent from the much larger animation-to-
        -- EnableTrail delay. The latter is learned per target/animation below.
        return math.clamp(roundTrip * 0.5, 0.008, 0.14)
    end

    -- Some NPC/AI swing tracks do not expose a readable Start keyframe. The
    -- diagnostics show a stable AnimationPlayed -> EnableTrail offset for a
    -- repeated target/animation. Learn that offset and schedule the next manual
    -- block pulse before the server starts its swing hitbox.
    local autoDisarmTimingProfiles = setmetatable({}, { __mode = "k" })

    local function getAutoDisarmTimingProfile(model, animationId, direction, create)
        if not model then return nil end
        local bucket = autoDisarmTimingProfiles[model]
        if not bucket and create then
            bucket = {}
            autoDisarmTimingProfiles[model] = bucket
        end
        if not bucket then return nil end
        local key = tostring(animationId or ("direction-" .. tostring(direction or "unknown")))
        local profile = bucket[key]
        if not profile and create then
            profile = {
                animationToEnableTrail = nil,
                animationSamples = 0,
                keyframeToEnableTrail = nil,
                keyframeSamples = 0,
            }
            bucket[key] = profile
        end
        return profile
    end

    local function updateAutoDisarmTimingProfile(model, record, now)
        if not model or not record or record.enableTrailSampled then return false end
        record.enableTrailSampled = true
        local initialTimePosition = tonumber(record.initialTimePosition) or 0
        if initialTimePosition > 0.14 then
            SwingDiagnostics.Add("AUTO_DISARM_TIMING_SAMPLE_REJECTED", model, {
                swingDirection = record.direction,
                animationId = record.animationId or "unknown",
                initialTimePosition = initialTimePosition,
                reason = "track was first observed after its opening window",
            })
            return false
        end

        local profile = getAutoDisarmTimingProfile(model, record.animationId, record.direction, true)
        if not profile then return false end
        local mode, observed = nil, nil
        local markerAt = tonumber(record.animationStartMarkerAt or record.predictedAnimationStartAt)
        if markerAt then
            observed = now - markerAt
            if observed >= -0.20 and observed <= 0.30 then
                mode = "keyframe"
            end
        end
        if not mode then
            observed = now - (tonumber(record.createdAt) or now)
            if observed >= 0.08 and observed <= 0.80 then
                mode = "animation"
            end
        end
        if not mode then
            SwingDiagnostics.Add("AUTO_DISARM_TIMING_SAMPLE_REJECTED", model, {
                swingDirection = record.direction,
                animationId = record.animationId or "unknown",
                observedOffsetMs = observed and (observed * 1000) or "unknown",
                reason = "EnableTrail offset outside safe calibration range",
            })
            return false
        end

        local valueField = mode == "keyframe" and "keyframeToEnableTrail" or "animationToEnableTrail"
        local countField = mode == "keyframe" and "keyframeSamples" or "animationSamples"
        local previous = profile[valueField]
        if previous and math.abs(observed - previous) > 0.18 then
            SwingDiagnostics.Add("AUTO_DISARM_TIMING_SAMPLE_REJECTED", model, {
                swingDirection = record.direction,
                animationId = record.animationId or "unknown",
                timingMode = mode,
                observedOffsetMs = observed * 1000,
                previousOffsetMs = previous * 1000,
                reason = "outlier did not match the learned timing profile",
            })
            return false
        end
        profile[valueField] = previous and (previous * 0.70 + observed * 0.30) or observed
        profile[countField] = (profile[countField] or 0) + 1
        SwingDiagnostics.Add("AUTO_DISARM_TIMING_PROFILE_UPDATED", model, {
            swingDirection = record.direction,
            animationId = record.animationId or "unknown",
            timingMode = mode,
            observedOffsetMs = observed * 1000,
            averageOffsetMs = profile[valueField] * 1000,
            sampleCount = profile[countField],
            source = "AnimationPlayed -> EnableTrail",
        }, "success")
        return true
    end

    local function getAutoDisarmPulseTimings()
        local oneWay = getAutoDisarmOneWayLatency()
        -- Server ManualBlock.UpdateDirection schedules its cooldown check at
        -- 100ms after the first packet is received. The reset packet also needs
        -- one-way transport time. Target a 90ms server-side direction hold,
        -- leaving a 10ms safety reserve before InitializeCooldown can run.
        -- With the observed ~10ms one-way latency this yields ~80ms client hold
        -- instead of the old hard-capped 70ms window.
        local releaseDelay = math.clamp(0.090 - oneWay, 0, 0.082)
        local estimatedServerHold = releaseDelay + oneWay
        local cooldownSafetyMs = (0.100 - estimatedServerHold) * 1000

        -- A repeat is safe only when the reset should reach the server before
        -- its 100ms callback. Otherwise that callback can start a 1s cooldown;
        -- do not spam doomed follow-up pulses during the same swing.
        local interval = cooldownSafetyMs >= 5 and 0.125 or 1.15
        return releaseDelay, interval, cooldownSafetyMs
    end

    local function readSwingStartTiming(track, now)
        if not track then return nil, nil, false end
        local keyframeTime, timePosition, speed
        local ok = pcall(function()
            -- AnimationPlayed fires before IsPlaying reliably flips to true on
            -- some clients. GetTimeOfKeyframe is still readable at TimePosition=0.
            keyframeTime = track:GetTimeOfKeyframe("Start")
            timePosition = track.TimePosition
            speed = track:GetSpeed()
        end)
        if not ok or type(keyframeTime) ~= "number" or type(timePosition) ~= "number"
            or keyframeTime < 0 then
            return nil, nil, false
        end
        if type(speed) ~= "number" or speed <= 0.01 then speed = 1 end
        local remainingAnimation = keyframeTime - timePosition
        local remainingSeconds = math.max(remainingAnimation / speed, 0)
        return now + remainingSeconds, remainingSeconds, true
    end

    local function collectSwingIds(t, map)
        if type(t) ~= "table" then return end
        for key, value in pairs(t) do
            local direction = type(key) == "string" and SwingKeyToDirection[key] or nil
            if direction then
                local id = normalizeAnimId(value)
                if id then map[id] = direction end
            end
        end
    end

    local function getSwingAnimMap()
        local now = os.clock()
        local map = swingAnimById or {}
        if now >= nextSwingMapProbeAt and not swingMapProbeRunning then
            -- Loading every style ModuleScript can briefly stall the animation
            -- callback. Merge late style IDs in a worker instead of doing that
            -- work on the combat/Heartbeat path.
            nextSwingMapProbeAt = now + 60
            swingMapProbeRunning = true
            task.spawn(function()
                pcall(function()
                    local lsm = ReplicatedStorage:FindFirstChild("LightsaberModules")
                    local shared = lsm and lsm:FindFirstChild("SharedBehavior")
                    local animations = shared and shared:FindFirstChild("Animations")
                    local animIds = animations and animations:FindFirstChild("AnimIds")
                    if animIds then
                        local okBase, base = pcall(require, animIds)
                        if okBase then collectSwingIds(base, map) end
                    end
                    local styles = lsm and lsm:FindFirstChild("Styles")
                    if styles then
                        for _, style in ipairs(styles:GetChildren()) do
                            if style:IsA("ModuleScript") then
                                pcall(function()
                                    local data = require(style)
                                    if data then collectSwingIds(data.Animations, map) end
                                end)
                            end
                        end
                    end
                end)
                swingAnimById = map
                swingMapProbeRunning = false
            end)
        end
        return map
    end

    local function setStatus(text)
        text = tostring(text or "")
        if statusText == text then return end
        statusText = text
        if UIRefs.perfectBlockStatus and UIRefs.perfectBlockStatus.Parent then
            UIRefs.perfectBlockStatus.Text = statusText
        end
    end

    -- Broad distance/liveness prefilter for Auto Disarm. Final eligibility is
    -- stricter: getAutoDisarmGuardContext must also confirm the native closest
    -- block target and the matching Perfect Block cursor-side swing family.
    local function relevantDisarmTarget(model, cachedMyRoot)
        local myCharacter = getCharacter()
        if not model or not model.Parent or model == myCharacter then return false, math.huge end
        local myRoot = cachedMyRoot or (myCharacter and getRoot(myCharacter))
        local targetRoot = getRoot(model)
        if not myRoot or not targetRoot then return false, math.huge end
        local distance = (targetRoot.Position - myRoot.Position).Magnitude
        return distance >= 0.1 and distance <= 20.5, distance
    end

    local function setSwingThreat(model, track, forceNew)
        local featuresActive = Settings.PerfectBlock == true or Settings.AutoDisarm == true
        local diagnosticOnly = not featuresActive and SwingDiagnostics.IsEnabled()
        if (not featuresActive and not diagnosticOnly)
            or not model or not model.Parent or model == getCharacter() then return end
        local freshTrack = false
        local anim = track and track.Animation
        local playbackSpeed = "unknown"
        pcall(function() playbackSpeed = track:GetSpeed() end)
        local id = normalizeAnimId(anim and anim.AnimationId)
        local direction = id and getSwingAnimMap()[id] or nil
        if not direction then
            local rawName = string.lower(tostring((anim and anim.Name) or "") .. " " .. tostring(track and track.Name or ""))
            local compactName = rawName:gsub("[%s_%-]", "")
            for key, value in pairs(SwingKeyToDirection) do
                local compactKey = string.lower(key):gsub("[%s_%-]", "")
                if compactName:find(compactKey, 1, true) then
                    direction = value
                    break
                end
            end
        end
        if not direction then
            local rawName = string.lower(tostring((anim and anim.Name) or "") .. " " .. tostring(track and track.Name or ""))
            local probableSwing = rawName:find("swing", 1, true) or rawName:find("attack", 1, true)
                or rawName:find("slash", 1, true) or rawName:find("strike", 1, true)
            local _, _, hasStart = readSwingStartTiming(track, os.clock())
            if probableSwing or hasStart then
                freshTrack = SwingDiagnostics.AttachTrack(model, track)
                if freshTrack then
                    SwingDiagnostics.Add("SWING_ANIMATION_UNMAPPED", model, {
                        animationName = anim and anim.Name or "",
                        trackName = track and track.Name or "unknown",
                        animationId = id or "unknown",
                        timePosition = track and track.TimePosition or "unknown",
                        trackLength = track and track.Length or "unknown",
                        playbackSpeed = playbackSpeed,
                        hasStartKeyframe = hasStart,
                        reason = "Probable swing animation ID/name not present in swing map",
                    }, "warning")
                    SwingDiagnostics.SetLatestSwing(model, "unmapped-track:" .. tostring(track))
                    if Settings.AutoDisarm == true then
                        SwingDiagnostics.Add("AUTO_DISARM_SWING_UNMAPPED", model, {
                            animationName = anim and anim.Name or "",
                            trackName = track and track.Name or "unknown",
                            animationId = id or "unknown",
                            trackLength = track and track.Length or "unknown",
                            hasStartKeyframe = hasStart,
                            reason = "swing direction could not be mapped; no disarm direction is guessed",
                        }, "warning")

                        -- Style modules are scanned asynchronously. A new/late
                        -- style animation can therefore arrive before its ID has
                        -- been merged into swingAnimById. Recheck this same track
                        -- for a short window instead of permanently losing its
                        -- first swing. No direction is guessed during retries.
                        if id and not swingMapRetryPending[track] then
                            swingMapRetryPending[track] = true
                            task.spawn(function()
                                local retryStartedAt = os.clock()
                                local retryDelays = { 0.025, 0.045, 0.070, 0.100, 0.140 }
                                for _, delaySeconds in ipairs(retryDelays) do
                                    task.wait(delaySeconds)
                                    if not alive or not model or not model.Parent then break end
                                    local stillInAnimation = true
                                    pcall(function()
                                        local length = tonumber(track.Length) or 0
                                        local position = tonumber(track.TimePosition) or 0
                                        if length > 0 and position >= length then
                                            stillInAnimation = false
                                        end
                                    end)
                                    if not stillInAnimation then break end

                                    local recoveredDirection = getSwingAnimMap()[id]
                                    if recoveredDirection then
                                        SwingDiagnostics.Add("AUTO_DISARM_ANIMATION_MAP_RECOVERED", model, {
                                            animationName = anim and anim.Name or "",
                                            trackName = track and track.Name or "unknown",
                                            animationId = id,
                                            swingDirection = recoveredDirection,
                                            retryWindowMs = (os.clock() - retryStartedAt) * 1000,
                                            reason = "style animation ID became available during asynchronous map refresh",
                                        }, "success")
                                        local currentThreat = threats[model]
                                        if not currentThreat or currentThreat.track ~= track
                                            or (Settings.AutoDisarm == true and not currentThreat.disarmRecord) then
                                            setSwingThreat(model, track, true)
                                        end
                                        swingMapRetryPending[track] = nil
                                        return
                                    end
                                    if Settings.AutoDisarm ~= true and Settings.PerfectBlock ~= true then
                                        break
                                    end
                                end
                                if alive and model and model.Parent and Settings.AutoDisarm == true
                                    and not getSwingAnimMap()[id] then
                                    SwingDiagnostics.Add("AUTO_DISARM_ANIMATION_MAP_RETRY_EXPIRED", model, {
                                        animationName = anim and anim.Name or "",
                                        trackName = track and track.Name or "unknown",
                                        animationId = id,
                                        retryWindowMs = (os.clock() - retryStartedAt) * 1000,
                                        reason = "style map did not expose a direction during the opening animation window",
                                    }, "warning")
                                end
                                swingMapRetryPending[track] = nil
                            end)
                        end
                    end
                end
            end
            return
        end
        freshTrack = SwingDiagnostics.AttachTrack(model, track)
        if diagnosticOnly then
            if freshTrack then
                local animName = anim and anim.Name or ""
                local startAt, remaining, hasStart = readSwingStartTiming(track, os.clock())
                SwingDiagnostics.Add("SWING_ANIMATION_DETECTED", model, {
                    animationName = animName,
                    trackName = track and track.Name or "unknown",
                    animationId = id or "unknown",
                    swingDirection = direction,
                    swingName = PerfectGuardSwingNames[direction] or tostring(direction),
                    timePosition = track and track.TimePosition or "unknown",
                    trackLength = track and track.Length or "unknown",
                    playbackSpeed = playbackSpeed,
                    startKeyframeAvailable = hasStart,
                    predictedStartAt = startAt or "unknown",
                    timeToStartMs = remaining and (remaining * 1000) or "unknown",
                    detectionMode = "diagnostics-only",
                })
                SwingDiagnostics.SetLatestSwing(model, "track:" .. tostring(track))
            end
            return
        end
        if direction then
            local now = os.clock()
            local current = threats[model]
            local isNew = forceNew == true or not current or current.track ~= track
                or now > (current.expires or 0)
            if isNew then
                chanceState.serial += 1
            end
            if freshTrack or isNew then
                local animName = anim and anim.Name or ""
                local startAt, remaining, hasStart = readSwingStartTiming(track, now)
                SwingDiagnostics.Add("SWING_ANIMATION_DETECTED", model, {
                    swingToken = chanceState.serial,
                    animationName = animName,
                    trackName = track and track.Name or "unknown",
                    animationId = id or "unknown",
                    swingDirection = direction,
                    swingName = PerfectGuardSwingNames[direction] or tostring(direction),
                    forceNew = forceNew == true,
                    timePosition = track and track.TimePosition or "unknown",
                    trackLength = track and track.Length or "unknown",
                    playbackSpeed = playbackSpeed,
                    weightCurrent = track and track.WeightCurrent or "unknown",
                    weightTarget = track and track.WeightTarget or "unknown",
                    priority = track and track.Priority or "unknown",
                    looped = track and track.Looped or "unknown",
                    startKeyframeAvailable = hasStart,
                    predictedStartAt = startAt or "unknown",
                    timeToStartMs = remaining and (remaining * 1000) or "unknown",
                    detectionMode = "combat-tracker",
                })
                SwingDiagnostics.SetLatestSwing(model, "swing:" .. tostring(chanceState.serial))
            end

            local trailAt = trailAtByModel[model]
            if trailAt and now - trailAt > 0.35 then trailAt = nil end
            local disarmRecord = (not isNew and current and current.disarmRecord) or nil
            local perfectBlockRecord = (not isNew and current and current.perfectBlockRecord) or nil

            if Settings.PerfectBlock == true
                and (not perfectBlockRecord or perfectBlockRecord.track ~= track) then
                local predictedStartAt, remaining, hasStartKeyframe = readSwingStartTiming(track, now)
                local hasFuturePrediction = hasStartKeyframe and remaining ~= nil and remaining > 0.008
                local predictedStart = hasStartKeyframe and (predictedStartAt or now) or math.huge
                local chance = math.clamp(math.floor((tonumber(Settings.PerfectBlockChance) or 100) + 0.5), 0, 100)
                local approved = chance >= 100 or (chance > 0 and math.random(1, 100) <= chance)
                local trackLength = 1.25
                pcall(function()
                    if type(track.Length) == "number" and track.Length > 0 then trackLength = track.Length end
                end)
                perfectBlockRecord = {
                    model = model,
                    track = track,
                    direction = direction,
                    predictedStartAt = predictedStart,
                    sendAt = hasFuturePrediction
                        and math.max(now, predictedStart - getAutoDisarmOneWayLatency() - 0.025)
                        or (hasStartKeyframe and now or math.huge),
                    endAt = hasStartKeyframe and (predictedStart + 0.36) or (now + trackLength + 0.12),
                    keyframeAvailable = hasStartKeyframe,
                    hasFuturePrediction = hasFuturePrediction,
                    awaitingStartMarker = not hasStartKeyframe,
                    approved = approved,
                    guardSide = nil,
                    sent = false,
                }
                SwingDiagnostics.Add("PERFECT_BLOCK_RECORD_CREATED", model, {
                    swingToken = chanceState.serial,
                    swingDirection = direction,
                    swingName = PerfectGuardSwingNames[direction] or tostring(direction),
                    chancePercent = chance,
                    chanceApproved = approved,
                    startKeyframeAvailable = hasStartKeyframe,
                    predictedStartAt = predictedStart == math.huge and "awaiting Start marker" or predictedStart,
                    remainingMs = remaining and (remaining * 1000) or "unknown",
                    awaitingStartMarker = perfectBlockRecord.awaitingStartMarker,
                    sendAt = perfectBlockRecord.sendAt == math.huge and "pending" or perfectBlockRecord.sendAt,
                    endAt = perfectBlockRecord.endAt,
                    oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                }, approved and "info" or "warning")
            elseif perfectBlockRecord then
                perfectBlockRecord.direction = direction
            end

            if Settings.AutoDisarm == true and (not disarmRecord or disarmRecord.track ~= track) then
                local predictedAnimationStartAt, remaining, hasStartKeyframe = readSwingStartTiming(track, now)
                local initialTimePosition = 0
                pcall(function() initialTimePosition = tonumber(track.TimePosition) or 0 end)
                local profile = getAutoDisarmTimingProfile(model, id, direction, false)
                local predictedEnableTrailAt = math.huge
                local predictionSource = "awaiting-enabletrail"
                if hasStartKeyframe then
                    local keyframeOffset = profile and profile.keyframeToEnableTrail or 0
                    predictedEnableTrailAt = (predictedAnimationStartAt or now) + keyframeOffset
                    predictionSource = (profile and profile.keyframeSamples and profile.keyframeSamples > 0)
                        and "keyframe-plus-learned-server-offset" or "animation-keyframe"
                elseif profile and type(profile.animationToEnableTrail) == "number"
                    and profile.animationSamples and profile.animationSamples > 0 then
                    predictedEnableTrailAt = now + profile.animationToEnableTrail
                    predictionSource = "learned-animation-to-enabletrail"
                end
                local hasFuturePrediction = predictedEnableTrailAt ~= math.huge
                    and predictedEnableTrailAt > now + 0.008
                local sendAt = predictedEnableTrailAt == math.huge and math.huge
                    or math.max(now, predictedEnableTrailAt - getAutoDisarmOneWayLatency() - 0.012)
                disarmRecord = {
                    model = model,
                    track = track,
                    direction = direction,
                    animationId = id,
                    predictedStartAt = predictedEnableTrailAt,
                    predictedAnimationStartAt = predictedAnimationStartAt,
                    sendAt = sendAt,
                    hasFuturePrediction = hasFuturePrediction,
                    predictionLocked = hasStartKeyframe and false or true,
                    predictionSource = predictionSource,
                    keyframeAvailable = hasStartKeyframe,
                    awaitingStartMarker = true,
                    timingProbeUntil = now + 0.32,
                    timingRecoveredLogged = false,
                    initialTimePosition = initialTimePosition,
                    createdAt = now,
                    expiresAt = predictedEnableTrailAt == math.huge and math.huge or (predictedEnableTrailAt + 0.26),
                    sent = false,
                    confirmed = false,
                    skipped = false,
                    retryCount = 0,
                }
                SwingDiagnostics.Add("AUTO_DISARM_RECORD_CREATED", model, {
                    swingToken = chanceState.serial,
                    swingDirection = direction,
                    animationId = id or "unknown",
                    predictedStartAt = predictedEnableTrailAt == math.huge and "awaiting EnableTrail/timing profile" or predictedEnableTrailAt,
                    predictedAnimationStartAt = predictedAnimationStartAt or "unknown",
                    sendAt = sendAt == math.huge and "pending" or sendAt,
                    expiresAt = disarmRecord.expiresAt,
                    keyframeAvailable = hasStartKeyframe,
                    futurePrediction = hasFuturePrediction,
                    predictionSource = predictionSource,
                    learnedAnimationOffsetMs = profile and profile.animationToEnableTrail
                        and (profile.animationToEnableTrail * 1000) or "none",
                    learnedKeyframeOffsetMs = profile and profile.keyframeToEnableTrail
                        and (profile.keyframeToEnableTrail * 1000) or "none",
                    initialTimePosition = initialTimePosition,
                    oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                })
                if predictionSource == "learned-animation-to-enabletrail" then
                    SwingDiagnostics.Add("AUTO_DISARM_TIMING_PREDICTED", model, {
                        swingDirection = direction,
                        animationId = id or "unknown",
                        predictedStartAt = predictedEnableTrailAt,
                        sendAt = sendAt,
                        learnedOffsetMs = (profile.animationToEnableTrail or 0) * 1000,
                        sampleCount = profile.animationSamples or 0,
                        oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                    }, "success")
                end
            elseif disarmRecord then
                disarmRecord.direction = direction
            end

            threats[model] = {
                direction = direction,
                expires = now + 1.35,
                track = track,
                token = isNew and chanceState.serial or current.token,
                trailAt = trailAt,
                disarmSent = disarmRecord and disarmRecord.sent or false,
                disarmSentAt = disarmRecord and disarmRecord.sentAt or nil,
                preDisarmed = disarmRecord and disarmRecord.preDisarmed or nil,
                disarmConfirmed = disarmRecord and disarmRecord.confirmed or false,
                disarmRecord = disarmRecord,
                perfectBlockRecord = perfectBlockRecord,
            }

            -- Pre-arm as soon as the animation is known, but only for the
            -- native closest target and the same left/right/overhead profile
            -- used by Perfect Block. This also covers tracks whose Start time
            -- cannot be read until KeyframeReached fires.
            if Settings.AutoDisarm == true and disarmRecord and ensureAutoDisarmGuard
                and not disarmRecord.guardPrearmed and not disarmRecord.sent and not disarmRecord.skipped then
                local inRange, prearmDistance = relevantDisarmTarget(model)
                local guardContext, gateReason, gateInfo = nil, nil, nil
                if inRange then
                    guardContext, gateReason, gateInfo = getAutoDisarmGuardContext(model, direction)
                else
                    gateReason = "outside disarm range"
                end
                if inRange and guardContext then
                    disarmRecord.guardSide = guardContext.side
                    disarmRecord.guardCursorDirection = guardContext.cursorDirection
                    disarmRecord.guardBlockDirection = guardContext.blockDirection
                    disarmRecord.guardCursorSource = guardContext.cursorSource
                    local guardReady, guardReason = ensureAutoDisarmGuard(now)
                    if guardReady then
                        disarmRecord.guardPrearmed = true
                        local safeReleaseAt = disarmRecord.hasFuturePrediction
                            and (disarmRecord.predictedStartAt + 0.42) or (now + 0.62)
                        autoDisarmGuardReleaseAt = math.max(autoDisarmGuardReleaseAt, safeReleaseAt)
                        SwingDiagnostics.Add("AUTO_DISARM_GUARD_PREARMED", model, {
                            swingDirection = direction,
                            selectedSide = guardContext.side,
                            cursorDirection = guardContext.cursorDirection,
                            cursorSource = guardContext.cursorSource,
                            blockDirection = guardContext.blockDirection,
                            distance = prearmDistance,
                            startKeyframeAvailable = disarmRecord.keyframeAvailable,
                            awaitingStartMarker = disarmRecord.awaitingStartMarker,
                            predictedStartAt = disarmRecord.predictedStartAt,
                            guardReleaseAt = safeReleaseAt,
                        }, "success")
                        setDisarmStatus("guard pre-armed · " .. tostring(model.Name) .. " · "
                            .. string.upper(tostring(guardContext.side)) .. " · "
                            .. (disarmRecord.hasFuturePrediction
                                and (tostring(math.max(0, math.floor((disarmRecord.predictedStartAt - now) * 1000))) .. " ms to swing")
                                or "waiting for Start marker"))
                    elseif not disarmRecord.prearmFailureLogged then
                        disarmRecord.prearmFailureLogged = true
                        SwingDiagnostics.Add("AUTO_DISARM_GUARD_PREARM_BLOCKED", model, {
                            swingDirection = direction,
                            selectedSide = guardContext.side,
                            blockDirection = guardContext.blockDirection,
                            reason = guardReason or "native guard not ready",
                            distance = prearmDistance,
                        }, "warning")
                    end
                elseif not disarmRecord.prearmGateLogged then
                    disarmRecord.prearmGateLogged = true
                    SwingDiagnostics.Add("AUTO_DISARM_PREARM_SKIPPED", model, {
                        swingDirection = direction,
                        reason = gateReason or "cursor-side gate rejected target",
                        nativeTarget = gateInfo and gateInfo.nativeTarget or "unknown",
                        nativeTargetSource = gateInfo and gateInfo.nativeTargetSource or "unknown",
                        selectedSide = gateInfo and gateInfo.side or "none",
                        cursorDirection = gateInfo and gateInfo.cursorDirection or "none",
                        cursorSource = gateInfo and gateInfo.cursorSource or "unknown",
                        distance = prearmDistance,
                    }, "info")
                end
            end
        end
    end

    function PerfectBlock.noteSwingStart(model, track, markerAt)
        local info = model and threats[model]
        local now = tonumber(markerAt) or os.clock()

        -- Auto Disarm must receive the same late keyframe correction even when
        -- Perfect Block is OFF. Previously this function returned early when
        -- no Perfect Block record existed, leaving Auto Disarm waiting for the
        -- later EnableTrail fallback and often missing its pre-arm window.
        local disarmRecord = info and info.disarmRecord
        if disarmRecord and disarmRecord.track == track then
            disarmRecord.animationStartMarkerAt = now
            disarmRecord.keyframeAvailable = true
            if disarmRecord.awaitingStartMarker == true
                and not disarmRecord.sent and not disarmRecord.skipped then
                local profile = getAutoDisarmTimingProfile(model, disarmRecord.animationId, disarmRecord.direction, false)
                local keyframeOffset = profile and profile.keyframeToEnableTrail or 0
                local predictedEnableTrailAt = now + keyframeOffset
                disarmRecord.predictedAnimationStartAt = now
                disarmRecord.predictedStartAt = predictedEnableTrailAt
                disarmRecord.sendAt = math.max(now,
                    predictedEnableTrailAt - getAutoDisarmOneWayLatency() - 0.012)
                disarmRecord.expiresAt = predictedEnableTrailAt + 0.24
                disarmRecord.hasFuturePrediction = predictedEnableTrailAt > now + 0.008
                disarmRecord.predictionLocked = true
                disarmRecord.predictionSource = "start-marker"
                disarmRecord.awaitingStartMarker = false
                disarmRecord.startMarkerObservedAt = now
                SwingDiagnostics.Add("AUTO_DISARM_START_MARKER_SYNCED", model, {
                    swingDirection = disarmRecord.direction,
                    animationStartMarkerAt = now,
                    predictedStartAt = predictedEnableTrailAt,
                    sendAt = disarmRecord.sendAt,
                    expiresAt = disarmRecord.expiresAt,
                    keyframeToEnableTrailOffsetMs = keyframeOffset * 1000,
                    oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                    guardPrearmed = disarmRecord.guardPrearmed == true,
                    reason = "Start marker synchronized to predicted server EnableTrail time",
                }, "success")
            -- Revalidate/reacquire the native guard at the actual Start marker.
            -- An early pre-arm can have timed out while waiting for a late marker;
            -- a boolean alone is not proof that the server still sees Blocking.
            local wasPrearmed = disarmRecord.guardPrearmed == true
            local inRange, distance = relevantDisarmTarget(model)
            local guardContext, gateReason = nil, nil
            if inRange then
                guardContext, gateReason = getAutoDisarmGuardContext(model, disarmRecord.direction)
            else
                gateReason = "outside disarm range at Start marker"
            end
            if guardContext and ensureAutoDisarmGuard then
                local ready, reason = ensureAutoDisarmGuard(now)
                if ready then
                    disarmRecord.guardPrearmed = true
                    disarmRecord.guardSide = guardContext.side
                    disarmRecord.guardCursorDirection = guardContext.cursorDirection
                    disarmRecord.guardBlockDirection = guardContext.blockDirection
                    disarmRecord.guardCursorSource = guardContext.cursorSource
                    autoDisarmGuardReleaseAt = math.max(autoDisarmGuardReleaseAt, now + 0.62)
                    SwingDiagnostics.Add(wasPrearmed and "AUTO_DISARM_GUARD_REVALIDATED" or "AUTO_DISARM_GUARD_PREARMED",
                        model, {
                            swingDirection = disarmRecord.direction,
                            selectedSide = guardContext.side,
                            cursorDirection = guardContext.cursorDirection,
                            blockDirection = guardContext.blockDirection,
                            cursorSource = guardContext.cursorSource,
                            distance = distance,
                            triggeredBy = "Start marker",
                            guardReleaseAt = autoDisarmGuardReleaseAt,
                        }, "success")
                else
                    SwingDiagnostics.Add("AUTO_DISARM_GUARD_PREARM_BLOCKED", model, {
                        swingDirection = disarmRecord.direction,
                        selectedSide = guardContext.side,
                        reason = reason or "native guard not ready at Start marker",
                        wasPrearmed = wasPrearmed,
                    }, "warning")
                end
            else
                SwingDiagnostics.Add("AUTO_DISARM_PREARM_SKIPPED", model, {
                    swingDirection = disarmRecord.direction,
                    reason = gateReason or "cursor-side target gate failed at Start marker",
                    wasPrearmed = wasPrearmed,
                    distance = distance,
                }, "warning")
            end
            end
        end

        local perfectRecord = info and info.perfectBlockRecord
        if perfectRecord and perfectRecord.track == track and perfectRecord.awaitingStartMarker == true then
            perfectRecord.predictedStartAt = now
            perfectRecord.sendAt = now -- marker is already reached; send on the next Heartbeat.
            perfectRecord.endAt = now + 0.36
            perfectRecord.keyframeAvailable = true
            perfectRecord.hasFuturePrediction = false
            perfectRecord.awaitingStartMarker = false
            perfectRecord.startMarkerObservedAt = now
            SwingDiagnostics.Add("PERFECT_BLOCK_START_MARKER_SYNCED", model, {
                swingDirection = perfectRecord.direction,
                predictedStartAt = now,
                sendAt = perfectRecord.sendAt,
                endAt = perfectRecord.endAt,
                fallback = true,
                reason = "GetTimeOfKeyframe was unavailable at AnimationPlayed; KeyframeReached Start observed",
            }, "success")
        end
    end

    function PerfectBlock.noteSwingStopped(model, track, stoppedAt)
        local info = model and threats[model]
        local record = info and info.disarmRecord
        if record and record.track == track and not record.sent and not record.skipped then
            local now = tonumber(stoppedAt) or os.clock()
            record.skipped = true
            record.skipReason = record.awaitingStartMarker == true
                and "animation stopped before Start marker or EnableTrail fallback"
                or "animation ended before a disarm pulse was sent"
            record.stoppedAt = now
            if autoDisarmGuardOwned and not disarmPulse.active then
                autoDisarmGuardReleaseAt = math.min(autoDisarmGuardReleaseAt, now + 0.08)
            end
            SwingDiagnostics.Add("AUTO_DISARM_SKIPPED", model, {
                swingDirection = record.direction,
                reason = record.skipReason,
                trackLength = track and track.Length or "unknown",
                timePosition = track and track.TimePosition or "unknown",
                guardPrearmed = record.guardPrearmed == true,
                predictedStartAt = record.predictedStartAt,
                sendAt = record.sendAt,
                timeFromRecordMs = (now - (record.createdAt or now)) * 1000,
            }, "warning")
        end
    end

    function PerfectBlock.noteThreat(model)
        local featuresActive = Settings.PerfectBlock == true or Settings.AutoDisarm == true
        if (not featuresActive and not SwingDiagnostics.IsEnabled())
            or not model or not model:IsA("Model") or model == getCharacter() then return end
        if type(ENV.BerkshaIsMatchActive) ~= "function" or not ENV.BerkshaIsMatchActive() then
            SwingDiagnostics.Add("ENABLE_TRAIL_OUTSIDE_MATCH", model, { reason = "match state false" })
            return
        end
        local now = os.clock()
        SwingDiagnostics.Add("ENABLE_TRAIL_RECEIVED", model, {
            timestamp = now,
            previousTrailAt = trailAtByModel[model] or "none",
            perfectBlockEnabled = Settings.PerfectBlock == true,
            autoDisarmEnabled = Settings.AutoDisarm == true,
        })
        trailAtByModel[model] = now
        if not featuresActive then
            SwingDiagnostics.SetLatestSwing(model, "trail:" .. tostring(now))
            return
        end
        local old = threats[model]
        if old then
            old.expires = math.max(old.expires or 0, now + 0.55)
            old.trailAt = now
        else
            chanceState.serial += 1
            threats[model] = { direction = nil, expires = now + 0.95, track = nil,
                token = chanceState.serial, trailAt = now, disarmSent = false }
        end

        -- Learn animation timing separately from transport latency. The server
        -- EnableTrail broadcast marks the actual server-side swing/hitbox start;
        -- its offset from AnimationPlayed is stable for repeated NPC animations.
        local current = threats[model]
        local oldRecord = current and current.disarmRecord
        if oldRecord then
            updateAutoDisarmTimingProfile(model, oldRecord, now)
            oldRecord.enableTrailAt = now
        end

        -- EnableTrail is the last-resort fallback for a track which arrived
        -- after its Start keyframe or whose animation metadata was unavailable.
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if animator then
            pcall(function()
                for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                    setSwingThreat(model, track)
                end
            end)
        end

        current = threats[model]
        local record = current and current.disarmRecord
        if Settings.AutoDisarm == true and record and not record.sent and not record.skipped
            and not record.hasFuturePrediction then
            record.predictedStartAt = now
            record.enableTrailAt = now
            record.predictionSource = "enabletrail-observed-fallback"
            record.sendAt = now
            record.expiresAt = now + 0.18
            record.fallback = true
            if record.guardPrearmed then
                autoDisarmGuardReleaseAt = math.max(autoDisarmGuardReleaseAt, now + 0.50)
            end
            if not record.enableTrailFallbackLogged then
                record.enableTrailFallbackLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_ENABLETRAIL_FALLBACK", model, {
                    swingDirection = record.direction,
                    predictedStartAt = record.predictedStartAt,
                    sendAt = record.sendAt,
                    expiresAt = record.expiresAt,
                    startMarkerObserved = record.startMarkerObservedAt ~= nil,
                    guardPrearmed = record.guardPrearmed == true,
                    reason = "EnableTrail arrived before a usable Start-keyframe schedule",
                }, "warning")
            end
        end
        if processAutoDisarmQueue then
            processAutoDisarmQueue(now)
        end
    end

    local function scanTrackers(now)
        if now < nextTrackScan then return end
        nextTrackScan = now + 0.035
        pushEachCandidate(function(model)
            if not tracked[model] and model and model.Parent then
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
                if animator then
                    local connection = animator.AnimationPlayed:Connect(function(track)
                        setSwingThreat(model, track, true)
                    end)
                    local disarmedConnection = nil
                    pcall(function()
                        disarmedConnection = model:GetAttributeChangedSignal("Disarmed"):Connect(function()
                            if model:GetAttribute("Disarmed") ~= true then return end
                            local info = threats[model]
                            local disarmRecord = info and info.disarmRecord
                            if disarmRecord and disarmRecord.sent and not disarmRecord.confirmed
                                and disarmRecord.preDisarmed == false and confirmAutoDisarm then
                                confirmAutoDisarm(model, disarmRecord, os.clock(), "Disarmed attribute signal")
                            end
                        end)
                    end)
                    tracked[model] = {
                        animator = animator,
                        connection = connection,
                        disarmedConnection = disarmedConnection,
                    }
                    if disarmedConnection then trackConnection(disarmedConnection) end
                    pcall(function()
                        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                            setSwingThreat(model, track)
                        end
                    end)
                end
            end
        end)
        for model, record in pairs(tracked) do
            if not model or not model.Parent or not record.animator or not record.animator.Parent then
                if record.connection then pcall(function() record.connection:Disconnect() end) end
                if record.disarmedConnection then pcall(function() record.disarmedConnection:Disconnect() end) end
                tracked[model] = nil
                threats[model] = nil
            end
        end
    end

    local function localPlayerIsBlocking()
        if Mirror.connected and Mirror.Blocking == true then return true end
        local state = getClientState()
        if state and (state.blocking == true or state.mblocking == true or state.secondaryDown == true) then
            return true
        end
        return userHoldingBlock()
    end

    local function sendDirection(value)
        local now = os.clock()
        if not directionRemote or not directionRemote.Parent then
            if now < nextDirectionRemoteProbeAt then return false end
            nextDirectionRemoteProbeAt = now + 0.5
            local remotes = getRemotes()
            local event = remotes and remotes:FindFirstChild("UpdateBlockDirection")
            if event and event:IsA("RemoteEvent") then
                directionRemote = event
            else
                directionRemote = nil
                return false
            end
        end
        -- IMPORTANT: do not modify ClientState.directionCache. The native block
        -- updater compares its next cursor result against that cache every 0.1s.
        -- Keeping the cache untouched preserves the player's real direction.
        local ok = pcall(function() directionRemote:FireServer(value) end)
        return ok
    end

    local function sendManualBlockDirection(value)
        local now = os.clock()
        if not manualDirectionRemote or not manualDirectionRemote.Parent then
            if now < nextManualDirectionProbeAt then return false end
            nextManualDirectionProbeAt = now + 0.5
            local remotes = getRemotes()
            local event = remotes and remotes:FindFirstChild("UpdateManualBlock")
            if event and event:IsA("RemoteEvent") then
                manualDirectionRemote = event
            else
                manualDirectionRemote = nil
                return false
            end
        end
        return pcall(function() manualDirectionRemote:FireServer(value) end)
    end

    local function getAutoDisarmMovementTelemetry(state)
        local character = state and state.Character or getCharacter()
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and getRoot(character)
        local moveDirection = humanoid and humanoid.MoveDirection or Vector3.zero
        local velocity = root and root.AssemblyLinearVelocity or Vector3.zero
        local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
        return {
            localMoving = moveDirection.Magnitude >= 0.08 or horizontalSpeed >= 2.5,
            localMoveDirection = moveDirection,
            localHorizontalSpeed = horizontalSpeed,
            localVelocity = velocity,
        }
    end

    -- The game's ManualBlock module writes MovementCalc.GetMovementDirection
    -- every 100ms while the player moves. That writer would overwrite the exact
    -- ManualBlockDirection required by Auto Disarm. Stop only that writer for
    -- the short disarm window; the normal Block state and held input stay intact.
    local function pauseNativeManualBlockForDisarm(state, model, phase)
        if not state or state.mblocking ~= true then return true, false end
        local manualBlock = nativeManualBlockModule()
        if not manualBlock or type(manualBlock.Stop) ~= "function" then
            return false, "native ManualBlock.Stop unavailable"
        end
        local ok, err = pcall(manualBlock.Stop, state)
        if not ok then
            return false, "native ManualBlock.Stop failed: " .. tostring(err)
        end
        if state.mblocking == true then
            return false, "native ManualBlock remained active after Stop"
        end
        local movement = getAutoDisarmMovementTelemetry(state)
        movement.phase = phase or "disarm"
        movement.method = "ManualBlock.Stop(state)"
        movement.blockingHeld = state.blocking == true
        movement.mouseDown = state.mouseDown == true
        movement.nativeManualBlocking = false
        SwingDiagnostics.Add("AUTO_DISARM_MOVEMENT_MANUALBLOCK_PAUSED", model, movement, "info")
        return true, true
    end

    local function resumeNativeManualBlockAfterDisarm(state, reason, allowAfterUnload, initialDelay)
        local expectedCharacter = state and state.Character
        local function report(eventName, currentState, detail)
            if allowAfterUnload then return end
            local movement = getAutoDisarmMovementTelemetry(currentState)
            movement.reason = reason or "disarm pulse finished"
            movement.nativeManualBlocking = currentState and currentState.mblocking == true or false
            if type(detail) == "string" then movement.detail = detail end
            SwingDiagnostics.Add(eventName, expectedCharacter, movement,
                eventName:find("RESUMED", 1, true) and "success" or "warning")
        end

        local function attemptResume(attempt)
            task.delay(attempt == 1 and (tonumber(initialDelay) or 0) or 0.12, function()
                if not alive and not allowAfterUnload then return end
                local currentState = getClientState()
                if not currentState then
                    if attempt < (allowAfterUnload and 1 or 3) then
                        attemptResume(attempt + 1)
                    else
                        report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED", currentState,
                            "ClientState unavailable")
                    end
                    return
                end
                if expectedCharacter and currentState.Character ~= expectedCharacter then
                    report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED", currentState,
                        "character changed during disarm")
                    return
                end
                if currentState.blocking ~= true or currentState.mouseDown ~= true
                    or currentState.attacking == true then
                    report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED", currentState,
                        "normal block or mouse hold no longer active")
                    return
                end
                if currentState.mblocking == true then
                    report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUMED", currentState,
                        "native ManualBlock already active")
                    return
                end
                local manualBlock = nativeManualBlockModule()
                if not manualBlock or type(manualBlock.Start) ~= "function" then
                    if attempt < (allowAfterUnload and 1 or 3) then
                        attemptResume(attempt + 1)
                    else
                        report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED", currentState,
                            "native ManualBlock.Start unavailable")
                    end
                    return
                end
                local startOk, startError = pcall(manualBlock.Start, currentState)
                if not startOk then
                    report("AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED", currentState,
                        "ManualBlock.Start failed: " .. tostring(startError))
                    return
                end
                task.delay(0.08, function()
                    if not alive and not allowAfterUnload then return end
                    local latestState = getClientState()
                    local resumed = latestState ~= nil
                        and (not expectedCharacter or latestState.Character == expectedCharacter)
                        and latestState.mblocking == true
                    report(resumed and "AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUMED"
                        or "AUTO_DISARM_MOVEMENT_MANUALBLOCK_RESUME_SKIPPED",
                        latestState or currentState,
                        resumed and "native movement-direction writer restarted"
                            or "Start was requested but native mblocking did not become active")
                end)
            end)
        end

        attemptResume(1)
    end

    local function stopAutoDisarmPulse(reason)
        local resumeNativeManualBlock = disarmPulse.nativeManualBlockSuspended == true
        local stateBeforeStop = resumeNativeManualBlock and getClientState() or nil
        local resumeSafetyDelay = 0
        if disarmPulse.active then
            SwingDiagnostics.Add("AUTO_DISARM_PULSE_STOP", disarmPulse.model, {
                reason = reason or "unspecified",
                phase = disarmPulse.phase,
                pulseCount = disarmPulse.pulseCount,
                blockDirection = disarmPulse.blockDirection,
                manualDirection = disarmPulse.manualDirection,
                pulseEndAt = disarmPulse.endAt,
                swingDirection = disarmPulse.record and disarmPulse.record.direction or "unknown",
                confirmed = disarmPulse.record and disarmPulse.record.confirmed or false,
            }, (reason and string.find(string.lower(tostring(reason)), "confirm", 1, true)) and "success" or "info")
        end
        if disarmPulse.phase == "on" and disarmPulse.cancelCooldown then
            local state = getClientState()
            -- Do not clear a manual direction now owned by the user's native
            -- manual-block input; the game's ManualBlock module controls it.
            if not (state and state.mblocking == true) then
                sendManualBlockDirection(-1)
            end
        end
        if resumeNativeManualBlock then
            -- ManualBlock.UpdateDirection schedules its callback 100ms after
            -- the last positive direction packet reaches the server. Wait for
            -- that actual latency-adjusted deadline plus a small scheduler
            -- margin before restarting the movement-direction writer. This
            -- stays safe at both low and high ping and on early pulse aborts.
            local lastManualSentAt = tonumber(disarmPulse.lastManualSentAt) or 0
            if lastManualSentAt > 0 then
                local callbackDeadline = lastManualSentAt
                    + 0.100 + getAutoDisarmOneWayLatency() + 0.015
                resumeSafetyDelay = math.max(0, callbackDeadline - os.clock())
            else
                resumeSafetyDelay = 0
            end
        end
        disarmPulse.generation += 1
        if autoDisarmGuardOwned then
            autoDisarmGuardReleaseAt = math.min(autoDisarmGuardReleaseAt, os.clock() + 0.14)
        end
        disarmPulse.active = false
        disarmPulse.phase = "idle"
        disarmPulse.model = nil
        disarmPulse.record = nil
        disarmPulse.blockDirection = nil
        disarmPulse.manualDirection = nil
        disarmPulse.releaseAt = 0
        disarmPulse.lastManualSentAt = 0
        disarmPulse.nextAt = 0
        disarmPulse.endAt = 0
        disarmPulse.pulseCount = 0
        disarmPulse.nativeManualBlockSuspended = false
        autoDisarmLockedDirection = nil
        autoDisarmDirectionLockUntil = 0
        autoDisarmDirectionNextSendAt = 0
        if resumeNativeManualBlock then
            resumeNativeManualBlockAfterDisarm(stateBeforeStop, reason, not alive, resumeSafetyDelay)
        end
        if reason and reason ~= "" then
            setDisarmStatus(reason)
        end
    end

    confirmAutoDisarm = function(model, record, now, source)
        now = tonumber(now) or os.clock()
        if not model or not model.Parent or not record or record.confirmed
            or not record.sent or record.preDisarmed ~= false then
            return false
        end
        local isDisarmed = false
        pcall(function() isDisarmed = model:GetAttribute("Disarmed") == true end)
        if not isDisarmed then return false end

        record.confirmed = true
        record.confirmedAt = now
        record.confirmSource = source or "heartbeat attribute check"
        local info = threats[model]
        if info and info.disarmRecord == record then info.disarmConfirmed = true end
        autoDisarmConfirmedCount += 1
        SwingDiagnostics.Add("AUTO_DISARM_SERVER_CONFIRMED", model, {
            swingDirection = record.direction,
            selectedSide = record.guardSide or "unknown",
            blockDirection = record.guardBlockDirection or disarmPulse.blockDirection or "unknown",
            manualDirection = ManualDirectionForSwing[record.direction] or "unknown",
            attempts = autoDisarmAttemptCount,
            confirmed = autoDisarmConfirmedCount,
            pulseCount = record.pulseCount or 1,
            sentAt = record.sentAt or "unknown",
            confirmAt = now,
            latencyMs = record.sentAt and ((now - record.sentAt) * 1000) or "unknown",
            confirmationSource = record.confirmSource,
            disarmedAttribute = true,
        }, "success")
        setDisarmStatus("SERVER CONFIRMED · " .. tostring(model.Name) .. " · "
            .. tostring(autoDisarmConfirmedCount) .. "/" .. tostring(autoDisarmAttemptCount))
        setStatus("SERVER CONFIRMED DISARM · " .. tostring(model.Name))
        logEvent("Auto Disarm confirmed by server on " .. tostring(model.Name)
            .. " (" .. tostring(autoDisarmConfirmedCount) .. "/" .. tostring(autoDisarmAttemptCount)
            .. ", " .. tostring(record.pulseCount or 1) .. " pulses)", "success")
        if disarmPulse.active and disarmPulse.record == record then
            stopAutoDisarmPulse("SERVER CONFIRMED · " .. tostring(model.Name))
        end
        return true
    end

    local function armAutoDisarmPulseWindow(now)
        local generation = disarmPulse.generation + 1
        disarmPulse.generation = generation
        local releaseDelay, _, cooldownSafetyMs = getAutoDisarmPulseTimings()
        disarmPulse.releaseDelay = releaseDelay
        disarmPulse.cooldownSafetyMarginMs = cooldownSafetyMs
        disarmPulse.releaseAt = now + releaseDelay
        task.delay(releaseDelay, function()
            if not alive or Settings.AutoDisarm ~= true or not disarmPulse.active
                or disarmPulse.generation ~= generation or disarmPulse.phase ~= "on" then
                return
            end
            local state = getClientState()
            if state and state.mblocking == true then
                local paused, pauseResult = pauseNativeManualBlockForDisarm(
                    state, disarmPulse.model, "pulse-release")
                if not paused then
                    disarmPulse.cancelCooldown = false
                    stopAutoDisarmPulse("native ManualBlock pause failed · " .. tostring(pauseResult))
                    return
                end
                if pauseResult == true then
                    disarmPulse.nativeManualBlockSuspended = true
                end
            end
            if sendManualBlockDirection(-1) then
                disarmPulse.phase = "off"
                SwingDiagnostics.Add("AUTO_DISARM_MANUAL_DIRECTION_RESET", disarmPulse.model, {
                    manualDirection = -1,
                    pulseCount = disarmPulse.pulseCount,
                    resetDelayMs = (disarmPulse.releaseDelay or 0) * 1000,
                    estimatedServerManualDirectionMs = ((disarmPulse.releaseDelay or 0)
                        + getAutoDisarmOneWayLatency()) * 1000,
                    cooldownSafetyMarginMs = disarmPulse.cooldownSafetyMarginMs or "unknown",
                    phase = "off",
                    serverCooldownAvoidance = "latency-budgeted reset before 100ms server callback",
                })
            else
                stopAutoDisarmPulse("manual reset failed · pulse stopped")
            end
        end)
    end

    local function releaseAutoDisarmGuard()
        if not autoDisarmGuardOwned then return end
        if Settings.AutoSwingblock == true or userHoldingBlock() then
            autoDisarmGuardOwned = false
            return
        end
        local state = getClientState()
        if state and (state.secondaryDown == true or state.mblocking == true) then
            autoDisarmGuardOwned = false
            return
        end
        local blockModule = nativeBlockModule()
        if state and state.blocking == true and blockModule then
            pcall(blockModule.Unblock, state)
        end
        autoDisarmGuardOwned = false
        autoDisarmGuardReleaseAt = 0
    end

    local autoDisarmGuardRequestedAt = 0
    local autoDisarmGuardRequestLogged = false

    local autoDisarmGuardServerReady = false
    local autoDisarmGuardTimeoutLogged = false

    local function readAuthoritativeLocalBlocking(serverState)
        local character = getCharacter()
        local moduleValue = nil
        if serverState and character and type(serverState.Get) == "function" then
            local ok, value = pcall(serverState.Get, character, "Blocking")
            if ok and type(value) == "boolean" then moduleValue = value end
        end
        -- Either feed is a server-originated state update. Prefer a positive
        -- result if the module cache and the lightweight mirror update on
        -- adjacent callbacks during the same frame.
        if Mirror.connected and Mirror.Blocking == true then
            return true, "UpdateState mirror"
        end
        if moduleValue == true then return true, "ServerState.Get" end
        if moduleValue == false then return false, "ServerState.Get" end
        if Mirror.connected and type(Mirror.Blocking) == "boolean" then
            return Mirror.Blocking, "UpdateState mirror"
        end
        return nil, "server blocking state unavailable"
    end

    ensureAutoDisarmGuard = function(now, serverState)
        local state = getClientState()
        serverState = serverState or getSaberModule("ServerState")
        -- UpdateManualBlock is rejected server-side unless ServerState.IsBlocking
        -- is already true. A local ClientState.blocking flag is only a request,
        -- not proof that the server accepted the normal block yet.
        local serverBlocking, blockingSource = readAuthoritativeLocalBlocking(serverState)
        if serverBlocking == true then
            autoDisarmGuardRequestedAt = 0
            autoDisarmGuardRequestLogged = false
            autoDisarmGuardTimeoutLogged = false
            if not autoDisarmGuardServerReady then
                autoDisarmGuardServerReady = true
                SwingDiagnostics.Add("AUTO_DISARM_GUARD_SERVER_CONFIRMED", getCharacter(), {
                    serverBlocking = true,
                    blockingSource = blockingSource,
                    localBlocking = state and state.blocking == true or false,
                    reason = "server accepted normal block; manual disarm pulse is now eligible",
                }, "success")
            end
            return true
        end
        autoDisarmGuardServerReady = false

        local localBlocking = state and state.blocking == true
        if not localBlocking and not userHoldingBlock() then
            local blockModule = nativeBlockModule()
            if not state or not blockModule then
                SaberCache.preload({ "ClientState", "ServerState", "Block" }, "Auto Disarm guard recovery")
                return false, "native Block module/state warming up"
            end
            local allowed, reason = canNativeBlock(state)
            if not allowed then return false, reason or "block currently unavailable" end
            local ok, result = pcall(blockModule.Block, state)
            if not ok then return false, "native Block call failed: " .. tostring(result) end
            autoDisarmGuardOwned = true
            autoDisarmGuardReleaseAt = now + 0.65
            autoDisarmGuardRequestedAt = now
            autoDisarmGuardTimeoutLogged = false
            if not autoDisarmGuardRequestLogged then
                autoDisarmGuardRequestLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_GUARD_REQUESTED", getCharacter(), {
                    localBlocking = state.blocking == true,
                    serverBlocking = serverBlocking == nil and "unknown" or serverBlocking,
                    blockingSource = blockingSource,
                    reason = "waiting for server-confirmed regular Block before manual pulse",
                })
            end
            return false, "waiting for server-confirmed normal block"
        end

        if autoDisarmGuardRequestedAt == 0 then autoDisarmGuardRequestedAt = now end
        if not autoDisarmGuardRequestLogged then
            autoDisarmGuardRequestLogged = true
            SwingDiagnostics.Add("AUTO_DISARM_GUARD_SERVER_WAIT", getCharacter(), {
                localBlocking = localBlocking,
                serverBlocking = serverBlocking == nil and "unknown" or serverBlocking,
                blockingSource = blockingSource,
                elapsedMs = 0,
                reason = "client says block is active; waiting for server state mirror",
            }, "warning")
        end
        if now - autoDisarmGuardRequestedAt > 0.28 then
            if not autoDisarmGuardTimeoutLogged then
                autoDisarmGuardTimeoutLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_GUARD_FAILED", getCharacter(), {
                    localBlocking = localBlocking,
                    serverBlocking = serverBlocking == nil and "unknown" or serverBlocking,
                    blockingSource = blockingSource,
                    waitedMs = (now - autoDisarmGuardRequestedAt) * 1000,
                    reason = "normal Block was not server-confirmed before the disarm window",
                }, "warning")
            end
            return false, "server has not confirmed normal block"
        end
        return false, "waiting for server-confirmed normal block"
    end

    local function getDisarmTargetState(model, serverState, myRoot, record, requireServerSwing)
        if not model or not model.Parent then return false, "target unavailable", math.huge end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health <= 0 then return false, "target defeated", math.huge end
        if model:GetAttribute("Disarmed") == true then return false, "already disarmed", math.huge end
        local inRange, distance = relevantDisarmTarget(model, myRoot)
        if not inRange then return false, "outside disarm range", distance end

        -- This is the hard gate: only the character currently selected by the
        -- native block target finder, and only the cursor-side swing family,
        -- may pre-arm or send a manual-block disarm pulse.
        local guardContext = nil
        if record then
            local gateReason, gateInfo
            guardContext, gateReason, gateInfo = getAutoDisarmGuardContext(model, record.direction)
            if not guardContext and gateReason == "no left/right cursor sector" then
                -- The cursor projection can return no sector for a single frame
                -- while a head crosses the reticle center. Keep the last exact
                -- same-target/same-swing side for at most 45ms; a real opposite
                -- side still produces a concrete side and is rejected normally.
                local cached = lastDisarmGuardContextByModel[model]
                local age = cached and (os.clock() - (cached.at or 0)) or math.huge
                if cached and cached.direction == record.direction and age <= 0.045
                    and cached.context and cached.context.blockDirection ~= nil then
                    guardContext = table.clone(cached.context)
                    guardContext.cursorSource = "recent-valid-sector-grace"
                    guardContext.graceMs = age * 1000
                    gateReason = nil
                end
            end
            if not guardContext then
                return false, gateReason or "cursor-side direction mismatch", distance, gateInfo
            end
            lastDisarmGuardContextByModel[model] = {
                at = os.clock(),
                direction = record.direction,
                context = table.clone(guardContext),
            }
            record.guardSide = guardContext.side
            record.guardCursorDirection = guardContext.cursorDirection
            record.guardBlockDirection = guardContext.blockDirection
            record.guardCursorSource = guardContext.cursorSource
        end

        local targetBlocking, targetSwinging = nil, nil
        if serverState and type(serverState.Get) == "function" then
            pcall(function()
                targetBlocking = serverState.Get(model, "Blocking")
                targetSwinging = serverState.Get(model, "Swinging")
            end)
        end
        -- DrainAttack.Process only disarms when the attacker is not blocking.
        -- The server only processes a real sword hit while its Swinging state
        -- is active. Unknown replication is tolerated; an explicit false waits.
        if targetBlocking == true then return false, "attacker is blocking", distance, guardContext end
        if guardContext then
            guardContext.serverSwinging = targetSwinging == nil and "unknown" or targetSwinging
            guardContext.serverBlocking = targetBlocking == nil and "unknown" or targetBlocking
        end
        if requireServerSwing == true and targetSwinging == false then
            return false, "attacker not server-confirmed swinging", distance, guardContext
        end
        return true, nil, distance, guardContext
    end

    local function restoreNativeDirectionAfterDisarmFailure(model, reason)
        local state = getClientState()
        local nativeTarget = getNativeClosestBlockTarget()
        local nativeDirection = nil
        local directionSource = "unavailable"
        if nativeTarget then
            nativeDirection, directionSource = getNativeCursorDirection(nativeTarget, state, nil)
        end
        if type(nativeDirection) == "number" then
            local restored = sendDirection(nativeDirection)
            if restored then lastSentDirection = nativeDirection end
            SwingDiagnostics.Add("AUTO_DISARM_NATIVE_DIRECTION_RESTORED", model or nativeTarget, {
                restored = restored,
                nativeTarget = nativeTarget and nativeTarget.Name or "none",
                nativeDirection = nativeDirection,
                cursorSource = directionSource or "unknown",
                reason = reason or "disarm request failed",
            }, restored and "info" or "warning")
            return restored
        end
        -- Do not send nil here: nil clears the server's block direction and can
        -- interfere with the player's regular native block state. The game's
        -- own cursor updater will supply the next valid direction.
        SwingDiagnostics.Add("AUTO_DISARM_NATIVE_DIRECTION_RESTORE_SKIPPED", model, {
            nativeTarget = nativeTarget and nativeTarget.Name or "none",
            cursorSource = directionSource or "unknown",
            reason = reason or "no current native direction; left server direction untouched",
        }, "warning")
        return false
    end

    local function clearAutoDisarmDirectionPrelock(reason, restoreNative)
        local model = disarmDirectionPrelock.model
        local record = disarmDirectionPrelock.record
        local oldDirection = disarmDirectionPrelock.blockDirection
        if not record then return end

        if restoreNative == true and not disarmPulse.active then
            local restoreDirection = nil
            -- Do not overwrite a Perfect Block direction that is currently
            -- serving the same incoming swing.
            if Settings.PerfectBlock == true and type(PerfectGuardRuntime.override) == "number" then
                restoreDirection = PerfectGuardRuntime.override
            else
                local state = getClientState()
                local nativeTarget = getNativeClosestBlockTarget()
                if nativeTarget then
                    restoreDirection = getNativeCursorDirection(nativeTarget, state, nil)
                end
            end
            if type(restoreDirection) == "number" and restoreDirection ~= oldDirection then
                if sendDirection(restoreDirection) then lastSentDirection = restoreDirection end
            end
        end

        SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_PRELOCK_RELEASED", model, {
            swingDirection = record.direction,
            blockDirection = oldDirection,
            refreshCount = disarmDirectionPrelock.refreshCount,
            reason = reason or "prelock window ended",
            restoredNativeDirection = restoreNative == true,
        }, "info")
        disarmDirectionPrelock.model = nil
        disarmDirectionPrelock.record = nil
        disarmDirectionPrelock.blockDirection = nil
        disarmDirectionPrelock.side = nil
        disarmDirectionPrelock.startedAt = 0
        disarmDirectionPrelock.lastSentAt = 0
        disarmDirectionPrelock.nextSendAt = 0
        disarmDirectionPrelock.refreshCount = 0
        disarmDirectionPrelock.failureLogged = false
    end

    local function maintainAutoDisarmDirectionPrelock(now, serverState, myRoot)
        if disarmPulse.active then return end

        local bestModel, bestInfo, bestRecord, bestDistance, bestImpactAt, bestGate = nil, nil, nil, math.huge, math.huge, nil
        for model, info in pairs(threats) do
            local record = info and info.disarmRecord
            local impactAt = record and tonumber(record.predictedStartAt)
            local lead = impactAt and (impactAt - now) or math.huge
            -- Stage the side-matched direction up to 260ms before EnableTrail.
            -- This gives the native Block module time to become server-confirmed
            -- before the 100ms ManualBlockDisarm window is opened. The ManualBlock
            -- packet still waits for the latency-aware record.sendAt.
            if model and model.Parent and record and not record.sent and not record.skipped
                and impactAt and lead <= 0.260 and lead >= -0.045 then
                local valid, _, distance, gateInfo = getDisarmTargetState(model, serverState, myRoot, record)
                if valid and gateInfo and type(gateInfo.blockDirection) == "number" then
                    if impactAt < bestImpactAt - 0.004
                        or (math.abs(impactAt - bestImpactAt) <= 0.004 and distance < bestDistance) then
                        bestModel, bestInfo, bestRecord = model, info, record
                        bestDistance, bestImpactAt, bestGate = distance, impactAt, gateInfo
                    end
                end
            end
        end

        if not bestModel then
            if disarmDirectionPrelock.record then
                clearAutoDisarmDirectionPrelock("no imminent side-matched target", true)
            end
            return
        end

        if disarmDirectionPrelock.record ~= bestRecord
            or disarmDirectionPrelock.model ~= bestModel
            or disarmDirectionPrelock.blockDirection ~= bestGate.blockDirection then
            if disarmDirectionPrelock.record then
                clearAutoDisarmDirectionPrelock("higher-priority target selected", true)
            end
            disarmDirectionPrelock.model = bestModel
            disarmDirectionPrelock.record = bestRecord
            disarmDirectionPrelock.blockDirection = bestGate.blockDirection
            disarmDirectionPrelock.side = bestGate.side
            disarmDirectionPrelock.startedAt = now
            disarmDirectionPrelock.lastSentAt = 0
            disarmDirectionPrelock.nextSendAt = 0
            disarmDirectionPrelock.refreshCount = 0
            disarmDirectionPrelock.failureLogged = false
        end

        local guardReady, guardReason = ensureAutoDisarmGuard(now, serverState)
        if not guardReady then
            if not bestRecord.prelockGuardWaitLogged then
                bestRecord.prelockGuardWaitLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_PRELOCK_WAIT", bestModel, {
                    swingDirection = bestRecord.direction,
                    selectedSide = bestGate.side,
                    blockDirection = bestGate.blockDirection,
                    distance = bestDistance,
                    predictedStartAt = bestImpactAt,
                    reason = guardReason or "waiting for server-confirmed normal block",
                }, "warning")
            end
            return
        end

        -- Refresh at 45ms, still faster than the game's native 100ms writer.
        -- The final request reasserts the exact cell immediately before the
        -- manual pulse; the wider interval avoids excess remotes during pre-arm.
        if now >= disarmDirectionPrelock.nextSendAt then
            local sent = sendDirection(bestGate.blockDirection)
            if sent then
                lastSentDirection = bestGate.blockDirection
                disarmDirectionPrelock.lastSentAt = now
                disarmDirectionPrelock.nextSendAt = now + 0.045
                disarmDirectionPrelock.refreshCount += 1
                bestRecord.directionPrelocked = true
                bestRecord.directionPrelockLastAt = now
                bestRecord.directionPrelockCount = disarmDirectionPrelock.refreshCount
                bestRecord.directionPrelockLeadMs = (bestImpactAt - now) * 1000
                if not bestRecord.directionPrelockLogged then
                    bestRecord.directionPrelockLogged = true
                    SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_PRELOCKED", bestModel, {
                        swingDirection = bestRecord.direction,
                        selectedSide = bestGate.side,
                        cursorDirection = bestGate.cursorDirection,
                        cursorSource = bestGate.cursorSource,
                        blockDirection = bestGate.blockDirection,
                        distance = bestDistance,
                        predictedStartAt = bestImpactAt,
                        leadMs = (bestImpactAt - now) * 1000,
                        refreshIntervalMs = 45,
                        reason = "server direction staged before the ManualBlock disarm window",
                    }, "success")
                end
            elseif not disarmDirectionPrelock.failureLogged then
                disarmDirectionPrelock.failureLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_PRELOCK_FAILED", bestModel, {
                    swingDirection = bestRecord.direction,
                    selectedSide = bestGate.side,
                    blockDirection = bestGate.blockDirection,
                    reason = "UpdateBlockDirection unavailable during lead-in",
                }, "danger")
                disarmDirectionPrelock.nextSendAt = now + 0.045
            end
        end
    end

    local function beginAutoDisarmPulse(model, info, record, now, serverState, myRoot)
        local state = getClientState()
        local valid, reason, distance, guardContext = getDisarmTargetState(model, serverState, myRoot, record, true)
        if not valid then
            if reason == "attacker not server-confirmed swinging" and not record.serverSwingWaitLogged then
                record.serverSwingWaitLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_SERVER_SWING_WAIT", model, {
                    swingDirection = record.direction,
                    predictedStartAt = record.predictedStartAt,
                    serverSwinging = false,
                    distance = distance,
                    reason = "waiting for the native server Swinging state before opening ManualBlockDisarm",
                }, "info")
            end
            return false, reason
        end
        if record.serverSwingWaitLogged and not record.serverSwingReadyLogged then
            record.serverSwingReadyLogged = true
            SwingDiagnostics.Add("AUTO_DISARM_SERVER_SWING_READY", model, {
                swingDirection = record.direction,
                predictedStartAt = record.predictedStartAt,
                serverSwinging = guardContext and guardContext.serverSwinging or "unknown",
                distance = distance,
                reason = "server Swinging became active; disarm pulse is eligible",
            }, "success")
        end

        local guardReady, guardReason = ensureAutoDisarmGuard(now, serverState)
        if not guardReady then return false, guardReason or "waiting for regular block" end

        local swingDirection = record.direction
        SwingDiagnostics.Add("AUTO_DISARM_ATTEMPT", model, {
            swingDirection = swingDirection,
            selectedSide = guardContext and guardContext.side or "none",
            nativeCursorDirection = guardContext and guardContext.cursorDirection or "none",
            cursorSource = guardContext and guardContext.cursorSource or "unknown",
            nativeTargetSource = guardContext and guardContext.nativeTargetSource or "unknown",
            predictedStartAt = record.predictedStartAt,
            sendAt = record.sendAt,
            retryCount = record.retryCount or 0,
            distance = distance,
            targetDisarmed = model:GetAttribute("Disarmed"),
            serverSwinging = guardContext and guardContext.serverSwinging or "unknown",
            serverBlocking = guardContext and guardContext.serverBlocking or "unknown",
        })
        local blockChoices = ValidBlockDirections[swingDirection]
        local blockDirection = guardContext and guardContext.blockDirection or nil
        local manualDirection = ManualDirectionForSwing[swingDirection]
        local blockDirectionValid = false
        if blockChoices and blockDirection ~= nil then
            for _, candidateDirection in ipairs(blockChoices) do
                if candidateDirection == blockDirection then
                    blockDirectionValid = true
                    break
                end
            end
        end
        if not blockDirectionValid or manualDirection == nil then
            return false, "side-matched direction is not in the server matrix"
        end

        -- A held manual block normally writes the movement direction every
        -- 100ms. Temporarily stop that writer so it cannot overwrite the exact
        -- side-matched manual direction while the Disarm window is active.
        local nativeManualSuspended = false
        if state and state.mblocking == true then
            local paused, pauseResult = pauseNativeManualBlockForDisarm(state, model, "pulse-start")
            if not paused then
                return false, tostring(pauseResult)
            end
            nativeManualSuspended = pauseResult == true
            disarmPulse.nativeManualBlockSuspended = nativeManualSuspended
        else
            disarmPulse.nativeManualBlockSuspended = false
        end

        -- Order is deliberate: establish the server-accepted perfect-block
        -- direction first, then open the matching 100ms manual-block pulse.
        local prelockActive = disarmDirectionPrelock.record == record
            and disarmDirectionPrelock.model == model
            and disarmDirectionPrelock.blockDirection == blockDirection
            and disarmDirectionPrelock.lastSentAt > 0
            and (now - disarmDirectionPrelock.lastSentAt) <= 0.055
        -- Keep the final exact direction write, but it is now preceded by a
        -- short lead-in series. If the two different RemoteEvents are processed
        -- on adjacent server callbacks, the earlier prelock still holds the
        -- correct block cell when ManualBlockDisarm is evaluated.
        local blockSent = sendDirection(blockDirection)
        if not blockSent then
            SwingDiagnostics.Add("AUTO_DISARM_SEND_FAILED", model, {
                swingDirection = swingDirection,
                selectedSide = guardContext and guardContext.side or "none",
                blockDirection = blockDirection,
                manualDirection = manualDirection,
                failedRemote = "UpdateBlockDirection",
                reason = "remote unavailable or FireServer failed",
                prelockActive = prelockActive,
            }, "danger")
            if nativeManualSuspended then
                stopAutoDisarmPulse("UpdateBlockDirection failed · native manual block restored")
            end
            return false, "UpdateBlockDirection unavailable"
        end
        lastSentDirection = blockDirection
        local manualSent = sendManualBlockDirection(manualDirection)
        if not manualSent then
            restoreNativeDirectionAfterDisarmFailure(model, "UpdateManualBlock failed")
            clearAutoDisarmDirectionPrelock("ManualBlock remote failed", false)
            SwingDiagnostics.Add("AUTO_DISARM_SEND_FAILED", model, {
                swingDirection = swingDirection,
                selectedSide = guardContext and guardContext.side or "none",
                blockDirection = blockDirection,
                manualDirection = manualDirection,
                failedRemote = "UpdateManualBlock",
                reason = "manual direction remote unavailable or FireServer failed",
            }, "danger")
            if nativeManualSuspended then
                stopAutoDisarmPulse("UpdateManualBlock failed · native manual block restored")
            end
            return false, "UpdateManualBlock unavailable"
        end

        local predictedStart = tonumber(record.predictedStartAt) or now
        local activeUntil = record.fallback and (now + 0.34) or (predictedStart + 0.62)
        activeUntil = math.max(activeUntil, now + 0.20)

        record.sent = true
        record.sentAt = now
        record.preDisarmed = false
        record.blockSent = true
        record.manualSent = true
        record.pulseCount = 1
        record.activeUntil = activeUntil
        record.expiresAt = activeUntil + 1.6
        record.retryCount = (record.retryCount or 0) + 1
        info.disarmSent = true
        info.disarmSentAt = now
        info.preDisarmed = false
        info.expires = math.max(info.expires or 0, record.expiresAt)

        autoDisarmAttemptCount += 1
        record.guardSide = guardContext and guardContext.side or record.guardSide
        record.guardBlockDirection = blockDirection
        record.guardCursorDirection = guardContext and guardContext.cursorDirection or record.guardCursorDirection
        record.guardCursorSource = guardContext and guardContext.cursorSource or record.guardCursorSource
        autoDisarmGuardReleaseAt = math.max(autoDisarmGuardReleaseAt, activeUntil + 0.16)
        autoDisarmLockedDirection = blockDirection
        autoDisarmDirectionLockUntil = activeUntil
        autoDisarmDirectionNextSendAt = now + 0.025

        disarmPulse.active = true
        disarmPulse.phase = "on"
        disarmPulse.model = model
        disarmPulse.record = record
        disarmPulse.blockDirection = blockDirection
        disarmPulse.manualDirection = manualDirection
        disarmPulse.lastManualSentAt = now
        local _, pulseInterval, cooldownSafetyMs = getAutoDisarmPulseTimings()
        disarmPulse.nextAt = now + pulseInterval
        disarmPulse.cooldownSafetyMarginMs = cooldownSafetyMs
        disarmPulse.singleAttemptLatencyLimited = pulseInterval > 0.5
        disarmPulse.endAt = activeUntil
        disarmPulse.pulseCount = 1
        disarmPulse.cancelCooldown = true
        armAutoDisarmPulseWindow(now)

        setDisarmStatus("ACTIVE · " .. tostring(model.Name) .. " · pulse 1 · waiting for server disarm")
        SwingDiagnostics.Add("AUTO_DISARM_REQUEST_SENT", model, {
            swingDirection = swingDirection,
            selectedSide = guardContext and guardContext.side or "none",
            cursorDirection = guardContext and guardContext.cursorDirection or "none",
            cursorSource = guardContext and guardContext.cursorSource or "unknown",
            blockDirection = blockDirection,
            manualDirection = manualDirection,
            sendTime = now,
            predictedStartAt = predictedStart,
            msFromPredictedStart = (now - predictedStart) * 1000,
            oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
            pulseWindowMs = (activeUntil - now) * 1000,
            distance = distance,
            normalBlockReady = true,
            serverSwinging = guardContext and guardContext.serverSwinging or "unknown",
            serverBlocking = guardContext and guardContext.serverBlocking or "unknown",
            directionPrelocked = prelockActive,
            directionPrelockLeadMs = record.directionPrelockLeadMs or "none",
            directionPrelockRefreshCount = record.directionPrelockCount or 0,
            cooldownSafetyMarginMs = cooldownSafetyMs,
            pulseReleaseMs = disarmPulse.releaseDelay or "pending",
            pulseIntervalMs = pulseInterval * 1000,
            latencyLimitedSingleAttempt = disarmPulse.singleAttemptLatencyLimited == true,
        }, "success")
        if disarmPulse.singleAttemptLatencyLimited then
            SwingDiagnostics.Add("AUTO_DISARM_LATENCY_LIMITED", model, {
                swingDirection = swingDirection,
                oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                cooldownSafetyMarginMs = cooldownSafetyMs,
                pulseReleaseMs = (disarmPulse.releaseDelay or 0) * 1000,
                reason = "reset cannot be guaranteed before the server 100ms cooldown callback; repeated pulses suppressed",
            }, "warning")
        end
        -- The active pulse now owns and refreshes this direction itself.
        clearAutoDisarmDirectionPrelock("manual pulse started", false)
        SwingDiagnostics.Add("AUTO_DISARM_PULSE_STARTED", model, {
            swingDirection = swingDirection,
            selectedSide = guardContext and guardContext.side or "none",
            nativeCursorDirection = guardContext and guardContext.cursorDirection or "none",
            cursorSource = guardContext and guardContext.cursorSource or "unknown",
            blockDirection = blockDirection,
            manualDirection = manualDirection,
            predictedStartAt = predictedStart,
            activeUntil = activeUntil,
            pulseIntervalMs = (disarmPulse.nextAt - now) * 1000,
            pulseReleaseMs = (disarmPulse.releaseDelay or 0) * 1000,
        }, "warning")
        logEvent("Auto Disarm pulse started on " .. tostring(model.Name)
            .. " · swing " .. tostring(swingDirection)
            .. " · perfect dir " .. tostring(blockDirection)
            .. " · manual dir " .. tostring(manualDirection), "success")
        return true
    end

    local lastNativeTargetWaitLogAt = 0
    local lastNativeTargetStatus = ""

    processAutoDisarmQueue = function(now)
        if Settings.AutoDisarm ~= true or not alive then
            if disarmPulse.active then stopAutoDisarmPulse("OFF") end
            if disarmDirectionPrelock.record then
                clearAutoDisarmDirectionPrelock("Auto Disarm disabled", true)
            end
            autoDisarmLockedDirection = nil
            autoDisarmDirectionLockUntil = 0
            return
        end

        local serverState = getSaberModule("ServerState")
        local myRoot = getRoot(getCharacter())

        -- Confirm from the replicated server attribute. A local pulse is never
        -- counted as a successful disarm until the target actually becomes
        -- Disarmed on the server.
        for model, info in pairs(threats) do
            if not model or not model.Parent then
                if disarmPulse.active and disarmPulse.model == model then
                    stopAutoDisarmPulse("target left · pulse stopped")
                end
                threats[model] = nil
            else
                local record = info.disarmRecord
                if record then
                    if record.sent and not record.confirmed and model:GetAttribute("Disarmed") == true
                        and record.preDisarmed == false and confirmAutoDisarm then
                        confirmAutoDisarm(model, record, now, "heartbeat attribute check")
                    end

                    if not record.sent and not record.skipped and record.track then
                        local withinInitialProbe = record.awaitingStartMarker == true
                            and now <= (record.timingProbeUntil or 0)
                        local refreshingAnimationKeyframe = record.hasFuturePrediction == true
                            and record.predictionLocked ~= true
                            and (record.predictionSource == "animation-keyframe"
                                or record.predictionSource == "animation-keyframe-retry")
                        if withinInitialProbe or refreshingAnimationKeyframe then
                            local predictedAnimationStartAt, remaining, validTiming = readSwingStartTiming(record.track, now)
                            if validTiming then
                                local profile = getAutoDisarmTimingProfile(model, record.animationId, record.direction, false)
                                local keyframeOffset = profile and profile.keyframeToEnableTrail or 0
                                local predictedEnableTrailAt = predictedAnimationStartAt + keyframeOffset
                                local firstRecovery = record.keyframeAvailable ~= true
                                    or record.predictionSource ~= "animation-keyframe"
                                record.predictedAnimationStartAt = predictedAnimationStartAt
                                record.predictedStartAt = predictedEnableTrailAt
                                record.sendAt = math.max(now,
                                    predictedEnableTrailAt - getAutoDisarmOneWayLatency() - 0.012)
                                record.expiresAt = predictedEnableTrailAt + 0.24
                                record.keyframeAvailable = true
                                record.hasFuturePrediction = predictedEnableTrailAt > now + 0.008
                                record.predictionLocked = false
                                record.predictionSource = "animation-keyframe-retry"
                                if firstRecovery and not record.timingRecoveredLogged then
                                    record.timingRecoveredLogged = true
                                    SwingDiagnostics.Add("AUTO_DISARM_TIMING_RECOVERED", model, {
                                        swingDirection = record.direction,
                                        animationId = record.animationId or "unknown",
                                        predictedAnimationStartAt = predictedAnimationStartAt,
                                        predictedEnableTrailAt = predictedEnableTrailAt,
                                        sendAt = record.sendAt,
                                        remainingMs = (remaining or 0) * 1000,
                                        keyframeToEnableTrailOffsetMs = keyframeOffset * 1000,
                                        oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
                                        reason = "Start keyframe timing became readable after AnimationPlayed",
                                    }, "success")
                                end
                            end
                        end
                    end

                    if not record.sent and not record.skipped and now > (record.expiresAt or 0) then
                        record.skipped = true
                        record.skipReason = "predicted swing window expired"
                        SwingDiagnostics.Add("AUTO_DISARM_SKIPPED", model, {
                            swingDirection = record.direction,
                            reason = record.skipReason,
                            predictedStartAt = record.predictedStartAt,
                            sendAt = record.sendAt,
                            expiresAt = record.expiresAt,
                        }, "warning")
                    end
                    if record.sent and not record.confirmed and now > (record.expiresAt or 0)
                        and not record.confirmationExpired then
                        record.confirmationExpired = true
                        SwingDiagnostics.Add("AUTO_DISARM_CONFIRMATION_TIMEOUT", model, {
                            swingDirection = record.direction,
                            selectedSide = record.guardSide or "unknown",
                            blockDirection = record.guardBlockDirection or "unknown",
                            manualDirection = ManualDirectionForSwing[record.direction] or "unknown",
                            pulseCount = record.pulseCount or 0,
                            sentAt = record.sentAt or "unknown",
                            lastPulseAt = record.lastPulseAt or "unknown",
                            expiredAt = now,
                            reason = "target did not replicate Disarmed=true before confirmation timeout",
                        }, "warning")
                    end
                end
            end
        end

        -- Stage the matching Perfect Block direction before the short manual
        -- disarm pulse. This runs even while record.sendAt is still in the
        -- future; the previous implementation waited until the final frame.
        if not disarmPulse.active then
            maintainAutoDisarmDirectionPrelock(now, serverState, myRoot)
        end

        -- Revalidate the native target and cursor side BEFORE reasserting the
        -- locked direction. If aim/target changed, stop the pulse first so an
        -- old direction is never sent for a newly selected opponent.
        if disarmPulse.active then
            local activeModel = disarmPulse.model
            local activeRecord = disarmPulse.record
            local activeValid, activeReason, activeDistance, activeGate = getDisarmTargetState(
                activeModel, serverState, myRoot, activeRecord, true
            )
            if not activeValid then
                SwingDiagnostics.Add("AUTO_DISARM_PULSE_ABORTED", activeModel, {
                    swingDirection = activeRecord and activeRecord.direction or "unknown",
                    reason = activeReason or "active pulse target gate failed",
                    distance = activeDistance,
                    selectedSide = activeGate and activeGate.side or "none",
                    cursorDirection = activeGate and activeGate.cursorDirection or "none",
                    nativeTarget = activeGate and activeGate.nativeTarget or "none",
                }, "warning")
                stopAutoDisarmPulse("pulse stopped · " .. tostring(activeReason or "target/side changed"))
            end
        end

        -- Maintain the chosen regular BlockDirection continuously during the
        -- incoming swing. The game's cursor tracker otherwise rewrites it every
        -- 100ms, which can invalidate the paired manual-block direction.
        if disarmPulse.active and autoDisarmLockedDirection
            and now < autoDisarmDirectionLockUntil and now >= autoDisarmDirectionNextSendAt then
            if sendDirection(autoDisarmLockedDirection) then
                lastSentDirection = autoDisarmLockedDirection
                disarmPulse.directionRefreshFailureLogged = false
            else
                if not disarmPulse.directionRefreshFailureLogged then
                    disarmPulse.directionRefreshFailureLogged = true
                    SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_REFRESH_FAILED", disarmPulse.model, {
                        swingDirection = disarmPulse.record and disarmPulse.record.direction or "unknown",
                        blockDirection = autoDisarmLockedDirection,
                        reason = "UpdateBlockDirection failed during active pulse",
                    }, "danger")
                end
                stopAutoDisarmPulse("block direction refresh failed · pulse stopped")
            end
            autoDisarmDirectionNextSendAt = now + 0.032
        elseif now >= autoDisarmDirectionLockUntil then
            autoDisarmLockedDirection = nil
        end

        -- Repeated pulse scheduler: release before the server's 100ms cooldown
        -- callback using a latency-aware delay, then re-arm only after that
        -- callback has passed. This keeps ManualBlockDisarm available through
        -- the active swing without racing the server's cooldown boundary.
        if disarmPulse.active then
            local model = disarmPulse.model
            local record = disarmPulse.record
            local currentInfo = model and threats[model]
            -- EnableTrail refreshes the threat table for the SAME AnimationTrack.
            -- Table identity is therefore unstable; the disarmRecord is the
            -- stable identity for one swing. Stop only when that record changed.
            if not model or not model.Parent or not record or record.confirmed
                or now >= disarmPulse.endAt or not currentInfo
                or currentInfo.disarmRecord ~= record then
                stopAutoDisarmPulse(record and record.confirmed and "server confirmed" or "swing window complete")
            else
                local state = getClientState()
                local manualBlockReady = true
                local manualBlockPauseReason = nil
                if state and state.mblocking == true then
                    local paused, pauseResult = pauseNativeManualBlockForDisarm(
                        state, model, "active-pulse")
                    if paused then
                        if pauseResult == true then
                            disarmPulse.nativeManualBlockSuspended = true
                        end
                    else
                        manualBlockReady = false
                        manualBlockPauseReason = pauseResult
                    end
                end
                if not manualBlockReady then
                    stopAutoDisarmPulse("native ManualBlock pause failed · " .. tostring(manualBlockPauseReason))
                else
                    local targetValid, targetReason = getDisarmTargetState(model, serverState, myRoot, record, true)
                    if not targetValid then
                        stopAutoDisarmPulse("pulse stopped · " .. tostring(targetReason))
                    elseif disarmPulse.phase == "on" and now >= disarmPulse.releaseAt then
                        if sendManualBlockDirection(-1) then
                            disarmPulse.phase = "off"
                        else
                            stopAutoDisarmPulse("manual reset failed · pulse stopped")
                        end
                    elseif disarmPulse.phase == "off" and now >= disarmPulse.nextAt then
                        if now >= disarmPulse.endAt then
                            stopAutoDisarmPulse("swing window complete")
                        else
                            local guardReady, guardReason = ensureAutoDisarmGuard(now, serverState)
                            local blockSent = guardReady and sendDirection(disarmPulse.blockDirection)
                            if blockSent then lastSentDirection = disarmPulse.blockDirection end
                            local manualSent = blockSent and sendManualBlockDirection(disarmPulse.manualDirection)
                            if manualSent then
                                record.lastPulseRetryReason = nil
                                disarmPulse.lastManualSentAt = now
                                disarmPulse.phase = "on"
                                local _, pulseInterval = getAutoDisarmPulseTimings()
                                disarmPulse.nextAt = now + pulseInterval
                                armAutoDisarmPulseWindow(now)
                                disarmPulse.pulseCount += 1
                                SwingDiagnostics.Add("AUTO_DISARM_MANUAL_PULSE_SENT", model, {
                                    swingDirection = record.direction,
                                    blockDirection = disarmPulse.blockDirection,
                                    manualDirection = disarmPulse.manualDirection,
                                    pulseCount = disarmPulse.pulseCount,
                                    sendTime = now,
                                    releaseAt = disarmPulse.releaseAt,
                                    releaseDelayMs = (disarmPulse.releaseDelay or 0) * 1000,
                                    pulseIntervalMs = pulseInterval * 1000,
                                    nextPulseAt = disarmPulse.nextAt,
                                })
                                record.pulseCount = disarmPulse.pulseCount
                                record.lastPulseAt = now
                                autoDisarmDirectionLockUntil = disarmPulse.endAt
                                autoDisarmGuardReleaseAt = math.max(autoDisarmGuardReleaseAt, disarmPulse.endAt + 0.16)
                                setDisarmStatus("ACTIVE · " .. tostring(model.Name) .. " · pulse "
                                    .. tostring(disarmPulse.pulseCount) .. " · waiting for server disarm")
                            else
                                local retryReason = not guardReady and (guardReason or "normal block not ready")
                                    or (not blockSent and "UpdateBlockDirection failed")
                                    or "UpdateManualBlock failed"
                                if record.lastPulseRetryReason ~= retryReason then
                                    record.lastPulseRetryReason = retryReason
                                    SwingDiagnostics.Add("AUTO_DISARM_PULSE_RETRY_BLOCKED", model, {
                                        swingDirection = record.direction,
                                        pulseCount = disarmPulse.pulseCount,
                                        blockDirection = disarmPulse.blockDirection,
                                        manualDirection = disarmPulse.manualDirection,
                                        reason = retryReason,
                                    }, "warning")
                                end
                                disarmPulse.nextAt = now + 0.020
                                if not guardReady then
                                    setDisarmStatus("retrying guard · " .. tostring(model.Name))
                                end
                            end
                        end
                    end
                end
            end
            return
        end

        -- When multiple attackers are winding up, choose the next impact first;
        -- distance is the tie-breaker. The server has one BlockDirection and one
        -- ManualBlockDirection, so cycling random targets in pairs is worse.
        local bestModel, bestInfo, bestRecord, bestDistance = nil, nil, nil, math.huge
        local bestImpactAt = math.huge
        for model, info in pairs(threats) do
            local record = info and info.disarmRecord
            if model and model.Parent and record and not record.sent and not record.skipped
                and now >= (record.sendAt or math.huge) then
                local valid, reason, distance, gateInfo = getDisarmTargetState(model, serverState, myRoot, record)
                local impactAt = tonumber(record.predictedStartAt) or tonumber(record.createdAt) or now
                if valid then
                    if gateInfo and (record.lastGateSide ~= gateInfo.side
                        or record.lastGateCursorDirection ~= gateInfo.cursorDirection
                        or record.lastGateBlockDirection ~= gateInfo.blockDirection) then
                        record.lastGateSide = gateInfo.side
                        record.lastGateCursorDirection = gateInfo.cursorDirection
                        record.lastGateBlockDirection = gateInfo.blockDirection
                        SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_MATCH", model, {
                            swingDirection = record.direction,
                            selectedSide = gateInfo.side,
                            nativeCursorDirection = gateInfo.cursorDirection,
                            cursorSource = gateInfo.cursorSource,
                            blockDirection = gateInfo.blockDirection,
                            nativeTargetSource = gateInfo.nativeTargetSource,
                            result = "eligible for side-matched disarm",
                        })
                    end
                    if impactAt < bestImpactAt - 0.004
                        or (math.abs(impactAt - bestImpactAt) <= 0.004 and distance < bestDistance) then
                        bestModel, bestInfo, bestRecord = model, info, record
                        bestDistance, bestImpactAt = distance, impactAt
                    end
                elseif (reason == "not native cursor target"
                    or reason == "no left/right cursor sector"
                    or reason == "swing outside selected cursor side"
                    or reason == "outside disarm range"
                    or reason == "attacker is blocking") and now <= impactAt + 0.12 then
                    -- Target and cursor gates can change while the attack is still
                    -- entering its hit window. Re-check briefly instead of marking
                    -- the whole swing permanently skipped on the first frame.
                    if record.lastGateWaitReason ~= reason then
                        record.lastGateWaitReason = reason
                        SwingDiagnostics.Add("AUTO_DISARM_GATE_WAIT", model, {
                            swingDirection = record.direction,
                            reason = reason,
                            selectedSide = gateInfo and gateInfo.side or record.guardSide or "none",
                            nativeCursorDirection = gateInfo and gateInfo.cursorDirection
                                or record.guardCursorDirection or "none",
                            cursorSource = gateInfo and gateInfo.cursorSource
                                or record.guardCursorSource or "unknown",
                            nativeTarget = gateInfo and gateInfo.nativeTarget or "unknown",
                            nativeTargetSource = gateInfo and gateInfo.nativeTargetSource or "unknown",
                            distance = distance,
                            predictedStartAt = record.predictedStartAt,
                            retryWindowEndsAt = impactAt + 0.12,
                        }, "info")
                    end
                    record.sendAt = now + 0.014
                elseif reason == "not native cursor target"
                    or reason == "no left/right cursor sector"
                    or reason == "swing outside selected cursor side" then
                    record.skipped = true
                    record.skipReason = reason
                    SwingDiagnostics.Add("AUTO_DISARM_DIRECTION_SKIP", model, {
                        swingDirection = record.direction,
                        reason = reason,
                        selectedSide = gateInfo and gateInfo.side or "none",
                        nativeCursorDirection = gateInfo and gateInfo.cursorDirection or "none",
                        cursorSource = gateInfo and gateInfo.cursorSource or "unknown",
                        nativeTarget = gateInfo and gateInfo.nativeTarget or "none",
                        nativeTargetSource = gateInfo and gateInfo.nativeTargetSource or "unknown",
                        predictedStartAt = record.predictedStartAt,
                        distance = distance,
                    }, "warning")
                elseif reason == "already disarmed" then
                    record.skipped = true
                    record.skipReason = reason
                    SwingDiagnostics.Add("AUTO_DISARM_SKIPPED", model, {
                        swingDirection = record.direction,
                        reason = reason,
                        predictedStartAt = record.predictedStartAt,
                        distance = distance,
                    }, "warning")
                elseif reason == "outside disarm range" then
                    record.skipped = true
                    record.skipReason = reason
                    SwingDiagnostics.Add("AUTO_DISARM_SKIPPED", model, {
                        swingDirection = record.direction,
                        reason = reason,
                        predictedStartAt = record.predictedStartAt,
                        distance = distance,
                    }, "warning")
                elseif now > impactAt + 0.12 then
                    record.skipped = true
                    record.skipReason = reason or "target no longer eligible"
                    SwingDiagnostics.Add("AUTO_DISARM_SKIPPED", model, {
                        swingDirection = record.direction,
                        reason = record.skipReason,
                        predictedStartAt = record.predictedStartAt,
                        distance = distance,
                    }, "warning")
                else
                    record.sendAt = now + 0.014
                end
            end
        end

        if bestModel and bestInfo and bestRecord then
            if not bestRecord.selectionLogged then
                bestRecord.selectionLogged = true
                SwingDiagnostics.Add("AUTO_DISARM_TARGET_SELECTED", bestModel, {
                    swingDirection = bestRecord.direction,
                    selectedSide = bestRecord.guardSide or "unknown",
                    cursorDirection = bestRecord.guardCursorDirection or "unknown",
                    blockDirection = bestRecord.guardBlockDirection or "unknown",
                    distance = bestDistance,
                    predictedStartAt = bestRecord.predictedStartAt,
                    timeToImpactMs = (bestImpactAt - now) * 1000,
                    selectionPolicy = "earliest eligible impact; native cursor target only",
                })
            end
            local started, reason = beginAutoDisarmPulse(bestModel, bestInfo, bestRecord, now, serverState, myRoot)
            if not started then
                local impactAt = tonumber(bestRecord.predictedStartAt) or now
                if bestRecord.lastLoggedRetryReason ~= reason then
                    bestRecord.lastLoggedRetryReason = reason
                    SwingDiagnostics.Add("AUTO_DISARM_RETRY_BLOCKED", bestModel, {
                        swingDirection = bestRecord.direction,
                        reason = reason or "unknown",
                        retryCount = bestRecord.retryCount or 0,
                        predictedStartAt = bestRecord.predictedStartAt,
                        sendAt = bestRecord.sendAt,
                    }, "warning")
                end
                if now <= impactAt + 0.12 then
                    bestRecord.sendAt = now + 0.012
                    bestRecord.retryCount = (bestRecord.retryCount or 0) + 1
                    bestRecord.skipReason = reason
                else
                    bestRecord.skipped = true
                    bestRecord.skipReason = reason or "pulse could not be started"
                    setDisarmStatus("WAITING · " .. tostring(bestRecord.skipReason))
                end
            end
        elseif not disarmPulse.active then
            local nativeTarget, targetSource = getNativeClosestBlockTarget()
            if nativeTarget then
                local status = "armed · watching " .. tostring(nativeTarget.Name)
                if lastNativeTargetStatus ~= status then
                    lastNativeTargetStatus = status
                    setDisarmStatus(status)
                end
            else
                local status = "armed · aim at an opponent within 20 studs and the front arc"
                if lastNativeTargetStatus ~= status then
                    lastNativeTargetStatus = status
                    setDisarmStatus(status)
                end
                if now - lastNativeTargetWaitLogAt >= 2.0 then
                    lastNativeTargetWaitLogAt = now
                    SwingDiagnostics.Add("AUTO_DISARM_WAITING_FOR_NATIVE_TARGET", nil, {
                        nativeTarget = "none",
                        nativeTargetSource = targetSource or "unknown",
                        nativeRange = 20,
                        reason = "no hittable opponent currently selected by the native block target finder",
                    }, "info")
                end
            end
        end
    end

    local function clearOverride()
        if PerfectGuardRuntime.override ~= nil then
            local restoreDirection = nil
            local state = getClientState()
            pcall(function()
                restoreDirection = state and state.directionCache
            end)
            -- A nil UpdateBlockDirection explicitly clears the server's block
            -- direction. When ClientState is unavailable, do NOT send nil:
            -- leave the last valid direction in place until the game's native
            -- 0.1s updater supplies its own cursor direction.
            if type(restoreDirection) ~= "number" then
                local nativeTarget = getNativeClosestBlockTarget()
                if nativeTarget then
                    restoreDirection = getNativeCursorDirection(nativeTarget, nil, nil)
                end
            end
            -- If the native game has no valid target / cursor sector, nil is
            -- the correct clear value. Otherwise restore the exact current
            -- native cursor direction, never a stale direction from another dummy.
            sendDirection(type(restoreDirection) == "number" and restoreDirection or nil)
        end
        PerfectGuardRuntime.override = nil
        PerfectGuardRuntime.activeRecord = nil
        PerfectGuardRuntime.nextSendAt = 0
        PerfectGuardRuntime.restoreAt = 0
    end

    local function processPerfectBlockSideGuard(now)
        for model, info in pairs(threats) do
            local record = info and info.perfectBlockRecord
            if model and record and now > (record.endAt or math.huge) and not record.windowEndLogged then
                record.windowEndLogged = true
                SwingDiagnostics.Add("PERFECT_BLOCK_WINDOW_ENDED", model, {
                    swingDirection = record.direction,
                    swingName = PerfectGuardSwingNames[record.direction] or tostring(record.direction),
                    selectedSide = record.guardSide or "none",
                    directionSent = record.sent == true,
                    serverConfirmed = record.serverConfirmed == true,
                    blockDirection = PerfectGuardRuntime.activeRecord == record
                        and PerfectGuardRuntime.override or "unknown",
                    predictedStartAt = record.predictedStartAt,
                    sendAt = record.sendAt,
                    endAt = record.endAt,
                    result = record.serverConfirmed and "SERVER_CONFIRMED"
                        or (record.sent and "SENT_NO_CONFIRMATION" or "NO_DIRECTION_SENT"),
                }, record.serverConfirmed and "success" or (record.sent and "warning" or "info"))
            end
        end
        if Settings.PerfectBlock ~= true then
            if not (disarmPulse.active or (autoDisarmLockedDirection ~= nil and now < (autoDisarmDirectionLockUntil or 0))) then
                clearOverride()
            else
                -- Auto Disarm owns BlockDirection until its manual pulse is over.
                PerfectGuardRuntime.override = nil
                PerfectGuardRuntime.activeRecord = nil
            end
            return
        end
        if not localPlayerIsBlocking() then
            PerfectGuardRuntime.side = nil
            PerfectGuardRuntime.sideAt = 0
            PerfectGuardRuntime.sideModel = nil
            for model, info in pairs(threats) do
                local record = info and info.perfectBlockRecord
                if model and record and not record.waitingBlockLogged and now <= (record.endAt or 0) then
                    record.waitingBlockLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_NOT_ACTIVE", model, {
                        swingDirection = record.direction,
                        reason = "local player is not blocking",
                        predictedStartAt = record.predictedStartAt,
                        sendAt = record.sendAt,
                        clientBlocking = false,
                    }, "warning")
                end
            end
            if not (disarmPulse.active or (autoDisarmLockedDirection ~= nil and now < (autoDisarmDirectionLockUntil or 0))) then
                clearOverride()
            end
            return
        end
        if type(ENV.BerkshaIsMatchActive) ~= "function" or not ENV.BerkshaIsMatchActive() then
            for model, info in pairs(threats) do
                local record = info and info.perfectBlockRecord
                if model and record and not record.matchSkipLogged then
                    record.matchSkipLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_NOT_ACTIVE", model, {
                        swingDirection = record.direction,
                        reason = "match is not active",
                        predictedStartAt = record.predictedStartAt,
                    }, "warning")
                end
            end
            clearOverride()
            return
        end

        -- Auto Disarm has priority: it must keep its paired BlockDirection and
        -- ManualBlockDirection values stable through its 100ms server window.
        if disarmPulse.active or (autoDisarmLockedDirection ~= nil and now < (autoDisarmDirectionLockUntil or 0)) then
            PerfectGuardRuntime.override = nil
            PerfectGuardRuntime.activeRecord = nil
            return
        end

        local clientState = getClientState()
        local cachedNativeDirection = nil
        pcall(function() cachedNativeDirection = clientState and clientState.directionCache end)

        -- Match the game's BlockDirectionCalc target arbitration exactly:
        -- FindClosestCharacter chooses one living, hittable character within
        -- 20 studs and a 90-degree front cone. Do not serialize every animated
        -- dummy by animation timestamp; that caused later swings to be handled
        -- hundreds of milliseconds late even when a closer target was in front.
        local nativeTarget, nativeTargetSource = getNativeClosestBlockTarget()
        local bestRecord = nil
        if nativeTarget and nativeTarget.Parent then
            local targetInfo = threats[nativeTarget]
            local record = targetInfo and targetInfo.perfectBlockRecord
            if record and record.approved and now <= (record.endAt or 0) then
                bestRecord = record
            end
        end

        if not bestRecord then
            if PerfectGuardRuntime.activeRecord ~= nil or PerfectGuardRuntime.override ~= nil then
                clearOverride()
            end
            if now >= PerfectGuardRuntime.lastDiagAt then
                PerfectGuardRuntime.lastDiagAt = now + 0.25
                SwingDiagnostics.Add("PERFECT_BLOCK_NATIVE_TARGET_GATE", nativeTarget, {
                    targetSource = nativeTargetSource or "none",
                    targetHasSwingRecord = nativeTarget and (threats[nativeTarget] ~= nil) or false,
                    result = nativeTarget and "native target has no active mapped swing" or "no native block target in front cone",
                    selection = "native FindClosestCharacter; radius 20; front cone 90 degrees",
                })
            end
            return
        end
        if not bestRecord.targetSelectedLogged then
            bestRecord.targetSelectedLogged = true
            SwingDiagnostics.Add("PERFECT_BLOCK_TARGET_SELECTED", bestRecord.model, {
                swingDirection = bestRecord.direction,
                swingName = PerfectGuardSwingNames[bestRecord.direction] or tostring(bestRecord.direction),
                predictedStartAt = bestRecord.predictedStartAt,
                sendAt = bestRecord.sendAt,
                endAt = bestRecord.endAt,
                approved = bestRecord.approved,
                keyframeAvailable = bestRecord.keyframeAvailable,
                awaitingStartMarker = bestRecord.awaitingStartMarker == true,
                nativeTargetSource = nativeTargetSource or "unknown",
            })
        end
        if bestRecord.awaitingStartMarker == true then
            if PerfectGuardRuntime.activeRecord ~= nil and PerfectGuardRuntime.activeRecord ~= bestRecord then
                clearOverride()
            end
            if not bestRecord.waitingStartMarkerLogged then
                bestRecord.waitingStartMarkerLogged = true
                SwingDiagnostics.Add("PERFECT_BLOCK_WAITING_FOR_START_MARKER", bestRecord.model, {
                    swingDirection = bestRecord.direction,
                    reason = "native keyframe time unavailable before playback; waiting for KeyframeReached Start",
                    trackLength = bestRecord.track and bestRecord.track.Length or "unknown",
                })
            end
            return
        end

        if now < (bestRecord.sendAt or now) then
            if not bestRecord.waitingPredictionLogged then
                bestRecord.waitingPredictionLogged = true
                SwingDiagnostics.Add("PERFECT_BLOCK_WAITING_FOR_SEND_WINDOW", bestRecord.model, {
                    swingDirection = bestRecord.direction,
                    waitMs = ((bestRecord.sendAt or now) - now) * 1000,
                    predictedStartAt = bestRecord.predictedStartAt,
                })
            end
            clearOverride()
            return
        end

        if not bestRecord.guardSide then
            local nativeDirection, cursorSource = getNativeCursorDirection(bestRecord.model, clientState, cachedNativeDirection)
            PerfectGuardRuntime.lastCursorDirection = nativeDirection
            PerfectGuardRuntime.lastCursorSource = cursorSource
            PerfectGuardRuntime.lastCursorAt = now
            if type(nativeDirection) == "number" then
                -- Exact native CacheAndSendDirection values: right arc 6..11;
                -- left arc 1..4 and 12..13. Value 5 is a vertical cursor sector
                -- and contains no left/right information.
                if nativeDirection >= 6 and nativeDirection <= 11 then
                    PerfectGuardRuntime.side = "right"
                    PerfectGuardRuntime.sideAt = now
                    PerfectGuardRuntime.sideModel = bestRecord.model
                elseif nativeDirection == 1 or nativeDirection == 2 or nativeDirection == 3
                    or nativeDirection == 4 or nativeDirection == 12 or nativeDirection == 13 then
                    PerfectGuardRuntime.side = "left"
                    PerfectGuardRuntime.sideAt = now
                    PerfectGuardRuntime.sideModel = bestRecord.model
                elseif nativeDirection == 5 then
                    PerfectGuardRuntime.side = nil
                    PerfectGuardRuntime.sideAt = 0
                    PerfectGuardRuntime.sideModel = nil
                end
            end
            if PerfectGuardRuntime.side and
                (PerfectGuardRuntime.sideModel ~= bestRecord.model
                    or now - (PerfectGuardRuntime.sideAt or 0) > 0.45) then
                PerfectGuardRuntime.side = nil
                PerfectGuardRuntime.sideAt = 0
                PerfectGuardRuntime.sideModel = nil
            end

            if PerfectGuardRuntime.side and PerfectGuardRuntime.sideModel == bestRecord.model then
                bestRecord.guardSide = PerfectGuardRuntime.side
                bestRecord.guardSideAt = now
                if not bestRecord.guardSideLogged then
                    bestRecord.guardSideLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_CURSOR_SIDE_SELECTED", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        cursorDirection = nativeDirection or "nil",
                        cursorSource = cursorSource or "unknown",
                        cachedDirection = cachedNativeDirection or "nil",
                        selectedSide = bestRecord.guardSide,
                        sideAgeMs = (now - (PerfectGuardRuntime.sideAt or now)) * 1000,
                    })
                end
            elseif bestRecord.direction == 3 then
                -- Overhead is the shared top swing and is accepted by either
                -- side profile using the exact server cell BlockDirection=5.
                bestRecord.guardSide = "top"
                bestRecord.guardSideAt = now
                if not bestRecord.guardSideLogged then
                    bestRecord.guardSideLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_CURSOR_SIDE_SELECTED", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        cursorDirection = nativeDirection or "nil",
                        cursorSource = cursorSource or "unknown",
                        cachedDirection = cachedNativeDirection or "nil",
                        selectedSide = "top",
                        reason = "shared overhead swing",
                    })
                end
            elseif now <= (bestRecord.sendAt or now) + 0.20 then
                local cursorLabel = nativeDirection ~= nil and tostring(nativeDirection) or "none"
                setStatus("Perfect Block: waiting for LEFT/RIGHT cursor sector · native " .. cursorLabel)
                return
            else
                if PerfectGuardRuntime.activeRecord == bestRecord or PerfectGuardRuntime.override ~= nil then
                    clearOverride()
                end
                local swingName = PerfectGuardSwingNames[bestRecord.direction] or tostring(bestRecord.direction)
                local cursorLabel = nativeDirection ~= nil and tostring(nativeDirection) or "none"
                if not bestRecord.sideSkipLogged then
                    bestRecord.sideSkipLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_SKIPPED", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        swingName = swingName,
                        reason = "no LEFT/RIGHT cursor sector",
                        nativeCursorDirection = cursorLabel,
                        cursorSource = cursorSource or "unknown",
                        cachedDirection = cachedNativeDirection or "nil",
                    }, "warning")
                end
                setStatus("Perfect Block: skipped " .. swingName .. " · no LEFT/RIGHT cursor sector (native " .. cursorLabel .. ")")
                return
            end
        end
        local side = bestRecord.guardSide
        local allowedMap = PerfectGuardBlockDirection[side]
        local blockDirection = allowedMap and allowedMap[bestRecord.direction] or nil

        if not blockDirection then
            if PerfectGuardRuntime.activeRecord == bestRecord or PerfectGuardRuntime.override ~= nil then
                clearOverride()
            end
            if now >= PerfectGuardRuntime.lastDiagAt then
                PerfectGuardRuntime.lastDiagAt = now + 0.12
                local swingName = PerfectGuardSwingNames[bestRecord.direction] or tostring(bestRecord.direction)
                if not bestRecord.matrixSkipLogged then
                    bestRecord.matrixSkipLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_SKIPPED", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        swingName = swingName,
                        selectedSide = side,
                        reason = "no exact server matrix cell for selected side",
                        nativeCursorDirection = PerfectGuardRuntime.lastCursorDirection or "nil",
                        cursorSource = PerfectGuardRuntime.lastCursorSource or "unknown",
                        expectedMapValue = "none",
                    }, "warning")
                end
                setStatus("Perfect Block: " .. string.upper(side) .. " guard · ignored " .. swingName
                    .. " · no matching side cell")
            end
            return
        end

        -- Attack keyframes are predicted from the real animation's Start marker.
        -- Reassert the exact matrix cell briefly so cursor-side changes during
        -- the hit window cannot replace the selected guard cell.
        if now >= (PerfectGuardRuntime.nextSendAt or 0) then
            if sendDirection(blockDirection) then
                PerfectGuardRuntime.override = blockDirection
                PerfectGuardRuntime.activeRecord = bestRecord
                PerfectGuardRuntime.nextSendAt = now + 0.025
                PerfectGuardRuntime.restoreAt = bestRecord.endAt or (now + 0.12)
                bestRecord.sent = true
                if not bestRecord.firstSendLogged then
                    bestRecord.firstSendLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_DIRECTION_SENT", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        swingName = PerfectGuardSwingNames[bestRecord.direction] or tostring(bestRecord.direction),
                        selectedSide = side,
                        nativeCursorDirection = PerfectGuardRuntime.lastCursorDirection or "nil",
                        cursorSource = PerfectGuardRuntime.lastCursorSource or "unknown",
                        blockDirection = blockDirection,
                        sendTime = now,
                        predictedStartAt = bestRecord.predictedStartAt,
                        msFromPredictedStart = (now - (bestRecord.predictedStartAt or now)) * 1000,
                        localBlocking = localPlayerIsBlocking(),
                    }, "success")
                end
                if now >= PerfectGuardRuntime.lastDiagAt then
                    PerfectGuardRuntime.lastDiagAt = now + 0.12
                    local swingName = PerfectGuardSwingNames[bestRecord.direction] or tostring(bestRecord.direction)
                    setStatus("Perfect Block: " .. string.upper(side) .. " guard · " .. swingName
                        .. " · target " .. tostring(bestRecord.model and bestRecord.model.Name or "?")
                        .. " · cursor " .. tostring(PerfectGuardRuntime.lastCursorDirection or "-")
                        .. " · BlockDirection " .. tostring(blockDirection)
                        .. " · confirmed " .. tostring(confirmedCount))
                end
            else
                if not bestRecord.sendFailedLogged then
                    bestRecord.sendFailedLogged = true
                    SwingDiagnostics.Add("PERFECT_BLOCK_SEND_FAILED", bestRecord.model, {
                        swingDirection = bestRecord.direction,
                        selectedSide = side,
                        blockDirection = blockDirection,
                        reason = "UpdateBlockDirection send failed or remote unavailable",
                    }, "danger")
                end
            end
        end
    end

    function PerfectBlock.step(now)
        if not alive then return end
        if Settings.PerfectBlock ~= true and Settings.AutoDisarm ~= true then
            nextPerfectStepAt = 0
            if disarmPulse.active then stopAutoDisarmPulse("OFF") end
            clearOverride()
            releaseAutoDisarmGuard()
            -- Swing Diagnostics remains active even when the combat assists are OFF.
            if SwingDiagnostics.IsEnabled()
                and type(ENV.BerkshaIsMatchActive) == "function"
                and ENV.BerkshaIsMatchActive() then
                ensurePushTracking()
                scanTrackers(now)
            end
            return
        end
        -- Disarm timing is frame-driven: the server's manual-block pulse is
        -- only 100 ms. Keep this queue outside the 25 Hz Perfect Block throttle.
        if Settings.AutoDisarm ~= true and disarmPulse.active then
            stopAutoDisarmPulse("OFF")
        elseif Settings.AutoDisarm == true and processAutoDisarmQueue then
            processAutoDisarmQueue(now)
        end

        -- Auto Disarm still needs a live AnimationPlayed tracker even when the
        -- separate Perfect Block toggle is OFF. Refresh candidate subscriptions
        -- here instead of depending on the Perfect Block-only path below.
        if Settings.AutoDisarm == true then
            if not Mirror.connected then connectMirror() end
            ensurePushTracking()
            scanTrackers(now)
        end

        -- Auto Disarm may share threat tracking, but it must never activate the
        -- Perfect Block direction assistant. Keep the two features independent.
        if Settings.PerfectBlock ~= true then
            if not (disarmPulse.active or (autoDisarmLockedDirection ~= nil and now < (autoDisarmDirectionLockUntil or 0))) then
                clearOverride()
            else
                PerfectGuardRuntime.override = nil
                PerfectGuardRuntime.activeRecord = nil
            end
            return
        end

        -- Side guard must run every Heartbeat: it sends a short, exact server
        -- BlockDirection pulse around the predicted hit, independently of the
        -- slower tracker/status refresh below.
        processPerfectBlockSideGuard(now)

        -- Check game-state and display native state at a light 25 Hz cadence.
        if now < nextPerfectStepAt then return end
        nextPerfectStepAt = now + 0.04
        if type(ENV.BerkshaIsMatchActive) ~= "function" or not ENV.BerkshaIsMatchActive() then
            if not matchSuspended then
                matchSuspended = true
                PerfectBlock.shutdown()
                setStatus("Perfect Block: waiting for match start")
            end
            return
        end
        if matchSuspended then
            matchSuspended = false
            nextTrackScan = 0
            nextPerfectStepAt = 0
            setStatus("Perfect Block: hold your normal block input")
        end
        -- 25 Hz is sufficient because AnimationPlayed/EnableTrail are event
        -- driven. The old code repeated its entire threat/fallback pass on
        -- every rendered Heartbeat (often 60-144 times per second).
        if not Mirror.connected then connectMirror() end
        -- Perfect Block must work independently of the Auto Slap/Auto Push
        -- toggles. This also subscribes to the game's EnableTrail swing signal.
        ensurePushTracking()
        scanTrackers(now)

        -- The native Block module remains responsible for cursor-side selection.
        -- During an incoming swing, processPerfectBlockSideGuard briefly maps
        -- the selected side profile to the exact server-accepted cell for that
        -- attack animation. Outside that short window, native direction is restored.

        if autoDisarmGuardOwned and (Settings.AutoDisarm ~= true or now >= autoDisarmGuardReleaseAt) then
            releaseAutoDisarmGuard()
        end

        local disarmOwnsDirection = disarmPulse.active
            or (autoDisarmLockedDirection ~= nil and now < (autoDisarmDirectionLockUntil or 0))
        if disarmOwnsDirection then
            setStatus("Perfect Block: Auto Disarm is using its timed manual-block direction")
            return
        end

        if not localPlayerIsBlocking() then
            setStatus("Perfect Block: hold your normal block input")
            return
        end

        local clientState = getClientState()
        local nativeDirection = nil
        pcall(function()
            nativeDirection = clientState and clientState.directionCache
        end)
        if PerfectGuardRuntime.lastCursorDirection ~= nil
            and now - (PerfectGuardRuntime.lastCursorAt or 0) <= 0.6 then
            nativeDirection = PerfectGuardRuntime.lastCursorDirection
        end
        if PerfectGuardRuntime.activeRecord and PerfectGuardRuntime.override ~= nil then
            local record = PerfectGuardRuntime.activeRecord
            local swingName = PerfectGuardSwingNames[record.direction] or tostring(record.direction)
            setStatus("Perfect Block: " .. string.upper(record.guardSide or "top") .. " guard · " .. swingName
                .. " · BlockDirection " .. tostring(PerfectGuardRuntime.override)
                .. " · confirmed " .. tostring(confirmedCount))
        elseif PerfectGuardRuntime.side then
            setStatus("Perfect Block: " .. string.upper(PerfectGuardRuntime.side) .. " guard selected"
                .. " · native cursor " .. tostring(nativeDirection or "-")
                .. " · confirmed " .. tostring(confirmedCount))
        elseif type(nativeDirection) == "number" then
            setStatus("Perfect Block: cursor " .. tostring(nativeDirection)
                .. " · select a LEFT/RIGHT cursor sector · Overhead remains shared · confirmed " .. tostring(confirmedCount))
        else
            setStatus("Perfect Block: waiting for native cursor direction · hold block and aim at a side sector")
        end

    end

    function PerfectBlock.finishThreat(model)
        local info = model and threats[model]
        local now = os.clock()
        SwingDiagnostics.Add("DISABLE_TRAIL_RECEIVED", model, {
            timestamp = now,
            knownSwingDirection = info and info.direction or "unknown",
            perfectBlockSent = info and info.perfectBlockRecord and info.perfectBlockRecord.sent or false,
            autoDisarmSent = info and info.disarmRecord and info.disarmRecord.sent or false,
        })
        local record = info and info.disarmRecord
        if record then
            record.trailEndedAt = now
            SwingDiagnostics.Add("AUTO_DISARM_TRAIL_ENDED", model, {
                swingDirection = record.direction,
                sent = record.sent == true,
                confirmed = record.confirmed == true,
                pulseCount = record.pulseCount or 0,
                elapsedFromRecordMs = (now - (record.createdAt or now)) * 1000,
                sentAt = record.sentAt or "not sent",
                confirmationSource = record.confirmSource or "pending",
            }, record.confirmed and "success" or "info")
            if disarmPulse.active and disarmPulse.model == model and disarmPulse.record == record then
                disarmPulse.endAt = math.min(disarmPulse.endAt, record.trailEndedAt + 0.025)
            end
        end
        local perfectRecord = info and info.perfectBlockRecord
        if perfectRecord then
            perfectRecord.endAt = math.min(perfectRecord.endAt or (now + 0.10), now + 0.10)
            if not perfectRecord.trailEndLogged then
                perfectRecord.trailEndLogged = true
                SwingDiagnostics.Add("PERFECT_BLOCK_TRAIL_ENDED", model, {
                    swingDirection = perfectRecord.direction,
                    selectedSide = perfectRecord.guardSide or "none",
                    blockDirection = PerfectGuardRuntime.activeRecord == perfectRecord
                        and PerfectGuardRuntime.override or "unknown",
                    directionSent = perfectRecord.sent == true,
                    serverConfirmed = perfectRecord.serverConfirmed == true,
                    predictedStartAt = perfectRecord.predictedStartAt,
                    trailEndedAt = now,
                }, perfectRecord.serverConfirmed and "success" or "info")
            end
        end
    end

    function PerfectBlock.prepare()
        -- Trigger the style/AnimIds scan before the first incoming attack and
        -- subscribe to both EnableTrail and AnimationPlayed as early as possible.
        getSwingAnimMap()
        if Settings.AutoDisarm == true then
            pushCandidateRefreshInterval = 0.16
            pushCandidateRefreshAt = 0
            nextTrackScan = 0
        end
        ensurePushTracking()
        scanTrackers(os.clock())
        setDisarmStatus("armed · loading swing directions")
        SwingDiagnostics.Add("AUTO_DISARM_ARMED", nil, {
            matchActive = type(ENV.BerkshaIsMatchActive) == "function" and ENV.BerkshaIsMatchActive() or false,
            oneWayLatencyMs = getAutoDisarmOneWayLatency() * 1000,
            targetPolicy = "native closest target only",
            directionPolicy = "cursor-side exact matrix + shared Overhead",
            confirmation = "server Disarmed attribute",
        }, "success")
        return true
    end

    function PerfectBlock.getDisarmStatus()
        return autoDisarmStatusText
    end

    function PerfectBlock.shutdown()
        stopAutoDisarmPulse(nil)
        pushCandidateRefreshInterval = 0.45
        clearOverride()
        PerfectGuardRuntime.side = nil
        PerfectGuardRuntime.sideAt = 0
        releaseAutoDisarmGuard()
        nextPerfectStepAt = 0
        for model, record in pairs(tracked) do
            if record.connection then pcall(function() record.connection:Disconnect() end) end
            if record.disarmedConnection then pcall(function() record.disarmedConnection:Disconnect() end) end
            tracked[model] = nil
        end
        table.clear(threats)
        table.clear(trailAtByModel)
        autoDisarmLockedDirection = nil
        autoDisarmDirectionLockUntil = 0
        setDisarmStatus("idle")
    end

    function PerfectBlock.getStatus()
        return statusText
    end

    -- The server sends PerfectBlock to the defender only after IsPerfectBlock
    -- succeeds. This is the authoritative client-visible confirmation.
    task.spawn(function()
        local remotes = getRemotes()
        local confirmedRemote = remotes and remotes:FindFirstChild("PerfectBlock")
        if confirmedRemote and confirmedRemote:IsA("RemoteEvent") then
            trackConnection(confirmedRemote.OnClientEvent:Connect(function(...)
                local active = PerfectGuardRuntime.activeRecord
                if active then active.serverConfirmed = true end
                local lastModel = SwingDiagnostics.GetLatestTarget()
                local model = active and active.model or (disarmPulse.active and disarmPulse.model) or lastModel
                SwingDiagnostics.Add("SERVER_PERFECT_BLOCK_CONFIRMED", model, {
                    confirmedCount = confirmedCount + 1,
                    correlatedSwingDirection = active and active.direction or (disarmPulse.record and disarmPulse.record.direction) or "unknown",
                    correlatedSide = active and active.guardSide or "unknown",
                    blockDirection = PerfectGuardRuntime.override or disarmPulse.blockDirection or "unknown",
                    autoDisarmPulseActive = disarmPulse.active,
                    remoteArguments = select("#", ...),
                }, "success")
                if Settings.PerfectBlock == true or Settings.AutoDisarm == true then
                    confirmedCount += 1
                    setStatus("SERVER CONFIRMED perfect block · total " .. tostring(confirmedCount))
                    logEvent("Perfect Block confirmed by server (" .. tostring(confirmedCount) .. ")", "success")
                end
            end))
        end
    end)
end)()

local function pushFindTarget(now)
    local best, bestD, bestReason, bestLabel = nil, math.huge, nil, "?"
    local trailN, nearName, nearD = 0, nil, nil
    local staticBest, staticD, total = nil, math.huge, 0
    local blockedName, blockedD = nil, nil
    local pausedName = nil
    pushEachCandidate(function(model, label)
        if model and model.Parent then
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                total = total + 1
                -- Probe-Pause zuerst (billig): steht unter Block-Verdacht.
                if suspectPaused(model, now) then
                    if not pausedName then pausedName = label end
                    return
                end
                local inBox = pushBoxCheck(model)
                -- Block-Check (Animation, nur in Box = billig): wer blockt,
                -- ist tabu - auch schwingende Swing-Blocker und statische
                -- Block-Dummies. Nur fuer den Status merken.
                if inBox and victimBlockingAnim(model) then
                    local d = getDistance(model)
                    if blockedD == nil or d < blockedD then
                        blockedName, blockedD = label, d
                    end
                else
                    if inBox and label == "Dummy" then
                        local d = getDistance(model)
                        if d < staticD then
                            staticBest, staticD = model, d
                        end
                    end
                    local sp = pushSpeed[model] or 0
                    local t0 = pushTrailAt[model]
                    local swinging = pushSwinging[model] == true
                    local freshTrail = (t0 ~= nil) and ((now - t0) < 2.0)
                    if swinging or freshTrail then trailN = trailN + 1 end
                    local reason = nil
                    if swinging or freshTrail then
                        reason = "Swing"
                    elseif sp > 17 then
                        reason = "Sprint"
                    end
                    if reason then
                        if inBox then
                            local d = getDistance(model)
                            if d < bestD then
                                best, bestD, bestReason, bestLabel = model, d, reason, label
                            end
                        else
                            local d = getDistance(model)
                            if nearD == nil or d < nearD then
                                nearName, nearD = label, d
                            end
                        end
                    end
                end
            end
        end
    end)
    return best, bestD, bestReason, trailN, nearName, nearD, staticBest, staticD, total, bestLabel, blockedName, pausedName
end

local function firePushAt(model)
    local r = getRemotes()
    if not r then return false, "remotes missing" end
    local ff = r:FindFirstChild("UpdateForceFocus")
    local fp = r:FindFirstChild("ForcePush")
    if not ff or not fp then return false, "Push remotes missing" end
    local ok, err = pcall(function()
        ff:FireServer(model)
        fp:FireServer()
    end)
    if not ok then return false, tostring(err) end
    return true
end

local function stepAutoPush(now)
    if Settings.AutoPush ~= true or not alive then return end
    if now >= (pushState.maintenanceAt or 0) then
        pushState.maintenanceAt = now + 0.12
        stepProbes(now)
        ensurePushTracking()
        -- Position-based speed history only needs a ~8 Hz sample; doing this
        -- for every candidate on every Heartbeat created needless frame work.
        pcall(function()
            pushEachCandidate(function(model)
                if model and model.Parent then pushMeasureSpeed(model, now) end
            end)
        end)
        for char, t0 in pairs(pushTrailAt) do
            if not char or not char.Parent or (now - (t0 or 0)) > 3 then
                pushTrailAt[char] = nil
                pushSwinging[char] = nil
            end
        end
        for char in pairs(pushPos) do
            if not char or not char.Parent then
                pushPos[char] = nil
                pushSpeed[char] = nil
            end
        end
    end
    -- Wir selbst: nicht angreifen (Server lehnt Push sonst still ab).
    if Mirror.connected and Mirror.Attacking == true then
        if (now - pushState.statusAt) > 1.0 then
            pushState.statusAt = now
            pushSetStatus("Waiting for an opening...")
        end
        return
    end
    if Half.clickAt and (now - Half.clickAt) < 0.4 then return end
    local myChar = getCharacter()
    local hum0 = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not hum0 or hum0.Health <= 0 then return end
    if (now - pushState.lastTry) < 2.2 then return end
    local best, bestD, reason, trailN, nearName, nearD, staticBest, staticD, total, bestLabel, blockedName, pausedName = pushFindTarget(now)
    if not best then
        -- Training-Fallback: statischer Dummy in der Box wird mit gepusht
        -- (nur Dummies, nie Spieler - ein blockender Spieler wuerde den Push
        -- fressen und trotzdem 20 Force + 2 s CD kosten).
        if Settings.PushStaticDummies ~= false and staticBest then
            local ok, err = firePushAt(staticBest)
            pushState.lastTry = now
            if ok then
                pushState.attempts = pushState.attempts + 1
                pushState.lastOk = now
                pushState.lastReason = "Training"
                pushState.lastName = "Dummy"
                probeNoteFire(staticBest)
                pushSetStatus("Push -> Dummy ✓")
                logEvent("Auto Push -> dummy (static training target)", "success")
            elseif (now - pushState.warnAt) > 5 then
                pushState.warnAt = now
                pushSetStatus("Push error: " .. tostring(err))
                logEvent("Auto Push ERROR: " .. tostring(err), "warning")
            end
            return
        end
        if (now - pushState.statusAt) > 1.0 then
            pushState.statusAt = now
            if total == 0 then
                pushSetStatus("No target found")
            elseif blockedName then
                pushSetStatus("searching... (" .. tostring(blockedName) .. " is blocking; skipped)")
            elseif pausedName then
                pushSetStatus("searching... (" .. tostring(pausedName) .. " may be blocking; paused)")
            elseif staticBest and Settings.PushStaticDummies == false then
                pushSetStatus("Static dummy (training push OFF)")
            elseif trailN > 0 then
                pushSetStatus("searching... (" .. tostring(trailN) .. " Swing-Signal, keiner in Box)")
            elseif nearName then
                pushSetStatus("searching... (" .. tostring(nearName) .. " is open, but " .. string.format("%.0f", nearD or 0) .. " studs away)")
            else
                pushSetStatus("No open target")
            end
        end
        return
    end
    local ok, err = firePushAt(best)
    pushState.lastTry = now
    if ok then
        pushState.attempts = pushState.attempts + 1
        probeNoteFire(best)
        pushState.lastOk = now
        pushState.lastReason = reason or "?"
        local nm = bestLabel or "?"
        pcall(function()
            local pl = Players:GetPlayerFromCharacter(best)
            if pl then nm = pl.Name end
        end)
        pushState.lastName = tostring(nm)
        pushSetStatus("Push -> " .. tostring(nm) .. " ✓ (" .. tostring(reason) .. ")")
        logEvent("Auto Push -> " .. tostring(nm) .. " (" .. tostring(reason) .. ")", "success")
    else
        if (now - pushState.warnAt) > 5 then
            pushState.warnAt = now
            pushSetStatus("Push error: " .. tostring(err))
            logEvent("Auto Push ERROR: " .. tostring(err), "warning")
        end
    end
end

-- Manueller Push-Test: feuert Fokus + Push auf den naechsten lebenden Gegner
-- in der Push-Box - UNABHAENGIG davon, ob er offen ist. Trennt die Diagnose:
-- kommt der Test an (Gegner fliegt oder blockt sichtbar), sind die Remotes
-- OK und nur die Auto-Erkennung findet nichts. Kommt gar nichts, liegt es
-- an Remotes/Reichweite/eigener Force (Kosten 20, CD 2 s, nicht angreifen).
local function testPushNow()
    local now = os.clock()
    ensurePushTracking()
    local myChar = getCharacter()
    local hum0 = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not hum0 or hum0.Health <= 0 then
        pushSetStatus("Test: character unavailable")
        logEvent("Push test: no living character", "warning")
        return
    end
    local best, bestD, bestLabel = nil, math.huge, "?"
    pushEachCandidate(function(model, label)
        if model and model.Parent then
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and pushBoxCheck(model) then
                local d = getDistance(model)
                if d < bestD then
                    best, bestD, bestLabel = model, d, label
                end
            end
        end
    end)
    if not best then
        pushSetStatus("Test: no target in push range")
        logEvent("Push test: no target in range - stand in front of an opponent", "warning")
        return
    end
    local nm = bestLabel or "?"
    pcall(function()
        local pl = Players:GetPlayerFromCharacter(best)
        if pl then nm = pl.Name end
    end)
    if victimBlockingAnim(best) then
        pushSetStatus("Test: target is blocking (request still sent)")
        logEvent("Push test: target appears to be blocking - test sent anyway", "warning")
    end
    if suspectPaused(best, os.clock()) then
        logEvent("Push test: target is suspected to be blocking - test sent anyway", "warning")
    end
    local ok, err = firePushAt(best)
    if ok then
        pushState.lastTry = now
        pushState.lastOk = now
        probeNoteFire(best)
        pushSetStatus("Test Push -> " .. tostring(nm) .. " ✓ (request sent)")
        logEvent("Push test: request sent to " .. tostring(nm), "success")
    else
        pushSetStatus("Test error: " .. tostring(err))
        logEvent("Push test ERROR: " .. tostring(err), "warning")
    end
end

--// Auto Slap (E-Taste, Nahkampf-Schubser) --------------------------------
-- Der Slap ist NICHT der Force-Push: Remote "Slap" ohne Fokus, Box 6x6x6 bei
-- 3,5 vor dir (Nahkampf), 5 Force, 4 s CD. Geht sogar waehrend eigenem
-- Angriff (Server erlaubt), bricht serverseitig nichts ab. Blockendes Opfer
-- kriegt BlockSlap (kein Knockdown), offenes Opfer fliegt (Slapped 1,5 s).
-- Zielwahl nutzt gehaltene Block-Animationen und die exakte Server-Slapbox;
-- Spieler und Dummies koennen getrennt ein-/ausgeschlossen werden.
local slapState = {
    lastTry = -10, lastOk = -10, lastName = "-", statusAt = 0, warnAt = 0,
    scanAt = -10, scanInterval = 0.12, probeScanAt = -10, target = nil, targetLabel = "?", candidates = {},
    blockStates = {}, openCount = 0, blockedCount = 0, suspectedCount = 0,
    excludedCount = 0, excludedName = nil,
    blockedInBoxCount = 0, unknownInBoxCount = 0, vetoName = nil,
    protectedInBoxCount = 0, protectedName = nil,
    candidateByModel = {}, animMonitors = {}, nextNpcRefreshAt = -10,
    matchCheckAt = -10, matchReady = false,
    lastRosterText = "", localSlapCharacter = nil, localSlapTrack = nil,
}

-- Candidate discovery is event-driven. Saber Showdown tags the HumanoidRootPart
-- with CollectionService tag "Character"; the Trainingground dump confirms that
-- CharacterTagger:GetCharacters() converts those tagged roots to their parent Models.
-- We subscribe once and keep a small cache instead of calling GetTagged/GetChildren
-- every Auto Slap scan. A slow fallback refresh catches untagged/late-spawn NPCs.
do
    local CollectionService = game:GetService("CollectionService")

    local function disconnectMonitor(model)
        local monitor = slapState.animMonitors[model]
        if monitor then
            for _, connection in ipairs(monitor.connections or {}) do
                pcall(function() connection:Disconnect() end)
            end
        end
        slapState.animMonitors[model] = nil
    end

    slapState.removeCandidate = function(model)
        if not model then return end
        slapState.candidateByModel[model] = nil
        disconnectMonitor(model)
        slapState.blockStates[model] = nil
        slapProbe[model] = nil
        blockSuspect[model] = nil
    end

    slapState.registerCandidate = function(model, label, player)
        if not model or not model:IsA("Model") or model == LocalPlayer.Character then return end
        if player == nil then
            pcall(function() player = Players:GetPlayerFromCharacter(model) end)
        end
        if player == LocalPlayer then return end
        local record = slapState.candidateByModel[model]
        if not record then
            record = { model = model, humanoid = nil, root = nil, player = player, label = label }
            slapState.candidateByModel[model] = record
        else
            if player then record.player = player end
            if label and (not record.label or record.player) then record.label = label end
        end
        if record.player then
            record.label = record.player.Name
        elseif not record.label or record.label == "Dummy" then
            record.label = model.Name ~= "" and model.Name or "Dummy"
        end
        return record
    end

    local function registerTagged(instance)
        if not instance then return end
        local model = nil
        if instance:IsA("Model") then
            model = instance
        elseif instance:IsA("BasePart") then
            model = instance.Parent
        else
            pcall(function() model = instance:FindFirstAncestorOfClass("Model") end)
        end
        if model and model:IsA("Model") then
            local player = nil
            pcall(function() player = Players:GetPlayerFromCharacter(model) end)
            if player and player ~= LocalPlayer then
                slapState.registerCandidate(model, player.Name, player)
            elseif not player then
                local hum = model:FindFirstChildOfClass("Humanoid")
                local root = model:FindFirstChild("HumanoidRootPart")
                if hum and root then slapState.registerCandidate(model, model.Name, nil) end
            end
        end
    end

    local function hookCharactersFolder(folder)
        if not folder or slapState.charactersFolder == folder then return end
        slapState.charactersFolder = folder
        for _, child in ipairs(folder:GetChildren()) do registerTagged(child) end
        trackConnection(folder.ChildAdded:Connect(function(child)
            registerTagged(child)
        end))
        trackConnection(folder.ChildRemoved:Connect(function(child)
            if child and child:IsA("Model") then
                local player = Players:GetPlayerFromCharacter(child)
                if not player then slapState.removeCandidate(child) end
            end
        end))
    end

    local function refreshNpcCandidates(now)
        local seen = {}
        local function add(instance)
            local model = instance
            if instance and instance:IsA("BasePart") then model = instance.Parent end
            if model and model:IsA("Model") and model ~= LocalPlayer.Character then
                local player = Players:GetPlayerFromCharacter(model)
                if player and player ~= LocalPlayer then
                    slapState.registerCandidate(model, player.Name, player)
                    seen[model] = true
                elseif not player then
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    local root = model:FindFirstChild("HumanoidRootPart")
                    if hum and root then
                        slapState.registerCandidate(model, model.Name, nil)
                        seen[model] = true
                    end
                end
            end
        end
        pcall(function()
            for _, taggedRoot in ipairs(CollectionService:GetTagged("Character")) do add(taggedRoot) end
        end)
        pcall(function()
            local folder = workspace:FindFirstChild("Characters")
            if folder then
                hookCharactersFolder(folder)
                for _, child in ipairs(folder:GetChildren()) do add(child) end
            end
        end)
        pcall(function()
            for _, child in ipairs(workspace:GetChildren()) do
                if child:IsA("Model") then add(child) end
            end
        end)
        for model, record in pairs(slapState.candidateByModel) do
            if not model or not model.Parent then
                slapState.removeCandidate(model)
            elseif not record.player and not seen[model] then
                slapState.removeCandidate(model)
            end
        end
        slapState.nextNpcRefreshAt = now + 1.35
    end

    local function watchPlayer(player)
        if not player or player == LocalPlayer then return end
        local function attachCharacter(character)
            if character then slapState.registerCandidate(character, player.Name, player) end
        end
        attachCharacter(player.Character)
        trackConnection(player.CharacterAdded:Connect(attachCharacter))
        trackConnection(player.CharacterRemoving:Connect(function(character)
            slapState.removeCandidate(character)
        end))
    end

    for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end
    trackConnection(Players.PlayerAdded:Connect(function(player)
        watchPlayer(player)
    end))
    trackConnection(Players.PlayerRemoving:Connect(function(player)
        if player.Character then slapState.removeCandidate(player.Character) end
    end))

    trackConnection(workspace.ChildAdded:Connect(function(child)
        if child.Name == "Characters" then
            hookCharactersFolder(child)
        elseif child:IsA("Model") then
            registerTagged(child)
        end
    end))
    trackConnection(workspace.ChildRemoved:Connect(function(child)
        if child and child:IsA("Model") then
            local player = Players:GetPlayerFromCharacter(child)
            if not player then slapState.removeCandidate(child) end
        end
    end))
    pcall(function()
        trackConnection(CollectionService:GetInstanceAddedSignal("Character"):Connect(registerTagged))
        trackConnection(CollectionService:GetInstanceRemovedSignal("Character"):Connect(function(instance)
            local model = instance and instance.Parent
            if model and model:IsA("Model") then
                local player = Players:GetPlayerFromCharacter(model)
                if not player then slapState.removeCandidate(model) end
            end
        end))
    end)

    slapState.iterateCandidates = function(callback, now)
        if now >= (slapState.nextNpcRefreshAt or -10) then
            refreshNpcCandidates(now)
        end
        for model, record in pairs(slapState.candidateByModel) do
            if not model or not model.Parent then
                slapState.removeCandidate(model)
            else
                local player = record.player
                if player and (player.Parent ~= Players or player.Character ~= model) then
                    slapState.removeCandidate(model)
                else
                    if not record.humanoid or record.humanoid.Parent ~= model then
                        record.humanoid = model:FindFirstChildOfClass("Humanoid")
                    end
                    if not record.root or record.root.Parent ~= model then
                        record.root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    end
                    if record.humanoid and record.root and record.root:IsA("BasePart") then
                        callback(model, record.label or (player and player.Name) or model.Name, player, record)
                    end
                end
            end
        end
    end

    slapState.isIgnoredPlayer = function(player)
        if not player then return false end
        local ignored = Settings.SlapIgnoredUserIds
        if typeof(ignored) ~= "table" then return false end
        return ignored[tostring(player.UserId)] == true or ignored[player.UserId] == true
    end

    local function disconnectMonitorForReplace(model, old)
        if old then
            for _, connection in ipairs(old.connections or {}) do
                pcall(function() connection:Disconnect() end)
            end
        end
        slapState.animMonitors[model] = nil
    end

    local function trackIsBlock(track, ids)
        if not track then return false end
        local anim = nil
        pcall(function() anim = track.Animation end)
        local id = normalizeAnimId(anim and anim.AnimationId)
        if id and ids[id] then return true end
        local animName = string.lower(tostring((anim and anim.Name) or "") .. " " .. tostring(track.Name or ""))
        local compactName = animName:gsub("[%s_%-]", "")
        local looped = false
        pcall(function() looped = track.Looped == true end)
        return compactName == "block" or compactName == "blocking"
            or compactName == "blockidle" or compactName == "blockloop"
            or (looped and compactName:find("block", 1, true) ~= nil)
    end

    slapState.getBlockStateFast = function(model, record, now)
        local humanoid = record and record.humanoid
        if not humanoid or humanoid.Parent ~= model then
            humanoid = model and model:FindFirstChildOfClass("Humanoid")
            if record then record.humanoid = humanoid end
        end
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if not animator then
            pcall(function() animator = model and model:FindFirstChildWhichIsA("Animator", true) end)
        end
        if not animator then return false, false end

        local monitor = slapState.animMonitors[model]
        if not monitor or monitor.animator ~= animator then
            disconnectMonitorForReplace(model, monitor)
            monitor = { animator = animator, tracks = {}, connections = {}, readable = false, eventConnected = false, retryAt = 0 }
            slapState.animMonitors[model] = monitor
            local signal = nil
            pcall(function() signal = animator.AnimationPlayed end)
            if signal then
                local okConnect, connection = pcall(function()
                    return signal:Connect(function(track)
                        if track then monitor.tracks[track] = true end
                    end)
                end)
                if okConnect and connection then
                    monitor.eventConnected = true
                    table.insert(monitor.connections, connection)
                end
            end
        end

        local shouldPoll = (not monitor.readable) or (not monitor.eventConnected)
        if shouldPoll and now >= (monitor.retryAt or 0) then
            monitor.retryAt = now + (monitor.eventConnected and 0.3 or 0.1)
            local okTracks, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
            if okTracks and type(tracks) == "table" then
                monitor.readable = true
                for _, track in ipairs(tracks) do
                    if track then monitor.tracks[track] = true end
                end
            end
        end

        local ids = getBlockAnimIds()
        for track in pairs(monitor.tracks) do
            local playing = false
            pcall(function() playing = track.IsPlaying == true end)
            if not playing then
                monitor.tracks[track] = nil
            elseif trackIsBlock(track, ids) then
                return true, monitor.readable
            end
        end
        return false, monitor.readable
    end

    refreshNpcCandidates(os.clock())
end

local function slapSetStatus(text)
    slapState.status = tostring(text or "")
    if UIRefs.slapStatusLabel and UIRefs.slapStatusLabel.Parent then
        UIRefs.slapStatusLabel.Text = slapState.status
    end
end

local function slapBoxCheck(victimChar, cachedMyRoot, cachedVictimRoot)
    local myRoot = cachedMyRoot
    if not myRoot then
        local myChar = getCharacter()
        myRoot = myChar and getRoot(myChar)
    end
    local vRoot = cachedVictimRoot or (victimChar and getRoot(victimChar))
    if not myRoot or not vRoot then return false end
    -- The game's Hitbox.CreateCharacterParams filters the direct BasePart
    -- children of tagged Character models. Test those same parts (not the
    -- broader Model:GetBoundingBox, which can include accessory geometry).
    -- Each part is projected onto our root axes and checked against the exact
    -- server query box: CFrame * CFrame.new(0,0,-3.5), Size (6,6,6).
    local rootCF = myRoot.CFrame
    for _, part in ipairs(victimChar:GetChildren()) do
        if part:IsA("BasePart") then
            local relCF = rootCF:ToObjectSpace(part.CFrame)
            local half = part.Size * 0.5
            local right, up, look = relCF.RightVector, relCF.UpVector, relCF.LookVector
            local extentX = math.abs(right.X) * half.X + math.abs(up.X) * half.Y + math.abs(look.X) * half.Z
            local extentY = math.abs(right.Y) * half.X + math.abs(up.Y) * half.Y + math.abs(look.Y) * half.Z
            local extentZ = math.abs(right.Z) * half.X + math.abs(up.Z) * half.Y + math.abs(look.Z) * half.Z
            local center = relCF.Position
            local tolerance = 0.1
            if center.X + extentX >= -3 - tolerance and center.X - extentX <= 3 + tolerance
                and center.Y + extentY >= -3 - tolerance and center.Y - extentY <= 3 + tolerance
                and center.Z + extentZ >= -6.5 - tolerance and center.Z - extentZ <= -0.5 + tolerance then
                return true
            end
        end
    end
    return false
end

-- Cheap broad phase: only models whose root is close enough to possibly have
-- a limb inside the server box go through the more expensive part-by-part OBB test.
local function slapRootMayOverlap(victimRoot, myRoot)
    if not victimRoot or not myRoot then return false end
    local rel = myRoot.CFrame:PointToObjectSpace(victimRoot.Position)
    return math.abs(rel.X) <= 6.5 and math.abs(rel.Y) <= 6.5
        and rel.Z >= -10 and rel.Z <= 3
end

local function fireSlapRemote()
    -- Auto Slap deliberately does NOT synthesize E. The game's E handler calls
    -- SharedBehavior.Slap, which applies TempSpeed(Character, 0, 0.4) and
    -- TempJump(Character, 0, 0.4) on every use. That is the forced movement stop
    -- reported by the user. We instead reuse one cached local animation track
    -- and send the same targetless server RemoteEvent, without the movement lock.
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not character or not humanoid or humanoid.Health <= 0 then
        return false, "local character unavailable"
    end

    local animationReady = false
    local animationWarning = nil
    if animator then
        if slapState.localSlapCharacter ~= character then
            pcall(function()
                if slapState.localSlapTrack then
                    slapState.localSlapTrack:Stop(0.05)
                    slapState.localSlapTrack:Destroy()
                end
            end)
            slapState.localSlapTrack = nil
            slapState.localSlapCharacter = character
        end

        if not slapState.localSlapTrack then
            local animation = Instance.new("Animation")
            animation.AnimationId = "rbxassetid://12625891544"
            local okLoad, trackOrError = pcall(function()
                return animator:LoadAnimation(animation)
            end)
            pcall(function() animation:Destroy() end)
            if okLoad and trackOrError then
                slapState.localSlapTrack = trackOrError
                pcall(function()
                    slapState.localSlapTrack.Priority = Enum.AnimationPriority.Action
                    slapState.localSlapTrack.Looped = false
                end)
            else
                animationWarning = "animation unavailable (track limit or load failure): " .. tostring(trackOrError)
            end
        end

        if slapState.localSlapTrack then
            local okPlay, playError = pcall(function()
                local track = slapState.localSlapTrack
                if track.IsPlaying then track:Stop(0.02) end
                track.TimePosition = 0
                track:Play(0.06, 1, 1)
            end)
            animationReady = okPlay
            if not okPlay then animationWarning = "animation playback failed: " .. tostring(playError) end
        end
    else
        animationWarning = "Animator unavailable"
    end

    -- The game's Slap Remote has no target argument; the existing hitbox and
    -- server validation remain authoritative. Do not apply local WalkSpeed or
    -- JumpPower changes here.
    local remotes = getRemotes()
    local slapRemote = remotes and remotes:FindFirstChild("Slap")
    if not slapRemote or not slapRemote:IsA("RemoteEvent") then
        return false, "Slap RemoteEvent unavailable"
    end
    local okRemote, remoteError = pcall(function()
        slapRemote:FireServer()
    end)
    if not okRemote then
        return false, "Slap RemoteEvent failed: " .. tostring(remoteError)
    end

    if animationReady then
        return true, "cached local Slap animation + server request (no movement lock)"
    end
    return true, "server request sent; " .. tostring(animationWarning or "animation skipped")
end

local function slapFindTarget(now)
    local myChar = getCharacter()
    local myRoot = myChar and getRoot(myChar)
    local myHumanoid = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local best, bestD2, bestLabel = nil, math.huge, "?"
    local candidates = {}
    local total, openCount, blockedCount, suspectedCount = 0, 0, 0, 0
    local excludedCount, excludedName = 0, nil
    local blockedInBoxCount, unknownInBoxCount, vetoName = 0, 0, nil
    local protectedInBoxCount, protectedName = 0, nil
    if not myRoot or not myHumanoid or myHumanoid.Health <= 0 then
        slapState.target = nil
        slapState.candidates = {}
        slapState.openCount, slapState.blockedCount, slapState.suspectedCount = 0, 0, 0
        slapState.blockedInBoxCount, slapState.unknownInBoxCount = 0, 0
        slapState.protectedInBoxCount = 0
        return nil, "?", 0, 0, 0, 0, 0, 0, {}, 0, nil
    end

    slapState.iterateCandidates(function(model, label, player, record)
        if model and model.Parent then
            local hum = record.humanoid
            local root = record.root
            if hum and hum.Health > 0 and root and root.Parent == model then
                local delta = root.Position - myRoot.Position
                local d2 = delta:Dot(delta)
                if d2 <= 576 then -- 24-stud outer analysis radius, squared (no sqrt)
                    local isPlayer = player ~= nil
                    local inBroadBox = slapRootMayOverlap(root, myRoot)
                    local inSlapBox = inBroadBox and slapBoxCheck(model, myRoot, root) or false

                    -- Ignored teammates are omitted from every visible detection counter.
                    -- The server Slap Remote has no target parameter and hits ALL valid
                    -- characters in its box, so a protected teammate inside the box vetoes
                    -- the whole request to prevent collateral slaps.
                    if isPlayer and slapState.isIgnoredPlayer(player) then
                        if inSlapBox then
                            protectedInBoxCount += 1
                            protectedName = protectedName or player.Name
                        end
                    else
                        local allowedType = (isPlayer and Settings.SlapPlayers ~= false)
                            or (not isPlayer and Settings.SlapDummies ~= false)
                        if inSlapBox and not allowedType then
                            excludedCount += 1
                            excludedName = excludedName or label
                            slapState.blockStates[model] = { state = "excluded", at = now, source = "category filter" }
                        else
                            total += 1
                            local isBlocking, blockScanOk = slapState.getBlockStateFast(model, record, now)
                            local isSuspected = suspectPaused(model, now)
                            if isBlocking then
                                slapState.blockStates[model] = { state = "blocking", at = now, source = "held-block animation monitor" }
                                blockedCount += 1
                                if inSlapBox then
                                    blockedInBoxCount += 1
                                    vetoName = vetoName or label
                                end
                            elseif isSuspected then
                                slapState.blockStates[model] = { state = "suspected", at = now, source = "short post-slap recheck" }
                                suspectedCount += 1
                                if inSlapBox then
                                    unknownInBoxCount += 1
                                    vetoName = vetoName or label
                                end
                            elseif not blockScanOk then
                                -- If Animator introspection is not available, fail closed.
                                slapState.blockStates[model] = { state = "unknown", at = now, source = "Animator not readable" }
                                suspectedCount += 1
                                if inSlapBox then
                                    unknownInBoxCount += 1
                                    vetoName = vetoName or label
                                end
                            else
                                slapState.blockStates[model] = { state = "open", at = now, source = "no known held-block animation" }
                                openCount += 1
                                if inSlapBox then
                                    table.insert(candidates, model)
                                    if d2 < bestD2 then
                                        best, bestD2, bestLabel = model, d2, label
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end, now)

    for model in pairs(slapState.blockStates) do
        local record = slapState.blockStates[model]
        if not model or not model.Parent or not record or (now - (record.at or 0)) > 2.5 then
            slapState.blockStates[model] = nil
        end
    end
    slapState.openCount = openCount
    slapState.blockedCount = blockedCount
    slapState.suspectedCount = suspectedCount
    slapState.excludedCount = excludedCount
    slapState.excludedName = excludedName
    slapState.blockedInBoxCount = blockedInBoxCount
    slapState.unknownInBoxCount = unknownInBoxCount
    slapState.vetoName = vetoName
    slapState.protectedInBoxCount = protectedInBoxCount
    slapState.protectedName = protectedName
    slapState.candidates = candidates
    slapState.target = best
    slapState.targetLabel = bestLabel

    if UIRefs.slapRosterLabel and UIRefs.slapRosterLabel.Parent then
        local rosterText = string.format("%d open  ·  %d blocking  ·  %d rechecking", openCount, blockedCount, suspectedCount)
        if rosterText ~= slapState.lastRosterText then
            slapState.lastRosterText = rosterText
            UIRefs.slapRosterLabel.Text = rosterText
        end
    end
    return best, bestLabel, total, openCount, blockedCount, suspectedCount,
        blockedInBoxCount, unknownInBoxCount, candidates, excludedCount, excludedName
end

local function stepAutoSlap(now)
    if Settings.AutoSlap ~= true or not alive then return end
    if now >= (slapState.matchCheckAt or -10) then
        slapState.matchCheckAt = now + 0.10
        slapState.matchReady = type(ENV.BerkshaIsMatchActive) == "function" and ENV.BerkshaIsMatchActive()
    end
    if not slapState.matchReady then
        if (now - (slapState.statusAt or -10)) >= 0.75 then
            slapState.statusAt = now
            slapSetStatus("Auto Slap: waiting for match start (lobby protected)")
        end
        return
    end
    if (now - (slapState.probeScanAt or -10)) >= 0.12 then
        stepProbes(now)
        slapState.probeScanAt = now
    end
    if blockFilterReported ~= "ready" and (now - blockFilterReportAt) >= 5 then reportBlockFilter() end

    local myChar = getCharacter()
    local hum0 = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myRoot = myChar and getRoot(myChar)
    if not hum0 or hum0.Health <= 0 or not myRoot then
        slapSetStatus("Auto Slap: waiting for your character")
        return
    end

    -- One analysis pass per scan interval. The same fresh scan is used for the
    -- fire decision; this avoids repeating the full analysis every Heartbeat
    -- while a protected/blocking target keeps the Slap request vetoed.
    if (now - slapState.scanAt) < slapState.scanInterval then return end
    slapState.scanAt = now
    slapFindTarget(now)
    local status = string.format("Block scan: %d open · %d blocking · %d rechecking",
        slapState.openCount, slapState.blockedCount, slapState.suspectedCount)
    if slapState.target then
        status ..= " | target: " .. tostring(slapState.targetLabel)
    end
    slapSetStatus(status)

    if (now - slapState.lastTry) < 4.15 then return end
    -- The scan above is fresh for this action cycle; all hitbox vetoes are
    -- evaluated from that same result before the targetless server Remote fires.
    if slapState.protectedInBoxCount > 0 then
        slapSetStatus("Auto Slap skipped: protected teammate in hitbox (" .. tostring(slapState.protectedName or "teammate") .. ")")
        return
    end
    if slapState.blockedInBoxCount > 0 then
        slapSetStatus("Auto Slap withheld: blocking target inside hitbox (" .. tostring(slapState.vetoName or "target") .. ")")
        return
    end
    if slapState.unknownInBoxCount > 0 then
        slapSetStatus("Auto Slap withheld: block state is unverified inside hitbox (" .. tostring(slapState.vetoName or "target") .. ")")
        return
    end
    if slapState.excludedCount > 0 then
        slapSetStatus("Auto Slap skipped: excluded target in server hitbox (" .. tostring(slapState.excludedName) .. ")")
        return
    end
    local target = slapState.target
    if not target or not target.Parent or not slapBoxCheck(target, myRoot) then
        if (now - slapState.statusAt) > 0.45 then
            slapState.statusAt = now
            if slapState.excludedCount > 0 then
                slapSetStatus("Auto Slap skipped: excluded target in server hitbox")
            elseif slapState.blockedCount > 0 and slapState.openCount == 0 then
                slapSetStatus("Block scan: nearby targets are blocking; slap skipped")
            elseif slapState.suspectedCount > 0 and slapState.openCount == 0 then
                slapSetStatus("Block scan: recent targets are being rechecked")
            else
                slapSetStatus("Block scan: no open player or dummy in front range")
            end
        end
        return
    end

    -- Re-check the actual match markers immediately before dispatch. The
    -- 10 Hz cached gate above keeps scanning cheap; this final check closes
    -- the short transition window when returning to the lobby mid-scan.
    if type(ENV.BerkshaIsMatchActive) ~= "function" or not ENV.BerkshaIsMatchActive() then
        slapState.matchReady = false
        slapSetStatus("Auto Slap: waiting for match start (lobby protected)")
        return
    end

    -- The Slap remote has no target argument. Server-side hitbox hits every
    -- eligible character in the front box, so blockers may receive BlockSlap
    -- but only non-blocking/valid victims should be knocked down.
    local ok, err = fireSlapRemote()
    slapState.lastTry = now
    if ok then
        slapState.lastOk = now
        -- slapState.candidates already contains only open targets verified
        -- inside the exact hitbox during the immediately preceding scan. Avoid
        -- repeating the expensive per-part OBB test for the same models.
        for _, model in ipairs(slapState.candidates) do
            if model and model.Parent then probeNoteFire(model) end
        end
        slapState.lastName = tostring(slapState.targetLabel)
        slapSetStatus("Auto Slap -> " .. tostring(slapState.lastName) .. " ✓")
        logEvent("Auto Slap remote dispatched -> " .. tostring(slapState.lastName) .. " (server hit result not client-confirmed; no native movement lock)", "success")
    elseif (now - slapState.warnAt) > 5 then
        slapState.warnAt = now
        slapSetStatus("Auto Slap error: " .. tostring(err))
        logEvent("Auto Slap ERROR: " .. tostring(err), "warning")
    end
end

--// Reach Assist ------------------------------------------------------------
-- Der Client meldet Treffer, der Server validiert (VerifyHit): nur im
-- eigenen Angriff (IsAttacking) + HRP-Distanz <= eigene BoundingBox-
-- Diagonale (~6-7 Studs) + CanHit (Duell-Regeln). Alles darueber lehnt der
-- Server still ab - darum ist der Radius-Slider auf 3-8 begrenzt, effektiv
-- cappt der Server bei ~6-7. Kein Fake-Damage moeglich: Der Server rechnet
-- den Schaden, wir melden nur Treffer innerhalb seiner Regeln.
-- Pro eigenem Swing wird jedes Opfer genau 1x gemeldet (kein Multi-Hit).
-- HINWEIS: 200-Local-Limit - alles in der Reach-Tabelle, keine neuen
-- Top-Level-locals (siehe Dmg-Block).
local Reach = {
    hitThisSwing = {},
    wasAttacking = false,
    statusLabel = nil,
    lastStatus = "",
    diag = { fired = 0, swings = 0 },
}

function Reach.setStatus(text)
    Reach.lastStatus = tostring(text or "")
end

function Reach.victimName(model)
    if not model then return "?" end
    local ok, p = pcall(function() return Players:GetPlayerFromCharacter(model) end)
    if ok and p then
        return p.DisplayName ~= "" and p.DisplayName or p.Name
    end
    return "Dummy"
end

function Reach.fireAt(model)
    local remotes = getRemotes()
    if not remotes then return false, "remotes missing" end
    local onHit = remotes:FindFirstChild("OnHit")
    if not onHit then return false, "OnHit remote missing" end
    local ok, err = pcall(function() onHit:FireServer(model) end)
    if not ok then return false, tostring(err) end
    return true
end

function Reach.step(now)
    if not Settings.ReachAssist then return end
    -- Nur im bestaetigten eigenen Angriff (Server sieht uns angreifen):
    -- sonst wuerde der Server jeden gemeldeten Treffer ablehnen.
    local attacking = Mirror.connected and (Mirror.Attacking == true)
    if not attacking then
        if Reach.wasAttacking then
            Reach.wasAttacking = false
            table.clear(Reach.hitThisSwing)
        end
        return
    end
    if not Reach.wasAttacking then
        Reach.wasAttacking = true
        table.clear(Reach.hitThisSwing)
        Reach.diag.swings += 1
    end
    local myChar = getCharacter()
    local myRoot = myChar and getRoot(myChar) or nil
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid") or nil
    if not myRoot or not myHum or myHum.Health <= 0 then return end
    local radius = tonumber(Settings.ReachRadius) or 6
    local myPos = myRoot.Position
    local look = myRoot.CFrame.LookVector
    local frontOnly = Settings.ReachFrontOnly ~= false
    pushEachCandidate(function(model)
        if not model or not model.Parent then return end
        if model == myChar then return end
        if Reach.hitThisSwing[model] then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        if model:FindFirstChildWhichIsA("ForceField") then return end
        local root = getRoot(model)
        if not root then return end
        local delta = root.Position - myPos
        local dist = delta.Magnitude
        if dist > radius then return end
        if frontOnly and dist > 0.5 then
            -- Grosszuegiger Front-Kegel (~200° Oeffnung): fuehlt sich wie
            -- ein Swing an, statt 360°-Kugel.
            if delta.Unit:Dot(look) < -0.17 then return end
        end
        local ok, err = Reach.fireAt(model)
        if ok then
            Reach.hitThisSwing[model] = true
            Reach.diag.fired += 1
            local name = Reach.victimName(model)
            Reach.setStatus("Reach -> " .. name .. " (" .. string.format("%.1f", dist) .. " Studs)")
            logEvent("Reach: hit registered on " .. name, "success")
        else
            Reach.setStatus("Reach error: " .. tostring(err))
        end
    end)
end

function Reach.testNow()
    local myChar = getCharacter()
    local hum0 = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not hum0 or hum0.Health <= 0 then
        Reach.setStatus("Test: character unavailable")
        logEvent("Reach test: no living character", "warning")
        return
    end
    if not (Mirror.connected and Mirror.Attacking == true) then
        Reach.setStatus("Test only during a swing")
        logEvent("Reach test: only available during your swing - server checks IsAttacking", "warning")
        return
    end
    local myRoot = getRoot(myChar)
    local radius = tonumber(Settings.ReachRadius) or 6
    local found, foundDist = nil, nil
    pushEachCandidate(function(model)
        if not model or not model.Parent or model == myChar then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local root = getRoot(model)
        if not root or not myRoot then return end
        local dist = (root.Position - myRoot.Position).Magnitude
        if dist <= radius and (not found or dist < foundDist) then
            found, foundDist = model, dist
        end
    end)
    if not found then
        Reach.setStatus("Test: no target within (" .. string.format("%.1f", radius) .. ")")
        logEvent("Reach test: no target in range", "warning")
        return
    end
    local ok, err = Reach.fireAt(found)
    if ok then
        Reach.diag.fired += 1
        Reach.setStatus("Test Reach ✓ -> " .. Reach.victimName(found))
        logEvent("Reach test: hit reported - damage is server-authoritative", "success")
    else
        Reach.setStatus("Test error: " .. tostring(err))
        logEvent("Reach test ERROR: " .. tostring(err), "warning")
    end
end


--// Hitbox Expander (local client visualization / target-part resize) ---------
-- Operates only on other Players' HumanoidRootPart instances. The visual is
-- hidden by default (Transparency=1). Optional display uses Transparency=0.4
-- and a selectable color. Original properties are snapshotted per Player and
-- restored on disable, character replacement, leave, or Berksha unload.
-- NOTE: client-side part resizing does not change server-authoritative hitboxes.
do
    local HitboxState = {
        records = setmetatable({}, { __mode = "k" }),
        lastStepAt = 0,
        lastStatus = "OFF",
    }

    local legacyColorMap = {
        Blue = Color3.fromRGB(55, 135, 255),
        Red = Color3.fromRGB(255, 75, 75),
        Green = Color3.fromRGB(70, 220, 125),
        Purple = Color3.fromRGB(185, 105, 255),
        Orange = Color3.fromRGB(255, 155, 65),
        Cyan = Color3.fromRGB(65, 220, 235),
        Pink = Color3.fromRGB(255, 95, 190),
        White = Color3.fromRGB(245, 245, 245),
        Yellow = Color3.fromRGB(255, 220, 70),
    }

    local function getColor()
        local rgb = Settings.HitboxColor
        if type(rgb) == "table" then
            return Color3.fromRGB(
                math.clamp(math.floor(tonumber(rgb[1]) or 55), 0, 255),
                math.clamp(math.floor(tonumber(rgb[2]) or 135), 0, 255),
                math.clamp(math.floor(tonumber(rgb[3]) or 255), 0, 255))
        end
        return legacyColorMap[rgb] or legacyColorMap.Blue
    end

    local function restoreRecord(record)
        if not record or not record.part then return end
        local part = record.part
        if not part.Parent then return end
        local original = record.original
        pcall(function() part.Size = original.Size end)
        pcall(function() part.Transparency = original.Transparency end)
        pcall(function() part.LocalTransparencyModifier = original.LocalTransparencyModifier end)
        pcall(function() part.Color = original.Color end)
        pcall(function() part.BrickColor = original.BrickColor end)
        pcall(function() part.Material = original.Material end)
        pcall(function() part.CanCollide = original.CanCollide end)
    end

    function HitboxState.setStatus(message)
        HitboxState.lastStatus = tostring(message or "")
    end

    function HitboxState.restorePlayer(player)
        local record = HitboxState.records[player]
        if record then
            restoreRecord(record)
            HitboxState.records[player] = nil
        end
    end

    function HitboxState.restoreAll()
        for player, record in pairs(HitboxState.records) do
            restoreRecord(record)
            HitboxState.records[player] = nil
        end
        HitboxState.setStatus("OFF · restored")
    end

    local function capturePlayer(player, character, root)
        return {
            player = player,
            character = character,
            part = root,
            original = {
                Size = root.Size,
                Transparency = root.Transparency,
                LocalTransparencyModifier = root.LocalTransparencyModifier,
                Color = root.Color,
                BrickColor = root.BrickColor,
                Material = root.Material,
                CanCollide = root.CanCollide,
            },
        }
    end

    local function setIfDifferent(instance, property, value)
        pcall(function()
            if instance[property] ~= value then
                instance[property] = value
            end
        end)
    end

    local function applyPlayer(player)
        if player == LocalPlayer then return end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local existing = HitboxState.records[player]

        if existing and (existing.character ~= character or existing.part ~= root) then
            restoreRecord(existing)
            HitboxState.records[player] = nil
            existing = nil
        end
        if not character or not root or not root:IsA("BasePart") then return end

        if not existing then
            existing = capturePlayer(player, character, root)
            HitboxState.records[player] = existing
        end

        local size = math.clamp(tonumber(Settings.HitboxSize) or 10, 2, 30)
        local visual = Settings.HitboxVisual == true
        local targetColor = getColor()
        setIfDifferent(root, "Size", Vector3.new(size, size, size))
        setIfDifferent(root, "CanCollide", false)
        setIfDifferent(root, "Transparency", visual and 0.4 or 1)
        setIfDifferent(root, "LocalTransparencyModifier", visual and 0 or 1)

        if visual then
            setIfDifferent(root, "Color", targetColor)
            setIfDifferent(root, "BrickColor", BrickColor.new(targetColor))
            setIfDifferent(root, "Material", Enum.Material.Neon)
        else
            -- Keep the expanded part completely invisible and avoid leaving
            -- the selected neon color/material active while visuals are off.
            setIfDifferent(root, "Color", existing.original.Color)
            setIfDifferent(root, "BrickColor", existing.original.BrickColor)
            setIfDifferent(root, "Material", existing.original.Material)
        end
    end

    function HitboxState.refresh()
        if Settings.HitboxExpand ~= true then
            HitboxState.restoreAll()
            return
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                applyPlayer(player)
            end
        end
        local mode = Settings.HitboxVisual and "visible · 0.4" or "hidden"
        HitboxState.setStatus(string.format("ACTIVE · %.1f studs · %s · %d players", tonumber(Settings.HitboxSize) or 10, mode, #Players:GetPlayers() - 1))
    end

    function HitboxState.step()
        local now = os.clock()
        if now - HitboxState.lastStepAt < 0.10 then return end
        HitboxState.lastStepAt = now

        if Settings.HitboxExpand ~= true then
            if next(HitboxState.records) ~= nil then
                HitboxState.restoreAll()
            end
            return
        end

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                applyPlayer(player)
            end
        end
        for player, record in pairs(HitboxState.records) do
            if player.Parent ~= Players or player.Character ~= record.character then
                restoreRecord(record)
                HitboxState.records[player] = nil
            end
        end
    end

    ENV.BerkshaHitboxExpander = HitboxState
end


--// Saber Color + Rainbow ---------------------------------------------------
-- Custom color and rainbow are intentionally local-only. No SetColor remote,
-- gamepass lookup, or preset palette is used by this picker.
-- 200-register limit: state remains inside the Saber table and page block.
local Saber = {
    cacheChar = nil,
    cacheParts = {},
    cacheAt = 0,
    lastApply = 0,
    dirty = false, -- apply only after the user chooses a custom color
    statusLabel = nil,
    lastStatus = "",
}

function Saber.setStatus(text)
    Saber.lastStatus = tostring(text or "")
end

function Saber.targetColor()
    if Settings.SaberRainbow then
        local speed = tonumber(Settings.SaberSpeed) or 0.4
        return Color3.fromHSV((os.clock() * speed) % 1, 1, 1)
    end
    local c = Settings.SaberColor
    if type(c) == "table" and #c >= 3 then
        return Color3.fromRGB(
            math.clamp(tonumber(c[1]) or 15, 0, 255),
            math.clamp(tonumber(c[2]) or 131, 0, 255),
            math.clamp(tonumber(c[3]) or 255, 0, 255))
    end
    return Color3.fromRGB(15, 131, 255)
end

function Saber.scan(char)
    local parts = {}
    local function collect(root)
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("Beam") or d:IsA("Trail") then
                if d.Name == "Outer" or d.Name == "OuterTrail" then
                    table.insert(parts, { k = "beam", o = d })
                end
            elseif d:IsA("PointLight") then
                if d.Name == "Light" then
                    table.insert(parts, { k = "light", o = d })
                end
            elseif d:IsA("BasePart") then
                if d.Material == Enum.Material.Neon then
                    table.insert(parts, { k = "part", o = d })
                end
            end
        end
    end
    -- Saber-Modelle (Hilt/Handle) bevorzugen - sonst Fallback: ganzer Char.
    local found = false
    for _, m in ipairs(char:GetChildren()) do
        if m:IsA("Model") and (m:FindFirstChild("Hilt", true) or m:FindFirstChild("Handle", true)) then
            collect(m)
            found = true
        end
    end
    if not found then
        collect(char)
    end
    return parts
end

function Saber.apply(color)
    local char = getCharacter()
    if not char then return false end
    local now = os.clock()
    if Saber.cacheChar ~= char or (now - Saber.cacheAt) > 5 or #Saber.cacheParts == 0 then
        Saber.cacheChar = char
        Saber.cacheAt = now
        Saber.cacheParts = Saber.scan(char)
    end
    pcall(function()
        char:SetAttribute("CrystalColor1", color)
        char:SetAttribute("CrystalColor2", color)
        char:SetAttribute("CrystalColor3", color)
    end)
    local n = 0
    for _, p in ipairs(Saber.cacheParts) do
        local ok = pcall(function()
            if p.k == "beam" then
                p.o.Color = ColorSequence.new(color)
            elseif p.k == "light" then
                p.o.Color = color
            else
                p.o.Color = color
            end
        end)
        if ok then n += 1 end
    end
    return n > 0
end

function Saber.refreshStatus()
    if Settings.SaberRainbow then
        local speed = tonumber(Settings.SaberSpeed) or 0.4
        Saber.setStatus("Rainbow ON (" .. string.format("%.1f", speed) .. "x) - local only")
    else
        Saber.setStatus("Custom color - local only")
    end
end

function Saber.step()
    local rainbow = Settings.SaberRainbow == true
    if rainbow then
        Saber.dirty = true
    elseif not Saber.dirty then
        return -- User hat nie eine Farbe gewaehlt: Game-Farbe unangetastet.
    end
    local now = os.clock()
    if rainbow then
        if (now - Saber.lastApply) < 0.1 then return end
        Saber.lastApply = now
        Saber.apply(Saber.targetColor())
        Saber.refreshStatus()
        return -- KEIN Server-Sync: der Server kann kein Rainbow (nur statisch, nur ab Respawn).
    end
    -- Statisch: lokal gegen Server-Resets (Equip/Style) auffrischen ...
    if (now - Saber.lastApply) > 2 then
        Saber.lastApply = now
        Saber.apply(Saber.targetColor())
    end
    -- Local-only picker: no server color remote is called.
end


--// Clan manager (Roblox Groups are used as clan identifiers) --------------
-- Saber Showdown's supplied dump contains no game-native clan field/system.
-- Roblox's legacy IsInClan flag is deprecated; this manager therefore uses
-- public Roblox Group memberships and a locally curated Ally/Enemy relation.
-- Forward-declare the palette because the roster renderer is defined before
-- the ESP renderer assigns its final values.
local ESPC
local ClanSystem = {
    memberships = {},
    inflight = {},
    results = {},
    searchBusy = false,
    groupService = nil,
    searchInput = nil,
    searchStatus = nil,
    resultsScroll = nil,
    savedScroll = nil,
    playersScroll = nil,
}

function ClanSystem.getGroupService()
    if ClanSystem.groupService then return ClanSystem.groupService end
    local ok, service = pcall(function() return game:GetService("GroupService") end)
    if ok and service then
        ClanSystem.groupService = service
        return service
    end
    return nil
end

function ClanSystem.refreshPlayer(player, force)
    if not player or player == LocalPlayer then return end
    local key = tostring(player.UserId)
    local cached = ClanSystem.memberships[key]
    if not force and cached and (os.clock() - (cached.at or 0)) < 120 then return end
    if ClanSystem.inflight[key] then return end
    ClanSystem.inflight[key] = true
    task.spawn(function()
        local service = ClanSystem.getGroupService()
        local ok, groups = false, nil
        if service then
            ok, groups = pcall(function() return service:GetGroupsAsync(player.UserId) end)
        end
        local ids = {}
        local complete = ok and typeof(groups) == "table"
        if complete then
            for _, groupInfo in ipairs(groups) do
                local id = groupInfo and tonumber(groupInfo.Id)
                if id and id > 0 then ids[tostring(math.floor(id))] = tostring(groupInfo.Name or "") end
            end
        else
            -- Conservative fallback checks only groups explicitly tracked by the user.
            -- A successful partial check must never be displayed as a full group inventory.
            local fallbackWorked = false
            for groupId in pairs(Settings.ClanRelations or {}) do
                local id = tonumber(groupId)
                if id then
                    local okMember, isMember = pcall(function() return player:IsInGroupAsync(id) end)
                    if okMember then
                        fallbackWorked = true
                        if isMember == true then ids[tostring(groupId)] = Settings.ClanRelations[groupId].Name end
                    end
                    task.wait(0.08)
                end
            end
            ok = fallbackWorked
        end
        if player.Parent == Players then
            ClanSystem.memberships[key] = { ids = ids, ok = ok, complete = complete, at = os.clock() }
        end
        ClanSystem.inflight[key] = nil
        if ClanSystem.renderPlayers then pcall(ClanSystem.renderPlayers) end
        if type(updateESP) == "function" then pcall(updateESP) end
    end)
end

function ClanSystem.refreshAll(force)
    for _, player in ipairs(Players:GetPlayers()) do
        ClanSystem.refreshPlayer(player, force == true)
    end
end

function ClanSystem.relation(player)
    if not player then return nil end
    local key = tostring(player.UserId)
    local cached = ClanSystem.memberships[key]
    if not cached then
        ClanSystem.refreshPlayer(player, false)
        return nil
    end
    if cached.ok ~= true then return nil end
    local isAlly, isEnemy = false, false
    for groupId, groupInfo in pairs(Settings.ClanRelations or {}) do
        if cached.ids and cached.ids[groupId] then
            if groupInfo.Relation == "Enemy" then isEnemy = true end
            if groupInfo.Relation == "Ally" then isAlly = true end
        end
    end
    -- Enemy takes precedence if a player belongs to both configured categories.
    if isEnemy then return "Enemy" end
    if isAlly then return "Ally" end
    return nil
end

function ClanSystem.membershipStatus(player)
    if not player then return "UNKNOWN", nil end
    local cached = ClanSystem.memberships[tostring(player.UserId)]
    if not cached then
        ClanSystem.refreshPlayer(player, false)
        return "CHECKING", nil
    end
    if cached.ok ~= true then return "UNAVAILABLE", nil end
    local foundAlly, foundEnemy = nil, nil
    for groupId, groupInfo in pairs(Settings.ClanRelations or {}) do
        if cached.ids and cached.ids[groupId] then
            if groupInfo.Relation == "Enemy" then foundEnemy = groupInfo.Name end
            if groupInfo.Relation == "Ally" then foundAlly = groupInfo.Name end
        end
    end
    if foundEnemy then return "ENEMY", foundEnemy end
    if foundAlly then return "ALLY", foundAlly end
    if cached.complete ~= true then
        return "NO TRACKED MATCH", "tracked-group checks only"
    end
    local count = 0
    for _ in pairs(cached.ids or {}) do count += 1 end
    return "NO TRACKED CLAN", count
end

function ClanSystem.getHttpRequest()
    if type(ENV.request) == "function" then return ENV.request end
    if type(ENV.http_request) == "function" then return ENV.http_request end
    if type(ENV.syn) == "table" and type(ENV.syn.request) == "function" then return ENV.syn.request end
    if type(ENV.fluxus) == "table" and type(ENV.fluxus.request) == "function" then return ENV.fluxus.request end
    return nil
end

function ClanSystem.httpGet(url)
    local requestFunction = ClanSystem.getHttpRequest()
    if requestFunction then
        local ok, response = pcall(requestFunction, {
            Url = url,
            Method = "GET",
            Headers = { Accept = "application/json" },
        })
        if ok and response then
            local status = tonumber(response.StatusCode or response.Status or response.status_code)
            local body = response.Body or response.body or (type(response) == "string" and response)
            if body and (not status or (status >= 200 and status < 300)) then return body end
            return nil, "HTTP status " .. tostring(status or "unknown")
        end
        if not ok then return nil, tostring(response) end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" then return body end
    return nil, "Executor HTTP request is unavailable; try a Group ID instead"
end

function ClanSystem.setRelation(groupId, groupName, relation)
    local id = tonumber(groupId)
    if not id or id <= 0 then return false end
    local key = tostring(math.floor(id))
    if relation == nil then
        Settings.ClanRelations[key] = nil
    elseif relation == "Ally" or relation == "Enemy" then
        Settings.ClanRelations[key] = {
            Name = tostring(groupName or ("Group " .. key)),
            Relation = relation,
        }
    else
        return false
    end
    if ClanSystem.renderSaved then ClanSystem.renderSaved() end
    if ClanSystem.renderPlayers then pcall(ClanSystem.renderPlayers) end
    if type(updateESP) == "function" then pcall(updateESP) end
    return true
end

function ClanSystem.makeActionButton(parent, title, xOffset, width, color, callback)
    local button = new("TextButton", {
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = color or T.Text,
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(width, 25),
        Position = UDim2.new(1, xOffset, 0.5, -12),
        Parent = parent,
    })
    corner(button, 5)
    stroke(button, T.Stroke, 1, 0)
    button.MouseButton1Click:Connect(callback)
    return button
end

function ClanSystem.makeGroupRow(parent, groupInfo, index, isSaved)
    local id = tonumber(groupInfo.Id or groupInfo.id)
    local name = tostring(groupInfo.Name or groupInfo.name or ("Group " .. tostring(id or "?")))
    if not id then return end
    local key = tostring(math.floor(id))
    local current = Settings.ClanRelations[key]
    local members = tonumber(groupInfo.memberCount or groupInfo.MemberCount or groupInfo.member_count)
    local suffix = "ID " .. key
    if members then suffix ..= "  ·  " .. string.format("%.0f members", members) end
    if current then suffix ..= "  ·  " .. string.upper(current.Relation) end
    local row = new("Frame", {
        Name = "ClanGroup_" .. key,
        Size = UDim2.new(1, -6, 0, 38),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        LayoutOrder = index or 1,
        Parent = parent,
    })
    corner(row, 6)
    stroke(row, T.Stroke, 1, 0)
    local label = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -192, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = name .. "  ·  " .. suffix,
        TextColor3 = T.Text,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = row,
    })
    ClanSystem.makeActionButton(row, "ALLY", -178, 52, Color3.fromRGB(125, 205, 145), function()
        ClanSystem.setRelation(id, name, "Ally")
        if ClanSystem.renderResults then ClanSystem.renderResults() end
    end)
    ClanSystem.makeActionButton(row, "ENEMY", -120, 58, Color3.fromRGB(235, 125, 125), function()
        ClanSystem.setRelation(id, name, "Enemy")
        if ClanSystem.renderResults then ClanSystem.renderResults() end
    end)
    if isSaved then
        ClanSystem.makeActionButton(row, "REMOVE", -56, 50, T.Sub, function()
            ClanSystem.setRelation(id, name, nil)
            if ClanSystem.renderResults then ClanSystem.renderResults() end
        end)
    end
end

function ClanSystem.renderResults()
    local scroll = ClanSystem.resultsScroll
    if not scroll then return end
    for _, child in ipairs(scroll:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    if #ClanSystem.results == 0 then
        new("TextLabel", {
            Size = UDim2.new(1, -8, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = "No group search results",
            TextColor3 = T.Sub,
            TextSize = 10,
            Parent = scroll,
        })
    else
        for index, info in ipairs(ClanSystem.results) do
            ClanSystem.makeGroupRow(scroll, info, index, false)
        end
    end
    local layout = scroll:FindFirstChildOfClass("UIListLayout")
    if layout then scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6) end
end

function ClanSystem.renderSaved()
    local scroll = ClanSystem.savedScroll
    if not scroll then return end
    for _, child in ipairs(scroll:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    local entries = {}
    for id, info in pairs(Settings.ClanRelations or {}) do
        table.insert(entries, { Id = id, Name = info.Name, Relation = info.Relation })
    end
    table.sort(entries, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
    if #entries == 0 then
        new("TextLabel", {
            Size = UDim2.new(1, -8, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = "No tracked clans yet",
            TextColor3 = T.Sub,
            TextSize = 10,
            Parent = scroll,
        })
    else
        for index, info in ipairs(entries) do
            ClanSystem.makeGroupRow(scroll, info, index, true)
        end
    end
    local layout = scroll:FindFirstChildOfClass("UIListLayout")
    if layout then scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6) end
end

function ClanSystem.renderPlayers()
    local scroll = ClanSystem.playersScroll
    if not scroll then return end
    for _, child in ipairs(scroll:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    local roster = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then table.insert(roster, player) end
    end
    table.sort(roster, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
    if #roster == 0 then
        new("TextLabel", {
            Size = UDim2.new(1, -8, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = "No other players in this server",
            TextColor3 = T.Sub,
            TextSize = 10,
            Parent = scroll,
        })
    end
    for index, player in ipairs(roster) do
        local status, detail = ClanSystem.membershipStatus(player)
        local color = (status == "ALLY" and ESPC.Ally)
            or (status == "ENEMY" and ESPC.Enemy) or T.Sub
        local text = player.DisplayName .. "  (@" .. player.Name .. ")  ·  " .. status
        if status == "ALLY" or status == "ENEMY" then
            text ..= "  ·  " .. tostring(detail)
        elseif status == "NO TRACKED CLAN" then
            text ..= "  ·  " .. tostring(detail) .. " group(s) joined"
        elseif status == "NO TRACKED MATCH" then
            text ..= "  ·  " .. tostring(detail)
        end
        local row = new("Frame", {
            Name = "ClanMember_" .. tostring(player.UserId),
            Size = UDim2.new(1, -6, 0, 28),
            BackgroundColor3 = T.Elem,
            BorderSizePixel = 0,
            LayoutOrder = index,
            Parent = scroll,
        })
        corner(row, 5)
        new("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -14, 1, 0),
            Font = Enum.Font.GothamMedium,
            Text = text,
            TextColor3 = color,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        })
    end
    local layout = scroll:FindFirstChildOfClass("UIListLayout")
    if layout then scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6) end
end

function ClanSystem.searchGroups(query)
    query = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #query < 2 then
        if ClanSystem.searchStatus then ClanSystem.searchStatus.Text = "Enter at least 2 characters or a Group ID" end
        return
    end
    if ClanSystem.searchBusy then return end
    local numericId = tonumber(query)
    ClanSystem.searchBusy = true
    if ClanSystem.searchStatus then ClanSystem.searchStatus.Text = "Searching Roblox Groups..." end
    task.spawn(function()
        if numericId and numericId > 0 then
            local service = ClanSystem.getGroupService()
            local ok, info = false, nil
            if service then ok, info = pcall(function() return service:GetGroupInfoAsync(math.floor(numericId)) end) end
            if ok and typeof(info) == "table" and info.Name then
                ClanSystem.results = { { Id = numericId, Name = info.Name, memberCount = info.MemberCount } }
                if ClanSystem.searchStatus then ClanSystem.searchStatus.Text = "Group found by ID" end
            else
                ClanSystem.results = {}
                if ClanSystem.searchStatus then ClanSystem.searchStatus.Text = "Could not read that Group ID" end
            end
        else
            local url = "https://groups.roblox.com/v1/groups/search?keyword="
                .. game:GetService("HttpService"):UrlEncode(query) .. "&limit=10"
            local body, err = ClanSystem.httpGet(url)
            local ok, decoded = false, nil
            if body then ok, decoded = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end) end
            if ok and typeof(decoded) == "table" and typeof(decoded.data) == "table" then
                ClanSystem.results = {}
                for _, item in ipairs(decoded.data) do
                    if tonumber(item.id) and item.name then
                        table.insert(ClanSystem.results, { Id = item.id, Name = item.name, memberCount = item.memberCount })
                    end
                end
                if ClanSystem.searchStatus then
                    ClanSystem.searchStatus.Text = tostring(#ClanSystem.results) .. " group results · choose Ally or Enemy"
                end
            else
                ClanSystem.results = {}
                if ClanSystem.searchStatus then
                    ClanSystem.searchStatus.Text = "Group search unavailable: " .. tostring(err or "invalid response") .. " · try a Group ID"
                end
            end
        end
        ClanSystem.searchBusy = false
        ClanSystem.renderResults()
    end)
end

function ClanSystem.start()
    trackConnection(Players.PlayerAdded:Connect(function(player)
        if ClanSystem.renderPlayers then task.defer(ClanSystem.renderPlayers) end
        ClanSystem.refreshPlayer(player, true)
    end))
    trackConnection(Players.PlayerRemoving:Connect(function(player)
        local key = tostring(player.UserId)
        ClanSystem.memberships[key] = nil
        ClanSystem.inflight[key] = nil
        if ClanSystem.renderPlayers then task.defer(ClanSystem.renderPlayers) end
    end))
    ClanSystem.refreshAll(true)
end

--// Spieler-ESP (schlank, nur Spieler) ----------------------------------
ESPC = {
    Player = Color3.fromRGB(205, 214, 228),
    Ally = Color3.fromRGB(128, 205, 148),
    Enemy = Color3.fromRGB(232, 126, 126),
}
local espGui

destroyEsp = function(model)
    local record = espRecords[model]
    if not record then return end
    for _, object in ipairs({ record.Highlight, record.Billboard, record.Box }) do
        if object then pcall(function() object:Destroy() end) end
    end
    espRecords[model] = nil
end

local function createEsp(model)
    if espRecords[model] then return espRecords[model] end
    local color = ESPC.Player
    local highlight = make("Highlight", {
        Name = "BerkshaHighlight",
        Adornee = model,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        FillTransparency = 0.9,
        OutlineTransparency = 0,
        FillColor = color,
        OutlineColor = color,
        Enabled = Settings.ESPHighlight,
    }, espGui)
    local billboard = make("BillboardGui", {
        Name = "BerkshaTag",
        Adornee = getRoot(model),
        AlwaysOnTop = true,
        LightInfluence = 0,
        Size = UDim2.fromOffset(200, 44),
        StudsOffset = Vector3.new(0, 3.4, 0),
        Enabled = true,
    }, espGui)
    local nameLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = model.Name,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0,
    }, billboard)
    local details = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 19),
        Size = UDim2.new(1, 0, 0, 14),
        Font = Enum.Font.Gotham,
        Text = "",
        TextColor3 = Color3.fromRGB(205, 212, 225),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.15,
    }, billboard)
    local healthBack = make("Frame", {
        BackgroundColor3 = Color3.fromRGB(10, 10, 12),
        BackgroundTransparency = 0.25,
        Position = UDim2.new(0.5, -80, 0, 36),
        Size = UDim2.fromOffset(160, 4),
        BorderSizePixel = 0,
        Visible = Settings.ESPHealth,
    }, billboard)
    corner(healthBack, 2)
    local healthFill = make("Frame", {
        BackgroundColor3 = color,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
    }, healthBack)
    corner(healthFill, 2)
    local box = make("Frame", {
        Name = "BerkshaBox",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20,
    }, espGui)
    stroke(box, color, 2, 0)
    local record = {
        Color = color,
        Highlight = highlight,
        Billboard = billboard,
        Name = nameLabel,
        Details = details,
        HealthBack = healthBack,
        HealthFill = healthFill,
        Box = box,
    }
    espRecords[model] = record
    return record
end

local function updateOneEsp(model)
    if not Settings.PlayerESP or not model or not model.Parent then
        destroyEsp(model)
        return
    end
    local root = getRoot(model)
    local character = getCharacter()
    local myRoot = character and getRoot(character) or nil
    if not root or not myRoot then
        destroyEsp(model)
        return
    end
    local distance = (myRoot.Position - root.Position).Magnitude
    if distance > Settings.ESPRange then
        destroyEsp(model)
        return
    end
    local player = Players:GetPlayerFromCharacter(model)
    local relation = player and ClanSystem.relation(player) or nil
    if relation == "Ally" and Settings.ESPShowAllies ~= true then
        destroyEsp(model)
        return
    elseif relation == "Enemy" and Settings.ESPShowEnemies ~= true then
        destroyEsp(model)
        return
    end
    local color = (relation == "Ally" and ESPC.Ally)
        or (relation == "Enemy" and ESPC.Enemy) or ESPC.Player
    local record = createEsp(model)
    if not record then return end
    record.Color = color
    record.Highlight.Adornee = model
    record.Highlight.Enabled = Settings.ESPHighlight
    record.Highlight.FillColor = color
    record.Highlight.OutlineColor = color
    record.HealthFill.BackgroundColor3 = color
    local boxOutline = record.Box:FindFirstChildOfClass("UIStroke")
    if boxOutline then boxOutline.Color = color end
    record.Box.Visible = false
    record.Billboard.Adornee = root
    record.Name.Text = model.Name
    record.Name.TextColor3 = (relation and color) or Color3.fromRGB(245, 247, 252)
    local details = {}
    if Settings.ESPDistance then
        table.insert(details, string.format("%.0f m", distance))
    end
    local health, maxHealth = getHealth(model)
    if Settings.ESPHealth and typeof(health) == "number" then
        if typeof(maxHealth) == "number" and maxHealth > 0 then
            table.insert(details, string.format("HP %d%%", math.floor(math.clamp(health / maxHealth, 0, 1) * 100 + 0.5)))
            record.HealthFill.Size = UDim.new(math.clamp(health / maxHealth, 0, 1), 0, 1, 0)
            record.HealthBack.Visible = true
        else
            table.insert(details, string.format("HP %d", math.floor(health)))
            record.HealthBack.Visible = false
        end
    else
        record.HealthBack.Visible = false
    end
    if #details == 0 then
        table.insert(details, "PLAYERS")
    end
    record.Details.Text = table.concat(details, " - ")
end

--// Damage Numbers ------------------------------------------------------------
-- SSD-Data verification:
--   Server.OnHit.DrainAttack.Process calls Calculations.Drain(attacker, victim),
--   then DamageIndicator.Display(amount, victim).
--   DamageIndicator fires amount + victim to all clients ONLY in PlaceId
--   12927320366. BodyShot is sent only to the attacking player after a body hit
--   or interrupt, but contains no victim argument.
--   Therefore we correlate the authoritative DamageIndicator amount with the
--   locally-issued OnHit:FireServer(victim) request. We never infer numeric
--   damage from Humanoid.Health: normal hits drain BlockPoints, not HP.
--   On other PlaceIds the server does not broadcast numeric damage; confirmed
--   BodyShot events can only show HIT, never an invented damage value.
-- All feature state is stored in Dmg to keep the main Luau register count low.
local Dmg = {
    watches = {},
    active = 0,
    ownHits = {},          -- victim Model -> ordered hit-token array
    hitQueue = {},         -- global ordered queue for BodyShot fallback
    recentOwnAt = {},      -- victim Model -> last server-confirmed damage time
    killMarkAt = {},       -- victim Model -> last KO popup time
    hookOk = false,
    hookAttemptAt = 0,
    captureRegistered = false,
    dispConn = nil,
    bodyConn = nil,
    feedConn = nil,
    dispMissLogged = false,
    bodyMissLogged = false,
    feedMissLogged = false,
    numericPlaceId = 12927320366,
    numericNoticeLogged = false,
    hookNoticeLogged = false,
    listenerOn = false,
    prevMirrorAtk = false,
    diag = { requests = 0, shown = 0, received = 0, unmatched = 0, body = 0, fallback = 0, kills = 0 },
    nextDiagLog = 0,
}

function Dmg.name(model)
    if not model then return "Target" end
    local player = nil
    pcall(function() player = Players:GetPlayerFromCharacter(model) end)
    if player then
        local display = tostring(player.DisplayName or "")
        return display ~= "" and display or player.Name
    end
    return tostring(model.Name or "Target")
end

function Dmg.resolve(inst)
    if typeof(inst) ~= "Instance" then return nil end
    if inst:IsA("Model") then return inst end
    local model = nil
    pcall(function() model = inst:FindFirstAncestorOfClass("Model") end)
    if model then return model end
    local parent = inst.Parent
    if parent and parent:IsA("Model") then return parent end
    return nil
end

function Dmg.removeToken(token)
    if not token or token.removed then return end
    token.removed = true
    local bucket = Dmg.ownHits[token.model]
    if bucket then
        for i = #bucket, 1, -1 do
            if bucket[i] == token then
                table.remove(bucket, i)
                break
            end
        end
        if #bucket == 0 then Dmg.ownHits[token.model] = nil end
    end
    for i = #Dmg.hitQueue, 1, -1 do
        if Dmg.hitQueue[i] == token then
            table.remove(Dmg.hitQueue, i)
            break
        end
    end
end

function Dmg.note(inst)
    if not alive or Settings.DamageNumbers ~= true then return end
    local model = Dmg.resolve(inst)
    if not model or model == getCharacter() or not model.Parent then return end
    local now = os.clock()
    local bucket = Dmg.ownHits[model]
    if not bucket then
        bucket = {}
        Dmg.ownHits[model] = bucket
    end
    local token = { model = model, t = now, bodySeen = false, removed = false }
    bucket[#bucket + 1] = token
    Dmg.hitQueue[#Dmg.hitQueue + 1] = token
    Dmg.diag.requests += 1
    -- Keep per-target and global queues bounded if the server rejects requests.
    while #bucket > 8 do Dmg.removeToken(bucket[1]) end
    while #Dmg.hitQueue > 32 do Dmg.removeToken(Dmg.hitQueue[1]) end
end

function Dmg.consumeOwn(model)
    if not model then return nil end
    local bucket = Dmg.ownHits[model]
    if not bucket then return nil end
    local now = os.clock()
    for i = 1, #bucket do
        local token = bucket[i]
        if token and not token.removed and (now - token.t) <= 3 then
            Dmg.removeToken(token)
            return token
        end
    end
    for i = #bucket, 1, -1 do
        if not bucket[i] or (now - bucket[i].t) > 3 then
            Dmg.removeToken(bucket[i])
        end
    end
    return nil
end

function Dmg.hasOwnToken(model)
    local bucket = model and Dmg.ownHits[model]
    if not bucket then return false end
    local now = os.clock()
    for _, token in ipairs(bucket) do
        if token and not token.removed and (now - token.t) <= 3 then
            return true
        end
    end
    return false
end

-- BodyShot has no victim argument. The game sends OnHit requests and handles
-- them in order; one BodyShot is sent to the attacker for each confirmed body
-- hit/interrupt. Consume the oldest still-pending local request for each event.
-- This also works for rapid combos and multi-target attacks, unlike the old
-- "exactly one pending target" check.
function Dmg.consumeOldestOwn()
    local now = os.clock()
    local index = 1
    while index <= #Dmg.hitQueue do
        local token = Dmg.hitQueue[index]
        if not token or token.removed or (now - token.t) > 3 then
            if token then
                Dmg.removeToken(token)
            else
                table.remove(Dmg.hitQueue, index)
            end
        else
            Dmg.removeToken(token)
            return token
        end
    end
    return nil
end

-- The authoritative feed normally carries the same character Model instance.
-- If the model reference changed during respawn/replacement, only accept a
-- fallback when exactly one recent local hit is pending; never guess among
-- multiple simultaneous targets.
function Dmg.consumeSingleRecent()
    local now = os.clock()
    local candidate = nil
    local count = 0
    for _, token in ipairs(Dmg.hitQueue) do
        if token and not token.removed and (now - token.t) <= 1.25 then
            candidate = token
            count += 1
            if count > 1 then return nil end
        end
    end
    if count == 1 and candidate then
        Dmg.removeToken(candidate)
        return candidate
    end
    return nil
end

function Dmg.spawn(model, amount, isKill, labelOverride)
    if Dmg.active >= 30 then return end
    local root = getRoot(model)
    if not root or not espGui or not espGui.Parent then return end
    local gui = Instance.new("BillboardGui")
    gui.Name = "BerkshaDamage"
    gui.Adornee = root
    gui.AlwaysOnTop = true
    gui.LightInfluence = 0
    gui.MaxDistance = 500
    gui.Size = UDim2.fromOffset(150, 42)
    gui.StudsOffset = Vector3.new(math.random() * 2.8 - 1.4, 3.2, math.random() * 2.8 - 1.4)
    gui.Parent = espGui

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBlack
    if Settings.PixelFonts then PixelFontManager.apply(label) end
    label.TextSize = 21
    label.TextStrokeTransparency = 0.18
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    if labelOverride then
        label.Text = tostring(labelOverride)
        label.TextColor3 = labelOverride == "KO" and Color3.fromRGB(255, 215, 120)
            or Color3.fromRGB(120, 230, 255)
    elseif isKill then
        label.Text = "KO"
        label.TextColor3 = Color3.fromRGB(255, 215, 120)
    elseif type(amount) == "number" then
        label.Text = "-" .. string.format("%.1f", amount)
        label.TextColor3 = amount <= 0 and Color3.fromRGB(180, 205, 255)
            or Color3.fromRGB(255, 115, 115)
    else
        label.Text = "HIT"
        label.TextColor3 = Color3.fromRGB(120, 230, 255)
    end
    label.Parent = gui

    Dmg.active += 1
    task.spawn(function()
        local started = os.clock()
        while os.clock() - started < 0.65 do
            local dt = task.wait()
            if gui.Parent == nil then
                Dmg.active = math.max(0, Dmg.active - 1)
                return
            end
            gui.StudsOffset += Vector3.new(0, (dt or 0.03) * 2.4, 0)
        end
        for i = 1, 8 do
            task.wait(0.04)
            if gui.Parent == nil then break end
            label.TextTransparency = i / 8
            label.TextStrokeTransparency = math.min(1, 0.18 + i / 8)
        end
        pcall(function() gui:Destroy() end)
        Dmg.active = math.max(0, Dmg.active - 1)
    end)
end

function Dmg.confirmDamage(amount, victim)
    if not alive or Settings.DamageNumbers ~= true or type(amount) ~= "number" then return end
    local model = Dmg.resolve(victim)
    if not model or model == getCharacter() then return end
    Dmg.diag.received += 1
    local token = Dmg.consumeOwn(model)
    if not token then
        token = Dmg.consumeSingleRecent()
    end
    if not token then
        Dmg.diag.unmatched += 1
        return -- Broadcast feed: ignore hits we cannot safely attribute to us.
    end
    Dmg.recentOwnAt[model] = os.clock()
    Dmg.diag.shown += 1
    Dmg.spawn(model, amount, false)
end

function Dmg.bodyShotFallback()
    if not alive or Settings.DamageNumbers ~= true then return end
    -- On the dedicated numeric-feed PlaceId the server's amount is authoritative.
    -- BodyShot has no victim/amount, so do not replace exact numbers with HIT.
    if game.PlaceId == Dmg.numericPlaceId then return end
    Dmg.diag.body += 1

    local token = Dmg.consumeOldestOwn()
    if not token or not token.model or not token.model.Parent then
        return
    end

    Dmg.recentOwnAt[token.model] = os.clock()
    Dmg.diag.fallback += 1
    Dmg.spawn(token.model, nil, false, "HIT")
end

function Dmg.showKill(model)
    if not model or not model.Parent then return end
    local now = os.clock()
    if (now - (Dmg.killMarkAt[model] or -10)) < 1.5 then return end
    Dmg.killMarkAt[model] = now
    local bucket = Dmg.ownHits[model]
    if bucket then
        for i = #bucket, 1, -1 do Dmg.removeToken(bucket[i]) end
    end
    Dmg.recentOwnAt[model] = now
    Dmg.diag.kills += 1
    Dmg.spawn(model, nil, true, "KO")
end

function Dmg.killFeed(victimName)
    if not alive or Settings.DamageNumbers ~= true or type(victimName) ~= "string" then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and (player.DisplayName == victimName or player.Name == victimName) then
            local model = player.Character
            if model and model.Parent then Dmg.showKill(model) end
            return
        end
    end
end

function Dmg.ensureTracking()
    if not Dmg.captureRegistered then
        ENV.BerkshaDamageCapture = function(remote, victim)
            if not alive or Settings.DamageNumbers ~= true then return end
            local remotes = SaberRemotes
            if not remotes then
                pcall(function()
                    remotes = ReplicatedStorage:FindFirstChild("LightsaberRemotes")
                    if remotes then SaberRemotes = remotes end
                end)
            end
            if remotes and remote == remotes:FindFirstChild("OnHit") then
                Dmg.note(victim)
            end
        end
        Dmg.captureRegistered = true
    end
    if ENV.BerkshaDamageHookInstalled then
        Dmg.hookOk = true
        return
    end
    if (os.clock() - Dmg.hookAttemptAt) < 5 then return end
    Dmg.hookAttemptAt = os.clock()
    local hooked = false
    pcall(function()
        if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
            return
        end
        local wrap = typeof(newcclosure) == "function" and newcclosure or function(fn) return fn end
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            local method = nil
            pcall(function() method = getnamecallmethod() end)
            local isFireServer = type(method) == "string" and string.lower(method) == "fireserver"
            if isFireServer and typeof(self) == "Instance" and self.Name == "OnHit" then
                local capture = ENV.BerkshaDamageCapture
                if type(capture) == "function" then
                    pcall(capture, self, ...)
                end
            end
            return oldNamecall(self, ...)
        end))
        hooked = typeof(oldNamecall) == "function"
    end)
    if hooked then
        ENV.BerkshaDamageHookInstalled = true
        Dmg.hookOk = true
        if not Dmg.hookNoticeLogged then
            logEvent("Damage Numbers: own OnHit tracking active", "success")
            Dmg.hookNoticeLogged = true
        end
    elseif not Dmg.hookNoticeLogged then
        logEvent("Damage Numbers: OnHit tracking unavailable; numeric attribution cannot be guaranteed", "warning")
        Dmg.hookNoticeLogged = true
    end
end

function Dmg.ensureListener()
    local remotes = getRemotes()
    if not remotes then return end
    Dmg.numericPlace = game.PlaceId == Dmg.numericPlaceId

    if not Dmg.dispConn then
        local damageRemote = remotes:FindFirstChild("DamageIndicator")
        if damageRemote and damageRemote:IsA("RemoteEvent") then
            Dmg.dispConn = damageRemote.OnClientEvent:Connect(function(amount, victim)
                Dmg.confirmDamage(amount, victim)
            end)
            if not Dmg.numericNoticeLogged then
                if Dmg.numericPlace then
                    logEvent("Damage Numbers: connected to the server damage feed", "success")
                else
                    logEvent("Damage Numbers: numeric feed is disabled in this place; confirmed hits use HIT markers", "warning")
                end
                Dmg.numericNoticeLogged = true
            end
        elseif not Dmg.dispMissLogged then
            logEvent("Damage Numbers: DamageIndicator remote not found", "warning")
            Dmg.dispMissLogged = true
        end
    end

    if not Dmg.bodyConn then
        local bodyRemote = remotes:FindFirstChild("BodyShot")
        if bodyRemote and bodyRemote:IsA("RemoteEvent") then
            Dmg.bodyConn = bodyRemote.OnClientEvent:Connect(function()
                Dmg.bodyShotFallback()
            end)
        elseif not Dmg.bodyMissLogged then
            logEvent("Damage Numbers: BodyShot remote not found", "warning")
            Dmg.bodyMissLogged = true
        end
    end

    if not Dmg.feedConn then
        local feedRemote = remotes:FindFirstChild("DisplayKillFeed")
        if feedRemote and feedRemote:IsA("RemoteEvent") then
            Dmg.feedConn = feedRemote.OnClientEvent:Connect(function(victimName)
                Dmg.killFeed(victimName)
            end)
        elseif not Dmg.feedMissLogged then
            logEvent("Damage Numbers: DisplayKillFeed remote not found", "warning")
            Dmg.feedMissLogged = true
        end
    end
    Dmg.listenerOn = Dmg.dispConn ~= nil and Dmg.bodyConn ~= nil
end

function Dmg.watch(model, seen)
    if not model or not model.Parent or model == getCharacter() then return end
    seen[model] = true
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local record = Dmg.watches[model]
    if humanoid and (not record or record.hum ~= humanoid) then
        if record and record.died then pcall(function() record.died:Disconnect() end) end
        local myModel = model
        local died = humanoid.Died:Connect(function()
            -- Player KOs are confirmed by the killer-only DisplayKillFeed.
            -- Dummies have no kill-feed entry, so require a target-specific
            -- pending OnHit request before showing a KO marker.
            local player = nil
            pcall(function() player = Players:GetPlayerFromCharacter(myModel) end)
            if not player and Dmg.hasOwnToken(myModel) then
                Dmg.showKill(myModel)
            end
        end)
        Dmg.watches[model] = { hum = humanoid, died = died }
    end
end

function Dmg.maintain()
    if not Settings.DamageNumbers then
        for model, record in pairs(Dmg.watches) do
            pcall(function() if record.died then record.died:Disconnect() end end)
            Dmg.watches[model] = nil
        end
        if Dmg.dispConn then pcall(function() Dmg.dispConn:Disconnect() end) Dmg.dispConn = nil end
        if Dmg.bodyConn then pcall(function() Dmg.bodyConn:Disconnect() end) Dmg.bodyConn = nil end
        if Dmg.feedConn then pcall(function() Dmg.feedConn:Disconnect() end) Dmg.feedConn = nil end
        table.clear(Dmg.ownHits)
        table.clear(Dmg.hitQueue)
        table.clear(Dmg.recentOwnAt)
        table.clear(Dmg.killMarkAt)
        Dmg.listenerOn = false
        Dmg.prevMirrorAtk = false
        return
    end

    Dmg.ensureTracking()
    Dmg.ensureListener()

    local now = os.clock()
    if now >= Dmg.nextDiagLog then
        Dmg.nextDiagLog = now + 18
        if Dmg.diag.requests > 0 and Dmg.diag.shown == 0 and Dmg.diag.fallback == 0 then
            logEvent(string.format(
                "Damage Numbers diagnostics | PlaceId=%s | OnHit=%d | DamageFeed=%d | BodyShot=%d | Unmatched=%d",
                tostring(game.PlaceId), Dmg.diag.requests, Dmg.diag.received, Dmg.diag.body, Dmg.diag.unmatched
            ), "warning")
        end
    end
    for i = #Dmg.hitQueue, 1, -1 do
        local token = Dmg.hitQueue[i]
        if not token or token.removed or (now - token.t) > 3 then
            if token then Dmg.removeToken(token) else table.remove(Dmg.hitQueue, i) end
        end
    end
    for model, bucket in pairs(Dmg.ownHits) do
        if not bucket or #bucket == 0 then Dmg.ownHits[model] = nil end
    end
    for model, timestamp in pairs(Dmg.recentOwnAt) do
        if (now - timestamp) > 8 then Dmg.recentOwnAt[model] = nil end
    end
    for model, timestamp in pairs(Dmg.killMarkAt) do
        if (now - timestamp) > 8 then Dmg.killMarkAt[model] = nil end
    end

    local seen = {}
    local playerCharacters = {}
    local playerList = Players:GetPlayers()
    for _, player in ipairs(playerList) do
        local playerCharacter = player.Character
        if player ~= LocalPlayer and playerCharacter and playerCharacter.Parent then
            playerCharacters[playerCharacter] = true
            Dmg.watch(playerCharacter, seen)
        end
    end
    pcall(function()
        local folder = workspace:FindFirstChild("Characters")
        local localCharacter = getCharacter()
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") and model ~= localCharacter and not playerCharacters[model] then
                    Dmg.watch(model, seen)
                end
            end
        end
    end)
    for model, record in pairs(Dmg.watches) do
        if not seen[model] then
            pcall(function() if record.died then record.died:Disconnect() end end)
            Dmg.watches[model] = nil
        end
    end
end

function Dmg.shutdown()
    for model, record in pairs(Dmg.watches) do
        pcall(function() if record.died then record.died:Disconnect() end end)
        Dmg.watches[model] = nil
    end
    for _, key in ipairs({ "dispConn", "bodyConn", "feedConn" }) do
        local connection = Dmg[key]
        if connection then pcall(function() connection:Disconnect() end) end
        Dmg[key] = nil
    end
    table.clear(Dmg.ownHits)
    table.clear(Dmg.hitQueue)
    table.clear(Dmg.recentOwnAt)
    table.clear(Dmg.killMarkAt)
    Dmg.listenerOn = false
    if Dmg.captureRegistered then
        ENV.BerkshaDamageCapture = nil
        Dmg.captureRegistered = false
    end
end

updateESP = function()
    if Settings.DamageNumbers or Dmg.listenerOn or next(Dmg.watches) ~= nil then
        Dmg.maintain()
    end
    local character = getCharacter()
    local myRoot = character and getRoot(character) or nil
    local myPos = myRoot and myRoot.Position or nil
    local candidates = {}
    if Settings.PlayerESP then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local model = player.Character
                if model and model.Parent then
                    local root = getRoot(model)
                    if root and myPos then
                        local dist = (myPos - root.Position).Magnitude
                        if dist <= Settings.ESPRange then
                            table.insert(candidates, { Model = model, Dist = dist })
                        else
                            destroyEsp(model)
                        end
                    end
                end
            end
        end
    end
    table.sort(candidates, function(a, b) return a.Dist < b.Dist end)
    local cap = math.clamp(math.floor(Settings.ESPMaxTargets or 40), 1, 200)
    local seen = {}
    for index, candidate in ipairs(candidates) do
        if index > cap then
            destroyEsp(candidate.Model)
        else
            seen[candidate.Model] = true
            updateOneEsp(candidate.Model)
        end
    end
    for model in pairs(espRecords) do
        if not seen[model] then
            destroyEsp(model)
        end
    end
end

updateESPOverlays = function()
    Camera = workspace.CurrentCamera or Camera
    if not Camera then return end
    for model, record in pairs(espRecords) do
        if not model or not model.Parent then
            destroyEsp(model)
        else
            local root = getRoot(model)
            if not root then
                record.Box.Visible = false
            else
                if Settings.ESPBoxes then
                    local ok, _, size = pcall(function() return model:GetBoundingBox() end)
                    if ok and size then
                        local boundCFrame = root.CFrame
                        local half = size * 0.5
                        local minX, minY = math.huge, math.huge
                        local maxX, maxY = -math.huge, -math.huge
                        local pointsInFront = 0
                        for sx = -1, 1, 2 do
                            for sy = -1, 1, 2 do
                                for sz = -1, 1, 2 do
                                    local cornerPoint = boundCFrame * Vector3.new(half.X * sx, half.Y * sy, half.Z * sz)
                                    local point, _ = Camera:WorldToViewportPoint(cornerPoint)
                                    if point.Z > 0.05 then
                                        pointsInFront += 1
                                        minX = math.min(minX, point.X)
                                        minY = math.min(minY, point.Y)
                                        maxX = math.max(maxX, point.X)
                                        maxY = math.max(maxY, point.Y)
                                    end
                                end
                            end
                        end
                        local width, height = maxX - minX, maxY - minY
                        if pointsInFront >= 4 and width > 3 and height > 5 then
                            record.Box.Position = UDim2.fromOffset(minX, minY)
                            record.Box.Size = UDim2.fromOffset(width, height)
                            record.Box.Visible = true
                        else
                            record.Box.Visible = false
                        end
                    else
                        record.Box.Visible = false
                    end
                else
                    record.Box.Visible = false
                end
            end
        end
    end
end

--// Movement suite: Noclip / Fly / Walkspeed / original Touch Fling pulse.
-- Isolated on purpose to keep the main Luau chunk below its local-register cap.
ENV.BerkshaMovementController = (function()
    local state = {
        character = nil, humanoid = nil, root = nil,
        noclipParts = setmetatable({}, { __mode = "k" }),
        noclipAddedConnection = nil,
        flyVelocity = nil, flyOrientation = nil,
        flyAutoRotate = nil, flyPlatformStand = nil,
        walkBase = nil, walkApplied = nil, walkApplying = false, walkConnection = nil,
        flingLoopRunning = false, flingGeneration = 0,
        pulseRestoreRoot = nil, pulseRestoreVelocity = nil,
        nextNoclipAudit = 0, saveQueued = false, alive = true,
    }

    local function restoreNoclip()
        for part, original in pairs(state.noclipParts) do
            if part and part.Parent then
                pcall(function() part.CanCollide = original end)
            end
            state.noclipParts[part] = nil
        end
    end

    local function applyNoclipPart(part)
        if not part or not part:IsA("BasePart") then return end
        if state.noclipParts[part] == nil then
            state.noclipParts[part] = part.CanCollide
        end
        if part.CanCollide then
            pcall(function() part.CanCollide = false end)
        end
    end

    local function enableNoclip()
        if not state.character then return end
        for _, descendant in ipairs(state.character:GetDescendants()) do
            applyNoclipPart(descendant)
        end
        if not state.noclipAddedConnection then
            state.noclipAddedConnection = state.character.DescendantAdded:Connect(applyNoclipPart)
        end
        state.nextNoclipAudit = 0
    end

    local function stopFly()
        local hum = state.humanoid
        if hum and hum.Parent then
            pcall(function()
                if state.flyAutoRotate ~= nil then hum.AutoRotate = state.flyAutoRotate end
                if state.flyPlatformStand ~= nil then hum.PlatformStand = state.flyPlatformStand end
            end)
            if hum.Health > 0 then
                -- Physics/PlatformStand can otherwise persist after removing the movers.
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
        state.flyAutoRotate = nil
        state.flyPlatformStand = nil
        for _, key in ipairs({ "flyVelocity", "flyOrientation" }) do
            local object = state[key]
            if object then pcall(function() object:Destroy() end) end
            state[key] = nil
        end
    end

    local function startFly()
        if not state.root or not state.humanoid or not state.root.Parent then return end
        stopFly()

        -- BodyVelocity + BodyGyro is intentionally used here for broad executor
        -- compatibility. LinearVelocity in the previous build was not reliably
        -- overcoming Humanoid ground control/gravity, which looked like sliding.
        local velocity = Instance.new("BodyVelocity")
        velocity.Name = "BerkshaFlyVelocity"
        velocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        velocity.P = 25000
        velocity.Velocity = Vector3.zero
        velocity.Parent = state.root

        local orientation = Instance.new("BodyGyro")
        orientation.Name = "BerkshaFlyOrientation"
        orientation.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        orientation.P = 25000
        orientation.D = 1200
        orientation.CFrame = state.root.CFrame
        orientation.Parent = state.root

        state.flyVelocity = velocity
        state.flyOrientation = orientation
        state.flyAutoRotate = state.humanoid.AutoRotate
        state.flyPlatformStand = state.humanoid.PlatformStand
        pcall(function()
            state.humanoid.AutoRotate = false
            state.humanoid.PlatformStand = true
            state.humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        end)
    end

    local function setWalkSpeed(value)
        local hum = state.humanoid
        if not hum or not hum.Parent then return end
        local speed = math.clamp(tonumber(Settings.WalkSpeed) or 32, 16, 150)
        state.walkApplying = true
        pcall(function() hum.WalkSpeed = speed end)
        state.walkApplied = speed
        state.walkApplying = false
    end

    local function stopWalkSpeed()
        if state.humanoid and state.walkBase ~= nil then
            state.walkApplying = true
            pcall(function() state.humanoid.WalkSpeed = state.walkBase end)
            state.walkApplying = false
        end
        if state.walkConnection then
            pcall(function() state.walkConnection:Disconnect() end)
            state.walkConnection = nil
        end
        state.walkBase = nil
        state.walkApplied = nil
    end

    local function startWalkSpeed()
        local hum = state.humanoid
        if not hum or not hum.Parent then return end
        stopWalkSpeed()
        state.walkBase = hum.WalkSpeed
        setWalkSpeed()
        state.walkConnection = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if not state.alive or not Settings.WalkSpeedEnabled or state.walkApplying then return end
            local current = hum.WalkSpeed
            if current ~= state.walkApplied then
                state.walkBase = current
                setWalkSpeed()
            end
        end)
    end

    local function restoreFlingPulse()
        local root, velocity = state.pulseRestoreRoot, state.pulseRestoreVelocity
        state.pulseRestoreRoot, state.pulseRestoreVelocity = nil, nil
        if root and root.Parent and velocity then
            pcall(function() root.Velocity = velocity end)
        end
    end

    local function flingLoopIsCurrent(generation)
        return state.alive
            and Settings.FlingTouch == true
            and state.flingGeneration == generation
    end

    local function startFlingLoop()
        if state.flingLoopRunning then return true end
        state.flingGeneration += 1
        local generation = state.flingGeneration
        state.flingLoopRunning = true

        -- Port of the supplied Flying Touch.lua pulse. The UI is provided by
        -- Berksha; only its original Heartbeat / RenderStepped / Stepped
        -- velocity sequence is hosted here.
        task.spawn(function()
            local movel = 0.1
            while flingLoopIsCurrent(generation) do
                RunService.Heartbeat:Wait()
                if not flingLoopIsCurrent(generation) then break end

                local character = LocalPlayer.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    local okVelocity, velocity = pcall(function()
                        return root.Velocity
                    end)
                    if okVelocity and typeof(velocity) == "Vector3" then
                        state.pulseRestoreRoot = root
                        state.pulseRestoreVelocity = velocity

                        local pulseOK = pcall(function()
                            root.Velocity = velocity * 10000 + Vector3.new(0, 10000, 0)
                        end)
                        if pulseOK then
                            RunService.RenderStepped:Wait()
                            if not flingLoopIsCurrent(generation) then
                                restoreFlingPulse()
                                break
                            end

                            if root.Parent then
                                pcall(function() root.Velocity = velocity end)
                            end
                            RunService.Stepped:Wait()
                            if not flingLoopIsCurrent(generation) then
                                restoreFlingPulse()
                                break
                            end

                            if root.Parent then
                                pcall(function()
                                    root.Velocity = velocity + Vector3.new(0, movel, 0)
                                end)
                            end
                            if state.pulseRestoreRoot == root then
                                state.pulseRestoreRoot = nil
                                state.pulseRestoreVelocity = nil
                            end
                            movel = -movel
                        else
                            restoreFlingPulse()
                        end
                    end
                end
            end

            if state.flingGeneration == generation then
                state.flingLoopRunning = false
            end
            restoreFlingPulse()
        end)
        return true
    end

    local function stopFlingLoop()
        -- Invalidate the worker immediately; its next frame exits without
        -- being able to overwrite a newer enable cycle.
        state.flingGeneration += 1
        state.flingLoopRunning = false
        restoreFlingPulse()
    end

    local function setNoclip(enabled)
        Settings.Noclip = enabled == true
        if Settings.Noclip then
            enableNoclip()
        else
            restoreNoclip()
            if state.noclipAddedConnection then
                pcall(function() state.noclipAddedConnection:Disconnect() end)
                state.noclipAddedConnection = nil
            end
        end
    end

    local function setFly(enabled)
        Settings.Fly = enabled == true
        if Settings.Fly then startFly() else stopFly() end
    end

    local function setWalkSpeedEnabled(enabled)
        Settings.WalkSpeedEnabled = enabled == true
        if Settings.WalkSpeedEnabled then startWalkSpeed() else stopWalkSpeed() end
    end

    local function setFlingTouch(enabled)
        Settings.FlingTouch = enabled == true
        if Settings.FlingTouch then
            local started = startFlingLoop()
            if not started then
                Settings.FlingTouch = false
                stopFlingLoop()
                return false
            end
        else
            stopFlingLoop()
        end
        return true
    end

    local function cleanupCharacter()
        stopFly()
        restoreNoclip()
        stopWalkSpeed()
        if state.noclipAddedConnection then
            pcall(function() state.noclipAddedConnection:Disconnect() end)
            state.noclipAddedConnection = nil
        end
        restoreFlingPulse()
        state.character, state.humanoid, state.root = nil, nil, nil
    end

    local function bindCharacter(character)
        cleanupCharacter()
        state.character = character
        if not character then return end
        state.humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 5)
        state.root = character:FindFirstChild("HumanoidRootPart")
            or character:WaitForChild("HumanoidRootPart", 5)
        if Settings.Noclip then enableNoclip() end
        if Settings.Fly then startFly() end
        if Settings.WalkSpeedEnabled then startWalkSpeed() end
    end

    local function scheduleSettingsSave()
        if state.saveQueued then return end
        state.saveQueued = true
        task.delay(0.30, function()
            state.saveQueued = false
            if state.alive then pcall(saveSettingsSnapshot) end
        end)
    end

    local controller = {}
    controller.saveSettings = scheduleSettingsSave
    controller.setNoclip = setNoclip
    controller.setFly = setFly
    controller.setWalkSpeedEnabled = setWalkSpeedEnabled
    controller.setFlingTouch = setFlingTouch
    controller.setWalkSpeed = function(value)
        Settings.WalkSpeed = math.clamp(math.floor((tonumber(value) or 32) + 0.5), 16, 150)
        if Settings.WalkSpeedEnabled then setWalkSpeed() end
    end
    controller.setFlySpeed = function(value)
        Settings.FlySpeed = math.clamp(math.floor((tonumber(value) or 50) + 0.5), 10, 150)
    end
    controller.step = function(now)
        if not state.alive then return end
        if Settings.Noclip and now >= state.nextNoclipAudit then
            state.nextNoclipAudit = now + 0.20
            for part in pairs(state.noclipParts) do
                if not part or not part.Parent then
                    state.noclipParts[part] = nil
                elseif part.CanCollide then
                    pcall(function() part.CanCollide = false end)
                end
            end
        end

        if Settings.Fly and state.flyVelocity and state.flyOrientation and state.root and state.root.Parent then
            local focused = false
            pcall(function() focused = UserInputService:GetFocusedTextBox() ~= nil end)
            local camera = workspace.CurrentCamera
            if camera then
                local move = Vector3.zero
                if not focused then
                    local look = camera.CFrame.LookVector
                    local right = Vector3.new(camera.CFrame.RightVector.X, 0, camera.CFrame.RightVector.Z)
                    if right.Magnitude > 0.001 then right = right.Unit end

                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += look end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= look end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                        or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                        move -= Vector3.yAxis
                    end
                end

                if move.Magnitude > 1 then move = move.Unit end
                local speed = math.clamp(tonumber(Settings.FlySpeed) or 50, 10, 150)
                pcall(function() state.flyVelocity.Velocity = move * speed end)

                local flatLook = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
                if flatLook.Magnitude < 0.001 then
                    flatLook = Vector3.new(state.root.CFrame.LookVector.X, 0, state.root.CFrame.LookVector.Z)
                end
                if flatLook.Magnitude > 0.001 then
                    pcall(function()
                        state.flyOrientation.CFrame = CFrame.lookAt(state.root.Position, state.root.Position + flatLook.Unit)
                    end)
                end
            end
        end
    end
    controller.shutdown = function()
        pcall(saveSettingsSnapshot)
        state.alive = false
        Settings.FlingTouch = false
        stopFlingLoop()
        cleanupCharacter()
    end

    if LocalPlayer.Character then bindCharacter(LocalPlayer.Character) end
    trackConnection(LocalPlayer.CharacterAdded:Connect(bindCharacter))
    trackConnection(LocalPlayer.CharacterRemoving:Connect(function(character)
        if character == state.character then cleanupCharacter() end
    end))
    return controller
end)()

--// Fenster + Tabs ----------------------------------------------------
espGui = new("ScreenGui", {
    Name = "BerkshaESPOverlay",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 998,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = LocalPlayer:WaitForChild("PlayerGui"),
})

local selectPage
do
mainFrame = new("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(600, 430),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    BackgroundColor3 = T.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = screenGui,
    ZIndex = 2,
})
corner(mainFrame, 12)
stroke(mainFrame, T.Stroke, 1, 0)
local mainScale = new("UIScale", { Scale = 0.9, Parent = mainFrame })
local function applyResponsiveScale()
    local ok, vp = pcall(function() return Camera.ViewportSize end)
    if not ok or not vp or vp.X <= 0 or vp.Y <= 0 then return end
    local s = math.min(vp.X / 660, vp.Y / 480)
    mainScale.Scale = math.clamp(s, 0.45, 1)
end
trackConnection(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveScale))

local topBar = new("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundTransparency = 1,
    Parent = mainFrame,
    ZIndex = 3,
})
local dragRegion = new("TextButton", {
    Name = "DragRegion",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -100, 1, 0),
    Parent = topBar,
    ZIndex = 4,
})
new("TextLabel", {
    Text = "BERKSHA",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = T.Text,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 20, 0, 8),
    Size = UDim2.new(0, 200, 0, 18),
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = topBar,
    ZIndex = 3,
})
new("Frame", {
    Size = UDim2.new(1, -24, 0, 1),
    Position = UDim2.new(0, 12, 1, -1),
    BackgroundColor3 = T.Stroke,
    BorderSizePixel = 0,
    Parent = topBar,
    ZIndex = 3,
})

minimiseButton = new("TextButton", {
    Text = "-",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = T.Sub,
    BackgroundColor3 = T.Elem,
    BackgroundTransparency = 0.2,
    AutoButtonColor = false,
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -72, 0.5, -14),
    Parent = topBar,
    ZIndex = 6,
})
corner(minimiseButton, 7)
stroke(minimiseButton, T.Stroke, 1, 0)
minimiseButton.MouseEnter:Connect(function()
    tween(minimiseButton, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover, BackgroundTransparency = 0, TextColor3 = T.Text })
end)
minimiseButton.MouseLeave:Connect(function()
    tween(minimiseButton, TweenInfo.new(0.15), { BackgroundColor3 = T.Elem, BackgroundTransparency = 0.2, TextColor3 = T.Sub })
end)

closeButton = new("TextButton", {
    Text = "x",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = T.Sub,
    BackgroundColor3 = T.Elem,
    BackgroundTransparency = 0.2,
    AutoButtonColor = false,
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -38, 0.5, -14),
    Parent = topBar,
    ZIndex = 6,
})
corner(closeButton, 7)
stroke(closeButton, T.Stroke, 1, 0)
closeButton.MouseEnter:Connect(function()
    tween(closeButton, TweenInfo.new(0.15), { BackgroundColor3 = T.Hover, BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(220, 100, 100) })
end)
closeButton.MouseLeave:Connect(function()
    tween(closeButton, TweenInfo.new(0.15), { BackgroundColor3 = T.Elem, BackgroundTransparency = 0.2, TextColor3 = T.Sub })
end)

-- Compact title-bar indicators: only enabled combat features are visible.
UIRefs.combatBadgeContainer = new("Frame", {
    Name = "CombatFeatureIndicators",
    AnchorPoint = Vector2.new(1, 0.5),
    Size = UDim2.fromOffset(300, 28),
    Position = UDim2.new(1, -76, 0.5, 0),
    BackgroundTransparency = 1,
    Parent = topBar,
    ZIndex = 7,
})
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = UIRefs.combatBadgeContainer,
})

local function createCombatTopBadge(name, displayText, width, order)
    local frame = new("Frame", {
        Name = name,
        Size = UDim2.fromOffset(width, 24),
        BackgroundColor3 = Color3.fromRGB(17, 34, 25),
        BorderSizePixel = 0,
        Visible = false,
        LayoutOrder = order,
        Parent = UIRefs.combatBadgeContainer,
        ZIndex = 7,
    })
    corner(frame, 7)
    local outlineStroke = stroke(frame, Color3.fromRGB(48, 91, 65), 1, 0)
    local dot = new("Frame", {
        Name = "StateDot",
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 8, 0.5, -3),
        BackgroundColor3 = T.Green,
        BorderSizePixel = 0,
        Parent = frame,
        ZIndex = 8,
    })
    corner(dot, 4)
    local label = new("TextLabel", {
        Name = "StateText",
        Text = displayText,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = T.Green,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = frame,
        ZIndex = 8,
    })
    return { frame = frame, dot = dot, label = label, outline = outlineStroke, displayText = displayText }
end

UIRefs.autoSlapTopBadge = createCombatTopBadge("AutoSlapTopStatus", "Auto Slap", 82, 1)
UIRefs.perfectBlockTopBadge = createCombatTopBadge("PerfectBlockTopStatus", "Perfect Blocking", 108, 2)
UIRefs.autoDisarmTopBadge = createCombatTopBadge("AutoDisarmTopStatus", "Auto Disarm", 94, 3)

local function refreshCombatTopBadges()
    local function refresh(badge, enabled)
        if not badge or not badge.frame then return end
        local container = UIRefs.combatBadgeContainer
        if enabled == true then
            if container and badge.frame.Parent ~= container then
                badge.frame.Parent = container
            end
            badge.frame.Visible = true
        else
            badge.frame.Visible = false
            -- Detach OFF badges completely. This also removes any reserved
            -- UIListLayout slot and prevents a stale title indicator remaining
            -- visible if another callback exits early.
            if badge.frame.Parent == container then
                badge.frame.Parent = nil
            end
            return
        end
        badge.label.Text = badge.displayText
        badge.label.TextColor3 = T.Green
        badge.dot.BackgroundColor3 = T.Green
        badge.frame.BackgroundColor3 = Color3.fromRGB(17, 34, 25)
        if badge.outline then
            badge.outline.Color = Color3.fromRGB(48, 91, 65)
        end
    end
    refresh(UIRefs.autoSlapTopBadge, Settings.AutoSlap == true)
    refresh(UIRefs.perfectBlockTopBadge, Settings.PerfectBlock == true)
    refresh(UIRefs.autoDisarmTopBadge, Settings.AutoDisarm == true)
end

local body = new("Frame", {
    Name = "Body",
    Size = UDim2.new(1, 0, 1, -46),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Parent = mainFrame,
    ZIndex = 2,
})
sidebar = new("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 140, 1, -16),
    Position = UDim2.new(0, 8, 0, 8),
    BackgroundColor3 = T.Side,
    BorderSizePixel = 0,
    Parent = body,
    ZIndex = 2,
})
corner(sidebar, 10)
stroke(sidebar, T.Stroke, 1, 0)
local tabList = new("Frame", {
    Name = "TabList",
    Size = UDim2.new(1, -16, 1, -16),
    Position = UDim2.new(0, 8, 0, 8),
    BackgroundTransparency = 1,
    Parent = sidebar,
    ZIndex = 4,
})
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
    Parent = tabList,
})
local content = new("Frame", {
    Name = "Content",
    Size = UDim2.new(1, -164, 1, -16),
    Position = UDim2.new(0, 156, 0, 8),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Parent = body,
    ZIndex = 2,
})
local contentHeader = new("Frame", {
    Name = "ContentHeader",
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundTransparency = 1,
    Parent = content,
    ZIndex = 2,
})
PageTitle = new("TextLabel", {
    Text = "Overview",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = T.Text,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 0, 2),
    Size = UDim2.new(1, 0, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = contentHeader,
    ZIndex = 2,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 0, 36),
    BackgroundColor3 = T.Stroke,
    BorderSizePixel = 0,
    Parent = contentHeader,
    ZIndex = 2,
})
pageHolder = new("Frame", {
    Name = "PageHolder",
    Size = UDim2.new(1, 0, 1, -46),
    Position = UDim2.new(0, 0, 0, 46),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Parent = content,
    ZIndex = 2,
})

local tabButtons, tabPages = {}, {}
local TabInfo = {
    Overview = { Title = "Overview" },
    PvP = { Title = "PvP" },
    Movement = { Title = "Movement" },
    Clans = { Title = "Clans" },
    ESP = { Title = "ESP" },
    Utility = { Title = "Utility" },
    Settings = { Title = "Settings" },
    Outfits = { Title = "Outfits" },
}

local function createTab(name)
    local button = new("TextButton", {
        Name = name .. "Btn",
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = T.Elem,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 34),
        Parent = tabList,
        ZIndex = 5,
    })
    corner(button, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), Parent = button })
    local page = new("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Acc,
        ScrollBarImageTransparency = 0.5,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        Parent = pageHolder,
        ZIndex = 2,
    })
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = page,
    })
    new("UIPadding", {
        PaddingRight = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 8),
        Parent = page,
    })
    tabButtons[name] = button
    tabPages[name] = page
    pages[name] = page
    button.MouseButton1Click:Connect(function() selectTab(name) end)
    button.MouseEnter:Connect(function()
        if tabPages[name] and tabPages[name].Visible then return end
        tween(button, TweenInfo.new(0.15), { BackgroundTransparency = 0.7, TextColor3 = T.Text })
    end)
    button.MouseLeave:Connect(function()
        if tabPages[name] and tabPages[name].Visible then return end
        tween(button, TweenInfo.new(0.15), { BackgroundTransparency = 1, TextColor3 = T.Sub })
    end)
    return page
end

selectTab = function(name)
    local selectedButton, selectedPage = tabButtons[name], tabPages[name]
    if not selectedButton or not selectedPage then return end
    activePage = name
    for _, dropdown in ipairs(openDropdowns) do dropdown.close() end
    for pageName, page in pairs(tabPages) do
        if pageName == name then
            page.Visible = true
            page.Position = UDim2.new(0, 8, 0, 0)
            tween(page, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0),
            })
        else
            page.Visible = false
        end
    end
    for tabName, button in pairs(tabButtons) do
        local isActive = tabName == name
        if isActive then button.BackgroundColor3 = T.Elem end
        tween(button, TweenInfo.new(0.18), {
            TextColor3 = isActive and T.Text or T.Sub,
            BackgroundTransparency = isActive and 0 or 1,
        })
    end
    PageTitle.Text = (TabInfo[name] or { Title = name }).Title
end
selectPage = selectTab
navButtons = tabButtons

--// Overview page
local overview = createTab("Overview")
createHeader(overview, "PROFILE").LayoutOrder = 1
local profileCard = new("Frame", {
    Name = "BerkshaProfile",
    Size = UDim2.new(1, 0, 0, 96),
    BackgroundColor3 = T.Elem,
    BorderSizePixel = 0,
    LayoutOrder = 2,
    Parent = overview,
})
corner(profileCard, 6)
stroke(profileCard, T.Stroke, 1, 0)
UIRefs.profileAvatarFallback = new("TextLabel", {
    Text = "?",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextColor3 = T.Acc,
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(60, 60),
    Position = UDim2.fromOffset(10, 12),
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
    Parent = profileCard,
})
corner(UIRefs.profileAvatarFallback, 30)
UIRefs.profileAvatar = new("ImageLabel", {
    Name = "ProfileAvatar",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(60, 60),
    Position = UDim2.fromOffset(10, 12),
    Parent = profileCard,
    ZIndex = 2,
})
corner(UIRefs.profileAvatar, 30)
task.spawn(function()
    local ok, content, ready = pcall(function()
        return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and ready and typeof(content) == "string" and content ~= "" then
        UIRefs.profileAvatar.Image = content
        UIRefs.profileAvatar.BackgroundTransparency = 0
        UIRefs.profileAvatar.BackgroundColor3 = T.BG2
    end
end)
UIRefs.profileName = new("TextLabel", {
    Text = LocalPlayer.DisplayName,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = T.Text,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(82, 8),
    Size = UDim2.new(1, -158, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = profileCard,
})
UIRefs.profileUser = new("TextLabel", {
    Text = "@" .. LocalPlayer.Name,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = T.Sub,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(82, 28),
    Size = UDim2.new(1, -158, 0, 14),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = profileCard,
})
local saberBadge = new("Frame", {
    Size = UDim2.fromOffset(60, 20),
    Position = UDim2.new(1, -70, 0, 10),
    BackgroundColor3 = T.Acc,
    BorderSizePixel = 0,
    Parent = profileCard,
    ZIndex = 2,
})
corner(saberBadge, 10)
new("TextLabel", {
    Text = "SABER",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(30, 30, 30),
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
    Parent = saberBadge,
    ZIndex = 3,
})
UIRefs.profileHpLabel = new("TextLabel", {
    Text = "HP --",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = T.Sub,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(82, 46),
    Size = UDim2.new(1, -92, 0, 12),
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = profileCard,
})
local hpBar = new("Frame", {
    Size = UDim2.new(1, -92, 0, 8),
    Position = UDim2.fromOffset(82, 60),
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    Parent = profileCard,
})
corner(hpBar, 4)
UIRefs.profileHpFill = new("Frame", {
    BackgroundColor3 = T.Acc,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 0, 1, 0),
    Parent = hpBar,
})
corner(UIRefs.profileHpFill, 4)
createHeader(overview, "SESSION").LayoutOrder = 3
local statRow = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 58),
    LayoutOrder = 4,
    Parent = overview,
})
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = statRow,
})
local function createStatCard(parent, headingText, initialText)
    local card = new("Frame", {
        BackgroundColor3 = T.Elem,
        Size = UDim2.new(1 / 3, -4, 1, 0),
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(card, 6)
    stroke(card, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = headingText,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 9, 0, 7),
        Size = UDim2.new(1, -16, 0, 14),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })
    local value = new("TextLabel", {
        Text = initialText,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 9, 0, 25),
        Size = UDim2.new(1, -16, 0, 23),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })
    return value
end
UIRefs.halfCountLabel = createStatCard(statRow, "FOLLOW-UP SWINGS", "0")
UIRefs.playerCountLabel = createStatCard(statRow, "PLAYERS", "0")
UIRefs.pingLabel = createStatCard(statRow, "PING", "--")

local activityHeader = createHeader(overview, "ACTIVITY")
activityHeader.LayoutOrder = 5
do
    local copyLogBtn = new("TextButton", {
        Text = "Copy",
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = T.Sub,
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = UDim2.fromOffset(52, 18),
        Position = UDim2.new(1, -64, 0.5, 0),
        Parent = activityHeader,
        ZIndex = 5,
    })
    corner(copyLogBtn, 5)
    stroke(copyLogBtn, T.Stroke, 1, 0)
    copyLogBtn.MouseEnter:Connect(function()
        copyLogBtn.TextColor3 = T.Text
    end)
    copyLogBtn.MouseLeave:Connect(function()
        copyLogBtn.TextColor3 = T.Sub
    end)
    copyLogBtn.MouseButton1Click:Connect(function()
        local lines = {}
        for i = #eventLog, 1, -1 do
            local entry = eventLog[i]
            if type(entry) == "table" and entry.text then
                local line = tostring(entry.text)
                if type(entry.count) == "number" and entry.count > 1 then
                    line = line .. "  x" .. tostring(entry.count)
                end
                table.insert(lines, line)
            end
        end
        if #lines == 0 then
            logEvent("Activity log is empty", "warning")
            return
        end
        local ok = pcall(function()
            setclipboard(table.concat(lines, "\n"))
        end)
        if ok then
            logEvent("Activity log copied (" .. tostring(#lines) .. " lines)", "success")
        else
            logEvent("Could not copy (clipboard unavailable)", "warning")
        end
    end)

    local activityToggleButton = new("TextButton", {
        Name = "ActivityLogToggle",
        Text = "ACT ON",
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextColor3 = T.Sub,
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = UDim2.fromOffset(48, 18),
        Position = UDim2.new(1, -120, 0.5, 0),
        Parent = activityHeader,
        ZIndex = 5,
    })
    corner(activityToggleButton, 5)
    stroke(activityToggleButton, T.Stroke, 1, 0)

    local allLogsToggleButton = new("TextButton", {
        Name = "AllOverviewLogsToggle",
        Text = "ALL OFF",
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextColor3 = T.Sub,
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = UDim2.fromOffset(52, 18),
        Position = UDim2.new(1, -176, 0.5, 0),
        Parent = activityHeader,
        ZIndex = 5,
    })
    corner(allLogsToggleButton, 5)
    stroke(allLogsToggleButton, T.Stroke, 1, 0)

    UIRefs.activityLogToggle = activityToggleButton
    UIRefs.allOverviewLogsToggle = allLogsToggleButton
    UIRefs.refreshOverviewLogButtons = function()
        local activityOn = Settings.OverviewActivityLog ~= false
        local swingLog = ENV.BerkshaSwingDiagnostics
        local disarmLog = ENV.BerkshaDisarmLog
        local swingOn = swingLog and type(swingLog.IsEnabled) == "function"
            and swingLog.IsEnabled() or Settings.OverviewSwingDiagnostics ~= false
        local disarmOn = disarmLog and type(disarmLog.IsEnabled) == "function"
            and disarmLog.IsEnabled() or Settings.OverviewDisarmLog ~= false

        activityToggleButton.Text = activityOn and "ACT ON" or "ACT OFF"
        allLogsToggleButton.Text = activityOn and swingOn and disarmOn and "ALL OFF" or "ALL ON"
        if UIRefs.logFrame then UIRefs.logFrame.Visible = activityOn end
        if UIRefs.swingDiagnosticsFeed then UIRefs.swingDiagnosticsFeed.Visible = swingOn end
        if UIRefs.disarmLogFeed then UIRefs.disarmLogFeed.Visible = disarmOn end
        if UIRefs.swingDiagnosticsToggle then
            UIRefs.swingDiagnosticsToggle.Text = swingOn and "SWING ON" or "SWING OFF"
        end
        if UIRefs.disarmLogToggle then
            UIRefs.disarmLogToggle.Text = disarmOn and "DISARM ON" or "DISARM OFF"
        end
    end
    UIRefs.setOverviewActivityLog = function(value)
        Settings.OverviewActivityLog = value == true
        if SettingsRuntime and type(SettingsRuntime.scheduleSave) == "function" then
            SettingsRuntime.scheduleSave()
        end
        if UIRefs.refreshOverviewLogButtons then UIRefs.refreshOverviewLogButtons() end
    end
    UIRefs.setOverviewLogs = function(value)
        local enabled = value == true
        Settings.OverviewActivityLog = enabled
        local swingLog = ENV.BerkshaSwingDiagnostics
        local disarmLog = ENV.BerkshaDisarmLog
        if swingLog and type(swingLog.SetEnabled) == "function" then swingLog.SetEnabled(enabled) end
        if disarmLog and type(disarmLog.SetEnabled) == "function" then disarmLog.SetEnabled(enabled) end
        if SettingsRuntime and type(SettingsRuntime.scheduleSave) == "function" then
            SettingsRuntime.scheduleSave()
        end
        if UIRefs.refreshOverviewLogButtons then UIRefs.refreshOverviewLogButtons() end
    end

    activityToggleButton.MouseEnter:Connect(function() activityToggleButton.TextColor3 = T.Text end)
    activityToggleButton.MouseLeave:Connect(function() activityToggleButton.TextColor3 = T.Sub end)
    activityToggleButton.MouseButton1Click:Connect(function()
        UIRefs.setOverviewActivityLog(Settings.OverviewActivityLog == false)
    end)
    allLogsToggleButton.MouseEnter:Connect(function() allLogsToggleButton.TextColor3 = T.Text end)
    allLogsToggleButton.MouseLeave:Connect(function() allLogsToggleButton.TextColor3 = T.Sub end)
    allLogsToggleButton.MouseButton1Click:Connect(function()
        local swingLog = ENV.BerkshaSwingDiagnostics
        local disarmLog = ENV.BerkshaDisarmLog
        local allOn = Settings.OverviewActivityLog ~= false
            and swingLog and swingLog.IsEnabled()
            and disarmLog and disarmLog.IsEnabled()
        UIRefs.setOverviewLogs(not allOn)
    end)
end
UIRefs.logFrame = new("ScrollingFrame", {
    BackgroundColor3 = T.Elem,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 104),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = T.Acc,
    LayoutOrder = 6,
    Parent = overview,
})
corner(UIRefs.logFrame, 6)
new("UIPadding", {
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 6),
    PaddingTop = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 6),
    Parent = UIRefs.logFrame,
})
UIRefs.logLayout = new("UIListLayout", {
    Padding = UDim.new(0, 2),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = UIRefs.logFrame,
})

--// Overview: comprehensive session-wide Swing Diagnostics
;(function()
    local diagnostics = ENV.BerkshaSwingDiagnostics
    if not diagnostics then return end

    local header = createHeader(overview, "SWING DIAGNOSTICS")
    header.LayoutOrder = 7

    local controls = new("Frame", {
        Name = "SwingDiagnosticsControls",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28),
        LayoutOrder = 8,
        Parent = overview,
    })
    local controlLayout = new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = controls,
    })

    local function makeDiagButton(text, width, order)
        local button = new("TextButton", {
            Text = text,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            TextColor3 = T.Text,
            BackgroundColor3 = T.Elem,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(width, 25),
            LayoutOrder = order,
            Parent = controls,
        })
        corner(button, 5)
        stroke(button, T.Stroke, 1, 0)
        button.MouseEnter:Connect(function() button.BackgroundColor3 = T.Hover end)
        button.MouseLeave:Connect(function() button.BackgroundColor3 = T.Elem end)
        return button
    end

    local copyButton = makeDiagButton("COPY ALL", 72, 1)
    local saveButton = makeDiagButton("SAVE .LOG", 76, 2)
    local clearButton = makeDiagButton("CLEAR", 58, 3)
    local pauseButton = makeDiagButton("PAUSE", 58, 4)
    local countLabel = new("TextLabel", {
        Name = "SwingDiagnosticsCount",
        Text = "0 / " .. tostring(diagnostics.GetMaxRecords()) .. " events",
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -280, 1, 0),
        LayoutOrder = 5,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = controls,
    })

    local feed = new("ScrollingFrame", {
        Name = "SwingDiagnosticsFeed",
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 220),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Acc,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = 10,
        Parent = overview,
    })
    corner(feed, 6)
    stroke(feed, T.Stroke, 1, 0)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        Parent = feed,
    })
    local feedLayout = new("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = feed,
    })

    local visibleRows = {}
    local maxVisibleRows = 45
    local feedUpdatePending = false
    local function updateCount()
        local stats = { requests = 0, confirmed = 0, skipEvents = 0 }
        local okStats, currentStats = pcall(function()
            if type(diagnostics.GetStats) == "function" then
                return diagnostics.GetStats()
            end
            return nil
        end)
        if okStats and type(currentStats) == "table" then
            stats.requests = tonumber(currentStats.requests) or 0
            stats.confirmed = tonumber(currentStats.confirmed) or 0
            stats.skipEvents = tonumber(currentStats.skipEvents) or 0
        elseif type(diagnostics.GetRecords) == "function" then
            -- Compatibility fallback for older diagnostics API objects.
            local okRecords, records = pcall(diagnostics.GetRecords)
            if okRecords and type(records) == "table" then
                for _, record in ipairs(records) do
                    local eventName = string.upper(tostring(record.event or ""))
                    if eventName == "AUTO_DISARM_REQUEST_SENT"
                        or eventName == "AUTO_DISARM_PULSE_STARTED"
                        or eventName == "PERFECT_BLOCK_DIRECTION_SENT" then
                        stats.requests += 1
                    end
                    if string.find(eventName, "CONFIRMED", 1, true) then
                        stats.confirmed += 1
                    end
                    if string.find(eventName, "SKIP", 1, true) then
                        stats.skipEvents += 1
                    end
                end
            end
        end
        countLabel.Text = "Req " .. tostring(stats.requests) .. " · OK " .. tostring(stats.confirmed)
            .. " · Skip " .. tostring(stats.skipEvents) .. " · "
            .. (diagnostics.IsEnabled() and "REC" or "PAUSED")
        pauseButton.Text = diagnostics.IsEnabled() and "SWING ON" or "SWING OFF"
    end

    local function scheduleFeedRefresh()
        if feedUpdatePending then return end
        feedUpdatePending = true
        task.defer(function()
            feedUpdatePending = false
            if not feed.Parent or not feedLayout.Parent then return end
            feed.CanvasSize = UDim2.new(0, 0, 0, feedLayout.AbsoluteContentSize.Y + 12)
            updateCount()
        end)
    end

    local function appendDiagnostic(record)
        if not feed.Parent then return end
        local eventName = string.upper(tostring(record.event or "EVENT"))
        local tint = T.Text
        if eventName:find("CONFIRMED", 1, true) then
            tint = T.Green
        elseif eventName:find("DAMAGE", 1, true) or eventName:find("FAILED", 1, true)
            or eventName:find("SKIPPED", 1, true) or eventName:find("UNMAPPED", 1, true) then
            tint = T.Orange
        elseif eventName:find("SENT", 1, true) or eventName:find("DETECTED", 1, true) then
            tint = T.Acc
        end
        local row = new("TextLabel", {
            Name = "SwingDiagnosticEntry",
            Text = diagnostics.FormatRecord(record),
            Font = Enum.Font.Code,
            TextSize = 9,
            TextColor3 = tint,
            BackgroundColor3 = T.Elem,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, -2, 0, 0),
            LayoutOrder = -(record.seq or 0),
            Parent = feed,
        })
        corner(row, 4)
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            Parent = row,
        })
        table.insert(visibleRows, row)
        if #visibleRows > maxVisibleRows then
            local oldest = table.remove(visibleRows, 1)
            if oldest and oldest.Parent then oldest:Destroy() end
        end
        scheduleFeedRefresh()
    end

    local existingRecords = diagnostics.GetRecords()
    local firstVisible = math.max(1, #existingRecords - maxVisibleRows + 1)
    for index = firstVisible, #existingRecords do
        appendDiagnostic(existingRecords[index])
    end
    local subscription = diagnostics.Subscribe(appendDiagnostic)
    trackConnection(subscription)

    copyButton.MouseButton1Click:Connect(function()
        local text = diagnostics.ExportText()
        local ok = pcall(function()
            if type(setclipboard) ~= "function" then error("clipboard unavailable") end
            setclipboard(text)
        end)
        if ok then
            logEvent("Swing diagnostics copied (" .. tostring(diagnostics.GetCount()) .. " records)", "success")
        else
            logEvent("Swing diagnostics copy failed (clipboard unavailable)", "warning")
        end
    end)

    saveButton.MouseButton1Click:Connect(function()
        local ok, reason = pcall(function()
            if type(writefile) ~= "function" then error("writefile unavailable") end
            writefile("Berksha_Swing_Diagnostics.log", diagnostics.ExportText())
        end)
        if ok then
            logEvent("Swing diagnostics saved to Berksha_Swing_Diagnostics.log", "success")
        else
            logEvent("Swing diagnostics save failed: " .. tostring(reason), "warning")
        end
    end)

    clearButton.MouseButton1Click:Connect(function()
        diagnostics.Clear()
        for _, row in ipairs(visibleRows) do
            if row and row.Parent then row:Destroy() end
        end
        table.clear(visibleRows)
        feed.CanvasSize = UDim2.new(0, 0, 0, 0)
        updateCount()
    end)

    UIRefs.swingDiagnosticsToggle = pauseButton
    UIRefs.swingDiagnosticsFeed = feed
    pauseButton.MouseButton1Click:Connect(function()
        diagnostics.SetEnabled(not diagnostics.IsEnabled())
        updateCount()
        if UIRefs.refreshOverviewLogButtons then UIRefs.refreshOverviewLogButtons() end
    end)
    updateCount()
end)()

--// Overview: dedicated Auto Disarm event log (strictly disarm events only)
;(function()
    local diagnostics = ENV.BerkshaDisarmLog
    if not diagnostics then return end

    local header = createHeader(overview, "DISARM LOG")
    header.LayoutOrder = 11

    local controls = new("Frame", {
        Name = "DisarmLogControls",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 28),
        LayoutOrder = 12,
        Parent = overview,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = controls,
    })

    local function makeDisarmButton(label, width, order)
        local button = new("TextButton", {
            Text = label,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            TextColor3 = T.Text,
            BackgroundColor3 = T.Elem,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(width, 25),
            LayoutOrder = order,
            Parent = controls,
        })
        corner(button, 5)
        stroke(button, T.Stroke, 1, 0)
        button.MouseEnter:Connect(function() button.BackgroundColor3 = T.Hover end)
        button.MouseLeave:Connect(function() button.BackgroundColor3 = T.Elem end)
        return button
    end

    local copyButton = makeDisarmButton("COPY", 58, 1)
    local saveButton = makeDisarmButton("SAVE .LOG", 76, 2)
    local clearButton = makeDisarmButton("CLEAR", 58, 3)
    local pauseButton = makeDisarmButton("DISARM ON", 72, 4)
    local countLabel = new("TextLabel", {
        Name = "DisarmLogCount",
        Text = "0 / " .. tostring(diagnostics.GetMaxRecords()) .. " events",
        Font = Enum.Font.Gotham,
        TextSize = 8,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -284, 1, 0),
        LayoutOrder = 5,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = controls,
    })

    local styleStatsLabel = addText(overview, "BY SABER: waiting for confirmed samples", 8, T.Sub, 18, false)
    styleStatsLabel.LayoutOrder = 13

    local feed = new("ScrollingFrame", {
        Name = "DisarmLogFeed",
        BackgroundColor3 = T.BG2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 220),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.Acc,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        LayoutOrder = 14,
        Parent = overview,
    })
    corner(feed, 6)
    stroke(feed, T.Stroke, 1, 0)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        Parent = feed,
    })
    local feedLayout = new("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = feed,
    })

    local visibleRows = {}
    local maxVisibleRows = 45
    local feedUpdatePending = false
    local function updateCount()
        local stats = diagnostics.GetStats()
        local average = stats.latencySamples > 0
            and string.format("%.0fms", stats.latencyTotalMs / stats.latencySamples) or "--"
        countLabel.Text = "R" .. tostring(stats.requests)
            .. " OK" .. tostring(stats.confirmed)
            .. " S" .. tostring(stats.skipEvents)
            .. " F" .. tostring(stats.failed)
            .. " C" .. tostring(stats.coalescedEvents or 0)
            .. " " .. average

        local byStyle = {}
        for styleKey, styleData in pairs(stats.byStyle or {}) do
            local requests = tonumber(styleData.requests) or 0
            if requests > 0 then
                table.insert(byStyle, {
                    key = styleKey,
                    requests = requests,
                    confirmed = tonumber(styleData.confirmed) or 0,
                })
            end
        end
        table.sort(byStyle, function(a, b)
            if a.requests == b.requests then return a.key < b.key end
            return a.requests > b.requests
        end)
        local styleParts = {}
        for index = 1, math.min(4, #byStyle) do
            local item = byStyle[index]
            table.insert(styleParts, item.key .. " " .. tostring(item.confirmed) .. "/" .. tostring(item.requests))
        end
        styleStatsLabel.Text = #styleParts > 0
            and ("BY SABER (confirmed/requests): " .. table.concat(styleParts, " · "))
            or "BY SABER: waiting for confirmed samples"
        pauseButton.Text = diagnostics.IsEnabled() and "DISARM ON" or "DISARM OFF"
    end

    local function scheduleFeedRefresh()
        if feedUpdatePending then return end
        feedUpdatePending = true
        task.defer(function()
            feedUpdatePending = false
            if not feed.Parent or not feedLayout.Parent then return end
            feed.CanvasSize = UDim2.new(0, 0, 0, feedLayout.AbsoluteContentSize.Y + 12)
            updateCount()
        end)
    end

    local function appendDisarmRecord(record)
        if not feed.Parent then return end
        local eventName = string.upper(tostring(record.event or "DISARM_EVENT"))
        local tint = T.Text
        if eventName:find("CONFIRMED", 1, true) then
            tint = T.Green
        elseif eventName:find("FAILED", 1, true) or eventName:find("SKIP", 1, true)
            or eventName:find("BLOCKED", 1, true) or eventName:find("STOP", 1, true) then
            tint = T.Orange
        elseif eventName:find("SENT", 1, true) or eventName:find("STARTED", 1, true)
            or eventName:find("PREARMED", 1, true) then
            tint = T.Acc
        end
        local row = new("TextLabel", {
            Name = "DisarmLogEntry",
            Text = diagnostics.FormatRecord(record),
            Font = Enum.Font.Code,
            TextSize = 9,
            TextColor3 = tint,
            BackgroundColor3 = T.Elem,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, -2, 0, 0),
            LayoutOrder = -(record.seq or 0),
            Parent = feed,
        })
        corner(row, 4)
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            Parent = row,
        })
        table.insert(visibleRows, row)
        if #visibleRows > maxVisibleRows then
            local oldest = table.remove(visibleRows, 1)
            if oldest and oldest.Parent then oldest:Destroy() end
        end
        scheduleFeedRefresh()
    end

    local existingRecords = diagnostics.GetRecords()
    local firstVisible = math.max(1, #existingRecords - maxVisibleRows + 1)
    for index = firstVisible, #existingRecords do
        appendDisarmRecord(existingRecords[index])
    end
    trackConnection(diagnostics.Subscribe(appendDisarmRecord))

    copyButton.MouseButton1Click:Connect(function()
        local ok = pcall(function()
            if type(setclipboard) ~= "function" then error("clipboard unavailable") end
            setclipboard(diagnostics.ExportText())
        end)
        if ok then
            logEvent("Disarm log copied (" .. tostring(diagnostics.GetCount()) .. " records)", "success")
        else
            logEvent("Disarm log copy failed (clipboard unavailable)", "warning")
        end
    end)

    saveButton.MouseButton1Click:Connect(function()
        local ok, reason = pcall(function()
            if type(writefile) ~= "function" then error("writefile unavailable") end
            writefile("Berksha_Disarm_Diagnostics.log", diagnostics.ExportText())
        end)
        if ok then
            logEvent("Disarm log saved to Berksha_Disarm_Diagnostics.log", "success")
        else
            logEvent("Disarm log save failed: " .. tostring(reason), "warning")
        end
    end)

    clearButton.MouseButton1Click:Connect(function()
        diagnostics.Clear()
        for _, row in ipairs(visibleRows) do
            if row and row.Parent then row:Destroy() end
        end
        table.clear(visibleRows)
        feed.CanvasSize = UDim2.new(0, 0, 0, 0)
        updateCount()
    end)

    UIRefs.disarmLogToggle = pauseButton
    UIRefs.disarmLogFeed = feed
    pauseButton.MouseButton1Click:Connect(function()
        diagnostics.SetEnabled(not diagnostics.IsEnabled())
        updateCount()
        if UIRefs.refreshOverviewLogButtons then UIRefs.refreshOverviewLogButtons() end
    end)
    updateCount()
end)()

if UIRefs.refreshOverviewLogButtons then
    UIRefs.refreshOverviewLogButtons()
end

--// PvP page: Auto Half (Feint zur Swing-Mitte + Follow Up Swing)
local pvpPage = createTab("PvP")
--// Outfit-Steal (Morph Saves anderer Spieler) ------------------------------
-- Das Game speichert Outfits als Morph-Saves (AvatarRemotes.SaveOutfit, Name
-- + Tabelle {Accessories, BodyColors, BodyParts, Face, Shirt, Pants, TShirt}).
-- Wir lesen das getragene Outfit per Humanoid:GetAppliedDescription() (nur
-- das, was jeder ohnehin sieht) und speichern es als EIGENEN Morph-Save mit
-- dem Username des Spielers. Niemand verliert etwas, niemand wird
-- benachrichtigt - reines Kopieren des Aussehens in die eigene Liste.
-- (Im Outfits-Menue des Games ggf. neu oeffnen, damit die Liste laedt.)
local AvatarRemotesFolder = nil
local rebuildStealList

local function getAvatarRemotes()
    if AvatarRemotesFolder then return AvatarRemotesFolder end
    local ok, folder = pcall(function()
        return ReplicatedStorage:WaitForChild("AvatarRemotes", 5)
    end)
    if ok and folder then
        AvatarRemotesFolder = folder
        return folder
    end
    return nil
end

local OUTFIT_PARTS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }

local function outfitToHex(color)
    return string.format("%02X%02X%02X",
        math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function outfitFromPlayer(player)
    local char = player.Character
    if not char or not char.Parent then return nil, "character missing" end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil, "humanoid missing" end
    local okDesc, desc = pcall(function() return hum:GetAppliedDescription() end)
    if not okDesc or not desc then return nil, "outfit unreadable" end
    local okBuild, data = pcall(function()
        local t = { Accessories = {}, BodyColors = {}, BodyParts = {} }
        for _, part in ipairs(OUTFIT_PARTS) do
            local col = desc[part .. "Color"]
            if typeof(col) == "Color3" then
                t.BodyColors[part] = outfitToHex(col)
            end
            if part == "Head" then
                t.BodyParts[part] = desc[part] or 0
            else
                t.BodyParts[part] = 0
            end
        end
        for _, acc in ipairs(desc:GetAccessories(true)) do
            if acc.AssetId then
                t.Accessories[tostring(acc.AssetId)] = acc.AssetId
            end
        end
        t.Face = desc.Face or 0
        t.Shirt = desc.Shirt or 0
        t.Pants = desc.Pants or 0
        t.TShirt = desc.GraphicTShirt or 0
        return t
    end)
    if not okBuild or type(data) ~= "table" then return nil, "invalid data format" end
    return data
end

local stolenSession = {}
local lastStealAt = 0
local hubOutfitFile = "Berksha_OutfitLibrary.json"
local hubOutfitLibrary = {}
local rebuildHubOutfitList
if type(ENV.BerkshaOutfitLibrary) == "table" then
    for _, entry in ipairs(ENV.BerkshaOutfitLibrary) do
        if type(entry) == "table" and type(entry.name) == "string" and type(entry.data) == "table" then
            table.insert(hubOutfitLibrary, { name = entry.name, data = entry.data })
        end
    end
end
pcall(function()
    if type(readfile) == "function" then
        local exists = type(isfile) ~= "function" or isfile(hubOutfitFile)
        if exists then
            local decoded = HttpService:JSONDecode(readfile(hubOutfitFile))
            if type(decoded) == "table" then
                table.clear(hubOutfitLibrary)
                for _, entry in ipairs(decoded) do
                    if type(entry) == "table" and type(entry.name) == "string" and type(entry.data) == "table" then
                        table.insert(hubOutfitLibrary, { name = entry.name, data = entry.data })
                    end
                end
            end
        end
    end
end)

local function saveHubOutfitLibrary()
    local ok, encoded = pcall(function() return HttpService:JSONEncode(hubOutfitLibrary) end)
    if not ok then return false end
    ENV.BerkshaOutfitLibrary = table.clone(hubOutfitLibrary)
    local saved = false
    pcall(function()
        if type(writefile) ~= "function" then error("executor writefile unavailable") end
        writefile(hubOutfitFile, encoded)
        saved = true
    end)
    return saved
end

local function saveOutfitToHub(player)
    local data, err = outfitFromPlayer(player)
    if not data then
        logEvent("Hub outfit save " .. tostring(player and player.Name or "?") .. ": " .. tostring(err), "warning")
        return false
    end
    local name = tostring(player.DisplayName or player.Name) .. " (@" .. tostring(player.Name) .. ")"
    for index, entry in ipairs(hubOutfitLibrary) do
        if string.lower(entry.name) == string.lower(name) then
            hubOutfitLibrary[index] = { name = name, data = data }
            local saved = saveHubOutfitLibrary()
            logEvent(saved and ("Hub outfit updated: " .. name) or "Hub outfit update failed · writefile unavailable", saved and "success" or "warning")
            return saved
        end
    end
    table.insert(hubOutfitLibrary, { name = name, data = data })
    local saved = saveHubOutfitLibrary()
    if not saved then table.remove(hubOutfitLibrary) end
    logEvent(saved and ("Hub outfit saved: " .. name) or "Hub outfit save failed · writefile unavailable", saved and "success" or "warning")
    return saved
end

local function addHubOutfitToGame(entry)
    local remotes = getAvatarRemotes()
    local saveEv = remotes and remotes:FindFirstChild("SaveOutfit")
    if not saveEv then return false, "SaveOutfit remote missing" end
    local safeName = tostring(entry.name or "Berksha Outfit"):sub(1, 40)
    local ok = pcall(function() saveEv:FireServer(safeName, entry.data) end)
    if ok then return true end
    return false, "SaveOutfit request failed"
end

local function stealOutfit(player)
    if not player or player == LocalPlayer then return false end
    local data, err = outfitFromPlayer(player)
    if not data then
        logEvent("Save outfit " .. player.Name .. ": " .. tostring(err), "warning")
        return false
    end
    local remotes = getAvatarRemotes()
    if not remotes then
        logEvent("Outfit save: AvatarRemotes missing", "danger")
        return false
    end
    local saveEv = remotes:FindFirstChild("SaveOutfit")
    if not saveEv then
        logEvent("Outfit save: SaveOutfit remote missing", "danger")
        return false
    end
    local name = player.Name
    local okFire = pcall(function()
        saveEv:FireServer(name, data)
    end)
    if not okFire then
        logEvent("Save outfit " .. name .. ": request failed", "danger")
        return false
    end
    local count = 0
    for _ in pairs(data.Accessories) do count += 1 end
    local verified = false
    local getFn = remotes:FindFirstChild("GetOutfits")
    if getFn and getFn:IsA("RemoteFunction") then
        local okGet, list = pcall(function() return getFn:InvokeServer() end)
        if okGet and type(list) == "table" then
            for _, entry in ipairs(list) do
                if type(entry) == "table" and entry[1] == name then
                    verified = true
                    break
                end
            end
        end
    end
    stolenSession[player.UserId] = true
    lastStealAt = os.clock()
    logEvent("Outfit saved: " .. name .. " (" .. tostring(count) .. " Acc.)" .. (verified and " ✓" or ""), verified and "success" or "normal")
    if type(rebuildStealList) == "function" then
        task.delay(0.5, rebuildStealList)
    end
    return true
end

local function autoStealTick()
    if Settings.StealOutfits ~= true then return end
    if (os.clock() - lastStealAt) < 5 then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character.Parent
            and not stolenSession[player.UserId] then
            stealOutfit(player)
            return
        end
    end
end
--// PvP page: Hitbox Expander only
createHeader(pvpPage, "HITBOX EXPANDER").LayoutOrder = 1
UIRefs.hitboxExpandToggle = createToggle(pvpPage, "Hitbox Expander", Settings.HitboxExpand, function(value)
    Settings.HitboxExpand = value
    local hitbox = ENV.BerkshaHitboxExpander
    if hitbox then
        if value then
            hitbox.refresh()
        else
            hitbox.restoreAll()
        end
    end
    logEvent("Hitbox Expander " .. (value and "ON (hidden)" or "OFF (restored)"), value and "success" or "normal")
end)
UIRefs.hitboxExpandToggle.instance.LayoutOrder = 2
UIRefs.hitboxSizeSlider = createSlider(pvpPage, "Hitbox Size", 2, 30, Settings.HitboxSize, function(value)
    Settings.HitboxSize = math.floor(value * 2 + 0.5) / 2
    local hitbox = ENV.BerkshaHitboxExpander
    if hitbox and Settings.HitboxExpand then hitbox.refresh() end
end, function(value) return string.format("%.1f studs", value) end)
UIRefs.hitboxSizeSlider.instance.LayoutOrder = 3
UIRefs.hitboxVisualToggle = createToggle(pvpPage, "Show Visual Box (0.4 Transparency)", Settings.HitboxVisual, function(value)
    Settings.HitboxVisual = value
    local hitbox = ENV.BerkshaHitboxExpander
    if hitbox and Settings.HitboxExpand then hitbox.refresh() end
    logEvent("Hitbox visual " .. (value and "ON · transparency 0.4" or "OFF · invisible"), "normal")
end, true)
UIRefs.hitboxVisualToggle.instance.LayoutOrder = 4

--// Hitbox Color: same HSV picker design as Saber Color
-- Isolated function scope prevents picker locals exhausting the script chunk.
;(function()
    local rgb = { 55, 135, 255 }
    if type(Settings.HitboxColor) == "table" then
        rgb[1] = math.clamp(math.floor(tonumber(Settings.HitboxColor[1]) or 55), 0, 255)
        rgb[2] = math.clamp(math.floor(tonumber(Settings.HitboxColor[2]) or 135), 0, 255)
        rgb[3] = math.clamp(math.floor(tonumber(Settings.HitboxColor[3]) or 255), 0, 255)
    end
    local initialColor = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
    local hue, saturation, value = initialColor:ToHSV()
    local swatch
    local pickerPanel
    local hexLabel
    local svFrame
    local svCursor
    local hueBar
    local hueCursor
    local svOverlay
    local hueOverlay
    local svDragging = false
    local hueDragging = false

    local pickerRow = new("Frame", {
        Name = "HitboxColorPickerRow",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        LayoutOrder = 5,
        Parent = pvpPage,
    })
    corner(pickerRow, 6)
    stroke(pickerRow, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = "Hitbox Color",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -92, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = pickerRow,
    })
    swatch = new("TextButton", {
        Name = "HitboxColorPreview",
        Text = "EDIT",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Color3.fromRGB(15, 15, 15),
        AutoButtonColor = false,
        BackgroundColor3 = initialColor,
        Size = UDim2.fromOffset(64, 22),
        Position = UDim2.new(1, -74, 0.5, -11),
        Parent = pickerRow,
    })
    corner(swatch, 5)
    stroke(swatch, T.Stroke, 1, 0)

    pickerPanel = createExpandablePanel(pvpPage, 6)

    local function selectedColor()
        return Color3.fromHSV(hue, saturation, value)
    end
    local function updateHex(color)
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        hexLabel.Text = string.format("#%02X%02X%02X", r, g, b)
        swatch.BackgroundColor3 = color
    end
    ENV.BerkshaResetHitboxColorUI = function()
        local color = Color3.fromRGB(55, 135, 255)
        hue, saturation, value = color:ToHSV()
        Settings.HitboxColor = { 55, 135, 255 }
        if swatch then swatch.BackgroundColor3 = color end
        if svFrame then svFrame.BackgroundColor3 = Color3.fromHSV(hue, 1, 1) end
        if svCursor then svCursor.Position = UDim2.new(saturation, 0, 1 - value, 0) end
        if hueCursor then hueCursor.Position = UDim2.new(hue, 0, 0.5, 0) end
        if hexLabel then hexLabel.Text = "#3787FF" end
        local hitbox = ENV.BerkshaHitboxExpander
        if hitbox and Settings.HitboxExpand then hitbox.refresh() end
    end

    local function redrawPicker()
        if not svFrame or not hueBar then return end
        svFrame.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        svCursor.Position = UDim2.new(saturation, 0, 1 - value, 0)
        hueCursor.Position = UDim2.new(hue, 0, 0.5, 0)
        updateHex(selectedColor())
    end
    local function commitColor()
        local color = selectedColor()
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        Settings.HitboxColor = { r, g, b }
        redrawPicker()
        local hitbox = ENV.BerkshaHitboxExpander
        if hitbox and Settings.HitboxExpand and Settings.HitboxVisual then
            hitbox.refresh()
        end
    end

    -- Saturation / value field (same interaction and appearance as Saber picker).
    svFrame = new("Frame", {
        Name = "HitboxSaturationValueField",
        Size = UDim2.new(1, -12, 0, 132),
        BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 1,
        Parent = pickerPanel.instance,
        ZIndex = 2,
    })
    corner(svFrame, 6)
    stroke(svFrame, T.Stroke, 1, 0)
    local whiteLayer = new("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 2,
    })
    new("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
        Parent = whiteLayer,
    })
    local blackLayer = new("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 3,
    })
    new("UIGradient", {
        Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Rotation = 90,
        Parent = blackLayer,
    })
    svCursor = new("Frame", {
        Name = "HitboxColorCursor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(saturation, 0, 1 - value, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = selectedColor(),
        BorderSizePixel = 0,
        Parent = svFrame,
        ZIndex = 4,
    })
    corner(svCursor, 7)
    stroke(svCursor, Color3.new(1, 1, 1), 2, 0)
    svOverlay = new("TextButton", {
        Name = "HitboxColorFieldInput",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 5,
    })

    -- Hue strip
    local hueRow = new("Frame", {
        Name = "HitboxHuePickerRow",
        Size = UDim2.new(1, -12, 0, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 2,
        Parent = pickerPanel.instance,
    })
    hueBar = new("Frame", {
        Name = "HitboxHueBar",
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = hueRow,
    })
    corner(hueBar, 6)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        }),
        Rotation = 0,
        Parent = hueBar,
    })
    hueCursor = new("Frame", {
        Name = "HitboxHueCursor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(hue, 0, 0.5, 0),
        Size = UDim2.fromOffset(8, 20),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = hueBar,
        ZIndex = 3,
    })
    corner(hueCursor, 3)
    stroke(hueCursor, Color3.fromRGB(20, 20, 20), 1, 0)
    hueOverlay = new("TextButton", {
        Name = "HitboxHueInput",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = hueBar,
        ZIndex = 4,
    })
    hexLabel = addText(pickerPanel.instance, "#3787FF", 10, T.Sub, 18, true)
    hexLabel.LayoutOrder = 3

    local function applySVInput(input)
        local p = svFrame.AbsolutePosition
        local z = svFrame.AbsoluteSize
        if z.X <= 0 or z.Y <= 0 then return end
        saturation = math.clamp((input.Position.X - p.X) / z.X, 0, 1)
        value = 1 - math.clamp((input.Position.Y - p.Y) / z.Y, 0, 1)
        commitColor()
    end
    local function applyHueInput(input)
        local p = hueBar.AbsolutePosition
        local z = hueBar.AbsoluteSize
        if z.X <= 0 then return end
        hue = math.clamp((input.Position.X - p.X) / z.X, 0, 1)
        commitColor()
    end
    svOverlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            svDragging = true
            applySVInput(input)
        end
    end)
    hueOverlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            hueDragging = true
            applyHueInput(input)
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if svDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applySVInput(input)
        elseif hueDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applyHueInput(input)
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            svDragging = false
            hueDragging = false
        end
    end))

    local pickerOpen = false
    swatch.MouseButton1Click:Connect(function()
        pickerOpen = not pickerOpen
        pickerPanel.setOpen(pickerOpen)
        swatch.Text = pickerOpen and "DONE" or "EDIT"
        if pickerOpen then task.defer(redrawPicker) end
    end)
    redrawPicker()
end)()

createButton(pvpPage, "Reset Hitbox Expander", function()
    Settings.HitboxExpand = false
    Settings.HitboxSize = 10
    Settings.HitboxVisual = false
    Settings.HitboxColor = { 55, 135, 255 }
    if UIRefs.hitboxExpandToggle then UIRefs.hitboxExpandToggle.set(false) end
    if UIRefs.hitboxSizeSlider then UIRefs.hitboxSizeSlider.set(10) end
    if UIRefs.hitboxVisualToggle then UIRefs.hitboxVisualToggle.set(false) end
    if type(ENV.BerkshaResetHitboxColorUI) == "function" then
        pcall(ENV.BerkshaResetHitboxColorUI)
    end
    local hitbox = ENV.BerkshaHitboxExpander
    if hitbox and Settings.HitboxExpand then hitbox.refresh() end
    SettingsRuntime.scheduleSave()
    logEvent("Hitbox Expander reset to defaults", "success")
end).LayoutOrder = 7

--// Combat Assist: animation-aware Auto Slap + native direction-table Perfect Block
createHeader(pvpPage, "COMBAT ASSIST").LayoutOrder = 8
UIRefs.autoSlapToggleControl = createToggle(pvpPage, "Auto Slap", Settings.AutoSlap, function(value)
    Settings.AutoSlap = value
    refreshCombatTopBadges()
    slapState.scanAt = -10
    slapState.matchCheckAt = -10
    slapState.matchReady = false
    if value then
        reportBlockFilter()
        slapSetStatus(ENV.BerkshaIsMatchActive() and "Auto Slap: scanning nearby players and dummies" or "Auto Slap: waiting for match start")
        logEvent("Auto Slap ON (match-only; lobby protected; 4.15s cooldown)", "success")
    else
        slapSetStatus("Auto Slap: OFF")
        logEvent("Auto Slap OFF")
    end
end)
UIRefs.autoSlapToggleControl.instance.LayoutOrder = 9
createKeybindRow(pvpPage, "Auto Slap Hotkey", "AutoSlapHotkey").instance.LayoutOrder = 9.5
createToggle(pvpPage, "Include Players", Settings.SlapPlayers, function(value)
    Settings.SlapPlayers = value
    slapState.scanAt = -10
end, true).instance.LayoutOrder = 10
createToggle(pvpPage, "Include Dummies / NPCs", Settings.SlapDummies, function(value)
    Settings.SlapDummies = value
    slapState.scanAt = -10
end, true).instance.LayoutOrder = 11
UIRefs.slapStatusLabel = addText(pvpPage, "Auto Slap: OFF", 9, T.Sub, 20, false)
UIRefs.slapStatusLabel.LayoutOrder = 12
UIRefs.slapRosterLabel = addText(pvpPage, "0 open  ·  0 blocking  ·  0 rechecking", 9, T.Sub, 20, false)
UIRefs.slapRosterLabel.LayoutOrder = 13

-- Protected players are a collapsible sub-panel of Auto Slap.
-- An IIFE gives this roster its own Luau register frame; a `do` block does not.
;(function()
local slapIgnoreOpen = false
local slapIgnorePanel = createExpandablePanel(pvpPage, 15)
local slapIgnoreButton
slapIgnoreButton = createButton(pvpPage, "Protected Players  ▸", function()
    slapIgnoreOpen = not slapIgnoreOpen
    slapIgnorePanel.setOpen(slapIgnoreOpen)
    local label = slapIgnoreButton and slapIgnoreButton:FindFirstChildOfClass("TextLabel")
    if label then label.Text = slapIgnoreOpen and "Protected Players  ▾" or "Protected Players  ▸" end
end)
slapIgnoreButton.LayoutOrder = 14
local slapIgnoreScroll = new("ScrollingFrame", {
    Name = "SlapProtectedPlayers",
    Size = UDim2.new(1, 0, 0, 108),
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Acc,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    LayoutOrder = 2,
    Parent = slapIgnorePanel.instance,
})
corner(slapIgnoreScroll, 6)
stroke(slapIgnoreScroll, T.Stroke, 1, 0)
local slapIgnoreLayout = new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    Parent = slapIgnoreScroll,
})
slapIgnoreLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    slapIgnoreScroll.CanvasSize = UDim2.new(0, 0, 0, slapIgnoreLayout.AbsoluteContentSize.Y + 6)
end)
local function rebuildSlapIgnoreRoster()
    for _, child in ipairs(slapIgnoreScroll:GetChildren()) do
        if child ~= slapIgnoreLayout then child:Destroy() end
    end
    local roster = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then table.insert(roster, player) end
    end
    table.sort(roster, function(a, b)
        local an = string.lower(a.DisplayName .. " " .. a.Name)
        local bn = string.lower(b.DisplayName .. " " .. b.Name)
        return an < bn
    end)
    if #roster == 0 then return end
    for index, player in ipairs(roster) do
        local userIdKey = tostring(player.UserId)
        local title = "Ignore @" .. player.Name
        if player.DisplayName ~= player.Name then title = "Ignore " .. player.DisplayName .. "  (@" .. player.Name .. ")" end
        local ignored = slapState.isIgnoredPlayer(player)
        local control = createToggle(slapIgnoreScroll, title, ignored, function(value)
            if typeof(Settings.SlapIgnoredUserIds) ~= "table" then Settings.SlapIgnoredUserIds = {} end
            if value then
                Settings.SlapIgnoredUserIds[userIdKey] = true
            else
                Settings.SlapIgnoredUserIds[userIdKey] = nil
            end
            slapState.scanAt = -10
            slapFindTarget(os.clock())
            logEvent((value and "Auto Slap protection added: @" or "Auto Slap protection removed: @") .. player.Name,
                value and "success" or "normal")
        end, true)
        control.instance.Name = "SlapIgnoreUser_" .. userIdKey
        control.instance.LayoutOrder = index
    end
    task.defer(function()
        if slapIgnoreScroll.Parent then
            slapIgnoreScroll.CanvasSize = UDim2.new(0, 0, 0, slapIgnoreLayout.AbsoluteContentSize.Y + 6)
        end
    end)
end
rebuildSlapIgnoreRoster()
trackConnection(Players.PlayerAdded:Connect(function()
    task.defer(rebuildSlapIgnoreRoster)
end))
trackConnection(Players.PlayerRemoving:Connect(function()
    task.defer(rebuildSlapIgnoreRoster)
end))
end)() -- Protected-player roster UI scope

--// Perfect Block: its own collapsible section inside the PvP page
createHeader(pvpPage, "PERFECT BLOCK").LayoutOrder = 17
UIRefs.perfectBlockToggleControl = createToggle(pvpPage, "Enable Perfect Blocking", Settings.PerfectBlock, function(value)
    Settings.PerfectBlock = value
    refreshCombatTopBadges()
    if value then
        connectMirror()
        ensurePushTracking()
        logEvent("Perfect Blocking ON · cursor-side guard profiles with swing-matched server directions", "success")
        PerfectBlock.step(os.clock())
    else
        if Settings.AutoDisarm == true then
            PerfectBlock.step(os.clock())
        else
            PerfectBlock.shutdown()
        end
        logEvent("Perfect Blocking OFF")
    end
end)
UIRefs.perfectBlockToggleControl.instance.LayoutOrder = 18
refreshCombatTopBadges() -- reflect persisted ON/OFF state immediately on first render
createKeybindRow(pvpPage, "Perfect Block Hotkey", "PerfectBlockHotkey").instance.LayoutOrder = 18.5
UIRefs.perfectBlockStatus = addText(pvpPage, "Perfect Block: hold your normal block input", 9, T.Sub, 22, false)
UIRefs.perfectBlockStatus.LayoutOrder = 19
UIRefs.autoDisarmToggleControl = createToggle(pvpPage, "Auto Disarm", Settings.AutoDisarm, function(value)
    Settings.AutoDisarm = value
    -- Update the title indicator before any optional diagnostics/cleanup call.
    -- An error below must never leave the OFF badge stuck in the title bar.
    refreshCombatTopBadges()
    if value then
        if Settings.PerfectBlock == true then
            Settings.PerfectBlock = false
            if UIRefs.perfectBlockToggleControl then
                UIRefs.perfectBlockToggleControl.set(false)
            else
                PerfectBlock.step(os.clock())
            end
            logEvent("Perfect Blocking automatically switched OFF · Auto Disarm has priority", "normal")
        end
        connectMirror()
        SaberCache.preload({ "ClientState", "ServerState", "Block", "ManualBlock" }, "Auto Disarm")
        PerfectBlock.prepare()
        logEvent("Auto Disarm ON · native cursor-side filter + side-matched manual-block pulses", "success")
    else
        pushCandidateRefreshInterval = 0.45
        -- Stop any in-flight pulse and release the temporary guard immediately;
        -- do not wait for the next Heartbeat to process the OFF state.
        pcall(function() PerfectBlock.step(os.clock()) end)
        pcall(function()
            local disarmLog = ENV.BerkshaDisarmLog
            if disarmLog and type(disarmLog.Add) == "function" then
                disarmLog.Add("AUTO_DISARM_DISABLED", nil, {
                    enabled = false,
                    cleanup = "pulse and temporary guard released immediately by OFF callback",
                }, "info")
            end
        end)
        logEvent("Auto Disarm OFF")
        setDisarmStatus("OFF")
    end
    refreshCombatTopBadges()
end)
UIRefs.autoDisarmToggleControl.instance.LayoutOrder = 21.5
createKeybindRow(pvpPage, "Auto Disarm Hotkey", "AutoDisarmHotkey").instance.LayoutOrder = 21.55
refreshCombatTopBadges()
UIRefs.autoDisarmStatus = addText(pvpPage, "Auto Disarm: " .. (Settings.AutoDisarm and (PerfectBlock.getDisarmStatus() or "starting") or "OFF"), 9, T.Sub, 22, false)
UIRefs.autoDisarmStatus.LayoutOrder = 21.6

--// Auto Half: native Feint + animation-edge detection + native half-window watcher.
createHeader(pvpPage, "AUTO HALF").LayoutOrder = 23
UIRefs.autoHalfToggleControl = createToggle(pvpPage, "Enable Auto Half", Settings.AutoHalf, function(value)
    Settings.AutoHalf = value
    Half.phase = "idle"
    Half.fired = false
    Half.clicked = false
    Half.prevServerSwing = false
    Half.swingComboCount = nil
    Half.swingMaxComboCount = nil
    Half.feintDueAt = 0
    Half.pendingSwingAt = nil
    Half.bounceReturnedAt = nil
    Half.pendingAnimationEdgeAt = nil
    Half.lastObservedTrack = nil
    Half.lastObservedTrackPlaying = false
    Half.lastObservedTrackPosition = nil
    Half.lastObservedTrackSpeed = nil
    restoreAutoHalfMouseDown()
    Half.awaitingFollowupConfirm = false
    Half.followupInProgress = false
    Half.followupSwingSeen = false
    Half.followupSwingAt = 0
    Half.chainCount = 0
    Half.chainWaitAt = 0
    if value then
        connectMirror()
        SaberCache.preload({ "ClientState", "ServerState", "Feint", "Swing", "PrimaryAction", "Block", "ManualBlock" }, "Auto Half")
        halfSetStatus("armed · waiting for your next swing")
        if not VirtualInputManager then
            logEvent("Auto Half ON · native Feint preferred; Q fallback unavailable", "warning")
        else
            logEvent("Auto Half ON · native Feint preferred, Q fallback available", "success")
        end
    else
        halfSetStatus("OFF")
        logEvent("Auto Half OFF")
    end
end)
UIRefs.autoHalfToggleControl.instance.LayoutOrder = 24
createSlider(pvpPage, "Q / Feint Timing", 40, 260, Settings.HalfDelayMs, function(value)
    Settings.HalfDelayMs = math.clamp(math.floor(value + 0.5), 40, 260)
end, function(value)
    return tostring(math.floor(value + 0.5)) .. " ms"
end).instance.LayoutOrder = 25
createToggle(pvpPage, "Follow Up Swing", Settings.HalfAutoClick, function(value)
    Settings.HalfAutoClick = value
    if value then
        logEvent("Auto Half follow-up ON · waits for the native canHalfSwing window", "success")
    else
        logEvent("Auto Half follow-up OFF · Q still returns the swing")
    end
end, true).instance.LayoutOrder = 26
createSlider(pvpPage, "Fallback Follow Up Delay", 180, 500, Settings.HalfClickDelayMs, function(value)
    Settings.HalfClickDelayMs = math.clamp(math.floor(value + 0.5), 180, 500)
end, function(value)
    return tostring(math.floor(value + 0.5)) .. " ms"
end).instance.LayoutOrder = 27
createToggle(pvpPage, "Multi Swing Chain", Settings.AutoHalfMultiSwing, function(value)
    Settings.AutoHalfMultiSwing = value
    if value then
        logEvent("Multi Swing Chain ON · repeats server-confirmed swing cycles", "success")
    else
        logEvent("Multi Swing Chain OFF", "normal")
    end
end, true).instance.LayoutOrder = 28
createSlider(pvpPage, "Maximum Chain Swings", 2, 10, Settings.HalfMultiSwingCount, function(value)
    Settings.HalfMultiSwingCount = math.clamp(math.floor(value + 0.5), 2, 10)
end, function(value)
    return tostring(math.floor(value + 0.5)) .. " swings"
end).instance.LayoutOrder = 29
UIRefs.autoHalfStatus = addText(pvpPage, Settings.AutoHalf and "Auto Half: armed · waiting for your next swing" or "Auto Half: OFF", 9, T.Sub, 22, false)
UIRefs.autoHalfStatus.LayoutOrder = 29.5

createHeader(pvpPage, "AUTO SWINGBLOCK").LayoutOrder = 32
UIRefs.autoSwingblockToggleControl = createToggle(pvpPage, "Enable Auto Swingblock", Settings.AutoSwingblock, function(value)
    Settings.AutoSwingblock = value
    AutoSwingblockRuntime.nextAttemptAt = 0
    if value then
        connectMirror()
        SaberCache.preload({ "ClientState", "ServerState", "Block" }, "Auto Swingblock")
        autoSwingblockStatus("starting native guard")
        logEvent("Auto Swingblock ON · maintaining the game's native directional block", "success")
    else
        releaseAutoSwingblock()
        autoSwingblockStatus("OFF")
        logEvent("Auto Swingblock OFF")
    end
end)
UIRefs.autoSwingblockToggleControl.instance.LayoutOrder = 33
UIRefs.autoSwingblockStatus = addText(pvpPage, "Auto Swingblock: " .. (Settings.AutoSwingblock and "starting native guard" or "OFF"), 9, T.Sub, 22, false)
UIRefs.autoSwingblockStatus.LayoutOrder = 34
if Settings.AutoHalf then
    connectMirror()
    halfSetStatus("armed · waiting for your next swing")
end
if Settings.AutoDisarm then
    connectMirror()
    SaberCache.preload({ "ClientState", "ServerState", "Block", "ManualBlock" }, "saved Auto Disarm setting")
    PerfectBlock.prepare()
end
if Settings.AutoSwingblock then
    connectMirror()
    SaberCache.preload({ "ClientState", "ServerState", "Block" }, "saved Auto Swingblock setting")
    autoSwingblockStatus("starting native guard")
end

-- Combat hotkey capture/dispatch. Capture has priority over toggling and is safe
-- while the user is assigning a key; text boxes and processed game input are ignored.
SettingsRuntime.lastCombatHotkeyAt = 0
trackConnection(UserInputService.InputBegan:Connect(function(input, processed)
    if SettingsRuntime.activeKeybindCapture then
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local capture = SettingsRuntime.activeKeybindCapture
        local keyName = input.KeyCode.Name
        if keyName == "Escape" then
            SettingsRuntime.activeKeybindCapture = nil
            capture.refresh(false)
            return
        end
        if keyName == "Backspace" or keyName == "Delete" then
            Settings[capture.settingKey] = "None"
        elseif keyName ~= "Unknown" then
            if keyName == "LeftAlt" or keyName == "RightAlt" or keyName == "RightShift" then
                capture.refresh(true)
                return
            end
            local conflict = false
            for settingName, assignedKey in pairs({
                AutoSlapHotkey = Settings.AutoSlapHotkey,
                PerfectBlockHotkey = Settings.PerfectBlockHotkey,
                AutoDisarmHotkey = Settings.AutoDisarmHotkey,
            }) do
                if settingName ~= capture.settingKey and assignedKey == keyName then
                    conflict = true
                    break
                end
            end
            if conflict then
                SettingsRuntime.activeKeybindCapture = nil
                capture.refresh(false)
                logEvent("That key is already assigned to the other combat feature", "warning")
                return
            end
            Settings[capture.settingKey] = keyName
        else
            return
        end
        SettingsRuntime.activeKeybindCapture = nil
        capture.refresh(false)
        SettingsRuntime.scheduleSave()
        logEvent(capture.settingKey .. " set to " .. tostring(Settings[capture.settingKey]), "success")
        return
    end

    if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local focused = false
    pcall(function() focused = UserInputService:GetFocusedTextBox() ~= nil end)
    if focused then return end
    local keyName = input.KeyCode.Name
    if keyName == "Unknown" or (os.clock() - SettingsRuntime.lastCombatHotkeyAt) < 0.22 then return end

    if keyName == Settings.AutoSlapHotkey and keyName ~= "None" then
        SettingsRuntime.lastCombatHotkeyAt = os.clock()
        UIRefs.autoSlapToggleControl.set(not UIRefs.autoSlapToggleControl.get())
    elseif keyName == Settings.PerfectBlockHotkey and keyName ~= "None" then
        SettingsRuntime.lastCombatHotkeyAt = os.clock()
        UIRefs.perfectBlockToggleControl.set(not UIRefs.perfectBlockToggleControl.get())
    elseif keyName == Settings.AutoDisarmHotkey and keyName ~= "None" then
        SettingsRuntime.lastCombatHotkeyAt = os.clock()
        UIRefs.autoDisarmToggleControl.set(not UIRefs.autoDisarmToggleControl.get())
    end
end))

--// Clans page: Roblox Groups classified as Ally / Enemy -------------------
local clansPage = createTab("Clans")
createHeader(clansPage, "SEARCH GROUPS").LayoutOrder = 1
ClanSystem.searchInput = new("TextBox", {
    Name = "ClanSearchInput",
    Text = "",
    PlaceholderText = "Search clan / Roblox group name or Group ID...",
    PlaceholderColor3 = T.Sub,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = T.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = T.Elem,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 34),
    LayoutOrder = 2,
    Parent = clansPage,
})
corner(ClanSystem.searchInput, 6)
stroke(ClanSystem.searchInput, T.Stroke, 1, 0)
new("UIPadding", { PaddingLeft = UDim.new(0, 9), Parent = ClanSystem.searchInput })
createButton(clansPage, "Search Groups / Add Group ID", function()
    ClanSystem.searchGroups(ClanSystem.searchInput.Text)
end).LayoutOrder = 3
ClanSystem.searchStatus = addText(clansPage, "Search a Roblox group and assign it as Ally or Enemy", 9, T.Sub, 20, false)
ClanSystem.searchStatus.LayoutOrder = 4
ClanSystem.resultsScroll = new("ScrollingFrame", {
    Name = "ClanSearchResults",
    Size = UDim2.new(1, 0, 0, 112),
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Acc,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    LayoutOrder = 5,
    Parent = clansPage,
})
corner(ClanSystem.resultsScroll, 6)
stroke(ClanSystem.resultsScroll, T.Stroke, 1, 0)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    Parent = ClanSystem.resultsScroll,
})
createHeader(clansPage, "TRACKED CLANS").LayoutOrder = 6
ClanSystem.savedScroll = new("ScrollingFrame", {
    Name = "TrackedClans",
    Size = UDim2.new(1, 0, 0, 140),
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Acc,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    LayoutOrder = 7,
    Parent = clansPage,
})
corner(ClanSystem.savedScroll, 6)
stroke(ClanSystem.savedScroll, T.Stroke, 1, 0)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    Parent = ClanSystem.savedScroll,
})
createHeader(clansPage, "SERVER MEMBERS").LayoutOrder = 8
ClanSystem.playersScroll = new("ScrollingFrame", {
    Name = "ClanServerMembers",
    Size = UDim2.new(1, 0, 0, 156),
    BackgroundColor3 = T.BG2,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = T.Acc,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    LayoutOrder = 9,
    Parent = clansPage,
})
corner(ClanSystem.playersScroll, 6)
stroke(ClanSystem.playersScroll, T.Stroke, 1, 0)
new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 3),
    Parent = ClanSystem.playersScroll,
})
createButton(clansPage, "Refresh Player Clan Detection", function()
    ClanSystem.refreshAll(true)
    if ClanSystem.searchStatus then ClanSystem.searchStatus.Text = "Refreshing group memberships for current players..." end
    logEvent("Clan membership refresh requested")
end).LayoutOrder = 10
ClanSystem.renderSaved()
ClanSystem.renderResults()
ClanSystem.renderPlayers()
ClanSystem.start()

--// ESP page (nur Spieler)
local espPage = createTab("ESP")
createHeader(espPage, "PLAYERS").LayoutOrder = 1
createToggle(espPage, "Player ESP", Settings.PlayerESP, function(value)
    Settings.PlayerESP = value
    logEvent("Player ESP " .. (value and "ON" or "OFF"))
end).instance.LayoutOrder = 2
createHeader(espPage, "OVERLAY").LayoutOrder = 3
createToggle(espPage, "Boxes", Settings.ESPBoxes, function(value)
    Settings.ESPBoxes = value
end).instance.LayoutOrder = 4
createToggle(espPage, "Highlight", Settings.ESPHighlight, function(value)
    Settings.ESPHighlight = value
end).instance.LayoutOrder = 5
createHeader(espPage, "CLAN COLORS").LayoutOrder = 6
createToggle(espPage, "Show Allies", Settings.ESPShowAllies, function(value)
    Settings.ESPShowAllies = value
    updateESP()
end).instance.LayoutOrder = 7
createToggle(espPage, "Show Enemies", Settings.ESPShowEnemies, function(value)
    Settings.ESPShowEnemies = value
    updateESP()
end).instance.LayoutOrder = 8
createHeader(espPage, "DATA").LayoutOrder = 10
createToggle(espPage, "Show Health", Settings.ESPHealth, function(value)
    Settings.ESPHealth = value
end).instance.LayoutOrder = 11
createToggle(espPage, "Show Distance", Settings.ESPDistance, function(value)
    Settings.ESPDistance = value
end).instance.LayoutOrder = 12
createSlider(espPage, "ESP Render Distance", 50, 1500, Settings.ESPRange, function(value)
    Settings.ESPRange = value
end, function(value) return string.format("%.0f studs", value) end).instance.LayoutOrder = 13
createHeader(espPage, "PERFORMANCE").LayoutOrder = 14
createSlider(espPage, "Max ESP Targets", 5, 100, Settings.ESPMaxTargets, function(value)
    Settings.ESPMaxTargets = value
end, function(value) return string.format("%.0f", value) end).instance.LayoutOrder = 15
createToggle(espPage, "Damage Numbers [BETA]", Settings.DamageNumbers, function(value)
    Settings.DamageNumbers = value
    Dmg.maintain()
    logEvent("Damage Numbers [BETA] " .. (value and "ON (own confirmed hits)" or "OFF"), value and "success" or "normal")
end).instance.LayoutOrder = 16

--// Saber page: unified local HSV color picker and rainbow controls
-- Isolate this UI builder from the main chunk to stay below Luau's local-register cap.
;(function()
local saberPage = createTab("Saber")
createHeader(saberPage, "SABER COLOR").LayoutOrder = 1

do
    local current = Saber.targetColor()
    local hue, saturation, value = current:ToHSV()
    local rainbowToggle
    local pickerPanel
    local swatch
    local hexLabel
    local hueBar
    local hueCursor
    local svSurface
    local svCursor
    local svOverlay
    local hueOverlay
    local svDragging = false
    local hueDragging = false

    local pickerRow = new("Frame", {
        Name = "SaberColorPickerRow",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        LayoutOrder = 2,
        Parent = saberPage,
    })
    corner(pickerRow, 6)
    stroke(pickerRow, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = "Color Picker [Local]",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.Text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -92, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = pickerRow,
    })
    swatch = new("TextButton", {
        Name = "SaberColorPreview",
        Text = "EDIT",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Color3.fromRGB(15, 15, 15),
        AutoButtonColor = false,
        BackgroundColor3 = current,
        Size = UDim2.fromOffset(64, 22),
        Position = UDim2.new(1, -74, 0.5, -11),
        Parent = pickerRow,
    })
    corner(swatch, 5)
    stroke(swatch, T.Stroke, 1, 0)

    pickerPanel = createExpandablePanel(saberPage, 3)

    local function selectedColor()
        return Color3.fromHSV(hue, saturation, value)
    end
    local function updateHex(color)
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        hexLabel.Text = string.format("#%02X%02X%02X", r, g, b)
        swatch.BackgroundColor3 = color
    end
    local function redrawPicker()
        if not svSurface or not hueBar then return end
        svSurface.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
        svCursor.Position = UDim2.new(saturation, 0, 1 - value, 0)
        hueCursor.Position = UDim2.new(hue, 0, 0.5, 0)
        updateHex(selectedColor())
    end
    local function commitColor()
        local color = selectedColor()
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        Settings.SaberColor = { r, g, b }
        Settings.SaberRainbow = false
        Saber.dirty = true
        Saber.lastApply = os.clock()
        Saber.apply(color)
        Saber.refreshStatus()
        redrawPicker()
        if rainbowToggle and rainbowToggle.get() then
            rainbowToggle.set(false)
        end
    end

    -- Saturation / value field
    local svFrame = new("Frame", {
        Name = "SaturationValueField",
        Size = UDim2.new(1, -12, 0, 132),
        BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 1,
        Parent = pickerPanel.instance,
        ZIndex = 2,
    })
    corner(svFrame, 6)
    stroke(svFrame, T.Stroke, 1, 0)
    local whiteLayer = new("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 2,
    })
    new("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
        Parent = whiteLayer,
    })
    local blackLayer = new("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 3,
    })
    new("UIGradient", {
        Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Rotation = 90,
        Parent = blackLayer,
    })
    svCursor = new("Frame", {
        Name = "ColorCursor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(saturation, 0, 1 - value, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = selectedColor(),
        BorderSizePixel = 0,
        Parent = svFrame,
        ZIndex = 4,
    })
    corner(svCursor, 7)
    stroke(svCursor, Color3.new(1, 1, 1), 2, 0)
    svSurface = svFrame
    svOverlay = new("TextButton", {
        Name = "ColorFieldInput",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = svFrame,
        ZIndex = 5,
    })

    -- Hue strip
    local hueRow = new("Frame", {
        Name = "HuePickerRow",
        Size = UDim2.new(1, -12, 0, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 2,
        Parent = pickerPanel.instance,
    })
    hueBar = new("Frame", {
        Name = "HueBar",
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = hueRow,
    })
    corner(hueBar, 6)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        }),
        Rotation = 0,
        Parent = hueBar,
    })
    hueCursor = new("Frame", {
        Name = "HueCursor",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(hue, 0, 0.5, 0),
        Size = UDim2.fromOffset(8, 20),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = hueBar,
        ZIndex = 3,
    })
    corner(hueCursor, 3)
    stroke(hueCursor, Color3.fromRGB(20, 20, 20), 1, 0)
    hueOverlay = new("TextButton", {
        Name = "HueInput",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = hueBar,
        ZIndex = 4,
    })
    hexLabel = addText(pickerPanel.instance, "#000000", 10, T.Sub, 18, true)
    hexLabel.LayoutOrder = 3

    local function applySVInput(input)
        local p = svFrame.AbsolutePosition
        local z = svFrame.AbsoluteSize
        if z.X <= 0 or z.Y <= 0 then return end
        saturation = math.clamp((input.Position.X - p.X) / z.X, 0, 1)
        value = 1 - math.clamp((input.Position.Y - p.Y) / z.Y, 0, 1)
        commitColor()
    end
    local function applyHueInput(input)
        local p = hueBar.AbsolutePosition
        local z = hueBar.AbsoluteSize
        if z.X <= 0 then return end
        hue = math.clamp((input.Position.X - p.X) / z.X, 0, 1)
        commitColor()
    end
    svOverlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            svDragging = true
            applySVInput(input)
        end
    end)
    hueOverlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            hueDragging = true
            applyHueInput(input)
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if svDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applySVInput(input)
        elseif hueDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applyHueInput(input)
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            svDragging = false
            hueDragging = false
        end
    end))

    local pickerOpen = false
    swatch.MouseButton1Click:Connect(function()
        pickerOpen = not pickerOpen
        pickerPanel.setOpen(pickerOpen)
        swatch.Text = pickerOpen and "DONE" or "EDIT"
        if pickerOpen then task.defer(redrawPicker) end
    end)

    rainbowToggle = createToggle(pickerPanel.instance, "Rainbow Mode", Settings.SaberRainbow, function(enabled)
        if enabled then
            Settings.SaberRainbow = true
            Saber.dirty = true
            Saber.lastApply = 0
            Saber.refreshStatus()
            logEvent("Rainbow mode enabled (local)", "success")
        else
            local frozen = Saber.targetColor()
            Settings.SaberRainbow = false
            Settings.SaberColor = {
                math.floor(frozen.R * 255 + 0.5),
                math.floor(frozen.G * 255 + 0.5),
                math.floor(frozen.B * 255 + 0.5),
            }
            Saber.dirty = true
            Saber.lastApply = os.clock()
            Saber.apply(frozen)
            Saber.refreshStatus()
        end
    end)
    rainbowToggle.instance.LayoutOrder = 20
    createSlider(pickerPanel.instance, "Rainbow Speed", 0.1, 2, Settings.SaberSpeed, function(speed)
        Settings.SaberSpeed = math.floor(speed * 10 + 0.5) / 10
    end, function(speed) return string.format("%.1fx", speed) end).instance.LayoutOrder = 21

    redrawPicker()
end
Saber.refreshStatus()
end)()

--// Utility page: isolated builder scope to keep main-chunk locals below Luau's 200-register limit.
;(function()
local utilityPage = createTab("Utility")
createHeader(utilityPage, "ACTIONS").LayoutOrder = 1
createButton(utilityPage, "Refresh Entity Scan", function()
    local oldModels = {}
    for model in pairs(espRecords) do table.insert(oldModels, model) end
    for _, model in ipairs(oldModels) do destroyEsp(model) end
    table.clear(espRecords)
    updateESP()
    logEvent("Entity scan refreshed", "success")
end).LayoutOrder = 2
createButton(utilityPage, "Save Current Settings", function()
    local ok = pcall(saveSettingsSnapshot)
    if ok and ENV.BerkshaSettingsDiskSaved == true then
        logEvent("Settings saved to " .. SettingsRuntime.settingsFile, "success")
    else
        logEvent("Settings kept for this executor session; file writing is unavailable", "warning")
    end
end).LayoutOrder = 3

-- External Emotes are loaded only after an explicit click. A successful launch
-- is one-shot per Berksha session to avoid duplicate Emotes GUIs/connections.
;(function()
    local EMOTES_SCRIPT_URL = "https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"
    local loading = false
    local started = false
    local button
    button = createButton(utilityPage, "OPEN EMOTES SCRIPT", function()
        if loading or started then return end
        loading = true
        local label = button and button:FindFirstChildOfClass("TextLabel")
        if label then label.Text = "LOADING EMOTES..." end

        local ok, err = pcall(function()
            if type(game.HttpGet) ~= "function" then
                error("game:HttpGet is unavailable")
            end
            if type(loadstring) ~= "function" then
                error("loadstring is unavailable in this executor")
            end
            local source = game:HttpGet(EMOTES_SCRIPT_URL)
            if type(source) ~= "string" or source == "" then
                error("Emotes script returned an empty response")
            end
            local chunk, compileError = loadstring(source)
            if type(chunk) ~= "function" then
                error("Emotes script compilation failed: " .. tostring(compileError))
            end
            chunk()
        end)

        loading = false
        if ok then
            started = true
            if label and label.Parent then label.Text = "EMOTES SCRIPT STARTED" end
            logEvent("Emotes script started from Utility", "success")
        else
            if label and label.Parent then label.Text = "OPEN EMOTES SCRIPT · RETRY" end
            logEvent("Emotes loader failed: " .. tostring(err), "warning")
            warn("[Berksha] Emotes loader failed: " .. tostring(err))
        end
    end)
    button.LayoutOrder = 4
end)()

createHeader(utilityPage, "MAP UTILITIES").LayoutOrder = 5

--// Map utility: remove the current map's KillParts.Kill groups on demand.
-- The control remains available after removal and re-checks the live map tree,
-- so a replacement map (or a respawned Kill node) becomes READY automatically.
;(function()
    local statusButton
    local statusLabel
    local lastDeletedFolder = nil
    local lastDeletedCount = 0
    local refreshRevision = 0

    local function getKillPartsFolder()
        local map = workspace:FindFirstChild("Map")
        local mapModel = map and map:FindFirstChild("MapModel")
        local folder = mapModel and mapModel:FindFirstChild("KillParts")
        return map, folder
    end

    local function findKillRoots(folder)
        local matches = {}
        if not folder then return matches end
        for _, instance in ipairs(folder:GetDescendants()) do
            if instance.Name == "Kill" then
                local hasKillAncestor = false
                local ancestor = instance.Parent
                while ancestor and ancestor ~= folder do
                    if ancestor.Name == "Kill" then
                        hasKillAncestor = true
                        break
                    end
                    ancestor = ancestor.Parent
                end
                if not hasKillAncestor then
                    table.insert(matches, instance)
                end
            end
        end
        return matches
    end

    local function setKillStatus(message, tone)
        if not statusLabel or not statusLabel.Parent then return end
        statusLabel.Text = message
        statusLabel.TextColor3 = tone == "success" and T.Green
            or tone == "warning" and T.Orange
            or T.Text
    end

    local function refreshKillStatus()
        local _, folder = getKillPartsFolder()
        if not folder then
            setKillStatus("REMOVE KILL PARTS · MAP LOADING", "normal")
            return
        end
        local roots = findKillRoots(folder)
        if #roots > 0 then
            setKillStatus("REMOVE KILL PARTS · READY (" .. tostring(#roots) .. ")", "normal")
        elseif lastDeletedFolder == folder then
            setKillStatus("KILL PARTS · DELETED (" .. tostring(lastDeletedCount) .. ")", "success")
        else
            setKillStatus("KILL PARTS · NOT FOUND", "warning")
        end
    end

    local function queueKillStatusRefresh()
        refreshRevision += 1
        local revision = refreshRevision
        task.delay(0.12, function()
            if alive and revision == refreshRevision then
                refreshKillStatus()
            end
        end)
    end

    statusButton = createButton(utilityPage, "REMOVE KILL PARTS · CHECKING", function()
        local _, folder = getKillPartsFolder()
        if not folder then
            setKillStatus("REMOVE KILL PARTS · MAP LOADING", "warning")
            logEvent("KillParts folder is not available in the current map", "warning")
            return
        end

        local roots = findKillRoots(folder)
        if #roots == 0 then
            if lastDeletedFolder == folder then
                setKillStatus("KILL PARTS · ALREADY DELETED", "success")
                logEvent("Current map KillParts were already deleted")
            else
                setKillStatus("KILL PARTS · NOT FOUND", "warning")
                logEvent("No Kill nodes found under current MapModel.KillParts", "warning")
            end
            return
        end

        local removed = 0
        for _, instance in ipairs(roots) do
            if instance and instance.Parent then
                local okDestroy = pcall(function() instance:Destroy() end)
                if okDestroy then removed += 1 end
            end
        end

        if removed > 0 then
            lastDeletedFolder = folder
            lastDeletedCount = removed
            setKillStatus("KILL PARTS · DELETED (" .. tostring(removed) .. ")", "success")
            logEvent("Removed " .. tostring(removed) .. " Kill node(s) from the current map", "success")
        else
            setKillStatus("KILL PARTS · REMOVE FAILED", "warning")
            logEvent("Could not remove current map Kill nodes", "warning")
        end
        queueKillStatusRefresh()
    end)
    statusButton.LayoutOrder = 6
    statusLabel = statusButton:FindFirstChildOfClass("TextLabel")

    local function isRelevantMapChange(instance)
        if not instance then return false end
        if instance.Name == "Map" then return true end
        if instance.Name ~= "MapModel" and instance.Name ~= "KillParts" and instance.Name ~= "Kill" then
            return false
        end
        local ancestor = instance.Parent
        while ancestor and ancestor ~= workspace do
            if ancestor.Name == "Map" then return true end
            ancestor = ancestor.Parent
        end
        return false
    end

    trackConnection(workspace.DescendantAdded:Connect(function(instance)
        if isRelevantMapChange(instance) then queueKillStatusRefresh() end
    end))
    trackConnection(workspace.DescendantRemoving:Connect(function(instance)
        if isRelevantMapChange(instance) then queueKillStatusRefresh() end
    end))
    refreshKillStatus()
end)()

createHeader(utilityPage, "NOTICE · PLAYER SPAWN ALERTS").LayoutOrder = 7
addText(utilityPage, "Choose players to receive a notification when they join or respawn.", 10, T.Sub, 30, false).LayoutOrder = 8
;(function()
    local noticeToolbar = new("Frame", {
        Name = "NoticePlayerToolbar", Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1, LayoutOrder = 9, Parent = utilityPage,
    })
    local noticeSearch = new("TextBox", {
        Name = "NoticePlayerSearch", Text = "", PlaceholderText = "Search players...",
        PlaceholderColor3 = T.Sub, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = T.Elem, BorderSizePixel = 0,
        Size = UDim2.new(1, -96, 1, 0), Position = UDim2.fromOffset(0, 0), Parent = noticeToolbar,
    })
    corner(noticeSearch, 7)
    stroke(noticeSearch, T.Stroke, 1, 0)
    new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 8), Parent = noticeSearch })
    local noticeRefresh = new("TextButton", {
        Name = "RefreshNoticePlayers", Text = "REFRESH", Font = Enum.Font.GothamBold,
        TextSize = 9, TextColor3 = T.Text, BackgroundColor3 = T.Elem,
        BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(86, 38),
        Position = UDim2.new(1, -86, 0, 0), Parent = noticeToolbar,
    })
    corner(noticeRefresh, 7)
    stroke(noticeRefresh, T.Stroke, 1, 0)

    local noticeList = new("Frame", {
        Name = "NoticePlayerList", Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 10, Parent = utilityPage,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7), Parent = noticeList })
    local thumbnailCache = {}
    local noticeSpawnConnections = {}

    local function isNoticeMarked(userId)
        for _, id in ipairs(Settings.NoticeMarkedPlayers or {}) do
            if tonumber(id) == tonumber(userId) then return true end
        end
        return false
    end
    local function setNoticeMarked(player, marked)
        local kept = {}
        for _, id in ipairs(Settings.NoticeMarkedPlayers or {}) do
            if tonumber(id) ~= player.UserId then table.insert(kept, tostring(id)) end
        end
        if marked then table.insert(kept, tostring(player.UserId)) end
        Settings.NoticeMarkedPlayers = kept
        if SettingsRuntime and SettingsRuntime.scheduleSave then SettingsRuntime.scheduleSave() end
    end
    local function showPlayerSpawnNotice(player, eventLabel)
        if not alive or not player or player == LocalPlayer or not isNoticeMarked(player.UserId) then return end
        local starterGui = game:GetService("StarterGui")
        local ok = pcall(function()
            starterGui:SetCore("SendNotification", {
                Title = "Berksha · Notice",
                Text = player.DisplayName .. " (" .. player.Name .. ") " .. eventLabel,
                Duration = 3,
            })
        end)
        if not ok then
            task.delay(0.5, function()
                if alive and player.Parent and isNoticeMarked(player.UserId) then
                    pcall(function()
                        starterGui:SetCore("SendNotification", {
                            Title = "Berksha · Notice", Text = player.Name .. " " .. eventLabel, Duration = 3,
                        })
                    end)
                end
            end)
        end
    end
    local function watchNoticePlayer(player)
        if player == LocalPlayer or noticeSpawnConnections[player] then return end
        noticeSpawnConnections[player] = player.CharacterAdded:Connect(function()
            showPlayerSpawnNotice(player, "has spawned")
        end)
        trackConnection(noticeSpawnConnections[player])
    end

    local function makeNoticeEmpty(message)
        local empty = new("Frame", {
            Name = "NoticeEmptyState", Size = UDim2.new(1, 0, 0, 62),
            BackgroundColor3 = T.Elem, BorderSizePixel = 0, Parent = noticeList,
        })
        corner(empty, 8)
        stroke(empty, T.Stroke, 1, 0)
        new("TextLabel", {
            Text = message, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = T.Sub, BackgroundTransparency = 1,
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
            TextXAlignment = Enum.TextXAlignment.Center, Parent = empty,
        })
    end

    local function refreshNoticePlayers()
        if not noticeList or not noticeList.Parent then return end
        for _, child in ipairs(noticeList:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        local query = string.lower(noticeSearch.Text or "")
        local others = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local searchText = string.lower(player.Name .. " " .. player.DisplayName)
                if query == "" or string.find(searchText, query, 1, true) then
                    table.insert(others, player)
                end
            end
        end
        table.sort(others, function(a, b)
            local ad, bd = string.lower(a.DisplayName), string.lower(b.DisplayName)
            return ad == bd and string.lower(a.Name) < string.lower(b.Name) or ad < bd
        end)
        if #others == 0 then
            makeNoticeEmpty(query == "" and "No other players in this server." or "No players match your search.")
            return
        end
        for index, target in ipairs(others) do
            local card = new("Frame", {
                Name = "NoticePlayerCard", Size = UDim2.new(1, 0, 0, 62),
                BackgroundColor3 = T.Elem, BorderSizePixel = 0, LayoutOrder = index, Parent = noticeList,
            })
            corner(card, 8)
            stroke(card, T.Stroke, 1, 0)
            local avatar = new("ImageLabel", {
                Name = "PlayerAvatar", Image = thumbnailCache[target.UserId] or "",
                BackgroundColor3 = T.BG2, BorderSizePixel = 0,
                Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(10, 10),
                ScaleType = Enum.ScaleType.Crop, Parent = card,
            })
            corner(avatar, 21)
            stroke(avatar, T.Stroke, 1, 0)
            if not thumbnailCache[target.UserId] then
                task.spawn(function()
                    local okThumb, imageUrl = pcall(function()
                        return Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    end)
                    if okThumb and type(imageUrl) == "string" then
                        thumbnailCache[target.UserId] = imageUrl
                        if avatar and avatar.Parent then avatar.Image = imageUrl end
                    end
                end)
            end
            new("TextLabel", {
                Name = "DisplayName", Text = target.DisplayName,
                Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = T.Text,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 12),
                Size = UDim2.new(1, -174, 0, 18), TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
            new("TextLabel", {
                Name = "Username", Text = "@" .. target.Name,
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.Sub,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 32),
                Size = UDim2.new(1, -174, 0, 15), TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
            local marked = isNoticeMarked(target.UserId)
            local markButton = new("TextButton", {
                Name = "NoticeToggle", Text = marked and "NOTICE ON" or "NOTICE OFF",
                Font = Enum.Font.GothamBold, TextSize = 9,
                TextColor3 = marked and T.BG or T.Text,
                BackgroundColor3 = marked and T.Acc or T.Hover,
                BorderSizePixel = 0, AutoButtonColor = false,
                Size = UDim2.fromOffset(82, 28), Position = UDim2.new(1, -92, 0.5, -14), Parent = card,
            })
            corner(markButton, 6)
            stroke(markButton, T.Stroke, 1, 0)
            markButton.MouseButton1Click:Connect(function()
                if not target.Parent then return end
                setNoticeMarked(target, not isNoticeMarked(target.UserId))
                refreshNoticePlayers()
            end)
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do watchNoticePlayer(player) end
    trackConnection(Players.PlayerAdded:Connect(function(player)
        watchNoticePlayer(player)
        if player.Character then showPlayerSpawnNotice(player, "has joined") end
        task.defer(refreshNoticePlayers)
    end))
    trackConnection(Players.PlayerRemoving:Connect(function(player)
        local connection = noticeSpawnConnections[player]
        if connection then pcall(function() connection:Disconnect() end) end
        noticeSpawnConnections[player] = nil
        thumbnailCache[player.UserId] = nil
        task.defer(refreshNoticePlayers)
    end))
    trackConnection(noticeSearch:GetPropertyChangedSignal("Text"):Connect(refreshNoticePlayers))
    noticeRefresh.MouseEnter:Connect(function()
        tween(noticeRefresh, TweenInfo.new(0.12), { BackgroundColor3 = T.Hover })
    end)
    noticeRefresh.MouseLeave:Connect(function()
        tween(noticeRefresh, TweenInfo.new(0.12), { BackgroundColor3 = T.Elem })
    end)
    noticeRefresh.MouseButton1Click:Connect(refreshNoticePlayers)
    refreshNoticePlayers()
end)()

createHeader(utilityPage, "ANTI AFK").LayoutOrder = 11
createToggle(utilityPage, "Anti AFK", Settings.AntiAFK, function(value)
    Settings.AntiAFK = value
    logEvent("Anti AFK " .. (value and "ON" or "OFF"), value and "success" or "normal")
end).instance.LayoutOrder = 12
createHeader(utilityPage, "APPEARANCE").LayoutOrder = 13
createToggle(utilityPage, "Pixel Fonts", Settings.PixelFonts, function(value)
    PixelFontManager.setEnabled(value)
    logEvent("Pixel Fonts " .. (value and "ON (Arcade)" or "OFF (restore original fonts)"), value and "success" or "normal")
end).instance.LayoutOrder = 14

createHeader(utilityPage, "GAME PERFORMANCE").LayoutOrder = 15
createToggle(utilityPage, "Client Performance Optimization", Settings.GamePerformanceOptimizer, function(value)
    Settings.GamePerformanceOptimizer = value
    local optimizer = ENV.BerkshaPerformanceOptimizer
    local ok, result = pcall(function()
        if not optimizer then return false end
        if value then
            return optimizer.Enable()
        end
        return optimizer.Disable()
    end)
    if not ok or result == false then
        Settings.GamePerformanceOptimizer = false
        if optimizer then pcall(optimizer.Disable) end
        logEvent("Game Performance Optimization failed · original settings restored", "warning")
    else
        logEvent("Client Performance Optimization " .. (value and "ON" or "OFF")
            .. " · gameplay systems unchanged", value and "success" or "normal")
    end
    if UIRefs.performanceStatus and optimizer then
        UIRefs.performanceStatus.Text = "Performance: " .. optimizer.GetStatus()
    end
end).instance.LayoutOrder = 16
UIRefs.performanceStatus = addText(utilityPage, "Performance: " .. (Settings.GamePerformanceOptimizer
    and (ENV.BerkshaPerformanceOptimizer and ENV.BerkshaPerformanceOptimizer.GetStatus() or "ON")
    or "OFF · original local graphics"), 9, T.Sub, 24, false)
UIRefs.performanceStatus.LayoutOrder = 17

if Settings.GamePerformanceOptimizer and ENV.BerkshaPerformanceOptimizer then
    task.defer(function()
        if alive and Settings.GamePerformanceOptimizer then
            pcall(ENV.BerkshaPerformanceOptimizer.Enable)
        end
    end)
end
end)()

--// Settings page: isolated builder scope.
;(function()
local settingsPage = createTab("Settings")
createHeader(settingsPage, "INTERFACE").LayoutOrder = 1
createButton(settingsPage, "Reset Window Position", function()
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    applyResponsiveScale()
    saveHubWindowState()
    logEvent("Window position reset")
end).LayoutOrder = 2
createButton(settingsPage, "Save Current Settings", function()
    local ok = pcall(saveSettingsSnapshot)
    if ok and ENV.BerkshaSettingsDiskSaved == true then
        logEvent("Settings saved to " .. SettingsRuntime.settingsFile, "success")
    else
        logEvent("Settings kept for this executor session; file writing is unavailable", "warning")
    end
end).LayoutOrder = 3
createButton(settingsPage, "Unload Berksha", function()
    if ENV.BerkshaUnload then ENV.BerkshaUnload() end
end).LayoutOrder = 4
end)()

--// Outfits page: isolated builder scope; do/end does not create a Luau register frame.
;(function()
local outfitsPage = createTab("Outfits")
createHeader(outfitsPage, "OUTFIT MANAGER").LayoutOrder = 1
createToggle(outfitsPage, "Auto-Save Other Players", Settings.StealOutfits, function(value)
    Settings.StealOutfits = value
    logEvent("Auto-Save " .. (value and "ON" or "OFF"), value and "success" or "normal")
end).instance.LayoutOrder = 2

-- Search + refresh toolbar
local outfitToolbar = new("Frame", {
    Name = "OutfitToolbar",
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    LayoutOrder = 3,
    Parent = outfitsPage,
})
local outfitSearch = new("TextBox", {
    Name = "OutfitSearch",
    Text = "",
    PlaceholderText = "Search players...",
    PlaceholderColor3 = T.Sub,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = T.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = T.Elem,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -202, 1, 0),
    Position = UDim2.fromOffset(0, 0),
    Parent = outfitToolbar,
})
corner(outfitSearch, 7)
stroke(outfitSearch, T.Stroke, 1, 0)
new("UIPadding", {
    PaddingLeft = UDim.new(0, 11),
    PaddingRight = UDim.new(0, 8),
    Parent = outfitSearch,
})
local outfitRefresh = new("TextButton", {
    Name = "RefreshOutfits",
    Text = "REFRESH",
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = T.Text,
    BackgroundColor3 = T.Elem,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Size = UDim2.fromOffset(86, 38),
    Position = UDim2.new(1, -86, 0, 0),
    Parent = outfitToolbar,
})
corner(outfitRefresh, 7)
stroke(outfitRefresh, T.Stroke, 1, 0)
local saveMyOutfitButton = new("TextButton", {
    Name = "SaveMyOutfitToHub", Text = "SAVE MY OUTFIT", Font = Enum.Font.GothamBold,
    TextSize = 8, TextColor3 = T.Text, BackgroundColor3 = T.Elem, BorderSizePixel = 0,
    AutoButtonColor = false, Size = UDim2.fromOffset(104, 38),
    Position = UDim2.new(1, -194, 0, 0), Parent = outfitToolbar,
})
corner(saveMyOutfitButton, 7)
stroke(saveMyOutfitButton, T.Stroke, 1, 0)
saveMyOutfitButton.MouseButton1Click:Connect(function()
    saveMyOutfitButton.Active = false
    saveMyOutfitButton.Text = "SAVING..."
    task.spawn(function()
        local ok = saveOutfitToHub(LocalPlayer)
        if saveMyOutfitButton and saveMyOutfitButton.Parent then
            saveMyOutfitButton.Text = ok and "SAVED" or "RETRY"
            saveMyOutfitButton.TextColor3 = ok and T.Green or T.Text
            saveMyOutfitButton.Active = true
        end
        if ok and rebuildHubOutfitList then rebuildHubOutfitList() end
    end)
end)
outfitRefresh.MouseEnter:Connect(function()
    tween(outfitRefresh, TweenInfo.new(0.12), { BackgroundColor3 = T.Hover })
end)
outfitRefresh.MouseLeave:Connect(function()
    tween(outfitRefresh, TweenInfo.new(0.12), { BackgroundColor3 = T.Elem })
end)

local stealListFrame = new("Frame", {
    Name = "StealList",
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    LayoutOrder = 4,
    Parent = outfitsPage,
})
local stealListLayout = new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 7),
    Parent = stealListFrame,
})
local outfitThumbnailCache = {}

createHeader(outfitsPage, "HUB OUTFIT LIBRARY · LOCAL SAVE").LayoutOrder = 5
local hubOutfitListFrame = new("Frame", {
    Name = "HubOutfitLibrary",
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    LayoutOrder = 6,
    Parent = outfitsPage,
})
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = hubOutfitListFrame })

local function rebuildHubOutfitListImpl()
    if not hubOutfitListFrame or not hubOutfitListFrame.Parent then return end
    for _, child in ipairs(hubOutfitListFrame:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    if #hubOutfitLibrary == 0 then
        local empty = new("TextLabel", {
            Name = "HubOutfitEmpty", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = T.Elem,
            BorderSizePixel = 0, Text = "No outfits saved in the Hub yet.", Font = Enum.Font.Gotham,
            TextSize = 10, TextColor3 = T.Sub, Parent = hubOutfitListFrame,
        })
        corner(empty, 7)
        return
    end
    for index, entry in ipairs(hubOutfitLibrary) do
        local targetIndex, targetEntry = index, entry
        local row = new("Frame", { Name = "HubOutfitRow", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = T.Elem, BorderSizePixel = 0, LayoutOrder = index, Parent = hubOutfitListFrame })
        corner(row, 7)
        stroke(row, T.Stroke, 1, 0)
        new("TextLabel", { Text = entry.name, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = T.Text, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -166, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
        local add = new("TextButton", { Text = "ADD GAME", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = T.Text, BackgroundColor3 = T.BG2, BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(66, 26), Position = UDim2.new(1, -146, 0.5, -13), Parent = row })
        corner(add, 5)
        add.MouseButton1Click:Connect(function()
            local ok, err = addHubOutfitToGame(targetEntry)
            logEvent(ok and ("Added to in-game outfits: " .. targetEntry.name) or ("Add outfit failed: " .. tostring(err)), ok and "success" or "warning")
        end)
        local remove = new("TextButton", { Text = "DELETE", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = T.Sub, BackgroundColor3 = T.BG2, BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(62, 26), Position = UDim2.new(1, -72, 0.5, -13), Parent = row })
        corner(remove, 5)
        remove.MouseButton1Click:Connect(function()
            table.remove(hubOutfitLibrary, targetIndex)
            saveHubOutfitLibrary()
            rebuildHubOutfitListImpl()
        end)
    end
end
rebuildHubOutfitList = rebuildHubOutfitListImpl

local function addOutfitEmptyState(message)
    local empty = new("Frame", {
        Name = "OutfitEmptyState",
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = T.Elem,
        BorderSizePixel = 0,
        Parent = stealListFrame,
    })
    corner(empty, 8)
    stroke(empty, T.Stroke, 1, 0)
    new("TextLabel", {
        Text = message,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.Sub,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = empty,
    })
end

rebuildStealList = function()
    if not stealListFrame or not stealListFrame.Parent then return end
    for _, child in ipairs(stealListFrame:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end

    local query = string.lower((outfitSearch and outfitSearch.Text) or "")
    local others = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local nameText = string.lower(player.Name .. " " .. player.DisplayName)
            if query == "" or string.find(nameText, query, 1, true) then
                table.insert(others, player)
            end
        end
    end
    table.sort(others, function(a, b)
        return string.lower(a.DisplayName) == string.lower(b.DisplayName)
            and string.lower(a.Name) < string.lower(b.Name)
            or string.lower(a.DisplayName) < string.lower(b.DisplayName)
    end)

    if #others == 0 then
        addOutfitEmptyState(query == "" and "No other players in this server." or "No players match your search.")
        return
    end

    for index, player in ipairs(others) do
        local target = player
        local done = stolenSession[target.UserId] == true
        local card = new("Frame", {
            Name = "OutfitPlayerCard",
            Size = UDim2.new(1, 0, 0, 62),
            BackgroundColor3 = T.Elem,
            BorderSizePixel = 0,
            LayoutOrder = index,
            Parent = stealListFrame,
        })
        corner(card, 8)
        stroke(card, T.Stroke, 1, 0)

        local avatar = new("ImageLabel", {
            Name = "PlayerAvatar",
            Image = outfitThumbnailCache[target.UserId] or "",
            BackgroundColor3 = T.BG2,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(42, 42),
            Position = UDim2.fromOffset(10, 10),
            ScaleType = Enum.ScaleType.Crop,
            Parent = card,
        })
        corner(avatar, 21)
        stroke(avatar, T.Stroke, 1, 0)
        if not outfitThumbnailCache[target.UserId] then
            task.spawn(function()
                local okThumb, imageUrl = pcall(function()
                    local content = Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    return content
                end)
                if okThumb and type(imageUrl) == "string" then
                    outfitThumbnailCache[target.UserId] = imageUrl
                    if avatar and avatar.Parent then avatar.Image = imageUrl end
                end
            end)
        end

        new("TextLabel", {
            Name = "DisplayName",
            Text = target.DisplayName,
            Font = Enum.Font.GothamSemibold,
            TextSize = 12,
            TextColor3 = T.Text,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(62, 12),
            Size = UDim2.new(1, -160, 0, 18),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })
        new("TextLabel", {
            Name = "Username",
            Text = "@" .. target.Name,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextColor3 = T.Sub,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(62, 32),
            Size = UDim2.new(1, -160, 0, 15),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })

        local saveBtn = new("TextButton", {
            Name = "SaveOutfitButton",
            Text = done and "SAVED" or "SAVE",
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = done and T.Green or T.Text,
            BackgroundColor3 = done and T.BG2 or T.Hover,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Size = UDim2.fromOffset(62, 28),
            Position = UDim2.new(1, -72, 0.5, -14),
            Parent = card,
        })
        corner(saveBtn, 6)
        stroke(saveBtn, T.Stroke, 1, 0)
        local hubSaveBtn = new("TextButton", {
            Name = "SaveOutfitToHubButton", Text = "HUB", Font = Enum.Font.GothamBold, TextSize = 9,
            TextColor3 = T.Acc, BackgroundColor3 = T.BG2, BorderSizePixel = 0, AutoButtonColor = false,
            Size = UDim2.fromOffset(58, 28), Position = UDim2.new(1, -136, 0.5, -14), Parent = card,
        })
        corner(hubSaveBtn, 6)
        stroke(hubSaveBtn, T.Stroke, 1, 0)
        hubSaveBtn.MouseButton1Click:Connect(function()
            if not target.Parent then return end
            hubSaveBtn.Active = false
            hubSaveBtn.Text = "..."
            task.spawn(function()
                local okHub = saveOutfitToHub(target)
                if hubSaveBtn and hubSaveBtn.Parent then
                    hubSaveBtn.Text = okHub and "SAVED" or "RETRY"
                    hubSaveBtn.TextColor3 = okHub and T.Green or T.Text
                    hubSaveBtn.Active = true
                end
                if okHub and rebuildHubOutfitList then rebuildHubOutfitList() end
            end)
        end)
        if not done then
            saveBtn.MouseEnter:Connect(function()
                tween(saveBtn, TweenInfo.new(0.12), { BackgroundColor3 = T.Acc, TextColor3 = T.BG })
            end)
            saveBtn.MouseLeave:Connect(function()
                tween(saveBtn, TweenInfo.new(0.12), { BackgroundColor3 = T.Hover, TextColor3 = T.Text })
            end)
            saveBtn.MouseButton1Click:Connect(function()
                if not target.Parent then return end
                saveBtn.Active = false
                saveBtn.Text = "SAVING"
                saveBtn.TextColor3 = T.Sub
                task.spawn(function()
                    local okSave = stealOutfit(target)
                    if saveBtn and saveBtn.Parent then
                        if okSave or stolenSession[target.UserId] == true then
                            saveBtn.Text = "SAVED"
                            saveBtn.TextColor3 = T.Green
                            saveBtn.BackgroundColor3 = T.BG2
                        else
                            saveBtn.Text = "RETRY"
                            saveBtn.TextColor3 = T.Text
                            saveBtn.Active = true
                        end
                    end
                    if alive then task.delay(0.35, rebuildStealList) end
                end)
            end)
        end
    end
end

outfitRefresh.MouseButton1Click:Connect(function()
    rebuildStealList()
    logEvent("Outfit player list refreshed")
end)
trackConnection(outfitSearch:GetPropertyChangedSignal("Text"):Connect(function()
    rebuildStealList()
end))
rebuildStealList()
if rebuildHubOutfitList then rebuildHubOutfitList() end

-- Auto-refresh the outfit list when players join or leave.
local lastOutfitHash = ""
local function outfitPlayerHash()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(names, player.Name)
        end
    end
    table.sort(names)
    return table.concat(names, "|")
end
lastOutfitHash = outfitPlayerHash()
BerkshaOutfitRefresh = function()
    local h = outfitPlayerHash()
    if h ~= lastOutfitHash then
        lastOutfitHash = h
        rebuildStealList()
    end
end
BerkshaAutoStealTick = autoStealTick
trackConnection(Players.PlayerAdded:Connect(function()
    task.delay(2, function()
        if alive then
            lastOutfitHash = ""
            rebuildStealList()
        end
    end)
end))
trackConnection(Players.PlayerRemoving:Connect(function(player)
    outfitThumbnailCache[player.UserId] = nil
    task.defer(function()
        if alive then
            lastOutfitHash = ""
            rebuildStealList()
        end
    end)
end))

end)() -- Outfit page isolated function scope

-- Isolate the final window/UI builder before the enclosing UI block closes.
;(function()
if savedHubWindowState and type(savedHubWindowState) == "table" then
    local xs, xo = tonumber(savedHubWindowState.xScale), tonumber(savedHubWindowState.xOffset)
    local ys, yo = tonumber(savedHubWindowState.yScale), tonumber(savedHubWindowState.yOffset)
    if xs and xo and ys and yo then
        mainFrame.Position = UDim2.new(math.clamp(xs, -1, 2), math.clamp(xo, -2000, 2000), math.clamp(ys, -1, 2), math.clamp(yo, -2000, 2000))
    else
        mainFrame.Position = UDim2.new(0.5, 0, 0.5, 20)
    end
    minimised = savedHubWindowState.minimised == true
    mainFrame.Size = UDim2.fromOffset(600, minimised and 46 or 430)
    if minimiseButton then minimiseButton.Text = minimised and "+" or "-" end
else
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 20)
end
applyResponsiveScale()
local responsiveTarget = mainScale.Scale
mainScale.Scale = math.max(0.3, responsiveTarget - 0.1)
local openTween = tween(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
    Position = mainFrame.Position,
})
tween(mainScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = responsiveTarget })

do
    local dragging, dragStart, startPosition = false, nil, nil
    dragRegion.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = mainFrame.Position
            if openTween then openTween:Cancel() end
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    saveHubWindowState()
                end
            end)
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local scaleNow = mainScale.Scale
            if typeof(scaleNow) ~= "number" or scaleNow <= 0 then scaleNow = 1 end
            local delta = (input.Position - dragStart) / scaleNow
            mainFrame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end))
end

minimiseButton.MouseButton1Click:Connect(function()
    closeOtherDropdowns(nil)
    minimised = not minimised
    local targetHeight = minimised and 46 or 430
    tween(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(600, targetHeight),
    })
    minimiseButton.Text = minimised and "+" or "-"
    saveHubWindowState()
end)

closeButton.MouseButton1Click:Connect(function()
    if ENV.BerkshaUnload then
        ENV.BerkshaUnload()
    else
        uiVisible = false
        mainFrame.Visible = false
    end
end)

do
    local lastHotkeyToggleAt = 0
    local function setHubVisible(value)
        uiVisible = value == true
        if not uiVisible then closeOtherDropdowns(nil) end
        if screenGui then screenGui.Enabled = uiVisible end
    end

    local touchOnly = false
    pcall(function()
        touchOnly = UserInputService.TouchEnabled == true and UserInputService.KeyboardEnabled ~= true
    end)
    if touchOnly then
        local pill = new("TextButton", {
            Name = "BerkshaMobileToggle",
            Text = "BERKSHA",
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextColor3 = T.Text,
            BackgroundColor3 = T.Elem,
            BackgroundTransparency = 0.15,
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(1, 1),
            Size = UDim2.fromOffset(110, 34),
            Position = UDim2.new(1, -14, 1, -70),
            Parent = screenGui,
            ZIndex = 9,
        })
        corner(pill, 17)
        stroke(pill, T.Stroke, 1, 0)
        pill.MouseButton1Click:Connect(function()
            setHubVisible(not uiVisible)
        end)
    end

    -- ALT (LeftAlt or RightAlt) and RightShift toggle the full Hub ScreenGui.
    -- This keeps ESP/damage overlays running while hiding only the Hub UI.
    trackConnection(UserInputService.InputBegan:Connect(function(input)
        local key = input.KeyCode
        if key == Enum.KeyCode.LeftAlt or key == Enum.KeyCode.RightAlt
            or key == Enum.KeyCode.RightShift then
            if (os.clock() - lastHotkeyToggleAt) < 0.25 then return end
            local focused = false
            pcall(function() focused = UserInputService:GetFocusedTextBox() ~= nil end)
            if focused then return end
            lastHotkeyToggleAt = os.clock()
            setHubVisible(not uiVisible)
        end
    end))
end

local function makePageCollapsible(page)
    local headers = {}
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") and child.Name == "BerkshaSectionHeader"
            and typeof(child.LayoutOrder) == "number" then
            table.insert(headers, child)
        end
    end
    if #headers == 0 then return end
    table.sort(headers, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
    for index, header in ipairs(headers) do
        local lower = header.LayoutOrder
        local upper = (headers[index + 1] and headers[index + 1].LayoutOrder) or math.huge
        local group = {}
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("GuiObject") and child ~= header
                and child.Name ~= "BerkshaSectionHeader"
                and typeof(child.LayoutOrder) == "number"
                and child.LayoutOrder > lower and child.LayoutOrder < upper then
                table.insert(group, child)
            end
        end
        if #group > 0 then
            local indicator = new("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -30, 0, 0),
                Size = UDim2.new(0, 26, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = "[-]",
                TextColor3 = T.Sub,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = header,
            })
            local open = true
            local saved = {}
            local toggleButton = new("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Text = "",
                AutoButtonColor = false,
                Parent = header,
            })
            toggleButton.MouseEnter:Connect(function()
                indicator.TextColor3 = T.Text
            end)
            toggleButton.MouseLeave:Connect(function()
                indicator.TextColor3 = T.Sub
            end)
            toggleButton.MouseButton1Click:Connect(function()
                open = not open
                indicator.Text = open and "[-]" or "[+]"
                if open then
                    for _, child in ipairs(group) do
                        if saved[child] ~= nil then
                            child.Visible = saved[child]
                        end
                    end
                    table.clear(saved)
                else
                    table.clear(saved)
                    for _, child in ipairs(group) do
                        saved[child] = child.Visible
                        child.Visible = false
                    end
                end
            end)
        end
    end
end

--// Movement page: persistent toggles and speed controls.
;(function()
    local movementPage = createTab("Movement")
    createHeader(movementPage, "CHARACTER MOVEMENT").LayoutOrder = 1
    createToggle(movementPage, "Noclip", Settings.Noclip, function(value)
        ENV.BerkshaMovementController.setNoclip(value)
        ENV.BerkshaMovementController.saveSettings()
        logEvent("Noclip " .. (value and "ON" or "OFF"), value and "success" or "normal")
    end).instance.LayoutOrder = 2
    createToggle(movementPage, "Fly", Settings.Fly, function(value)
        ENV.BerkshaMovementController.setFly(value)
        ENV.BerkshaMovementController.saveSettings()
        logEvent("Fly " .. (value and "ON · WASD / Space / Ctrl" or "OFF"), value and "success" or "normal")
    end).instance.LayoutOrder = 3
    createSlider(movementPage, "Fly Speed", 10, 150, Settings.FlySpeed, function(value)
        ENV.BerkshaMovementController.setFlySpeed(value)
        ENV.BerkshaMovementController.saveSettings()
    end, function(value) return tostring(math.floor(value + 0.5)) end).instance.LayoutOrder = 4
    createToggle(movementPage, "Walkspeed", Settings.WalkSpeedEnabled, function(value)
        ENV.BerkshaMovementController.setWalkSpeedEnabled(value)
        ENV.BerkshaMovementController.saveSettings()
        logEvent("Walkspeed " .. (value and ("ON · " .. tostring(Settings.WalkSpeed)) or "OFF"), value and "success" or "normal")
    end).instance.LayoutOrder = 5
    createSlider(movementPage, "Walkspeed Value", 16, 150, Settings.WalkSpeed, function(value)
        ENV.BerkshaMovementController.setWalkSpeed(value)
        ENV.BerkshaMovementController.saveSettings()
    end, function(value) return tostring(math.floor(value + 0.5)) end).instance.LayoutOrder = 6

    createHeader(movementPage, "TELEPORT · PLAYER TARGETS").LayoutOrder = 7
    addText(movementPage, "Teleport to a player or mark them for automatic follow-up after they respawn.", 10, T.Sub, 30, false).LayoutOrder = 7.5
    local teleportToolbar = new("Frame", {
        Name = "TeleportPlayerToolbar", Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1, LayoutOrder = 8, Parent = movementPage,
    })
    local teleportSearch = new("TextBox", {
        Name = "TeleportPlayerSearch", Text = "", PlaceholderText = "Search players...",
        PlaceholderColor3 = T.Sub, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = T.Elem, BorderSizePixel = 0,
        Size = UDim2.new(1, -96, 1, 0), Position = UDim2.fromOffset(0, 0), Parent = teleportToolbar,
    })
    corner(teleportSearch, 7)
    stroke(teleportSearch, T.Stroke, 1, 0)
    new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 8), Parent = teleportSearch })
    local teleportRefreshButton = new("TextButton", {
        Name = "RefreshTeleportPlayers", Text = "REFRESH", Font = Enum.Font.GothamBold,
        TextSize = 9, TextColor3 = T.Text, BackgroundColor3 = T.Elem,
        BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(86, 38),
        Position = UDim2.new(1, -86, 0, 0), Parent = teleportToolbar,
    })
    corner(teleportRefreshButton, 7)
    stroke(teleportRefreshButton, T.Stroke, 1, 0)

    local teleportList = new("Frame", {
        Name = "TeleportPlayerList", Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 9, Parent = movementPage,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7), Parent = teleportList })
    local teleportThumbnailCache = {}
    local teleportBusy = false
    local teleportSpawnConnections = {}

    local function isTeleportTargeted(userId)
        for _, id in ipairs(Settings.TeleportTargetedPlayers or {}) do
            if tonumber(id) == tonumber(userId) then return true end
        end
        return false
    end
    local function setTeleportTargeted(player, marked)
        local kept = {}
        for _, id in ipairs(Settings.TeleportTargetedPlayers or {}) do
            if tonumber(id) ~= player.UserId then table.insert(kept, tostring(id)) end
        end
        if marked then table.insert(kept, tostring(player.UserId)) end
        Settings.TeleportTargetedPlayers = kept
        if SettingsRuntime and SettingsRuntime.scheduleSave then SettingsRuntime.scheduleSave() end
    end
    local function teleportToPlayer(target)
        if not target or target == LocalPlayer or not target.Parent then return false end
        local character = LocalPlayer.Character
        local targetCharacter = target.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not targetRoot or not humanoid or humanoid.Health <= 0 then return false end
        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
        return true
    end
    local function teleportToTargetOnSpawn(target)
        task.spawn(function()
            local deadline = os.clock() + 10
            while alive and target and target.Parent and isTeleportTargeted(target.UserId) and os.clock() < deadline do
                if teleportToPlayer(target) then
                    logEvent("Spawn target reached · " .. target.Name, "success")
                    return
                end
                task.wait(0.1)
            end
            if alive and target and target.Parent and isTeleportTargeted(target.UserId) then
                logEvent("Could not reach spawn target · " .. target.Name, "warning")
            end
        end)
    end
    local function watchTeleportTarget(player)
        if player == LocalPlayer or teleportSpawnConnections[player] then return end
        teleportSpawnConnections[player] = player.CharacterAdded:Connect(function()
            if isTeleportTargeted(player.UserId) then teleportToTargetOnSpawn(player) end
        end)
        trackConnection(teleportSpawnConnections[player])
    end
    local function makeTeleportEmpty(message)
        local empty = new("Frame", {
            Name = "TeleportEmptyState", Size = UDim2.new(1, 0, 0, 62),
            BackgroundColor3 = T.Elem, BorderSizePixel = 0, Parent = teleportList,
        })
        corner(empty, 8)
        stroke(empty, T.Stroke, 1, 0)
        new("TextLabel", {
            Text = message, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = T.Sub, BackgroundTransparency = 1,
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
            TextXAlignment = Enum.TextXAlignment.Center, Parent = empty,
        })
    end

    local function refreshTeleportPlayers()
        if not teleportList or not teleportList.Parent then return end
        for _, child in ipairs(teleportList:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        local query = string.lower(teleportSearch.Text or "")
        local others = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local searchText = string.lower(player.Name .. " " .. player.DisplayName)
                if query == "" or string.find(searchText, query, 1, true) then
                    table.insert(others, player)
                end
            end
        end
        table.sort(others, function(a, b)
            local ad, bd = string.lower(a.DisplayName), string.lower(b.DisplayName)
            return ad == bd and string.lower(a.Name) < string.lower(b.Name) or ad < bd
        end)
        if #others == 0 then
            makeTeleportEmpty(query == "" and "No other players in this server." or "No players match your search.")
            return
        end
        for index, target in ipairs(others) do
            local card = new("Frame", {
                Name = "TeleportPlayerCard", Size = UDim2.new(1, 0, 0, 62),
                BackgroundColor3 = T.Elem, BorderSizePixel = 0, LayoutOrder = index, Parent = teleportList,
            })
            corner(card, 8)
            stroke(card, T.Stroke, 1, 0)
            local avatar = new("ImageLabel", {
                Name = "PlayerAvatar", Image = teleportThumbnailCache[target.UserId] or "",
                BackgroundColor3 = T.BG2, BorderSizePixel = 0,
                Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(10, 10),
                ScaleType = Enum.ScaleType.Crop, Parent = card,
            })
            corner(avatar, 21)
            stroke(avatar, T.Stroke, 1, 0)
            if not teleportThumbnailCache[target.UserId] then
                task.spawn(function()
                    local okThumb, imageUrl = pcall(function()
                        return Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    end)
                    if okThumb and type(imageUrl) == "string" then
                        teleportThumbnailCache[target.UserId] = imageUrl
                        if avatar and avatar.Parent then avatar.Image = imageUrl end
                    end
                end)
            end
            new("TextLabel", {
                Name = "DisplayName", Text = target.DisplayName,
                Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = T.Text,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 12),
                Size = UDim2.new(1, -246, 0, 18), TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
            new("TextLabel", {
                Name = "Username", Text = "@" .. target.Name,
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.Sub,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 32),
                Size = UDim2.new(1, -246, 0, 15), TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
            })
            local goButton = new("TextButton", {
                Name = "TeleportToPlayer", Text = "GO", Font = Enum.Font.GothamBold,
                TextSize = 9, TextColor3 = T.Text, BackgroundColor3 = T.Hover,
                BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(66, 28),
                Position = UDim2.new(1, -166, 0.5, -14), Parent = card,
            })
            corner(goButton, 6)
            stroke(goButton, T.Stroke, 1, 0)
            goButton.MouseEnter:Connect(function()
                tween(goButton, TweenInfo.new(0.12), { BackgroundColor3 = T.Acc, TextColor3 = T.BG })
            end)
            goButton.MouseLeave:Connect(function()
                tween(goButton, TweenInfo.new(0.12), { BackgroundColor3 = T.Hover, TextColor3 = T.Text })
            end)
            goButton.MouseButton1Click:Connect(function()
                if teleportToPlayer(target) then
                    logEvent("Teleported to " .. target.Name, "success")
                else
                    logEvent("Could not teleport to " .. target.Name .. " · character unavailable", "warning")
                end
            end)
            local targeted = isTeleportTargeted(target.UserId)
            local targetButton = new("TextButton", {
                Name = "TeleportSpawnTarget", Text = targeted and "TARGET ON" or "TARGET OFF",
                Font = Enum.Font.GothamBold, TextSize = 8,
                TextColor3 = targeted and T.BG or T.Text,
                BackgroundColor3 = targeted and T.Acc or T.Hover,
                BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(78, 28),
                Position = UDim2.new(1, -90, 0.5, -14), Parent = card,
            })
            corner(targetButton, 6)
            stroke(targetButton, T.Stroke, 1, 0)
            targetButton.MouseButton1Click:Connect(function()
                if not target.Parent then return end
                local nextValue = not isTeleportTargeted(target.UserId)
                setTeleportTargeted(target, nextValue)
                logEvent(target.Name .. (nextValue and " added as spawn target" or " removed from spawn targets"), nextValue and "success" or "normal")
                refreshTeleportPlayers()
            end)
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do watchTeleportTarget(player) end
    trackConnection(Players.PlayerAdded:Connect(function(player)
        watchTeleportTarget(player)
        task.defer(function() if alive then refreshTeleportPlayers() end end)
    end))
    trackConnection(Players.PlayerRemoving:Connect(function(player)
        local connection = teleportSpawnConnections[player]
        if connection then pcall(function() connection:Disconnect() end) end
        teleportSpawnConnections[player] = nil
        teleportThumbnailCache[player.UserId] = nil
        task.defer(function() if alive then refreshTeleportPlayers() end end)
    end))
    trackConnection(teleportSearch:GetPropertyChangedSignal("Text"):Connect(refreshTeleportPlayers))
    teleportRefreshButton.MouseEnter:Connect(function()
        tween(teleportRefreshButton, TweenInfo.new(0.12), { BackgroundColor3 = T.Hover })
    end)
    teleportRefreshButton.MouseLeave:Connect(function()
        tween(teleportRefreshButton, TweenInfo.new(0.12), { BackgroundColor3 = T.Elem })
    end)
    teleportRefreshButton.MouseButton1Click:Connect(refreshTeleportPlayers)
    refreshTeleportPlayers()


    createHeader(movementPage, "TOUCH INTERACTION").LayoutOrder = 11
    local flingTouchToggle
    flingTouchToggle = createToggle(movementPage, "Fling Touch", false, function(value)
        local controller = ENV.BerkshaMovementController
        local ok = controller and controller.setFlingTouch(value)
        if not ok then
            task.defer(function()
                if flingTouchToggle then flingTouchToggle.set(false) end
            end)
            logEvent("Fling Touch could not start; character root or movement controller unavailable", "warning")
        else
            logEvent("Fling Touch " .. (value and "ON" or "OFF"), value and "success" or "normal")
        end
        if controller then controller.saveSettings() end
    end)
    flingTouchToggle.instance.LayoutOrder = 12
end)()

makePageCollapsible(overview)
makePageCollapsible(pvpPage)
makePageCollapsible(pages.Movement)
makePageCollapsible(espPage)
makePageCollapsible(pages.Utility)
makePageCollapsible(pages.Settings)
makePageCollapsible(pages.Outfits)

selectTab("Overview")
end)() -- Final UI/window builder isolated function scope
end -- Original enclosing UI block

--// Presence / Input ---------------------------------------------------
trackConnection(UserInputService.WindowFocused:Connect(function()
    windowFocused = true
    if Settings.AutoHalf then
        logEvent("Window focused: Auto Half resumed", "success")
    end
end))
trackConnection(UserInputService.WindowFocusReleased:Connect(function()
    windowFocused = false
    if Settings.FocusRequired == true and Settings.AutoHalf then
        logEvent("Window unfocused: Auto Half paused", "warning")
    end
end))
trackConnection(UserInputService.InputBegan:Connect(function(input)
    local key = input.KeyCode
    if key == Enum.KeyCode.Q then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        and (os.clock() - Half.synthAt) < 0.3 then
        return
    end
    lastUserInputAt = os.clock()
    afkNotified = false
end))
trackConnection(UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        lastUserInputAt = os.clock()
        afkNotified = false
    end
end))
trackConnection(UserInputService.InputBegan:Connect(function(input, processed)
    -- processed = Klick ging an eine GUI (unser Hub / Spiel-Menues): startet
    -- keinen Swing-Zyklus, sonst gibt es Phantom-Zyklen (win=-), weil das
    -- Spiel GUI-Klicks korrekterweise ignoriert.
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        if (os.clock() - Half.synthAt) > 0.3 then
            Half.clickAt = os.clock()
        end
    end
end))


--// Overview / Loop -----------------------------------------------------
local updateAccumulator, espAccumulator, overlayAccumulator = 0, 0, 0
local PerformanceRuntime = { fpsAccumulator = 0, fpsFrames = 0, currentFps = 0 }

local function countPlayers()
    local n = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and getRoot(player.Character) then
            n += 1
        end
    end
    return n
end

local function updateProfileCard()
    if not UIRefs.profileName then return end
    local displayName = "Player"
    pcall(function() displayName = LocalPlayer.DisplayName end)
    displayName = tostring(displayName)
    UIRefs.profileName.Text = displayName
    UIRefs.profileUser.Text = "@" .. LocalPlayer.Name
    if UIRefs.profileAvatarFallback then
        UIRefs.profileAvatarFallback.Text = string.upper(string.sub(displayName, 1, 1))
    end
    local character = getCharacter()
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local hp = humanoid and math.floor(humanoid.Health) or 0
    local maxHP = humanoid and math.floor(humanoid.MaxHealth) or 0
    if typeof(maxHP) == "number" and maxHP > 0 then
        local frac = math.clamp(hp / maxHP, 0, 1)
        UIRefs.profileHpFill.Size = UDim2.new(frac, 0, 1, 0)
        UIRefs.profileHpLabel.Text = string.format("HP %d / %d", hp, maxHP)
    else
        UIRefs.profileHpFill.Size = UDim2.new(0, 0, 1, 0)
        UIRefs.profileHpLabel.Text = "HP --"
    end
end

local function updateOverview()
    updateProfileCard()
    if UIRefs.playerCountLabel then UIRefs.playerCountLabel.Text = tostring(countPlayers()) end
    if UIRefs.halfCountLabel then UIRefs.halfCountLabel.Text = tostring(Half.stats.halfs) end
    local ping = "--"
    pcall(function()
        ping = tostring(math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)) .. " ms"
    end)
    if UIRefs.pingLabel then UIRefs.pingLabel.Text = ping end
    if UIRefs.performanceStatus then
        local optimizer = ENV.BerkshaPerformanceOptimizer
        local optimizerText = optimizer and optimizer.GetStatus() or "OFF"
        UIRefs.performanceStatus.Text = string.format("Performance: %s · %d FPS", optimizerText, PerformanceRuntime.currentFps)
    end
end

trackConnection(RunService.Heartbeat:Connect(function(deltaTime)
    if not alive then return end
    stepAutoHalf()
    stepAutoSwingblock(os.clock())
    stepPermaBlock(os.clock())
    stepAutoPush(os.clock())
    stepAutoSlap(os.clock())
    PerfectBlock.step(os.clock())
    if ENV.BerkshaMovementController then
        pcall(ENV.BerkshaMovementController.step, os.clock())
    end
    Reach.step(os.clock())
    if ENV.BerkshaHitboxExpander then
        pcall(ENV.BerkshaHitboxExpander.step)
    end
    Saber.step()
    updateAccumulator = updateAccumulator + deltaTime
    espAccumulator = espAccumulator + deltaTime
    overlayAccumulator = overlayAccumulator + deltaTime
    PerformanceRuntime.fpsAccumulator += deltaTime
    PerformanceRuntime.fpsFrames += 1
    if PerformanceRuntime.fpsAccumulator >= 1 then
        PerformanceRuntime.currentFps = math.floor((PerformanceRuntime.fpsFrames / math.max(PerformanceRuntime.fpsAccumulator, 0.001)) + 0.5)
        PerformanceRuntime.fpsAccumulator = 0
        PerformanceRuntime.fpsFrames = 0
    end
    if updateAccumulator >= 1 then
        updateAccumulator = 0
        updateOverview()
        -- autoStealTick/outfitRefresh leben im UI-Block: als globale
        -- weitergereicht (direkter Zugriff waere hier nil -> Fehler).
        if type(BerkshaAutoStealTick) == "function" then
            pcall(BerkshaAutoStealTick)
        end
        if type(BerkshaOutfitRefresh) == "function" then
            pcall(BerkshaOutfitRefresh)
        end
    end
    if Settings.PlayerESP then
        if espAccumulator >= 0.18 then
            espAccumulator = 0
            updateESP()
        end
    elseif Settings.DamageNumbers or Dmg.listenerOn or next(Dmg.watches) ~= nil or next(espRecords) ~= nil then
        -- Damage-number cleanup/maintenance needs a periodic pass, not an
        -- unconditional 5.5Hz entity scan while ESP itself is disabled.
        if espAccumulator >= 0.45 then
            espAccumulator = 0
            updateESP()
        end
    else
        espAccumulator = 0
    end

    if Settings.PlayerESP and next(espRecords) ~= nil then
        local overlayInterval = Settings.ESPBoxes and 0.055 or 0.50
        if overlayAccumulator >= overlayInterval then
            overlayAccumulator = 0
            updateESPOverlays()
        end
    else
        overlayAccumulator = 0
    end
end))

trackConnection(LocalPlayer.Idled:Connect(function()
    if not alive or Settings.AntiAFK ~= true then return end
    pcall(function()
        local virtualUser = game:GetService("VirtualUser")
        virtualUser:CaptureController()
        virtualUser:ClickButton2(Vector2.new())
    end)
end))

trackConnection(LocalPlayer.CharacterAdded:Connect(function()
    pcall(PerfectBlock.shutdown)
    permaBlock.active = false
    permaBlock.prevAtk = false
    permaBlock.falseSince = nil
    permaBlock.lastClick = nil
    task.wait(1)
    updateOverview()
    -- Character state updated; no ready/status message.
end))

trackConnection(Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        slapState.removeCandidate(player.Character)
        slapState.blockStates[player.Character] = nil
    end
    if ENV.BerkshaHitboxExpander then
        pcall(ENV.BerkshaHitboxExpander.restorePlayer, player)
    end
    if player.Character then
        destroyEsp(player.Character)
    end
end))

--// Startup / Unload ------------------------------------------------------
local function unload()
    if not alive then return end
    closeOtherDropdowns(nil)
    pcall(PixelFontManager.setEnabled, false)
    pcall(function()
        local optimizer = ENV.BerkshaPerformanceOptimizer
        if optimizer then optimizer.Disable() end
        ENV.BerkshaPerformanceOptimizer = nil
    end)
    pcall(function()
        if slapState.localSlapTrack then
            slapState.localSlapTrack:Stop(0.05)
            slapState.localSlapTrack:Destroy()
            slapState.localSlapTrack = nil
            slapState.localSlapCharacter = nil
        end
    end)
    if ENV.BerkshaHitboxExpander then
        pcall(ENV.BerkshaHitboxExpander.restoreAll)
        ENV.BerkshaHitboxExpander = nil
    end
    pcall(saveSettingsSnapshot)
    pcall(saveHubWindowState)
    alive = false
    if ENV.BerkshaMovementController then
        pcall(ENV.BerkshaMovementController.shutdown)
        ENV.BerkshaMovementController = nil
    end
    ENV.BerkshaIsMatchActive = nil
    ENV.BerkshaSwingDiagnostics = nil
    pcall(Dmg.shutdown)
    pcall(PerfectBlock.shutdown)
    ENV.BerkshaDisarmLog = nil
    pcall(releaseAutoSwingblock)
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)
    local oldEspModels = {}
    for model in pairs(espRecords) do table.insert(oldEspModels, model) end
    for _, model in ipairs(oldEspModels) do destroyEsp(model) end
    table.clear(espRecords)
    pcall(function()
        if espGui then espGui:Destroy() end
        if screenGui then screenGui:Destroy() end
    end)
    if ENV.BerkshaUnload == unload then
        ENV.BerkshaUnload = nil
    end
    pcall(fireUnblockRemote)
    permaBlock.active = false
    BerkshaAutoStealTick = nil
    BerkshaOutfitRefresh = nil
    ENV.BerkshaResetHitboxColorUI = nil
end

ENV.BerkshaUnload = unload
saveSettingsSnapshot()

local placeInfo = "?"
pcall(function() placeInfo = tostring(game.PlaceId) end)
logEvent("Saber Showdown Berksha v4.4.43 loaded (Place " .. placeInfo .. ")", "success")
-- Warm native modules in the background so the first combat event does not pay
-- the ModuleScript replication/require cost during an active swing.
SaberCache.preload({ "ClientState", "ServerState", "Block", "ManualBlock", "Feint", "Swing", "PrimaryAction" },
    "startup warm cache")
-- No descriptive startup message.
updateOverview()
updateESP()
updateESPOverlays()
selectPage("Overview")

-- Emotes script is launched manually from Utility; no automatic startup execution.
