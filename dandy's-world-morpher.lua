-------------------------------------------------------------------------------------------------------------------------------

-- hello from unable
local args = ... or {}
local cloneref = cloneref or function(...) return ... end

-------------------------------------------------------------------------------------------------------------------------------

local rs = cloneref(game:GetService("RunService"))
local ws = cloneref(game:GetService("Workspace"))
local plrs = cloneref(game:GetService("Players"))
local rst = cloneref(game:GetService("ReplicatedStorage"))
local uis = cloneref(game:GetService("UserInputService"))

local plr = plrs.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local hiddenui = (gethui and gethui()) or cloneref(game:GetService("CoreGui"))
local getgenv = (getgenv and getgenv()) or _G
local placeid = game.PlaceId
local repository = "https://raw.githubusercontent.com/did-i-leave-the-oven-on/Dandys-World-serialized/refs/heads/main/"

-------------------------------------------------------------------------------------------------------------------------------

local morphtype = (args.morphType or "toons"):lower()
local toonortwisted = (args.toonOrTwisted or "dioda"):lower()
local skin = (args.targetSkin or "default"):lower()

local charyoff = args.characterYOffset or 1
local nametagyoff = args.nameTagYOffset or 3

-------------------------------------------------------------------------------------------------------------------------------

if morphtype ~= "toons" and morphtype ~= "twisteds" then
	warn("incorrect morph type")
	return
end

if placeid == 16552821455 then
	if not ws.InGamePlayers:FindFirstChild(plr.Name) then print("wait a bit") end
	repeat task.wait() until ws.InGamePlayers:FindFirstChild(plr.Name)
	task.wait(1)
elseif placeid == 5569032992 then
	if not ws.Players:FindFirstChild(plr.Name) then print("wait a bit") end
	repeat task.wait() until ws.Players:FindFirstChild(plr.Name)
else
	warn("this game is unrecognized. the animations will not work at all")
end

local mapping = loadstring(game:HttpGet(repository .. "mapping.lua"))()

-------------------------------------------------------------------------------------------------------------------------------

local mappedtoonortwisted = mapping.toonsandtwisteds[toonortwisted]
if not mappedtoonortwisted then
	warn("unknown " .. morphtype == "toons" and "toon" or "twisted" .. " \"" .. tostring(toonortwisted) .. "\"")
end

local skinmap = mapping.toonskins[toonortwisted]
if not skinmap then
	warn("no skin map found for \"" .. tostring(toonortwisted) .. "\"")
end

local mappedtoonskin = skinmap[skin]
if not mappedtoonskin and morphtype ~= "twisteds" then
	warn("unknown skin \"" .. tostring(skin) .. "\" for \"" .. tostring(toonortwisted) .. "\"")
end

-------------------------------------------------------------------------------------------------------------------------------

local csmorphlink = repository	.. morphtype .. "/" .. toonortwisted .. (morphtype ~= "twisteds" and "/" .. skin or "") .. ".lua"
local csmorph = loadstring(game:HttpGet(csmorphlink))()
csmorph.Parent = ws

-------------------------------------------------------------------------------------------------------------------------------

if getgenv.csmorphed then return end
getgenv.csmorphed = true

-------------------------------------------------------------------------------------------------------------------------------

local idling, walking, running, extracting, quirking
local normal, hurt, blinking

if morphtype == "twisteds" then
	local animfolder = csmorph:FindFirstChild("Animations")
	if animfolder then
		idling = animfolder:FindFirstChild("Idle") and animfolder.Idle.AnimationId
		walking	= animfolder:FindFirstChild("Walk")	and animfolder.Walk.AnimationId
		running	= animfolder:FindFirstChild("Run") and animfolder.Run.AnimationId
		extracting = animfolder:FindFirstChild("Attack") and animfolder.Attack.AnimationId
		quirking = animfolder:FindFirstChild("LostInterest") and animfolder.LostInterest.AnimationId
	else
		warn("animations folder not found for twisted \"" .. tostring(toonortwisted) .. "\"")
	end
