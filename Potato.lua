local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local isMinimized = false
local filterText = ""

local function safeCount(inst)
	local ok, res = pcall(function() return #inst:GetDescendants() end)
	return ok and res or 0
end

local function matchesFilter(str)
	if filterText == "" then return true end
	return tostring(str):lower():find(filterText:lower(), 1, true) ~= nil
end

local function buildReport()
	local lines = {
		"=== UNIVERSAL MAP SCANNER ===",
		"PlaceId: " .. tostring(game.PlaceId) .. " | Filter: " .. (filterText ~= "" and filterText or "ALL")
	}

	table.insert(lines, "--- Workspace Top (Max 25) ---")
	local wChildren = Workspace:GetChildren()
	for i = 1, math.min(#wChildren, 25) do
		local c = wChildren[i]
		if matchesFilter(c.Name) or filterText == "" then
			local extra = ""
			if c:IsA("Folder") or c:IsA("Model") then
				extra = " (" .. tostring(#c:GetChildren()) .. ")"
			end
			table.insert(lines, string.format("[%s] %s%s", c.ClassName, c.Name, extra))
		end
	end

	table.insert(lines, "--- Remotes / Systems (Max 20) ---")
	local rCount = 0
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if rCount >= 20 then break end
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") then
			if matchesFilter(obj.Name) or matchesFilter(obj:GetFullName()) then
				table.insert(lines, string.format("[%s] %s", obj.ClassName, obj:GetFullName()))
				rCount += 1
			end
		end
	end

	table.insert(lines, "--- Candidate Models / Units (Max 25, Parts <= 2500) ---")
	local mCount = 0
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if mCount >= 25 then break end
		if obj:IsA("Model") and obj ~= lp.Character and not Players:GetPlayerFromCharacter(obj) then
			local pNum = safeCount(obj)
			if pNum >= 10 and pNum <= 2500 then
				local n = obj.Name:lower()
				local p = obj.Parent and obj.Parent.Name:lower() or ""
				local isCandidate = n:find("unit") or n:find("tower") or n:find("cam") or n:find("speak")
					or n:find("tv") or n:find("titan") or n:find("boss") or n:find("enemy")
					or n:find("npc") or n:find("mech") or p:find("unit") or p:find("tower")
					or p:find("map") or p:find("npc") or p:find("enemy")
				if (filterText ~= "" and matchesFilter(obj.Name)) or (filterText == "" and isCandidate) then
					table.insert(lines, string.format("%s | Parts:%d | %s", obj.Name, pNum, obj:GetFullName()))
					mCount += 1
				end
			end
		end
	end

	return table.concat(lines, "\n")
end

local function makeDraggable(frame, handle)
	local dragging = false
	local dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function attachRainbowStroke(target, thickness)
	local stroke = Instance.new("UIStroke", target)
	stroke.Thickness = thickness or 2.4
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local grad = Instance.new("UIGradient", stroke)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 95)),
		ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 145, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 235, 0)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 145)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 175, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 65, 255))
	})
	return grad
end

local old = CoreGui:FindFirstChild("UniversalRainbowScannerUI")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui", CoreGui)
sg.Name, sg.ResetOnSpawn = "UniversalRainbowScannerUI", false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 232, 0, 158)
main.Position = UDim2.new(0.5, -116, 0.03, 0)
main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
main.BorderSizePixel = 0
main.Active = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainGrad = attachRainbowStroke(main, 2.5)

local topBar = Instance.new("Frame", main)
topBar.Size = UDim2.new(1, 0, 0, 32)
topBar.BackgroundColor3 = Color3.fromRGB(26, 29, 40)
topBar.BorderSizePixel = 0
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(1, -68, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 12
title.Font = Enum.Font.GothamBold
title.Text = "MAP SCANNER PRO"

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 22)
minBtn.Position = UDim2.new(1, -58, 0.5, -11)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 14
minBtn.Font = Enum.Font.GothamBold
minBtn.Text = "-"
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 22)
closeBtn.Position = UDim2.new(1, -28, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(155, 38, 52)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, -16, 1, -40)
body.Position = UDim2.new(0, 8, 0, 36)
body.BackgroundTransparency = 1

local filterBox = Instance.new("TextBox", body)
filterBox.Size = UDim2.new(1, 0, 0, 30)
filterBox.Position = UDim2.new(0, 0, 0, 0)
filterBox.BackgroundColor3 = Color3.fromRGB(13, 15, 22)
filterBox.TextColor3 = Color3.new(1, 1, 1)
filterBox.PlaceholderText = "กรองคำค้นหา (เช่น cam, unit, remote)..."
filterBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 165)
filterBox.TextSize = 11
filterBox.Font = Enum.Font.Gotham
filterBox.ClearTextOnFocus = false
filterBox.Text = ""
Instance.new("UICorner", filterBox).CornerRadius = UDim.new(0, 8)

