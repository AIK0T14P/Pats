local Players           = game:GetService("Players")
local Workspace         = game:GetService("Workspace")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService= game:GetService("MarketplaceService")
local HttpService       = game:GetService("HttpService")
local GuiService        = game:GetService("GuiService")

local player    = Players.LocalPlayer
local camera    = Workspace.CurrentCamera
local PlayerGui = player:WaitForChild("PlayerGui")

-- ═══════════════════════════════════════════════════════════════════
--  KIMIKO HUB ULTRA - Sistema de Biblioteca + Auto Farm + ESP
--  Rebuild completo con mejoras exageradas de UX/UI
-- ═══════════════════════════════════════════════════════════════════

-- ── CARGA DE DATOS ──────────────────────────────────────────────
local Loader = require(ReplicatedStorage.Packages.Loader)
local BooksData = require(Loader.Shared.Data.Books)

local Library      = Workspace:WaitForChild("Library")
local BooksFolder  = Library:WaitForChild("Books")
local GenresFolder = Library:WaitForChild("Genres", 5)

-- ── LOGO Y NOMBRE DEL JUEGO ─────────────────────────────────────
local LOGO_IMAGE = "rbxthumb://type=Asset&w=150&h=150&id=92089256148621"
local GAME_NAME = "Roblox"
task.spawn(function()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and info and info.Name then GAME_NAME = info.Name end
end)

-- ── CONFIGURACIÓN DE MINIATURAS 3D ──────────────────────────────
local SUPERSAMPLE = 3
local ZOOM_FACTOR = 0.60
local ROTAR_X, ROTAR_Y, ROTAR_Z = 0, -90, 0
local rotacionFinal = CFrame.Angles(math.rad(ROTAR_X), math.rad(ROTAR_Y), math.rad(ROTAR_Z))

local _gA = Lighting.Ambient
local _gO = Lighting.OutdoorAmbient
local VP_AMBIENT = _gA:Lerp(_gO, 0.5):Lerp(Color3.fromRGB(255, 255, 255), 0.55)
local VP_LIGHTCOLOR = Lighting.ColorShift_Top
if VP_LIGHTCOLOR == Color3.new(0, 0, 0) then VP_LIGHTCOLOR = Color3.fromRGB(255, 255, 255) end
local _sun = Lighting:GetSunDirection()
local VP_LIGHTDIR = -_sun
if _sun.Y <= 0 then VP_LIGHTDIR = Vector3.new(-0.4, -0.8, -0.6) end

-- ── PALETA VISUAL ULTRA (Glassmorphism + Neon) ──────────────────
local C_BLACK         = Color3.fromRGB(8, 8, 14)
local C_BLACK_DEEP    = Color3.fromRGB(4, 4, 8)
local C_PURPLE        = Color3.fromRGB(157, 78, 221)
local C_PURPLE_BRIGHT = Color3.fromRGB(191, 121, 255)
local C_PURPLE_DIM    = Color3.fromRGB(90, 45, 150)
local C_PURPLE_GLOW   = Color3.fromRGB(120, 60, 200)
local C_TITLE_BAR     = Color3.fromRGB(14, 10, 22)
local C_CARD_HOVER    = Color3.fromRGB(28, 18, 48)
local C_CARD_ACTIVE   = Color3.fromRGB(35, 22, 62)
local C_TEXT          = Color3.fromRGB(240, 238, 255)
local C_SUBTEXT       = Color3.fromRGB(165, 155, 200)
local C_GRAY          = Color3.fromRGB(55, 52, 68)
local C_GRAY_LIGHT    = Color3.fromRGB(80, 76, 95)
local C_RED           = Color3.fromRGB(220, 60, 75)
local C_RED_DIM       = Color3.fromRGB(170, 45, 55)
local C_GREEN         = Color3.fromRGB(65, 200, 110)
local C_GREEN_DIM     = Color3.fromRGB(35, 130, 70)
local C_BLUE          = Color3.fromRGB(80, 150, 255)
local C_YELLOW        = Color3.fromRGB(255, 200, 80)

local SELECT_FILL          = Color3.fromRGB(255, 0, 255)
local SELECT_OUTLINE       = Color3.fromRGB(0, 255, 120)
local TRACER_COLOR         = Color3.fromRGB(0, 255, 120)
local COLOR_SERIES_IDLE    = Color3.fromRGB(12, 10, 20)
local COLOR_SERIES_SELECT  = Color3.fromRGB(50, 28, 80)
local COLOR_COMPLETED      = Color3.fromRGB(22, 75, 42)
local COLOR_COMPLETED_GLOW = Color3.fromRGB(40, 130, 65)

-- ── TWEEN INFO LIBRARY ──────────────────────────────────────────
local TWEEN_FAST   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_POP    = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local TWEEN_BOUNCE = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_SLIDE  = TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local TWEEN_FADE   = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

-- ── UTILIDADES TWEEN ────────────────────────────────────────────
local function Tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- ── FORMATEADOR DE TEXTO ────────────────────────────────────────
local function FormatText(str)
    if not str then return "" end
    return string.gsub(str, "(%a)(%u)", "%1 %2")
end

-- ── DETECCIÓN DE DISPOSITIVO ────────────────────────────────────
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local IS_TABLET = IS_MOBILE and camera.ViewportSize.X >= 700

-- ── CACHÉ Y AYUDANTES FÍSICOS ───────────────────────────────────
local mainPartCache = {}

local function GetMainPartOptimized(obj)
    if mainPartCache[obj] then return mainPartCache[obj] end
    local part = nil
    if obj:IsA("BasePart") then
        part = obj
    elseif obj:IsA("Model") then
        if obj.PrimaryPart then
            part = obj.PrimaryPart
        else
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("BasePart") then part = d; break end
            end
        end
    end
    mainPartCache[obj] = part
    return part
end

local function GetSeriesInfo(book)
    local series, numStr = book.Name:match("^(.-)_([^_]+)$")
    return series, tonumber(numStr)
end

local function GetSeries(book)
    local s, _ = GetSeriesInfo(book)
    return s or book.Name:match("^(.-)_[^_]+$")
end

local function GetFirstBookOfSeries(seriesName)
    local best, bestNum = nil, nil
    for _, book in ipairs(BooksFolder:GetChildren()) do
        local s, n = GetSeriesInfo(book)
        if s == seriesName and n then
            if not bestNum or n < bestNum then best, bestNum = book, n end
        end
    end
    return best
end

-- ── RENDER DE MINIATURA 3D ──────────────────────────────────────
local function RenderBookThumbnail(parent, book)
    local viewport = Instance.new("ViewportFrame")
    viewport.Size = UDim2.new(SUPERSAMPLE, 0, SUPERSAMPLE, 0)
    viewport.AnchorPoint = Vector2.new(0.5, 0.5)
    viewport.Position = UDim2.new(0.5, 0, 0.5, 0)
    viewport.BackgroundColor3 = C_BLACK_DEEP
    viewport.BackgroundTransparency = 0
    viewport.Ambient = VP_AMBIENT
    viewport.LightColor = VP_LIGHTCOLOR
    viewport.LightDirection = VP_LIGHTDIR
    viewport.ZIndex = 13
    viewport.Parent = parent

    local scale = Instance.new("UIScale", viewport)
    scale.Scale = 1 / SUPERSAMPLE

    local wm = Instance.new("WorldModel", viewport)

    local clone = book:Clone()
    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("LuaSourceContainer") then
            desc:Destroy()
        elseif desc:IsA("BasePart") then
            desc.Anchored = true
            desc.CanCollide = false
        end
    end
    if clone:IsA("BasePart") then
        clone.Anchored = true
        clone.CanCollide = false
    end

    clone:PivotTo(CFrame.new(0, 0, 0) * rotacionFinal)
    clone.Parent = wm

    local cam = Instance.new("Camera", viewport)
    cam.FieldOfView = 40
    viewport.CurrentCamera = cam

    local cf, size
    if clone:IsA("Model") then
        cf, size = clone:GetBoundingBox()
    else
        cf, size = clone.CFrame, clone.Size
    end
    local maxDim = math.max(size.X, size.Y, size.Z)
    local dist = (maxDim / math.tan(math.rad(cam.FieldOfView / 2))) * ZOOM_FACTOR
    cam.CFrame = CFrame.new(cf.Position + Vector3.new(0, 0, dist), cf.Position)
    return viewport
end

-- ── ESP: HIGHLIGHTS + TRACERS ───────────────────────────────────
local selectionBoxes, shelfDummyBoxes, tracers = {}, {}, {}

local function GetRootPart()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function AddTracer(book)
    if tracers[book] then return end
    local root = GetRootPart()
    local target = GetMainPartOptimized(book)
    if not root or not target then return end
    local a0 = Instance.new("Attachment"); a0.Name = "ESP_TracerOrigin"; a0.Parent = root
    local a1 = Instance.new("Attachment"); a1.Name = "ESP_TracerTarget"; a1.Parent = target
    local beam = Instance.new("Beam")
    beam.Attachment0, beam.Attachment1 = a0, a1
    beam.Color = ColorSequence.new(TRACER_COLOR)
    beam.Transparency = NumberSequence.new(0.08)
    beam.Width0, beam.Width1 = 0.20, 0.08
    beam.FaceCamera, beam.LightInfluence, beam.LightEmission = true, 0, 1
    beam.Parent = a0
    tracers[book] = { beam = beam, a0 = a0, a1 = a1 }
