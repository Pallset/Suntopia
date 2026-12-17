--[[
    FULL GAME BACKUP SCRIPT
    Copy SEMUA service & instance (termasuk UI layout) ke file .rbxlx
    Jalankan di Command Bar Roblox Studio
]]

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

-- ============================================
-- KONFIGURASI
-- ============================================
local OUTPUT_FOLDER = "C:/RobloxBackup/"
local OUTPUT_FILE = "FullGameBackup_" .. os.date("%Y%m%d_%H%M%S") .. ".rbxlx"
local INCLUDE_SCRIPTSOURCE = true
-- ============================================

-- Services yang akan di-backup (urut sesuai hierarki game)
local SERVICES_TO_BACKUP = {
    "Workspace",
    "Players",
    "Lighting",
    "MaterialService",
    "ReplicatedFirst",
    "ReplicatedStorage",
    "ServerScriptService",
    "ServerStorage",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "Teams",
    "SoundService",
    "Chat",
    "TextChatService",
    "LocalizationService",
    "TestService",
}

-- ============================================
-- UI PROGRESS
-- ============================================
local function createProgressUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "FullBackupUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = game:GetService("CoreGui")

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 500, 0, 160)
    Frame.Position = UDim2.new(0.5, -250, 0.5, -80)
    Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    Frame.BorderSizePixel = 0
    Frame.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(0, 170, 255)
    Stroke.Thickness = 2
    Stroke.Parent = Frame

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -20, 0, 40)
    Title.Position = UDim2.new(0, 10, 0, 8)
    Title.BackgroundTransparency = 1
    Title.Text = "📦 Full Game Backup"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.Parent = Frame

    local SubTitle = Instance.new("TextLabel")
    SubTitle.Size = UDim2.new(1, -20, 0, 24)
    SubTitle.Position = UDim2.new(0, 10, 0, 50)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Text = "Initializing..."
    SubTitle.TextColor3 = Color3.fromRGB(180, 180, 190)
    SubTitle.TextScaled = true
    SubTitle.Font = Enum.Font.Gotham
    SubTitle.Parent = Frame

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, -20, 0, 28)
    BarBg.Position = UDim2.new(0, 10, 0, 80)
    BarBg.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Frame

    local BarBgCorner = Instance.new("UICorner")
    BarBgCorner.CornerRadius = UDim.new(0, 8)
    BarBgCorner.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg

    local BarFillCorner = Instance.new("UICorner")
    BarFillCorner.CornerRadius = UDim.new(0, 8)
    BarFillCorner.Parent = BarFill

    local Percent = Instance.new("TextLabel")
    Percent.Size = UDim2.new(0, 80, 0, 28)
    Percent.Position = UDim2.new(1, -85, 0, 80)
    Percent.BackgroundTransparency = 1
    Percent.Text = "0%"
    Percent.TextColor3 = Color3.fromRGB(255, 255, 255)
    Percent.TextScaled = true
    Percent.Font = Enum.Font.GothamBold
    Percent.Parent = Frame

    local Stats = Instance.new("TextLabel")
    Stats.Size = UDim2.new(1, -20, 0, 24)
    Stats.Position = UDim2.new(0, 10, 1, -32)
    Stats.BackgroundTransparency = 1
    Stats.Text = "Objects: 0 | Services: 0"
    Stats.TextColor3 = Color3.fromRGB(140, 140, 150)
    Stats.TextScaled = true
    Stats.Font = Enum.Font.Gotham
    Stats.Parent = Frame

    return ScreenGui, BarFill, Percent, Title, SubTitle, Stats
end

local function updateProgress(barFill, percentLabel, value, subTitle, statsLabel, text, statsText)
    value = math.clamp(value, 0, 100)
    barFill.Size = UDim2.new(value / 100, 0, 1, 0)
    percentLabel.Text = string.format("%d%%", math.floor(value))
    if subTitle and text then subTitle.Text = text end
    if statsLabel and statsText then statsLabel.Text = statsText end
    RunService.RenderStepped:Wait()
end

