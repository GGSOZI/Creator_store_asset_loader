-- Creator Store Loader by DuaKNo (everything loads locally, only you see it)
local Players, HS, UIS, MS, SS, WS, LT = game:GetService("Players"), game:GetService("HttpService"), game:GetService("UserInputService"), game:GetService("MarketplaceService"), game:GetService("SoundService"), game:GetService("Workspace"), game:GetService("Lighting")
local me = Players.LocalPlayer
local genv = getgenv and getgenv() or _G
if genv.CreatorLoaderCleanup then pcall(genv.CreatorLoaderCleanup) end
-- Roblox notifications: all three are sent together and stay 4 seconds
task.spawn(function()
	local SG, icon = game:GetService("StarterGui"), nil
	for _ = 1, 3 do
		local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, "DuaKNo")
		if ok and id then icon = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(id) .. "&w=150&h=150" break end
		task.wait(0.5)
	end
	for _, n in ipairs({
		{ Title = "Insert/load asset", Text = "By DuaKNo" },
		{ Title = "Follow me on instagram", Text = "me_duakno", Icon = icon },
		{ Title = "Join our Discord server", Text = "discord.gg/empgqd5qpq" },
	}) do
		n.Duration = 4
		for _ = 1, 10 do
			if pcall(SG.SetCore, SG, "SendNotification", n) then break end
			task.wait(0.5)
		end
	end
end)
local BG, BAR, CELL, WH, BK, GR = Color3.fromRGB(10, 10, 10), Color3.fromRGB(28, 28, 28), Color3.fromRGB(34, 34, 34), Color3.new(1, 1, 1), Color3.new(0, 0, 0), Color3.fromRGB(160, 160, 160)
local req = (syn and syn.request) or (http and http.request) or http_request or request
local A = "rbxassetid://"
local function fmt(id) return string.format("%.0f", id) end

local TYPES = {
	{ name = "Models", cat = "Model", id = 10 },
	{ name = "Skyboxes", cat = "Model", id = 10, kw = "skybox", sky = true },
	{ name = "Audio", cat = "Audio", id = 3 },
	{ name = "Decals", cat = "Decal", id = 13 },
	{ name = "Meshes", cat = "MeshPart", id = 40 },
	{ name = "Videos", cat = "Video", id = 62 },
	{ name = "Animations", id = 24 },
}
local SORTS = { { "Relevance", "Relevance" }, { "Top", "Top" }, { "Trending", "Trending" }, { "Newest", "CreateTime" } }
local state = { type = 1, sort = 1, keep = true, loop = true, asTool = false, token = 0, nextTok = nil, loading = false, query = "", shown = 0 }
local vol = 1
local ANIM = {}
for _, t in ipairs({ 24, 48, 49, 50, 51, 52, 53, 54, 55, 56, 61, 78 }) do ANIM[t] = true end
local BLOCKED = { [38] = "Plugins can't run from here", [73] = "Fonts can't be loaded here", [74] = "Fonts can't be loaded here", [21] = "Badges can't be loaded", [34] = "Game passes can't be loaded", [9] = "Places can't be loaded here" }

-- ===== gui helpers =====
local function mk(c, p, par) local o = Instance.new(c) for k, v in pairs(p) do o[k] = v end o.Parent = par return o end
local function rnd(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) end
local function paint(b, on) b.BackgroundColor3 = on and WH or CELL b.TextColor3 = on and BK or WH end
local function btn(par, t, pos, size, light)
	local b = mk("TextButton", { Text = t, Position = pos, Size = size, Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd }, par)
	paint(b, light) rnd(b) return b
end
local function lbl(par, t, pos, size, ts, col)
	return mk("TextLabel", { BackgroundTransparency = 1, Text = t, Position = pos, Size = size, TextColor3 = col or WH, Font = Enum.Font.Gotham, TextSize = ts or 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = true }, par)
end
local function box(par, ph, pos, size)
	local b = mk("TextBox", { Position = pos, Size = size, BackgroundColor3 = CELL, BorderSizePixel = 0, Text = "", PlaceholderText = ph, PlaceholderColor3 = GR, TextColor3 = WH, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, par)
	rnd(b) mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b) return b
end

local W, H = 460, 480
local host
pcall(function() host = gethui and gethui() end)
host = host or me:WaitForChild("PlayerGui")
local old = host:FindFirstChild("CreatorStoreLoader") if old then old:Destroy() end
local gui = mk("ScreenGui", { Name = "CreatorStoreLoader", ResetOnSpawn = false, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, host)
local main = mk("Frame", { Size = UDim2.fromOffset(W, H), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true, ClipsDescendants = true }, gui)
rnd(main, 12) mk("UIStroke", { Color = WH, Transparency = 0.7 }, main)
local sc = mk("UIScale", {}, main)
local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = BAR, BorderSizePixel = 0, Active = true }, main)
local title = lbl(header, "Creator Store Loader by DuaKNo", UDim2.fromOffset(12, 0), UDim2.new(1, -84, 1, 0), 14)
title.Font = Enum.Font.GothamBold
local minBtn = btn(header, "-", UDim2.new(1, -62, 0, 5), UDim2.fromOffset(28, 26))
local xBtn = btn(header, "X", UDim2.new(1, -32, 0, 5), UDim2.fromOffset(26, 26), true)
local body = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36) }, main)
local status = lbl(body, "Ready", UDim2.new(0, 8, 1, -22), UDim2.new(1, -40, 0, 18), 11, GR)
local function say(t) status.Text = tostring(t) end

-- tabs + undo/redo
local tabStore = btn(body, "Store", UDim2.fromOffset(6, 4), UDim2.fromOffset(58, 26), true)
local tabLoaded = btn(body, "Loaded (0)", UDim2.fromOffset(68, 4), UDim2.fromOffset(86, 26))
local tabFav = btn(body, "Favorited (0)", UDim2.fromOffset(158, 4), UDim2.fromOffset(96, 26))
local tabEdit = btn(body, "Edit", UDim2.fromOffset(258, 4), UDim2.fromOffset(50, 26))
local undoBtn = btn(body, "Undo", UDim2.new(1, -112, 0, 4), UDim2.fromOffset(52, 26))
local redoBtn = btn(body, "Redo", UDim2.new(1, -56, 0, 4), UDim2.fromOffset(50, 26))
local REG = UDim2.new(1, 0, 1, -96)
local store = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = REG }, body)
local lpage = mk("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 34), Size = UDim2.new(1, -12, 1, -96), ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, body)
mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, lpage)
local fpage = mk("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 34), Size = UDim2.new(1, -12, 1, -96), ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, body)
mk("UIGridLayout", { CellSize = UDim2.fromOffset(100, 126), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fpage)
local epg = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = REG, Visible = false }, body)
local ap = mk("Frame", { BackgroundColor3 = BG, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 34), Size = REG, Visible = false }, body)

