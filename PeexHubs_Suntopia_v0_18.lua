--[[
    PeexHubs | Suntopia v0.18

    GUI landscape ringkas: bar judul + tombol Minimize (-) dan Close (X), bulatan "P" di kiri layar
    untuk buka / tutup GUI (bisa digeser), RightShift = buka / tutup.
    Sidebar: Info (panel info pemain + tombol Detail), MAIN (fitur utama), FARM (auto farm),
    VISUAL (visual item).

    BARU v0.18:
      * Hidden Name / Set Title sekarang juga mengenai name tag pemain lain:
        objek teks yang isinya mengandung nama player lain di world (GrowID /
        GameName / DisplayName / Name) ikut ditimpa, karena name tag modul
        Others tidak memakai pola frame "NameTag" seperti tag sendiri.

    BARU v0.17 (audit lanjutan v0.16, UI sama):
      * Pencarian name tag diperluas. Di Suntopia.lua hanya name tag pemain
        sendiri yang diberi field titleOf/stillTags; name tag pemain lain
        dibuat modul Others (tidak ada di dump) dan belum tentu punya field
        itu, jadi pencarian v0.16 bisa saja cuma menemukan 1 tag. Sekarang
        objek BitmapText juga diterima kalau frame-nya berada di dalam frame
        bernama "NameTag" (pola name tag game) atau punya redraw, dan objek
        teks GUI hub sendiri dikecualikan. Status tab NAME menampilkan
        rincian: total ketemu + berapa yang ketemu lewat frame NameTag.

    BARU v0.16:
      * Hidden Name / Set Title benar-benar diperbaiki: objek name tag game
        memakai metatable, jadi metode set/titleOf tidak ada di rawget --
        pencarian kemarin tidak menemukan satu pun name tag. Sekarang dicari
        lewat akses biasa (metatable) dan jumlah name tag yang ketemu
        ditampilkan di tab NAME buat memastikan.

    BARU v0.15:
      * Hidden Name diperbaiki: sekarang name tag semua player ditimpa langsung
        berkala (objek BitmapText name tag dicari di gc), tidak bergantung wrap
        Roles yang ternyata tidak mengubah tampilan. Visual lokal saja.
      * Set Title sekarang memilih title asli game dari daftar (cc, supporter,
        super_supporter, the_rich, bug_hunter, suntopia, legend, sponsor,
        verified, og, first50, booster, mystery, donator, robuxred, bluestar,
        csn, kingofstar, pova7, plus isi TitleList kalau ada) -- tap title-nya,
        semua player di layar lu memakai title itu.

    BARU v0.14:
      * Tab NAME kosong diperbaiki: pemasangan wrap Roles sekarang di-pcall dan
        UI NAME dibangun duluan, jadi kalau tabel Roles game terkunci (frozen)
        tab-nya tetap terisi dan statusnya kelihatan. Kalau wrap gagal, name
        tag lokal ditimpa langsung berkala sebagai cadangan.

    BARU v0.13:
      * Tab NAME baru: Hidden Name (semua nama player di layar lu jadi
        "Peex - Hubs") dan Set Title (title custom buat semua player, teksnya
        bisa diganti di kotak isian, bawaan "Peex - HUBS"). Keduanya visual
        lokal saja lewat sistem nama/title game (Roles.nameOf + Roles.tagText);
        pemain lain tetap lihat nama dan title asli dari server.

    BARU v0.12:
      * Baju visual anti-unequip diperkuat: pencatatan baju visual yang dipakai
        sekarang 10x/detik (dulu 2x/detik, kalah cepat dari balasan server) dan
        berlaku buat semua item visual yang bisa dipakai, bukan cuma kind cloth.
        Begitu balasan PlayerLook dari server masuk, baju visual langsung
        dipasang balik. Slot yang keisi baju asli tidak ditimpa.
      * Auto Farm sekarang auto collect pakai sistem collect game: drop di
        sekitar grid farm diambil lewat jalur yang sama dengan takeDrop game
        (PlayerPos + ask "take"), termasuk drop hasil break sendiri yang
        biasanya tidak terambil selama pemain diam di tempat.

    BARU v0.11 (menyesuaikan Suntopia terbaru 2026-12-14):
      * Visual baju tidak ke-unequip sendiri lagi. Di client baru, server membalas
        PlayerLook dengan daftar worn yang valid dan client mengganti tabel worn
        lokal dengan balasan itu -- baju visual (tidak dimiliki di server) langsung
        lepas. Sekarang baju visual yang sedang dipakai dicatat dan dipasang balik
        tiap server melepasnya (visual lokal saja, pemain lain tetap lihat look
        dari server). Buat melepas beneran: tombol Reset di tab VISUAL.
      * Auto Farm meniru client asli lebih persis biar tidak ditolak / ke-kick server:
        pukulan memakai sendHit milik game (bukan Net.act), sebelum kirim tile
        posisi pemain dikirim dulu lewat PlayerPos seperti setTile asli, item farm
        dipilih dulu di inventory sebelum place, delay minimum dikunci di cooldown
        game (break >= 0.22, place >= 0.15; bawaan 0.26 / 0.20), cek GetInventory
        maks 1x/5 detik, dan farm berhenti sendiri kalau server menolak 8x
        berturut-turut (dulu dicoba terus sampai ke-kick).

    BARU v0.10 (perbaikan hasil audit v0.9, UI sama persis):
      * Pemulihan visual item sekarang dicoba ulang otomatis (maks 5x, jeda 2 detik)
        kalau percobaan pertama gagal -- misalnya GetInventory lagi gagal atau
        inventory penuh sesaat. Di v0.9 kegagalan itu diam saja: status bilang
        "dipulihkan" padahal itemnya belum masuk, dan baru dicoba lagi kalau
        inventory berubah lagi. Status pemulihan sesi juga sekarang jujur:
        "lagi dipulihkan", bukan langsung mengklaim beres.

    BARU v0.9:
      * Visual item tidak hilang sendiri lagi: jumlah visual dicatat, tiap InventorySync
        menghapusnya langsung dipulihkan (dibandingkan data server GetInventory, cek
        maks 1x/1.5 detik). Daftar visual disimpan ke file executor per UserId
        (PeexHubsSuntopia_visual_<UserId>.json), jadi rejoin / run ulang script itemnya
        balik sendiri. Tombol Reset di tab VISUAL menghapus semua visual tersimpan.
        Tetap visual saja di client, server tidak tahu.

    BARU v0.8:
      * Tab VISUAL (terpisah dari MAIN): cari SEMUA item di ItemDB -- block, seed, baju,
        consumable, tool, dll -- pakai kotak pencarian nama + chip kategori
        (Semua/Block/Seed/Baju/Item/Tool). Tap itemnya, isi jumlah, tekan "+ Masuk",
        item masuk ke inventory lokal pemain. Ini VISUAL saja: server tidak tahu, jadi
        itemnya hilang saat InventorySync berikutnya (inventory berubah beneran / rejoin)
        dan tidak bisa di-drop/di-trade/dipasang beneran.

    BARU v0.7 (perbaikan hasil audit v0.6, UI sama persis):
      * Auto Farm tidak lagi memanggil GetInventory tiap siklus (bisa ~3x/detik saat idle)
        dan tidak menggambar ulang ikon item tiap siklus -- refresh inventory maks 1x/2 detik,
        ikon hanya digambar ulang kalau jumlah item berubah.
      * Cek jarak farm disamakan rumus game (|jarak tile| <= range, tanpa +0.5): kotak pinggir
        3 tile tidak lagi dikirim lalu gagal 3x saat Long Punch/Place mati.
      * Tile yang gagal 3x sekarang dicoba lagi setelah 5 detik (dulu dilewati selamanya
        sampai Auto Farm dimatikan/dinyalakan), jadi menyalakan Long di tengah jalan langsung
        kepakai. Tile keisi item lain dan seed tanpa tanah/platform di bawahnya sekarang
        dilaporkan di Status, bukan diam.
      * Saklar AntiGravity tidak lagi print ON kalau world belum ketemu.

    BARU v0.6:
      * AntiGravity di MAIN: memakai sistem antigravity game sendiri. Di Suntopia.lua gravitasi
        pemain dicek tiap frame dari world.jammerOn(4992) (generator antigravity); saklar ini
        membuat cek itu selalu true, jadi gravitasi x0.75, jatuh maks 4, dan bisa lompat
        berulang di udara -- persis kayak ada generatornya di world.
      * Tab FARM (terpisah dari MAIN): Auto Farm dengan box 6x6 di tengah posisi pemain.
        Tap kotak merah jadi hijau = tile itu yang di-farm. Item dipilih dari inventory pemain
        (tombol Pilih Item, daftar dari GetInventory). Siklusnya pakai sistem game:
        tile kosong -> pasang item (Net.tile), tile berisi item yang sama -> pukul sampai
        hancur (jumlah pukulan dari ItemDB.hits, animasi pukul Net.act), lalu jeda collect
        (drop keambil sendiri kalau dekat pemain, radius ~0.6 tile). Delay break / place /
        collect bisa diatur. Tile di luar jangkauan pukul/pasang dilewati -- nyalakan Long
        Punch + Long Place kalau mau farm kotak pinggir box.

    BARU v0.5:
      * Long Punch + Long Place di MAIN, satu slider Range bersama (3-30 tile, bawaan 8).
        Di Suntopia.lua jarak pukul client diatur punchRange() dan jarak pasang/wrench diatur
        buildRange(), dua-duanya di tabel yang sama dengan onDrop/canDrop. Saklar mengganti
        fungsi itu sementara dengan math.max(range asli, slider) -- tidak pernah menurunkan
        range asli (staff 200 / item reach besar tetap). Dimatikan / script di-run ulang /
        GUI dihancurkan = fungsi asli dikembalikan. Server tetap validasi jarak sendiri.
      * Animasi intro saat script di-run: Fist terbang mukul World Lock, hujan ikon item asli
        game, strip tanah/lava/bedrock, judul "PeexHubs | SunTopia" saja (tanpa versi),
        plus bar memuat 0-100%. GUI muncul setelah memuat selesai.

    God Mode (hasil membaca Suntopia.lua):
      * Kematian akibat tile berasal dari v_u_276(flag): tile dengan ItemDB[id].deadly (spike) lewat
        touchBlocks, dan ItemDB[id].hurts (lava / api) lewat loop gerak. Selama God Mode nyala, flag
        deadly / hurts di ItemDB dikosongkan (disimpan lalu dipulihkan saat dimatikan).
      * Laser: world.laserAt(x, y, item, true) dipakai touchBlocks untuk cek kena laser -> dibungkus
        supaya mengembalikan "tidak kena" khusus untuk cek kerusakan itu.
      * Api buatan (world.fireAt) dibungkus: tile di sekitar pemain dianggap tidak terbakar.
      * Event server "Burned" (membunuh pemain di client) dinonaktifkan lewat getconnections kalau
        executor mendukung.
      Semua dilakukan di client. Server masih bisa punya aturan sendiri.
    Butuh executor dengan getgc dan debug.getupvalue (getconnections opsional).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local VERSION = "v0.18"
local GUI_NAME = "PeexHubsSuntopiaInfo"
local genv = (getgenv and getgenv()) or _G
local KEY = "PeexHubsSuntopia"

-- Eksekusi ulang: bersihkan instance lama (termasuk memulihkan patch God Mode)
if genv[KEY] and type(genv[KEY].destroy) == "function" then
    pcall(genv[KEY].destroy)
end
local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then
    old:Destroy()
end
local oldIntro = PlayerGui:FindFirstChild(GUI_NAME .. "Intro")
if oldIntro then
    oldIntro:Destroy() -- intro run sebelumnya jangan sampai dobel / nyangkut
end
local API = {}
genv[KEY] = API
print("[PeexHubs Suntopia] Memuat " .. VERSION .. "...")

local Conns = {}
local function Track(conn)
    Conns[#Conns + 1] = conn
    return conn
end

----------------------------------------------------------------------
-- AKSES DATA GAME
----------------------------------------------------------------------
local getgcFn = getgc or (debug and debug.getgc)
local getupvalueFn = (debug and debug.getupvalue) or getupvalue
local cache = {}

local function ScanGc(name, check)
    local cached = cache[name]
    if cached and check(cached) then
        return cached
    end
    if not getgcFn then
        return nil
    end
    for _, obj in ipairs(getgcFn(true)) do
        if type(obj) == "table" then
            local ok, valid = pcall(check, obj)
            if ok and valid then
                cache[name] = obj
                return obj
            end
        end
    end
    return nil
end

-- Mengembalikan daftar upvalue dan jumlahnya (upvalue nil tidak memutus daftar)
local function GetUpvalues(fn)
    local list, count = {}, 0
    if not getupvalueFn then
        return list, 0
    end
    for i = 1, 255 do
        local ok, value = pcall(getupvalueFn, fn, i)
        if not ok then
            break
        end
        list[i] = value
        count = i
    end
    return list, count
end

local function NumberUpvalues(fn)
    local list, count = GetUpvalues(fn)
    local nums = {}
    for i = 1, count do
        if type(list[i]) == "number" then
            table.insert(nums, list[i])
        end
    end
    return nums
end

-- Tabel world: dropOk + needsWay + call, dan w/h sudah terisi angka (world benar-benar sudah dimuat,
-- bukan cuma tabel kosong). Akses lewat t.x biasa (bukan cuma rawget) jaga-jaga kalau sebagian
-- field diwariskan lewat metatable.
local function FindWorld()
    local cached = cache.world
    if cached and type(rawget(cached, "w")) == "number" and type(rawget(cached, "h")) == "number" then
        return cached
    end
    if not getgcFn then
        return cached
    end
    local fallback = nil
    for _, obj in ipairs(getgcFn(true)) do
        if type(obj) == "table" then
            local ok, isWorld = pcall(function()
                return type(obj.dropOk) == "function"
                    and type(obj.needsWay) == "function"
                    and type(obj.call) == "function"
            end)
            if ok and isWorld then
                if type(rawget(obj, "w")) == "number" and type(rawget(obj, "h")) == "number" then
                    cache.world = obj
                    return obj
                end
                fallback = fallback or obj
            end
        end
    end
    if fallback then
        cache.world = fallback
    end
    return fallback
end

-- Tabel inventory UI: canDrop, onDrop, openDialog, say
local function FindInventory()
    return ScanGc("inventory", function(t)
        return type(rawget(t, "onDrop")) == "function" and type(rawget(t, "canDrop")) == "function"
    end)
end

-- Instance inventory lokal pemain (bukan UI-nya): slots + capacity + add/remove/count,
-- dan Fist (18) selalu ada di dalamnya -- penanda itu inventory pemain, bukan tabel lain.
local function FindLocalInventory()
    return ScanGc("localInventory", function(t)
        return type(rawget(t, "slots")) == "table"
            and type(rawget(t, "capacity")) == "number"
            and type(t.add) == "function"
            and type(t.remove) == "function"
            and type(t.count) == "function"
            and t:count(18) >= 1
    end)
end

-- Menu API game: gems(), wls(), growtokens(), playerLevel(userId)
local function FindApi()
    return ScanGc("api", function(t)
        return type(rawget(t, "gems")) == "function"
            and type(rawget(t, "wls")) == "function"
            and type(rawget(t, "playerLevel")) == "function"
    end)
end

local function Require(name)
    local ok, result = pcall(function()
        local shared = ReplicatedStorage:WaitForChild("Shared", 10)
        return require(shared:WaitForChild(name, 10))
    end)
    if ok and type(result) == "table" then
        return result
    end
    return nil
end

local Roles = Require("Roles")
local BitmapText = Require("BitmapText")
local ItemIcon = Require("ItemIcon")
local ItemDB = Require("ItemDB")
local Net = Require("Net")

-- Posisi hidup (x, y) harus masuk akal dibanding ukuran world, supaya upvalue yang kebetulan
-- berupa angka tapi BUKAN posisi (mis. konstanta lain) tidak keikut kepakai.
local function ValidPos(world, x, y)
    if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y then
        return false
    end
    local w, h = rawget(world, "w"), rawget(world, "h")
    if type(w) == "number" and type(h) == "number" then
        return x >= -1 and x <= w + 2 and y >= -2 and y <= h + 4
    end
    return true
end

-- Posisi hidup (x, y), tile, dan nama world
local function ReadPosition()
    local world = FindWorld()
    local x, y

    -- A) world.goTo: di Suntopia.lua fungsi ini menulis posisi hidup ke dua variabel yang SAMA
    -- dipakai ulang tiap frame di loop gerak pemain (bukan cuma dipakai sekali saat teleport),
    -- jadi upvalue-nya selalu mengikuti posisi terkini. Beberapa upvalue numerik lain (kecepatan,
    -- flag arah, dll) ikut ketangkap juga, jadi tiap PASANGAN angka yang bersebelahan diuji dulu
    -- terhadap ukuran world; pasangan pertama yang masuk akal dipakai.
    if world and type(world.goTo) == "function" then
        local nums = NumberUpvalues(world.goTo)
        for i = 1, #nums - 1 do
            if ValidPos(world, nums[i], nums[i + 1]) then
                x, y = nums[i], nums[i + 1]
                break
            end
        end
    end

    -- B) cadangan: salinan posisi di canDrop (x dan arah) dan onDrop (x, arah, y), dibaca
    -- berdasarkan nilai, lalu divalidasi dengan cara yang sama sebelum dipakai.
    if (type(x) ~= "number" or type(y) ~= "number") and world then
        local inv = FindInventory()
        if inv then
            local drop = NumberUpvalues(inv.canDrop)
            local facing, px = nil, nil
            for _, value in ipairs(drop) do
                if math.abs(value) == 1 and not facing then
                    facing = value
                else
                    px = px or value
                end
            end
            if px and facing then
                local rest = NumberUpvalues(inv.onDrop)
                local removedX, removedF = false, false
                local py = nil
                for _, value in ipairs(rest) do
                    if not removedX and value == px then
                        removedX = true
                    elseif not removedF and value == facing then
                        removedF = true
                    elseif py == nil then
                        py = value
                    end
                end
                if ValidPos(world, px, py) then
                    x, y = px, py
                end
            end
        end
    end

    if type(x) ~= "number" or type(y) ~= "number" then
        return nil, nil, world and tostring(world.name or "") or ""
    end
    local worldName = world and tostring(world.name or "") or ""
    return math.floor(x), math.floor(y - 0.475), worldName
end

-- Cari id item lewat nama (cadangan id kalau nama tidak ketemu -- jarang kepakai, hanya jaga-jaga)
local function ItemByName(name, fallback)
    if ItemDB then
        local lower = name:lower()
        for id, item in pairs(ItemDB) do
            if type(id) == "number" and type(item) == "table" and type(item.name) == "string"
                and item.name:lower() == lower then
                return id
            end
        end
    end
    return fallback
end

local function Commas(n)
    n = tonumber(n)
    if not n then
        return "-"
    end
    local formatted = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (formatted:gsub("^,", ""))
end

----------------------------------------------------------------------
-- DATA PEMAIN
----------------------------------------------------------------------
local server = { gems = nil, level = nil }
local fps = 60

Track(RunService.RenderStepped:Connect(function(dt)
    if dt > 0 then
        fps = fps + (1 / dt - fps) * 0.05
    end
end))

local function RefreshServer()
    local api = FindApi()
    if not api then
        return
    end
    local okGems, gems = pcall(api.gems)
    if okGems and type(gems) == "number" then
        server.gems = gems
    end
    local okLevel, level = pcall(api.playerLevel, Player.UserId)
    if okLevel and level ~= nil then
        if type(level) == "table" then
            level = level.level or level.lvl or level[1]
        end
        server.level = level
    end
end

local function Snapshot()
    local data = {}
    data.name = Player:GetAttribute("Nick") or Player.DisplayName or Player.Name
    if Roles then
        local okName, resolved = pcall(Roles.nameOf, Player)
        if okName and type(resolved) == "string" and resolved ~= "" then
            data.name = resolved
        end
        local okTitle, title = pcall(Roles.titleOf, Player.UserId)
        if okTitle and type(title) == "string" and title ~= "" then
            data.title = title
        end
    end
    local api = FindApi()
    if api then
        local okW, wl = pcall(api.wls)
        data.wl = okW and wl or nil
        local okG, gt = pcall(api.growtokens)
        data.gt = okG and gt or nil
    end
    data.level, data.gems = server.level, server.gems
    data.tx, data.ty, data.world = ReadPosition()
    pcall(function()
        data.ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
    end)
    data.fps = math.floor(fps + 0.5)
    data.verified = Player:GetAttribute("Verified") == true
    return data
end

----------------------------------------------------------------------
-- TAMPILAN (komponen game, layout landscape)
----------------------------------------------------------------------
local FILL = Color3.fromRGB(28, 44, 52)    -- slate (papan sign game)
local PANEL = Color3.fromRGB(20, 33, 40)   -- slate lebih gelap
local EDGE = Color3.fromRGB(170, 215, 226) -- teal muda (garis bubble chat game)
local GOLD = Color3.fromRGB(247, 190, 45)  -- emas (tombol dialog game)
local INK = Color3.fromRGB(44, 26, 12)     -- cokelat tua (teks di atas emas)
local GREEN = Color3.fromRGB(94, 200, 110)
local OFFC = Color3.fromRGB(70, 92, 102)
local ICON = 14
local TITLE_H = 28

local function New(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    return New("UICorner", { CornerRadius = UDim.new(0, radius) }, obj)
end

local function Stroke(obj, color, thickness)
    return New("UIStroke", { Color = color or EDGE, Thickness = thickness or 2 }, obj)
end

-- Teks piksel milik game; cadangan TextLabel biasa
local function MakeText(parent, size, z, fixedColor)
    if BitmapText then
        local ok, obj = pcall(BitmapText.new, parent, { size = size, zIndex = z })
        if ok and type(obj) == "table" and typeof(obj.frame) == "Instance" then
            if fixedColor then
                pcall(function()
                    obj.fixedColor = fixedColor
                end)
            end
            return {
                frame = obj.frame,
                set = function(text)
                    pcall(obj.set, obj, text)
                end,
                width = function()
                    return tonumber(obj.contentWidth) or 0
                end,
                height = function()
                    return tonumber(obj.height) or size
                end,
            }
        end
    end
    local label = New("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.Arcade,
        TextSize = math.max(12, math.floor(size * 0.8)),
        TextColor3 = fixedColor or Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        ZIndex = z,
    }, parent)
    return {
        frame = label,
        set = function(text)
            label.Text = (text:gsub("``", ""):gsub("`.", ""))
        end,
        width = function()
            return label.TextBounds.X
        end,
        height = function()
            return label.TextBounds.Y
        end,
    }
end

-- Gambar item asli game lewat ItemIcon
local function MakeIcon(parent, itemId, z, size)
    size = size or ICON
    if not ItemIcon or not itemId or not (ItemDB and ItemDB[itemId]) then
        return nil
    end
    local ok, obj = pcall(ItemIcon.new, parent, UDim2.fromOffset(size, size), z)
    if not ok or type(obj) ~= "table" or typeof(obj.frame) ~= "Instance" then
        return nil
    end
    pcall(ItemIcon.set, obj, itemId)
    return obj.frame
end

local function Label(name, value, color)
    return "`o" .. name .. "`` `" .. (color or "w") .. tostring(value) .. "``"
end

-- Item spike: cari di ItemDB (nama "spike" + flag deadly diutamakan, seed dihindari)
local function FindSpikeItem()
    if not ItemDB then
        return nil
    end
    local best, bestScore = nil, nil
    for id, item in pairs(ItemDB) do
        if type(id) == "number" and type(item) == "table" then
            local name = type(item.name) == "string" and item.name:lower() or ""
            local score = 0
            if name == "spike" or name == "spikes" or name == "death spike" then
                score = 100
            elseif name:find("spike", 1, true) then
                score = 50
            end
            if score > 0 then
                if item.deadly then
                    score += 30
                end
                if name:find("seed", 1, true) then
                    score -= 60
                end
                if bestScore == nil or score > bestScore or (score == bestScore and id < best) then
                    best, bestScore = id, score
                end
            end
        end
    end
    if not best then
        for id, item in pairs(ItemDB) do
            if type(id) == "number" and type(item) == "table" and item.deadly then
                if not best or id < best then
                    best = id
                end
            end
        end
    end
    return best
end

----------------------------------------------------------------------
-- GOD MODE
----------------------------------------------------------------------
local God = {
    on = false, token = 0, saved = {}, failed = 0, items = 0,
    laserOriginal = nil, laserWrapper = nil, fireOriginal = nil, fireWrapper = nil,
    burnConns = {}, tx = nil, ty = nil, note = "",
}

-- Tulis field ke tabel item; kalau read-only coba dibuka dulu
local function SetField(tbl, key, value)
    local ok = pcall(function()
        tbl[key] = value
    end)
    if ok then
        return true
    end
    ok = pcall(function()
        if setreadonly then
            setreadonly(tbl, false)
        end
        tbl[key] = value
    end)
    return ok
end

local function SetBurnedConnections(enabled)
    local list = {}
    local remotes = ReplicatedStorage:FindFirstChild("WorldRemotes")
    local event = remotes and remotes:FindFirstChild("Burned")
    if not event or not getconnections then
        return list
    end
    local ok, conns = pcall(getconnections, event.OnClientEvent)
    if ok and type(conns) == "table" then
        for _, conn in ipairs(conns) do
            local done = pcall(function()
                if enabled then
                    conn:Enable()
                else
                    conn:Disable()
                end
            end)
            if done then
                table.insert(list, conn)
            end
        end
    end
    return list
end

function God.Enable()
    if God.on then
        return true
    end
    local world = FindWorld()
    if not world or not ItemDB then
        God.note = "Data game belum siap (world / ItemDB)."
        return false
    end
    God.saved, God.failed = {}, 0
    local touched = {}
    for id, item in pairs(ItemDB) do
        if type(id) == "number" and type(item) == "table" then
            for _, flag in ipairs({ "deadly", "hurts" }) do
                local value = item[flag]
                if value then
                    if SetField(item, flag, false) then  -- false (bukan nil) supaya menimpa nilai warisan metatable
                        table.insert(God.saved, { item = item, flag = flag, value = value })
                        touched[id] = true
                    else
                        God.failed += 1
                    end
                end
            end
        end
    end
    God.items = 0
    for _ in pairs(touched) do
        God.items += 1
    end

    -- laser: cek kerusakan (argumen ke-4 = true) dianggap tidak kena
    if type(world.laserAt) == "function" then
        God.laserOriginal = world.laserAt
        God.laserWrapper = function(x, y, item, forDamage, ...)
            if forDamage == true then
                return nil, false
            end
            return God.laserOriginal(x, y, item, forDamage, ...)
        end
        pcall(function()
            world.laserAt = God.laserWrapper
        end)
    end

    -- api: tile di sekitar pemain dianggap tidak terbakar (visual api di tempat lain tetap)
    if type(world.fireAt) == "function" then
        God.fireOriginal = world.fireAt
        God.fireWrapper = function(x, y, ...)
            local tx, ty = God.tx, God.ty
            if tx and type(x) == "number" and type(y) == "number"
                and math.abs(x - tx) <= 1 and y >= ty - 1 and y <= ty + 1 then
                return false
            end
            return God.fireOriginal(x, y, ...)
        end
        pcall(function()
            world.fireAt = God.fireWrapper
        end)
    end

    God.burnConns = SetBurnedConnections(false)
    God.on = true
    God.token += 1
    local token = God.token
    task.spawn(function()
        while God.on and God.token == token do
            local tx, ty = ReadPosition()
            God.tx, God.ty = tx, ty
            task.wait(0.1)
        end
    end)
    God.note = string.format("%d item bahaya dikosongkan%s", God.items,
        God.failed > 0 and (", " .. God.failed .. " gagal (read-only)") or "")
    return true
end

function God.Disable()
    if not God.on then
        return true
    end
    God.on = false
    God.token += 1
    for _, entry in ipairs(God.saved) do
        SetField(entry.item, entry.flag, entry.value)
    end
    God.saved = {}
    local world = FindWorld()
    if world then
        pcall(function()
            if God.laserWrapper and world.laserAt == God.laserWrapper then
                world.laserAt = God.laserOriginal
            end
            if God.fireWrapper and world.fireAt == God.fireWrapper then
                world.fireAt = God.fireOriginal
            end
        end)
    end
    God.laserOriginal, God.laserWrapper, God.fireOriginal, God.fireWrapper = nil, nil, nil, nil
    SetBurnedConnections(true)
    God.burnConns = {}
    God.note = "Dimatikan, flag item dipulihkan."
    return true
end

----------------------------------------------------------------------
-- JENDELA (landscape ringkas: sidebar Info | MAIN)
----------------------------------------------------------------------
local gui = New("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    DisplayOrder = 44,
    IgnoreGuiInset = true,
}, PlayerGui)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(900, 500)
local WIN_W = math.clamp(math.floor(viewport.X - 120), 340, 404)
local WIN_H = math.clamp(math.floor(viewport.Y - 60), 190, 214)
local BODY_H = WIN_H - TITLE_H
local SIDE_W = 72
local CONTENT_X = SIDE_W + 16
local CONTENT_W = WIN_W - CONTENT_X - 8
local CONTENT_H = BODY_H - 16