-- ============================================
-- XML ESCAPE
-- ============================================
local function escapeXML(str)
    if str == nil then return "" end
    str = tostring(str)
    str = str:gsub("&", "&amp;")
    str = str:gsub("<", "&lt;")
    str = str:gsub(">", "&gt;")
    str = str:gsub('"', "&quot;")
    str = str:gsub("'", "&apos;")
    return str
end

-- ============================================
-- SERIALIZER PROPERTIES
-- ============================================
local function serializeValue(propType, value)
    if value == nil then return nil end

    if propType == "string" or propType == "Content" then
        return string.format("<string name=\"%s\">%s</string>", propType, escapeXML(value))
    elseif propType == "bool" then
        return string.format("<bool name=\"%s\">%s</bool>", propType, tostring(value))
    elseif propType == "int" then
        return string.format("<int name=\"%s\">%d</int>", propType, value)
    elseif propType == "float" then
        return string.format("<float name=\"%s\">%s</float>", propType, tostring(value))
    elseif propType == "double" then
        return string.format("<double name=\"%s\">%s</double>", propType, tostring(value))
    elseif propType == "int64" then
        return string.format("<int64 name=\"%s\">%d</int64>", propType, value)
    elseif propType == "Color3" then
        return string.format(
            '<Color3 name="%s"><R>%.6f</R><G>%.6f</G><B>%.6f</B></Color3>',
            propType, value.R, value.G, value.B
        )
    elseif propType == "Vector3" then
        return string.format(
            '<Vector3 name="%s"><X>%.6f</X><Y>%.6f</Y><Z>%.6f</Z></Vector3>',
            propType, value.X, value.Y, value.Z
        )
    elseif propType == "Vector2" then
        return string.format(
            '<Vector2 name="%s"><X>%.6f</X><Y>%.6f</Y></Vector2>',
            propType, value.X, value.Y
        )
    elseif propType == "UDim" then
        return string.format(
            '<UDim name="%s"><S>%.6f</S><O>%d</O></UDim>',
            propType, value.Scale, value.Offset
        )
    elseif propType == "UDim2" then
        return string.format(
            '<UDim2 name="%s"><XS>%.6f</XS><XO>%d</XO><YS>%.6f</YS><YO>%d</YO></UDim2>',
            propType, value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset
        )
    elseif propType == "Enum" then
        return string.format('<token name="%s">%d</token>', propType, value.Value)
    elseif propType == "NumberRange" then
        return string.format(
            '<NumberRange name="%s">%.6f %.6f</NumberRange>',
            propType, value.Min, value.Max
        )
    elseif propType == "BrickColor" then
        return string.format('<int name="%s">%d</int>', propType, value.Number)
    elseif propType == "CFrame" then
        -- CFrame simplified to position + rotation via components
        local x, y, z = value.X, value.Y, value.Z
        local rx, ry, rz = value:ToOrientation()
        return string.format(
            '<CoordinateFrame name="%s"><X>%.6f</X><Y>%.6f</Y><Z>%.6f</Z>' ..
            '<R00>%.6f</R00><R01>%.6f</R01><R02>%.6f</R02>' ..
            '<R10>%.6f</R10><R11>%.6f</R11><R12>%.6f</R12>' ..
            '<R20>%.6f</R20><R21>%.6f</R21><R22>%.6f</R22></CoordinateFrame>',
            propType, x, y, z,
            value:GetComponents()
        )
    else
        return nil
    end
end

-- ============================================
-- REFERENT MANAGEMENT
-- ============================================
local refCounter = 0
local instanceRefs = {}  -- [instance] = refId

local function getRef(instance)
    if instanceRefs[instance] then
        return instanceRefs[instance]
    end
    refCounter = refCounter + 1
    instanceRefs[instance] = refCounter
    return refCounter
end

-- ============================================
-- BUILD XML HIERARCHY
-- ============================================
local xmlLines = {}
local totalObjectsProcessed = 0
local totalServicesProcessed = 0
local totalObjectsToProcess = 0

local function addLine(s)
    table.insert(xmlLines, s)
end

-- Property types we know how to serialize
local PROPERTY_TYPES = {
    "string", "bool", "int", "float", "double", "int64",
    "Color3", "Vector3", "Vector2", "UDim", "UDim2",
    "NumberRange", "BrickColor", "Enum", "Content", "CFrame"
}

