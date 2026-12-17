-- Backup place sendiri v3 (KHUSUS Roblox Studio, mode edit)
-- Sama lengkapnya kayak v2, sekarang dengan UI progress 0-100%.
--
-- Cara pakai: buka place lu sendiri di Studio > View > Command Bar >
-- paste semua isi file ini > Enter. Panel progress muncul di bawah
-- viewport, ngilang sendiri beberapa detik setelah 100%.
--
-- Persennya dihitung dari jumlah item beneran: script ngitung dulu
-- semua item di 17 service sebelum mulai, jadi 50% memang berarti
-- setengah item sudah tersalin, bukan animasi asal jalan.
--
-- Terrain dan properti place tetap nggak bisa dikloning script apa pun.
-- Salinan 100% lengkap tetap File > Save to File As (.rbxl).

local RunService = game:GetService("RunService")

if not RunService:IsStudio() or not RunService:IsEdit() then
	warn("[Backup] Script ini cuma jalan di Roblox Studio mode edit, di place yang lu punya akses edit-nya.")
	return
end

local SERVICES = {
	"Workspace",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"ServerScriptService",
	"ServerStorage",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Lighting",
	"MaterialService",
	"SoundService",
	"Teams",
	"TextChatService",
	"Chat",
	"LocalizationService",
	"ProximityPromptService",
	"AvatarSettings",
}

local SERVICE_PROPERTIES = {
	Workspace = {
		"Gravity", "FallenPartsDestroyHeight", "StreamingEnabled",
		"StreamingMinRadius", "StreamingTargetRadius", "SignalBehavior",
		"PhysicsSteppingMethod", "AllowThirdPartySales",
	},
	Lighting = {
		"Ambient", "OutdoorAmbient", "Brightness", "ClockTime",
		"ColorShift_Bottom", "ColorShift_Top", "EnvironmentDiffuseScale",
		"EnvironmentSpecularScale", "FogColor", "FogEnd", "FogStart",
		"GeographicLatitude", "GlobalShadows", "ShadowSoftness",
		"Technology", "TimeOfDay", "ExposureCompensation",
	},
	StarterPlayer = {
		"CharacterJumpHeight", "CharacterJumpPower", "CharacterMaxSlopeAngle",
		"CharacterUseJumpPower", "CharacterWalkSpeed", "DevCameraOcclusionMode",
		"DevComputerCameraMovementMode", "DevComputerMovementMode",
		"DevTouchCameraMovementMode", "DevTouchMovementMode",
		"EnableMouseLockOption", "LoadCharacterAppearance",
		"CameraMaxZoomDistance", "CameraMinZoomDistance", "CameraMode",
		"HealthDisplayDistance", "NameDisplayDistance", "AutoJumpEnabled",
	},
	SoundService = {
		"AmbientReverb", "DistanceFactor", "DopplerScale",
		"RespectFilteringEnabled", "RolloffScale",
	},
	StarterGui = {
		"ShowDevelopmentGui", "ScreenOrientation", "ResetPlayerGuiOnSpawn",
	},
	TextChatService = {
		"ChatVersion", "CreateDefaultCommands", "CreateDefaultTextChannels",
	},
}

----------------------------------------------------------------
-- UI progress
----------------------------------------------------------------

local SLATE = Color3.fromRGB(24, 27, 38)
local PANEL = Color3.fromRGB(34, 38, 54)
local EDGE = Color3.fromRGB(64, 70, 95)
local GOLD = Color3.fromRGB(245, 197, 66)
local INK = Color3.fromRGB(235, 238, 250)
local MUTED = Color3.fromRGB(155, 163, 190)
local GREEN = Color3.fromRGB(88, 214, 141)

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function label(parent, text, size, position, color, textSize, bold, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.Size = size
	l.Position = position
	l.TextColor3 = color
	l.TextSize = textSize
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end

local function makeProgressGui()
	-- CoreGui paling enak (nggak ikut kesimpan di place). Kalau Studio
	-- nolak, jatuh ke StarterGui, yang tetap tampil di viewport edit.
	local host = nil
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		host = coreGui
	else
		host = game:GetService("StarterGui")
	end

	local old = host:FindFirstChild("BackupProgressGui")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "BackupProgressGui"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.ResetOnSpawn = false
	gui.Archivable = false -- jangan sampai ikut kesimpan ke place
	gui.Parent = host

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -28)
	frame.Size = UDim2.new(0, 440, 0, 118)
	frame.BackgroundColor3 = SLATE
	frame.BorderSizePixel = 0
	frame.Parent = gui
	corner(frame, 14)

	local stroke = Instance.new("UIStroke")
	stroke.Color = EDGE
	stroke.Thickness = 1.5
	stroke.Parent = frame

	label(frame, "BACKUP PLACE", UDim2.new(0, 240, 0, 20),
		UDim2.new(0, 18, 0, 14), GOLD, 15, true)

	local percent = label(frame, "0%", UDim2.new(0, 110, 0, 34),
		UDim2.new(1, -128, 0, 8), INK, 30, true, Enum.TextXAlignment.Right)

	local status = label(frame, "Menghitung item...", UDim2.new(1, -36, 0, 18),
		UDim2.new(0, 18, 0, 40), INK, 13, false)

	local detail = label(frame, "", UDim2.new(1, -36, 0, 16),
		UDim2.new(0, 18, 0, 60), MUTED, 12, false)

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 18, 0, 86)
	track.Size = UDim2.new(1, -36, 0, 12)
	track.BackgroundColor3 = PANEL
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Parent = frame
	corner(track, 6)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = GOLD
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 6)

	return gui, percent, status, detail, fill
end

local gui, percentLabel, statusLabel, detailLabel, fillBar = makeProgressGui()