local win = New("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WIN_W, WIN_H),
    BackgroundColor3 = FILL,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true,
}, gui)
Corner(win, 6)
Stroke(win, EDGE, 2)

-- Title bar
local titleBar = New("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, TITLE_H),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 2,
}, win)
local titleText = MakeText(titleBar, 16, 3)
titleText.set("`wPeexHubs`` `oSuntopia`` `w" .. VERSION .. "``")
titleText.frame.Position = UDim2.fromOffset(10, math.floor((TITLE_H - titleText.height()) / 2))

local function WinButton(text, rightOffset)
    local btn = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -rightOffset, 0.5, 0),
        Size = UDim2.fromOffset(22, 18),
        BackgroundColor3 = GOLD,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Text = text,
        TextColor3 = INK,
        Font = Enum.Font.Arcade,
        TextSize = 14,
        ZIndex = 4,
    }, titleBar)
    Corner(btn, 4)
    return btn
end
local closeBtn = WinButton("X", 6)
local minBtn = WinButton("-", 6 + 22 + 4)

-- Body (sidebar + halaman)
local body = New("Frame", {
    Name = "Body",
    Position = UDim2.fromOffset(0, TITLE_H),
    Size = UDim2.new(1, 0, 0, BODY_H),
    BackgroundTransparency = 1,
}, win)
New("Frame", {
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = EDGE, BackgroundTransparency = 0.55, BorderSizePixel = 0,
}, body)