else
	local skindata = rst.SharedData.SkinData:FindFirstChild(mappedtoonortwisted)
	local targetmodule = nil

	if skindata then
		if mappedtoonskin then
			local potentialmodule = require(skindata[mappedtoonskin])
			if potentialmodule.OverwriteAnimations then
				targetmodule = potentialmodule
			end
		end

		if not targetmodule then
			if mappedtoonskin then
				warn("primary skin animations missing. looking for fallback")
			else
				warn("no mapped skin found. scanning all modules for animations")
			end

			for _, skinmodule in pairs(skindata:GetChildren()) do
				local success, result = pcall(require, skinmodule)
				if success and result.OverwriteAnimations then
					targetmodule = result
					break
				end
			end
		end
	end

	if targetmodule then
		idling = targetmodule.OverwriteAnimations["Idle"]
		walking = targetmodule.OverwriteAnimations["Walk"]
		running = targetmodule.OverwriteAnimations["Run"]
		extracting = targetmodule.OverwriteAnimations["Decode"]
		quirking = targetmodule.OverwriteAnimations["Quirk"]

		normal = targetmodule.FaceTextures["Normal"]
		hurt = targetmodule.FaceTextures["Hurt"]
		blinking = targetmodule.FaceTextures["Blink"]
	else
		warn("skin module animations not found for \"" .. tostring(toonortwisted) .. "\", falling back to built-in animations")

		local animfolder = csmorph:FindFirstChild("Animations")
		if animfolder then
			local function idof(name)
				local anim = animfolder:FindFirstChild(name)
				return anim and anim:IsA("Animation") and anim.AnimationId or nil
			end

			idling = idof("Idle")
			walking = idof("Walk")
			running = idof("Run")
			extracting = idof("Decode")
			quirking = idof("Quirk")
		else
			warn("no built-in animations found on the toon model either. animations will not play")
		end

		local config = csmorph:FindFirstChild("Config")
		if config then
			normal = config:FindFirstChild("NormalTexture") and config.NormalTexture.Texture or nil
			hurt = config:FindFirstChild("HurtTexture") and config.HurtTexture.Texture or nil
			blinking = config:FindFirstChild("BlinkTexture") and config.BlinkTexture.Texture or nil
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------------

local sgui = Instance.new("ScreenGui")
sgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sgui.Parent = hiddenui

local container = Instance.new("Frame")
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.AnchorPoint = Vector2.new(0.5, 1)
container.Size = UDim2.fromOffset(300, 60)
container.Position = UDim2.new(0.5, 0, 1, -100)
container.BorderColor3 = Color3.fromRGB(0, 0, 0)
container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
container.Parent = sgui

local frame = Instance.new("Frame")
frame.BorderSizePixel = 0
frame.BackgroundTransparency = 1
frame.AnchorPoint = Vector2.new(0.5, 0)
frame.Size = UDim2.new(1, 0, 0, 30)
frame.Position = UDim2.fromScale(0.5, 0)
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
frame.Parent = container

local textLabel = Instance.new("TextLabel")
textLabel.Text = "character y offset"
textLabel.BackgroundTransparency = 1
textLabel.BorderSizePixel = 0
textLabel.TextSize = 14
textLabel.Size = UDim2.new(0, 100, 1, 0)
textLabel.FontFace = Font.fromName("Arial", Enum.FontWeight.Bold)
textLabel.TextXAlignment = Enum.TextXAlignment.Right
textLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
textLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
textLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
textLabel.Parent = frame

local bar = Instance.new("Frame")
bar.BorderSizePixel = 0
bar.AnchorPoint = Vector2.new(1, 0.5)
bar.Size = UDim2.new(1, -110, 0, 2)
bar.Position = UDim2.fromScale(1, 0.5)
bar.BorderColor3 = Color3.fromRGB(0, 0, 0)
bar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
bar.Parent = frame

local dragger = Instance.new("Frame")
dragger.BorderSizePixel = 0
dragger.AnchorPoint = Vector2.new(0, 0.5)
dragger.Size = UDim2.fromOffset(2, 20)
dragger.Position = UDim2.new(0, 110, 0.5, 0)
dragger.BorderColor3 = Color3.fromRGB(0, 0, 0)
dragger.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
dragger.Parent = frame

local hitbox = Instance.new("ImageButton")
hitbox.BackgroundTransparency = 1
hitbox.BorderSizePixel = 0
hitbox.AnchorPoint = Vector2.new(0.5, 0)
hitbox.Size = UDim2.fromOffset(20, 20)
hitbox.Position = UDim2.fromScale(0.5, 0)
hitbox.BorderColor3 = Color3.fromRGB(0, 0, 0)
hitbox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hitbox.Parent = dragger

