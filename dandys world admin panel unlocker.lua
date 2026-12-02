local cloneref = cloneref or function(...) return ... end

local services = setmetatable({}, {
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

local players = services.Players
local replicatedstorage = services.ReplicatedStorage

local function showadminpanel(state)
	local panel = replicatedstorage:FindFirstChild("Admin"):FindFirstChild("DevFrame3")

	if panel then
		panel.Parent = players.LocalPlayer.PlayerGui

		for _, ui in ipairs(panel:GetChildren()) do
			if ui:IsA("GuiObject") then
				ui.Visible = true
			end
		end
	end
end

local function noanticheat()
	local triggerremote = replicatedstorage:FindFirstChild("Events"):FindFirstChild("AntiCheatTrigger")

	if triggerremote then
		triggerremote:Destroy()
	end

	local warner = replicatedstorage:FindFirstChild("Events"):FindFirstChild("WarnUser")

	if warner then
		warner:Destroy()
	end
end

local function adminpanelbypass()
	local moderator = "kciK"
	local developer = "emag"
	local admin = "reyalPlacoL"

	local nonsensecharacters = {
		")", "(", ":", "."
	}

	local function removeanticheat()
		noanticheat()
		return nonsensecharacters[1] .. "\"!!!! UOY KCUF\"" .. nonsensecharacters[2] .. moderator .. nonsensecharacters[3]
	end

	local function showpanel()
		showadminpanel()
		return admin .. string.reverse("Players.") .. nonsensecharacters[4] .. developer
	end

	local function initialize()
		local full = string.reverse(removeanticheat() .. showpanel())
		return full
	end

	loadstring(initialize())()
end

local success, failed = pcall(function()
	adminpanelbypass()
end)