local sidebar = New("Frame", {
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.fromOffset(SIDE_W, CONTENT_H),
    BackgroundTransparency = 1,
}, body)

local pages, tabButtons = {}, {}
local activeTab = "info"

local function SelectTab(id)
    activeTab = id
    for tabId, page in pairs(pages) do
        page.Visible = (tabId == id)
    end
    for tabId, btn in pairs(tabButtons) do
        local on = tabId == id
        btn.BackgroundColor3 = on and GOLD or PANEL
        btn.TextColor3 = on and INK or Color3.new(1, 1, 1)
    end
end

local TAB_DEFS = {
    { id = "info", label = "Info" },
    { id = "main", label = "MAIN" },
    { id = "farm", label = "FARM" },
    { id = "visual", label = "VISUAL" },
    { id = "name", label = "NAME" },
}
for index, def in ipairs(TAB_DEFS) do
    local btn = New("TextButton", {
        Position = UDim2.fromOffset(0, (index - 1) * 30),
        Size = UDim2.fromOffset(SIDE_W, 25),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = def.label,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Arcade,
        TextSize = 14,
    }, sidebar)
    Corner(btn, 4)
    Stroke(btn, EDGE, 1.5)
    btn.MouseButton1Click:Connect(function()
        SelectTab(def.id)
    end)
    tabButtons[def.id] = btn
end

local function MakePage(id)
    local page = New("Frame", {
        Name = id,
        Position = UDim2.fromOffset(CONTENT_X, 8),
        Size = UDim2.fromOffset(CONTENT_W, CONTENT_H),
        BackgroundTransparency = 1,
        Visible = false,
    }, body)
    pages[id] = page
    return page
end

----------------------------------------------------------------------
-- HALAMAN INFO
----------------------------------------------------------------------
local pageInfo = MakePage("info")

local portrait = New("ImageLabel", {
    Name = "Portrait",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Color3.fromRGB(16, 26, 31),
    BorderSizePixel = 0,
    ResampleMode = Enum.ResamplerMode.Pixelated,
    ZIndex = 2,
}, pageInfo)
Corner(portrait, 4)
Stroke(portrait, EDGE, 1.5)

task.spawn(function()
    local ok, image = pcall(Players.GetUserThumbnailAsync, Players, Player.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok and type(image) == "string" and portrait.Parent then
        portrait.Image = image
    end
end)

local nameText = MakeText(pageInfo, 16, 3)
local titleInfoText = MakeText(pageInfo, 12, 3)
New("Frame", {
    Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = EDGE, BackgroundTransparency = 0.55, BorderSizePixel = 0,
}, pageInfo)

local ROWS = {
    { key = "level" },
    { key = "gems", icon = ItemByName("Gems", 112) },
    { key = "wl", icon = ItemByName("World Lock", 242) },
    { key = "gt", icon = ItemByName("Grow Token", 1486) },
    { key = "world", icon = ItemByName("Main Door", 6) },
    { key = "tile", icon = ItemByName("Dirt", 2) },
    { key = "net" },
    { key = "verified" },
}
for _, row in ipairs(ROWS) do
    row.text = MakeText(pageInfo, 13, 3)
    if row.icon then
        row.iconFrame = MakeIcon(pageInfo, row.icon, 3)
    end
end

-- Tombol Detail (gaya tombol dialog game)
local detail = New("Frame", {
    Name = "Detail",
    Position = UDim2.fromOffset(0, 44 + 4 * 20 + 6),
    Size = UDim2.fromOffset(86, 24),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
}, pageInfo)
Corner(detail, 4)
local detailText = MakeText(detail, 15, 4, INK)
detailText.set("Detail")
detailText.frame.Position = UDim2.fromOffset(
    math.floor((86 - detailText.width()) / 2), math.floor((24 - detailText.height()) / 2))
local detailHit = New("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6,
}, detail)

local function PlaceInfo()
    local titleOn = titleInfoText.width() > 0
    local nameH = nameText.height()
    local titleH = titleOn and titleInfoText.height() or 0
    local top = math.floor((30 - (nameH + titleH + (titleOn and 1 or 0))) / 2)
    nameText.frame.Position = UDim2.fromOffset(36, top)
    titleInfoText.frame.Position = UDim2.fromOffset(36, top + nameH + 1)

    local colW = math.floor(CONTENT_W / 2)
    for index, row in ipairs(ROWS) do
        local col = index > 4 and 1 or 0
        local line = (index - 1) % 4
        local x = col * colW
        local y = 44 + line * 20
        if row.iconFrame then
            row.iconFrame.AnchorPoint = Vector2.new(0, 0.5)
            row.iconFrame.Position = UDim2.fromOffset(x, y + 8)
        end
        row.text.frame.Position = UDim2.fromOffset(x + ICON + 5, y + math.floor((16 - row.text.height()) / 2))
    end
end

local function RefreshInfo()
    local d = Snapshot()
    nameText.set("`w" .. tostring(d.name) .. "``")
    titleInfoText.set(d.title and ("`o" .. d.title .. "``") or "")
    local byKey = {
        level = Label("Level", d.level ~= nil and tostring(d.level) or "-"),
        gems = Label("Gems", Commas(d.gems)),
        wl = Label("WL", Commas(d.wl)),
        gt = Label("GT", Commas(d.gt)),
        world = Label("World", (d.world and d.world ~= "") and d.world or "-"),
        tile = Label("Tile", d.tx and string.format("%d,%d", d.tx, d.ty) or "-"),
        net = Label("Ping", d.ping and (d.ping .. "ms") or "-") .. " " .. Label("FPS", d.fps),
        verified = Label("Verified", d.verified and "Ya" or "Belum", d.verified and "2" or "4"),
    }
    for _, row in ipairs(ROWS) do
        row.text.set(byKey[row.key])
    end
    PlaceInfo()
end

----------------------------------------------------------------------
-- LONG PUNCH + LONG PLACE
-- Di Suntopia.lua, punchRange() (jarak pukul) dan buildRange() (jarak
-- pasang block / wrench) ada di tabel yang SAMA dengan onDrop/canDrop.
-- Isi aslinya: reach item dipakai + bonus + 2.5 (staff 200). Saklar di
-- MAIN mengganti fungsi itu sementara dengan math.max(range asli, slider)
-- -- tidak pernah menurunkan range asli. Server tetap validasi sendiri.
----------------------------------------------------------------------
local LongRange = {
    punchOn = false,
    placeOn = false,
    range = 8,
    punchOriginal = nil,
    buildOriginal = nil,
}

-- kalau versi panel lama ninggalin override punchRange, balikin dulu aslinya
if genv.__peexhubsSuntopiaOrigPunchRange then
    local inv0 = FindInventory()
    if inv0 then
        inv0.punchRange = genv.__peexhubsSuntopiaOrigPunchRange
    end
    genv.__peexhubsSuntopiaOrigPunchRange = nil
end

local function WrapRange(original)
    return function()
        local ok, base = pcall(original)
        if ok and type(base) == "number" then
            return math.max(base, LongRange.range)
        end
        return LongRange.range
    end
end

local function ApplyLongRange()
    local inv = FindInventory()
    if not inv then
        return false
    end
    if LongRange.punchOn then
        if type(inv.punchRange) == "function" and not LongRange.punchOriginal then
            LongRange.punchOriginal = inv.punchRange
        end
        if LongRange.punchOriginal then
            inv.punchRange = WrapRange(LongRange.punchOriginal)
        end
    elseif LongRange.punchOriginal then
        inv.punchRange = LongRange.punchOriginal
        LongRange.punchOriginal = nil
    end
    if LongRange.placeOn then
        if type(inv.buildRange) == "function" and not LongRange.buildOriginal then
            LongRange.buildOriginal = inv.buildRange
        end
        if LongRange.buildOriginal then
            inv.buildRange = WrapRange(LongRange.buildOriginal)
        end
    elseif LongRange.buildOriginal then
        inv.buildRange = LongRange.buildOriginal
        LongRange.buildOriginal = nil
    end
    return true
end

local function RestoreLongRange()
    LongRange.punchOn = false
    LongRange.placeOn = false
    ApplyLongRange()
end

----------------------------------------------------------------------
-- ANTIGRAVITY
-- Di Suntopia.lua, tiap frame gerakan pemain mengecek
-- world.jammerOn(4992) (generator antigravity): kalau true, gravitasi
-- x0.75, kecepatan jatuh maks 4, dan lompat bisa diulang di udara.
-- Saklar ini membungkus jammerOn khusus item 4992 supaya selalu true --
-- jadi yang jalan sistem antigravity game sendiri, bukan gravitasi custom.
----------------------------------------------------------------------
local AntiGrav = { on = false, original = nil }

local function SetAntiGrav(on)
    local world = FindWorld()
    if not world or type(world.jammerOn) ~= "function" then
        return false
    end
    if on then
        if not AntiGrav.original then
            AntiGrav.original = world.jammerOn
        end
        local orig = AntiGrav.original
        world.jammerOn = function(itemId, ...)
            if itemId == 4992 then
                return true
            end
            return orig(itemId, ...)
        end
        AntiGrav.on = true
    else
        if AntiGrav.original then
            world.jammerOn = AntiGrav.original
            AntiGrav.original = nil
        end
        AntiGrav.on = false
    end
    return true
end

----------------------------------------------------------------------
-- HALAMAN MAIN (fitur utama, tanpa penjelasan)
----------------------------------------------------------------------
local pageMain = MakePage("main")
local featurePainters = {}
local featureCount = 0

-- Satu baris fitur: ikon kecil + nama + saklar
local function AddFeature(name, itemId, isOn, setOn)
    local y = featureCount * 34
    featureCount += 1
    local row = New("Frame", {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.fromOffset(CONTENT_W, 30),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
    }, pageMain)
    Corner(row, 5)
    Stroke(row, EDGE, 1.5)

    local box = New("Frame", {
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = Color3.fromRGB(16, 26, 31),
        BorderSizePixel = 0,
    }, row)
    Corner(box, 4)
    local icon = MakeIcon(box, itemId, 3, 16)
    if icon then
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.Position = UDim2.fromScale(0.5, 0.5)
    end

    local label = MakeText(row, 15, 3)
    label.set("`w" .. name .. "``")
    label.frame.Position = UDim2.fromOffset(32, math.floor((30 - label.height()) / 2))

    local track = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(40, 18),
        BackgroundColor3 = OFFC,
        BorderSizePixel = 0,
    }, row)
    Corner(track, 9)
    Stroke(track, EDGE, 1.5)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, track)
    Corner(knob, 7)
    local hit = New("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6,
    }, track)

    local function Paint()
        local on = isOn()
        track.BackgroundColor3 = on and GREEN or OFFC
        knob.Position = on and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
    end
    hit.MouseButton1Click:Connect(function()
        setOn(not isOn())
        Paint()
    end)
    table.insert(featurePainters, Paint)
    Paint()
end

AddFeature("God Mode", FindSpikeItem(),
    function() return God.on end,
    function(on)
        if on then
            God.Enable()
        else
            God.Disable()
        end
    end)

AddFeature("Long Punch", ItemByName("Fist", 18),
    function() return LongRange.punchOn end,
    function(on)
        LongRange.punchOn = on
        ApplyLongRange()
        print("[PeexHubs Suntopia] Long Punch " .. (on and "ON" or "OFF")
            .. ", range " .. tostring(LongRange.range) .. " tile.")
    end)

AddFeature("Long Place", ItemByName("Dirt", 2),
    function() return LongRange.placeOn end,
    function(on)
        LongRange.placeOn = on
        ApplyLongRange()
        print("[PeexHubs Suntopia] Long Place " .. (on and "ON" or "OFF")
            .. ", range " .. tostring(LongRange.range) .. " tile.")
    end)

AddFeature("AntiGravity", 4992,
    function() return AntiGrav.on end,
    function(on)
        local ok = SetAntiGrav(on)
        if ok then
            print("[PeexHubs Suntopia] AntiGravity " .. (on and "ON" or "OFF") .. ".")
        else
            print("[PeexHubs Suntopia] AntiGravity gagal: world/jammerOn belum ketemu, masuk world dulu.")
        end
    end)

