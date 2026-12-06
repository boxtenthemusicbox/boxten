local function Missing(expectedType, obj, fallback)
	if type(obj) == expectedType then return obj end

	return fallback
end

getgenv = Missing("function", getgenv)
cloneref = Missing("function", cloneref, function(...) return ... end)

local Services = setmetatable({}, {
	__index = function(self, name)
		local success, cache = pcall(function()
			return cloneref(game:GetService(name))
		end)

		if success then
			rawset(self, name, cache)
			return cache
		end
	end
})

local players = Services.Players
local replicatedstorage = Services.ReplicatedStorage
local coregui = Services.CoreGui

local textchatservice = Services.TextChatService

local function diodafy(str)
	local out = str:gsub("[sS][sS]", function(pair)
		local first = pair:sub(1, 1)
		return (first:match("%u")) and "Z" or "z"
	end)

	out = out:gsub("[sS]", function(ch)
		return (ch:match("%u")) and "Z" or "z"
	end)

	out = out:gsub("([cC])([eEiIyY])", function(cChar, vowel)
		local zChar = (cChar:match("%u")) and "Z" or "z"
		return zChar .. vowel
	end)

	out = out:gsub("[xX]", function(xChar)
		return (xChar:match("%u")) and "ZX" or "zx"
	end)

	return out
end

local function gettargetname(targetchip)
	if targetchip and targetchip:IsA("TextButton") then
		local displayname = string.match(targetchip.Text or "", "^%[To%s+(.-)%]$")
		if displayname and displayname ~= "" then
			for _, plr in ipairs(players:GetPlayers()) do
				if plr.DisplayName:lower() == displayname:lower() then
					return plr.Name
				end
			end
		end
	end
	
	return "All"
end

local function sendchatmessage(message, recipient)
	local channel = nil

	if recipient and recipient ~= "All" then
		for _, ch in pairs(textchatservice.TextChannels:GetChildren()) do
			if ch.Name:find("RBXWhisper:") and ch:FindFirstChild(recipient) then
				channel = ch
				break
			end
		end
	end

	if not channel then
		channel = textchatservice.TextChannels:FindFirstChild("RBXGeneral") or textchatservice.TextChannels:FindFirstChild("General")
	end

	if channel then
		channel:SendAsync(message)
	else
		local ev = replicatedstorage:FindFirstChild("DefaultChatSystemChatEvents")
		if ev then
			local say = ev:FindFirstChild("SayMessageRequest")
			if say then
				say:FireServer(message, "All")
			end
		end
	end
end

local function getchatbox()
	repeat task.wait(0.01) until coregui:FindFirstChild("ExperienceChat")

	local experiencechat = coregui:WaitForChild("ExperienceChat")
	local chatinputbar = experiencechat:WaitForChild("appLayout"):WaitForChild("chatInputRow"):WaitForChild("fillArea"):WaitForChild("chatInputBar")
	local chatinputbarv2 = chatinputbar:WaitForChild("ChatInputBarV2")
	local container = chatinputbarv2:WaitForChild("Container")
	local inputgroup = container:WaitForChild("InputGroup")
	local textcontainer = inputgroup:WaitForChild("TextContainer")
	local textboxcontainer = textcontainer:WaitForChild("TextBoxContainer")
	local chatbox = textboxcontainer:WaitForChild("TextBox")
	local targetchip = textcontainer:FindFirstChild("TargetChannelChip")

	return chatbox, targetchip
end

local function diodaspeak(state)
	if not state then
		if getgenv().diodaspeakconn then
			getgenv().diodaspeakconn:Disconnect()
			getgenv().diodaspeakconn = nil
		end
		return
	end

	if getgenv().diodaspeakconn then
		return
	end

	task.spawn(function()
		local chatbox, targetchip = getchatbox()
		if chatbox and getgenv().diodaspeakenabled and not getgenv().diodaspeakconn then
			getgenv().diodaspeakconn = chatbox.FocusLost:Connect(function(enterpressed)
				if enterpressed and chatbox.Text ~= "" then
					local msg = chatbox.Text
					local recipient = gettargetname(targetchip)
					chatbox.Text = ""
					task.defer(function()
						local transformed = diodafy(msg)
						sendchatmessage(transformed, recipient)
					end)
				end
			end)
		end
	end)
end

if getgenv().diodaspeakenabled then
	getgenv().diodaspeakenabled = false
	diodaspeak(false)
	return
end

if getgenv().diodaspeakenabled then
	getgenv().diodaspeakenabled = false
	diodaspeak(false)
else
	getgenv().diodaspeakenabled = true
	diodaspeak(true)
end