-- Skip properties yang tidak bisa/tidak perlu diserialize
local SKIP_PROPS = {
    "ClassName", "Parent", "DataCost", "Source",  -- Source handled separately
    "Archivable", "Tags", "UniqueId",
}

local function serializeProperties(instance, isRoot)
    local props = {}

    -- Ambil semua property yang bisa dibaca
    for _, propName in ipairs(instance:GetPropertyChangedSignals ~= nil and {} or {}) do end

    -- Coba ambil via GetProperties-like approach (Roblox tidak punya langsung)
    -- Kita gunakan pendekatan dengan property umum per class

    -- Common properties untuk semua Instance
    local commonProps = {
        "Name", "Archivable", "ClassName"
    }

    -- Name
    if not isRoot then
        table.insert(props, string.format('      <string name="Name">%s</string>', escapeXML(instance.Name)))
    end

    -- Parent reference
    if instance.Parent and instanceRefs[instance.Parent] then
        table.insert(props, string.format(
            '      <Ref name="Parent">RBX%d</Ref>', instanceRefs[instance.Parent]
        ))
    end

    -- Source untuk LuaSourceContainer
    if INCLUDE_SCRIPTSOURCE and instance:IsA("LuaSourceContainer") then
        local src = instance.Source or ""
        table.insert(props, string.format(
            '      <ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>', src
        ))
    end

    -- Handle specific classes dengan properties yang penting
    if instance:IsA("BasePart") then
        local size = instance.Size
        table.insert(props, serializeValue("Vector3", "Size"):gsub("Vector3", "Vector3"))
        -- Note: We need prop name as attribute; rewrite below
    end

    -- Actually, let's use a generic approach with pcall on known props
    local function tryProp(propName, typeName)
        local ok, val = pcall(function() return instance[propName] end)
        if not ok or val == nil then return end
        if typeName == "Enum" then
            table.insert(props, string.format('      <token name="%s">%d</token>', propName, val.Value))
        elseif typeName == "string" then
            table.insert(props, string.format('      <string name="%s">%s</string>', propName, escapeXML(val)))
        elseif typeName == "bool" then
            table.insert(props, string.format('      <bool name="%s">%s</bool>', propName, tostring(val)))
        elseif typeName == "int" then
            table.insert(props, string.format('      <int name="%s">%d</int>', propName, val))
        elseif typeName == "float" then
            table.insert(props, string.format('      <float name="%s">%.6f</float>', propName, val))
        elseif typeName == "double" then
            table.insert(props, string.format('      <double name="%s">%.6f</double>', propName, val))
        elseif typeName == "Color3" then
            table.insert(props, string.format(
                '      <Color3 name="%s"><R>%.6f</R><G>%.6f</G><B>%.6f</B></Color3>',
                propName, val.R, val.G, val.B
            ))
        elseif typeName == "Vector3" then
            table.insert(props, string.format(
                '      <Vector3 name="%s"><X>%.6f</X><Y>%.6f</Y><Z>%.6f</Z></Vector3>',
                propName, val.X, val.Y, val.Z
            ))
        elseif typeName == "Vector2" then
            table.insert(props, string.format(
                '      <Vector2 name="%s"><X>%.6f</X><Y>%.6f</Y></Vector2>',
                propName, val.X, val.Y
            ))
        elseif typeName == "UDim" then
            table.insert(props, string.format(
                '      <UDim name="%s"><S>%.6f</S><O>%d</O></UDim>',
                propName, val.Scale, val.Offset
            ))
        elseif typeName == "UDim2" then
            table.insert(props, string.format(
                '      <UDim2 name="%s"><XS>%.6f</XS><XO>%d</XO><YS>%.6f</YS><YO>%d</YO></UDim2>',
                propName, val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset
            ))
        elseif typeName == "NumberRange" then
            table.insert(props, string.format(
                '      <NumberRange name="%s">%.6f %.6f</NumberRange>',
                propName, val.Min, val.Max
            ))
        elseif typeName == "Content" then
            table.insert(props, string.format(
                '      <Content name="%s"><url>%s</url></Content>', propName, escapeXML(tostring(val))
            ))
        end
    end

    -- Kumpulkan property umum berdasarkan class
    local classProps = {
        -- GUI Objects
        GuiObject = {
            {"Size", "UDim2"}, {"Position", "UDim2"}, {"AnchorPoint", "Vector2"},
            {"Visible", "bool"}, {"BackgroundTransparency", "float"},
            {"BackgroundColor3", "Color3"}, {"BorderSizePixel", "int"},
            {"BorderColor3", "Color3"}, {"ZIndex", "int"},
            {"Rotation", "float"}, {"LayoutOrder", "int"},
            {"ClipsDescendants", "bool"}, {"Active", "bool"}, {"Selectable", "bool"},
        },
        TextLabel = {
            {"Text", "string"}, {"TextColor3", "Color3"}, {"TextSize", "float"},
            {"Font", "Enum"}, {"TextScaled", "bool"}, {"TextWrapped", "bool"},
            {"TextXAlignment", "Enum"}, {"TextYAlignment", "Enum"},
            {"TextTransparency", "float"}, {"RichText", "bool"},
            {"TextStrokeTransparency", "float"}, {"TextStrokeColor3", "Color3"},
        },
        TextButton = {
            {"Text", "string"}, {"TextColor3", "Color3"}, {"TextSize", "float"},
            {"Font", "Enum"}, {"TextScaled", "bool"}, {"TextWrapped", "bool"},
            {"AutoButtonColor", "bool"},
        },
        TextBox = {
            {"Text", "string"}, {"TextColor3", "Color3"}, {"TextSize", "float"},
            {"Font", "Enum"}, {"PlaceholderText", "string"}, {"ClearTextOnFocus", "bool"},
        },
        ImageLabel = {
            {"Image", "Content"}, {"ImageColor3", "Color3"},
            {"ImageTransparency", "float"}, {"ImageRectOffset", "Vector2"},
            {"ImageRectSize", "Vector2"}, {"ScaleType", "Enum"},
            {"ResampleMode", "Enum"},
        },
        ImageButton = {
            {"Image", "Content"}, {"ImageColor3", "Color3"},
            {"ImageTransparency", "float"}, {"ScaleType", "Enum"},
        },
        Frame = {
            {"Style", "Enum"},
        },
        ScrollingFrame = {
            {"CanvasSize", "UDim2"}, {"ScrollBarThickness", "int"},
            {"ScrollBarImageColor3", "Color3"}, {"AutomaticCanvasSize", "Enum"},
            {"ScrollingDirection", "Enum"}, {"ScrollBarImageTransparency", "float"},
        },
        -- Parts
        BasePart = {
            {"Size", "Vector3"}, {"CFrame", "CFrame"},
            {"Color", "Color3"}, {"BrickColor", "BrickColor"},
            {"Material", "Enum"}, {"Transparency", "float"},
            {"Reflectance", "float"}, {"Anchored", "bool"},
            {"CanCollide", "bool"}, {"CanTouch", "bool"}, {"CanQuery", "bool"},
            {"CastShadow", "bool"}, {"Massless", "bool"},
            {"TopSurface", "Enum"}, {"BottomSurface", "Enum"},
            {"Shape", "Enum"},
        },
        Part = {
            {"Shape", "Enum"},
        },
        Lighting = {
            {"Ambient", "Color3"}, {"OutdoorAmbient", "Color3"},
            {"Brightness", "float"}, {"ClockTime", "float"},
            {"GeographicLatitude", "float"}, {"GlobalShadows", "bool"},
            {"FogColor", "Color3"}, {"FogStart", "float"}, {"FogEnd", "float"},
            {"EnvironmentDiffuseScale", "float"}, {"EnvironmentSpecularScale", "float"},
        },
        Sound = {
            {"SoundId", "Content"}, {"Volume", "float"},
            {"Pitch", "float"}, {"Looped", "bool"},
            {"PlaybackSpeed", "float"}, {"SoundGroup", "string"},
        },
        Decal = {
            {"Texture", "Content"}, {"Color3", "Color3"}, {"Transparency", "float"},
        },
        MeshPart = {
            {"MeshId", "Content"}, {"TextureID", "Content"},
        },
        Camera = {
            {"FieldOfView", "float"},
        },
        Model = {
            {"PrimaryPart", "string"},
        },
        Tool = {
            {"RequiresHandle", "bool"}, {"CanBeDropped", "bool"},
        },
        Attachment = {
            {"CFrame", "CFrame"},
        },
    }

    local function collectPropsByClass(className)
        local props = {}
        local function addProps(list)
            if list then
                for _, p in ipairs(list) do
                    table.insert(props, p)
                end
            end
        end
        -- Inheritance chain simple
        if className == "TextLabel" then
            addProps(classProps.GuiObject)
            addProps(classProps.TextLabel)
            addProps(classProps.Frame)
        elseif className == "TextButton" then
            addProps(classProps.GuiObject)
            addProps(classProps.TextButton)
            addProps(classProps.Frame)
        elseif className == "TextBox" then
            addProps(classProps.GuiObject)
            addProps(classProps.TextBox)
            addProps(classProps.Frame)
        elseif className == "ImageLabel" then
            addProps(classProps.GuiObject)
            addProps(classProps.ImageLabel)
            addProps(classProps.Frame)
        elseif className == "ImageButton" then
            addProps(classProps.GuiObject)
            addProps(classProps.ImageButton)
            addProps(classProps.Frame)
        elseif className == "Frame" then
            addProps(classProps.GuiObject)
            addProps(classProps.Frame)
        elseif className == "ScrollingFrame" then
            addProps(classProps.GuiObject)
            addProps(classProps.ScrollingFrame)
            addProps(classProps.Frame)
        elseif className == "Part" then
            addProps(classProps.BasePart)
            addProps(classProps.Part)
        elseif className == "MeshPart" then
            addProps(classProps.BasePart)
            addProps(classProps.MeshPart)
        elseif className == "Lighting" then
            addProps(classProps.Lighting)
        elseif className == "Sound" then
            addProps(classProps.Sound)
        elseif className == "Decal" then
            addProps(classProps.Decal)
        elseif className == "Camera" then
            addProps(classProps.Camera)
        elseif className == "Tool" then
            addProps(classProps.Tool)
        elseif className == "Attachment" then
            addProps(classProps.Attachment)
        end

        if instance:IsA("GuiObject") and not props.__guiAdded then
            addProps(classProps.GuiObject)
        end

        return props
    end

    for _, p in ipairs(collectPropsByClass(instance.ClassName)) do
        tryProp(p[1], p[2])
    end

    return props