-- Satu slider Range bersama untuk Long Punch + Long Place
local function AddRangeSlider()
    local RANGE_MIN, RANGE_MAX = 3, 30
    local y = featureCount * 34
    featureCount += 1
    local row = New("Frame", {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.fromOffset(CONTENT_W, 30),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
    }, pageMain)
    Corner(row, 5)
    Stroke(row, EDGE, 1.5)

    local label = MakeText(row, 15, 3)
    label.set("`oRange``")
    label.frame.Position = UDim2.fromOffset(10, math.floor((30 - label.height()) / 2))

    local value = MakeText(row, 15, 3)
    local function PaintValue()
        value.set("`w" .. tostring(LongRange.range) .. " tile``")
        value.frame.Position = UDim2.fromOffset(CONTENT_W - 10 - value.width(),
            math.floor((30 - value.height()) / 2))
    end

    local trackX = 10 + label.width() + 10
    local trackW = math.max(70, CONTENT_W - trackX - 10 - 62)
    local track = New("Frame", {
        Position = UDim2.fromOffset(trackX, 10),
        Size = UDim2.fromOffset(trackW, 10),
        BackgroundColor3 = Color3.fromRGB(16, 26, 31),
        BorderSizePixel = 0,
    }, row)
    Corner(track, 5)
    Stroke(track, EDGE, 1)
    local fill = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = GOLD,
        BorderSizePixel = 0,
    }, track)
    Corner(fill, 5)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = GOLD,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, track)
    Corner(knob, 8)
    Stroke(knob, INK, 1)
    local hit = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 14),
        Position = UDim2.fromOffset(0, -7),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 6,
    }, track)

    local function Paint()
        local frac = (LongRange.range - RANGE_MIN) / (RANGE_MAX - RANGE_MIN)
        fill.Size = UDim2.fromScale(frac, 1)
        knob.Position = UDim2.fromScale(frac, 0.5)
        PaintValue()
    end

    local dragging = false
    local function SetFromInput(input)
        local trackPos = track.AbsolutePosition.X
        local width = track.AbsoluteSize.X
        if width <= 0 then
            return
        end
        local frac = math.clamp((input.Position.X - trackPos) / width, 0, 1)
        local newValue = math.floor(RANGE_MIN + frac * (RANGE_MAX - RANGE_MIN) + 0.5)
        if newValue ~= LongRange.range then
            LongRange.range = newValue
            Paint()
        end
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetFromInput(input)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            SetFromInput(input)
        end
    end))

    Paint()
end

AddRangeSlider()

local function PaintFeatures()
    for _, paint in ipairs(featurePainters) do
        paint()
    end
end

----------------------------------------------------------------------
-- HALAMAN FARM (auto farm, terpisah dari MAIN)
-- Box 6x6 di tengah posisi pemain: tap kotak merah jadi hijau = tile
-- itu yang di-farm. Siklus pakai sistem game (dibaca dari Suntopia.lua):
--   tile kosong          -> pasang item pilihan (Net.tile layer fg)
--   tile = item pilihan  -> pukul sampai hancur (pukulan = ItemDB.hits,
--                           animasi Net.act kind 1, hancur = Net.tile id 0)
--   habis hancur         -> jeda collect (drop keambil sendiri kalau
--                           dekat pemain, radius ~0.6 tile)
----------------------------------------------------------------------
local Farm = {
    on = false,
    token = 0,
    tiles = { ["1,0"] = true }, -- bawaan: 1 tile di kanan pemain
    itemId = nil,
    itemName = nil,
    itemCount = 0,
    delayBreak = 0.26,   -- cooldown pukul game
    delayPlace = 0.20,   -- cooldown pasang game
    delayCollect = 0.30,
    fails = {},
    failAt = {}, -- kapan tile terakhir gagal; dicoba lagi setelah 5 detik
    lastInvAt = 0,
}
local pageFarm = MakePage("farm")

local farmStatus = MakeText(pageFarm, 12, 3)
local function SetFarmStatus(text)
    farmStatus.set("`oStatus`` `w" .. text .. "``")
end

-- kiri: label + box 6x6
local gridLabel = MakeText(pageFarm, 13, 3)
gridLabel.set("`oTile farm`` `w(tap)``")
gridLabel.frame.Position = UDim2.fromOffset(0, 0)

local CELL, GAP = 17, 2
local gridCells = {}
local function PaintCell(dx, dy)
    local cell = gridCells[dx .. "," .. dy]
    if not cell then
        return
    end
    if dx == 0 and dy == 0 then
        cell.BackgroundColor3 = GOLD
    elseif Farm.tiles[dx .. "," .. dy] then
        cell.BackgroundColor3 = GREEN
    else
        cell.BackgroundColor3 = Color3.fromRGB(170, 60, 60)
    end
end

for row = 0, 5 do
    for col = 0, 5 do
        local dx, dy = col - 3, row - 3
        local cell = New("TextButton", {
            Position = UDim2.fromOffset(col * (CELL + GAP), 16 + row * (CELL + GAP)),
            Size = UDim2.fromOffset(CELL, CELL),
            BackgroundColor3 = Color3.fromRGB(170, 60, 60),
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = (dx == 0 and dy == 0) and "P" or "",
            TextColor3 = INK,
            Font = Enum.Font.Arcade,
            TextSize = 12,
        }, pageFarm)
        Corner(cell, 3)
        Stroke(cell, EDGE, 1)
        gridCells[dx .. "," .. dy] = cell
        if not (dx == 0 and dy == 0) then
            cell.MouseButton1Click:Connect(function()
                local key = dx .. "," .. dy
                Farm.tiles[key] = not Farm.tiles[key] or nil
                Farm.fails[key] = nil
                Farm.failAt[key] = nil
                PaintCell(dx, dy)
            end)
        end
        PaintCell(dx, dy)
    end
end

-- kanan: saklar Auto Farm, item, delay, status
local RIGHT_X = 6 * (CELL + GAP) + 8
local RIGHT_W = CONTENT_W - RIGHT_X

local farmRow = New("Frame", {
    Position = UDim2.fromOffset(RIGHT_X, 0),
    Size = UDim2.fromOffset(RIGHT_W, 28),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
}, pageFarm)
Corner(farmRow, 5)
Stroke(farmRow, EDGE, 1.5)
local farmLabel = MakeText(farmRow, 15, 3)
farmLabel.set("`wAuto Farm``")
farmLabel.frame.Position = UDim2.fromOffset(8, math.floor((28 - farmLabel.height()) / 2))
local farmTrack = New("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -6, 0.5, 0),
    Size = UDim2.fromOffset(40, 18),
    BackgroundColor3 = OFFC,
    BorderSizePixel = 0,
}, farmRow)
Corner(farmTrack, 9)
Stroke(farmTrack, EDGE, 1.5)
local farmKnob = New("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 2, 0.5, 0),
    Size = UDim2.fromOffset(14, 14),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
}, farmTrack)
Corner(farmKnob, 7)
local farmHit = New("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6,
}, farmTrack)
local function PaintFarmToggle()
    farmTrack.BackgroundColor3 = Farm.on and GREEN or OFFC
    farmKnob.Position = Farm.on and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
end

-- baris item terpilih + tombol Pilih
local itemRow = New("Frame", {
    Position = UDim2.fromOffset(RIGHT_X, 32),
    Size = UDim2.fromOffset(RIGHT_W, 28),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
}, pageFarm)
Corner(itemRow, 5)
Stroke(itemRow, EDGE, 1.5)
local itemBox = New("Frame", {
    Position = UDim2.fromOffset(3, 3),
    Size = UDim2.fromOffset(22, 22),
    BackgroundColor3 = Color3.fromRGB(16, 26, 31),
    BorderSizePixel = 0,
}, itemRow)
Corner(itemBox, 4)
local itemIconFrame = nil
local itemText = MakeText(itemRow, 13, 3)
local pickBtn = New("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -4, 0.5, 0),
    Size = UDim2.fromOffset(44, 20),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "Pilih",
    TextColor3 = INK,
    Font = Enum.Font.Arcade,
    TextSize = 13,
    ZIndex = 4,
}, itemRow)
Corner(pickBtn, 4)

local function PaintItemRow()
    if itemIconFrame then
        itemIconFrame:Destroy()
        itemIconFrame = nil
    end
    if Farm.itemId then
        itemIconFrame = MakeIcon(itemBox, Farm.itemId, 3, 16)
        if itemIconFrame then
            itemIconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
            itemIconFrame.Position = UDim2.fromScale(0.5, 0.5)
        end
        local name = Farm.itemName or ("#" .. tostring(Farm.itemId))
        if #name > 14 then
            name = name:sub(1, 14)
        end
        itemText.set("`w" .. name .. "`` `o" .. tostring(Farm.itemCount) .. "``")
    else
        itemText.set("`oBelum pilih item``")
    end
    itemText.frame.Position = UDim2.fromOffset(29, math.floor((28 - itemText.height()) / 2))
end

-- baris delay: label + [-] nilai [+]
local function AddDelayRow(y, label, get, set)
    local row = New("Frame", {
        Position = UDim2.fromOffset(RIGHT_X, y),
        Size = UDim2.fromOffset(RIGHT_W, 20),
        BackgroundTransparency = 1,
    }, pageFarm)
    local text = MakeText(row, 12, 3)
    text.set("`o" .. label .. "``")
    text.frame.Position = UDim2.fromOffset(0, math.floor((20 - text.height()) / 2))
    local value = MakeText(row, 12, 3)
    local function Paint()
        value.set("`w" .. string.format("%.2fs", get()) .. "``")
        value.frame.Position = UDim2.fromOffset(RIGHT_W - 22 - value.width() - 4,
            math.floor((20 - value.height()) / 2))
    end
    local function StepBtn(symbol, rightOffset, delta)
        local btn = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -rightOffset, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = GOLD,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Text = symbol,
            TextColor3 = INK,
            Font = Enum.Font.Arcade,
            TextSize = 14,
            ZIndex = 4,
        }, row)
        Corner(btn, 4)
        btn.MouseButton1Click:Connect(function()
            set(math.clamp(math.floor((get() + delta) * 100 + 0.5) / 100, 0, 2))
            Paint()
        end)
    end
    StepBtn("+", 0, 0.05)
    StepBtn("-", RIGHT_W - text.width() - 24, -0.05)
    Paint()
end

AddDelayRow(64, "Break", function() return Farm.delayBreak end,
    function(v) Farm.delayBreak = math.max(0.22, v) end)
AddDelayRow(86, "Place", function() return Farm.delayPlace end,
    function(v) Farm.delayPlace = math.max(0.15, v) end)
AddDelayRow(108, "Collect", function() return Farm.delayCollect end,
    function(v) Farm.delayCollect = v end)

farmStatus.frame.Position = UDim2.fromOffset(RIGHT_X, 132)
SetFarmStatus("mati")
PaintItemRow()
PaintFarmToggle()

-- pemilih item dari inventory pemain
local picker = New("Frame", {
    Name = "ItemPicker",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(CONTENT_W, CONTENT_H),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 20,
}, pageFarm)
Corner(picker, 5)
Stroke(picker, EDGE, 1.5)
local pickerTitle = MakeText(picker, 14, 21)
pickerTitle.set("`oPilih item dari inventory``")
pickerTitle.frame.Position = UDim2.fromOffset(8, 4)
local pickerClose = New("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -4, 0, 3),
    Size = UDim2.fromOffset(20, 18),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "X",
    TextColor3 = INK,
    Font = Enum.Font.Arcade,
    TextSize = 13,
    ZIndex = 22,
}, picker)
Corner(pickerClose, 4)
local pickerScroll = New("ScrollingFrame", {
    Position = UDim2.fromOffset(4, 24),
    Size = UDim2.fromOffset(CONTENT_W - 8, CONTENT_H - 28),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0),
    ZIndex = 21,
}, picker)
pickerClose.MouseButton1Click:Connect(function()
    picker.Visible = false
end)

local function ReadInventoryItems()
    -- daftar item pemain dari server: Net.call("GetInventory") -> { slots = {{id, count}, ...} }
    local items = {}
    if not Net or type(Net.call) ~= "function" then
        return items
    end
    local ok, result = pcall(Net.call, "GetInventory")
    if not ok or type(result) ~= "table" or type(result.slots) ~= "table" then
        return items
    end
    local counts = {}
    for _, slot in ipairs(result.slots) do
        local id, n
        if type(slot) == "table" then
            id = slot[1] or slot.id
            n = slot[2] or slot.n or slot.count
        end
        if type(id) == "number" and type(n) == "number" and n > 0 then
            counts[id] = (counts[id] or 0) + n
        end
    end
    for id, n in pairs(counts) do
        local item = ItemDB and ItemDB[id]
        -- hanya yang bisa dipasang: block (kind kosong) atau seed; bukan fist/wrench/gems
        if item and id ~= 18 and id ~= 32 and id ~= 112
            and (item.kind == nil or item.kind == "seed") then
            table.insert(items, { id = id, n = n, name = item.name or ("#" .. id) })
        end
    end
    table.sort(items, function(a, b)
        return a.n > b.n
    end)
    return items, counts
end