local lastYield = os.clock()
local function showProgress(fraction, status, detail)
	fraction = math.clamp(fraction, 0, 1)
	percentLabel.Text = tostring(math.floor(fraction * 100 + 0.5)) .. "%"
	fillBar.Size = UDim2.new(fraction, 0, 1, 0)
	if status then
		statusLabel.Text = status
	end
	if detail then
		detailLabel.Text = detail
	end
	-- Kasih Studio napas buat nggambar UI, tapi jangan tiap item:
	-- place dengan ribuan item bakal lambat banget kalau yield terus.
	if os.clock() - lastYield > 0.05 then
		lastYield = os.clock()
		task.wait()
	end
end

----------------------------------------------------------------
-- Backup
----------------------------------------------------------------

local stamp = os.date("%Y-%m-%d_%H-%M-%S")
local backup = Instance.new("Folder")
backup.Name = "Backup_" .. stamp
backup.Parent = game:GetService("ServerStorage")

local manifest = {}
local function log(line)
	table.insert(manifest, line)
	print("[Backup] " .. line)
end

log("Backup place: " .. game.Name)
log("Waktu: " .. stamp)

local function recordAttributes(instance, labelName)
	local attrs = instance:GetAttributes()
	local parts = {}
	for key, value in pairs(attrs) do
		table.insert(parts, key .. " = " .. tostring(value))
	end
	if #parts > 0 then
		table.sort(parts)
		log(labelName .. " attributes: " .. table.concat(parts, "; "))
	end
end

recordAttributes(game, "game")

-- Hitung dulu semuanya, biar persennya jujur.
showProgress(0, "Menghitung item di " .. #SERVICES .. " service...", "")

local plan = {} -- { name = ..., service = ... | nil, items = {...} }
local totalItems = 0

for _, serviceName in ipairs(SERVICES) do
	local ok, service = pcall(function()
		return game:GetService(serviceName)
	end)
	local items = {}
	if ok and service then
		for _, child in ipairs(service:GetChildren()) do
			-- jangan salin backup ini, backup lama, atau UI progress-nya
			if child ~= backup and child ~= gui
				and not child.Name:match("^Backup_%d%d%d%d%-") then
				table.insert(items, child)
			end
		end
		totalItems += #items
		table.insert(plan, { name = serviceName, service = service, items = items })
	else
		table.insert(plan, { name = serviceName, service = nil, items = items })
	end
end

local doneItems, totalTop, totalAll, totalSkipped = 0, 0, 0, 0

for _, entry in ipairs(plan) do
	local serviceName, service = entry.name, entry.service
	if not service then
		log(serviceName .. ": service nggak ada di place ini, dilewat")
	else
		local holder = Instance.new("Folder")
		holder.Name = serviceName
		holder.Parent = backup

		local copied, descendants, skipped = 0, 0, 0
		for _, child in ipairs(entry.items) do
			local cloneOk, clone = pcall(function()
				return child:Clone()
			end)
			if cloneOk and clone then
				clone.Parent = holder
				copied += 1
				descendants += #clone:GetDescendants()
			else
				skipped += 1
				log(("  LEWAT %s.%s (%s) - Roblox nggak ngizinin ini dikloning")
					:format(serviceName, child.Name, child.ClassName))
			end

			doneItems += 1
			showProgress(
				totalItems > 0 and doneItems / totalItems or 1,
				"Menyalin " .. serviceName .. " / " .. child.Name,
				("%d dari %d item  -  %d dilewat"):format(
					doneItems, totalItems, totalSkipped + skipped)
			)
		end

		if #entry.items == 0 then
			showProgress(
				totalItems > 0 and doneItems / totalItems or 1,
				"Menyalin " .. serviceName,
				("%d dari %d item  -  %d dilewat"):format(doneItems, totalItems, totalSkipped)
			)
		end

		totalTop += copied
		totalAll += copied + descendants
		totalSkipped += skipped
		log(("%s: %d item atas, %d total termasuk keturunan, %d dilewat")
			:format(serviceName, copied, copied + descendants, skipped))

		recordAttributes(service, serviceName)

		local props = SERVICE_PROPERTIES[serviceName]
		if props then
			for _, propName in ipairs(props) do
				local propOk, value = pcall(function()
					return service[propName]
				end)
				if propOk then
					log(("  %s.%s = %s"):format(serviceName, propName, tostring(value)))
				end
			end
		end
	end
end

showProgress(1, "Menulis manifest...", "")

local physicsOk, groups = pcall(function()
	return game:GetService("PhysicsService"):GetRegisteredCollisionGroups()
end)
if physicsOk and groups then
	for _, group in ipairs(groups) do
		log("CollisionGroup: " .. tostring(group.name) .. " mask=" .. tostring(group.mask))
	end
end

log(("TOTAL: %d item atas, %d instance semuanya, %d dilewat")
	:format(totalTop, totalAll, totalSkipped))
log("Terrain dan properti place nggak ikut di folder ini. Buat salinan 100% lengkap: File > Save to File As (.rbxl).")

local manifestValue = Instance.new("StringValue")
manifestValue.Name = "MANIFEST"
manifestValue.Value = table.concat(manifest, "\n")
manifestValue.Parent = backup

fillBar.BackgroundColor3 = GREEN
showProgress(1, "Selesai - " .. backup.Name,
	("%d instance tersalin, %d dilewat. Foldernya di ServerStorage.")
		:format(totalAll, totalSkipped))

print(("[Backup] Selesai. Folder '%s' ada di ServerStorage, manifest-nya di dalamnya.")
	:format(backup.Name))

-- Biarin 100%-nya kebaca dulu, baru panelnya pergi sendiri.
task.delay(6, function()
	if gui and gui.Parent then
		gui:Destroy()
	end
end)
