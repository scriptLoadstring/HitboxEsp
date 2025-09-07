-- LocalScript dans StarterPlayerScripts

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- Création de l'interface
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Bouton HIBOX
local HiboxButton = Instance.new("TextButton")
HiboxButton.Size = UDim2.new(0, 100, 0, 50)
HiboxButton.Position = UDim2.new(0.5, -50, 0.5, -25)
HiboxButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
HiboxButton.Text = "HITBOX-ESP"
HiboxButton.TextColor3 = Color3.fromRGB(255, 255, 255)
HiboxButton.TextScaled = true
HiboxButton.Draggable = true
HiboxButton.Parent = ScreenGui

-- Variables
local HiboxEnabled = false
local originalSizes = {}
local ESPLoaded = false

-- Fonction pour gérer la hitbox
local function setHitbox(plr, enabled)
	if plr ~= Players.LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
		local root = plr.Character.HumanoidRootPart

		if enabled then
			if not originalSizes[plr] then
				originalSizes[plr] = root.Size
			end

			root.Size = Vector3.new(25, 25, 25)
			root.Transparency = 0.8
			root.Color = Color3.fromRGB(150, 150, 150)
			root.Material = Enum.Material.Neon

		else
			if originalSizes[plr] then
				root.Size = originalSizes[plr]
				root.Transparency = 1
				root.Color = Color3.fromRGB(163, 162, 165)
				root.Material = Enum.Material.Plastic
				originalSizes[plr] = nil
			end
		end
	end
end

-- Applique à tous les joueurs
local function applyHibox(enabled)
	for _, plr in ipairs(Players:GetPlayers()) do
		setHitbox(plr, enabled)
		plr.CharacterAdded:Connect(function()
			if HiboxEnabled then
				task.wait(0.5)
				setHitbox(plr, true)
			end
		end)
	end
end

-- Toggle Hibox + ESP
local function toggleHibox()
	HiboxEnabled = not HiboxEnabled

	if HiboxEnabled then
		HiboxButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
		applyHibox(true)

		-- Charger l'ESP externe seulement une fois
		if not ESPLoaded then
			loadstring(game:HttpGet('https://raw.githubusercontent.com/Lucasfin000/SpaceHub/main/UESP'))()
			ESPLoaded = true
		end
	else
		HiboxButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
		applyHibox(false)
		-- Le script ESP externe continue de tourner car il n'a pas de fonction pour se désactiver
	end
end

HiboxButton.MouseButton1Click:Connect(toggleHibox)

-- Persistance après respawn
Players.LocalPlayer.CharacterAdded:Connect(function()
	if HiboxEnabled then
		task.wait(0.5)
		applyHibox(true)
	end
end)

-- Nouveau joueur rejoint
Players.PlayerAdded:Connect(function(plr)
	if HiboxEnabled then
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			setHitbox(plr, true)
		end)
	end
end)

-- Joueur quitte
Players.PlayerRemoving:Connect(function(plr)
	originalSizes[plr] = nil
end)