local function RefreshPicker()
    for _, child in ipairs(pickerScroll:GetChildren()) do
        child:Destroy()
    end
    local loading = MakeText(pickerScroll, 13, 21)
    loading.set("`oMemuat inventory...``")
    loading.frame.Position = UDim2.fromOffset(6, 6)
    task.spawn(function()
        local items = ReadInventoryItems()
        if not picker.Parent then
            return
        end
        for _, child in ipairs(pickerScroll:GetChildren()) do
            child:Destroy()
        end
        if #items == 0 then
            local empty = MakeText(pickerScroll, 13, 21)
            empty.set("`4Tidak ada item yang bisa dipasang``")
            empty.frame.Position = UDim2.fromOffset(6, 6)
            pickerScroll.CanvasSize = UDim2.fromOffset(0, 30)
            return
        end
        local cols = math.max(1, math.floor((CONTENT_W - 16) / 48))
        for index, entry in ipairs(items) do
            local col = (index - 1) % cols
            local row = math.floor((index - 1) / cols)
            local cell = New("TextButton", {
                Position = UDim2.fromOffset(col * 48, row * 48),
                Size = UDim2.fromOffset(44, 44),
                BackgroundColor3 = FILL,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 21,
            }, pickerScroll)
            Corner(cell, 4)
            Stroke(cell, entry.id == Farm.itemId and GOLD or EDGE, entry.id == Farm.itemId and 2.5 or 1)
            local icon = MakeIcon(cell, entry.id, 22, 26)
            if icon then
                icon.AnchorPoint = Vector2.new(0.5, 0)
                icon.Position = UDim2.new(0.5, 0, 0, 2)
            end
            local count = MakeText(cell, 11, 22)
            count.set("`w" .. tostring(entry.n) .. "``")
            count.frame.AnchorPoint = Vector2.new(0.5, 1)
            count.frame.Position = UDim2.new(0.5, 0, 1, -1)
            cell.MouseButton1Click:Connect(function()
                Farm.itemId = entry.id
                Farm.itemName = entry.name
                Farm.itemCount = entry.n
                Farm.fails = {}
                Farm.failAt = {}
                PaintItemRow()
                picker.Visible = false
                print("[PeexHubs Suntopia] Auto Farm item: " .. entry.name
                    .. " (" .. tostring(entry.n) .. ")")
            end)
        end
        local rows = math.ceil(#items / cols)
        pickerScroll.CanvasSize = UDim2.fromOffset(0, rows * 48)
    end)
end

pickBtn.MouseButton1Click:Connect(function()
    picker.Visible = true
    RefreshPicker()
end)

----------------------------------------------------------------------
-- MESIN AUTO FARM
----------------------------------------------------------------------
local function FarmTileId(world, x, y)
    if not world or type(world.fg) ~= "table" then
        return nil
    end
    local row = world.fg[y]
    if type(row) ~= "table" then
        return nil
    end
    return row[x] or 0
end

-- Posisi float pemain dari upvalue world.goTo (pasangan angka valid pertama,
-- sama seperti ReadPosition tapi tanpa dibulatkan ke tile)
local function ReadPositionFloat()
    local world = FindWorld()
    if world and type(world.goTo) == "function" then
        local nums = NumberUpvalues(world.goTo)
        for i = 1, #nums - 1 do
            if ValidPos(world, nums[i], nums[i + 1]) then
                return nums[i], nums[i + 1]
            end
        end
    end
    return nil, nil
end

-- Modul Others game: sendHit(x, y) dipanggil client asli tiap pukulan tile
local function FindOthers()
    return ScanGc("others", function(t)
        return type(rawget(t, "sendHit")) == "function"
    end)
end

local function FarmSendTile(x, y, id)
    if not Net or not Net.tile or type(Net.tile.send) ~= "function" then
        return false
    end
    local ok = pcall(function()
        -- client asli (setTile) mengirim PlayerPos dulu sebelum Net.tile;
        -- server bisa menolak tile kalau posisi terakhirnya basi
        local remotes = ReplicatedStorage:FindFirstChild("WorldRemotes")
        local playerPos = remotes and remotes:FindFirstChild("PlayerPos")
        local px, py = ReadPositionFloat()
        if playerPos and px and py then
            playerPos:FireServer(px, py, 0, 0, 3, math.floor(os.clock() * 1000) % 65535)
        end
        Net.tile.send({ layer = 1, x = x, y = y, id = id, flip = false })
        if Net.flush then
            Net.flush()
        end
    end)
    return ok
end

local function FarmBreak(x, y, id)
    local item = ItemDB and ItemDB[id]
    if not item or item.lock or item.area then
        return false
    end
    local hits = item.kind == "seed" and 20 or item.hits
    if type(hits) ~= "number" or hits <= 0 then
        return false -- tidak bisa dihancurkan (bedrock dll)
    end
    local power = 1
    local inv = FindInventory()
    if inv and type(inv.handPower) == "function" then
        local ok, value = pcall(inv.handPower)
        if ok and type(value) == "number" and value > 0 then
            power = value
        end
    end
    local punches = math.max(1, math.ceil(hits / power))
    for _ = 1, punches do
        if not Farm.on then
            return false
        end
        local others = FindOthers()
        if others then
            pcall(others.sendHit, x, y)
        elseif Net and Net.act and type(Net.act.send) == "function" then
            pcall(Net.act.send, { kind = 1, x = x + 0.5, y = y + 0.5 })
        end
        task.wait(Farm.delayBreak)
    end
    if not Farm.on then
        return false
    end
    return FarmSendTile(x, y, 0)
end

-- Auto collect pakai sistem collect game: daftar drop dicari dari upvalue
-- dropArrived, lalu drop di sekitar pemain diambil lewat jalur takeDrop game
-- (PlayerPos dulu, lalu ask "take" -> "took"). Drop hasil break sendiri
-- biasanya tidak terambil selama pemain diam (belum "armed"), makanya perlu ini.
local dropsCache = nil
local function FindDrops()
    if dropsCache then
        return dropsCache
    end
    local world = FindWorld()
    if not world or type(world.dropArrived) ~= "function" then
        return nil
    end
    for _, value in ipairs(GetUpvalues(world.dropArrived)) do
        if type(value) == "table" then
            local first = value[1]
            if type(first) == "table" and first.uid ~= nil and type(first.x) == "number" then
                dropsCache = value
                return dropsCache
            end
        end
    end
    return nil
end

local function FarmCollect()
    local world = FindWorld()
    local drops = FindDrops()
    local px, py = ReadPositionFloat()
    if not world or not drops or not px or type(world.ask) ~= "function" then
        return
    end
    local localInv = FindLocalInventory()
    for _, drop in ipairs(drops) do
        if not Farm.on then
            return
        end
        if type(drop) == "table" and drop.uid ~= nil and type(drop.x) == "number"
            and type(drop.y) == "number" and not drop.display and not drop.taking
            and math.abs(drop.x - px) <= 3.5 and math.abs(drop.y - py) <= 3.5 then
            drop.armed = true
            local want = drop.n or 0
            if drop.id ~= 112 and localInv and type(localInv.room) == "function" then
                local ok, room = pcall(localInv.room, localInv, drop.id)
                if ok and type(room) == "number" then
                    want = math.min(want, room)
                end
            end
            if want > 0 then
                drop.taking = true
                local remotes = ReplicatedStorage:FindFirstChild("WorldRemotes")
                local playerPos = remotes and remotes:FindFirstChild("PlayerPos")
                if playerPos then
                    pcall(function()
                        playerPos:FireServer(px, py, 0, 0, 3,
                            math.floor(os.clock() * 1000) % 65535)
                    end)
                end
                local ok, reply = pcall(world.ask, "take", "took",
                    { uid = drop.uid, want = math.floor(want) })
                drop.taking = false
                if ok and type(reply) == "table" and type(reply.got) == "number"
                    and reply.got > 0 and drop.id ~= 112 and localInv
                    and type(localInv.add) == "function" then
                    pcall(localInv.add, localInv, drop.id, reply.got)
                end
            end
        end
    end
end

local function FarmNoteFail(key)
    Farm.fails[key] = (Farm.fails[key] or 0) + 1
    Farm.failAt[key] = os.clock()
    Farm.failStreak = (Farm.failStreak or 0) + 1
    if Farm.failStreak >= 8 and Farm.on then
        -- server menolak terus: berhenti sendiri daripada dicoba sampai ke-kick
        Farm.on = false
        Farm.token += 1
        PaintFarmToggle()
        SetFarmStatus("berhenti: server nolak terus")
        print("[PeexHubs Suntopia] Auto Farm berhenti: 8x ditolak server berturut-turut.")
    end
end

local function FarmClearFail(key)
    Farm.fails[key] = nil
    Farm.failAt[key] = nil
    Farm.failStreak = 0
end

-- true kalau tile ini sedang diistirahatkan setelah 3x gagal (coba lagi 5 detik kemudian)
local function FarmResting(key)
    if (Farm.fails[key] or 0) < 3 then
        return false
    end
    if os.clock() - (Farm.failAt[key] or 0) >= 5 then
        FarmClearFail(key)
        return false
    end
    return true
end

local function SetFarm(on)
    if on then
        if not Farm.itemId then
            SetFarmStatus("pilih item dulu")
            return
        end
        local anyTile = false
        for _ in pairs(Farm.tiles) do
            anyTile = true
            break
        end
        if not anyTile then
            SetFarmStatus("tap tile hijau dulu")
            return
        end
        if not Net or not Net.tile then
            SetFarmStatus("Net game tidak ketemu")
            return
        end
    end
    Farm.on = on
    Farm.token += 1
    Farm.fails = {}
    Farm.failAt = {}
    Farm.failStreak = 0
    Farm.lastInvAt = 0
    PaintFarmToggle()
    if not on then
        SetFarmStatus("mati")
        return
    end
    local token = Farm.token
    SetFarmStatus("jalan...")
    print("[PeexHubs Suntopia] Auto Farm ON, item " .. tostring(Farm.itemName) .. ".")
    task.spawn(function()
        while Farm.on and Farm.token == token do
            local world = FindWorld()
            local tx, ty = ReadPosition()
            if not world or not tx then
                SetFarmStatus("nunggu world...")
                task.wait(0.5)
            else
                -- segarkan jumlah item dari server maks 1x/5 detik (bukan tiap siklus,
                -- siklus idle bisa 3x/detik dan GetInventory itu panggilan ke server)
                if os.clock() - Farm.lastInvAt >= 5 then
                    Farm.lastInvAt = os.clock()
                    local _, counts = ReadInventoryItems()
                    if counts and Farm.itemId then
                        local fresh = counts[Farm.itemId] or 0
                        if fresh ~= Farm.itemCount then
                            Farm.itemCount = fresh
                            PaintItemRow()
                        end
                    end
                end
                local inv = FindInventory()
                local punchRange, buildRange = 2.5, 2.5
                if inv then
                    local okP, valueP = pcall(inv.punchRange)
                    if okP and type(valueP) == "number" then
                        punchRange = valueP
                    end
                    local okB, valueB = pcall(inv.buildRange)
                    if okB and type(valueB) == "number" then
                        buildRange = valueB
                    end
                end
                local acted = false
                for key in pairs(Farm.tiles) do
                    if not Farm.on or Farm.token ~= token then
                        break
                    end
                    local dx, dy = key:match("^(-?%d+),(-?%d+)$")
                    dx, dy = tonumber(dx), tonumber(dy)
                    if dx and not FarmResting(key) then
                        local px, py = ReadPosition()
                        px, py = px or tx, py or ty
                        local x, y = px + dx, py + dy
                        local id = FarmTileId(world, x, y)
                        if id ~= nil and id ~= 0 and id == Farm.itemId then
                            if math.abs(dx) <= punchRange and math.abs(dy) <= punchRange then
                                acted = true
                                SetFarmStatus("break " .. tostring(Farm.itemName))
                                if FarmBreak(x, y, id) then
                                    task.wait(Farm.delayCollect)
                                    pcall(FarmCollect)
                                    if FarmTileId(world, x, y) == id then
                                        FarmNoteFail(key)
                                    else
                                        FarmClearFail(key)
                                    end
                                end
                            else
                                SetFarmStatus("tile di luar range")
                            end
                        elseif id == 0 then
                            local farmItem = ItemDB and Farm.itemId and ItemDB[Farm.itemId]
                            local seedNoGround = false
                            if farmItem and farmItem.kind == "seed" then
                                -- game: seed hanya bisa dipasang di atas tile solid/platform
                                local belowId = FarmTileId(world, x, y + 1)
                                local below = belowId and belowId ~= 0 and ItemDB and ItemDB[belowId]
                                seedNoGround = not (below and (below.solid or below.platform))
                            end
                            if seedNoGround then
                                SetFarmStatus("seed butuh tanah di bawah")
                            elseif Farm.itemCount > 0 then
                                if math.abs(dx) <= buildRange and math.abs(dy) <= buildRange then
                                    acted = true
                                    SetFarmStatus("place " .. tostring(Farm.itemName))
                                    local localInv = FindLocalInventory()
                                    if localInv and localInv.selected ~= Farm.itemId
                                        and type(localInv.select) == "function" then
                                        pcall(localInv.select, localInv, Farm.itemId)
                                    end
                                    if FarmSendTile(x, y, Farm.itemId) then
                                        Farm.itemCount = math.max(0, Farm.itemCount - 1)
                                        PaintItemRow()
                                    end
                                    task.wait(Farm.delayPlace)
                                    if FarmTileId(world, x, y) == 0 then
                                        FarmNoteFail(key)
                                    else
                                        FarmClearFail(key)
                                    end
                                else
                                    SetFarmStatus("tile di luar range")
                                end
                            else
                                SetFarmStatus("item habis")
                            end
                        elseif id ~= nil then
                            SetFarmStatus("tile keisi item lain")
                        end
                    end
                end
                if not acted then
                    pcall(FarmCollect)
                    task.wait(math.max(0.5, Farm.delayCollect))
                end
            end
        end
    end)
end

farmHit.MouseButton1Click:Connect(function()
    SetFarm(not Farm.on)
end)


----------------------------------------------------------------------
-- HALAMAN VISUAL (visual item, terpisah dari MAIN)
-- Cari SEMUA item di ItemDB (block, seed, baju, consumable, tool, dll),
-- tap itemnya, isi jumlah, tekan "+ Masuk" -> item masuk ke inventory
-- lokal pemain (instance Inventory yang sama yang dipakai game:
-- slots/capacity/:add/:count, dicari lewat getgc, penanda count(18)>=1
-- karena Fist selalu ada).
-- INI VISUAL SAJA: server tidak tahu item ini. InventorySync dari server
-- akan menghapus kelebihan lokal (di Suntopia.lua handler InventorySync
-- me-remove slot yang jumlahnya di atas data server, kecuali kind
-- "tool"), jadi item visual hilang saat inventory berubah beneran
-- (ambil drop, drop, pasang, dll) atau rejoin. Tidak bisa di-drop /
-- di-trade / dipasang beneran.
----------------------------------------------------------------------
local pageVisual = MakePage("visual")

local Visual = {
    index = nil,       -- { {id, name, lower, kind}, ... } urut nama
    filter = nil,      -- nil=semua, "block", "seed", "cloth", "item", "tool"
    selected = nil,    -- entry terpilih
    searchToken = 0,
    saved = {},        -- id -> jumlah visual (anti hilang + tersimpan sesi)
    wornSaved = {},    -- slot -> id baju visual yang sedang dipakai
}

local KIND_LABEL = {
    seed = "Seed", cloth = "Baju", consumable = "Consumable",
    misc = "Item", tool = "Tool", plant = "Plant", build = "Build",
}
local function KindLabel(kind)
    if kind == nil then
        return "Block"
    end
    return KIND_LABEL[kind] or tostring(kind)
end

local function BuildVisualIndex()
    local index = {}
    if ItemDB then
        for id, item in pairs(ItemDB) do
            if type(id) == "number" and type(item) == "table"
                and type(item.name) == "string" and item.name ~= "" then
                table.insert(index, {
                    id = id, name = item.name,
                    lower = item.name:lower(), kind = item.kind,
                })
            end
        end
    end
    table.sort(index, function(a, b)
        if a.lower ~= b.lower then
            return a.lower < b.lower
        end
        return a.id < b.id
    end)
    Visual.index = index
    return index
end

local function KindMatches(entry)
    local filter = Visual.filter
    if filter == nil then
        return true
    elseif filter == "block" then
        return entry.kind == nil
    elseif filter == "item" then
        return entry.kind ~= nil and entry.kind ~= "seed"
            and entry.kind ~= "cloth" and entry.kind ~= "tool"
    end
    return entry.kind == filter
end

-- kotak pencarian
local searchBox = New("TextBox", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(CONTENT_W - 30, 22),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "Cari nama item...",
    PlaceholderColor3 = OFFC,
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Arcade,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 3,
}, pageVisual)
Corner(searchBox, 4)
Stroke(searchBox, EDGE, 1.5)
local searchClear = New("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.fromOffset(26, 22),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "X",
    TextColor3 = INK,
    Font = Enum.Font.Arcade,
    TextSize = 13,
    ZIndex = 3,
}, pageVisual)
Corner(searchClear, 4)

