-- Ice Fishing Simulator Toolkit
-- Safe client-side tracker UI. Designed as a LocalScript in your own Roblox experience.
-- It does NOT manipulate server data, grant items/currency, or bypass game protections.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("IceFishingToolkit")
if old then old:Destroy() end

local theme = {
    bg = Color3.fromRGB(17, 25, 38),
    panel = Color3.fromRGB(27, 39, 56),
    panel2 = Color3.fromRGB(36, 52, 72),
    accent = Color3.fromRGB(65, 170, 220),
    text = Color3.fromRGB(238, 245, 250),
    muted = Color3.fromRGB(160, 180, 195),
    green = Color3.fromRGB(90, 205, 140),
    red = Color3.fromRGB(220, 95, 95)
}

local gui = Instance.new("ScreenGui")
gui.Name = "IceFishingToolkit"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = object
end

local function label(parent, text, size, position, fontSize, color)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.Size = size
    obj.Position = position
    obj.Font = Enum.Font.Gotham
    obj.Text = text
    obj.TextSize = fontSize or 13
    obj.TextColor3 = color or theme.text
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.TextYAlignment = Enum.TextYAlignment.Center
    obj.Parent = parent
    return obj
end

local function button(parent, text, size, position, color)
    local obj = Instance.new("TextButton")
    obj.Size = size
    obj.Position = position
    obj.BackgroundColor3 = color or theme.panel2
    obj.BorderSizePixel = 0
    obj.Font = Enum.Font.GothamSemibold
    obj.Text = text
    obj.TextSize = 13
    obj.TextColor3 = theme.text
    obj.AutoButtonColor = true
    obj.Parent = parent
    corner(obj, 7)
    return obj
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(590, 405)
main.Position = UDim2.new(0.5, -295, 0.5, -202)
main.BackgroundColor3 = theme.bg
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 12)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 45)
top.BackgroundColor3 = theme.panel
top.BorderSizePixel = 0
top.Parent = main
corner(top, 12)

label(top, "ICE FISHING  |  TOOLKIT", UDim2.new(1, -100, 1, 0), UDim2.fromOffset(16, 0), 16, theme.text)

local close = button(top, "X", UDim2.fromOffset(32, 28), UDim2.new(1, -42, 0, 8), theme.red)
close.TextSize = 14
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag window
local dragging, dragInput, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 145, 1, -55)
sidebar.Position = UDim2.fromOffset(10, 50)
sidebar.BackgroundColor3 = theme.panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main
corner(sidebar, 9)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -170, 1, -60)
content.Position = UDim2.fromOffset(160, 50)
content.BackgroundColor3 = theme.panel
content.BorderSizePixel = 0
content.Parent = main
corner(content, 9)

local pages = {}
local function newPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, -16, 1, -16)
    page.Position = UDim2.fromOffset(8, 8)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)
    pages[name] = page
    return page
end

local function addText(parent, text, height)
    local item = Instance.new("TextLabel")
    item.Size = UDim2.new(1, -8, 0, height or 30)
    item.BackgroundColor3 = theme.panel2
    item.BorderSizePixel = 0
    item.Font = Enum.Font.Gotham
    item.Text = text
    item.TextSize = 13
    item.TextWrapped = true
    item.TextColor3 = theme.text
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    corner(item, 7)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = item
    return item
end

local dashboard = newPage("Dashboard")
addText(dashboard, "Welcome, " .. player.DisplayName .. "!", 34)
addText(dashboard, "Live values are read only when the experience exposes them in leaderstats.", 48)

local statsLabel = addText(dashboard, "Checking player stats...", 54)
local function refreshStats()
    local stats = player:FindFirstChild("leaderstats")
    if not stats then
        statsLabel.Text = "No public leaderstats found. Use the trackers in the other tabs."
        return
    end
    local lines = {}
    for _, value in ipairs(stats:GetChildren()) do
        if value:IsA("ValueBase") then
            table.insert(lines, value.Name .. ": " .. tostring(value.Value))
        end
    end
    statsLabel.Text = #lines > 0 and table.concat(lines, "   |   ") or "No readable stats found."
end
refreshStats()
task.spawn(function()
    while gui.Parent do
        refreshStats()
        task.wait(3)
    end
end)

local fishPage = newPage("Fish Log")
addText(fishPage, "FISH CATCH LOG  |  Enter catches manually", 34)
local fishName = Instance.new("TextBox")
fishName.Size = UDim2.new(1, -8, 0, 34)
fishName.BackgroundColor3 = theme.panel2
fishName.BorderSizePixel = 0
fishName.Font = Enum.Font.Gotham
fishName.PlaceholderText = "Fish name"
fishName.Text = ""
fishName.TextColor3 = theme.text
fishName.PlaceholderColor3 = theme.muted
fishName.TextSize = 13
fishName.Parent = fishPage
corner(fishName, 7)