end

local function RemoveTracer(book)
    local t = tracers[book]
    if t then
        if t.beam then t.beam:Destroy() end
        if t.a0 then t.a0:Destroy() end
        if t.a1 then t.a1:Destroy() end
        tracers[book] = nil
    end
end

local function ClearAllTracers()
    for book in pairs(tracers) do RemoveTracer(book) end
end

local function AddSelectionBox(book, outlineColor)
    if selectionBoxes[book] then return end
    local target = GetMainPartOptimized(book) or book
    local hl = Instance.new("Highlight")
    hl.FillColor, hl.OutlineColor = SELECT_FILL, outlineColor
    hl.FillTransparency, hl.OutlineTransparency = 0.35, 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee, hl.Parent = target, target
    selectionBoxes[book] = hl
end

local function RemoveSelectionBox(book)
    if selectionBoxes[book] then
        selectionBoxes[book]:Destroy()
        selectionBoxes[book] = nil
    end
end

local function GetTargetCFrameAndSize(obj)
    local cframe, size = CFrame.new(), Vector3.new(0, 0, 0)
    if obj:IsA("Model") then cframe, size = obj:GetBoundingBox()
    elseif obj:IsA("BasePart") then cframe, size = obj.CFrame, obj.Size end
    if size.Magnitude <= 1 then
        pcall(function() cframe = obj:GetPivot() end)
        size = Vector3.new(6, 8, 3)
    else
        size = Vector3.new(math.max(size.X, 5), math.max(size.Y, 7), math.max(size.Z, 3))
    end
    return cframe, size
end

local function AddShelfBox(categoryName, outlineColor)
    if shelfDummyBoxes[categoryName] then return end
    local categoryFolder = GenresFolder:FindFirstChild(categoryName)
    if not categoryFolder then return end
    local cframe, size = GetTargetCFrameAndSize(categoryFolder)
    local shelfModel = Instance.new("Model", Workspace)
    shelfModel.Name = "ESP_ShelfModel_" .. categoryName
    local dummyBox = Instance.new("Part", shelfModel)
    dummyBox.Name, dummyBox.Size, dummyBox.CFrame = "ESP_ShelfPart", size, cframe
    dummyBox.Transparency, dummyBox.CanCollide, dummyBox.Anchored = 0.99, false, true
    Instance.new("Humanoid", shelfModel)
    local hl = Instance.new("Highlight", shelfModel)
    hl.FillColor, hl.OutlineColor = outlineColor, Color3.fromRGB(255, 255, 255)
    hl.FillTransparency, hl.OutlineTransparency = 1, 0
    hl.DepthMode, hl.Adornee = Enum.HighlightDepthMode.AlwaysOnTop, shelfModel
    shelfDummyBoxes[categoryName] = shelfModel
end

local function RemoveShelfBox(categoryName)
    if shelfDummyBoxes[categoryName] then
        shelfDummyBoxes[categoryName]:Destroy()
        shelfDummyBoxes[categoryName] = nil
    end
end

-- ── ESTADO GLOBAL ───────────────────────────────────────────────
local libraryState = {}
local categoryRows = {}
local ADJACENCY_MAX_DISTANCE = 3.5
local ADJACENCY_MAX_HEIGHT   = 1.5

local function CalculateLibraryState()
    local booksBySeries = {}
    for _, book in ipairs(BooksFolder:GetChildren()) do
        local sName, sNum = GetSeriesInfo(book)
        if sName and sNum then
            if not booksBySeries[sName] then booksBySeries[sName] = {} end
            table.insert(booksBySeries[sName], {book = book, num = sNum})
        end
    end
    for categoryName, catData in pairs(categoryRows) do
        local allSeriesComplete, hasAnySeries = true, false
        for seriesName, _ in pairs(catData.seriesInCategory) do
            hasAnySeries = true
            local booksFound = booksBySeries[seriesName] or {}
            local totalBooks = #booksFound
            table.sort(booksFound, function(a, b) return a.num < b.num end)
            local isComplete = (totalBooks > 0) and (booksFound[1].num == 1)
            if isComplete then
                for i = 1, totalBooks do
                    local currentB = booksFound[i]
                    local p1 = GetMainPartOptimized(currentB.book)
                    if not p1 or not p1.Anchored then isComplete = false break end
                    if i < totalBooks then
                        local nextB = booksFound[i+1]
                        if nextB.num ~= currentB.num + 1 then isComplete = false break end
                        local p2 = GetMainPartOptimized(nextB.book)
                        if not p2 or not p2.Anchored then isComplete = false break end
                        local dist = (p1.Position - p2.Position).Magnitude
                        local yDiff = math.abs(p1.Position.Y - p2.Position.Y)
                        if dist > ADJACENCY_MAX_DISTANCE or yDiff > ADJACENCY_MAX_HEIGHT then isComplete = false break end
                        if p1.CFrame.UpVector:Dot(p2.CFrame.UpVector) < 0.85 or p1.CFrame.LookVector:Dot(p2.CFrame.LookVector) < 0.85 then isComplete = false break end
                    end
                end
            end
            if not libraryState[categoryName] then libraryState[categoryName] = { series = {} } end
            libraryState[categoryName].series[seriesName] = { count = totalBooks, isComplete = isComplete }
            if not isComplete then allSeriesComplete = false end
        end
        libraryState[categoryName].isComplete = (hasAnySeries and allSeriesComplete)
    end
end

-- ── FILTROS ─────────────────────────────────────────────────────
local currentFilter, selectedItem = nil, nil

local function ApplyFilter(filter)
    currentFilter = filter
    ClearAllTracers()
    for _, book in ipairs(BooksFolder:GetChildren()) do
        local series = GetSeries(book)
        if not series or series == "" then continue end
        RemoveSelectionBox(book)
        if filter and string.find(filter, "|", 1, true) then
            local filterCat, filterSeries = filter:match("^(.+)|(.+)$")
            if filterCat and filterSeries then
                if BooksData.GetCategory(series) == filterCat and series == filterSeries then
                    AddSelectionBox(book, SELECT_OUTLINE)
                    AddTracer(book)
                end
            end
        end
    end
end

local function ApplyShelves(categoryFilter)
    for _, categoryFolder in ipairs(GenresFolder:GetChildren()) do
        local categoryName = categoryFolder.Name
        RemoveShelfBox(categoryName)
        if categoryFilter ~= nil and categoryName == categoryFilter then
            AddShelfBox(categoryName, SELECT_OUTLINE)
        end
    end
end

local function ClearSelection()
    selectedItem = nil
    ApplyFilter(nil)
    ApplyShelves(nil)
end

-- ════════════════════════════════════════════════════════════════
--  AUTO FARM (CUERPO ASTRAL + ORGANIZADOR)
-- ════════════════════════════════════════════════════════════════
local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local Controls = PlayerModule:GetControls()

local ReplicaController = require(Loader.Shared.Utility.ReplicaController)
local LibraryReplica = nil

local AstralDummy, controlConnection, jumpConnection, invisConnection
local dummyRunningConn, dummyJumpingConn, dummyFreeFallConn
local currentTrack = nil
local isRunning = false
local currentTask = nil

local setRunning -- forward

local function stopAllTracks()
    if currentTrack then currentTrack:Stop() currentTrack = nil end
end

local function restoreRealBodyVisibility()
    local char = player.Character
    if not char then return end
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
            obj.LocalTransparencyModifier = 0
        end
    end
end