-- store page
local chipBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, store)
mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, chipBar)
local chips = {}
local searchBox = box(store, "Search the Creator Store...", UDim2.fromOffset(6, 34), UDim2.new(1, -150, 0, 28))
local sortBtn = btn(store, SORTS[1][1], UDim2.new(1, -140, 0, 34), UDim2.fromOffset(78, 28))
local goBtn = btn(store, "Go", UDim2.new(1, -56, 0, 34), UDim2.fromOffset(50, 28), true)
local idBox = box(store, "Asset ID or link (any type)", UDim2.fromOffset(6, 68), UDim2.new(1, -92, 0, 28))
local idBtn = btn(store, "Load ID", UDim2.new(1, -80, 0, 68), UDim2.fromOffset(74, 28), true)
local keepBtn = btn(store, "Scripts: Keep", UDim2.fromOffset(6, 102), UDim2.fromOffset(98, 26))
local loopBtn = btn(store, "Loop: On", UDim2.fromOffset(108, 102), UDim2.fromOffset(72, 26))
local toolBtn = btn(store, "As Tool: Off", UDim2.fromOffset(184, 102), UDim2.fromOffset(86, 26))
local moreBtn = btn(store, "Load more", UDim2.new(1, -86, 0, 102), UDim2.fromOffset(80, 26), true)
moreBtn.Visible = false
local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(6, 134), Size = UDim2.new(1, -12, 1, -134), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, store)
mk("UIGridLayout", { CellSize = UDim2.fromOffset(100, 126), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

-- now playing bar
local bar = mk("Frame", { Position = UDim2.new(0, 6, 1, -58), Size = UDim2.new(1, -12, 0, 32), BackgroundColor3 = CELL, BorderSizePixel = 0 }, body)
rnd(bar, 8)
local stopBtn = btn(bar, "Stop all", UDim2.new(0, 4, 0, 4), UDim2.fromOffset(70, 24), true)
lbl(bar, "Audio + animations", UDim2.fromOffset(82, 0), UDim2.new(1, -190, 1, 0), 10, GR)
local volDn = btn(bar, "Vol -", UDim2.new(1, -100, 0, 4), UDim2.fromOffset(46, 24))
local volUp = btn(bar, "Vol +", UDim2.new(1, -50, 0, 4), UDim2.fromOffset(46, 24))
local grip = btn(main, "◢", UDim2.new(1, -28, 1, -28), UDim2.fromOffset(26, 26), true)
grip.ZIndex = 20 grip.TextSize = 10
local dlg = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BK, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 30 }, main)
local dbox = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(280, 130), BackgroundColor3 = BAR, BorderSizePixel = 0, ZIndex = 31 }, dlg)
rnd(dbox, 10)
local dtxt = lbl(dbox, "Are you sure? This closes the loader and removes everything it loaded.", UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 66), 13)
dtxt.TextYAlignment, dtxt.ZIndex = Enum.TextYAlignment.Top, 32
local yesBtn = btn(dbox, "Yes, close", UDim2.new(0, 14, 1, -44), UDim2.new(0.5, -20, 0, 32), true)
local noBtn = btn(dbox, "Cancel", UDim2.new(0.5, 6, 1, -44), UDim2.new(0.5, -20, 0, 32))
yesBtn.ZIndex, noBtn.ZIndex = 32, 32

-- ===== http / search =====
local function http(o)
	if not req then return end
	for i = 1, 3 do
		local ok, r = pcall(req, o)
		if not ok or type(r) ~= "table" then return end
		local c = r.StatusCode
		if c == 429 then task.wait(i * 1.5)
		elseif r.Body and (not c or (c >= 200 and c < 300)) then return r.Body
		else return end
	end
end
local function dec(raw) if not raw then return end local ok, d = pcall(HS.JSONDecode, HS, raw) return ok and type(d) == "table" and d or nil end
local function toItem(a, cr, ty)
	if type(a) ~= "table" or not a.id then return end
	local au = a.audio or a.Audio
	return { id = a.id, name = a.name or ("ID " .. fmt(a.id)), typeId = a.assetTypeId or ty, creator = type(cr) == "table" and cr.name or nil, duration = type(au) == "table" and au.durationSeconds or nil, named = true }