-- chip kategori
local CHIPS = {
    { label = "Semua", filter = nil, w = 42 },
    { label = "Block", filter = "block", w = 38 },
    { label = "Seed", filter = "seed", w = 34 },
    { label = "Baju", filter = "cloth", w = 34 },
    { label = "Item", filter = "item", w = 34 },
    { label = "Tool", filter = "tool", w = 34 },
}
local chipButtons = {}
local chipX = 0
for _, chip in ipairs(CHIPS) do
    local btn = New("TextButton", {
        Position = UDim2.fromOffset(chipX, 25),
        Size = UDim2.fromOffset(chip.w, 16),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = chip.label,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.Arcade,
        TextSize = 11,
        ZIndex = 3,
    }, pageVisual)
    Corner(btn, 4)
    Stroke(btn, EDGE, 1)
    chipButtons[chip] = btn
    chipX += chip.w + 4
end
local function PaintChips()
    for chip, btn in pairs(chipButtons) do
        local on = Visual.filter == chip.filter
        btn.BackgroundColor3 = on and GOLD or PANEL
        btn.TextColor3 = on and INK or Color3.new(1, 1, 1)
    end
end

-- daftar hasil
local visualScroll = New("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 44),
    Size = UDim2.fromOffset(CONTENT_W, CONTENT_H - 44 - 42),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0),
    ZIndex = 3,
}, pageVisual)

local visualStatus = MakeText(pageVisual, 11, 3)
visualStatus.frame.Position = UDim2.fromOffset(0, CONTENT_H - 40)
local function SetVisualStatus(text)
    visualStatus.set("`o" .. text .. "``")
end

----------------------------------------------------------------------
-- SESI VISUAL ITEM (anti hilang + tersimpan per pemain)
-- InventorySync dari server menghapus kelebihan lokal, jadi visual item
-- dicatat di Visual.saved (id -> jumlah visual) lalu dipulihkan lagi
-- tiap inventory berubah: jumlah lokal dibandingkan data server
-- (GetInventory), kekurangannya ditambah balik. Daftar visual disimpan
-- ke file executor per UserId, jadi rejoin / run ulang script itemnya
-- balik sendiri. Tetap visual: server tidak pernah tahu item ini.
----------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
local VISUAL_FILE = "PeexHubsSuntopia_visual_" .. tostring(Player.UserId) .. ".json"
local healState = { connectedInv = nil, token = 0, lastCheck = 0, running = false, retries = 0 }

local function SaveVisualSession()
    if not writefile then
        return false
    end
    local data = {}
    for id, qty in pairs(Visual.saved) do
        if qty > 0 then
            data[tostring(id)] = qty
        end
    end
    local ok = pcall(function()
        writefile(VISUAL_FILE, HttpService:JSONEncode(data))
    end)
    return ok
end

local function LoadVisualSession()
    Visual.saved = {}
    if not readfile or not isfile then
        return 0
    end
    local ok, content = pcall(function()
        if isfile(VISUAL_FILE) then
            return readfile(VISUAL_FILE)
        end
        return nil
    end)
    if not ok or type(content) ~= "string" or content == "" then
        return 0
    end
    local okDecode, data = pcall(function()
        return HttpService:JSONDecode(content)
    end)
    if not okDecode or type(data) ~= "table" then
        return 0
    end
    local total = 0
    for key, qty in pairs(data) do
        local id = tonumber(key)
        qty = math.floor(tonumber(qty) or 0)
        if id and qty > 0 and ItemDB and ItemDB[id] then
            Visual.saved[id] = qty
            total += 1
        end
    end
    return total
end

local function HasSavedVisual()
    for _, qty in pairs(Visual.saved) do
        if qty > 0 then
            return true
        end
    end
    return false
end

-- Pulihkan visual item yang baru dihapus InventorySync / belum masuk sesi ini.
-- Mengembalikan true kalau semua visual sudah utuh, false kalau masih ada
-- kekurangan / cek server gagal (biar pemanggil bisa coba lagi).
local function HealVisual()
    if not HasSavedVisual() then
        return true
    end
    if healState.running then
        return false
    end
    local inv = FindLocalInventory()
    if not inv then
        return false
    end
    healState.running = true
    healState.lastCheck = os.clock()
    local _, counts = ReadInventoryItems()
    local complete = counts ~= nil -- nil = GetInventory gagal, jangan nebak jumlah server
    if counts then
        local addedAny = false
        for id, qty in pairs(Visual.saved) do
            if qty > 0 then
                local expected = (counts[id] or 0) + qty
                local okCount, localCount = pcall(inv.count, inv, id)
                if not okCount or type(localCount) ~= "number" then
                    complete = false
                elseif localCount < expected then
                    local deficit = expected - localCount
                    if type(inv.room) == "function" then
                        local okRoom, room = pcall(inv.room, inv, id)
                        if okRoom and type(room) == "number" then
                            deficit = math.min(deficit, math.max(0, math.floor(room)))
                        end
                    end
                    if deficit > 0 then
                        if pcall(inv.add, inv, id, deficit) then
                            addedAny = true
                        else
                            complete = false
                        end
                    end
                    if deficit < expected - localCount then
                        complete = false -- inventory penuh, sisanya belum masuk
                    end
                end
            end
        end
        -- hanya fire kalau benar-benar nambah, biar tidak muter heal->changed->heal
        if addedAny and inv.changed then
            pcall(function()
                inv.changed:Fire()
            end)
        end
    end
    healState.running = false
    return complete
end

local QueueHeal -- diisi di bawah, dipakai ScheduleHeal + coba-ulang

local function ScheduleHeal()
    if not HasSavedVisual() then
        return
    end
    healState.retries = 0
    QueueHeal()
end

QueueHeal = function()
    healState.token += 1
    local token = healState.token
    -- debounce + batasi cek server maks 1x/1.5 detik; coba-ulang jeda 2 detik
    local wait = math.max(0.4, 1.5 - (os.clock() - healState.lastCheck))
    if healState.retries > 0 then
        wait = math.max(wait, 2)
    end
    task.delay(wait, function()
        if healState.token ~= token or not pageVisual.Parent then
            return
        end
        if not HealVisual() and HasSavedVisual() and healState.retries < 5 then
            healState.retries += 1
            QueueHeal()
        end
    end)
end

local function HookHeal(inv)
    if healState.connectedInv == inv then
        return
    end
    healState.connectedInv = inv
    if inv.changed and inv.changed.Event then
        Track(inv.changed.Event:Connect(function()
            ScheduleHeal()
        end))
    end
end

-- bar bawah: item terpilih + jumlah + tombol masuk
local selBox = New("Frame", {
    Position = UDim2.fromOffset(0, CONTENT_H - 28),
    Size = UDim2.fromOffset(24, 24),
    BackgroundColor3 = Color3.fromRGB(16, 26, 31),
    BorderSizePixel = 0,
    ZIndex = 3,
}, pageVisual)
Corner(selBox, 4)
Stroke(selBox, EDGE, 1)
local selIconFrame = nil
local selText = MakeText(pageVisual, 12, 3)
local qtyBox = New("TextBox", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -62, 0, CONTENT_H - 28),
    Size = UDim2.fromOffset(44, 24),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    Text = "1",
    PlaceholderText = "Jml",
    PlaceholderColor3 = OFFC,
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Arcade,
    TextSize = 14,
    ClearTextOnFocus = true,
    ZIndex = 3,
}, pageVisual)
Corner(qtyBox, 4)
Stroke(qtyBox, EDGE, 1.5)
local addBtn = New("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, CONTENT_H - 28),
    Size = UDim2.fromOffset(58, 24),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "+ Masuk",
    TextColor3 = INK,
    Font = Enum.Font.Arcade,
    TextSize = 13,
    ZIndex = 3,
}, pageVisual)
Corner(addBtn, 4)
local resetBtn = New("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, CONTENT_H - 41),
    Size = UDim2.fromOffset(44, 14),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    AutoButtonColor = true,
    Text = "Reset",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Arcade,
    TextSize = 11,
    ZIndex = 3,
}, pageVisual)
Corner(resetBtn, 4)
Stroke(resetBtn, EDGE, 1)

local function PaintSelected()
    if selIconFrame then
        selIconFrame:Destroy()
        selIconFrame = nil
    end
    if Visual.selected then
        selIconFrame = MakeIcon(selBox, Visual.selected.id, 4, 18)
        if selIconFrame then
            selIconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
            selIconFrame.Position = UDim2.fromScale(0.5, 0.5)
        end
        local name = Visual.selected.name
        if #name > 18 then
            name = name:sub(1, 18)
        end
        selText.set("`w" .. name .. "``")
    else
        selText.set("`oTap item dulu``")
    end
    selText.frame.Position = UDim2.fromOffset(28, CONTENT_H - 28 + math.floor((24 - selText.height()) / 2))
end

local MAX_ROWS = 80
local function RefreshVisual()
    local index = Visual.index
    if not index or #index == 0 then
        index = BuildVisualIndex()
    end
    local query = searchBox.Text:lower():match("^%s*(.-)%s*$") or ""
    local prefix, contains = {}, {}
    for _, entry in ipairs(index) do
        if KindMatches(entry) then
            if query == "" then
                table.insert(contains, entry)
            elseif entry.lower:sub(1, #query) == query then
                table.insert(prefix, entry)
            elseif entry.lower:find(query, 1, true) then
                table.insert(contains, entry)
            end
        end
    end
    local total = #prefix + #contains
    for _, child in ipairs(visualScroll:GetChildren()) do
        child:Destroy()
    end
    visualScroll.CanvasPosition = Vector2.new(0, 0)
    local shown = 0
    local function AddRow(entry)
        if shown >= MAX_ROWS then
            return
        end
        local row = New("TextButton", {
            Position = UDim2.fromOffset(0, shown * 25),
            Size = UDim2.fromOffset(CONTENT_W - 6, 23),
            BackgroundColor3 = PANEL,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 3,
        }, visualScroll)
        Corner(row, 4)
        local isSel = Visual.selected and Visual.selected.id == entry.id
        Stroke(row, isSel and GOLD or EDGE, isSel and 2.5 or 1)
        local icon = MakeIcon(row, entry.id, 4, 18)
        if icon then
            icon.AnchorPoint = Vector2.new(0, 0.5)
            icon.Position = UDim2.new(0, 3, 0.5, 0)
        end
        local nameText = MakeText(row, 13, 4)
        local name = entry.name
        if #name > 26 then
            name = name:sub(1, 26)
        end
        nameText.set("`w" .. name .. "``")
        nameText.frame.Position = UDim2.fromOffset(25, math.floor((23 - nameText.height()) / 2))
        local kindText = MakeText(row, 11, 4)
        kindText.set("`o" .. KindLabel(entry.kind) .. " #" .. entry.id .. "``")
        kindText.frame.AnchorPoint = Vector2.new(1, 0.5)
        kindText.frame.Position = UDim2.new(1, -5, 0.5, 0)
        row.MouseButton1Click:Connect(function()
            Visual.selected = entry
            PaintSelected()
            RefreshVisual()
        end)
        shown += 1
    end
    for _, entry in ipairs(prefix) do
        AddRow(entry)
    end
    for _, entry in ipairs(contains) do
        AddRow(entry)
    end
    visualScroll.CanvasSize = UDim2.fromOffset(0, shown * 25)
    if total == 0 then
        SetVisualStatus("Tidak ketemu. Coba nama lain.")
    elseif total > shown then
        SetVisualStatus("Tampil " .. shown .. " dari " .. total .. " item, ketik buat persempit.")
    else
        SetVisualStatus(total .. " item. Tap item, isi jumlah, + Masuk.")
    end
end

for chip, btn in pairs(chipButtons) do
    btn.MouseButton1Click:Connect(function()
        Visual.filter = chip.filter
        PaintChips()
        RefreshVisual()
    end)
end
searchClear.MouseButton1Click:Connect(function()
    searchBox.Text = ""
    RefreshVisual()
end)
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    Visual.searchToken += 1
    local token = Visual.searchToken
    task.delay(0.15, function()
        if Visual.searchToken == token and pageVisual.Parent then
            RefreshVisual()
        end
    end)
end)

addBtn.MouseButton1Click:Connect(function()
    local entry = Visual.selected
    if not entry then
        SetVisualStatus("Tap item dulu baru + Masuk.")
        return
    end
    local qty = math.floor(tonumber(qtyBox.Text) or 1)
    qty = math.clamp(qty, 1, 9999)
    qtyBox.Text = tostring(qty)
    local inv = FindLocalInventory()
    if not inv then
        SetVisualStatus("Inventory pemain tidak ketemu, coba lagi.")
        return
    end
    local room = qty
    if type(inv.room) == "function" then
        local ok, value = pcall(inv.room, inv, entry.id)
        if ok and type(value) == "number" then
            room = math.max(0, math.floor(value))
        end
    end
    if room <= 0 then
        SetVisualStatus("Inventory penuh buat " .. entry.name .. ".")
        return
    end
    local add = math.min(qty, room)
    local ok = pcall(inv.add, inv, entry.id, add)
    if not ok then
        SetVisualStatus("Gagal masukin " .. entry.name .. ".")
        return
    end
    Visual.saved[entry.id] = (Visual.saved[entry.id] or 0) + add
    HookHeal(inv)
    local savedOk = SaveVisualSession()
    if inv.changed then
        pcall(function()
            inv.changed:Fire()
        end)
    end
    if add < qty then
        SetVisualStatus("Masuk " .. add .. "x " .. entry.name .. " (visual, sisanya tidak muat).")
    elseif savedOk then
        SetVisualStatus("Masuk " .. add .. "x " .. entry.name .. " (visual, tersimpan).")
    else
        SetVisualStatus("Masuk " .. add .. "x " .. entry.name .. " (visual, sesi ini saja).")
    end
    print("[PeexHubs Suntopia] Visual item: " .. entry.name .. " x" .. add)
end)

