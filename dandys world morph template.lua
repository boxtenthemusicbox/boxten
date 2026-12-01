-------------------------------------------------------------------------------------------------------------------------------

-- hello from unable
local args = ... or {}
local cloneref = cloneref or function(...) return ... end

-------------------------------------------------------------------------------------------------------------------------------

local rs = cloneref(game:GetService("RunService"))
local ws = cloneref(game:GetService("Workspace"))
local plrs = cloneref(game:GetService("Players"))
local rst = cloneref(game:GetService("ReplicatedStorage"))

local plr = plrs.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local getgenv = getgenv() or _G
local placeid = game.PlaceId
local repository = "https://raw.githubusercontent.com/did-i-leave-the-oven-on/Dandys-World-serialized/refs/heads/main/"

-------------------------------------------------------------------------------------------------------------------------------

local morphtype = (args.morphType or "toons"):lower()
local toonortwisted = (args.toonOrTwisted or "dioda"):lower()
local skin = (args.targetSkin or "default"):lower()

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
	local skindata = rst.SharedData.SkinData[mappedtoonortwisted]
	local targetmodule = nil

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
		warn("animations cannot be found")
	end
end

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

	local nametag = root:FindFirstChild("NameTag")
	if nametag then
		local newtag = nametag:Clone()
		newtag.Adornee = fakeroot
		newtag.Parent = fakeroot
		newtag.ExtentsOffsetWorldSpace = Vector3.new(0, 1, 0)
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
	
	local function bottomoffset(model, rootpart)
		local cf, size = model:GetBoundingBox()
		local bottomY = cf.Position.Y - size.Y / 2
		return rootpart.Position.Y - bottomY
	end

	local realoffset = bottomoffset(char, root)
	local fakeoffset = bottomoffset(fakechar, fakeroot)
	local yshift = realoffset - fakeoffset

	rs:BindToRenderStep("csmorph", Enum.RenderPriority.Last.Value, function()
		if not fakechar or not fakechar.Parent or not root or hum.Health <= 0 then
			cleanup()
			return
		end

		fakeroot.CFrame = root.CFrame * CFrame.new(0, -yshift, 0)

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