local function spawnAstralBody()
    local realChar = player.Character
    if not realChar then return end
    realChar.Archivable = true
    AstralDummy = realChar:Clone()
    AstralDummy.Name = "AstralClone"
    for _, obj in ipairs(AstralDummy:GetDescendants()) do
        if obj:IsA("Script") or obj:IsA("LocalScript") then obj:Destroy() end
    end
    local dummyRoot = AstralDummy:FindFirstChild("HumanoidRootPart")
    local dummyHum = AstralDummy:FindFirstChild("Humanoid")
    dummyRoot.Transparency = 1
    dummyRoot.CanCollide = true
    dummyRoot.CFrame = realChar.HumanoidRootPart.CFrame
    AstralDummy.Parent = Workspace
    camera.CameraSubject = dummyHum

    local dummyAnimator = dummyHum:FindFirstChildOfClass("Animator") or Instance.new("Animator", dummyHum)
    local isR15 = (dummyHum.RigType == Enum.HumanoidRigType.R15)
    local defaults = isR15 and {
        idle = "rbxassetid://507766388", walk = "rbxassetid://507777826",
        jump = "rbxassetid://507765000", fall = "rbxassetid://507767968"
    } or {
        idle = "rbxassetid://180435571", walk = "rbxassetid://180426354",
        jump = "rbxassetid://125750702", fall = "rbxassetid://180436148"
    }
    local function getAnimId(folderName)
        local animScript = realChar:FindFirstChild("Animate")
        if animScript then
            local folder = animScript:FindFirstChild(folderName)
            if folder then
                local animObj = folder:FindFirstChildOfClass("Animation")
                if animObj then return animObj.AnimationId end
            end
        end
        return defaults[folderName]
    end
    local idleAnim = Instance.new("Animation"); idleAnim.AnimationId = getAnimId("idle")
    local walkAnim = Instance.new("Animation"); walkAnim.AnimationId = getAnimId("run") or getAnimId("walk")
    local jumpAnim = Instance.new("Animation"); jumpAnim.AnimationId = getAnimId("jump")
    local fallAnim = Instance.new("Animation"); fallAnim.AnimationId = getAnimId("fall")
    local idleTrack = dummyAnimator:LoadAnimation(idleAnim)
    local walkTrack = dummyAnimator:LoadAnimation(walkAnim)
    local jumpTrack = dummyAnimator:LoadAnimation(jumpAnim)
    local fallTrack = dummyAnimator:LoadAnimation(fallAnim)
    local function playTrack(track)
        if currentTrack == track then return end
        if currentTrack then currentTrack:Stop(0.1) end
        currentTrack = track
        if currentTrack then currentTrack:Play(0.1) end
    end
    playTrack(idleTrack)
    dummyRunningConn = dummyHum.Running:Connect(function(speed)
        if speed > 0.5 then playTrack(walkTrack) else playTrack(idleTrack) end
    end)
    dummyJumpingConn = dummyHum.Jumping:Connect(function() playTrack(jumpTrack) end)
    dummyFreeFallConn = dummyHum.FreeFalling:Connect(function(active)
        if active then playTrack(fallTrack) end
    end)

    invisConnection = RunService.RenderStepped:Connect(function()
        if player.Character then
            for _, obj in ipairs(player.Character:GetDescendants()) do
                if (obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture")) and obj.Name ~= "HumanoidRootPart" then
                    obj.LocalTransparencyModifier = 1
                end
            end
        end
    end)
    controlConnection = RunService.RenderStepped:Connect(function()
        if dummyHum then dummyHum:Move(Controls:GetMoveVector(), true) end
        local h = player.Character and player.Character:FindFirstChild("Humanoid")
        if not h or h.Health <= 0 then setRunning(false) end
    end)
    jumpConnection = UserInputService.JumpRequest:Connect(function()
        if dummyHum then dummyHum.Jump = true end
    end)
end

local function destroyAstralBody()
    local realChar = player.Character
    if dummyRunningConn then dummyRunningConn:Disconnect() end
    if dummyJumpingConn then dummyJumpingConn:Disconnect() end
    if dummyFreeFallConn then dummyFreeFallConn:Disconnect() end
    stopAllTracks()
    if AstralDummy then
        if realChar and realChar:FindFirstChild("HumanoidRootPart") then
            realChar.HumanoidRootPart.CFrame = AstralDummy.HumanoidRootPart.CFrame
        end
        AstralDummy:Destroy()
        AstralDummy = nil
    end
    if controlConnection then controlConnection:Disconnect() end
    if jumpConnection then jumpConnection:Disconnect() end
    if invisConnection then invisConnection:Disconnect() end
    if realChar then
        restoreRealBodyVisibility()
        camera.CameraSubject = realChar:FindFirstChild("Humanoid")
    end
end

local function workAt(targetPosition, action)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(targetPosition + Vector3.new(0, 3, 0))
    root.AssemblyLinearVelocity = Vector3.zero
    task.wait(0.07); action(); task.wait(0.08)
end

local shelfModels = {}
local function ensureReplica()
    if LibraryReplica then return end
    for _, r in pairs(ReplicaController._replicas) do
        if r.Class == "Library" then LibraryReplica = r break end
    end
    if not LibraryReplica then
        ReplicaController.ReplicaOfClassCreated("Library", function(r) LibraryReplica = r end)
        while not LibraryReplica do task.wait() end
    end
    for _, s in ipairs(CollectionService:GetTagged("Shelf")) do shelfModels[s.Name] = s end
end

local function getShelfSeries(shelfId)
    local sd = LibraryReplica.Data.Shelves[shelfId]
    if not sd then return nil end
    for _, b in pairs(sd.Books) do
        local name = typeof(b) == "Instance" and b.Name or b
        local s = name:match("^(.-)_")
        if s then return s end
    end
end

local function findShelf(seriesName, genre, volCount)
    for id, sd in pairs(LibraryReplica.Data.Shelves) do
        if not sd.Completed and sd.Category == genre then
            local m = shelfModels[id]
            if m and m:GetAttribute("Width") == volCount and getShelfSeries(id) == seriesName then return m end
        end
    end
    for id, sd in pairs(LibraryReplica.Data.Shelves) do
        if not sd.Completed and sd.Category == genre then
            local m = shelfModels[id]
            if m and m:GetAttribute("Width") == volCount and not getShelfSeries(id) and next(sd.Books) == nil then return m end
        end
    end
end

local function getBasePart(obj)
    if obj:IsA("BasePart") then return obj end
    return obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildOfClass("BasePart"))
end

local function organizeBooks()
    for _, book in ipairs(BooksFolder:GetChildren()) do
        if not isRunning then break end
        task.wait(0.02)
        local series, volStr = book.Name:match("^(.-)_(.+)$")
        local vol = tonumber(volStr)
        if not (series and vol) then continue end
        local genre, bookInfo = BooksData.GetCategory(series)
        if not (genre and bookInfo) then continue end
        local shelf = findShelf(series, genre, bookInfo.VolumeCount)
        if not shelf then continue end
        local sd = LibraryReplica.Data.Shelves[shelf.Name]
        if sd and sd.Books[tostring(vol)] then continue end
        local bookPart = getBasePart(book)
        if not bookPart then continue end
        workAt(bookPart.Position, function() LibraryReplica:FireServer("Grab", book) end)
        task.wait(0.1)
        local shelfPart = getBasePart(shelf)
        if not shelfPart then continue end
        workAt(shelfPart.Position, function() LibraryReplica:FireServer("Place", shelf, vol - 1) end)
        task.wait(0.3)
    end
end

-- ════════════════════════════════════════════════════════════════
--  INTERFAZ ULTRA - Sistema visual rebuild completo
-- ════════════════════════════════════════════════════════════════
local sg = Instance.new("ScreenGui")
sg.Name = "KimikoHubUltra"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 2147483647
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.ClipToDeviceSafeArea = false
sg.Parent = PlayerGui

-- ── SISTEMA RESPONSIVE ──────────────────────────────────────────
local function getDeviceInfo()
    local vp = camera.ViewportSize
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local isSmall = vp.X < 600 or vp.Y < 500
    local scale = math.clamp(vp.X / 1920, 0.5, 1.1)
    return { vp = vp, isMobile = isMobile, isSmall = isSmall, scale = scale }
end

local function computePanelSize()
    local info = getDeviceInfo()
    local vp = info.vp
    local baseW = info.isMobile and 320 or 380
    local baseH = info.isMobile and 460 or 520
    local w = math.floor(baseW * info.scale)
    local h = math.floor(baseH * info.scale)
    w = math.clamp(w, 260, math.min(420, vp.X - 24))
    h = math.clamp(h, 320, math.min(560, vp.Y - 24))
    return w, h, info
end

-- ── PANEL PRINCIPAL ─────────────────────────────────────────────
local PW, PH, DEV = computePanelSize()
local panelScale = 1

local panel = Instance.new("Frame", sg)
panel.Name = "MainPanel"
panel.Size = UDim2.new(0, PW, 0, PH)
panel.Position = UDim2.new(0.5, -PW/2, 0.5, -PH/2)
panel.BackgroundColor3 = C_BLACK
panel.BackgroundTransparency = 0.06
panel.ClipsDescendants = true
panel.ZIndex = 10
panel.BorderSizePixel = 0

-- Fondo con gradiente sutil
local bgGradient = Instance.new("UIGradient", panel)
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 8, 22)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 6, 16)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 10, 24))
})
bgGradient.Rotation = 135

-- Esquinas redondeadas
local panelCorner = Instance.new("UICorner", panel)
panelCorner.CornerRadius = UDim.new(0, 18)

-- Borde principal con glow
local panelStroke = Instance.new("UIStroke", panel)
panelStroke.Color = C_PURPLE
panelStroke.Thickness = 1.5
panelStroke.Transparency = 0.08
panelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Sombra exterior (usando frame detrás)
local shadow = Instance.new("ImageLabel", panel)
shadow.Name = "Shadow"
shadow.AnchorPoint = Vector2.new(0.5, 0.5)
shadow.Position = UDim2.new(0.5, 0, 0.5, 4)
shadow.Size = UDim2.new(1, 30, 1, 30)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://131604521558887"
shadow.ImageColor3 = Color3.fromRGB(80, 40, 140)
shadow.ImageTransparency = 0.75
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(20, 20, 80, 80)
shadow.ZIndex = 0

-- ── TÍTULO BAR ──────────────────────────────────────────────────
local titlebar = Instance.new("Frame", panel)
titlebar.Name = "TitleBar"
titlebar.Size = UDim2.new(1, 0, 0, 52)
titlebar.Position = UDim2.new(0, 0, 0, 0)
titlebar.BackgroundColor3 = C_TITLE_BAR
titlebar.BackgroundTransparency = 0.2
titlebar.ZIndex = 11

local titleCorner = Instance.new("UICorner", titlebar)
titleCorner.CornerRadius = UDim.new(0, 18)

