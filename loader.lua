if not game:IsLoaded() then
    game.Loaded:Wait()
end

if getgenv().LD_LOADER_LOADED == true then
    print("[Lamduck] Loader already loaded!")
    return
end
getgenv().LD_LOADER_LOADED = true
task.delay(10, function()
    getgenv().LD_LOADER_LOADED = false
end)

print("[Loader] Hola...")

local SOURCE_URLS = {
    "https://lamduck2005.github.io/RobloxScript",
    "https://raw.githubusercontent.com/lamduck2005/RobloxScript/master",
    "https://cdn.jsdelivr.net/gh/lamduck2005/RobloxScript@master",
}

local GAME_LIST = {
    { GameId = 10454554751, Display = "Unbox ASMR",        File = "UnboxASMR.luau" },
    { GameId = 10039338037, Display = "Build A Ring Farm", File = "BuildARingFarm.luau" },
    { GameId = 10757310839, Display = "Build A Ring Farm 2", File = "BuildARingFarm2.luau" },
    { GameId = 10286476790, Display = "Build A Fruit Farm",File = "BuildAFruitFarm.luau" },
    { GameId = 7812848099,  Display = "Build A Beehive",   File = "BuildABeehive.luau" },
    { GameId = 10209534490, Display = "Chicken Farm",      File = "ChickenFarm.luau" },
    { GameId = 10338952197, Display = "Grow A Chicken Fighter", File = "GrowAChickenFighter.luau" },
    { GameId = 10410945205, Display = "Cut Grass Adventure",File = "CutGrassAdventure.luau" },
    { GameId = 7395930870,  Display = "Sell Lemon",        File = "SellLemon.luau" },
    { GameId = 10261267004, Display = "Storage Hunters",   File = "StorageHunters.luau" },
    { GameId = 9656201728,  Display = "Dungeon Lootr",     File = "DungeonLootr_Dungeon.luau", Places = {
        [106484206883664] = "DungeonLootr_Lobby.luau",
    } },
    { GameId = 2383988292,  Display = "Beeface!",          File = "Beeface.luau" },
    { GameId = 10775182046, Display = "Throw a Seed",      File = "ThrowASeed.luau" },
    { GameId = 10195997258, Display = "Pull a Lucky Fish", File = "PullALuckyFish.luau" },
    { GameId = 10766972131, Display = "Throw Food For Animals", File = "ThrowFoodForAnimals.luau" },
    { GameId = 9796898051, Display = "Drill to Earth's Core", Places = {
        [74507545904779] = "DrillToEarthsCore.luau",
    } },
    { GameId = 9290633310, Display = "Strike Back", File = "StrikeBack.luau" },
}

local function getScriptFile(entry)
    if not entry then
        return nil
    end
    if entry.Places and entry.Places[game.PlaceId] then
        return entry.Places[game.PlaceId]
    end
    return entry.File
end

local function waitForKnit(timeout)
    timeout = timeout or 15
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local packages = ReplicatedStorage:FindFirstChild("Packages")
    local knitModule = (packages and packages:FindFirstChild("Knit")) or ReplicatedStorage:FindFirstChild("Knit")
    if not (knitModule and knitModule:IsA("ModuleScript")) then
        return true
    end

    local ok, Knit = pcall(require, knitModule)
    if not (ok and type(Knit) == "table") then
        return true
    end

    local startTime = os.clock()
    while (os.clock() - startTime) < timeout do
        local clientStarted = pcall(function()
            return Knit.GetControllers()
        end)

        local knitClient = ReplicatedStorage:FindFirstChild("KnitClient", true)
        local services = knitClient and knitClient.Parent:FindFirstChild("Services")
        local serverReplicated = (services == nil) or (#services:GetChildren() > 0)

        if clientStarted and serverReplicated then
            task.wait(0.2)
            return true
        end

        task.wait(0.25)
    end

    warn("[Loader] Knit wait timed out after " .. tostring(timeout) .. "s. Continuing anyway...")
    return false
end

local function runScript(filename)
    waitForKnit()
    local lastError = nil
    for _, baseUrl in ipairs(SOURCE_URLS) do
        local ok, result = pcall(function()
            return game:HttpGet(baseUrl .. "/" .. filename)
        end)
        if ok and result and #result > 0 then
            local func, syntaxErr = loadstring(result)
            if not func then
                warn("[Loader] Syntax error in " .. filename .. ": " .. tostring(syntaxErr))
                getgenv().LD_LOADER_LOADED = false
                return
            end
            local runOk, runErr = pcall(func)
            if not runOk then
                warn("[Loader] Runtime error while executing " .. filename .. ": " .. tostring(runErr))
                getgenv().LD_LOADER_LOADED = false
            else
                print("[Loader] Loaded " .. filename .. " from " .. baseUrl)
            end
            return
        else
            lastError = tostring(result)
            warn("[Loader] Failed to fetch from " .. baseUrl .. ": " .. lastError)
        end
    end
    getgenv().LD_LOADER_LOADED = false
    warn("[Loader] All sources failed for " .. filename .. ". Last error: " .. tostring(lastError))
end

local target = nil
local currentGameId = game.GameId
for _, g in ipairs(GAME_LIST) do
    if g.GameId == currentGameId then
        target = g
        break
    end
end
if target then
    local file = getScriptFile(target)
    if file then
        runScript(file)
        return
    end
end

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local DISCORD_URL = "https://discord.gg/N3uxkAHYtM"

local gui = Instance.new("ScreenGui")
gui.Name = "LamduckSelector"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Player:WaitForChild("PlayerGui")

local container = Instance.new("Frame")
container.Size = UDim2.fromOffset(380, 290)
container.Position = UDim2.fromScale(0.5, 0.5)
container.AnchorPoint = Vector2.new(0.5, 0.5)
container.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
container.BorderSizePixel = 0
container.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = container

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 55, 75)
stroke.Thickness = 1
stroke.Parent = container

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 0, 46)
titleLabel.Position = UDim2.fromOffset(16, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Lamduck"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = container

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(1, -40, 0, 7)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(120, 120, 140)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = container

closeBtn.MouseEnter:Connect(function()
    closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
end)
closeBtn.MouseLeave:Connect(function()
    closeBtn.TextColor3 = Color3.fromRGB(120, 120, 140)
end)
closeBtn.MouseButton1Click:Connect(function()
    getgenv().LD_LOADER_LOADED = false
    gui:Destroy()
end)

local descLabel = Instance.new("TextLabel")
descLabel.Size = UDim2.new(1, -40, 0, 44)
descLabel.Position = UDim2.fromOffset(20, 48)
descLabel.BackgroundTransparency = 1
descLabel.Text = "This game is not supported yet.\nChoose a script to run manually:"
descLabel.TextColor3 = Color3.fromRGB(170, 170, 185)
descLabel.TextSize = 14
descLabel.Font = Enum.Font.Gotham
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextWrapped = true
descLabel.Parent = container

local ROW_HEIGHT = 34
local ROW_GAP = 4
local ROW_STEP = ROW_HEIGHT + ROW_GAP

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 0, 132)
scrollFrame.Position = UDim2.fromOffset(10, 96)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 3
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 100)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, #GAME_LIST * ROW_STEP)
scrollFrame.Parent = container