local frame_2 = Instance.new("Frame")
frame_2.BorderSizePixel = 0
frame_2.BackgroundTransparency = 1
frame_2.AnchorPoint = Vector2.new(0.5, 0)
frame_2.Size = UDim2.new(1, 0, 0, 30)
frame_2.Position = UDim2.new(0.5, 0, 0, 30)
frame_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
frame_2.Parent = container

local textLabel_2 = Instance.new("TextLabel")
textLabel_2.Text = "name tag y offset"
textLabel_2.BackgroundTransparency = 1
textLabel_2.BorderSizePixel = 0
textLabel_2.TextSize = 14
textLabel_2.Size = UDim2.new(0, 100, 1, 0)
textLabel_2.FontFace = Font.fromName("Arial", Enum.FontWeight.Bold)
textLabel_2.TextXAlignment = Enum.TextXAlignment.Right
textLabel_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
textLabel_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
textLabel_2.TextColor3 = Color3.fromRGB(255, 0, 0)
textLabel_2.Parent = frame_2

local bar_2 = Instance.new("Frame")
bar_2.BorderSizePixel = 0
bar_2.AnchorPoint = Vector2.new(1, 0.5)
bar_2.Size = UDim2.new(1, -110, 0, 2)
bar_2.Position = UDim2.fromScale(1, 0.5)
bar_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
bar_2.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
bar_2.Parent = frame_2

local dragger_2 = Instance.new("Frame")
dragger_2.BorderSizePixel = 0
dragger_2.AnchorPoint = Vector2.new(0, 0.5)
dragger_2.Size = UDim2.fromOffset(2, 20)
dragger_2.Position = UDim2.new(0, 110, 0.5, 0)
dragger_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
dragger_2.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
dragger_2.Parent = frame_2

local hitbox_2 = Instance.new("ImageButton")
hitbox_2.BackgroundTransparency = 1
hitbox_2.BorderSizePixel = 0
hitbox_2.AnchorPoint = Vector2.new(0.5, 0)
hitbox_2.Size = UDim2.fromOffset(20, 20)
hitbox_2.Position = UDim2.fromScale(0.5, 0)
hitbox_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
hitbox_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hitbox_2.Parent = dragger_2

local textButton = Instance.new("TextButton")
textButton.Text = "[ finish ]"
textButton.TextSize = 14
textButton.BorderSizePixel = 0
textButton.BackgroundTransparency = 1
textButton.AnchorPoint = Vector2.new(0.5, 0)
textButton.Position = UDim2.fromScale(0.5, 1)
textButton.Size = UDim2.fromOffset(60, 30)
textButton.FontFace = Font.fromName("Arial", Enum.FontWeight.Bold)
textButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
textButton.TextColor3 = Color3.fromRGB(0, 0, 255)
textButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
textButton.Parent = container

local minimum, maximum = -10, 10
local step = 0.2

local function slider(bar, dragger, hitbox, row, initial, func)
	local dragging = false

	local function set(alpha)
		alpha = math.clamp(alpha, 0, 1)

		local start = bar.AbsolutePosition.X - row.AbsolutePosition.X
		local width = bar.AbsoluteSize.X
		dragger.Position = UDim2.new(0, start + alpha * width - dragger.AbsoluteSize.X / 2, 0.5, 0)

		local value = minimum + alpha * (maximum - minimum)
		if step > 0 then
			value = math.round(value / step) * step
		end
		func(value)
	end

	local function update(x)
		local alpha = (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
		set(alpha)
	end

	local function begin(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input.Position.X)
		end
	end

	hitbox.InputBegan:Connect(begin)
	bar.InputBegan:Connect(begin)

	uis.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			update(input.Position.X)
		end
	end)

	uis.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	task.defer(function()
		set((initial - minimum) / (maximum - minimum))
	end)
end

slider(bar, dragger, hitbox, frame, charyoff, function(v)
	charyoff = v
end)

slider(bar_2, dragger_2, hitbox_2, frame_2, nametagyoff, function(v)
	nametagyoff = v
end)

local finished = false

textButton.Activated:Connect(function()
	finished = true
	sgui:Destroy()
end)

-------------------------------------------------------------------------------------------------------------------------------