-- Patch para esquinas
local patch = Instance.new("Frame", titlebar)
patch.Name = "Patch"
patch.Size = UDim2.new(1, 0, 0, 16)
patch.Position = UDim2.new(0, 0, 1, -16)
patch.BackgroundColor3 = C_TITLE_BAR
patch.BackgroundTransparency = 0.2
patch.BorderSizePixel = 0
patch.ZIndex = 11

-- Logo circular con borde
local logoHolder = Instance.new("Frame", titlebar)
logoHolder.Name = "LogoHolder"
logoHolder.Size = UDim2.new(0, 38, 0, 38)
logoHolder.Position = UDim2.new(0, 10, 0.5, -19)
logoHolder.BackgroundColor3 = C_PURPLE_DIM
logoHolder.BorderSizePixel = 0
logoHolder.ZIndex = 13

local logoHolderCorner = Instance.new("UICorner", logoHolder)
logoHolderCorner.CornerRadius = UDim.new(0, 10)

local logoStroke = Instance.new("UIStroke", logoHolder)
logoStroke.Color = C_PURPLE_BRIGHT
logoStroke.Thickness = 1.5
logoStroke.Transparency = 0.3

local logo = Instance.new("ImageLabel", logoHolder)
logo.Name = "Logo"
logo.Size = UDim2.new(1, -4, 1, -4)
logo.Position = UDim2.new(0, 2, 0, 2)
logo.BackgroundTransparency = 1
logo.Image = LOGO_IMAGE
logo.ZIndex = 14

local logoCorner = Instance.new("UICorner", logo)
logoCorner.CornerRadius = UDim.new(0, 8)

-- Título principal
local titleL = Instance.new("TextLabel", titlebar)
titleL.Name = "Title"
titleL.Size = UDim2.new(1, -110, 0, 22)
titleL.Position = UDim2.new(0, 56, 0, 6)
titleL.BackgroundTransparency = 1
titleL.Text = "KIMIKO HUB"
titleL.Font = Enum.Font.GothamBold
titleL.TextColor3 = C_TEXT
titleL.TextSize = 16
titleL.TextXAlignment = Enum.TextXAlignment.Left
titleL.AutoLocalize = false
titleL.ZIndex = 12

-- Subtítulo (nombre del juego)
local subL = Instance.new("TextLabel", titlebar)
subL.Name = "Subtitle"
subL.Size = UDim2.new(1, -110, 0, 16)
subL.Position = UDim2.new(0, 56, 0, 27)
subL.BackgroundTransparency = 1
subL.Text = GAME_NAME
subL.Font = Enum.Font.GothamMedium
subL.TextColor3 = C_SUBTEXT
subL.TextSize = 11
subL.TextXAlignment = Enum.TextXAlignment.Left
subL.AutoLocalize = false
subL.ZIndex = 12
task.spawn(function() task.wait(1); subL.Text = GAME_NAME end)

-- Indicador de estado (punto pulsante)
local statusDot = Instance.new("Frame", titlebar)
statusDot.Name = "StatusDot"
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(1, -20, 0.5, -4)
statusDot.BackgroundColor3 = C_GREEN
statusDot.BorderSizePixel = 0
statusDot.ZIndex = 13
local statusDotCorner = Instance.new("UICorner", statusDot)
statusDotCorner.CornerRadius = UDim.new(1, 0)

-- Anillo alrededor del dot
local statusRing = Instance.new("Frame", statusDot)
statusRing.Name = "Ring"
statusRing.Size = UDim2.new(1, 4, 1, 4)
statusRing.Position = UDim2.new(0, -2, 0, -2)
statusRing.BackgroundColor3 = C_GREEN
statusRing.BackgroundTransparency = 0.7
statusRing.BorderSizePixel = 0
statusRing.ZIndex = 12
local statusRingCorner = Instance.new("UICorner", statusRing)
statusRingCorner.CornerRadius = UDim.new(1, 0)

-- Animación pulsante del dot
Tween(statusRing, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true), {
    Size = UDim2.new(1, 10, 1, 10),
    Position = UDim2.new(0, -5, 0, -5),
    BackgroundTransparency = 1
})

-- ── CUERPO DEL PANEL ────────────────────────────────────────────
local body = Instance.new("Frame", panel)
body.Name = "Body"
body.Size = UDim2.new(1, 0, 1, -52)
body.Position = UDim2.new(0, 0, 0, 52)
body.BackgroundTransparency = 1
body.ZIndex = 10
body.ClipsDescendants = true

-- Línea divisoria elegante
local divider = Instance.new("Frame", body)
divider.Name = "Divider"
divider.Size = UDim2.new(1, -20, 0, 1)
divider.Position = UDim2.new(0, 10, 0, 0)
divider.BackgroundColor3 = C_PURPLE_DIM
divider.BackgroundTransparency = 0.5
divider.BorderSizePixel = 0
divider.ZIndex = 11

-- ── PÁGINA 1: CATEGORÍAS ────────────────────────────────────────
local pageCategories = Instance.new("Frame", body)
pageCategories.Name = "PageCategories"
pageCategories.Size = UDim2.new(1, 0, 1, 0)
pageCategories.BackgroundTransparency = 1
pageCategories.Visible = true
pageCategories.ZIndex = 10

-- BOTÓN AUTO FARM mejorado
local farmBtnHolder = Instance.new("Frame", pageCategories)
farmBtnHolder.Name = "FarmBtnHolder"
farmBtnHolder.Size = UDim2.new(1, -16, 0, 44)
farmBtnHolder.Position = UDim2.new(0, 8, 0, 8)
farmBtnHolder.BackgroundColor3 = C_PURPLE
farmBtnHolder.BorderSizePixel = 0
farmBtnHolder.ZIndex = 12

local farmBtnCorner = Instance.new("UICorner", farmBtnHolder)
farmBtnCorner.CornerRadius = UDim.new(0, 12)

-- Gradiente del botón farm
local farmGradient = Instance.new("UIGradient", farmBtnHolder)
farmGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C_PURPLE),
    ColorSequenceKeypoint.new(1, C_PURPLE_DIM)
})
farmGradient.Rotation = 90

-- Glow del botón farm
local farmGlow = Instance.new("Frame", farmBtnHolder)
farmGlow.Name = "Glow"
farmGlow.Size = UDim2.new(1, 0, 1, 0)
farmGlow.BackgroundTransparency = 1
farmGlow.ZIndex = 11

local farmGlowCorner = Instance.new("UICorner", farmGlow)
farmGlowCorner.CornerRadius = UDim.new(0, 12)

local farmGlowStroke = Instance.new("UIStroke", farmGlow)
farmGlowStroke.Color = C_PURPLE_BRIGHT
farmGlowStroke.Thickness = 2
farmGlowStroke.Transparency = 0.6

local farmBtn = Instance.new("TextButton", farmBtnHolder)
farmBtn.Name = "FarmButton"
farmBtn.Size = UDim2.new(1, 0, 1, 0)
farmBtn.BackgroundTransparency = 1
farmBtn.Text = "Auto Farm"
farmBtn.Font = Enum.Font.GothamBold
farmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
farmBtn.TextSize = 15
farmBtn.AutoButtonColor = false
farmBtn.AutoLocalize = false
farmBtn.ZIndex = 14

-- Icono de robot/farm
local farmIcon = Instance.new("ImageLabel", farmBtnHolder)
farmIcon.Name = "FarmIcon"
farmIcon.Size = UDim2.new(0, 22, 0, 22)
farmIcon.Position = UDim2.new(0, 14, 0.5, -11)
farmIcon.BackgroundTransparency = 1
farmIcon.Image = "rbxassetid://113945738740378"
farmIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
farmIcon.ZIndex = 14

-- Tag BETA
local betaTag = Instance.new("TextLabel", farmBtnHolder)
betaTag.Name = "BetaTag"
betaTag.Size = UDim2.new(0, 36, 0, 16)
betaTag.Position = UDim2.new(1, -48, 0, 4)
betaTag.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
betaTag.BackgroundTransparency = 0.15
betaTag.Text = "BETA"
betaTag.Font = Enum.Font.GothamBold
betaTag.TextColor3 = C_BLACK
betaTag.TextSize = 9
betaTag.AutoLocalize = false
betaTag.ZIndex = 15
local betaTagCorner = Instance.new("UICorner", betaTag)
betaTagCorner.CornerRadius = UDim.new(0, 6)

-- Scroll de categorías
local catScroll = Instance.new("ScrollingFrame", pageCategories)
catScroll.Name = "CategoryScroll"
catScroll.Size = UDim2.new(1, -12, 1, -64)
catScroll.Position = UDim2.new(0, 6, 0, 60)
catScroll.BackgroundTransparency = 1
catScroll.ScrollBarThickness = DEV.isMobile and 4 or 3
catScroll.ScrollBarImageColor3 = C_PURPLE_BRIGHT
catScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
catScroll.ZIndex = 11
catScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local catList = Instance.new("UIListLayout", catScroll)
catList.Padding = UDim.new(0, 8)
catList.SortOrder = Enum.SortOrder.LayoutOrder

local catPad = Instance.new("UIPadding", catScroll)
catPad.PaddingTop = UDim.new(0, 6)
catPad.PaddingLeft = UDim.new(0, 4)
catPad.PaddingRight = UDim.new(0, 4)
catPad.PaddingBottom = UDim.new(0, 10)

