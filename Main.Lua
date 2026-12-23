


local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Packages.Remotes)
local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

local MAX_SLOTS = 500
local START_SLOT = 26
local OUTFITS_FILE = "Skins.json"
local GITHUB_TOKEN = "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"
local GITHUB_OWNER = "XuungMath20"
local GITHUB_REPO = "testeskin"
local GITHUB_BRANCH = "main"

local function getRequestFunction()
    if syn and syn.request then return syn.request end
    if http and http.request then return http.request end
    if request then return request end
    if http_request then return http_request end
    return nil
end
local requestFunc = getRequestFunction()

local function encodeB64(str)
    if syn and syn.crypt and syn.crypt.base64 then return syn.crypt.base64.encode(str) end
    if crypt and crypt.base64 then return crypt.base64.encode(str) end
    if base64 and base64.encode then return base64.encode(str) end
    if syn and syn.base64_encode then return syn.base64_encode(str) end
    if syn and syn.crypt and syn.crypt.base64_encode then return syn.crypt.base64_encode(str) end
    local buffer = buffer.fromstring(str)
    local encoded = HttpService:JSONEncode(buffer)
    return string.sub(encoded, 34, -3)
end

local function decodeB64(b64)
    if syn and syn.crypt and syn.crypt.base64 then return syn.crypt.base64.decode(b64) end
    if crypt and crypt.base64 then return crypt.base64.decode(b64) end
    if base64 and base64.decode then return base64.decode(b64) end
    if syn and syn.base64_decode then return syn.base64_decode(b64) end
    if syn and syn.crypt and syn.crypt.base64_decode then return syn.crypt.base64_decode(b64) end
    local cleanB64 = string.gsub(b64, "%s+", "")
    local fakeJson = string.format('{"m":null,"t":"buffer","base64":"%s"}', cleanB64)
    local buffer = HttpService:JSONDecode(fakeJson)
    return buffer.tostring(buffer)
end

local function loadFromFile()
    if not requestFunc then return {} end
    local url = string.format("https://api.github.com/repos/%s/%s/contents/%s?ref=%s", GITHUB_OWNER, GITHUB_REPO, OUTFITS_FILE, GITHUB_BRANCH)
    local response = requestFunc({
        Url = url,
        Method = "GET",
        Headers = { ["Authorization"] = "Bearer " .. GITHUB_TOKEN, ["Accept"] = "application/vnd.github+json" }
    })
    if response and response.StatusCode == 200 then
        local body = HttpService:JSONDecode(response.Body)
        local b64Content = string.gsub(body.content or "", "%s+", "")
        if b64Content == "" then return {} end
        local ok, decoded = pcall(decodeB64, b64Content)
        if ok and decoded then
            local ok2, data = pcall(HttpService.JSONDecode, HttpService, decoded)
            if ok2 and type(data) == "table" then
                return data
            end
        end
    end
    return {}
end

local function saveToFile()
    if not requestFunc then return end
    local url = string.format("https://api.github.com/repos/%s/%s/contents/%s", GITHUB_OWNER, GITHUB_REPO, OUTFITS_FILE)
    local jsonString = HttpService:JSONEncode(outfitsData)
    local ok, base64Content = pcall(encodeB64, jsonString)
    if not ok then return end
    
    local getResponse = requestFunc({
        Url = url .. "?ref=" .. GITHUB_BRANCH,
        Method = "GET",
        Headers = { ["Authorization"] = "Bearer " .. GITHUB_TOKEN, ["Accept"] = "application/vnd.github+json" }
    })
    local sha = nil
    if getResponse and getResponse.StatusCode == 200 then
        local body = HttpService:JSONDecode(getResponse.Body)
        sha = body.sha
    end
    
    local bodyPayload = {
        message = "Atualizando outfits",
        content = base64Content,
        branch = GITHUB_BRANCH
    }
    if sha then bodyPayload.sha = sha end
    
    requestFunc({
        Url = url,
        Method = "PUT",
        Headers = { ["Authorization"] = "Bearer " .. GITHUB_TOKEN, ["Accept"] = "application/vnd.github+json" },
        Body = HttpService:JSONEncode(bodyPayload)
    })
end
local player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local equipbombAtivo = false
local equipbombQuantidade = 50
local equipbombPosicao = nil
local firebombAtivo = false
local firebombThread = nil
local rgbNomeAtivo = false
local rgbBioAtivo = false
local rgbCasaAtivo = false
local rgbCarroAtivo = false
local rgbBikeAtivo = false
local rgbRadioAtivo = false
local autorejoinActive = false
local autorejoinConn = nil
local antiPropActive = false
local antiPropThread = nil
local banghdAtivo = false
local banghdTarget = nil
local bnghonn = nil
local cbAtivo = false
local cbTarget = nil
local cbConn = nil
local lhcAtivo = false
local lhcTarget = nil
local lhcConn = nil
local scAtivo = false
local scTarget = nil
local scConn = nil

_G.CmdHelpAtivo = false
_G.CmdHelpConns = {}
_G.CmdHelpListener = nil
_G.TextChatService = game:GetService("TextChatService")

_G.scAtivo = false
_G.scTarget = nil
_G.scConn = nil

_G.grudado = nil
_G.grudarConn = nil

_G.susConn = nil
_G.susAnim = nil
_G.susAnimInst = nil
_G.susDiedConn = nil

_G.headSitConn = nil

_G.noclippingConn = nil
_G.noclippingActive = false

_G.antiSitConn = nil
_G.antiSitActive = false

_G.antiCrashActive = false
_G.antiVoidActive = false

_G.antiColisaoConn = nil
_G.antiColisaoParts = {}
_G.antiColisaoActive = false

local ShieldAtivo = false
local ShieldRemote = false
local ShieldBall = nil
local ShieldLoop = nil
local player = Player
local locations = {
    salaobeleza = Vector3.new(-76, 4, -123),
    sofa = Vector3.new(-82, 22, -128),
    doceria = Vector3.new(-125, 6, -120),
    jogos = Vector3.new(-172, 1, -126),
    delegacia = Vector3.new(-121, 4, 31),
    hospital = Vector3.new(-293, 4, 40),
    banco = Vector3.new(-358, 25, -143),
    bombeiros = Vector3.new(-469, 6, -122),
    cemiterio = Vector3.new(-486, 7, 56),
    escola = Vector3.new(-315, 6, 211),
    creche = Vector3.new(-157, 4, 125),
    caixas = Vector3.new(-162, 4, 268),
    lanches = Vector3.new(-169, 20, 291),
    livraria = Vector3.new(-129, 4, 259),
    celulares = Vector3.new(-127, 21, 253),
    coffes = Vector3.new(-96, 5, 250),
    veterinario = Vector3.new(-100, 22, 262),
    dentista = Vector3.new(-53, 20, 268),
    novobanco = Vector3.new(3, 4, 257),
    hotel = Vector3.new(199, 2, 182),
    hamburgueria = Vector3.new(156, 8, 39),
    aeroporto = Vector3.new(317, 7, 40),
    shopping = Vector3.new(165, 5, -158),
    ap1 = Vector3.new(-35, 20, -126),
    ap2 = Vector3.new(-34, 37, -136),
    igreja = Vector3.new(-64, 37, -192),
    praiaazul = Vector3.new(70, 8, -1433),
    abandonada = Vector3.new(1044, 8, 54),
    maquinas = Vector3.new(235, 4, 813),
    praianormal = Vector3.new(-218, 1, 760),
    iate = Vector3.new(-125, 33, 856),
    cabana = Vector3.new(-249, 6, 1078),
    praiavermelho = Vector3.new(15, 4, 1460),
    drones = Vector3.new(-680, 252, 762),
    fazenda1 = Vector3.new(-851, 6, -57),
    fazenda2 = Vector3.new(-863, 6, -375),
    spawn2 = Vector3.new(-13, 6, -17),
    montanha = Vector3.new(-580, 1, 1026),
    posto = Vector3.new(133, 2, -338),
    roupas = Vector3.new(-39, 2, 255),
    morro = Vector3.new(-348.64, 65.94, -458.08),
    spawn = Vector3.new(-26.17, 3.48, -0.93),
    prefeitura = Vector3.new(-354.65, 7.32, -102.16),
    fazenda = Vector3.new(-766.41, 2.92, -61.10),
    mercado = Vector3.new(16.31, 3.32, -107.07),
    mar1 = Vector3.new(55.69, 2.94, -1403.60),
    mar2 = Vector3.new(42.39, 2.94, 1336.14)
}

local function teleportToLocation(pos)
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local root = char.HumanoidRootPart
        local hum = char:FindFirstChildOfClass("Humanoid")
        pcall(function()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Physics)
                hum.WalkSpeed = 0
            end
            root.Anchored = true
            root.CFrame = CFrame.new(pos)
            task.wait(0.4)
            root.Anchored = false
            if hum then
                hum.WalkSpeed = 16
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
    end
end
local function findPlayer(query)
    if not query then return nil end
    query = query:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and (p.Name:lower():sub(1, #query) == query or p.DisplayName:lower():sub(1, #query) == query) then
            return p
        end
    end
    return nil
end

for _, n in ipairs({ "CommandsGui", "CmdbarGui", "RainlightToggle" }) do
    local old = PlayerGui:FindFirstChild(n)
    if old then old:Destroy() end
end

local C = {
    Header = Color3.fromRGB(8, 8, 10),
    HeaderDark = Color3.fromRGB(0, 0, 0),
    Background = Color3.fromRGB(15, 15, 18),
    Secondary = Color3.fromRGB(22, 22, 26),
    Row = Color3.fromRGB(18, 18, 21),
    RowAlt = Color3.fromRGB(24, 24, 28),
    Input = Color3.fromRGB(5, 5, 7),
    Accent = Color3.fromRGB(255, 255, 255),
    Border = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(240, 240, 245),
    Muted = Color3.fromRGB(150, 150, 160),
    Neon = Color3.fromRGB(255, 255, 255)
}

local CmdColors = {
    Header = Color3.fromRGB(8, 8, 10),
    HeaderDark = Color3.fromRGB(0, 0, 0),
    Background = Color3.fromRGB(12, 12, 15),
    Input = Color3.fromRGB(4, 4, 6),
    Button = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(245, 245, 250),
    Muted = Color3.fromRGB(150, 155, 170),
    Border = Color3.fromRGB(255, 255, 255)
}

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for property, value in pairs(props) do
        obj[property] = value
    end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        obj.AutoLocalize = false
    end
    obj.Parent = parent
    return obj
end

local NeonStrokes = {}

local function RegisterNeon(stroke, baseThickness, minT, maxT)
    table.insert(NeonStrokes, {
        Stroke = stroke,
        Base = baseThickness,
        Min = minT,
        Max = maxT
    })
end

local neonClock = 0
RunService.RenderStepped:Connect(function(dt)
    neonClock += dt
    local pulse = (math.sin(neonClock * 2.2) + 1) * 0.5
    for _, item in ipairs(NeonStrokes) do
        local t = item.Max + (item.Min - item.Max) * pulse
        item.Stroke.Transparency = t
        item.Stroke.Thickness = item.Base + pulse * 0.8
        item.Stroke.Color = Color3.fromRGB(
            200 + 55 * pulse,
            220 + 35 * pulse,
            255
        )
    end
end)

local function NeonStroke(parent, thickness)
    local s = Create("UIStroke", {
        Color = C.Neon,
        Thickness = thickness or 1.5,
        Transparency = 0.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
    RegisterNeon(s, thickness or 1.5, 0.05, 0.55)
    return s
end

local ToggleGui = Create("ScreenGui", {
    Name = "RainlightToggle",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 200
}, PlayerGui)

local ToggleButton = Create("ImageButton", {
    Name = "FloatButton",
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0.5, -24, 0, 10),
    BackgroundColor3 = Color3.fromRGB(10, 10, 12),
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    Image = "rbxassetid://6179983753",
    ImageColor3 = Color3.fromRGB(255, 255, 255),
    ScaleType = Enum.ScaleType.Fit,
    AutoButtonColor = true
}, ToggleGui)

Create("UICorner", { CornerRadius = UDim.new(1, 0) }, ToggleButton)
NeonStroke(ToggleButton, 1.5)

local CmdbarGui = Create("ScreenGui", {
    Name = "CmdbarGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    Enabled = false
}, PlayerGui)

local CmdMain = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(390, 87),
    Position = UDim2.new(0.5, -195, 0.5, -44),
    BackgroundColor3 = CmdColors.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, CmdbarGui)

Create("UICorner", { CornerRadius = UDim.new(0, 10) }, CmdMain)
NeonStroke(CmdMain, 1.5)

local CmdScale = Create("UIScale", { Scale = 1 }, CmdMain)

local function UpdateCmdScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    CmdScale.Scale = math.clamp(math.min(vp.X / 440, vp.Y / 180), 0.7, 1)
end
UpdateCmdScale()

local CmdHeader = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = CmdColors.Header,
    BorderSizePixel = 0
}, CmdMain)

Create("UICorner", { CornerRadius = UDim.new(0, 10) }, CmdHeader)

Create("TextLabel", {
    Name = "Title",
    Size = UDim2.new(1, -105, 1, 0),
    Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1,
    Text = "Cmdbar",
    TextColor3 = CmdColors.Text,
    TextSize = 17,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, CmdHeader)

local function CmdHeaderButton(name, text, size, position)
    local b = Create("TextButton", {
        Name = name,
        Size = size,
        Position = position,
        BackgroundColor3 = CmdColors.HeaderDark,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = CmdColors.Text,
        TextSize = 16,
        Font = Enum.Font.Gotham,
        AutoButtonColor = true
    }, CmdHeader)
    Create("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
    return b
end

local CmdMinimize = CmdHeaderButton("Minimize", "-", UDim2.fromOffset(25, 24), UDim2.new(1, -56, 0, 5))
local CmdClose = CmdHeaderButton("Close", "×", UDim2.fromOffset(25, 24), UDim2.new(1, -28, 0, 5))

local CmdInputFrame = Create("Frame", {
    Name = "CommandInput",
    Size = UDim2.new(1, -16, 0, 43),
    Position = UDim2.fromOffset(8, 40),
    BackgroundColor3 = CmdColors.Input,
    BorderSizePixel = 0
}, CmdMain)

Create("UICorner", { CornerRadius = UDim.new(0, 8) }, CmdInputFrame)
NeonStroke(CmdInputFrame, 1)

Create("ImageLabel", {
    Name = "SearchIcon",
    Size = UDim2.fromOffset(20, 20),
    Position = UDim2.new(0, 8, 0.5, -10),
    BackgroundTransparency = 1,
    Image = "rbxassetid://104986431790017",
    ImageColor3 = CmdColors.Text,
    ScaleType = Enum.ScaleType.Fit
}, CmdInputFrame)

local CmdInput = Create("TextBox", {
    Name = "Input",
    Size = UDim2.new(1, -115, 1, 0),
    Position = UDim2.fromOffset(35, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = ";",
    PlaceholderColor3 = CmdColors.Muted,
    TextColor3 = CmdColors.Text,
    TextSize = 15,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, CmdInputFrame)

local CmdExecute = Create("TextButton", {
    Name = "Execute",
    Size = UDim2.new(0, 95, 1, -8),
    Position = UDim2.new(1, -103, 0, 4),
    BackgroundColor3 = CmdColors.Button,
    BorderSizePixel = 0,
    Text = "Execute",
    TextColor3 = Color3.fromRGB(0, 0, 0),
    TextSize = 14,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = true
}, CmdInputFrame)

Create("UICorner", { CornerRadius = UDim.new(0, 8) }, CmdExecute)

local CommandsGui = Create("ScreenGui", {
    Name = "CommandsGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true
}, PlayerGui)

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(310, 430),
    Position = UDim2.new(0.5, -155, 0.5, -215),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, CommandsGui)

Create("UICorner", { CornerRadius = UDim.new(0, 12) }, Main)
NeonStroke(Main, 1.5)

local Scale = Create("UIScale", { Scale = 1 }, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    Scale.Scale = math.clamp(math.min(viewport.X / 340, viewport.Y / 460), 0.65, 1)
end
UpdateScale()

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = C.Header,
    BorderSizePixel = 0
}, Main)

Create("UICorner", { CornerRadius = UDim.new(0, 12) }, Header)

local function Button(parent, name, text, size, position, color)
    return Create("TextButton", {
        Name = name,
        Size = size,
        Position = position,
        BackgroundColor3 = color,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = C.Text,
        TextSize = 17,
        Font = Enum.Font.Gotham,
        AutoButtonColor = true
    }, parent)
end

local Back = Button(Header, "Back", "‹", UDim2.fromOffset(29, 29), UDim2.fromOffset(5, 4), C.HeaderDark)
Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Back)

Create("TextLabel", {
    Name = "Title",
    Size = UDim2.new(1, -125, 1, 0),
    Position = UDim2.fromOffset(46, 0),
    BackgroundTransparency = 1,
    Text = "COMMANDS",
    TextColor3 = C.Text,
    TextSize = 20,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = Button(Header, "Minimize", "-", UDim2.fromOffset(29, 29), UDim2.new(1, -69, 0, 4), C.HeaderDark)
Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Minimize)

local Close = Button(Header, "Close", "×", UDim2.fromOffset(29, 29), UDim2.new(1, -35, 0, 4), C.HeaderDark)
Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Close)

local Content = Create("Frame", {
    Name = "Content",
    Size = UDim2.new(1, 0, 1, -38),
    Position = UDim2.fromOffset(0, 38),
    BackgroundTransparency = 1
}, Main)

local Nav = Create("Frame", {
    Name = "Navigation",
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = C.HeaderDark,
    BorderSizePixel = 0
}, Content)

Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Nav)

local NavBack = Button(Nav, "Previous", "‹", UDim2.new(0, 35, 1, 0), UDim2.new(0, 0, 0, 0), C.HeaderDark)
NavBack.BackgroundTransparency = 1
NavBack.TextSize = 28

Create("TextLabel", {
    Size = UDim2.new(1, -70, 1, 0),
    Position = UDim2.fromOffset(35, 0),
    BackgroundTransparency = 1,
    Text = "COMMANDS",
    TextColor3 = C.Text,
    TextSize = 16,
    Font = Enum.Font.GothamMedium
}, Nav)

local NavNext = Button(Nav, "Next", "›", UDim2.new(0, 35, 1, 0), UDim2.new(1, -35, 0, 0), C.HeaderDark)
NavNext.BackgroundTransparency = 1
NavNext.TextSize = 28

local SearchArea = Create("Frame", {
    Name = "SearchArea",
    Size = UDim2.new(1, -16, 0, 31),
    Position = UDim2.fromOffset(8, 40),
    BackgroundColor3 = C.Secondary,
    BorderSizePixel = 0
}, Content)

Create("UICorner", { CornerRadius = UDim.new(0, 10) }, SearchArea)
NeonStroke(SearchArea, 1)

Create("ImageLabel", {
    Name = "SearchIcon",
    Size = UDim2.fromOffset(20, 20),
    Position = UDim2.fromOffset(5, 5),
    BackgroundTransparency = 1,
    Image = "rbxassetid://104986431790017",
    ScaleType = Enum.ScaleType.Fit
}, SearchArea)

local Search = Create("TextBox", {
    Name = "Search",
    Size = UDim2.new(1, -34, 1, 0),
    Position = UDim2.fromOffset(32, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Search",
    PlaceholderColor3 = C.Muted,
    TextColor3 = C.Text,
    TextSize = 14,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false
}, SearchArea)

Create("TextLabel", {
    Name = "Category",
    Size = UDim2.new(1, -16, 0, 20),
    Position = UDim2.fromOffset(8, 73),
    BackgroundTransparency = 1,
    Text = "Commands",
    TextColor3 = C.Muted,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local List = Create("ScrollingFrame", {
    Name = "CommandList",
    Size = UDim2.new(1, -2, 1, -102),
    Position = UDim2.fromOffset(1, 94),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = C.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
}, Content)

Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 1)
}, List)

local Commands = {
    { name = "Cmds1", usage = ";Cmds1", desc = "Mostra todos os comandos", exec = function(args)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end },  
        { name = "tp", usage = ";tp [local/nick] ou ;tp list", desc = "TP pra local ou jogador", exec = function(args)
        local query = args[1]
        if not query or query:lower() == "list" then
            local names = {}
            for k in pairs(locations) do
                table.insert(names, k)
            end
            table.sort(names)
            print("[TP] Locais: " .. table.concat(names, ", "))
            return
        end

        local q = query:lower()

        local pos = locations[q]
        if not pos then
            for k, v in pairs(locations) do
                if k:lower():sub(1, #q) == q then
                    pos = v
                    break
                end
            end
        end

        if pos then
            teleportToLocation(pos)
            print("[TP] Fui para o local: " .. q)
            return
        end

        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Player then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #q) == q or d:sub(1, #q) == q or n:find(q, 1, true) or d:find(q, 1, true) then
                    target = p
                    break
                end
            end
        end

        if not target or not target.Character then
            warn("[TP] Nada encontrado: " .. query)
            return
        end

        local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
        if not targetRoot then
            warn("[TP] Alvo sem HumanoidRootPart.")
            return
        end

        local myChar = Player.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end
        local hum = myChar:FindFirstChildOfClass("Humanoid")
        pcall(function()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Physics)
                hum.WalkSpeed = 0
            end
            myRoot.Anchored = true
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            task.wait(0.4)
            myRoot.Anchored = false
            if hum then
                hum.WalkSpeed = 16
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
        print("[TP] Fui para o jogador: " .. target.Name)
    end },
    { name = "emote", usage = ";emote", desc = "Ativa o Hub dos Emote", exec = function(args) loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))() end },
    { name = "rgbspeed", usage = ";rgbspeed [valor]", desc = "Velocidade do RGB", exec = function(args)
        local val = tonumber(args[1])
        if val and val > 0 then
            getgenv().rgbSpeed = val
        end
    end },
    { name = "rgbname", usage = ";rgbname on/off", desc = "RGB no nome", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbNomeAtivo then return end
            rgbNomeAtivo = true
            task.spawn(function()
                while rgbNomeAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local event = ReplicatedStorage:FindFirstChild("RE")
                    if event and event:FindFirstChild("1RPNam1eColo1r") then
                        pcall(function() event["1RPNam1eColo1r"]:FireServer("PickingRPNameColor", color) end)
                    end
                    task.wait(0.1)
                end
            end)
        elseif state == "off" then
            rgbNomeAtivo = false
        end
    end },
    { name = "rgbbio", usage = ";rgbbio on/off", desc = "RGB na bio", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbBioAtivo then return end
            rgbBioAtivo = true
            task.spawn(function()
                while rgbBioAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local event = ReplicatedStorage:FindFirstChild("RE")
                    if event and event:FindFirstChild("1RPNam1eColo1r") then
                        pcall(function() event["1RPNam1eColo1r"]:FireServer("PickingRPBioColor", color) end)
                    end
                    task.wait(0.1)
                end
            end)
        elseif state == "off" then
            rgbBioAtivo = false
        end
    end },
    { name = "rgbcasa", usage = ";rgbcasa on/off", desc = "RGB na casa", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbCasaAtivo then return end
            rgbCasaAtivo = true
            task.spawn(function()
                while rgbCasaAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local event = ReplicatedStorage:FindFirstChild("RE")
                    if event and event:FindFirstChild("1Player1sHous1e") then
                        pcall(function() event["1Player1sHous1e"]:FireServer("ColorPickHouse", color) end)
                    end
                    task.wait(0.2)
                end
            end)
        elseif state == "off" then
            rgbCasaAtivo = false
        end
    end },
    { name = "rgbcarro", usage = ";rgbcarro on/off", desc = "RGB no carro", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbCarroAtivo then return end
            rgbCarroAtivo = true
            task.spawn(function()
                while rgbCarroAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local event = ReplicatedStorage:FindFirstChild("RE")
                    if event and event:FindFirstChild("1Player1sCa1r") then
                        pcall(function() event["1Player1sCa1r"]:FireServer("PickingCarColor", color) end)
                    end
                    task.wait(0.1)
                end
            end)
        elseif state == "off" then
            rgbCarroAtivo = false
        end
    end },
    { name = "rgbbike", usage = ";rgbbike on/off", desc = "RGB na bicicleta", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbBikeAtivo then return end
            rgbBikeAtivo = true
            task.spawn(function()
                while rgbBikeAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local event = ReplicatedStorage:FindFirstChild("RE")
                    if event and event:FindFirstChild("1Player1sCa1r") then
                        pcall(function() event["1Player1sCa1r"]:FireServer("NoMotorColor", color) end)
                    end
                    task.wait(0.2)
                end
            end)
        elseif state == "off" then
            rgbBikeAtivo = false
        end
    end },
       
   
    { name = "invísivel", usage = ";invísivel", desc = "Carrega a skin invísivel", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local MAX_SLOTS = 500
    local START_SLOT = 26
    local OUTFITS_FILE = "outfits_saved.json"
    local GITHUB_TOKEN = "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"
    local GITHUB_OWNER = "XuungMath20"
    local GITHUB_REPO = "outfits-backup"
    local GITHUB_BRANCH = "main"

    local function getRequestFunction()
        if syn and syn.request then return syn.request end
        if http and http.request then return http.request end
        if request then return request end
        if http_request then return http_request end
        return nil
    end
    local requestFunc = getRequestFunction()

    local function decodeB64(b64)
        if syn and syn.crypt and syn.crypt.base64 then return syn.crypt.base64.decode(b64) end
        if crypt and crypt.base64 then return crypt.base64.decode(b64) end
        if base64 and base64.decode then return base64.decode(b64) end
        if syn and syn.base64_decode then return syn.base64_decode(b64) end
        if syn and syn.crypt and syn.crypt.base64_decode then return syn.crypt.base64_decode(b64) end
        local cleanB64 = string.gsub(b64, "%s+", "")
        local fakeJson = string.format('{"m":null,"t":"buffer","base64":"%s"}', cleanB64)
        local buffer = HttpService:JSONDecode(fakeJson)
        return buffer.tostring(buffer)
    end

    local function loadOutfitsFromGitHub()
        if not requestFunc then return {} end
        local url = string.format("https://api.github.com/repos/%s/%s/contents/%s?ref=%s", GITHUB_OWNER, GITHUB_REPO, OUTFITS_FILE, GITHUB_BRANCH)
        local response = requestFunc({
            Url = url,
            Method = "GET",
            Headers = { ["Authorization"] = "Bearer " .. GITHUB_TOKEN, ["Accept"] = "application/vnd.github+json" }
        })
        if response and response.StatusCode == 200 then
            local body = HttpService:JSONDecode(response.Body)
            local b64Content = string.gsub(body.content or "", "%s+", "")
            if b64Content == "" then return {} end
            local ok, decoded = pcall(decodeB64, b64Content)
            if ok and decoded then
                local ok2, data = pcall(HttpService.JSONDecode, HttpService, decoded)
                if ok2 and type(data) == "table" then
                    return data
                end
            end
        end
        return {}
    end

    local outfitsData = loadOutfitsFromGitHub()

    local function findSlotByName(name)
        for i = START_SLOT, MAX_SLOTS do
            if outfitsData[tostring(i)] and string.lower(outfitsData[tostring(i)]) == string.lower(name) then
                return i
            end
        end
        return nil
    end

    local slot = findSlotByName("invisible")
    if not slot then
        slot = findSlotByName("Invisible")
    end

    if not slot then
        warn("[Invisible] Skin 'Invisible' não encontrada no backup do GitHub.")
        return
    end

    local okLoad = pcall(function()
        Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
    end)
    
    if okLoad then
        print("[Invisible] Skin carregada com sucesso!")
    end
end },{ name = "SaveSkin", usage = ";SaveSkin [nome]", desc = "Salva a skin atual localmente", exec = function(args)
    local skinName = table.concat(args, " ")
    if skinName == "" then return end

    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Remotes, AvatarEditorRequests
    pcall(function()
        Remotes = require(ReplicatedStorage.Packages.Remotes)
        AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)
    end)
    if not Remotes or not AvatarEditorRequests then return end

    local START_SLOT = 26
    local MAX_SLOTS = 500
    local LOCAL_FILE = "skins_local.json"

    local outfitsData = {}
    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local usedSlots = {}
    for slotKey, _ in pairs(outfitsData) do
        local n = tonumber(slotKey)
        if n then usedSlots[n] = true end
    end

    local freeSlot = nil
    for i = START_SLOT, MAX_SLOTS do
        if not usedSlots[i] then freeSlot = i break end
    end
    if not freeSlot then return end

    local okSave, saveResult = pcall(function()
        return Remotes.invokeServer(AvatarEditorRequests.SAVE_OUTFIT, freeSlot, skinName)
    end)
    if not okSave or not saveResult then return end

    outfitsData[tostring(freeSlot)] = skinName
    local jsonString = HttpService:JSONEncode(outfitsData)

    if writefile then
        pcall(function() writefile(LOCAL_FILE, jsonString) end)
    end
end },

{ name = "LoadSkin", usage = ";LoadSkin [nome]", desc = "Carrega uma skin salva", exec = function(args)
    local skinName = table.concat(args, " ")
    if skinName == "" then return end

    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Remotes, AvatarEditorRequests
    pcall(function()
        Remotes = require(ReplicatedStorage.Packages.Remotes)
        AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)
    end)
    if not Remotes or not AvatarEditorRequests then return end

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    if next(outfitsData) == nil then
        local RAW = "https://raw.githubusercontent.com/XuungMath20/testeskin/main/Skins.json"
        local ok, raw = pcall(function() return game:HttpGet(RAW, true) end)
        if ok and raw and #raw > 20 and not raw:find("404") then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    if next(outfitsData) == nil then return end

    local lowerName = string.lower(skinName)
    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == lowerName then
            slot = tonumber(slotKey)
            break
        end
    end

    if not slot then return end

    pcall(function()
        Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
    end)
end },
    { name = "AntExploiters", usage = ";AntExploiters on/off", desc = "Ativa/desativa todos os anti-exploiters", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local lp = Players.LocalPlayer

    if not _G.__AntExploiters then
        _G.__AntExploiters = {
            active = false,
            collision = { list = {}, conn = nil },
            antiSit1 = { conn = nil },
            antiSit2 = { active = false },
            doors = { saved = {} },
            banana = { conns = {}, thread = nil, cfg = nil }
        }
    end

    local S = _G.__AntExploiters

    if state == "on" then
        if S.active then return end
        S.active = true

        pcall(function()
            local humanoid = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            end
            local char = lp.Character
            if char then
                local desc = char.DescendantAdded
                S.antiSit1.charConn = desc:Connect(function()
                    local h = char:FindFirstChildOfClass("Humanoid")
                    if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
                end)
            end
            S.antiSit1.conn = lp.CharacterAdded:Connect(function(c)
                local h = c:WaitForChild("Humanoid")
                h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            end)
        end)

        pcall(function()
            for _, d in ipairs(Workspace:GetDescendants()) do
                if d:IsA("BasePart") and not d.Anchored and not S.collision.list[d] then
                    S.collision.list[d] = true
                    d.CanCollide = false
                end
            end
            S.collision.conn = Workspace.DescendantAdded:Connect(function(d)
                if d:IsA("BasePart") and not d.Anchored and not S.collision.list[d] then
                    S.collision.list[d] = true
                    d.CanCollide = false
                end
            end)
        end)

        pcall(function()
            Workspace.FallenPartsDestroyHeight = 0/0
        end)

        task.spawn(function()
            S.antiSit2.active = true
            while S.antiSit2.active do
                if lp.Character then
                    local h = lp.Character:FindFirstChildOfClass("Humanoid")
                    if h then
                        h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                        if h:GetState() == Enum.HumanoidStateType.Seated then
                            h:ChangeState(Enum.HumanoidStateType.GettingUp)
                        end
                    end
                end
                task.wait(0.05)
            end
        end)

        pcall(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("door") then
                    local data = {
                        door = obj,
                        t = obj.Transparency,
                        c = obj.CanCollide,
                        s = obj.CastShadow
                    }
                    obj.Transparency = 1
                    obj.CanCollide = false
                    obj.CastShadow = false
                    for _, ch in ipairs(obj:GetChildren()) do
                        if ch:IsA("BasePart") then
                            ch.Transparency = 1
                            ch.CanCollide = false
                        elseif ch:IsA("SurfaceGui") or ch:IsA("BillboardGui") then
                            ch.Enabled = false
                        end
                    end
                    table.insert(S.doors.saved, data)
                end
            end
        end)

        task.spawn(function()
            local player = lp
            local playerName = player.Name
            local cfg = {
                BLOCK_OTHERS_ONLY = true,
                ALLOW_SELF = true,
                REMOVE_EXISTING = true,
                PREVENT_NEW = true,
                SWEEP_INTERVAL = 5,
            }
            S.banana.cfg = cfg
            local cache = {}
            local function isBanana(i)
                if not i or not i.Name then return false end
                if string.find(i.Name, "Banana") or string.find(i.Name, "banana") then return true end
                return i:HasTag("Minions2026_BananaPeel")
            end
            local function fromMe(i)
                if i.Name and string.find(i.Name, playerName) then return true end
                local ch = player.Character
                if ch and i:IsDescendantOf(ch) then return true end
                local bp = player:FindFirstChild("Backpack")
                if bp and i:IsDescendantOf(bp) then return true end
                return false
            end
            local function kill(i)
                if not i or not i.Parent or cache[i] or not isBanana(i) or fromMe(i) then return end
                cache[i] = true
                pcall(function() i:Destroy() end)
            end
            local function sweep()
                for _, d in ipairs(Workspace:GetChildren()) do
                    kill(d)
                    for _, c in ipairs(d:GetChildren()) do kill(c) end
                end
            end
            sweep()
            table.insert(S.banana.conns, Workspace.ChildAdded:Connect(function(c)
                task.defer(function() kill(c) end)
            end))
            table.insert(S.banana.conns, Players.PlayerAdded:Connect(function(p)
                if p == player then return end
                table.insert(S.banana.conns, p.CharacterAdded:Connect(function(c)
                    table.insert(S.banana.conns, c.ChildAdded:Connect(function(ch)
                        task.defer(function() kill(ch) end)
                    end))
                end))
            end))
            S.banana.thread = task.spawn(function()
                while S.banana.cfg and S.banana.cfg.PREVENT_NEW do
                    task.wait(cfg.SWEEP_INTERVAL)
                    sweep()
                end
            end)
        end)

        print("[antExploiters] Ativado: Anti Collision, Anti Sit 1/2, Anti Void, Ant Doors, Ant Banana")
    elseif state == "off" then
        if not S.active then return end
        S.active = false

        pcall(function()
            if S.antiSit1.conn then S.antiSit1.conn:Disconnect() S.antiSit1.conn = nil end
            if S.antiSit1.charConn then S.antiSit1.charConn:Disconnect() S.antiSit1.charConn = nil end
            local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
        end)

        pcall(function()
            if S.collision.conn then S.collision.conn:Disconnect() S.collision.conn = nil end
            for d in pairs(S.collision.list) do
                if d and d.Parent then d.CanCollide = true end
            end
            S.collision.list = {}
        end)

        pcall(function()
            Workspace.FallenPartsDestroyHeight = -500
        end)

        S.antiSit2.active = false

        pcall(function()
            for _, data in ipairs(S.doors.saved) do
                if data.door and data.door.Parent then
                    data.door.Transparency = data.t
                    data.door.CanCollide = data.c
                    data.door.CastShadow = data.s
                    for _, ch in ipairs(data.door:GetChildren()) do
                        if ch:IsA("BasePart") then
                            ch.Transparency = 0
                            ch.CanCollide = true
                        elseif ch:IsA("SurfaceGui") or ch:IsA("BillboardGui") then
                            ch.Enabled = true
                        end
                    end
                end
            end
            S.doors.saved = {}
        end)

        pcall(function()
            if S.banana.cfg then S.banana.cfg.PREVENT_NEW = false end
            for _, c in ipairs(S.banana.conns) do pcall(function() c:Disconnect() end) end
            S.banana.conns = {}
            if S.banana.thread then pcall(function() task.cancel(S.banana.thread) end) S.banana.thread = nil end
            S.banana.cfg = nil
        end)

        print("[antExploiters] Desativado")
    end
end },
    { name = "rgbradio", usage = ";rgbradio on/off", desc = "RGB no radio", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if rgbRadioAtivo then return end
            rgbRadioAtivo = true
            task.spawn(function()
                while rgbRadioAtivo do
                    local color = Color3.fromHSV((tick() * (getgenv().rgbSpeed or 3) % 5) / 5, 1, 1)
                    local gui = player:FindFirstChild("PlayerGui")
                    if gui then
                        local toolGui = gui:FindFirstChild("ToolGui")
                        if toolGui then
                            local settings = toolGui:FindFirstChild("ToolSettings")
                            if settings then
                                local props = settings:FindFirstChild("Settings")
                                if props then
                                    local propsColor = props:FindFirstChild("PropsColor")
                                    if propsColor and propsColor:FindFirstChild("SetColor") then
                                        pcall(function() propsColor.SetColor:FireServer(color) end)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        elseif state == "off" then
            rgbRadioAtivo = false
        end
    end },
    { name = "addname", usage = ";addname [nome]", desc = "Adiciona um nome RP", exec = function(args)
        local nome = table.concat(args, " ")
        if nome == "" then return end
        local function toUnicode(text)
            local result = ""
            for i = 1, #text do
                local char = text:sub(i, i)
                result = result .. "\210\137" .. char
            end
            return result
        end
        local remote = ReplicatedStorage.RE:FindFirstChild("1RPNam1eTex1t")
        if remote then remote:FireServer("RolePlayName", toUnicode(nome)) end
    end },
    { name = "addbio", usage = ";addbio [texto]", desc = "Adiciona uma bio RP", exec = function(args)
        local bio = table.concat(args, " ")
        if bio == "" then return end
        local function toUnicode(text)
            local result = ""
            for i = 1, #text do
                local char = text:sub(i, i)
                result = result .. "\210\137" .. char
            end
            return result
        end
        local remote = ReplicatedStorage.RE:FindFirstChild("1RPNam1eTex1t")
        if remote then remote:FireServer("RolePlayBio", toUnicode(bio)) end
    end },
    { name = "relogar", usage = ";relogar", desc = "Reconecta ao servidor atual", exec = function(args)
        local PlaceId = game.PlaceId
        local JobId = game.JobId
        if #Players:GetPlayers() <= 1 then
            Players.LocalPlayer:Kick("Rejoining...")
            task.wait()
            TeleportService:Teleport(PlaceId, Players.LocalPlayer)
        else
            TeleportService:TeleportToPlaceInstance(PlaceId, JobId, Players.LocalPlayer)
        end
    end },
    { name = "autorejoin", usage = ";autorejoin on/off", desc = "Auto reconecta quando cair do servidor", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if autorejoinConn then autorejoinConn:Disconnect() end
            autorejoinActive = true
            autorejoinConn = GuiService.ErrorMessageChanged:Connect(function()
                if autorejoinActive then
                    local PlaceId = game.PlaceId
                    local JobId = game.JobId
                    if #Players:GetPlayers() <= 1 then
                        Players.LocalPlayer:Kick("Auto Rejoining...")
                        task.wait()
                        TeleportService:Teleport(PlaceId, Players.LocalPlayer)
                    else
                        TeleportService:TeleportToPlaceInstance(PlaceId, JobId, Players.LocalPlayer)
                    end
                end
            end)
        elseif state == "off" then
            autorejoinActive = false
            if autorejoinConn then autorejoinConn:Disconnect() autorejoinConn = nil end
        end
    end },
        {
        name = "prop",
        usage = ";prop [nome] [quantidade]",
        desc = "Coloca props no chão na sua frente",
        exec = function(args)
            if not args[1] then return end
            
            local propName = args[1]:lower()
            local quantity = tonumber(args[2]) or 15
            if quantity < 1 then quantity = 1 end
            if quantity > 15 then quantity = 15 end
            
            local propOptions = {
                ["luzesgiratorias"] = {"RequestingPropName", "LightsSpotLightWhite", "Lights"},
                ["postedeluz"] = {"RequestingPropName", "SoccerLights", "Lights"},
                ["pilares"] = {"RequestingPropName", "WoodRome", "WoodWall"},
                ["pufffofinho"] = {"RequestingPropName", "GirlyBeanBagPink", "Girly"},
                ["casadelixo"] = {"RequestingPropName", "BigGunBunker", "Big"},
                ["banheiro"] = {"RequestingPropName", "BigOutToilet", "Big"},
                ["cadeiramadeira"] = {"RequestingPropName", "FurnitureChairBrown", "Furniture"},
                ["cadeirarico"] = {"RequestingPropName", "FurnitureRockingChair", "Furniture"},
                ["vaso"] = {"RequestingPropName", "FurnitureToilet", "Furniture"},
                ["puffbranco"] = {"RequestingPropName", "FurnitureBeanBag", "Furniture"},
                ["rede"] = {"RequestingPropName", "Hammock", "Furniture"},
                ["balanco1"] = {"RequestingPropName", "SingleTireSwing", "Furniture"},
                ["balanco2"] = {"RequestingPropName", "SharedTireSwing", "Furniture"},
                ["sofa"] = {"RequestingPropName", "FurnitureCouchBrown", "Furniture"},
                ["arquibancada"] = {"RequestingPropName", "FurnitureBleachers", "Furniture"},
                ["trono"] = {"RequestingPropName", "FurnitureSilverThrone", "Furniture"},
                ["camarico"] = {"RequestingPropName", "CastleFancyBed", "Furniture"},
                ["hidrante"] = {"RequestingPropFeatureName", "Lego2026_FireHydrant", "Lego"},
                ["cone"] = {"RequestingPropName", "ConstructionConeSingle", "Construction"},
                ["barreira"] = {"RequestingPropName", "ConstructionBarBig", "Construction"},
                ["placaconstrucao"] = {"RequestingPropName", "ConstructionSign", "Construction"},
                ["cadeiraferias"] = {"RequestingPropName", "FurnitureChairWhite", "Furniture"},
                ["cadeiraalta"] = {"RequestingPropName", "WickerChair", "Furniture"},
                ["estrelabranca"] = {"RequestingPropName", "ShapeStarWhite", "Shape"},
                ["estrelaazul"] = {"RequestingPropName", "ShapeStarToothpaste", "Shape"},
                ["estrelaamarela"] = {"RequestingPropName", "ShapeStarYellow", "Shape"},
                ["lua"] = {"RequestingPropName", "ShapeMoonWhite", "Shape"},
                ["coracao"] = {"RequestingPropName", "ShapeHeartRed", "Shape"}
            }
            
            local selectedProp = propOptions[propName]
            if not selectedProp then return end
            
            pcall(function()
                local player = game:GetService("Players").LocalPlayer
                local backpack = player:WaitForChild("Backpack")
                local RE = game:GetService("ReplicatedStorage"):WaitForChild("RE")
                local ToolRemote = RE:WaitForChild("1Too1l")
                local PropRemote = RE:WaitForChild("1Clea1rTool1s")
                
                local function EquipPropMaker()
                    local character = player.Character or player.CharacterAdded:Wait()
                    local humanoid = character:WaitForChild("Humanoid")
                    ToolRemote:InvokeServer("PickingTools", "PropMaker")
                    local tool = backpack:WaitForChild("PropMaker")
                    humanoid:EquipTool(tool)
                    repeat task.wait() until character:FindFirstChild("PropMaker")
                    return character
                end
                
                local character = EquipPropMaker()
                PropRemote:FireServer(unpack(selectedProp))
                local root = character:WaitForChild("HumanoidRootPart")
                local remote = character:WaitForChild("PropMaker"):WaitForChild("Tool_PropMake")
                local color = workspace:WaitForChild("Model"):WaitForChild("001_SpawnColor"):WaitForChild("Color1")
                
                for i = 1, quantity do
                    local pos = root.Position + (root.CFrame.LookVector * 5)
                    pos = Vector3.new(pos.X, root.Position.Y - 3, pos.Z)
                    remote:FireServer(color, pos)
                    task.wait(1)
                end
            end)
        end
    },
{ name = "MuroSpawn", usage = ";MuroSpawn", desc = "Move seus props para as posições do muro no spawn", exec = function(args)
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local player = game.Players.LocalPlayer

    local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
    if not workspaceCom then return end
    local PASTA_PROPS = workspaceCom:FindFirstChild("001_TrafficCones")
    if not PASTA_PROPS then return end

    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")
    if not Remote then return end

    local posicoes = {
        {Vector3.new(18.045, 0.400, -22.760), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-40.156, 0.400, -22.575), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-54.965, 0.400, -22.538), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-70.918, 0.400, -22.502), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-32.362, 0.400, -15.062), Vector3.new(-0.000, 91.473, 0.000)},
        {Vector3.new(-21.033, 0.400, -14.971), Vector3.new(-0.000, 91.473, 0.000)},
        {Vector3.new(3.122, 0.400, -22.660), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-12.835, 0.400, -22.596), Vector3.new(-0.000, -179.743, 0.000)},
        {Vector3.new(-78.647, 0.400, 17.403), Vector3.new(-0.000, 90.614, 0.000)},
        {Vector3.new(25.604, 0.400, -14.586), Vector3.new(-0.000, 90.000, 0.000)},
        {Vector3.new(25.609, 0.400, 1.374), Vector3.new(-0.000, 90.000, 0.000)},
        {Vector3.new(25.597, 0.400, 17.257), Vector3.new(-0.000, 90.000, 0.000)},
        {Vector3.new(-78.417, 0.400, -14.343), Vector3.new(-0.000, -89.497, 0.000)},
        {Vector3.new(-78.581, 0.400, 1.563), Vector3.new(-0.000, 88.831, 0.000)}
    }

    local function encontrarEOrganizarProps()
        local todosProps = {}
        local nomeAlvo = "Prop" .. player.Name

        for _, obj in pairs(PASTA_PROPS:GetChildren()) do
            if string.find(obj.Name, nomeAlvo) then
                table.insert(todosProps, obj)
            end
        end

        table.sort(todosProps, function(a, b)
            local numA = tonumber(a.Name:match("%d+$")) or 0
            local numB = tonumber(b.Name:match("%d+$")) or 0
            return numA < numB
        end)

        return todosProps
    end

    local todosProps = encontrarEOrganizarProps()

    local function tentarSetCFrame(prop, cf)
        local setRemote = prop:FindFirstChild("SetCurrentCFrame")
        if setRemote and setRemote:IsA("RemoteFunction") then
            pcall(function() setRemote:InvokeServer(cf) end)
            return
        end
        if setRemote and setRemote:IsA("RemoteEvent") then
            pcall(function() setRemote:FireServer(cf) end)
            return
        end
        pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, cf) end)
        pcall(function() Remote:InvokeServer("SetCurrentCFrame", cf, prop) end)
        pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop.Name, cf) end)
    end

    for i = 1, math.min(#posicoes, #todosProps) do
        local prop = todosProps[i]
        local pos = posicoes[i][1]
        local rot = posicoes[i][2]

        local cf = CFrame.new(pos) * CFrame.Angles(
            math.rad(rot.X),
            math.rad(rot.Y),
            math.rad(rot.Z)
        )

        task.spawn(function()
            pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
            task.wait(0.05)
            tentarSetCFrame(prop, cf)
            task.wait(0.05)
            pcall(function() Remote:InvokeServer("EndPreview", prop) end)
        end)

        task.wait(0.1)
    end
end },
{ name = "CorpinDoVerity", usage = ";CorpinDoVerity", desc = "Monta o corpo do Verity com props", exec = function(args)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Player = Players.LocalPlayer
    local Character = Player.Character or Player.CharacterAdded:Wait()
    local Humanoid = Character:WaitForChild("Humanoid")
    
    pcall(function()
        ReplicatedStorage.RE["1Too1l"]:InvokeServer("PickingTools", "PropMaker")
    end)
    
    local Tool = Player.Backpack:WaitForChild("PropMaker", 10)
    if Tool then 
        pcall(function() Humanoid:EquipTool(Tool) end)
    end
    
    task.wait(1)
    
    local HRP = Character:WaitForChild("HumanoidRootPart")
    local RE = ReplicatedStorage.RE["1Clea1rTool1s"]
    local PropMake = workspace[Player.Name]:WaitForChild("PropMaker"):WaitForChild("Tool_PropMake")
    
    local Props = {
        {"RequestingPropName", "HalloweenPumkin2", "Halloween", 1},
        {"RequestingPropName", "Block1", "Building", 1},
        {"RequestingPropFeatureName", "FloorCushion", "Furniture", 3},
        {"RequestingPropName", "PillarSmall", "Building", 4},
        {"RequestingPropName", "CylinderPillarLarge", "Building", 6}
    }
    
    local spawned = 0
    for _, data in ipairs(Props) do
        for i = 1, data[4] do
            pcall(function()
                RE:FireServer(data[1], data[2], data[3])
            end)
            task.wait(0.5)
            
            local Model = workspace:FindFirstChild("Model")
            if Model then
                local Children = Model:GetChildren()
                local Prop = Children[#Children]
                if Prop then
                    spawned = spawned + 1
                    local Position = HRP.Position + HRP.CFrame.LookVector * 7 + HRP.CFrame.RightVector * (((spawned - 1) % 5) - 2) * 3
                    pcall(function()
                        PropMake:FireServer(Prop, Position)
                    end)
                end
            end
            task.wait(1)
        end
    end
end },
{ name = "Verity", usage = ";Verity on/off", desc = "Ativa/Desativa o Verity Engine", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LP = Players.LocalPlayer

    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    if not _G.Verity then
        _G.Verity = {
            OwnerName = LP.Name,
            petMode = false,
            rampageMode = false,
            camoMode = false,
            verityMode = false,
            wingRemoteCache = {},
            PERMANENT_PROP_LOCK = {},
            currentCFrames = {},
            lastNetworkUpdate = 0,
            lastColorUpdate = 0,
            lastValidationTime = 0,
            colorIndex = 1,
            engineActiveState = false,
            savedPositionsOnDisable = {},
            snapNextFrame = false,
            witherCurrentPos = Vector3.zero,
            lastLookAtPos = Vector3.zero,
            isMovingState = false,
            HEIGHT_IDLE_LOCK = 40,
            HEIGHT_WALK_LOCK = 25,
            HEIGHT_VERITY_LOCK = -2.5,
            currentRuntimeHeight = -2.5,
            CHASE_SPEED = 20,
            BASE_ANIM_SPEED = 0.30,
            LERP_ALPHA = 1.5,
            TIMER_TARGET_ALL = 15.0,
            TARGET_AREA = 50,
            HAND_FLY_SPEED = 80,
            GRAB_COOLDOWN = 7,
            VOID_TIME = 15,
            DEEP_VOID_Y = -9e9,
            WALK_OFFSET = 0,
            MAX_HEIGHT_THRESHOLD = 15,
            STR_FRONT_OFFSET = 8,
            PET_OFFSET = Vector3.new(0, 0, 12),
            MANUAL_ROTATION = Vector3.new(-16, 180, 0),
            AUTONOMOUS_BUFFER_RADIUS = 3.5,
            MAX_VERTICAL_SPEED = 140,
            BREATH_SPEED = 0.12,
            BREATH_HEIGHT = 0.12,
            GLITCH_CHANCE = 0.3,
            GLITCH_MAX_ROT = 1,
            verityTransitionAlpha = 0,
            rollingRotationAngle = 0,
            actualRollingSpeed = 0,
            dynamicAnimTime = 0,
            TargetPlayer = nil,
            lastTargetSwitchTime = 0,
            currentWalkWeight = 0,
            movementBlend = 0,
            multiGlitchCF = {},
            nextGlitchCheckFrame = {},
            handGrabState = {},
            lastGrabAttackTime = 0,
            COLORS = {
                AbyssGreen = Color3.fromRGB(255, 210, 0),
                DarkAbyss = Color3.fromRGB(65, 50, 5),
                Void = Color3.fromRGB(255, 210, 0),
                WarningRed = Color3.fromRGB(255, 60, 0),
                CamoDefault = Color3.fromRGB(120, 110, 80)
            },
            IdleGroup = {},
            WalkGroup1 = {},
            WalkGroup2 = {},
            HeartbeatConnection = nil,
            lastNetSync = 0,
            NET_INTERVAL = 0.025,
            COLOR_INTERVAL = 0.08,
            VALIDATION_INTERVAL = 1.2,
            LERP_SPEED = 10,
            GLITCH_MIN = 0.08,
            GLITCH_MAX = 0.20
        }
        for i = 1, 15 do
            _G.Verity.multiGlitchCF[i] = CFrame.new()
            _G.Verity.nextGlitchCheckFrame[i] = 0
        end
        _G.Verity.handGrabState[3] = { active = false, currentPos = Vector3.zero, lastTrackedCF = CFrame.new(), voidTimer = 0, isBanishActive = false }
        _G.Verity.handGrabState[4] = { active = false, currentPos = Vector3.zero, lastTrackedCF = CFrame.new(), voidTimer = 0, isBanishActive = false }
    end

    local C = _G.Verity

    local function moverProp(prop, cf)
        if not prop or not prop.Parent then return end
        local setR = prop:FindFirstChild("SetCurrentCFrame")
        if setR then
            if setR:IsA("RemoteFunction") then
                pcall(function() setR:InvokeServer(cf) end)
            else
                pcall(function() setR:FireServer(cf) end)
            end
            return
        end
        if Remote then
            pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, cf) end)
            pcall(function() Remote:InvokeServer("EndPreview", prop) end)
        end
    end

    local function mudarCor(prop, color)
        if not prop or not prop.Parent then return end
        local crR = prop:FindFirstChild("ChangePropColor")
        if crR then
            pcall(function() crR:InvokeServer(color) end)
            return
        end
        if Remote then
            pcall(function() Remote:InvokeServer("ChangePropColor", prop, color) end)
        end
    end

    local function setupGroups()
        local function getOff(base, target) return base:ToObjectSpace(target) end
        local baseRef = CFrame.new(120.64956665039062, 47.43954086303711, -62.3380126953125, -0.9988315105438232, -0.021625487133860588, -0.04331721365451813, -0.009868338704109192, 0.966853678226471, -0.25513970851898193, 0.04739895835518837, -0.25441333651542664, -0.965937077999115)
        local baseRefW1 = CFrame.new(126.49830627441406, 29.594470977783203, -92.46394348144531, -0.9998490810394287, 0.0025938472244888544, -0.017252106219530106, 0.007644623517990112, 0.9540321230888367, -0.29960694909095764, 0.015681922435760498, -0.2996933162212372, -0.9539082646369934)
        local baseRefW2 = CFrame.new(126.49830627441406, 29.594470977783203, -92.46394348144531, -0.9998514652252197, 0.0025937585160136223, -0.017252152785658836, 0.0076445965096354485, 0.9540310502052307, -0.29961007833480835, 0.015681959688663483, -0.29969653487205505, -0.953910231590271)

        C.IdleGroup[1] = getOff(baseRef, CFrame.new(120.64956665039062, 47.43954086303711, -62.3380126953125, -0.9988315105438232, -0.021625487133860588, -0.04331721365451813, -0.009868338704109192, 0.966853678226471, -0.25513970851898193, 0.04739895835518837, -0.25441333651542664, -0.965937077999115))
        C.IdleGroup[2] = getOff(baseRef, CFrame.new(120.68500518798828, 47.03154754638672, -61.574092864990234, 0.998996376991272, -0.012319700792431831, 0.04306390881538391, -0.000013122892596584279, 0.961350679397583, 0.27532726526260376, -0.044791460037231445, -0.27505069971084595, 0.9603856801986694))
        C.IdleGroup[3] = getOff(baseRef, CFrame.new(126.67286682128906, 14.04328727722168, -61.09851837158203, 0.06900809705257416, -0.9681389331817627, 0.24072611331939697, 0.9976152181625366, 0.06756940484046936, -0.014233428984880447, -0.0024867714382708073, 0.24113479256629944, 0.9704886674880981))
        C.IdleGroup[4] = getOff(baseRef, CFrame.new(113.5669937133789, 14.496644020080566, -59.124839782714844, 0.0712994933128357, 0.9913008213043213, 0.11064765602350235, -0.9941493272781372, 0.07964956760406494, -0.07295994460582733, -0.08113829046487808, -0.10479786992073059, 0.9911780953407288))
        C.IdleGroup[5] = getOff(baseRef, CFrame.new(120.71379089355469, 44.3861198425293, -61.2296142578125, 0.98240727186203, 0, -0.18675090372562408, 0, 1, 0, 0.18675090372562408, 0, 0.9824063777923584))
        C.IdleGroup[6] = getOff(baseRef, CFrame.new(120.046630859375, 29.903175354003906, -61.180877685546875, 0.06075763702392578, 0.11513201892375946, -0.991490364074707, 0.000028607435524463654, 0.9933252930641174, 0.11534685641527176, 0.9981545209884644, -0.007036857306957245, 0.06034940481185913))
        C.IdleGroup[7] = getOff(baseRef, CFrame.new(120.78498077392578, 29.8851318359375, -61.23984909057617, 0.07702977955341339, -0.06877829879522324, -0.9946557879447937, -0.00002514259540475905, 0.9976166486740112, -0.06898494809865952, 0.9970309138298035, 0.0053390879184007645, 0.07684440165758133))
        C.IdleGroup[8] = getOff(baseRef, CFrame.new(118.25951385498047, 44.634159088134766, -61.09712600708008, -0.05752766132354736, -0.19833369553089142, -0.9784463047981262, -0.06380493938922882, -0.9773316383361816, 0.20185993611812592, -0.9963029026985168, 0.07404212653636932, 0.0435698926448822))
        C.IdleGroup[9] = getOff(baseRef, CFrame.new(123.21612548828125, 44.286563873291016, -61.45082473754883, -0.06820593774318695, 0.11992166936397552, -0.9904376864433289, -0.020711660385131836, -0.9927074909210205, -0.11876999586820602, -0.9974562525749207, 0.01241290383040905, 0.07019199430942535))
        C.IdleGroup[10] = getOff(baseRef, CFrame.new(115.3191146850586, 30.09535026550293, -60.06383514404297, -0.8742965459823608, -0.12554612755775452, -0.46887898445129395, 0.08046010881662369, -0.9900954365730286, 0.11507555097341537, -0.47868093848228455, 0.06288398802280426, 0.8757346272468567))
        C.IdleGroup[11] = getOff(baseRef, CFrame.new(124.9299545288086, 29.92043113708496, -61.196922302246094, 0.46473950147628784, 0.10953525453805923, -0.8786476254463196, 0.025647558271884918, -0.9935659170150757, -0.11029602587223053, -0.885076105594635, 0.028723787516355515, -0.46455949544906616))
        C.IdleGroup[12] = getOff(baseRef, CFrame.new(121.61201477050781, 30.220687866210938, -61.414588928222656, 0.046316370368003845, 0.04518207162618637, 0.9979044795036316, 0.000010356996426708065, -0.9989765882492065, 0.045230135321617126, 0.9989268183708191, -0.002084625419229269, -0.04627080261707306))
        C.IdleGroup[13] = getOff(baseRef, CFrame.new(119.42765808105469, 30.299821853637695, -61.33236312866211, 0.048100247979164124, -0.08080373704433441, 0.9955679774284363, -0.00011639761214610189, -0.9967212677001953, -0.08089178055524826, 0.9988400936126709, 0.0037748897448182106, -0.0479513444006443))
        C.IdleGroup[14] = getOff(baseRef, CFrame.new(122.32905578613281, 0.4186230003833771, -60.64160919189453, -0.998123288154602, -0.005412478465586901, -0.06104670464992523, -0.0020048581063747406, 0.9984431266784668, -0.055743779987096786, 0.061253372579813004, -0.05551658570766449, -0.9965807199478149))
        C.IdleGroup[15] = getOff(baseRef, CFrame.new(118.22999572753906, 15.556686401367188, -61.3809700012207, -0.9938544631004333, -0.07136587053537369, 0.08466947823762894, 0.07325080037117004, -0.9971297979354858, 0.019366269931197166, 0.08304401487112045, 0.025449300184845924, 0.9962209463119507))

        C.WalkGroup1[1] = getOff(baseRefW1, CFrame.new(126.49830627441406, 29.594470977783203, -92.46394348144531, -0.9998490810394287, 0.0025938472244888544, -0.017252106219530106, 0.007644623517990112, 0.9540321230888367, -0.29960694909095764, 0.015681922435760498, -0.2996933162212372, -0.9539082646369934))
        C.WalkGroup1[2] = getOff(baseRefW1, CFrame.new(126.49246215820312, 29.275135040283203, -91.71905517578125, -0.022311288863420486, 0.017802033573389053, 0.9995925426483154, -0.3070925176143646, 0.9513811469078064, -0.023798085749149323, -0.9514171481132507, -0.30749836564064026, -0.01576201245188713))
        C.WalkGroup1[3] = getOff(baseRefW1, CFrame.new(131.03775024414062, 2.031785726547241, -103.8714828491211, -0.9985194206237793, -0.042536213994026184, -0.034046731889247894, -0.02315164916217327, -0.23442454636096954, 0.9718611240386963, -0.0493205189704895, 0.9712064862251282, 0.23308655619621277))
        C.WalkGroup1[4] = getOff(baseRefW1, CFrame.new(119.06922912597656, 0.18550749123096466, -86.95842742919922, 0.09176713228225708, 0.6149283051490784, -0.783225953578949, -0.9936701655387878, 0.0053681377321481705, -0.11220884323120117, -0.0647953450679779, 0.7885667681694031, 0.6115278005599976))
        C.WalkGroup1[5] = getOff(baseRefW1, CFrame.new(126.38916015625, 27.61347007751465, -90.03245544433594, 0.9956316351890564, 0.05551417917013168, -0.07507216185331345, 0.007379494607448578, 0.7547398805618286, 0.6559826731681824, 0.09307663142681122, -0.6536710858345032, 0.7510332465171814))
        C.WalkGroup1[6] = getOff(baseRefW1, CFrame.new(125.73442077636719, 22.751529693603516, -76.30439758300781, -0.9916914105415344, 0.10410591959953308, 0.07555291056632996, -0.036597251892089844, 0.3347315490245819, -0.9416024088859558, -0.12331625074148178, -0.9365449547767639, -0.3281416594982147))
        C.WalkGroup1[7] = getOff(baseRefW1, CFrame.new(125.51589965820312, 22.73541259765625, -76.28203582763672, -0.99981689453125, -0.012845861725509167, 0.014273214153945446, -0.017732663080096245, 0.3324262797832489, -0.9429624676704407, 0.00736838446045599, -0.9430423378944397, -0.33259326219558716))
        C.WalkGroup1[8] = getOff(baseRefW1, CFrame.new(124.04273986816406, 28.202518463134766, -90.11971282958984, 0.9430281519889832, -0.32027125358581543, -0.09013251960277557, -0.33133769035339355, -0.8794008493423462, -0.34186235070228577, 0.030226171016693115, 0.3522501289844513, -0.935416579246521))
        C.WalkGroup1[9] = getOff(baseRefW1, CFrame.new(128.30386352539062, 28.102333068847656, -89.46344757080078, 0.9608992338180542, 0.208899587392807, -0.1817515790462494, 0.25180667638778687, -0.932266116142273, 0.25975263118743896, -0.11517826467752457, -0.29536134004592896, -0.9484161138534546))
        C.WalkGroup1[10] = getOff(baseRefW1, CFrame.new(119.2117919921875, 15.249920845031738, -84.94314575195312, 0.9943095445632935, 0.017796030268073082, -0.10503261536359787, 0.028687644749879837, -0.994256854057312, 0.10311679542064667, -0.10259410738945007, -0.10554315149784088, -0.9891075491905212))
        C.WalkGroup1[11] = getOff(baseRefW1, CFrame.new(131.2987060546875, 14.502906799316406, -93.74832153320312, 0.9973878860473633, -0.027913875877857208, -0.06662031263113022, 0.020270831882953644, -0.7770786881446838, 0.629075825214386, -0.06932926923036575, -0.6287821531295776, -0.7744839191436768))
        C.WalkGroup1[12] = getOff(baseRefW1, CFrame.new(127.072998046875, 23.333717346191406, -76.7569351196289, 0.9817987680435181, 0.18005992472171783, 0.060408201068639755, 0.18935826420783997, -0.952558159828186, -0.23829339444637299, 0.01463509351015091, 0.24539482593536377, -0.9693166017532349))
        C.WalkGroup1[13] = getOff(baseRefW1, CFrame.new(124.34113311767578, 23.690364837646484, -76.7562255859375, 0.9857381582260132, -0.08913993835449219, 0.14273914694786072, -0.1324753761291504, -0.9341053366661072, 0.33151546120643616, 0.10378171503543854, -0.34569698572158813, -0.9325920939445496))
        C.WalkGroup1[14] = getOff(baseRefW1, CFrame.new(128.67425537109375, -1.330122470855713, -63.095497131347656, 0.995278537273407, 0.07170845568180084, -0.0654103010892868, -0.00692090904340148, 0.724632978439331, 0.6890980005264282, 0.09681262075901031, -0.6853917837142944, 0.7217090129852295))
        C.WalkGroup1[15] = getOff(baseRefW1, CFrame.new(122.96495819091797, 9.598209381103516, -82.35009002685547, 0.997429370880127, -0.052172236144542694, -0.0491195023059845, -0.07160086929798126, -0.6986374855041504, -0.7118854522705078, 0.0028239600360393524, 0.7135725021362305, -0.700575053691864))

        C.WalkGroup2[1] = getOff(baseRefW2, CFrame.new(126.49830627441406, 29.594470977783203, -92.46394348144531, -0.9998514652252197, 0.0025937585160136223, -0.017252152785658836, 0.0076445965096354485, 0.9540310502052307, -0.29961007833480835, 0.015681959688663483, -0.29969653487205505, -0.953910231590271))
        C.WalkGroup2[2] = getOff(baseRefW2, CFrame.new(126.53009033203125, 29.275135040283203, -91.70267486572266, -0.022311203181743622, 0.017802052199840546, 0.9995925426483154, -0.30709248781204224, 0.9513811087303161, -0.02379809319972992, -0.951417088508606, -0.30749833583831787, -0.015762098133563995))
        C.WalkGroup2[3] = getOff(baseRefW2, CFrame.new(132.22059631347656, 1.995898962020874, -90.79121398925781, -0.9985146522521973, -0.042534489184617996, -0.034049078822135925, -0.023148924112319946, -0.23452624678611755, 0.9718342423439026, -0.0493217371404171, 0.9711807370185852, 0.2331928014755249))
        C.WalkGroup2[4] = getOff(baseRefW2, CFrame.new(119.32237243652344, 1.8937989473342896, -103.31941986083984, 0.11586364358663559, 0.10886246711015701, -0.987281322479248, -0.9897393584251404, -0.07102220505475998, -0.1239846795797348, -0.08361426740884781, 0.9915185570716858, 0.09951663762331009))
        C.WalkGroup2[5] = getOff(baseRefW2, CFrame.new(126.38916015625, 27.61347007751465, -90.03245544433594, 0.9956316351890564, 0.055514223873615265, -0.07507220655679703, 0.007379494607448578, 0.7547398805618286, 0.6559826731681824, 0.09307654201984406, -0.6536710858345032, 0.7510332465171814))
        C.WalkGroup2[6] = getOff(baseRefW2, CFrame.new(125.73442077636719, 22.751529693603516, -76.30439758300781, -0.9916908740997314, 0.10410591959953308, 0.07555291056632996, -0.036597251892089844, 0.3347312808036804, -0.9416024088859558, -0.12331618368625641, -0.9365449547767639, -0.3281419277191162))
        C.WalkGroup2[7] = getOff(baseRefW2, CFrame.new(125.51589965820312, 22.73541259765625, -76.28203582763672, -0.9998155832290649, -0.01284581795334816, 0.014273129403591156, -0.017732571810483932, 0.3324250876903534, -0.9429630041122437, 0.0073683844947947025, -0.9430422186851501, -0.33259156346321106))
        C.WalkGroup2[8] = getOff(baseRefW2, CFrame.new(124.04273986816406, 28.202518463134766, -90.11971282958984, 0.9430636763572693, -0.3022449314594269, 0.13885022699832916, -0.3312376141548157, -0.8913412094116211, 0.3095170557498932, 0.030212700366973877, -0.3378865718841553, -0.9407062530517578))
        C.WalkGroup2[9] = getOff(baseRefW2, CFrame.new(128.30386352539062, 28.102333068847656, -89.46344757080078, 0.9609078168869019, 0.2764838933944702, 0.014569987542927265, 0.25177404284477234, -0.8507171869277954, -0.4613998234272003, -0.11517467349767685, 0.44703131914138794, -0.8870722651481628))
        C.WalkGroup2[10] = getOff(baseRefW2, CFrame.new(119.67819213867188, 15.331889152526855, -94.51163482666016, 0.9943045973777771, -0.03331932798027992, -0.1012267917394638, 0.028701134026050568, -0.831045925617218, 0.5554617643356323, -0.10263171046972275, -0.5552045702934265, -0.8253591060638428))
        C.WalkGroup2[11] = getOff(baseRefW2, CFrame.new(132.52810668945312, 15.628028869628906, -82.0294418334961, 0.9973894953727722, -0.021877866238355637, -0.0688156932592392, 0.020227424800395966, -0.8301950693130493, 0.5571044087409973, -0.06931855529546738, -0.557045042514801, -0.8275853395462036))
        C.WalkGroup2[12] = getOff(baseRefW2, CFrame.new(127.072998046875, 23.333717346191406, -76.7569351196289, 0.9818053841590881, 0.18467366695404053, -0.04420299455523491, 0.18932312726974487, -0.9340088367462158, 0.3029642403125763, 0.014663513749837875, -0.3058205544948578, -0.9519778490066528))
        C.WalkGroup2[13] = getOff(baseRefW2, CFrame.new(124.34113311767578, 23.690364837646484, -76.7562255859375, 0.9857377409934998, -0.15272948145866394, 0.07067477703094482, -0.13246934115886688, -0.9632024765014648, -0.23387481272220612, 0.10379339009523392, 0.22117699682712555, -0.9696969985961914))
        C.WalkGroup2[14] = getOff(baseRefW2, CFrame.new(128.68243408203125, -1.3301281929016113, -70.8410873413086, 0.995278537273407, 0.07170845568180084, -0.0654103010892868, -0.00692090904340148, 0.7246330380439758, 0.689098060131073, 0.09681262820959091, -0.6853918433189392, 0.7217090129852295))
        C.WalkGroup2[15] = getOff(baseRefW2, CFrame.new(122.27103424072266, 9.802433013916016, -74.06238555908203, 0.997429370880127, -0.05217228829860687, -0.0491195023059845, -0.07160086929798126, -0.6986383199691772, -0.7118854522705078, 0.002823973074555397, 0.7135725021362305, -0.7005746364593506))
    end

    if #C.IdleGroup == 0 then setupGroups() end

    local function ValidateAndLockProps()
        local trafficCones = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not trafficCones then return false end
        local targetName = "Prop" .. C.OwnerName
        local rawProps = {}
        for _, v in ipairs(trafficCones:GetChildren()) do
            if v.Name == targetName then table.insert(rawProps, v) end
        end
        local changed = false
        for id, storedProp in pairs(C.PERMANENT_PROP_LOCK) do
            if not storedProp or not storedProp.Parent then
                C.PERMANENT_PROP_LOCK[id] = nil
                C.currentCFrames[id] = nil
                changed = true
            end
        end
        for _, prop in ipairs(rawProps) do
            local alreadyRegistered = false
            for id, storedProp in pairs(C.PERMANENT_PROP_LOCK) do
                if storedProp == prop then alreadyRegistered = true break end
            end
            if not alreadyRegistered then
                for id = 1, #C.IdleGroup do
                    if not C.PERMANENT_PROP_LOCK[id] then
                        C.PERMANENT_PROP_LOCK[id] = prop
                        C.currentCFrames[id] = nil
                        changed = true
                        break
                    end
                end
            end
        end
        if changed then
            C.wingRemoteCache = {}
            for id = 1, #C.IdleGroup do
                if C.PERMANENT_PROP_LOCK[id] and C.PERMANENT_PROP_LOCK[id].Parent then
                    C.wingRemoteCache[id] = C.PERMANENT_PROP_LOCK[id]
                end
            end
        end
        return true
    end

    local function FindNearestPrey()
        local nearestPlayer = nil
        local shortestDistance = math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                local torso = p.Character:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and torso then
                    local dist = (C.witherCurrentPos - torso.Position).Magnitude
                    if dist < shortestDistance then
                        shortestDistance = dist
                        nearestPlayer = p
                    end
                end
            end
        end
        return nearestPlayer
    end

    local function GetGroundColor()
        local castOrigin = C.witherCurrentPos
        local castDirection = Vector3.new(0, -100, 0)
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local ignoreList = {LP.Character}
        for _, prop in pairs(C.PERMANENT_PROP_LOCK) do
            if prop then table.insert(ignoreList, prop) end
        end
        raycastParams.FilterDescendantsInstances = ignoreList
        local raycastResult = Workspace:Raycast(castOrigin, castDirection, raycastParams)
        if raycastResult and raycastResult.Instance then
            return raycastResult.Instance.Color
        end
        return C.COLORS.CamoDefault
    end

    local function getTerrorColor(t, offset)
        if not C.engineActiveState then return C.COLORS.DarkAbyss end
        if C.camoMode then return GetGroundColor()
        elseif C.rampageMode then
            local cycle = (t * 2 + (offset * 0.1)) % 1
            if cycle < 0.5 then return C.COLORS.WarningRed:Lerp(C.COLORS.Void, cycle * 2)
            else return C.COLORS.Void:Lerp(C.COLORS.WarningRed, (cycle - 0.5) * 2) end
        else
            local cycle = (t * 0.5 + (offset * 0.1)) % 1
            if cycle < 0.5 then return C.COLORS.AbyssGreen:Lerp(C.COLORS.DarkAbyss, cycle * 2)
            else return C.COLORS.DarkAbyss:Lerp(C.COLORS.Void, (cycle - 0.5) * 2) end
        end
    end

    local function getTargetTorso(player)
        if not player or not player.Character or not player.Character.Parent then return nil end
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return nil end
        return player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso")
    end

    local function ToggleVerityEngine(state)
        if state then
            C.engineActiveState = true
            C.petMode = true
            C.snapNextFrame = true
            local char = LP.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local ownerRoot = char.HumanoidRootPart
                C.witherCurrentPos = ownerRoot.Position + Vector3.new(0, C.HEIGHT_VERITY_LOCK, -C.PET_OFFSET.Z)
                C.lastLookAtPos = ownerRoot.Position
            end
            ValidateAndLockProps()
            table.clear(C.savedPositionsOnDisable)
            C.verityMode = true
        else
            C.engineActiveState = false
            C.petMode = false
            table.clear(C.savedPositionsOnDisable)
            table.clear(C.currentCFrames)
            C.rampageMode = false
            C.camoMode = false
            C.verityMode = false
            C.TargetPlayer = nil
        end
    end

    if state == "on" then
        ToggleVerityEngine(true)
    elseif state == "off" then
        ToggleVerityEngine(false)
    end

    if not C.HeartbeatConnection then
        C.HeartbeatConnection = RunService.Heartbeat:Connect(function(dt)
            if not C.petMode then return end
            local t = tick()

            if t - C.lastValidationTime > C.VALIDATION_INTERVAL then
                ValidateAndLockProps()
                C.lastValidationTime = t
            end

            if not C.engineActiveState then
                if t - C.lastNetworkUpdate > C.NET_INTERVAL then
                    local canUpdateColor = (t - C.lastColorUpdate > C.COLOR_INTERVAL)
                    for i = 1, #C.IdleGroup do
                        local prop = C.wingRemoteCache[i]
                        if prop and prop.Parent then
                            local currentObjectCF = prop.CFrame
                            task.spawn(function()
                                moverProp(prop, currentObjectCF)
                                if canUpdateColor and i == C.colorIndex then
                                    mudarCor(prop, getTerrorColor(t, i))
                                end
                            end)
                        end
                    end
                    if canUpdateColor then
                        C.colorIndex = (C.colorIndex % #C.IdleGroup) + 1
                        C.lastColorUpdate = t
                    end
                    C.lastNetworkUpdate = t
                end
                return
            end

            local totalProps = 0
            for i = 1, #C.IdleGroup do
                if C.wingRemoteCache[i] then totalProps = totalProps + 1 end
            end
            if totalProps < 1 then return end

            if C.rampageMode then
                local currentTargetTorso = getTargetTorso(C.TargetPlayer)
                if not C.TargetPlayer or not currentTargetTorso or (t - C.lastTargetSwitchTime >= C.TIMER_TARGET_ALL) then
                    C.TargetPlayer = FindNearestPrey()
                    C.lastTargetSwitchTime = t
                end
            end

            local currentTarget = C.TargetPlayer
            local isPetState = false

            if not currentTarget or not getTargetTorso(currentTarget) then
                currentTarget = LP
                isPetState = true
            end

            local targetTorso = getTargetTorso(currentTarget)

            C.verityTransitionAlpha = C.verityTransitionAlpha + ((C.verityMode and 1 or 0) - C.verityTransitionAlpha) * math.clamp(dt * 4, 0, 1)

            local desiredHeightTarget = C.HEIGHT_VERITY_LOCK
            if C.verityMode then
                if C.isMovingState then desiredHeightTarget = C.HEIGHT_WALK_LOCK
                else desiredHeightTarget = C.HEIGHT_IDLE_LOCK end
            end
            C.currentRuntimeHeight = C.currentRuntimeHeight + (desiredHeightTarget - C.currentRuntimeHeight) * math.clamp(dt * 6, 0, 1)

            local oldPos = C.witherCurrentPos
            local realGroundVelocity = 0

            if targetTorso then
                local idealPos
                local targetHeight = targetTorso.Position.Y + C.currentRuntimeHeight

                local currentHeightDelta = math.abs(C.witherCurrentPos.Y - targetHeight)
                if currentHeightDelta > C.MAX_HEIGHT_THRESHOLD then
                    local targetLookVector = targetTorso.CFrame.LookVector
                    local frontFlatVector = Vector3.new(targetLookVector.X, 0, targetLookVector.Z).Unit
                    if frontFlatVector.Magnitude ~= frontFlatVector.Magnitude then frontFlatVector = Vector3.new(0, 0, -1) end
                    local teleportBase = targetTorso.Position + (frontFlatVector * C.STR_FRONT_OFFSET)
                    C.witherCurrentPos = Vector3.new(teleportBase.X, targetHeight, teleportBase.Z)
                end

                local currentDistanceToTarget = (Vector3.new(targetTorso.Position.X, 0, targetTorso.Position.Z) - Vector3.new(C.witherCurrentPos.X, 0, C.witherCurrentPos.Z)).Magnitude
                if currentDistanceToTarget > (C.PET_OFFSET.Z + C.AUTONOMOUS_BUFFER_RADIUS) then
                    local headingDir = (C.witherCurrentPos - targetTorso.Position).Unit
                    local flatHeading = Vector3.new(headingDir.X, 0, headingDir.Z).Unit
                    if flatHeading.Magnitude ~= flatHeading.Magnitude then flatHeading = targetTorso.CFrame.LookVector end
                    local worldTargetPoint = targetTorso.Position + (flatHeading * C.PET_OFFSET.Z)
                    idealPos = Vector3.new(worldTargetPoint.X, targetHeight, worldTargetPoint.Z)
                else
                    idealPos = Vector3.new(C.witherCurrentPos.X, targetHeight, C.witherCurrentPos.Z)
                end

                C.lastLookAtPos = targetTorso.Position

                local distanceToIdeal = (Vector3.new(idealPos.X, 0, idealPos.Z) - Vector3.new(C.witherCurrentPos.X, 0, C.witherCurrentPos.Z)).Magnitude
                if distanceToIdeal > 0.1 then
                    local moveDirection = (idealPos - C.witherCurrentPos).Unit
                    local step = moveDirection * (C.CHASE_SPEED * dt)
                    if step.Magnitude > (idealPos - C.witherCurrentPos).Magnitude then
                        C.witherCurrentPos = idealPos
                    else
                        C.witherCurrentPos = C.witherCurrentPos + step
                    end
                end

                local currentY = C.witherCurrentPos.Y
                local deltaY = targetHeight - currentY
                local maxVerticalStep = C.MAX_VERTICAL_SPEED * dt
                local finalY = currentY + math.clamp(deltaY, -maxVerticalStep, maxVerticalStep)
                C.witherCurrentPos = Vector3.new(C.witherCurrentPos.X, finalY, C.witherCurrentPos.Z)

                local groundDelta = Vector3.new(C.witherCurrentPos.X - oldPos.X, 0, C.witherCurrentPos.Z - oldPos.Z).Magnitude
                realGroundVelocity = groundDelta / dt

                if realGroundVelocity > 0.5 then
                    C.isMovingState = true
                    C.dynamicAnimTime = C.dynamicAnimTime + (dt * realGroundVelocity * C.BASE_ANIM_SPEED)
                    C.actualRollingSpeed = C.actualRollingSpeed + ((-realGroundVelocity * dt * 3.5) - C.actualRollingSpeed) * math.clamp(dt * 12, 0, 1)
                else
                    C.isMovingState = false
                    C.dynamicAnimTime = C.dynamicAnimTime + (0 - (C.dynamicAnimTime % (math.pi * 2))) * math.clamp(dt * 4, 0, 1)
                    C.actualRollingSpeed = C.actualRollingSpeed * math.clamp(1 - (dt * 4.5), 0, 1)
                end
                C.rollingRotationAngle = C.rollingRotationAngle + C.actualRollingSpeed
            else
                C.isMovingState = false
            end

            if not isPetState and targetTorso and C.verityMode then
                local distanceToTarget = (C.witherCurrentPos - targetTorso.Position).Magnitude
                if distanceToTarget <= C.TARGET_AREA and (t - C.lastGrabAttackTime >= C.GRAB_COOLDOWN) then
                    if not C.handGrabState[3].active and not C.handGrabState[4].active then
                        C.lastGrabAttackTime = t
                        for _, armId in ipairs({3, 4}) do
                            if C.currentCFrames[armId] then
                                C.handGrabState[armId].active = true
                                C.handGrabState[armId].currentPos = C.currentCFrames[armId].Position
                                C.handGrabState[armId].lastTrackedCF = C.currentCFrames[armId]
                                C.handGrabState[armId].voidTimer = 0
                                C.handGrabState[armId].isBanishActive = false
                            end
                        end
                    end
                end
            end

            local forwardVector = (C.lastLookAtPos - C.witherCurrentPos).Unit
            local flatForward = Vector3.new(forwardVector.X, 0, forwardVector.Z).Unit
            if flatForward.Magnitude ~= flatForward.Magnitude then flatForward = Vector3.new(0, 0, -1) end
            local finalPos = CFrame.fromMatrix(C.witherCurrentPos, flatForward:Cross(Vector3.new(0, 1, 0)), Vector3.new(0, 1, 0), -flatForward)

            local currentWalkOffset = C.isMovingState and C.WALK_OFFSET or 0
            local rotCF = CFrame.Angles(math.rad(C.MANUAL_ROTATION.X), math.rad(C.MANUAL_ROTATION.Y + currentWalkOffset), math.rad(C.MANUAL_ROTATION.Z))

            if C.isMovingState then
                C.currentWalkWeight = (math.sin(C.dynamicAnimTime) + 1) / 2
                C.movementBlend = math.min(C.movementBlend + (dt * 4.0), 1)
            else
                C.movementBlend = math.max(C.movementBlend - (dt * 2.0), 0)
            end

            local actualAlpha = math.clamp(C.LERP_SPEED * dt, 0, 1)
            if C.snapNextFrame then actualAlpha = 1 end

            for id = 1, 15 do
                if t >= C.nextGlitchCheckFrame[id] then
                    if math.random() <= C.GLITCH_CHANCE then
                        local rotX = math.random(-C.GLITCH_MAX_ROT, C.GLITCH_MAX_ROT)
                        local rotY = math.random(-C.GLITCH_MAX_ROT, C.GLITCH_MAX_ROT)
                        local rotZ = math.random(-C.GLITCH_MAX_ROT, C.GLITCH_MAX_ROT)
                        C.multiGlitchCF[id] = CFrame.Angles(math.rad(rotX), math.rad(rotY), math.rad(rotZ))
                        C.nextGlitchCheckFrame[id] = t + math.random(C.GLITCH_MIN, C.GLITCH_MAX)
                    else
                        C.multiGlitchCF[id] = CFrame.new()
                        C.nextGlitchCheckFrame[id] = t + math.random(0.15, 0.5)
                    end
                end
            end

            for i = 1, #C.IdleGroup do
                local offsetIdle = C.IdleGroup[i]
                local offsetW1 = C.WalkGroup1[i]
                local offsetW2 = C.WalkGroup2[i]

                if offsetIdle and offsetW1 and offsetW2 then
                    local blendedWalkOffset = offsetW1:Lerp(offsetW2, C.currentWalkWeight)
                    local finalOffset = offsetIdle:Lerp(blendedWalkOffset, C.movementBlend)
                    local targetCF = finalPos * rotCF

                    if C.verityMode then
                        targetCF = targetCF * finalOffset
                    else
                        if i == 1 or i == 2 then
                            local headPos = finalPos.Position
                            local lookDirection = (C.lastLookAtPos - headPos)
                            local flatLookDirection = Vector3.new(lookDirection.X, 0, lookDirection.Z).Unit
                            if flatLookDirection.Magnitude ~= flatLookDirection.Magnitude then flatLookDirection = Vector3.new(0, 0, -1) end
                            local lookTargetCFrame = CFrame.lookAt(headPos, headPos + flatLookDirection)
                            targetCF = lookTargetCFrame * CFrame.Angles(C.rollingRotationAngle, math.rad(180), 0) * finalOffset
                        else
                            targetCF = CFrame.new(C.witherCurrentPos.X, C.DEEP_VOID_Y, C.witherCurrentPos.Z)
                        end
                    end

                    local breathY = math.sin(t * C.BREATH_SPEED + (i * 0.15)) * C.BREATH_HEIGHT
                    targetCF = targetCF * CFrame.new(0, breathY, 0)

                    if C.multiGlitchCF[i] then targetCF = targetCF * C.multiGlitchCF[i] end

                    if (i == 3 or i == 4) and C.handGrabState[i].active and C.verityMode then
                        if targetTorso and not isPetState then
                            local pTarget = targetTorso.Position
                            local targetChar = targetTorso.Parent
                            local currentSeat = targetChar and targetChar:FindFirstChildOfClass("Humanoid") and targetChar:FindFirstChildOfClass("Humanoid").SeatPart

                            if currentSeat and (currentSeat:IsA("Seat") or currentSeat:IsA("VehicleSeat")) then
                                C.handGrabState[i].isBanishActive = true
                            end

                            if C.handGrabState[i].isBanishActive then
                                C.handGrabState[i].voidTimer = C.handGrabState[i].voidTimer + dt
                                local voidCF = CFrame.new(pTarget.X, C.DEEP_VOID_Y, pTarget.Z)
                                C.handGrabState[i].currentPos = voidCF.Position
                                C.currentCFrames[i] = voidCF
                                if currentSeat then
                                    task.spawn(function() pcall(function() currentSeat.CFrame = voidCF end) end)
                                elseif targetTorso then
                                    task.spawn(function() pcall(function() targetTorso.CFrame = voidCF end) end)
                                end
                                if C.handGrabState[i].voidTimer >= C.VOID_TIME then
                                    C.handGrabState[i].active = false
                                    C.handGrabState[i].isBanishActive = false
                                end
                            else
                                local dirToTarget = (pTarget - C.handGrabState[i].currentPos).Unit
                                local moveStep = dirToTarget * (C.HAND_FLY_SPEED * dt)
                                if moveStep.Magnitude > (pTarget - C.handGrabState[i].currentPos).Magnitude then
                                    C.handGrabState[i].currentPos = pTarget
                                else
                                    C.handGrabState[i].currentPos = C.handGrabState[i].currentPos + moveStep
                                end
                                local handLookCF = CFrame.lookAt(C.handGrabState[i].currentPos, pTarget)
                                if handLookCF.X ~= handLookCF.X then handLookCF = CFrame.new(C.handGrabState[i].currentPos) end
                                C.handGrabState[i].lastTrackedCF = handLookCF
                                C.currentCFrames[i] = handLookCF
                            end
                        else
                            C.handGrabState[i].active = false
                        end
                    else
                        if not C.currentCFrames[i] or C.snapNextFrame then
                            C.currentCFrames[i] = targetCF
                        else
                            C.currentCFrames[i] = C.currentCFrames[i]:Lerp(targetCF, actualAlpha)
                        end
                    end
                end
            end

            if C.snapNextFrame then C.snapNextFrame = false end

            if t - C.lastGrabAttackTime >= 4.0 and not (C.handGrabState[3].isBanishActive or C.handGrabState[4].isBanishActive) then
                C.handGrabState[3].active = false
                C.handGrabState[4].active = false
            end

            if t - C.lastNetworkUpdate > C.NET_INTERVAL then
                local canUpdateColor = (t - C.lastColorUpdate > C.COLOR_INTERVAL)
                for i = 1, #C.IdleGroup do
                    local prop = C.wingRemoteCache[i]
                    local targetCFrame = C.currentCFrames[i]
                    if prop and targetCFrame and targetCFrame.X == targetCFrame.X then
                        task.spawn(function()
                            moverProp(prop, targetCFrame)
                            if canUpdateColor and i == C.colorIndex then
                                mudarCor(prop, getTerrorColor(t, i))
                            end
                        end)
                    end
                end
                if canUpdateColor then
                    C.colorIndex = (C.colorIndex % #C.IdleGroup) + 1
                    C.lastColorUpdate = t
                end
                C.lastNetworkUpdate = t
            end
        end)
    end
end },{ 
    name = "tpprp", 
    usage = ";tpprp on/off", 
    desc = "Ativa/desativa o sistema de teleporte de prop por chat", 
    exec = function(args)
        local state = args[1] and args[1]:lower()
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        
        if state == "on" then
            if tpprpAtivo then return end
            tpprpAtivo = true
            
            local locations = {
                salao = Vector3.new(-76, 4, -123),
                sofa = Vector3.new(-82, 22, -128),
                doceria = Vector3.new(-125, 6, -120),
                jogos = Vector3.new(-172, 1, -126),
                delegacia = Vector3.new(-121, 4, 31),
                hospital = Vector3.new(-293, 4, 40),
                banco = Vector3.new(-358, 25, -143),
                bombeiros = Vector3.new(-469, 6, -122),
                cemiterio = Vector3.new(-486, 7, 56),
                escola = Vector3.new(-315, 6, 211),
                creche = Vector3.new(-157, 4, 125),
                caixas = Vector3.new(-162, 4, 268),
                lanches = Vector3.new(-169, 20, 291),
                livraria = Vector3.new(-129, 4, 259),
                celulares = Vector3.new(-127, 21, 253),
                coffes = Vector3.new(-96, 5, 250),
                veterinario = Vector3.new(-100, 22, 262),
                dentista = Vector3.new(-53, 20, 268),
                newbanco = Vector3.new(3, 4, 257),
                hotel = Vector3.new(199, 2, 182),
                hamburgueria = Vector3.new(156, 8, 39),
                aeroporto = Vector3.new(317, 7, 40),
                shopping = Vector3.new(165, 5, -158),
                ap1 = Vector3.new(-35, 20, -126),
                ap2 = Vector3.new(-34, 37, -136),
                igreja = Vector3.new(-64, 37, -192),
                praiaazul = Vector3.new(70, 8, -1433),
                abandonada = Vector3.new(1044, 8, 54),
                maquinas = Vector3.new(235, 4, 813),
                praia = Vector3.new(-218, 1, 760),
                iate = Vector3.new(-125, 33, 856),
                cabana = Vector3.new(-249, 6, 1078),
                praia2 = Vector3.new(15, 4, 1460),
                drones = Vector3.new(-680, 252, 762),
                fazenda1 = Vector3.new(-851, 6, -57),
                fazenda2 = Vector3.new(-863, 6, -375),
                montanha = Vector3.new(-580, 1, 1026),
                posto = Vector3.new(133, 2, -338),
                roupas = Vector3.new(-39, 2, 255),
                morro = Vector3.new(-348.64, 65.94, -458.08),
                spawn = Vector3.new(-26.17, 3.48, -0.93),
                prefeitura = Vector3.new(-354.65, 7.32, -102.16),
                fazenda = Vector3.new(-766.41, 2.92, -61.10),
                mercado = Vector3.new(16.31, 3.32, -107.07),
                mar1 = Vector3.new(55.69, 2.94, -1403.60),
                mar2 = Vector3.new(42.39, 2.94, 1336.14)
            }
            
            local currentPropModel = nil
            local isMoving = false
            local teleportThread = nil
            local chatConnections = {}
            
            local function findPlayer(partialName)
                partialName = partialName:lower()
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Name:lower():find(partialName) or p.DisplayName:lower():find(partialName) then
                        return p
                    end
                end
                return nil
            end
            
            local function getMyProp()
                local PropFolder = workspace:FindFirstChild("WorkspaceCom") and workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
                if not PropFolder then return nil end
                for _, child in ipairs(PropFolder:GetChildren()) do
                    if child.Name:find(player.Name, 1, true) and child:FindFirstChild("SetCurrentCFrame") then
                        return child
                    end
                end
                return nil
            end
            
            local function teleportProp(location)
                local prop = getMyProp()
                if not prop then return end
                
                local remote = prop:FindFirstChild("SetCurrentCFrame")
                if not remote then return end
                
                if isMoving then
                    if teleportThread then
                        pcall(function() task.cancel(teleportThread) end)
                        teleportThread = nil
                    end
                    isMoving = false
                    task.wait(0.5)
                end
                
                isMoving = true
                currentPropModel = prop
                
                remote:InvokeServer(CFrame.new(location))
                
                teleportThread = task.spawn(function()
                    task.wait(4)
                    if isMoving and currentPropModel then
                        local currentRemote = currentPropModel:FindFirstChild("SetCurrentCFrame")
                        if currentRemote then
                            currentRemote:InvokeServer(CFrame.new(-24, 5, -23))
                        end
                        isMoving = false
                        currentPropModel = nil
                    end
                    teleportThread = nil
                end)
            end
            
            local function spawnProp()
                local character = player.Character or player.CharacterAdded:Wait()
                if not character then return end
                
                local RE = game:GetService("ReplicatedStorage"):WaitForChild("RE")
                
                RE:WaitForChild("1Too1l"):InvokeServer("PickingTools", "PropMaker")
                task.wait(1)
                
                local backpack = player:WaitForChild("Backpack")
                local propMakerTool = backpack:FindFirstChild("PropMaker")
                
                if propMakerTool then
                    propMakerTool.Parent = character
                    task.wait(1)
                end
                
                local args = {"RequestingPropName", "FurnitureBleachers", "Furniture"}
                RE:WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
                task.wait(1)
                
                local propMaker = character:FindFirstChild("PropMaker")
                if propMaker then
                    local toolPropMake = propMaker:FindFirstChild("Tool_PropMake")
                    if toolPropMake then
                        local hrp = character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local feetPos = hrp.Position + Vector3.new(0, -3, 0)
                            local target_base = workspace:FindFirstChild("Baseplate") or workspace.Terrain
                            pcall(function()
                                toolPropMake:FireServer(target_base, feetPos)
                            end)
                        end
                    end
                end
                
                task.wait(3)
                
                if propMakerTool and propMakerTool.Parent == character then
                    propMakerTool.Parent = player.StarterGear
                end
            end
            
            local function onChat(msg, speaker)
                if msg:lower():sub(1, 5) == ";tpp " then
                    local rest = msg:sub(6):lower()
                    
                    if locations[rest] then
                        teleportProp(locations[rest])
                    else
                        local targetPlayer = findPlayer(rest)
                        if targetPlayer and targetPlayer.Character then
                            local hrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrp then
                                teleportProp(hrp.Position + Vector3.new(0, 3, 0))
                            end
                        end
                    end
                end
            end
            
            spawnProp()
            task.wait(3)
            
            local prop = getMyProp()
            if prop then
                local remote = prop:FindFirstChild("SetCurrentCFrame")
                if remote then
                    remote:InvokeServer(CFrame.new(-24, 5, -23))
                end
            end
            
            for _, p in ipairs(Players:GetPlayers()) do
                local connection = p.Chatted:Connect(function(msg)
                    onChat(msg, p)
                end)
                table.insert(chatConnections, connection)
            end
            
            local playerAddedConnection = Players.PlayerAdded:Connect(function(p)
                local connection = p.Chatted:Connect(function(msg)
                    onChat(msg, p)
                end)
                table.insert(chatConnections, connection)
            end)
            
            tpprpThread = {
                connections = chatConnections,
                playerAdded = playerAddedConnection
            }
            
        elseif state == "off" then
            tpprpAtivo = false
            if tpprpThread then
                for _, conn in ipairs(tpprpThread.connections) do
                    conn:Disconnect()
                end
                if tpprpThread.playerAdded then
                    tpprpThread.playerAdded:Disconnect()
                end
                tpprpThread = nil
            end
        end
    end 
},{ name = "HeliInfernus", usage = ";HeliInfernus on [nick] / ;HeliInfernus off", desc = "Move todos os helicópteros para a posição do jogador alvo", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer

    _G.HeliInfernusAtivo = _G.HeliInfernusAtivo or false
    _G.HeliInfernusConnection = _G.HeliInfernusConnection or nil
    _G.HeliInfernusLoop = _G.HeliInfernusLoop or nil
    _G.HeliInfernusAlvo = _G.HeliInfernusAlvo or nil

    local function acharAlvo(nome)
        if not nome then return nil end
        nome = nome:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #nome) == nome or d:sub(1, #nome) == nome or n:find(nome, 1, true) or d:find(nome, 1, true) then
                    return p
                end
            end
        end
        return nil
    end

    local function getDestinoPos()
        local alvo = _G.HeliInfernusAlvo
        if alvo and alvo.Character then
            local hrp = alvo.Character:FindFirstChild("HumanoidRootPart")
            if hrp then return hrp.Position end
        end
        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then return hrp.Position end
        end
        return Vector3.new(6, 4, -1)
    end

    local function MoveAllHelicopters()
        local helices = workspace:FindFirstChild("Helicopters")
        if not helices then return end
        local destino = getDestinoPos()
        for _, heli in ipairs(helices:GetChildren()) do
            local part = heli:FindFirstChildWhichIsA("BasePart", true)
            if part then
                local offset = destino - part.Position
                for _, v in ipairs(heli:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Position = v.Position + offset
                    end
                end
            end
        end
    end

    if state == "off" then
        _G.HeliInfernusAtivo = false
        if _G.HeliInfernusLoop then
            pcall(function() task.cancel(_G.HeliInfernusLoop) end)
            _G.HeliInfernusLoop = nil
        end
        if _G.HeliInfernusConnection then
            _G.HeliInfernusConnection:Disconnect()
            _G.HeliInfernusConnection = nil
        end
        _G.HeliInfernusAlvo = nil
        return
    end

    if state ~= "on" then return end
    if not query then return end

    local alvo = acharAlvo(query)
    if not alvo then return end

    if _G.HeliInfernusAtivo then
        _G.HeliInfernusAlvo = alvo
        return
    end

    _G.HeliInfernusAlvo = alvo
    _G.HeliInfernusAtivo = true

    MoveAllHelicopters()

    local helices = workspace:FindFirstChild("Helicopters")
    if helices then
        _G.HeliInfernusConnection = helices.ChildAdded:Connect(function()
            task.wait(0.2)
            if _G.HeliInfernusAtivo then
                MoveAllHelicopters()
            end
        end)
    end

    _G.HeliInfernusLoop = task.spawn(function()
        while _G.HeliInfernusAtivo do
            task.wait(0.5)
            if _G.HeliInfernusAtivo then
                MoveAllHelicopters()
            end
        end
    end)
end },
{ name = "HeliSpam", usage = ";HeliSpam on/off", desc = "Move todos os helicópteros para uma posição a cada 2 minutos", exec = function(args)
    local state = args[1] and args[1]:lower()
    local player = game:GetService("Players").LocalPlayer

    heliSpamAtivo = heliSpamAtivo or false
    heliSpamConnection = heliSpamConnection or nil
    heliSpamLoop = heliSpamLoop or nil
    heliSpamOriginalPosition = heliSpamOriginalPosition or nil

    if state == "on" then
        if heliSpamAtivo then return end
        heliSpamAtivo = true

        local char = player.Character
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                heliSpamOriginalPosition = hrp.CFrame
                hrp.CFrame = CFrame.new(-307, 42, 70)
            end
        end

        local destino = Vector3.new(6, 4, -1)

        local function MoveAllHelicopters()
            local helices = workspace:FindFirstChild("Helicopters")
            if not helices then return end
            for _, heli in ipairs(helices:GetChildren()) do
                local part = heli:FindFirstChildWhichIsA("BasePart", true)
                if part then
                    local offset = destino - part.Position
                    for _, v in ipairs(heli:GetDescendants()) do
                        if v:IsA("BasePart") then
                            v.Position = v.Position + offset
                        end
                    end
                end
            end
        end

        MoveAllHelicopters()

        local helices = workspace:FindFirstChild("Helicopters")
        if helices then
            heliSpamConnection = helices.ChildAdded:Connect(function()
                task.wait(0.2)
                if heliSpamAtivo then
                    MoveAllHelicopters()
                end
            end)
        end

        heliSpamLoop = task.spawn(function()
            while heliSpamAtivo do
                task.wait(120)
                if heliSpamAtivo then
                    MoveAllHelicopters()
                end
            end
        end)

    elseif state == "off" then
        heliSpamAtivo = false

        if heliSpamLoop then
            pcall(function() task.cancel(heliSpamLoop) end)
            heliSpamLoop = nil
        end

        if heliSpamConnection then
            heliSpamConnection:Disconnect()
            heliSpamConnection = nil
        end

        local char = player.Character
        if char and heliSpamOriginalPosition then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = heliSpamOriginalPosition
            end
            heliSpamOriginalPosition = nil
        end
    end
end },{ name = "placaalledit", usage = ";placaalledit [texto]", desc = "Edita o texto da placa de todos os jogadores", exec = function(args)
    local texto = table.concat(args, " ")
    if texto == "" then return end

    local Players = game:GetService("Players")

    for _, v in ipairs(Players:GetPlayers()) do
        pcall(function()
            local containers = {v.Character, v:FindFirstChild("Backpack")}
            for _, container in ipairs(containers) do
                if container then
                    local sign = container:FindFirstChild("Sign")
                    if sign then
                        if sign:FindFirstChild("ToolSound") then
                            sign.ToolSound:FireServer("Sign", "SignWords", texto)
                        elseif sign:FindFirstChild("Remote") then
                            sign.Remote:FireServer("Sign", "SignWords", texto)
                        elseif sign:FindFirstChild("ChangeText") then
                            sign.ChangeText:FireServer(texto)
                        else
                            for _, child in ipairs(sign:GetChildren()) do
                                if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                                    pcall(function()
                                        child:FireServer("Sign", "SignWords", texto)
                                    end)
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end },{ name = "headless", usage = ";headless", desc = "Equipa a cabeca Headless", exec = function(args)
    local argsBody = { [1] = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 134082579 } }
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer(unpack(argsBody))
    end)
end },

{ name = "korbloxhead", usage = ";korbloxhead", desc = "Equipa a cabeca Korblox DeatherWalker", exec = function(args)
    local argsBody = { [1] = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 16580493236 } }
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer(unpack(argsBody))
    end)
end },

{ name = "blazeburner", usage = ";blazeburner", desc = "Equipa a cabeca Blazeburner", exec = function(args)
    local argsBody = { [1] = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 3210773801 } }
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChangeCharacterBody"):InvokeServer(unpack(argsBody))
    end)
end },{ name = "ActiveToolPp", usage = ";ActiveToolPp on/off", desc = "Ativa/desativa a ferramenta de linha de props", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer

    if state == "off" then
        _G.LinhaPropsAtivo = false
        if _G.LinhaPropsConnection then
            _G.LinhaPropsConnection:Disconnect()
            _G.LinhaPropsConnection = nil
        end
        local char = player.Character
        if char then
            local tool = char:FindFirstChild("LinhaProps")
            if tool then
                tool.Parent = player:FindFirstChild("Backpack")
            end
        end
        return
    end

    if state ~= "on" then return end
    if _G.LinhaPropsAtivo then return end

    local PASTA = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
    if not PASTA then return end

    local props = {}
    local conexao = nil
    local posicoesAtuais = {}

    local cf1 = CFrame.new(-751.7110595703125, 4.271739482879639, -60.42426681518555)
    local cf2 = CFrame.new(-751.6788940429688, 4.251760482788086, -61.12352752685547)

    local delta = cf2.Position - cf1.Position
    local dirLinha = delta.Unit
    local espacamento = delta.Magnitude

    local function pegarProps()
        props = {}
        local nome = "Prop" .. player.Name
        for _, obj in ipairs(PASTA:GetChildren()) do
            if string.find(obj.Name, "^" .. nome .. "%d*$") and obj:FindFirstChild("SetCurrentCFrame") then
                table.insert(props, obj)
            end
        end
        table.sort(props, function(a, b)
            local na = tonumber(a.Name:match("%d+$")) or 0
            local nb = tonumber(b.Name:match("%d+$")) or 0
            return na < nb
        end)
    end

    local function enviar(prop, cf)
        if not prop then return end
        local beginR = prop:FindFirstChild("BeginPreview")
        local setR = prop:FindFirstChild("SetCurrentCFrame")
        local endR = prop:FindFirstChild("EndPreview")
        task.spawn(function()
            pcall(function()
                if beginR then beginR:InvokeServer() end
                if setR then setR:InvokeServer(cf) end
                if endR then endR:InvokeServer() end
            end)
        end)
    end

    local tool = Instance.new("Tool")
    tool.Name = "LinhaProps"
    tool.RequiresHandle = false
    tool.Parent = player:WaitForChild("Backpack")

    local char = player.Character or player.CharacterAdded:Wait()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        pcall(function() humanoid:EquipTool(tool) end)
    end

    pegarProps()
    _G.LinhaPropsAtivo = true

    if _G.LinhaPropsConnection then
        _G.LinhaPropsConnection:Disconnect()
        _G.LinhaPropsConnection = nil
    end

    local tempo = 0
    local ultimoEnvio = 0

    _G.LinhaPropsConnection = RunService.Heartbeat:Connect(function(dt)
        if not _G.LinhaPropsAtivo then return end
        tempo = tempo + dt
        if tempo - ultimoEnvio < 0.25 then return end
        ultimoEnvio = tempo

        local char = player.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        if #props < 15 then pegarProps() end

        local centro = root.CFrame * CFrame.new(-0.25, -1.2, -0.85)
        local dirMundo = centro:VectorToWorldSpace(dirLinha)

        for i = 1, math.min(15, #props) do
            local prop = props[i]
            if prop and prop.Parent then
                local step = i - 1
                local onda = math.sin(tempo * 5 - step * 0.5) * 0.10
                local ondaRot = math.sin(tempo * 4 - step * 0.4) * math.rad(6)

                local posFinal = centro.Position + (dirMundo * (step * espacamento)) + Vector3.new(0, onda, 0)
                local cfFinal = CFrame.new(posFinal) * centro.Rotation * CFrame.Angles(ondaRot, 0, ondaRot * 0.4)

                if not posicoesAtuais[i] then
                    posicoesAtuais[i] = cfFinal
                else
                    posicoesAtuais[i] = posicoesAtuais[i]:Lerp(cfFinal, math.clamp(dt * 20, 0, 1))
                end

                enviar(prop, posicoesAtuais[i])
            end
        end
    end)
end },
  {
    name = "propcor",
    usage = ";propcor [cor]",
    desc = "Aplica cor em todos os seus props",
    exec = function(args)
        if not args[1] then return end

        local colorName = args[1]:lower()

        local colorOptions = {
            ["vermelho"]=Color3.new(1,0,0),["vermelhoescuro"]=Color3.new(0.5,0,0),["vermelhovivo"]=Color3.new(1,0.1,0.1),["vermelhopastel"]=Color3.new(1,0.6,0.6),["vermelhosangue"]=Color3.new(0.6,0,0),["vermelhotijolo"]=Color3.new(0.7,0.25,0.15),["vermelhocereja"]=Color3.new(0.8,0.1,0.2),["vermelhocarmesim"]=Color3.new(0.86,0.08,0.24),["vermelhotomate"]=Color3.new(0.9,0.3,0.2),["vermelhofogo"]=Color3.new(0.9,0.2,0.1),["vermelhorubi"]=Color3.new(0.7,0.05,0.15),["vermelhovinho"]=Color3.new(0.5,0.05,0.1),["vermelhocoral"]=Color3.new(1,0.4,0.35),["vermelhoterra"]=Color3.new(0.6,0.3,0.2),["vermelhoescarlate"]=Color3.new(1,0.2,0.1),["vermelhocrimson"]=Color3.new(0.86,0.08,0.24),["vermelhorosado"]=Color3.new(1,0.3,0.4),["vermelhoclaro"]=Color3.new(1,0.7,0.7),["vermelhomedio"]=Color3.new(0.85,0.2,0.2),["vermelhobrilhante"]=Color3.new(1,0.15,0.15),
            ["laranja"]=Color3.new(1,0.5,0),["laranjaescuro"]=Color3.new(0.8,0.4,0),["laranjaclaro"]=Color3.new(1,0.7,0.4),["laranjavivo"]=Color3.new(1,0.55,0.1),["laranjaqueimado"]=Color3.new(0.8,0.35,0.1),["laranjapastel"]=Color3.new(1,0.75,0.55),["laranjacenoura"]=Color3.new(1,0.6,0.2),["laranjaabobora"]=Color3.new(0.9,0.45,0.1),["laranjatangerina"]=Color3.new(1,0.55,0.15),["laranjamandarina"]=Color3.new(1,0.6,0.25),["laranjaambar"]=Color3.new(1,0.7,0.1),["laranjapessego"]=Color3.new(1,0.75,0.6),["laranjacoral"]=Color3.new(1,0.6,0.5),["laranjaferrugem"]=Color3.new(0.75,0.35,0.15),["laranjaoutono"]=Color3.new(0.9,0.5,0.2),["laranjabrasa"]=Color3.new(1,0.45,0.05),["laranjabrilhante"]=Color3.new(1,0.6,0.15),["laranjamedio"]=Color3.new(0.95,0.55,0.2),["laranjaacafrao"]=Color3.new(1,0.65,0.25),
            ["amarelo"]=Color3.new(1,1,0),["amareloescuro"]=Color3.new(0.8,0.8,0),["amareloclaro"]=Color3.new(1,1,0.6),["amarelodourado"]=Color3.new(1,0.85,0.1),["amareloovo"]=Color3.new(1,0.95,0.7),["amareloenxofre"]=Color3.new(0.9,0.9,0.3),["amareloareia"]=Color3.new(0.95,0.85,0.55),["amareloouro"]=Color3.new(1,0.8,0),["amareloourovelho"]=Color3.new(0.85,0.7,0.2),["amareloambar"]=Color3.new(1,0.75,0.2),["amareloacafrao"]=Color3.new(1,0.75,0.3),["amarelomilho"]=Color3.new(1,0.9,0.3),["amareloovoclaro"]=Color3.new(1,0.97,0.8),["amarelo limao"]=Color3.new(0.95,1,0.3),["amarelocanario"]=Color3.new(1,1,0.4),["amareloalface"]=Color3.new(0.95,1,0.6),["amarelopessego"]=Color3.new(1,0.9,0.65),["amarelocreme"]=Color3.new(1,0.95,0.8),["amarelocidra"]=Color3.new(0.95,0.9,0.4),["amarelobanana"]=Color3.new(1,0.9,0.5),["amareloimperial"]=Color3.new(1,0.85,0.2),["amarelopastel"]=Color3.new(1,1,0.7),["amarelobrilhante"]=Color3.new(1,1,0.1),["amarelomedio"]=Color3.new(0.95,0.95,0.2),
            ["verde"]=Color3.new(0,1,0),["verdeescuro"]=Color3.new(0,0.5,0),["verdeclaro"]=Color3.new(0.6,1,0.6),["verdelima"]=Color3.new(0.5,1,0),["verdeoliva"]=Color3.new(0.5,0.5,0),["verdemusgo"]=Color3.new(0.35,0.45,0.2),["verdeesmeralda"]=Color3.new(0.2,0.8,0.5),["verdemilitar"]=Color3.new(0.35,0.4,0.2),["verdeagua"]=Color3.new(0.5,0.9,0.7),["verdefloresta"]=Color3.new(0.1,0.4,0.1),["verdepastel"]=Color3.new(0.7,1,0.7),["verdebandeira"]=Color3.new(0,0.6,0.3),["verdejade"]=Color3.new(0.3,0.75,0.55),["verdeabacate"]=Color3.new(0.55,0.65,0.3),["verdemar"]=Color3.new(0.1,0.5,0.4),["verdegrama"]=Color3.new(0.3,0.7,0.2),["verdebroto"]=Color3.new(0.6,0.9,0.3),["verdeesmeraldaclaro"]=Color3.new(0.5,1,0.7),["verdeesmeraldaescuro"]=Color3.new(0.1,0.5,0.3),["verdepinheiro"]=Color3.new(0.15,0.35,0.2),["verdehortela"]=Color3.new(0.5,0.9,0.6),["verdekiwi"]=Color3.new(0.6,0.8,0.2),["verdelimaescuro"]=Color3.new(0.3,0.6,0),["verdepistache"]=Color3.new(0.7,0.9,0.5),["verdesalvia"]=Color3.new(0.6,0.7,0.55),["verdeacido"]=Color3.new(0.4,1,0.1),["verdeturquesa"]=Color3.new(0,0.8,0.6),["verdebrilhante"]=Color3.new(0.1,1,0.2),["verdemusgoescuro"]=Color3.new(0.25,0.35,0.15),["verdefolha"]=Color3.new(0.35,0.7,0.15),["verdejadeescuro"]=Color3.new(0.15,0.55,0.4),["verdeaguamarinha"]=Color3.new(0.4,0.85,0.75),["verdeolivaclaro"]=Color3.new(0.65,0.65,0.3),["verdeolivaescuro"]=Color3.new(0.35,0.35,0.1),["verdeflorestaescuro"]=Color3.new(0.05,0.25,0.05),["verdegramaescuro"]=Color3.new(0.2,0.55,0.15),["verdegramaclaro"]=Color3.new(0.5,0.85,0.35),["verdeacidoescuro"]=Color3.new(0.3,0.7,0.05),["verdetoxic"]=Color3.new(0.3,1,0.2),["verdementa"]=Color3.new(0.6,1,0.75),["verdeabacateescuro"]=Color3.new(0.4,0.5,0.2),["verdepistacheescuro"]=Color3.new(0.55,0.7,0.35),
            ["ciano"]=Color3.new(0,1,1),["turquesa"]=Color3.new(0,1,0.5),["turquesaescuro"]=Color3.new(0,0.6,0.3),["cianoescuro"]=Color3.new(0,0.5,0.5),["cianoclaro"]=Color3.new(0.6,1,1),["azulpetroleo"]=Color3.new(0.1,0.4,0.45),["aquamarine"]=Color3.new(0.5,1,0.85),["aquamarineescuro"]=Color3.new(0.2,0.7,0.6),["turquesaclaro"]=Color3.new(0.5,1,0.85),["turquesavivo"]=Color3.new(0,0.9,0.7),["turquesapastel"]=Color3.new(0.7,1,0.9),["cianoagua"]=Color3.new(0.3,0.9,0.9),["azulciano"]=Color3.new(0.2,0.8,1),["azulcaribe"]=Color3.new(0,0.7,0.8),["azulpiscina"]=Color3.new(0.3,0.85,0.9),["verdeaguaescuro"]=Color3.new(0.1,0.5,0.45),["verdeaguaclaro"]=Color3.new(0.7,1,0.9),["cianobrilhante"]=Color3.new(0.3,1,1),["cianopastel"]=Color3.new(0.7,1,1),["turquesamedio"]=Color3.new(0,0.8,0.6),["turquesaescuro2"]=Color3.new(0,0.5,0.4),["azulcaribeclaro"]=Color3.new(0.5,0.9,0.95),["azulpiscinaescuro"]=Color3.new(0.1,0.6,0.7),["cianoeletrico"]=Color3.new(0.1,1,1),["cianoaguaescuro"]=Color3.new(0.2,0.7,0.7),
            ["azul"]=Color3.new(0,0,1),["azulescuro"]=Color3.new(0,0,0.5),["azulclaro"]=Color3.new(0.5,0.7,1),["azulmarinho"]=Color3.new(0,0,0.3),["azulceleste"]=Color3.new(0.5,0.8,1),["azulroyal"]=Color3.new(0.25,0.4,0.9),["azulaco"]=Color3.new(0.4,0.5,0.6),["azulcobalto"]=Color3.new(0,0.3,0.7),["azulpastel"]=Color3.new(0.7,0.8,1),["azulgelo"]=Color3.new(0.85,0.95,1),["azulindigo"]=Color3.new(0.3,0,0.5),["azulceu"]=Color3.new(0.4,0.65,1),["azulbebe"]=Color3.new(0.8,0.9,1),["azulardosia"]=Color3.new(0.4,0.5,0.6),["azulaco2"]=Color3.new(0.3,0.4,0.55),["azulcobaltoescuro"]=Color3.new(0,0.2,0.5),["azulroyalescuro"]=Color3.new(0.15,0.25,0.7),["azulmarinoclaro"]=Color3.new(0.2,0.3,0.6),["azuldenim"]=Color3.new(0.2,0.4,0.7),["azulsafira"]=Color3.new(0.1,0.3,0.8),["azulturquesa"]=Color3.new(0.1,0.6,0.9),["azulvivo"]=Color3.new(0.1,0.4,1),["azulbrilhante"]=Color3.new(0.2,0.5,1),["azulprofundo"]=Color3.new(0,0.1,0.4),["azulmeianoite"]=Color3.new(0.1,0.1,0.3),["azuleletrico"]=Color3.new(0.2,0.4,1),["azulserenidade"]=Color3.new(0.6,0.75,0.9),["azulcristal"]=Color3.new(0.6,0.85,1),["azulgaudio"]=Color3.new(0.3,0.6,0.9),["azulescoces"]=Color3.new(0,0.2,0.3),["azulaqueo"]=Color3.new(0.35,0.6,0.85),["azulnevoa"]=Color3.new(0.7,0.8,0.9),["azulreal"]=Color3.new(0.2,0.3,0.8),["azulimperial"]=Color3.new(0.1,0.2,0.6),["azulanil"]=Color3.new(0.1,0.05,0.5),["azulultramar"]=Color3.new(0.1,0.2,0.9),["azulprussiano"]=Color3.new(0.05,0.25,0.4),["azulceruleo"]=Color3.new(0.1,0.5,0.85),["azulzinco"]=Color3.new(0.4,0.6,0.75),["azulacoestave"]=Color3.new(0.25,0.35,0.5),["azulardosiaescuro"]=Color3.new(0.25,0.35,0.45),["azulardosiaclaro"]=Color3.new(0.6,0.7,0.8),["azulbebe2"]=Color3.new(0.7,0.85,1),
            ["roxo"]=Color3.new(0.5,0,1),["roxoescuro"]=Color3.new(0.3,0,0.6),["roxoclaro"]=Color3.new(0.7,0.5,1),["violeta"]=Color3.new(0.5,0.3,0.8),["lilas"]=Color3.new(0.8,0.6,1),["lavanda"]=Color3.new(0.75,0.5,1),["ameixa"]=Color3.new(0.4,0.1,0.4),["berinjela"]=Color3.new(0.3,0.1,0.25),["roxopastel"]=Color3.new(0.8,0.7,1),["roxovivo"]=Color3.new(0.6,0.1,1),["roxobrilhante"]=Color3.new(0.7,0.2,1),["roxoprofundo"]=Color3.new(0.25,0,0.45),["violetaescuro"]=Color3.new(0.3,0.1,0.5),["violetaclaro"]=Color3.new(0.7,0.5,0.9),["lilasclaro"]=Color3.new(0.9,0.8,1),["lilasmedio"]=Color3.new(0.75,0.6,0.95),["ameixaclaro"]=Color3.new(0.6,0.3,0.6),["ameixaescuro"]=Color3.new(0.25,0.05,0.25),["berinjelaescuro"]=Color3.new(0.2,0.05,0.15),["uva"]=Color3.new(0.4,0.2,0.6),["uvaclara"]=Color3.new(0.6,0.4,0.8),["uvinha"]=Color3.new(0.3,0.1,0.4),["indigo"]=Color3.new(0.3,0,0.6),["indigoclaro"]=Color3.new(0.5,0.2,0.8),["magentaescuro"]=Color3.new(0.6,0,0.6),["magenta"]=Color3.new(1,0,1),["magentaclaro"]=Color3.new(1,0.5,1),["magentapastel"]=Color3.new(1,0.7,1),["magentavivo"]=Color3.new(1,0,0.8),["magentabrilhante"]=Color3.new(1,0.2,1),["magentaprofundo"]=Color3.new(0.5,0,0.5),["fucsia"]=Color3.new(1,0,0.5),["fucsiaescuro"]=Color3.new(0.7,0,0.35),["fucsiaclaro"]=Color3.new(1,0.5,0.75),["orquidea"]=Color3.new(0.85,0.4,0.75),["orquideaescura"]=Color3.new(0.6,0.2,0.5),["orquideaclara"]=Color3.new(1,0.7,0.9),
            ["rosa"]=Color3.new(1,0.5,0.75),["rosaescuro"]=Color3.new(0.8,0.3,0.5),["rosaclaro"]=Color3.new(1,0.75,0.85),["rosachoque"]=Color3.new(1,0.1,0.5),["rosaantigo"]=Color3.new(0.9,0.6,0.7),["rosavivo"]=Color3.new(1,0.2,0.6),["rosabebe"]=Color3.new(1,0.85,0.9),["rosapastel"]=Color3.new(1,0.8,0.9),["rosabrilhante"]=Color3.new(1,0.4,0.7),["rosaprofundo"]=Color3.new(0.7,0.15,0.4),["rosamedio"]=Color3.new(0.95,0.55,0.75),["rosacoral"]=Color3.new(1,0.55,0.6),["rosasalmao"]=Color3.new(1,0.6,0.65),["rosaframboesa"]=Color3.new(0.9,0.3,0.5),["rosamorango"]=Color3.new(1,0.4,0.5),["rosaflor"]=Color3.new(1,0.6,0.8),["rosapessego"]=Color3.new(1,0.75,0.7),["rosachampanhe"]=Color3.new(0.95,0.8,0.75),
            ["marrom"]=Color3.new(0.5,0.25,0),["marromescuro"]=Color3.new(0.3,0.15,0),["marromclaro"]=Color3.new(0.7,0.5,0.3),["chocolate"]=Color3.new(0.4,0.2,0.1),["bege"]=Color3.new(0.9,0.85,0.7),["areia"]=Color3.new(0.85,0.75,0.55),["caramelo"]=Color3.new(0.75,0.45,0.15),["caqui"]=Color3.new(0.6,0.55,0.35),["marromcafe"]=Color3.new(0.35,0.2,0.1),["marromtabaco"]=Color3.new(0.5,0.35,0.2),["marromcastanho"]=Color3.new(0.45,0.25,0.1),["marromavela"]=Color3.new(0.55,0.35,0.2),["marromcanela"]=Color3.new(0.6,0.4,0.2),["marromdourado"]=Color3.new(0.7,0.5,0.2),["marromoliva"]=Color3.new(0.45,0.4,0.2),["marromareia"]=Color3.new(0.75,0.65,0.45),["marrombege"]=Color3.new(0.8,0.7,0.55),["marromterracota"]=Color3.new(0.7,0.4,0.25),["marromtelha"]=Color3.new(0.65,0.3,0.2),["marromtijolo"]=Color3.new(0.6,0.25,0.15),["marrombarro"]=Color3.new(0.55,0.35,0.2),["marromsiena"]=Color3.new(0.6,0.3,0.15),["marromcobre"]=Color3.new(0.7,0.45,0.25),["marrombronze"]=Color3.new(0.6,0.4,0.2),["marrombaunilha"]=Color3.new(0.85,0.75,0.55),["marromcacau"]=Color3.new(0.4,0.25,0.15),["marromcanelaescuro"]=Color3.new(0.45,0.25,0.1),["marromamendoa"]=Color3.new(0.7,0.55,0.35),["marromavelaclaro"]=Color3.new(0.7,0.55,0.4),["marromcastanha"]=Color3.new(0.5,0.3,0.15),["marromavelabrilhante"]=Color3.new(0.65,0.45,0.25),
            ["cinza"]=Color3.new(0.5,0.5,0.5),["cinzaescuro"]=Color3.new(0.3,0.3,0.3),["cinzaclaro"]=Color3.new(0.75,0.75,0.75),["grafite"]=Color3.new(0.25,0.25,0.25),["prata"]=Color3.new(0.75,0.75,0.75),["chumbo"]=Color3.new(0.4,0.4,0.45),["branco"]=Color3.new(1,1,1),["brancofumaca"]=Color3.new(0.95,0.95,0.95),["creme"]=Color3.new(0.95,0.9,0.8),["marfim"]=Color3.new(1,0.95,0.85),["preto"]=Color3.new(0,0,0),["pretoclaro"]=Color3.new(0.15,0.15,0.15),["cinzamedio"]=Color3.new(0.6,0.6,0.6),["cinzaardosia"]=Color3.new(0.45,0.5,0.55),["cinzaardosiaclaro"]=Color3.new(0.7,0.75,0.8),["cinzaardosiaescuro"]=Color3.new(0.25,0.3,0.35),["cinzaquente"]=Color3.new(0.6,0.55,0.5),["cinzafrio"]=Color3.new(0.5,0.55,0.6),["cinzaaco"]=Color3.new(0.55,0.6,0.65),["cinzaferro"]=Color3.new(0.45,0.45,0.5),["cinzaplatinado"]=Color3.new(0.8,0.8,0.85),["cinzaniquel"]=Color3.new(0.55,0.55,0.58),["cinzachumbo"]=Color3.new(0.35,0.35,0.4),["cinzaestanho"]=Color3.new(0.65,0.65,0.7),["cinzaperola"]=Color3.new(0.9,0.9,0.92),["cinzafumaca"]=Color3.new(0.4,0.4,0.42),["cinzaasfalto"]=Color3.new(0.3,0.3,0.32),["cinzapedra"]=Color3.new(0.55,0.55,0.52),["cinzaargila"]=Color3.new(0.65,0.6,0.55),["cinzaareia"]=Color3.new(0.8,0.78,0.72),["cinzabranco"]=Color3.new(0.92,0.92,0.92),["cinzaclaro2"]=Color3.new(0.85,0.85,0.85),["cinzaescuro2"]=Color3.new(0.2,0.2,0.2),["cinzapreto"]=Color3.new(0.1,0.1,0.1),["cinzaprofundo"]=Color3.new(0.05,0.05,0.05),["cinzaardosiamedio"]=Color3.new(0.5,0.55,0.6),["cinzaquenteclaro"]=Color3.new(0.75,0.7,0.65),["cinzafrioclaro"]=Color3.new(0.65,0.7,0.75),
            ["ouro"]=Color3.new(1,0.75,0),["ourovelho"]=Color3.new(0.7,0.55,0.15),["bronze"]=Color3.new(0.8,0.5,0.2),["cobre"]=Color3.new(0.7,0.4,0.2),["ferro"]=Color3.new(0.5,0.5,0.52),["ourovivo"]=Color3.new(1,0.8,0.1),["ouroescuro"]=Color3.new(0.6,0.45,0.05),["ouroclaro"]=Color3.new(1,0.85,0.4),["ouropalido"]=Color3.new(0.95,0.85,0.55),["ourovelho2"]=Color3.new(0.65,0.5,0.15),["ouroantigo"]=Color3.new(0.75,0.6,0.25),["ourobranco"]=Color3.new(0.95,0.9,0.75),["ouroboreal"]=Color3.new(0.95,0.85,0.6),["ourocitrino"]=Color3.new(1,0.85,0.3),["ouroamarelo"]=Color3.new(1,0.82,0.2),["ourobronzeado"]=Color3.new(0.85,0.65,0.25),["ouroavermelhado"]=Color3.new(0.9,0.65,0.2),["ouropolido"]=Color3.new(1,0.9,0.5),["ourofosco"]=Color3.new(0.7,0.6,0.3),["ouroenvelhecido"]=Color3.new(0.6,0.5,0.2),["ouroqueimado"]=Color3.new(0.8,0.6,0.15),["ouromate"]=Color3.new(0.75,0.65,0.35),["bronzevivo"]=Color3.new(0.85,0.55,0.25),["bronzeescuro"]=Color3.new(0.55,0.35,0.15),["bronzeclaro"]=Color3.new(0.9,0.65,0.35),["bronzeantigo"]=Color3.new(0.6,0.45,0.25),["bronzeenvelhecido"]=Color3.new(0.5,0.4,0.2),["bronzebrilhante"]=Color3.new(0.9,0.6,0.3),["bronzefosco"]=Color3.new(0.65,0.45,0.25),["cobrevivo"]=Color3.new(0.8,0.45,0.25),["cobreclaro"]=Color3.new(0.9,0.6,0.4),["cobrevelho"]=Color3.new(0.6,0.35,0.2),["cobrebrilhante"]=Color3.new(0.85,0.5,0.3),["cobreenvelhecido"]=Color3.new(0.5,0.3,0.15),["cobrepolido"]=Color3.new(0.8,0.55,0.35),["cobrequeimado"]=Color3.new(0.7,0.35,0.15),["cobremate"]=Color3.new(0.65,0.4,0.25),["prataviva"]=Color3.new(0.85,0.85,0.85),["prataescura"]=Color3.new(0.6,0.6,0.6),["prataclara"]=Color3.new(0.9,0.9,0.9),["prataantiga"]=Color3.new(0.7,0.7,0.72),["pratabrilhante"]=Color3.new(0.95,0.95,0.95),["pratafosca"]=Color3.new(0.7,0.7,0.7),["pratapolida"]=Color3.new(0.88,0.88,0.9),["pratamercúrio"]=Color3.new(0.8,0.8,0.82),
            ["salmao"]=Color3.new(1,0.5,0.5),["pessego"]=Color3.new(1,0.8,0.65),["coral"]=Color3.new(1,0.5,0.4),["menta"]=Color3.new(0.7,1,0.85),["lavandapastel"]=Color3.new(0.85,0.8,1),["azulbebe2"]=Color3.new(0.8,0.9,1),["rosabebe2"]=Color3.new(1,0.85,0.9),["salmãoescuro"]=Color3.new(0.8,0.35,0.35),["salmãoclaro"]=Color3.new(1,0.7,0.7),["salmãovivo"]=Color3.new(1,0.4,0.4),["pessegoescuro"]=Color3.new(0.85,0.6,0.45),["pessegoclaro"]=Color3.new(1,0.85,0.75),["pessegovivo"]=Color3.new(1,0.7,0.55),["coralvivo"]=Color3.new(1,0.4,0.3),["coralclaro"]=Color3.new(1,0.65,0.55),["coralescuro"]=Color3.new(0.8,0.3,0.25),["mentavivo"]=Color3.new(0.5,1,0.75),["mentaescura"]=Color3.new(0.4,0.8,0.65),["mentaclara"]=Color3.new(0.85,1,0.92),["lavandavivo"]=Color3.new(0.7,0.55,1),["lavandaescura"]=Color3.new(0.5,0.35,0.75),["lavandaclara"]=Color3.new(0.9,0.85,1),["begeclaro"]=Color3.new(0.95,0.92,0.82),["begeescuro"]=Color3.new(0.75,0.68,0.5),["begevivo"]=Color3.new(0.95,0.88,0.65),["cremeescuro"]=Color3.new(0.8,0.72,0.55),["cremeclaro"]=Color3.new(1,0.98,0.92),["marfimescuro"]=Color3.new(0.85,0.78,0.65),["marfimclaro"]=Color3.new(1,0.98,0.92),["areiaescura"]=Color3.new(0.7,0.6,0.4),["areiaclara"]=Color3.new(0.92,0.85,0.7),["areiaviva"]=Color3.new(0.9,0.8,0.55),["caquiescuro"]=Color3.new(0.45,0.42,0.25),["caquiclaro"]=Color3.new(0.75,0.7,0.5),["carameloescuro"]=Color3.new(0.6,0.35,0.1),["carameloclaro"]=Color3.new(0.85,0.6,0.3),["caramelovivo"]=Color3.new(0.85,0.5,0.15),
            ["esmeralda"]=Color3.new(0.2,0.8,0.5),["esmeraldaclara"]=Color3.new(0.5,1,0.7),["esmeraldaescura"]=Color3.new(0.1,0.5,0.3),["esmeraldaviva"]=Color3.new(0.1,0.9,0.55),["turmalina"]=Color3.new(0.4,0.8,0.6),["turmalinaescura"]=Color3.new(0.25,0.55,0.4),["turmalinaviva"]=Color3.new(0.3,0.9,0.65),["safira"]=Color3.new(0.1,0.3,0.8),["safiraclara"]=Color3.new(0.4,0.6,1),["safiraescura"]=Color3.new(0.05,0.15,0.5),["rubi"]=Color3.new(0.7,0.05,0.15),["rubiclaro"]=Color3.new(0.95,0.3,0.4),["rubiescuro"]=Color3.new(0.5,0.02,0.1),["rubivivo"]=Color3.new(0.9,0.1,0.25),["ametista"]=Color3.new(0.6,0.3,0.85),["ametistaclara"]=Color3.new(0.8,0.6,1),["ametistaescura"]=Color3.new(0.4,0.15,0.6),["topazio"]=Color3.new(1,0.75,0.3),["topazioclaro"]=Color3.new(1,0.88,0.6),["topazioescuro"]=Color3.new(0.8,0.55,0.15),["opala"]=Color3.new(0.9,0.92,0.95),["opalaescura"]=Color3.new(0.6,0.62,0.7),["opalarosa"]=Color3.new(1,0.85,0.9),["opalaazul"]=Color3.new(0.85,0.9,1),["jade"]=Color3.new(0.3,0.75,0.55),["jadeclaro"]=Color3.new(0.6,0.9,0.75),["jadeescuro"]=Color3.new(0.15,0.5,0.35),["jadevivo"]=Color3.new(0.2,0.85,0.6),["cristal"]=Color3.new(0.9,0.95,1),["cristalescuro"]=Color3.new(0.65,0.75,0.85),["cristalvivo"]=Color3.new(0.8,0.92,1),
            ["neonvermelho"]=Color3.new(1,0.1,0.1),["neonlaranja"]=Color3.new(1,0.5,0),["neonamarelo"]=Color3.new(1,1,0.1),["neonverde"]=Color3.new(0.1,1,0.1),["neonciano"]=Color3.new(0.1,1,1),["neonazul"]=Color3.new(0.1,0.3,1),["neonroxo"]=Color3.new(0.7,0.1,1),["neonrosa"]=Color3.new(1,0.1,0.7),["neonmagenta"]=Color3.new(1,0.1,1),["neonlima"]=Color3.new(0.7,1,0.1),["neonturquesa"]=Color3.new(0.1,1,0.8),["neonsalmao"]=Color3.new(1,0.4,0.3),["neonvioleta"]=Color3.new(0.6,0.2,1),["neonfucsia"]=Color3.new(1,0.1,0.6),["pastelvermelho"]=Color3.new(1,0.7,0.7),["pastellaranja"]=Color3.new(1,0.8,0.65),["pastelamarelo"]=Color3.new(1,1,0.7),["pastelverde"]=Color3.new(0.7,1,0.7),["pastelciano"]=Color3.new(0.7,1,1),["pastelazul"]=Color3.new(0.7,0.8,1),["pastelroxo"]=Color3.new(0.8,0.7,1),["pastelrosa"]=Color3.new(1,0.75,0.85),["pastelmagenta"]=Color3.new(1,0.7,1),["pastellima"]=Color3.new(0.85,1,0.6),["pastelturquesa"]=Color3.new(0.7,1,0.9),["pastelsalmao"]=Color3.new(1,0.65,0.6),["pastelvioleta"]=Color3.new(0.75,0.6,1),["pastelcoral"]=Color3.new(1,0.7,0.65),
            ["escurovermelho"]=Color3.new(0.35,0,0),["escuroazul"]=Color3.new(0,0,0.35),["escuroverde"]=Color3.new(0,0.35,0),["escuroamarelo"]=Color3.new(0.5,0.5,0),["escurociano"]=Color3.new(0,0.35,0.35),["escurolaranja"]=Color3.new(0.6,0.3,0),["escuroroxo"]=Color3.new(0.25,0,0.5),["escurorosa"]=Color3.new(0.6,0.2,0.35),["escuroverde2"]=Color3.new(0,0.3,0.15),["escuroazul2"]=Color3.new(0.1,0.1,0.3),["escurocobre"]=Color3.new(0.4,0.2,0.1),["escuroprata"]=Color3.new(0.45,0.45,0.45),["escurodourado"]=Color3.new(0.5,0.4,0.1),["claroazul"]=Color3.new(0.75,0.85,1),["claroamarelo"]=Color3.new(1,1,0.85),["clarovermelho"]=Color3.new(1,0.85,0.85),["claroazulbebe"]=Color3.new(0.85,0.95,1),["cianoescuro2"]=Color3.new(0,0.3,0.4),["rosapale"]=Color3.new(1,0.8,0.85),["azulpale"]=Color3.new(0.8,0.85,1),["verdepale"]=Color3.new(0.85,1,0.85),["amarelopale"]=Color3.new(1,1,0.85),["laranjapale"]=Color3.new(1,0.9,0.8),["roxopale"]=Color3.new(0.9,0.85,1),["vermelhopale"]=Color3.new(1,0.85,0.85),["marromclaríssimo"]=Color3.new(0.85,0.75,0.6),["cinzapalido"]=Color3.new(0.85,0.85,0.85),
            ["verdemilitarclaro"]=Color3.new(0.5,0.55,0.3),["azulmilitar"]=Color3.new(0.3,0.4,0.5),["marrommilitar"]=Color3.new(0.45,0.4,0.25),["verdemilitar2"]=Color3.new(0.3,0.35,0.2),["areiamilitar"]=Color3.new(0.75,0.7,0.5),["camuflado1"]=Color3.new(0.4,0.45,0.25),["camuflado2"]=Color3.new(0.5,0.45,0.3),["camuflado3"]=Color3.new(0.35,0.4,0.3),["camuflado4"]=Color3.new(0.55,0.5,0.35),["camuflado5"]=Color3.new(0.3,0.35,0.25),["camuflado6"]=Color3.new(0.45,0.42,0.3),["tropical1"]=Color3.new(0.2,0.6,0.5),["tropical2"]=Color3.new(0.9,0.5,0.2),["tropical3"]=Color3.new(0.95,0.85,0.2),["tropical4"]=Color3.new(0.8,0.2,0.3),["tropical5"]=Color3.new(0.3,0.7,0.3),["fogo1"]=Color3.new(1,0.3,0.05),["fogo2"]=Color3.new(1,0.5,0.1),["fogo3"]=Color3.new(0.9,0.2,0.05),["fogo4"]=Color3.new(1,0.7,0.2),["fogo5"]=Color3.new(0.8,0.15,0.05),["gelo1"]=Color3.new(0.7,0.85,1),["gelo2"]=Color3.new(0.85,0.92,1),["gelo3"]=Color3.new(0.5,0.75,0.95),["gelo4"]=Color3.new(0.95,0.98,1),["gelo5"]=Color3.new(0.6,0.8,0.9),["ceu1"]=Color3.new(0.4,0.6,0.95),["ceu2"]=Color3.new(0.5,0.7,1),["ceu3"]=Color3.new(0.3,0.5,0.9),["ceu4"]=Color3.new(0.7,0.8,1),["ceu5"]=Color3.new(0.6,0.75,0.95),["oceano1"]=Color3.new(0.1,0.35,0.6),["oceano2"]=Color3.new(0.05,0.25,0.5),["oceano3"]=Color3.new(0.2,0.45,0.7),["oceano4"]=Color3.new(0.1,0.4,0.65),["oceano5"]=Color3.new(0.15,0.5,0.75),["floresta1"]=Color3.new(0.15,0.35,0.15),["floresta2"]=Color3.new(0.2,0.45,0.2),["floresta3"]=Color3.new(0.1,0.3,0.1),["floresta4"]=Color3.new(0.25,0.4,0.2),["floresta5"]=Color3.new(0.12,0.4,0.15),["deserto1"]=Color3.new(0.85,0.75,0.5),["deserto2"]=Color3.new(0.9,0.8,0.6),["deserto3"]=Color3.new(0.75,0.65,0.4),["deserto4"]=Color3.new(0.95,0.88,0.7),["deserto5"]=Color3.new(0.8,0.7,0.45),["outono1"]=Color3.new(0.85,0.4,0.1),["outono2"]=Color3.new(0.9,0.5,0.15),["outono3"]=Color3.new(0.7,0.3,0.1),["outono4"]=Color3.new(0.95,0.6,0.2),["outono5"]=Color3.new(0.75,0.35,0.15),["primavera1"]=Color3.new(0.6,0.9,0.5),["primavera2"]=Color3.new(0.8,0.95,0.6),["primavera3"]=Color3.new(0.7,0.95,0.7),["primavera4"]=Color3.new(0.9,0.95,0.5),["primavera5"]=Color3.new(0.5,0.85,0.45),["inverno1"]=Color3.new(0.7,0.8,0.9),["inverno2"]=Color3.new(0.6,0.7,0.85),["inverno3"]=Color3.new(0.8,0.85,0.95),["inverno4"]=Color3.new(0.5,0.6,0.75),["inverno5"]=Color3.new(0.75,0.82,0.92),["verao1"]=Color3.new(1,0.85,0.3),["verao2"]=Color3.new(1,0.6,0.2),["verao3"]=Color3.new(1,0.4,0.3),["verao4"]=Color3.new(0.3,0.8,0.9),["verao5"]=Color3.new(1,0.75,0.4),
            ["sangue1"]=Color3.new(0.6,0,0),["sangue2"]=Color3.new(0.5,0,0.05),["sangue3"]=Color3.new(0.7,0.05,0.05),["sangue4"]=Color3.new(0.45,0,0),["sangue5"]=Color3.new(0.65,0.02,0.02),["doce1"]=Color3.new(1,0.6,0.8),["doce2"]=Color3.new(1,0.8,0.6),["doce3"]=Color3.new(0.8,1,0.7),["doce4"]=Color3.new(0.9,0.7,1),["doce5"]=Color3.new(1,0.9,0.5),["metal1"]=Color3.new(0.6,0.6,0.65),["metal2"]=Color3.new(0.5,0.5,0.55),["metal3"]=Color3.new(0.7,0.7,0.72),["metal4"]=Color3.new(0.45,0.45,0.48),["metal5"]=Color3.new(0.55,0.55,0.6),["madeira1"]=Color3.new(0.55,0.35,0.2),["madeira2"]=Color3.new(0.6,0.4,0.25),["madeira3"]=Color3.new(0.5,0.3,0.15),["madeira4"]=Color3.new(0.65,0.45,0.3),["madeira5"]=Color3.new(0.45,0.28,0.15),["pedra1"]=Color3.new(0.55,0.55,0.52),["pedra2"]=Color3.new(0.6,0.6,0.58),["pedra3"]=Color3.new(0.5,0.5,0.48),["pedra4"]=Color3.new(0.65,0.65,0.62),["pedra5"]=Color3.new(0.45,0.45,0.42),["terra1"]=Color3.new(0.45,0.3,0.2),["terra2"]=Color3.new(0.5,0.35,0.25),["terra3"]=Color3.new(0.4,0.28,0.18),["terra4"]=Color3.new(0.55,0.4,0.28),["terra5"]=Color3.new(0.48,0.32,0.22),["agua1"]=Color3.new(0.2,0.5,0.8),["agua2"]=Color3.new(0.3,0.6,0.85),["agua3"]=Color3.new(0.15,0.45,0.75),["agua4"]=Color3.new(0.25,0.55,0.9),["agua5"]=Color3.new(0.35,0.65,0.95),["solar1"]=Color3.new(1,0.8,0.2),["solar2"]=Color3.new(1,0.7,0.1),["solar3"]=Color3.new(1,0.9,0.4),["solar4"]=Color3.new(1,0.85,0.3),["solar5"]=Color3.new(0.95,0.75,0.15),["lunar1"]=Color3.new(0.7,0.75,0.9),["lunar2"]=Color3.new(0.6,0.65,0.85),["lunar3"]=Color3.new(0.8,0.82,0.95),["lunar4"]=Color3.new(0.5,0.55,0.75),["lunar5"]=Color3.new(0.75,0.78,0.92),
            ["sakura"]=Color3.new(1,0.75,0.8),["sakuraescura"]=Color3.new(0.9,0.55,0.65),["sakuraclara"]=Color3.new(1,0.88,0.9),["anime1"]=Color3.new(1,0.4,0.7),["anime2"]=Color3.new(0.4,0.7,1),["anime3"]=Color3.new(0.7,0.4,1),["anime4"]=Color3.new(1,0.7,0.4),["anime5"]=Color3.new(0.4,1,0.7),["cyber1"]=Color3.new(1,0.1,0.8),["cyber2"]=Color3.new(0.1,0.9,1),["cyber3"]=Color3.new(0.8,0.1,1),["cyber4"]=Color3.new(0.1,1,0.5),["cyber5"]=Color3.new(1,0.3,0.1),["vapor1"]=Color3.new(1,0.6,0.9),["vapor2"]=Color3.new(0.6,0.8,1),["vapor3"]=Color3.new(0.9,0.6,1),["vapor4"]=Color3.new(0.6,1,0.9),["vapor5"]=Color3.new(1,0.8,0.6),["retro1"]=Color3.new(0.9,0.5,0.2),["retro2"]=Color3.new(0.5,0.7,0.6),["retro3"]=Color3.new(0.85,0.7,0.3),["retro4"]=Color3.new(0.6,0.4,0.3),["retro5"]=Color3.new(0.75,0.6,0.45),["realista1"]=Color3.new(0.75,0.65,0.55),["realista2"]=Color3.new(0.6,0.55,0.5),["realista3"]=Color3.new(0.85,0.8,0.75),["realista4"]=Color3.new(0.55,0.5,0.45),["realista5"]=Color3.new(0.7,0.65,0.6),["carnaval1"]=Color3.new(1,0.1,0.5),["carnaval2"]=Color3.new(1,0.8,0.1),["carnaval3"]=Color3.new(0.2,0.8,1),["carnaval4"]=Color3.new(0.8,0.2,1),["carnaval5"]=Color3.new(0.1,0.9,0.3),["halloween1"]=Color3.new(1,0.4,0),["halloween2"]=Color3.new(0.5,0.1,0.6),["halloween3"]=Color3.new(0.1,0.05,0.1),["halloween4"]=Color3.new(0.9,0.6,0.1),["halloween5"]=Color3.new(0.4,0.2,0.05),["natal1"]=Color3.new(0.8,0.1,0.1),["natal2"]=Color3.new(0.1,0.5,0.2),["natal3"]=Color3.new(1,0.85,0.3),["natal4"]=Color3.new(1,1,1),["natal5"]=Color3.new(0.7,0.15,0.15),["pascoa1"]=Color3.new(0.8,0.7,0.95),["pascoa2"]=Color3.new(0.7,0.9,0.8),["pascoa3"]=Color3.new(1,0.85,0.9),["pascoa4"]=Color3.new(0.95,0.9,0.7),["pascoa5"]=Color3.new(0.85,0.75,0.95),["festa1"]=Color3.new(1,0.3,0.5),["festa2"]=Color3.new(0.5,0.3,1),["festa3"]=Color3.new(1,0.8,0.2),["festa4"]=Color3.new(0.3,0.8,1),["festa5"]=Color3.new(0.8,1,0.3),["amor1"]=Color3.new(1,0.2,0.4),["amor2"]=Color3.new(1,0.4,0.6),["amor3"]=Color3.new(0.9,0.1,0.3),["amor4"]=Color3.new(1,0.6,0.7),["amor5"]=Color3.new(1,0.3,0.5),["tristeza1"]=Color3.new(0.4,0.5,0.7),["tristeza2"]=Color3.new(0.35,0.4,0.6),["tristeza3"]=Color3.new(0.5,0.55,0.75),["tristeza4"]=Color3.new(0.3,0.35,0.55),["tristeza5"]=Color3.new(0.45,0.5,0.7),["alegria1"]=Color3.new(1,0.9,0.3),["alegria2"]=Color3.new(1,0.7,0.2),["alegria3"]=Color3.new(1,0.85,0.5),["alegria4"]=Color3.new(1,0.95,0.4),["alegria5"]=Color3.new(1,0.75,0.35),["raiva1"]=Color3.new(0.9,0.1,0.1),["raiva2"]=Color3.new(0.7,0.05,0.05),["raiva3"]=Color3.new(1,0.2,0.1),["raiva4"]=Color3.new(0.8,0.15,0.05),["raiva5"]=Color3.new(0.6,0.02,0.02),["calma1"]=Color3.new(0.6,0.85,0.9),["calma2"]=Color3.new(0.7,0.9,0.85),["calma3"]=Color3.new(0.5,0.8,0.95),["calma4"]=Color3.new(0.8,0.92,0.9),["calma5"]=Color3.new(0.65,0.88,0.95),["energia1"]=Color3.new(1,0.5,0.1),["energia2"]=Color3.new(1,0.7,0.05),["energia3"]=Color3.new(1,0.3,0.2),["energia4"]=Color3.new(1,0.6,0.15),["energia5"]=Color3.new(0.9,0.4,0.1),["magia1"]=Color3.new(0.7,0.3,1),["magia2"]=Color3.new(0.5,0.2,0.9),["magia3"]=Color3.new(0.9,0.5,1),["magia4"]=Color3.new(0.6,0.1,0.8),["magia5"]=Color3.new(0.8,0.4,1),["veneno1"]=Color3.new(0.4,0.8,0.1),["veneno2"]=Color3.new(0.3,0.7,0.05),["veneno3"]=Color3.new(0.5,0.9,0.2),["veneno4"]=Color3.new(0.2,0.6,0.1),["veneno5"]=Color3.new(0.6,0.95,0.3),
            ["cafe"]=Color3.new(0.35,0.2,0.1),["cafeclaro"]=Color3.new(0.55,0.35,0.2),["cafeescuro"]=Color3.new(0.25,0.15,0.08),["capuccino"]=Color3.new(0.7,0.5,0.35),["latte"]=Color3.new(0.75,0.6,0.45),["mocha"]=Color3.new(0.45,0.3,0.2),["espresso"]=Color3.new(0.2,0.12,0.06),["caramelo2"]=Color3.new(0.8,0.5,0.2),["baunilha"]=Color3.new(0.95,0.9,0.75),["chocolate2"]=Color3.new(0.45,0.25,0.15),["chocolatebranco"]=Color3.new(0.95,0.9,0.8),["chocolatemilk"]=Color3.new(0.6,0.4,0.25),["morango"]=Color3.new(0.9,0.2,0.3),["morango2"]=Color3.new(1,0.3,0.4),["framboesa"]=Color3.new(0.85,0.2,0.4),["framboesa2"]=Color3.new(0.7,0.1,0.3),["amora"]=Color3.new(0.4,0.1,0.3),["amora2"]=Color3.new(0.5,0.15,0.35),["mirtilo"]=Color3.new(0.2,0.2,0.5),["mirtilo2"]=Color3.new(0.3,0.3,0.6),["uva2"]=Color3.new(0.45,0.25,0.55),["uva3"]=Color3.new(0.55,0.35,0.65),["limao2"]=Color3.new(0.8,1,0.1),["limao3"]=Color3.new(0.9,1,0.3),["lima"]=Color3.new(0.6,0.9,0.2),["lima2"]=Color3.new(0.7,0.95,0.3),["laranja2"]=Color3.new(1,0.6,0.1),["tangerina"]=Color3.new(1,0.5,0.1),["mexerica"]=Color3.new(1,0.55,0.15),["pessego2"]=Color3.new(1,0.75,0.6),["nectarina"]=Color3.new(1,0.6,0.4),["ameixa2"]=Color3.new(0.45,0.15,0.35),["ameixa3"]=Color3.new(0.35,0.1,0.3),["cereja"]=Color3.new(0.8,0.05,0.15),["cereja2"]=Color3.new(0.7,0.05,0.1),["melancia"]=Color3.new(0.95,0.3,0.35),["melao"]=Color3.new(0.85,0.9,0.5),["abacaxi"]=Color3.new(1,0.9,0.3),["manga"]=Color3.new(1,0.7,0.3),["mamao"]=Color3.new(1,0.65,0.3),["kiwi"]=Color3.new(0.6,0.8,0.2),["coco"]=Color3.new(0.6,0.45,0.3),["coco2"]=Color3.new(0.5,0.35,0.2),["abacate"]=Color3.new(0.55,0.65,0.3),["tomate"]=Color3.new(0.9,0.3,0.2),["cenoura"]=Color3.new(1,0.6,0.2),["abobora"]=Color3.new(0.9,0.45,0.1),["berinjela2"]=Color3.new(0.3,0.1,0.3),["pimentao"]=Color3.new(0.8,0.1,0.1),["alface"]=Color3.new(0.6,0.9,0.3),["couve"]=Color3.new(0.2,0.5,0.2),["espinafre"]=Color3.new(0.15,0.4,0.15),["brocolis"]=Color3.new(0.2,0.5,0.2),["milho"]=Color3.new(1,0.9,0.3),["trigo"]=Color3.new(0.9,0.8,0.5),["cevada"]=Color3.new(0.85,0.75,0.45),["centeio"]=Color3.new(0.7,0.6,0.4),["aveia"]=Color3.new(0.9,0.85,0.7),["canela"]=Color3.new(0.7,0.45,0.2),["cravo"]=Color3.new(0.5,0.3,0.15),["gengibre"]=Color3.new(0.85,0.7,0.4),["curcuma"]=Color3.new(1,0.8,0.1),["acafrao"]=Color3.new(1,0.7,0.1),["paprica"]=Color3.new(0.9,0.3,0.1),["pimenta"]=Color3.new(0.3,0.2,0.15),["mostarda"]=Color3.new(0.9,0.8,0.2),["ketchup"]=Color3.new(0.8,0.1,0.05),["maionese"]=Color3.new(0.98,0.95,0.85),["manteiga"]=Color3.new(1,0.95,0.7),["queijo"]=Color3.new(1,0.85,0.3),["presunto"]=Color3.new(0.9,0.6,0.6),["bacon"]=Color3.new(0.8,0.4,0.3),["salame"]=Color3.new(0.7,0.2,0.2),["carne"]=Color3.new(0.7,0.3,0.3),["carne2"]=Color3.new(0.6,0.25,0.25),["peixe"]=Color3.new(0.7,0.75,0.8),["camarao"]=Color3.new(1,0.7,0.6),["ovo"]=Color3.new(1,0.95,0.85),["gema"]=Color3.new(1,0.75,0.2),["clara"]=Color3.new(1,0.98,0.9),["leite"]=Color3.new(0.98,0.97,0.95),["mel"]=Color3.new(1,0.75,0.2),["acucar"]=Color3.new(0.98,0.98,0.98),["sal"]=Color3.new(0.95,0.95,0.97),["farinha"]=Color3.new(0.98,0.96,0.9),["arroz"]=Color3.new(0.98,0.97,0.95),["feijao"]=Color3.new(0.35,0.2,0.15),["feijao2"]=Color3.new(0.3,0.15,0.1),["lentilha"]=Color3.new(0.6,0.4,0.25),["grao"]=Color3.new(0.7,0.5,0.3),["soja"]=Color3.new(0.9,0.85,0.6),["noz"]=Color3.new(0.55,0.35,0.2),["amendoa"]=Color3.new(0.85,0.75,0.55),["castanha"]=Color3.new(0.5,0.3,0.15),["pistache"]=Color3.new(0.7,0.85,0.4),["avela"]=Color3.new(0.65,0.45,0.25),["melancia2"]=Color3.new(0.85,0.2,0.3),["papaia"]=Color3.new(1,0.6,0.4),["maracuja"]=Color3.new(1,0.85,0.3),["goiaba"]=Color3.new(1,0.55,0.5),["graviola"]=Color3.new(0.6,0.8,0.5),["acerola"]=Color3.new(0.85,0.1,0.15),["cupuacu"]=Color3.new(0.6,0.5,0.35),["cacau"]=Color3.new(0.4,0.25,0.15),["pitanga"]=Color3.new(0.9,0.15,0.2),["jabuticaba"]=Color3.new(0.25,0.1,0.2),["umbu"]=Color3.new(0.7,0.75,0.3),["caja"]=Color3.new(1,0.85,0.2),["buriti"]=Color3.new(0.9,0.5,0.1),["bacuri"]=Color3.new(0.9,0.8,0.4),["murici"]=Color3.new(0.9,0.75,0.3),["pequi"]=Color3.new(0.8,0.6,0.15),["guarana"]=Color3.new(0.8,0.1,0.1),["acai"]=Color3.new(0.25,0.1,0.3),["acai2"]=Color3.new(0.35,0.15,0.4)
        }

        local selectedColor = colorOptions[colorName]
        if not selectedColor then return end

        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

        local function pintar(prop)
            local changePropColor = prop:FindFirstChild("ChangePropColor")
            if changePropColor then
                pcall(function() changePropColor:InvokeServer(selectedColor) end)
                return
            end
            if Remote then
                pcall(function() Remote:InvokeServer("ChangePropColor", prop, selectedColor) end)
            end
        end

        pcall(function()
            local trafficCones = workspace:WaitForChild("WorkspaceCom"):WaitForChild("001_TrafficCones")
            for _, prop in ipairs(trafficCones:GetChildren()) do
                pintar(prop)
            end
        end)
    end
},
    { name = "SaveServer", usage = ";SaveServer [nome]", desc = "Salva o servidor atual", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local Players = game:GetService("Players")
    
    local nome = table.concat(args, " ")
    if nome == "" then return end

    local SRV_FILE = "saved_servers.json"
    local Servers = {}

    if isfile(SRV_FILE) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(SRV_FILE))
        end)
        if ok and data then Servers = data end
    end

    local placeId = game.PlaceId
    local jobId = game.JobId

    if jobId == "" then
        warn("[SaveServer] Não é possível salvar um servidor sem JobId.")
        return
    end

    Servers[nome] = {
        placeId = placeId,
        jobId = tostring(jobId)
    }

    pcall(function()
        writefile(SRV_FILE, HttpService:JSONEncode(Servers))
    end)
end },

{ name = "EnterServer", usage = ";EnterServer [nome]", desc = "Entra em um servidor salvo", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local TeleportService = game:GetService("TeleportService")
    local Players = game:GetService("Players")
    
    local nome = table.concat(args, " ")
    if nome == "" then return end

    local SRV_FILE = "saved_servers.json"
    local Servers = {}

    if isfile(SRV_FILE) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(SRV_FILE))
        end)
        if ok and data then Servers = data end
    end

    local info = Servers[nome]
    if not info then
        for savedName, savedInfo in pairs(Servers) do
            if savedName:lower() == nome:lower() then
                info = savedInfo
                break
            end
        end
    end

    if info and info.placeId and info.jobId then
        pcall(function()
            TeleportService:TeleportToPlaceInstance(info.placeId, info.jobId, Players.LocalPlayer)
        end)
    end
end },{ name = "BypassPropsHouse", usage = ";BypassPropsHouse on/off", desc = "Entra em todas as casas e desbloqueia os props", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    
    local Remotes = require(ReplicatedStorage.Packages.Remotes)

    local function findAllHouses()
        local houses = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:HasTag("PropertyPermissions") then
                table.insert(houses, obj)
            end
        end
        return houses
    end

    local function tryBecomeRoommateAll()
        for _, house in ipairs(findAllHouses()) do
            pcall(function()
                Remotes.fireServerComponent(house, "Permissions:AddRoommate", LocalPlayer)
            end)
        end
    end

    local function tryUnblockAll()
        for _, house in ipairs(findAllHouses()) do
            pcall(function()
                Remotes.invokeServerComponent(house, "Permissions:SetPropPlacementBlockedForOthers", false)
            end)
        end
    end

    if state == "off" then
        _G.BypassPropsActive = false
        if _G.BypassPropsThread then
            pcall(function() task.cancel(_G.BypassPropsThread) end)
            _G.BypassPropsThread = nil
        end
        return
    end

    if state ~= "on" then return end
    if _G.BypassPropsActive then return end

    _G.BypassPropsActive = true

    _G.BypassPropsThread = task.spawn(function()
        while _G.BypassPropsActive do
            tryBecomeRoommateAll()
            task.wait(0.5)
            tryUnblockAll()
            
            task.wait(3)
        end
    end)
end },
{ name = "RemoveBanHouse", usage = ";RemoveBanHouse", desc = "Remove os bans de todas as casas", exec = function(args)
    task.spawn(function()
        pcall(function()
            local lots = workspace:FindFirstChild("001_Lots")
            if lots then
                for _, obj in ipairs(lots:GetDescendants()) do
                    if obj.Name == "BannedBlock" then
                        pcall(function()
                            obj:Destroy()
                        end)
                    end
                end
            end
        end)

        pcall(function()
            for _, child in ipairs(workspace:GetChildren()) do
                if child.Name == "LotLazyLoadingTriggerAreas" then
                    pcall(function()
                        child:Destroy()
                    end)
                end
            end
        end)
    end)
end },{ name = "FlingSeatsTools", usage = ";FlingSeatsTools on/off", desc = "Ativa/Desativa Fling em Seats/Tools", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LP = Players.LocalPlayer

    if not _G.FlingSeatsTools then
        _G.FlingSeatsTools = {
            active = false,
            conn = nil,
            origC0 = {},
            origC1 = {},
            origGrip = {},
            origSeatPos = {}
        }
    end

    local C = _G.FlingSeatsTools

    local function getRoot(character)
        if not character then return nil end
        return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    end

    local function flingCharacter(character)
        local root = getRoot(character)
        if not root then return end
        local vel = root.Velocity
        root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
        RunService.RenderStepped:Wait()
        if root and root.Parent then
            root.Velocity = vel
        end
        RunService.Stepped:Wait()
        if root and root.Parent then
            root.Velocity = vel + Vector3.new(0, 0.1, 0)
        end
    end

    local function ativar()
        C.active = true

        local function processarWeld(weld)
            if not weld:IsA("Weld") and not weld:IsA("JointInstance") then return end
            if not weld.Part0 or not weld.Part1 then return end
            local p0 = weld.Part0
            local p1 = weld.Part1
            if p0:IsDescendantOf(LP.Character) or p1:IsDescendantOf(LP.Character) then
                if not C.origC0[weld] then C.origC0[weld] = weld.C0 end
                if not C.origC1[weld] then C.origC1[weld] = weld.C1 end
                weld.C0 = CFrame.new(0, 0, 0)
                weld.C1 = CFrame.new(0, 0, 0)
            end
        end

        local function processarSeat(seat)
            if not seat:IsA("Seat") and not seat:IsA("VehicleSeat") then return end
            if not C.origSeatPos[seat] then C.origSeatPos[seat] = seat.CFrame end
            seat.CFrame = seat.CFrame * CFrame.new(0, 5, 0)
            for _, child in ipairs(seat:GetChildren()) do
                if child:IsA("Weld") or child:IsA("JointInstance") then
                    processarWeld(child)
                end
            end
            local occupant = seat.Occupant
            if occupant then
                local char = occupant.Parent
                if char then
                    flingCharacter(char)
                end
            end
        end

        local function processarTool(tool)
            if not tool:IsA("Tool") then return end
            if not tool:FindFirstChild("Handle") then return end
            for _, weld in ipairs(tool:GetDescendants()) do
                if weld:IsA("Weld") or weld:IsA("JointInstance") then
                    processarWeld(weld)
                end
            end
            if tool.Parent == LP.Character then
                local char = LP.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local root = getRoot(char)
                        if root then
                            root.Velocity = root.Velocity * 10000 + Vector3.new(0, 10000, 0)
                            RunService.RenderStepped:Wait()
                            root.Velocity = root.Velocity / 10000
                        end
                    end
                end
            end
        end

        local function processarTudo()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Seat") or obj:IsA("VehicleSeat") then
                    processarSeat(obj)
                elseif obj:IsA("Tool") then
                    processarTool(obj)
                elseif obj:IsA("Weld") or obj:IsA("JointInstance") then
                    processarWeld(obj)
                end
            end
        end

        processarTudo()

        if C.conn then C.conn:Disconnect() end
        C.conn = RunService.Heartbeat:Connect(function()
            if not C.active then return end
            local char = LP.Character
            if not char then return end
            local root = getRoot(char)
            if root then
                local vel = root.Velocity
                root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
                RunService.RenderStepped:Wait()
                if root and root.Parent then
                    root.Velocity = vel
                end
                RunService.Stepped:Wait()
                if root and root.Parent then
                    root.Velocity = vel + Vector3.new(0, 0.1, 0)
                end
            end
        end)
    end

    local function desativar()
        C.active = false
        if C.conn then
            C.conn:Disconnect()
            C.conn = nil
        end
        for weld, c0 in pairs(C.origC0) do
            if weld and weld.Parent then
                weld.C0 = c0
            end
        end
        for weld, c1 in pairs(C.origC1) do
            if weld and weld.Parent then
                weld.C1 = c1
            end
        end
        for seat, pos in pairs(C.origSeatPos) do
            if seat and seat.Parent then
                seat.CFrame = pos
            end
        end
        table.clear(C.origC0)
        table.clear(C.origC1)
        table.clear(C.origGrip)
        table.clear(C.origSeatPos)
    end

    if state == "on" then
        ativar()
    elseif state == "off" then
        desativar()
    end
end },
{ name = "TpMyCar", usage = ";TpMyCar [nick]", desc = "Teleporta seu carro para perto do jogador", exec = function(args)
    local query = args[1]
    if not query then return end

    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local workspace = game:GetService("Workspace")

    query = query:lower()
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target then return end

    local vehicles = workspace:FindFirstChild("Vehicles")
    if not vehicles then return end
    local car = vehicles:FindFirstChild(player.Name .. "Car")
    if not car then return end

    local character = target.Character
    if not character then return end

    local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")
    if not torso then return end

    local torsoPos = torso.Position
    local lookVector = torso.CFrame.LookVector

    local offset = Vector3.new(0, 0, 6)
    local targetPos = torsoPos + lookVector * offset.Z

    local targetCFrame = CFrame.new(targetPos) * (torso.CFrame - torso.CFrame.Position)

    pcall(function()
        car:PivotTo(targetCFrame)
    end)
end },
{ name = "BotDance", usage = ";BotDance on/off [velocidade]", desc = "Faz o boneco de props dançar", exec = function(args)
    local state = args[1] and args[1]:lower()

    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local player = game.Players.LocalPlayer
    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    if state == "off" then
        _G.BotSarradorActive = false
        if _G.BotDanceConnection then
            _G.BotDanceConnection:Disconnect()
            _G.BotDanceConnection = nil
        end
        if _G.BotDanceProps then
            for _, prop in ipairs(_G.BotDanceProps) do
                if prop and prop.Parent and Remote then
                    pcall(function() Remote:InvokeServer("EndPreview", prop) end)
                end
            end
            _G.BotDanceProps = nil
        end
        return
    end

    if state ~= "on" then return end

    local danceSpeed = tonumber(args[2]) or 1
    if danceSpeed <= 0 then danceSpeed = 1 end

    if _G.BotSarradorActive then
        _G.BotDanceSpeed = danceSpeed
        return
    end

    _G.BotDanceSpeed = danceSpeed

    local POSICAO_ALVO = Vector3.new(-27, 38, -32)
    local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
    if not workspaceCom then return end
    local PASTA_PROPS = workspaceCom:FindFirstChild("001_TrafficCones")
    if not PASTA_PROPS then return end

    local cframes = {
        [1] = CFrame.new(-28.036100387573242, 31.39042091369629, -22.74000358581543, 0.995908, 0.089668, 0.011213, -0.009796, -0.016228, 0.999820, 0.089834, -0.995840, -0.015283),
        [2] = CFrame.new(-22.337772369384766, 3.6864051818847656, -27.01578140258789, 0.975263, 0.175056, -0.134973, 0.139649, -0.014612, 0.990093, 0.171349, -0.984450, -0.038697),
        [3] = CFrame.new(-24.37704086303711, 13.883012771606445, -24.75556182861328, 0.975263, 0.102861, -0.195658, 0.139649, 0.399426, 0.906067, 0.171350, -0.910977, 0.375181),
        [4] = CFrame.new(-39.10113525390625, 19.544530868530273, -26.63778305053711, 0.987320, 0.143057, 0.068807, -0.080292, 0.076119, 0.993861, 0.136941, -0.986783, 0.086640),
        [5] = CFrame.new(-28.18661880493164, 22.7297306060791, -22.197513580322266, 0.989096, 0.147273, -0.000000, 0.000000, -0.000000, 1.000000, 0.147273, -0.989096, -0.000000),
        [6] = CFrame.new(-17.27086067199707, 19.310577392578125, -24.36148452758789, 0.983801, 0.178186, -0.019656, -0.009458, 0.161085, 0.986895, 0.179017, -0.970722, 0.160161),
        [7] = CFrame.new(-33.62523651123047, -1.3948707580566406, -26.263866424560547, 0.989100, 0.147246, -0.000060, 0.000067, -0.000045, 1.000000, 0.147246, -0.989100, -0.000055),
        [8] = CFrame.new(-33.01759719848633, 3.2428245544433594, -26.198013305664062, 0.979402, 0.088606, 0.181439, -0.157184, -0.229475, 0.960539, 0.126745, -0.969274, -0.210821),
        [9] = CFrame.new(-19.841938018798828, 25.088504791259766, -21.244647979736328, 0.983802, 0.178176, -0.019680, -0.009438, 0.161119, 0.986890, 0.179011, -0.970718, 0.160191),
        [10] = CFrame.new(-28.031400680541992, 45.01426315307617, -22.020187377929688, 0.989866, 0.141886, -0.005728, 0.000024, 0.040174, 0.999193, 0.142002, -0.989068, 0.039764),
        [11] = CFrame.new(-31.335289001464844, 13.57012939453125, -24.988859176635742, 0.979402, 0.168835, 0.110751, -0.157184, 0.293209, 0.943038, 0.126745, -0.941022, 0.313708),
        [12] = CFrame.new(-34.142669677734375, 31.60045623779297, -22.660179138183594, 0.989138, 0.134770, 0.058669, -0.053355, -0.042714, 0.997662, 0.136961, -0.989956, -0.035059),
        [13] = CFrame.new(-22.32540512084961, 31.38629913330078, -21.216014862060547, 0.989626, 0.137306, 0.042282, -0.028869, -0.098254, 0.994743, 0.140738, -0.985644, -0.093270),
        [14] = CFrame.new(-37.04008102416992, 25.401622772216797, -23.300291061401367, 0.987322, 0.143047, 0.068796, -0.080276, 0.076087, 0.993864, 0.136935, -0.986787, 0.086605),
        [15] = CFrame.new(-21.639930725097656, -1.0972518920898438, -27.79381561279297, 0.989074, 0.147421, -0.000028, 0.000035, -0.000051, 1.000000, 0.147421, -0.989074, -0.000055)
    }

    local baseOriginal = cframes[1]
    local propsData = {}
    local propsLista = {}

    local function encontrarEOrganizarProps()
        local todosProps = {}
        local nomeAlvo = "Prop" .. player.Name

        for _, obj in pairs(PASTA_PROPS:GetChildren()) do
            if string.find(obj.Name, nomeAlvo) then
                table.insert(todosProps, obj)
            end
        end

        table.sort(todosProps, function(a, b)
            local numA = tonumber(a.Name:match("%d+$")) or 0
            local numB = tonumber(b.Name:match("%d+$")) or 0
            return numA < numB
        end)

        return todosProps
    end

    local todosProps = encontrarEOrganizarProps()

    for i = 1, math.min(15, #todosProps) do
        local prop = todosProps[i]
        local cframeOriginal = cframes[i]
        local rotacaoOriginal = cframeOriginal - cframeOriginal.Position
        local offsetPosicao = cframeOriginal.Position - baseOriginal.Position
        local novoCFrame = CFrame.new(POSICAO_ALVO + offsetPosicao) * rotacaoOriginal

        if Remote then
            pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, novoCFrame) end)
            pcall(function() Remote:InvokeServer("EndPreview", prop) end)
        end

        propsData[i] = {
            prop = prop,
            cframeBase = novoCFrame
        }
        table.insert(propsLista, prop)
        task.wait(0.15)
    end

    _G.BotDanceProps = propsLista
    _G.BotSarradorActive = true
    task.wait(1)

    local tronco = propsData[5]
    local bracoEsq = {ombro = propsData[4], mao = propsData[14]}
    local bracoDir = {ombro = propsData[9], mao = propsData[6]}
    local pernaEsq = {quadril = propsData[7], pe = propsData[15]}
    local pernaDir = {quadril = propsData[2], pe = propsData[8]}

    if not tronco or not bracoEsq.ombro or not bracoDir.ombro or not pernaEsq.quadril or not pernaDir.quadril then
        _G.BotSarradorActive = false
        return
    end

    local offsetMaoEsq = bracoEsq.ombro.cframeBase:ToObjectSpace(bracoEsq.mao.cframeBase)
    local offsetMaoDir = bracoDir.ombro.cframeBase:ToObjectSpace(bracoDir.mao.cframeBase)
    local offsetPeEsq = pernaEsq.quadril.cframeBase:ToObjectSpace(pernaEsq.pe.cframeBase)
    local offsetPeDir = pernaDir.quadril.cframeBase:ToObjectSpace(pernaDir.pe.cframeBase)

    local posBracoFrente = CFrame.Angles(math.rad(-80), 0, 0)
    local posDescanso = CFrame.Angles(0, 0, 0)
    local posPernaDobra = CFrame.Angles(math.rad(-15), 0, 0)
    local tempo = 0

    if _G.BotDanceConnection then _G.BotDanceConnection:Disconnect() end

    _G.BotDanceConnection = RunService.Heartbeat:Connect(function()
        if not _G.BotSarradorActive then return end

        local speed = _G.BotDanceSpeed or 1
        tempo = tempo + 0.08 * speed

        local ondaRitmo = math.sin(tempo * 10)
        local forcaBraco = (ondaRitmo + 1) / 2
        local rotBraco = posDescanso:Lerp(posBracoFrente, forcaBraco)

        local novoOmbroEsq = bracoEsq.ombro.cframeBase * rotBraco
        local novaMaoEsq = novoOmbroEsq * offsetMaoEsq

        local novoOmbroDir = bracoDir.ombro.cframeBase * rotBraco
        local novaMaoDir = novoOmbroDir * offsetMaoDir

        local ondaCorpo = math.sin(tempo * 5)
        local rotTronco = CFrame.Angles(0, 0, math.rad(ondaCorpo * 15))
        local novoTronco = tronco.cframeBase * rotTronco

        local rotPernaEsq = posDescanso:Lerp(posPernaDobra, forcaBraco)
        local novoQuadrilEsq = pernaEsq.quadril.cframeBase * rotPernaEsq
        local novoPeEsq = novoQuadrilEsq * offsetPeEsq

        local rotPernaDir = posDescanso:Lerp(posPernaDobra, forcaBraco)
        local novoQuadrilDir = pernaDir.quadril.cframeBase * rotPernaDir
        local novoPeDir = novoQuadrilDir * offsetPeDir

        local function mover(item, cf)
            if item and item.prop and item.prop.Parent and Remote then
                task.spawn(function()
                    pcall(function() Remote:InvokeServer("SetCurrentCFrame", item.prop, cf) end)
                end)
            end
        end

        mover(tronco, novoTronco)
        mover(bracoEsq.ombro, novoOmbroEsq)
        mover(bracoEsq.mao, novaMaoEsq)
        mover(bracoDir.ombro, novoOmbroDir)
        mover(bracoDir.mao, novaMaoDir)
        mover(pernaEsq.quadril, novoQuadrilEsq)
        mover(pernaEsq.pe, novoPeEsq)
        mover(pernaDir.quadril, novoQuadrilDir)
        mover(pernaDir.pe, novoPeDir)
    end)
end },
    { name = "serverhop", usage = ";serverhop", desc = "Troca para um servidor aleatorio", exec = function(args)
        local PlaceId = game.PlaceId
        local JobId = game.JobId
        local servers = {}
        local req = game:HttpGet("https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true")
        local body = HttpService:JSONDecode(req)
        if body and body.data then
            for i, v in next, body.data do
                if type(v) == "table" and tonumber(v.playing) and tonumber(v.maxPlayers) and v.playing < v.maxPlayers and v.id ~= JobId then
                    table.insert(servers, 1, v.id)
                end
            end
        end
        if #servers > 0 then
            TeleportService:TeleportToPlaceInstance(PlaceId, servers[math.random(1, #servers)], Players.LocalPlayer)
        end
    end },
    { name = "SendText", usage = ";SendText [texto]", desc = "Envia texto nos letreiros e teleporta", exec = function(args)
        local texto = table.concat(args, " ")
        if texto == "" then return end
        local char = player.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local RE = ReplicatedStorage:FindFirstChild("RE")
        if not RE then return end
        local cemetery = RE:FindFirstChild("1Cemeter1y")
        if not cemetery then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local function teleportAndFire(pos, wordId)
            if hum then hum:ChangeState(Enum.HumanoidStateType.Physics) hum.WalkSpeed = 0 end
            root.Anchored = true
            root.CFrame = CFrame.new(pos)
            task.wait(0.5)
            root.Anchored = false
            if hum then hum.WalkSpeed = 16 hum:ChangeState(Enum.HumanoidStateType.Running) end
            task.wait(0.5)
            cemetery:FireServer("ReturningCommercialWords", wordId, "", texto)
            task.wait(1)
        end
        teleportAndFire(Vector3.new(-632, 24, 364), 2)
        teleportAndFire(Vector3.new(360, 56, 579), 1)
        teleportAndFire(Vector3.new(-237, 87, -546), 3)
    end },
        { name = "spawnkid", usage = ";spawnkid on/off", desc = "Spawna ou remove o child", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then pcall(function() ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Bab1yFollo1w"):FireServer("SpawnChild", "BabyBoy") end)
        elseif state == "off" then pcall(function() ReplicatedStorage.RE["1Bab1yFollo1w"]:FireServer("DeleteFollowCharacter") end) end
    end },
    { name = "bngh", usage = ";bngh on/off [nick]", desc = "Child bate na cabeca do jogador", exec = function(args)
        local state = args[1] and args[1]:lower()
        local query = args[2]
        if state == "on" then
            if not query then return end
            local target = findPlayer(query)
            if not target then return end
            if banghdAtivo then if bnghonn then bnghonn:Disconnect() end end
            banghdAtivo = true
            banghdTarget = target
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if not npc then pcall(function() ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Bab1yFollo1w"):FireServer("SpawnChild", "BabyBoy") end) task.wait(1) npc = workspace[Player.Name]:FindFirstChild("FollowCharacter") end
            if npc then
                local humanoid = npc:WaitForChild("Humanoid")
                humanoid.PlatformStand = true
                local t = 0
                bnghonn = RunService.Heartbeat:Connect(function(dt)
                    if not banghdAtivo or not banghdTarget or not banghdTarget.Character then
                        if bnghonn then bnghonn:Disconnect() end
                        banghdAtivo = false
                        if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
                        return
                    end
                    local targChar = banghdTarget.Character
                    local head = targChar:FindFirstChild("Head")
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if head and root then
                        t = t + dt * 4
                        local forward = math.abs(math.sin(t)) * 2
                        root.CFrame = head.CFrame * CFrame.new(0, 1, -forward) * CFrame.Angles(0, math.rad(180), 0)
                    end
                end)
            end
        elseif state == "off" then
            banghdAtivo = false
            if bnghonn then bnghonn:Disconnect() bnghonn = nil end
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
        end
    end },
 { name = "PropTrolling", usage = ";PropTrolling on/off", desc = "Ativa/desativa todos os sistemas de trolling", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()

    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    local function prepararProps()
        local propsFolder = Workspace:FindFirstChild("WorkspaceCom")
        if not propsFolder then return {} end
        propsFolder = propsFolder:FindFirstChild("001_TrafficCones")
        if not propsFolder then return {} end

        local encontrados = {}
        for _, obj in ipairs(propsFolder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(encontrados, obj)
                if #encontrados >= 15 then break end
            end
        end
        return encontrados
    end

    local function moverProp(prop, cf)
        if not prop or not prop.Parent then return end
        local setRemote = prop:FindFirstChild("SetCurrentCFrame")
        if setRemote then
            if setRemote:IsA("RemoteFunction") then
                pcall(function() setRemote:InvokeServer(cf) end)
            else
                pcall(function() setRemote:FireServer(cf) end)
            end
            return
        end
        if Remote then
            pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, cf) end)
            pcall(function() Remote:InvokeServer("EndPreview", prop) end)
        end
    end

    if state == "off" then
        _G.PropTrollingAtivo = false
        _G.CastigoCruelAtivo = false
        _G.PropKillAtivo = false
        _G.TrollBuxAtivo = false
        _G.EspiralAtivo = false

        if _G.CruelThread then pcall(function() task.cancel(_G.CruelThread) end) _G.CruelThread = nil end
        if _G.KillThread then pcall(function() task.cancel(_G.KillThread) end) _G.KillThread = nil end
        if _G.TrollThread then pcall(function() task.cancel(_G.TrollThread) end) _G.TrollThread = nil end
        if _G.EspiralConnection then _G.EspiralConnection:Disconnect() _G.EspiralConnection = nil end

        return
    end

    if state ~= "on" then return end

    _G.PropTrollingAtivo = true
    _G.CastigoCruelAtivo = true
    _G.PropKillAtivo = true
    _G.TrollBuxAtivo = true
    _G.EspiralAtivo = true

    local propRemotesCruel = prepararProps()
    local propRemotesKill = prepararProps()
    local propRemotesTroll = prepararProps()
    local PropsEspiral = {}

    local function getPlayerSize(alvo)
        local targetChar = alvo.Character
        if not targetChar then return 1 end
        local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
        if not humanoid then return 1 end
        local scale = 1
        local humanoidRootPart = targetChar:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            local rootSize = humanoidRootPart.Size
            scale = (rootSize.X + rootSize.Z) / 4
        end
        if scale < 0.7 then scale = 0.7 end
        if scale > 1.8 then scale = 1.8 end
        return scale
    end

    local function iniciarCastigoCruel(alvo)
        if _G.CruelThread then pcall(function() task.cancel(_G.CruelThread) end) end
        _G.CruelThread = task.spawn(function()
            local scale = getPlayerSize(alvo)
            local extraSpace = 0.2
            local baseOffsets = {
                Vector3.new(0, 4.8, 0), Vector3.new(-1.5, 3.0, 0), Vector3.new(1.5, 3.0, 0),
                Vector3.new(0, 3.0, 1.5), Vector3.new(0, 3.0, -1.5), Vector3.new(-1.5, 1.0, 0),
                Vector3.new(1.5, 1.0, 0), Vector3.new(0, 1.0, 1.5), Vector3.new(0, 1.0, -1.5),
                Vector3.new(-1.5, -1.0, 0), Vector3.new(1.5, -1.0, 0), Vector3.new(0, -1.0, 1.5),
                Vector3.new(0, -1.0, -1.5), Vector3.new(-1.5, -4.0, 0), Vector3.new(1.5, -4.0, 0)
            }
            local minScale = 0.7
            local adjustedScale = math.max(scale, minScale)
            local offsets = {}
            for i, offset in ipairs(baseOffsets) do
                offsets[i] = Vector3.new(
                    offset.X * adjustedScale + (offset.X > 0 and extraSpace or -extraSpace),
                    offset.Y,
                    offset.Z * adjustedScale + (offset.Z > 0 and extraSpace or -extraSpace)
                )
            end
            local prisonPositions = {}
            local desceu = false
            local bolaAtiva = false

            while _G.PropTrollingAtivo and alvo and alvo.Parent and alvo.Character do
                local targetChar = alvo.Character
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                if hrp and humanoid and humanoid.Health > 0 then
                    if not desceu then
                        for i, prop in ipairs(propRemotesCruel) do
                            local offset = offsets[i] or Vector3.new(0, 0, 0)
                            prisonPositions[i] = hrp.Position + offset
                            moverProp(prop, CFrame.new(prisonPositions[i]))
                        end
                        desceu = true
                    end
                    local newScale = getPlayerSize(alvo)
                    local newAdjustedScale = math.max(newScale, minScale)
                    if newAdjustedScale ~= adjustedScale then
                        adjustedScale = newAdjustedScale
                        for i, offset in ipairs(baseOffsets) do
                            offsets[i] = Vector3.new(
                                offset.X * adjustedScale + (offset.X > 0 and extraSpace or -extraSpace),
                                offset.Y,
                                offset.Z * adjustedScale + (offset.Z > 0 and extraSpace or -extraSpace)
                            )
                        end
                        for i, prop in ipairs(propRemotesCruel) do
                            local offset = offsets[i] or Vector3.new(0, 0, 0)
                            prisonPositions[i] = hrp.Position + offset
                            moverProp(prop, CFrame.new(prisonPositions[i]))
                        end
                    end
                    local currentPos = hrp.Position
                    local teleported = false
                    for i, pos in pairs(prisonPositions) do
                        if (currentPos - pos).Magnitude > 10 then
                            teleported = true
                            break
                        end
                    end
                    if teleported then
                        for i, prop in ipairs(propRemotesCruel) do
                            local offset = offsets[i] or Vector3.new(0, 0, 0)
                            prisonPositions[i] = hrp.Position + offset
                            moverProp(prop, CFrame.new(prisonPositions[i]))
                        end
                    end
                    if not bolaAtiva then
                        bolaAtiva = true
                        task.spawn(function()
                            local serverBalls = workspace.WorkspaceCom:WaitForChild("001_SoccerBalls")
                            local bola = serverBalls:FindFirstChild("Soccer" .. player.Name)
                            if not bola then
                                local backpack = player:WaitForChild("Backpack")
                                if not backpack:FindFirstChild("SoccerBall") then
                                    pcall(function() ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "SoccerBall") end)
                                end
                                repeat task.wait() until backpack:FindFirstChild("SoccerBall")
                                backpack.SoccerBall.Parent = player.Character
                                repeat task.wait() until serverBalls:FindFirstChild("Soccer" .. player.Name)
                                if player.Character and player.Character:FindFirstChild("SoccerBall") then
                                    player.Character.SoccerBall.Parent = backpack
                                end
                                bola = serverBalls:FindFirstChild("Soccer" .. player.Name)
                            end
                            if bola then
                                bola.CanCollide = false
                                bola.Massless = true
                                bola.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)
                                if bola:FindFirstChildWhichIsA("BodyVelocity") then bola:FindFirstChildWhichIsA("BodyVelocity"):Destroy() end
                                local bv = Instance.new("BodyVelocity")
                                bv.Velocity = Vector3.new(3.15e10, 3.15e10, 3.15e10)
                                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                bv.P = 9e900
                                bv.Parent = bola
                                while _G.PropTrollingAtivo and alvo and alvo.Parent and alvo.Character do
                                    local targetChar = alvo.Character
                                    local troot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
                                    if troot then
                                        if troot.Velocity.Magnitude > 0 then
                                            bola.CFrame = CFrame.new(
                                                troot.Position.X + (troot.Velocity.X / 1.5),
                                                troot.Position.Y + (troot.Velocity.Y / 1.5),
                                                troot.Position.Z + (troot.Velocity.Z / 1.5)
                                            )
                                            bola.Orientation = bola.Orientation + Vector3.new(45, 60, 30)
                                        else
                                            for _, v in pairs(targetChar:GetChildren()) do
                                                if v:IsA("BasePart") and v.CanCollide and not v.Anchored then
                                                    bola.CFrame = v.CFrame
                                                    task.wait(1/6000)
                                                end
                                            end
                                        end
                                    end
                                    task.wait(1/6000)
                                end
                                bv:Destroy()
                            end
                        end)
                    end
                end
                task.wait(0.05)
            end
        end)
    end

    local function ataqueInstantaneo(alvo)
        if _G.KillThread then pcall(function() task.cancel(_G.KillThread) end) end
        _G.KillThread = task.spawn(function()
            local infiniteUp = CFrame.new(0, math.huge, 0)
            local infiniteDown = CFrame.new(0, -math.huge, 0)
            local offsets = {
                Vector3.new(0, -2, 0), Vector3.new(0, -2, 0), Vector3.new(0, -2, 0),
                Vector3.new(0, -2, 0), Vector3.new(0, -2, 0), Vector3.new(0, -2, 0),
                Vector3.new(0, -2, 0), Vector3.new(2, -2, 0), Vector3.new(2, -2, 0),
                Vector3.new(-2, -2, 0), Vector3.new(-2, -2, 0), Vector3.new(0, -2, 2),
                Vector3.new(0, -2, -2), Vector3.new(1.5, -2, 1.5), Vector3.new(-1.5, -2, -1.5)
            }
            while _G.PropTrollingAtivo and alvo and alvo.Parent and alvo.Character do
                local targetChar = alvo.Character
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                if hrp and humanoid and humanoid.Health > 0 then
                    if humanoid.Sit then
                        for _, prop in ipairs(propRemotesKill) do moverProp(prop, infiniteDown) end
                        task.wait()
                        for _, prop in ipairs(propRemotesKill) do moverProp(prop, infiniteUp) end
                    else
                        for i, prop in ipairs(propRemotesKill) do
                            local offset = offsets[i] or Vector3.new(0, -2, 0)
                            local followCF = hrp.CFrame * CFrame.new(offset)
                            moverProp(prop, followCF)
                        end
                    end
                end
                task.wait()
            end
        end)
    end

    local function iniciarTroll(alvo)
        if _G.TrollThread then pcall(function() task.cancel(_G.TrollThread) end) end
        _G.TrollThread = task.spawn(function()
            local time = 0
            while _G.PropTrollingAtivo and alvo and alvo.Parent and alvo.Character do
                local targetChar = alvo.Character
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                if hrp and humanoid and humanoid.Health > 0 then
                    time = time + 0.016
                    local radius = 3
                    local angle = time * 3
                    for i, prop in ipairs(propRemotesTroll) do
                        local offsetAngle = angle + (i / #propRemotesTroll) * math.pi * 2
                        local x = math.cos(offsetAngle) * radius
                        local z = math.sin(offsetAngle) * radius
                        local y = math.sin(time * 2 + i) * 3
                        local trollCF = hrp.CFrame * CFrame.new(x, y - 2, z)
                        moverProp(prop, trollCF)
                    end
                end
                task.wait(0.016)
            end
        end)
    end

    local function iniciarEspiral(alvo)
        if _G.EspiralConnection then _G.EspiralConnection:Disconnect() _G.EspiralConnection = nil end
        local INTERVALO = 0.18
        local ALTURA_MIN = -2.7
        local ALTURA_MAX = 3.2
        local RAIO_MIN = 1.1
        local RAIO_MAX = 2.0
        local VELOCIDADE_SUBIDA = 1.4
        local VELOCIDADE_ROTACAO = 0.5
        local tempoEspiral = 0
        local acumuladoEspiral = 0

        local Folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if Folder then
            for _, prop in ipairs(Folder:GetChildren()) do
                if string.find(prop.Name, "Prop" .. player.Name) then
                    if not PropsEspiral[prop] then
                        PropsEspiral[prop] = {
                            Fase = math.random() * math.pi * 2,
                            Rotacao = math.random() * math.pi * 2
                        }
                    end
                end
            end
        end

        _G.EspiralConnection = RunService.Heartbeat:Connect(function(dt)
            if not _G.PropTrollingAtivo or not alvo or not alvo.Parent or not alvo.Character then return end
            tempoEspiral = tempoEspiral + dt
            acumuladoEspiral = acumuladoEspiral + dt
            if acumuladoEspiral < INTERVALO then return end
            acumuladoEspiral = 0
            local targetChar = alvo.Character
            local hrp = targetChar:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local lista = {}
            for prop, data in pairs(PropsEspiral) do
                if prop.Parent then
                    table.insert(lista, {Prop = prop, Data = data})
                else
                    PropsEspiral[prop] = nil
                end
            end
            local total = #lista
            if total == 0 then return end
            for i, item in ipairs(lista) do
                local data = item.Data
                local progresso = (total == 1) and 0.5 or (i - 1) / (total - 1)
                local altura = ALTURA_MAX + (ALTURA_MIN - ALTURA_MAX) * progresso
                altura = altura + math.sin(tempoEspiral * VELOCIDADE_SUBIDA + data.Fase) * 0.35
                local raio = RAIO_MIN + math.sin(progresso * math.pi) * (RAIO_MAX - RAIO_MIN)
                local angulo = data.Rotacao + tempoEspiral * VELOCIDADE_ROTACAO + progresso * math.pi * 4
                local x = math.cos(angulo) * raio
                local z = math.sin(angulo) * raio
                local posicao = hrp.Position + Vector3.new(x, altura, z)
                local cframe = CFrame.new(posicao) * CFrame.Angles(0, -angulo, 0)
                moverProp(item.Prop, cframe)
            end
        end)
    end

    mouse.Button1Down:Connect(function()
        if not _G.PropTrollingAtivo then return end
        local target = mouse.Target
        if target and target.Parent then
            local targetPlr = Players:GetPlayerFromCharacter(target.Parent) or Players:GetPlayerFromCharacter(target.Parent.Parent)
            if targetPlr and targetPlr ~= player then
                iniciarCastigoCruel(targetPlr)
                ataqueInstantaneo(targetPlr)
                iniciarTroll(targetPlr)
                iniciarEspiral(targetPlr)
            end
        end
    end)
end },
{ name = "AntLag", usage = ";AntLag [nick]", desc = "Remove tudo que tiver o nome do jogador", exec = function(args)
    local query = args[1]
    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer

    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p.Name
                break
            end
        end
    end

    if not target then return end

    local function containsTarget(name)
        return string.find(string.lower(name), string.lower(target), 1, true) ~= nil
    end

    local function removeObject(obj)
        if obj == Workspace then return end
        if containsTarget(obj.Name) then
            pcall(function() obj:Destroy() end)
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        removeObject(obj)
    end

    if _G.AntLagConnection then
        _G.AntLagConnection:Disconnect()
    end

    _G.AntLagConnection = Workspace.DescendantAdded:Connect(function(obj)
        removeObject(obj)
    end)
end },
{ name = "CouchTrolling", usage = ";CouchTrolling on/off [nick]", desc = "Fatal Fling com o sofá", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    local Mouse = LocalPlayer:GetMouse()

    if state == "off" then
        _G.CouchTrollingAtivo = false
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        
        if char then
            local tool = char:FindFirstChild("Couch")
            if tool and LocalPlayer:FindFirstChild("Backpack") then 
                tool.Parent = LocalPlayer.Backpack 
            end
        end

        if hrp then
            hrp.Velocity = Vector3.zero
            hrp.RotVelocity = Vector3.zero
            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then
                    v:Destroy()
                end
            end
        end
        return
    end

    if state ~= "on" then return end
    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target then return end

    _G.CouchTrollingAtivo = true
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")

    local temCouch = LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Couch") or char:FindFirstChild("Couch")
    if not temCouch then
        pcall(function()
            game:GetService("ReplicatedStorage").RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "Couch")
        end)
    end

    task.spawn(function()
        local maxTries = 30
        local tries = 0
        repeat
            task.wait(0.1)
            tries = tries + 1
        until (LocalPlayer.Backpack:FindFirstChild("Couch") or char:FindFirstChild("Couch")) or tries >= maxTries
        
        local tool = LocalPlayer.Backpack:FindFirstChild("Couch")
        if tool and not char:FindFirstChild("Couch") then
            tool.Parent = char
        end
    end)

    task.spawn(function()
        while _G.CouchTrollingAtivo do
            task.wait(0.1)
            local tChar = target.Character
            local tHRP = tChar and tChar:FindFirstChild("HumanoidRootPart")
            local myChar = LocalPlayer.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

            if not _G.CouchTrollingAtivo or not myHRP or not tHRP then break end

            myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 2, 0)
            
            local bv = myHRP:FindFirstChild("BodyVelocity") or Instance.new("BodyVelocity")
            bv.Name = "BodyVelocity"
            bv.Velocity = Vector3.new(1e6, 1e6, 1e6)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Parent = myHRP
            
            local bg = myHRP:FindFirstChild("BodyGyro") or Instance.new("BodyGyro")
            bg.Name = "BodyGyro"
            bg.CFrame = CFrame.new(0, 0, 0)
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.Parent = myHRP
        end
    end)
end },{ name = "cegar", usage = ";cegar on [nick] / ;cegar off", desc = "Cega jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("PropEditable_Request")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local player = game.Players.LocalPlayer

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        return list
    end

    if state == "off" then
        _G.cegarActive = false
        if _G.cegarConnection then _G.cegarConnection:Disconnect() _G.cegarConnection = nil end
        if _G.cegarProps then
            for _, prop in ipairs(_G.cegarProps) do
                if prop and prop.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", prop) end) end
            end
            _G.cegarProps = nil
        end
        _G.cegarTarget = nil
        return
    end

    if state ~= "on" then return end
    local query = args[2]
    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(game.Players:GetPlayers()) do
        if p ~= player then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end
    if not target then return end

    _G.cegarTarget = target
    if _G.cegarActive then
        if _G.cegarConnection then _G.cegarConnection:Disconnect() end
        if _G.cegarProps then
            for _, prop in ipairs(_G.cegarProps) do
                if prop and prop.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", prop) end) end
            end
        end
    end
    _G.cegarActive = true

    local myProps = getMyProps()
    if #myProps == 0 then _G.cegarActive = false return end

    _G.cegarProps = {}
    local offsets = {}
    local totalProps = #myProps
    local playerHeight = 5

    for i, prop in ipairs(myProps) do
        if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end
        table.insert(_G.cegarProps, prop)
        local frac = (i - 1) / math.max(totalProps - 1, 1)
        offsets[i] = frac * playerHeight - (playerHeight / 2)
    end

    local timer = 0
    _G.cegarConnection = RunService.Heartbeat:Connect(function(dt)
        if not _G.cegarActive or not _G.cegarTarget or not _G.cegarTarget.Character then return end
        timer = timer + dt
        if timer < 0.5 then return end
        timer = 0
        local hrp = _G.cegarTarget.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local hrpCF = hrp.CFrame
        for i, prop in ipairs(_G.cegarProps) do
            if prop and prop.Parent and Remote then
                pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, hrpCF * CFrame.new(0, offsets[i], 0)) end)
            end
        end
    end)
end },

{ name = "killp", usage = ";killp on [nick] / ;killp off", desc = "Mata jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("PropEditable_Request")
    local Workspace = game:GetService("Workspace")
    local player = game.Players.LocalPlayer

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        return list
    end

    if state == "off" then
        _G.killpActive = false
        if _G.killpThread then pcall(function() task.cancel(_G.killpThread) end) _G.killpThread = nil end
        if _G.killpProp and _G.killpProp.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", _G.killpProp) end) end
        _G.killpTarget = nil
        _G.killpProp = nil
        return
    end

    if state ~= "on" then return end
    local query = args[2]
    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(game.Players:GetPlayers()) do
        if p ~= player then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end
    if not target then return end

    _G.killpTarget = target
    if _G.killpActive then
        if _G.killpThread then pcall(function() task.cancel(_G.killpThread) end) end
        if _G.killpProp and _G.killpProp.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", _G.killpProp) end) end
    end
    _G.killpActive = true

    local myProps = getMyProps()
    if #myProps == 0 then _G.killpActive = false return end
    local prop = myProps[1]
    if not prop then _G.killpActive = false return end
    _G.killpProp = prop
    if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end

    _G.killpThread = task.spawn(function()
        local sittingState = false
        while _G.killpActive and _G.killpTarget and _G.killpTarget.Parent do
            local targetChar = _G.killpTarget.Character
            if targetChar then
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                if hrp and humanoid and humanoid.Health > 0 and Remote then
                    if humanoid.Sit then
                        if not sittingState then
                            sittingState = true
                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, CFrame.new(0, -9999, 0)) end)
                        end
                    else
                        if sittingState then
                            sittingState = false
                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, hrp.CFrame * CFrame.new(2, 0, 0)) end)
                        end
                        local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                        local offset = isMoving and 6 or 0.1
                        local followCF = hrp.CFrame * CFrame.new(0, -1, -offset)
                        pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, followCF) end)
                    end
                end
            end
            task.wait(0.05)
        end
        _G.killpThread = nil
    end)
end },

{ name = "bringp", usage = ";bringp on [nick] / ;bringp off", desc = "Puxa jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("PropEditable_Request")
    local Workspace = game:GetService("Workspace")
    local player = game.Players.LocalPlayer

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        return list
    end

    if state == "off" then
        _G.bringpActive = false
        if _G.bringpThread then pcall(function() task.cancel(_G.bringpThread) end) _G.bringpThread = nil end
        if _G.bringpProp and _G.bringpProp.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", _G.bringpProp) end) end
        _G.bringpTarget = nil
        _G.bringpProp = nil
        return
    end

    if state ~= "on" then return end
    local query = args[2]
    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(game.Players:GetPlayers()) do
        if p ~= player then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end
    if not target then return end

    _G.bringpTarget = target
    if _G.bringpActive then
        if _G.bringpThread then pcall(function() task.cancel(_G.bringpThread) end) end
        if _G.bringpProp and _G.bringpProp.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", _G.bringpProp) end) end
    end
    _G.bringpActive = true

    local myProps = getMyProps()
    if #myProps == 0 then _G.bringpActive = false return end
    local prop = myProps[1]
    if not prop then _G.bringpActive = false return end
    _G.bringpProp = prop
    if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end

    _G.bringpThread = task.spawn(function()
        local sittingState = false
        while _G.bringpActive and _G.bringpTarget and _G.bringpTarget.Parent do
            local targetChar = _G.bringpTarget.Character
            local myChar = player.Character
            if targetChar and myChar and Remote then
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                local myHRP = myChar:FindFirstChild("HumanoidRootPart")
                if hrp and myHRP and humanoid and humanoid.Health > 0 then
                    if humanoid.Sit then
                        if not sittingState then
                            sittingState = true
                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, myHRP.CFrame * CFrame.new(0, 0, -2)) end)
                        end
                    else
                        if sittingState then
                            sittingState = false
                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, hrp.CFrame * CFrame.new(2, 0, 0)) end)
                        end
                        local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                        local offset = isMoving and 6 or 0.1
                        local followCF = hrp.CFrame * CFrame.new(0, -1, -offset)
                        pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, followCF) end)
                    end
                end
            end
            task.wait(0.05)
        end
        _G.bringpThread = nil
    end)
end },

{ name = "killallp", usage = ";killallp on / ;killallp off", desc = "Mata todos", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("PropEditable_Request")
    local Workspace = game:GetService("Workspace")
    local player = game.Players.LocalPlayer

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        return list
    end

    if state == "off" then
        _G.killallpActive = false
        for ply, thread in pairs(_G.killallpPlayerThreads or {}) do
            pcall(function() task.cancel(thread) end)
        end
        _G.killallpPlayerThreads = {}
        _G.killallpSittingStates = {}
        if _G.killallpThread then pcall(function() task.cancel(_G.killallpThread) end) _G.killallpThread = nil end
        if _G.killallpProps then
            for _, prop in ipairs(_G.killallpProps) do
                if prop and prop.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", prop) end) end
            end
            _G.killallpProps = nil
        end
        return
    end

    if state ~= "on" then return end
    if _G.killallpActive then return end
    _G.killallpActive = true
    _G.killallpPlayerThreads = _G.killallpPlayerThreads or {}
    _G.killallpSittingStates = _G.killallpSittingStates or {}

    local myProps = getMyProps()
    if #myProps == 0 then _G.killallpActive = false return end
    _G.killallpProps = {}
    for _, prop in ipairs(myProps) do
        if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end
        table.insert(_G.killallpProps, prop)
    end

    _G.killallpThread = task.spawn(function()
        while _G.killallpActive do
            local toStop = {}
            for ply, _ in pairs(_G.killallpPlayerThreads) do
                if not ply.Parent or not ply.Character or not ply.Character:FindFirstChild("Humanoid") or ply.Character:FindFirstChildOfClass("Humanoid").Health <= 0 then
                    table.insert(toStop, ply)
                end
            end
            for _, ply in ipairs(toStop) do
                if _G.killallpPlayerThreads[ply] then
                    local thread = _G.killallpPlayerThreads[ply]
                    _G.killallpPlayerThreads[ply] = nil
                    pcall(function() task.cancel(thread) end)
                end
                _G.killallpSittingStates[ply] = nil
            end

            local playersToTrack = {}
            for _, p in ipairs(game.Players:GetPlayers()) do
                if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        table.insert(playersToTrack, p)
                    end
                end
            end

            local propIndex = 1
            for _, p in ipairs(playersToTrack) do
                if propIndex > #myProps then break end
                if not _G.killallpPlayerThreads[p] then
                    local prop = myProps[propIndex]
                    if prop and Remote then
                        _G.killallpSittingStates[p] = false
                        _G.killallpPlayerThreads[p] = task.spawn(function()
                            while _G.killallpActive and p.Parent do
                                local pChar = p.Character
                                if pChar then
                                    local humanoid = pChar:FindFirstChildOfClass("Humanoid")
                                    local hrp = pChar:FindFirstChild("HumanoidRootPart")
                                    if hrp and humanoid and humanoid.Health > 0 then
                                        if humanoid.Sit then
                                            if not _G.killallpSittingStates[p] then
                                                _G.killallpSittingStates[p] = true
                                                pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, CFrame.new(0, -9999, 0)) end)
                                            end
                                        else
                                            if _G.killallpSittingStates[p] then
                                                _G.killallpSittingStates[p] = false
                                                pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, hrp.CFrame * CFrame.new(2, 0, 0)) end)
                                            end
                                            local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                                            local offset = isMoving and 6 or 0.1
                                            local followCF = hrp.CFrame * CFrame.new(0, -1, -offset)
                                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, followCF) end)
                                        end
                                    end
                                end
                                task.wait(0.05)
                            end
                        end)
                    end
                    propIndex = propIndex + 1
                else
                    propIndex = propIndex + 1
                end
            end
            task.wait(0.5)
        end
    end)
end },

{ name = "bringallp", usage = ";bringallp on / ;bringallp off", desc = "Puxa todos", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild("PropEditable_Request")
    local Workspace = game:GetService("Workspace")
    local player = game.Players.LocalPlayer

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        return list
    end

    if state == "off" then
        _G.bringallpActive = false
        for ply, thread in pairs(_G.bringallpPlayerThreads or {}) do
            pcall(function() task.cancel(thread) end)
        end
        _G.bringallpPlayerThreads = {}
        _G.bringallpSittingStates = {}
        _G.bringallpPropAssignment = {}
        if _G.bringallpThread then pcall(function() task.cancel(_G.bringallpThread) end) _G.bringallpThread = nil end
        if _G.bringallpProps then
            for _, prop in ipairs(_G.bringallpProps) do
                if prop and prop.Parent and Remote then pcall(function() Remote:InvokeServer("EndPreview", prop) end) end
            end
            _G.bringallpProps = nil
        end
        return
    end

    if state ~= "on" then return end
    if _G.bringallpActive then return end
    _G.bringallpActive = true
    _G.bringallpPlayerThreads = _G.bringallpPlayerThreads or {}
    _G.bringallpSittingStates = _G.bringallpSittingStates or {}
    _G.bringallpPropAssignment = _G.bringallpPropAssignment or {}

    local myProps = getMyProps()
    if #myProps == 0 then _G.bringallpActive = false return end
    _G.bringallpProps = {}
    for _, prop in ipairs(myProps) do
        if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end
        table.insert(_G.bringallpProps, prop)
    end

    _G.bringallpThread = task.spawn(function()
        while _G.bringallpActive do
            local toStop = {}
            for ply, _ in pairs(_G.bringallpPlayerThreads) do
                if not ply.Parent or not ply.Character then table.insert(toStop, ply) end
            end
            for _, ply in ipairs(toStop) do
                if _G.bringallpPlayerThreads[ply] then
                    local thread = _G.bringallpPlayerThreads[ply]
                    _G.bringallpPlayerThreads[ply] = nil
                    pcall(function() task.cancel(thread) end)
                end
                _G.bringallpSittingStates[ply] = nil
                _G.bringallpPropAssignment[ply] = nil
            end

            local playersToTrack = {}
            for _, p in ipairs(game.Players:GetPlayers()) do
                if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        table.insert(playersToTrack, p)
                    end
                end
            end

            local propIndex = 1
            for _, p in ipairs(playersToTrack) do
                if propIndex > #myProps then break end
                if not _G.bringallpPlayerThreads[p] then
                    local prop = myProps[propIndex]
                    if prop and Remote then
                        _G.bringallpPropAssignment[p] = prop
                        _G.bringallpSittingStates[p] = false
                        _G.bringallpPlayerThreads[p] = task.spawn(function()
                            while _G.bringallpActive and p.Parent do
                                local pChar = p.Character
                                local myChar = player.Character
                                if pChar and myChar then
                                    local humanoid = pChar:FindFirstChildOfClass("Humanoid")
                                    local hrp = pChar:FindFirstChild("HumanoidRootPart")
                                    local myHRP = myChar:FindFirstChild("HumanoidRootPart")
                                    if hrp and myHRP and humanoid and humanoid.Health > 0 then
                                        if humanoid.Sit then
                                            if not _G.bringallpSittingStates[p] then
                                                _G.bringallpSittingStates[p] = true
                                                pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, myHRP.CFrame * CFrame.new(0, 0, -2)) end)
                                            end
                                        else
                                            if _G.bringallpSittingStates[p] then
                                                _G.bringallpSittingStates[p] = false
                                                pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, hrp.CFrame * CFrame.new(2, 0, 0)) end)
                                            end
                                            local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                                            local offset = isMoving and 6 or 0.1
                                            local followCF = hrp.CFrame * CFrame.new(0, -1, -offset)
                                            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, followCF) end)
                                        end
                                    end
                                end
                                task.wait(0.05)
                            end
                        end)
                    end
                    propIndex = propIndex + 1
                else
                    propIndex = propIndex + 1
                end
            end
            task.wait(0.5)
        end
    end)
end },
{ name = "SraCookie", usage = ";SraCookie", desc = "Carrega a skin SraCookie e ativa os sistemas", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    
    local Player = Players.LocalPlayer
    local mouse = Player:GetMouse()

    local URL_CORPOS = "https://raw.githubusercontent.com/XuungMath20/corpos/refs/heads/main/corpos.json"

    local bodyCache = {}
    pcall(function()
        local raw = game:HttpGet(URL_CORPOS, true)
        bodyCache = HttpService:JSONDecode(raw)
    end)

    local SelectedBody = bodyCache["Cookie"]
    if SelectedBody then
        local Remotes = ReplicatedStorage:WaitForChild("Remotes")
        pcall(function()
            local argsLoad = { "Load", SelectedBody }
            Remotes:WaitForChild("AvatarEditorOutfitCodes"):InvokeServer(unpack(argsLoad))
        end)
        task.wait(2.15)
    end

    local Settings = {
        ["Fade In"] = 0.1,
        ["Fade Out"] = 0.1,
        ["Weight"] = 1,
        ["Speed"] = 1
    }

    local ToolCookie = Instance.new("Tool")
    ToolCookie.Name = "Experiment Cookie"
    ToolCookie.TextureId = "rbxassetid://4936937193"
    ToolCookie.RequiresHandle = false
    ToolCookie.CanBeDropped = false
    ToolCookie.ManualActivationOnly = true
    ToolCookie.Parent = Player:WaitForChild("Backpack")

    local ActivatedCookie = false
    local RunningCookie = false

    ToolCookie.Equipped:Connect(function()
        if ActivatedCookie or RunningCookie then return end
        RunningCookie = true
        local success = pcall(function()
            local RE = ReplicatedStorage:WaitForChild("RE", 9e9)
            RE:WaitForChild("1Too1l", 9e9):InvokeServer("PickingTools", "PropMaker")
            local Backpack = Player:WaitForChild("Backpack")
            local StarterGear = Player:WaitForChild("StarterGear")
            local PropTool = Backpack:WaitForChild("PropMaker", 10)
            if not PropTool then return end
            if not StarterGear:FindFirstChild("PropMaker") then
                PropTool:Clone().Parent = StarterGear
            end
            local Character = Player.Character or Player.CharacterAdded:Wait()
            local Humanoid = Character:WaitForChild("Humanoid")
            Humanoid:EquipTool(PropTool)
            task.wait(1)
            RE:WaitForChild("1Clea1rTool1s", 9e9):FireServer("RequestingPropName", "FoodCookie", "Food", nil)
            task.wait(1)
            Character = Player.Character
            if not Character then return end
            local Root = Character:FindFirstChild("HumanoidRootPart")
            local PropMaker = Character:FindFirstChild("PropMaker")
            if not Root or not PropMaker then return end
            local Event = PropMaker:FindFirstChild("Tool_PropMake")
            local PropsFolder = workspace:FindFirstChild("Model")
            if not Event or not PropsFolder then return end
            local Prop = PropsFolder:GetChildren()[1413]
            if not Prop then return end
            for i = 1, 15 do
                if not Character.Parent then break end
                local Angle = math.rad((i - 1) * 24)
                local Offset = Vector3.new(math.cos(Angle) * 2, 0, math.sin(Angle) * 2)
                local Position = Root.Position + Vector3.new(0, -2.5, 0) + Offset
                Event:FireServer(Prop, Position)
                task.wait(1.5)
            end
        end)
        ActivatedCookie = success
        RunningCookie = false
    end)

    local WEAR_ID = 72088530582341
    local ANIMATIONS = {
        Walk = "128621558055554",
        Idle = "118016739440677",
        PlayerClick = "125614568248596"
    }
    local PASTA_PROPS = Workspace:WaitForChild("WorkspaceCom", 9e9):WaitForChild("001_TrafficCones", 9e9)
    local RAIO_AURA = 2.8
    local VELOCIDADE_GIRO = 1.0
    local MAX_PROPS = 15

    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    local stateJetpack = {
        Equipped = false, CurrentTrack = nil, WalkTrack = nil, IdleTrack = nil, ClickTrack = nil, CurrentMode = nil,
        RunningConnection = nil, StateConnection = nil, ClickBusy = false, AuraAlvo = nil, AuraProps = {},
        AuraLoopRodando = false, AuraTempo = 0, AuraConexaoMorte = nil
    }

    local toolJetpack = Instance.new("Tool")
    toolJetpack.Name = "Jetpack"
    toolJetpack.TextureId = "rbxassetid://131619911993981"
    toolJetpack.RequiresHandle = false
    toolJetpack.CanBeDropped = false
    toolJetpack.Parent = Player:WaitForChild("Backpack")

    local function getHumanoidJetpack()
        local char = Player.Character
        if not char then return nil end
        return char:FindFirstChildOfClass("Humanoid")
    end

    local function wearJetpack()
        pcall(function()
            ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Wear"):InvokeServer(WEAR_ID, nil)
        end)
    end

    local function loadTrackJetpack(id)
        local humanoid = getHumanoidJetpack()
        if not humanoid then return end
        local animId = "rbxassetid://" .. tostring(id)
        local ok, result = pcall(function() return game:GetObjects(animId) end)
        if ok and result and #result > 0 then
            local anim = result[1]
            if anim:IsA("Animation") then animId = anim.AnimationId end
        end
        local newAnim = Instance.new("Animation")
        newAnim.AnimationId = animId
        local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
        local success, newTrack = pcall(function() return animator:LoadAnimation(newAnim) end)
        if not success then return nil end
        newTrack.Priority = Enum.AnimationPriority.Action4
        newTrack.Looped = true
        return newTrack
    end

    local function stopTrackJetpack(track)
        if track and track.IsPlaying then track:Stop(Settings["Fade Out"]) end
    end

    local function stopCurrentJetpack()
        if stateJetpack.CurrentTrack then
            stopTrackJetpack(stateJetpack.CurrentTrack)
            stateJetpack.CurrentTrack = nil
        end
    end

    local function playTrackJetpack(track, mode)
        if not stateJetpack.Equipped or not track then return end
        if stateJetpack.CurrentTrack == track and track.IsPlaying then return end
        stopCurrentJetpack()
        track.Looped = true
        track:Play(Settings["Fade In"], math.max(Settings["Weight"], 0.001), Settings["Speed"])
        stateJetpack.CurrentTrack = track
        stateJetpack.CurrentMode = mode
    end

    local function updateMovementJetpack()
        if not stateJetpack.Equipped or stateJetpack.ClickBusy then return end
        local humanoid = getHumanoidJetpack()
        if not humanoid then return end
        local humanoidState = humanoid:GetState()
        if humanoidState == Enum.HumanoidStateType.Running or humanoidState == Enum.HumanoidStateType.RunningNoPhysics then
            if humanoid.MoveDirection.Magnitude > 0.05 then
                playTrackJetpack(stateJetpack.WalkTrack, "Walk")
            else
                playTrackJetpack(stateJetpack.IdleTrack, "Idle")
            end
        else
            playTrackJetpack(stateJetpack.IdleTrack, "Idle")
        end
    end

    local function encontrarEOrganizarPropsJetpack()
        local todosProps = {}
        local nomeAlvo = "Prop" .. Player.Name
        for _, obj in pairs(PASTA_PROPS:GetChildren()) do
            if string.find(obj.Name, nomeAlvo) then
                table.insert(todosProps, obj)
            end
        end
        table.sort(todosProps, function(a, b)
            local numA = tonumber(a.Name:match("%d+$")) or 0
            local numB = tonumber(b.Name:match("%d+$")) or 0
            return numA < numB
        end)
        return todosProps
    end

    local function moverPropJetpack(prop, cf)
        if not prop or not prop.Parent then return end
        local setR = prop:FindFirstChild("SetCurrentCFrame")
        if setR then
            if setR:IsA("RemoteFunction") then
                pcall(function() setR:InvokeServer(cf) end)
            else
                pcall(function() setR:FireServer(cf) end)
            end
            return
        end
        if Remote then
            pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
            pcall(function() Remote:InvokeServer("SetCurrentCFrame", prop, cf) end)
            pcall(function() Remote:InvokeServer("EndPreview", prop) end)
        end
    end

    local function pararAuraJetpack()
        stateJetpack.AuraAlvo = nil
        stateJetpack.AuraConexaoMorte = nil
        for _, dados in pairs(stateJetpack.AuraProps) do
            if dados.prop and dados.prop.Parent and Remote then
                task.spawn(function() pcall(function() Remote:InvokeServer("EndPreview", dados.prop) end) end)
            end
        end
    end

    local function iniciarAuraJetpack(alvoPlayer)
        if not alvoPlayer then return end
        if stateJetpack.AuraAlvo == alvoPlayer and stateJetpack.AuraLoopRodando then return end
        pararAuraJetpack()
        stateJetpack.AuraAlvo = alvoPlayer

        if #stateJetpack.AuraProps == 0 then
            local todosProps = encontrarEOrganizarPropsJetpack()
            local lista = {}
            for i = 1, math.min(MAX_PROPS, #todosProps) do
                local prop = todosProps[i]
                if prop then
                    lista[i] = {
                        prop = prop,
                        anel = math.floor((i - 1) / 5),
                        angulo = ((i - 1) % 5) * (math.pi * 2 / 5),
                        faseFlutuacao = (i - 1) * 1.5
                    }
                    if Remote then
                        pcall(function() Remote:InvokeServer("BeginPreview", prop) end)
                    end
                end
            end
            stateJetpack.AuraProps = lista
        end

        local conexaoMorte
        conexaoMorte = alvoPlayer.CharacterAdded:Connect(function()
            task.wait(0.5)
            if stateJetpack.AuraAlvo == alvoPlayer then
                pararAuraJetpack()
                stateJetpack.AuraAlvo = alvoPlayer
            end
        end)
        stateJetpack.AuraConexaoMorte = conexaoMorte

        if stateJetpack.AuraLoopRodando then return end
        stateJetpack.AuraLoopRodando = true

        task.spawn(function()
            while stateJetpack.AuraLoopRodando do
                task.wait(0.08)
                local alvo = stateJetpack.AuraAlvo
                if not alvo then break end
                local charAlvo = alvo.Character
                if not charAlvo then break end
                local rootAlvo = charAlvo:FindFirstChild("HumanoidRootPart")
                if not rootAlvo then break end

                stateJetpack.AuraTempo = stateJetpack.AuraTempo + 0.08
                local tempo = stateJetpack.AuraTempo
                local posicaoCorpo = rootAlvo.Position + Vector3.new(0, 1, 0)

                for _, dados in pairs(stateJetpack.AuraProps) do
                    local anguloAtual = dados.angulo + (tempo * VELOCIDADE_GIRO)
                    local alturaBase = 0
                    if dados.anel == 0 then alturaBase = 2.5 elseif dados.anel == 1 then alturaBase = 0 else alturaBase = -2.5 end
                    local flutuacao = math.sin(tempo * 3 + dados.faseFlutuacao) * 0.4
                    local x = math.cos(anguloAtual) * RAIO_AURA
                    local z = math.sin(anguloAtual) * RAIO_AURA
                    local y = alturaBase + flutuacao
                    local rotacaoX = math.sin(tempo * 2 + dados.faseFlutuacao) * 0.5
                    local rotacaoY = anguloAtual + math.pi / 2
                    local rotacaoZ = math.cos(tempo * 2 + dados.faseFlutuacao) * 0.5
                    local cf = CFrame.new(posicaoCorpo + Vector3.new(x, y, z)) * CFrame.Angles(rotacaoX, rotacaoY, rotacaoZ)

                    moverPropJetpack(dados.prop, cf)
                end
            end
            stateJetpack.AuraLoopRodando = false
        end)
    end

    local function isPlayerCharacterJetpack(target)
        if not target then return false, nil end
        local current = target
        while current and current ~= workspace do
            if current:IsA("Model") then
                local targetPlayer = Players:GetPlayerFromCharacter(current)
                if targetPlayer and targetPlayer ~= Player then
                    return true, targetPlayer
                end
            end
            current = current.Parent
        end
        return false, nil
    end

    local function clickPlayerJetpack()
        if not stateJetpack.Equipped or stateJetpack.ClickBusy then return end
        local target = mouse.Target
        local found, targetPlayer = isPlayerCharacterJetpack(target)
        if not found then return end

        stateJetpack.ClickBusy = true
        stopCurrentJetpack()

        local track = stateJetpack.ClickTrack
        if track then
            track.Looped = false
            track:Play(Settings["Fade In"], math.max(Settings["Weight"], 0.001), Settings["Speed"])
            stateJetpack.CurrentTrack = track
            local duration = track.Length > 0 and track.Length or 2
            task.delay(duration, function()
                if not stateJetpack.Equipped then return end
                stopTrackJetpack(track)
                if stateJetpack.CurrentTrack == track then stateJetpack.CurrentTrack = nil end
                stateJetpack.ClickBusy = false
                updateMovementJetpack()
            end)
        else
            stateJetpack.ClickBusy = false
        end

        iniciarAuraJetpack(targetPlayer)
    end

    local function equipJetpack()
        if stateJetpack.Equipped then return end
        local humanoid = getHumanoidJetpack()
        if not humanoid then return end
        stateJetpack.Equipped = true
        stateJetpack.ClickBusy = false
        wearJetpack()
        stateJetpack.WalkTrack = loadTrackJetpack(ANIMATIONS.Walk)
        stateJetpack.IdleTrack = loadTrackJetpack(ANIMATIONS.Idle)
        stateJetpack.ClickTrack = loadTrackJetpack(ANIMATIONS.PlayerClick)
        if stateJetpack.WalkTrack then stateJetpack.WalkTrack.Looped = true end
        if stateJetpack.IdleTrack then stateJetpack.IdleTrack.Looped = true end
        if stateJetpack.ClickTrack then stateJetpack.ClickTrack.Looped = false end
        stateJetpack.RunningConnection = humanoid.Running:Connect(function() updateMovementJetpack() end)
        stateJetpack.StateConnection = humanoid.StateChanged:Connect(function() updateMovementJetpack() end)
        updateMovementJetpack()
    end

    local function unequipJetpack()
        if not stateJetpack.Equipped then return end
        stateJetpack.Equipped = false
        stateJetpack.ClickBusy = false
        if stateJetpack.RunningConnection then stateJetpack.RunningConnection:Disconnect() stateJetpack.RunningConnection = nil end
        if stateJetpack.StateConnection then stateJetpack.StateConnection:Disconnect() stateJetpack.StateConnection = nil end
        stopTrackJetpack(stateJetpack.CurrentTrack)
        stopTrackJetpack(stateJetpack.WalkTrack)
        stopTrackJetpack(stateJetpack.IdleTrack)
        stopTrackJetpack(stateJetpack.ClickTrack)
        stateJetpack.CurrentTrack = nil
        stateJetpack.WalkTrack = nil
        stateJetpack.IdleTrack = nil
        stateJetpack.ClickTrack = nil
        stateJetpack.CurrentMode = nil
        pararAuraJetpack()
        wearJetpack()
    end

    toolJetpack.Equipped:Connect(equipJetpack)
    toolJetpack.Unequipped:Connect(unequipJetpack)
    toolJetpack.Activated:Connect(clickPlayerJetpack)
end },{

        name = "Jetpack", usage = ";Jetpack ", desc = "Ativar Jetpack", exec = function(args)
         local player = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = {}
Settings["Fade In"] = 0.1
Settings["Fade Out"] = 0.1
Settings["Weight"] = 1
Settings["Speed"] = 1

local CurrentTrack = nil
local FLYING = false
local FLY_SPEED = 150

local flyKeyDown, flyKeyUp
local mfly2
local animLoop

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local isMoving = false

local JETPACK_MOVE_ID = "116347123224849"
local JETPACK_IDLE_ID = "87845626234456"

local function getHumanoid()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function equipJetpack()
    local args = {[1] = 109292101321677}
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("Wear", 9e9):InvokeServer(unpack(args))
    end)
end

local function unequipJetpack()
    local args = {[1] = 109292101321677}
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("Wear", 9e9):InvokeServer(unpack(args))
    end)
end

local function LoadTrack(id)
    local humanoid = getHumanoid()
    if not humanoid then return end
    
    if CurrentTrack then
        CurrentTrack:Stop(Settings["Fade Out"])
        CurrentTrack = nil
    end

    local animId
    local ok, result = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(id))
    end)

    if ok and result and #result > 0 then
        local anim = result[1]
        if anim:IsA("Animation") then
            animId = anim.AnimationId
        else
            animId = "rbxassetid://" .. tostring(id)
        end
    else
        animId = "rbxassetid://" .. tostring(id)
    end

    local newAnim = Instance.new("Animation")
    newAnim.AnimationId = animId
    local newTrack = humanoid:LoadAnimation(newAnim)
    newTrack.Priority = Enum.AnimationPriority.Action4

    local weight = Settings["Weight"]
    if weight == 0 then weight = 0.001 end

    newTrack:Play(Settings["Fade In"], weight, Settings["Speed"])
    CurrentTrack = newTrack
    CurrentTrack.Priority = Enum.AnimationPriority.Action4

    return newTrack
end

local function stopEmote()
    if CurrentTrack then
        CurrentTrack:Stop(Settings["Fade Out"])
        CurrentTrack = nil
    end
end

local function startAnimLoop()
    if animLoop then animLoop:Disconnect() end

    LoadTrack(JETPACK_IDLE_ID)
    local lastState = "idle"

    animLoop = RunService.Heartbeat:Connect(function()
        if not FLYING then
            animLoop:Disconnect()
            animLoop = nil
            return
        end

        local state = isMoving and "move" or "idle"
        if state ~= lastState then
            lastState = state
            if state == "move" then
                LoadTrack(JETPACK_MOVE_ID)
            else
                LoadTrack(JETPACK_IDLE_ID)
            end
        end
    end)
end

local function stopFlying()
    FLYING = false
    if flyKeyDown then flyKeyDown:Disconnect() end
    if flyKeyUp then flyKeyUp:Disconnect() end
    if mfly2 then mfly2:Disconnect() end
    if animLoop then animLoop:Disconnect() end
    stopEmote()
    unequipJetpack()
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

local function sFLY()
    if flyKeyDown then flyKeyDown:Disconnect() end
    if flyKeyUp then flyKeyUp:Disconnect() end

    local CONTROL = {F=0, B=0, L=0, R=0, Q=0, E=0}
    FLYING = true

    equipJetpack()
    startAnimLoop()

    task.spawn(function()
        local char = player.Character
        if not char then return end
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = true end

        local BG = Instance.new("BodyGyro")
        BG.P = 9e4
        BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        BG.CFrame = hrp.CFrame
        BG.Parent = hrp

        local BV = Instance.new("BodyVelocity")
        BV.Velocity = Vector3.new(0, 0, 0)
        BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        BV.Parent = hrp

        repeat
            task.wait()
            local camera = workspace.CurrentCamera
            local moving = (CONTROL.L + CONTROL.R) ~= 0 or (CONTROL.F + CONTROL.B) ~= 0 or (CONTROL.Q + CONTROL.E) ~= 0
            isMoving = moving

            if moving then
                BV.Velocity = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B))
                    + ((camera.CFrame * CFrame.new(CONTROL.L + CONTROL.R, (CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * FLY_SPEED
            else
                BV.Velocity = Vector3.new(0, 0, 0)
            end
            BG.CFrame = camera.CFrame
        until not FLYING

        BG:Destroy()
        BV:Destroy()
        isMoving = false
        if hum then hum.PlatformStand = false end
        stopEmote()
        unequipJetpack()
    end)

    flyKeyDown = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.W then CONTROL.F = 1
        elseif input.KeyCode == Enum.KeyCode.S then CONTROL.B = -1
        elseif input.KeyCode == Enum.KeyCode.A then CONTROL.L = -1
        elseif input.KeyCode == Enum.KeyCode.D then CONTROL.R = 1
        elseif input.KeyCode == Enum.KeyCode.E then CONTROL.Q = 1
        elseif input.KeyCode == Enum.KeyCode.Q then CONTROL.E = -1
        end
    end)

    flyKeyUp = UserInputService.InputEnded:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.W then CONTROL.F = 0
        elseif input.KeyCode == Enum.KeyCode.S then CONTROL.B = 0
        elseif input.KeyCode == Enum.KeyCode.A then CONTROL.L = 0
        elseif input.KeyCode == Enum.KeyCode.D then CONTROL.R = 0
        elseif input.KeyCode == Enum.KeyCode.E then CONTROL.Q = 0
        elseif input.KeyCode == Enum.KeyCode.Q then CONTROL.E = 0
        end
    end)
end

local function mobilefly()
    if mfly2 then mfly2:Disconnect() end
    FLYING = true

    equipJetpack()
    startAnimLoop()

    local v3zero = Vector3.new(0, 0, 0)

    local controlModule
    pcall(function()
        controlModule = require(player.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
    end)

    if not controlModule then return end

    task.spawn(function()
        local char = player.Character
        if not char then return end
        local hrp = char:WaitForChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = true end

        local BG = Instance.new("BodyGyro")
        BG.P = 9e4
        BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        BG.CFrame = hrp.CFrame
        BG.Parent = hrp

        local BV = Instance.new("BodyVelocity")
        BV.Velocity = Vector3.new(0, 0, 0)
        BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        BV.Parent = hrp

        repeat
            task.wait()
            local camera = workspace.CurrentCamera
            local moveDirection = controlModule:GetMoveVector()
            
            if moveDirection then
                local moveVector = Vector3.new(moveDirection.X, 0, -moveDirection.Y)
                local moving = moveVector.Magnitude > 0.1
                isMoving = moving

                if moving then
                    local worldDirection = camera.CFrame:VectorToWorldSpace(moveVector)
                    BV.Velocity = worldDirection * FLY_SPEED
                else
                    BV.Velocity = v3zero
                end
            else
                isMoving = false
                BV.Velocity = v3zero
            end
            
            BG.CFrame = camera.CFrame
        until not FLYING

        BG:Destroy()
        BV:Destroy()
        isMoving = false
        if hum then hum.PlatformStand = false end
        stopEmote()
        unequipJetpack()
    end)

    mfly2 = UserInputService.TouchEnabled and UserInputService.TouchStarted:Connect(function()
        FLYING = true
        equipJetpack()
        startAnimLoop()
    end) or nil
end

local function startFlying()
    if isMobile then
        mobilefly()
    else
        sFLY()
    end
end

local tool = Instance.new("Tool")
tool.Name = "Jetpack"
tool.RequiresHandle = false
tool.CanBeDropped = false
tool.Parent = player.Backpack

tool.Equipped:Connect(function()
    startFlying()
end)

tool.Unequipped:Connect(function()
    stopFlying()
end)

        end
    },{ name = "patrickzudao", usage = ";patrickzudao", desc = "Carrega a skin Patrickzudao e ativa o script", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == "patrickzudao" then
            slot = tonumber(slotKey)
            break
        end
    end

    if slot then
        pcall(function()
            Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
        end)
        task.wait(1.5)
    end

    pcall(function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end)
end },{ name = "EnalJackV1", usage = ";EnalJackV1", desc = "Carrega a skin EnalJackV1 e ativa o script", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local targetName = "enaljackv1"
    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == targetName then
            slot = tonumber(slotKey)
            break
        end
    end

    if slot then
        pcall(function()
            Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
        end)
        task.wait(1.5)
    end

    pcall(function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end)
end },

{ name = "PapiDeMandrake", usage = ";PapiDeMandrake", desc = "Carrega a skin PapiDeMandrake e ativa o script", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local targetName = "papidemandrake"
    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == targetName then
            slot = tonumber(slotKey)
            break
        end
    end

    if slot then
        pcall(function()
            Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
        end)
        task.wait(1.5)
    end

    pcall(function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end)
end },

{ name = "EnaljackV2", usage = ";EnaljackV2", desc = "Carrega a skin EnaljackV2 e ativa o script", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local targetName = "enaljackv2"
    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == targetName then
            slot = tonumber(slotKey)
            break
        end
    end

    if slot then
        pcall(function()
            Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
        end)
        task.wait(1.5)
    end

    pcall(function()
        loadstring(game:HttpGet("https://pastefy.app/YZoglOyJ/raw"))()
    end)
end },
{ name = "NekoWhite", usage = ";NekoWhite", desc = "Carrega a skin NekoWhite localmente e ativa as ferramentas", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local LOCAL_FILE = "skins_local.json"
    local outfitsData = {}

    if isfile and readfile and isfile(LOCAL_FILE) then
        local okR, raw = pcall(function() return readfile(LOCAL_FILE) end)
        if okR and raw then
            local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" then outfitsData = data end
        end
    end

    local targetName = "NekoWhite"
    local slot = nil
    for slotKey, savedName in pairs(outfitsData) do
        if type(savedName) == "string" and string.lower(savedName) == string.lower(targetName) then
            slot = tonumber(slotKey)
            break
        end
    end

    if slot then
        pcall(function()
            Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
        end)
        task.wait(1.5)
    end

    local Settings = {
        ["Fade In"] = 0.1,
        ["Fade Out"] = 0.1,
        ["Weight"] = 1,
        ["Speed"] = 1
    }

    local Animations = {
        ["Sweet Neko"] = "129646986760979",
        ["Catgirl Sit 3"] = "94498094924305",
        ["Cute Sit"] = "131875333242836",
        ["Nya Ichi Ni San"] = "130699156321086",
        ["Natsuki Hmph"] = "71724214262593",
        ["Terrified Scared Shaking Sit"] = "100560542426315",
        ["Crazy Plank Exercise"] = "132209228235341",
        ["RAGE MODE ON"] = "76978383047277",
        ["Dance"] = "109198435332313"
    }

    local CurrentTrack = nil
    local CurrentTool = nil
    local Tools = {}

    local function getHumanoid()
        local char = player.Character
        if not char then return nil end
        return char:FindFirstChildOfClass("Humanoid")
    end

    local function stopEmote()
        if CurrentTrack then
            CurrentTrack:Stop(Settings["Fade Out"])
            CurrentTrack = nil
        end
    end

    local function LoadTrack(animationId)
        local humanoid = getHumanoid()
        if not humanoid then return end
        stopEmote()
        local animId
        local ok, result = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(animationId)) end)
        if ok and result and #result > 0 then
            local anim = result[1]
            if anim:IsA("Animation") then
                animId = anim.AnimationId
            else
                animId = "rbxassetid://" .. tostring(animationId)
            end
        else
            animId = "rbxassetid://" .. tostring(animationId)
        end
        local newAnim = Instance.new("Animation")
        newAnim.AnimationId = animId
        local newTrack = humanoid:LoadAnimation(newAnim)
        newTrack.Priority = Enum.AnimationPriority.Action4
        local weight = Settings["Weight"]
        if weight == 0 then weight = 0.001 end
        newTrack:Play(Settings["Fade In"], weight, Settings["Speed"])
        CurrentTrack = newTrack
        return newTrack
    end

    local function createTool(name, animationId)
        local tool = Instance.new("Tool")
        tool.Name = name
        tool.RequiresHandle = false
        tool.CanBeDropped = false
        tool.Equipped:Connect(function()
            CurrentTool = tool
            LoadTrack(animationId)
        end)
        tool.Unequipped:Connect(function()
            if CurrentTool == tool then
                stopEmote()
                CurrentTool = nil
            end
        end)
        Tools[name] = tool
        tool.Parent = player:WaitForChild("Backpack")
    end

    local function createAllTools()
        local backpack = player:WaitForChild("Backpack")
        for name, animationId in pairs(Animations) do
            if not backpack:FindFirstChild(name) then
                createTool(name, animationId)
            end
        end
    end

    createAllTools()
    player.CharacterAdded:Connect(function()
        stopEmote()
        CurrentTool = nil
        task.wait(1)
        createAllTools()
    end)

    local WEAR_ID = 16708106159
    local ANIMATIONS = {
        Walk = "128621558055554",
        Idle = "118016739440677",
        VehicleClick = "125614568248596"
    }
    local VehiclesFolder = workspace:WaitForChild("Vehicles")
    local VOID_POSITION = Vector3.new(0, -500, 0)

    local state = {
        Equipped = false,
        CurrentTrack = nil,
        WalkTrack = nil,
        IdleTrack = nil,
        ClickTrack = nil,
        CurrentMode = nil,
        RunningConnection = nil,
        StateConnection = nil,
        ClickBusy = false
    }

    local tool = Instance.new("Tool")
    tool.Name = "Hammer"
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = player:WaitForChild("Backpack")

    local function getHumanoid2()
        local character = player.Character
        if not character then return nil end
        return character:FindFirstChildOfClass("Humanoid")
    end

    local function wear()
        pcall(function()
            ReplicatedStorage:WaitForChild("Remotes", 9e9):WaitForChild("Wear", 9e9):InvokeServer(WEAR_ID)
        end)
    end

    local function loadTrack2(id)
        local humanoid = getHumanoid2()
        if not humanoid then return end
        local animId
        local ok, result = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
        if ok and result and #result > 0 then
            local anim = result[1]
            if anim:IsA("Animation") then animId = anim.AnimationId end
        end
        if not animId then animId = "rbxassetid://" .. tostring(id) end
        local newAnim = Instance.new("Animation")
        newAnim.AnimationId = animId
        local newTrack = humanoid:LoadAnimation(newAnim)
        newTrack.Priority = Enum.AnimationPriority.Action4
        newTrack.Looped = true
        return newTrack
    end

    local function stopTrack(track)
        if track and track.IsPlaying then track:Stop(Settings["Fade Out"]) end
    end

    local function stopCurrent()
        if state.CurrentTrack then
            stopTrack(state.CurrentTrack)
            state.CurrentTrack = nil
        end
    end

    local function playTrack(track, mode)
        if not state.Equipped or not track then return end
        if state.CurrentTrack == track and track.IsPlaying then return end
        stopCurrent()
        local weight = Settings["Weight"]
        if weight == 0 then weight = 0.001 end
        track:Play(Settings["Fade In"], weight, Settings["Speed"])
        state.CurrentTrack = track
        state.CurrentMode = mode
    end

    local function updateMovement()
        if not state.Equipped or state.ClickBusy then return end
        local humanoid = getHumanoid2()
        if not humanoid then return end
        local humanoidState = humanoid:GetState()
        if humanoidState == Enum.HumanoidStateType.Running or humanoidState == Enum.HumanoidStateType.RunningNoPhysics then
            if humanoid.MoveDirection.Magnitude > 0.05 then
                playTrack(state.WalkTrack, "Walk")
            else
                playTrack(state.IdleTrack, "Idle")
            end
        else
            playTrack(state.IdleTrack, "Idle")
        end
    end

    local function isVehicle(target)
        if not target then return false end
        local current = target
        while current and current ~= workspace do
            if current.Parent == VehiclesFolder then return true, current end
            current = current.Parent
        end
        return false
    end

    local function sendVehicleToVoid(vehicle)
        if not vehicle or not vehicle.Parent then return end
        for _, part in ipairs(vehicle:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
                part.CFrame = CFrame.new(VOID_POSITION)
            end
        end
    end

    local function clickVehicle()
        if not state.Equipped or state.ClickBusy then return end
        local target = mouse.Target
        local found, vehicle = isVehicle(target)
        if not found or not vehicle then return end
        state.ClickBusy = true
        stopCurrent()
        local track = state.ClickTrack
        if track then
            track.Looped = false
            local weight = Settings["Weight"]
            if weight == 0 then weight = 0.001 end
            track:Play(Settings["Fade In"], weight, Settings["Speed"])
            state.CurrentTrack = track
        end
        task.delay(2, function()
            if not state.Equipped then return end
            if track then
                stopTrack(track)
                if state.CurrentTrack == track then state.CurrentTrack = nil end
            end
            if vehicle and vehicle.Parent then sendVehicleToVoid(vehicle) end
            state.ClickBusy = false
            updateMovement()
        end)
    end

    local function equip()
        if state.Equipped then return end
        local humanoid = getHumanoid2()
        if not humanoid then return end
        state.Equipped = true
        state.ClickBusy = false
        wear()
        state.WalkTrack = loadTrack2(ANIMATIONS.Walk)
        state.IdleTrack = loadTrack2(ANIMATIONS.Idle)
        state.ClickTrack = loadTrack2(ANIMATIONS.VehicleClick)
        if state.WalkTrack then state.WalkTrack.Looped = true end
        if state.IdleTrack then state.IdleTrack.Looped = true end
        if state.ClickTrack then state.ClickTrack.Looped = false end
        state.RunningConnection = humanoid.Running:Connect(function() updateMovement() end)
        state.StateConnection = humanoid.StateChanged:Connect(function() updateMovement() end)
        updateMovement()
    end

    local function unequip()
        if not state.Equipped then return end
        state.Equipped = false
        state.ClickBusy = false
        if state.RunningConnection then state.RunningConnection:Disconnect() state.RunningConnection = nil end
        if state.StateConnection then state.StateConnection:Disconnect() state.StateConnection = nil end
        stopTrack(state.CurrentTrack)
        stopTrack(state.WalkTrack)
        stopTrack(state.IdleTrack)
        stopTrack(state.ClickTrack)
        state.CurrentTrack = nil
        state.WalkTrack = nil
        state.IdleTrack = nil
        state.ClickTrack = nil
        state.CurrentMode = nil
        wear()
    end

    tool.Equipped:Connect(equip)
    tool.Unequipped:Connect(unequip)
    tool.Activated:Connect(clickVehicle)
end },
     {

        name = "DeleteMyProps", usage = ";DeleteMyProps ", desc = "Delete Props", exec = function(args)
          local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Event = ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s")

Event:FireServer("ClearAllProps")

        end
    },
     {

        name = "DuplicateProp15", usage = ";DuplicateProp15 ", desc = "Duplicar até 15 Props", exec = function(args)
            
local RS = game:GetService("ReplicatedStorage")
local PropEditable = require(RS.Modules.Client.Components.Props.PropEditable)

local MAX_DUPLICATES = 15
local counts = setmetatable({}, { __mode = "k" })
local lastProp = nil

local oldDuplicate = PropEditable.Duplicate

PropEditable.Duplicate = function(self, ...)
    local args = table.pack(...)

    if lastProp ~= self then
        lastProp = self
        counts[self] = 0
    end

    counts[self] = (counts[self] or 0) + 1
    if counts[self] > MAX_DUPLICATES then
        return
    end

    if counts[self] == 1 then
        task.spawn(function()
            for i = 2, MAX_DUPLICATES do
                oldDuplicate(self, table.unpack(args, 1, args.n))
            end
        end)
        counts[self] = MAX_DUPLICATES
    end

    return oldDuplicate(self, table.unpack(args, 1, args.n))
end


        end
    },
     {

        name = "SpawnBotProp", usage = ";SpawnBotProp ", desc = "Spawn Bot Props", exec = function(args)
            
local Workspace = game:GetService("Workspace")
local player = game.Players.LocalPlayer

local POSICAO_ALVO = Vector3.new(-27, 38, -32)
local PASTA_PROPS = Workspace:WaitForChild("WorkspaceCom", 9e9):WaitForChild("001_TrafficCones", 9e9)

local cframes = {
    [1] = CFrame.new(-28.036100387573242, 31.39042091369629, -22.74000358581543, 0.995908, 0.089668, 0.011213, -0.009796, -0.016228, 0.999820, 0.089834, -0.995840, -0.015283),
    [2] = CFrame.new(-22.337772369384766, 3.6864051818847656, -27.01578140258789, 0.975263, 0.175056, -0.134973, 0.139649, -0.014612, 0.990093, 0.171349, -0.984450, -0.038697),
    [3] = CFrame.new(-24.37704086303711, 13.883012771606445, -24.75556182861328, 0.975263, 0.102861, -0.195658, 0.139649, 0.399426, 0.906067, 0.171350, -0.910977, 0.375181),
    [4] = CFrame.new(-39.10113525390625, 19.544530868530273, -26.63778305053711, 0.987320, 0.143057, 0.068807, -0.080292, 0.076119, 0.993861, 0.136941, -0.986783, 0.086640),
    [5] = CFrame.new(-28.18661880493164, 22.7297306060791, -22.197513580322266, 0.989096, 0.147273, -0.000000, 0.000000, -0.000000, 1.000000, 0.147273, -0.989096, -0.000000),
    [6] = CFrame.new(-17.27086067199707, 19.310577392578125, -24.36148452758789, 0.983801, 0.178186, -0.019656, -0.009458, 0.161085, 0.986895, 0.179017, -0.970722, 0.160161),
    [7] = CFrame.new(-33.62523651123047, -1.3948707580566406, -26.263866424560547, 0.989100, 0.147246, -0.000060, 0.000067, -0.000045, 1.000000, 0.147246, -0.989100, -0.000055),
    [8] = CFrame.new(-33.01759719848633, 3.2428245544433594, -26.198013305664062, 0.979402, 0.088606, 0.181439, -0.157184, -0.229475, 0.960539, 0.126745, -0.969274, -0.210821),
    [9] = CFrame.new(-19.841938018798828, 25.088504791259766, -21.244647979736328, 0.983802, 0.178176, -0.019680, -0.009438, 0.161119, 0.986890, 0.179011, -0.970718, 0.160191),
    [10] = CFrame.new(-28.031400680541992, 45.01426315307617, -22.020187377929688, 0.989866, 0.141886, -0.005728, 0.000024, 0.040174, 0.999193, 0.142002, -0.989068, 0.039764),
    [11] = CFrame.new(-31.335289001464844, 13.57012939453125, -24.988859176635742, 0.979402, 0.168835, 0.110751, -0.157184, 0.293209, 0.943038, 0.126745, -0.941022, 0.313708),
    [12] = CFrame.new(-34.142669677734375, 31.60045623779297, -22.660179138183594, 0.989138, 0.134770, 0.058669, -0.053355, -0.042714, 0.997662, 0.136961, -0.989956, -0.035059),
    [13] = CFrame.new(-22.32540512084961, 31.38629913330078, -21.216014862060547, 0.989626, 0.137306, 0.042282, -0.028869, -0.098254, 0.994743, 0.140738, -0.985644, -0.093270),
    [14] = CFrame.new(-37.04008102416992, 25.401622772216797, -23.300291061401367, 0.987322, 0.143047, 0.068796, -0.080276, 0.076087, 0.993864, 0.136935, -0.986787, 0.086605),
    [15] = CFrame.new(-21.639930725097656, -1.0972518920898438, -27.79381561279297, 0.989074, 0.147421, -0.000028, 0.000035, -0.000051, 1.000000, 0.147421, -0.989074, -0.000055)
}

local baseOriginal = cframes[1]

local function executarMovimento()
    local todosProps = {}
    local nomeAlvo = "Prop" .. player.Name

    for _, obj in pairs(PASTA_PROPS:GetChildren()) do
        if string.find(obj.Name, nomeAlvo) then
            if obj:FindFirstChild("SetCurrentCFrame") then
                table.insert(todosProps, obj)
            end
        end
    end

    table.sort(todosProps, function(a, b)
        local numA = tonumber(a.Name:match("%d+$")) or 0
        local numB = tonumber(b.Name:match("%d+$")) or 0
        return numA < numB
    end)

    for i = 1, #todosProps do
        local prop = todosProps[i]
        if i <= 15 then
            local remoteBegin = prop:FindFirstChild("BeginPreview")
            local remoteSet = prop:FindFirstChild("SetCurrentCFrame")
            local remoteEnd = prop:FindFirstChild("EndPreview")

            if remoteBegin and remoteSet and remoteEnd then
                local cframeOriginal = cframes[i]
                local rotacaoOriginal = cframeOriginal - cframeOriginal.Position
                local offsetPosicao = cframeOriginal.Position - baseOriginal.Position
                local novoCFrame = CFrame.new(POSICAO_ALVO + offsetPosicao) * rotacaoOriginal

                pcall(function()
                    remoteBegin:InvokeServer()
                    remoteSet:InvokeServer(novoCFrame)
                    remoteEnd:InvokeServer()
                end)
            end
        end
        task.wait(0.15)
    end
end

executarMovimento()

        end
    },
    {

        name = "PropSpawn", usage = ";PropSpawn ", desc = "Spawn Props", exec = function(args)
            local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer

local args = {
    [1] = "PickingTools",
    [2] = "PropMaker"
}

local success, result = pcall(function()
    return ReplicatedStorage
        :WaitForChild("RE", 9e9)
        :WaitForChild("1Too1l", 9e9)
        :InvokeServer(unpack(args))
end)

if not success then
    return
end

local Backpack = Player:WaitForChild("Backpack")
local StarterGear = Player:WaitForChild("StarterGear")

local Tool = Backpack:WaitForChild("PropMaker", 10)

if not Tool then
    return
end

if not StarterGear:FindFirstChild("PropMaker") then
    Tool:Clone().Parent = StarterGear
end

local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

if Tool.Parent == Backpack then
    Humanoid:EquipTool(Tool)
end



        end
    },
    
    { name = "cb", usage = ";cb on/off [nick]", desc = "Child bang no jogador", exec = function(args)
        local state = args[1] and args[1]:lower()
        local query = args[2]
        if state == "on" then
            if not query then return end
            local target = findPlayer(query)
            if not target then return end
            if cbAtivo then if cbConn then cbConn:Disconnect() end end
            cbAtivo = true
            cbTarget = target
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if not npc then pcall(function() ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Bab1yFollo1w"):FireServer("SpawnChild", "BabyBoy") end) task.wait(1) npc = workspace[Player.Name]:FindFirstChild("FollowCharacter") end
            if npc then
                local humanoid = npc:WaitForChild("Humanoid")
                humanoid.PlatformStand = true
                local t = 0
                cbConn = RunService.Heartbeat:Connect(function(dt)
                    if not cbAtivo or not cbTarget or not cbTarget.Character then
                        if cbConn then cbConn:Disconnect() end
                        cbAtivo = false
                        if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
                        return
                    end
                    local targChar = cbTarget.Character
                    local rootTarget = targChar:FindFirstChild("HumanoidRootPart")
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if rootTarget and root then
                        t = t + dt * 3
                        local move = math.sin(t) * 1.5
                        root.CFrame = rootTarget.CFrame * CFrame.new(0, -2, 2 + move)
                    end
                end)
            end
        elseif state == "off" then
            cbAtivo = false
            if cbConn then cbConn:Disconnect() cbConn = nil end
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
        end
    end },{ name = "HelicopterInfernus", usage = ";helicopterinfernus on/off [nick]", desc = "Helicópteros orbitam o jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")

    if state == "off" then
        if _G.HelicopterConnection then
            _G.HelicopterConnection:Disconnect()
            _G.HelicopterConnection = nil
        end
        if _G.HelicopterFolderConn then
            _G.HelicopterFolderConn:Disconnect()
            _G.HelicopterFolderConn = nil
        end
        if _G.HelicopterObjects then
            for heli in pairs(_G.HelicopterObjects) do
                if heli and heli.Parent then
                    pcall(function() heli:Destroy() end)
                end
            end
            _G.HelicopterObjects = nil
        end
        return
    end

    if state ~= "on" then return end
    if not query then return end

    local target = nil
    query = query:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Players.LocalPlayer then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target then return end

    local folder = workspace:WaitForChild("Helicopters", 5)
    if not folder then return end

    if _G.HelicopterConnection then _G.HelicopterConnection:Disconnect() end
    if _G.HelicopterFolderConn then _G.HelicopterFolderConn:Disconnect() end

    _G.HelicopterObjects = {}
    local angle = 0

    local function register(obj)
        if obj:IsA("Model") and obj.Name == "ChinookRescue" then
            _G.HelicopterObjects[obj] = true
            local character = target.Character
            local torso = character and (character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart"))
            if torso then
                pcall(function() obj:PivotTo(torso.CFrame) end)
            end
        end
    end

    for _, obj in ipairs(folder:GetChildren()) do
        register(obj)
    end

    _G.HelicopterFolderConn = folder.ChildAdded:Connect(register)

    _G.HelicopterConnection = RunService.Heartbeat:Connect(function(dt)
        local character = target.Character
        local torso = character and (character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart"))
        if not torso then return end

        angle = angle + (dt * 35)
        local count = 0

        for helicopter in pairs(_G.HelicopterObjects) do
            if helicopter.Parent then
                count = count + 1
                local phase = angle + count * 0.7
                local offset = CFrame.new(
                    math.cos(phase * 2) * 2,
                    math.sin(phase * 3) * 2,
                    math.sin(phase * 2) * 2
                )

                pcall(function()
                    helicopter:PivotTo(
                        torso.CFrame * offset *
                        CFrame.Angles(phase * 3, phase * 2, phase * 3)
                    )
                end)
            else
                _G.HelicopterObjects[helicopter] = nil
            end
        end
    end)
end },
    { name = "SetSpeedCar", usage = ";SetSpeedCar [numero]", desc = "Aplica a velocidade em todos os carros", exec = function(args)
        local num = tonumber(args[1])
        if not num then return end
        
        local count = 0
        local vehicles = workspace:FindFirstChild("Vehicles")
        if vehicles then
            for _, vehicle in pairs(vehicles:GetChildren()) do
                if vehicle:FindFirstChild("Seats") and vehicle.Seats:FindFirstChild("VehicleSeat") then
                    local seat = vehicle.Seats.VehicleSeat
                    local target = seat:FindFirstChild("MaxSpeed")
                    if target then
                        target.Value = num
                        count = count + 1
                    else
                        pcall(function()
                            seat.MaxSpeed = num
                            count = count + 1
                        end)
                    end
                end
            end
        end
    end },
    

    { name = "stopequipbomb", usage = ";stopequipbomb", desc = "Para de pegar bombas e volta", exec = function(args)
    if _G.EquipBombAtivo then
        _G.EquipBombAtivo = false
        local LP = game:GetService("Players").LocalPlayer
        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") and _G.EquipBombOriginalPos then
            char.HumanoidRootPart.CFrame = _G.EquipBombOriginalPos
            _G.EquipBombOriginalPos = nil
        end
    end
end },
{ name = "equipbomb", usage = ";equipbomb [quantidade]", desc = "Pega a quantidade de bombas", exec = function(args)
    local qtd = tonumber(args[1]) or 50
    if _G.EquipBombAtivo then return end
    _G.EquipBombAtivo = true

    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local char = LP.Character or LP.CharacterAdded:Wait()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local workspaceCom = workspace:FindFirstChild("WorkspaceCom")
    local criminalWeapons = workspaceCom and workspaceCom:FindFirstChild("001_CriminalWeapons")
    local giveTools = criminalWeapons and criminalWeapons:FindFirstChild("GiveTools")
    local bomb = giveTools and giveTools:FindFirstChild("Bomb")
    local click = bomb and bomb:FindFirstChildOfClass("ClickDetector")

    if not bomb or not click then return end

    _G.EquipBombOriginalPos = hrp.CFrame
    hrp.CFrame = bomb.CFrame + Vector3.new(0, 3, 0)
    task.wait(0.3)

    local pegou = 0
    while pegou < qtd and _G.EquipBombAtivo do
        pcall(function() fireclickdetector(click) end)
        pegou = pegou + 1
        
        if pegou % 10 == 0 then
            task.wait(0.5)
        else
            task.wait(0.25)
        end
    end

    if _G.EquipBombAtivo then
        task.wait(0.5)
        hrp.CFrame = _G.EquipBombOriginalPos
    end
    
    _G.EquipBombAtivo = false
    _G.EquipBombOriginalPos = nil
end },
{ name = "view", usage = ";view [nick]", desc = "Veja a visao do jogador", exec = function(args)
    local query = args[1]
    if not query then return end
    
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LP = Players.LocalPlayer
    local viewActive = _G.ViewActive
    local viewConnection = _G.ViewConnection

    query = query:lower()
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target then
        warn("[View] Jogador nao encontrado.")
        return
    end

    if _G.ViewActive then
        if _G.ViewConnection then _G.ViewConnection:Disconnect() end
    end
    
    _G.ViewActive = true
    _G.ViewTarget = target
    
    _G.ViewConnection = RunService.Heartbeat:Connect(function()
        if not _G.ViewActive or not _G.ViewTarget or not _G.ViewTarget.Character then
            if _G.ViewConnection then _G.ViewConnection:Disconnect() end
            return
        end
        local hum = _G.ViewTarget.Character:FindFirstChild("Humanoid")
        if hum then
            workspace.CurrentCamera.CameraSubject = hum
        end
    end)
end },

{ name = "unview", usage = ";unview", desc = "Volta para sua propria visao", exec = function(args)
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer

    if _G.ViewActive then
        _G.ViewActive = false
        if _G.ViewConnection then
            _G.ViewConnection:Disconnect()
            _G.ViewConnection = nil
        end
        local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
        if hum then
            workspace.CurrentCamera.CameraSubject = hum
        end
    end
end }, { name = "Explodefabric", usage = ";Explodefabric", desc = "Ativa o exploit na fabrica", exec = function(args)
    task.spawn(function()
        local player = game.Players.LocalPlayer
        local myNickname = player.Name
        local camera = workspace.CurrentCamera
        local startPosition
        
        local character = player.Character or player.CharacterAdded:Wait()
        local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
        
        startPosition = humanoidRootPart.CFrame
        
        humanoidRootPart.CFrame = CFrame.new(506, 3, 390)
        task.wait(0.5)
        
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Lot:Claim"):InvokeServer(38)
        
        workspace:WaitForChild("001_Lots"):WaitForChild(myNickname .. "House"):WaitForChild("HousePickedByPlayer"):WaitForChild("HouseModel"):WaitForChild("Permissions:IsPropPlacementBlockedForOthers"):InvokeServer()
        
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Lot:BuildProperty"):InvokeServer(38, "001_Landmark")
        task.wait(4)
        
        local character = player.Character or player.CharacterAdded:Wait()
        local hrp = character:WaitForChild("HumanoidRootPart")
        local originalCFrame = hrp.CFrame
        
        local houseFolder = workspace["001_Lots"][player.Name.."House"]
        local houseModel = houseFolder.HousePickedByPlayer.HouseModel
        local tower = houseModel.Exterior.Tower.Obby_Tower2
        
        local function activate(root)
            local cd = root:FindFirstChild("ClickDetector")
            if cd then
                fireclickdetector(cd)
            end
        end
        
        local indices = {2, 6, 5, 4, 3}
        local targets = {}
        
        for _, i in ipairs(indices) do
            local obj = tower:GetChildren()[i]
            if obj then
                table.insert(targets, obj)
            end
        end
        
        local extraValve = tower:FindFirstChild("WaterValve")
        if extraValve then
            table.insert(targets, extraValve)
        end
        
        for i, obj in ipairs(targets) do
            local valve = obj:FindFirstChild("WaterValve") or obj
            local root = valve:FindFirstChild("RootPart")
            
            if root then
                hrp.CFrame = root.CFrame + Vector3.new(0,3,0)
                task.wait(0.5)
                activate(root)
                task.wait(2)
            end
        end
        
        hrp.CFrame = originalCFrame
        task.wait(1)
        
        local houseIndices = {45, 48, 49, 50, 51, 52, 6, 4, 47}
        
        for _, index in ipairs(houseIndices) do
            local obj = houseModel:GetChildren()[index]
            
            if obj then
                local root = obj:FindFirstChild("RootPart") or obj
                
                if root:IsA("BasePart") then
                    hrp.CFrame = root.CFrame + Vector3.new(0,3,0)
                    task.wait(0.5)
                    activate(root)
                    task.wait(2)
                end
            end
        end
        
        hrp.CFrame = originalCFrame
        task.wait(1)
        
        local hitbox = houseModel:FindFirstChild("WasteRoom") and houseModel.WasteRoom:FindFirstChild("Switch") and houseModel.WasteRoom.Switch:FindFirstChild("Hitbox")
        
        if hitbox then
            hrp.CFrame = hitbox.CFrame + Vector3.new(0,3,0)
            task.wait(0.5)
            activate(hitbox)
        end
        
        task.wait(0.5)
        hrp.CFrame = originalCFrame
        task.wait(4)
        
        local UserInputService = game:GetService("UserInputService")
        local VirtualInputManager = game:GetService("VirtualInputManager")
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local RunService = game:GetService("RunService")
        
        local turbine1 = workspace["001_Lots"][myNickname .. "House"].HousePickedByPlayer.HouseModel:WaitForChild("Turbine1")
        local turbine2 = workspace["001_Lots"][myNickname .. "House"].HousePickedByPlayer.HouseModel.Turbine2:WaitForChild("RepairHitbox")
        
        local pos1 = Vector3.new(621, 4, 558)
        local pos2 = Vector3.new(645, 4, 520)
        local pos3 = Vector3.new(647, 4, 424)
        
        local RANGE = 7
        
        local function primeiraPessoa()
            player.CameraMinZoomDistance = 0.5
            player.CameraMaxZoomDistance = 0.5
        end
        
        local function terceiraPessoa()
            player.CameraMinZoomDistance = 5
            player.CameraMaxZoomDistance = 15
        end
        
        local function olharPara(alvo)
            local posAlvo
            
            if alvo:IsA("Model") then
                posAlvo = alvo:GetPivot().Position
            else
                posAlvo = alvo.Position
            end
            
            camera.CFrame = CFrame.new(camera.CFrame.Position, posAlvo)
        end
        
        local cameraConnection
        local cameraActive = false
        
        local function startCameraControl()
            if cameraConnection then cameraConnection:Disconnect() end
            cameraActive = true
            
            cameraConnection = RunService.RenderStepped:Connect(function()
                if not cameraActive then return end
                local char = player.Character
                if not char or not char:FindFirstChild("HumanoidRootPart") then return end
                
                local pos = char.HumanoidRootPart.Position
                
                local function perto(p)
                    return (pos - p).Magnitude <= RANGE
                end
                
                if perto(pos1) then
                    primeiraPessoa()
                    local alvo = pos1 + Vector3.new(-20, 0, 0)
                    camera.CFrame = CFrame.new(camera.CFrame.Position, alvo)
                    return
                end
                
                if perto(pos2) then
                    primeiraPessoa()
                    olharPara(turbine1)
                    return
                end
                
                if perto(pos3) then
                    primeiraPessoa()
                    olharPara(turbine2)
                    return
                end
                
                terceiraPessoa()
            end)
        end
        
        local function stopCameraControl()
            cameraActive = false
            if cameraConnection then
                cameraConnection:Disconnect()
                cameraConnection = nil
            end
            terceiraPessoa()
        end
        
        local function desequiparTodasBombas()
            local character = player.Character or player.CharacterAdded:Wait()
            local backpack = player.Backpack
            
            local bombs = {}
            for _, v in ipairs(character:GetChildren()) do
                if v.Name == "Bomb" then
                    table.insert(bombs, v)
                end
            end
            
            for _, bomb in ipairs(bombs) do
                bomb.Parent = backpack
                task.wait(0.1)
            end
        end
        
        local function equipar2Bombas()
            local character = player.Character or player.CharacterAdded:Wait()
            local backpack = player.Backpack
            
            local bombsParaEquipar = {}
            
            for _, v in ipairs(backpack:GetChildren()) do
                if v.Name == "Bomb" and #bombsParaEquipar < 2 then
                    table.insert(bombsParaEquipar, v)
                end
            end
            
            if #bombsParaEquipar < 2 then
                return false
            end
            
            for _, bombTool in ipairs(bombsParaEquipar) do
                bombTool.Parent = character
                task.wait(0.3)
            end
            
            return true
        end
        
        local function ativarRemoteDasBombasEquipadas()
            local character = player.Character or player.CharacterAdded:Wait()
            local remote = ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Blo1wBomb1sServe1r")
            
            for _, v in ipairs(character:GetChildren()) do
                if v.Name == "Bomb" then
                    v:Activate()
                    task.wait(0.2)
                    remote:FireServer("Bomb" .. player.Name)
                    task.wait(0.2)
                end
            end
        end
        
        local function pegar15Bombas()
            local character = player.Character or player.CharacterAdded:Wait()
            local hrp = character:WaitForChild("HumanoidRootPart")
            
            local bomb = workspace.WorkspaceCom["001_CriminalWeapons"].GiveTools.Bomb
            local click = bomb:FindFirstChildOfClass("ClickDetector")
            
            hrp.CFrame = bomb.CFrame + Vector3.new(0, 3, 0)
            task.wait(1)
            
            local function contar()
                local total = 0
                for _, v in ipairs(player.Backpack:GetChildren()) do
                    if v.Name == "Bomb" then total = total + 1 end
                end
                for _, v in ipairs(character:GetChildren()) do
                    if v.Name == "Bomb" then total = total + 1 end
                end
                return total
            end
            
            while contar() < 15 do
                fireclickdetector(click)
                task.wait(0.2)
            end
            
            task.wait(1)
        end
        
        local function umCliqueNoChao()
            local character = player.Character
            if not character then return end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local origin = hrp.Position
            local direction = hrp.CFrame.LookVector * 5
            
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Blacklist
            rayParams.FilterDescendantsInstances = {character}
            
            local result = workspace:Raycast(origin, direction, rayParams)
            
            local hitPos
            
            if result then
                hitPos = result.Position
            else
                hitPos = origin + direction - Vector3.new(0, 3, 0)
            end
            
            local screenPoint = camera:WorldToScreenPoint(hitPos)
            local pos = Vector2.new(screenPoint.X, screenPoint.Y)
            
            if UserInputService.TouchEnabled then
                VirtualInputManager:SendTouchInput(pos.X, pos.Y, 0, true, 0, game)
                task.wait(0.1)
                VirtualInputManager:SendTouchInput(pos.X, pos.Y, 0, false, 0, game)
            else
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                task.wait(0.1)
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
            end
        end
        
        local function teleportToPosition(x, y, z)
            local character = player.Character
            if not character then return end
            
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            hrp.CFrame = CFrame.new(Vector3.new(x, y, z))
            task.wait(1)
        end
        
        pegar15Bombas()
        task.wait(2)
        desequiparTodasBombas()
        task.wait(2)
        
        teleportToPosition(621, 4, 558)
        task.wait(1)
        startCameraControl()
        task.wait(2)
        equipar2Bombas()
        task.wait(1.5)
        ativarRemoteDasBombasEquipadas()
        task.wait(1.5)
        umCliqueNoChao()
        task.wait(2)
        desequiparTodasBombas()
        task.wait(1.5)
        stopCameraControl()
        task.wait(2)
        
        teleportToPosition(645, 4, 520)
        task.wait(1)
        startCameraControl()
        task.wait(2)
        equipar2Bombas()
        task.wait(1.5)
        ativarRemoteDasBombasEquipadas()
        task.wait(1.5)
        umCliqueNoChao()
        task.wait(2)
        desequiparTodasBombas()
        task.wait(1.5)
        stopCameraControl()
        task.wait(2)
        
        teleportToPosition(647, 4, 424)
        task.wait(1)
        startCameraControl()
        task.wait(2)
        equipar2Bombas()
        task.wait(1.5)
        ativarRemoteDasBombasEquipadas()
        task.wait(1.5)
        umCliqueNoChao()
        task.wait(2)
        desequiparTodasBombas()
        task.wait(1.5)
        stopCameraControl()
        task.wait(2)
        
        local finalCharacter = player.Character or player.CharacterAdded:Wait()
        local finalHrp = finalCharacter:WaitForChild("HumanoidRootPart")
        finalHrp.CFrame = startPosition
    end)
end },
{ name = "CmdHelp", usage = ";CmdHelp on/off", desc = "Ativa/desativa ajuda automatica", exec = function(args) 
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TextChatService = game:GetService("TextChatService")

    if state == "on" then
        if _G.CmdHelpAtivo then return end
        _G.CmdHelpAtivo = true
        _G.CmdHelpConns = {}

        local function sendMessage(msg)
            pcall(function()
                if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                    TextChatService.TextChannels.RBXGeneral:SendAsync(msg)
                else
                    ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
                end
            end)
        end
        
        local function teleportToPlayer(targetPlayer)
            local myChar = LP.Character
            local tgtChar = targetPlayer.Character
            if not myChar or not tgtChar then return end
            local myHRP = myChar:FindFirstChild("HumanoidRootPart")
            local tgtHRP = tgtChar:FindFirstChild("HumanoidRootPart")
            if myHRP and tgtHRP then
                myHRP.CFrame = tgtHRP.CFrame + Vector3.new(0, 3, 0)
                task.wait(1)
                sendMessage("Ola, no que eu posso lhe ajudar?")
            end
        end
        
        local function setupPlayer(p)
            if p == LP then return end
            local conn = p.Chatted:Connect(function(message)
                if _G.CmdHelpAtivo and message:lower():find(";help") then
                    teleportToPlayer(p)
                end
            end)
            if not _G.CmdHelpConns[p] then _G.CmdHelpConns[p] = {} end
            table.insert(_G.CmdHelpConns[p], conn)
        end

        for _, p in ipairs(Players:GetPlayers()) do
            setupPlayer(p)
        end
        
        _G.CmdHelpListener = Players.PlayerAdded:Connect(setupPlayer)
        
    elseif state == "off" then
        _G.CmdHelpAtivo = false
        if _G.CmdHelpListener then 
            _G.CmdHelpListener:Disconnect() 
            _G.CmdHelpListener = nil 
        end
        
        if _G.CmdHelpConns then
            for p, conns in pairs(_G.CmdHelpConns) do
                for _, conn in ipairs(conns) do
                    pcall(function() conn:Disconnect() end)
                end
            end
            _G.CmdHelpConns = {}
        end
    end
end },    { name = "grudar", usage = ";grudar [nick]", desc = "Gruda no jogador", exec = function(args)
        local query = table.concat(args, " "):lower()
        if query == "" then return end
        
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LP = Players.LocalPlayer
        
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                    target = p
                    break
                end
            end
        end
        
        if target then
            _G.Grudado = target
            if _G.GrudarConn then _G.GrudarConn:Disconnect() end
            _G.GrudarConn = RunService.Heartbeat:Connect(function()
                if _G.Grudado and _G.Grudado.Character and LP.Character then
                    local myHRP = LP.Character:FindFirstChild("HumanoidRootPart")
                    local tgtHRP = _G.Grudado.Character:FindFirstChild("HumanoidRootPart")
                    if myHRP and tgtHRP then
                        myHRP.CFrame = tgtHRP.CFrame + Vector3.new(2, 0, 2)
                    end
                end
            end)
        end
    end },
    
    { name = "desgrudar", usage = ";desgrudar", desc = "Para de grudar", exec = function()
        _G.Grudado = nil
        if _G.GrudarConn then _G.GrudarConn:Disconnect() _G.GrudarConn = nil end
    end },
    
    { name = "noclip", usage = ";noclip", desc = "Ativa o noclip", exec = function()
        if _G.NoclippingActive then return end
        _G.NoclippingActive = true
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LP = Players.LocalPlayer
        
        _G.NoclippingConn = RunService.Stepped:Connect(function()
            if _G.NoclippingActive and LP.Character then
                for _, child in pairs(LP.Character:GetDescendants()) do
                    if child:IsA("BasePart") and child.CanCollide then 
                        child.CanCollide = false 
                    end
                end
            end
        end)
    end },
    
    { name = "clip", usage = ";clip", desc = "Desativa o noclip", exec = function()
        _G.NoclippingActive = false
        if _G.NoclippingConn then _G.NoclippingConn:Disconnect() _G.NoclippingConn = nil end
        local Players = game:GetService("Players")
        local LP = Players.LocalPlayer
        if LP.Character then
            for _, child in pairs(LP.Character:GetDescendants()) do
                if child:IsA("BasePart") then child.CanCollide = true end
            end
        end
    end },
    
    { name = "sus", usage = ";sus [nick] [speed]", desc = "Sus", exec = function(args)
        local query = table.concat(args, " "):lower()
        if query == "" then return end
        
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LP = Players.LocalPlayer
        
        local target = nil
        local speed = tonumber(args[2]) or 3
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                    target = p
                    break
                end
            end
        end
        
        if target then
            if _G.SusConn then _G.SusConn:Disconnect() end
            if _G.SusDiedConn then _G.SusDiedConn:Disconnect() end
            if _G.SusAnim then _G.SusAnim:Stop() end
            
            local char = LP.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local anim = Instance.new("Animation")
                    anim.AnimationId = "rbxassetid://5918726674"
                    _G.SusAnim = hum:LoadAnimation(anim)
                    _G.SusAnim:Play(0.1, 1, 1)
                    _G.SusAnim:AdjustSpeed(speed)
                    
                    _G.SusDiedConn = hum.Died:Connect(function()
                        if _G.SusAnim then _G.SusAnim:Stop() end
                        if _G.SusConn then _G.SusConn:Disconnect() end
                    end)
                    
                    _G.SusConn = RunService.Stepped:Connect(function()
                        if target.Character then
                            local myHRP = char:FindFirstChild("HumanoidRootPart")
                            local tgtHRP = target.Character:FindFirstChild("HumanoidRootPart")
                            if myHRP and tgtHRP then
                                myHRP.CFrame = tgtHRP.CFrame * CFrame.new(0, 0, 1.1)
                            end
                        end
                    end)
                end
            end
        end
    end },
    
    { name = "unsus", usage = ";unsus", desc = "Para o sus", exec = function()
        if _G.SusDiedConn then _G.SusDiedConn:Disconnect() end
        if _G.SusAnim then _G.SusAnim:Stop() end
        if _G.SusConn then _G.SusConn:Disconnect() end
    end },
    
    { name = "sithead", usage = ";sithead [nick]", desc = "Senta na cabeca", exec = function(args)
        local query = table.concat(args, " "):lower()
        if query == "" then return end
        
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local LP = Players.LocalPlayer
        
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                    target = p
                    break
                end
            end
        end
        
        if target then
            if _G.HeadSitConn then _G.HeadSitConn:Disconnect() end
            local char = LP.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.Sit = true
                    _G.HeadSitConn = RunService.Heartbeat:Connect(function()
                        if target.Character and char and hum.Sit == true then
                            local myHRP = char:FindFirstChild("HumanoidRootPart")
                            local tgtHRP = target.Character:FindFirstChild("HumanoidRootPart")
                            if myHRP and tgtHRP then
                                myHRP.CFrame = tgtHRP.CFrame * CFrame.Angles(0, math.rad(0), 0) * CFrame.new(0, 1.6, 0.4)
                            end
                        end
                    end)
                end
            end
        end
    end },
    
    { name = "unsithead", usage = ";unsithead", desc = "Levanta da cabeca", exec = function()
        if _G.HeadSitConn then _G.HeadSitConn:Disconnect() _G.HeadSitConn = nil end
        local Players = game:GetService("Players")
        local LP = Players.LocalPlayer
        if LP.Character then
            local hum = LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Sit = false end
        end
    end },
        { name = "antsit", usage = ";antsit on/off", desc = "Anti sentar", exec = function(args)
        local state = args[1] and args[1]:lower()
        local Players = game:GetService("Players")
        local LP = Players.LocalPlayer

        local function disableSit()
            local char = LP.Character
            if char then 
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
            end 
        end

        if state == "on" then
            if _G.AntiSitActive then return end
            _G.AntiSitActive = true
            disableSit()
            _G.AntiSitConn = LP.CharacterAdded:Connect(disableSit)
        elseif state == "off" then
            _G.AntiSitActive = false
            if _G.AntiSitConn then _G.AntiSitConn:Disconnect() _G.AntiSitConn = nil end
            local char = LP.Character
            if char then 
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
            end
        end
    end },
    
    { name = "antcrash", usage = ";antcrash on/off", desc = "Anti crash", exec = function(args)
        local state = args[1] and args[1]:lower()
        local LP = game:GetService("Players").LocalPlayer

        if state == "on" then
            if _G.AntiCrashActive then return end
            _G.AntiCrashActive = true
            local bulletScript = LP.PlayerScripts:FindFirstChild("BulletVisualizerScript")
            if bulletScript then bulletScript.Disabled = true end
        elseif state == "off" then
            _G.AntiCrashActive = false
            local bulletScript = LP.PlayerScripts:FindFirstChild("BulletVisualizerScript")
            if bulletScript then bulletScript.Disabled = false end
        end
    end },
    
    { name = "antvoid", usage = ";antvoid on/off", desc = "Anti void", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if _G.AntiVoidActive then return end
            _G.AntiVoidActive = true
            workspace.FallenPartsDestroyHeight = 0 / 0
        elseif state == "off" then
            _G.AntiVoidActive = false
            workspace.FallenPartsDestroyHeight = -500
        end
    end },
    
    { name = "antcolisao", usage = ";antcolisao on/off", desc = "Anti colisao", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if _G.AntiColisaoActive then return end
            _G.AntiColisaoActive = true
            _G.AntiColisaoParts = {}
            local function addPart(part)
                if part:IsA("BasePart") and not part.Anchored and not _G.AntiColisaoParts[part] then
                    _G.AntiColisaoParts[part] = true
                    part.CanCollide = false
                end
            end
            local function scanAll() 
                for _, part in ipairs(workspace:GetDescendants()) do addPart(part) end 
            end
            scanAll()
            _G.AntiColisaoConn = workspace.DescendantAdded:Connect(addPart)
        elseif state == "off" then
            _G.AntiColisaoActive = false
            if _G.AntiColisaoConn then _G.AntiColisaoConn:Disconnect() _G.AntiColisaoConn = nil end
            if _G.AntiColisaoParts then
                for part in pairs(_G.AntiColisaoParts) do 
                    if part and part.Parent then part.CanCollide = true end 
                end
                _G.AntiColisaoParts = nil
            end
        end
    end },
{

    name = "GetPatins", usage = ";GetPatins", desc = "Ativa os patins", exec = function(args)
     
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local Settings = {
    ["Fade In"] = 0.1,
    ["Fade Out"] = 0.1,
    ["Weight"] = 1,
    ["Speed"] = 1
}

local ANIMATIONS = {
    Idle = "131222297033593",
    Walk = "113586833944303",
    Run = "140700426367366",
    Jump = "98768793881080"
}

local START_SPEED = 75
local MAX_SPEED = 160
local ACCELERATION = 12
local DECELERATION = 18
local RUN_THRESHOLD = 105

local state = {
    Equipped = false,
    CurrentTrack = nil,
    IdleTrack = nil,
    WalkTrack = nil,
    RunTrack = nil,
    JumpTrack = nil,
    Connection = nil,
    StateConnection = nil,
    OriginalSpeed = nil,
    CurrentSpeed = START_SPEED
}

local tool = Instance.new("Tool")
tool.Name = ""
tool.TextureId = "rbxassetid://8691200320"
tool.RequiresHandle = false
tool.CanBeDropped = false
tool.Parent = player:WaitForChild("Backpack")

local function getHumanoid()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function loadTrack(animationId)
    local humanoid = getHumanoid()
    if not humanoid then return end

    local animId

    local ok, result = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(animationId))
    end)

    if ok and result and #result > 0 then
        local anim = result[1]

        if anim:IsA("Animation") then
            animId = anim.AnimationId
        end
    end

    if not animId then
        animId = "rbxassetid://" .. tostring(animationId)
    end

    local newAnim = Instance.new("Animation")
    newAnim.AnimationId = animId

    local newTrack = humanoid:LoadAnimation(newAnim)
    newTrack.Priority = Enum.AnimationPriority.Action4
    newTrack.Looped = true

    return newTrack
end

local function stopEmote()
    if state.CurrentTrack then
        state.CurrentTrack:Stop(Settings["Fade Out"])
        state.CurrentTrack = nil
    end
end

local function playTrack(track)
    if not state.Equipped or not track then return end

    if state.CurrentTrack == track and track.IsPlaying then
        return
    end

    stopEmote()

    local weight = Settings["Weight"]
    if weight == 0 then
        weight = 0.001
    end

    track:Play(
        Settings["Fade In"],
        weight,
        Settings["Speed"]
    )

    state.CurrentTrack = track
end

local function updateAnimation()
    if not state.Equipped then return end

    local humanoid = getHumanoid()
    if not humanoid then return end

    local humanoidState = humanoid:GetState()
    local moving = humanoid.MoveDirection.Magnitude > 0.05

    if humanoidState == Enum.HumanoidStateType.Jumping
        or humanoidState == Enum.HumanoidStateType.Freefall then

        playTrack(state.JumpTrack)

    elseif moving then

        if state.CurrentSpeed >= RUN_THRESHOLD then
            playTrack(state.RunTrack)
        else
            playTrack(state.WalkTrack)
        end

    else
        playTrack(state.IdleTrack)
    end
end

local function invokeRemote()
    local remote = ReplicatedStorage
        :WaitForChild("Remotes", 9e9)
        :WaitForChild("WearBundle", 9e9)

    local args = {
        [1] = 100928159564837
    }

    local success, result = pcall(function()
        return remote:InvokeServer(unpack(args))
    end)

    if not success then
        warn("WearBundle:", result)
    end
end

local function equipPatins()
    if state.Equipped then return end

    local humanoid = getHumanoid()
    if not humanoid then return end

    state.Equipped = true

    state.OriginalSpeed = humanoid.WalkSpeed
    state.CurrentSpeed = START_SPEED

    humanoid.WalkSpeed = START_SPEED

    invokeRemote()

    state.IdleTrack = loadTrack(ANIMATIONS.Idle)
    state.WalkTrack = loadTrack(ANIMATIONS.Walk)
    state.RunTrack = loadTrack(ANIMATIONS.Run)
    state.JumpTrack = loadTrack(ANIMATIONS.Jump)

    state.StateConnection = humanoid.StateChanged:Connect(function()
        updateAnimation()
    end)

    state.Connection = RunService.Heartbeat:Connect(function(dt)
        if not state.Equipped then return end

        local humanoid = getHumanoid()
        if not humanoid or humanoid.Health <= 0 then return end

        local moving = humanoid.MoveDirection.Magnitude > 0.05

        if moving then
            state.CurrentSpeed = math.min(
                state.CurrentSpeed + ACCELERATION * dt,
                MAX_SPEED
            )
        else
            state.CurrentSpeed = math.max(
                state.CurrentSpeed - DECELERATION * dt,
                START_SPEED
            )
        end

        humanoid.WalkSpeed = state.CurrentSpeed

        updateAnimation()
    end)

    updateAnimation()
end

local function unequipPatins()
    if not state.Equipped then return end

    state.Equipped = false

    invokeRemote()

    if state.Connection then
        state.Connection:Disconnect()
        state.Connection = nil
    end

    if state.StateConnection then
        state.StateConnection:Disconnect()
        state.StateConnection = nil
    end

    stopEmote()

    for _, name in ipairs({"IdleTrack", "WalkTrack", "RunTrack", "JumpTrack"}) do
        local track = state[name]

        if track then
            track:Stop(Settings["Fade Out"])
            track:Destroy()
            state[name] = nil
        end
    end

    local humanoid = getHumanoid()

    if humanoid then
        humanoid.WalkSpeed = state.OriginalSpeed or 16
    end

    state.OriginalSpeed = nil
    state.CurrentSpeed = START_SPEED
    state.CurrentTrack = nil
end

tool.Equipped:Connect(equipPatins)
tool.Unequipped:Connect(unequipPatins)

    end


},
    { name = "firebomb", usage = ";firebomb on/off", desc = "Explode todas as bombas", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if firebombAtivo then return end
            firebombAtivo = true
            firebombThread = task.spawn(function()
                while firebombAtivo do
                    local char = player.Character or player.CharacterAdded:Wait()
                    local backpack = player.Backpack
                    local remote = ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Blo1wBomb1sServe1r")
                    local allTools = {}
                    for _, v in ipairs(backpack:GetChildren()) do if v.Name == "Bomb" then table.insert(allTools, v) end end
                    for _, v in ipairs(char:GetChildren()) do if v.Name == "Bomb" then table.insert(allTools, v) end end
                    for _, v in ipairs(player.StarterGear:GetChildren()) do if v.Name == "Bomb" then table.insert(allTools, v) end end
                    for _, bombTool in ipairs(allTools) do bombTool.Parent = char task.spawn(function() task.wait(1) bombTool:Activate() end) end
                    task.wait(0.5)
                    remote:FireServer("Bomb" .. player.Name)
                    task.wait(0.5)
                end
            end)
        elseif state == "off" then
            firebombAtivo = false
            if firebombThread then task.cancel(firebombThread) firebombThread = nil end
        end
    end },
    
    { name = "SetTurboCar", usage = ";SetTurboCar [numero]", desc = "Aplica o turbo em todos os carros", exec = function(args)
        local num = tonumber(args[1])
        if not num then return end
        
        local count = 0
        local vehicles = workspace:FindFirstChild("Vehicles")
        if vehicles then
            for _, vehicle in pairs(vehicles:GetChildren()) do
                if vehicle:FindFirstChild("Seats") and vehicle.Seats:FindFirstChild("VehicleSeat") then
                    local seat = vehicle.Seats.VehicleSeat
                    local target = seat:FindFirstChild("Turbo")
                    if target then
                        target.Value = num
                        count = count + 1
                    else
                        pcall(function()
                            seat.Turbo = num
                            count = count + 1
                        end)
                    end
                end
            end
        end
    end },
    { name = "FlingBall", usage = ";flingball on/off [nick]", desc = "Bola que persegue e arremessa o jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local LP = Players.LocalPlayer

    if state == "off" then
        _G.FlingBallActive = false
        if _G.FlingBallThread then
            pcall(function() task.cancel(_G.FlingBallThread) end)
            _G.FlingBallThread = nil
        end
        if Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_SoccerBalls") then
            local ball = Workspace.WorkspaceCom["001_SoccerBalls"]:FindFirstChild("Soccer" .. LP.Name)
            if ball then
                for _, child in ipairs(ball:GetChildren()) do
                    if child:IsA("BodyVelocity") then
                        child:Destroy()
                    end
                end
                ball.CanCollide = true
                ball.Massless = false
                ball.CustomPhysicalProperties = nil
            end
        end
        return
    end

    if state ~= "on" then return end
    if not query then return end

    query = query:lower()
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target then return end

    if _G.FlingBallActive then return end
    _G.FlingBallActive = true

    _G.FlingBallThread = task.spawn(function()
        local character = LP.Character or LP.CharacterAdded:Wait()
        local humanoid = character:WaitForChild("Humanoid")
        local backpack = LP:WaitForChild("Backpack")
        local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
        if not workspaceCom then return end
        local ServerBalls = workspaceCom:WaitForChild("001_SoccerBalls")

        local function GetBall()
            if not backpack:FindFirstChild("SoccerBall") then
                pcall(function()
                    ReplicatedStorage.RE:FindFirstChild("1Too1l"):InvokeServer("PickingTools", "SoccerBall")
                end)
            end
            local start = tick()
            repeat task.wait() until backpack:FindFirstChild("SoccerBall") or tick() - start > 5
            if backpack:FindFirstChild("SoccerBall") then
                backpack.SoccerBall.Parent = character
            end
            start = tick()
            repeat task.wait() until ServerBalls:FindFirstChild("Soccer" .. LP.Name) or tick() - start > 5
            if character:FindFirstChild("SoccerBall") then
                character.SoccerBall.Parent = backpack
            end
            return ServerBalls:FindFirstChild("Soccer" .. LP.Name)
        end

        local Ball = ServerBalls:FindFirstChild("Soccer" .. LP.Name) or GetBall()
        if not Ball then
            _G.FlingBallActive = false
            return
        end

        Ball.CanCollide = false
        Ball.Massless = true
        Ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)

        local tchar = target.Character
        if tchar and tchar:FindFirstChild("HumanoidRootPart") and tchar:FindFirstChild("Humanoid") then
            local troot = tchar.HumanoidRootPart
            local thum = tchar.Humanoid

            if Ball:FindFirstChildWhichIsA("BodyVelocity") then
                Ball:FindFirstChildWhichIsA("BodyVelocity"):Destroy()
            end

            local bv = Instance.new("BodyVelocity")
            bv.Velocity = Vector3.new(3.15e10, 3.15e10, 3.15e10)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 9e900
            bv.Parent = Ball

            while _G.FlingBallActive do
                if not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then break end
                tchar = target.Character
                troot = tchar.HumanoidRootPart
                thum = tchar.Humanoid

                if troot.Velocity.Magnitude > 0 then
                    local pos_x = troot.Position.X + (troot.Velocity.X / 1.5)
                    local pos_y = troot.Position.Y + (troot.Velocity.Y / 1.5)
                    local pos_z = troot.Position.Z + (troot.Velocity.Z / 1.5)
                    Ball.CFrame = CFrame.new(pos_x, pos_y, pos_z)
                    Ball.Orientation = Ball.Orientation + Vector3.new(45, 60, 30)
                else
                    for _, v in pairs(tchar:GetChildren()) do
                        if v:IsA("BasePart") and v.CanCollide and not v.Anchored then
                            Ball.CFrame = v.CFrame
                            task.wait(1/6000)
                        end
                    end
                end
                task.wait(1/6000)
                
                if troot.Velocity.Magnitude > 1000 or thum.Health <= 0 or not tchar:IsDescendantOf(Workspace) then
                    break
                end
            end
            
            if Ball:FindFirstChild("BodyVelocity") then
                Ball:FindFirstChild("BodyVelocity"):Destroy()
            end
        end
        _G.FlingBallActive = false
    end)
end },{ name = "MartelinDoCaos", usage = ";MartelinDoCaos", desc = "Ativa o Martelo do Caos", exec = function(args)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")

    local player = Players.LocalPlayer
    local mouse = player:GetMouse()

    local Settings = {
        FadeIn = 0.1,
        FadeOut = 0.1,
        Weight = 1,
        Speed = 1,
        OrbitRadius = 2.5,
        OrbitHeight = -0.5,
        SpinSpeed = 250,
        SpinAngleStep = 45,
        OrientationZStep = 30,
        MaxWait = 5,
        FlingVelocity = 3.15e10,
        FlingP = 9e900
    }

    local WEAR_ID = 76843534607627
    local ANIMATIONS = {
        Walk = "118196099343209",
        Idle1 = "118016739440677",
        Idle2 = "73532860571147",
        Click = "125614568248596"
    }

    local state = {
        Equipped = false,
        CurrentTrack = nil,
        WalkTrack = nil,
        Idle1Track = nil,
        Idle2Track = nil,
        ClickTrack = nil,
        RunningConnection = nil,
        StateConnection = nil,
        ClickBusy = false,
        WearBusy = false,
        ActiveBalls = {},
        LastEquipTime = 0
    }

    local function getHumanoid()
        local character = player.Character
        if not character then return nil end
        return character:FindFirstChildOfClass("Humanoid")
    end

    local function wear()
        if state.WearBusy then return end
        state.WearBusy = true
        
        task.spawn(function()
            pcall(function()
                ReplicatedStorage:WaitForChild("Remotes", 5):WaitForChild("Wear", 5):InvokeServer(WEAR_ID, nil)
            end)
            task.wait(0.5)
            state.WearBusy = false
        end)
    end

    local function loadTrack(id)
        local humanoid = getHumanoid()
        if not humanoid then return end
        local animId
        local ok, result = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
        if ok and result and #result > 0 then
            local anim = result[1]
            if anim:IsA("Animation") then animId = anim.AnimationId end
        end
        if not animId then animId = "rbxassetid://" .. tostring(id) end
        local newAnim = Instance.new("Animation")
        newAnim.AnimationId = animId
        local newTrack = humanoid:LoadAnimation(newAnim)
        newTrack.Priority = Enum.AnimationPriority.Action4
        newTrack.Looped = true
        return newTrack
    end

    local function stopTrack(track)
        if track and track.IsPlaying then track:Stop(Settings.FadeOut) end
    end

    local function stopCurrent()
        if state.CurrentTrack then
            stopTrack(state.CurrentTrack)
            state.CurrentTrack = nil
        end
    end

    local function playTrack(track)
        if not state.Equipped or not track then return end
        if state.CurrentTrack == track and track.IsPlaying then return end
        stopCurrent()
        track:Play(Settings.FadeIn, math.max(Settings.Weight, 0.001), Settings.Speed)
        state.CurrentTrack = track
    end

    local function updateMovement()
        if not state.Equipped or state.ClickBusy then return end
        local humanoid = getHumanoid()
        if not humanoid then return end
        if humanoid.MoveDirection.Magnitude > 0.05 then
            playTrack(state.WalkTrack)
        else
            playTrack(state.Idle1Track)
        end
    end

    local function getTargetPlayer(target)
        if not target then return nil end
        local character = target:FindFirstAncestorOfClass("Model")
        if not character then return nil end
        return Players:GetPlayerFromCharacter(character)
    end

    local function cleanupEntry(entry)
        if not entry then return end
        entry.Active = false
        if entry.Thread then
            pcall(function() task.cancel(entry.Thread) end)
            entry.Thread = nil
        end
        if entry.Ball then
            pcall(function()
                for _, child in ipairs(entry.Ball:GetChildren()) do
                    if child:IsA("BodyVelocity") then child:Destroy() end
                    if child:IsA("Trail") then child:Destroy() end
                end
                entry.Ball.CanCollide = true
                entry.Ball.Massless = false
                entry.Ball.Anchored = entry.OriginalAnchored or false
                pcall(function() entry.Ball.CustomPhysicalProperties = nil end)
            end)
        end
    end

    local function stopBallFor(targetPlayer)
        if not targetPlayer then return end
        local entry = state.ActiveBalls[targetPlayer]
        if not entry then return end
        cleanupEntry(entry)
        state.ActiveBalls[targetPlayer] = nil
    end

    local function getSoccerBall()
        local char = player.Character
        if not char then return nil end
        local backpack = player:FindFirstChild("Backpack")
        if not backpack then return nil end

        local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
        if not workspaceCom then return nil end
        local serverBalls = workspaceCom:FindFirstChild("001_SoccerBalls")
        if not serverBalls then return nil end

        local existing = serverBalls:FindFirstChild("Soccer" .. player.Name)
        if existing then return existing end

        if not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") then
            local toolInvoker = ReplicatedStorage:FindFirstChild("RE") and ReplicatedStorage.RE:FindFirstChild("1Too1l")
            if toolInvoker then pcall(function() toolInvoker:InvokeServer("PickingTools", "SoccerBall") end) end
        end

        local elapsed = 0
        while not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") and elapsed < Settings.MaxWait do
            task.wait(0.1) elapsed = elapsed + 0.1
        end

        local ballTool = backpack:FindFirstChild("SoccerBall")
        if ballTool then ballTool.Parent = char end

        elapsed = 0
        while not char:FindFirstChild("SoccerBall") and elapsed < Settings.MaxWait do
            task.wait(0.1) elapsed = elapsed + 0.1
        end

        local soccerBallTool = char:FindFirstChild("SoccerBall")
        if soccerBallTool then
            local footballInteraction = soccerBallTool:FindFirstChild("FootballInteraction")
            if footballInteraction then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local footPosition = hrp.CFrame * CFrame.new(0, -2, 0.5)
                    pcall(function() footballInteraction:FireServer(footPosition) end)
                end
            end
        end

        elapsed = 0
        while not serverBalls:FindFirstChild("Soccer" .. player.Name) and elapsed < Settings.MaxWait do
            task.wait(0.1) elapsed = elapsed + 0.1
        end

        return serverBalls:FindFirstChild("Soccer" .. player.Name)
    end

    local function startBall(targetPlayer)
        if not targetPlayer then return end
        local char = targetPlayer.Character
        local torso = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
        if not torso then return end

        local ball = getSoccerBall()
        if not ball then return end

        local entry = {
            Ball = ball,
            Target = targetPlayer,
            OriginalAnchored = ball.Anchored,
            Active = true,
            Thread = nil
        }

        ball.CanCollide = false
        ball.Massless = true
        pcall(function() ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0) end)

        for _, child in ipairs(ball:GetChildren()) do
            if child:IsA("BodyVelocity") then child:Destroy() end
            if child:IsA("Trail") then child:Destroy() end
        end

        local trail = Instance.new("Trail")
        trail.Lifetime = 0.3
        trail.MinLength = 0.5
        trail.Transparency = NumberSequence.new(0.8)
        trail.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
        trail.Parent = ball

        local bv = Instance.new("BodyVelocity")
        bv.Name = "FlingPower"
        bv.Velocity = Vector3.new(Settings.FlingVelocity, Settings.FlingVelocity, Settings.FlingVelocity)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = Settings.FlingP
        bv.Parent = ball

        state.ActiveBalls[targetPlayer] = entry

        entry.Thread = task.spawn(function()
            local spinAngle = 150
            while entry.Active do
                local tchar = targetPlayer.Character
                if not tchar then break end
                local troot = tchar:FindFirstChild("HumanoidRootPart")
                local thum = tchar:FindFirstChildOfClass("Humanoid")
                if not troot or not thum then break end
                if thum.Health <= 0 or not tchar:IsDescendantOf(Workspace) then break end

                spinAngle = spinAngle + (Settings.SpinSpeed * (1/60))
                if spinAngle > math.pi * 2 then spinAngle = spinAngle - (math.pi * 2) end

                local orbitX = math.cos(spinAngle) * Settings.OrbitRadius
                local orbitZ = math.sin(spinAngle) * Settings.OrbitRadius
                local orbitPosition = troot.Position + Vector3.new(orbitX, Settings.OrbitHeight, orbitZ)

                ball.CFrame = CFrame.lookAt(orbitPosition, troot.Position)
                ball.Orientation = ball.Orientation + Vector3.new(Settings.SpinAngleStep, Settings.OrientationZStep, 30)

                task.wait(1/60)
            end
            if state.ActiveBalls[targetPlayer] == entry then
                state.ActiveBalls[targetPlayer] = nil
            end
            cleanupEntry(entry)
        end)

        local charConn
        charConn = targetPlayer.CharacterAdded:Connect(function()
            stopBallFor(targetPlayer)
            if charConn then charConn:Disconnect() end
        end)
        entry.CharConnection = charConn
    end

    local function toggleBall(targetPlayer)
        if not targetPlayer or targetPlayer == player then return end
        if state.ActiveBalls[targetPlayer] then
            stopBallFor(targetPlayer)
            return
        end
        task.spawn(function() startBall(targetPlayer) end)
    end

    local function clickPlayer()
        if not state.Equipped or state.ClickBusy then return end
        local targetPlayer = getTargetPlayer(mouse.Target)
        if not targetPlayer or targetPlayer == player then return end

        state.ClickBusy = true
        stopCurrent()

        local track = state.ClickTrack
        if track then
            track.Looped = false
            track:Play(Settings.FadeIn, math.max(Settings.Weight, 0.001), Settings.Speed)
            state.CurrentTrack = track
            task.delay(2, function()
                if not state.Equipped then return end
                stopTrack(track)
                if state.CurrentTrack == track then state.CurrentTrack = nil end
                state.ClickBusy = false
                updateMovement()
            end)
        else
            state.ClickBusy = false
        end
        
        toggleBall(targetPlayer)
    end

    local function equip()
        if state.Equipped then return end
        state.Equipped = true
        state.ClickBusy = false
        wear()
        local humanoid = getHumanoid()
        if not humanoid then return end

        state.WalkTrack = loadTrack(ANIMATIONS.Walk)
        state.Idle1Track = loadTrack(ANIMATIONS.Idle1)
        state.Idle2Track = loadTrack(ANIMATIONS.Idle2)
        state.ClickTrack = loadTrack(ANIMATIONS.Click)

        if state.WalkTrack then state.WalkTrack.Looped = true end
        if state.Idle1Track then state.Idle1Track.Looped = true end
        if state.Idle2Track then state.Idle2Track.Looped = true end
        if state.ClickTrack then state.ClickTrack.Looped = false end

        state.RunningConnection = humanoid.Running:Connect(function() updateMovement() end)
        state.StateConnection = humanoid.StateChanged:Connect(function() updateMovement() end)
        updateMovement()
    end

    local function unequip()
        if not state.Equipped then return end
        state.Equipped = false
        state.ClickBusy = false

        if state.RunningConnection then state.RunningConnection:Disconnect() state.RunningConnection = nil end
        if state.StateConnection then state.StateConnection:Disconnect() state.StateConnection = nil end

        stopTrack(state.CurrentTrack)
        stopTrack(state.WalkTrack)
        stopTrack(state.Idle1Track)
        stopTrack(state.Idle2Track)
        stopTrack(state.ClickTrack)

        state.CurrentTrack = nil
        state.WalkTrack = nil
        state.Idle1Track = nil
        state.Idle2Track = nil
        state.ClickTrack = nil
        wear()
    end

    local tool = Instance.new("Tool")
    tool.Name = "HammerBall"
    tool.TextureId = "rbxassetid://4813866018"
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    tool.Parent = player:WaitForChild("Backpack")

    tool.Equipped:Connect(function()
        if tick() - state.LastEquipTime < 0.5 then return end
        state.LastEquipTime = tick()
        equip()
    end)
    
    tool.Unequipped:Connect(unequip)
    tool.Activated:Connect(clickPlayer)

    Players.PlayerRemoving:Connect(function(p)
        if state.ActiveBalls[p] then stopBallFor(p) end
    end)
end },
{

    name = "portalgun", 
    usage = ";portalgun",
    desc = "Ativa a portal gun",
    exec = function(args)
        local Players = game:GetService("Players")
local player = Players.LocalPlayer

local ASSET_ID = 73908126000517

local success, objects = pcall(function()
    return game:GetObjects("rbxassetid://" .. ASSET_ID)
end)

if not success or not objects or not objects[1] then
    return
end

local model = objects[1]
local parts = {}

for _, obj in ipairs(model:GetDescendants()) do
    if obj:IsA("BasePart") then
        table.insert(parts, obj)
    elseif obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
        obj:Destroy()
    end
end

if model:IsA("BasePart") then
    table.insert(parts, model)
end

if #parts == 0 then
    model:Destroy()
    return
end

local function setColor(name, color)
    for _, obj in ipairs(parts) do
        if obj.Name == name then
            obj.Color = color
        end
    end
end

setColor("Capsule", Color3.fromRGB(0, 0, 0))
setColor("Cylinder", Color3.fromRGB(0, 0, 0))
setColor("Cylinder_1_2", Color3.fromRGB(0, 0, 0))
setColor("Subdivision_Surface_2", Color3.fromRGB(255, 255, 255))
setColor("Extrude", Color3.fromRGB(255, 255, 255))

local handle

for _, part in ipairs(parts) do
    if part.Name == "Handle" then
        handle = part
        break
    end
end

handle = handle or parts[1]
handle.Name = "Handle"

local tool = Instance.new("Tool")
tool.Name = "PortalGun"
tool.RequiresHandle = true
tool.CanBeDropped = false

handle.Parent = tool

for _, part in ipairs(parts) do
    if part ~= handle then
        part.Anchored = false
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Massless = true
        part.Parent = tool

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = handle
        weld.Part1 = part
        weld.Parent = handle
    end
end

handle.Anchored = false
handle.CanCollide = false
handle.CanTouch = false
handle.CanQuery = false
handle.Massless = true

model:Destroy()

tool.Grip = CFrame.new(-0.75, -0.2, 0) * CFrame.Angles(0, math.rad(-90), 0)

tool.Parent = player:WaitForChild("Backpack")


local PORTAL_ID = 15477285746
local ALTURA_OFFSET = 10

local portalA, portalB = nil, nil
local placingA = true
local teleportCooldown = {}
local TELEPORT_DELAY = 0.90
local mouse = player:GetMouse()
local portalAConns, portalBConns = {}, {}

local function getParts(portalModel)
    local t = {}
    if not portalModel then return t end
    for _, p in ipairs(portalModel:GetDescendants()) do
        if p:IsA("BasePart") then table.insert(t, p) end
    end
    return t
end

local function getPartsComTexture(portalModel)
    local t = {}
    if not portalModel then return t end
    for _, p in ipairs(portalModel:GetDescendants()) do
        if p:IsA("BasePart") then
            for _, filho in ipairs(p:GetChildren()) do
                if filho:IsA("Texture") or filho:IsA("Decal") or filho:IsA("SurfaceAppearance") then
                    table.insert(t, p)
                    break
                end
            end
        end
    end
    return t
end

local function destroyPortal(portal)
    if not portal then return end
    pcall(function() portal:Destroy() end)
end

local function limparConns(conns)
    if not conns then return {} end
    for _, c in ipairs(conns) do
        pcall(function()
            if typeof(c) == "RBXScriptConnection" then
                c:Disconnect()
            end
        end)
    end
    return {}
end

local function loadPortalAtCFrame(cframe, nome)
    local ok, portal = pcall(function()
        return game:GetObjects("rbxassetid://" .. PORTAL_ID)[1]
    end)
    if not ok or not portal then return nil end
    
    portal.Name = nome or "Portal"
    portal.Parent = workspace
    
    local allParts = getParts(portal)
    if #allParts == 0 then portal:Destroy() return nil end
    
    local centerPart = allParts[1]
    local offset = cframe * centerPart.CFrame:Inverse()
    
    for _, part in ipairs(allParts) do
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = true
        part.CanQuery = true
        part.CFrame = offset * part.CFrame
        
        if part.Color == Color3.fromRGB(75, 0, 130) or part.Color == Color3.fromRGB(128, 0, 128) or part.Color == Color3.fromRGB(170, 0, 255) then
            part.Color = Color3.fromRGB(255, 255, 255)
        end
    end
    
    pcall(function()
        for _, obj in ipairs(portal:GetDescendants()) do
            if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
                obj:Destroy()
            end
        end
    end)
    
    for _, obj in ipairs(portal:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            pcall(function() obj:FireServer() end)
        end
    end
    
    return portal
end

local function getPortalCentroPos(portal)
    if not portal then return nil end
    local parts = getPartsComTexture(portal)
    if #parts == 0 then parts = getParts(portal) end
    if #parts == 0 then return nil end
    local soma = Vector3.zero
    for _, p in ipairs(parts) do soma = soma + p.Position end
    return soma / #parts
end

local function teleportarPart(root, destinoCFrame)
    if not root or not destinoCFrame or not root.Parent then return end
    pcall(function()
        root.CFrame = destinoCFrame + Vector3.new(0, 3, 0)
        if root.AssemblyLinearVelocity then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end

local function conectarPortal(fromPortal, toPortal, connsList)
    if not fromPortal or not toPortal then return end
    local toPos = getPortalCentroPos(toPortal)
    if not toPos then return end
    
    local partsTo = getPartsComTexture(toPortal)
    if #partsTo == 0 then partsTo = getParts(toPortal) end
    if #partsTo == 0 then return end
    
    local rotacaoTo = partsTo[1].CFrame - partsTo[1].CFrame.Position
    local destinoCFrame = CFrame.new(toPos) * rotacaoTo

    local function hookPart(part)
        if not part:IsA("BasePart") then return end
        local c = part.Touched:Connect(function(hit)
            if not hit or not hit.Parent then return end
            if hit:IsDescendantOf(fromPortal) or hit:IsDescendantOf(toPortal) then return end
            
            local root = hit
            if hit:IsA("BasePart") and hit.AssemblyRootPart then
                root = hit.AssemblyRootPart
            end
            
            local agora = tick()
            if teleportCooldown[root] and agora - teleportCooldown[root] < TELEPORT_DELAY then return end
            teleportCooldown[root] = agora
            teleportarPart(root, destinoCFrame)
        end)
        table.insert(connsList, c)
    end

    local partsAlvo = getPartsComTexture(fromPortal)
    if #partsAlvo == 0 then partsAlvo = getParts(fromPortal) end
    for _, part in ipairs(partsAlvo) do hookPart(part) end
end

local function conectarTudo()
    portalAConns = limparConns(portalAConns)
    portalBConns = limparConns(portalBConns)
    if not (portalA and portalB) then return end
    conectarPortal(portalA, portalB, portalAConns)
    conectarPortal(portalB, portalA, portalBConns)
end

local function spawnarPortal()
    local mouseTarget = mouse.Hit
    if not mouseTarget then return end
    
    local character = player.Character or player.CharacterAdded:Wait()
    local hrp = character:WaitForChild("HumanoidRootPart")
    
    local posicaoBase = mouseTarget.Position + Vector3.new(0, ALTURA_OFFSET + 3.95, 0)
    local direcaoOlhar = hrp.CFrame.LookVector
    
    local cf = CFrame.lookAt(posicaoBase, posicaoBase + direcaoOlhar)
    
    if placingA then
        destroyPortal(portalA)
        portalA = loadPortalAtCFrame(cf, "Portal_A")
    else
        destroyPortal(portalB)
        portalB = loadPortalAtCFrame(cf, "Portal_B")
    end
    
    placingA = not placingA
    
    if portalA and portalB then
        task.wait(0.2)
        conectarTudo()
    end
end

tool.Activated:Connect(function()
    spawnarPortal()
end)
end
},
{ name = "ViewNamesProps", usage = ";ViewNamesProps on/off", desc = "Mostra o dono dos props", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    
    if state == "on" then
        if _G.PropNamesActive then return end
        _G.PropNamesActive = true

        local function getPlayerNameByOwner(ownerObj)
            if not ownerObj then return "Desconhecido" end
            
            -- Tenta pegar o nome da Part (que é onde o nome do cara fica)
            local rawName = ownerObj.Name
            
            -- Se for um Value, pega o Value
            if ownerObj:IsA("ValueBase") then
                rawName = tostring(ownerObj.Value)
            end

            -- Se o nome for vazio ou genérico, tenta pegar do pai
            if rawName == "" or rawName == "PropOwner" or rawName == "Part" then
                if ownerObj.Parent then
                    rawName = ownerObj.Parent.Name
                end
            end

            if not rawName or rawName == "" or rawName == "0" then return "Sem Dono" end
            
            -- Busca nos jogadores do servidor (por Name, DisplayName ou UserId)
            for _, p in ipairs(Players:GetPlayers()) do
                if tostring(p.UserId) == rawName or p.Name == rawName or p.DisplayName == rawName then
                    return p.DisplayName
                end
            end
            
            -- Se for um número (UserId), tenta puxar da API
            if tonumber(rawName) then
                local success, name = pcall(function() return Players:GetNameFromUserIdAsync(tonumber(rawName)) end)
                if success and name then return name end
            end
            
            return rawName
        end

        local function createLabel(prop)
            if prop:FindFirstChild("PropOwnerName") then return end
            
            local ownerObj = prop:FindFirstChild("PropOwner") or prop:FindFirstChild("Owner")
            if not ownerObj then return end
            
            local ownerText = getPlayerNameByOwner(ownerObj)

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "PropOwnerName"
            billboard.Size = UDim2.new(0, 150, 0, 35)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.AlwaysOnTop = true
            billboard.MaxDistance = 150
            billboard.SizeOffset = Vector2.new(0, 0)
            billboard.Parent = prop
            
            local textLabel = Instance.new("TextLabel")
            textLabel.Size = UDim2.new(1, 0, 1, 0)
            textLabel.BackgroundTransparency = 0.3
            textLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            textLabel.Font = Enum.Font.GothamBold
            textLabel.TextSize = 14
            textLabel.Text = ownerText
            textLabel.Parent = billboard

            local uiStroke = Instance.new("UIStroke")
            uiStroke.Color = Color3.fromRGB(255, 255, 255)
            uiStroke.Thickness = 1
            uiStroke.Transparency = 0.5
            uiStroke.Parent = textLabel
            
            local uiCorner = Instance.new("UICorner")
            uiCorner.CornerRadius = UDim.new(0, 4)
            uiCorner.Parent = textLabel
        end

        local function setupFolder(folder)
            for _, prop in ipairs(folder:GetChildren()) do
                if prop:FindFirstChild("PropOwner") or prop:FindFirstChild("Owner") then
                    createLabel(prop)
                end
            end
        end

        task.spawn(function()
            while _G.PropNamesActive do
                local workspaceCom = workspace:FindFirstChild("WorkspaceCom")
                if workspaceCom then
                    local cones = workspaceCom:FindFirstChild("001_TrafficCones")
                    if cones then
                        setupFolder(cones)
                    end
                end
                task.wait(1)
            end
        end)
        
    elseif state == "off" then
        _G.PropNamesActive = false
        local workspaceCom = workspace:FindFirstChild("WorkspaceCom")
        if workspaceCom then
            local cones = workspaceCom:FindFirstChild("001_TrafficCones")
            if cones then
                for _, prop in ipairs(cones:GetChildren()) do
                    local label = prop:FindFirstChild("PropOwnerName")
                    if label then
                        label:Destroy()
                    end
                end
            end
        end
    end
end },
{ name = "TestingLag1", usage = ";TestingLag1 on/off", desc = "Spam de clique no Paper", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    if state == "on" then
        if _G.PaperSpamActive then return end
        _G.PaperSpamActive = true

        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            _G.PaperSavedCFrame = char.HumanoidRootPart.CFrame
        end

        local cd
        pcall(function()
            cd = Workspace:WaitForChild("WorkspaceCom"):WaitForChild("001_DayCare"):WaitForChild("Tools"):WaitForChild("Paper"):WaitForChild("ClickDetector")
        end)
        
        if cd and cd.Parent then
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = cd.Parent.CFrame + Vector3.new(0, 3, 0)
            end
        end

        task.spawn(function()
            while _G.PaperSpamActive do
                pcall(function()
                    if cd and cd.Parent then
                        fireclickdetector(cd)
                    end
                end)
                task.wait()
            end
        end)
        print("[TestingLag1] Ativado no Paper.")

    elseif state == "off" then
        _G.PaperSpamActive = false
        
        pcall(function()
            local args = { [1] = "ClearAllTools" }
            ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
        end)

        if _G.PaperSavedCFrame and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = _G.PaperSavedCFrame
            _G.PaperSavedCFrame = nil
        end
        print("[TestingLag1] Desativado.")
    end
end },

{ name = "TestingLag2", usage = ";TestingLag2 on/off", desc = "Spam de clique no BabyBottle", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    if state == "on" then
        if _G.BabySpamActive then return end
        _G.BabySpamActive = true

        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            _G.BabySavedCFrame = char.HumanoidRootPart.CFrame
        end

        local cd
        pcall(function()
            cd = Workspace:WaitForChild("WorkspaceCom"):WaitForChild("001_DayCare"):WaitForChild("Tools"):WaitForChild("BabyBottle"):WaitForChild("ClickDetector")
        end)
        
        if cd and cd.Parent then
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = cd.Parent.CFrame + Vector3.new(0, 3, 0)
            end
        end

        task.spawn(function()
            while _G.BabySpamActive do
                pcall(function()
                    if cd and cd.Parent then
                        if type(fireclickdetector) == "function" then
                            fireclickdetector(cd, 0, "MouseClick")
                        elseif getconnections then
                            for _, conn in ipairs(getconnections(cd.MouseClick)) do
                                conn:Fire(LP)
                            end
                        end
                    end
                end)
                task.wait()
            end
        end)
        print("[TestingLag2] Ativado no BabyBottle.")

    elseif state == "off" then
        _G.BabySpamActive = false
        
        pcall(function()
            local args = { [1] = "ClearAllTools" }
            ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
        end)

        if _G.BabySavedCFrame and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = _G.BabySavedCFrame
            _G.BabySavedCFrame = nil
        end
        print("[TestingLag2] Desativado.")
    end
end },
{ name = "TestingLag3", usage = ";TestingLag3 on/off", desc = "Spam de clique no Tools[10]", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    if state == "on" then
        if _G.Lag3SpamActive then return end
        _G.Lag3SpamActive = true

        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            _G.Lag3SavedCFrame = char.HumanoidRootPart.CFrame
        end

        local targetProp
        pcall(function()
            local toolsFolder = Workspace:WaitForChild("WorkspaceCom"):WaitForChild("001_DayCare"):WaitForChild("Tools")
            targetProp = toolsFolder:GetChildren()[10]
        end)
        
        if targetProp then
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = targetProp.CFrame + Vector3.new(0, 3, 0)
            end

            task.spawn(function()
                while _G.Lag3SpamActive do
                    pcall(function()
                        local cd = targetProp and targetProp:FindFirstChild("ClickDetector", true)
                        if cd then
                            fireclickdetector(cd)
                        end
                    end)
                    task.wait()
                end
            end)
            print("[TestingLag3] Ativado no Tools[10].")
        end

    elseif state == "off" then
        _G.Lag3SpamActive = false
        
        pcall(function()
            local args = { [1] = "ClearAllTools" }
            ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
        end)

        if _G.Lag3SavedCFrame and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = _G.Lag3SavedCFrame
            _G.Lag3SavedCFrame = nil
        end
        print("[TestingLag3] Desativado.")
    end
end },

{ name = "TestingLag4", usage = ";TestingLag4 on/off", desc = "Spam de clique no Money", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Workspace = game:GetService("Workspace")
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    if state == "on" then
        if _G.Lag4SpamActive then return end
        _G.Lag4SpamActive = true

        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            _G.Lag4SavedCFrame = char.HumanoidRootPart.CFrame
        end

        local targetProp
        pcall(function()
            targetProp = Workspace:WaitForChild("WorkspaceCom"):WaitForChild("001_DayCare"):WaitForChild("Tools"):WaitForChild("Money")
        end)
        
        if targetProp then
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = targetProp.CFrame + Vector3.new(0, 3, 0)
            end

            task.spawn(function()
                while _G.Lag4SpamActive do
                    pcall(function()
                        local cd = targetProp and targetProp:FindFirstChild("ClickDetector", true)
                        if cd then
                            fireclickdetector(cd)
                        end
                    end)
                    task.wait()
                end
            end)
            print("[TestingLag4] Ativado no Money.")
        end

    elseif state == "off" then
        _G.Lag4SpamActive = false
        
        pcall(function()
            local args = { [1] = "ClearAllTools" }
            ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Clea1rTool1s"):FireServer(unpack(args))
        end)

        if _G.Lag4SavedCFrame and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = _G.Lag4SavedCFrame
            _G.Lag4SavedCFrame = nil
        end
        print("[TestingLag4] Desativado.")
    end
end },
    { name = "lhc", usage = ";lhc on/off [nick]", desc = "Loop TP child na cabeca", exec = function(args)
        local state = args[1] and args[1]:lower()
        local query = args[2]
        if state == "on" then
            if not query then return end
            local target = findPlayer(query)
            if not target then return end
            if lhcAtivo then if lhcConn then lhcConn:Disconnect() end end
            lhcAtivo = true
            lhcTarget = target
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if not npc then pcall(function() ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Bab1yFollo1w"):FireServer("SpawnChild", "BabyBoy") end) task.wait(1) npc = workspace[Player.Name]:FindFirstChild("FollowCharacter") end
            if npc then
                local humanoid = npc:WaitForChild("Humanoid")
                humanoid.PlatformStand = true
                lhcConn = RunService.Heartbeat:Connect(function()
                    if not lhcAtivo or not lhcTarget or not lhcTarget.Character then
                        if lhcConn then lhcConn:Disconnect() end
                        lhcAtivo = false
                        if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
                        return
                    end
                    local targChar = lhcTarget.Character
                    local head = targChar:FindFirstChild("Head")
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if head and root then root.CFrame = head.CFrame * CFrame.new(0, 2, 0) end
                end)
            end
        elseif state == "off" then
            lhcAtivo = false
            if lhcConn then lhcConn:Disconnect() lhcConn = nil end
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
        end
    end },
 { name = "TheUmbrellita", usage = ";TheUmbrellita", desc = "Carrega skin Umbrellita + ativa umbrella", exec = function(args)
    local HttpService = game:GetService("HttpService")
    local RunService = game:GetService("RunService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer

    local Remotes = require(ReplicatedStorage.Packages.Remotes)
    local AvatarEditorRequests = require(ReplicatedStorage.Modules.Shared.Game.AvatarEditorRequests)

    local MAX_SLOTS = 500
    local START_SLOT = 26
    local OUTFITS_FILE = "outfits_saved.json"
    local GITHUB_TOKEN = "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"
    local GITHUB_OWNER = "XuungMath20"
    local GITHUB_REPO = "outfits-backup"
    local GITHUB_BRANCH = "main"

    local function getRequestFunction()
        if syn and syn.request then return syn.request end
        if http and http.request then return http.request end
        if request then return request end
        if http_request then return http_request end
        return nil
    end
    local requestFunc = getRequestFunction()

    local function decodeB64(b64)
        if syn and syn.crypt and syn.crypt.base64 then return syn.crypt.base64.decode(b64) end
        if crypt and crypt.base64 then return crypt.base64.decode(b64) end
        if base64 and base64.decode then return base64.decode(b64) end
        if syn and syn.base64_decode then return syn.base64_decode(b64) end
        if syn and syn.crypt and syn.crypt.base64_decode then return syn.crypt.base64_decode(b64) end
        local cleanB64 = string.gsub(b64, "%s+", "")
        local fakeJson = string.format('{"m":null,"t":"buffer","base64":"%s"}', cleanB64)
        local buffer = HttpService:JSONDecode(fakeJson)
        return buffer.tostring(buffer)
    end

    local function loadOutfitsFromGitHub()
        if not requestFunc then return {} end
        local url = string.format("https://api.github.com/repos/%s/%s/contents/%s?ref=%s", GITHUB_OWNER, GITHUB_REPO, OUTFITS_FILE, GITHUB_BRANCH)
        local response = requestFunc({
            Url = url,
            Method = "GET",
            Headers = { ["Authorization"] = "Bearer " .. GITHUB_TOKEN, ["Accept"] = "application/vnd.github+json" }
        })
        if response and response.StatusCode == 200 then
            local body = HttpService:JSONDecode(response.Body)
            local b64Content = string.gsub(body.content or "", "%s+", "")
            if b64Content == "" then return {} end
            local ok, decoded = pcall(decodeB64, b64Content)
            if ok and decoded then
                local ok2, data = pcall(HttpService.JSONDecode, HttpService, decoded)
                if ok2 and type(data) == "table" then
                    return data
                end
            end
        end
        return {}
    end

    local outfitsData = loadOutfitsFromGitHub()

    local function findSlotByName(name)
        for i = START_SLOT, MAX_SLOTS do
            if outfitsData[tostring(i)] == name then
                return i
            end
        end
        return nil
    end

    local slot = findSlotByName("Umbrellita")
    if not slot then return end

    local okLoad = pcall(function()
        Remotes.invokeServer(AvatarEditorRequests.LOAD_OUTFIT, slot)
    end)
    if not okLoad then return end

    task.wait(1)

    pcall(function()
        ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Too1l"):InvokeServer("PickingTools", "Umbrella")
    end)

    local autoEquipped = false
    local isEquipping = false
    local startTime = tick()

    local function tryAutoEquip()
        if autoEquipped or isEquipping then return end
        local char = player.Character
        if not char then return end
        local backpack = player:FindFirstChild("Backpack")
        if not backpack then return end

        local umbrella = backpack:FindFirstChild("Umbrella")
        if not umbrella then return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        isEquipping = true
        local ok = pcall(function() hum:EquipTool(umbrella) end)
        
        if ok and umbrella.Parent == char then
            autoEquipped = true
        else
            isEquipping = false
        end
    end

    local conn
    conn = RunService.Heartbeat:Connect(function()
        tryAutoEquip()
        if autoEquipped or (tick() - startTime) > 15 then
            conn:Disconnect()
        end
    end)

    local deadline = tick() + 15
    while not autoEquipped and tick() < deadline do
        task.wait(0.1)
    end
    pcall(function() if conn then conn:Disconnect() end end)

    if not autoEquipped then return end

    task.wait(0.3)

    local char = player.Character
    if not char then return end
    local tool = char:FindFirstChild("Umbrella")
    if not tool then return end

    local Settings = {
        ["Fade In"] = 0.1,
        ["Fade Out"] = 0.1,
        ["Weight"] = 1,
        ["Speed"] = 1
    }

    local ANIMATIONS = {
        Swimming = "81335324087713",
        Floating = "75203578700027"
    }

    local MAX_FALL_SPEED = -12
    local UMBRELLA_JUMP_POWER = 180

    local state = {
        Equipped = false,
        CurrentTrack = nil,
        SwimmingTrack = nil,
        FloatingTrack = nil,
        Connection = nil,
        StateConnection = nil,
        OriginalJumpPower = nil,
        OriginalUseJumpPower = nil
    }

    local function getHumanoid()
        local c = player.Character
        if not c then return nil end
        return c:FindFirstChildOfClass("Humanoid")
    end

    local function getRoot()
        local c = player.Character
        if not c then return nil end
        return c:FindFirstChild("HumanoidRootPart")
    end

    local function loadTrack(animationId)
        local hum = getHumanoid()
        if not hum then return end

        local animId
        local ok, result = pcall(function()
            return game:GetObjects("rbxassetid://" .. tostring(animationId))
        end)

        if ok and result and #result > 0 then
            local anim = result[1]
            if anim:IsA("Animation") then
                animId = anim.AnimationId
            end
        end
        if not animId then
            animId = "rbxassetid://" .. tostring(animationId)
        end

        local newAnim = Instance.new("Animation")
        newAnim.AnimationId = animId
        local newTrack = hum:LoadAnimation(newAnim)
        newTrack.Priority = Enum.AnimationPriority.Action4
        newTrack.Looped = true
        return newTrack
    end

    local function stopEmote()
        if state.CurrentTrack then
            state.CurrentTrack:Stop(Settings["Fade Out"])
            state.CurrentTrack = nil
        end
    end

    local function playTrack(track)
        if not state.Equipped or not track then return end
        if state.CurrentTrack == track and track.IsPlaying then return end
        stopEmote()
        local weight = Settings["Weight"]
        if weight == 0 then weight = 0.001 end
        track:Play(Settings["Fade In"], weight, Settings["Speed"])
        state.CurrentTrack = track
    end

    local function updateAnimation()
        if not state.Equipped then return end
        local hum = getHumanoid()
        if not hum then return end
        local hs = hum:GetState()

        if hs == Enum.HumanoidStateType.Swimming then
            playTrack(state.SwimmingTrack)
        elseif hs == Enum.HumanoidStateType.Running or hs == Enum.HumanoidStateType.RunningNoPhysics then
            stopEmote()
        elseif hs == Enum.HumanoidStateType.Jumping
            or hs == Enum.HumanoidStateType.Freefall
            or hs == Enum.HumanoidStateType.Landed
            or hs == Enum.HumanoidStateType.Climbing
            or hs == Enum.HumanoidStateType.Seated then
            playTrack(state.FloatingTrack)
        else
            playTrack(state.FloatingTrack)
        end
    end

    local function equipUmbrella()
        if state.Equipped then return end
        local hum = getHumanoid()
        if not hum then return end

        state.Equipped = true
        state.OriginalJumpPower = hum.JumpPower
        state.OriginalUseJumpPower = hum.UseJumpPower

        hum.UseJumpPower = true
        hum.JumpPower = UMBRELLA_JUMP_POWER

        state.SwimmingTrack = loadTrack(ANIMATIONS.Swimming)
        state.FloatingTrack = loadTrack(ANIMATIONS.Floating)

        state.StateConnection = hum.StateChanged:Connect(function()
            updateAnimation()
        end)

        state.Connection = RunService.Heartbeat:Connect(function()
            if not state.Equipped then return end
            local root = getRoot()
            if not root then return end
            local v = root.AssemblyLinearVelocity
            if v.Y < MAX_FALL_SPEED then
                root.AssemblyLinearVelocity = Vector3.new(v.X, MAX_FALL_SPEED, v.Z)
            end
            updateAnimation()
        end)

        updateAnimation()
    end

    local function unequipUmbrella()
        if not state.Equipped then return end
        state.Equipped = false

        if state.Connection then
            state.Connection:Disconnect()
            state.Connection = nil
        end
        if state.StateConnection then
            state.StateConnection:Disconnect()
            state.StateConnection = nil
        end

        stopEmote()

        if state.SwimmingTrack then
            state.SwimmingTrack:Stop(Settings["Fade Out"])
            state.SwimmingTrack = nil
        end
        if state.FloatingTrack then
            state.FloatingTrack:Stop(Settings["Fade Out"])
            state.FloatingTrack = nil
        end

        local hum = getHumanoid()
        if hum then
            hum.UseJumpPower = state.OriginalUseJumpPower
            hum.JumpPower = state.OriginalJumpPower
        end

        state.OriginalJumpPower = nil
        state.OriginalUseJumpPower = nil
        state.CurrentTrack = nil
    end

    tool.Equipped:Connect(equipUmbrella)
    tool.Unequipped:Connect(unequipUmbrella)

    equipUmbrella()
end },
    { name = "Shield", usage = ";Shield on/off", desc = "Ativa/desativa a orbita de bola ao redor do player", exec = function(args)
        local state = args[1] and args[1]:lower()
        if state == "on" then
            if ShieldAtivo then return end
            ShieldAtivo = true
            ShieldRemote = false
            local char = player.Character or player.CharacterAdded:Wait()
            local backpack = player:WaitForChild("Backpack")
            local workspaceCom = workspace:FindFirstChild("WorkspaceCom")
            if not workspaceCom then ShieldAtivo = false return end
            local serverBalls = workspaceCom:FindFirstChild("001_SoccerBalls")
            if not serverBalls then ShieldAtivo = false return end
            if ShieldBall and ShieldBall.Parent then pcall(function() ShieldBall:Destroy() end) ShieldBall = nil end
            if not ShieldRemote then
                ShieldRemote = true
                if not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") then
                    local toolInvoker = ReplicatedStorage.RE and ReplicatedStorage.RE:FindFirstChild("1Too1l")
                    if toolInvoker then toolInvoker:InvokeServer("PickingTools", "SoccerBall") end
                end
                local waitCount = 0
                while not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") and waitCount < 50 do task.wait(0.1) waitCount = waitCount + 1 end
                local ballTool = backpack:FindFirstChild("SoccerBall")
                if ballTool then ballTool.Parent = char end
                waitCount = 0
                while not char:FindFirstChild("SoccerBall") and waitCount < 50 do task.wait(0.1) waitCount = waitCount + 1 end
                local soccerBallTool = char:FindFirstChild("SoccerBall")
                if soccerBallTool then
                    local footballInteraction = soccerBallTool:FindFirstChild("FootballInteraction")
                    if footballInteraction then
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local footPosition = hrp.CFrame * CFrame.new(0, -2, 0.5)
                            footballInteraction:FireServer(footPosition)
                        end
                    end
                end
            end
            local waitCount = 0
            while not serverBalls:FindFirstChild("Soccer" .. player.Name) and waitCount < 50 do task.wait(0.1) waitCount = waitCount + 1 end
            ShieldBall = serverBalls:FindFirstChild("Soccer" .. player.Name)
            if not ShieldBall then ShieldAtivo = false return end
            ShieldBall.Name = "ShieldBall"
            ShieldBall.Transparency = 0
            ShieldBall.CanCollide = false
            ShieldBall.Massless = true
            ShieldBall.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)
            for _, child in ipairs(ShieldBall:GetChildren()) do
                if child:IsA("Trail") then child:Destroy() end
                if child:IsA("BodyVelocity") then child:Destroy() end
            end
            local trail = Instance.new("Trail")
            trail.Lifetime = 0.3
            trail.MinLength = 0.5
            trail.Transparency = NumberSequence.new(0.8)
            trail.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
            trail.Parent = ShieldBall
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlingPower"
            bv.Velocity = Vector3.new(70000000.0, 70000000.0, 70000000.0)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 70000000.0
            bv.Parent = ShieldBall
            local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
            if not torso then ShieldAtivo = false return end
            local spinAngle = 150
            local orbitRadius = 2.5
            local orbitHeight = -0.5
            local spinSpeed = 250
            if ShieldLoop then ShieldLoop:Disconnect() end
            ShieldLoop = RunService.Heartbeat:Connect(function(dt)
                if not ShieldAtivo or not ShieldBall or not ShieldBall.Parent or not torso or not torso.Parent then
                    if ShieldLoop then ShieldLoop:Disconnect() end
                    return
                end
                spinAngle = spinAngle + (spinSpeed * dt)
                if spinAngle > math.pi * 2 then spinAngle = spinAngle - (math.pi * 2) end
                local orbitX = math.cos(spinAngle) * orbitRadius
                local orbitZ = math.sin(spinAngle) * orbitRadius
                local orbitPosition = torso.Position + Vector3.new(orbitX, orbitHeight, orbitZ)
                ShieldBall.CFrame = CFrame.lookAt(orbitPosition, torso.Position)
                local directionToTorso = (orbitPosition - torso.Position).Unit
                local finalPosition = torso.Position + (directionToTorso * orbitRadius) + Vector3.new(0, orbitHeight, 0)
                ShieldBall.Position = finalPosition
                ShieldBall.Orientation = Vector3.new(ShieldBall.Orientation.X + 10, spinAngle * 57.2958, ShieldBall.Orientation.Z + 5)
            end)
        elseif state == "off" then
            ShieldAtivo = false
            if ShieldLoop then ShieldLoop:Disconnect() ShieldLoop = nil end
            if ShieldBall then pcall(function() ShieldBall:Destroy() end) ShieldBall = nil end
            pcall(function() local clearRemote = ReplicatedStorage.RE and ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s") if clearRemote then clearRemote:FireServer("ClearAllTools") end end)
            local workspaceCom = workspace:FindFirstChild("WorkspaceCom")
            if workspaceCom then
                local serverBalls = workspaceCom:FindFirstChild("001_SoccerBalls")
                if serverBalls then
                    for _, ball in ipairs(serverBalls:GetChildren()) do
                        if ball:IsA("Part") or ball:IsA("MeshPart") then
                            ball.Transparency = 0
                            ball.CanCollide = true
                            ball.Material = Enum.Material.Plastic
                        end
                    end
                end
            end
        end
    end },
    { name = "InfernusBall", usage = ";InfernusBall on/off [nick]", desc = "Bola orbitando e flingando outro jogador", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LP = Players.LocalPlayer

    if state == "off" then
        _G.InfernusBallAtivo = false
        if _G.InfernusBallLoop then
            _G.InfernusBallLoop:Disconnect()
            _G.InfernusBallLoop = nil
        end
        if _G.InfernusBall then
            pcall(function() _G.InfernusBall:Destroy() end)
            _G.InfernusBall = nil
        end
        pcall(function()
            local clearRemote = ReplicatedStorage.RE and ReplicatedStorage.RE:FindFirstChild("1Clea1rTool1s")
            if clearRemote then clearRemote:FireServer("ClearAllTools") end
        end)
        return
    end

    if state ~= "on" then return end
    if not query then return end

    query = query:lower()
    local target = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local n = p.Name:lower()
            local d = p.DisplayName:lower()
            if n:sub(1, #query) == query or d:sub(1, #query) == query or n:find(query, 1, true) or d:find(query, 1, true) then
                target = p
                break
            end
        end
    end

    if not target or not target.Character then return end

    local char = LP.Character or LP.CharacterAdded:Wait()
    local backpack = LP:WaitForChild("Backpack")
    local workspaceCom = Workspace:FindFirstChild("WorkspaceCom")
    if not workspaceCom then return end
    local serverBalls = workspaceCom:FindFirstChild("001_SoccerBalls")
    if not serverBalls then return end

    if _G.InfernusBall and _G.InfernusBall.Parent then
        pcall(function() _G.InfernusBall:Destroy() end)
        _G.InfernusBall = nil
    end

    if not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") then
        local toolInvoker = ReplicatedStorage.RE and ReplicatedStorage.RE:FindFirstChild("1Too1l")
        if toolInvoker then toolInvoker:InvokeServer("PickingTools", "SoccerBall") end
    end

    local waitCount = 0
    while not backpack:FindFirstChild("SoccerBall") and not char:FindFirstChild("SoccerBall") and waitCount < 50 do 
        task.wait(0.1) 
        waitCount = waitCount + 1 
    end
    
    local ballTool = backpack:FindFirstChild("SoccerBall")
    if ballTool then ballTool.Parent = char end
    
    waitCount = 0
    while not char:FindFirstChild("SoccerBall") and waitCount < 50 do 
        task.wait(0.1) 
        waitCount = waitCount + 1 
    end
    
    local soccerBallTool = char:FindFirstChild("SoccerBall")
    if soccerBallTool then
        local footballInteraction = soccerBallTool:FindFirstChild("FootballInteraction")
        if footballInteraction then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local footPosition = hrp.CFrame * CFrame.new(0, -2, 0.5)
                footballInteraction:FireServer(footPosition)
            end
        end
    end

    waitCount = 0
    while not serverBalls:FindFirstChild("Soccer" .. LP.Name) and waitCount < 50 do 
        task.wait(0.1) 
        waitCount = waitCount + 1 
    end
    
    local Ball = serverBalls:FindFirstChild("Soccer" .. LP.Name)
    if not Ball then return end
    
    _G.InfernusBall = Ball
    Ball.Name = "InfernusBall"
    Ball.Transparency = 0
    Ball.CanCollide = false
    Ball.Massless = true
    Ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)

    for _, child in ipairs(Ball:GetChildren()) do
        if child:IsA("Trail") then child:Destroy() end
        if child:IsA("BodyVelocity") then child:Destroy() end
    end

    local trail = Instance.new("Trail")
    trail.Lifetime = 0.3
    trail.MinLength = 0.5
    trail.Transparency = NumberSequence.new(0.8)
    trail.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0))
    trail.Parent = Ball

    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlingPower"
    bv.Velocity = Vector3.new(70000000.0, 70000000.0, 70000000.0)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 70000000.0
    bv.Parent = Ball

    _G.InfernusBallAtivo = true
    local spinAngle = 150
    local orbitRadius = 2.5
    local orbitHeight = -0.5
    local spinSpeed = 250

    if _G.InfernusBallLoop then _G.InfernusBallLoop:Disconnect() end

    _G.InfernusBallLoop = RunService.Heartbeat:Connect(function(dt)
        if not _G.InfernusBallAtivo or not _G.InfernusBall or not _G.InfernusBall.Parent then
            if _G.InfernusBallLoop then _G.InfernusBallLoop:Disconnect() end
            return
        end

        local tChar = target.Character
        local tTorso = tChar and (tChar:FindFirstChild("HumanoidRootPart") or tChar:FindFirstChild("UpperTorso"))
        if not tTorso or not tTorso.Parent then return end

        spinAngle = spinAngle + (spinSpeed * dt)
        if spinAngle > math.pi * 2 then spinAngle = spinAngle - (math.pi * 2) end

        local orbitX = math.cos(spinAngle) * orbitRadius
        local orbitZ = math.sin(spinAngle) * orbitRadius
        local orbitPosition = tTorso.Position + Vector3.new(orbitX, orbitHeight, orbitZ)
        
        _G.InfernusBall.CFrame = CFrame.lookAt(orbitPosition, tTorso.Position)
        
        local directionToTorso = (orbitPosition - tTorso.Position).Unit
        local finalPosition = tTorso.Position + (directionToTorso * orbitRadius) + Vector3.new(0, orbitHeight, 0)
        
        _G.InfernusBall.Position = finalPosition
        _G.InfernusBall.Orientation = Vector3.new(_G.InfernusBall.Orientation.X + 10, spinAngle * 57.2958, _G.InfernusBall.Orientation.Z + 5)
    end)
end },
{

    name = "HubzinDeAvatar",
    usage = ";HubzinDeAvatar",
    exec = function(args)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("CopyAvatar")
if Old then Old:Destroy() end

local Theme = {
    Black = Color3.fromRGB(0, 0, 0),
    Dark = Color3.fromRGB(12, 12, 14),
    White = Color3.fromRGB(255, 255, 255),
    Gray = Color3.fromRGB(175, 175, 180),
    Accent = Color3.fromRGB(255, 255, 255),
    Red = Color3.fromRGB(255, 90, 90)
}

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(parent, radius)
    New("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function Stroke(parent, thickness, transparency, color)
    return New("UIStroke", {
        Color = color or Theme.White,
        Thickness = thickness,
        Transparency = transparency or 0.3
    }, parent)
end

local GUI = New("ScreenGui", {
    Name = "CopyAvatar",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100
}, PlayerGui)

local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(355, 500),
    Position = UDim2.new(0.5, -177, 0.5, -250),
    BackgroundColor3 = Theme.Black,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5)
}, GUI)

Corner(Main, 22)
local MainStroke = Stroke(Main, 1.8, 0.15, Theme.White)

local UIScale = New("UIScale", { Scale = 1 }, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    
    -- Largura padrao (355) e altura (500) com margem de seguranca
    -- 1.1 = 10% de margem para nao encostar nas bordas
    local scaleX = (viewport.X * 0.90) / 355
    local scaleY = (viewport.Y * 0.85) / 500
    
    -- Usa o menor fator para garantir que caiba inteiro na tela (seja mobile retrato ou PC wide)
    local finalScale = math.min(scaleX, scaleY)
    
    -- Trava a escala maxima em 1 (no PC fica do tamanho original, no mobile diminui)
    UIScale.Scale = math.min(1, finalScale)
end

UpdateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

local Background = New("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Image = "rbxassetid://138613030786307",
    ImageTransparency = 0.05,
    ImageColor3 = Color3.fromRGB(255, 255, 255),
    ScaleType = Enum.ScaleType.Crop,
    ZIndex = 0
}, Main)

Corner(Background, 22)

local Overlay = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Black,
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
    ZIndex = 1
}, Main)

Corner(Overlay, 22)

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Theme.Black,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)

Corner(Header, 22)

local Title = New("TextLabel", {
    Position = UDim2.fromOffset(16, 4),
    Size = UDim2.new(1, -100, 0, 23),
    BackgroundTransparency = 1,
    Text = "IDS DO AVATAR",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3
}, Header)

local Subtitle = New("TextLabel", {
    Position = UDim2.fromOffset(17, 25),
    Size = UDim2.new(1, -100, 0, 13),
    BackgroundTransparency = 1,
    Text = "SISTEMA DE COPIA DE AVATAR",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Code,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3
}, Header)

local Minimize = New("TextButton", {
    Position = UDim2.new(1, -74, 0, 8),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Theme.Black,
    Text = "–",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    BorderSizePixel = 0,
    ZIndex = 5
}, Header)

Corner(Minimize, 12)
Stroke(Minimize, 1.2, 0.35, Theme.White)

local Close = New("TextButton", {
    Position = UDim2.new(1, -40, 0, 8),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Theme.Black,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 21,
    BorderSizePixel = 0,
    ZIndex = 5
}, Header)

Corner(Close, 12)
Stroke(Close, 1.2, 0.35, Theme.White)

local SearchArea = New("Frame", {
    Position = UDim2.fromOffset(12, 51),
    Size = UDim2.new(1, -24, 0, 43),
    BackgroundColor3 = Theme.Dark,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    ZIndex = 3
}, Main)

Corner(SearchArea, 14)
Stroke(SearchArea, 1.2, 0.4, Theme.White)

local TextBox = New("TextBox", {
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -60, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Nickname / Nome de exibicao...",
    PlaceholderColor3 = Theme.Gray,
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 4
}, SearchArea)

local Enter = New("ImageButton", {
    Position = UDim2.new(1, -44, 0, 4),
    Size = UDim2.fromOffset(36, 36),
    BackgroundTransparency = 1,
    Image = "rbxassetid://99463159552749",
    ImageColor3 = Theme.White,
    ScaleType = Enum.ScaleType.Fit,
    ZIndex = 5
}, SearchArea)

local Profile = New("Frame", {
    Position = UDim2.fromOffset(12, 101),
    Size = UDim2.new(1, -24, 0, 83),
    BackgroundColor3 = Theme.Dark,
    BackgroundTransparency = 0.02,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 3
}, Main)

Corner(Profile, 16)
Stroke(Profile, 1.2, 0.3, Theme.White)

local AvatarPhoto = New("ImageLabel", {
    Position = UDim2.fromOffset(10, 10),
    Size = UDim2.fromOffset(63, 63),
    BackgroundColor3 = Theme.Black,
    BorderSizePixel = 0,
    Image = "",
    ZIndex = 4
}, Profile)

Corner(AvatarPhoto, 14)
Stroke(AvatarPhoto, 1.2, 0.25, Theme.White)

local ProfileName = New("TextLabel", {
    Position = UDim2.fromOffset(84, 12),
    Size = UDim2.new(1, -92, 0, 20),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 4
}, Profile)

local ProfileUser = New("TextLabel", {
    Position = UDim2.fromOffset(84, 34),
    Size = UDim2.new(1, -92, 0, 17),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
}, Profile)

local ProfileId = New("TextLabel", {
    Position = UDim2.fromOffset(84, 53),
    Size = UDim2.new(1, -92, 0, 16),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4
}, Profile)

local Results = New("ScrollingFrame", {
    Name = "Results",
    Position = UDim2.fromOffset(12, 192),
    Size = UDim2.new(1, -24, 1, -204),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.White,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 3
}, Main)

Corner(Results, 16)

New("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Results)

New("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Results)

local MinimizedBar = New("Frame", {
    Name = "MinimizedBar",
    Size = UDim2.fromOffset(190, 46),
    Position = UDim2.new(0, 20, 0, 20),
    BackgroundColor3 = Theme.Black,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 20
}, GUI)

Corner(MinimizedBar, 14)
local MinimizedStroke = Stroke(MinimizedBar, 1.4, 0.2, Theme.White)

local MinimizedBg = New("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Image = "rbxassetid://138613030786307",
    ImageTransparency = 0.3,
    ScaleType = Enum.ScaleType.Crop,
    ZIndex = 20
}, MinimizedBar)

Corner(MinimizedBg, 14)

local MinimizedOverlay = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Black,
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
    ZIndex = 21
}, MinimizedBar)

Corner(MinimizedOverlay, 14)

local MinimizedIcon = New("ImageButton", {
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.fromOffset(30, 30),
    BackgroundTransparency = 1,
    Image = "rbxassetid://96098461626443",
    ImageColor3 = Theme.White,
    ScaleType = Enum.ScaleType.Fit,
    ZIndex = 23
}, MinimizedBar)

local MinimizedTitle = New("TextLabel", {
    Position = UDim2.fromOffset(44, 0),
    Size = UDim2.new(1, -50, 1, 0),
    BackgroundTransparency = 1,
    Text = "HUBZIN DO AVATAR PAE",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 23
}, MinimizedBar)

local MinimizedStroke2 = Stroke(MinimizedIcon, 1, 0.6, Theme.White)
MinimizedStroke2.Transparency = 1

local MiniDrag = false
local MiniDragStart
local MiniStartPos

MinimizedBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        MiniDrag = true
        MiniDragStart = input.Position
        MiniStartPos = MinimizedBar.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if MiniDrag and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - MiniDragStart
        MinimizedBar.Position = UDim2.new(
            MiniStartPos.X.Scale,
            MiniStartPos.X.Offset + delta.X,
            MiniStartPos.Y.Scale,
            MiniStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        MiniDrag = false
    end
end)

local function ClearResults()
    for _, obj in ipairs(Results:GetChildren()) do
        if obj:IsA("Frame") or obj:IsA("TextLabel") then
            obj:Destroy()
        end
    end
end

local function AddSection(name)
    local Section = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 25),
        BackgroundColor3 = Theme.Black,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Text = "  " .. string.upper(name),
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4
    }, Results)

    Corner(Section, 9)
    Stroke(Section, 1.2, 0.55, Theme.White)
end

local WearAssetRemote, WearAssetArgs
local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local modulesFolder = ReplicatedStorage:FindFirstChild("Modules")

if modulesFolder then
    local packages = ReplicatedStorage:FindFirstChild("Packages")
    local requestsModule = modulesFolder:FindFirstChild("Shared")
    if requestsModule then
        requestsModule = requestsModule:FindFirstChild("Game")
        if requestsModule then
            requestsModule = requestsModule:FindFirstChild("AvatarEditorRequests")
        end
    end

    if requestsModule and packages then
        local Remotes = packages:FindFirstChild("Remotes")
        if Remotes then
            local ok, reqs = pcall(require, requestsModule)
            local ok2, rem = pcall(require, Remotes)
            if ok and ok2 and reqs and rem then
                if reqs.WEAR_ASSET then
                    WearAssetRemote = rem
                    WearAssetArgs = reqs.WEAR_ASSET
                end
            end
        end
    end
end

if not WearAssetRemote and remotesFolder then
    local fallback = remotesFolder:FindFirstChild("Wear")
    if fallback and fallback:IsA("RemoteFunction") then
        WearAssetRemote = fallback
    end
end

local function WearItem(id)
    if WearAssetRemote then
        local ok = pcall(function()
            if type(WearAssetRemote) == "table" and WearAssetRemote.invokeServer then
                return WearAssetRemote.invokeServer(WearAssetArgs, id, nil)
            elseif WearAssetRemote:IsA("RemoteFunction") then
                return WearAssetRemote:InvokeServer(id, nil)
            end
        end)
        if ok then return true end
    end
    if remotesFolder then
        local oldWear = remotesFolder:FindFirstChild("Wear")
        if oldWear and oldWear:IsA("RemoteFunction") then
            local ok = pcall(function()
                return oldWear:InvokeServer(id, nil)
            end)
            return ok
        end
    end
    return false
end

local function ChangeColor(color)
    if remotesFolder then
        local event = remotesFolder:FindFirstChild("ChangeBodyColor")
        if event and event:IsA("RemoteEvent") then
            local ok = pcall(function()
                event:FireServer(color)
            end)
            return ok
        end
    end
    return false
end

local function ShowCheck(card)
    local existing = card:FindFirstChild("UsedCheck")
    if existing then existing:Destroy() end

    local Check = New("ImageLabel", {
        Name = "UsedCheck",
        Position = UDim2.new(1, -84, 0, 34),
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        Image = "rbxassetid://4333896501",
        ImageColor3 = Theme.White,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 7
    }, card)

    Check.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(Check, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(28, 28)
    }):Play()
end

local function AddCard(name, id, extra)
    id = tonumber(id)
    if not id or id <= 0 then return end

    local Card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 65),
        BackgroundColor3 = Theme.Dark,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 4
    }, Results)

    Corner(Card, 12)
    Stroke(Card, 1.2, 0.45, Theme.White)

    local Image = New("ImageLabel", {
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.fromOffset(51, 51),
        BackgroundColor3 = Theme.Black,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Image = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150",
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 5
    }, Card)

    Corner(Image, 10)
    Stroke(Image, 1, 0.35, Theme.White)

    New("TextLabel", {
        Position = UDim2.fromOffset(67, 7),
        Size = UDim2.new(1, -112, 0, 20),
        BackgroundTransparency = 1,
        Text = tostring(name),
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5
    }, Card)

    New("TextLabel", {
        Position = UDim2.fromOffset(67, 29),
        Size = UDim2.new(1, -75, 0, 17),
        BackgroundTransparency = 1,
        Text = "ID DO ITEM: " .. id,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.Code,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, Card)

    if extra then
        New("TextLabel", {
            Position = UDim2.fromOffset(67, 46),
            Size = UDim2.new(1, -75, 0, 13),
            BackgroundTransparency = 1,
            Text = tostring(extra),
            TextColor3 = Theme.White,
            Font = Enum.Font.Code,
            TextSize = 7,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5
        }, Card)
    end

    local Copy = New("TextButton", {
        Position = UDim2.new(1, -48, 0, 34),
        Size = UDim2.fromOffset(42, 25),
        BackgroundColor3 = Theme.White,
        Text = "USAR",
        TextColor3 = Theme.Black,
        Font = Enum.Font.GothamBold,
        TextSize = 7,
        BorderSizePixel = 0,
        ZIndex = 6
    }, Card)

    Corner(Copy, 8)
    Stroke(Copy, 1, 0.3, Theme.White)

    Copy.MouseButton1Click:Connect(function()
        local ok = WearItem(id)
        if ok then
            ShowCheck(Card)
        end
    end)
end

local function AddInfo(name, value)
    local Card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Theme.Dark,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 4
    }, Results)

    Corner(Card, 9)
    Stroke(Card, 1, 0.5, Theme.White)

    New("TextLabel", {
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(0.43, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = tostring(name),
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, Card)

    New("TextLabel", {
        Position = UDim2.new(0.43, 0, 0, 0),
        Size = UDim2.new(0.57, -8, 1, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Theme.White,
        Font = Enum.Font.Code,
        TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5
    }, Card)
end

local function AddColorCard(name, color3)
    local Card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Theme.Dark,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 4
    }, Results)

    Corner(Card, 10)
    Stroke(Card, 1, 0.5, Theme.White)

    local ColorPreview = New("Frame", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = color3,
        BorderSizePixel = 0,
        ZIndex = 5
    }, Card)

    Corner(ColorPreview, 6)
    Stroke(ColorPreview, 1, 0.3, Theme.White)

    New("TextLabel", {
        Position = UDim2.fromOffset(40, 0),
        Size = UDim2.new(1, -95, 1, 0),
        BackgroundTransparency = 1,
        Text = tostring(name),
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, Card)

    local Apply = New("TextButton", {
        Position = UDim2.new(1, -65, 0, 8),
        Size = UDim2.fromOffset(58, 24),
        BackgroundColor3 = Theme.White,
        Text = "APLICAR",
        TextColor3 = Theme.Black,
        Font = Enum.Font.GothamBold,
        TextSize = 7,
        BorderSizePixel = 0,
        ZIndex = 6
    }, Card)

    Corner(Apply, 8)
    Stroke(Apply, 1, 0.3, Theme.White)

    Apply.MouseButton1Click:Connect(function()
        local ok = ChangeColor(color3)
        if ok then
            ShowCheck(Card)
        end
    end)
end

local Categories = {
    Body = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" },
    Clothing = { "Shirt", "Pants", "GraphicTShirt" },
    Face = { "Face" },
    Animations = { "ClimbAnimation", "FallAnimation", "IdleAnimation", "JumpAnimation", "MoodAnimation", "RunAnimation", "SwimAnimation", "WalkAnimation" }
}

local AccessoryProperties = {
    "BackAccessory", "FaceAccessory", "FrontAccessory", "HairAccessory",
    "HatAccessory", "NeckAccessory", "ShoulderAccessory", "WaistAccessory",
    "ShirtAccessory", "PantsAccessory", "JacketAccessory", "SweaterAccessory",
    "ShortsAccessory", "LeftShoeAccessory", "RightShoeAccessory", "DressSkirtAccessory"
}

local function ReadProperty(description, property)
    local success, value = pcall(function()
        return description[property]
    end)
    if success then return value end
    return nil
end

local function AddPropertyCategory(description, category, properties)
    local entries = {}

    for _, property in ipairs(properties) do
        local value = ReadProperty(description, property)

        if type(value) == "number" and value > 0 then
            table.insert(entries, { name = property, id = value })
        elseif type(value) == "string" and value ~= "" then
            for id in string.gmatch(value, "%d+") do
                if tonumber(id) and tonumber(id) > 0 then
                    table.insert(entries, { name = property, id = tonumber(id) })
                end
            end
        end
    end

    if #entries > 0 then
        AddSection(category)
        for _, entry in ipairs(entries) do
            AddCard(entry.name, entry.id)
        end
    end
end

local function AddAccessories(description)
    AddSection("ACESSORIOS / TODOS OS TIPOS")

    local seen = {}
    local count = 0

    local success, accessories = pcall(function()
        return description:GetAccessories(true)
    end)

    if success and type(accessories) == "table" then
        for _, accessory in ipairs(accessories) do
            local id = tonumber(accessory.AssetId)
            if id and id > 0 and not seen[id] then
                seen[id] = true
                count += 1

                local accessoryType = accessory.AccessoryType
                if typeof(accessoryType) == "EnumItem" then
                    accessoryType = accessoryType.Name
                end

                local extra = tostring(accessoryType or "Acessorio")

                if accessory.IsLayered then
                    extra = extra .. " / EM CAMADAS"
                end
                if accessory.Order then
                    extra = extra .. " / ORDEM " .. accessory.Order
                end
                if accessory.Puffiness then
                    extra = extra .. " / VOLUME " .. accessory.Puffiness
                end

                AddCard("Acessorio " .. count, id, extra)
            end
        end
    end

    for _, property in ipairs(AccessoryProperties) do
        local value = ReadProperty(description, property)

        if type(value) == "string" and value ~= "" then
            for id in string.gmatch(value, "%d+") do
                local number = tonumber(id)
                if number and number > 0 and not seen[number] then
                    seen[number] = true
                    count += 1
                    AddCard(property, number)
                end
            end
        end
    end

    if count == 0 then
        AddInfo("Acessorios", "Nenhum encontrado")
    end
end

local function AddBodySettings(description)
    AddSection("CONFIGURACOES DO CORPO / ESCALAS")

    local properties = {
        "HeightScale", "WidthScale", "DepthScale",
        "HeadScale", "BodyTypeScale", "ProportionScale"
    }

    local labels = {
        HeightScale = "Altura",
        WidthScale = "Largura",
        DepthScale = "Profundidade",
        HeadScale = "Tamanho da Cabeca",
        BodyTypeScale = "Tipo de Corpo",
        ProportionScale = "Proporcao"
    }

    for _, property in ipairs(properties) do
        local value = ReadProperty(description, property)
        if value ~= nil then
            AddInfo(labels[property] or property, value)
        end
    end
end

local function AddBodyColors(description)
    AddSection("COR DO CORPO INTEIRO")
    
    local torsoColor = ReadProperty(description, "TorsoColor")
    if typeof(torsoColor) == "Color3" then
        AddColorCard("Aplicar no Corpo Inteiro", torsoColor)
    end
end

local function AddOtherInformation(description)
    AddSection("INFORMACOES ADICIONAIS")

    local properties = {
        { prop = "Emotes", label = "Emotes" },
        { prop = "EquippedEmotes", label = "Emotes Equipados" }
    }

    for _, entry in ipairs(properties) do
        local value = ReadProperty(description, entry.prop)
        if value ~= nil then
            local success, result = pcall(function()
                return game:GetService("HttpService"):JSONEncode(value)
            end)
            if success then
                AddInfo(entry.label, result)
            else
                AddInfo(entry.label, tostring(value))
            end
        end
    end

    local blob = ReadProperty(description, "AccessoryBlob")
    if blob ~= nil then
        AddInfo("Blob de Acessorios", tostring(blob))
    else
        AddInfo("Blob de Acessorios", "Indisponivel nesta API")
    end
end

local function FindPlayer(input)
    local lowered = string.lower(input)

    for _, target in ipairs(Players:GetPlayers()) do
        if string.lower(target.Name) == lowered
        or string.lower(target.DisplayName) == lowered then
            return target.UserId, target
        end
    end

    local success, userId = pcall(function()
        return Players:GetUserIdFromNameAsync(input)
    end)

    if success then return userId, nil end
    return nil, nil
end

local Searching = false

local function SearchPlayer()
    if Searching then return end

    local input = TextBox.Text:gsub("^%s+", ""):gsub("%s+$", "")

    if input == "" then
        return
    end

    Searching = true
    Enter.ImageTransparency = 0.5
    Profile.Visible = false
    ClearResults()

    task.spawn(function()
        local userId, target = FindPlayer(input)

        if not userId then
            Searching = false
            Enter.ImageTransparency = 0
            return
        end

        local username = input
        local displayName = input

        if target then
            username = target.Name
            displayName = target.DisplayName
        else
            local success, name = pcall(function()
                return Players:GetNameFromUserIdAsync(userId)
            end)
            if success then username = name end
            displayName = username
        end

        ProfileName.Text = displayName
        ProfileUser.Text = "@" .. username
        ProfileId.Text = "ID DO USUARIO: " .. tostring(userId)
        AvatarPhoto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"
        Profile.Visible = true

        local description

        if target and target.Character then
            local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                local success, result = pcall(function()
                    return humanoid:GetAppliedDescription()
                end)
                if success then description = result end
            end
        end

        if not description then
            local success, result = pcall(function()
                return Players:GetHumanoidDescriptionFromUserIdAsync(userId)
            end)
            if success then description = result end
        end

        if not description then
            Searching = false
            Enter.ImageTransparency = 0
            return
        end

        ClearResults()

        AddSection("INFORMACOES DO JOGADOR")
        AddInfo("Nome de Usuario", username)
        AddInfo("Nome de Exibicao", displayName)
        AddInfo("ID do Usuario", userId)

        AddPropertyCategory(description, "PARTES DO CORPO", Categories.Body)
        AddPropertyCategory(description, "ROUPAS", Categories.Clothing)
        AddPropertyCategory(description, "ROSTO", Categories.Face)
        AddAccessories(description)
        AddPropertyCategory(description, "ANIMACOES", Categories.Animations)
        AddBodySettings(description)
        AddBodyColors(description)
        AddOtherInformation(description)

        if description then description:Destroy() end

        Searching = false
        Enter.ImageTransparency = 0
    end)
end

Enter.MouseButton1Click:Connect(SearchPlayer)

TextBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        SearchPlayer()
    end
end)

local minimizing = false

Minimize.MouseButton1Click:Connect(function()
    if minimizing then return end
    minimizing = true

    local tween = TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(0, 0)
    })
    tween:Play()
    tween.Completed:Wait()

    Main.Visible = false
    MinimizedBar.Visible = true

    MinimizedBar.Size = UDim2.fromOffset(0, 46)
    TweenService:Create(MinimizedBar, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(190, 46)
    }):Play()

    minimizing = false
end)

local restoring = false

local function Restore()
    if restoring then return end
    restoring = true

    MinimizedBar.Visible = false
    Main.Visible = true

    Main.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(Main, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(355, 500)
    }):Play()

    restoring = false
end

MinimizedIcon.MouseButton1Click:Connect(Restore)
MinimizedTitle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if not MiniDrag then
            Restore()
        end
    end
end)

Close.MouseButton1Click:Connect(function()
    local tween = TweenService:Create(Main, TweenInfo.new(0.22), {
        Size = UDim2.fromOffset(0, 0)
    })
    tween:Play()
    tween.Completed:Wait()
    GUI:Destroy()
end)

local Dragging = false
local DragStart
local StartPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if Dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - DragStart
        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

task.spawn(function()
    while GUI.Parent do
        TweenService:Create(MainStroke, TweenInfo.new(1), {
            Transparency = 0.6,
            Thickness = 2.2
        }):Play()
        task.wait(1)
        if not GUI.Parent then break end
        TweenService:Create(MainStroke, TweenInfo.new(1), {
            Transparency = 0.1,
            Thickness = 1.6
        }):Play()
        task.wait(1)
    end
end)

Main.Size = UDim2.fromOffset(0, 0)

TweenService:Create(Main, TweenInfo.new(
    0.45,
    Enum.EasingStyle.Back,
    Enum.EasingDirection.Out
), {
    Size = UDim2.fromOffset(355, 500)
}):Play()
end

},
{ name = "SetSpeedToy1", usage = ";SetSpeedToy1 [numero]", desc = "Define a velocidade do carrossel", exec = function(args)
    local Workspace = game:GetService("Workspace")
    local num = tonumber(args[1])
    if not num then return end

    local Daycare = Workspace:FindFirstChild("POI_Daycare")
    if not Daycare then return end
    
    local Components = Daycare:FindFirstChild("Components")
    if not Components then return end

    local PropsBaby = Components:FindFirstChild("PropsBaby (replace with the animated versions)")
    if not PropsBaby then return end

    local Model = PropsBaby:FindFirstChild("MerryGoRound")
    if not Model then return end

    local Touch = Model:FindFirstChild("Touch")
    if not Touch then return end

    local Hinge = Touch:FindFirstChild("MerryGoRoundHinge")
    if not Hinge then return end

    pcall(function() Model:SetAttribute("AngularSpeed", num) end)
    pcall(function()
        Hinge.ActuatorType = Enum.ActuatorType.Motor
        Hinge.AngularVelocity = num
        Hinge.MotorMaxTorque = 1000000000
        Hinge.Enabled = true
    end)
end },

{ name = "ResetSpeedToy1", usage = ";ResetSpeedToy1", desc = "Reseta a velocidade do carrossel", exec = function(args)
    local Workspace = game:GetService("Workspace")

    local Daycare = Workspace:FindFirstChild("POI_Daycare")
    if not Daycare then return end
    
    local Components = Daycare:FindFirstChild("Components")
    if not Components then return end

    local PropsBaby = Components:FindFirstChild("PropsBaby (replace with the animated versions)")
    if not PropsBaby then return end

    local Model = PropsBaby:FindFirstChild("MerryGoRound")
    if not Model then return end

    local Touch = Model:FindFirstChild("Touch")
    if not Touch then return end

    local Hinge = Touch:FindFirstChild("MerryGoRoundHinge")
    if not Hinge then return end

    pcall(function() Model:SetAttribute("AngularSpeed", 1.2) end)
    pcall(function()
        Hinge.AngularVelocity = 1.2
    end)
end },
{ name = "SpawnMp3", usage = ";SpawnMp3", desc = "Ativa/desativa o Mp3 Player", exec = function(args)
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local LocalPlayer = Players.LocalPlayer

    _G.SpawnMp3Enabled = not _G.SpawnMp3Enabled

    if _G.SpawnMp3Cleanup then
        pcall(_G.SpawnMp3Cleanup)
        _G.SpawnMp3Cleanup = nil
    end

    if not _G.SpawnMp3Enabled then return end

    local Backpack = LocalPlayer:WaitForChild("Backpack")
    local BASE = "https://raw.githubusercontent.com/XuungMath20/Newmscs/main/"
local MUSICAS = {
    "Msc1.mp3",
    "Msc2.mp3",
    "Msc3.mp3",
    "Msc4.mp3",
    "Msc5.mp3",
    "Msc6.mp3",
    "Msc7.mp3",
    "Msc8.mp3",
    "Msc9.mp3",
    "Msc10.mp3",
    "Msc11.mp3",
    "Msc12.mp3",
    "Msc13.mp3",
    "Msc14.mp3",
    "Msc15.mp3",
    "Msc16.mp3"
}
    local VOLUME = 10
    local currentIndex = 1
    local currentSound
    local paused = false
    local loading = false
    local connections = {}

    local assetFn = getcustomasset or getsynasset or getasset
    if not assetFn then
        _G.SpawnMp3Enabled = false
        return
    end

    local function track(conn)
        table.insert(connections, conn)
        return conn
    end

    local Tool = Instance.new("Tool")
    Tool.Name = "Mp3"
    Tool.TextureId = "rbxassetid://18939623775"
    Tool.RequiresHandle = false
    Tool.CanBeDropped = false
    Tool.Parent = Backpack

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Mp3Gui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Enabled = false
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local Main = Instance.new("Frame")
    Main.Size = UDim2.fromOffset(235, 145)
    Main.Position = UDim2.new(0.5, -117, 0.5, -72)
    Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    Main.BorderSizePixel = 0
    Main.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 12)
    MainCorner.Parent = Main

    local Background = Instance.new("ImageLabel")
    Background.Size = UDim2.fromScale(1, 1)
    Background.BackgroundTransparency = 1
    Background.Image = "rbxassetid://138613030786307"
    Background.ImageTransparency = 0.28
    Background.ScaleType = Enum.ScaleType.Crop
    Background.Parent = Main

    local BackgroundCorner = Instance.new("UICorner")
    BackgroundCorner.CornerRadius = UDim.new(0, 12)
    BackgroundCorner.Parent = Background

    local Stroke = Instance.new("UIStroke")
    Stroke.Thickness = 1
    Stroke.Color = Color3.fromRGB(225, 225, 225)
    Stroke.Transparency = 0.12
    Stroke.Parent = Main

    local StrokeGradient = Instance.new("UIGradient")
    StrokeGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(115, 115, 115)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
    })
    StrokeGradient.Parent = Stroke

    local Glow = Instance.new("UIStroke")
    Glow.Thickness = 2
    Glow.Color = Color3.fromRGB(210, 210, 210)
    Glow.Transparency = 0.82
    Glow.Parent = Main

    local GlowCorner = Instance.new("UICorner")
    GlowCorner.CornerRadius = UDim.new(0, 12)
    GlowCorner.Parent = Glow

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.Position = UDim2.fromOffset(0, 7)
    Title.BackgroundTransparency = 1
    Title.Text = "Mp3 Player"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 19
    Title.Font = Enum.Font.GothamBold
    Title.Parent = Main

    local SongName = Instance.new("TextLabel")
    SongName.Size = UDim2.new(1, -24, 0, 22)
    SongName.Position = UDim2.fromOffset(12, 48)
    SongName.BackgroundTransparency = 1
    SongName.Text = "Nenhuma música"
    SongName.TextColor3 = Color3.fromRGB(235, 235, 235)
    SongName.TextSize = 12
    SongName.Font = Enum.Font.GothamMedium
    SongName.TextTruncate = Enum.TextTruncate.AtEnd
    SongName.Parent = Main

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, -24, 0, 16)
    Status.Position = UDim2.fromOffset(12, 70)
    Status.BackgroundTransparency = 1
    Status.Text = "Pronto"
    Status.TextColor3 = Color3.fromRGB(155, 155, 155)
    Status.TextSize = 10
    Status.Font = Enum.Font.Gotham
    Status.Parent = Main

    local function criarBotao(texto, posicao, tamanho)
        local Button = Instance.new("TextButton")
        Button.Size = tamanho
        Button.Position = posicao
        Button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        Button.BackgroundTransparency = 0.1
        Button.Text = texto
        Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        Button.TextSize = 15
        Button.Font = Enum.Font.GothamBold
        Button.AutoButtonColor = false
        Button.Parent = Main

        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 7)
        Corner.Parent = Button

        local ButtonStroke = Instance.new("UIStroke")
        ButtonStroke.Thickness = 0.7
        ButtonStroke.Color = Color3.fromRGB(190, 190, 190)
        ButtonStroke.Transparency = 0.5
        ButtonStroke.Parent = Button

        track(Button.MouseEnter:Connect(function()
            TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(55, 55, 55)}):Play()
        end))

        track(Button.MouseLeave:Connect(function()
            TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(20, 20, 20)}):Play()
        end))

        return Button
    end

    local Previous = criarBotao("‹‹", UDim2.fromOffset(38, 105), UDim2.fromOffset(42, 27))
    local Pause = criarBotao("Ⅱ", UDim2.fromOffset(96, 102), UDim2.fromOffset(43, 32))
    local Next = criarBotao("››", UDim2.fromOffset(155, 105), UDim2.fromOffset(42, 27))

    local function baixarMusica(nome)
        local caminho = "audios/" .. nome
        if isfile and isfile(caminho) then return caminho end

        local sucesso, dados = pcall(function()
            return game:HttpGet(BASE .. nome)
        end)

        if not sucesso or not dados or #dados < 1000 then return nil end

        pcall(function()
            if not isfolder("audios") then makefolder("audios") end
        end)

        local salvo = pcall(function() writefile(caminho, dados) end)
        if not salvo then return nil end
        return caminho
    end

    local function atualizarNome()
        SongName.Text = MUSICAS[currentIndex]:gsub("%.mp3", "")
    end

    local function tocarMusica(indice)
        if loading then return end
        loading = true

        currentIndex = ((indice - 1) % #MUSICAS) + 1
        atualizarNome()

        if currentSound then
            currentSound:Stop()
            currentSound:Destroy()
            currentSound = nil
        end

        paused = false
        Pause.Text = "Ⅱ"
        Status.Text = "Carregando..."

        local caminho = baixarMusica(MUSICAS[currentIndex])
        if not caminho then
            Status.Text = "Falha ao carregar"
            loading = false
            return
        end

        local sucesso, soundId = pcall(assetFn, caminho)
        if not sucesso or not soundId then
            Status.Text = "Falha ao converter"
            loading = false
            return
        end

        local Sound = Instance.new("Sound")
        Sound.SoundId = soundId
        Sound.Volume = VOLUME
        Sound.Looped = false
        Sound.Parent = workspace
        currentSound = Sound

        local carregado = false
        local connection = Sound.Loaded:Connect(function() carregado = true end)
        local inicio = os.clock()

        while not carregado and os.clock() - inicio < 15 do
            task.wait(0.1)
            if currentSound ~= Sound then
                connection:Disconnect()
                loading = false
                return
            end
        end

        connection:Disconnect()

        if not carregado then
            Status.Text = "Erro ao carregar"
            Sound:Destroy()
            currentSound = nil
            loading = false
            return
        end

        Sound:Play()
        Status.Text = "Reproduzindo"
        loading = false

        track(Sound.Ended:Connect(function()
            if currentSound == Sound then
                tocarMusica(currentIndex + 1)
            end
        end))
    end

    track(Previous.MouseButton1Click:Connect(function()
        tocarMusica(currentIndex - 1)
    end))

    track(Next.MouseButton1Click:Connect(function()
        tocarMusica(currentIndex + 1)
    end))

    track(Pause.MouseButton1Click:Connect(function()
        if not currentSound then return end
        if paused then
            currentSound:Resume()
            Pause.Text = "Ⅱ"
            Status.Text = "Reproduzindo"
            paused = false
        else
            currentSound:Pause()
            Pause.Text = "▶"
            Status.Text = "Pausado"
            paused = true
        end
    end))

    track(Tool.Equipped:Connect(function()
        ScreenGui.Enabled = true
    end))

    track(Tool.Unequipped:Connect(function()
        ScreenGui.Enabled = false
    end))

    local dragging = false
    local dragStart
    local startPosition

    track(Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = Main.Position
        end
    end))

    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end))

    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    tocarMusica(1)

    _G.SpawnMp3Cleanup = function()
        for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        if currentSound then pcall(function() currentSound:Stop(); currentSound:Destroy() end) end
        pcall(function() Tool:Destroy() end)
        pcall(function() ScreenGui:Destroy() end)
    end
end },
    { name = "sc", usage = ";sc on/off [nick]", desc = "Saturn child ao redor do jogador", exec = function(args)
        local state = args[1] and args[1]:lower()
        local query = args[2]
        if state == "on" then
            if not query then return end
            local target = findPlayer(query)
            if not target then return end
            if scAtivo then if scConn then scConn:Disconnect() end end
            scAtivo = true
            scTarget = target
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if not npc then pcall(function() ReplicatedStorage:WaitForChild("RE"):WaitForChild("1Bab1yFollo1w"):FireServer("SpawnChild", "BabyBoy") end) task.wait(1) npc = workspace[Player.Name]:FindFirstChild("FollowCharacter") end
            if npc then
                local humanoid = npc:WaitForChild("Humanoid")
                humanoid.PlatformStand = true
                local angle = 0
                scConn = RunService.Heartbeat:Connect(function(dt)
                    if not scAtivo or not scTarget or not scTarget.Character then
                        if scConn then scConn:Disconnect() end
                        scAtivo = false
                        if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
                        return
                    end
                    local targChar = scTarget.Character
                    local rootTarget = targChar:FindFirstChild("HumanoidRootPart")
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if rootTarget and root then
                        angle = angle + dt * 5
                        local x = math.cos(angle) * 4
                        local z = math.sin(angle) * 4
                        root.CFrame = rootTarget.CFrame * CFrame.new(x, 0, z)
                    end
                end)
            end
        elseif state == "off" then
            scAtivo = false
            if scConn then scConn:Disconnect() scConn = nil end
            local npc = workspace[Player.Name]:FindFirstChild("FollowCharacter")
            if npc and npc:FindFirstChild("Humanoid") then npc.Humanoid.PlatformStand = false end
        end
    end },
 {

                name = "BunnyHub", usage = ";BunnyHub", desc = "Só um Projetin", exec = function()
             local OrionLib = loadstring(game:HttpGet('https://raw.githubusercontent.com/SosoMyLove777/LarpingPomni/refs/heads/main/Main.lua'))()

local Window = OrionLib:MakeWindow({
    Name = "BunnyHub",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "BunnyHubConfig",
    IntroEnabled = true,
    IntroText = "BunnyHub",
    Icon = "rbxassetid://4483345998"
})

local Home = Window:MakeTab({
    Name = "Home",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

Home:AddButton({
    Name = "Emote V1",
    Callback = function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))()  end
})

Home:AddButton({
    Name = "Emote V2",
    Callback = function()

loadstring(game:HttpGet("https://raw.githubusercontent.com/Gazer-Ha/Free-emote/refs/heads/main/Delta%20mad%20stuffs"))()
    end
})

Home:AddButton({
    Name = "Emote V3",
    Callback = function()
loadstring(game:HttpGet("https://api.emote.rest/raw/legacy.lua"))()
    end
})

Home:AddButton({
    Name = "Emote V4",
    Callback = function()
   loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))()
    end
})


Home:AddButton({
    Name = "Emote V5",
    Callback = function()
-- [[ Rscripts Risk Notice ]]
-- This script is not verified by rscripts.net. Deal with caution.
--
-- Stay safe:
--   • Never log in on unofficial Roblox sites or lookalike domains.
--   • Real Roblox links use roblox.com (check the .com ending).
--   • Treat fake Roblox login / "claim reward" pages as phishing.
-- [[ End Rscripts Risk Notice ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G

if genv.__EmoteStudioCleanup then
    pcall(genv.__EmoteStudioCleanup)
end

local CFG = {
    PER_PAGE = 20,
    CATEGORY = 12,
    EMOTE_SUB = 39,
    BUNDLE_SUB = 38,
    SAVE_FILE = "EmoteStudio_v4.json",
    SLOTS = 8,
    MAX_PAGES = 12,
    MIN_W = 640,
    MIN_H = 400,
    DEF_W = 800,
    DEF_H = 460,
    LEFT_W = 240,
    DETAIL_W = 188,
    TITLE_FONT = Enum.Font.Garamond,
    IDLE = "rbxassetid://507766388",
}

local C = {
    bg = Color3.fromRGB(12, 15, 13),
    panel = Color3.fromRGB(20, 25, 22),
    panel2 = Color3.fromRGB(27, 34, 29),
    gold = Color3.fromRGB(214, 170, 90),
    cream = Color3.fromRGB(232, 222, 200),
    dim = Color3.fromRGB(150, 152, 138),
    red = Color3.fromRGB(205, 95, 85),
    green = Color3.fromRGB(125, 195, 125),
}

local alive = true
local conns = {}

local function bind(signal, fn)
    local c = signal:Connect(fn)
    conns[#conns + 1] = c
    return c
end

local function new(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do
        c.Parent = o
    end
    if parent then
        o.Parent = parent
    end
    return o
end

local function with(defaults, props)
    local t = {}
    for k, v in pairs(defaults) do
        t[k] = v
    end
    for k, v in pairs(props or {}) do
        t[k] = v
    end
    return t
end

local function corner(o, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 6), Parent = o})
end

local function stroke(o, col, th, tr)
    return new("UIStroke", {
        Color = col or C.gold,
        Thickness = th or 1,
        Transparency = tr or 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = o,
    })
end

local function pad(o, l, t, r, b)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, l),
        PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r),
        PaddingBottom = UDim.new(0, b),
        Parent = o,
    })
end

local function label(p)
    return new("TextLabel", with({
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = C.cream,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "",
    }, p))
end

local function button(p)
    local b = new("TextButton", with({
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = C.cream,
        Text = "",
    }, p))
    corner(b, 5)
    local s = stroke(b, C.gold, 1, 0.7)
    s.Name = "S"
    b.MouseEnter:Connect(function()
        if not b:GetAttribute("A") then
            s.Transparency = 0.35
        end
    end)
    b.MouseLeave:Connect(function()
        s.Transparency = b:GetAttribute("A") and 0 or 0.7
    end)
    return b
end

local function setActive(b, on)
    on = on and true or false
    b:SetAttribute("A", on)
    local s = b:FindFirstChild("S")
    if s then
        s.Transparency = on and 0 or 0.7
    end
    b.TextColor3 = on and C.gold or C.cream
end

local function confirmClick(btn, fn)
    local armed = false
    local base = btn.Text
    btn.MouseButton1Click:Connect(function()
        if armed then
            armed = false
            btn.Text = base
            btn.TextColor3 = C.cream
            fn()
            return
        end
        armed = true
        btn.Text = "Confirm?"
        btn.TextColor3 = C.red
        task.delay(2, function()
            if armed then
                armed = false
                btn.Text = base
                btn.TextColor3 = C.cream
            end
        end)
    end)
end

local function idStr(v)
    if type(v) == "number" then
        return string.format("%.0f", v)
    end
    return tostring(v)
end

local function rid(v)
    return "rbxassetid://" .. idStr(v)
end

local function thumbUrl(id, bundle)
    return string.format("rbxthumb://type=%s&id=%s&w=150&h=150", bundle and "BundleThumbnail" or "Asset", idStr(id))
end

local function numOf(s)
    return tostring(s):match("%d+")
end

local function copy(text)
    local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if fn then
        pcall(fn, tostring(text))
        return true
    end
    return false
end

local function guiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then
            return h
        end
    end
    local ok = pcall(function()
        return CoreGui.Name
    end)
    if ok then
        return CoreGui
    end
    return LP:WaitForChild("PlayerGui")
end

local function vsize()
    local cam = Workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local DEFAULT_KEYS = {toggle = "RightShift", wheel = "B", prev = "Q", next = "E"}

local store = {
    pages = {{}},
    loadout = {},
    page = 1,
    slot = 1,
    tab = "Emotes",
    auto = true,
    enforce = true,
    closeOnPlay = true,
    stopOnMove = true,
    speed = 1,
    loop = true,
    keys = {},
    win = nil,
}
for k, v in pairs(DEFAULT_KEYS) do
    store.keys[k] = v
end

local STATES = {
    {key = "idle", label = "Idle", folder = "idle", children = {"Animation1", "Animation2"}},
    {key = "walk", label = "Walk", folder = "walk", children = {"WalkAnim"}},
    {key = "run", label = "Run", folder = "run", children = {"RunAnim"}},
    {key = "jump", label = "Jump", folder = "jump", children = {"JumpAnim"}},
    {key = "fall", label = "Fall", folder = "fall", children = {"FallAnim"}},
    {key = "climb", label = "Climb", folder = "climb", children = {"ClimbAnim"}},
    {key = "swim", label = "Swim", folder = "swim", children = {"Swim"}},
    {key = "swimidle", label = "S.Idle", folder = "swimidle", children = {"SwimIdle"}},
}
local STATE_BY_KEY = {}
for _, s in ipairs(STATES) do
    STATE_BY_KEY[s.key] = s
end

local canFile = type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
local saveToken = 0

local function serialize()
    local pgs = {}
    for i, pg in ipairs(store.pages) do
        local o = {}
        for s = 1, CFG.SLOTS do
            local e = pg[s]
            if e then
                o[tostring(s)] = {id = idStr(e.id), name = e.name, direct = e.direct == true}
            end
        end
        pgs[i] = o
    end
    local lo = {}
    for k, v in pairs(store.loadout) do
        lo[k] = {id = v.id, id2 = v.id2, name = v.name}
    end
    return {
        version = 4,
        pages = pgs,
        loadout = lo,
        page = store.page,
        slot = store.slot,
        tab = store.tab,
        auto = store.auto,
        enforce = store.enforce,
        closeOnPlay = store.closeOnPlay,
        stopOnMove = store.stopOnMove,
        speed = store.speed,
        loop = store.loop,
        keys = store.keys,
        win = store.win,
    }
end

local function saveNow()
    if not canFile then
        return
    end
    pcall(function()
        writefile(CFG.SAVE_FILE, HttpService:JSONEncode(serialize()))
    end)
end

local function save()
    if not canFile then
        return
    end
    saveToken += 1
    local t = saveToken
    task.delay(0.4, function()
        if t ~= saveToken or not alive then
            return
        end
        saveNow()
    end)
end

local function keyFromName(n)
    local ok, v = pcall(function()
        return Enum.KeyCode[n]
    end)
    if ok then
        return v
    end
end

local function loadStore()
    if not canFile then
        return
    end
    local ok, raw = pcall(function()
        if isfile(CFG.SAVE_FILE) then
            return readfile(CFG.SAVE_FILE)
        end
    end)
    if not ok or type(raw) ~= "string" then
        return
    end
    local ok2, d = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok2 or type(d) ~= "table" then
        return
    end
    if type(d.pages) == "table" then
        local pgs = {}
        for i, pg in ipairs(d.pages) do
            if i > CFG.MAX_PAGES then
                break
            end
            local p = {}
            if type(pg) == "table" then
                for k, e in pairs(pg) do
                    local n = tonumber(k)
                    if n and n >= 1 and n <= CFG.SLOTS and type(e) == "table" and e.id then
                        p[n] = {id = idStr(e.id), name = tostring(e.name or e.id), direct = e.direct == true}
                    end
                end
            end
            pgs[i] = p
        end
        if #pgs > 0 then
            store.pages = pgs
        end
    end
    if type(d.loadout) == "table" then
        for _, def in ipairs(STATES) do
            local v = d.loadout[def.key]
            if type(v) == "table" and type(v.id) == "string" then
                store.loadout[def.key] = {id = v.id, id2 = type(v.id2) == "string" and v.id2 or nil, name = tostring(v.name or "Custom")}
            end
        end
    end
    for _, k in ipairs({"auto", "enforce", "closeOnPlay", "stopOnMove", "loop"}) do
        if type(d[k]) == "boolean" then
            store[k] = d[k]
        end
    end
    if tonumber(d.speed) then
        store.speed = math.clamp(tonumber(d.speed), 0.25, 3)
    end
    if type(d.keys) == "table" then
        for k in pairs(DEFAULT_KEYS) do
            if type(d.keys[k]) == "string" and keyFromName(d.keys[k]) then
                store.keys[k] = d.keys[k]
            end
        end
    end
    if type(d.win) == "table" and tonumber(d.win.x) and tonumber(d.win.y) and tonumber(d.win.w) and tonumber(d.win.h) then
        store.win = {x = d.win.x, y = d.win.y, w = d.win.w, h = d.win.h}
    end
    if type(d.tab) == "string" then
        store.tab = d.tab
    end
    store.page = math.clamp(tonumber(d.page) or 1, 1, #store.pages)
    store.slot = math.clamp(tonumber(d.slot) or 1, 1, CFG.SLOTS)
end

loadStore()

local function pack(name, i1, i2, walk, run, jump, fall, climb, swim, swimidle)
    return {
        name = name,
        states = {
            idle = {id = rid(i1), id2 = rid(i2)},
            walk = {id = rid(walk)},
            run = {id = rid(run)},
            jump = {id = rid(jump)},
            fall = {id = rid(fall)},
            climb = {id = rid(climb)},
            swim = {id = rid(swim or 507784897)},
            swimidle = {id = rid(swimidle or 507785072)},
        },
    }
end

local PACKS = {
    pack("Default", 507766388, 507766666, 507777826, 507767714, 507765000, 507767968, 507765644),
    pack("Ninja", 656117400, 656118341, 656121766, 656118852, 656117878, 656115606, 656114359),
    pack("Zombie", 616158929, 616160636, 616168032, 616163682, 616161997, 616157476, 616156119, 616165109, 616166655),
    pack("Robot", 616088211, 616089559, 616095330, 616091570, 616090535, 616087089, 616086039, 616092998, 616094091),
    pack("Levitation", 616006778, 616008087, 616013216, 616010382, 616008936, 616005863, 616003713, 616012453, 616011509),
    pack("Stylish", 616136790, 616138447, 616146177, 616140816, 616139451, 616134815, 616133594, 616143378, 616144772),
    pack("Cartoony", 742637544, 742638445, 742640026, 742638842, 742637942, 742637151, 742636889, 742639220, 742639812),
    pack("Superhero", 616111295, 616113536, 616122287, 616117076, 616115533, 616108001, 616104706, 616119360, 616120861),
    pack("Knight", 657595757, 657568135, 657552124, 657564596, 658409194, 657600338, 658360781, 657560551, 657557095),
    pack("Mage", 707742142, 707855907, 707897309, 707861613, 707853694, 707829716, 707826056, 707876443, 707894699),
    pack("Pirate", 750781874, 750782770, 750785693, 750783738, 750782230, 750780242, 750779899, 750784579, 750785176),
    pack("Elder", 845397899, 845400520, 845403856, 845386501, 845398858, 845396048, 845392038, 845401742, 845403127),
    pack("Toy", 782841498, 782845736, 782843345, 782842708, 782847020, 782846423, 782843869, 782844582, 782845186),
    pack("Vampire", 1083445855, 1083450166, 1083473930, 1083462077, 1083455352, 1083443587, 1083439238),
    pack("Werewolf", 1083195517, 1083214717, 1083178339, 1083216690, 1083218792, 1083189019, 1083182000, 1083222527, 1083225406),
    pack("Bubbly", 910004836, 910009958, 910034870, 910025107, 910016857, 910001910, 909997997, 910028158, 910030921),
    pack("Astronaut", 891621366, 891633237, 891667138, 891636393, 891627522, 891617961, 891609353, 891639666, 891663592),
}

local DEFAULT_STATES = PACKS[1].states

local PACK_ITEMS = {}
for _, p in ipairs(PACKS) do
    PACK_ITEMS[#PACK_ITEMS + 1] = {id = numOf(p.states.idle.id), name = p.name, states = p.states, pack = true}
end

local BUILTIN = {
    {id = "507770239", name = "Wave", direct = true},
    {id = "507770453", name = "Point", direct = true},
    {id = "507770677", name = "Cheer", direct = true},
    {id = "507770818", name = "Laugh", direct = true},
    {id = "507771019", name = "Dance 1", direct = true},
    {id = "507776043", name = "Dance 2", direct = true},
    {id = "507777268", name = "Dance 3", direct = true},
}

local say
local refreshInventory
local refreshWheel
local refreshKeys
local refreshToggles
local setTab
local setVisible
local buildModel
local setCaption

local requestFn = (syn and syn.request) or request or http_request or (http and http.request)

local function httpGet(url)
    if requestFn then
        local ok, res = pcall(requestFn, {Url = url, Method = "GET"})
        if ok and res and res.Body and (res.StatusCode == nil or res.StatusCode == 200) then
            return res.Body
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok then
        return body
    end
end

local function apiJson(sub, path)
    for _, dom in ipairs({"roblox.com", "roproxy.com"}) do
        local body = httpGet("https://" .. sub .. "." .. dom .. path)
        if body then
            local ok, d = pcall(function()
                return HttpService:JSONDecode(body)
            end)
            if ok and type(d) == "table" and d.errors == nil then
                return d
            end
        end
    end
end

local function catalogJson(path)
    return apiJson("catalog", path)
end

local animCache = {}

local function getAnims(assetId)
    assetId = idStr(assetId)
    if animCache[assetId] then
        return animCache[assetId]
    end
    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. assetId)
    end)
    if not ok or type(objs) ~= "table" then
        return nil
    end
    local found = {}
    for _, o in ipairs(objs) do
        if o:IsA("Animation") then
            found[#found + 1] = {name = o.Name, id = o.AnimationId}
        end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("Animation") then
                found[#found + 1] = {name = d.Name, id = d.AnimationId}
            end
        end
        pcall(function()
            o:Destroy()
        end)
    end
    if #found == 0 then
        return nil
    end
    table.sort(found, function(a, b)
        return a.name < b.name
    end)
    local ids = {}
    for _, f in ipairs(found) do
        ids[#ids + 1] = f.id
    end
    animCache[assetId] = ids
    return ids
end

local function resolveEmote(e)
    if e.direct then
        return rid(e.id)
    end
    local ids = getAnims(e.id)
    return ids and ids[1] or rid(e.id)
end

local function classify(name)
    local n = name:lower()
    if n:find("swim") then
        return n:find("idle") and "swimidle" or "swim"
    end
    for _, k in ipairs({"idle", "walk", "run", "jump", "fall", "climb"}) do
        if n:find(k) then
            return k
        end
    end
end

local bundleCache = {}

local function resolveBundle(item)
    if bundleCache[item.id] then
        return bundleCache[item.id]
    end
    local d = catalogJson("/v1/bundles/" .. item.id .. "/details")
    if not d or type(d.items) ~= "table" then
        return nil
    end
    local found = {}
    for _, it in ipairs(d.items) do
        if it.type == "Asset" then
            local st = classify(tostring(it.name or ""))
            if st and not found[st] then
                found[st] = idStr(it.id)
            end
        end
    end
    local out, pending = {}, 0
    for st, aid in pairs(found) do
        pending += 1
        task.spawn(function()
            local ids = getAnims(aid)
            if ids and ids[1] then
                out[st] = {id = ids[1], id2 = st == "idle" and (ids[2] or ids[1]) or nil}
            end
            pending -= 1
        end)
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 15 do
        task.wait(0.05)
    end
    if next(out) then
        bundleCache[item.id] = out
    end
    return out
end

local playing = {}

local function stopEmote()
    if playing.conn then
        playing.conn:Disconnect()
        playing.conn = nil
    end
    local t = playing.track
    playing.track = nil
    if t then
        pcall(function()
            t:Stop(0.2)
        end)
    end
end

local function playEmote(entry)
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        say("Your character is not ready", C.red)
        return
    end
    task.spawn(function()
        local animId = resolveEmote(entry)
        stopEmote()
        local animator = hum:FindFirstChildOfClass("Animator") or new("Animator", {Parent = hum})
        local a = new("Animation", {AnimationId = animId})
        local ok, tr = pcall(function()
            return animator:LoadAnimation(a)
        end)
        if not ok or not tr then
            say("Failed to load " .. entry.name, C.red)
            return
        end
        tr.Priority = Enum.AnimationPriority.Action
        tr:Play(0.2)
        playing.track = tr
        if store.stopOnMove then
            playing.conn = RunService.Heartbeat:Connect(function()
                if hum.MoveDirection.Magnitude > 0.1 then
                    stopEmote()
                end
            end)
        end
        tr.Stopped:Connect(function()
            if playing.track == tr then
                stopEmote()
            end
        end)
        say("Playing " .. entry.name, C.green)
    end)
end

local function writeState(animate, def, entry)
    local folder = animate:FindFirstChild(def.folder)
    if not folder then
        return
    end
    for i, childName in ipairs(def.children) do
        local v = folder:FindFirstChild(childName)
        if v and v:IsA("Animation") then
            v.AnimationId = (i == 2 and entry.id2) or entry.id
        end
    end
end

local function needsReapply(animate)
    for key, entry in pairs(store.loadout) do
        local def = STATE_BY_KEY[key]
        local folder = def and animate:FindFirstChild(def.folder)
        local v = folder and folder:FindFirstChild(def.children[1])
        if v and v:IsA("Animation") and numOf(v.AnimationId) ~= numOf(entry.id) then
            return true
        end
    end
    return false
end

local function doApply(char, tbl)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local animate = char:FindFirstChild("Animate")
    if not hum or not animate or hum.RigType ~= Enum.HumanoidRigType.R15 then
        return
    end
    animate.Disabled = true
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
            t:Stop(0)
        end
    end
    for _, def in ipairs(STATES) do
        local entry = tbl[def.key]
        if entry then
            writeState(animate, def, entry)
        end
    end
    RunService.Heartbeat:Wait()
    animate.Disabled = false
end

local applying, again, pendingTbl = false, false, nil

local function applyLoadout(override)
    pendingTbl = override or store.loadout
    if applying then
        again = true
        return
    end
    applying = true
    task.spawn(function()
        repeat
            again = false
            local char = LP.Character
            if char then
                pcall(doApply, char, pendingTbl)
            end
        until not again
        applying = false
    end)
end

local gui = new("ScreenGui", {
    Name = "EmoteStudio",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
    end
end)
gui.Parent = guiParent()

local main = new("Frame", {Name = "Main", BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, Parent = gui})
corner(main, 8)
stroke(main, C.gold, 1.2, 0.35)

local win = {x = 0, y = 0, w = CFG.DEF_W, h = CFG.DEF_H}
local topHint

local function minSize()
    local v = vsize()
    return math.min(CFG.MIN_W, v.X - 10), math.min(CFG.MIN_H, v.Y - 10)
end

local function applyWin()
    local v = vsize()
    local mw, mh = minSize()
    win.w = math.clamp(win.w, mw, v.X)
    win.h = math.clamp(win.h, mh, v.Y)
    win.x = math.clamp(win.x, -win.w + 80, v.X - 80)
    win.y = math.clamp(win.y, 0, v.Y - 40)
    main.Position = UDim2.fromOffset(win.x, win.y)
    main.Size = UDim2.fromOffset(win.w, win.h)
    if topHint then
        topHint.Visible = win.w >= 780
    end
end

local function resetWin()
    local v = vsize()
    win.w = math.min(CFG.DEF_W, v.X - 20)
    win.h = math.min(CFG.DEF_H, v.Y - 20)
    win.x = (v.X - win.w) / 2
    win.y = (v.Y - win.h) / 2
    applyWin()
end

local function persistWin()
    store.win = {x = win.x, y = win.y, w = win.w, h = win.h}
    save()
end

local dragState = nil
local pvDrag = false

local top = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = main})
corner(top, 8)
new("Frame", {Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = top})

label({Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0, 116, 1, 0), Text = "Emote Studio", Font = CFG.TITLE_FONT, TextSize = 24, TextColor3 = C.cream, Parent = top})

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragState = {mode = "move", start = input.Position, x = win.x, y = win.y, w = win.w, h = win.h}
    end
end)

local tabsFrame = new("Frame", {Position = UDim2.new(0, 132, 0, 5), Size = UDim2.new(0, 300, 0, 24), BackgroundTransparency = 1, Parent = top})
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabsFrame})

local rightBar = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5), Size = UDim2.new(0, 290, 0, 24), BackgroundTransparency = 1, Parent = top})
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = rightBar})

topHint = label({Size = UDim2.fromOffset(176, 24), TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 1, Parent = rightBar})
local unloadBtn = button({Text = "Unload", Size = UDim2.fromOffset(56, 24), LayoutOrder = 2, Parent = rightBar})
local hideBtn = button({Text = "Hide", Size = UDim2.fromOffset(46, 24), LayoutOrder = 3, Parent = rightBar})

if store.win then
    win.x, win.y, win.w, win.h = store.win.x, store.win.y, store.win.w, store.win.h
    applyWin()
else
    resetWin()
end

local function makeHandle(props, edges)
    local h = new("Frame", with({BackgroundColor3 = C.gold, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50, Active = true}, props))
    h.Parent = main
    h.MouseEnter:Connect(function()
        if not dragState then
            h.BackgroundTransparency = 0.55
        end
    end)
    h.MouseLeave:Connect(function()
        if not (dragState and dragState.handle == h) then
            h.BackgroundTransparency = 1
        end
    end)
    h.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragState = {mode = "resize", edges = edges, start = input.Position, x = win.x, y = win.y, w = win.w, h = win.h, handle = h}
        end
    end)
end

makeHandle({Position = UDim2.new(1, -3, 0, 12), Size = UDim2.new(0, 6, 1, -24)}, {r = true})
makeHandle({Position = UDim2.new(0, -3, 0, 12), Size = UDim2.new(0, 6, 1, -24)}, {l = true})
makeHandle({Position = UDim2.new(0, 12, 1, -3), Size = UDim2.new(1, -24, 0, 6)}, {b = true})
makeHandle({Position = UDim2.new(0, 12, 0, -3), Size = UDim2.new(1, -24, 0, 6)}, {t = true})
makeHandle({Position = UDim2.new(0, -3, 0, -3), Size = UDim2.fromOffset(12, 12)}, {l = true, t = true})
makeHandle({Position = UDim2.new(1, -9, 0, -3), Size = UDim2.fromOffset(12, 12)}, {r = true, t = true})
makeHandle({Position = UDim2.new(0, -3, 1, -9), Size = UDim2.fromOffset(12, 12)}, {l = true, b = true})
makeHandle({Position = UDim2.new(1, -9, 1, -9), Size = UDim2.fromOffset(12, 12)}, {r = true, b = true})

local body = new("Frame", {Position = UDim2.new(0, 8, 0, 42), Size = UDim2.new(1, -16, 1, -50), BackgroundTransparency = 1, Parent = main})
local colL = new("Frame", {Size = UDim2.new(0, CFG.LEFT_W, 1, 0), BackgroundTransparency = 1, Parent = body})
local colR = new("Frame", {Position = UDim2.new(0, CFG.LEFT_W + 8, 0, 0), Size = UDim2.new(1, -(CFG.LEFT_W + 8), 1, 0), BackgroundTransparency = 1, Parent = body})
local content = new("Frame", {Size = UDim2.new(1, 0, 1, -38), BackgroundTransparency = 1, Parent = colR})

local statusBox = new("Frame", {Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = colR})
corner(statusBox, 8)
stroke(statusBox, C.gold, 1.2, 0.35)
local statusLbl = label({Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), TextSize = 12, TextColor3 = C.cream, TextWrapped = true, Parent = statusBox})

say = function(msg, col)
    statusLbl.Text = tostring(msg)
    statusLbl.TextColor3 = col or C.cream
end

local pvBox = new("Frame", {Size = UDim2.new(1, 0, 1, -122), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = colL})
corner(pvBox, 8)
stroke(pvBox, C.gold, 1.2, 0.35)

local vp = new("ViewportFrame", {
    Size = UDim2.new(1, -4, 1, -28),
    Position = UDim2.fromOffset(2, 2),
    BackgroundColor3 = Color3.fromRGB(26, 34, 30),
    BorderSizePixel = 0,
    Ambient = Color3.fromRGB(170, 170, 170),
    LightColor = Color3.fromRGB(255, 244, 220),
    LightDirection = Vector3.new(-1, -1, -1),
    Active = true,
    Parent = pvBox,
})
corner(vp, 7)
local world = new("WorldModel", {Parent = vp})
local cam = new("Camera", {FieldOfView = 50, Parent = vp})
vp.CurrentCamera = cam

local captionLbl = label({Position = UDim2.new(0, 6, 1, -24), Size = UDim2.new(1, -12, 0, 22), Text = "Preview", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = pvBox})

setCaption = function(t)
    captionLbl.Text = tostring(t)
end

local controls = new("Frame", {Position = UDim2.new(0, 0, 1, -116), Size = UDim2.new(1, 0, 0, 116), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = colL})
corner(controls, 8)
stroke(controls, C.gold, 1.2, 0.35)

local row1 = new("Frame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 24), BackgroundTransparency = 1, Parent = controls})
label({Size = UDim2.fromOffset(40, 24), Text = "Speed", Parent = row1})
local speedMinus = button({Text = "-", Position = UDim2.fromOffset(42, 0), Size = UDim2.fromOffset(24, 24), Parent = row1})
local speedLbl = label({Position = UDim2.fromOffset(68, 0), Size = UDim2.fromOffset(44, 24), Text = "1.00x", TextXAlignment = Enum.TextXAlignment.Center, Parent = row1})
local speedPlus = button({Text = "+", Position = UDim2.fromOffset(114, 0), Size = UDim2.fromOffset(24, 24), Parent = row1})
local stopBtn = button({Text = "Stop", Position = UDim2.fromOffset(144, 0), Size = UDim2.new(1, -144, 1, 0), Parent = row1})

local row2 = new("Frame", {Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 0, 26), BackgroundTransparency = 1, Parent = controls})
local loopBtn = button({Text = "Loop: ON", Size = UDim2.new(0.5, -2, 1, 0), Parent = row2})
local refreshBtn = button({Text = "Refresh Model", Position = UDim2.new(0.5, 2, 0, 0), Size = UDim2.new(0.5, -2, 1, 0), Parent = row2})

local row3 = new("Frame", {Position = UDim2.fromOffset(8, 68), Size = UDim2.new(1, -16, 0, 26), BackgroundTransparency = 1, Parent = controls})
local camBtn = button({Text = "Reset Camera", Size = UDim2.new(0.5, -2, 1, 0), Parent = row3})
local wheelBtn = button({Text = "Open Wheel (B)", Position = UDim2.new(0.5, 2, 0, 0), Size = UDim2.new(0.5, -2, 1, 0), Parent = row3})

label({Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, 14), Text = "Drag = rotate  |  Scroll = zoom", TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = controls})

local pv = {model = nil, animator = nil, track = nil, speed = store.speed, loop = store.loop, last = nil, center = Vector3.zero, yaw = 0, pitch = -0.1, dist = 9, baseDist = 9}

local function updateCamera()
    cam.CFrame = CFrame.new(pv.center) * CFrame.Angles(0, pv.yaw, 0) * CFrame.Angles(pv.pitch, 0, 0) * CFrame.new(0, 0, pv.dist)
end

local function stopPreview()
    local t = pv.track
    pv.track = nil
    if t then
        pcall(function()
            t:Stop(0.1)
            t:Destroy()
        end)
    end
end

local playPreview

local function playBase()
    local e = store.loadout.idle
    setCaption(e and (e.name .. " \u{2022} Idle") or "Default \u{2022} Idle")
    playPreview(e and e.id or CFG.IDLE, true, true)
end

playPreview = function(animId, looped, isBase)
    if not pv.animator then
        return nil
    end
    stopPreview()
    local a = new("Animation", {AnimationId = animId})
    local ok, tr = pcall(function()
        return pv.animator:LoadAnimation(a)
    end)
    if not ok or not tr then
        return nil
    end
    if looped == nil then
        looped = pv.loop
    end
    if not isBase then
        pv.last = {id = animId, looped = looped}
    end
    tr.Priority = Enum.AnimationPriority.Action4
    tr.Looped = looped
    tr:Play(0.1, 1, pv.speed)
    pv.track = tr
    tr.Stopped:Connect(function()
        if pv.track == tr and alive then
            playBase()
        end
    end)
    return tr
end

buildModel = function()
    stopPreview()
    if pv.model then
        pv.model:Destroy()
        pv.model = nil
    end
    pv.animator = nil
    local char = LP.Character
    if not char then
        say("Waiting for your character...")
        return
    end
    local prev = char.Archivable
    char.Archivable = true
    local ok, clone = pcall(function()
        return char:Clone()
    end)
    char.Archivable = prev
    if not ok or not clone then
        say("Could not clone your character", C.red)
        return
    end
    local hum = clone:FindFirstChildOfClass("Humanoid")
    local root = clone:FindFirstChild("HumanoidRootPart")
    if not hum or not root then
        clone:Destroy()
        say("Character has no Humanoid", C.red)
        return
    end
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ForceField") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored = false
        end
    end
    root.Anchored = true
    hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    clone:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
    clone.Parent = world
    pv.model = clone
    pv.animator = hum:FindFirstChildOfClass("Animator") or new("Animator", {Parent = hum})
    local cf, size = clone:GetBoundingBox()
    pv.center = cf.Position
    pv.baseDist = math.max(size.Y * 1.6, 6)
    pv.dist = pv.baseDist
    pv.yaw = 0
    pv.pitch = -0.1
    updateCamera()
    playBase()
end

vp.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        pvDrag = true
    end
end)

vp.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel then
        pv.dist = math.clamp(pv.dist * (1 - input.Position.Z * 0.1), pv.baseDist * 0.35, pv.baseDist * 2.2)
        updateCamera()
    end
end)

local function setSpeed(v)
    pv.speed = math.clamp(v, 0.25, 3)
    store.speed = pv.speed
    speedLbl.Text = string.format("%.2fx", pv.speed)
    if pv.track then
        pcall(function()
            pv.track:AdjustSpeed(pv.speed)
        end)
    end
    save()
end

local function refreshLoopBtn()
    loopBtn.Text = "Loop: " .. (pv.loop and "ON" or "OFF")
    setActive(loopBtn, pv.loop)
end

speedMinus.MouseButton1Click:Connect(function()
    setSpeed(pv.speed - 0.25)
end)
speedPlus.MouseButton1Click:Connect(function()
    setSpeed(pv.speed + 0.25)
end)
stopBtn.MouseButton1Click:Connect(function()
    stopEmote()
    playBase()
    say("Stopped")
end)
loopBtn.MouseButton1Click:Connect(function()
    pv.loop = not pv.loop
    store.loop = pv.loop
    refreshLoopBtn()
    if pv.track and not pv.track.IsPlaying == false then
        pv.track.Looped = pv.loop
    end
    save()
end)
camBtn.MouseButton1Click:Connect(function()
    pv.yaw = 0
    pv.pitch = -0.1
    pv.dist = pv.baseDist
    updateCamera()
end)
refreshBtn.MouseButton1Click:Connect(function()
    buildModel()
    say("Preview model refreshed")
end)

bind(UserInputService.InputChanged, function(input)
    local t = input.UserInputType
    if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then
        return
    end
    if dragState then
        local d = input.Position - dragState.start
        local s = dragState
        if s.mode == "move" then
            win.x = s.x + d.X
            win.y = s.y + d.Y
            applyWin()
        else
            local e = s.edges
            local mw, mh = minSize()
            local nx, ny, nw, nh = s.x, s.y, s.w, s.h
            if e.r then
                nw = math.max(mw, s.w + d.X)
            end
            if e.b then
                nh = math.max(mh, s.h + d.Y)
            end
            if e.l then
                nw = math.max(mw, s.w - d.X)
                nx = s.x + (s.w - nw)
            end
            if e.t then
                nh = math.max(mh, s.h - d.Y)
                ny = s.y + (s.h - nh)
            end
            win.x, win.y, win.w, win.h = nx, ny, nw, nh
            applyWin()
        end
    elseif pvDrag and pv.model then
        pv.yaw = pv.yaw - input.Delta.X * 0.012
        pv.pitch = math.clamp(pv.pitch - input.Delta.Y * 0.008, -1.2, 1.2)
        updateCamera()
    end
end)

bind(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragState then
            local s = dragState
            dragState = nil
            if s.handle then
                s.handle.BackgroundTransparency = 1
            end
            if win.x ~= s.x or win.y ~= s.y or win.w ~= s.w or win.h ~= s.h then
                persistWin()
            end
        end
        pvDrag = false
    end
end)

local pages = {}
local tabButtons = {}
local TAB_NAMES = {"Emotes", "Animations", "Inventory", "Settings"}
local TAB_W = {Emotes = 64, Animations = 84, Inventory = 72, Settings = 68}
local KIND_BY_TAB = {Emotes = "emotes", Animations = "anims"}

local function newPage(name, scroll)
    local p
    if scroll then
        p = new("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = C.gold,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false,
            Parent = content,
        })
        corner(p, 8)
        stroke(p, C.gold, 1.2, 0.35)
        pad(p, 10, 8, 10, 8)
        new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = p})
    else
        p = new("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, Parent = content})
    end
    pages[name] = p
    return p
end

for i, name in ipairs(TAB_NAMES) do
    local b = button({Text = name, Size = UDim2.fromOffset(TAB_W[name], 24), LayoutOrder = i, Parent = tabsFrame})
    b.MouseButton1Click:Connect(function()
        setTab(name)
    end)
    tabButtons[name] = b
end

newPage("Emotes", false)
newPage("Animations", false)
newPage("Inventory", true)
newPage("Settings", true)

local SORTS = {{"Relevance", 0}, {"Favorited", 1}, {"Bestselling", 2}, {"Newest", 3}}

local function newSearch()
    return {items = {}, cursor = nil, keyword = "", source = "catalog", page = 1, loading = false, failed = false, exhausted = false, token = 0, sortIdx = 1, started = false, noSub = false}
end

local S = {emotes = newSearch(), anims = newSearch()}
local browseUI = {}

local function refreshBrowse(kind)
    local u = browseUI[kind]
    if u then
        u.refresh()
    end
end

local function buildPath(sub, st)
    local p = "/v1/search/items/details?Category=" .. CFG.CATEGORY .. "&Limit=30&SortType=" .. SORTS[st.sortIdx][2]
    if sub then
        p = p .. "&Subcategory=" .. sub
    end
    if st.keyword ~= "" then
        p = p .. "&Keyword=" .. HttpService:UrlEncode(st.keyword)
    end
    if st.cursor then
        p = p .. "&cursor=" .. HttpService:UrlEncode(st.cursor)
    end
    return p
end

local function fetchBatch(kind, st)
    local sub = kind == "emotes" and CFG.EMOTE_SUB or CFG.BUNDLE_SUB
    if kind == "anims" and st.noSub then
        sub = nil
    end
    local d = catalogJson(buildPath(sub, st))
    if not d and sub and kind == "anims" then
        st.noSub = true
        d = catalogJson(buildPath(nil, st))
    end
    return d
end

local function lookupId(kind, id)
    if kind == "anims" then
        local d = catalogJson("/v1/bundles/" .. id .. "/details")
        if d and d.id then
            return {id = idStr(d.id), name = tostring(d.name or ("Bundle " .. id)), creator = d.creator and d.creator.name, thumb = thumbUrl(d.id, true)}
        end
        return nil
    end
    local d = apiJson("economy", "/v2/assets/" .. id .. "/details")
    if d and d.AssetId then
        return {id = idStr(d.AssetId), name = tostring(d.Name or id), creator = d.Creator and d.Creator.Name, thumb = thumbUrl(d.AssetId)}
    end
    return {id = id, name = "Asset " .. id, thumb = thumbUrl(id)}
end

local function runSearch(kind, reset)
    local st = S[kind]
    if st.source ~= "catalog" then
        refreshBrowse(kind)
        return
    end
    if reset then
        st.items = {}
        st.cursor = nil
        st.exhausted = false
        st.page = 1
    end
    st.token += 1
    local tok = st.token
    st.loading = true
    st.failed = false
    refreshBrowse(kind)
    task.spawn(function()
        if reset and st.keyword:match("^%d%d%d%d%d+$") then
            local it = lookupId(kind, st.keyword)
            if tok ~= st.token then
                return
            end
            if it then
                st.items = {it}
                st.exhausted = true
                st.loading = false
                refreshBrowse(kind)
                return
            end
        end
        local need = st.page * CFG.PER_PAGE
        local tries = 0
        while #st.items < need and not st.exhausted and tries < 6 do
            tries += 1
            local d = fetchBatch(kind, st)
            if tok ~= st.token then
                return
            end
            if not d or type(d.data) ~= "table" then
                st.exhausted = true
                st.failed = #st.items == 0
                break
            end
            for _, it in ipairs(d.data) do
                local isBundle = it.itemType == "Bundle"
                if (kind == "anims") == isBundle then
                    st.items[#st.items + 1] = {
                        id = idStr(it.id),
                        name = tostring(it.name or "Unknown"),
                        creator = it.creatorName,
                        thumb = thumbUrl(it.id, isBundle),
                    }
                end
            end
            st.cursor = d.nextPageCursor
            if not st.cursor then
                st.exhausted = true
            end
        end
        if tok ~= st.token then
            return
        end
        if st.page > 1 and #st.items <= (st.page - 1) * CFG.PER_PAGE then
            st.page -= 1
        end
        st.loading = false
        refreshBrowse(kind)
    end)
end

local function getList(kind)
    local st = S[kind]
    if st.source == "catalog" then
        return st.items
    end
    local src = kind == "emotes" and BUILTIN or PACK_ITEMS
    local kw = st.keyword:lower()
    if kw == "" then
        return src
    end
    local out = {}
    for _, it in ipairs(src) do
        if it.name:lower():find(kw, 1, true) then
            out[#out + 1] = it
        end
    end
    return out
end

local function findFree(p0, s0)
    local total = #store.pages * CFG.SLOTS
    for k = 1, total do
        local idx = ((p0 - 1) * CFG.SLOTS + (s0 - 1) + k) % total
        local p = math.floor(idx / CFG.SLOTS) + 1
        local s = idx % CFG.SLOTS + 1
        if not store.pages[p][s] then
            return p, s
        end
    end
end

local function addToWheel(item)
    local entry = {id = idStr(item.id), name = item.name, direct = item.direct == true}
    local pi, si = store.page, store.slot
    if store.pages[pi][si] then
        local fp, fs = findFree(pi, si)
        if fp then
            pi, si = fp, fs
        elseif #store.pages < CFG.MAX_PAGES then
            store.pages[#store.pages + 1] = {}
            pi, si = #store.pages, 1
        end
    end
    store.pages[pi][si] = entry
    store.page, store.slot = pi, si
    local np, ns = findFree(pi, si)
    if np then
        store.page, store.slot = np, ns
    end
    save()
    refreshInventory()
    say(string.format("Added %s to page %d, slot %d", item.name, pi, si), C.green)
end

local function afterLoadoutChange(msg)
    save()
    refreshInventory()
    if store.auto then
        applyLoadout()
    end
    say(msg, C.green)
end

local function fitGrid(grid, layout)
    local w = grid.AbsoluteSize.X - 12 - 4
    if w <= 0 then
        return
    end
    local cols = math.max(2, math.floor((w + 6) / 80))
    local cw = math.floor((w - (cols - 1) * 6) / cols)
    layout.CellSize = UDim2.fromOffset(cw, cw + 20)
end

local function buildBrowse(kind, parent)
    local isEmote = kind == "emotes"
    local st = S[kind]
    local ui = {cells = {}, selTok = 0, sel = nil, states = nil, state = nil, stateBtns = {}}
    browseUI[kind] = ui

    local searchRow = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = parent})
    local box = new("TextBox", {
        Size = UDim2.new(1, -176, 1, 0),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        TextColor3 = C.cream,
        PlaceholderText = isEmote and "Search emotes or paste an Asset ID..." or "Search animation bundles or paste a Bundle ID...",
        PlaceholderColor3 = C.dim,
        Text = "",
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClipsDescendants = true,
        Parent = searchRow,
    })
    corner(box, 6)
    stroke(box, C.gold, 1, 0.7)
    pad(box, 10, 0, 10, 0)
    local goBtn = button({Text = "Search", Position = UDim2.new(1, -170, 0, 0), Size = UDim2.new(0, 64, 1, 0), Parent = searchRow})
    local sortBtn = button({Text = SORTS[st.sortIdx][1], Position = UDim2.new(1, -100, 0, 0), Size = UDim2.new(0, 100, 1, 0), Parent = searchRow})

    local modeRow = new("Frame", {Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = parent})
    local catBtn = button({Text = isEmote and "Emote Catalog" or "Bundle Catalog", Size = UDim2.fromOffset(122, 26), Parent = modeRow})
    local biBtn = button({Text = isEmote and "Built-in Emotes" or "Built-in Packs", Position = UDim2.fromOffset(128, 0), Size = UDim2.fromOffset(112, 26), Parent = modeRow})
    label({Position = UDim2.fromOffset(248, 0), Size = UDim2.new(1, -248, 1, 0), Text = isEmote and "paste an asset ID to look it up" or "bundle = idle/walk/run/etc, pick per state", TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = modeRow})

    local grid = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, -(CFG.DETAIL_W + 8), 1, -94),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = C.gold,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        Parent = parent,
    })
    corner(grid, 8)
    stroke(grid, C.gold, 1.2, 0.35)
    pad(grid, 6, 6, 6, 6)
    local gridLayout = new("UIGridLayout", {CellSize = UDim2.fromOffset(76, 96), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid})
    grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        fitGrid(grid, gridLayout)
    end)
    fitGrid(grid, gridLayout)
    local msg = label({Size = UDim2.new(1, 0, 0, 40), Text = "", TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = C.dim, Visible = false, Parent = grid})

    local pager = new("Frame", {Position = UDim2.new(0, 0, 1, -24), Size = UDim2.new(1, -(CFG.DETAIL_W + 8), 0, 24), BackgroundTransparency = 1, Parent = parent})
    local prevBtn = button({Text = "<", Size = UDim2.fromOffset(36, 24), Parent = pager})
    local nextBtn = button({Text = ">", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(36, 24), Parent = pager})
    local pageLbl = label({Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -80, 1, 0), Text = "Page 1", TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = pager})

    local detail = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 66), Size = UDim2.new(0, CFG.DETAIL_W, 1, -66), BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = parent})
    corner(detail, 8)
    stroke(detail, C.gold, 1.2, 0.35)
    local nameLbl = label({Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 46), Text = "Select an item", Font = CFG.TITLE_FONT, TextSize = 22, TextColor3 = C.cream, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = detail})
    local info = label({Position = UDim2.fromOffset(8, 56), Size = UDim2.new(1, -16, 0, 16), TextSize = 11, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = detail})
    local byLbl = label({Position = UDim2.fromOffset(8, 74), Size = UDim2.new(1, -16, 0, 14), TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = detail})

    local stateRow
    if not isEmote then
        stateRow = new("Frame", {Position = UDim2.new(0, 8, 1, -148), Size = UDim2.new(1, -16, 0, 48), BackgroundTransparency = 1, Parent = detail})
        new("UIGridLayout", {CellSize = UDim2.new(0.25, -3, 0, 22), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = stateRow})
    end

    local actions = new("Frame", {Position = UDim2.new(0, 8, 1, -94), Size = UDim2.new(1, -16, 0, 86), BackgroundTransparency = 1, Parent = detail})
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = actions})

    local addBtn, playBtn, copyBtn, addStateBtn
    if isEmote then
        addBtn = button({Text = "+ Add to Wheel", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Parent = actions})
        playBtn = button({Text = "Play on me", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 2, Parent = actions})
        copyBtn = button({Text = "Copy ID", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 3, Parent = actions})
    else
        addBtn = button({Text = "+ Add whole bundle", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Parent = actions})
        addStateBtn = button({Text = "+ Add state only", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 2, Parent = actions})
        copyBtn = button({Text = "Copy Bundle ID", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 3, Parent = actions})
    end
    setActive(addBtn, true)

    ui.refreshAdd = function()
        if isEmote then
            addBtn.Text = string.format("+ Add to Wheel (P%d S%d)", store.page, store.slot)
        end
    end
    ui.refreshAdd()

    local function setInfo(extra)
        local item = ui.sel
        if not item then
            info.Text = ""
            return
        end
        local base
        if item.pack then
            base = "Built-in pack"
        elseif item.direct then
            base = "ID " .. item.id
        else
            base = (isEmote and "ID " or "Bundle ") .. item.id
        end
        info.Text = extra and (base .. "  \u{2022}  " .. extra) or base
    end

    local function highlight()
        for it, c in pairs(ui.cells) do
            c.stroke.Color = it == ui.sel and C.cream or C.gold
            c.stroke.Transparency = it == ui.sel and 0 or 0.8
        end
    end

    local function refreshStates()
        if isEmote then
            return
        end
        for _, def in ipairs(STATES) do
            local b = ui.stateBtns[def.key]
            local avail = ui.states and ui.states[def.key]
            b.TextTransparency = avail and 0 or 0.55
            setActive(b, avail and ui.state == def.key)
        end
        local def = ui.state and STATE_BY_KEY[ui.state]
        addStateBtn.Text = "+ Add " .. (def and def.label or "state") .. " only"
    end

    local function trackLength(tr, token, cb)
        task.spawn(function()
            local t0 = os.clock()
            while tr.Length == 0 and os.clock() - t0 < 4 and ui.selTok == token do
                task.wait(0.1)
            end
            if ui.selTok == token and tr.Length > 0 then
                cb(tr.Length)
            end
        end)
    end

    local function previewState(key, token)
        local def = STATE_BY_KEY[key]
        local tr = playPreview(ui.states[key].id, true)
        setCaption(ui.sel.name .. " \u{2022} " .. def.label)
        if tr then
            trackLength(tr, token, function(len)
                setInfo(string.format("%s %.2fs", def.label, len))
            end)
        end
    end

    if not isEmote then
        for i, def in ipairs(STATES) do
            local b = button({Text = def.label, TextSize = 10, LayoutOrder = i, Parent = stateRow})
            ui.stateBtns[def.key] = b
            b.MouseButton1Click:Connect(function()
                if not ui.states or not ui.states[def.key] then
                    return
                end
                ui.state = def.key
                refreshStates()
                previewState(def.key, ui.selTok)
                say("Previewing " .. def.label)
            end)
        end
        refreshStates()
    end

    ui.select = function(item)
        ui.sel = item
        highlight()
        nameLbl.Text = item.name
        byLbl.Text = item.creator and ("by " .. item.creator) or ""
        setInfo()
        ui.selTok += 1
        local token = ui.selTok
        if isEmote then
            task.spawn(function()
                say("Loading preview...")
                local animId = resolveEmote(item)
                if ui.selTok ~= token then
                    return
                end
                local tr = playPreview(animId)
                if not tr then
                    say("Could not load this animation", C.red)
                    return
                end
                setCaption(item.name)
                say("Previewing " .. item.name)
                trackLength(tr, token, function(len)
                    setInfo(string.format("%.2fs", len))
                end)
            end)
        else
            ui.states = nil
            ui.state = nil
            refreshStates()
            task.spawn(function()
                local states = item.states
                if not states then
                    say("Resolving bundle...")
                    states = resolveBundle(item)
                end
                if ui.selTok ~= token then
                    return
                end
                if not states or not next(states) then
                    say("Could not resolve this bundle. Your executor needs GetObjects and HTTP support.", C.red)
                    return
                end
                ui.states = states
                for _, def in ipairs(STATES) do
                    if states[def.key] then
                        ui.state = def.key
                        break
                    end
                end
                refreshStates()
                if ui.state then
                    previewState(ui.state, token)
                    say("Previewing " .. item.name)
                end
            end)
        end
    end

    ui.refresh = function()
        for _, c in ipairs(grid:GetChildren()) do
            if c:IsA("GuiButton") then
                c:Destroy()
            end
        end
        ui.cells = {}
        local list = getList(kind)
        local first = (st.page - 1) * CFG.PER_PAGE + 1
        local last = math.min(#list, first + CFG.PER_PAGE - 1)
        for i = first, last do
            local item = list[i]
            local cell = new("TextButton", {BackgroundColor3 = C.panel2, AutoButtonColor = false, Text = "", BorderSizePixel = 0, LayoutOrder = i, Parent = grid})
            corner(cell, 6)
            local sk = stroke(cell, item == ui.sel and C.cream or C.gold, 1.5, item == ui.sel and 0 or 0.8)
            if item.thumb then
                new("ImageLabel", {BackgroundTransparency = 1, Image = item.thumb, Position = UDim2.fromOffset(4, 3), Size = UDim2.new(1, -8, 1, -30), ScaleType = Enum.ScaleType.Fit, Parent = cell})
                label({Position = UDim2.new(0, 3, 1, -26), Size = UDim2.new(1, -6, 0, 24), Text = item.name, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = cell})
            else
                label({Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), Text = item.name, TextSize = 12, Font = Enum.Font.GothamMedium, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, Parent = cell})
            end
            ui.cells[item] = {cell = cell, stroke = sk}
            cell.MouseButton1Click:Connect(function()
                ui.select(item)
            end)
        end
        msg.Visible = last < first
        if st.loading then
            msg.Text = "Loading..."
        elseif st.failed then
            msg.Text = "Request failed. Check your executor's HTTP support."
        else
            msg.Text = "No results"
        end
        local more = st.source == "catalog" and not st.exhausted
        pageLbl.Text = string.format("Page %d  \u{2022}  %d items%s", st.page, #list, more and "  \u{2022}  more +" or "")
        grid.CanvasPosition = Vector2.new(0, 0)
        setActive(catBtn, st.source == "catalog")
        setActive(biBtn, st.source ~= "catalog")
        sortBtn.TextTransparency = st.source == "catalog" and 0 or 0.55
    end

    local function doSearch()
        st.keyword = box.Text
        st.page = 1
        if st.source == "catalog" then
            runSearch(kind, true)
        else
            ui.refresh()
        end
    end

    local function setSource(src)
        if st.source == src then
            return
        end
        st.source = src
        st.page = 1
        if src == "catalog" and not st.started then
            st.started = true
            runSearch(kind, true)
        else
            ui.refresh()
        end
    end

    goBtn.MouseButton1Click:Connect(doSearch)
    box.FocusLost:Connect(function(enter)
        if enter then
            doSearch()
        end
    end)
    sortBtn.MouseButton1Click:Connect(function()
        if st.source ~= "catalog" then
            return
        end
        st.sortIdx = st.sortIdx % #SORTS + 1
        sortBtn.Text = SORTS[st.sortIdx][1]
        runSearch(kind, true)
    end)
    catBtn.MouseButton1Click:Connect(function()
        setSource("catalog")
    end)
    biBtn.MouseButton1Click:Connect(function()
        setSource("builtin")
    end)
    prevBtn.MouseButton1Click:Connect(function()
        if st.page > 1 then
            st.page -= 1
            ui.refresh()
        end
    end)
    nextBtn.MouseButton1Click:Connect(function()
        local list = getList(kind)
        if #list > st.page * CFG.PER_PAGE then
            st.page += 1
            ui.refresh()
        elseif st.source == "catalog" and not st.exhausted and not st.loading then
            st.page += 1
            runSearch(kind, false)
        end
    end)

    copyBtn.MouseButton1Click:Connect(function()
        if ui.sel then
            say(copy(numOf(ui.sel.id) or ui.sel.id) and "Copied ID" or "Clipboard not supported", C.green)
        end
    end)

    if isEmote then
        addBtn.MouseButton1Click:Connect(function()
            if not ui.sel then
                say("Select an emote first")
                return
            end
            addToWheel(ui.sel)
        end)
        playBtn.MouseButton1Click:Connect(function()
            if ui.sel then
                playEmote(ui.sel)
            else
                say("Select an emote first")
            end
        end)
    else
        addBtn.MouseButton1Click:Connect(function()
            if not ui.sel or not ui.states then
                say("Select a bundle first")
                return
            end
            local n = 0
            for _, def in ipairs(STATES) do
                local e = ui.states[def.key]
                if e then
                    store.loadout[def.key] = {id = e.id, id2 = e.id2, name = ui.sel.name}
                    n += 1
                end
            end
            afterLoadoutChange(string.format("Bundle '%s' added to Loadout (%d states). Check the Inventory tab.", ui.sel.name, n))
        end)
        addStateBtn.MouseButton1Click:Connect(function()
            if not ui.sel or not ui.states or not ui.state or not ui.states[ui.state] then
                say("Select a bundle and a state first")
                return
            end
            local e = ui.states[ui.state]
            store.loadout[ui.state] = {id = e.id, id2 = e.id2, name = ui.sel.name}
            afterLoadoutChange(string.format("%s set from '%s'", STATE_BY_KEY[ui.state].label, ui.sel.name))
        end)
    end

    ui.refresh()
end

buildBrowse("emotes", pages.Emotes)
buildBrowse("anims", pages.Animations)

local function makeSlot(parent, i, props)
    local b = new("TextButton", with({BackgroundColor3 = C.panel2, AutoButtonColor = false, Text = "", BorderSizePixel = 0}, props))
    b.Parent = parent
    corner(b, 8)
    local s = stroke(b, C.gold, 1.5, 0.8)
    local thumb = new("ImageLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.5, -22, 0, 4), Size = UDim2.fromOffset(44, 44), ScaleType = Enum.ScaleType.Fit, Parent = b})
    local glyph = label({Position = UDim2.new(0.5, -22, 0, 4), Size = UDim2.fromOffset(44, 44), TextSize = 22, Font = Enum.Font.GothamBold, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Center, Parent = b})
    local nm = label({Position = UDim2.new(0, 3, 1, -26), Size = UDim2.new(1, -6, 0, 24), TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = b})
    label({Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(14, 14), Text = tostring(i), TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = C.gold, Parent = b})
    return {btn = b, stroke = s, thumb = thumb, glyph = glyph, name = nm}
end

local function fillSlot(s, e)
    s.name.Text = e and e.name or "Empty"
    s.name.TextColor3 = e and C.cream or C.dim
    if e and not e.direct then
        s.thumb.Image = thumbUrl(e.id)
        s.thumb.Visible = true
        s.glyph.Text = ""
    else
        s.thumb.Image = ""
        s.thumb.Visible = false
        s.glyph.Text = e and string.upper(string.sub(e.name, 1, 1)) or "+"
    end
end

local function previewEntry(e)
    task.spawn(function()
        local id = resolveEmote(e)
        playPreview(id)
        setCaption(e.name)
        say("Previewing " .. e.name)
    end)
end

local inv = pages.Inventory

local function sectionHeader(parent, text, order)
    local h = new("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = order, Parent = parent})
    label({Size = UDim2.new(0, 150, 1, 0), Text = text, Font = CFG.TITLE_FONT, TextSize = 20, TextColor3 = C.gold, Parent = h})
    local bar = new("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Parent = h})
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = bar})
    return h, bar
end

local _, wheelBar = sectionHeader(inv, "Emote Wheel", 1)
local pPrev = button({Text = "<", Size = UDim2.fromOffset(24, 22), LayoutOrder = 1, Parent = wheelBar})
local invPageLbl = label({Size = UDim2.fromOffset(40, 22), Text = "1/1", TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2, Parent = wheelBar})
local pNext = button({Text = ">", Size = UDim2.fromOffset(24, 22), LayoutOrder = 3, Parent = wheelBar})
local pAdd = button({Text = "+ Page", Size = UDim2.fromOffset(50, 22), LayoutOrder = 4, Parent = wheelBar})
local pDel = button({Text = "Delete", Size = UDim2.fromOffset(48, 22), LayoutOrder = 5, Parent = wheelBar})

local slotsFrame = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = inv})
new("UIGridLayout", {CellSize = UDim2.fromOffset(98, 78), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = slotsFrame})

local invSlots = {}
for i = 1, CFG.SLOTS do
    local s = makeSlot(slotsFrame, i, {LayoutOrder = i})
    invSlots[i] = s
    s.btn.MouseButton1Click:Connect(function()
        store.slot = i
        save()
        refreshInventory()
        local e = store.pages[store.page][i]
        if e then
            previewEntry(e)
        end
    end)
end

local slotActions = new("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 3, Parent = inv})
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = slotActions})
local slotPlay = button({Text = "Play on me", Size = UDim2.new(0.3333, -3, 1, 0), LayoutOrder = 1, Parent = slotActions})
local slotRemove = button({Text = "Remove slot", Size = UDim2.new(0.3333, -3, 1, 0), LayoutOrder = 2, Parent = slotActions})
local slotClear = button({Text = "Clear page", Size = UDim2.new(0.3333, -3, 1, 0), LayoutOrder = 3, Parent = slotActions})

local _, loadBar = sectionHeader(inv, "Animation Loadout", 4)
local applyBtn = button({Text = "Apply", Size = UDim2.fromOffset(52, 22), LayoutOrder = 1, Parent = loadBar})
local resetBtn = button({Text = "Reset all", Size = UDim2.fromOffset(64, 22), LayoutOrder = 2, Parent = loadBar})

local rowsFrame = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 5, Parent = inv})
new("UIGridLayout", {CellSize = UDim2.new(0.5, -3, 0, 28), CellPadding = UDim2.fromOffset(6, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = rowsFrame})

local loadRows = {}
for i, def in ipairs(STATES) do
    local row = new("TextButton", {BackgroundColor3 = C.panel2, AutoButtonColor = false, Text = "", BorderSizePixel = 0, LayoutOrder = i, Parent = rowsFrame})
    corner(row, 5)
    stroke(row, C.gold, 1, 0.8)
    label({Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(44, 28), Text = def.label, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.gold, Parent = row})
    local nm = label({Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -84, 1, 0), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row})
    local x = button({Text = "x", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.bg, TextColor3 = C.red, Parent = row})
    loadRows[def.key] = {name = nm}
    row.MouseButton1Click:Connect(function()
        local e = store.loadout[def.key]
        if e then
            playPreview(e.id, true)
            setCaption(e.name .. " \u{2022} " .. def.label)
            say("Previewing " .. def.label .. " from " .. e.name)
        end
    end)
    x.MouseButton1Click:Connect(function()
        if not store.loadout[def.key] then
            return
        end
        store.loadout[def.key] = nil
        save()
        refreshInventory()
        applyLoadout({[def.key] = DEFAULT_STATES[def.key]})
        say("Cleared " .. def.label, C.green)
    end)
end

local function changePage(d)
    local n = #store.pages
    store.page = (store.page - 1 + d) % n + 1
    save()
    refreshInventory()
end

pPrev.MouseButton1Click:Connect(function()
    changePage(-1)
end)
pNext.MouseButton1Click:Connect(function()
    changePage(1)
end)
pAdd.MouseButton1Click:Connect(function()
    if #store.pages >= CFG.MAX_PAGES then
        say("Page limit reached (" .. CFG.MAX_PAGES .. ")", C.red)
        return
    end
    store.pages[#store.pages + 1] = {}
    store.page = #store.pages
    store.slot = 1
    save()
    refreshInventory()
end)
confirmClick(pDel, function()
    if #store.pages <= 1 then
        store.pages[1] = {}
    else
        table.remove(store.pages, store.page)
        store.page = math.clamp(store.page, 1, #store.pages)
    end
    store.slot = 1
    save()
    refreshInventory()
    say("Page deleted", C.green)
end)

slotPlay.MouseButton1Click:Connect(function()
    local e = store.pages[store.page][store.slot]
    if e then
        playEmote(e)
    else
        say("This slot is empty")
    end
end)
slotRemove.MouseButton1Click:Connect(function()
    if store.pages[store.page][store.slot] then
        store.pages[store.page][store.slot] = nil
        save()
        refreshInventory()
        say("Slot cleared", C.green)
    end
end)
confirmClick(slotClear, function()
    store.pages[store.page] = {}
    save()
    refreshInventory()
    say("Page cleared", C.green)
end)

applyBtn.MouseButton1Click:Connect(function()
    if next(store.loadout) then
        applyLoadout()
        say("Loadout applied", C.green)
    else
        say("Your loadout is empty")
    end
end)
confirmClick(resetBtn, function()
    store.loadout = {}
    save()
    refreshInventory()
    applyLoadout(DEFAULT_STATES)
    say("Loadout reset to default", C.green)
end)

refreshInventory = function()
    local pg = store.pages[store.page]
    invPageLbl.Text = string.format("%d/%d", store.page, #store.pages)
    for i = 1, CFG.SLOTS do
        fillSlot(invSlots[i], pg[i])
        invSlots[i].stroke.Transparency = i == store.slot and 0 or 0.8
    end
    for _, def in ipairs(STATES) do
        local e = store.loadout[def.key]
        local r = loadRows[def.key]
        r.name.Text = e and e.name or "Default"
        r.name.TextColor3 = e and C.cream or C.dim
    end
    for _, u in pairs(browseUI) do
        u.refreshAdd()
    end
    refreshWheel()
end

local set = pages.Settings
local listening = nil
local keyBtns = {}
local toggleBtns = {}

local function settingRow(order, text, btnWidth)
    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.panel2, BorderSizePixel = 0, LayoutOrder = order, Parent = set})
    corner(row, 5)
    label({Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -(btnWidth + 16), 1, 0), Text = text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row})
    local b = button({AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(btnWidth, 22), BackgroundColor3 = C.bg, Parent = row})
    return b
end

sectionHeader(set, "Keybinds", 1)
local keyDefs = {
    {"toggle", "Toggle GUI"},
    {"wheel", "Open emote wheel"},
    {"prev", "Wheel previous page"},
    {"next", "Wheel next page"},
}
for i, def in ipairs(keyDefs) do
    local b = settingRow(1 + i, def[2], 110)
    keyBtns[def[1]] = b
    b.MouseButton1Click:Connect(function()
        listening = def[1]
        refreshKeys()
    end)
end

sectionHeader(set, "Behavior", 6)
local toggleDefs = {
    {"auto", "Auto-apply loadout on spawn"},
    {"enforce", "Enforce loadout (re-apply if the game resets it)"},
    {"closeOnPlay", "Close wheel after playing an emote"},
    {"stopOnMove", "Stop emote when moving"},
}
for i, def in ipairs(toggleDefs) do
    local b = settingRow(6 + i, def[2], 60)
    toggleBtns[def[1]] = b
    b.MouseButton1Click:Connect(function()
        store[def[1]] = not store[def[1]]
        save()
        refreshToggles()
        if def[1] == "auto" and store.auto and next(store.loadout) then
            applyLoadout()
        end
    end)
end

sectionHeader(set, "Window & Data", 11)
local resetWinBtn = settingRow(12, "Reset window size and position", 80)
resetWinBtn.Text = "Reset"
local resetKeysBtn = settingRow(13, "Restore default keybinds", 80)
resetKeysBtn.Text = "Restore"
label({
    Size = UDim2.new(1, 0, 0, 30),
    LayoutOrder = 14,
    TextSize = 11,
    TextColor3 = C.dim,
    TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = canFile and ("Auto-save is on (" .. CFG.SAVE_FILE .. "). Your wheel, loadout and settings persist across respawn, rejoin and re-execute.") or "Auto-save is unavailable: your executor does not support file functions.",
    Parent = set,
})

resetWinBtn.MouseButton1Click:Connect(function()
    resetWin()
    persistWin()
    say("Window reset", C.green)
end)
resetKeysBtn.MouseButton1Click:Connect(function()
    for k, v in pairs(DEFAULT_KEYS) do
        store.keys[k] = v
    end
    listening = nil
    save()
    refreshKeys()
    say("Keybinds restored", C.green)
end)

refreshToggles = function()
    for k, b in pairs(toggleBtns) do
        b.Text = store[k] and "On" or "Off"
        b.TextColor3 = store[k] and C.green or C.red
    end
end

local wheelGui = new("ScreenGui", {
    Name = "EmoteStudioWheel",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 1000,
    Enabled = false,
})
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(wheelGui)
    end
end)
wheelGui.Parent = guiParent()

local wheelRoot = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(330, 330), BackgroundTransparency = 1, Parent = wheelGui})
local wheelBg = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(326, 326), BackgroundColor3 = C.bg, BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = wheelRoot})
corner(wheelBg, 163)
stroke(wheelBg, C.gold, 1.5, 0.4)

local hub = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(116, 64), BackgroundTransparency = 1, Parent = wheelRoot})
local wPrev = button({Text = "<", Size = UDim2.fromOffset(24, 22), Parent = hub})
local wheelPageLbl = label({Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -52, 0, 22), Text = "1/1", TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextColor3 = C.gold, Parent = hub})
local wNext = button({Text = ">", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(24, 22), Parent = hub})
local wheelHint = label({Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 34), TextSize = 10, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = hub})

local wheelSlots = {}
local WHEEL_R = 112

local function playWheelSlot(i)
    local e = store.pages[store.page][i]
    if not e then
        return
    end
    playEmote(e)
    if store.closeOnPlay then
        wheelGui.Enabled = false
    end
end

for i = 1, CFG.SLOTS do
    local ang = (i - 1) / CFG.SLOTS * math.pi * 2 - math.pi / 2
    local s = makeSlot(wheelRoot, i, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, math.cos(ang) * WHEEL_R, 0.5, math.sin(ang) * WHEEL_R),
        Size = UDim2.fromOffset(76, 76),
    })
    wheelSlots[i] = s
    s.btn.MouseButton1Click:Connect(function()
        playWheelSlot(i)
    end)
end

refreshWheel = function()
    local pg = store.pages[store.page]
    for i = 1, CFG.SLOTS do
        fillSlot(wheelSlots[i], pg[i])
        wheelSlots[i].stroke.Transparency = pg[i] and 0.4 or 0.85
    end
    wheelPageLbl.Text = string.format("%d/%d", store.page, #store.pages)
end

local function toggleWheel()
    wheelGui.Enabled = not wheelGui.Enabled
    if wheelGui.Enabled then
        refreshWheel()
    end
end

wPrev.MouseButton1Click:Connect(function()
    changePage(-1)
end)
wNext.MouseButton1Click:Connect(function()
    changePage(1)
end)
wheelBtn.MouseButton1Click:Connect(toggleWheel)

refreshKeys = function()
    for id, b in pairs(keyBtns) do
        if listening == id then
            b.Text = "Press a key..."
            b.TextColor3 = C.gold
        else
            b.Text = store.keys[id]
            b.TextColor3 = C.cream
        end
    end
    wheelBtn.Text = "Open Wheel (" .. store.keys.wheel .. ")"
    topHint.Text = store.keys.toggle .. " = hide  |  " .. store.keys.wheel .. " = emote wheel"
    wheelHint.Text = string.format("%s / %s: page\n1-8: play", store.keys.prev, store.keys.next)
end

setVisible = function(v)
    gui.Enabled = v
    if not v then
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "Emote Studio",
                Text = "Hidden. Press " .. store.keys.toggle .. " to show it again.",
                Duration = 4,
            })
        end)
    end
end

setTab = function(name)
    if not pages[name] then
        name = "Emotes"
    end
    store.tab = name
    for n, p in pairs(pages) do
        p.Visible = n == name
    end
    for n, b in pairs(tabButtons) do
        setActive(b, n == name)
    end
    local kind = KIND_BY_TAB[name]
    if kind and not S[kind].started then
        S[kind].started = true
        runSearch(kind, true)
    end
    save()
end

hideBtn.MouseButton1Click:Connect(function()
    setVisible(false)
end)

local function cleanup()
    saveNow()
    alive = false
    for _, c in ipairs(conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    stopEmote()
    pcall(function()
        gui:Destroy()
    end)
    pcall(function()
        wheelGui:Destroy()
    end)
    genv.__EmoteStudioCleanup = nil
end

genv.__EmoteStudioCleanup = cleanup

unloadBtn.MouseButton1Click:Connect(cleanup)

local KEYNUM = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four] = 4,
    [Enum.KeyCode.Five] = 5,
    [Enum.KeyCode.Six] = 6,
    [Enum.KeyCode.Seven] = 7,
    [Enum.KeyCode.Eight] = 8,
    [Enum.KeyCode.KeypadOne] = 1,
    [Enum.KeyCode.KeypadTwo] = 2,
    [Enum.KeyCode.KeypadThree] = 3,
    [Enum.KeyCode.KeypadFour] = 4,
    [Enum.KeyCode.KeypadFive] = 5,
    [Enum.KeyCode.KeypadSix] = 6,
    [Enum.KeyCode.KeypadSeven] = 7,
    [Enum.KeyCode.KeypadEight] = 8,
}

local KEY_LABELS = {}
for _, d in ipairs(keyDefs) do
    KEY_LABELS[d[1]] = d[2]
end

bind(UserInputService.InputBegan, function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    local kc = input.KeyCode
    if listening then
        if kc == Enum.KeyCode.Unknown then
            return
        end
        if kc ~= Enum.KeyCode.Escape then
            local conflict
            for id, name in pairs(store.keys) do
                if id ~= listening and name == kc.Name then
                    conflict = id
                end
            end
            if conflict then
                say(kc.Name .. " is already used for: " .. KEY_LABELS[conflict], C.red)
            else
                store.keys[listening] = kc.Name
                save()
                say("Bound " .. KEY_LABELS[listening] .. " to " .. kc.Name, C.green)
            end
        end
        listening = nil
        refreshKeys()
        return
    end
    if UserInputService:GetFocusedTextBox() then
        return
    end
    local name = kc.Name
    local keys = store.keys
    if name == keys.toggle then
        setVisible(not gui.Enabled)
    elseif name == keys.wheel then
        toggleWheel()
    elseif wheelGui.Enabled then
        if name == keys.prev then
            changePage(-1)
        elseif name == keys.next then
            changePage(1)
        elseif KEYNUM[kc] then
            playWheelSlot(KEYNUM[kc])
        end
    end
end)

local function onCharacter(char)
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        local animate = char:WaitForChild("Animate", 10)
        if not alive or not hum or not animate then
            return
        end
        task.wait(0.6)
        if alive and store.auto and next(store.loadout) and char.Parent then
            applyLoadout()
        end
        task.wait(0.6)
        if alive and char.Parent then
            buildModel()
        end
    end)
end

bind(LP.CharacterAdded, onCharacter)

task.spawn(function()
    while alive do
        task.wait(1.5)
        if store.auto and store.enforce and next(store.loadout) and not applying then
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local animate = char and char:FindFirstChild("Animate")
            if hum and animate and hum.Health > 0 and hum.RigType == Enum.HumanoidRigType.R15 and not animate.Disabled and needsReapply(animate) then
                applyLoadout()
            end
        end
    end
end)

refreshInventory()
refreshKeys()
refreshToggles()
refreshLoopBtn()
setTab(store.tab)
setSpeed(pv.speed)
say("Ready. Press " .. store.keys.toggle .. " to hide or show.")

if LP.Character then
    onCharacter(LP.Character)
end
    
end
})

Home:AddButton({
    Name = "Emote V6",
    Callback = function()
        local _1=setmetatable({},{__index=function(_,k)local c=workspace.CurrentCamera local s=c and c.ViewportSize or Vector2.new(1920,1080)if k=="Width"then return s.X elseif k=="Height"then return s.Y elseif k=="Size"then return s end end})
local _2=game:GetService("UserInputService")
local _3=workspace.CurrentCamera.ViewportSize
local function _4(_a,_b)local _c=_2.TouchEnabled and not _2.KeyboardEnabled local _d,_e=1920,1080 local _f=_c and 2 or 1.5 if _a=="X"then return _b*(_3.X/_d)*_f elseif _a=="Y"then return _b*(_3.Y/_e)*_f end end
local function _5(_a,_b,_c)if type(_b)==_a then return _b end return _c end
local _6=_5("function",(typeof(cloneref)=="function" and cloneref) or nil,function(...)return ... end)
local _7=setmetatable({},{__index=function(_,_a)return _6(game:GetService(_a))end})
local _8=_7.Players local _9=_7.RunService local _10=_7.UserInputService local _11=_7.TweenService local _12=_7.AvatarEditorService local _13=_7.HttpService
local _14=_8.LocalPlayer local _15=_14.Character or _14.CharacterAdded:Wait()local _16=_15:WaitForChild("Humanoid")local _isR6=_16.RigType==Enum.HumanoidRigType.R6 local _17=_15.PrimaryPart and _15.PrimaryPart.Position or Vector3.new()
local _35_Ref, _36_Ref, _37_Ref, _39_Ref, _43_Ref;

_14.CharacterAdded:Connect(function(_a)
    _15=_a _16=_a:WaitForChild("Humanoid")_isR6=_16.RigType==Enum.HumanoidRigType.R6 
    if _35_Ref then _35_Ref.Text=_isR6 and "AMEN EMOTE HUB" or "Amen Emote Hub" end 
    if _36_Ref then _36_Ref.Text=_isR6 and "Anim" or "Catalog" end 
    if _37_Ref then _37_Ref.Visible=not _isR6 end 
    if _isR6 and _39_Ref and _43_Ref then 
        _39_Ref.Visible=true _43_Ref.Visible=false 
        _36_Ref.BackgroundColor3=Color3.fromRGB(30,30,80) 
        _37_Ref.BackgroundColor3=Color3.fromRGB(20,50,20) 
    end 
    _17=_15.PrimaryPart and _15.PrimaryPart.Position or Vector3.new()
end)

local _18={} _18["Stop Emote When Moving"]=true _18["Fade In"]=0.1 _18["Fade Out"]=0.1 _18["Weight"]=1 
_18["Speed"]=1 _18["Time Position"]=0 _18["Freeze On Finish"]=false _18["Looped"]=true _18["Stop Other Animations On Play"]=true _18["High Priority"]=true
local _19={} local _20="AmenEmoteHub_Saved.json"
local function _21()
    local _a,_b=pcall(function()
        if typeof(isfile)=="function" and typeof(readfile)=="function" and isfile(_20) then
            return _13:JSONDecode(readfile(_20))
        end
        return {}
    end)
    if _a and type(_b)=="table" then _19=_b else _19={} end
    for _c,_d in ipairs(_19) do
        if not _d.AnimationId then
            if _d.AssetId then _d.AnimationId="rbxassetid://"..tostring(_d.AssetId)
            else _d.AnimationId="rbxassetid://"..tostring(_d.Id) end
        end
        if _d.Favorite==nil then _d.Favorite=false end
    end
end
local function _22()
    pcall(function()
        if typeof(writefile)=="function" then
            writefile(_20,_13:JSONEncode(_19))
        end
    end)
end
_21()
local _23=nil
local function _24(_a)if _23 then _23:Stop(_18["Fade Out"])end local _b 
local _c,_d=pcall(function()return game:GetObjects("rbxassetid://"..tostring(_a))end)if _c and _d and #_d>0 then local _e=_d[1]if _e:IsA("Animation")then _b=_e.AnimationId else _b="rbxassetid://"..tostring(_a)end else _b="rbxassetid://"..tostring(_a)end local _e=Instance.new("Animation")_e.AnimationId=_b local _f=_16:LoadAnimation(_e)local _g=_18["High Priority"]and Enum.AnimationPriority.Action4 or Enum.AnimationPriority.Action _f.Priority=_g local _h=_18["Weight"]if _h==0 
then _h=0.001 end if _18["Stop Other Animations On Play"]then for _i,_j in pairs(_16.Animator:GetPlayingAnimationTracks())do if _j.Priority~=_g then _j:Stop()end end end _f:Play(_18["Fade In"],_h,_18["Speed"])_23=_f _23.TimePosition=math.clamp(_18["Time Position"],0,1)*(_23.Length or 1)_23.Priority=_g _23.Looped=_18["Looped"]return _f end
_9.RenderStepped:Connect(function()if _18["Looped"]and _23 and _23.IsPlaying then _23.Looped=_18["Looped"]end if _15:FindFirstChild("HumanoidRootPart")then local _a=_15.HumanoidRootPart if _18["Stop Emote When Moving"]and _23 and _23.IsPlaying then local _b=(_a.Position-_17).Magnitude>0.1 local _c=_16 and _16:GetState()==Enum.HumanoidStateType.Jumping if _b or _c then _23:Stop(_18["Fade Out"])_23=nil end end _17=_a.Position end end)

local _25
pcall(function()
    if gethui then _25 = gethui()
    elseif syn and syn.protect_gui then _25 = game:GetService("CoreGui")
    else _25 = _14:WaitForChild("PlayerGui") end
end)
if not _25 then _25 = _14:WaitForChild("PlayerGui") end

local _26=Instance.new("ScreenGui")_26.Name="AmenEmoteHubGUI"_26.Parent=_25 _26.Enabled=false _26.DisplayOrder=999 _26.ResetOnSpawn=false
pcall(function() if syn and syn.protect_gui then syn.protect_gui(_26) end end)

local function _27(_a,_b)local _c=Instance.new("UICorner")_c.CornerRadius=UDim.new(0,_b or 6)_c.Parent=_a return _c end
local function _28(_a,_b,_c)local _d=Instance.new("UIStroke")_d.Color=_b or Color3.fromRGB(60,120,200)_d.Thickness=_c or 1 _d.ApplyStrokeMode=Enum.ApplyStrokeMode.Border _d.Parent=_a return _d end
local function _29(_a)local _b=Instance.new("UIScale")_b.Scale=0.5 _b.Parent=_a _11:Create(_b,TweenInfo.new(0.4,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Scale=1}):Play()end
local _30=Instance.new("Frame")_30.Size=UDim2.new(0,_4("X",470),0,_4("Y",450))_30.Position=UDim2.new(0.5,-_4("X",325),0.5,-_4("Y",225))_30.BackgroundColor3=Color3.fromRGB(15,15,20)_30.BackgroundTransparency=0.15 _30.Active=true _30.Parent=_26 _27(_30,8)_28(_30,Color3.fromRGB(80,80,120),1.5)
pcall(function() _30.Draggable=true end)
local _31=Instance.new("TextButton")_31.Size=UDim2.new(0,24,0,24)_31.Position=UDim2.new(1,-24,1,-24)_31.BackgroundTransparency=1 _31.Text="◢"_31.TextColor3=Color3.fromRGB(100,100,140)_31.TextSize=18 _31.ZIndex=10 _31.Parent=_30
local _32=false local _33 local _34 _31.InputBegan:Connect(function(_a)if _a.UserInputType==Enum.UserInputType.MouseButton1 or _a.UserInputType==Enum.UserInputType.Touch then _32=true _33=_a.Position _34=_30.AbsoluteSize end end)_10.InputChanged:Connect(function(_a)if _32 and(_a.UserInputType==Enum.UserInputType.MouseMovement or _a.UserInputType==Enum.UserInputType.Touch)then local _b=_a.Position-_33 local _c=math.max(150,_34.X+_b.X)local _d=math.max(100,_34.Y+_b.Y)_30.Size=UDim2.new(0,_c,0,_d)end end)_10.InputEnded:Connect(function(_a)if _a.UserInputType==Enum.UserInputType.MouseButton1 or _a.UserInputType==Enum.UserInputType.Touch then _32=false end end)
local _35=Instance.new("TextLabel")_35_Ref=_35 _35.Size=UDim2.new(1,0,0,_4("Y",36))_35.BackgroundColor3=Color3.fromRGB(20,20,25)_35.BackgroundTransparency=0.5 _35.Text=_isR6 and "Amen Emote Hub (R6)" or "Amen Emote Hub"_35.TextColor3=Color3.new(1,1,1)_35.Font=Enum.Font.GothamBold _35.TextScaled=true _35.Parent=_30 _27(_35,8)
local _36=Instance.new("TextButton")_36_Ref=_36 _36.Size=UDim2.new(0.3,0,0,_4("Y",24))_36.Position=UDim2.new(0.05,0,0,_4("Y",40))_36.BackgroundColor3=Color3.fromRGB(30,30,80)_36.BackgroundTransparency=0.2 _36.Text=_isR6 and "Animation" or "Catalog"_36.TextColor3=Color3.new(1,1,1)_36.Font=Enum.Font.GothamBold _36.TextScaled=true _36.Parent=_30 _27(_36,4)
local _37=Instance.new("TextButton")_37_Ref=_37 _37.Size=UDim2.new(0.3,0,0,_4("Y",24))_37.Position=UDim2.new(0.35,0,0,_4("Y",40))_37.BackgroundColor3=Color3.fromRGB(30,80,30)_37.BackgroundTransparency=0.2 _37.Text="Saved"_37.TextColor3=Color3.new(1,1,1)_37.Font=Enum.Font.GothamBold _37.TextScaled=true _37.Visible=not _isR6 _37.Parent=_30 _27(_37,4)
local _38=Instance.new("Frame")_38.Size=UDim2.new(0,_4("X",2),1,-_4("Y",70))_38.Position=UDim2.new(0.6,-_4("X",1),0,_4("Y",70))_38.BackgroundColor3=Color3.fromRGB(50,50,70)_38.BackgroundTransparency=0.5 _38.Parent=_30
local _39=Instance.new("Frame")_39_Ref=_39 _39.Size=UDim2.new(0.6,-_4("X",10),1,-_4("Y",70))_39.Position=UDim2.new(0,_4("X",5),0,_4("Y",70))_39.BackgroundTransparency=1 _39.Visible=true _39.Parent=_30
local _40=Instance.new("TextBox")_40.Size=UDim2.new(0.6,-_4("X",8),0,_4("Y",28))_40.Position=UDim2.new(0,_4("X",8),0,0)_40.PlaceholderText="Search..."_40.BackgroundColor3=Color3.fromRGB(20,20,25)_40.BackgroundTransparency=0.3 _40.TextColor3=Color3.new(1,1,1)_40.Font=Enum.Font.Gotham _40.TextScaled=true _40.ClearTextOnFocus=false _40.Text=""_40.Parent=_39 
_27(_40,4)_28(_40,Color3.fromRGB(50,50,70),1)
local _41=Instance.new("TextButton")_41.Size=UDim2.new(0.2,-_4("X",4),0,_4("Y",28))_41.Position=UDim2.new(0.6,_4("X",4),0,0)_41.BackgroundColor3=Color3.fromRGB(0,60,150)_41.BackgroundTransparency=0.2 _41.Text="Refresh"_41.Font=Enum.Font.GothamBold _41.TextScaled=true _41.TextColor3=Color3.new(1,1,1)_41.Parent=_39 _27(_41,4)
local _42=Instance.new("TextButton")_42.Size=UDim2.new(0.2,-_4("X",8),0,_4("Y",28))_42.Position=UDim2.new(0.8,_4("X",4),0,0)_42.BackgroundColor3=Color3.fromRGB(40,40,80)_42.BackgroundTransparency=0.2 _42.Text="Sort: Relevance"_42.Font=Enum.Font.GothamBold _42.TextScaled=true _42.TextColor3=Color3.new(1,1,1)_42.Parent=_39 _27(_42,4)
local _43=Instance.new("Frame")_43_Ref=_43 _43.Size=UDim2.new(0.6,-_4("X",10),1,-_4("Y",70))_43.Position=UDim2.new(0,_4("X",5),0,_4("Y",70))_43.BackgroundTransparency=1 _43.Visible=false _43.Parent=_30
local _44=Instance.new("TextBox")_44.Size=UDim2.new(0.7,-_4("X",16),0,_4("Y",28))_44.Position=UDim2.new(0,_4("X",8),0,0)_44.PlaceholderText="Search Saved..."_44.BackgroundColor3=Color3.fromRGB(20,20,25)_44.BackgroundTransparency=0.3 _44.TextColor3=Color3.new(1,1,1)_44.Font=Enum.Font.Gotham _44.TextScaled=true _44.ClearTextOnFocus=false _44.Text=""_44.Parent=_43 _27(_44,4)_28(_44,Color3.fromRGB(50,50,70),1)
local _44a=Instance.new("TextBox")_44a.Size=UDim2.new(0.2,0,0,_4("Y",28))_44a.Position=UDim2.new(0.7,-_4("X",4),0,0)_44a.PlaceholderText="Emote ID"_44a.BackgroundColor3=Color3.fromRGB(20,20,25)_44a.BackgroundTransparency=0.3 _44a.TextColor3=Color3.new(1,1,1)_44a.Font=Enum.Font.Gotham _44a.TextScaled=true _44a.ClearTextOnFocus=false _44a.Text=""_44a.Parent=_43 _27(_44a,4)_28(_44a,Color3.fromRGB(50,50,70),1)
local _44b=Instance.new("TextButton")_44b.Size=UDim2.new(0.1,0,0,_4("Y",28))_44b.Position=UDim2.new(0.9,0,0,0)_44b.BackgroundColor3=Color3.fromRGB(40,100,160)_44b.BackgroundTransparency=0.2 _44b.Text="+"_44b.Font=Enum.Font.GothamBold _44b.TextScaled=true _44b.TextColor3=Color3.new(1,1,1)_44b.Parent=_43 _27(_44b,4)
local _45=Instance.new("ScrollingFrame")_45.Size=UDim2.new(1,-_4("X",16),1,-_4("Y",40))_45.Position=UDim2.new(0,_4("X",8),0,_4("Y",36))_45.CanvasSize=UDim2.new(0,0,0,0)_45.ScrollBarThickness=0 _45.BackgroundTransparency=1 _45.Parent=_43
local _46=Instance.new("TextLabel")_46.Size=UDim2.new(1,0,0,_4("Y",36))_46.Position=UDim2.new(0,0,0.5,-_4("Y",18))_46.BackgroundTransparency=1 
_46.Text="No saved emotes yet — add some to Amen Emote Hub! 🙏"_46.TextColor3=Color3.new(1,1,1)_46.Font=Enum.Font.GothamBold _46.TextScaled=true _46.Visible=false _46.Parent=_45
local _47=Instance.new("UIGridLayout")_47.CellSize=UDim2.new(0,_4("X",120),0,_4("Y",200))_47.CellPadding=UDim2.new(0,_4("X",8),0,_4("Y",8))_47.HorizontalAlignment=Enum.HorizontalAlignment.Center _47.Parent=_45
local _48=Instance.new("Frame")_48.Size=UDim2.new(0.4,-_4("X",10),1,-_4("Y",70))_48.Position=UDim2.new(0.6,_4("X",5),0,_4("Y",70))_48.BackgroundTransparency=1 _48.Parent=_30
local _49=Instance.new("TextLabel")_49.Size=UDim2.new(1,0,0,_4("Y",28))_49.BackgroundTransparency=1 _49.Text="Settings"_49.TextColor3=Color3.new(1,1,1)_49.Font=Enum.Font.GothamBold _49.TextScaled=true _49.Parent=_48
local _50=Instance.new("ScrollingFrame")_50.Size=UDim2.new(1,-_4("X",20),1,-_4("Y",40))_50.Position=UDim2.new(0,_4("X",10),0,_4("Y",30))_50.BackgroundTransparency=1 _50.CanvasSize=UDim2.new(0,0,0,0)_50.ScrollBarThickness=4 _50.ScrollBarImageColor3=Color3.fromRGB(100,100,140)_50.Parent=_48
local function _51()_50.CanvasPosition=Vector2.new(0,_50.CanvasPosition.Y)end _50:GetPropertyChangedSignal("CanvasPosition"):Connect(_51)
local _52=Instance.new("UIListLayout",_50)_52.Padding=UDim.new(0,8)_52.FillDirection=Enum.FillDirection.Vertical _52.SortOrder=Enum.SortOrder.LayoutOrder
_52:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()_50.CanvasSize=UDim2.new(0,0,0,_52.AbsoluteContentSize.Y+10)end)
function GetReal(_a)local _b,_c=pcall(function()return game:GetObjects("rbxassetid://"..tostring(_a))end)if _b and _c and #_c>0 then local _d=_c[1]if _d:IsA("Animation")and _d.AnimationId~=""then return tonumber(_d.AnimationId:match("%d+"))elseif _d:FindFirstChildOfClass("Animation")then local _e=_d:FindFirstChildOfClass("Animation")return tonumber(_e.AnimationId:match("%d+"))end end end
local _80
_44b.MouseButton1Click:Connect(function()local _a=tonumber(_44a.Text)if _a then local _b=false for _c,_d in ipairs(_19)do if _d.Id==_a then _b=true 
break end end if not _b then local _e=GetReal(_a)table.insert(_19,{Id=_a,AssetId=_a,Name="Custom ID: ".._a,AnimationId="rbxassetid://"..tostring(_e or _a),Favorite=false})_22()_80()end end end)
_18._sliders={} _18._toggles={}
local function _53(_a,_b,_c,_d)_18[_a]=_d or _b local _e=Instance.new("Frame")_e.Size=UDim2.new(1,0,0,_4("Y",65))_e.BackgroundTransparency=1 _e.Parent=_50 local _f=Instance.new("Frame")_f.Size=UDim2.new(1,0,1,0)_f.BackgroundColor3=Color3.fromRGB(20,20,30)_f.BackgroundTransparency=0.4 _f.Parent=_e _27(_f,6)_28(_f,Color3.fromRGB(60,60,90),1)local _g=Instance.new("TextLabel")_g.Size=UDim2.new(0.5,-_4("X",10),0,_4("Y",20))_g.Position=UDim2.new(0,10,0,5)_g.BackgroundTransparency=1 _g.Text=string.format("%s: %.2f",_a,_18[_a])_g.TextColor3=Color3.new(1,1,1)_g.Font=Enum.Font.Gotham _g.TextScaled=true _g.TextXAlignment=Enum.TextXAlignment.Left _g.Parent=_f local _h=Instance.new("TextBox")_h.Size=UDim2.new(0.5,-_4("X",20),0,_4("Y",20))_h.Position=UDim2.new(0.5,_4("X",10),0,_4("Y",5))_h.BackgroundColor3=Color3.fromRGB(30,30,40)_h.Text=tostring(_18[_a])_h.TextColor3=Color3.new(1,1,1)_h.Font=Enum.Font.Gotham _h.TextScaled=true _h.ClearTextOnFocus=false _h.Parent=_f 
_27(_h,4)local _i=Instance.new("Frame")_i.Size=UDim2.new(1,-_4("X",40),0,_4("Y",12))_i.Position=UDim2.new(0,_4("X",20),0,_4("Y",35))_i.BackgroundColor3=Color3.fromRGB(40,40,50)_i.Parent=_f _27(_i,6)local _j=Instance.new("Frame")_j.Size=UDim2.new(0,0,1,0)_j.BackgroundColor3=Color3.fromRGB(0,140,255)_j.Parent=_i _27(_j,6)local _k=Instance.new("Frame")_k.Size=UDim2.new(0,_4("X",20),0,_4("Y",20))_k.AnchorPoint=Vector2.new(0.5,0.5)_k.Position=UDim2.new(0,0,0.5,0)_k.BackgroundColor3=Color3.fromRGB(220,220,255)_k.Parent=_i _27(_k,10)_28(_k,Color3.fromRGB(0,0,0),1)local function _l(_m)local _n=math.clamp(_m,0,1)_11:Create(_j,TweenInfo.new(0.15),{Size=UDim2.new(_n,0,1,0)}):Play()_11:Create(_k,TweenInfo.new(0.15),{Position=UDim2.new(_n,0,0.5,0)}):Play()end local function _o(_p)_18[_a]=math.clamp(_p,_b,_c)_g.Text=string.format("%s: %.2f",_a,_18[_a])_h.Text=tostring(_18[_a])local _q=(_18[_a]-_b)/(_c-_b)_l(_q)if _23 and _23.IsPlaying then if _a=="Speed"then _23:AdjustSpeed(_18["Speed"])elseif _a=="Weight"then local _r=_18["Weight"]if _r==0 then _r=0.001 end _23:AdjustWeight(_r)elseif _a=="Time Position"then if _23.Length>0 then _23.TimePosition=math.clamp(_p,0,1)*_23.Length end end end end local _s=false local function _t(_u)local _v=math.clamp((_u.Position.X-_i.AbsolutePosition.X)/_i.AbsoluteSize.X,0,1)local _w=math.floor((_b+(_c-_b)*_v)*100)/100 _o(_w)end _i.InputBegan:Connect(function(_x)if _x.UserInputType==Enum.UserInputType.MouseButton1 or _x.UserInputType==Enum.UserInputType.Touch then _s=true _t(_x)end end)_k.InputBegan:Connect(function(_y)if _y.UserInputType==Enum.UserInputType.MouseButton1 or _y.UserInputType==Enum.UserInputType.Touch then _s=true _t(_y)end 
end)_10.InputChanged:Connect(function(_z)if _s and(_z.UserInputType==Enum.UserInputType.MouseMovement or _z.UserInputType==Enum.UserInputType.Touch)then _t(_z)end end)_10.InputEnded:Connect(function(_A)if _s and(_A.UserInputType==Enum.UserInputType.MouseButton1 or _A.UserInputType==Enum.UserInputType.Touch)then _s=false end end)_h.FocusLost:Connect(function(_B)if _B then local _C=tonumber(_h.Text)if _C then _o(_C)else _h.Text=tostring(_18[_a])end end end)_18._sliders[_a]=_o _o(_18[_a])end
local function _54(_a)_18[_a]=_18[_a]or false local _b=Instance.new("Frame")_b.Size=UDim2.new(1,0,0,_4("Y",40))_b.BackgroundColor3=Color3.fromRGB(20,20,30)_b.BackgroundTransparency=0.4 _b.Parent=_50 _27(_b,6)_28(_b,Color3.fromRGB(60,60,90),1)local _c=Instance.new("TextLabel")_c.Size=UDim2.new(1,-_4("X",90),1,0)_c.Position=UDim2.new(0,_4("X",10),0,0)_c.BackgroundTransparency=1 _c.Text=_a _c.TextColor3=Color3.new(1,1,1)_c.Font=Enum.Font.Gotham _c.TextScaled=true _c.TextXAlignment=Enum.TextXAlignment.Left _c.Parent=_b 
local _d=Instance.new("TextButton")_d.Size=UDim2.new(0,_4("X",60),0,_4("Y",24))_d.Position=UDim2.new(1,-_4("X",70),0.5,-_4("Y",12))_d.TextColor3=Color3.new(1,1,1)_d.Font=Enum.Font.GothamBold _d.TextScaled=true _d.Parent=_b _27(_d,4)local function _e(_f)_d.Text=_f and "ON"or "OFF"_d.BackgroundColor3=_f and Color3.fromRGB(0,150,100)or Color3.fromRGB(150,40,40)_d.BackgroundTransparency=0.2 end _d.MouseButton1Click:Connect(function()_18[_a]=not _18[_a]_e(_18[_a])end)_e(_18[_a])_18._toggles[_a]=_e end
function _18:EditSlider(_a,_b)local _c=self._sliders[_a]if _c then _c(_b)end end function _18:EditToggle(_a,_b)local _c=self._toggles[_a]if _c then _18[_a]=_b _c(_b)end end
local function _55(_a,_b)local _c=Instance.new("Frame")_c.Size=UDim2.new(1,0,0,_4("Y",45))_c.BackgroundColor3=Color3.fromRGB(20,20,30)_c.BackgroundTransparency=0.4 _c.Parent=_50 _27(_c,6)local _d=Instance.new("TextButton")_d.Size=UDim2.new(1,-_4("X",20),1,-_4("Y",10))_d.Position=UDim2.new(0,_4("X",10),0,_4("Y",5))_d.BackgroundColor3=Color3.fromRGB(30,90,180)_d.BackgroundTransparency=0.2 _d.Text=_a _d.TextColor3=Color3.new(1,1,1)_d.Font=Enum.Font.GothamBold _d.TextScaled=true _d.Parent=_c _27(_d,6)_d.MouseButton1Click:Connect(function()if typeof(_b)=="function"then _b()end end)return _d end
local _56=_55("Reset Settings",function()end)_54("Stop Emote When Moving")_54("Looped")_53("Speed",0,5,_18["Speed"])_53("Time Position",0,1,_18["Time Position"])_53("Weight",0,1,_18["Weight"])_53("Fade In",0,2,_18["Fade In"])_53("Fade Out",0,2,_18["Fade Out"])_54("Stop Other Animations On Play")_54("High Priority")
_56.MouseButton1Click:Connect(function()_18:EditToggle("Stop Emote When Moving",true)_18:EditToggle("Stop Other Animations On Play",true)_18:EditToggle("High Priority",true)_18:EditSlider("Fade In",0.1)_18:EditSlider("Fade Out",0.1)_18:EditSlider("Weight",1)_18:EditSlider("Speed",1)_18:EditSlider("Time Position",0)_18:EditToggle("Freeze On Finish",false)_18:EditToggle("Looped",true)end)
local _57={{Enum.CatalogSortType.Relevance,"Relevance"},{Enum.CatalogSortType.PriceHighToLow,"Price High→Low"},{Enum.CatalogSortType.PriceLowToHigh,"Price Low→High"},{Enum.CatalogSortType.MostFavorited,"Most Favorited"},{Enum.CatalogSortType.RecentlyCreated,"Recently Created"},{Enum.CatalogSortType.Bestselling,"Bestselling"}}
local _58=1 local _59=""local _60=nil local _61=1 local _TAB=1
local function _62(_a)if _isR6 then return {IsFinished=true,GetCurrentPage=function()return{{Id=115314801778772,Name="Dance If Youre The Best",AssetId=115314801778772}}end,AdvanceToNextPageAsync=function()end}end local _b=CatalogSearchParams.new()_b.SearchKeyword=_a or ""_b.CategoryFilter=Enum.CatalogCategoryFilter.None _b.SalesTypeFilter=Enum.SalesTypeFilter.All _b.AssetTypes={Enum.AvatarAssetType.EmoteAnimation}_b.IncludeOffSale=true _b.SortType=_57[_58][1]_b.Limit=10 local _c,_d=pcall(function()return _12:SearchCatalog(_b)end)if not _c then return nil end return _d end
local function _63(_a)local _b=Instance.new("Frame")_b.Size=UDim2.new(0,_4("X",120),0,_4("Y",180))_b.BackgroundColor3=Color3.fromRGB(25,25,35)_b.BackgroundTransparency=0.2 _27(_b,8)_28(_b,Color3.fromRGB(60,60,90),1)local _c=_a.AssetId or _a.Id local _d=Instance.new("ImageLabel")_d.Size=UDim2.new(1,-_4("X",10),0,_4("Y",90))_d.Position=UDim2.new(0,_4("X",5),0,_4("Y",5))_d.BackgroundTransparency=1 _d.ScaleType=Enum.ScaleType.Fit pcall(function()_d.Image="rbxthumb://type=Asset&id="..tonumber(_c).."&w=150&h=150"end)_d.Parent=_b _27(_d,4)local _e=Instance.new("TextLabel")_e.Size=UDim2.new(1,-_4("X",10),0,_4("Y",28))_e.Position=UDim2.new(0,_4("X",5),0,_4("Y",100))_e.BackgroundTransparency=1 _e.Text=_a.Name or "Unknown"_e.TextScaled=true _e.TextWrapped=true _e.Font=Enum.Font.GothamBold _e.TextColor3=Color3.new(1,1,1)_e.Parent=_b local _f="https://www.roblox.com/catalog/"..tonumber(_a.Id)local _g=Instance.new("TextButton")_g.Parent=_b _g.Size=UDim2.new(0,_4("X",36),0,_4("Y",36))_g.Position=UDim2.new(1,-_4("X",42),0,_4("Y",5))_g.BackgroundColor3=Color3.fromRGB(30,30,45)_g.BackgroundTransparency=0.2 _g.Text="🛒🔗"_g.Font=Enum.Font.GothamBold _g.TextScaled=true _g.TextColor3=Color3.fromRGB(255,255,255)_g.AutoButtonColor=false _27(_g,6)_g.MouseButton1Click:Connect(function()pcall(function() if setclipboard then setclipboard(_f) end end)_g.Text="✅"_g.BackgroundColor3=Color3.fromRGB(0,150,100)task.wait(0.7)_g.Text="🛒🔗"_g.BackgroundColor3=Color3.fromRGB(30,30,45)end)local _h=Instance.new("TextButton")_h.Size=UDim2.new(0.45,-_4("X",5),0,_4("Y",24))_h.Position=UDim2.new(0,_4("X",5),1,-_4("Y",29))_h.BackgroundColor3=Color3.fromRGB(40,140,80)_h.BackgroundTransparency=0.2 _h.Text="Play"_h.Font=Enum.Font.GothamBold _h.TextScaled=true _h.TextColor3=Color3.new(1,1,1)_h.Parent=_b _27(_h,4)_h.MouseButton1Click:Connect(function()_24(_c)end)local _i=Instance.new("TextButton")_i.Size=UDim2.new(0.45,-_4("X",5),0,_4("Y",24))_i.Position=UDim2.new(0.55,0,1,-_4("Y",29))_i.BackgroundColor3=Color3.fromRGB(40,100,160)_i.BackgroundTransparency=0.2 _i.Text="Save"_i.Font=Enum.Font.GothamBold _i.TextScaled=true _i.TextColor3=Color3.new(1,1,1)_i.Parent=_b _27(_i,4)_i.MouseButton1Click:Connect(function()local _j=false for _k,_l in ipairs(_19)do if _l.Id==_a.Id 
then _j=true break end end if not _j then local _m=GetReal(_c)table.insert(_19,{Id=_a.Id,AssetId=_c,Name=_a.Name or "Unknown",AnimationId="rbxassetid://"..tostring(_m or _c),Favorite=false})_22()_i.Text="Saved!"_i.BackgroundColor3=Color3.fromRGB(0,160,100)task.wait(1)_i.Text="Save"_i.BackgroundColor3=Color3.fromRGB(40,100,160)else _i.Text="Already"task.wait(0.7)_i.Text="Save"end end)_29(_b)return _b end
local _64=Instance.new("ScrollingFrame")_64.Size=UDim2.new(1,-_4("X",16),1,-_4("Y",100))_64.Position=UDim2.new(0,_4("X",8),0,_4("Y",36))_64.CanvasSize=UDim2.new(0,0,0,0)_64.ScrollBarThickness=6 _64.ScrollBarImageColor3=Color3.fromRGB(100,100,140)_64.BackgroundTransparency=1 _64.Parent=_39
local _65=Instance.new("UIGridLayout",_64)_65.CellSize=UDim2.new(0,_4("X",120),0,_4("Y",180))_65.CellPadding=UDim2.new(0,_4("X",8),0,_4("Y",8))
local _66=Instance.new("TextLabel",_64)_66.Size=UDim2.new(1,0,0,_4("Y",36))_66.Position=UDim2.new(0,0,0.5,-_4("Y",18))_66.BackgroundTransparency=1 _66.Text="No emotes found in Amen Emote Hub 🙏"_66.TextColor3=Color3.new(1,1,1)_66.Font=Enum.Font.GothamBold _66.TextScaled=true _66.Visible=false
local _67=Instance.new("TextButton",_39)_67.Size=UDim2.new(0.4,-_4("X",6),0,_4("Y",32))_67.Position=UDim2.new(0,_4("X",4),1,-_4("Y",36))_67.BackgroundColor3=Color3.fromRGB(50,50,70)_67.BackgroundTransparency=0.2 _67.Text="< Prev"_67.Font=Enum.Font.GothamBold _67.TextScaled=true _67.TextColor3=Color3.new(1,1,1)_27(_67,6)
local _68=Instance.new("TextButton",_39)_68.Size=UDim2.new(0.4,-_4("X",6),0,_4("Y",32))_68.Position=UDim2.new(0.6,_4("X",2),1,-_4("Y",36))_68.BackgroundColor3=Color3.fromRGB(50,50,70)_68.BackgroundTransparency=0.2 _68.Text="Next >"_68.Font=Enum.Font.GothamBold _68.TextScaled=true _68.TextColor3=Color3.new(1,1,1)_27(_68,6)
local _69=Instance.new("TextBox",_39)_69.Size=UDim2.new(0.2,0,0,_4("Y",32))_69.Position=UDim2.new(0.4,_4("X",2),1,-_4("Y",36))_69.BackgroundTransparency=1 _69.Font=Enum.Font.Gotham _69.TextScaled=true _69.TextColor3=Color3.new(1,1,1)_69.Text="1 / Enter page"
local _70=Instance.new("TextLabel",_39)_70.Size=UDim2.new(0.3,0,0,_4("Y",24))_70.Position=UDim2.new(0.35,0,1,-_4("Y",68))_70.BackgroundTransparency=1 _70.TextColor3=Color3.fromRGB(255,100,100)_70.Font=Enum.Font.Gotham _70.TextScaled=true _70.Text=""_70.Visible=false
local function _71()_67.Visible=(_61>1)if _60 and typeof(_60.IsFinished)=="boolean"then _68.Visible=not _60.IsFinished else _68.Visible=true end end

local _73_id=0
local function _73(_a)
    _73_id=_73_id+1
    local _myId=_73_id
    _69.Text="Loading..."
    for _b,_c in ipairs(_64:GetChildren()) do if _c:IsA("Frame") then _c:Destroy() end end 
    local _d=nil 
    local _e,_f=pcall(function() return _a:GetCurrentPage() end)
    if _e then _d=_f else _69.Text="ERROR" return end 
    if _myId~=_73_id then return end
    if _d and #_d>0 then 
        _66.Visible=false 
        local _myTAB=_TAB 
        local _count=0
        for _g,_h in ipairs(_d) do 
            if _TAB~=_myTAB or _myId~=_73_id then break end 
            _63(_h).Parent=_64 
            _count=_count+1
            if _count%2==0 then _9.RenderStepped:Wait() end
        end 
    else 
        _66.Visible=true 
    end
    if _myId==_73_id then
        _64.CanvasSize=UDim2.new(0,0,0,_65.AbsoluteContentSize.Y+8)
        _69.Text=tostring(_61).." / Enter page"
        _71()
    end
end

local function _74(_a)local _b=_62(_59)if not _b then return nil end for _c=2,_a do if _b.IsFinished then break end local _d,_e=pcall(function()_b:AdvanceToNextPageAsync()end)if not _d then break end end return _b end
local function _75(_a)_59=_a or ""_61=1 _69.Text="Loading..."_60=_62(_59)if _60 then _73(_60)end end
_41.MouseButton1Click:Connect(function()_75(_40.Text)end)_40.FocusLost:Connect(function(_a)if _a then _75(_40.Text)end end)_42.MouseButton1Click:Connect(function()_58=_58%#_57+1 _42.Text="Sort: ".._57[_58][2]_75(_59)end)
local function _76()if not _60 or _60.IsFinished then return end local _a,_b=pcall(function()_60:AdvanceToNextPageAsync()end)if _a then _61+=1 _73(_60)else local _c=_61+1 local _d=_74(_c)if _d then _60=_d _61=math.min(_c,_61+1)_73(_60)end end end
local function _77()if not _60 or _61<=1 then return end local _a,_b=pcall(function()_60:AdvanceToPreviousPageAsync()end)if _a 
then _61=math.max(1,_61-1)_73(_60)else local _c=math.max(1,_61-1)local _d=_74(_c)if _d then _60=_d _61=_c _73(_60)end end end
_68.MouseButton1Click:Connect(_76)_67.MouseButton1Click:Connect(_77)
_10.InputBegan:Connect(function(_a,_b)if _b then return end if _a.UserInputType==Enum.UserInputType.Keyboard and _a.KeyCode==Enum.KeyCode.Right then _76()elseif _a.KeyCode==Enum.KeyCode.Left then _77()end end)
_69.FocusLost:Connect(function(_a)if not _a then return end local _b=_69.Text:gsub("%s+","")local _c=tonumber(_b:match("%d+"))if not _c or _c<1 then _70.Text="Invalid page number"_70.Visible=true task.delay(2,function()if _70 then _70.Visible=false end end)_69.Text="Page "..tostring(_61)return end local _d=math.floor(_c)if _d==_61 then _69.Text="Page "..tostring(_61)return end _69.Text="Loading..."local _e,_f=pcall(function()return _74(_d)end)if not _e or not _f then _70.Text="Unable to fetch page"_70.Visible=true task.delay(2,function()if _70 then _70.Visible=false end end)_69.Text="Page "..tostring(_61)return end _60=_f _61=math.max(1,_d)_73(_60)end)
local function _78(_a)local _b=Instance.new("Frame")_b.Size=UDim2.new(0,_4("X",120),0,_4("Y",200))_b.BackgroundColor3=Color3.fromRGB(25,25,35)_b.BackgroundTransparency=0.2 _27(_b,8)_28(_b,Color3.fromRGB(60,60,90),1)local _c=Instance.new("ImageLabel")_c.Size=UDim2.new(1,-_4("X",10),0,_4("Y",90))_c.Position=UDim2.new(0,_4("X",5),0,_4("Y",5))_c.BackgroundTransparency=1 _c.ScaleType=Enum.ScaleType.Fit _c.Image="rbxthumb://type=Asset&id=11768914234&w=150&h=150"_c.Parent=_b _27(_c,4)local _d=Instance.new("TextLabel")_d.Size=UDim2.new(1,-_4("X",10),0,_4("Y",28))_d.Position=UDim2.new(0,_4("X",5),0,_4("Y",100))_d.BackgroundTransparency=1 _d.Text=_a.Name or "Unknown"_d.TextScaled=true _d.TextWrapped=true _d.Font=Enum.Font.GothamBold _d.TextColor3=Color3.new(1,1,1)_d.Parent=_b local _e=Instance.new("TextButton")_e.Size=UDim2.new(0.45,-_4("X",5),0,_4("Y",24))_e.Position=UDim2.new(0,_4("X",5),1,-_4("Y",29))_e.BackgroundColor3=Color3.fromRGB(40,140,80)_e.BackgroundTransparency=0.2 _e.Text="Play"_e.Font=Enum.Font.GothamBold _e.TextScaled=true _e.TextColor3=Color3.new(1,1,1)_e.Parent=_b 
_27(_e,4)_e.MouseButton1Click:Connect(function()_24(_a.Id)end)local _f=Instance.new("TextButton")_f.Size=UDim2.new(0.45,-_4("X",5),0,_4("Y",24))_f.Position=UDim2.new(0.55,0,1,-_4("Y",29))_f.BackgroundColor3=Color3.fromRGB(160,50,50)_f.BackgroundTransparency=0.2 _f.Text="Remove"_f.Font=Enum.Font.GothamBold _f.TextScaled=true _f.TextColor3=Color3.new(1,1,1)_f.Parent=_b _27(_f,4)local _g=Instance.new("TextButton")_g.Size=UDim2.new(0,_4("X",40),0,_4("Y",24))_g.Position=UDim2.new(0.5,-_4("X",20),0,_4("Y",5))_g.BackgroundColor3=Color3.fromRGB(50,50,80)_g.BackgroundTransparency=0.2 _g.Text="Copy AnimId"_g.Font=Enum.Font.GothamBold _g.TextScaled=true _g.TextColor3=Color3.new(1,1,1)_g.Parent=_b _27(_g,4)_g.MouseButton1Click:Connect(function()pcall(function() if setclipboard then setclipboard(_a.AnimationId:gsub("rbxassetid://","")) end end)_g.Text="Copied!"task.wait(0.7)_g.Text="Copy AnimId"end)local _h=Instance.new("TextButton")_h.Size=UDim2.new(0,_4("X",24),0,_4("Y",24))_h.Position=UDim2.new(1,-_4("X",30),0,_4("Y",5))_h.Text=_a.Favorite and "★"or "☆"_h.Font=Enum.Font.GothamBold _h.TextScaled=true _h.TextColor3=Color3.fromRGB(255,220,50)_h.BackgroundTransparency=1 _h.Parent=_b _h.MouseButton1Click:Connect(function()_a.Favorite=not _a.Favorite _h.Text=_a.Favorite and "★"or "☆"_22()_80()end)_f.MouseButton1Click:Connect(function()for _i,_j in ipairs(_19)do if _j.Id==_a.Id then table.remove(_19,_i)_22()_80()break end end end)_29(_b)return _b end

local _80_id=0
function _80()
    _80_id=_80_id+1
    local _myId=_80_id
    for _a,_b in ipairs(_45:GetChildren())do if _b:IsA("Frame")then _b:Destroy()end end 
    local _c=(_44.Text or ""):lower()
    local _d={} 
    for _e,_f in ipairs(_19) do 
        if _c=="" or (_f.Name and _f.Name:lower():find(_c)) then table.insert(_d,_f) end 
    end 
    table.sort(_d,function(_g,_h)if _g.Favorite~=_h.Favorite then return _g.Favorite else return false end end)
    if #_d>0 then 
        _46.Visible=false 
        local _myTAB=_TAB 
        local _count=0
        for _i,_j in ipairs(_d) do 
            if _TAB~=_myTAB or _myId~=_80_id then break end 
            _78(_j).Parent=_45 
            _count=_count+1
            if _count%25==0 then _9.RenderStepped:Wait() end 
        end 
    else 
        _46.Visible=true 
    end
    if _myId==_80_id then
        _45.CanvasSize=UDim2.new(0,0,0,_47.AbsoluteContentSize.Y+8)
    end
end

_36.MouseButton1Click:Connect(function()_TAB+=1 _39.Visible=true _43.Visible=false _36.BackgroundColor3=Color3.fromRGB(30,30,80)_37.BackgroundColor3=Color3.fromRGB(20,50,20)end)
_44:GetPropertyChangedSignal("Text"):Connect(_80)
_37.MouseButton1Click:Connect(function()_TAB+=1 _39.Visible=false _43.Visible=true 
_36.BackgroundColor3=Color3.fromRGB(20,20,40)_37.BackgroundColor3=Color3.fromRGB(30,80,30)_80()end)
_75("")local _79=_26 local function _81()_79.Enabled=not _79.Enabled end local _82=Instance.new("ScreenGui")_82.Name="AmenToggleButtonGui"_82.ResetOnSpawn=false _82.Parent=_25 _82.Enabled=true _82.DisplayOrder=998
pcall(function() if syn and syn.protect_gui then syn.protect_gui(_82) end end)
local _83=Instance.new("TextButton")_83.Parent=_82 _83.Text="A"_83.Font=Enum.Font.GothamSemibold _83.TextScaled=true _83.Size=UDim2.new(0,50,0,50)_83.Position=UDim2.new(0,20,0.5,-50)_83.AnchorPoint=Vector2.new(0,0.5)_83.BackgroundColor3=Color3.fromRGB(25,25,35)_83.BackgroundTransparency=0.2 _83.TextColor3=Color3.new(1,1,1)_83.Active=true pcall(function()_83.Draggable=true end)_27(_83,12)_28(_83,Color3.fromRGB(60,60,100),2)local _84=Instance.new("UIAspectRatioConstraint")_84.Parent=_83 _84.AspectRatio=1 _83.MouseButton1Click:Connect(_81)_10.InputBegan:Connect(function(_a,_b)if _b then return end if _a.UserInputType==Enum.UserInputType.Keyboard and _a.KeyCode==Enum.KeyCode.G then _81()end end)_26.Enabled=true _80()




task.spawn(function()
	local RunService = game:GetService("RunService")
	local Players = game.Players
	local player = Players.LocalPlayer

	local function setupCollision(character)
		local hrp = character:WaitForChild("HumanoidRootPart")
		local bodyParts = {}

		hrp.CanCollide = true

		local function addPart(part)
			if part:IsA("BasePart") and part ~= hrp then
				table.insert(bodyParts, part)
			end
		end

		for _, part in pairs(character:GetDescendants()) do
			addPart(part)
		end

		local descendantConnection = character.DescendantAdded:Connect(addPart)

		local heartbeatConnection
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if not character or not character.Parent then
				heartbeatConnection:Disconnect()
				descendantConnection:Disconnect()
				return
			end

			for i = 1, #bodyParts do
				local p = bodyParts[i]
				if p and p.Parent then
					p.CanCollide = false
				end
			end
		end)
	end

	if player.Character then
		setupCollision(player.Character)
	end

	player.CharacterAdded:Connect(setupCollision)
end)
end
})


local function initSlayerShaders()
    local game = game
    local plrs = game:GetService("Players")
    local rs = game:GetService("RunService")
    local ws = workspace
    local lg = game:GetService("Lighting")
    local terr = ws:FindFirstChildOfClass("Terrain")
    local fenv = getfenv()
    local shp = fenv.sethiddenproperty or function() end
    local ghp = fenv.gethiddenproperty or function() end

    local function fetch(url)
        return loadstring(game:HttpGet(url))()
    end

    local randomstring = "https://raw.githubusercontent.com/randomstring0/pshade-ultimate/refs/heads/main/"
    local technology = ghp(lg, "Technology") or "ShadowMap"

    local S = _G.Slayer
    S.shader = {}
    S.shaderLoaded = {}
    S.wl = {
        dof = true, cor = true, sray = false, bl = true, blr = false,
        rays = false, sflare = false, mblur = false,
        tech = "ShadowMap", global = false
    }
    S.wshade = false
    S.restore = {}
    S.new = {}
    S.cussky = {
        bk = "rbxassetid://9544505500",
        dn = "rbxassetid://9544547905",
        ft = "rbxassetid://9544504852",
        lt = "rbxassetid://9544547694",
        rt = "rbxassetid://9544547542",
        up = "rbxassetid://9544547398"
    }

    local colorcor, atmosphere, bloom, blur, depth, sky, sray, cloud
    local defsky = {}

    local function random(l)
        local s = ""
        for i = 1, (l or 5) do
            local n = math.random(1, 3)
            if n == 1 then s = s .. string.char(math.random(65, 90))
            elseif n == 2 then s = s .. string.char(math.random(97, 122))
            else s = s .. tostring(math.random(0, 9)) end
        end
        return s
    end

    local bestname = random()

    if lg:FindFirstChildOfClass("BloomEffect") then
        lg:FindFirstChildOfClass("BloomEffect").Enabled = false
        local b = lg:FindFirstChildOfClass("BloomEffect"):Clone()
        b.Parent = lg; b.Enabled = false; bloom = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("Sky") then
        local b = lg:FindFirstChildOfClass("Sky"):Clone()
        b.Parent = lg; sky = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("Atmosphere") then
        local b = lg:FindFirstChildOfClass("Atmosphere"):Clone()
        b.Parent = lg; atmosphere = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("BlurEffect") then
        lg:FindFirstChildOfClass("BlurEffect").Size = 0
        local b = lg:FindFirstChildOfClass("BlurEffect"):Clone()
        b.Parent = lg; b.Enabled = false; blur = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("DepthOfFieldEffect") then
        lg:FindFirstChildOfClass("DepthOfFieldEffect").Enabled = false
        local b = lg:FindFirstChildOfClass("DepthOfFieldEffect"):Clone()
        b.Parent = lg; b.Enabled = false; depth = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("ColorCorrectionEffect") then
        lg:FindFirstChildOfClass("ColorCorrectionEffect").Enabled = false
        local b = lg:FindFirstChildOfClass("ColorCorrectionEffect"):Clone()
        b.Parent = lg; b.Enabled = false; colorcor = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if lg:FindFirstChildOfClass("SunRaysEffect") then
        lg:FindFirstChildOfClass("SunRaysEffect").Enabled = false
        local b = lg:FindFirstChildOfClass("SunRaysEffect"):Clone()
        b.Parent = lg; b.Enabled = false; sray = b
        table.insert(S.restore, b); table.insert(S.new, b)
    end
    if not colorcor then colorcor = Instance.new("ColorCorrectionEffect", lg); colorcor.Enabled = false; table.insert(S.new, colorcor) end
    if not atmosphere then atmosphere = Instance.new("Atmosphere", lg); atmosphere.Density = 0; table.insert(S.new, atmosphere) end
    if not bloom then bloom = Instance.new("BloomEffect", lg); bloom.Enabled = false; table.insert(S.new, bloom) end
    if not blur then blur = Instance.new("BlurEffect", lg); blur.Size = 0; blur.Enabled = false; table.insert(S.new, blur) end
    if not depth then depth = Instance.new("DepthOfFieldEffect", lg); depth.Enabled = false; table.insert(S.new, depth) end
    if not sky then sky = Instance.new("Sky", lg); table.insert(S.new, sky) end
    if not sray then sray = Instance.new("SunRaysEffect", lg); sray.Enabled = false; table.insert(S.new, sray) end
    if terr and not cloud then
        cloud = Instance.new("Clouds", terr)
        cloud.Cover = 0; cloud.Density = 0
        table.insert(S.new, cloud)
    end
    defsky = {
        bk = sky.SkyboxBk, dn = sky.SkyboxDn, ft = sky.SkyboxFt,
        lt = sky.SkyboxLf, rt = sky.SkyboxRt, up = sky.SkyboxUp
    }
    for _, v in ipairs(S.restore) do v.Name = bestname end
    for _, v in ipairs(S.new) do v.Name = bestname end

    S.backup = {
        lighting = {
            ClockTime = lg.ClockTime, Ambient = lg.Ambient, Brightness = lg.Brightness,
            ColorShift_Bottom = lg.ColorShift_Bottom, ColorShift_Top = lg.ColorShift_Top,
            EnvironmentDiffuseScale = lg.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = lg.EnvironmentSpecularScale,
            GlobalShadows = lg.GlobalShadows, OutdoorAmbient = lg.OutdoorAmbient,
            technology = technology, GeographicLatitude = lg.GeographicLatitude,
            ExposureCompensation = lg.ExposureCompensation,
            FogEnd = lg.FogEnd, FogColor = lg.FogColor, FogStart = lg.FogStart
        },
        terrain = {
            WaterColor = terr and terr.WaterColor,
            WaterReflectance = terr and terr.WaterReflectance,
            WaterTransparency = terr and terr.WaterTransparency,
            WaterWaveSize = terr and terr.WaterWaveSize,
            WaterWaveSpeed = terr and terr.WaterWaveSpeed
        }
    }

    S.default = {
        yfbghj = lg.Ambient, tgvbyd = lg.ClockTime, ghuybhuyhj = lg.GeographicLatitude,
        khnbfth = lg.Brightness, hgyghkg = lg.ColorShift_Bottom, yfbhjku = lg.ColorShift_Top,
        ygyyfgvhbjytrt = lg.EnvironmentDiffuseScale, sdfcddc = lg.EnvironmentSpecularScale,
        hgnujuu7thgr = lg.GlobalShadows, hyhnngtf = lg.OutdoorAmbient, hdfr7thgr = lg.ExposureCompensation,
        fhnchvhfjsd = colorcor.Brightness, ugtbbjhygt = colorcor.Contrast,
        tfbghuugbnjhg = colorcor.Saturation, fvrtccvghghj = colorcor.TintColor,
        jnfdhbnfcvh = bloom.Intensity, fvtyghj = bloom.Size, ygbhnj = bloom.Threshold,
        njnfg = blur.Size, jdfkd = depth.FarIntensity, fvgsdfg = depth.FocusDistance,
        sdkvkflv = depth.InFocusRadius, hbjhd = depth.NearIntensity,
        gyhgtg = cloud and cloud.Cover or 0, ygbhggv = cloud and cloud.Density or 0,
        jghbjhgyfd = cloud and cloud.Color or Color3.new(1,1,1),
        shdbsnjfc = atmosphere.Density, skdjfkdm = atmosphere.Offset,
        sjdjncdjf = atmosphere.Color, efjdjfk = atmosphere.Decay,
        sejfd = atmosphere.Glare, jddfjsd = atmosphere.Haze
    }
    S.light = S.default

    local function loadShader(name)
        if S.shaderLoaded[name] then return S.shader[name] end
        local file = name
        if name == "evening" then file = "evening%2Cjson" end
        if name:find("lite") then
            file = name:gsub("lite", "") .. "1.json"
        else
            file = name .. ".json"
        end
        local ok, data = pcall(function()
            return fetch(randomstring .. "shr/" .. file)
        end)
        if ok and data then
            S.shader[name] = data
            S.shaderLoaded[name] = true
            return data
        end
        return nil
    end

    S.setShader = function(name)
        local data = loadShader(name)
        if data then S.light = data end
    end

    local function applySky()
        if not sky then return end
        if S.wshade then
            sky.SkyboxBk = S.cussky.bk
            sky.SkyboxDn = S.cussky.dn
            sky.SkyboxFt = S.cussky.ft
            sky.SkyboxLf = S.cussky.lt
            sky.SkyboxRt = S.cussky.rt
            sky.SkyboxUp = S.cussky.up
        else
            sky.SkyboxBk = defsky.bk
            sky.SkyboxDn = defsky.dn
            sky.SkyboxFt = defsky.ft
            sky.SkyboxLf = defsky.lt
            sky.SkyboxRt = defsky.rt
            sky.SkyboxUp = defsky.up
        end
    end

    local function applyEffects()
        local L = S.light or S.default
        colorcor.Brightness = L.fhnchvhfjsd
        colorcor.Contrast = L.ugtbbjhygt
        colorcor.Saturation = L.tfbghuugbnjhg
        colorcor.TintColor = L.fvrtccvghghj
        colorcor.Enabled = S.wshade and S.wl.cor
        blur.Enabled = S.wshade and S.wl.blr
        bloom.Enabled = S.wshade and S.wl.bl
        bloom.Intensity = L.jnfdhbnfcvh
        bloom.Size = L.fvtyghj
        bloom.Threshold = L.ygbhnj
        blur.Size = L.njnfg
    end

    local function applyLighting()
        if S.wshade and S.light then
            local L = S.light
            lg.Ambient = L.yfbghj
            lg.ClockTime = L.tgvbyd
            lg.GeographicLatitude = L.ghuybhuyhj
            lg.Brightness = L.khnbfth
            lg.ColorShift_Bottom = L.hgyghkg
            lg.ColorShift_Top = L.yfbhjku
            lg.EnvironmentDiffuseScale = L.ygyyfgvhbjytrt
            lg.EnvironmentSpecularScale = L.sdfcddc
            lg.GlobalShadows = L.hgnujuu7thgr
            lg.OutdoorAmbient = L.hyhnngtf
            lg.ExposureCompensation = L.hdfr7thgr
            lg.FogEnd = math.huge
            lg.FogColor = Color3.fromRGB(255, 255, 255)
            lg.FogStart = math.huge
        else
            local B = S.backup.lighting
            lg.Ambient = B.Ambient
            lg.ClockTime = B.ClockTime
            lg.Brightness = B.Brightness
            lg.GlobalShadows = B.GlobalShadows
            lg.OutdoorAmbient = B.OutdoorAmbient
            lg.ExposureCompensation = B.ExposureCompensation
            lg.FogEnd = B.FogEnd
            lg.FogColor = B.FogColor
            lg.FogStart = B.FogStart
        end
    end

    local function applyAtmosphere()
        if S.wshade and S.light then
            local L = S.light
            if cloud then
                cloud.Cover = L.gyhgtg
                cloud.Density = L.ygbhggv
                cloud.Color = L.jghbjhgyfd
            end
            atmosphere.Density = L.shdbsnjfc
            atmosphere.Offset = L.skdjfkdm
            atmosphere.Color = L.sjdjncdjf
            atmosphere.Decay = L.efjdjfk
            atmosphere.Glare = L.sejfd
            atmosphere.Haze = L.jddfjsd
        else
            if cloud then
                cloud.Cover = 0
                cloud.Density = 0
            end
            local D = S.default
            atmosphere.Density = D.shdbsnjfc
            atmosphere.Offset = D.skdjfkdm
            atmosphere.Color = D.sjdjncdjf
            atmosphere.Decay = D.efjdjfk
            atmosphere.Glare = D.sejfd
            atmosphere.Haze = D.jddfjsd
        end
    end

    local function applyDepth()
        if S.wshade and S.light then
            local L = S.light
            depth.FarIntensity = L.jdfkd
            depth.FocusDistance = L.fvgsdfg
            depth.InFocusRadius = L.sdkvkflv
            depth.NearIntensity = L.hbjhd
            depth.Enabled = S.wl.dof
            sray.Enabled = S.wl.rays
        else
            depth.Enabled = false
            sray.Enabled = false
        end
    end

    local function applyTerrain()
        if not terr then return end
        if S.wshade then return end
        local B = S.backup.terrain
        if B.WaterColor then terr.WaterColor = B.WaterColor end
        if B.WaterReflectance then terr.WaterReflectance = B.WaterReflectance end
        if B.WaterTransparency then terr.WaterTransparency = B.WaterTransparency end
        if B.WaterWaveSize then terr.WaterWaveSize = B.WaterWaveSize end
        if B.WaterWaveSpeed then terr.WaterWaveSpeed = B.WaterWaveSpeed end
    end

    rs.RenderStepped:Connect(function()
        applySky()
        applyLighting()
        applyEffects()
        applyAtmosphere()
        applyDepth()
        applyTerrain()
    end)

    S.shp = shp
    S.lg = lg
    S.technology = technology
    S.terr = terr
end

_G.Slayer = _G.Slayer or {}
initSlayerShaders()

local S = _G.Slayer

Home:AddSection({ Name = "Controle Geral" })
Home:AddToggle({
    Name = "Enable Shaders",
    Default = false,
    Callback = function(Value)
        S.wshade = Value
        pcall(function()
            for _, v in ipairs(S.restore) do
                if not v:IsA("Atmosphere") and not v:IsA("Sky") then
                    v.Enabled = false
                end
            end
            for _, v in ipairs(S.new) do
                if not v:IsA("Atmosphere") and not v:IsA("Sky") then
                    v.Enabled = Value
                end
            end
            S.shp(S.lg, "Technology", Value and S.wl.tech or S.technology)
        end)
    end
})

local function toggleShader(name, key)
    Home:AddToggle({
        Name = name,
        Default = false,
        Callback = function(v)
            if v then
                S.setShader(key)
            elseif S.light == S.shader[key] then
                S.light = S.default
            end
        end
    })
end
Home:AddSection({ Name = "Effects" })
Home:AddToggle({Name = "Sunflare", Default = false, Callback = function(v) S.wl.sflare = v end})
Home:AddToggle({Name = "Motion Blur", Default = false, Callback = function(v) S.wl.mblur = v end})
Home:AddToggle({Name = "Blur Effect", Default = false, Callback = function(v) S.wl.blr = v end})
Home:AddToggle({Name = "Bloom", Default = true, Callback = function(v) S.wl.bl = v end})
Home:AddToggle({Name = "Color Correction", Default = true, Callback = function(v) S.wl.cor = v end})
Home:AddToggle({Name = "Depth Of Field", Default = true, Callback = function(v) S.wl.dof = v end})
Home:AddToggle({Name = "Sunrays", Default = false, Callback = function(v) S.wl.rays = v end})

Home:AddSection({ Name = "Color" })
toggleShader("Black", "black")
toggleShader("Green", "green")
toggleShader("Red", "red")
toggleShader("Yellow", "yellow")
toggleShader("Pink", "pink")
toggleShader("Gray", "gray")
toggleShader("White", "white")
toggleShader("Purple", "purple")

Home:AddSection({ Name = "Color Lite" })
toggleShader("Black Lite", "blacklite")
toggleShader("Green Lite", "greenlite")
toggleShader("Red Lite", "redlite")
toggleShader("Yellow Lite", "yellowlite")
toggleShader("Pink Lite", "pinklite")
toggleShader("Gray Lite", "graylite")
toggleShader("White Lite", "whitelite")
toggleShader("Purple Lite", "purplelite")

Home:AddSection({ Name = "Time" })
toggleShader("Morning", "morning")
toggleShader("Midday", "midday")
toggleShader("Afternoon", "afternoon")
toggleShader("Evening", "evening")
toggleShader("Night", "night")
toggleShader("Midnight", "midnight")

Home:AddSection({ Name = "Time Lite" })
toggleShader("Morning Lite", "morninglite")
toggleShader("Midday Lite", "middaylite")
toggleShader("Afternoon Lite", "afternoonlite")
toggleShader("Evening Lite", "eveninglite")
toggleShader("Night Lite", "nightlite")
toggleShader("Midnight Lite", "midnightlite")

Home:AddSection({ Name = "Weather" })
toggleShader("Rain", "rain")
toggleShader("Snow", "snow")
toggleShader("Fog", "fog")
toggleShader("Sunny", "sunny")
toggleShader("Cloudy", "cloudy")
toggleShader("Storm", "storm")

Home:AddSection({ Name = "Season" })
toggleShader("Autumn", "autumn")
toggleShader("Spring", "spring")
toggleShader("Summer", "summer")
toggleShader("Winter", "winter")
OrionLib:Init()


end
            },

            { name = "AllHouseKill", usage = ";AllHouseKill on/off", desc = "Espalha props ao redor dos jogadores e puxa todos para sua casa", exec = function(args)
    local state = args[1] and args[1]:lower()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer

    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    local function getHouseModel()
        local lots = Workspace:FindFirstChild("001_Lots")
        if not lots then return nil end
        local house = lots:FindFirstChild(player.Name .. "House")
        if not house then return nil end
        local picked = house:FindFirstChild("HousePickedByPlayer")
        if not picked then return nil end
        return picked:FindFirstChild("HouseModel")
    end

    local function getEvent()
        local model = getHouseModel()
        if not model then return nil end
        return model:FindFirstChild("Permissions:Disallow")
    end

    local function getHouseCenter()
        local model = getHouseModel()
        if not model then return nil end
        if model.PrimaryPart then return model.PrimaryPart.CFrame end
        local sum, count = Vector3.zero, 0
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                sum = sum + part.Position
                count = count + 1
            end
        end
        if count == 0 then return nil end
        return CFrame.new(sum / count)
    end

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        table.sort(list, function(a, b)
            local na = tonumber(a.Name:match("%d+$")) or 0
            local nb = tonumber(b.Name:match("%d+$")) or 0
            return na < nb
        end)
        return list
    end

    local function getTargets()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    table.insert(list, p)
                end
            end
        end
        return list
    end

    if state == "off" then
        _G.AllHouseKillAtivo = false
        if _G.AllHouseKillThread then
            pcall(function() task.cancel(_G.AllHouseKillThread) end)
            _G.AllHouseKillThread = nil
        end
        if _G.AllHouseKillBringThread then
            pcall(function() task.cancel(_G.AllHouseKillBringThread) end)
            _G.AllHouseKillBringThread = nil
        end
        if _G.AllHouseKillProps then
            for _, prop in ipairs(_G.AllHouseKillProps) do
                if prop and prop.Parent and Remote then
                    pcall(function() Remote:InvokeServer("EndPreview", prop) end)
                end
            end
            _G.AllHouseKillProps = nil
        end
        return
    end

    if state ~= "on" then return end

    if _G.AllHouseKillThread then pcall(function() task.cancel(_G.AllHouseKillThread) end) _G.AllHouseKillThread = nil end
    if _G.AllHouseKillBringThread then pcall(function() task.cancel(_G.AllHouseKillBringThread) end) _G.AllHouseKillBringThread = nil end

    _G.AllHouseKillAtivo = true

    local Event = getEvent()
    local myProps = getMyProps()
    _G.AllHouseKillProps = {}

    for _, prop in ipairs(myProps) do
        if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end
        table.insert(_G.AllHouseKillProps, prop)
        task.wait(0.04)
    end

    _G.AllHouseKillThread = task.spawn(function()
        while _G.AllHouseKillAtivo do
            local alvos = getTargets()
            for _, alvo in ipairs(alvos) do
                if Event then
                    pcall(function() Event:FireServer(alvo) end)
                end
                task.wait(0.04)
            end
            task.wait(0.04)
        end
    end)

    _G.AllHouseKillBringThread = task.spawn(function()
        while _G.AllHouseKillAtivo do
            local alvos = getTargets()
            local houseCF = getHouseCenter()
            local totalAlvos = #alvos

            if totalAlvos > 0 then
                local totalProps = #_G.AllHouseKillProps
                local propsPorAlvo = math.max(1, math.floor(totalProps / totalAlvos))
                local resto = totalProps % totalAlvos
                local index = 1

                for idxAlvo, alvo in ipairs(alvos) do
                    local targetChar = alvo.Character
                    if targetChar and houseCF then
                        local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                        local torso = targetChar:FindFirstChild("UpperTorso") or targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("HumanoidRootPart")
                        if torso and humanoid and humanoid.Health > 0 then
                            local qtd = propsPorAlvo + (idxAlvo <= resto and 1 or 0)
                            local isSitting = humanoid.Sit
                            local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                            local zOffset = isMoving and 6 or 0.1
                            local baseCF = isSitting and houseCF or torso.CFrame

                            if isSitting then
                                for i = 1, qtd do
                                    local prop = _G.AllHouseKillProps[index]
                                    index = index + 1
                                    if prop and prop.Parent and Remote then
                                        local angle = ((i - 1) / math.max(qtd, 1)) * math.pi * 2
                                        local radius = 1.25
                                        local offsetX = math.cos(angle) * radius
                                        local offsetZ = math.sin(angle) * radius
                                        local targetCF = baseCF * CFrame.new(offsetX, 0, offsetZ - 2)
                                        task.spawn(function()
                                            pcall(function()
                                                Remote:InvokeServer("SetCurrentCFrame", prop, targetCF)
                                            end)
                                        end)
                                    end
                                end
                            else
                                for i = 1, qtd do
                                    local prop = _G.AllHouseKillProps[index]
                                    index = index + 1
                                    if prop and prop.Parent and Remote then
                                        local angle = ((i - 1) / math.max(qtd, 1)) * math.pi * 2
                                        local radius = 1.25
                                        local offsetX = math.cos(angle) * radius
                                        local offsetZ = math.sin(angle) * radius
                                        local targetCF = baseCF * CFrame.new(offsetX, -1, -zOffset + offsetZ)
                                        task.spawn(function()
                                            pcall(function()
                                                Remote:InvokeServer("SetCurrentCFrame", prop, targetCF)
                                            end)
                                        end)
                                        task.wait(0.04)
                                    end
                                end
                            end
                        end
                    end
                end
            end
            task.wait(0.04)
        end
        _G.AllHouseKillBringThread = nil
    end)
end },
 { name = "TrollingHouse", usage = ";TrollingHouse on [nick] / ;TrollingHouse off", desc = "Usa todos os props para puxar o jogador e ativa o Disallow da sua casa", exec = function(args)
    local state = args[1] and args[1]:lower()
    local query = args[2]
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer
    local Remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PropEditable_Request")

    local function acharAlvo(nome)
        if not nome then return nil end
        nome = nome:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                local n = p.Name:lower()
                local d = p.DisplayName:lower()
                if n:sub(1, #nome) == nome or d:sub(1, #nome) == nome or n:find(nome, 1, true) or d:find(nome, 1, true) then
                    return p
                end
            end
        end
        return nil
    end

    local function getHouseModel()
        local lots = Workspace:FindFirstChild("001_Lots")
        if not lots then return nil end
        local house = lots:FindFirstChild(player.Name .. "House")
        if not house then return nil end
        local picked = house:FindFirstChild("HousePickedByPlayer")
        if not picked then return nil end
        return picked:FindFirstChild("HouseModel")
    end

    local function getEvent()
        local model = getHouseModel()
        if not model then return nil end
        return model:FindFirstChild("Permissions:Disallow")
    end

    local function getHouseCenter()
        local model = getHouseModel()
        if not model then return nil end
        if model.PrimaryPart then
            return model.PrimaryPart.CFrame
        end
        local sum = Vector3.zero
        local count = 0
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                sum = sum + part.Position
                count = count + 1
            end
        end
        if count == 0 then return nil end
        return CFrame.new(sum / count)
    end

    local function getMyProps()
        local folder = Workspace:FindFirstChild("WorkspaceCom") and Workspace.WorkspaceCom:FindFirstChild("001_TrafficCones")
        if not folder then return {} end
        local list = {}
        for _, obj in ipairs(folder:GetChildren()) do
            if string.find(obj.Name, "Prop" .. player.Name) then
                table.insert(list, obj)
            end
        end
        table.sort(list, function(a, b)
            local na = tonumber(a.Name:match("%d+$")) or 0
            local nb = tonumber(b.Name:match("%d+$")) or 0
            return na < nb
        end)
        return list
    end

    if state == "off" then
        _G.TrollingHouseAtivo = false
        if _G.TrollingHouseThread then
            pcall(function() task.cancel(_G.TrollingHouseThread) end)
            _G.TrollingHouseThread = nil
        end
        if _G.TrollingHouseBringThread then
            pcall(function() task.cancel(_G.TrollingHouseBringThread) end)
            _G.TrollingHouseBringThread = nil
        end
        if _G.TrollingHouseProps then
            for _, prop in ipairs(_G.TrollingHouseProps) do
                if prop and prop.Parent and Remote then
                    pcall(function() Remote:InvokeServer("EndPreview", prop) end)
                end
            end
            _G.TrollingHouseProps = nil
        end
        _G.TrollingHouseAlvo = nil
        return
    end

    if state ~= "on" then return end
    if not query then return end

    local alvo = acharAlvo(query)
    if not alvo then return end

    if _G.TrollingHouseThread then
        pcall(function() task.cancel(_G.TrollingHouseThread) end)
        _G.TrollingHouseThread = nil
    end
    if _G.TrollingHouseBringThread then
        pcall(function() task.cancel(_G.TrollingHouseBringThread) end)
        _G.TrollingHouseBringThread = nil
    end

    _G.TrollingHouseAlvo = alvo
    _G.TrollingHouseAtivo = true

    local Event = getEvent()
    if Event then
        _G.TrollingHouseThread = task.spawn(function()
            while _G.TrollingHouseAtivo do
                pcall(function() Event:FireServer(alvo) end)
                task.wait(0.35)
            end
        end)
    end

    local myProps = getMyProps()
    if #myProps == 0 then return end

    _G.TrollingHouseProps = {}
    for _, prop in ipairs(myProps) do
        if Remote then pcall(function() Remote:InvokeServer("BeginPreview", prop) end) end
        table.insert(_G.TrollingHouseProps, prop)
    end

    _G.TrollingHouseBringThread = task.spawn(function()
        local currentCFs = {}
        while _G.TrollingHouseAtivo and _G.TrollingHouseAlvo and _G.TrollingHouseAlvo.Parent do
            local targetChar = _G.TrollingHouseAlvo.Character
            local houseCF = getHouseCenter()
            if targetChar then
                local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
                local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                if hrp and humanoid and humanoid.Health > 0 then
                    local propCount = #_G.TrollingHouseProps
                    local isSitting = humanoid.Sit
                    local isMoving = humanoid.MoveDirection.Magnitude > 0.1
                    local zOffset = isMoving and 6 or 0.1
                    local baseCF = isSitting and houseCF or hrp.CFrame

                    for i, prop in ipairs(_G.TrollingHouseProps) do
                        if prop and prop.Parent and Remote then
                            local angle = ((i - 1) / math.max(propCount, 1)) * math.pi * 2
                            local radius = 2
                            local offsetX = math.cos(angle) * radius
                            local offsetZ = math.sin(angle) * radius

                            local targetCF
                            if isSitting then
                                targetCF = baseCF * CFrame.new(offsetX, 0, offsetZ - 2)
                            else
                                targetCF = baseCF * CFrame.new(offsetX, -1, -zOffset + offsetZ)
                            end

                            if currentCFs[i] then
                                currentCFs[i] = currentCFs[i]:Lerp(targetCF, 0.35)
                            else
                                currentCFs[i] = targetCF
                            end

                            local cfParaEnviar = currentCFs[i]

                            task.delay((i - 1) * 0.02, function()
                                pcall(function()
                                    Remote:InvokeServer("SetCurrentCFrame", prop, cfParaEnviar)
                                end)
                            end)
                        end
                    end
                end
            end
            task.wait(0.06)
        end
        _G.TrollingHouseBringThread = nil
    end)
end },

            {

                name = "HubViewPriceSkin",
                usage = ";HubViewPriceSkin",
                exec = function(args)
                     LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
       local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local IMAGE_BACKGROUND = "rbxassetid://104871363875385"
local SEARCH_ICON = "rbxassetid://79859235777238"

local WHITE = Color3.fromRGB(255, 255, 255)
local SOFT = Color3.fromRGB(220, 220, 225)
local GRAY = Color3.fromRGB(150, 150, 158)
local MUTED = Color3.fromRGB(120, 120, 128)
local DARK = Color3.fromRGB(14, 14, 16)
local DARKER = Color3.fromRGB(6, 6, 8)

local old = PlayerGui:FindFirstChild("PlayerCatalog")
if old then
    old:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PlayerCatalog"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 100
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0.42, 0, 0.72, 0)
Main.Position = UDim2.new(0.29, 0, 0.14, 0)
Main.BackgroundColor3 = DARKER
Main.BackgroundTransparency = 0
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = Main

local Scale = Instance.new("UIScale")
Scale.Parent = Main

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    Scale.Scale = math.clamp(math.min(viewport.X / 1100, viewport.Y / 800), 0.42, 1)
end

updateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local Background = Instance.new("ImageLabel")
Background.Name = "Background"
Background.Size = UDim2.fromScale(1, 1)
Background.Position = UDim2.fromScale(0, 0)
Background.BackgroundColor3 = DARKER
Background.BackgroundTransparency = 0
Background.BorderSizePixel = 0
Background.Image = IMAGE_BACKGROUND
Background.ImageTransparency = 0.5
Background.ScaleType = Enum.ScaleType.Crop
Background.ZIndex = 1
Background.Parent = Main

local BackgroundCorner = Instance.new("UICorner")
BackgroundCorner.CornerRadius = UDim.new(0, 16)
BackgroundCorner.Parent = Background

local DarkOverlay = Instance.new("Frame")
DarkOverlay.Name = "DarkOverlay"
DarkOverlay.Size = UDim2.fromScale(1, 1)
DarkOverlay.Position = UDim2.fromScale(0, 0)
DarkOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DarkOverlay.BackgroundTransparency = 0.6
DarkOverlay.BorderSizePixel = 0
DarkOverlay.ZIndex = 2
DarkOverlay.Parent = Main

local DarkOverlayCorner = Instance.new("UICorner")
DarkOverlayCorner.CornerRadius = UDim.new(0, 16)
DarkOverlayCorner.Parent = DarkOverlay

local Border = Instance.new("UIStroke")
Border.Color = WHITE
Border.Thickness = 1.5
Border.Transparency = 0.15
Border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
Border.Parent = Main

local Header = Instance.new("TextLabel")
Header.Name = "Title"
Header.Size = UDim2.new(1, -76, 0, 28)
Header.Position = UDim2.new(0, 12, 0, 8)
Header.BackgroundTransparency = 1
Header.Text = "View Price Skins"
Header.TextColor3 = WHITE
Header.Font = Enum.Font.Gotham
Header.TextSize = 14
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.ZIndex = 4
Header.Parent = Main

local Minimize = Instance.new("TextButton")
Minimize.Name = "Minimize"
Minimize.Size = UDim2.fromOffset(22, 22)
Minimize.Position = UDim2.new(1, -56, 0, 8)
Minimize.BackgroundColor3 = DARK
Minimize.BackgroundTransparency = 0.2
Minimize.Text = "−"
Minimize.TextColor3 = WHITE
Minimize.TextSize = 14
Minimize.Font = Enum.Font.GothamBold
Minimize.ZIndex = 5
Minimize.Parent = Main

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 6)
MinimizeCorner.Parent = Minimize

local MinimizeStroke = Instance.new("UIStroke")
MinimizeStroke.Color = WHITE
MinimizeStroke.Thickness = 1
MinimizeStroke.Transparency = 0.4
MinimizeStroke.Parent = Minimize

local Close = Instance.new("TextButton")
Close.Name = "Close"
Close.Size = UDim2.fromOffset(22, 22)
Close.Position = UDim2.new(1, -30, 0, 8)
Close.BackgroundColor3 = DARK
Close.BackgroundTransparency = 0.2
Close.Text = "X"
Close.TextColor3 = WHITE
Close.TextSize = 11
Close.Font = Enum.Font.Gotham
Close.ZIndex = 5
Close.Parent = Main

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = Close

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = WHITE
CloseStroke.Thickness = 1
CloseStroke.Transparency = 0.4
CloseStroke.Parent = Close

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, 0, 1, -42)
Content.Position = UDim2.new(0, 0, 0, 42)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ZIndex = 3
Content.Parent = Main

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "PlayerSearch"
SearchBox.Size = UDim2.new(1, -60, 0, 28)
SearchBox.Position = UDim2.new(0, 10, 0, 0)
SearchBox.BackgroundColor3 = DARK
SearchBox.BackgroundTransparency = 0.2
SearchBox.BorderSizePixel = 0
SearchBox.PlaceholderText = "Nick ou DisplayName..."
SearchBox.PlaceholderColor3 = MUTED
SearchBox.Text = ""
SearchBox.TextColor3 = WHITE
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 4
SearchBox.Parent = Content

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 8)
SearchCorner.Parent = SearchBox

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Color = WHITE
SearchStroke.Thickness = 1
SearchStroke.Transparency = 0.35
SearchStroke.Parent = SearchBox

local SearchButton = Instance.new("ImageButton")
SearchButton.Name = "SearchButton"
SearchButton.Size = UDim2.fromOffset(28, 28)
SearchButton.Position = UDim2.new(1, -40, 0, 0)
SearchButton.BackgroundColor3 = DARK
SearchButton.BackgroundTransparency = 0.15
SearchButton.Image = SEARCH_ICON
SearchButton.ScaleType = Enum.ScaleType.Fit
SearchButton.ZIndex = 5
SearchButton.Parent = Content

local SearchCorner2 = Instance.new("UICorner")
SearchCorner2.CornerRadius = UDim.new(0, 8)
SearchCorner2.Parent = SearchButton

local SearchStroke2 = Instance.new("UIStroke")
SearchStroke2.Color = WHITE
SearchStroke2.Thickness = 1
SearchStroke2.Transparency = 0.35
SearchStroke2.Parent = SearchButton

local ProfileCard = Instance.new("Frame")
ProfileCard.Name = "ProfileCard"
ProfileCard.Size = UDim2.new(1, -20, 0, 66)
ProfileCard.Position = UDim2.new(0, 10, 0, 36)
ProfileCard.BackgroundColor3 = DARK
ProfileCard.BackgroundTransparency = 0.3
ProfileCard.BorderSizePixel = 0
ProfileCard.ZIndex = 3
ProfileCard.Parent = Content

local ProfileCorner = Instance.new("UICorner")
ProfileCorner.CornerRadius = UDim.new(0, 12)
ProfileCorner.Parent = ProfileCard

local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = WHITE
ProfileStroke.Thickness = 1.2
ProfileStroke.Transparency = 0.35
ProfileStroke.Parent = ProfileCard

local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.Size = UDim2.fromOffset(46, 46)
Avatar.Position = UDim2.new(0, 10, 0, 10)
Avatar.BackgroundTransparency = 1
Avatar.Image = ""
Avatar.ZIndex = 4
Avatar.Parent = ProfileCard

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(0, 10)
AvatarCorner.Parent = Avatar

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = WHITE
AvatarStroke.Thickness = 1
AvatarStroke.Transparency = 0.3
AvatarStroke.Parent = Avatar

local ProfileName = Instance.new("TextLabel")
ProfileName.Name = "ProfileName"
ProfileName.Size = UDim2.new(1, -76, 0, 20)
ProfileName.Position = UDim2.new(0, 66, 0, 12)
ProfileName.BackgroundTransparency = 1
ProfileName.Text = "Nenhum jogador selecionado"
ProfileName.TextColor3 = WHITE
ProfileName.Font = Enum.Font.GothamMedium
ProfileName.TextSize = 11
ProfileName.TextXAlignment = Enum.TextXAlignment.Left
ProfileName.TextTruncate = Enum.TextTruncate.AtEnd
ProfileName.ZIndex = 4
ProfileName.Parent = ProfileCard

local ProfileUser = Instance.new("TextLabel")
ProfileUser.Name = "ProfileUser"
ProfileUser.Size = UDim2.new(1, -76, 0, 16)
ProfileUser.Position = UDim2.new(0, 66, 0, 34)
ProfileUser.BackgroundTransparency = 1
ProfileUser.Text = ""
ProfileUser.TextColor3 = GRAY
ProfileUser.Font = Enum.Font.Gotham
ProfileUser.TextSize = 9
ProfileUser.TextXAlignment = Enum.TextXAlignment.Left
ProfileUser.TextTruncate = Enum.TextTruncate.AtEnd
ProfileUser.ZIndex = 4
ProfileUser.Parent = ProfileCard

local Status = Instance.new("TextLabel")
Status.Name = "Status"
Status.Size = UDim2.new(1, -20, 0, 16)
Status.Position = UDim2.new(0, 10, 0, 108)
Status.BackgroundTransparency = 1
Status.Text = "Pesquise um jogador para listar os itens."
Status.TextColor3 = SOFT
Status.Font = Enum.Font.Gotham
Status.TextSize = 9
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.TextTruncate = Enum.TextTruncate.AtEnd
Status.ZIndex = 4
Status.Parent = Content

local List = Instance.new("ScrollingFrame")
List.Name = "Results"
List.Size = UDim2.new(1, -20, 1, -130)
List.Position = UDim2.new(0, 10, 0, 128)
List.BackgroundTransparency = 1
List.BorderSizePixel = 0
List.ScrollBarThickness = 3
List.ScrollBarImageColor3 = WHITE
List.ScrollBarImageTransparency = 0.4
List.CanvasSize = UDim2.new(0, 0, 0, 0)
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.ScrollingDirection = Enum.ScrollingDirection.Y
List.ZIndex = 3
List.Parent = Content

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

local Padding = Instance.new("UIPadding")
Padding.PaddingBottom = UDim.new(0, 6)
Padding.Parent = List

local minimized = false

Minimize.Activated:Connect(function()
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    minimized = not minimized

    if minimized then
        Content.Visible = false
        Main.Size = UDim2.new(0.42, 0, 0, 42)
        Minimize.Text = "+"
    else
        Content.Visible = true
        Main.Size = UDim2.new(0.42, 0, 0.72, 0)
        Minimize.Text = "−"
    end
end)

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = object
end

local function addStroke(object, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or WHITE
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0.35
    stroke.Parent = object
end

local function clearResults()
    for _, child in ipairs(List:GetChildren()) do
        if child ~= Layout and child ~= Padding then
            child:Destroy()
        end
    end
end

local function addResult(itemName, itemType, assetId, price, creatorName)
    local row = Instance.new("Frame")
    row.Name = "Item"
    row.Size = UDim2.new(1, -6, 0, 96)
    row.BackgroundTransparency = 0.25
    row.BackgroundColor3 = DARK
    row.BorderSizePixel = 0
    row.ZIndex = 4
    row.Parent = List

    addCorner(row, 12)
    addStroke(row, WHITE, 1, 0.4)

    local thumbnail = Instance.new("ImageLabel")
    thumbnail.Name = "Thumbnail"
    thumbnail.Size = UDim2.fromOffset(50, 50)
    thumbnail.Position = UDim2.new(0, 10, 0, 10)
    thumbnail.BackgroundTransparency = 1
    thumbnail.Image = "rbxthumb://type=Asset&id=" .. tostring(assetId) .. "&w=150&h=150"
    thumbnail.ScaleType = Enum.ScaleType.Fit
    thumbnail.ZIndex = 5
    thumbnail.Parent = row

    addCorner(thumbnail, 8)

    local name = Instance.new("TextLabel")
    name.Name = "ItemName"
    name.Size = UDim2.new(1, -150, 0, 20)
    name.Position = UDim2.new(0, 70, 0, 8)
    name.BackgroundTransparency = 1
    name.Text = tostring(itemName)
    name.TextColor3 = WHITE
    name.Font = Enum.Font.GothamMedium
    name.TextSize = 11
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.TextTruncate = Enum.TextTruncate.AtEnd
    name.ZIndex = 5
    name.Parent = row

    local details = Instance.new("TextLabel")
    details.Name = "Details"
    details.Size = UDim2.new(1, -150, 0, 14)
    details.Position = UDim2.new(0, 70, 0, 28)
    details.BackgroundTransparency = 1
    details.Text = tostring(itemType) .. " | " .. tostring(creatorName or "Desconhecido")
    details.TextColor3 = GRAY
    details.Font = Enum.Font.Gotham
    details.TextSize = 9
    details.TextXAlignment = Enum.TextXAlignment.Left
    details.TextTruncate = Enum.TextTruncate.AtEnd
    details.ZIndex = 5
    details.Parent = row

    local idLabel = Instance.new("TextLabel")
    idLabel.Name = "AssetId"
    idLabel.Size = UDim2.new(1, -150, 0, 14)
    idLabel.Position = UDim2.new(0, 70, 0, 44)
    idLabel.BackgroundTransparency = 1
    idLabel.Text = "ID: " .. tostring(assetId)
    idLabel.TextColor3 = SOFT
    idLabel.Font = Enum.Font.Gotham
    idLabel.TextSize = 9
    idLabel.TextXAlignment = Enum.TextXAlignment.Left
    idLabel.TextTruncate = Enum.TextTruncate.AtEnd
    idLabel.ZIndex = 5
    idLabel.Parent = row

    local priceLabel = Instance.new("TextLabel")
    priceLabel.Name = "Price"
    priceLabel.Size = UDim2.new(0, 68, 0, 14)
    priceLabel.Position = UDim2.new(1, -78, 0, 8)
    priceLabel.BackgroundTransparency = 1
    priceLabel.Text = price == nil and "Indisponível" or (price == 0 and "Grátis" or (tostring(price) .. " R$"))
    priceLabel.TextColor3 = SOFT
    priceLabel.Font = Enum.Font.GothamMedium
    priceLabel.TextSize = 9
    priceLabel.TextXAlignment = Enum.TextXAlignment.Right
    priceLabel.ZIndex = 5
    priceLabel.Parent = row

    local openButton = Instance.new("TextButton")
    openButton.Name = "OpenItem"
    openButton.Size = UDim2.new(0, 68, 0, 20)
    openButton.Position = UDim2.new(1, -78, 0, 26)
    openButton.BackgroundColor3 = DARKER
    openButton.BackgroundTransparency = 0.15
    openButton.Text = "VER ITEM"
    openButton.TextColor3 = WHITE
    openButton.Font = Enum.Font.GothamMedium
    openButton.TextSize = 8
    openButton.ZIndex = 6
    openButton.Parent = row

    addCorner(openButton, 8)
    addStroke(openButton, WHITE, 1, 0.35)

    local copyButton = Instance.new("TextButton")
    copyButton.Name = "CopyId"
    copyButton.Size = UDim2.new(0, 68, 0, 20)
    copyButton.Position = UDim2.new(1, -78, 0, 50)
    copyButton.BackgroundColor3 = DARKER
    copyButton.BackgroundTransparency = 0.15
    copyButton.Text = "COPIAR ID"
    copyButton.TextColor3 = WHITE
    copyButton.Font = Enum.Font.GothamMedium
    copyButton.TextSize = 8
    copyButton.ZIndex = 6
    copyButton.Parent = row

    addCorner(copyButton, 8)
    addStroke(copyButton, WHITE, 1, 0.35)

    openButton.Activated:Connect(function()
        LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
        local url = "https://www.roblox.com/catalog/" .. tostring(assetId)

        if typeof(setclipboard) == "function" then
            pcall(setclipboard, url)
            Status.Text = "Link copiado: " .. tostring(itemName)
        else
            Status.Text = url
        end
    end)

    copyButton.Activated:Connect(function()
        LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
        if typeof(setclipboard) == "function" then
            pcall(setclipboard, tostring(assetId))
            Status.Text = "ID copiado: " .. tostring(assetId)
        else
            Status.Text = "ID: " .. tostring(assetId)
        end
    end)
end

local function getPrice(assetId)
    local success, info = pcall(function()
        LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
        return MarketplaceService:GetProductInfo(assetId, Enum.InfoType.Asset)
    end)

    if success and info then
        return info.PriceInRobux, info.Creator and info.Creator.Name or "Roblox"
    end

    return nil, "Desconhecido"
end

local function addAsset(assetId, itemName, itemType)
    if not assetId or assetId <= 0 then
        return
    end

    local price, creator = getPrice(assetId)
    addResult(itemName, itemType, assetId, price, creator)
end

local function getPlayerBySearch(query)
    local lowered = string.lower(query)

    for _, player in ipairs(Players:GetPlayers()) do
        if string.lower(player.Name) == lowered
            or string.lower(player.DisplayName) == lowered then
            return player.UserId, player.Name, player.DisplayName
        end
    end

    local success, userId = pcall(function()
        LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
        return Players:GetUserIdFromNameAsync(query)
    end)

    if success and userId then
        return userId, query, query
    end

    return nil
end

local busy = false

local function searchPlayer()
    if busy then return end

    local query = string.gsub(SearchBox.Text, "^%s*(.-)%s*$", "%1")

    if query == "" then
        Status.Text = "Digite um nick ou DisplayName."
        return
    end

    busy = true
    clearResults()
    Avatar.Image = ""
    ProfileName.Text = "Pesquisando..."
    ProfileUser.Text = ""
    Status.Text = "Buscando jogador..."

    task.spawn(function()
        LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
        local userId, username, displayName = getPlayerBySearch(query)

        if not userId then
            ProfileName.Text = "Jogador não encontrado"
            ProfileUser.Text = ""
            Status.Text = "Confira o username e tente novamente."
            busy = false
            return
        end

        ProfileName.Text = displayName or username
        ProfileUser.Text = "@" .. tostring(username) .. " | ID: " .. tostring(userId)
        Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
        Status.Text = "Carregando corpo, roupas e acessórios..."

        local success, description = pcall(function()
            LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
            return Players:GetHumanoidDescriptionFromUserIdAsync(userId)
        end)

        if not success or not description then
            Status.Text = "Não foi possível carregar o avatar."
            busy = false
            return
        end

        local found = 0

        local bodyParts = {
            {name = "Cabeça (Head)", id = description.Head, kind = "Parte do corpo"},
            {name = "Torso", id = description.Torso, kind = "Parte do corpo"},
            {name = "Braço Esquerdo", id = description.LeftArm, kind = "Parte do corpo"},
            {name = "Braço Direito", id = description.RightArm, kind = "Parte do corpo"},
            {name = "Perna Esquerda", id = description.LeftLeg, kind = "Parte do corpo"},
            {name = "Perna Direita", id = description.RightLeg, kind = "Parte do corpo"},
            {name = "Camisa clássica", id = description.Shirt, kind = "Roupa"},
            {name = "Calça clássica", id = description.Pants, kind = "Roupa"},
            {name = "Camiseta clássica", id = description.GraphicTShirt, kind = "Roupa"},
            {name = "Rosto", id = description.Face, kind = "Corpo"}
        }

        for _, item in ipairs(bodyParts) do
            if item.id and item.id > 0 then
                addAsset(item.id, item.name, item.kind)
                found = found + 1
                task.wait(0.05)
            end
        end

        local successAccessories, accessories = pcall(function()
            LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
            return description:GetAccessories(true)
        end)

        if successAccessories and accessories then
            for _, accessory in ipairs(accessories) do
                local assetId = accessory.AssetId

                if assetId and assetId > 0 then
                    addAsset(assetId, tostring(accessory.AccessoryType or "Acessório"), "Acessório")
                    found = found + 1
                    task.wait(0.05)
                end
            end
        end

        local successEmotes, emotes = pcall(function()
            LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
            return description:GetEmotes()
        end)

        if successEmotes and emotes then
            for _, emote in ipairs(emotes) do
                local assetId = emote.AssetId

                if assetId and assetId > 0 then
                    addAsset(assetId, "Emote", "Emote")
                    found = found + 1
                    task.wait(0.05)
                end
            end
        end

        if found == 0 then
            Status.Text = "Nenhum item encontrado."
        else
            Status.Text = tostring(found) .. " itens encontrados."
        end

        busy = false
    end)
end

SearchButton.Activated:Connect(searchPlayer)

SearchBox.FocusLost:Connect(function(enterPressed)
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    if enterPressed then
        searchPlayer()
    end
end)

Close.Activated:Connect(function()
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    ScreenGui:Destroy()
end)

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    if not dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    LPH_ATTRIBUTES(VM(ONYX), PRESET(SECURE), OPTIMIZE(2), ERROR_HANDLING(false))
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
                end
            },


    { name = "antprop", usage = ";antprop on/off", desc = "Anti prop", exec = function(args)
                local state = args[1] and args[1]:lower()
                if state == "on" then
                    if antiPropActive then return end
                    antiPropActive = true
                    local function startAntiProp()
                        local LocalPlayer = Player
                        local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                        local HRP = Character:WaitForChild("HumanoidRootPart")
                        local OriginalCFrame = HRP.CFrame
                        HRP.CFrame = CFrame.new(266, 23, 229)
                        task.wait(1)
                        pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Lot:Claim"):InvokeServer(3) end)
                        task.wait(0.5)
                        pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Lot:BuildProperty"):InvokeServer(3, "005_Motel") end)
                        task.wait(1)
                        HRP.CFrame = OriginalCFrame
                        antiPropThread = task.spawn(function()
                            local SavedCFrame = nil
                            local Teleported = false
                            local TeleportTime = 0
                            while antiPropActive do
                                pcall(function()
                                    Character = LocalPlayer.Character
                                    HRP = Character and Character:FindFirstChild("HumanoidRootPart")
                                    if not HRP then return end
                                    local CheckPart = Character:FindFirstChild("UpperTorso") or Character:FindFirstChild("Torso") or HRP
                                    local WorkspaceCom = workspace:FindFirstChild("WorkspaceCom")
                                    local TrafficCones = WorkspaceCom and WorkspaceCom:FindFirstChild("001_TrafficCones")
                                    local PropDetected = false
                                    if TrafficCones then
                                        for _, obj in ipairs(TrafficCones:GetDescendants()) do
                                            if obj:IsA("BasePart") and (obj.Position - CheckPart.Position).Magnitude <= 4 then
                                                PropDetected = true
                                                break
                                            end
                                        end
                                    end
                                    local HouseModel = workspace:WaitForChild("001_Lots"):WaitForChild(LocalPlayer.Name .. "House"):WaitForChild("HousePickedByPlayer"):WaitForChild("HouseModel")
                                    local ClearProps = HouseModel:WaitForChild("Permissions:ClearProps")
                                    if PropDetected then
                                        if not Teleported then
                                            SavedCFrame = HRP.CFrame
                                            local HousePart = HouseModel.PrimaryPart or HouseModel:FindFirstChildWhichIsA("BasePart")
                                            if HousePart then HRP.CFrame = HousePart.CFrame + Vector3.new(0, 5, 0) end
                                            Teleported = true
                                            TeleportTime = tick()
                                        end
                                        pcall(function() ClearProps:InvokeServer() end)
                                    else
                                        if Teleported then
                                            pcall(function() ClearProps:InvokeServer() end)
                                            if SavedCFrame and (tick() - TeleportTime) >= 4 then
                                                HRP.CFrame = SavedCFrame
                                                SavedCFrame = nil
                                                Teleported = false
                                                TeleportTime = 0
                                            end
                                        end
                                    end
                                end)
                                task.wait(0.1)
                            end
                        end)
                    end
                    startAntiProp()
                elseif state == "off" then
                    antiPropActive = false
                    if antiPropThread then task.cancel(antiPropThread) antiPropThread = nil end
                end
            end },
    {
        name = "Cmdbar",
        usage = ";cmdbar",
        exec = function(args)
            CmdbarGui.Enabled = true
            CmdMain.Visible = true
            CmdMain.Size = UDim2.fromOffset(390, 87)
            CmdMinimize.Text = "-"
            CmdInput.Text = ""
        end
    }
}

local Rows = {}

for i, cmd in ipairs(Commands) do
    local Row = Create("Frame", {
        Name = cmd.name,
        Size = UDim2.new(1, -5, 0, 29),
        BackgroundColor3 = (i % 2 == 0) and C.RowAlt or C.Row,
        BorderSizePixel = 0,
        LayoutOrder = i,
        ClipsDescendants = true
    }, List)

    Create("UICorner", { CornerRadius = UDim.new(0, 8) }, Row)

    local Toggle = Create("TextButton", {
        Name = "Toggle",
        Size = UDim2.new(1, 0, 0, 29),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false
    }, Row)

    local Arrow = Create("TextLabel", {
        Size = UDim2.fromOffset(25, 29),
        Position = UDim2.fromOffset(4, 0),
        BackgroundTransparency = 1,
        Text = "▶",
        TextColor3 = C.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham
    }, Toggle)

    Create("TextLabel", {
        Size = UDim2.new(1, -38, 1, 0),
        Position = UDim2.fromOffset(31, 0),
        BackgroundTransparency = 1,
        Text = cmd.name,
        TextColor3 = C.Text,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Toggle)

    Create("TextLabel", {
        Name = "Details",
        Size = UDim2.new(1, -40, 0, 42),
        Position = UDim2.fromOffset(31, 31),
        BackgroundTransparency = 1,
        Text = cmd.usage,
        TextColor3 = C.Muted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, Row)

    local Expanded = false

    Toggle.MouseButton1Click:Connect(function()
        Expanded = not Expanded
        Row:TweenSize(
            UDim2.new(1, -5, 0, Expanded and 76 or 29),
            Enum.EasingDirection.Out,
            Enum.EasingStyle.Quad,
            0.15,
            true
        )
        Arrow.Text = Expanded and "▼" or "▶"

        if Expanded then
            RunCommand(cmd.usage)
        end
    end)

    Rows[#Rows + 1] = { Frame = Row, Name = cmd.name }
end

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(Search.Text)
    for _, item in ipairs(Rows) do
        item.Frame.Visible = string.find(string.lower(item.Name), query, 1, true) ~= nil
    end
end)

local function FindCommand(name)
    name = string.lower(name)
    for _, cmd in ipairs(Commands) do
        if string.lower(cmd.name) == name then
            return cmd
        end
    end
    return nil
end

function RunCommand(text)
    text = text or ""
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    text = text:gsub("^[/;!]+", "")

    if text == "" then return end

    local parts = {}
    for word in text:gmatch("%S+") do
        parts[#parts + 1] = word
    end

    local cmdName = parts[1]
    local args = {}
    for i = 2, #parts do
        args[#args + 1] = parts[i]
    end

    local cmd = FindCommand(cmdName)
    if cmd then
        local ok, err = pcall(cmd.exec, args)
        if not ok then
            warn("[Cmdbar] Erro em " .. cmdName .. ": " .. tostring(err))
        end
    end
end

local function OpenCmdbar()
    CmdbarGui.Enabled = true
    CmdMain.Visible = true
    CmdMain.Size = UDim2.fromOffset(390, 87)
    CmdMinimize.Text = "-"
    CmdInput.Text = ""
end

local function CloseCmdbar()
    CmdbarGui.Enabled = false
end

local function CloseCommands()
    CommandsGui.Enabled = false
end

Player.Chatted:Connect(function(message)
    RunCommand(message)
end)

local CmdMinimized = false

CmdMinimize.MouseButton1Click:Connect(function()
    CmdMinimized = not CmdMinimized
    CmdMain:TweenSize(
        CmdMinimized and UDim2.fromOffset(390, 34) or UDim2.fromOffset(390, 87),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.15,
        true
    )
    CmdMinimize.Text = CmdMinimized and "+" or "-"
end)

CmdClose.MouseButton1Click:Connect(CloseCmdbar)

CmdExecute.MouseButton1Click:Connect(function()
    RunCommand(CmdInput.Text)
    CmdInput.Text = ""
end)

CmdInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        RunCommand(CmdInput.Text)
        CmdInput.Text = ""
    end
end)

do
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil

    CmdHeader.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = CmdMain.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    CmdHeader.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            CmdMain.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

Back.MouseButton1Click:Connect(function()
    Search.Text = ""
    List.CanvasPosition = Vector2.new(0, 0)
end)

NavBack.MouseButton1Click:Connect(function()
    List.CanvasPosition = Vector2.new(0, 0)
end)

NavNext.MouseButton1Click:Connect(function()
    List.CanvasPosition = Vector2.new(0, 0)
end)

local Minimized = false

Minimize.MouseButton1Click:Connect(function()
    Minimized = not Minimized
    Content.Visible = not Minimized
    Main.Size = Minimized and UDim2.fromOffset(310, 38) or UDim2.fromOffset(310, 430)
    Minimize.Text = Minimized and "+" or "-"
end)

Close.MouseButton1Click:Connect(CloseCommands)

do
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil

    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    Header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

do
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil

    ToggleButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = ToggleButton.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    ToggleButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            ToggleButton.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local Hidden = false
ToggleButton.MouseButton1Click:Connect(function()
    Hidden = not Hidden
    CommandsGui.Enabled = not Hidden
    if Hidden then
        CmdbarGui.Enabled = false
    end
end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    UpdateScale()
    UpdateCmdScale()
end)

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        UpdateScale()
        UpdateCmdScale()
    end)
end