task.spawn(function()
	local function cleanup()
		rs:UnbindFromRenderStep("csmorph")

		local fakechar = ws:FindFirstChild("csmorphchar")
		if fakechar then fakechar:Destroy() end

		if root:FindFirstChild("NameTag") then
			root.NameTag.Enabled = true
		end

		getgenv.csmorphed = false
	end

	hum.Died:Connect(cleanup)

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("Decal") then part.Transparency = 1 end
	end

	local fakechar = csmorph
	local fakehead = fakechar:FindFirstChild("Head")

	fakechar.Name = "csmorphchar"
	if fakechar:FindFirstChild("Animate") then fakechar.Animate:Destroy() end

	local fakeroot = fakechar:FindFirstChild("HumanoidRootPart")
	if not fakeroot then return end

	fakechar.Parent = ws

	for _, part in ipairs(fakechar:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = false
			part.Massless = true
		end
	end

	fakeroot.Anchored = true

	local nametag, newtag = root:FindFirstChild("NameTag"), nil
	if nametag then
		newtag = nametag:Clone()
		newtag.Adornee = fakeroot
		newtag.Parent = fakeroot
		newtag.ExtentsOffsetWorldSpace = Vector3.new(0, nametagyoff, 0)
		nametag.Enabled = false 
	end

	local facedecal = fakehead and fakehead:FindFirstChildOfClass("Decal")
	local healthstatic = hum.MaxHealth
	local owwwiieeee = false

	if morphtype ~= "twisteds" then
		hum.HealthChanged:Connect(function(health)
			if health < healthstatic and health > 0 and not owwwiieeee then owwwiieeee = true

				if facedecal then facedecal.Texture = hurt end

				task.delay(3, function()
					owwwiieeee = false
					if facedecal then facedecal.Texture = normal end
				end)

			end
			healthstatic = health
		end)

		task.spawn(function()
			while task.wait(2) do
				if not getgenv.csmorphed then break end

				if not owwwiieeee and math.random(1, 3) == 1 then
					if facedecal then
						facedecal.Texture = blinking
						task.wait(0.2)

						if not owwwiieeee then facedecal.Texture = normal end
					end
				end
			end
		end)
	end

	local controller = fakechar:FindFirstChildOfClass("Humanoid")
	local animator = controller:FindFirstChildOfClass("Animator") or Instance.new("Animator", controller)

	local function load(id, looped)
		if not id then return nil end

		local anim = Instance.new("Animation")
		anim.AnimationId = id

		local track = animator:LoadAnimation(anim)
		track.Looped = looped
		track.Priority = Enum.AnimationPriority.Action4

		return track
	end

	local anims = { 
		idle = load(idling, true), 
		walk = load(walking, true), 
		run = load(running, true),
		extract = load(extracting, true),
		quirk = load(quirking, false)
	}

	local curtrack = nil
	local laststate = ""

	local function play(state)
		if laststate == state then return end

		local nexttrack = anims[state]
		if not nexttrack then return end

		if curtrack and curtrack ~= nexttrack then curtrack:Stop(0.3) end
		if not nexttrack.IsPlaying then nexttrack:Play(0.3) end

		curtrack = nexttrack
		laststate = state
	end

	rs:BindToRenderStep("csmorph", Enum.RenderPriority.Last.Value, function()
		if not fakechar or not fakechar.Parent or not root or hum.Health <= 0 then
			cleanup()
			return
		end

		fakeroot.CFrame = root.CFrame * CFrame.new(0, charyoff, 0)
		newtag.ExtentsOffsetWorldSpace = Vector3.new(0, nametagyoff, 0)

		local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
		local playerstats = char:FindFirstChild("Stats")
		local sprinting = playerstats and playerstats:FindFirstChild("Sprinting") and playerstats.Sprinting.Value == true
		local whyisitcalledthat = char:FindFirstChild("Decoding")
		local isextracting = (placeid == 16552821455) and (whyisitcalledthat and whyisitcalledthat.Value ~= nil)

		if speed > 0.5 then
			if sprinting then play("run") else play("walk") end
		elseif isextracting then
			play("extract")
		else
			local isquirking = (anims.quirk and anims.quirk.IsPlaying)
			if laststate ~= "quirk" or not isquirking then
				play("idle")
			end
		end
	end)
end)

-------------------------------------------------------------------------------------------------------------------------------