for i, entry in ipairs(GAME_LIST) do
    local y = (i - 1) * ROW_STEP

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -52, 0, ROW_HEIGHT)
    nameLabel.Position = UDim2.fromOffset(2, y)
    nameLabel.BackgroundColor3 = Color3.fromRGB(38, 38, 52)
    nameLabel.BorderSizePixel = 0
    nameLabel.Text = "  " .. entry.Display
    nameLabel.TextColor3 = Color3.fromRGB(210, 210, 225)
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.Gotham
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = scrollFrame

    local nameCorner = Instance.new("UICorner")
    nameCorner.CornerRadius = UDim.new(0, 6)
    nameCorner.Parent = nameLabel

    local runBtn = Instance.new("TextButton")
    runBtn.Size = UDim2.fromOffset(44, ROW_HEIGHT)
    runBtn.Position = UDim2.new(1, -48, 0, y)
    runBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    runBtn.BorderSizePixel = 0
    runBtn.Text = "Run"
    runBtn.TextColor3 = Color3.fromRGB(220, 220, 235)
    runBtn.TextSize = 13
    runBtn.Font = Enum.Font.GothamBold
    runBtn.AutoButtonColor = false
    runBtn.Parent = scrollFrame

    local runCorner = Instance.new("UICorner")
    runCorner.CornerRadius = UDim.new(0, 6)
    runCorner.Parent = runBtn

    runBtn.MouseEnter:Connect(function()
        runBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    runBtn.MouseLeave:Connect(function()
        runBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    end)
    runBtn.MouseButton1Click:Connect(function()
        getgenv().LD_LOADER_LOADED = false
        gui:Destroy()
        runScript(getScriptFile(entry))
    end)
end

local discordBtn = Instance.new("TextButton")
discordBtn.Size = UDim2.new(1, -40, 0, 38)
discordBtn.Position = UDim2.new(0, 20, 1, -48)
discordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
discordBtn.BorderSizePixel = 0
discordBtn.Text = "Join Discord"
discordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
discordBtn.TextSize = 16
discordBtn.Font = Enum.Font.GothamBold
discordBtn.Parent = container

local dcCorner = Instance.new("UICorner")
dcCorner.CornerRadius = UDim.new(0, 8)
dcCorner.Parent = discordBtn

discordBtn.MouseEnter:Connect(function()
    discordBtn.BackgroundColor3 = Color3.fromRGB(110, 120, 255)
end)
discordBtn.MouseLeave:Connect(function()
    discordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
end)
discordBtn.MouseButton1Click:Connect(function()
    local copied = false
    if setclipboard then
        pcall(function() setclipboard(DISCORD_URL) end)
        copied = true
    end
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(1, -40, 0, 32)
    notif.Position = UDim2.new(0, 20, 1, -92)
    notif.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    notif.BorderSizePixel = 0
    notif.Parent = container

    local notifCorner = Instance.new("UICorner")
    notifCorner.CornerRadius = UDim.new(0, 6)
    notifCorner.Parent = notif

    local notifStroke = Instance.new("UIStroke")
    notifStroke.Color = Color3.fromRGB(55, 55, 75)
    notifStroke.Thickness = 1
    notifStroke.Parent = notif

    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, 0, 1, 0)
    notifText.BackgroundTransparency = 1
    notifText.Text = copied and "Discord link copied to clipboard!" or "Clipboard not available"
    notifText.TextColor3 = Color3.fromRGB(180, 180, 195)
    notifText.TextSize = 13
    notifText.Font = Enum.Font.Gotham
    notifText.Parent = notif

    task.delay(2, function()
        if notif and notif.Parent then notif:Destroy() end
    end)
end)