end
local function searchV2(q, info, tok)
	local b = { searchCategoryType = info.cat, maxPageSize = 30, searchView = "Full" }
	if q ~= "" then b.query = q end
	if tok then b.pageToken = tok end
	local s = SORTS[state.sort][2]
	if s ~= "Relevance" then b.sortCategory, b.sortDirection = s, "Descending" end
	local d = dec(http({ Url = "https://apis.roblox.com/toolbox-service/v2/assets:search", Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HS:JSONEncode(b) }))
	if not d or type(d.creatorStoreAssets) ~= "table" then return end
	local out = {}
	for _, e in ipairs(d.creatorStoreAssets) do local it = toItem(e.asset, e.creator, info.id) if it then out[#out + 1] = it end end
	return out, (type(d.nextPageToken) == "string" and d.nextPageToken ~= "") and d.nextPageToken or nil
end
local function searchV1(q, info, tok)
	local page = tok and tonumber(string.match(tok, "^p:(%d+)")) or 1
	local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/" .. info.id .. "?limit=30&pageNumber=" .. page
	if q ~= "" then url = url .. "&keyword=" .. HS:UrlEncode(q) end
	local d = dec(http({ Url = url, Method = "GET" }))
	if not d or type(d.data) ~= "table" then return end
	local ids = {}
	for _, e in ipairs(d.data) do if e.id then ids[#ids + 1] = fmt(e.id) end end
	if #ids == 0 then return {} end
	local det = dec(http({ Url = "https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(ids, "%2C"), Method = "GET" }))
	local out = {}
	if det and type(det.data) == "table" then
		for _, e in ipairs(det.data) do local it = toItem(e.asset, e.creator, info.id) if it then out[#out + 1] = it end end
	else
		for _, id in ipairs(ids) do out[#out + 1] = { id = tonumber(id), name = "ID " .. id, typeId = info.id, named = true } end
	end
	return out, #ids >= 30 and ("p:" .. (page + 1)) or nil
end
local function search(q, info, tok)
	if info.kw then q = (q ~= "" and q .. " " or "") .. info.kw end
	local items, nxt
	if info.cat and not (tok and string.sub(tok, 1, 2) == "p:") then items, nxt = searchV2(q, info, tok) end
	if not items then items, nxt = searchV1(q, info, tok) end
	if items and info.sky then for _, it in ipairs(items) do it.sky = true end end
	return items, nxt
end

-- ===== history (undo / redo / delete) =====
local E, U, R = {}, {}, {}
local refresh
local function drop(t, e) local i = table.find(t, e) if i then table.remove(t, i) end end
local function turn(e, on) if on == e.on then return end pcall(on and e.apply or e.revert) e.on = on refresh() end
local function newEntry(item, kind, objs, apply, revert)
	local e = { item = item, kind = kind, objs = objs, apply = apply, revert = revert, on = false }
	E[#E + 1] = e turn(e, true) U[#U + 1] = e table.clear(R) refresh() return e
end
local function undo()
	local e repeat e = table.remove(U) until not e or e.on
	if e then turn(e, false) R[#R + 1] = e say("Undid " .. e.item.name) else say("Nothing to undo") end
end
local function redo()
	local e repeat e = table.remove(R) until not e or not e.on
	if e then turn(e, true) U[#U + 1] = e say("Redid " .. e.item.name) else say("Nothing to redo") end
end
local function del(e)
	turn(e, false)
	for _, o in ipairs(e.objs) do pcall(o.Destroy, o) end
	drop(E, e) drop(U, e) drop(R, e) refresh()
end

-- ===== loading helpers =====
local function hum() local c = me.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function front(d)
	local c = me.Character
	local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart"))
	if r then return r.CFrame * CFrame.new(0, 0, -(d or 8)) end
	return WS.CurrentCamera and WS.CurrentCamera.CFrame * CFrame.new(0, 0, -10) or CFrame.new(0, 10, 0)
end
local function getObjs(id)
	local ok, o = pcall(game.GetObjects, game, A .. fmt(id))
	if ok and type(o) == "table" and #o > 0 then return o end
	local ok2, m = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
	if ok2 and m then
		local out = m:GetChildren()
		for _, x in ipairs(out) do x.Parent = nil end
		m:Destroy()
		if #out > 0 then return out end
	end
end
local function each(o, f) f(o) for _, d in ipairs(o:GetDescendants()) do f(d) end end
local function groundY(pos)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { me.Character }
	for _, e in ipairs(E) do for _, o in ipairs(e.objs) do ex[#ex + 1] = o end end
	rp.FilterDescendantsInstances = ex
	local r = WS:Raycast(pos + Vector3.new(0, 40, 0), Vector3.new(0, -200, 0), rp)
	if r then return r.Position.Y end
	local c = me.Character
	local hu, root = hum(), c and c:FindFirstChild("HumanoidRootPart")
	return root and hu and (root.Position.Y - hu.HipHeight - root.Size.Y / 2) or pos.Y - 3
end
local function putOnGround(o, cf) -- places o at cf, then moves it so its bottom touches the ground
	local isM = o:IsA("Model")
	if isM then o:PivotTo(cf) else o.CFrame = cf end
	local bc, bs
	if isM then bc, bs = o:GetBoundingBox() else bc, bs = o.CFrame, o.Size end
	local dy = groundY(cf.Position) - (bc.Position.Y - bs.Y / 2)
	if isM then o:PivotTo(o:GetPivot() + Vector3.new(0, dy, 0)) else o.CFrame = o.CFrame + Vector3.new(0, dy, 0) end
end
local function inst(item, kind, rows, hide)
	hide = hide or {}
	local hp, objs = {}, {}
	for i, h in ipairs(hide) do hp[i] = h.Parent end
	for i, r in ipairs(rows) do objs[i] = r[1] end
	local e = newEntry(item, kind, objs, function()
		for _, h in ipairs(hide) do h.Parent = nil end
		for _, r in ipairs(rows) do
			local hu = hum()
			if r[1]:IsA("Accessory") and hu then hu:AddAccessory(r[1]) else r[1].Parent = r[2] end
		end
	end, function()
		for _, r in ipairs(rows) do r[1].Parent = nil end
		for i, h in ipairs(hide) do h.Parent = hp[i] end
	end)
	if kind == "model" then
		e.spawn, e.scale0 = {}, {}
		for i, r in ipairs(rows) do
			local o = r[1]
			pcall(function()
				if o:IsA("Model") then e.spawn[i], e.scale0[i] = r[3] or o:GetPivot(), o:GetScale()
				elseif o:IsA("BasePart") then e.spawn[i] = r[3] or o.CFrame end
			end)
		end
	end
	return e
end

local function mkSound(item)
	local s = mk("Sound", { Name = "CL_" .. fmt(item.id), SoundId = A .. fmt(item.id), Volume = vol, Looped = state.loop }, SS)
	say("Loading audio...")
	local w = 0
	while not s.IsLoaded and w < 8 do w += task.wait(0.1) end
	if not s.IsLoaded then s:Destroy() return say("Roblox would not load that audio (maybe private)") end
	return newEntry(item, "sound", { s }, function() s.Parent = SS s:Play() end, function() s:Stop() s.Parent = nil end)
end
local function mkAnim(item)
	local hu = hum()
	local an = hu and (hu:FindFirstChildOfClass("Animator") or mk("Animator", {}, hu))
	if not an then return say("No humanoid to animate") end
	local a = mk("Animation", { AnimationId = A .. fmt(item.id) })
	local ok, tr = pcall(an.LoadAnimation, an, a)
	if not ok then return say("Could not load that animation") end
	tr.Priority, tr.Looped = Enum.AnimationPriority.Action, state.loop
	task.delay(0.8, function() if tr.IsPlaying and tr.Length == 0 then say("Roblox would not play that animation (maybe private)") end end)
	return newEntry(item, "anim", { tr, a }, function() tr:Play() end, function() tr:Stop() end)
end
local function mkPart(item, kind)
	local id = A .. fmt(item.id)
	local p = mk("Part", { Name = "CL_" .. kind, Anchored = true, CanCollide = false, Size = kind == "mesh" and Vector3.new(4, 4, 4) or kind == "video" and Vector3.new(8, 4.5, 0.2) or Vector3.new(6, 6, 0.2), CFrame = front(kind == "video" and 10 or 8) * CFrame.Angles(0, kind == "mesh" and 0 or math.pi, 0) })
	if kind == "mesh" then
		mk("SpecialMesh", { MeshType = Enum.MeshType.FileMesh, MeshId = id }, p)
	elseif kind == "video" then
		mk("VideoFrame", { Size = UDim2.fromScale(1, 1), Video = id, Looped = state.loop, Volume = 1, Playing = true }, mk("SurfaceGui", { Face = Enum.NormalId.Front }, p))
	else
		local tex = id
		if item.typeId == 13 then
			for _, o in ipairs(getObjs(item.id) or {}) do if (o:IsA("Decal") or o:IsA("Texture")) and o.Texture ~= "" then tex = o.Texture end o:Destroy() end
		end
		mk("Decal", { Texture = tex, Face = Enum.NormalId.Front }, p)
	end
	putOnGround(p, p.CFrame)
	return inst(item, kind, { { p, WS } })
end
local function mkModel(item)
	say("Loading " .. item.name .. "...")
	local objs = getObjs(item.id)
	if not objs then return say("Could not load " .. item.name .. " (private, off-sale or not loadable)") end
	local fx, parts, nScripts = {}, false, 0
	for _, o in ipairs(objs) do
		each(o, function(d)
			if d:IsA("BasePart") then parts = true end
			if d:IsA("Sky") or d:IsA("Atmosphere") or d:IsA("PostEffect") then fx[#fx + 1] = d end
		end)
	end
	if #fx > 0 and not parts then -- skybox / lighting asset: goes into Lighting and replaces the old sky
		local rows, hide = {}, {}
		for _, d in ipairs(fx) do
			rows[#rows + 1] = { d, LT }
			if d:IsA("Sky") or d:IsA("Atmosphere") then
				for _, c in ipairs(LT:GetChildren()) do if c.ClassName == d.ClassName then hide[#hide + 1] = c end end
			end
		end
		item.sky = true
		local e = inst(item, "sky", rows, hide)
		for _, o in ipairs(objs) do if o.Parent == nil then o:Destroy() end end
		say("Skybox applied (Undo brings the old one back)")
		return e
	end
	local rows, cf, hu = {}, front(8), hum()
	for _, o in ipairs(objs) do
		local gone = false
		each(o, function(d) if d:IsA("BaseScript") then nScripts += 1 if not state.keep then d:Destroy() if d == o then gone = true end end end end)
		if not gone then
			if o:IsA("Accessory") and hu then rows[#rows + 1] = { o, me.Character }
			elseif o:IsA("Tool") then rows[#rows + 1] = { o, me:FindFirstChildOfClass("Backpack") }
			elseif (o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic")) and me.Character then
				for _, c in ipairs(me.Character:GetChildren()) do if c.ClassName == o.ClassName then c:Destroy() end end
				rows[#rows + 1] = { o, me.Character }
			else
				local c0 = cf
				if o:IsA("Model") or o:IsA("BasePart") then putOnGround(o, cf) end
				cf = cf * CFrame.new(8, 0, 0)
				rows[#rows + 1] = { o, WS, c0 }
			end
		end
	end
	if #rows == 0 then return say("Nothing to place from " .. item.name) end
	say("Loaded " .. item.name .. (nScripts > 0 and (state.keep and (" - has " .. nScripts .. " script(s)") or (" - removed " .. nScripts .. " script(s)")) or ""))
	return inst(item, "model", rows)
end

local function toTool(e) -- builds a Tool version of a loaded asset
	local bp = me:FindFirstChildOfClass("Backpack")
	if not bp or e.kind == "sky" or e.kind == "tool" then return say("No tool version for that") end
	local tool = mk("Tool", { Name = string.sub(e.item.name, 1, 40), RequiresHandle = true, CanBeDropped = false })
	local h = mk("Part", { Name = "Handle", Size = Vector3.one, Transparency = 1, CanCollide = false, Massless = true }, tool)
	if e.kind == "sound" then
		local s = e.objs[1]:Clone() s.Looped, s.Parent = false, h
		tool.Activated:Connect(function() if s.IsPlaying then s:Stop() else s:Play() end end)
	elseif e.kind == "anim" then
		local an, tr = e.objs[2]:Clone(), nil
		tool.Activated:Connect(function()
			local hu = hum()
			local ani = hu and hu:FindFirstChildOfClass("Animator")
			if not ani then return end
			if tr and tr.IsPlaying then return tr:Stop() end
			tr = ani:LoadAnimation(an) tr.Looped = state.loop tr:Play()
		end)
	else
		local n = 0
		for _, o in ipairs(e.objs) do
			if o:IsA("Tool") or o:IsA("Accessory") then tool:Destroy() return say("That asset is already wearable/holdable") end
			if o:IsA("Model") or o:IsA("BasePart") then
				local c = o:Clone() c.Parent = tool n += 1
				if c:IsA("Model") then c:PivotTo(CFrame.identity) else c.CFrame = CFrame.identity end
				each(c, function(p)
					if p:IsA("BasePart") then
						p.Anchored, p.CanCollide, p.Massless = false, false, true
						mk("Weld", { Part0 = h, Part1 = p, C0 = h.CFrame:ToObjectSpace(p.CFrame) }, p)
					end
				end)
			end
		end
		if n == 0 then tool:Destroy() return say("No tool version for that") end
	end
	say("Tool added to your backpack")
	return newEntry({ id = e.item.id, name = e.item.name .. " (Tool)", typeId = e.item.typeId }, "tool", { tool }, function() tool.Parent = bp end, function() tool.Parent = nil end)
end

local function handle(item, asTool)
	task.spawn(function()
		local t = item.typeId
		if not item.named then
			local ok, info = pcall(MS.GetProductInfo, MS, item.id)
			if ok and type(info) == "table" then
				t = info.AssetTypeId or t
				if string.sub(item.name, 1, 3) == "ID " then item.name = info.Name or item.name end
			end
			item.typeId = t
		end
		local e
		if t == 3 then e = mkSound(item)
		elseif t and ANIM[t] then e = mkAnim(item)
		elseif t == 1 or t == 13 then e = mkPart(item, "img")
		elseif t == 4 then e = mkPart(item, "mesh")
		elseif t == 62 then e = mkPart(item, "video")
		elseif t and BLOCKED[t] then say(BLOCKED[t])
		else e = mkModel(item) end
		if e and (asTool or state.asTool) and e.kind ~= "sky" then
			if toTool(e) then del(e) end
		end
	end)
end

-- ===== copy original / usable =====
local function kindOf(it)
	local t = it.typeId
	return it.sky and "sky" or t == 3 and "sound" or (t and ANIM[t]) and "anim" or (t == 1 or t == 13) and "img" or t == 4 and "mesh" or t == 62 and "video" or "model"
end
local FRONT = 'game.Players.LocalPlayer.Character:GetPivot()*CFrame.new(0,0,-8)'
local SNIP = {
	sound = 'local s=Instance.new("Sound",game:GetService("SoundService"))s.SoundId="%s"s.Looped=true s:Play()',
	anim = 'local a=Instance.new("Animation")a.AnimationId="%s"local t=game.Players.LocalPlayer.Character.Humanoid.Animator:LoadAnimation(a)t.Looped=true t:Play()',
	sky = 'local L=game:GetService("Lighting")for _,o in ipairs(game:GetObjects("%s"))do local l=o:GetDescendants()l[#l+1]=o for _,d in ipairs(l)do if d:IsA("Sky")or d:IsA("Atmosphere")or d:IsA("PostEffect")then if not d:IsA("PostEffect")then local e=L:FindFirstChildOfClass(d.ClassName)if e then e:Destroy()end end d.Parent=L end end end',
	img = 'local p=Instance.new("Part",workspace)p.Anchored=true p.Size=Vector3.new(6,6,.2)p.CFrame=' .. FRONT .. '*CFrame.Angles(0,math.pi,0)Instance.new("Decal",p).Texture="%s"',
	mesh = 'local p=Instance.new("Part",workspace)p.Anchored=true p.Size=Vector3.new(4,4,4)p.CFrame=' .. FRONT .. 'local m=Instance.new("SpecialMesh",p)m.MeshType=Enum.MeshType.FileMesh m.MeshId="%s"',
	video = 'local p=Instance.new("Part",workspace)p.Anchored=true p.Size=Vector3.new(8,4.5,.2)p.CFrame=' .. FRONT .. '*CFrame.Angles(0,math.pi,0)local v=Instance.new("VideoFrame",Instance.new("SurfaceGui",p))v.Size=UDim2.fromScale(1,1)v.Video="%s"v.Looped=true v.Playing=true',
	model = 'local P=game.Players.LocalPlayer local m=game:GetObjects("%s")[1]if m:IsA("Tool")then m.Parent=P.Backpack elseif m:IsA("Accessory")then P.Character.Humanoid:AddAccessory(m)else m.Parent=workspace pcall(function()m:PivotTo(' .. FRONT .. ')end)end',
}
local epart, orig = {}, {}
local function usableText(item) return "-- Creator Store Loader: client script, run it in any executor\n" .. string.format(SNIP[kindOf(item)], A .. fmt(item.id)) end
local function f4(n) return string.format("%.4f", n) end
local function cfs(cf) local t = {} for i, v in ipairs({ cf:GetComponents() }) do t[i] = f4(v) end return "CFrame.new(" .. table.concat(t, ",") .. ")" end
local function vs(v) return "Vector3.new(" .. f4(v.X) .. "," .. f4(v.Y) .. "," .. f4(v.Z) .. ")" end
local function editSnippet(e) -- script that rebuilds the asset with your edits
	local L = { "-- Creator Store Loader: edited copy of " .. e.item.name, "local P=game.Players.LocalPlayer", "local base=P.Character:GetPivot()*CFrame.new(0,0,-8)", 'local objs=game:GetObjects("' .. A .. fmt(e.item.id) .. '")' }
	for k, o in ipairs(e.objs) do
		if e.spawn and e.spawn[k] then
			local isM = o:IsA("Model")
			local cur = isM and o:GetPivot() or o.CFrame
			L[#L + 1] = "do local r=objs[" .. k .. "] local ps={}"
			L[#L + 1] = (isM and "" or "r.Anchored=true ") .. 'for _,d in ipairs(r:GetDescendants())do if d:IsA("BasePart")then d.Anchored=true ps[#ps+1]=d end end'
			if isM then
				local f = o:GetScale() / e.scale0[k]
				if math.abs(f - 1) > 0.001 then L[#L + 1] = "r:ScaleTo(r:GetScale()*" .. f4(f) .. ")" end
				L[#L + 1] = "local pv=r:GetPivot()"
				local i = 0
				for _, d in ipairs(o:GetDescendants()) do
					if d:IsA("BasePart") then
						i += 1
						if epart[d] then
							L[#L + 1] = "ps[" .. i .. "].Size=" .. vs(d.Size) .. " ps[" .. i .. "].CFrame=pv*" .. cfs(cur:ToObjectSpace(d.CFrame))
							for _, m in ipairs(d:GetChildren()) do
								if m:IsA("SpecialMesh") then L[#L + 1] = "for _,m in ipairs(ps[" .. i .. "]:GetChildren())do if m:IsA('SpecialMesh')then m.Scale=" .. vs(m.Scale) .. " end end" break end
							end
						end
					end
				end
			else
				L[#L + 1] = "r.Size=" .. vs(o.Size)
			end
			L[#L + 1] = "r:PivotTo(base*CFrame.new(" .. 8 * (k - 1) .. ",0,0)*" .. cfs(e.spawn[k]:ToObjectSpace(cur)) .. ") r.Parent=workspace end"
		end
	end
	return table.concat(L, "\n")
end
local function copy(item, usable, e)
	local id = A .. fmt(item.id)
	local ed = usable and e and e.edited and e.kind == "model"
	local text = not usable and id or ed and editSnippet(e) or usableText(item)
	local f = setclipboard or toclipboard
	if f and pcall(f, text) then say(not usable and ("Copied original " .. id) or ed and "Copied your edited version" or "Copied usable script")
	elseif writefile and pcall(writefile, "creator_loader_copy.txt", text) then say("No clipboard here - saved to creator_loader_copy.txt")
	else say("This executor can't copy") end
end
local function saveAsset(e)
	if not writefile then return say("This executor can't save files") end
	local ed = e.edited and e.kind == "model"
	pcall(function() if makefolder and not (isfolder and isfolder("CreatorStoreLoader")) then makefolder("CreatorStoreLoader") end end)
	local path = "CreatorStoreLoader/" .. string.sub((string.gsub(e.item.name, "[^%w_%-]", "_")), 1, 30) .. "_" .. fmt(e.item.id) .. ".lua"
	say(pcall(writefile, path, ed and editSnippet(e) or usableText(e.item)) and ("Saved " .. (ed and "edited " or "") .. "asset to " .. path .. " - run it any time") or "Could not save the file")
end

-- ===== loaded tab =====
local function tabPaint(n)
	paint(tabStore, n == "s") paint(tabLoaded, n == "l") paint(tabFav, n == "f") paint(tabEdit, n == "e")
	store.Visible, lpage.Visible, fpage.Visible, epg.Visible, ap.Visible = n == "s", n == "l", n == "f", n == "e", false
end
refresh = function()
	tabLoaded.Text = "Loaded (" .. #E .. ")"
	for _, c in ipairs(lpage:GetChildren()) do if c.Name == "row" then c:Destroy() end end
	local all = btn(lpage, "Delete all (" .. #E .. ")", UDim2.new(), UDim2.new(1, -6, 0, 26))
	all.Name, all.LayoutOrder = "row", 0
	all.Activated:Connect(function() for i = #E, 1, -1 do del(E[i]) end say("Deleted everything loaded") end)
	for i, e in ipairs(E) do
		local row = mk("Frame", { Name = "row", Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = CELL, BorderSizePixel = 0, LayoutOrder = i }, lpage)
		rnd(row)
		lbl(row, (e.on and "" or "(hidden) ") .. e.item.name .. " [" .. e.kind .. "]" .. (e.edited and " *edited" or ""), UDim2.fromOffset(6, 0), UDim2.new(1, -276, 1, 0), 11, e.on and WH or GR)
		local acts = {
			{ "Del", function() del(e) end }, { "Save", function() saveAsset(e) end }, { "U", function() copy(e.item, true, e) end }, { "O", function() copy(e.item, false) end },
			{ "Tool", function() toTool(e) end }, { e.on and "Hide" or "Show", function() turn(e, not e.on) end },
		}
		for n, a in ipairs(acts) do btn(row, a[1], UDim2.new(1, -44 * n, 0, 3), UDim2.fromOffset(40, 24), a[1] == "Del").Activated:Connect(a[2]) end
	end
end

-- ===== favorites (saved to a file) =====
local FILE = "CreatorStoreLoader_favorites.json"
local favs, addCell, pFav, cur = {}, nil, nil, nil
local function isFav(id) for _, f in ipairs(favs) do if f.id == id then return true end end return false end
local function saveFavs()
	if not (writefile and pcall(writefile, FILE, HS:JSONEncode(favs))) then say("Favorites only last this session (this executor can't save files)") end
end
local function refreshFavs()
	tabFav.Text = "Favorited (" .. #favs .. ")"
	for _, c in ipairs(fpage:GetChildren()) do if c.Name == "cell" then c:Destroy() end end
	for i, f in ipairs(favs) do addCell(f, fpage, i) end
	for _, c in ipairs(grid:GetChildren()) do
		local fb = c.Name == "cell" and c:FindFirstChild("fav")
		if fb then local on = isFav(c:GetAttribute("Id")) fb.Text = on and "Faved" or "Fav" paint(fb, on) end
	end
	if pFav and cur then local on = isFav(cur.id) pFav.Text = on and "Unfavorite" or "Favorite" paint(pFav, on) end
end
local function toggleFav(it)
	for i, f in ipairs(favs) do
		if f.id == it.id then table.remove(favs, i) say("Removed from favorites") refreshFavs() saveFavs() return end
	end
	favs[#favs + 1] = { id = it.id, name = it.name, typeId = it.typeId, creator = it.creator, duration = it.duration, sky = it.sky, named = true }
	say("Added to favorites") refreshFavs() saveFavs()
end
pcall(function()
	if isfile and readfile and isfile(FILE) then
		local d = dec(readfile(FILE))
		if d then for _, f in ipairs(d) do if type(f) == "table" and f.id then f.named = true favs[#favs + 1] = f end end end
	end
end)

-- ===== asset page =====
local openPage
do -- asset page widgets
local pThumb = mk("ImageLabel", { BackgroundColor3 = CELL, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(110, 110), ScaleType = Enum.ScaleType.Fit }, ap)
rnd(pThumb, 8)
local pName = lbl(ap, "", UDim2.fromOffset(130, 8), UDim2.new(1, -140, 0, 44), 14)
pName.Font = Enum.Font.GothamBold
local pInfo = lbl(ap, "", UDim2.fromOffset(130, 56), UDim2.new(1, -140, 0, 62), 11, GR)
pInfo.TextYAlignment = Enum.TextYAlignment.Top
local pLoad = btn(ap, "Load", UDim2.fromOffset(10, 128), UDim2.fromOffset(100, 30), true)
local pTool = btn(ap, "Load as Tool", UDim2.fromOffset(116, 128), UDim2.fromOffset(100, 30))
pFav = btn(ap, "Favorite", UDim2.fromOffset(222, 128), UDim2.fromOffset(90, 30))
local pBack = btn(ap, "Back", UDim2.new(1, -66, 0, 128), UDim2.fromOffset(56, 30))
lbl(ap, "Copy:", UDim2.fromOffset(10, 168), UDim2.fromOffset(40, 22), 11, GR)
local pOrig = btn(ap, "Original", UDim2.fromOffset(52, 168), UDim2.fromOffset(70, 22))
local pUse = btn(ap, "Usable", UDim2.fromOffset(126, 168), UDim2.fromOffset(70, 22))
local KN = { sound = "Audio", anim = "Animation", img = "Image/Decal", mesh = "Mesh", video = "Video", sky = "Skybox", model = "Model/Asset" }
openPage = function(it)
	cur = it
	local fv = isFav(it.id) pFav.Text = fv and "Unfavorite" or "Favorite" paint(pFav, fv)
	pThumb.Image = it.typeId == 3 and "" or string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150", it.id)
	pName.Text = it.name
	pInfo.Text = "ID " .. fmt(it.id) .. "\nType: " .. KN[kindOf(it)] .. (it.creator and ("\nBy " .. it.creator) or "") .. (it.duration and ("\nLength " .. string.format("%d:%02d", it.duration // 60, it.duration % 60)) or "")
	ap.Visible = true
end
pLoad.Activated:Connect(function() if cur then handle(cur, false) end end)
pTool.Activated:Connect(function() if cur then handle(cur, true) end end)
pOrig.Activated:Connect(function() if cur then copy(cur, false) end end)
pUse.Activated:Connect(function() if cur then copy(cur, true) end end)
pBack.Activated:Connect(function() ap.Visible = false end)
pFav.Activated:Connect(function() if cur then toggleFav(cur) end end)
end -- asset page block

-- ===== edit tab: BTool using Roblox's own move / rotate / scale handles =====
state.whole, state.emode, state.localAx = true, "move", false
local bsc, btool, proxy, clearSel, showHandles -- used by the rest of the script
do -- the rest of the edit tab lives in this block (Lua allows only 200 locals per script)
local sel, hl, stepBox, selLbl, barF, mvH, rtH, scH = nil, {}, nil, nil, nil, nil, nil, nil
local lastHandle, dragStart, equipped = 0, nil, false
local function pivotOf(o) return o:IsA("Model") and o:GetPivot() or o.CFrame end
local function setPivot(o, cf) if o:IsA("Model") then o:PivotTo(cf) else o.CFrame = cf end end
local function snap(objs)
	local out = {}
	for i, o in ipairs(objs) do
		if o:IsA("Model") then out[i] = { o = o, pv = o:GetPivot(), sc = o:GetScale() }
		else
			local ms = {}
			for _, m in ipairs(o:GetChildren()) do if m:IsA("SpecialMesh") then ms[m] = m.Scale end end
			out[i] = { o = o, cf = o.CFrame, sz = o.Size, ms = ms }
		end
	end
	return out
end
local function restore(list)
	for _, x in ipairs(list) do
		pcall(function()
			if x.pv then x.o:ScaleTo(x.sc) x.o:PivotTo(x.pv)
			else x.o.CFrame, x.o.Size = x.cf, x.sz for m, v in pairs(x.ms) do m.Scale = v end end
		end)
	end
end
local function pushAction(name, before, after)
	U[#U + 1] = { item = { name = name }, kind = "edit", objs = {}, on = true, apply = function() restore(after) end, revert = function() restore(before) end }
	table.clear(R)
end
local function groupPivot(objs)
	if #objs == 1 then return pivotOf(objs[1]) end
	local sum = Vector3.zero
	for _, o in ipairs(objs) do sum += pivotOf(o).Position end
	return CFrame.new(sum / #objs)
end
local function bounds(objs) -- world box around the selection: center, size
	local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, o in ipairs(objs) do
		local cf, size
		if o:IsA("Model") then cf, size = o:GetBoundingBox() else cf, size = o.CFrame, o.Size end
		for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do
			local p = (cf * CFrame.new(size.X / 2 * x, size.Y / 2 * y, size.Z / 2 * z)).Position
			mn, mx = mn:Min(p), mx:Max(p)
		end end end
	end
	return (mn + mx) / 2, mx - mn
end
local function meshMul(o, v) for _, m in ipairs(o:GetChildren()) do if m:IsA("SpecialMesh") then m.Scale = m.Scale * v end end end
local function stepVal() return math.abs(tonumber(stepBox and stepBox.Text) or 0) end
local function snapTo(v, st) return st > 0 and math.round(v / st) * st or v end

proxy = mk("Part", { Name = "CL_Proxy", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 4 })
mvH = mk("Handles", { Style = Enum.HandlesStyle.Movement, Color3 = Color3.fromRGB(0, 170, 255), Visible = false }, gui)
scH = mk("Handles", { Style = Enum.HandlesStyle.Resize, Color3 = Color3.fromRGB(255, 170, 0), Visible = false }, gui)
rtH = mk("ArcHandles", { Color3 = Color3.fromRGB(120, 255, 120), Visible = false }, gui)
local function hideHandles()
	for _, h in ipairs({ mvH, rtH, scH }) do h.Visible, h.Adornee = false, nil end
	proxy.Parent = nil
end
showHandles = function()
	hideHandles()
	if not (sel and equipped) then return end
	local ctr, size = bounds(sel.objs)
	proxy.CFrame = CFrame.new(ctr) * (state.localAx and groupPivot(sel.objs).Rotation or CFrame.identity)
	proxy.Size = Vector3.new(math.max(size.X, 2), math.max(size.Y, 2), math.max(size.Z, 2))
	proxy.Parent = WS
	local h = state.emode == "move" and mvH or state.emode == "rotate" and rtH or scH
	h.Adornee, h.Visible = proxy, true
end
clearSel = function()
	for _, h in ipairs(hl) do pcall(h.Destroy, h) end
	table.clear(hl) sel = nil
	hideHandles()
	if selLbl then selLbl.Text = "Selected: nothing" end
end
local function setSel(e, objs, label, part)
	clearSel()
	sel = { e = e, objs = objs, part = part }
	if not e.anch then -- anchor so edited parts stay where you put them
		e.anch = true
		for _, o in ipairs(e.objs) do pcall(each, o, function(d) if d:IsA("BasePart") then d.Anchored = true end end) end
	end
	for _, o in ipairs(objs) do hl[#hl + 1] = mk("Highlight", { Adornee = o, FillColor = WH, OutlineColor = WH, FillTransparency = 0.8, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, gui) end
	selLbl.Text = "Selected: " .. label
	showHandles()
end
local function findAsset(t)
	for _, e in ipairs(E) do
		if e.on and (e.kind == "model" or e.kind == "img" or e.kind == "mesh" or e.kind == "video") then
			for _, o in ipairs(e.objs) do if t == o or t:IsDescendantOf(o) then return e end end
		end
	end
end
local function onTap(t)
	if not t then return end
	local e = findAsset(t)
	if not e then return say("Tap one of the assets you loaded") end
	if state.whole then
		local list = {}
		for _, o in ipairs(e.objs) do if o:IsA("Model") or o:IsA("BasePart") then list[#list + 1] = o end end
		setSel(e, list, e.item.name .. " (whole asset)", false)
	else
		setSel(e, { t }, t.Name .. " (part of " .. e.item.name .. ")", true)
	end
end

-- dragging Roblox's handles
local function dragBegin()
	lastHandle = os.clock()
	if not sel then return end
	local objs = sel.objs
	for _, o in ipairs(objs) do if not orig[o] then orig[o] = snap({ o }) end end
	dragStart = { before = snap(objs), cfs = {}, ctr = (bounds(objs)), psize = proxy.Size }
	for i, o in ipairs(objs) do dragStart.cfs[i] = pivotOf(o) end
end
local function dragEnd()
	lastHandle = os.clock()
	if not (sel and dragStart) then return end
	sel.e.edited = true
	if sel.part then for _, o in ipairs(sel.objs) do epart[o] = true end end
	pushAction("edit", dragStart.before, snap(sel.objs))
	dragStart = nil
	refresh() showHandles()
end
for _, h in ipairs({ mvH, rtH, scH }) do h.MouseButton1Down:Connect(dragBegin) h.MouseButton1Up:Connect(dragEnd) end
mvH.MouseDrag:Connect(function(face, dist)
	if not (sel and dragStart) then return end
	local move = proxy.CFrame:VectorToWorldSpace(Vector3.FromNormalId(face)) * snapTo(dist, stepVal())
	for i, o in ipairs(sel.objs) do setPivot(o, dragStart.cfs[i] + move) end
end)
rtH.MouseDrag:Connect(function(axis, ang)
	if not (sel and dragStart) then return end
	local c = CFrame.new(dragStart.ctr)
	local r = CFrame.fromAxisAngle(proxy.CFrame:VectorToWorldSpace(Vector3.FromAxis(axis)), math.rad(snapTo(math.deg(ang), stepVal())))
	for i, o in ipairs(sel.objs) do setPivot(o, c * r * c:Inverse() * dragStart.cfs[i]) end
end)
scH.MouseDrag:Connect(function(face, dist)
	if not (sel and dragStart) then return end
	local n = Vector3.FromNormalId(face)
	local dir = proxy.CFrame:VectorToWorldSpace(n)
	local ext = math.max(0.1, math.abs(n.X) * dragStart.psize.X + math.abs(n.Y) * dragStart.psize.Y + math.abs(n.Z) * dragStart.psize.Z)
	local anchor = dragStart.ctr - dir * ext / 2
	local k = math.max(0.05, 1 + dist / ext)
	local single = #sel.objs == 1
	for i, o in ipairs(sel.objs) do
		local s0, cf0 = dragStart.before[i], dragStart.cfs[i]
		if o:IsA("BasePart") and single then -- stretch only the side you drag
			local axes = { cf0.RightVector, cf0.UpVector, cf0.LookVector }
			local best = 1
			for j = 2, 3 do if math.abs(dir:Dot(axes[j])) > math.abs(dir:Dot(axes[best])) then best = j end end
			local comp = { s0.sz.X, s0.sz.Y, s0.sz.Z }
			local nv = math.max(0.05, comp[best] + dist)
			local ratio = nv / comp[best]
			comp[best] = nv
			o.Size = Vector3.new(comp[1], comp[2], comp[3])
			local mult = Vector3.new(best == 1 and ratio or 1, best == 2 and ratio or 1, best == 3 and ratio or 1)
			for m, v in pairs(s0.ms) do m.Scale = v * mult end
			o.CFrame = cf0 + dir * dist / 2
		else -- models / groups scale evenly, keeping the opposite side fixed
			if o:IsA("Model") then o:ScaleTo(s0.sc * k) else o.Size = s0.sz * k for m, v in pairs(s0.ms) do m.Scale = v * k end end
			setPivot(o, CFrame.new(anchor + (cf0.Position - anchor) * k) * cf0.Rotation)
		end
	end
end)

local function giveBTool()
	local bp = me:FindFirstChildOfClass("Backpack")
	if not bp then return say("No backpack found") end
	if btool then pcall(btool.Destroy, btool) end
	equipped = false barF.Visible = false hideHandles()
	btool = mk("Tool", { Name = "BTool", RequiresHandle = false, CanBeDropped = false, ToolTip = "Tap an asset, drag the arrows" }, bp)
	btool.Activated:Connect(function()
		if dragStart or os.clock() - lastHandle < 0.5 then return end
		onTap(me:GetMouse().Target)
	end)
	btool.Equipped:Connect(function() equipped = true barF.Visible = true showHandles() end)
	btool.Unequipped:Connect(function() equipped = false barF.Visible = false hideHandles() end)
	local hu = hum()
	if hu then hu:EquipTool(btool) end
	say("BTool equipped - tap an asset you loaded, then drag the arrows")
end
local function doEdit(axis, sign, uniform) -- precise nudge buttons on the Edit tab
	if not sel then return say("Nothing selected - equip the BTool and tap a loaded asset") end
	local mode, step, objs = state.emode, math.abs(tonumber(stepBox.Text) or 1), sel.objs
	if mode == "scale" and not uniform then
		for _, o in ipairs(objs) do if o:IsA("Model") then return say("Models scale evenly - use Bigger/Smaller, or select a Part") end end
	end
	for _, o in ipairs(objs) do if not orig[o] then orig[o] = snap({ o }) end end
	local before, pv, ctr = snap(objs), groupPivot(objs), (bounds(objs))
	local ax = axis and (state.localAx and pv:VectorToWorldSpace(axis) or axis)
	local k = 1 + step / 100
	if uniform and sign < 0 then k = 1 / k end
	for _, o in ipairs(objs) do
		local cur = pivotOf(o)
		if uniform then
			if o:IsA("Model") then o:ScaleTo(o:GetScale() * k) else o.Size *= k meshMul(o, Vector3.one * k) end
			setPivot(o, CFrame.new(ctr + (cur.Position - ctr) * k) * cur.Rotation)
		elseif mode == "move" then
			setPivot(o, cur + ax * step * sign)
		elseif mode == "rotate" then
			local c = CFrame.new(ctr)
			setPivot(o, c * CFrame.fromAxisAngle(ax, math.rad(step * sign)) * c:Inverse() * cur)
		else
			local f = sign > 0 and k or 1 / k
			local v = Vector3.new(axis.X ~= 0 and f or 1, axis.Y ~= 0 and f or 1, axis.Z ~= 0 and f or 1)
			o.Size = o.Size * v meshMul(o, v)
		end
	end
	sel.e.edited = true
	if sel.part then for _, o in ipairs(objs) do epart[o] = true end end
	pushAction("edit", before, snap(objs))
	refresh() showHandles()
end
local function resetSel()
	if not sel then return say("Nothing selected") end
	local before = snap(sel.objs)
	for _, o in ipairs(sel.objs) do if orig[o] then restore(orig[o]) end end
	pushAction("reset", before, snap(sel.objs))
	say("Reset to how it was when loaded")
	showHandles()
end

-- edit tab widgets
local giveBtn = btn(epg, "Give BTool", UDim2.fromOffset(6, 4), UDim2.fromOffset(110, 28), true)
lbl(epg, "Equips it. Tap an asset you loaded, then drag Roblox's arrows", UDim2.fromOffset(122, 4), UDim2.new(1, -130, 0, 28), 10, GR)
lbl(epg, "Select:", UDim2.fromOffset(6, 40), UDim2.fromOffset(50, 26), 11, GR)
local selWhole = btn(epg, "Whole asset", UDim2.fromOffset(60, 38), UDim2.fromOffset(100, 28), true)
local selPart = btn(epg, "Part", UDim2.fromOffset(164, 38), UDim2.fromOffset(60, 28))
lbl(epg, "Mode:", UDim2.fromOffset(6, 74), UDim2.fromOffset(50, 26), 11, GR)
local mMove = btn(epg, "Move", UDim2.fromOffset(60, 72), UDim2.fromOffset(64, 28), true)
local mRot = btn(epg, "Rotate", UDim2.fromOffset(128, 72), UDim2.fromOffset(64, 28))
local mScale = btn(epg, "Scale", UDim2.fromOffset(196, 72), UDim2.fromOffset(64, 28))
local axBtn = btn(epg, "Axes: World", UDim2.fromOffset(266, 72), UDim2.fromOffset(100, 28))
lbl(epg, "Step:", UDim2.fromOffset(6, 108), UDim2.fromOffset(50, 26), 11, GR)
stepBox = box(epg, "1", UDim2.fromOffset(60, 106), UDim2.fromOffset(70, 28))
stepBox.Text = "1"
local stepHint = lbl(epg, "studs, drag snap", UDim2.fromOffset(136, 106), UDim2.fromOffset(120, 28), 10, GR)
local resetBtn = btn(epg, "Reset", UDim2.new(1, -150, 0, 106), UDim2.fromOffset(70, 28))
local deselBtn = btn(epg, "Deselect", UDim2.new(1, -76, 0, 106), UDim2.fromOffset(70, 28))
local AXES = { { "X-", Vector3.xAxis, -1 }, { "X+", Vector3.xAxis, 1 }, { "Y-", Vector3.yAxis, -1 }, { "Y+", Vector3.yAxis, 1 }, { "Z-", Vector3.zAxis, -1 }, { "Z+", Vector3.zAxis, 1 } }
for i, a in ipairs(AXES) do
	btn(epg, a[1], UDim2.fromOffset(6 + (i - 1) * 72, 140), UDim2.fromOffset(68, 30)).Activated:Connect(function() doEdit(a[2], a[3], false) end)
end
local bigBtn = btn(epg, "Bigger", UDim2.fromOffset(6, 176), UDim2.fromOffset(110, 28), true)
local smallBtn = btn(epg, "Smaller", UDim2.fromOffset(120, 176), UDim2.fromOffset(110, 28))
selLbl = lbl(epg, "Selected: nothing", UDim2.fromOffset(6, 212), UDim2.new(1, -12, 0, 34), 12)
lbl(epg, "With the BTool equipped a small bar (Move / Rotate / Scale / Whole-Part / Undo / Redo) shows on screen, so you can close this GUI. The Step box is the snap size for dragging. Save or copy edited versions from the Loaded tab.", UDim2.fromOffset(6, 252), UDim2.new(1, -12, 0, 60), 10, GR).TextYAlignment = Enum.TextYAlignment.Top

-- on-screen BTool bar (works while the main GUI is minimized)
barF = mk("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76), Size = UDim2.fromOffset(376, 38), BackgroundColor3 = BG, BorderSizePixel = 0, Visible = false }, gui)
rnd(barF, 10) mk("UIStroke", { Color = WH, Transparency = 0.7 }, barF)
bsc = mk("UIScale", {}, barF)
local bm = btn(barF, "Move", UDim2.fromOffset(4, 4), UDim2.fromOffset(58, 30), true)
local br = btn(barF, "Rotate", UDim2.fromOffset(66, 4), UDim2.fromOffset(58, 30))
local bs = btn(barF, "Scale", UDim2.fromOffset(128, 4), UDim2.fromOffset(58, 30))
local bw = btn(barF, "Whole", UDim2.fromOffset(190, 4), UDim2.fromOffset(58, 30))
local bu = btn(barF, "Undo", UDim2.fromOffset(252, 4), UDim2.fromOffset(58, 30))
local bd = btn(barF, "Redo", UDim2.fromOffset(314, 4), UDim2.fromOffset(58, 30))

local STEP = { move = { "1", "studs, drag snap" }, rotate = { "15", "degrees, drag snap" }, scale = { "10", "percent per press" } }
local function setMode(m)
	state.emode = m
	for _, x in ipairs({ { mMove, bm, "move" }, { mRot, br, "rotate" }, { mScale, bs, "scale" } }) do paint(x[1], m == x[3]) paint(x[2], m == x[3]) end
	stepBox.Text, stepHint.Text = STEP[m][1], STEP[m][2]
	showHandles()
end
local function setSelMode(w) state.whole = w paint(selWhole, w) paint(selPart, not w) bw.Text = w and "Whole" or "Part" paint(bw, not w) end
giveBtn.Activated:Connect(giveBTool)
for _, x in ipairs({ { mMove, "move" }, { mRot, "rotate" }, { mScale, "scale" }, { bm, "move" }, { br, "rotate" }, { bs, "scale" } }) do x[1].Activated:Connect(function() setMode(x[2]) end) end
selWhole.Activated:Connect(function() setSelMode(true) end)
selPart.Activated:Connect(function() setSelMode(false) end)
bw.Activated:Connect(function() setSelMode(not state.whole) end)
bu.Activated:Connect(function() undo() showHandles() end)
bd.Activated:Connect(function() redo() showHandles() end)
axBtn.Activated:Connect(function() state.localAx = not state.localAx axBtn.Text = state.localAx and "Axes: Local" or "Axes: World" paint(axBtn, state.localAx) showHandles() end)
bigBtn.Activated:Connect(function() doEdit(nil, 1, true) end)
smallBtn.Activated:Connect(function() doEdit(nil, -1, true) end)
resetBtn.Activated:Connect(resetSel)
deselBtn.Activated:Connect(clearSel)
end -- edit tab block

-- ===== results grid =====
addCell = function(it, parent, order)
	local cell = mk("TextButton", { Text = "", BackgroundColor3 = CELL, BorderSizePixel = 0, LayoutOrder = order, Name = "cell" }, parent)
	cell:SetAttribute("Id", it.id)
	rnd(cell, 8)
	if it.typeId == 3 then lbl(cell, "AUDIO", UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0.55, 0), 16, GR).TextXAlignment = Enum.TextXAlignment.Center
	else mk("ImageLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0.58, 0), ScaleType = Enum.ScaleType.Fit, Image = string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150", it.id) }, cell) end
	local sub = it.duration and string.format("%d:%02d", it.duration // 60, it.duration % 60) or it.creator
	lbl(cell, tostring(it.name) .. (sub and ("\n" .. tostring(sub)) or ""), UDim2.new(0, 3, 0.62, 0), UDim2.new(1, -6, 0.36, 0), 10)
	local on = isFav(it.id)
	local fb = btn(cell, on and "Faved" or "Fav", UDim2.new(1, -42, 0, 4), UDim2.fromOffset(38, 18), on)
	fb.Name, fb.TextSize = "fav", 9
	fb.Activated:Connect(function() toggleFav(it) end)
	cell.Activated:Connect(function() openPage(it) end)
end
local function runSearch(more)
	if more and (state.loading or not state.nextTok) then return end
	local info = TYPES[state.type]
	if not more then
		state.token += 1 state.nextTok, state.shown = nil, 0 grid.CanvasPosition = Vector2.zero
		for _, c in ipairs(grid:GetChildren()) do if c.Name == "cell" then c:Destroy() end end
	end
	local mine = state.token
	state.loading, moreBtn.Visible = true, false
	say("Searching...")
	task.spawn(function()
		local items, nxt = search(state.query, info, more and state.nextTok or nil)
		if mine ~= state.token then return end
		state.loading = false
		if not items then return say("Search failed" .. (req and "" or " (no request function)") .. " - try again, or use Load ID") end
		for _, it in ipairs(items) do state.shown += 1 addCell(it, grid, state.shown) end
		state.nextTok, moreBtn.Visible = nxt, nxt ~= nil
		say(state.shown == 0 and "No results" or (state.shown .. " results - tap one to open it"))
	end)
end
local function readIds(text)
	local ids = {}
	text = string.gsub(text, "https?://[^%s,]-/(%d+)[^%s,]*", "%1")
	for d in string.gmatch(text, "%d+") do if #d >= 5 then ids[#ids + 1] = tonumber(d) end end
	return ids
end
local function loadIds(text)
	local ids = readIds(text)
	if #ids == 0 then return say("Type an asset ID or paste a link") end
	task.spawn(function() for _, id in ipairs(ids) do handle({ id = id, name = "ID " .. fmt(id) }, false) task.wait(0.4) end end)
end
local function onSearch()
	local text = string.match(searchBox.Text, "^%s*(.-)%s*$")
	if text ~= "" and (string.match(text, "^[%d%s,;]+$") or string.find(text, "^https?://")) and #readIds(text) > 0 then return loadIds(text) end
	state.query = text
	runSearch(false)
end

-- ===== wiring =====
local function paintChips() for i, c in ipairs(chips) do paint(c, i == state.type) end end
for i, t in ipairs(TYPES) do
	local c = mk("TextButton", { Text = t.name, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, -6), Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0, LayoutOrder = i }, chipBar)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, c)
	rnd(c, 14) chips[i] = c
	c.Activated:Connect(function() state.type = i paintChips() onSearch() end)
end
paintChips() paint(tabStore, true)
tabStore.Activated:Connect(function() tabPaint("s") end)
tabLoaded.Activated:Connect(function() tabPaint("l") end)
tabFav.Activated:Connect(function() tabPaint("f") end)
tabEdit.Activated:Connect(function() tabPaint("e") end)
undoBtn.Activated:Connect(function() undo() showHandles() end)
redoBtn.Activated:Connect(function() redo() showHandles() end)
goBtn.Activated:Connect(onSearch)
searchBox.FocusLost:Connect(function(enter) if enter then onSearch() end end)
idBtn.Activated:Connect(function() loadIds(idBox.Text) end)
idBox.FocusLost:Connect(function(enter) if enter then loadIds(idBox.Text) end end)
moreBtn.Activated:Connect(function() runSearch(true) end)
sortBtn.Activated:Connect(function()
	state.sort = state.sort % #SORTS + 1
	sortBtn.Text = SORTS[state.sort][1] paint(sortBtn, state.sort ~= 1) onSearch()
end)
keepBtn.Activated:Connect(function() state.keep = not state.keep keepBtn.Text = state.keep and "Scripts: Keep" or "Scripts: Remove" paint(keepBtn, not state.keep) end)
loopBtn.Activated:Connect(function()
	state.loop = not state.loop loopBtn.Text = state.loop and "Loop: On" or "Loop: Off" paint(loopBtn, not state.loop)
	for _, e in ipairs(E) do pcall(function() if e.kind == "sound" or e.kind == "anim" then e.objs[1].Looped = state.loop end end) end
end)
toolBtn.Activated:Connect(function() state.asTool = not state.asTool toolBtn.Text = state.asTool and "As Tool: On" or "As Tool: Off" paint(toolBtn, state.asTool) end)
stopBtn.Activated:Connect(function() for _, e in ipairs(E) do if e.kind == "sound" or e.kind == "anim" then turn(e, false) end end say("Stopped all audio and animations") end)
local function setVol(d)
	vol = math.clamp(vol + d, 0, 5)
	for _, e in ipairs(E) do if e.kind == "sound" then e.objs[1].Volume = vol end end
	say("Volume " .. math.floor(vol * 100) .. "%")
end
volDn.Activated:Connect(function() setVol(-0.25) end)
volUp.Activated:Connect(function() setVol(0.25) end)

-- ===== screen fit, drag, resize grip =====
local px, py, want = 1e5, 16, 0.75
local function fit()
	local v = gui.AbsoluteSize
	if v.X < 50 then return end
	sc.Scale = math.clamp(want, 0.3, math.max(0.3, math.min(2.2, (v.X - 8) / W, (v.Y - 8) / H)))
	bsc.Scale = math.min(1, (v.X - 10) / 376)
	px = math.clamp(px, 4, math.max(4, v.X - W * sc.Scale - 4))
	py = math.clamp(py, 4, math.max(4, v.Y - H * sc.Scale - 4))
	main.Position = UDim2.fromOffset(px, py)
end
local links = { gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) }
local dm, ds, dp, dw, moved
local function begin(mode)
	return function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dm, ds, dp, dw, moved = mode, i.Position, Vector2.new(px, py), sc.Scale, false
			local c c = i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dm = nil c:Disconnect() end end)
		end
	end
end
header.InputBegan:Connect(begin("move")) minBtn.InputBegan:Connect(begin("move")) grip.InputBegan:Connect(begin("size"))
links[#links + 1] = UIS.InputChanged:Connect(function(i)
	if dm and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - ds
		if d.Magnitude > 8 then moved = true end
		if dm == "move" then px, py = dp.X + d.X, dp.Y + d.Y else want = math.clamp(dw + (d.X / W + d.Y / H) / 2, 0.3, 2.2) end
		fit()
	end
end)
local mini = false
minBtn.Activated:Connect(function()
	if moved then return end
	mini = not mini
	body.Visible, title.Visible, grip.Visible = not mini, not mini, not mini
	main.Size = mini and UDim2.fromOffset(44, 44) or UDim2.fromOffset(W, H)
	header.Size = mini and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 36)
	minBtn.Size = mini and UDim2.fromScale(1, 1) or UDim2.fromOffset(28, 26)
	minBtn.Position = mini and UDim2.new() or UDim2.new(1, -62, 0, 5)
	xBtn.Visible = not mini
	minBtn.Text = mini and "CS" or "-"
end)

local function closeAll()
	state.token += 1
	clearSel()
	if btool then pcall(btool.Destroy, btool) end
	pcall(proxy.Destroy, proxy)
	for _, c in ipairs(links) do c:Disconnect() end
	refresh = function() end
	for i = #E, 1, -1 do pcall(del, E[i]) end
	gui:Destroy()
end
genv.CreatorLoaderCleanup = closeAll
xBtn.Activated:Connect(function() dlg.Visible = true end)
noBtn.Activated:Connect(function() dlg.Visible = false end)
yesBtn.Activated:Connect(closeAll)

task.defer(fit) fit()
refresh() refreshFavs()
if not req then say("No request function in this executor - search won't work, Load ID still does") end
runSearch(false)