-- ── PÁGINA 2: SERIES ────────────────────────────────────────────
local pageBooks = Instance.new("Frame", body)
pageBooks.Name = "PageBooks"
pageBooks.Size = UDim2.new(1, 0, 1, 0)
pageBooks.BackgroundTransparency = 1
pageBooks.Visible = false
pageBooks.ZIndex = 10

-- Header de página de series
local seriesHeader = Instance.new("Frame", pageBooks)
seriesHeader.Name = "SeriesHeader"
seriesHeader.Size = UDim2.new(1, -12, 0, 38)
seriesHeader.Position = UDim2.new(0, 6, 0, 6)
seriesHeader.BackgroundColor3 = C_TITLE_BAR
seriesHeader.BackgroundTransparency = 0.3
seriesHeader.BorderSizePixel = 0
seriesHeader.ZIndex = 11
local seriesHeaderCorner = Instance.new("UICorner", seriesHeader)
seriesHeaderCorner.CornerRadius = UDim.new(0, 10)

-- Botón Back mejorado
local backBtn = Instance.new("TextButton", seriesHeader)
backBtn.Name = "BackButton"
backBtn.Size = UDim2.new(0, 70, 0, 28)
backBtn.Position = UDim2.new(0, 6, 0.5, -14)
backBtn.BackgroundColor3 = C_GRAY
backBtn.Text = "< Back"
backBtn.Font = Enum.Font.GothamBold
backBtn.TextColor3 = C_TEXT
backBtn.TextSize = 12
backBtn.AutoLocalize = false
backBtn.AutoButtonColor = false
backBtn.ZIndex = 12
local backBtnCorner = Instance.new("UICorner", backBtn)
backBtnCorner.CornerRadius = UDim.new(1, 0)

-- Título de la categoría
local pageTitle = Instance.new("TextLabel", seriesHeader)
pageTitle.Name = "PageTitle"
pageTitle.Size = UDim2.new(1, -90, 0, 28)
pageTitle.Position = UDim2.new(0, 82, 0.5, -14)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = ""
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextColor3 = C_TEXT
pageTitle.TextSize = 14
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.TextTruncate = Enum.TextTruncate.AtEnd
pageTitle.AutoLocalize = true
pageTitle.ZIndex = 12

-- Scroll de series
local booksScroll = Instance.new("ScrollingFrame", pageBooks)
booksScroll.Name = "BooksScroll"
booksScroll.Size = UDim2.new(1, -12, 1, -52)
booksScroll.Position = UDim2.new(0, 6, 0, 48)
booksScroll.BackgroundTransparency = 1
booksScroll.ScrollBarThickness = DEV.isMobile and 4 or 3
booksScroll.ScrollBarImageColor3 = C_PURPLE_BRIGHT
booksScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
booksScroll.ZIndex = 11

local bookList = Instance.new("UIListLayout", booksScroll)
bookList.Padding = UDim.new(0, 6)
bookList.SortOrder = Enum.SortOrder.LayoutOrder

local booksPad = Instance.new("UIPadding", booksScroll)
booksPad.PaddingTop = UDim.new(0, 6)
booksPad.PaddingLeft = UDim.new(0, 4)
booksPad.PaddingRight = UDim.new(0, 4)
booksPad.PaddingBottom = UDim.new(0, 10)

-- ── CONTADOR TRADUCIBLE ─────────────────────────────────────────
local function MakeCountBadge(parent, palabra)
    local holder = Instance.new("Frame", parent)
    holder.Name = "CountBadge"
    holder.BackgroundTransparency = 1
    holder.AutomaticSize = Enum.AutomaticSize.X
    holder.ZIndex = 13
    local hl = Instance.new("UIListLayout", holder)
    hl.FillDirection = Enum.FillDirection.Horizontal
    hl.VerticalAlignment = Enum.VerticalAlignment.Center
    hl.SortOrder = Enum.SortOrder.LayoutOrder
    hl.Padding = UDim.new(0, 4)
    local numL = Instance.new("TextLabel", holder)
    numL.Name = "Number"
    numL.AutomaticSize = Enum.AutomaticSize.X
    numL.Size = UDim2.new(0, 0, 1, 0)
    numL.BackgroundTransparency = 1
    numL.Text = "0"
    numL.Font = Enum.Font.GothamBold
    numL.TextColor3 = C_SUBTEXT
    numL.TextSize = 11
    numL.AutoLocalize = false
    numL.LayoutOrder = 1
    numL.ZIndex = 13
    local wordL = Instance.new("TextLabel", holder)
    wordL.Name = "Word"
    wordL.AutomaticSize = Enum.AutomaticSize.X
    wordL.Size = UDim2.new(0, 0, 1, 0)
    wordL.BackgroundTransparency = 1
    wordL.Text = palabra
    wordL.Font = Enum.Font.GothamMedium
    wordL.TextColor3 = C_SUBTEXT
    wordL.TextSize = 11
    wordL.AutoLocalize = true
    wordL.LayoutOrder = 2
    wordL.ZIndex = 13
    return holder, numL
end

-- ── DATOS DE CATEGORÍAS ─────────────────────────────────────────
local categoryData = {}
for _, book in ipairs(BooksFolder:GetChildren()) do
    local series = GetSeries(book)
    if series and series ~= "" then
        local category = BooksData.GetCategory(series)
        if category then
            if not categoryData[category] then categoryData[category] = {} end
            categoryData[category][series] = true
        end
    end
end
for catName, sInfo in pairs(categoryData) do
    categoryRows[catName] = { seriesInCategory = sInfo }
end
CalculateLibraryState()

-- ── NAVEGACIÓN ──────────────────────────────────────────────────
local bookPageRows = {}
local openCategoryName = nil