local copyBtn = Instance.new("TextButton", body)
copyBtn.Size = UDim2.new(1, 0, 0, 34)
copyBtn.Position = UDim2.new(0, 0, 0, 36)
copyBtn.BackgroundColor3 = Color3.fromRGB(22, 132, 86)
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.TextSize = 12
copyBtn.Font = Enum.Font.GothamBold
copyBtn.Text = "SCAN & COPY"
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 8)
local copyGrad = attachRainbowStroke(copyBtn, 1.8)

local statusLbl = Instance.new("TextLabel", body)
statusLbl.Size = UDim2.new(1, 0, 0, 30)
statusLbl.Position = UDim2.new(0, 0, 0, 76)
statusLbl.BackgroundColor3 = Color3.fromRGB(13, 15, 22)
statusLbl.TextColor3 = Color3.fromRGB(205, 220, 255)
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Gotham
statusLbl.Text = "พิมพ์คำกรองหรือกดสแกนได้เลย"
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 8)

makeDraggable(main, topBar)

local ang = 0
local conn = RunService.RenderStepped:Connect(function(dt)
	if not sg.Parent then conn:Disconnect() return end
	ang = (ang + dt * 160) % 360
	mainGrad.Rotation = ang
	copyGrad.Rotation = (ang + 90) % 360
end)

minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	body.Visible = not isMinimized
	minBtn.Text = isMinimized and "+" or "-"
	main.Size = isMinimized and UDim2.new(0, 232, 0, 32) or UDim2.new(0, 232, 0, 158)
end)

closeBtn.MouseButton1Click:Connect(function()
	sg:Destroy()
end)

copyBtn.MouseButton1Click:Connect(function()
	filterText = filterBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	local rep = buildReport()
	if setclipboard then
		setclipboard(rep)
		statusLbl.Text = "ก๊อปรายงาน (" .. (filterText ~= "" and filterText or "ALL") .. ") แล้ว!"
	else
		statusLbl.Text = "พิมพ์รายงานลง Console แล้ว"
	end
	print(rep)
end)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local isMinimized = false
local filterText = ""

local function safeCount(inst)
	local ok, res = pcall(function() return #inst:GetDescendants() end)
	return ok and res or 0
end

local function matchesFilter(str)
	if filterText == "" then return true end
	return tostring(str):lower():find(filterText:lower(), 1, true) ~= nil
end

local function buildReport()
	local lines = {
		"=== UNIVERSAL MAP SCANNER ===",
		"PlaceId: " .. tostring(game.PlaceId) .. " | Filter: " .. (filterText ~= "" and filterText or "ALL")
	}

	table.insert(lines, "--- Workspace Top (Max 25) ---")
	local wChildren = Workspace:GetChildren()
	for i = 1, math.min(#wChildren, 25) do
		local c = wChildren[i]
		if matchesFilter(c.Name) or filterText == "" then
			local extra = ""
			if c:IsA("Folder") or c:IsA("Model") then
				extra = " (" .. tostring(#c:GetChildren()) .. ")"
			end
			table.insert(lines, string.format("[%s] %s%s", c.ClassName, c.Name, extra))
		end
	end

	table.insert(lines, "--- Remotes / Systems (Max 20) ---")
	local rCount = 0
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if rCount >= 20 then break end
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") then
			if matchesFilter(obj.Name) or matchesFilter(obj:GetFullName()) then
				table.insert(lines, string.format("[%s] %s", obj.ClassName, obj:GetFullName()))
				rCount += 1
			end
		end
	end

	table.insert(lines, "--- Candidate Models / Units (Max 25, Parts <= 2500) ---")
	local mCount = 0
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if mCount >= 25 then break end
		if obj:IsA("Model") and obj ~= lp.Character and not Players:GetPlayerFromCharacter(obj) then
			local pNum = safeCount(obj)
			if pNum >= 10 and pNum <= 2500 then
				local n = obj.Name:lower()
				local p = obj.Parent and obj.Parent.Name:lower() or ""
				local isCandidate = n:find("unit") or n:find("tower") or n:find("cam") or n:find("speak")
					or n:find("tv") or n:find("titan") or n:find("boss") or n:find("enemy")
					or n:find("npc") or n:find("mech") or p:find("unit") or p:find("tower")
					or p:find("map") or p:find("npc") or p:find("enemy")
				if (filterText ~= "" and matchesFilter(obj.Name)) or (filterText == "" and isCandidate) then
					table.insert(lines, string.format("%s | Parts:%d | %s", obj.Name, pNum, obj:GetFullName()))
					mCount += 1
				end
			end
		end
	end

	return table.concat(lines, "\n")
end

local function makeDraggable(frame, handle)
	local dragging = false
	local dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function attachRainbowStroke(target, thickness)
	local stroke = Instance.new("UIStroke", target)
	stroke.Thickness = thickness or 2.4
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local grad = Instance.new("UIGradient", stroke)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 95)),
		ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 145, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 235, 0)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 145)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 175, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 65, 255))
	})
	return grad