local rarity = Instance.new("TextBox")
rarity.Size = UDim2.new(1, -8, 0, 34)
rarity.BackgroundColor3 = theme.panel2
rarity.BorderSizePixel = 0
rarity.Font = Enum.Font.Gotham
rarity.PlaceholderText = "Rarity (Common, Rare, Gold, Void...)"
rarity.Text = ""
rarity.TextColor3 = theme.text
rarity.PlaceholderColor3 = theme.muted
rarity.TextSize = 13
rarity.Parent = fishPage
corner(rarity, 7)

local fishLog = addText(fishPage, "No catches logged this session.", 80)
local catches = {}
local function updateFishLog()
    if #catches == 0 then
        fishLog.Text = "No catches logged this session."
    else
        local shown = {}
        for i = math.max(1, #catches - 7), #catches do
            table.insert(shown, catches[i])
        end
        fishLog.Text = table.concat(shown, "\n")
    end
end
local addCatch = button(fishPage, "ADD CATCH", UDim2.new(1, -8, 0, 34), UDim2.new(), theme.accent)
addCatch.MouseButton1Click:Connect(function()
    local n = fishName.Text:gsub("^%s+", ""):gsub("%s+$", "")
    local r = rarity.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if n == "" then fishLog.Text = "Enter a fish name first."; return end
    table.insert(catches, n .. (r ~= "" and ("  [" .. r .. "]") or ""))
    fishName.Text = ""
    rarity.Text = ""
    updateFishLog()
end)

local upgradePage = newPage("Upgrades")
addText(upgradePage, "UPGRADE CHECKLIST", 34)
addText(upgradePage, "Tick items as you unlock or upgrade them. This checklist is session-only.", 44)
local checklist = {
    "Better rod", "Better reel", "Better lure", "Larger cooler",
    "Auto pole", "Luck furnishing", "Fishing boost", "Cooking boost"
}
for _, itemName in ipairs(checklist) do
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 34)
    row.BackgroundColor3 = theme.panel2
    row.BorderSizePixel = 0
    row.Font = Enum.Font.Gotham
    row.Text = "[ ]  " .. itemName
    row.TextColor3 = theme.text
    row.TextSize = 13
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.Parent = upgradePage
    corner(row, 7)
    local done = false
    row.MouseButton1Click:Connect(function()
        done = not done
        row.Text = (done and "[✓]  " or "[ ]  ") .. itemName
        row.TextColor3 = done and theme.green or theme.text
    end)
end

local routePage = newPage("Routes")
addText(routePage, "ROUTE PLANNER", 34)
addText(routePage, "Saved route coordinates are notes only. Teleporting is not performed by this toolkit.", 48)
local routeBox = Instance.new("TextBox")
routeBox.Size = UDim2.new(1, -8, 0, 68)
routeBox.BackgroundColor3 = theme.panel2
routeBox.BorderSizePixel = 0
routeBox.Font = Enum.Font.Code
routeBox.PlaceholderText = "Paste route notes or coordinates here"
routeBox.Text = ""
routeBox.TextColor3 = theme.text
routeBox.PlaceholderColor3 = theme.muted
routeBox.TextSize = 12
routeBox.TextWrapped = true
routeBox.MultiLine = true
routeBox.ClearTextOnFocus = false
routeBox.Parent = routePage
corner(routeBox, 7)
addText(routePage, "Previously supplied route points:", 30)
addText(routePage, "1. 153.0, 5543.1, 330.1\n2. 205.7, 5533.1, 470.5\n3. 328.6, 5532.9, 424.2\n4. 392.2, 5479.4, 261.5", 95)

local settingsPage = newPage("Settings")
addText(settingsPage, "SETTINGS", 34)
addText(settingsPage, "This toolkit only reads public client-side information and stores trackers for this session.", 55)
local refreshButton = button(settingsPage, "REFRESH PLAYER STATS", UDim2.new(1, -8, 0, 36), UDim2.new(), theme.accent)
refreshButton.MouseButton1Click:Connect(refreshStats)
local hideButton = button(settingsPage, "HIDE / SHOW WINDOW", UDim2.new(1, -8, 0, 36), UDim2.new(), theme.panel2)
hideButton.MouseButton1Click:Connect(function()
    sidebar.Visible = not sidebar.Visible
    content.Visible = not content.Visible
end)

local tabs = {"Dashboard", "Fish Log", "Upgrades", "Routes", "Settings"}
local tabButtons = {}
local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for tabName, tabButton in pairs(tabButtons) do
        tabButton.BackgroundColor3 = tabName == name and theme.accent or theme.panel2
    end
end

for index, name in ipairs(tabs) do
    local tab = button(sidebar, name, UDim2.new(1, -12, 0, 34), UDim2.fromOffset(6, 8 + (index - 1) * 42), theme.panel2)
    tabButtons[name] = tab
    tab.MouseButton1Click:Connect(function() showPage(name) end)
end

showPage("Dashboard")