resetBtn.MouseButton1Click:Connect(function()
    if not HasSavedVisual() then
        SetVisualStatus("Tidak ada visual tersimpan.")
        return
    end
    local savedCopy = Visual.saved
    Visual.saved = {}
    Visual.wornSaved = {}
    SaveVisualSession()
    SetVisualStatus("Visual tersimpan dihapus.")
    task.spawn(function()
        local inv = FindLocalInventory()
        if not inv then
            return
        end
        local _, counts = ReadInventoryItems()
        if not counts then
            return
        end
        for id, qty in pairs(savedCopy) do
            local okCount, localCount = pcall(inv.count, inv, id)
            if okCount and type(localCount) == "number" then
                -- hanya hapus kelebihan lokal di atas data server, item asli aman
                local excess = math.min(qty, math.max(0, localCount - (counts[id] or 0)))
                if excess > 0 then
                    pcall(inv.remove, inv, id, excess)
                end
            end
        end
        if inv.changed then
            pcall(function()
                inv.changed:Fire()
            end)
        end
    end)
end)

-- Baju visual anti-unequip: di client Suntopia terbaru server membalas
-- PlayerLook dengan daftar worn yang valid, lalu client mengganti tabel worn
-- lokal dengan balasan itu. Baju visual tidak ada di server, jadi langsung
-- lepas. Di sini item visual yang sedang dipakai dicatat secepatnya, lalu
-- dipasang balik tiap server melepasnya.
local wornCache = nil
local function FindWorn()
    if wornCache then
        return wornCache
    end
    local inv = FindInventory()
    if inv and type(inv.isWorn) == "function" then
        for _, value in ipairs(GetUpvalues(inv.isWorn)) do
            if type(value) == "table" then
                local plausible = true
                for k, v in pairs(value) do
                    if type(k) ~= "string" or type(v) ~= "number" then
                        plausible = false
                        break
                    end
                end
                if plausible then
                    wornCache = value
                    return wornCache
                end
            end
        end
    end
    local ctx = ScanGc("wornCtx", function(t)
        return type(rawget(t, "worn")) == "table" and rawget(t, "inv") ~= nil
    end)
    if ctx then
        wornCache = ctx.worn
        return wornCache
    end
    return nil
end

local function WornHealOnce()
    local worn = FindWorn()
    if not worn then
        return
    end
    for slot, id in pairs(worn) do
        if Visual.saved[id] then
            Visual.wornSaved[slot] = id
        end
    end
    local changed = false
    local localInv = FindLocalInventory()
    for slot, id in pairs(Visual.wornSaved) do
        if worn[slot] == nil then
            local count = 0
            if localInv and type(localInv.count) == "function" then
                local ok, value = pcall(localInv.count, localInv, id)
                if ok and type(value) == "number" then
                    count = value
                end
            end
            if Visual.saved[id] and count > 0 then
                worn[slot] = id
                changed = true
            else
                Visual.wornSaved[slot] = nil
            end
        elseif worn[slot] ~= id then
            -- slot sudah keisi item lain (baju asli): jangan ditimpa
            Visual.wornSaved[slot] = nil
        end
    end
    if changed then
        local inv = FindInventory()
        if inv and type(inv.refresh) == "function" then
            pcall(inv.refresh)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.1)
        pcall(WornHealOnce)
    end
end)

-- pasang balik secepatnya begitu balasan server masuk
task.spawn(function()
    local remotes = ReplicatedStorage:WaitForChild("WorldRemotes", 30)
    local playerLook = remotes and remotes:WaitForChild("PlayerLook", 30)
    if playerLook then
        Track(playerLook.OnClientEvent:Connect(function()
            task.delay(0.05, function()
                pcall(WornHealOnce)
            end)
        end))
    end
end)

PaintChips()
PaintSelected()
task.spawn(RefreshVisual)

-- pulihkan sesi visual pemain (kalau ada simpanan dari sesi sebelumnya)
task.spawn(function()
    local restored = LoadVisualSession()
    if restored == 0 then
        return
    end
    for _ = 1, 40 do
        local inv = FindLocalInventory()
        if inv then
            HookHeal(inv)
            ScheduleHeal()
            SetVisualStatus(restored .. " visual item sesi lalu lagi dipulihkan...")
            print("[PeexHubs Suntopia] Visual sesi dipulihkan: " .. restored .. " item.")
            return
        end
        task.wait(0.5)
    end
end)

----------------------------------------------------------------------
-- DIALOG ASLI GAME (tombol Detail)
----------------------------------------------------------------------
local function OpenDetail()
    local inv = FindInventory()
    if not inv or type(inv.openDialog) ~= "function" then
        if inv and type(inv.say) == "function" then
            pcall(inv.say, "`4Dialog game tidak ditemukan.``")
        end
        return
    end
    pcall(RefreshServer)
    local d = Snapshot()
    local function row(name, value, color)
        return { text = Label(name, value, color) }
    end
    local rows = {
        row("Nama", d.name),
        row("Level", d.level ~= nil and tostring(d.level) or "-"),
        row("Gems", Commas(d.gems)),
        row("World Lock", Commas(d.wl)),
        row("Grow Token", Commas(d.gt)),
        row("World", (d.world and d.world ~= "") and d.world or "-"),
        row("Tile", d.tx and string.format("%d, %d", d.tx, d.ty) or "-"),
        row("Ping", d.ping and (d.ping .. " ms") or "-"),
    }
    if d.title then
        table.insert(rows, 2, row("Title", d.title))
    end
    pcall(inv.openDialog, {
        item = ItemByName("Gems", 112),
        title = "Info Pemain",
        rows = rows,
        buttons = {
            { text = "Tutup", sound = "dialog_cancel", color = GOLD },
            {
                text = "Refresh",
                sound = "dialog_confirm",
                color = Color3.fromRGB(160, 194, 224),
                onClick = function()
                    task.defer(OpenDetail)
                end,
            },
        },
    })
end

detailHit.MouseButton1Click:Connect(OpenDetail)

----------------------------------------------------------------------
-- MINIMIZE / CLOSE / BULATAN P
----------------------------------------------------------------------
local minimized = false
local function SetMinimized(state)
    minimized = state
    body.Visible = not state
    win.Size = UDim2.fromOffset(WIN_W, state and TITLE_H or WIN_H)
    minBtn.Text = state and "+" or "-"
end

local function ToggleWindow()
    if win.Visible then
        win.Visible = false
    else
        win.Visible = true
        SetMinimized(false)
    end
end

minBtn.MouseButton1Click:Connect(function()
    SetMinimized(not minimized)
end)
closeBtn.MouseButton1Click:Connect(function()
    win.Visible = false
end)

-- Seret + (opsional) klik. onClick dipanggil kalau tidak digeser.
local function MakeDraggable(handle, target, onClick)
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            dragStart, startPos = input.Position, target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClick then
                        onClick()
                    end
                end
            end)
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and target.Parent and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
            end
            if moved then
                target.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end
    end))
end

MakeDraggable(titleBar, win, nil)

local launcher = New("Frame", {
    Name = "Launcher",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 10, 0.5, 0),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = GOLD,
    BorderSizePixel = 0,
    ZIndex = 50,
}, gui)
Corner(launcher, 19)
Stroke(launcher, INK, 2.5)
local launcherText = MakeText(launcher, 24, 51, INK)
launcherText.set("P")
launcherText.frame.Position = UDim2.fromOffset(
    math.floor((38 - launcherText.width()) / 2), math.floor((38 - launcherText.height()) / 2))
local launcherHit = New("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 52,
}, launcher)
MakeDraggable(launcherHit, launcher, ToggleWindow)

Track(UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        ToggleWindow()
    end
end))

----------------------------------------------------------------------
-- LOOP
----------------------------------------------------------------------
task.spawn(function()
    while gui.Parent do
        pcall(RefreshServer)
        task.wait(8)
    end
end)

task.spawn(function()
    while gui.Parent do
        if win.Visible and not minimized then
            local ok, err = pcall(RefreshInfo)
            if not ok then
                warn("[PeexHubs Suntopia] " .. tostring(err))
            end
            pcall(PaintFeatures)
        end
        task.wait(0.5)
    end
end)

SelectTab("info")
PaintFeatures()
pcall(RefreshInfo)

----------------------------------------------------------------------
-- HALAMAN NAME (hidden name + set title, visual lokal)
-- Sistem nama/title game ada di Shared.Roles (nameOf/tagText/titleOf), tapi
-- name tag yang sudah tergambar tidak berubah hanya dengan wrap Roles.
-- Jadi name tag semua player (objek BitmapText dengan titleOf/stillTags)
-- dicari di gc lalu teksnya ditimpa berkala. Title yang bisa dipilih adalah
-- title asli game dari kode client + isi ReplicatedStorage.TitleList.
----------------------------------------------------------------------
local pageName = MakePage("name")

local GAME_TITLES = {
    "cc", "supporter", "super_supporter", "the_rich", "bug_hunter",
    "suntopia", "legend", "sponsor", "verified", "og", "first50",
    "booster", "mystery", "donator", "robuxred", "bluestar", "csn",
    "kingofstar", "pova7",
}

local NameTitle = {
    hidden = false,
    titleOn = false,
    title = "legend",
    originals = {}, -- objek name tag -> teks asli
    tags = {},
    tagsAt = 0,
    diagFrame = 0, -- berapa tag ketemu lewat frame "NameTag"
}

local function StripTagText(text)
    if type(text) ~= "string" then
        return ""
    end
    text = text:gsub("`{[^}]*}`?", "")
    text = text:gsub("`}", "")
    text = text:gsub("``", "")
    text = text:gsub("`.", "")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function DesiredTagText(tag)
    local original = NameTitle.originals[tag] or ""
    local base = NameTitle.hidden and "Peex - Hubs" or StripTagText(original)
    if base == "" then
        base = "Peex - Hubs"
    end
    if NameTitle.titleOn then
        return "`{" .. NameTitle.title .. "}" .. base .. "`}"
    end
    if NameTitle.hidden then
        return base
    end
    return original
end

local function OtherPlayerNames()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Player then
            local candidates = { player.Name, player.DisplayName }
            local gameName = player:GetAttribute("GameName")
            local nick = player:GetAttribute("Nick")
            if type(gameName) == "string" then
                table.insert(candidates, gameName)
            end
            if type(nick) == "string" then
                table.insert(candidates, nick)
            end
            if Roles and type(Roles.nameOf) == "function" then
                local ok, resolved = pcall(Roles.nameOf, player)
                if ok and type(resolved) == "string" then
                    table.insert(candidates, resolved)
                end
            end
            for _, name in ipairs(candidates) do
                if type(name) == "string" and #name >= 3 then
                    names[name] = true
                end
            end
        end
    end
    return names
end

local function RefreshNameTags()
    local otherNames = OtherPlayerNames()
    local found = {}
    local seen = {}
    local byFrame = 0
    -- pola name tag game: BitmapText.new(frameNameTag, ...), jadi frame
    -- teksnya anak langsung frame bernama "NameTag" (cek nama induk saja,
    -- tanpa memindai semua GUI biar tidak berat)
    if getgc then
        local ok, all = pcall(getgc, true)
        if ok and type(all) == "table" then
            for _, t in ipairs(all) do
                -- objek BitmapText game memakai metatable: set/titleOf adalah
                -- metode kelas, bukan field raw -- akses biasa, bukan rawget.
                -- Di dump hanya name tag sendiri yang diberi titleOf/stillTags,
                -- jadi tag pemain lain (modul Others) juga diterima lewat
                -- frame induk bernama "NameTag" atau field redraw.
                if type(t) == "table" and not seen[t] then
                    local okTag, isTag, viaFrame = pcall(function()
                        if type(t.set) ~= "function" or typeof(t.frame) ~= "Instance" then
                            return false, false
                        end
                        local parent = t.frame.Parent
                        if not parent then
                            return false, false
                        end
                        -- jangan timpa teks GUI hub sendiri
                        local node = parent
                        while node and node ~= PlayerGui do
                            if node.Name == GUI_NAME or node.Name == GUI_NAME .. "Intro" then
                                return false, false
                            end
                            node = node.Parent
                        end
                        local frameHit = parent.Name == "NameTag"
                        local fieldHit = type(t.titleOf) == "function"
                            or type(t.stillTags) == "table"
                            or type(t.redraw) == "function"
                        -- name tag pemain lain (modul Others): kenali dari
                        -- teksnya yang mengandung nama player lain di world
                        local nameHit = false
                        if type(t.text) == "string" and not t.text:find("Peex", 1, true) then
                            local plain = StripTagText(t.text)
                            for name in pairs(otherNames) do
                                if plain:find(name, 1, true) then
                                    nameHit = true
                                    break
                                end
                            end
                        end
                        return frameHit or fieldHit or nameHit, frameHit
                    end)
                    if okTag and isTag then
                        seen[t] = true
                        table.insert(found, t)
                        if viaFrame then
                            byFrame += 1
                        end
                        if NameTitle.originals[t] == nil and type(t.text) == "string"
                            and not t.text:find("Peex", 1, true) then
                            NameTitle.originals[t] = t.text
                        end
                    end
                end
            end
        end
    end
    NameTitle.tags = found
    NameTitle.diagFrame = byFrame
    NameTitle.tagsAt = os.clock()
end

local function ApplyNameTags()
    if os.clock() - NameTitle.tagsAt >= 2 then
        RefreshNameTags()
    end
    for _, tag in ipairs(NameTitle.tags) do
        if tag.frame and tag.frame.Parent then
            if NameTitle.originals[tag] == nil and type(tag.text) == "string"
                and not (NameTitle.hidden or NameTitle.titleOn) then
                NameTitle.originals[tag] = tag.text
            end
            local desired = DesiredTagText(tag)
            if desired ~= "" and tag.text ~= desired then
                pcall(tag.set, tag, desired)
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.25)
        if NameTitle.hidden or NameTitle.titleOn then
            pcall(ApplyNameTags)
        end
    end
end)

local function RestoreNameTitle()
    NameTitle.hidden = false
    NameTitle.titleOn = false
    pcall(ApplyNameTags)
end

local nameRowCount = 0
local function AddNameToggle(label, isOn, setOn)
    local y = nameRowCount * 34
    nameRowCount += 1
    local row = New("Frame", {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.fromOffset(CONTENT_W, 30),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
    }, pageName)
    Corner(row, 5)
    Stroke(row, EDGE, 1.5)
    local text = MakeText(row, 15, 3)
    text.set("`w" .. label .. "``")
    text.frame.Position = UDim2.fromOffset(10, math.floor((30 - text.height()) / 2))
    local track = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(40, 18),
        BackgroundColor3 = OFFC,
        BorderSizePixel = 0,
    }, row)
    Corner(track, 9)
    Stroke(track, EDGE, 1.5)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, track)
    Corner(knob, 7)
    local hit = New("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6,
    }, track)
    local function Paint()
        local on = isOn()
        track.BackgroundColor3 = on and GREEN or OFFC
        knob.Position = on and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
    end
    hit.MouseButton1Click:Connect(function()
        setOn(not isOn())
        Paint()
        pcall(ApplyNameTags)
    end)
    Paint()