local function ClearBookPage()
    for _, child in ipairs(booksScroll:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    bookPageRows = {}
end

local function SwitchPage(showBooks)
    if showBooks then
        pageBooks.Visible = true
        pageBooks.Position = UDim2.new(1, 0, 0, 0)
        Tween(pageBooks, TWEEN_SLIDE, {Position = UDim2.new(0, 0, 0, 0)})
        task.delay(0.3, function()
            if not pageCategories.Visible then pageCategories.Visible = false end
        end)
    else
        pageCategories.Visible = true
        pageCategories.Position = UDim2.new(-0.08, 0, 0, 0)
        Tween(pageCategories, TWEEN_SLIDE, {Position = UDim2.new(0, 0, 0, 0)})
        task.delay(0.3, function()
            if not pageBooks.Visible then pageBooks.Visible = false end
        end)
    end
end

local function OpenCategory(categoryName)
    if isRunning then return end
    openCategoryName = categoryName
    selectedItem = nil
    ClearBookPage()
    pageTitle.Text = FormatText(categoryName)
    ApplyFilter(nil)
    ApplyShelves(categoryName)
    CalculateLibraryState()
    SwitchPage(true)

    local seriesList = {}
    for seriesName, _ in pairs(categoryRows[categoryName].seriesInCategory) do
        local count = 0
        if libraryState[categoryName] and libraryState[categoryName].series[seriesName] then
            count = libraryState[categoryName].series[seriesName].count
        end
        table.insert(seriesList, { name = seriesName, count = count })
    end
    table.sort(seriesList, function(a, b) return a.count < b.count end)

    for i, info in ipairs(seriesList) do
        local seriesName = info.name
        local isComplete = libraryState[categoryName]
            and libraryState[categoryName].series[seriesName]
            and libraryState[categoryName].series[seriesName].isComplete

        -- Fila de serie con efecto glass
        local sRow = Instance.new("Frame", booksScroll)
        sRow.Name = "SeriesRow_" .. seriesName
        sRow.Size = UDim2.new(1, 0, 0, 68)
        sRow.LayoutOrder = i
        sRow.BackgroundColor3 = isComplete and COLOR_COMPLETED or COLOR_SERIES_IDLE
        sRow.BackgroundTransparency = isComplete and 0.3 or 0.15
        sRow.ZIndex = 12
        sRow.BorderSizePixel = 0

        local sRowCorner = Instance.new("UICorner", sRow)
        sRowCorner.CornerRadius = UDim.new(0, 12)

        -- Stroke con color dinámico
        local sStroke = Instance.new("UIStroke", sRow)
        sStroke.Color = isComplete and COLOR_COMPLETED_GLOW or C_PURPLE_DIM
        sStroke.Thickness = 1
        sStroke.Transparency = isComplete and 0.2 or 0.35

        -- Miniatura del primer libro
        local thumbHolder = Instance.new("Frame", sRow)
        thumbHolder.Name = "ThumbHolder"
        thumbHolder.Size = UDim2.new(0, 54, 0, 54)
        thumbHolder.Position = UDim2.new(0, 8, 0.5, -27)
        thumbHolder.BackgroundColor3 = C_BLACK_DEEP
        thumbHolder.BorderSizePixel = 0
        thumbHolder.ClipsDescendants = true
        thumbHolder.ZIndex = 13
        local thumbCorner = Instance.new("UICorner", thumbHolder)
        thumbCorner.CornerRadius = UDim.new(0, 10)
        local thumbStroke = Instance.new("UIStroke", thumbHolder)
        thumbStroke.Color = C_PURPLE_DIM
        thumbStroke.Thickness = 1
        thumbStroke.Transparency = 0.4

        local firstBook = GetFirstBookOfSeries(seriesName)
        if firstBook then RenderBookThumbnail(thumbHolder, firstBook) end

        -- Nombre de la serie
        local sNameL = Instance.new("TextLabel", sRow)
        sNameL.Name = "SeriesName"
        sNameL.Size = UDim2.new(1, -80, 0, 24)
        sNameL.Position = UDim2.new(0, 70, 0, 10)
        sNameL.BackgroundTransparency = 1
        sNameL.Text = FormatText(seriesName)
        sNameL.Font = Enum.Font.GothamBold
        sNameL.TextColor3 = C_TEXT
        sNameL.TextSize = 13
        sNameL.TextXAlignment = Enum.TextXAlignment.Left
        sNameL.TextTruncate = Enum.TextTruncate.AtEnd
        sNameL.AutoLocalize = true
        sNameL.ZIndex = 13

        -- Badge de conteo
        local badge, numL = MakeCountBadge(sRow, "Books")
        badge.Name = "CountBadge"
        badge.Position = UDim2.new(0, 70, 0, 36)
        numL.Text = tostring(info.count)

        -- Indicador de completado (checkmark)
        if isComplete then
            local checkMark = Instance.new("ImageLabel", sRow)
            checkMark.Name = "CheckMark"
            checkMark.Size = UDim2.new(0, 18, 0, 18)
            checkMark.Position = UDim2.new(1, -26, 0.5, -9)
            checkMark.BackgroundTransparency = 1
            checkMark.Image = "rbxassetid://112215060070318"
            checkMark.ImageColor3 = C_GREEN
            checkMark.ZIndex = 13
        end

        -- Botón invisible para clic
        local sBtn = Instance.new("TextButton", sRow)
        sBtn.Name = "ClickArea"
        sBtn.Size = UDim2.new(1, 0, 1, 0)
        sBtn.BackgroundTransparency = 1
        sBtn.Text = ""
        sBtn.ZIndex = 14
        sBtn.AutoButtonColor = false

        bookPageRows[seriesName] = { row = sRow, countLabel = numL }

        sBtn.Activated:Connect(function()
            if isRunning then return end
            local itemId = categoryName .. "|" .. seriesName
            if selectedItem == itemId then
                selectedItem = nil
                ApplyFilter(nil); ApplyShelves(categoryName)
                if not libraryState[categoryName].series[seriesName].isComplete then
                    Tween(sRow, TWEEN_FAST, {BackgroundColor3 = COLOR_SERIES_IDLE})
                end
            else
                if selectedItem then
                    local prevCat, prevSer = selectedItem:match("^(.+)|(.+)$")
                    if prevSer and bookPageRows[prevSer] then
                        if not (libraryState[prevCat] and libraryState[prevCat].series[prevSer] and libraryState[prevCat].series[prevSer].isComplete) then
                            Tween(bookPageRows[prevSer].row, TWEEN_FAST, {BackgroundColor3 = COLOR_SERIES_IDLE})
                        end
                    end
                end
                selectedItem = itemId
                ApplyFilter(itemId); ApplyShelves(categoryName)
                if not libraryState[categoryName].series[seriesName].isComplete then
                    Tween(sRow, TWEEN_FAST, {BackgroundColor3 = COLOR_SERIES_SELECT})
                end
            end
        end)

        -- Hover effects
        if not isComplete then
            sBtn.MouseEnter:Connect(function()
                if selectedItem ~= itemId then
                    Tween(sRow, TWEEN_FAST, {BackgroundColor3 = COLOR_CARD_HOVER})
                    Tween(sStroke, TWEEN_FAST, {Transparency = 0.1, Color = C_PURPLE})
                end
            end)
            sBtn.MouseLeave:Connect(function()
                if selectedItem ~= itemId then
                    Tween(sRow, TWEEN_FAST, {BackgroundColor3 = COLOR_SERIES_IDLE})
                    Tween(sStroke, TWEEN_FAST, {Transparency = 0.35, Color = C_PURPLE_DIM})
                end
            end)
        end

        -- Animación de entrada escalonada
        sRow.BackgroundTransparency = 1
        sStroke.Transparency = 1
        sRow.Position = UDim2.new(0, 20, 0, 0)
        task.delay(0.04 * i, function()
            Tween(sRow, TWEEN_SMOOTH, {BackgroundTransparency = isComplete and 0.3 or 0.15, Position = UDim2.new(0, 0, 0, 0)})
            Tween(sStroke, TWEEN_SMOOTH, {Transparency = isComplete and 0.2 or 0.35})
        end)
    end
end

backBtn.Activated:Connect(function()
    selectedItem = nil
    openCategoryName = nil
    ApplyFilter(nil); ApplyShelves(nil)
    ClearBookPage()
    SwitchPage(false)
end)
backBtn.MouseEnter:Connect(function() Tween(backBtn, TWEEN_FAST, {BackgroundColor3 = Color3.fromRGB(75, 75, 88)}:CloneTable or C_GRAY_LIGHT) end)
backBtn.MouseLeave:Connect(function() Tween(backBtn, TWEEN_FAST, {BackgroundColor3 = C_GRAY}) end)

-- ── PÍLDORAS DE CATEGORÍA MEJORADAS ─────────────────────────────
local function MakeCategoryPill(categoryName, seriesInCategory, order)
    local seriesCount = 0
    for _ in pairs(seriesInCategory) do seriesCount += 1 end
    local catData = categoryRows[categoryName]

    -- Holder principal
    local pill = Instance.new("Frame", catScroll)
    pill.Name = "CatPill_" .. categoryName
    pill.Size = UDim2.new(1, 0, 0, 48)
    pill.LayoutOrder = order
    pill.BackgroundColor3 = (libraryState[categoryName] and libraryState[categoryName].isComplete) and COLOR_COMPLETED or C_BLACK
    pill.BackgroundTransparency = (libraryState[categoryName] and libraryState[categoryName].isComplete) and 0.25 or 0.08
    pill.ZIndex = 12
    pill.BorderSizePixel = 0

    local pillCorner = Instance.new("UICorner", pill)
    pillCorner.CornerRadius = UDim.new(1, 0)

    -- Stroke elegante
    local stroke = Instance.new("UIStroke", pill)
    stroke.Color = (libraryState[categoryName] and libraryState[categoryName].isComplete) and COLOR_COMPLETED_GLOW or C_PURPLE
    stroke.Thickness = 1.2
    stroke.Transparency = 0.12

    -- Gradient sutil
    local pillGradient = Instance.new("UIGradient", pill)
    pillGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 200, 220))
    })
    pillGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, (libraryState[categoryName] and libraryState[categoryName].isComplete) and 0.8 or 0.92),
        NumberSequenceKeypoint.new(1, 1)
    })
    pillGradient.Rotation = 180

    catData.row, catData.stroke = pill, stroke

    -- Scale para animaciones
    local scale = Instance.new("UIScale", pill)
    scale.Scale = 0.92

    -- Fade in inicial
    pill.BackgroundTransparency = 1
    stroke.Transparency = 1
    task.delay(0.04 * order, function()
        Tween(pill, TWEEN_POP, {BackgroundTransparency = (libraryState[categoryName] and libraryState[categoryName].isComplete) and 0.25 or 0.08})
        Tween(stroke, TWEEN_SMOOTH, {Transparency = 0.12})
        Tween(scale, TWEEN_POP, {Scale = 1})
    end)

    -- Nombre de categoría
    local nameL = Instance.new("TextLabel", pill)
    nameL.Name = "CatName"
    nameL.Size = UDim2.new(1, -130, 1, 0)
    nameL.Position = UDim2.new(0, 20, 0, 0)
    nameL.BackgroundTransparency = 1
    nameL.Text = FormatText(categoryName)
    nameL.Font = Enum.Font.GothamBold
    nameL.TextColor3 = C_TEXT
    nameL.TextSize = 13
    nameL.TextXAlignment = Enum.TextXAlignment.Left
    nameL.TextTruncate = Enum.TextTruncate.AtEnd
    nameL.AutoLocalize = true
    nameL.ZIndex = 13

    -- Badge de conteo alineado a la derecha
    local badge, numL = MakeCountBadge(pill, "Series")
    badge.Name = "SeriesCount"
    badge.AnchorPoint = Vector2.new(1, 0.5)
    badge.Position = UDim2.new(1, -20, 0.5, 0)
    numL.Text = tostring(seriesCount)

    -- Icono de flecha indicadora
    local arrowIcon = Instance.new("ImageLabel", pill)
    arrowIcon.Name = "Arrow"
    arrowIcon.Size = UDim2.new(0, 16, 0, 16)
    arrowIcon.Position = UDim2.new(1, -38, 0.5, -8)
    arrowIcon.BackgroundTransparency = 1
    arrowIcon.Image = "rbxassetid://117076993371727"
    arrowIcon.ImageColor3 = C_SUBTEXT
    arrowIcon.ImageTransparency = 0.3
    arrowIcon.ZIndex = 13

    -- Checkmark si está completa
    if libraryState[categoryName] and libraryState[categoryName].isComplete then
        arrowIcon.Image = "rbxassetid://112215060070318"
        arrowIcon.ImageColor3 = C_GREEN
        arrowIcon.ImageTransparency = 0
    end

    -- Botón invisible
    local btn = Instance.new("TextButton", pill)
    btn.Name = "ClickArea"
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 14
    btn.AutoButtonColor = false

    -- Efectos hover
    btn.MouseEnter:Connect(function()
        if not (libraryState[categoryName] and libraryState[categoryName].isComplete) then
            Tween(pill, TWEEN_FAST, {BackgroundColor3 = C_CARD_HOVER})
        end
        Tween(stroke, TWEEN_FAST, {Transparency = 0, Thickness = 1.8})
        Tween(scale, TWEEN_FAST, {Scale = 1.02})
        Tween(arrowIcon, TWEEN_FAST, {ImageTransparency = 0, ImageColor3 = C_PURPLE_BRIGHT})
    end)
    btn.MouseLeave:Connect(function()
        local targetColor = (libraryState[categoryName] and libraryState[categoryName].isComplete) and COLOR_COMPLETED or C_BLACK
        Tween(pill, TWEEN_FAST, {BackgroundColor3 = targetColor})
        Tween(stroke, TWEEN_FAST, {Transparency = 0.12, Thickness = 1.2})
        Tween(scale, TWEEN_FAST, {Scale = 1})
        Tween(arrowIcon, TWEEN_FAST, {ImageTransparency = (libraryState[categoryName] and libraryState[categoryName].isComplete) and 0 or 0.3, ImageColor3 = (libraryState[categoryName] and libraryState[categoryName].isComplete) and C_GREEN or C_SUBTEXT})
    end)
    btn.MouseButton1Down:Connect(function()
        Tween(scale, TWEEN_FAST, {Scale = 0.97})
    end)
    btn.Activated:Connect(function()
        Tween(scale, TWEEN_POP, {Scale = 1})
        OpenCategory(categoryName)
    end)