end

-- ============================================
-- BUILD TREE
-- ============================================
local function processInstance(instance, progressCallback)
    totalObjectsProcessed = totalObjectsProcessed + 1

    if progressCallback then
        progressCallback(totalObjectsProcessed, totalObjectsToProcess)
    end

    local myRef = getRef(instance)

    addLine(string.format('  <Item class="%s" referent="RBX%d">', instance.ClassName, myRef))
    addLine('    <Properties>')

    -- Basic props
    addLine(string.format('      <string name="Name">%s</string>', escapeXML(instance.Name)))
    addLine(string.format('      <bool name="Archivable">%s</bool>', tostring(instance.Archivable)))

    -- Parent ref
    if instance.Parent and instanceRefs[instance.Parent] then
        addLine(string.format('      <Ref name="Parent">RBX%d</Ref>', instanceRefs[instance.Parent]))
    end

    -- Source for scripts
    if INCLUDE_SCRIPTSOURCE and instance:IsA("LuaSourceContainer") then
        local src = instance.Source or ""
        -- Escape CDATA safely (split if contains ]]>)
        local safeSrc = src:gsub("]]>", "]]]]><![CDATA[>")
        addLine(string.format('      <ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>', safeSrc))
    end

    -- Class-specific properties
    local function tryProp(propName, typeName)
        local ok, val = pcall(function() return instance[propName] end)
        if not ok or val == nil then return end
        if typeName == "Enum" then
            addLine(string.format('      <token name="%s">%d</token>', propName, val.Value))
        elseif typeName == "string" then
            addLine(string.format('      <string name="%s">%s</string>', propName, escapeXML(val)))
        elseif typeName == "bool" then
            addLine(string.format('      <bool name="%s">%s</bool>', propName, tostring(val)))
        elseif typeName == "int" then
            addLine(string.format('      <int name="%s">%d</int>', propName, val))
        elseif typeName == "float" then
            addLine(string.format('      <float name="%s">%.6f</float>', propName, val))
        elseif typeName == "double" then
            addLine(string.format('      <double name="%s">%.6f</double>', propName, val))
        elseif typeName == "Color3" then
            addLine(string.format(
                '      <Color3 name="%s"><R>%.6f</R><G>%.6f</G><B>%.6f</B></Color3>',
                propName, val.R, val.G, val.B
            ))
        elseif typeName == "Vector3" then
            addLine(string.format(
                '      <Vector3 name="%s"><X>%.6f</X><Y>%.6f</Y><Z>%.6f</Z></Vector3>',
                propName, val.X, val.Y, val.Z
            ))
        elseif typeName == "Vector2" then
            addLine(string.format(
                '      <Vector2 name="%s"><X>%.6f</X><Y>%.6f</Y></Vector2>',
                propName, val.X, val.Y
            ))
        elseif typeName == "UDim" then
            addLine(string.format(
                '      <UDim name="%s"><S>%.6f</S><O>%d</O></UDim>',
                propName, val.Scale, val.Offset
            ))
        elseif typeName == "UDim2" then
            addLine(string.format(
                '      <UDim2 name="%s"><XS>%.6f</XS><XO>%d</XO><YS>%.6f</YS><YO>%d</YO></UDim2>',
                propName, val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset
            ))
        elseif typeName == "NumberRange" then
            addLine(string.format(
                '      <NumberRange name="%s">%.6f %.6f</NumberRange>',
                propName, val.Min, val.Max
            ))
        elseif typeName == "BrickColor" then
            addLine(string.format('      <int name="%s">%d</int>', propName, val.Number))
        elseif typeName == "Content" then
            local url = tostring(val)
            addLine(string.format(
                '      <Content name="%s"><url>%s</url></Content>', propName, escapeXML(url)
            ))
        elseif typeName == "CFrame" then
            local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = val:GetComponents()
            addLine(string.format(
                '      <CoordinateFrame name="%s"><X>%.6f</X><Y>%.6f</Y><Z>%.6f</Z>' ..
                '<R00>%.6f</R00><R01>%.6f</R01><R02>%.6f</R02>' ..
                '<R10>%.6f</R10><R11>%.6f</R11><R12>%.6f</R12>' ..
                '<R20>%.6f</R20><R21>%.6f</R21><R22>%.6f</R22></CoordinateFrame>',
                propName, x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
            ))
        end
    end

    -- Collect properties based on class
    local propsList = {}

    local function addProps(list)
        for _, p in ipairs(list) do table.insert(propsList, p) end
    end

    local isGui = instance:IsA("GuiObject")
    local isPart = instance:IsA("BasePart")

    if isGui then
        addProps({
            {"Size", "UDim2"}, {"Position", "UDim2"}, {"AnchorPoint", "Vector2"},
            {"Visible", "bool"}, {"BackgroundTransparency", "float"},
            {"BackgroundColor3", "Color3"}, {"BorderSizePixel", "int"},
            {"BorderColor3", "Color3"}, {"ZIndex", "int"},
            {"Rotation", "float"}, {"LayoutOrder", "int"},
            {"ClipsDescendants", "bool"}, {"Active", "bool"}, {"Selectable", "bool"},
        })
    end

    if isPart then
        addProps({
            {"Size", "Vector3"}, {"CFrame", "CFrame"},
            {"Color", "Color3"}, {"BrickColor", "BrickColor"},
            {"Material", "Enum"}, {"Transparency", "float"},
            {"Reflectance", "float"}, {"Anchored", "bool"},
            {"CanCollide", "bool"}, {"CanTouch", "bool"}, {"CanQuery", "bool"},
            {"CastShadow", "bool"}, {"Massless", "bool"},
        })
    end

    if instance.ClassName == "TextLabel" or instance.ClassName == "TextButton" or instance.ClassName == "TextBox" then
        addProps({
            {"Text", "string"}, {"TextColor3", "Color3"}, {"TextSize", "float"},
            {"Font", "Enum"}, {"TextScaled", "bool"}, {"TextWrapped", "bool"},
            {"TextXAlignment", "Enum"}, {"TextYAlignment", "Enum"},
            {"TextTransparency", "float"}, {"RichText", "bool"},
        })
    end

    if instance.ClassName == "ImageLabel" or instance.ClassName == "ImageButton" then
        addProps({
            {"Image", "Content"}, {"ImageColor3", "Color3"},
            {"ImageTransparency", "float"}, {"ScaleType", "Enum"},
        })
    end

    if instance.ClassName == "Frame" or instance.ClassName == "ScrollingFrame" then
        addProps({{"Style", "Enum"}})
    end

    if instance.ClassName == "ScrollingFrame" then
        addProps({
            {"CanvasSize", "UDim2"}, {"ScrollBarThickness", "int"},
            {"AutomaticCanvasSize", "Enum"}, {"ScrollingDirection", "Enum"},
        })
    end

    if instance.ClassName == "Part" then
        addProps({{"Shape", "Enum"}})
    end

    if instance.ClassName == "MeshPart" then
        addProps({{"MeshId", "Content"}, {"TextureID", "Content"}})
    end

    if instance.ClassName == "Lighting" then
        addProps({
            {"Ambient", "Color3"}, {"OutdoorAmbient", "Color3"},
            {"Brightness", "float"}, {"ClockTime", "float"},
            {"GeographicLatitude", "float"}, {"GlobalShadows", "bool"},
            {"FogColor", "Color3"}, {"FogStart", "float"}, {"FogEnd", "float"},
        })
    end

    if instance.ClassName == "Sound" then
        addProps({
            {"SoundId", "Content"}, {"Volume", "float"},
            {"PlaybackSpeed", "float"}, {"Looped", "bool"},
        })
    end

    if instance.ClassName == "Decal" then
        addProps({{"Texture", "Content"}, {"Color3", "Color3"}, {"Transparency", "float"}})
    end

    if instance.ClassName == "Tool" then
        addProps({{"RequiresHandle", "bool"}, {"CanBeDropped", "bool"}})
    end

    if instance.ClassName == "Camera" then
        addProps({{"FieldOfView", "float"}})
    end

    for _, p in ipairs(propsList) do
        tryProp(p[1], p[2])
    end

    addLine('    </Properties>')

    -- Process children
    for _, child in ipairs(instance:GetChildren()) do
        processInstance(child, progressCallback)
    end

    addLine('  </Item>')