end

AddNameToggle("Hidden Name", function() return NameTitle.hidden end,
    function(v) NameTitle.hidden = v end)
AddNameToggle("Set Title", function() return NameTitle.titleOn end,
    function(v) NameTitle.titleOn = v end)

-- daftar title asli game, tap buat memilih
local titleList = New("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 68),
    Size = UDim2.fromOffset(CONTENT_W, CONTENT_H - 86),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, pageName)

local titleButtons = {}
local function PaintTitleButtons()
    for name, btn in pairs(titleButtons) do
        local on = name == NameTitle.title
        btn.BackgroundColor3 = on and GOLD or PANEL
        btn.TextColor3 = on and INK or Color3.new(1, 1, 1)
    end
end

local function BuildTitleButtons()
    local titles, seen = {}, {}
    for _, name in ipairs(GAME_TITLES) do
        if not seen[name] then
            seen[name] = true
            table.insert(titles, name)
        end
    end
    local titleListObj = ReplicatedStorage:FindFirstChild("TitleList")
    if titleListObj then
        for name in pairs(titleListObj:GetAttributes()) do
            if not seen[name] then
                seen[name] = true
                table.insert(titles, name)
            end
        end
    end
    local cols = 3
    local btnW = math.floor((CONTENT_W - (cols - 1) * 4 - 6) / cols)
    for index, name in ipairs(titles) do
        local col = (index - 1) % cols
        local rowIdx = math.floor((index - 1) / cols)
        local btn = New("TextButton", {
            Position = UDim2.fromOffset(col * (btnW + 4), rowIdx * 26),
            Size = UDim2.fromOffset(btnW, 22),
            BackgroundColor3 = PANEL,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = name,
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.Arcade,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, titleList)
        Corner(btn, 4)
        Stroke(btn, EDGE, 1.5)
        btn.MouseButton1Click:Connect(function()
            NameTitle.title = name
            NameTitle.titleOn = true
            PaintTitleButtons()
            pcall(ApplyNameTags)
        end)
        titleButtons[name] = btn
    end
    PaintTitleButtons()
end
pcall(BuildTitleButtons)

local nameStatus = MakeText(pageName, 12, 3)
nameStatus.frame.Position = UDim2.fromOffset(2, CONTENT_H - 16)
task.spawn(function()
    while true do
        task.wait(1)
        if pageName.Visible then
            RefreshNameTags()
            nameStatus.set("`sName tag ketemu: " .. #NameTitle.tags
                .. " (frame " .. NameTitle.diagFrame .. ")``")
        end
    end
end)

API.destroy = function()
    pcall(RestoreNameTitle)
    pcall(God.Disable)
    pcall(RestoreLongRange)
    pcall(function()
        Farm.on = false
        Farm.token += 1
    end)
    pcall(SetAntiGrav, false)
    local intro = PlayerGui:FindFirstChild(GUI_NAME .. "Intro")
    if intro then
        pcall(function()
            intro:Destroy()
        end)
    end
    for _, conn in ipairs(Conns) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    Conns = {}
    pcall(function()
        gui:Destroy()
    end)
    if genv[KEY] == API then
        genv[KEY] = nil
    end
end

----------------------------------------------------------------------
-- ANIMASI INTRO + MEMUAT 0-100%
-- Fist terbang mukul World Lock, hujan ikon item asli game, strip
-- tanah/lava/bedrock naik per blok, judul "PeexHubs | SunTopia" saja,
-- bar memuat 0-100%, lalu GUI muncul.
----------------------------------------------------------------------
local function PlayIntro()
    local overlay = New("ScreenGui", {
        Name = GUI_NAME .. "Intro",
        ResetOnSpawn = false,
        DisplayOrder = 60,
        IgnoreGuiInset = true,
    }, PlayerGui)

    local root
    local okGroup, group = pcall(function()
        return New("CanvasGroup", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, overlay)
    end)
    if okGroup and group then
        root = group
    else
        root = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, overlay)
    end

    local bg = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(12, 10, 24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, root)
    TweenService:Create(bg, TweenInfo.new(0.35), { BackgroundTransparency = 0.12 }):Play()

    local cam = workspace.CurrentCamera
    local screenW = cam and cam.ViewportSize.X or 1280
    local screenH = cam and cam.ViewportSize.Y or 720

    -- hujan ikon item asli game
    local rainIds = {
        ItemByName("World Lock", 242),
        ItemByName("Diamond Lock", 1796),
        ItemByName("Blue Gem Lock", 7188),
        ItemByName("Grow Token", 1486),
        ItemByName("Wrench", 32),
        ItemByName("Fist", 18),
    }
    local drops = {}
    for i = 1, 20 do
        local size = math.random(24, 48)
        local frame = MakeIcon(root, rainIds[math.random(1, #rainIds)], 2, size)
        if frame then
            frame.AnchorPoint = Vector2.new(0.5, 0.5)
            frame.Rotation = math.random(-18, 18)
            table.insert(drops, {
                frame = frame,
                x = math.random(),
                y = math.random() * -0.6,
                speed = math.random(120, 280) / screenH,
                spin = math.random(-50, 50),
            })
        end
    end

    -- glow emas berdenyut di belakang lock
    local glow = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.38, 0),
        Size = UDim2.fromOffset(190, 190),
        BackgroundColor3 = GOLD,
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, root)
    Corner(glow, 95)
    local glowScale = New("UIScale", { Scale = 0 }, glow)
    TweenService:Create(glowScale, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Scale = 1 }):Play()

    -- World Lock besar di tengah (pop pas kena pukul Fist)
    local lockSize = 110
    local lock = MakeIcon(root, ItemByName("World Lock", 242), 3, lockSize)
    local lockScale
    if lock then
        lock.AnchorPoint = Vector2.new(0.5, 0.5)
        lock.Position = UDim2.new(0.5, 0, 0.38, 0)
        lockScale = New("UIScale", { Scale = 0 }, lock)
    end

    -- Fist terbang masuk dari kiri
    local fist = MakeIcon(root, ItemByName("Fist", 18), 4, 84)
    local fistScale
    if fist then
        fist.AnchorPoint = Vector2.new(0.5, 0.5)
        fist.Position = UDim2.new(0.5, -360, 0.38, 0)
        fist.Rotation = -25
        fistScale = New("UIScale", { Scale = 1 }, fist)
        TweenService:Create(fist, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { Position = UDim2.new(0.5, -82, 0.38, 0), Rotation = 0 }):Play()
    end

    -- kilatan putih pas kena pukul
    local flash = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, root)

    -- percikan emas (dibuat pas kena pukul)
    local sparks = {}
    local function BurstSparks()
        for i = 1, 16 do
            local s = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.38, 0),
                Size = UDim2.fromOffset(math.random(5, 9), math.random(5, 9)),
                BackgroundColor3 = (i % 3 == 0) and Color3.new(1, 1, 1) or GOLD,
                BorderSizePixel = 0,
                Rotation = math.random(0, 45),
                ZIndex = 4,
            }, root)
            local angle = math.random() * math.pi * 2
            local power = math.random(140, 340)
            table.insert(sparks, {
                frame = s,
                x = 0, y = 0,
                vx = math.cos(angle) * power,
                vy = math.sin(angle) * power - 120,
                life = 0,
            })
        end
    end

    -- gelombang cincin pas kena pukul
    local function RingWave()
        local ring = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.38, 0),
            Size = UDim2.fromOffset(60, 60),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, root)
        Corner(ring, 999)
        local stroke = Stroke(ring, GOLD, 4)
        TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(330, 330) }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.55), { Transparency = 1 }):Play()
        task.delay(0.6, function()
            if ring.Parent then
                ring:Destroy()
            end
        end)
    end

    -- momen kena pukul (0.45 detik)
    task.delay(0.45, function()
        if not overlay.Parent then
            return
        end
        if lockScale and lockScale.Parent then
            TweenService:Create(lockScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1.15 }):Play()
            task.delay(0.4, function()
                if lockScale and lockScale.Parent then
                    TweenService:Create(lockScale, TweenInfo.new(0.15), { Scale = 1 }):Play()
                end
            end)
        end
        RingWave()
        BurstSparks()
        TweenService:Create(flash, TweenInfo.new(0.05), { BackgroundTransparency = 0.72 }):Play()
        task.delay(0.06, function()
            if flash.Parent then
                TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            end
        end)
        if fist and fist.Parent then
            TweenService:Create(fist, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Position = UDim2.new(0.5, -170, 0.38, -46), Rotation = -30 }):Play()
            if fistScale then
                TweenService:Create(fistScale, TweenInfo.new(0.35), { Scale = 0 }):Play()
            end
            task.delay(0.4, function()
                if fist.Parent then
                    fist:Destroy()
                end
            end)
        end
    end)

    -- judul saja, tanpa versi / teks lain
    local title = MakeText(root, 42, 3)
    title.set("`wPeexHubs | SunTopia``")
    title.frame.AnchorPoint = Vector2.new(0.5, 0)
    title.frame.Position = UDim2.new(0.5, 0, 0.38, lockSize / 2 + 16)
    local titleScale = New("UIScale", { Scale = 0 }, title.frame)
    task.delay(0.6, function()
        if titleScale and titleScale.Parent then
            TweenService:Create(titleScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1 }):Play()
        end
    end)

    -- bar memuat 0-100%
    local barW = math.min(340, math.floor(screenW * 0.7))
    local barY = lockSize / 2 + 16 + 54
    local barTrack = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0.38, barY),
        Size = UDim2.fromOffset(barW, 14),
        BackgroundColor3 = Color3.fromRGB(16, 26, 31),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, root)
    Corner(barTrack, 7)
    Stroke(barTrack, EDGE, 1.5)
    local barFill = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = GOLD,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, barTrack)
    Corner(barFill, 7)
    local percentText = MakeText(root, 22, 3)
    percentText.set("`w0%``")
    percentText.frame.AnchorPoint = Vector2.new(0.5, 0)
    percentText.frame.Position = UDim2.new(0.5, 0, 0.38, barY + 20)

    -- strip tanah / lava / bedrock: blok-blok naik bergelombang
    local strip = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, root)
    local layers = {
        { colors = { Color3.fromRGB(121, 85, 58), Color3.fromRGB(107, 74, 50) }, h = 22 },  -- tanah
        { colors = { Color3.fromRGB(240, 120, 40), Color3.fromRGB(224, 102, 32) }, h = 14 }, -- lava
        { colors = { Color3.fromRGB(85, 85, 92), Color3.fromRGB(72, 72, 80) }, h = 22 },    -- bedrock
    }
    local blockW = 48
    local cols = math.ceil(screenW / blockW) + 1
    local layerY = 0
    for row, layer in ipairs(layers) do
        for col = 0, cols - 1 do
            local block = New("Frame", {
                Position = UDim2.fromOffset(col * blockW, layerY + 70),
                Size = UDim2.fromOffset(blockW, layer.h),
                BackgroundColor3 = layer.colors[(col % 2) + 1],
                BorderSizePixel = 0,
                ZIndex = 2,
            }, strip)
            TweenService:Create(block,
                TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false,
                    col * 0.015 + (row - 1) * 0.07),
                { Position = UDim2.fromOffset(col * blockW, layerY) }):Play()
        end
        layerY = layerY + layer.h
    end

    -- animasi hujan + bobbing + goyang + percikan + glow + memuat
    local LOAD_START, LOAD_TIME = 0.25, 2.3
    local lastPercent = -1
    local t0 = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        local t = os.clock() - t0
        for _, drop in ipairs(drops) do
            drop.y = drop.y + drop.speed * dt
            if drop.y > 1.1 then
                drop.y = -0.1
                drop.x = math.random()
            end
            drop.frame.Position = UDim2.new(drop.x, 0, drop.y, 0)
            drop.frame.Rotation = drop.frame.Rotation + drop.spin * dt
        end
        local bob = (t > 0.6) and math.sin((t - 0.6) * 2.2) * 8 or 0
        if lock and lock.Parent then
            lock.Position = UDim2.new(0.5, 0, 0.38, bob)
            if t >= 0.45 and t < 0.95 then
                lock.Rotation = math.sin((t - 0.45) * 40) * 10 * (1 - (t - 0.45) / 0.5)
            else
                lock.Rotation = 0
            end
        end
        if glow and glow.Parent then
            glow.Position = UDim2.new(0.5, 0, 0.38, bob)
            if t > 0.6 then
                glowScale.Scale = 1 + math.sin(t * 3) * 0.06
            end
        end
        for i = #sparks, 1, -1 do
            local s = sparks[i]
            s.life = s.life + dt
            s.vy = s.vy + 520 * dt
            s.x = s.x + s.vx * dt
            s.y = s.y + s.vy * dt
            if s.life > 0.65 then
                s.frame:Destroy()
                table.remove(sparks, i)
            else
                s.frame.Position = UDim2.new(0.5, s.x, 0.38, s.y)
                s.frame.BackgroundTransparency = s.life / 0.65
                s.frame.Rotation = s.frame.Rotation + 240 * dt
            end
        end
        -- memuat 0-100%: cepat di awal, melambat, tuntas di 100%
        local p = math.clamp((t - LOAD_START) / LOAD_TIME, 0, 1)
        local eased = 1 - (1 - p) ^ 2.2
        barFill.Size = UDim2.fromScale(eased, 1)
        local percent = math.floor(eased * 100 + 0.5)
        if p >= 1 then
            percent = 100
        end
        if percent ~= lastPercent then
            lastPercent = percent
            percentText.set("`w" .. tostring(percent) .. "%``")
        end
    end)

    task.wait(LOAD_START + LOAD_TIME + 0.3)

    -- fade out
    if root.ClassName == "CanvasGroup" then
        TweenService:Create(root, TweenInfo.new(0.5), { GroupTransparency = 1 }):Play()
    else
        TweenService:Create(bg, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
    end
    task.wait(0.55)

    if conn then
        conn:Disconnect()
    end
    overlay:Destroy()
end

win.Visible = false
launcher.Visible = false
task.spawn(function()
    local ok, err = pcall(PlayIntro)
    if not ok then
        warn("[PeexHubs Suntopia] Intro gagal: " .. tostring(err))
        local stuck = PlayerGui:FindFirstChild(GUI_NAME .. "Intro")
        if stuck then
            stuck:Destroy()
        end
    end
    if win.Parent then
        win.Visible = true
    end
    if launcher.Parent then
        launcher.Visible = true
    end
    print("[PeexHubs Suntopia] " .. VERSION .. " siap. MAIN: Long Punch/Place/AntiGravity, FARM: Auto Farm, VISUAL: visual item.")
end)