end

-- ── CREAR CATEGORÍAS ────────────────────────────────────────────
local cOrder = 0
local sortedCats = {}
for catName in pairs(categoryData) do table.insert(sortedCats, catName) end
table.sort(sortedCats)
for _, catName in ipairs(sortedCats) do
    cOrder += 1
    MakeCategoryPill(catName, categoryData[catName], cOrder)
end

BooksFolder.ChildRemoved:Connect(function(book)
    mainPartCache[book] = nil
    RemoveSelectionBox(book)
    RemoveTracer(book)
end)

-- ── BOTÓN AUTO FARM: LÓGICA ─────────────────────────────────────
setRunning = function(state)
    isRunning = state
    if isRunning then
        ClearSelection()
        ensureReplica()
        spawnAstralBody()
        farmBtn.Text = "Detener Farm"
        farmIcon.Image = "rbxassetid://1129686"
        farmIcon.ImageColor3 = Color3.fromRGB(255, 200, 200)
        -- Cambiar a color rojo con animación
        Tween(farmBtnHolder, TWEEN_FAST, {BackgroundColor3 = C_RED})
        Tween(farmGradient, TWEEN_FAST, {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, C_RED),
                ColorSequenceKeypoint.new(1, C_RED_DIM)
            })
        })
        Tween(farmGlowStroke, TWEEN_FAST, {Color = Color3.fromRGB(255, 120, 120), Transparency = 0.3})
        Tween(statusDot, TWEEN_FAST, {BackgroundColor3 = C_RED})
        Tween(statusRing, TWEEN_FAST, {BackgroundColor3 = C_RED})

        if currentTask then task.cancel(currentTask) end
        currentTask = task.spawn(function()
            while isRunning do
                local ok, err = pcall(organizeBooks)
                if not ok then warn("[KimikoHub] " .. tostring(err)); task.wait(3) end
                if isRunning then task.wait(5) end
            end
        end)
    else
        destroyAstralBody()
        if currentTask then task.cancel(currentTask) currentTask = nil end
        farmBtn.Text = "Auto Farm"
        farmIcon.Image = "rbxassetid://113945738740378"
        farmIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        -- Volver a morado
        Tween(farmBtnHolder, TWEEN_FAST, {BackgroundColor3 = C_PURPLE})
        Tween(farmGradient, TWEEN_FAST, {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, C_PURPLE),
                ColorSequenceKeypoint.new(1, C_PURPLE_DIM)
            })
        })
        Tween(farmGlowStroke, TWEEN_FAST, {Color = C_PURPLE_BRIGHT, Transparency = 0.6})
        Tween(statusDot, TWEEN_FAST, {BackgroundColor3 = C_GREEN})
        Tween(statusRing, TWEEN_FAST, {BackgroundColor3 = C_GREEN})
    end
end

farmBtn.Activated:Connect(function()
    setRunning(not isRunning)
end)

-- ── BUCLE DE MANTENIMIENTO ──────────────────────────────────────
task.spawn(function()
    while true do
        task.wait(1)
        CalculateLibraryState()
        for categoryName, catData in pairs(categoryRows) do
            local stateCat = libraryState[categoryName]
            if stateCat and catData.row then
                local targetCatColor = stateCat.isComplete and COLOR_COMPLETED or C_BLACK
                local targetTrans = stateCat.isComplete and 0.25 or 0.08
                if catData.row.BackgroundColor3 ~= targetCatColor and catData.row.BackgroundColor3 ~= C_CARD_HOVER then
                    Tween(catData.row, TWEEN_FAST, {BackgroundColor3 = targetCatColor, BackgroundTransparency = targetTrans})
                end
                if catData.stroke then
                    local targetStrokeColor = stateCat.isComplete and COLOR_COMPLETED_GLOW or C_PURPLE
                    if catData.stroke.Color ~= targetStrokeColor then
                        Tween(catData.stroke, TWEEN_FAST, {Color = targetStrokeColor})
                    end
                end
            end
        end
        if openCategoryName and libraryState[openCategoryName] then
            for seriesName, sUIData in pairs(bookPageRows) do
                local stateSeries = libraryState[openCategoryName].series[seriesName]
                if stateSeries then
                    local numTxt = tostring(stateSeries.count)
                    if sUIData.countLabel.Text ~= numTxt then sUIData.countLabel.Text = numTxt end
                    local targetColor = stateSeries.isComplete and COLOR_COMPLETED
                        or ((selectedItem == openCategoryName .. "|" .. seriesName) and COLOR_SERIES_SELECT or COLOR_SERIES_IDLE)
                    local targetTrans = stateSeries.isComplete and 0.3 or 0.15
                    local targetStrokeColor = stateSeries.isComplete and COLOR_COMPLETED_GLOW or C_PURPLE_DIM
                    local targetStrokeTrans = stateSeries.isComplete and 0.2 or 0.35
                    if sUIData.row.BackgroundColor3 ~= targetColor then
                        Tween(sUIData.row, TWEEN_FAST, {BackgroundColor3 = targetColor, BackgroundTransparency = targetTrans})
                    end
                    local rowStroke = sUIData.row:FindFirstChildOfClass("UIStroke")
                    if rowStroke then
                        Tween(rowStroke, TWEEN_FAST, {Color = targetStrokeColor, Transparency = targetStrokeTrans})
                    end
                end
            end
        end
    end
end)

-- ════════════════════════════════════════════════════════════════
--  SISTEMA DE ARRASTRE ULTRA (Panel Principal) - CORREGIDO
-- ════════════════════════════════════════════════════════════════
local drag = {
    active = false,
    connChanged = nil,
    connEnded = nil,
    startInputPos = nil,
    startPanelPos = nil,
    dragOffset = nil
}

local function stopDrag()
    if not drag.active then return end
    drag.active = false
    if drag.connChanged then drag.connChanged:Disconnect(); drag.connChanged = nil end
    if drag.connEnded then drag.connEnded:Disconnect(); drag.connEnded = nil end
    -- Snap con animación suave
    local finalX = math.clamp(panel.AbsolutePosition.X, 0, camera.ViewportSize.X - panel.AbsoluteSize.X)
    local finalY = math.clamp(panel.AbsolutePosition.Y, 0, camera.ViewportSize.Y - panel.AbsoluteSize.Y)
    Tween(panel, TWEEN_FAST, {
        Position = UDim2.new(0, finalX, 0, finalY)
    })
end

local function onDragChanged(input)
    if not drag.active then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        local newX = input.Position.X - drag.dragOffset.X
        local newY = input.Position.Y - drag.dragOffset.Y
        -- Clamp a pantalla sin saltos
        newX = math.clamp(newX, 0, camera.ViewportSize.X - panel.AbsoluteSize.X)
        newY = math.clamp(newY, 0, camera.ViewportSize.Y - panel.AbsoluteSize.Y)
        panel.Position = UDim2.new(0, newX, 0, newY)
    end
end

local function onDragEnded(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        stopDrag()
    end
end

titlebar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if drag.active then stopDrag() end
        drag.active = true
        drag.dragOffset = Vector2.new(
            input.Position.X - panel.AbsolutePosition.X,
            input.Position.Y - panel.AbsolutePosition.Y
        )
        drag.connChanged = UserInputService.InputChanged:Connect(onDragChanged)
        drag.connEnded = UserInputService.InputEnded:Connect(onDragEnded)
        -- Pequeño efecto de escala al agarrar
        Tween(panel, TWEEN_FAST, {Size = UDim2.new(0, PW + 2, 0, PH + 2)})
    end
end)

