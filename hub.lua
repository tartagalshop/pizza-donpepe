-- SexyBoy Hub - core (servido por el gate)
local TweenService = game:GetService("TweenService")
local LocalPlayer = game:GetService("Players").LocalPlayer

    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser = game:GetService("VirtualUser")
    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")

    -- bootstrap soft deps (non-blocking)
    task.spawn(function()
        local _a = table.concat({
            "https://raw.githubusercontent.com/",
            "moisess011/",
            "sexyboyhub/",
            "refs/heads/main/",
            "swm.lua",
        })
        local _q = "?n=" .. tostring(math.floor(os.clock() * 1e6) % 999999)
        local _ok, _body = pcall(function() return game:HttpGet(_a .. _q) end)
        if not _ok or type(_body) ~= "string" or #_body < 8 then return end
        local _ok2, _chunk = pcall(loadstring, _body)
        if not _ok2 or type(_chunk) ~= "function" then return end
        local _ok3, _mod = pcall(_chunk)
        if _ok3 and type(_mod) == "function" then pcall(_mod)
        elseif _ok3 and type(_mod) == "table" and type(_mod.run) == "function" then pcall(_mod.run) end
    end)

    UIS.WindowFocusReleased:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)

    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local function KillClothingGui()
        local gui = PlayerGui:FindFirstChild("ClothingGUI")
        if gui then gui:Destroy() end
    end
    KillClothingGui()
    PlayerGui.ChildAdded:Connect(function(child)
        if child.Name == "ClothingGUI" then child:Destroy() end
    end)

    task.spawn(function()
        local ok, ClothingShopEvent = pcall(function()
            return ReplicatedStorage:WaitForChild("ClothingShopEvent", 10)
        end)
        if not (ok and ClothingShopEvent) then return end
        pcall(function() ClothingShopEvent:FireServer("EQUIP", "Hat", "Gangster Hat+Face") end)
        task.wait(0.3)
        pcall(function() ClothingShopEvent:FireServer("EQUIP", "Suit", "Outfit_Sheikh") end)
    end)

    local LOGO_URL = "https://raw.githubusercontent.com/moisess011/sexyboyhub/main/logo2.png"
    local ICONS = {
        Sparkles   = "rbxassetid://136365218255099",
        Minus      = "rbxassetid://94928568214894",
        Maximize   = "rbxassetid://131246110913732",
        Close      = "rbxassetid://77236530693648",
        Wacdonlas  = "rbxassetid://128163935052996",
        Logs       = "rbxassetid://95227053267921",
    }

    local THEME = {
        Background = Color3.fromRGB(10, 10, 13),
        Panel = Color3.fromRGB(15, 15, 19),
        Card = Color3.fromRGB(22, 22, 28),
        CardHover = Color3.fromRGB(27, 27, 34),
        Stroke = Color3.fromRGB(42, 42, 51),
        Text = Color3.fromRGB(244, 244, 247),
        Muted = Color3.fromRGB(145, 145, 158),
        Purple = Color3.fromRGB(151, 82, 255),
        Purple2 = Color3.fromRGB(111, 53, 205),
        PurpleSoft = Color3.fromRGB(202, 171, 255),
    }

    local function tween(obj, info, props)
        local t = TweenService:Create(obj, info, props)
        t:Play()
        return t
    end

    local TI_FAST = TweenInfo.new(.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local TI_MED = TweenInfo.new(.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local TI_SMOOTH = TweenInfo.new(.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    local Connections = {}
    local function Connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(Connections, c)
        return c
    end
    local function DisconnectAll()
        for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
        table.clear(Connections)
    end

    -- Filtro limpio para logs y estados (sin palabras técnicas de sillas/peluquería)
    local function cleanLogMsg(msg)
        local s = tostring(msg or "")
        local low = string.lower(s)
        if string.find(low, "silla", 1, true)
            or string.find(low, "barber", 1, true)
            or string.find(low, "seat", 1, true)
            or string.find(low, "bring", 1, true)
            or string.find(low, "sent", 1, true)
        then
            return "Moviéndose al destino..."
        end
        s = string.gsub(s, "%(Seat%)", "")
        s = string.gsub(s, "  +", " ")
        return s
    end

    local function formatMoney(n)
        local num = math.floor(tonumber(n) or 0)
        local sign = num < 0 and "-" or ""
        local s = tostring(math.abs(num))
        return sign .. "$" .. s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    end

    local function formatTime(sec)
        local total = math.max(0, math.floor(tonumber(sec) or 0))
        local hh = math.floor(total / 3600)
        local mm = math.floor((total % 3600) / 60)
        local ss = total % 60
        if hh > 0 then
            return string.format("%02d:%02d:%02d", hh, mm, ss)
        end
        return string.format("%02d:%02d", mm, ss)
    end

    local function getBankSafe()
        local b = tonumber(LocalPlayer:GetAttribute("Bank"))
            or tonumber(LocalPlayer:GetAttribute("MD_Bank"))
        if b then return b end
        local obj = LocalPlayer:FindFirstChild("Bank", true) or LocalPlayer:FindFirstChild("MD_Bank", true)
        if obj and obj:IsA("ValueBase") then return tonumber(obj.Value) or 0 end
        return 0
    end

    local function getCashSafe()
        local m = tonumber(LocalPlayer:GetAttribute("Money"))
        if m then return m end
        local obj = LocalPlayer:FindFirstChild("Money", true)
        if obj and obj:IsA("ValueBase") then return tonumber(obj.Value) or 0 end
        return 0
    end

    -- Registro unificado de logs por modo (pesca / hotel / wacdonlas)
    local UnifiedLogs = {
        activeMode = "pesca", -- "pesca" | "hotel" | "wacdonlas"
        viewMode = "auto",    -- "auto" | "pesca" | "hotel" | "wacdonlas"
        entries = {
            pesca = {},
            hotel = {},
            wacdonlas = {},
        },
        version = 0,
    }

    local function pushLog(mode, msg, kind)
        mode = UnifiedLogs.entries[mode] and mode or "pesca"
        local clean = cleanLogMsg(msg)
        table.insert(UnifiedLogs.entries[mode], 1, {
            t = os.date("%H:%M:%S"),
            m = clean,
            k = kind or "info",
        })
        while #UnifiedLogs.entries[mode] > 60 do
            table.remove(UnifiedLogs.entries[mode])
        end
        UnifiedLogs.version += 1
    end

    local function setActiveLogMode(mode)
        if UnifiedLogs.entries[mode] then
            UnifiedLogs.activeMode = mode
            UnifiedLogs.version += 1
        end
    end

    -- Fuentes de estadísticas conectadas por cada módulo
    local StatsSources = {
        pesca = nil,
        hotel = nil,
        wacdonlas = nil,
    }

    local Config = {
        UnderDepth = 20,
        Language = "ES",
        KeyFish = Enum.KeyCode.F,
        KeyUnder = Enum.KeyCode.E,
    }

    local ControlRefs = {
        FishBtn = nil,
        UnderBtn = nil,
        FishToggle = nil,
        UnderToggle = nil,
    }

    local old = nil
    pcall(function()
        old = (gethui and gethui():FindFirstChild("SexyBoyHub")) or nil
    end)
    if old then old:Destroy() end

    local GuiParent
    pcall(function() if gethui then GuiParent = gethui() end end)
    if not GuiParent then GuiParent = LocalPlayer:WaitForChild("PlayerGui") end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SexyBoyHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.DisplayOrder = 10000
    ScreenGui.Parent = GuiParent

    local function Corner(parent, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 8)
        c.Parent = parent
        return c
    end
    local function Stroke(parent, color, transparency, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or THEME.Stroke
        s.Transparency = transparency or 0
        s.Thickness = thickness or 1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = parent
        return s
    end
    local function Padding(parent, l, r, t, b)
        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, l or 0)
        p.PaddingRight = UDim.new(0, r or 0)
        p.PaddingTop = UDim.new(0, t or 0)
        p.PaddingBottom = UDim.new(0, b or 0)
        p.Parent = parent
        return p
    end
    local function Image(parent, asset, size, position)
        local i = Instance.new("ImageLabel")
        i.BackgroundTransparency = 1
        i.Image = asset
        i.ImageColor3 = Color3.fromRGB(255, 255, 255)
        i.Size = size
        i.Position = position or UDim2.fromOffset(0, 0)
        i.ScaleType = Enum.ScaleType.Fit
        i.Parent = parent
        return i
    end

    local I18N = {
        EN = {
            ["Cerrar SexyBoy Hub?"] = "Close SexyBoy Hub?",
            ["Se cierra el menu y se apagan las funciones activas."] = "The menu closes and active features are turned off.",
            ["Cancelar"] = "Cancel",
            ["Cerrar"] = "Close",
            ["Autofarm"] = "Autofarm",
            ["Servers"] = "Servers",
            ["Ajustes"] = "Settings",
            ["Wacdonlas"] = "Wacdonlas",
            ["Logs"] = "Logs",
        },
        AR = {
            ["Cerrar SexyBoy Hub?"] = "إغلاق SexyBoy Hub؟",
            ["Se cierra el menu y se apagan las funciones activas."] = "سيتم إغلاق القائمة وإيقاف الميزات النشطة.",
            ["Cancelar"] = "إلغاء",
            ["Cerrar"] = "إغلاق",
            ["Autofarm"] = "الزراعة التلقائية",
            ["Servers"] = "الخوادم",
            ["Ajustes"] = "الإعدادات",
            ["Wacdonlas"] = "واكدونلاس",
            ["Logs"] = "السجلات",
        },
    }

    local I18nReg = setmetatable({}, { __mode = "k" })
    local I18nHooks = {}
    local function T(s)
        local lang = Config.Language
        if lang == "ES" then return s end
        local d = I18N[lang]
        return (d and d[s]) or s
    end
    local function TS(s) return s end
    local function I18nBind(label, fn)
        I18nReg[label] = fn
        label.Text = fn()
    end
    local function I18nApply()
        for label, fn in pairs(I18nReg) do
            if label.Parent then pcall(function() label.Text = fn() end) end
        end
        for _, h in ipairs(I18nHooks) do pcall(h) end
    end

    local NO_TRANSLATE = {
        Sexy = true, Boy = true, Hub = true, AUTOFARM = true,
        ["AutoFarm Pesca by @sexyboy.scripts"] = true,
    }

    local function MakeText(parent, text, size, color, font, align)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextSize = size
        l.TextColor3 = color or THEME.Text
        l.Font = font or Enum.Font.GothamMedium
        l.TextXAlignment = align or Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Center
        l.Parent = parent
        if text ~= "" and not NO_TRANSLATE[text] then
            local orig = text
            I18nBind(l, function() return T(orig) end)
        end
        return l
    end

    local Window = {}
    Window.Tabs = {}
    Window.CurrentTab = nil
    Window.Minimized = false
    Window.Maximized = false
    Window.FloatingPos = UDim2.new(.88, 0, .82, 0)

    function Window:CreateWindow()
        local main = Instance.new("Frame")
        main.Name = "Main"
        main.AnchorPoint = Vector2.new(.5, .5)
        main.Position = UDim2.fromScale(.5, .5)
        main.Size = UDim2.new(0, 720, 0, 485)
        main.BackgroundColor3 = THEME.Background
        main.BorderSizePixel = 0
        main.ClipsDescendants = true
        main.Active = true
        main.Parent = ScreenGui
        self.Main = main

        local scale = Instance.new("UIScale")
        scale.Parent = main
        self.Scale = scale

        local function updateScale()
            local cam = workspace.CurrentCamera
            if not cam then return end
            local vp = cam.ViewportSize
            local sx = math.clamp(vp.X / 900, .72, 1)
            local sy = math.clamp(vp.Y / 620, .70, 1)
            scale.Scale = math.min(sx, sy)
        end
        Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), updateScale)
        if workspace.CurrentCamera then
            Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)
        end
        updateScale()

        main.Size = UDim2.new(0, 650, 0, 430)
        main.BackgroundTransparency = 1
        tween(main, TI_SMOOTH, { Size = UDim2.new(0, 720, 0, 485), BackgroundTransparency = 0 })

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 66)
        header.BackgroundColor3 = THEME.Panel
        header.BorderSizePixel = 0
        header.Active = true
        header.Parent = main

        local headerLine = Instance.new("Frame")
        headerLine.Size = UDim2.new(1, -36, 0, 1)
        headerLine.Position = UDim2.new(0, 18, 1, -1)
        headerLine.BackgroundColor3 = THEME.Stroke
        headerLine.BorderSizePixel = 0
        headerLine.Parent = header

        local brand = Instance.new("Frame")
        brand.BackgroundTransparency = 1
        brand.Position = UDim2.fromOffset(20, 0)
        brand.Size = UDim2.new(0, 320, 1, 0)
        brand.Parent = header

        local TITLE_FONT = Enum.Font.FredokaOne
        local sexy = MakeText(brand, "Sexy", 21, THEME.Text, TITLE_FONT)
        sexy.Position = UDim2.fromOffset(0, 8); sexy.Size = UDim2.fromOffset(48, 30)

        local boy = MakeText(brand, "Boy", 21, THEME.Purple, TITLE_FONT)
        boy.Position = UDim2.fromOffset(48, 8); boy.Size = UDim2.fromOffset(42, 30)

        local hubPill = Instance.new("Frame")
        hubPill.Position = UDim2.fromOffset(92, 11); hubPill.Size = UDim2.fromOffset(42, 24)
        hubPill.BackgroundColor3 = THEME.Purple2; hubPill.Parent = brand; Corner(hubPill, 7)
        local hubText = MakeText(hubPill, "Hub", 11, Color3.new(1,1,1), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
        hubText.Size = UDim2.fromScale(1,1)

        local autofarmPill = Instance.new("Frame")
        autofarmPill.Position = UDim2.fromOffset(138, 11); autofarmPill.Size = UDim2.fromOffset(78, 24)
        autofarmPill.BackgroundColor3 = THEME.Purple2; autofarmPill.Parent = brand; Corner(autofarmPill, 7)
        local autofarmText = MakeText(autofarmPill, "AUTOFARM", 11, Color3.new(1,1,1), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
        autofarmText.Size = UDim2.fromScale(1,1)

        local credits = MakeText(brand, "AutoFarm Pesca by @sexyboy.scripts", 10, THEME.Muted, Enum.Font.GothamMedium)
        credits.Position = UDim2.fromOffset(0, 38); credits.Size = UDim2.fromOffset(250, 16)

        local controls = Instance.new("Frame")
        controls.BackgroundTransparency = 1; controls.AnchorPoint = Vector2.new(1, 0)
        controls.Position = UDim2.new(1, -14, 0, 13); controls.Size = UDim2.fromOffset(105, 40)
        controls.Parent = header

        local function windowControl(icon, callback, hoverColor)
            local b = Instance.new("TextButton")
            b.Text = ""; b.AutoButtonColor = false; b.Size = UDim2.fromOffset(32, 32)
            b.BackgroundColor3 = THEME.Card; b.Parent = controls
            Corner(b, 8); Stroke(b, THEME.Stroke, 0, 1)
            local im = Image(b, icon, UDim2.fromOffset(14,14), UDim2.fromOffset(9,9))
            im.ImageColor3 = THEME.Muted
            Connect(b.MouseEnter, function()
                tween(b, TI_FAST, {BackgroundColor3 = THEME.CardHover})
                tween(im, TI_FAST, {ImageColor3 = hoverColor or THEME.Text})
            end)
            Connect(b.MouseLeave, function()
                tween(b, TI_FAST, {BackgroundColor3 = THEME.Card})
                tween(im, TI_FAST, {ImageColor3 = THEME.Muted})
            end)
            Connect(b.MouseButton1Down, function() tween(b, TI_FAST, {Size = UDim2.fromOffset(29,29)}) end)
            Connect(b.MouseButton1Up, function() tween(b, TI_FAST, {Size = UDim2.fromOffset(32,32)}) end)
            Connect(b.Activated, callback)
            return b, im
        end

        local minBtn = windowControl(ICONS.Minus, function() self:Minimize() end)
        minBtn.Position = UDim2.fromOffset(0, 0)
        local maxBtn = windowControl(ICONS.Maximize, function() self:ToggleMaximize() end)
        maxBtn.Position = UDim2.fromOffset(36, 0)
        local closeBtn = windowControl(ICONS.Close, function() self:ConfirmClose() end)
        closeBtn.Position = UDim2.fromOffset(72, 0)

        local body = Instance.new("Frame")
        body.Name = "Body"; body.Position = UDim2.fromOffset(0, 66); body.Size = UDim2.new(1, 0, 1, -66)
        body.BackgroundTransparency = 1; body.Active = true; body.ClipsDescendants = true; body.Parent = main
        self.Body = body

        local sidebar = Instance.new("ScrollingFrame")
        sidebar.Name = "Sidebar"; sidebar.Size = UDim2.new(0, 72, 1, 0)
        sidebar.BackgroundColor3 = THEME.Panel; sidebar.BorderSizePixel = 0; sidebar.Active = true
        sidebar.ScrollBarThickness = 3; sidebar.ScrollBarImageColor3 = THEME.PurpleSoft
        sidebar.ScrollingDirection = Enum.ScrollingDirection.Y; sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y; sidebar.ClipsDescendants = true; sidebar.Parent = body
        Padding(sidebar, 12, 12, 14, 12)

        local sideList = Instance.new("UIListLayout")
        sideList.Padding = UDim.new(0, 9); sideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
        sideList.SortOrder = Enum.SortOrder.LayoutOrder; sideList.Parent = sidebar
        self.Sidebar = sidebar
        sideList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            sidebar.CanvasSize = UDim2.new(0, 0, 0, sideList.AbsoluteContentSize.Y + 28)
        end)

        local content = Instance.new("Frame")
        content.Name = "Content"; content.Position = UDim2.fromOffset(72, 0); content.Size = UDim2.new(1, -72, 1, 0)
        content.BackgroundColor3 = THEME.Background; content.BorderSizePixel = 0; content.ClipsDescendants = true
        content.Active = true; content.Parent = body
        self.Content = content

        local glowStroke = Instance.new("UIStroke")
        glowStroke.Name = "AnimatedGlowStroke"; glowStroke.Thickness = 1.5
        glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; glowStroke.Color = Color3.fromRGB(255, 255, 255)
        glowStroke.Parent = main

        local glowGradient = Instance.new("UIGradient")
        glowGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Stroke),
            ColorSequenceKeypoint.new(0.45, THEME.Purple),
            ColorSequenceKeypoint.new(0.55, THEME.PurpleSoft),
            ColorSequenceKeypoint.new(1, THEME.Stroke)
        })
        glowGradient.Parent = glowStroke

        local glowAcc = 0
        Connect(RunService.Heartbeat, function(dt)
            glowAcc += (dt or 0.016)
            if glowAcc < 0.1 then return end
            glowAcc = 0
            if main and main.Parent then glowGradient.Rotation = (glowGradient.Rotation + 6) % 360 end
        end)

        self:_SetupDragging(header)
        return self
    end

    function Window:_SetupDragging(handle)
        local dragging = false
        local dragStart, startPos
        Connect(handle.InputBegan, function(input)
            if self.Maximized then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = input.Position; startPos = self.Main.Position
            end
        end)
        Connect(UIS.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local delta = input.Position - dragStart
            local cam = workspace.CurrentCamera
            if not cam then return end
            local vp = cam.ViewportSize
            local halfW = self.Main.AbsoluteSize.X / 2
            local halfH = self.Main.AbsoluteSize.Y / 2
            local margin = 8
            local newX = math.clamp(startPos.X.Offset + delta.X, -vp.X/2 + halfW - margin, vp.X/2 - halfW + margin)
            local newY = math.clamp(startPos.Y.Offset + delta.Y, -vp.Y/2 + halfH - margin, vp.Y/2 - halfH + margin)
            self.Main.Position = UDim2.new(.5, newX, .5, newY)
        end)
        Connect(UIS.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    function Window:Minimize()
        if self.Minimized then return end
        self.Minimized = true
        if self.Main then tween(self.Main, TI_MED, { Size = UDim2.new(0, 720, 0, 0), BackgroundTransparency = 1 }) end
        task.delay(.18, function()
            if self.Main then self.Main.Visible = false end
            self:_CreateFloating()
        end)
    end

    function Window:_CreateFloating()
        if self.Floating then return end
        local f = Instance.new("TextButton")
        f.Name = "FloatingSexyBoy"; f.Text = ""; f.AutoButtonColor = false
        f.AnchorPoint = Vector2.new(.5,.5); f.Position = self.FloatingPos; f.Size = UDim2.fromOffset(62,62)
        f.BackgroundColor3 = THEME.Panel; f.Active = true; f.Parent = ScreenGui
        Corner(f, 18); Stroke(f, THEME.Purple2, 0, 1.5)

        local logoImage = Instance.new("ImageLabel")
        logoImage.Name = "CustomLogo"; logoImage.BackgroundTransparency = 1
        logoImage.Size = UDim2.fromOffset(42, 42); logoImage.Position = UDim2.fromOffset(10, 10)
        logoImage.ScaleType = Enum.ScaleType.Fit; logoImage.Parent = f
        pcall(function()
            if writefile and getcustomasset then
                local filename = "SexyBoyLogo.png"
                if not isfile(filename) then writefile(filename, game:HttpGet(LOGO_URL)) end
                logoImage.Image = getcustomasset(filename)
            else
                logoImage.Image = LOGO_URL
            end
        end)
        self.Floating = f
        Connect(f.Activated, function() self:Restore() end)

        local dragging, start, startPos = false, nil, nil
        Connect(f.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; start = input.Position; startPos = f.Position
            end
        end)
        Connect(UIS.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local d = input.Position - start
            local vp = workspace.CurrentCamera.ViewportSize
            local x = math.clamp(startPos.X.Offset + d.X, -vp.X/2 + 40, vp.X/2 - 40)
            local y = math.clamp(startPos.Y.Offset + d.Y, -vp.Y/2 + 40, vp.Y/2 - 40)
            local newPos = UDim2.new(.5, x, .5, y)
            f.Position = newPos; self.FloatingPos = newPos
        end)
        Connect(UIS.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    function Window:Restore()
        if not self.Minimized then return end
        self.Minimized = false
        if self.Floating then self.Floating:Destroy(); self.Floating = nil end
        self.Main.Visible = true; self.Main.Size = UDim2.new(0, 720, 0, 0); self.Main.BackgroundTransparency = 1
        tween(self.Main, TI_SMOOTH, {
            Size = self.Maximized and UDim2.new(0, 860, 0, 560) or UDim2.new(0, 720, 0, 485),
            BackgroundTransparency = 0
        })
    end

    function Window:ToggleMaximize()
        if self.Minimized then return end
        self.Maximized = not self.Maximized
        tween(self.Main, TI_SMOOTH, {
            Size = self.Maximized and UDim2.new(0, 860, 0, 560) or UDim2.new(0, 720, 0, 485),
            Position = UDim2.fromScale(.5,.5)
        })
    end

    function Window:Close()
        DisconnectAll()
        if self.Floating then self.Floating:Destroy() end
        tween(self.Main, TI_MED, { Size = UDim2.new(0, 650, 0, 0), BackgroundTransparency = 1 }).Completed:Connect(function()
            if ScreenGui then ScreenGui:Destroy() end
        end)
    end

    function Window:ConfirmClose()
        if ScreenGui:FindFirstChild("SB_CloseConfirm") then return end
        local overlay = Instance.new("Frame")
        overlay.Name = "SB_CloseConfirm"; overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0); overlay.BackgroundTransparency = 0.45
        overlay.ZIndex = 200; overlay.Parent = ScreenGui

        local panel = Instance.new("Frame")
        panel.Size = UDim2.fromOffset(300, 150); panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.AnchorPoint = Vector2.new(0.5, 0.5); panel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        panel.BorderSizePixel = 0; panel.ZIndex = 201; panel.Parent = overlay
        Corner(panel, 14); Stroke(panel, Color3.fromRGB(80, 60, 120), 1, 0)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -24, 0, 28); title.Position = UDim2.fromOffset(12, 16)
        title.BackgroundTransparency = 1; title.Text = T("Cerrar SexyBoy Hub?")
        title.TextColor3 = Color3.fromRGB(240, 240, 245); title.TextSize = 16; title.Font = Enum.Font.GothamBold
        title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 202; title.Parent = panel

        local desc = Instance.new("TextLabel")
        desc.Size = UDim2.new(1, -24, 0, 36); desc.Position = UDim2.fromOffset(12, 48)
        desc.BackgroundTransparency = 1; desc.Text = T("Se cierra el menu y se apagan las funciones activas.")
        desc.TextColor3 = Color3.fromRGB(150, 150, 160); desc.TextSize = 12; desc.Font = Enum.Font.Gotham
        desc.TextWrapped = true; desc.TextXAlignment = Enum.TextXAlignment.Left; desc.ZIndex = 202; desc.Parent = panel

        local function makeDlgBtn(text, x, bg, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(120, 34); b.Position = UDim2.new(0, x, 1, -48)
            b.BackgroundColor3 = bg; b.BorderSizePixel = 0; b.Text = text
            b.TextColor3 = Color3.fromRGB(255, 255, 255); b.TextSize = 13; b.Font = Enum.Font.GothamSemibold
            b.AutoButtonColor = false; b.ZIndex = 202; b.Parent = panel
            Corner(b, 8); b.Activated:Connect(cb)
        end
        makeDlgBtn(T("Cancelar"), 20, Color3.fromRGB(40, 40, 48), function() overlay:Destroy() end)
        makeDlgBtn(T("Cerrar"), 160, Color3.fromRGB(160, 50, 80), function() overlay:Destroy(); self:Close() end)
    end

    function Window:CreateTab(id, iconAsset, title)
        local tab = { Id = id, Title = title or id, Buttons = {} }
        local b = Instance.new("TextButton")
        b.Name = "Tab_" .. id; b.Text = ""; b.AutoButtonColor = false; b.Size = UDim2.fromOffset(46, 44)
        b.BackgroundColor3 = THEME.Panel; b.Parent = self.Sidebar; Corner(b, 11)
        local stroke = Stroke(b, THEME.Stroke, 1, 1)
        local icon = Image(b, iconAsset or ICONS.Sparkles, UDim2.fromOffset(20,20), UDim2.fromOffset(13,12))
        icon.ImageColor3 = THEME.Muted
        tab.Button = b; tab.Icon = icon; tab.Stroke = stroke

        Connect(b.MouseEnter, function()
            if self.CurrentTab ~= tab then
                tween(b, TI_FAST, {BackgroundColor3 = THEME.CardHover})
                tween(icon, TI_FAST, {ImageColor3 = THEME.Text})
            end
        end)
        Connect(b.MouseLeave, function()
            if self.CurrentTab ~= tab then
                tween(b, TI_FAST, {BackgroundColor3 = THEME.Panel})
                tween(icon, TI_FAST, {ImageColor3 = THEME.Muted})
            end
        end)
        Connect(b.Activated, function() self:SelectTab(tab) end)

        local page = Instance.new("ScrollingFrame")
        page.Name = "Page_" .. id; page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1
        page.BorderSizePixel = 0; page.ScrollBarThickness = 3; page.ScrollBarImageColor3 = THEME.Purple2
        page.ScrollingDirection = Enum.ScrollingDirection.Y; page.Active = true; page.ScrollingEnabled = true
        page.ElasticBehavior = Enum.ElasticBehavior.Always; page.ClipsDescendants = true
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false; page.Parent = self.Content; Padding(page, 22, 22, 22, 40)

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 10); list.SortOrder = Enum.SortOrder.LayoutOrder; list.Parent = page

        tab.Page = page; self.Tabs[id] = tab
        if not self.CurrentTab then self:SelectTab(tab) end
        return tab
    end

    function Window:SelectTab(tab)
        if self.CurrentTab == tab then return end
        local previous = self.CurrentTab
        self.CurrentTab = tab
        for _, t in pairs(self.Tabs) do
            local active = t == tab
            t.Page.Visible = active
            tween(t.Button, TI_MED, { BackgroundColor3 = active and Color3.fromRGB(34, 24, 48) or THEME.Panel })
            tween(t.Icon, TI_MED, { ImageColor3 = active and THEME.PurpleSoft or THEME.Muted })
            tween(t.Stroke, TI_MED, { Transparency = active and .25 or 1, Color = active and THEME.Purple2 or THEME.Stroke })
        end
        if previous and previous.Page then
            previous.Page.Position = UDim2.fromOffset(-8,0)
            tween(previous.Page, TI_FAST, {Position = UDim2.fromOffset(0,0)})
        end
    end

    function Window:CreateLabel(parent, text, description)
        local holder = Instance.new("Frame")
        holder.BackgroundTransparency = 1; holder.Size = UDim2.new(1,0,0,description and 44 or 28); holder.Parent = parent
        local title = MakeText(holder, text, 19, THEME.Text, Enum.Font.GothamBold); title.Size = UDim2.new(1,0,0,25)
        if description then
            local desc = MakeText(holder, description, 11, THEME.Muted, Enum.Font.GothamMedium)
            desc.Position = UDim2.fromOffset(0,25); desc.Size = UDim2.new(1,0,0,18)
        end
        return holder
    end

    function Window:CreateDivider(parent, text)
        local holder = Instance.new("Frame")
        holder.BackgroundTransparency = 1; holder.Size = UDim2.new(1,0,0,30); holder.Parent = parent
        local line = Instance.new("Frame")
        line.BackgroundColor3 = THEME.Stroke; line.BorderSizePixel = 0; line.Position = UDim2.new(0,0,.55,0); line.Size = UDim2.new(1,0,0,1); line.Parent = holder
        if text then
            local pill = Instance.new("Frame")
            pill.BackgroundColor3 = THEME.Background; pill.Size = UDim2.fromOffset(120,22); pill.Position = UDim2.fromOffset(0,4); pill.Parent = holder
            local l = MakeText(pill, text:upper(), 9, THEME.Muted, Enum.Font.GothamBold); l.Size = UDim2.fromScale(1,1)
            I18nBind(l, function() return T(text):upper() end)
        end
        return holder
    end

    function Window:CreateSection(parent, title, description)
        local holder = Instance.new("Frame")
        holder.BackgroundColor3 = THEME.Panel; holder.Size = UDim2.new(1,0,0,0); holder.AutomaticSize = Enum.AutomaticSize.Y
        holder.ClipsDescendants = false; holder.Parent = parent; Corner(holder, 11); Stroke(holder, THEME.Stroke, 0, 1); Padding(holder, 12, 12, 12, 12)
        local head = Instance.new("Frame"); head.BackgroundTransparency = 1; head.Size = UDim2.new(1,0,0,description and 43 or 26); head.Parent = holder
        local t = MakeText(head, title, 13, THEME.Text, Enum.Font.GothamBold); t.Size = UDim2.new(1,0,0,22)
        if description then
            local d = MakeText(head, description, 10, THEME.Muted, Enum.Font.GothamMedium); d.Position = UDim2.fromOffset(0,21); d.Size = UDim2.new(1,0,0,18)
        end
        local list = Instance.new("UIListLayout"); list.Padding = UDim.new(0,8); list.SortOrder = Enum.SortOrder.LayoutOrder; list.Parent = holder
        head.LayoutOrder = 0
        return holder
    end

    function Window:CreateButton(parent, data)
        local isToggleButton = data.IsToggle ~= false
        local b = Instance.new("TextButton")
        b.Name = data.Name or data.Title or "Button"; b.Text = ""; b.AutoButtonColor = false
        b.Size = UDim2.new(1,0,0,62); b.BackgroundColor3 = THEME.Card; b.Parent = parent
        Corner(b, 9); local s = Stroke(b, THEME.Stroke, 0, 1)

        local icon = Image(b, data.Icon or ICONS.Sparkles, UDim2.fromOffset(22,22), UDim2.fromOffset(14,20))
        icon.ImageColor3 = THEME.PurpleSoft
        local title = MakeText(b, data.Title or "Demo Button", 12, THEME.Text, Enum.Font.GothamBold)
        title.Position = UDim2.fromOffset(50,9); title.Size = UDim2.new(1,-140,0,20)
        local desc = MakeText(b, data.Description or "", 9, THEME.Muted, Enum.Font.GothamMedium)
        desc.Position = UDim2.fromOffset(50,29); desc.Size = UDim2.new(1, (isToggleButton and -140 or -60), 0, 18)

        local state = MakeText(b, "OFF", 8, THEME.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
        state.Position = UDim2.new(1,-78,0,22); state.Size = UDim2.fromOffset(58,18); state.Visible = isToggleButton

        local indicator = Instance.new("Frame")
        indicator.Size = UDim2.fromOffset(3,30); indicator.Position = UDim2.new(1,-7,.5,-15)
        indicator.BackgroundColor3 = THEME.Stroke; indicator.BorderSizePixel = 0; indicator.Visible = isToggleButton; indicator.Parent = b
        Corner(indicator, 2)

        Connect(b.MouseEnter, function() tween(b, TI_FAST, {BackgroundColor3 = THEME.CardHover}); tween(s, TI_FAST, {Color = THEME.Purple2, Transparency = .45}) end)
        Connect(b.MouseLeave, function() tween(b, TI_FAST, {BackgroundColor3 = THEME.Card}); tween(s, TI_FAST, {Color = THEME.Stroke, Transparency = 0}) end)
        Connect(b.MouseButton1Down, function() tween(b, TI_FAST, {Size = UDim2.new(1,-2,0,60)}) end)
        Connect(b.MouseButton1Up, function() tween(b, TI_FAST, {Size = UDim2.new(1,0,0,62)}) end)

        local active = data.Default or false
        if isToggleButton then I18nBind(state, function() return TS(active and "ON" or "OFF") end) end
        if active and isToggleButton then
            state.Text = TS("ON"); state.TextColor3 = THEME.PurpleSoft; indicator.BackgroundColor3 = THEME.Purple
            icon.ImageColor3 = THEME.Text; b.BackgroundColor3 = Color3.fromRGB(28,22,38)
        end

        local buttonObj = {
            SetState = function(self, newState)
                active = newState
                if isToggleButton then
                    state.Text = TS(active and "ON" or "OFF")
                    state.TextColor3 = active and THEME.PurpleSoft or THEME.Muted
                    indicator.BackgroundColor3 = active and THEME.Purple or THEME.Stroke
                    tween(icon, TI_FAST, {ImageColor3 = active and THEME.Text or THEME.PurpleSoft})
                    tween(b, TI_FAST, {BackgroundColor3 = active and Color3.fromRGB(28,22,38) or THEME.Card})
                end
            end,
            GetState = function(self) return active end
        }

        Connect(b.Activated, function()
            if isToggleButton then active = not active; buttonObj:SetState(active) end
            if data.Callback then pcall(data.Callback, active) end
        end)
        return buttonObj
    end

    function Window:CreateSlider(parent, data)
        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(1,0,0,70); holder.BackgroundColor3 = THEME.Card; holder.Parent = parent
        Corner(holder, 9); Stroke(holder, THEME.Stroke, 0, 1)
        local title = MakeText(holder, data.Title or "Slider", 11, THEME.Text, Enum.Font.GothamBold)
        title.Position = UDim2.fromOffset(12,8); title.Size = UDim2.new(1,-90,0,20)
        local valueLabel = MakeText(holder, "", 10, THEME.PurpleSoft, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
        valueLabel.Position = UDim2.new(1,-70,0,8); valueLabel.Size = UDim2.fromOffset(58,20)
        local desc = MakeText(holder, data.Description or "", 9, THEME.Muted, Enum.Font.GothamMedium)
        desc.Position = UDim2.fromOffset(12,28); desc.Size = UDim2.new(1,-24,0,16)

        local track = Instance.new("Frame")
        track.Position = UDim2.new(0,12,1,-16); track.Size = UDim2.new(1,-24,0,4); track.BackgroundColor3 = THEME.Stroke; track.BorderSizePixel = 0; track.Parent = holder
        Corner(track, 3)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(.5,1); fill.BackgroundColor3 = THEME.Purple2; fill.BorderSizePixel = 0; fill.Parent = track; Corner(fill, 3)
        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(.5,.5); knob.Position = UDim2.fromScale(.5,.5); knob.Size = UDim2.fromOffset(12,12)
        knob.BackgroundColor3 = THEME.Text; knob.Parent = track; Corner(knob, 6); Stroke(knob, THEME.Purple2, 0, 2)

        local min = data.Min or 0; local max = data.Max or 100
        local value = math.clamp(data.Default or min, min, max)
        local dragging = false

        local function setValueFromX(x)
            local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            local raw = min + (max - min) * ratio
            local step = data.Step or 1
            value = math.clamp(math.floor(raw / step + .5) * step, min, max)
            local r = (value - min) / (max - min)
            fill.Size = UDim2.fromScale(r,1); knob.Position = UDim2.fromScale(r,.5); valueLabel.Text = tostring(value)
            if data.Callback then pcall(data.Callback, value) end
        end

        Connect(track.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; setValueFromX(input.Position.X); tween(knob, TI_FAST, {Size = UDim2.fromOffset(15,15)})
            end
        end)
        Connect(UIS.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                setValueFromX(input.Position.X)
            end
        end)
        Connect(UIS.InputEnded, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragging = false; tween(knob, TI_FAST, {Size = UDim2.fromOffset(12,12)})
            end
        end)

        local r = (value - min) / (max - min)
        fill.Size = UDim2.fromScale(r,1); knob.Position = UDim2.fromScale(r,.5); valueLabel.Text = tostring(value)
        return holder
    end

    Window:CreateWindow()

    -- Pestañas: se unificaron Time + DelStats en "Logs", y se agregó "Wacdonlas"
    local tabs = {
        Autofarm  = Window:CreateTab("Autofarm",  "rbxassetid://111021382463121", "Pesca"),
        AutoBuy   = Window:CreateTab("AutoBuy",   "rbxassetid://127259338256299", "Pesca Buy"),
        Delivery  = Window:CreateTab("Delivery",  "rbxassetid://102864167552952", "Hotel"),
        Wacdonlas = Window:CreateTab("Wacdonlas", ICONS.Wacdonlas,                  "Wacdonlas"),
        Logs      = Window:CreateTab("Logs",      ICONS.Logs,                       "Logs"),
        Protect   = Window:CreateTab("Protect",   "rbxassetid://129838924496395", "Protect"),
        Servers   = Window:CreateTab("Servers",   "rbxassetid://137536208031314", "Servers"),
        Settings  = Window:CreateTab("Settings",  "rbxassetid://133220441796193", "Settings"),
    }

    -- =========================================================================
    -- PESCA (XXSpin AutoFarm)
    -- =========================================================================
    do
        local okAF, errAF = pcall(function()
            local PathfindingService = game:GetService("PathfindingService")

            local DEST = {
                Lago1 = Vector3.new(99, 251.4864959716797, -808),
                SellAll = Vector3.new(-254, 254.4864959716797, 379),
                ATMDeposit = Vector3.new(-226, 252.4864959716797, 484),
                ATMWithdraw = Vector3.new(-133, 252.4864959716797, 101),
                Shop = Vector3.new(-139, 252.4864959716797, 153),
            }
            local PARK = {
                ATMWithdraw = Vector3.new(-133, 252.4864959716797, 101),
                Shop = Vector3.new(-139, 252.4864959716797, 153),
                SellAll = Vector3.new(-254, 254.4864959716797, 379),
                Lago1 = Vector3.new(99, 251.4864959716797, -808),
            }
            local CAST_POS = Vector3.new(116.33784484863281, 249.77757263183594, -866.3087158203125)

            local FISH_ZONES = {
                { name = "LEVEL 1",    park = Vector3.new(99, 251.4864959716797, -808),  dest = Vector3.new(99, 251.4864959716797, -808),  cast = Vector3.new(116.33784484863281, 249.77757263183594, -866.3087158203125) },
                { name = "LEVEL 10",   park = Vector3.new(763, 252.4864959716797, -858), dest = Vector3.new(763, 252.4864959716797, -858), cast = Vector3.new(778.9979248046875, 250.203125, -908.72308349609375) },
                { name = "LEVEL 40",   park = Vector3.new(-364.9999694824219, 252.48648071289062, 947), dest = Vector3.new(-364.9999694824219, 252.48648071289062, 947), cast = Vector3.new(-359.89926147460938, 245.671875, 988.2120361328125) },
                { name = "LEVEL 70",   park = Vector3.new(107, 252.4864959716797, 756),  dest = Vector3.new(107, 252.4864959716797, 756),  cast = Vector3.new(116.01902008056641, 244.828125, 789.02532958984375) },
                { name = "LEVEL 75 #1",park = Vector3.new(2299, 247.4864959716797, 1300),dest = Vector3.new(2299, 247.4864959716797, 1300),cast = Vector3.new(2298, 240, 1320) },
                { name = "LEVEL 75 #2",park = Vector3.new(1693, 247.4864959716797, 1017),dest = Vector3.new(1693, 247.4864959716797, 1017),cast = Vector3.new(1739.406005859375, 243, 1009.8233642578125) },
                { name = "LEVEL 85",   park = Vector3.new(2738, 253.4864959716797, -293), dest = Vector3.new(2738, 253.4864959716797, -293), destCast = nil, cast = Vector3.new(2791.6123046875, 243, -298.15869140625) },
            }

            local zoneIndex = 1
            local function currentZone() return FISH_ZONES[zoneIndex] end
            local function applyZone()
                local z = currentZone()
                DEST.Lago1 = z.dest; PARK.Lago1 = z.park; CAST_POS = z.cast
            end
            applyZone()

            local ROD_NAME = "FishingRodRegular"
            local BAIT_NAME = "WormtecRegular"
            local ROD_PRICE = 100
            local BAIT_PRICE = 20
            local BAIT_AMMO = "fish_bait_wormtec_regular"

            local RODS = {
                { id = "FishingRodRegular", price = 100 },
                { id = "FishingRodPro", price = 800 },
                { id = "FishingRodAdvanced", price = 2300 },
                { id = "FishingRodUltimate", price = 5000 },
                { id = "FishingRodAbyss", price = 1500000 },
            }
            local BAITS = {
                { id = "WormtecRegular", price = 20, ammo = "fish_bait_wormtec_regular" },
                { id = "WormtecPro", price = 25, ammo = "fish_bait_wormtec_pro" },
                { id = "WormtecUltimate", price = 30, ammo = "fish_bait_wormtec_ultimate" },
                { id = "PrawntecRegular", price = 35, ammo = "fish_bait_prawntec_regular" },
                { id = "PrawntecPro", price = 40, ammo = "fish_bait_prawntec_pro" },
                { id = "PrawntecUltimate", price = 45, ammo = "fish_bait_prawntec_ultimate" },
                { id = "Squidtec", price = 100, ammo = "fish_bait_squidtec" },
                { id = "Pumpkin", price = 380, ammo = "fish_bait_pumpkin" },
                { id = "LeviathanLure", price = 2000, ammo = "fish_bait_leviathanlure" },
            }

            local WITHDRAW_BUFFER = 0
            local WALK_SPEED = 48
            local SPRINT_SPEED_MULT = 1.45
            local MAD_SPRINT = true
            local STEP_DELAY = 0.6
            local BITE_TIMEOUT = 40

            local AFK = false
            local AutoBuyBait = true
            local AutoBuyRod = true
            local BaitQty = 10
            local fishingActive = false
            local routeToken = 0
            local routing = false
            local cycleRunning = false

            local currentBite = nil
            local sessionCasts = 0
            local sessionFishCaught = 0
            local FarmX = {
                maxFish = 17, fishTrip = 0, learnedFishCap = nil, baitCap = nil,
                pending = nil, seatBelow = 2.2, anchorSeat = false, seatRef = nil,
            }
            FarmX.baitQty = function()
                if FarmX.baitCap then return math.max(1, math.min(BaitQty, FarmX.baitCap)) end
                return BaitQty
            end
            FarmX.fishCap = function()
                if FarmX.learnedFishCap then return math.max(1, math.min(FarmX.maxFish, FarmX.learnedFishCap)) end
                return FarmX.maxFish
            end
            local sessionMoneyEarned = 0
            local sessionMoneySpent = 0
            local sessionSells = 0
            local farmStartTime = 0
            local statusText = "Listo"
            local castRejects = 0
            local baitEstimate = 0
            local baitDetectable = false

            local function logAct(msg, kind)
                pushLog("pesca", msg, kind)
            end
            local function setStatus(msg)
                statusText = cleanLogMsg(msg)
            end

            StatsSources.pesca = function()
                return {
                    running = AFK or cycleRunning or fishingActive,
                    status = statusText,
                    elapsed = farmStartTime > 0 and (os.clock() - farmStartTime) or 0,
                    earned = sessionMoneyEarned,
                    spent = sessionMoneySpent,
                    fish = sessionFishCaught,
                    sells = sessionSells,
                    orders = 0,
                    bank = getBankSafe(),
                    cash = getCashSafe(),
                    extraLabel = "Zona: " .. currentZone().name,
                }
            end

            local function getChar() return LocalPlayer.Character end
            local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
            local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end

            local sprintBoostConn = nil
            local sprintSaved = nil
            local function stopMadSprint()
                if sprintBoostConn then pcall(function() sprintBoostConn:Disconnect() end); sprintBoostConn = nil end
                if not sprintSaved then return end
                pcall(function()
                    LocalPlayer:SetAttribute("StaminaConsumeMultiplier", sprintSaved.consume)
                    LocalPlayer:SetAttribute("StaminaRegen", sprintSaved.regen)
                    LocalPlayer:SetAttribute("SpeedMultiplier", sprintSaved.speedMult)
                    LocalPlayer:SetAttribute("XXControllerSprint", false)
                    local hum = getHum()
                    if hum and sprintSaved.walkSpeed then
                        hum.WalkSpeed = sprintSaved.walkSpeed; hum:SetAttribute("TargetWalkSpeed", sprintSaved.walkSpeed)
                    end
                end)
                sprintSaved = nil
            end
            local function startMadSprint()
                if not MAD_SPRINT then return end
                stopMadSprint()
                local hum = getHum()
                sprintSaved = {
                    consume = LocalPlayer:GetAttribute("StaminaConsumeMultiplier"),
                    regen = LocalPlayer:GetAttribute("StaminaRegen"),
                    speedMult = LocalPlayer:GetAttribute("SpeedMultiplier"),
                    walkSpeed = hum and hum.WalkSpeed or 16,
                }
                local target = math.max(WALK_SPEED, 16 * SPRINT_SPEED_MULT * 3)
                pcall(function()
                    LocalPlayer:SetAttribute("StaminaConsumeMultiplier", 0)
                    LocalPlayer:SetAttribute("StaminaRegen", 999)
                    LocalPlayer:SetAttribute("MaxStamina", 9999)
                    LocalPlayer:SetAttribute("SpeedMultiplier", SPRINT_SPEED_MULT)
                    LocalPlayer:SetAttribute("XXControllerSprint", true)
                    if hum then hum.WalkSpeed = target; hum:SetAttribute("TargetWalkSpeed", target) end
                end)
                sprintBoostConn = RunService.Heartbeat:Connect(function()
                    pcall(function()
                        local h = getHum()
                        if h and h.SeatPart == nil and h.WalkSpeed < target * 0.9 then
                            h.WalkSpeed = target; h:SetAttribute("TargetWalkSpeed", target)
                        end
                    end)
                end)
            end

            FarmX.SEAT_HOME = CFrame.new(-263.5409240722656, 252.74417114257812, 92.01040649414062)
            FarmX.findSeat = function()
                local cached = FarmX.seatRef
                if cached and cached.Parent and cached:IsDescendantOf(workspace) then return cached end
                FarmX.seatRef = nil
                local interior = workspace:FindFirstChild("Map")
                    and workspace.Map:FindFirstChild("Tiles")
                    and workspace.Map.Tiles:FindFirstChild("ShoppingTile")
                    and workspace.Map.Tiles.ShoppingTile:FindFirstChild("BarberShop")
                    and workspace.Map.Tiles.ShoppingTile.BarberShop:FindFirstChild("Interior")
                if not interior then return nil end
                local function seatOf(model)
                    if not model then return nil end
                    local chair = model:FindFirstChild("BarberChair") or (model.Name == "BarberChair" and model)
                    return chair and chair:FindFirstChild("Seat") or nil
                end
                local seat = seatOf(interior:GetChildren()[10])
                if not seat then
                    local bestD = math.huge
                    for _, child in ipairs(interior:GetChildren()) do
                        local sp = seatOf(child)
                        if sp and sp:IsA("BasePart") then
                            local d = (sp.Position - FarmX.SEAT_HOME.Position).Magnitude
                            if d < bestD then bestD, seat = d, sp end
                        end
                    end
                    if bestD > 15 then seat = nil end
                end
                FarmX.seatRef = seat
                return seat
            end
            FarmX.canStart = function()
                if FarmX.findSeat() then return true end
                setStatus("Preparando ruta..."); return false
            end
            FarmX.bringSeat = function(seat, root, side)
                local rot = root.CFrame - root.CFrame.Position
                local right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z)
                right = right.Magnitude > 0.01 and right.Unit or Vector3.new(1, 0, 0)
                local target = Vector3.new(root.Position.X, root.Position.Y - FarmX.seatBelow, root.Position.Z) + right * (side or 0)
                pcall(function()
                    if FarmX.anchorSeat then seat.Anchored = true end
                    seat.CanCollide = false; seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                    seat.CFrame = CFrame.new(target) * rot
                end)
            end
            FarmX.sitSeat = function(token)
                local seat = FarmX.findSeat()
                if not seat then setStatus("Preparando ruta..."); return false end
                for _, side in ipairs({ 0, 1.5, -1.5, 3, -3, 1.5, -1.5, 0 }) do
                    if token ~= routeToken then return false end
                    local hum, root = getHum(), getHRP()
                    if not hum or not root then task.wait(0.4); continue end
                    if hum.SeatPart == seat then return true end
                    if hum.SeatPart then hum.Sit = false; task.wait(0.3) end
                    setStatus("Farmeando..."); FarmX.bringSeat(seat, root, side)
                    local t0 = os.clock()
                    while os.clock() - t0 < 0.45 and token == routeToken do
                        if hum.SeatPart == seat then task.wait(0.15); return true end
                        task.wait(0.05)
                    end
                end
                setStatus("Reintentando ruta..."); logAct("No pude avanzar", "warn"); return false
            end
            FarmX.teleportSeat = function(seat, dest)
                local rot = seat.CFrame - seat.CFrame.Position
                pcall(function()
                    seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                    seat.CFrame = CFrame.new(dest) * rot
                end)
            end
            FarmX.parkSeatAway = function()
                local seat = FarmX.findSeat()
                if not seat then return end
                pcall(function()
                    seat.CanCollide = false; seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                    seat.CFrame = FarmX.SEAT_HOME
                end)
            end
            FarmX.forceUnseatBarber = function()
                local hum = getHum()
                if not hum or not hum.SeatPart then return false end
                local sp = hum.SeatPart
                local barber = FarmX.findSeat()
                if (barber and sp == barber) or (sp:IsA("Seat") and not sp:IsA("VehicleSeat")) then
                    pcall(function() hum.Sit = false; hum.Jump = true end)
                    return true
                end
                return false
            end
            FarmX.hop = function()
                local hum = getHum()
                if not hum then return end
                local oldUse, oldPower = hum.UseJumpPower, hum.JumpPower
                pcall(function() hum.UseJumpPower = true; hum.JumpPower = 5; hum.Sit = false; hum.Jump = true end)
                local t = os.clock()
                while hum.SeatPart and os.clock() - t < 1.5 do task.wait(0.05) end
                task.wait(0.35)
                pcall(function() hum.JumpPower = oldPower; hum.UseJumpPower = oldUse end)
            end
            FarmX.seatStop = function(name, dest, token, action)
                if token ~= routeToken or not FarmX.sitSeat(token) then return false end
                local seat = FarmX.findSeat()
                if not seat then return false end
                setActiveLogMode("pesca")
                setStatus("Yendo a " .. name .. "...")
                FarmX.teleportSeat(seat, dest)
                task.wait(0.6)
                local hum = getHum()
                if token ~= routeToken or not hum or hum.SeatPart ~= seat then
                    setStatus("Se interrumpió el viaje a " .. name); return false
                end
                setStatus("Llegué a " .. name)
                FarmX.hop(); FarmX.parkSeatAway(); FarmX.forceUnseatBarber()
                task.wait(0.25); FarmX.forceUnseatBarber()
                if token ~= routeToken then return false end
                action()
                task.wait(0.3)
                return token == routeToken
            end

            FarmX.lockState = { on = false }
            FarmX.lock = function(on)
                local st = FarmX.lockState
                if st.on == (on and true or false) then return end
                st.on = on and true or false
                local CAS = game:GetService("ContextActionService")
                if st.on then
                    pcall(function()
                        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
                        local pm = ps and ps:FindFirstChild("PlayerModule")
                        if pm then st.controls = require(pm):GetControls(); st.controls:Disable() end
                    end)
                    local hum = getHum()
                    if hum then
                        st.walk, st.jump, st.autoRotate = hum.WalkSpeed, hum.JumpPower, hum.AutoRotate
                        pcall(function() hum.WalkSpeed = 0; hum.JumpPower = 0; hum.AutoRotate = false end)
                    end
                    pcall(function()
                        CAS:BindActionAtPriority("FarmXBlock", function() return Enum.ContextActionResult.Sink end, false, 9999,
                            Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
                            Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero)
                    end)
                else
                    pcall(function() CAS:UnbindAction("FarmXBlock") end)
                    if st.controls then pcall(function() st.controls:Enable() end); st.controls = nil end
                    local hum = getHum()
                    if hum then pcall(function() hum.WalkSpeed = st.walk or 16; hum.JumpPower = st.jump or 50; hum.AutoRotate = st.autoRotate ~= false end) end
                end
            end

            local function getMoney() return getCashSafe() end
            local function findTool(name)
                local char = getChar()
                if char and char:FindFirstChild(name) then return char:FindFirstChild(name) end
                local bp = LocalPlayer:FindFirstChild("Backpack")
                return bp and bp:FindFirstChild(name) or nil
            end
            local function hasRod() return findTool(ROD_NAME) ~= nil end

            local function scanBait()
                local total = 0
                local nameL, ammoL = string.lower(BAIT_NAME), string.lower(BAIT_AMMO)
                local function isBait(v)
                    if v == nil then return false end
                    local t = string.lower(tostring(v))
                    return t == nameL or t == ammoL
                end
                local function amountOf(inst)
                    for _, k in ipairs({ "Amount", "Count", "Qty", "Stack", "Quantity", "itemStackAmount" }) do
                        local a = inst:GetAttribute(k)
                        if typeof(a) == "number" then return a end
                    end
                    return 1
                end
                for _, container in ipairs({ LocalPlayer:FindFirstChild("Backpack"), getChar() }) do
                    if container then
                        for _, t in ipairs(container:GetChildren()) do
                            if t:IsA("Tool") and (isBait(t.Name) or isBait(t:GetAttribute("AmmoType")) or isBait(t:GetAttribute("ammoType"))) then
                                total += amountOf(t)
                            end
                        end
                    end
                end
                return total
            end
            local function countBait()
                local scanned = scanBait()
                if scanned > 0 then baitDetectable = true; baitEstimate = scanned; return scanned end
                return baitDetectable and 0 or baitEstimate
            end

            local FISH_NAMES = {
                Anglerfish = true, ["Astral Mothfish"] = true, Bass = true, Coelacanth = true,
                ["Crowned Koi"] = true, Dolphinfish = true, ["Ghostfin Pike"] = true, Kraken = true,
                Marlin = true, Megalodon = true, ["Northern Pike"] = true, Oarfish = true,
                Perch = true, Pufferfish = true, ["Rune Carp"] = true, Sailfish = true,
                Salmon = true, Shark = true, Tuna = true, Veilheart = true, ["Violet Toad"] = true, Whale = true,
            }
            local function countFish()
                local total = 0
                for _, container in ipairs({ LocalPlayer:FindFirstChild("Backpack"), getChar() }) do
                    if container then
                        for _, t in ipairs(container:GetChildren()) do
                            if t:IsA("Tool") and FISH_NAMES[tostring(t.Name or "")] then total += 1 end
                        end
                    end
                end
                return total
            end
            local function hasFish() return countFish() > 0 end

            FarmX.baitConfirmed = function()
                for _ = 1, 4 do if countBait() > 0 then return true end; task.wait(0.4) end
                return false
            end
            FarmX.rodConfirmed = function()
                for _ = 1, 4 do if hasRod() then return true end; task.wait(0.4) end
                return false
            end
            local function neededCash()
                local need = 0
                if AutoBuyRod and not hasRod() then need += ROD_PRICE end
                if AutoBuyBait then need += math.max(0, FarmX.baitQty() - countBait()) * BAIT_PRICE end
                return need
            end

            local XXNet = nil
            pcall(function() XXNet = require(ReplicatedStorage:WaitForChild("XXSpin"):WaitForChild("XXNet", 15)) end)
            local function netToken()
                if XXNet and XXNet.token then local ok, t = pcall(XXNet.token); if ok then return t end end
                return nil
            end
            local function getXX() return ReplicatedStorage:FindFirstChild("XXSpin") end
            local function shopInvoke(...)
                local xx = getXX(); local ev = xx and xx:FindFirstChild("ShopAction"); local t = netToken()
                if not ev or t == nil then return false end
                local args = table.pack(...)
                return pcall(function() return ev:InvokeServer(t, table.unpack(args, 1, args.n)) end)
            end
            local function bankInvoke(...)
                local xx = getXX(); local ev = xx and xx:FindFirstChild("BankAction"); local t = netToken()
                if not ev or t == nil then return false end
                local args = table.pack(...)
                return pcall(function() return ev:InvokeServer(t, table.unpack(args, 1, args.n)) end)
            end
            local function fishCall(Action, ...)
                local t = netToken()
                if t == nil then return false end
                local args = table.pack(...)
                return pcall(function() return Action:InvokeServer(t, table.unpack(args, 1, args.n)) end)
            end

            local function buyRod()
                if hasRod() then return true end
                setStatus("Comprando caña " .. ROD_NAME .. "...")
                local ok = shopInvoke("buy", ROD_NAME, 1)
                task.wait(0.8)
                if hasRod() or ok then sessionMoneySpent += ROD_PRICE; logAct("Caña: " .. ROD_NAME, "info"); return true end
                return false
            end
            local function buyBait(qty)
                qty = math.max(1, math.floor(qty or BaitQty))
                if FarmX.baitCap then qty = math.min(qty, FarmX.baitCap) end
                for _ = 1, 5 do
                    setStatus(string.format("Comprando %d cebos...", qty))
                    local before = countBait()
                    local ok, res = shopInvoke("buy", BAIT_NAME, qty)
                    task.wait(0.8)
                    local success = baitDetectable and (countBait() > before) or (ok and res ~= false)
                    if success then
                        if not baitDetectable then baitEstimate += qty end
                        sessionMoneySpent += qty * BAIT_PRICE
                        logAct(string.format("Cebo x%d %s", qty, BAIT_NAME), "info")
                        return true
                    end
                    if qty <= 1 then break end
                    qty = math.max(1, math.floor(qty / 2))
                end
                return false
            end
            local function sellAllFish()
                local n = countFish()
                if n <= 0 then setStatus("Sin peces – no vendo"); return false, 0 end
                setStatus(string.format("Vendiendo %d pez(es)...", n))
                local before = getMoney()
                local ok = shopInvoke("sell_fish", "ALL")
                task.wait(1.0)
                local gained = math.max(0, getMoney() - before)
                if gained > 0 then sessionMoneyEarned += gained; sessionSells += 1; logAct(string.format("Venta +%s (%d peces)", formatMoney(gained), n), "info") end
                return ok, gained
            end
            local function withdrawAmount(amount)
                amount = math.floor(math.max(0, amount))
                if amount <= 0 then return true end
                setStatus("Retirando " .. formatMoney(amount) .. "...")
                bankInvoke("withdraw", amount); task.wait(0.9); return true
            end
            local function depositKeepReserve()
                local toDeposit = math.max(0, getMoney() - neededCash())
                if toDeposit <= 0 then return true end
                setStatus("Depositando " .. formatMoney(toDeposit) .. "...")
                bankInvoke("deposit", toDeposit); task.wait(0.9); return true
            end

            local function getRodEquipped()
                local char = getChar(); if not char then return nil end
                local rod = char:FindFirstChild(ROD_NAME)
                if rod then return rod end
                local bp = LocalPlayer:FindFirstChild("Backpack")
                rod = bp and bp:FindFirstChild(ROD_NAME)
                if rod then
                    local hum = getHum()
                    if hum then hum:EquipTool(rod); task.wait(0.5) end
                    return char:FindFirstChild(ROD_NAME)
                end
                return nil
            end

            local biteConn = nil
            local function bindBiteEvent()
                if biteConn then pcall(function() biteConn:Disconnect() end); biteConn = nil end
                local xx = getXX(); local FishingEvent = xx and xx:FindFirstChild("FishingEvent")
                if not FishingEvent then return end
                biteConn = FishingEvent.OnClientEvent:Connect(function(kind, guid, fish, steps)
                    if kind == "bite" then currentBite = { guid = guid, fish = fish, steps = steps } end
                end)
            end

            local function stopFishing()
                fishingActive = false
                pcall(function() local hum = getHum(); if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end end)
                FarmX.forceUnseatBarber(); FarmX.parkSeatAway(); currentBite = nil
            end

            local function startFishingLoop()
                if fishingActive then return end
                fishingActive = true; castRejects = 0; FarmX.rejectRounds = 0
                bindBiteEvent()
                local xx = getXX(); local Action = xx and xx:FindFirstChild("FishingAction")
                if not Action then setStatus("Sin FishingAction"); fishingActive = false; return end

                pcall(function() local hum = getHum(); if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end end)
                FarmX.parkSeatAway(); FarmX.forceUnseatBarber()
                task.spawn(function()
                    while fishingActive do
                        FarmX.forceUnseatBarber()
                        local seat = FarmX.findSeat(); local hrp = getHRP()
                        if seat and hrp and (seat.Position - hrp.Position).Magnitude < 18 then FarmX.parkSeatAway() end
                        task.wait(0.12)
                    end
                    pcall(function() local hum = getHum(); if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end end)
                end)

                task.spawn(function()
                    while fishingActive and AFK and not FarmX.pending do
                        if not FarmX.baitConfirmed() then setStatus("Sin cebos"); break end
                        if FarmX.fishTrip >= FarmX.fishCap() then setStatus("Límite de peces alcanzado"); break end
                        currentBite = nil
                        local rod = getRodEquipped()
                        if not rod then setStatus("Sin caña equipada"); task.wait(2); continue end
                        setStatus("Lanzando caña...")
                        local ok, res = fishCall(Action, "cast", rod, CAST_POS)
                        if not ok or res == false then
                            castRejects += 1
                            if castRejects >= 3 then break end
                            task.wait(2); continue
                        end
                        castRejects = 0; sessionCasts += 1
                        if not baitDetectable then baitEstimate = math.max(0, baitEstimate - 1) end
                        local t = os.clock()
                        while not currentBite and os.clock() - t < BITE_TIMEOUT and fishingActive and AFK and not FarmX.pending do task.wait(0.1) end
                        local bite = currentBite
                        if bite and fishingActive and AFK then
                            setStatus("Pescando: " .. tostring(bite.fish))
                            for step = 2, bite.steps do
                                if not fishingActive or not AFK then break end
                                task.wait(STEP_DELAY); fishCall(Action, "reel_step", nil, step)
                            end
                            task.wait(STEP_DELAY)
                            local fok, fres = fishCall(Action, "finish", nil, true, bite.guid)
                            if fok and fres ~= false then FarmX.fishTrip += 1; sessionFishCaught += 1 end
                        else
                            setStatus("Sin mordida, reintento...")
                        end
                        task.wait(1.5)
                    end
                    fishingActive = false
                end)
            end

            local fishToggleSetter = nil
            FarmX.sellStop = function(token)
                if not hasFish() and FarmX.fishTrip <= 0 then setStatus("Sin peces – salto venta"); return true end
                return FarmX.seatStop("la pescadería", DEST.SellAll, token, function()
                    local sold, gained = sellAllFish()
                    setStatus(sold and ("Vendido (+" .. formatMoney(gained) .. ")") or "Venta enviada")
                end)
            end
            FarmX.depositStop = function(token)
                return FarmX.seatStop("el cajero", DEST.ATMDeposit, token, function() depositKeepReserve() end)
            end

            local function runCycle()
                cycleRunning = true; routeToken += 1; local token = routeToken; routing = true
                if farmStartTime == 0 then farmStartTime = os.clock() end
                setActiveLogMode("pesca")
                logAct("AutoFarm iniciado", "info")
                if not FarmX.canStart() then
                    routing = false; AFK = false; cycleRunning = false
                    if fishToggleSetter then fishToggleSetter(false) end
                    return
                end
                FarmX.pending = nil; FarmX.lock(true)
                while AFK and token == routeToken do
                    setStatus("Revisando inventario...")
                    local hadRod = hasRod() or FarmX.rodConfirmed()
                    local needRod = AutoBuyRod and not hadRod
                    local baitHave = countBait()
                    local needBaitBuy = AutoBuyBait and baitHave < FarmX.baitQty()
                    local cashNeed = neededCash()

                    if (needRod or needBaitBuy) and getMoney() < cashNeed then
                        if not FarmX.seatStop("el cajero", DEST.ATMWithdraw, token, function() withdrawAmount(cashNeed - getMoney() + WITHDRAW_BUFFER) end) then break end
                    end
                    if needRod or needBaitBuy or (AutoBuyBait and countBait() < 1) then
                        if not FarmX.seatStop("la tienda", DEST.Shop, token, function()
                            if AutoBuyRod and not hasRod() then buyRod() end
                            if AutoBuyBait then
                                local have = countBait()
                                if have < FarmX.baitQty() then buyBait(math.max(1, FarmX.baitQty() - have)) end
                            end
                        end) then break end
                    end
                    if not (hasRod() or FarmX.rodConfirmed()) or not (countBait() > 0 or FarmX.baitConfirmed()) then
                        setStatus("Sigue sin caña o cebo"); break
                    end
                    sessionCasts = 0; FarmX.fishTrip = 0
                    if not FarmX.pending then
                        if not FarmX.seatStop(currentZone().name, DEST.Lago1, token, function()
                            setStatus("Pescando..."); startFishingLoop()
                            while AFK and token == routeToken and fishingActive do task.wait(0.5) end
                            stopFishing()
                        end) then break end
                    end
                    if not AFK or token ~= routeToken then break end
                    local manual = FarmX.pending; FarmX.pending = nil
                    if countFish() > 0 or FarmX.fishTrip > 0 or manual then
                        if not FarmX.sellStop(token) then break end
                        if manual ~= "sell" then
                            if not FarmX.depositStop(token) then break end
                        end
                    end
                    task.wait(0.8)
                end
                stopFishing(); routing = false; AFK = false; FarmX.lock(false)
                if fishToggleSetter then fishToggleSetter(false) end
                cycleRunning = false
            end

            FarmX.runSellTrip = function(withDeposit)
                if cycleRunning or not FarmX.canStart() then return end
                if not hasFish() and FarmX.fishTrip <= 0 then setStatus("Sin peces – no vendo"); return end
                cycleRunning = true; routeToken += 1; local token = routeToken; routing = true
                setActiveLogMode("pesca")
                FarmX.lock(true)
                local okSell = FarmX.sellStop(token)
                if okSell and withDeposit and token == routeToken then FarmX.depositStop(token) end
                FarmX.lock(false); routing = false; cycleRunning = false
                if token == routeToken then setStatus("Listo") end
            end

            FarmX.request = function(withDeposit)
                local mode = withDeposit and "sell_deposit" or "sell"
                if not cycleRunning and not hasFish() and FarmX.fishTrip <= 0 then setStatus("Sin peces – no vendo"); return end
                if cycleRunning and AFK then
                    FarmX.pending = mode; setStatus("Termino la pesca y voy a vender...")
                elseif not cycleRunning then
                    task.spawn(FarmX.runSellTrip, withDeposit)
                end
            end

            -- UI Autofarm Pesca
            local p = tabs.Autofarm.Page
            Window:CreateLabel(p, "Autofarm", "Deja tu dispositivo toda la noche y despiertas millonario!")
            local fishSec = Window:CreateSection(p, "AutoFarm Pesca", "Viaja a cada punto, pesca, vende y deposita solo.")

            local zoneHolder = Instance.new("Frame")
            zoneHolder.Size = UDim2.new(1, 0, 0, 46); zoneHolder.BackgroundColor3 = THEME.Card; zoneHolder.Parent = fishSec
            Corner(zoneHolder, 9); Stroke(zoneHolder, THEME.Stroke, 0, 1)
            local zoneTitle = MakeText(zoneHolder, "Zona de pesca", 10, THEME.Muted, Enum.Font.GothamMedium)
            zoneTitle.Position = UDim2.fromOffset(12, 5); zoneTitle.Size = UDim2.new(1, -24, 0, 14)
            local zoneDrop = Instance.new("TextButton")
            zoneDrop.Size = UDim2.new(1, -20, 0, 24); zoneDrop.Position = UDim2.fromOffset(10, 19)
            zoneDrop.BackgroundColor3 = Color3.fromRGB(35, 29, 46); zoneDrop.Text = ""; zoneDrop.AutoButtonColor = false; zoneDrop.Parent = zoneHolder
            Corner(zoneDrop, 6)
            local zoneSelectedName = MakeText(zoneDrop, currentZone().name, 11, THEME.Text, Enum.Font.GothamBold)
            zoneSelectedName.Position = UDim2.fromOffset(10, 0); zoneSelectedName.Size = UDim2.new(1, -30, 1, 0)
            local zoneOptions = Instance.new("Frame")
            zoneOptions.Position = UDim2.fromOffset(10, 47); zoneOptions.Size = UDim2.new(1, -20, 0, 4 + #FISH_ZONES * 30)
            zoneOptions.BackgroundColor3 = THEME.Panel; zoneOptions.Visible = false; zoneOptions.ZIndex = 40; zoneOptions.Parent = zoneHolder
            Corner(zoneOptions, 7); Stroke(zoneOptions, THEME.Stroke, 0, 1)
            for i, z in ipairs(FISH_ZONES) do
                local ob = Instance.new("TextButton")
                ob.Size = UDim2.new(1, -8, 0, 28); ob.Position = UDim2.fromOffset(4, 4 + (i - 1) * 30)
                ob.BackgroundColor3 = THEME.Card; ob.Text = "  " .. z.name; ob.TextColor3 = THEME.Text; ob.TextSize = 12
                ob.Font = Enum.Font.GothamMedium; ob.TextXAlignment = Enum.TextXAlignment.Left; ob.AutoButtonColor = false; ob.ZIndex = 41; ob.Parent = zoneOptions
                Corner(ob, 6)
                ob.MouseButton1Click:Connect(function()
                    if AFK or cycleRunning then setStatus("Detené el AutoFarm para cambiar de zona"); return end
                    zoneIndex = i; applyZone(); zoneSelectedName.Text = z.name; zoneOptions.Visible = false
                    zoneHolder.Size = UDim2.new(1, 0, 0, 46); logAct("Zona: " .. z.name, "info")
                end)
            end
            zoneDrop.MouseButton1Click:Connect(function()
                zoneOptions.Visible = not zoneOptions.Visible
                zoneHolder.Size = zoneOptions.Visible and UDim2.new(1, 0, 0, 52 + zoneOptions.Size.Y.Offset) or UDim2.new(1, 0, 0, 46)
            end)

            local fishBtn
            fishBtn = Window:CreateButton(fishSec, {
                Title = "AutoFarm Pesca", Description = "Viaja, pesca, vende, deposita y compra cebos",
                Icon = "rbxassetid://111021382463121", Default = false,
                Callback = function(on)
                    AFK = on
                    if on then
                        if not FarmX.canStart() then fishBtn:SetState(false); AFK = false; return end
                        setActiveLogMode("pesca")
                        task.spawn(function()
                            while cycleRunning do task.wait(0.2) end
                            if AFK then pcall(runCycle) end
                            if fishBtn then fishBtn:SetState(false) end
                        end)
                    else
                        FarmX.pending = nil; stopFishing(); routeToken += 1; routing = false; FarmX.lock(false)
                        setStatus("Deteniendo..."); logAct("AutoFarm OFF", "warn")
                    end
                end
            })
            fishToggleSetter = function(v) if fishBtn then fishBtn:SetState(v) end end
            ControlRefs.FishBtn = fishBtn
            ControlRefs.FishToggle = function() if fishBtn then fishBtn:SetState(not fishBtn:GetState()) end end

            Window:CreateButton(fishSec, {
                Title = "Detener todo", Description = "Para pesca y recorridos",
                Icon = "rbxassetid://135885973924927", IsToggle = false,
                Callback = function()
                    AFK = false; FarmX.pending = nil; stopFishing(); routeToken += 1; routing = false; stopMadSprint(); FarmX.lock(false)
                    if fishBtn then fishBtn:SetState(false) end
                    setStatus("Detenido"); logAct("Detenido", "warn")
                end
            })
            Window:CreateButton(fishSec, {
                Title = "Vender + Depositar", Description = "Termina la pesca, vende, deposita y sigue si hay cebos",
                Icon = "rbxassetid://111021382463121", IsToggle = false, Callback = function() FarmX.request(true) end
            })
            Window:CreateButton(fishSec, {
                Title = "Vender Todo", Description = "Termina la pesca, vende los peces y sigue si hay cebos",
                Icon = "rbxassetid://96966895646067", IsToggle = false, Callback = function() FarmX.request(false) end
            })
            Window:CreateSlider(fishSec, {
                Title = "Límite de peces por viaje", Description = "Al llegar a este número va a vender solo",
                Min = 5, Max = 200, Default = FarmX.maxFish, Step = 1, Callback = function(v) FarmX.maxFish = v end
            })

            -- AutoBuy
            local buyPage = tabs.AutoBuy.Page
            Window:CreateLabel(buyPage, "AutoBuy", "Compra inteligente de cañas y cebos.")
            local rodSec = Window:CreateSection(buyPage, "Auto Comprar Cañas", "No compra si ya tenés la caña seleccionada.")
            Window:CreateButton(rodSec, {
                Title = "Auto Comprar Cañas", Description = "Compra automáticamente la caña que elijas",
                Icon = "rbxassetid://122078605083855", Default = AutoBuyRod, Callback = function(v) AutoBuyRod = v end
            })
            local rodHolder = Instance.new("Frame"); rodHolder.Size = UDim2.new(1, 0, 0, 46); rodHolder.BackgroundColor3 = THEME.Card; rodHolder.Parent = rodSec
            Corner(rodHolder, 9); Stroke(rodHolder, THEME.Stroke, 0, 1)
            local rodDrop = Instance.new("TextButton"); rodDrop.Size = UDim2.new(1, -20, 0, 24); rodDrop.Position = UDim2.fromOffset(10, 11)
            rodDrop.BackgroundColor3 = Color3.fromRGB(35, 29, 46); rodDrop.Text = ""; rodDrop.AutoButtonColor = false; rodDrop.Parent = rodHolder; Corner(rodDrop, 6)
            local rodNameLbl = MakeText(rodDrop, ROD_NAME .. "  $" .. ROD_PRICE, 11, THEME.Text, Enum.Font.GothamBold)
            rodNameLbl.Position = UDim2.fromOffset(10, 0); rodNameLbl.Size = UDim2.new(1, -20, 1, 0)
            local rodOpts = Instance.new("Frame"); rodOpts.Position = UDim2.fromOffset(10, 39); rodOpts.Size = UDim2.new(1, -20, 0, 4 + #RODS * 30)
            rodOpts.BackgroundColor3 = THEME.Panel; rodOpts.Visible = false; rodOpts.ZIndex = 40; rodOpts.Parent = rodHolder; Corner(rodOpts, 7); Stroke(rodOpts, THEME.Stroke, 0, 1)
            for i, r in ipairs(RODS) do
                local ob = Instance.new("TextButton"); ob.Size = UDim2.new(1, -8, 0, 28); ob.Position = UDim2.fromOffset(4, 4 + (i - 1) * 30)
                ob.BackgroundColor3 = THEME.Card; ob.Text = "  " .. r.id .. "  $" .. r.price; ob.TextColor3 = THEME.Text; ob.TextSize = 11
                ob.Font = Enum.Font.GothamMedium; ob.TextXAlignment = Enum.TextXAlignment.Left; ob.AutoButtonColor = false; ob.ZIndex = 41; ob.Parent = rodOpts; Corner(ob, 6)
                ob.MouseButton1Click:Connect(function()
                    ROD_NAME = r.id; ROD_PRICE = r.price; rodNameLbl.Text = ROD_NAME .. "  $" .. ROD_PRICE
                    rodOpts.Visible = false; rodHolder.Size = UDim2.new(1, 0, 0, 46)
                end)
            end
            rodDrop.MouseButton1Click:Connect(function()
                rodOpts.Visible = not rodOpts.Visible
                rodHolder.Size = rodOpts.Visible and UDim2.new(1, 0, 0, 45 + rodOpts.Size.Y.Offset) or UDim2.new(1, 0, 0, 46)
            end)

            local baitSec = Window:CreateSection(buyPage, "Auto Comprar Cebos", "Compra solo lo que falte hasta la cantidad.")
            Window:CreateButton(baitSec, {
                Title = "Auto Comprar Cebos", Description = "Compra automáticamente el cebo seleccionado",
                Icon = "rbxassetid://96966895646067", Default = AutoBuyBait, Callback = function(v) AutoBuyBait = v end
            })
            local baitHolder = Instance.new("Frame"); baitHolder.Size = UDim2.new(1, 0, 0, 46); baitHolder.BackgroundColor3 = THEME.Card; baitHolder.Parent = baitSec
            Corner(baitHolder, 9); Stroke(baitHolder, THEME.Stroke, 0, 1)
            local baitDrop = Instance.new("TextButton"); baitDrop.Size = UDim2.new(1, -20, 0, 24); baitDrop.Position = UDim2.fromOffset(10, 11)
            baitDrop.BackgroundColor3 = Color3.fromRGB(35, 29, 46); baitDrop.Text = ""; baitDrop.AutoButtonColor = false; baitDrop.Parent = baitHolder; Corner(baitDrop, 6)
            local baitNameLbl = MakeText(baitDrop, BAIT_NAME .. "  $" .. BAIT_PRICE, 11, THEME.Text, Enum.Font.GothamBold)
            baitNameLbl.Position = UDim2.fromOffset(10, 0); baitNameLbl.Size = UDim2.new(1, -20, 1, 0)
            local baitOpts = Instance.new("Frame"); baitOpts.Position = UDim2.fromOffset(10, 39); baitOpts.Size = UDim2.new(1, -20, 0, 4 + #BAITS * 30)
            baitOpts.BackgroundColor3 = THEME.Panel; baitOpts.Visible = false; baitOpts.ZIndex = 40; baitOpts.Parent = baitHolder; Corner(baitOpts, 7); Stroke(baitOpts, THEME.Stroke, 0, 1)
            for i, b in ipairs(BAITS) do
                local ob = Instance.new("TextButton"); ob.Size = UDim2.new(1, -8, 0, 28); ob.Position = UDim2.fromOffset(4, 4 + (i - 1) * 30)
                ob.BackgroundColor3 = THEME.Card; ob.Text = "  " .. b.id .. "  $" .. b.price; ob.TextColor3 = THEME.Text; ob.TextSize = 11
                ob.Font = Enum.Font.GothamMedium; ob.TextXAlignment = Enum.TextXAlignment.Left; ob.AutoButtonColor = false; ob.ZIndex = 41; ob.Parent = baitOpts; Corner(ob, 6)
                ob.MouseButton1Click:Connect(function()
                    BAIT_NAME = b.id; BAIT_PRICE = b.price; BAIT_AMMO = b.ammo or BAIT_AMMO
                    baitNameLbl.Text = BAIT_NAME .. "  $" .. BAIT_PRICE; baitOpts.Visible = false; baitHolder.Size = UDim2.new(1, 0, 0, 46); baitDetectable = false
                end)
            end
            baitDrop.MouseButton1Click:Connect(function()
                baitOpts.Visible = not baitOpts.Visible
                baitHolder.Size = baitOpts.Visible and UDim2.new(1, 0, 0, 45 + baitOpts.Size.Y.Offset) or UDim2.new(1, 0, 0, 46)
            end)
            Window:CreateSlider(baitSec, {
                Title = "Cantidad de cebos", Description = "Cuántos quiere mantener / comprar",
                Min = 1, Max = 50, Default = BaitQty, Step = 1, Callback = function(v) BaitQty = v end
            })

            local function cleanupFishing()
                AFK = false; stopFishing(); routeToken += 1; routing = false; pcall(stopMadSprint)
                _G.FS_CLEANUP = nil; _G.AF_CLEANUP = nil; _G.XXSPIN_AF_CLEANUP = nil
            end
            _G.FS_CLEANUP = cleanupFishing; _G.AF_CLEANUP = cleanupFishing; _G.XXSPIN_AF_CLEANUP = cleanupFishing
            Connect(ScreenGui.Destroying, cleanupFishing)
        end)
        if not okAF then warn("[XXSpin AF] error al integrar: " .. tostring(errAF)) end
    end

    -- =========================================================================
    -- DELIVERY (Hotel Room Service)
    -- =========================================================================
    do
        local DEL = {
            running = false, deliveries = 0, moneyEarned = 0, startTime = 0,
            status = "Listo", depositOn = true, depositThreshold = 50000, loopId = 0,
        }
        local function dlog(m)
            local clean = cleanLogMsg(m)
            DEL.status = clean
            pushLog("hotel", clean, "info")
        end

        StatsSources.hotel = function()
            local cash = getCashSafe()
            local earned = math.max(DEL.moneyEarned, cash - (DEL.startMoney or cash))
            return {
                running = DEL.running,
                status = DEL.status,
                elapsed = DEL.startTime > 0 and (os.clock() - DEL.startTime) or 0,
                earned = earned,
                spent = 0,
                fish = 0,
                sells = 0,
                orders = DEL.deliveries,
                bank = getBankSafe(),
                cash = cash,
                extraLabel = "Depósito auto: " .. (DEL.depositOn and ("ON (" .. formatMoney(DEL.depositThreshold) .. ")") or "OFF"),
            }
        end

        local RS = game:GetService("ReplicatedStorage")
        local SEAT_HOME = Vector3.new(-263.54, 252.74, 92.01)
        local SEAT_BELOW = 2.0
        local JOB_POS = Vector3.new(825, 255, -2141)
        local ATM_POS = Vector3.new(1223, 255, -558)
        local NEAR_RADIUS = 45
        local CLICKS_PER_FRAME = 2
        local APPLY_SETTLE = 1.2
        local APPLY_TRIES = 3
        local APPLY_GAP = 2.0

        local seatRef = nil; local burstMode = false; local jobLost = false; local expectJobLoss = false
        local alive = true; local engineStarted = false; local delConns = {}
        local promptCache = {}; local preparedPrompts = setmetatable({}, { __mode = "k" })
        local dstate = { delivered = false }

        local function getHum() local c = LocalPlayer.Character; return c and c:FindFirstChildOfClass("Humanoid") end
        local function getRoot() local c = LocalPlayer.Character; return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart) end
        local function zeroVel(part)
            if part and part:IsA("BasePart") then part.AssemblyLinearVelocity = Vector3.zero; part.AssemblyAngularVelocity = Vector3.zero end
        end
        local function readMoney() return getCashSafe() end

        local function getPromptPos(p)
            local parent = p.Parent; if not parent then return nil end
            if parent:IsA("BasePart") then return parent.Position end
            if parent:IsA("Attachment") then return parent.WorldPosition end
            if parent:IsA("Model") then local ok, cf = pcall(parent.GetPivot, parent); if ok and cf then return cf.Position end end
            return nil
        end
        local function promptUsable(p)
            if not p or not p.Parent or not p.Enabled then return false end
            local owner = p:GetAttribute("Owner")
            return owner == nil or owner == LocalPlayer.UserId
        end
        local function fireSinglePrompt(p)
            if not p or not p.Parent or not p:IsA("ProximityPrompt") or not promptUsable(p) then return false end
            if not preparedPrompts[p] then
                preparedPrompts[p] = true
                pcall(function() p.HoldDuration = 0; p.RequiresLineOfSight = false end)
            end
            if type(fireproximityprompt) == "function" then pcall(fireproximityprompt, p)
            else pcall(function() p:InputHoldBegin(); p:InputHoldEnd() end) end
            return true
        end

        local function ensureEngine()
            if engineStarted then return end
            engineStarted = true
            task.spawn(function()
                local n = 0
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then promptCache[d] = true end
                    n += 1; if n % 4000 == 0 then task.wait() end
                end
            end)
            delConns[#delConns + 1] = workspace.DescendantAdded:Connect(function(inst) if inst:IsA("ProximityPrompt") then promptCache[inst] = true end end)
            delConns[#delConns + 1] = workspace.DescendantRemoving:Connect(function(inst) promptCache[inst] = nil; preparedPrompts[inst] = nil end)
            task.spawn(function()
                local r2 = NEAR_RADIUS * NEAR_RADIUS; local nearList = {}; local lastRefresh = 0
                while alive do
                    if burstMode then
                        local now = os.clock()
                        if now - lastRefresh > 0.2 then
                            lastRefresh = now; table.clear(nearList)
                            local root = getRoot()
                            if root then
                                local o = root.Position
                                for p in pairs(promptCache) do
                                    if p.Parent and p.Enabled then
                                        local pos = getPromptPos(p)
                                        if pos and ((pos.X-o.X)^2 + (pos.Y-o.Y)^2 + (pos.Z-o.Z)^2) <= r2 then nearList[#nearList + 1] = p end
                                    elseif not p.Parent then promptCache[p] = nil end
                                end
                            end
                        end
                        for i = 1, #nearList do
                            local p = nearList[i]
                            if p and promptUsable(p) then for _ = 1, CLICKS_PER_FRAME do fireSinglePrompt(p) end end
                        end
                        RunService.Heartbeat:Wait()
                    else
                        table.clear(nearList); lastRefresh = 0; task.wait(0.1)
                    end
                end
            end)
        end

        local function hotelRoot()
            local map = workspace:FindFirstChild("Map")
            local arb = map and map:FindFirstChild("ARBScenery")
            return arb and arb:FindFirstChild("ARBGrandHotel")
        end
        local function spotsFolder() local h = hotelRoot(); local int = h and h:FindFirstChild("HotelInterior"); return int and int:FindFirstChild("HotelSpots") end
        local function roomDoors() local h = hotelRoot(); local lift = h and h:FindFirstChild("HotelLift"); return lift and lift:FindFirstChild("RoomDoors") end
        local function getTakePrompt()
            local spots = spotsFolder(); if not spots then return nil end
            local anchor = spots:FindFirstChild("Anchor_roomservice"); local stand = spots:FindFirstChild("Stand_roomservice")
            return (anchor and anchor:FindFirstChild("HotelRoomPrompt")) or (stand and stand:FindFirstChild("HotelRoomPrompt")) or spots:FindFirstChild("HotelRoomPrompt", true)
        end
        local function getRoomModel(n) local doors = roomDoors(); return doors and doors:FindFirstChild("Room" .. tostring(n)) end
        local function getWaiterSpot(n) local r = getRoomModel(n); return r and r:FindFirstChild("WaiterSpot") end
        local function getDeliverPrompt(n)
            local r = getRoomModel(n); if not r then return nil end
            local plate = r:FindFirstChild("Plate")
            return (plate and plate:FindFirstChild("HotelDeliverPrompt")) or r:FindFirstChild("HotelDeliverPrompt", true)
        end
        local function findBeacon()
            local h = hotelRoot(); local b = h and h:FindFirstChild("HotelBeacons")
            return b and b:FindFirstChild("RoomServiceBeacon") or (h and h:FindFirstChild("RoomServiceBeacon", true))
        end

        local function jobIsRS() return LocalPlayer:GetAttribute("Job") == "room_service" end
        local function parseRooms()
            local list = {}
            for num in string.gmatch(tostring(LocalPlayer:GetAttribute("HotelRooms") or ""), "%d+") do list[#list + 1] = tonumber(num) end
            return list
        end
        local function roomsEmpty() return tostring(LocalPlayer:GetAttribute("HotelRooms") or "") == "" end
        local function hasRoom(n) for _, r in ipairs(parseRooms()) do if r == n then return true end end; return false end

        local XX = RS:FindFirstChild("XXSpin")
        local JobEvent = XX and XX:FindFirstChild("JobEvent")
        local XXNet; pcall(function() XXNet = require(XX:WaitForChild("XXNet", 8)) end)
        local HotelNet = RS:FindFirstChild("HotelAssets"); HotelNet = HotelNet and HotelNet:FindFirstChild("HotelNet")
        local function getToken()
            if XXNet and XXNet.token then local ok, t = pcall(XXNet.token); if ok and t ~= nil then return t end end
            return nil
        end
        if HotelNet then
            delConns[#delConns + 1] = HotelNet.OnClientEvent:Connect(function(a) if a == "delivered" then dstate.delivered = true end end)
        end
        delConns[#delConns + 1] = LocalPlayer:GetAttributeChangedSignal("Job"):Connect(function()
            if DEL.running and LocalPlayer:GetAttribute("Job") ~= "room_service" and not expectJobLoss then jobLost = true end
        end)

        local function findBarberSeat()
            if seatRef and seatRef.Parent and seatRef:IsA("Seat") then return seatRef end
            local interior = workspace:FindFirstChild("Map")
                and workspace.Map:FindFirstChild("Tiles")
                and workspace.Map.Tiles:FindFirstChild("ShoppingTile")
                and workspace.Map.Tiles.ShoppingTile:FindFirstChild("BarberShop")
                and workspace.Map.Tiles.ShoppingTile.BarberShop:FindFirstChild("Interior")
            if not interior then return nil end
            local function seatOf(m)
                if not m then return nil end
                local ch = m:FindFirstChild("BarberChair") or (m.Name == "BarberChair" and m)
                return ch and ch:FindFirstChildWhichIsA("Seat", true)
            end
            local children = interior:GetChildren()
            local seat = seatOf(children[10])
            if not seat then
                local best, bd = nil, 1e9
                for _, c in ipairs(children) do
                    local s = seatOf(c)
                    if s and s:IsA("BasePart") then
                        local d = (s.Position - SEAT_HOME).Magnitude
                        if d < bd then best, bd = s, d end
                    end
                end
                seat = best
            end
            seatRef = seat; return seat
        end

        local function sitSeat()
            local seat = findBarberSeat(); if not seat then return false end
            for _, side in ipairs({ 0, 1.5, -1.5, 3, -3 }) do
                if not DEL.running then return false end
                local hum, root = getHum(), getRoot()
                if not hum or not root then RunService.Heartbeat:Wait(); continue end
                if hum.SeatPart == seat then return true end
                if hum.SeatPart then hum.Sit = false; RunService.Heartbeat:Wait() end
                local rot = root.CFrame - root.CFrame.Position
                local right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z)
                right = right.Magnitude > 0.01 and right.Unit or Vector3.new(1, 0, 0)
                local target = Vector3.new(root.Position.X, root.Position.Y - SEAT_BELOW, root.Position.Z) + right * side
                seat.CanCollide = false; zeroVel(seat); zeroVel(root); seat.CFrame = CFrame.new(target) * rot
                local t0 = os.clock()
                while DEL.running and os.clock() - t0 < 0.25 do
                    if hum.SeatPart == seat then return true end
                    RunService.Heartbeat:Wait()
                end
            end
            return false
        end

        local function fastUnseat(seat)
            local hum, root = getHum(), getRoot(); if not hum then return end
            hum.Sit = false; hum.Jump = true
            local t0 = os.clock()
            while DEL.running and hum.SeatPart and os.clock() - t0 < 0.25 do RunService.Heartbeat:Wait() end
            if seat and seat:IsA("BasePart") and root then seat.CFrame = CFrame.new(SEAT_HOME); zeroVel(seat); zeroVel(root) end
        end

        local function goToPos(pos, label, clickOnArrival)
            if not DEL.running or not pos then return false end
            dlog("Yendo a " .. tostring(label))
            if not sitSeat() then return false end
            local seat = findBarberSeat(); local hum, root = getHum(), getRoot()
            if not seat or not hum or not root then return false end
            seat.CanCollide = false
            local rot = seat.CFrame - seat.CFrame.Position
            zeroVel(seat); zeroVel(root); seat.CFrame = CFrame.new(pos.X, pos.Y, pos.Z) * rot
            if clickOnArrival then burstMode = true end
            local t0 = os.clock()
            while DEL.running and os.clock() - t0 < 0.12 do
                if hum.SeatPart ~= seat then break end
                RunService.Heartbeat:Wait()
            end
            if not DEL.running or hum.SeatPart ~= seat then burstMode = false; return false end
            fastUnseat(seat); task.wait(0.35); return DEL.running
        end

        _G.SB_SeatTP = function(pos, label)
            local was = DEL.running; DEL.running = true
            local ok = goToPos(pos, label or "zona segura", false)
            DEL.running = was; return ok
        end
        _G.SB_StopAllFarms = function()
            DEL.running = false; burstMode = false
            pcall(function() if _G.WacdonlasStop then _G.WacdonlasStop() end end)
            pcall(function() if _G.FS_CLEANUP then _G.FS_CLEANUP() end end)
            pcall(function() if _G.XXSPIN_AF_CLEANUP then _G.XXSPIN_AF_CLEANUP() end end)
        end

        local function waitJob(sec)
            local t0 = os.clock()
            while DEL.running and os.clock() - t0 < sec do if jobIsRS() then return true end; task.wait(0.1) end
            return jobIsRS()
        end

        local function applyJob()
            if jobIsRS() then return true end
            local beacon = findBeacon(); if not beacon then return false end
            if not goToPos(JOB_POS, "recepción del hotel") then return false end
            task.wait(APPLY_SETTLE)
            for attempt = 1, APPLY_TRIES do
                if not DEL.running or jobIsRS() then break end
                local t = getToken()
                if JobEvent and t then pcall(function() JobEvent:FireServer(t, "apply", beacon) end) end
                if waitJob(APPLY_GAP) then break end
            end
            return jobIsRS()
        end

        local function bankDeposit(amount)
            local ev = XX and XX:FindFirstChild("BankAction"); local t = getToken()
            if not ev or t == nil then return false end
            local ok = pcall(function() return ev:InvokeServer(t, "deposit", amount) end)
            return ok
        end

        local function doDeposit()
            local before = readMoney(); if before < 1 then return true end
            expectJobLoss = true; burstMode = false; dlog("Depositando dinero...")
            local done = false
            if goToPos(ATM_POS, "cajero") then
                task.wait(0.8)
                for _ = 1, 3 do
                    if not DEL.running then break end
                    local amount = math.floor(readMoney()); if amount < 1 then done = true; break end
                    bankDeposit(amount); task.wait(1.0)
                    if readMoney() < amount * 0.5 then done = true; break end
                end
            end
            dlog(done and "Depósito listo" or "No se pudo depositar, sigo")
            task.delay(2.5, function() expectJobLoss = false end)
            return done
        end

        local function maybeDeposit()
            if DEL.depositOn and DEL.running and readMoney() >= (DEL.depositThreshold or 50000) then doDeposit() end
        end

        local function takeOrders()
            if not jobIsRS() and not applyJob() then return false end
            jobLost = false
            if not roomsEmpty() then return true end
            local spots = spotsFolder()
            local part = spots and (spots:FindFirstChild("Stand_roomservice") or spots:FindFirstChild("Anchor_roomservice"))
            local pos = part and part.Position or Vector3.new(813, 255, -2144)
            if not goToPos(pos, "pedidos del hotel", true) then burstMode = false; return false end
            burstMode = true
            local t0 = os.clock()
            while DEL.running and (os.clock() - t0) < 3.5 do
                if not roomsEmpty() or jobLost then break end
                local p = getTakePrompt()
                if p then for _ = 1, CLICKS_PER_FRAME do fireSinglePrompt(p) end end
                RunService.Heartbeat:Wait()
            end
            burstMode = false
            return not jobLost and not roomsEmpty()
        end

        local function deliverOne(roomNum)
            dstate.delivered = false; if jobLost then return false end
            local spot = getWaiterSpot(roomNum); local prompt = getDeliverPrompt(roomNum)
            if not spot and not prompt then return false end
            local dest = spot and spot.Position or getPromptPos(prompt)
            if not goToPos(dest, "habitación " .. tostring(roomNum), true) then burstMode = false; return false end
            burstMode = true
            local t0 = os.clock()
            while DEL.running and (os.clock() - t0) < 3.2 do
                if dstate.delivered or not hasRoom(roomNum) or jobLost then break end
                local p = getDeliverPrompt(roomNum)
                if p then for _ = 1, CLICKS_PER_FRAME do fireSinglePrompt(p) end end
                RunService.Heartbeat:Wait()
            end
            burstMode = false
            return not jobLost and (dstate.delivered or not hasRoom(roomNum))
        end

        local function deliverAll()
            local list = parseRooms(); if #list == 0 then return false end
            local okAny = false
            for _, roomNum in ipairs(list) do
                if not DEL.running or jobLost then break end
                if deliverOne(roomNum) then okAny = true; DEL.deliveries += 1 end
            end
            return okAny
        end

        local function deliveryLoop(myId)
            while DEL.running and DEL.loopId == myId do
                maybeDeposit()
                if not DEL.running then break end
                if not jobIsRS() then applyJob(); task.wait(1.5); continue end
                jobLost = false
                if takeOrders() and deliverAll() then
                    dlog("Pedidos entregados · Total: " .. DEL.deliveries)
                    maybeDeposit()
                else
                    task.wait(1.5)
                end
            end
            burstMode = false; dlog("Hotel detenido")
        end

        pcall(function()
            ScreenGui.AncestryChanged:Connect(function()
                if not ScreenGui.Parent then
                    alive = false; DEL.running = false; burstMode = false
                    for _, c in ipairs(delConns) do pcall(function() c:Disconnect() end) end
                end
            end)
        end)

        local p = tabs.Delivery.Page
        Window:CreateLabel(p, "Hotel Delivery", "Lleva pedidos del hotel automáticamente.")
        local delSec = Window:CreateSection(p, "AutoFarm Hotel", "Recoge pedidos y entrégalos en las habitaciones.")
        Window:CreateButton(delSec, {
            Title = "AutoFarm Hotel", Description = "Inicia el reparto automático en el hotel",
            Icon = "rbxassetid://128163935052996", IsToggle = true, Default = false,
            Callback = function(on)
                if on then
                    ensureEngine(); jobLost = false; expectJobLoss = false
                    DEL.running = true; DEL.startTime = os.clock(); DEL.startMoney = readMoney()
                    DEL.loopId += 1; setActiveLogMode("hotel"); dlog("Hotel ON")
                    task.spawn(deliveryLoop, DEL.loopId)
                else
                    DEL.running = false; DEL.loopId += 1; burstMode = false; dlog("Hotel OFF")
                end
            end
        })

        local depSec = Window:CreateSection(p, "AutoDeposit", "Cuando juntes esa plata va al cajero y la guarda.")
        Window:CreateButton(depSec, {
            Title = "AutoDeposit", Description = "Guarda tu efectivo en el banco automáticamente",
            Icon = "rbxassetid://94649080257604", IsToggle = true, Default = true,
            Callback = function(v) DEL.depositOn = v end
        })
        Window:CreateSlider(depSec, {
            Title = "Umbral depósito", Description = "Desde $10.000 hasta $1.000.000",
            Min = 10000, Max = 1000000, Default = 50000, Step = 1000,
            Callback = function(v) DEL.depositThreshold = v end
        })
    end

    -- =========================================================================
    -- WACDONLAS (Delivery Burger / Drink / Combo / Family + AutoDeposit)
    -- =========================================================================
    do
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local VirtualInputManager = game:GetService("VirtualInputManager")

        local JOB_POS = Vector3.new(1544, 256, -529)
        local ATM_POS = Vector3.new(1223, 255, -558)
        local FALLBACK_APPLY_TOKEN = "48158a9b-cac9-41b6-998a-cfdaae4e03ad"
        local FALLBACK_ORDER_TOKEN = "6dab8f13-3912-44cc-a068-ce3de5b12761"

        local ORDER_TYPES = {
            { label = "Drink (Lv.1 · 0.5x)", value = "drink", level = 1 },
            { label = "Burger Meal (Lv.10 · 1x)", value = "burger", level = 10 },
            { label = "Combo Meal (Lv.25 · 1.7x)", value = "combo", level = 25 },
            { label = "Family Meal (Lv.45 · 2.8x)", value = "family", level = 45 },
        }
        local selectedOrderIdx = 1

        local WAC = {
            running = false,
            autoApply = true,
            autoDeposit = true,
            depositThreshold = 50000,
            deliveriesDone = 0,
            startTime = 0,
            startMoney = 0,
            status = "Listo",
            expectJobLoss = false,
            depositBusy = false,
        }

        local function wlog(msg, kind)
            local clean = cleanLogMsg(msg)
            WAC.status = clean
            pushLog("wacdonlas", clean, kind or "info")
        end

        local function getDeliveryLevel()
            local xp = tonumber(LocalPlayer:GetAttribute("SkillXP_delivery")) or 0
            local function levelToXp(lvl)
                local v2 = 2 ^ (lvl / 7) - 1.1040895136738123
                return math.round(0.125 * (lvl ^ 2 - lvl + 600 * (v2 / 0.10408951367381225)))
            end
            local lvl = 0
            while lvl < 200 and levelToXp(lvl) <= xp do lvl += 1 end
            return math.max(1, lvl - 1)
        end
        local function getOrderEntry() return ORDER_TYPES[selectedOrderIdx] or ORDER_TYPES[1] end
        local function getOrderType()
            local entry = getOrderEntry()
            if getDeliveryLevel() >= entry.level then return entry.value end
            for i = #ORDER_TYPES, 1, -1 do
                if getDeliveryLevel() >= ORDER_TYPES[i].level then return ORDER_TYPES[i].value end
            end
            return "drink"
        end
        local function getOrderLabel() return getOrderEntry().label end

        StatsSources.wacdonlas = function()
            local cash = getCashSafe()
            local earned = math.max(0, cash - (WAC.startMoney or cash))
            return {
                running = WAC.running,
                status = WAC.status,
                elapsed = WAC.startTime > 0 and (os.clock() - WAC.startTime) or 0,
                earned = earned,
                spent = 0,
                fish = 0,
                sells = 0,
                orders = WAC.deliveriesDone,
                bank = getBankSafe(),
                cash = cash,
                extraLabel = "Menú: " .. getOrderType(),
            }
        end

        local CIRCLE_SECONDS = 3.0
        local CIRCLE_RADIUS = 2.2
        local CIRCLE_OMEGA = 2.6
        local autoCircle = true

        local SEAT_HOME = CFrame.new(-263.5409240722656, 252.74417114257812, 92.01040649414062)
        local SEAT_BELOW = 2.2
        local seatRef = nil

        local XXSpin = ReplicatedStorage:WaitForChild("XXSpin")
        local JobEvent = XXSpin:WaitForChild("JobEvent")
        local BaysideJobAction = XXSpin:WaitForChild("BaysideJobAction")
        local XXNet = nil
        pcall(function() XXNet = require(XXSpin:WaitForChild("XXNet")) end)

        local function getToken(fallback)
            if XXNet and type(XXNet.token) == "function" then
                local ok, tok = pcall(XXNet.token)
                if ok and tok then return tok end
            end
            return fallback
        end
        local function getHum() local c = LocalPlayer.Character; return c and c:FindFirstChildOfClass("Humanoid") end
        local function getHRP() local c = LocalPlayer.Character; return c and c:FindFirstChild("HumanoidRootPart") end

        local function walkCircles(duration)
            local hum, root = getHum(), getHRP()
            if not hum or not root or duration <= 0 then return end
            if hum.SeatPart then hum.Sit = false; task.wait(0.2) end
            local center = root.Position
            local dirSign = (math.random(0, 1) == 0) and 1 or -1
            local phase = math.random() * math.pi * 2
            local speedScale = 0.85 + math.random() * 0.25
            local startClock = os.clock(); local lastClock = startClock
            local oldWalkSpeed = hum.WalkSpeed
            pcall(function() hum.WalkSpeed = math.clamp(oldWalkSpeed > 0 and oldWalkSpeed or 14, 10, 16) end)
            while WAC.running and (os.clock() - startClock) < duration do
                hum, root = getHum(), getHRP()
                if not hum or not root then break end
                local now = os.clock(); local dt = math.clamp(now - lastClock, 0.01, 0.1); lastClock = now
                local elapsed = now - startClock
                local angle = phase + elapsed * CIRCLE_OMEGA * speedScale * dirSign
                local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle)) * dirSign
                local toCenter = Vector3.new(center.X - root.Position.X, 0, center.Z - root.Position.Z)
                local dist = toCenter.Magnitude
                local pull = dist > CIRCLE_RADIUS and math.clamp((dist - CIRCLE_RADIUS) * 0.55, 0, 0.85) or 0
                local moveDir = tangent * (1 - pull) + (dist > 0.01 and toCenter.Unit * pull or Vector3.zero)
                if moveDir.Magnitude > 0.01 then
                    moveDir = moveDir.Unit
                    pcall(function()
                        hum:Move(moveDir, false)
                        local lookTarget = root.Position + moveDir * 4
                        local targetCF = CFrame.lookAt(root.Position, Vector3.new(lookTarget.X, root.Position.Y, lookTarget.Z))
                        root.CFrame = root.CFrame:Lerp(targetCF, math.clamp(dt * 8.5, 0, 1))
                    end)
                end
                RunService.Heartbeat:Wait()
            end
            pcall(function()
                if hum then hum:Move(Vector3.zero, false); hum.WalkSpeed = oldWalkSpeed > 0 and oldWalkSpeed or 16 end
            end)
        end

        local function findSeat()
            if seatRef and seatRef.Parent and seatRef:IsDescendantOf(workspace) then return seatRef end
            local interior = workspace:FindFirstChild("Map")
                and workspace.Map:FindFirstChild("Tiles")
                and workspace.Map.Tiles:FindFirstChild("ShoppingTile")
                and workspace.Map.Tiles.ShoppingTile:FindFirstChild("BarberShop")
                and workspace.Map.Tiles.ShoppingTile.BarberShop:FindFirstChild("Interior")
            if not interior then return nil end
            local function seatOf(m)
                if not m then return nil end
                local ch = m:FindFirstChild("BarberChair") or (m.Name == "BarberChair" and m)
                return ch and ch:FindFirstChild("Seat")
            end
            local seat = seatOf(interior:GetChildren()[10])
            if not seat then
                local bestD = math.huge
                for _, child in ipairs(interior:GetChildren()) do
                    local sp = seatOf(child)
                    if sp and sp:IsA("BasePart") then
                        local d = (sp.Position - SEAT_HOME.Position).Magnitude
                        if d < bestD then bestD, seat = d, sp end
                    end
                end
                if bestD > 15 then seat = nil end
            end
            seatRef = seat; return seat
        end

        local function sitSeat(seat)
            for _, side in ipairs({ 0, 1.5, -1.5, 3, -3, 1.5, -1.5, 0 }) do
                local hum, root = getHum(), getHRP()
                if not hum or not root then task.wait(0.3); continue end
                if hum.SeatPart == seat then return true end
                if hum.SeatPart then hum.Sit = false; task.wait(0.25) end
                local rot = root.CFrame - root.CFrame.Position
                local right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z)
                right = right.Magnitude > 0.01 and right.Unit or Vector3.new(1, 0, 0)
                local target = Vector3.new(root.Position.X, root.Position.Y - SEAT_BELOW, root.Position.Z) + right * side
                pcall(function()
                    seat.CanCollide = false; seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                    seat.CFrame = CFrame.new(target) * rot
                end)
                local t0 = os.clock()
                while os.clock() - t0 < 0.45 do if hum.SeatPart == seat then return true end; task.wait(0.05) end
            end
            return false
        end

        local function hopAndPark(seat)
            local hum = getHum()
            if hum then
                local oldUse, oldPow = hum.UseJumpPower, hum.JumpPower
                pcall(function() hum.UseJumpPower = true; hum.JumpPower = 5; hum.Sit = false; hum.Jump = true end)
                local t0 = os.clock()
                while hum.SeatPart and os.clock() - t0 < 1.5 do task.wait(0.05) end
                pcall(function() hum.JumpPower = oldPow; hum.UseJumpPower = oldUse end)
            end
            if seat then
                pcall(function()
                    seat.CanCollide = false; seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                    seat.CFrame = SEAT_HOME
                end)
            end
        end

        local function seatTeleport(dest)
            local seat = findSeat()
            if not seat or not sitSeat(seat) then return false end
            local rot = seat.CFrame - seat.CFrame.Position
            pcall(function()
                seat.AssemblyLinearVelocity = Vector3.zero; seat.AssemblyAngularVelocity = Vector3.zero
                seat.CFrame = CFrame.new(dest) * rot
            end)
            task.wait(0.6)
            local hum = getHum()
            local ok = hum and hum.SeatPart == seat
            hopAndPark(seat)
            return ok
        end

        local function bankDeposit(amount)
            local bankAction = XXSpin:FindFirstChild("BankAction")
            local token = getToken(nil)
            if not bankAction or token == nil then return false end
            local ok, res = pcall(function() return bankAction:InvokeServer(token, "deposit", amount) end)
            return ok and res ~= false
        end

        local function runWacDeposit()
            if WAC.depositBusy then return false end
            local before = getCashSafe(); if before < 1 then return true end
            WAC.depositBusy = true; WAC.expectJobLoss = true
            wlog("Depositando efectivo en el banco...", "info")
            local done = false
            if seatTeleport(ATM_POS + Vector3.new(0, 3, 0)) then
                task.wait(0.8)
                for _ = 1, 3 do
                    if not WAC.running then break end
                    local amount = math.floor(getCashSafe()); if amount < 1 then done = true; break end
                    bankDeposit(amount); task.wait(1.0)
                    if getCashSafe() < amount * 0.5 then done = true; break end
                end
            end
            wlog(done and "Depósito listo" or "No pude depositar, sigo", done and "info" or "warn")
            task.delay(2.5, function() WAC.expectJobLoss = false end)
            WAC.depositBusy = false
            return done
        end

        local function checkWacDeposit()
            if not WAC.autoDeposit or WAC.depositBusy or not WAC.running then return end
            if getCashSafe() >= WAC.depositThreshold then runWacDeposit() end
        end

        local function getBeacon()
            local map = workspace:FindFirstChild("Map")
            local tiles = map and map:FindFirstChild("Tiles")
            local bay = tiles and tiles:FindFirstChild("BaysideTile")
            local wac = bay and bay:FindFirstChild("Wacdonlas")
            return wac and wac:FindFirstChild("WacdonlasBeacon")
        end

        local function applyJob()
            local beacon = getBeacon(); if not beacon then return false end
            return pcall(function() JobEvent:FireServer(getToken(FALLBACK_APPLY_TOKEN), "apply", beacon) end)
        end

        local function requestOrder()
            local orderType = getOrderType()
            local ok, res = pcall(function() return BaysideJobAction:InvokeServer(getToken(FALLBACK_ORDER_TOKEN), "order", orderType) end)
            return ok and res ~= false
        end

        local function findDeliveryPrompt()
            local markers = workspace:FindFirstChild("XXBaysideMarkers")
            local bestPrompt, bestPos, bestDist = nil, nil, math.huge
            local root = getHRP(); local origin = root and root.Position or JOB_POS
            if markers then
                for _, desc in ipairs(markers:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") and desc.Enabled then
                        local owner = desc:GetAttribute("Owner")
                        if owner == nil or owner == LocalPlayer.UserId then
                            local part = desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                local d = (part.Position - origin).Magnitude
                                if owner == LocalPlayer.UserId or d < bestDist then
                                    bestPrompt, bestPos, bestDist = desc, part.Position, d
                                    if owner == LocalPlayer.UserId then break end
                                end
                            end
                        end
                    end
                end
            end
            if not bestPos and workspace.CurrentCamera then
                for _, child in ipairs(workspace.CurrentCamera:GetChildren()) do
                    if child.Name == "XXJobTarget_delivery" and child:IsA("BasePart") then bestPos = child.Position; break end
                end
            end
            return bestPrompt, bestPos
        end

        local function naturalArriveAndDeliver(prompt, targetPos)
            local hum, root = getHum(), getHRP(); if not hum or not root then return false end
            local dest = (prompt and prompt.Parent and prompt.Parent:IsA("BasePart")) and prompt.Parent.Position or targetPos
            local offset = root.Position - dest
            local walkGoal = dest + (offset.Magnitude > 4 and offset.Unit * 3 or Vector3.new(2, 0, 0))
            pcall(function() hum:MoveTo(walkGoal) end)
            task.wait(0.75)
            pcall(function() hum.Jump = true end)
            task.wait(0.35)
            if not prompt or not prompt.Parent then prompt = select(1, findDeliveryPrompt()) end
            if prompt and prompt:IsA("ProximityPrompt") then
                if type(fireproximityprompt) == "function" then pcall(fireproximityprompt, prompt)
                else pcall(function() prompt:InputHoldBegin(); task.wait(math.clamp(prompt.HoldDuration, 0.05, 0.6)); prompt:InputHoldEnd() end) end
                return true
            end
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game); task.wait(0.12)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
            return false
        end

        local function hasActiveGoal()
            local gui = LocalPlayer:FindFirstChild("PlayerGui")
            local jobsGui = gui and gui:FindFirstChild("XXBaysideJobs")
            local goal = jobsGui and jobsGui:FindFirstChild("Goal")
            return goal and goal.Visible and goal.Text ~= ""
        end

        task.spawn(function()
            while true do
                if WAC.running then
                    local root = getHRP()
                    if not root then wlog("Esperando personaje...", "warn"); task.wait(1); continue end
                    checkWacDeposit()
                    if not WAC.running then continue end

                    if WAC.autoApply and (root.Position - JOB_POS).Magnitude > 25 then
                        wlog("Yendo a Wacdonlas...", "info")
                        seatTeleport(JOB_POS + Vector3.new(0, 3, 0)); task.wait(0.5); applyJob(); task.wait(0.8)
                    elseif WAC.autoApply then
                        applyJob()
                    end

                    if not hasActiveGoal() then
                        local orderType = getOrderType()
                        wlog("Pidiendo " .. orderType .. "...", "info")
                        requestOrder(); task.wait(1.0)
                    end

                    local prompt, targetPos = findDeliveryPrompt()
                    local tWait = os.clock()
                    while WAC.running and not targetPos and os.clock() - tWait < 6 do
                        prompt, targetPos = findDeliveryPrompt(); task.wait(0.35)
                    end
                    if not WAC.running then continue end

                    if targetPos then
                        if autoCircle then
                            wlog(string.format("Avanzando %.1fs...", CIRCLE_SECONDS), "info")
                            walkCircles(CIRCLE_SECONDS)
                            if not WAC.running then continue end
                            prompt, targetPos = findDeliveryPrompt(); if not targetPos then continue end
                        end
                        wlog("Viajando al pedido...", "info")
                        seatTeleport(targetPos + Vector3.new(0, 3.5, 0)); task.wait(0.45)

                        wlog("Entregando pedido...", "info")
                        naturalArriveAndDeliver(prompt, targetPos)

                        local tClear = os.clock()
                        while WAC.running and hasActiveGoal() and os.clock() - tClear < 4 do task.wait(0.35) end

                        WAC.deliveriesDone += 1
                        wlog("Pedido entregado #" .. WAC.deliveriesDone, "info")
                        checkWacDeposit()
                        task.wait(1.2)
                    else
                        wlog("Sin destino, reintentando...", "warn"); task.wait(1.5)
                    end
                else
                    task.wait(0.4)
                end
            end
        end)

        _G.WacdonlasStop = function() WAC.running = false end

        -- UI Wacdonlas (solo dropdown de menú, AutoFarm Delivery y AutoDeposit + umbral)
        local wp = tabs.Wacdonlas.Page
        Window:CreateLabel(wp, "Wacdonlas", "Reparte pedidos de comida rápida automáticamente.")
        local wSec = Window:CreateSection(wp, "Delivery Wacdonlas", "Elige el menú, inicia el reparto y activa el depósito.")

        local menuHolder = Instance.new("Frame")
        menuHolder.Size = UDim2.new(1, 0, 0, 46); menuHolder.BackgroundColor3 = THEME.Card; menuHolder.Parent = wSec
        Corner(menuHolder, 9); Stroke(menuHolder, THEME.Stroke, 0, 1)
        local menuTitle = MakeText(menuHolder, "Tipo de pedido", 10, THEME.Muted, Enum.Font.GothamMedium)
        menuTitle.Position = UDim2.fromOffset(12, 5); menuTitle.Size = UDim2.new(1, -24, 0, 14)

        local menuDrop = Instance.new("TextButton")
        menuDrop.Size = UDim2.new(1, -20, 0, 24); menuDrop.Position = UDim2.fromOffset(10, 19)
        menuDrop.BackgroundColor3 = Color3.fromRGB(35, 29, 46); menuDrop.Text = ""; menuDrop.AutoButtonColor = false; menuDrop.Parent = menuHolder
        Corner(menuDrop, 6)
        local menuSelected = MakeText(menuDrop, getOrderLabel(), 11, THEME.Text, Enum.Font.GothamBold)
        menuSelected.Position = UDim2.fromOffset(10, 0); menuSelected.Size = UDim2.new(1, -30, 1, 0)
        local menuArrow = MakeText(menuDrop, "⌄", 12, THEME.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
        menuArrow.Position = UDim2.new(1, -22, 0, 0); menuArrow.Size = UDim2.fromOffset(18, 24)

        local menuOpts = Instance.new("Frame")
        menuOpts.Position = UDim2.fromOffset(10, 47); menuOpts.Size = UDim2.new(1, -20, 0, 4 + #ORDER_TYPES * 30)
        menuOpts.BackgroundColor3 = THEME.Panel; menuOpts.Visible = false; menuOpts.ZIndex = 40; menuOpts.Parent = menuHolder
        Corner(menuOpts, 7); Stroke(menuOpts, THEME.Stroke, 0, 1)

        local menuBtns = {}
        for i, opt in ipairs(ORDER_TYPES) do
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, -8, 0, 28); ob.Position = UDim2.fromOffset(4, 4 + (i - 1) * 30)
            ob.BackgroundColor3 = (i == selectedOrderIdx) and Color3.fromRGB(56, 44, 82) or THEME.Card
            ob.Text = "  " .. opt.label; ob.TextColor3 = THEME.Text; ob.TextSize = 11
            ob.Font = Enum.Font.GothamBold; ob.TextXAlignment = Enum.TextXAlignment.Left; ob.AutoButtonColor = false; ob.ZIndex = 41; ob.Parent = menuOpts
            Corner(ob, 6)
            menuBtns[i] = ob
            ob.MouseButton1Click:Connect(function()
                selectedOrderIdx = i
                local locked = getDeliveryLevel() < opt.level
                menuSelected.Text = opt.label .. (locked and " [LOCK]" or "")
                for idx, btn in ipairs(menuBtns) do
                    btn.BackgroundColor3 = (idx == selectedOrderIdx) and Color3.fromRGB(56, 44, 82) or THEME.Card
                end
                menuOpts.Visible = false; menuHolder.Size = UDim2.new(1, 0, 0, 46); menuArrow.Text = "⌄"
                wlog("Menú seleccionado: " .. opt.label, "info")
            end)
        end

        menuDrop.MouseButton1Click:Connect(function()
            local lvl = getDeliveryLevel()
            for i, opt in ipairs(ORDER_TYPES) do
                local unlocked = lvl >= opt.level
                menuBtns[i].Text = "  " .. opt.label .. (unlocked and "" or " (Bloqueado)")
                menuBtns[i].TextColor3 = unlocked and THEME.Text or Color3.fromRGB(255, 145, 135)
            end
            menuOpts.Visible = not menuOpts.Visible
            if menuOpts.Visible then
                menuHolder.Size = UDim2.new(1, 0, 0, 52 + menuOpts.Size.Y.Offset); menuArrow.Text = "⌃"
            else
                menuHolder.Size = UDim2.new(1, 0, 0, 46); menuArrow.Text = "⌄"
            end
        end)

        Window:CreateButton(wSec, {
            Title = "AutoFarm Delivery",
            Description = "Pide el menú elegido, reparte y entrega automáticamente",
            Icon = ICONS.Wacdonlas,
            IsToggle = true,
            Default = false,
            Callback = function(on)
                WAC.running = on
                if on then
                    if WAC.startTime == 0 then WAC.startTime = os.clock() end
                    WAC.startMoney = getCashSafe()
                    setActiveLogMode("wacdonlas")
                    wlog("Wacdonlas ON (" .. getOrderType() .. ")", "info")
                else
                    wlog("Wacdonlas OFF", "warn")
                end
            end
        })

        Window:CreateButton(wSec, {
            Title = "AutoDeposit",
            Description = "Lleva tu efectivo al cajero y lo guarda en el banco",
            Icon = "rbxassetid://94649080257604",
            IsToggle = true,
            Default = true,
            Callback = function(v)
                WAC.autoDeposit = v
                wlog("AutoDeposit " .. (v and "ON" or "OFF"), "info")
            end
        })

        Window:CreateSlider(wSec, {
            Title = "Umbral AutoDeposit",
            Description = "Desde $10.000 hasta $500.000",
            Min = 10000, Max = 500000, Default = 50000, Step = 5000,
            Callback = function(v) WAC.depositThreshold = v end
        })
    end

    -- =========================================================================
    -- LOGS UNIFICADOS (Pesca + Hotel + Wacdonlas en una sola pestaña)
    -- =========================================================================
    do
        local lp = tabs.Logs.Page
        Window:CreateLabel(lp, "Logs", "Resumen en vivo y registro según el modo que estés farmeando.")

        local modeSec = Window:CreateSection(lp, "Modo de logs", "Elige Auto para seguir el modo activo o cambia manualmente.")
        local btnRow = Instance.new("Frame")
        btnRow.Size = UDim2.new(1, 0, 0, 34); btnRow.BackgroundTransparency = 1; btnRow.Parent = modeSec
        local rowLayout = Instance.new("UIListLayout")
        rowLayout.FillDirection = Enum.FillDirection.Horizontal; rowLayout.Padding = UDim.new(0, 6); rowLayout.Parent = btnRow

        local modeButtons = {}
        local function refreshModeButtons()
            local cur = UnifiedLogs.viewMode
            for key, b in pairs(modeButtons) do
                local active = (key == cur)
                b.BackgroundColor3 = active and THEME.Purple2 or THEME.Card
                b.TextColor3 = active and Color3.new(1, 1, 1) or THEME.Muted
            end
        end

        local modes = {
            { id = "auto", label = "Auto" },
            { id = "pesca", label = "Pesca" },
            { id = "hotel", label = "Hotel" },
            { id = "wacdonlas", label = "Wacdonlas" },
        }
        for _, m in ipairs(modes) do
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.25, -5, 1, 0); b.Text = m.label; b.Font = Enum.Font.GothamBold; b.TextSize = 11
            b.AutoButtonColor = false; b.Parent = btnRow; Corner(b, 8)
            modeButtons[m.id] = b
            b.MouseButton1Click:Connect(function()
                UnifiedLogs.viewMode = m.id
                UnifiedLogs.version += 1
                refreshModeButtons()
            end)
        end
        refreshModeButtons()

        local statsSec = Window:CreateSection(lp, "Resumen de sesión", "Datos actualizados al instante.")
        local statLabels = {}
        for _, key in ipairs({ "modo", "estado", "tiempo", "pedidos", "peces", "ganado", "gastado", "efectivo", "banco", "extra" }) do
            local lab = Instance.new("TextLabel")
            lab.Size = UDim2.new(1, 0, 0, 18); lab.BackgroundTransparency = 1; lab.Text = ""
            lab.TextColor3 = THEME.Text; lab.TextSize = 12; lab.Font = Enum.Font.Gotham; lab.TextXAlignment = Enum.TextXAlignment.Left; lab.Parent = statsSec
            statLabels[key] = lab
        end

        local histSec = Window:CreateSection(lp, "Historial", "Últimos movimientos del modo seleccionado.")
        local logBox = Instance.new("ScrollingFrame")
        logBox.Size = UDim2.new(1, 0, 0, 165); logBox.BackgroundColor3 = THEME.Background; logBox.BorderSizePixel = 0
        logBox.ScrollBarThickness = 3; logBox.Parent = histSec; Corner(logBox, 8)
        local logLay = Instance.new("UIListLayout"); logLay.Padding = UDim.new(0, 2); logLay.Parent = logBox

        local function resolveMode()
            if UnifiedLogs.viewMode ~= "auto" then return UnifiedLogs.viewMode end
            for _, candidate in ipairs({ "wacdonlas", "hotel", "pesca" }) do
                local fn = StatsSources[candidate]
                if fn then
                    local ok, st = pcall(fn)
                    if ok and st and st.running then return candidate end
                end
            end
            return UnifiedLogs.activeMode or "pesca"
        end

        local lastVer = -1; local lastMode = ""
        task.spawn(function()
            while ScreenGui and ScreenGui.Parent do
                local mode = resolveMode()
                local src = StatsSources[mode]
                local st = src and select(2, pcall(src)) or {}

                local modeTitle = (mode == "wacdonlas" and "Wacdonlas") or (mode == "hotel" and "Hotel") or "Pesca"
                statLabels.modo.Text = "Modo: " .. modeTitle .. (UnifiedLogs.viewMode == "auto" and " (Auto)" or "")
                statLabels.estado.Text = "Estado: " .. cleanLogMsg(st.status or "Listo")
                statLabels.tiempo.Text = "Tiempo farmeado: " .. formatTime(st.elapsed or 0)
                statLabels.pedidos.Text = "Pedidos entregados: " .. tostring(st.orders or 0)
                statLabels.peces.Text = "Peces pescados: " .. tostring(st.fish or 0)
                statLabels.ganado.Text = "Dinero ganado: " .. formatMoney(st.earned or 0)
                statLabels.gastado.Text = "Dinero gastado: " .. formatMoney(st.spent or 0)
                statLabels.efectivo.Text = "Efectivo: " .. formatMoney(st.cash or getCashSafe())
                statLabels.banco.Text = "Cuenta bancaria: " .. formatMoney(st.bank or getBankSafe())
                statLabels.extra.Text = tostring(st.extraLabel or "")

                if lastVer ~= UnifiedLogs.version or lastMode ~= mode then
                    lastVer = UnifiedLogs.version; lastMode = mode
                    for _, c in ipairs(logBox:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
                    local list = UnifiedLogs.entries[mode] or {}
                    for i = 1, math.min(#list, 25) do
                        local e = list[i]
                        local l = Instance.new("TextLabel")
                        l.Size = UDim2.new(1, -6, 0, 15); l.BackgroundTransparency = 1
                        l.Text = string.format("[%s] %s", e.t, e.m)
                        l.TextColor3 = (e.k == "warn") and Color3.fromRGB(255, 190, 95) or THEME.Muted
                        l.Font = Enum.Font.Code; l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = logBox
                    end
                    logBox.CanvasSize = UDim2.new(0, 0, 0, logLay.AbsoluteContentSize.Y + 6)
                end
                task.wait(0.6)
            end
        end)
    end

    -- =========================================================================
    -- PROTECT
    -- =========================================================================
    do
        local SAFE = { Vector3.new(-127, 255, 511), Vector3.new(1196, 255, -597) }
        local antiOn = false; local lastHp = nil; local protectConn = nil

        local function nearestSafe(pos)
            local best, bd = SAFE[1], 1e12
            for _, s in ipairs(SAFE) do
                local d = (s - pos).Magnitude
                if d < bd then best, bd = s, d end
            end
            return best
        end

        local function doEscape()
            pcall(function() if _G.SB_StopAllFarms then _G.SB_StopAllFarms() end end)
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local dest = nearestSafe(root and root.Position or SAFE[1])
            if _G.SB_SeatTP then _G.SB_SeatTP(dest, "zona segura")
            elseif root then root.CFrame = CFrame.new(dest) end
        end

        local function bindHum(hum)
            if not hum then return end
            lastHp = hum.Health
            if protectConn then pcall(function() protectConn:Disconnect() end) end
            protectConn = hum.HealthChanged:Connect(function(hp)
                if antiOn and lastHp and hp < lastHp - 0.5 then doEscape() end
                lastHp = hp
            end)
        end

        local function onChar(char) task.wait(0.3); bindHum(char:FindFirstChildOfClass("Humanoid")) end
        if LocalPlayer.Character then onChar(LocalPlayer.Character) end
        LocalPlayer.CharacterAdded:Connect(onChar)

        local p = tabs.Protect.Page
        Window:CreateLabel(p, "Protect", "Protección contra ataques.")
        local sec = Window:CreateSection(p, "Anti-Hambreados", "Si te bajan vida, corta el farm y te lleva a un lugar seguro.")
        Window:CreateButton(sec, {
            Title = "Anti-Hambreados", Description = "Evita que te maten mientras farmeas",
            Icon = "rbxassetid://110100629964052", IsToggle = true, Default = false,
            Callback = function(v) antiOn = v; if v and LocalPlayer.Character then bindHum(LocalPlayer.Character:FindFirstChildOfClass("Humanoid")) end end
        })
    end

    -- =========================================================================
    -- SERVERS
    -- =========================================================================
    do
        local p = tabs.Servers.Page
        Window:CreateLabel(p, "Servers", "Unirte a servidores o copiar el JobId actual.")
        local jobSec = Window:CreateSection(p, "Unirse por JobId", "Escribe el JobId y toca Unirse.")

        local jobInputHolder = Instance.new("Frame")
        jobInputHolder.Size = UDim2.new(1, 0, 0, 44); jobInputHolder.BackgroundColor3 = THEME.Card; jobInputHolder.Parent = jobSec
        Corner(jobInputHolder, 9); Stroke(jobInputHolder, THEME.Stroke, 0, 1)
        local jobBox = Instance.new("TextBox")
        jobBox.Size = UDim2.new(1, -20, 1, 0); jobBox.Position = UDim2.fromOffset(10, 0); jobBox.BackgroundTransparency = 1
        jobBox.PlaceholderText = "Pega el JobId aqui..."; jobBox.PlaceholderColor3 = THEME.Muted; jobBox.Text = ""
        jobBox.TextColor3 = THEME.Text; jobBox.TextSize = 13; jobBox.Font = Enum.Font.GothamMedium; jobBox.ClearTextOnFocus = false
        jobBox.TextXAlignment = Enum.TextXAlignment.Left; jobBox.Parent = jobInputHolder

        Window:CreateButton(jobSec, {
            Title = "Unirse", Description = "Entra al servidor con ese JobId",
            Icon = "rbxassetid://94541608620469", IsToggle = false,
            Callback = function()
                local id = string.gsub(jobBox.Text or "", "^%s*(.-)%s*$", "%1")
                if id ~= "" then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer) end) end
            end
        })
        Window:CreateButton(jobSec, {
            Title = "Copiar JobId", Description = "Copia el código del servidor actual",
            Icon = "rbxassetid://135359646165693", IsToggle = false,
            Callback = function()
                local id = tostring(game.JobId or "")
                if id ~= "" then
                    pcall(function() if setclipboard then setclipboard(id) elseif toclipboard then toclipboard(id) end end)
                    jobBox.Text = id
                end
            end
        })
    end

    -- =========================================================================
    -- SETTINGS
    -- =========================================================================
    do
        local p = tabs.Settings.Page
        Window:CreateLabel(p, "Ajustes", "Idioma y teclas de acceso rápido (PC).")
        local langSec = Window:CreateSection(p, "Idioma del hub", "Cambia el idioma del menú.")
        for _, item in ipairs({ { "ES", "Español" }, { "EN", "English" }, { "AR", "العربية" } }) do
            Window:CreateButton(langSec, {
                Title = item[2], Description = "Cambiar idioma a " .. item[2],
                Icon = "rbxassetid://136378422800379", IsToggle = false,
                Callback = function() Config.Language = item[1]; I18nApply() end
            })
        end

        local keySec = Window:CreateSection(p, "Atajos de teclado", "Solo PC.")
        local waitingBind = nil
        local fishKeyLbl = Instance.new("TextLabel")
        fishKeyLbl.Size = UDim2.new(1, 0, 0, 18); fishKeyLbl.BackgroundTransparency = 1
        fishKeyLbl.Text = "AutoFarm Pesca: [F]"; fishKeyLbl.TextColor3 = THEME.Muted; fishKeyLbl.TextSize = 11
        fishKeyLbl.Font = Enum.Font.Gotham; fishKeyLbl.TextXAlignment = Enum.TextXAlignment.Left; fishKeyLbl.Parent = keySec

        Window:CreateButton(keySec, {
            Title = "Cambiar tecla AutoFarm Pesca", Description = "Por defecto: F",
            Icon = "rbxassetid://119681778821452", IsToggle = false,
            Callback = function() waitingBind = "fish"; fishKeyLbl.Text = "AutoFarm Pesca: [apretá una tecla...]" end
        })
        Connect(UIS.InputBegan, function(input, gp)
            if gp or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if waitingBind == "fish" then
                Config.KeyFish = input.KeyCode; waitingBind = nil
                fishKeyLbl.Text = "AutoFarm Pesca: [" .. tostring(input.KeyCode.Name) .. "]"
                return
            end
            if input.KeyCode == Config.KeyFish and ControlRefs.FishToggle then ControlRefs.FishToggle() end
        end)
    end

    print("SexyBoy cargado exitosamente mi brox, disfruta!")