end

-- ============================================
-- COUNT TOTAL
-- ============================================
local function countAll(root)
    local n = 1
    for _, c in ipairs(root:GetChildren()) do
        n = n + countAll(c)
    end
    return n
end

-- ============================================
-- MAIN
-- ============================================
local function main()
    local ScreenGui, BarFill, Percent, Title, SubTitle, Stats = createProgressUI()

    updateProgress(BarFill, Percent, 0, SubTitle, Stats, "Scanning services...", "Objects: 0")

    -- Collect services
    local servicesList = {}
    for _, serviceName in ipairs(SERVICES_TO_BACKUP) do
        local ok, svc = pcall(function() return game:GetService(serviceName) end)
        if ok and svc then
            table.insert(servicesList, svc)
        end
    end

    -- Count all objects
    totalObjectsToProcess = 0
    for _, svc in ipairs(servicesList) do
        totalObjectsToProcess = totalObjectsToProcess + countAll(svc)
    end

    updateProgress(BarFill, Percent, 2, SubTitle, Stats,
        string.format("Found %d objects across %d services", totalObjectsToProcess, #servicesList),
        string.format("Objects: %d", totalObjectsToProcess))
    task.wait(0.1)

    -- XML Header
    addLine('<?xml version="1.0" encoding="utf-8"?>')
    addLine('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" ' ..
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" ' ..
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">')
    addLine('  <External>null</External>')
    addLine('  <External>nil</External>')

    -- Pre-assign refs to services (so parent refs work)
    -- Actually process will assign as it goes

    local function progressCallback(processed, total)
        local pct = 2 + (processed / total) * 90  -- 2-92%
        if processed % 50 == 0 or processed == total then
            updateProgress(BarFill, Percent, pct, SubTitle, Stats,
                string.format("Serializing... %d/%d", processed, total),
                string.format("Objects: %d | Services: %d", processed, totalServicesProcessed))
        end
    end

    for i, svc in ipairs(servicesList) do
        totalServicesProcessed = totalServicesProcessed + 1
        updateProgress(BarFill, Percent, 2 + ((i - 1) / #servicesList) * 90,
            SubTitle, Stats,
            string.format("Processing service: %s", svc.Name),
            string.format("Objects: %d", totalObjectsProcessed))
        task.wait()

        -- Process as root (no parent)
        local myRef = getRef(svc)
        addLine(string.format('  <Item class="%s" referent="RBX%d">', svc.ClassName, myRef))
        addLine('    <Properties>')
        addLine(string.format('      <string name="Name">%s</string>', escapeXML(svc.Name)))
        addLine(string.format('      <bool name="Archivable">%s</bool>', tostring(svc.Archivable)))

        -- Service-specific props
        if svc.ClassName == "Lighting" then
            local function tryProp(propName, typeName)
                local ok, val = pcall(function() return svc[propName] end)
                if not ok or val == nil then return end
                if typeName == "Color3" then
                    addLine(string.format('      <Color3 name="%s"><R>%.6f</R><G>%.6f</G><B>%.6f</B></Color3>',
                        propName, val.R, val.G, val.B))
                elseif typeName == "float" then
                    addLine(string.format('      <float name="%s">%.6f</float>', propName, val))
                elseif typeName == "bool" then
                    addLine(string.format('      <bool name="%s">%s</bool>', propName, tostring(val)))
                end
            end
            tryProp("Ambient", "Color3")
            tryProp("OutdoorAmbient", "Color3")
            tryProp("Brightness", "float")
            tryProp("ClockTime", "float")
            tryProp("GeographicLatitude", "float")
            tryProp("GlobalShadows", "bool")
            tryProp("FogColor", "Color3")
            tryProp("FogStart", "float")
            tryProp("FogEnd", "float")
        end

        addLine('    </Properties>')

        for _, child in ipairs(svc:GetChildren()) do
            processInstance(child, progressCallback)
        end

        addLine('  </Item>')

        RunService.RenderStepped:Wait()
    end

    addLine('</roblox>')

    updateProgress(BarFill, Percent, 95, SubTitle, Stats, "Writing file...", "")
    task.wait(0.2)

    local xmlContent = table.concat(xmlLines, "\n")
    local fullPath = OUTPUT_FOLDER .. OUTPUT_FILE

    local success, err = pcall(function()
        local file = io.open(fullPath, "w")
        if not file then
            error("Tidak bisa membuka file: " .. fullPath)
        end
        file:write(xmlContent)
        file:close()
    end)

    updateProgress(BarFill, Percent, 100, SubTitle, Stats,
        success and "✅ Berhasil!" or "❌ Gagal!",
        string.format("Objects: %d | Size: %.1f KB", totalObjectsProcessed, #xmlContent / 1024))

    -- Notify
    if success then
        print("==========================================")
        print("✅ FULL BACKUP BERHASIL!")
        print("📁 File: " .. fullPath)
        print("📊 Total objects: " .. totalObjectsProcessed)
        print("📦 Size: " .. string.format("%.2f KB", #xmlContent / 1024))
        print("==========================================")

        Title.Text = "✅ Berhasil!"
        SubTitle.Text = "📁 " .. fullPath
        SubTitle.TextColor3 = Color3.fromRGB(100, 255, 150)
    else
        print("❌ GAGAL: " .. tostring(err))
        Title.Text = "❌ Gagal!"
        SubTitle.Text = tostring(err)
        SubTitle.TextColor3 = Color3.fromRGB(255, 100, 100)
    end

    task.wait(8)
    ScreenGui:Destroy()
end

main()