end

local old = CoreGui:FindFirstChild("UniversalRainbowScannerUI")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui", CoreGui)
sg.Name, sg.ResetOnSpawn = "UniversalRainbowScannerUI", false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 232, 0, 158)
main.Position = UDim2.new(0.5, -116, 0.03, 0)
main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
main.BorderSizePixel = 0
main.Active = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainGrad = attachRainbowStroke(main, 2.5)

local topBar = Instance.new("Frame", main)
topBar.Size = UDim2.new(1, 0, 0, 32)
topBar.BackgroundColor3 = Color3.fromRGB(26, 29, 40)
topBar.BorderSizePixel = 0
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(1, -68, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 12
title.Font = Enum.Font.GothamBold
title.Text = "MAP SCANNER PRO"

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 22)
minBtn.Position = UDim2.new(1, -58, 0.5, -11)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 14
minBtn.Font = Enum.Font.GothamBold
minBtn.Text = "-"
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 22)
closeBtn.Position = UDim2.new(1, -28, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(155, 38, 52)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, -16, 1, -40)
body.Position = UDim2.new(0, 8, 0, 36)
body.BackgroundTransparency = 1

local filterBox = Instance.new("TextBox", body)
filterBox.Size = UDim2.new(1, 0, 0, 30)
filterBox.Position = UDim2.new(0, 0, 0, 0)
filterBox.BackgroundColor3 = Color3.fromRGB(13, 15, 22)
filterBox.TextColor3 = Color3.new(1, 1, 1)
filterBox.PlaceholderText = "กรองคำค้นหา (เช่น cam, unit, remote)..."
filterBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 165)
filterBox.TextSize = 11
filterBox.Font = Enum.Font.Gotham
filterBox.ClearTextOnFocus = false
filterBox.Text = ""
Instance.new("UICorner", filterBox).CornerRadius = UDim.new(0, 8)

local copyBtn = Instance.new("TextButton", body)
copyBtn.Size = UDim2.new(1, 0, 0, 34)
copyBtn.Position = UDim2.new(0, 0, 0, 36)
copyBtn.BackgroundColor3 = Color3.fromRGB(22, 132, 86)
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.TextSize = 12
copyBtn.Font = Enum.Font.GothamBold
copyBtn.Text = "SCAN & COPY"
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 8)
local copyGrad = attachRainbowStroke(copyBtn, 1.8)

local statusLbl = Instance.new("TextLabel", body)
statusLbl.Size = UDim2.new(1, 0, 0, 30)
statusLbl.Position = UDim2.new(0, 0, 0, 76)
statusLbl.BackgroundColor3 = Color3.fromRGB(13, 15, 22)
statusLbl.TextColor3 = Color3.fromRGB(205, 220, 255)
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Gotham
statusLbl.Text = "พิมพ์คำกรองหรือกดสแกนได้เลย"
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 8)

makeDraggable(main, topBar)

local ang = 0
local conn = RunService.RenderStepped:Connect(function(dt)
	if not sg.Parent then conn:Disconnect() return end
	ang = (ang + dt * 160) % 360
	mainGrad.Rotation = ang
	copyGrad.Rotation = (ang + 90) % 360
end)

minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	body.Visible = not isMinimized
	minBtn.Text = isMinimized and "+" or "-"
	main.Size = isMinimized and UDim2.new(0, 232, 0, 32) or UDim2.new(0, 232, 0, 158)
end)

closeBtn.MouseButton1Click:Connect(function()
	sg:Destroy()
end)

copyBtn.MouseButton1Click:Connect(function()
	filterText = filterBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	local rep = buildReport()
	if setclipboard then
		setclipboard(rep)
		statusLbl.Text = "ก๊อปรายงาน (" .. (filterText ~= "" and filterText or "ALL") .. ") แล้ว!"
	else
		statusLbl.Text = "พิมพ์รายงานลง Console แล้ว"
	end
	print(rep)
end)