-- Restaurar tamaño al soltar (detectado globalmente)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if not drag.active then
            Tween(panel, TWEEN_FAST, {Size = UDim2.new(0, PW, 0, PH)})
        end
    end
end)

-- ════════════════════════════════════════════════════════════════
--  BOTÓN FLOTANTE MOSTRAR/OCULTAR - CORREGIDO Y MEJORADO
-- ════════════════════════════════════════════════════════════════
local toggleVPOffset = Vector2.new(-60, 14)

local toggle = Instance.new("ImageButton", sg)
toggle.Name = "ToggleButton"
toggle.Size = UDim2.new(0, 50, 0, 50)
toggle.Position = UDim2.new(1, toggleVPOffset.X, 0, toggleVPOffset.Y)
toggle.BackgroundColor3 = C_BLACK
toggle.BackgroundTransparency = 0.15
toggle.BorderSizePixel = 0
toggle.Image = LOGO_IMAGE
toggle.ZIndex = 50

toggle.AutoButtonColor = false
local toggleCorner = Instance.new("UICorner", toggle)
toggleCorner.CornerRadius = UDim.new(0, 14)

-- Borde del toggle
local toggleStroke = Instance.new("UIStroke", toggle)
toggleStroke.Color = C_PURPLE_BRIGHT
toggleStroke.Thickness = 1.5
toggleStroke.Transparency = 0.2

-- Sombra del toggle
local toggleShadow = Instance.new("ImageLabel", toggle)
toggleShadow.Name = "Shadow"
toggleShadow.AnchorPoint = Vector2.new(0.5, 0.5)
toggleShadow.Position = UDim2.new(0.5, 0, 0.5, 3)
toggleShadow.Size = UDim2.new(1, 16, 1, 16)
toggleShadow.BackgroundTransparency = 1
toggleShadow.Image = "rbxassetid://131604521558887"
toggleShadow.ImageColor3 = Color3.fromRGB(80, 40, 140)
toggleShadow.ImageTransparency = 0.7
toggleShadow.ScaleType = Enum.ScaleType.Slice
toggleShadow.SliceCenter = Rect.new(20, 20, 80, 80)
toggleShadow.ZIndex = 49

-- Gradiente del toggle
local toggleGradient = Instance.new("UIGradient", toggle)
toggleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 28, 90)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 16, 55))
})

-- Scale para animaciones
local toggleScale = Instance.new("UIScale", toggle)
toggleScale.Scale = 1

-- Glow cuando el panel está visible
local toggleGlow = Instance.new("Frame", toggle)
toggleGlow.Name = "Glow"
toggleGlow.Size = UDim2.new(1, 8, 1, 8)
toggleGlow.Position = UDim2.new(0, -4, 0, -4)
toggleGlow.BackgroundTransparency = 1
toggleGlow.ZIndex = 48
toggleGlow.Visible = true

local toggleGlowCorner = Instance.new("UICorner", toggleGlow)
toggleGlowCorner.CornerRadius = UDim.new(0, 18)

local toggleGlowStroke = Instance.new("UIStroke", toggleGlow)
toggleGlowStroke.Color = C_PURPLE_BRIGHT
toggleGlowStroke.Thickness = 2
toggleGlowStroke.Transparency = 0.4

-- Animación pulse del glow
Tween(toggleGlowStroke, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true), {
    Transparency = 0.8,
    Thickness = 3
})

local panelVisible = true

-- Sistema de arrastre del toggle - CORREGIDO
local tDrag = {
    active = false,
    connChanged = nil,
    connEnded = nil,
    dragOffset = nil,
    hasMoved = false,
    startPos = nil,
    DRAG_THRESHOLD = 5
}

local function stopToggleDrag()
    if not tDrag.active then return end
    tDrag.active = false
    if tDrag.connChanged then tDrag.connChanged:Disconnect(); tDrag.connChanged = nil end
    if tDrag.connEnded then tDrag.connEnded:Disconnect(); tDrag.connEnded = nil end
end

local function onToggleDragChanged(input)
    if not tDrag.active then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        local currentPos = Vector2.new(input.Position.X, input.Position.Y)
        if (currentPos - tDrag.startPos).Magnitude > tDrag.DRAG_THRESHOLD then
            tDrag.hasMoved = true
        end
        local newX = input.Position.X - tDrag.dragOffset.X
        local newY = input.Position.Y - tDrag.dragOffset.Y
        -- Clamp a pantalla
        newX = math.clamp(newX, 0, camera.ViewportSize.X - toggle.AbsoluteSize.X)
        newY = math.clamp(newY, 0, camera.ViewportSize.Y - toggle.AbsoluteSize.Y)
        toggle.Position = UDim2.new(0, newX, 0, newY)
        -- Guardar offset relativo
        toggleVPOffset = Vector2.new(newX - camera.ViewportSize.X, newY)
    end
end

local function onToggleDragEnded(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        stopToggleDrag()
        Tween(toggleScale, TWEEN_POP, {Scale = 1})
        if not tDrag.hasMoved then
            -- Es un clic, toggle visibilidad
            panelVisible = not panelVisible
            if panelVisible then
                panel.Visible = true
                Tween(panel, TWEEN_POP, {Size = UDim2.new(0, PW, 0, PH)})
                Tween(toggleGlowStroke, TWEEN_FAST, {Transparency = 0.4, Color = C_PURPLE_BRIGHT})
                toggleGlow.Visible = true
            else
                local t = TweenService:Create(panel, TWEEN_FAST, {Size = UDim2.new(0, PW * 0.7, 0, PH * 0.7)})
                t:Play()
                t.Completed:Connect(function()
                    if not panelVisible then
                        panel.Visible = false
                        panel.Size = UDim2.new(0, PW, 0, PH)
                    end
                end)
                Tween(toggleGlowStroke, TWEEN_FAST, {Transparency = 0.85, Color = C_GRAY})
                toggleGlow.Visible = false
            end
        end
    end
end

toggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if tDrag.active then stopToggleDrag() end
        tDrag.active = true
        tDrag.hasMoved = false
        tDrag.startPos = Vector2.new(input.Position.X, input.Position.Y)
        tDrag.dragOffset = Vector2.new(
            input.Position.X - toggle.AbsolutePosition.X,
            input.Position.Y - toggle.AbsolutePosition.Y
        )
        tDrag.connChanged = UserInputService.InputChanged:Connect(onToggleDragChanged)
        tDrag.connEnded = UserInputService.InputEnded:Connect(onToggleDragEnded)
        Tween(toggleScale, TWEEN_FAST, {Scale = 0.9})
    end
end)

-- Hover del toggle
toggle.MouseEnter:Connect(function()
    Tween(toggleScale, TWEEN_FAST, {Scale = 1.08})
    Tween(toggleStroke, TWEEN_FAST, {Transparency = 0, Color = C_PURPLE_BRIGHT})
end)
toggle.MouseLeave:Connect(function()
    if not tDrag.active then
        Tween(toggleScale, TWEEN_FAST, {Scale = 1})
        Tween(toggleStroke, TWEEN_FAST, {Transparency = 0.2, Color = C_PURPLE_BRIGHT})
    end
end)

-- ── RESPONSIVE: Re-adaptación en cambio de resolución ───────────
camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    PW, PH, DEV = computePanelSize()
    if panelVisible then
        panel.Size = UDim2.new(0, PW, 0, PH)
    end
    -- Asegurar que no quede fuera de pantalla
    local absX = panel.AbsolutePosition.X
    local absY = panel.AbsolutePosition.Y
    local clampedX = math.clamp(absX, 0, camera.ViewportSize.X - PW)
    local clampedY = math.clamp(absY, 0, camera.ViewportSize.Y - PH)
    if absX ~= clampedX or absY ~= clampedY then
        panel.Position = UDim2.new(0, clampedX, 0, clampedY)
    end
    -- Reposicionar toggle
    local newTX = math.clamp(camera.ViewportSize.X + toggleVPOffset.X, 0, camera.ViewportSize.X - 50)
    local newTY = math.clamp(toggleVPOffset.Y, 0, camera.ViewportSize.Y - 50)
    toggle.Position = UDim2.new(0, newTX, 0, newTY)
end)

-- ── ANIMACIÓN DE ENTRADA INICIAL ────────────────────────────────
task.spawn(function()
    panel.Visible = false
    task.wait(0.3)
    panel.Position = UDim2.new(0.5, -PW/2, 0.55, -PH/2)
    panel.Size = UDim2.new(0, PW * 0.85, 0, PH * 0.85)
    panel.BackgroundTransparency = 0.3
    panel.Visible = true

    Tween(panel, TWEEN_BOUNCE, {
        Position = UDim2.new(0.5, -PW/2, 0.5, -PH/2),
        Size = UDim2.new(0, PW, 0, PH),
        BackgroundTransparency = 0.06
    })

    -- Toggle entrada
    toggle.Position = UDim2.new(1, -40, 0, -60)
    task.wait(0.2)
    Tween(toggle, TWEEN_BOUNCE, {
        Position = UDim2.new(1, toggleVPOffset.X, 0, toggleVPOffset.Y)
    })
end)

-- ── CHARACTER ADDED ─────────────────────────────────────────────
Players.LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if not isRunning and currentFilter then ApplyFilter(currentFilter) end
end)

print("KIMIKO HUB ULTRA cargado - Auto Farm + ESP + UI Ultra v2.0")
