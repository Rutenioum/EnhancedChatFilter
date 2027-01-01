-- ECF
local addonName, ecf = ...
local B, L, C = unpack(ecf)

local _G = _G
-- Lua
local floor, format, ipairs, max, min, next, pairs, pcall, print, select, sort, tconcat, tonumber, tostring, type =
	math.floor, format, ipairs, math.max, math.min, next, pairs, pcall, print, select, table.sort, table.concat, tonumber, tostring, type
-- WoW
local GetCurrencyLink = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyLink
local GetCurrencyInfo = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemIconByID = (C_Item and C_Item.GetItemIconByID) or _G.GetItemIcon
local GetTime = GetTime
local ITEMS = _G.ITEMS or "ITEMS"
local CURRENCY = _G.CURRENCY or "CURRENCY"

-- Default Options
local defaults = {
	manualBlockedPlayers = {},
	enableAutoLearn = true, autoLearnLevel = 4,
	autoLearnWhitelist = {},
	autoLearnDB = {pre = {}, plist = {}, scores = {}},
	enableItemLinkFilter = true, itemLinkThreshold = 3,
	enableTradeLinkFilter = true, tradeLinkThreshold = 3,
	ui = {scale = 1},
	enableSymbolFilter = true,
	enableSystemFilter = true, enableUIErrorsFilter = true, systemWordList = {},
	hidePublicInDungeon = false, hidePublicInBattleground = false, instanceHiddenChannels = {},
	allowChannelList = {}, allowWordList = {},
	bubbleMode = "city", bubbleCityMigrated = true, language = "auto",
	enableBlockAutoReply = false, blockAutoReplyText = "",
	enableEmoteTagFilter = true, emoteTagThreshold = 3,
	enableCrossRepeat = false, crossRepeatWindow = 15,
	exemptions = {friends = true, guild = false, group = false},
	channelMatrix = {
		channel = {keyword = true, ["repeat"] = true},
		say = {keyword = true, ["repeat"] = true},
		whisper = {keyword = true, ["repeat"] = true},
		party = {keyword = false, ["repeat"] = true},
		raid = {keyword = false, ["repeat"] = true},
		instance = {keyword = false, ["repeat"] = true},
	},
	enableDND = true, -- DND
	enableLowLevelFilter = true,
	enableCFA = true, -- Achievement Filter
	enableMSF = false, -- Monster Say Filter
	enableAggressive = false, -- Aggressive Filter
	enableRepeat = true, -- repeatFilter
	enableMergeRepeat = true,
	enableBurstFilter = true,
	enableInvite = false, -- block invite from strangers
	enableLanguage = false, -- block other languages, like common/orcish
	enableCommunity = false, -- block community invite
	repeatFilterGroup = true, -- repeatFilter enabled in group and raid
	addonRAF = false, -- RaidAlert Filter
	addonQRF = false, -- Quest/Group Report Filter
	blackWordList = {},
	syncedPresetKeys = {},
	totalBlackWordsFiltered = 0, -- total blackWord filtered if keywords cleanup enabled, false if disabled
	lesserBlackWordThreshold = 3, -- in lesserBlackWord
	blackWordFilterGroup = false, -- blackWord enabled in group and raid
	lootItemFilterList = {}, -- item list, [id] = true
	lootCurrencyFilterList = {}, -- Currency list, [id] = true
	lootQualityMin = 0, -- loot quality filter, 0..4 = poor..epic
	advancedConfig = false, -- legacy saved key kept for compatibility
	blockedPlayers = {}, -- blocked players list, [serverName] = {[guid] = times}
	blockedMsgs = {}, -- blocked players' msgs, [serverName] = {[msg] = times}
	minimap = {hide = false, minimapPos = 225}, -- minimap button state, managed by LibDBIcon
}

local function CopyDefaults(src)
	if type(src) ~= "table" then return src end
	local dst = {}
	for k, v in pairs(src) do
		dst[k] = CopyDefaults(v)
	end
	return dst
end

local function Trim(s)
	if type(s) ~= "string" then return "" end
	return (s:match("^%s*(.-)%s*$")) or ""
end

-- http://www.wowwiki.com/USERAPI_StringHash
local function StringHash(text)
	local counter, len = 1, #text
	for i = 1, len, 3 do
		counter = ((counter*8161)%4294967279) +  -- 2^32 - 17: Prime!
			(text:byte(i)*16776193) +
			((text:byte(i+1) or (len-i+256))*8372226) +
			((text:byte(i+2) or (len-i+256))*3932164)
	end
	return counter%4294967291 -- 2^32 - 5: Prime (and different from the prime in the loop)
end

function B:StringHash(text) return StringHash(text) end

--------------- Item Info Cache ---------------
-- GetItemInfo() returns nil if it's not available locally and requires a query to the server.
-- ItemInfoRequested: [id] = value.
-- value = 0: newly added, can be invalid;
--         1: default config in DB, change to link.
local function GetItemLinkByID(id)
	if not GetItemInfo then return nil end
	local _, link = GetItemInfo(id)
	return link
end

local ItemInfoRequested = {}
B:AddEventScript("GET_ITEM_INFO_RECEIVED", function(self, _, id)
	local v = ItemInfoRequested[id]
	if not v then return end
	local link = GetItemLinkByID(id)
	if v == 0 then -- while adding
		if link then -- if valid
			C.db.lootItemFilterList[id] = link
		else
			print(format(L["NotExists"], ITEMS, id))
		end
	elseif v == 1 then -- change true to link
		if link then C.db.lootItemFilterList[id] = link end
	end
	ItemInfoRequested[id] = nil
	if C.OnLootFilterUpdated then
		pcall(C.OnLootFilterUpdated, C, id, link)
	end
end)

-- Make sure that blackWord won't be filtered by filterCharList and utf-8 list
local function CheckSingleWord(blackWord, isRegex)
	local newWord = B.utf8replace(blackWord)
	if not isRegex then newWord = newWord:gsub(B.RegexCharList, "") end
	if newWord ~= blackWord or blackWord == "" then return true end
end

local function ParseKeyword(word, regex)
	if regex then
		if not CheckSingleWord((word:gsub("&","A"):gsub("＆","A")), true) and pcall(string.find, "", word) then return word end
	elseif word:find("&",1,true) or word:find("＆",1,true) then
		local parts, seen = {}, {}
		for part in (word:gsub("＆","&").."&"):gmatch("(.-)&") do
			part = Trim(part):upper()
			if CheckSingleWord(part) then return end
			if not seen[part] then parts[#parts+1], seen[part] = part, true end
		end
		if #parts >= 2 then return table.concat(parts,"&"), true end
	elseif not CheckSingleWord(word) then
		return word:upper()
	end
end

local function ChannelName(name)
	return Trim((name:gsub("^%s*%d+%.%s*", "")))
end

local function ParseAllow(text, channels)
	local list = {}
	for raw in text:gsub("，",","):gsub("；",";"):gmatch("[^,;\r\n]+") do
		local value = channels and ChannelName(raw) or Trim(raw)
		local key = channels and value:lower() or B.SmartRules.Clean(value)
		if key ~= "" then list[key] = value end
	end
	return list
end

local function AllowText(list)
	local values = {}
	if type(list) == "table" then
		for _, value in pairs(list) do
			if type(value) == "string" then values[#values+1] = value end
		end
	end
	table.sort(values)
	return table.concat(values, ", ")
end

function C:GetAllowChannelsText() return AllowText(self.db.allowChannelList) end
function C:GetAllowWordsText() return AllowText(self.db.allowWordList) end
function C:SetAllowChannelsFromText(text)
	self.db.allowChannelList = ParseAllow(text, true)
	self:RefreshInstancePublicChannels()
end
function C:SetAllowWordsFromText(text) self.db.allowWordList = ParseAllow(text) end
function C:GetAllowWordCount()
	local n = 0
	for _ in pairs(self.db.allowWordList) do n = n+1 end
	return n
end
function C:IsChannelAllowed(name)
	if not B:IsReadable(name) or type(name) ~= "string" then return false end
	return self.db.allowChannelList[ChannelName(name):lower()] ~= nil
end
function C:MatchesAllowWord(line)
	for word in pairs(self.db.allowWordList) do
		if line:find(word, 1, true) then return true end
	end
	return false
end

local function RefreshKeywordCleanupFlag()
	if not C.db or not C.db.totalBlackWordsFiltered then
		C.shouldEnableKeywordCleanup = false
		return
	end
	local sum = 0
	for _, v in pairs(C.db.blackWordList) do
		if not v.disabled and not v.lesser then sum = sum + 1 end
	end
	C.shouldEnableKeywordCleanup = sum > 50
end

local anchors = {TOPLEFT=true, TOP=true, TOPRIGHT=true, LEFT=true, CENTER=true,
	RIGHT=true, BOTTOMLEFT=true, BOTTOM=true, BOTTOMRIGHT=true}

local function Finite(n)
	return type(n) == "number" and n > -math.huge and n < math.huge
end

local function WindowScale(value)
	local n = tonumber(value)
	return Finite(n) and max(16, min(25, floor(n*20 + 0.5))) / 20 or 1
end

local function LinkThreshold(value)
	local n = tonumber(value)
	return Finite(n) and max(2, min(6, floor(n))) or 3
end

local languageNames = {enUS="English", zhCN="简体中文", zhTW="繁體中文"}
local function Language(value)
	return languageNames[value] and value or "auto"
end

function C:GetLanguageChoices()
	return {{"auto", L["LanguageAuto"]}, {"zhCN", languageNames.zhCN}, {"zhTW", languageNames.zhTW}, {"enUS", languageNames.enUS}}
end

function C:GetLanguageDisplayLabel(code)
	if languageNames[code] then return languageNames[code] end
	return format(L["LanguageAutoFmt"], languageNames[B:ResolveLocale("auto")])
end

local function SanitizeAutoReplyText(text)
	if type(text) ~= "string" then return "" end
	text = Trim(text:gsub("[%c|]", ""))
	local pos = 1
	while pos <= #text and pos <= 180 do
		local code, size = B.ReadCodepoint(text, pos)
		if not code or pos + size > 181 then break end
		pos = pos + size
	end
	return Trim(text:sub(1, pos-1))
end

function C:GetBlockAutoReplyText()
	return SanitizeAutoReplyText(self.db.blockAutoReplyText)
end

local function TradeLinkThreshold(value)
	local n = tonumber(value)
	return Finite(n) and max(1, min(6, floor(n))) or 3
end

local function ValidPosition(p)
	return type(p) == "table" and anchors[p.point] and anchors[p.relativePoint] and Finite(p.x) and Finite(p.y)
end

function C:SaveWindowPosition(point, relativePoint, x, y)
	local p = {point=point, relativePoint=relativePoint, x=x, y=y}
	if not ValidPosition(p) then return end
	p.x, p.y = floor(x+0.5), floor(y+0.5)
	self.db.ui.point = p
end

function C:ResetWindowLayout()
	self.db.ui.point = nil
	self:SetSetting("uiScale", 1)
end

local function RealmKey(name)
	return (name:gsub("%s+", "")):lower()
end

function C:NormalizePlayerName(input, server)
	if not B:IsReadable(input) or type(input) ~= "string" then return end
	local name = Trim(input):gsub("%s+", " ")
	if name == "" or name:find("|", 1, true) then return end
	if not name:find("[- ]") and B:IsReadable(server) and Trim(server) ~= "" then
		name = name .. "-" .. Trim(server)
	end
	local short, realm = name:match("^([^%-]+)%-(.+)$")
	if short then
		local home = GetRealmName()
		if B:IsReadable(home) and type(home) == "string" and RealmKey(home) == RealmKey(realm) then
			name = short
		else
			name = short .. "-" .. realm:gsub("%s+", "")
		end
	end
	return name:lower(), name
end

function C:IsForeverClient()
	if not GetBuildInfo then return false end
	local _, _, _, toc = GetBuildInfo()
	toc = tonumber(toc) or 0
	return toc >= 16000 and toc < 20000
end

function C:GetUnitPlayerName(unit)
	if not UnitName or not B:IsReadable(unit) then return end
	local first, second = UnitName(unit)
	if not B:IsReadable(first, second) or type(first) ~= "string" or first == "" then return end
	if self:IsForeverClient() and not first:find(" ", 1, true) and type(second) == "string" and second ~= "" then
		local home = GetRealmName()
		if B:IsReadable(home) and type(home) == "string" and RealmKey(home) == RealmKey(second) then
			return first, nil
		end
		return first .. " " .. second, nil
	end
	return first, second
end

function C:IsOwnPlayer(key)
	if not key then return false end
	return key == self:NormalizePlayerName(GetUnitName("player"))
		or key == self:NormalizePlayerName(self:GetUnitPlayerName("player"))
end

function C:IsPlayerManuallyBlocked(name, server)
	local list = self.db and self.db.manualBlockedPlayers
	if not list or not next(list) then return false end
	local key = self:NormalizePlayerName(name, server)
	return key ~= nil and list[key] ~= nil
end

local function PlayersChanged()
	if C.OnManualBlockedPlayersChanged then pcall(C.OnManualBlockedPlayersChanged, C) end
end

function C:AddManualBlockedPlayer(name, server)
	local key, display = self:NormalizePlayerName(name, server)
	if not key then return false, L["PlayerInvalid"] end
	if self:IsOwnPlayer(key) then return false, L["PlayerSelf"] end
	if self.db.manualBlockedPlayers[key] then return false, L["PlayerDuplicate"] end
	self.db.manualBlockedPlayers[key] = {name=display, added=time and time() or 0}
	PlayersChanged()
	return true, display
end

function C:RemoveManualBlockedPlayer(name)
	local key = self:NormalizePlayerName(name)
	if not key or not self.db.manualBlockedPlayers[key] then return false end
	self.db.manualBlockedPlayers[key] = nil
	PlayersChanged()
	return true
end

function C:ToggleManualBlockedPlayer(name, server)
	local key, display = self:NormalizePlayerName(name, server)
	if key and self:RemoveManualBlockedPlayer(key) then return false, display end
	local ok, result = self:AddManualBlockedPlayer(name, server)
	if ok then return true, result end
	return nil, result
end

function C:ClearManualBlockedPlayers()
	self.db.manualBlockedPlayers = {}
	PlayersChanged()
end

local function PlayerEntries(list, search)
	local entries, total, query = {}, 0, Trim(search):lower()
	for key, entry in pairs(list) do
		total = total + 1
		if key:find(query, 1, true) then
			entries[#entries+1] = {key=key, name=entry.name, added=entry.added}
		end
	end
	sort(entries, function(a,b)
		if a.added == b.added then return a.name < b.name end
		return a.added > b.added
	end)
	return entries, total
end

function C:GetManualBlockedPlayerEntries(search)
	return PlayerEntries(self.db.manualBlockedPlayers, search)
end

local function CleanPlayers(list)
	local players = {}
	for key, entry in pairs(list) do
		if Trim(key) ~= "" and type(entry) == "table" then
			local normalized, display = C:NormalizePlayerName(entry.name)
			if normalized then
				local added = tonumber(entry.added)
				players[normalized] = {name=display, added=Finite(added) and added or 0}
			end
		end
	end
	return players
end

local thresholds = {0.02, 0.30, 1, 2, 3.30}
local function LearnLevel(n)
	n = tonumber(n)
	return Finite(n) and max(1, min(5, floor(n))) or 4
end

function C:GetAutoLearnThreshold()
	return thresholds[self.db.autoLearnLevel]
end

function C:IsPlayerAutoLearnWhitelisted(name)
	local list = self.db.autoLearnWhitelist
	if not next(list) then return false end
	local key = self:NormalizePlayerName(name)
	return key ~= nil and list[key] ~= nil
end

function C:NotifyAutoLearn(countsOnly)
	if self.OnAutoLearnUpdated then pcall(self.OnAutoLearnUpdated, self, countsOnly) end
end

function C:AddAutoLearnWhitelist(name)
	local key, display = self:NormalizePlayerName(name)
	if not key then return false, L["PlayerInvalid"] end
	if self:IsOwnPlayer(key) then return false, L["PlayerSelf"] end
	if self.db.autoLearnWhitelist[key] then return false, L["LearnDuplicate"] end
	self.db.autoLearnWhitelist[key] = {name=display, added=time()}
	B.Learner:ForgetName(key)
	self:NotifyAutoLearn()
	return true, display
end

function C:RemoveAutoLearnWhitelist(name)
	local key = self:NormalizePlayerName(name)
	if not key or not self.db.autoLearnWhitelist[key] then return false end
	self.db.autoLearnWhitelist[key] = nil
	self:NotifyAutoLearn()
	return true
end

function C:ClearAutoLearnWhitelist()
	self.db.autoLearnWhitelist = {}
	self:NotifyAutoLearn()
end

function C:GetAutoLearnWhitelistEntries(search)
	return PlayerEntries(self.db.autoLearnWhitelist, search)
end

function C:ClearAutoLearnData()
	B.Learner:Reset()
	self:NotifyAutoLearn()
end

function C:GetAutoLearnStats()
	return B.Learner:Stats()
end

-- Initialize and convert old config to new one
B:AddInitScript(function()
	if type(ecfDB) ~= "table" or next(ecfDB) == nil then
		ecfDB = CopyDefaults(defaults)
	end
	C.db = ecfDB
	local migrateBubble = C.db.bubbleCityMigrated ~= true
	local migrate = type(C.db.channelMatrix) ~= "table"
	for k in pairs(C.db) do
		if defaults[k] == nil then C.db[k] = nil end -- remove old keys
	end
	for k, v in pairs(defaults) do
		if C.db[k] == nil then C.db[k] = CopyDefaults(v) end
	end
	local db = C.db
	for _, key in ipairs({"hidePublicInDungeon", "hidePublicInBattleground", "enableBlockAutoReply", "enableLowLevelFilter", "enableEmoteTagFilter", "enableAutoLearn", "enableItemLinkFilter", "enableTradeLinkFilter", "enableSymbolFilter", "enableSystemFilter", "enableUIErrorsFilter", "enableCrossRepeat", "enableMergeRepeat", "enableBurstFilter", "blackWordFilterGroup", "repeatFilterGroup"}) do
		if type(db[key]) ~= "boolean" then db[key] = defaults[key] end
	end
	local saved, seen = {}, {}
	if type(db.instanceHiddenChannels) == "table" then
		for _, entry in pairs(db.instanceHiddenChannels) do
			if type(entry) == "table" and type(entry.frame) == "number" and entry.frame >= 1
				and entry.frame % 1 == 0 and type(entry.channel) == "string" and entry.channel ~= "" then
				local key = entry.frame .. ":" .. entry.channel:lower()
				if not seen[key] then
					saved[#saved+1] = {frame=entry.frame, channel=entry.channel}
					seen[key] = true
				end
			end
		end
	end
	db.instanceHiddenChannels = saved
	db.allowChannelList = ParseAllow(C:GetAllowChannelsText(), true)
	db.allowWordList = ParseAllow(C:GetAllowWordsText())
	local function repair(target, template)
		for k, v in pairs(template) do
			if type(target[k]) ~= type(v) then target[k] = CopyDefaults(v) end
			if type(v) == "table" then repair(target[k], v) end
		end
	end
	repair(db, {syncedPresetKeys = {}, blackWordList = {}, channelMatrix = defaults.channelMatrix, exemptions = defaults.exemptions,
		systemWordList = {}, manualBlockedPlayers = {}, lootItemFilterList = {}, ui = {},
		autoLearnWhitelist = {}, autoLearnDB = defaults.autoLearnDB})
	for key, value in pairs(db.syncedPresetKeys) do
		if type(key) ~= "string" or Trim(key) == "" or value ~= true then db.syncedPresetKeys[key] = nil end
	end
	db.itemLinkThreshold = LinkThreshold(db.itemLinkThreshold)
	db.tradeLinkThreshold = TradeLinkThreshold(db.tradeLinkThreshold)
	db.ui.scale = WindowScale(db.ui.scale)
	if not ValidPosition(db.ui.point) then db.ui.point = nil end
	db.manualBlockedPlayers = CleanPlayers(db.manualBlockedPlayers)
	db.autoLearnWhitelist = CleanPlayers(db.autoLearnWhitelist)
	db.autoLearnLevel = LearnLevel(db.autoLearnLevel)
	if migrate then
		for _, group in ipairs({"party", "raid", "instance"}) do
			local row = db.channelMatrix[group]
			row.keyword, row["repeat"] = db.blackWordFilterGroup, db.repeatFilterGroup
		end
	end
	for word, enabled in pairs(db.systemWordList) do
		if type(word) ~= "string" or Trim(word) == "" or enabled ~= true then db.systemWordList[word] = nil end
	end
	if migrateBubble or (db.bubbleMode ~= "off" and db.bubbleMode ~= "city" and db.bubbleMode ~= "all") then
		db.bubbleMode = defaults.bubbleMode
	end
	db.bubbleCityMigrated = true
	db.language = Language(db.language)
	B:SelectLocale(db.language)
	db.blockAutoReplyText = SanitizeAutoReplyText(db.blockAutoReplyText)
	db.emoteTagThreshold = LinkThreshold(db.emoteTagThreshold)
	db.crossRepeatWindow = max(5, min(60, floor(tonumber(db.crossRepeatWindow) or 15)))
	-- Repair a corrupted minimap table without touching any other saved setting
	local mm = C.db.minimap
	if type(mm) ~= "table" then
		mm = {}
		C.db.minimap = mm
	end
	if type(mm.hide) ~= "boolean" then mm.hide = defaults.minimap.hide end
	if type(mm.minimapPos) ~= "number" then mm.minimapPos = defaults.minimap.minimapPos end

	for id, info in pairs(C.db.lootItemFilterList) do
		if info == true then ItemInfoRequested[id] = 1 end
	end

	-- Cleanup blackwordsList: Remove rarely used keywords
	if C.db.totalBlackWordsFiltered then
		RefreshKeywordCleanupFlag()
		if C.shouldEnableKeywordCleanup and C.db.totalBlackWordsFiltered > 1000 then
			for k, v in pairs(C.db.blackWordList) do
				if not v.disabled and not v.lesser and not v.count then
					C.db.blackWordList[k] = nil
				elseif not v.disabled then
					v.count = nil
				end
			end
			C.db.totalBlackWordsFiltered = 0
			RefreshKeywordCleanupFlag()
		end
	end
	C:SyncDefaultKeywordPresets()
end)

--------------- Config & Stats API ---------------
local DEFAULT_DISPLAY_NAME = "EnhancedChatFilter Forever"

function C:GetDisplayName()
	local name = L["AddonDisplayName"]
	if name and name ~= "AddonDisplayName" then return name end
	local title
	if C_AddOns and C_AddOns.GetAddOnMetadata then
		title = C_AddOns.GetAddOnMetadata(addonName, "Title")
	elseif _G.GetAddOnMetadata then
		title = _G.GetAddOnMetadata(addonName, "Title")
	end
	if type(title) == "string" and title ~= "" then
		return title
	end
	return DEFAULT_DISPLAY_NAME
end

function C:GetVersion()
	if C_AddOns and C_AddOns.GetAddOnMetadata then
		return C_AddOns.GetAddOnMetadata(addonName, "Version") or ""
	end
	if _G.GetAddOnMetadata then
		return _G.GetAddOnMetadata(addonName, "Version") or ""
	end
	return ""
end

function C:FormatVersion()
	local ver = C:GetVersion()
	if ver == "" then return "" end
	if ver:match("^[vV]") then return ver end
	return "v" .. ver
end

function C:GetSetting(key)
	if not C.db then return nil end
	if key == "uiScale" then return C.db.ui.scale end
	if key == "minimapButton" then
		return not C.db.minimap.hide
	elseif key == "autoCleanup" then
		return type(C.db.totalBlackWordsFiltered) == "number"
	end
	return C.db[key]
end

function C:SetSetting(key, value)
	if not C.db then return end
	if key == "minimapButton" then
		C:SetMinimapButtonShown(not not value)
	elseif key == "autoCleanup" then
		C.db.totalBlackWordsFiltered = value and 0 or false
		if not value then
			for _, v in pairs(C.db.blackWordList) do v.count = nil end
		end
		RefreshKeywordCleanupFlag()
	elseif key == "autoLearnLevel" then
		self.db.autoLearnLevel = LearnLevel(value)
	elseif key == "language" then
		self.db.language = Language(value)
		B:SelectLocale(self.db.language)
	elseif key == "blockAutoReplyText" then
		self.db.blockAutoReplyText = SanitizeAutoReplyText(value)
	elseif key == "emoteTagThreshold" then
		self.db.emoteTagThreshold = LinkThreshold(value)
	elseif key == "itemLinkThreshold" then
		C.db.itemLinkThreshold = LinkThreshold(value)
	elseif key == "tradeLinkThreshold" then
		C.db.tradeLinkThreshold = TradeLinkThreshold(value)
	elseif key == "uiScale" then
		C.db.ui.scale = WindowScale(value)
		if C.ApplyWindowLayout then C:ApplyWindowLayout() end
	elseif key == "lesserBlackWordThreshold" then
		local n = floor(tonumber(value) or 3)
		if n < 2 then n = 2 elseif n > 5 then n = 5 end
		C.db.lesserBlackWordThreshold = n
	elseif key == "hidePublicInDungeon" or key == "hidePublicInBattleground" then
		C.db[key] = value == true
		C:RefreshInstancePublicChannels(true)
	elseif key == "bubbleMode" then
		if value ~= "off" and value ~= "city" and value ~= "all" then return end
		if value == C.db.bubbleMode then return end
		C.db.bubbleMode = value
		C:ApplyBubbleMode(value == "off")
	elseif key == "crossRepeatWindow" then
		C.db.crossRepeatWindow = max(5, min(60, floor(tonumber(value) or 15)))
	elseif key == "lootQualityMin" then
		local n = floor(tonumber(value) or 0)
		if n < 0 then n = 0 elseif n > 4 then n = 4 end
		C.db.lootQualityMin = n
	else
		C.db[key] = value
		if key == "enableCommunity" then
			B:ApplyCommunitySetting(value)
		end
	end
	if C.OnConfigChanged then
		pcall(C.OnConfigChanged, C, key, value)
	end
end

local GENERAL_FILTER_KEYS = {
	"hidePublicInDungeon", "hidePublicInBattleground",
	"enableDND", "enableLowLevelFilter", "enableSymbolFilter", "enableEmoteTagFilter",
	"enableItemLinkFilter", "enableTradeLinkFilter",
	"enableCFA", "enableAggressive", "enableMSF", "enableLanguage",
	"enableRepeat", "enableCrossRepeat", "enableMergeRepeat", "enableBurstFilter",
	"enableInvite", "enableCommunity", "addonRAF", "addonQRF",
}

function C:GetGeneralStats()
	local enabled = 0
	for _, key in ipairs(GENERAL_FILTER_KEYS) do
		if self.db and self.db[key] then enabled = enabled + 1 end
	end
	local playerCount = 0
	if self.db then for _ in pairs(self.db.manualBlockedPlayers) do playerCount = playerCount + 1 end end
	local disabled = 0
	local keywordCount, lesserCount, regexCount = 0, 0, 0
	if C.db and C.db.blackWordList then
		for _, v in pairs(C.db.blackWordList) do
			keywordCount = keywordCount + 1
			if v.disabled then disabled = disabled + 1 end
			if v.lesser then lesserCount = lesserCount + 1 end
			if v.regex then regexCount = regexCount + 1 end
		end
	end
	return {
		enabledFilters = enabled, totalFilters = #GENERAL_FILTER_KEYS,
		keywordCount = keywordCount,
		enabledKeywordCount = keywordCount - disabled, disabledKeywordCount = disabled,
		lesserCount = lesserCount,
		regexCount = regexCount,
		blockedCount = C.sessionBlockedCount or 0,
		secretSkipped = C.sessionSecretSkipped or 0, chatLockedDown = B:IsChatLockedDown(),
		manualPlayerCount = playerCount,
		historyCount = C.blockedHistory and #C.blockedHistory or 0,
	}
end

--------------- Keyword API ---------------
function C:UpdateBlackWord(oldKey, word, isRegex, isLesser)
	local list = self.db.blackWordList
	local old = list[oldKey]
	if not old then return false, L["KeywordNotFound"] end
	word = Trim(word)
	local parsed, combo = ParseKeyword(word, isRegex)
	if combo then isLesser = false end
	if not parsed then
		return false, format(L["IncludeAutofilteredWord"], word)
	end
	local key = parsed
	if key ~= oldKey and list[key] then return false, format(L["KeywordDuplicate"], key) end
	local entry = {combo=combo, disabled=old.disabled, regex=isRegex or nil, lesser=isLesser or nil}
	if (not not old.lesser) == (not not isLesser) then entry.count = old.count end
	if key ~= oldKey then list[oldKey] = nil end
	list[key] = entry
	RefreshKeywordCleanupFlag()
	return true, key
end

function C:AddBlackWord(word, isRegex, isLesser)
	word = Trim(word)
	local parsed, combo = ParseKeyword(word, isRegex)
	if combo then isLesser = false end
	if not parsed then
		return false, format(L["IncludeAutofilteredWord"], word)
	end
	local tbl = {combo=combo}
	if isLesser then tbl.lesser = true end
	if isRegex then tbl.regex = true end
	local storedKey = parsed
	local old = C.db.blackWordList[storedKey]
	if old and (not not old.lesser) == (not not isLesser) then tbl.count = old.count end
	C.db.blackWordList[storedKey] = tbl
	RefreshKeywordCleanupFlag()
	return true, storedKey, old and old.disabled == true
end

function C:BatchAddBlackWords(text, isRegex, isLesser)
	if type(text) ~= "string" then return 0, {}, {}, 0 end
	local normalized = text:gsub("\r\n", "\n"):gsub("\r", "\n")
	if not isRegex then
		-- Support English/Chinese commas and semicolons in addition to newlines
		normalized = normalized:gsub("\239\188\140", "\n") -- ，
			:gsub("\239\188\155", "\n") -- ；
			:gsub("[,;]", "\n")
	end
	local addedKeys, failedWords, restored = {}, {}, 0
	for piece in normalized:gmatch("([^\n]+)") do
		local word = Trim(piece)
		if word ~= "" then
			local ok, res, reenabled = C:AddBlackWord(word, isRegex, isLesser)
			if reenabled then restored = restored + 1 end
			if ok then
				addedKeys[#addedKeys + 1] = res
			else
				failedWords[#failedWords + 1] = word
			end
		end
	end
	return #addedKeys, failedWords, addedKeys, restored
end

function C:IsChineseLocale()
	local locale = B.locale
	return locale == "zhCN" or locale == "zhTW"
end

function C:GetKeywordPresets()
	if not self:IsChineseLocale() then return {} end
	local tw = B.locale == "zhTW"
	return {
		{id="enchant", title=L["PresetEnchant"], defaultChecked=true,
			regex={"附[%.%s]+[魔磨]"},
			normal=tw and {"平價附魔","活人附魔","圖全","單15&雙25","胸4屬&鞋8速","來料代工&圖紙全"}
				or {"平价附魔","活人附魔","图全","单15&双25","胸4属&鞋8速","来料代工&图纸全"},
			lesser=tw and {"附魔","100治療","150法力","150生命","65法傷","65法強","十字軍","啟示","恢復","洞察","灼熱","全圖紙","附魔武器","治療強度","代工"}
				or {"附魔","100治疗","150法力","150生命","65法伤","65法强","十字军","启示","恢复","洞察","灼热","全图纸","附魔武器","治疗强度","代工"},
		},
		{id="lockbox", title=L["PresetLockbox"], defaultChecked=true,
			normal=tw and {"幫開箱","收各種箱","人在秒收"}
				or {"帮开箱","收各种箱","人在秒收"},
			lesser=tw and {"恆金","瑟銀","秘銀","採集","高價收","貨到付款","低價出"}
				or {"恒金","瑟银","秘银","采集","高价收","货到付款","低价出"},
		},
		{id="ads", title=L["PresetAds"], defaultChecked=true,
			regex=tw and {"代.+練"}
				or {"代.+练"},
			normal=tw and {"全需","打工到位","打工已滿","打工滿","點菜","睡袋任務","紅果隊","野外睡袋","包畢業","帶刷","躺屍","出租自己","FS大水","賣水&1G","賣水&1金","大水&1G","採蓮","包JJ","吃螃蟹","懂的都懂"}
				or {"全需","打工到位","打工已满","打工满","点菜","睡袋任务","红果队","野外睡袋","包毕业","带刷","躺尸","出租自己","FS大水","卖水&1G","卖水&1金","大水&1G","采莲","包JJ","吃螃蟹","懂的都懂"},
			lesser=tw and {"VX","大哥","效率","歡迎諮詢","佬哥","真人","裝等提升","消費","現貨","老闆","工作室","包教"}
				or {"VX","大哥","效率","欢迎咨询","佬哥","真人","装等提升","消费","现货","老板","工作室","包教"},
		},
		{id="guild", title=L["PresetGuild"], defaultChecked=false,
			normal=tw and {"入會私聊","諮詢入會","歡迎小號","氣氛和諧","和諧友愛","招新","收新","招各種","十年老牌","小姐姐相伴"}
				or {"入会私聊","咨询入会","欢迎小号","气氛和谐","和谐友爱","招新","收新","招各种","十年老牌","小姐姐相伴"},
		},
	}
end

function C:SyncDefaultKeywordPresets(silent)
	if not self.db or not self:IsChineseLocale() then return 0 end
	local synced = self.db.syncedPresetKeys
	local added = 0
	for _, pack in ipairs(self:GetKeywordPresets()) do
		if pack.defaultChecked ~= false then
			for _, kind in ipairs({"regex", "normal", "lesser"}) do
				local isRegex = kind == "regex"
				for _, word in ipairs(pack[kind] or {}) do
					local key = ParseKeyword(word, isRegex)
					if key and not synced[key] then
						if not self.db.blackWordList[key] then
							if self:AddBlackWord(word, isRegex, kind == "lesser") then
								added = added + 1
							end
						end
						synced[key] = true
					end
				end
			end
		end
	end
	if added > 0 and not silent then
		print("|cffff9933ECF|r", format(L["PresetAutoSynced"], added))
	end
	return added
end

function C:ImportKeywordPresets(packIds)
	local selected, added, skipped = {}, 0, 0
	for key, value in pairs(packIds or {}) do
		if type(key) == "number" then selected[value] = true else selected[key] = value end
	end
	for _, pack in ipairs(self:GetKeywordPresets()) do
		if (not packIds and pack.defaultChecked ~= false) or selected[pack.id] then
			for _, kind in ipairs({"regex", "normal", "lesser"}) do
				for _, word in ipairs(pack[kind] or {}) do
					local key = ParseKeyword(word, kind == "regex")
					if key and pack.defaultChecked ~= false then self.db.syncedPresetKeys[key] = true end
					if self.db.blackWordList[key] then
						skipped = skipped + 1
					elseif self:AddBlackWord(word, kind == "regex", kind == "lesser") then
						added = added + 1
					end
				end
			end
		end
	end
	return added, skipped
end

function C:SetBlackWordEnabled(key, enabled)
	local word = self.db.blackWordList[key]
	if not word then return false end
	word.disabled = not enabled or nil
	RefreshKeywordCleanupFlag()
	return true
end

function C:ToggleBlackWord(key)
	local word = self.db.blackWordList[key]
	return word and self:SetBlackWordEnabled(key, word.disabled) or false
end

function C:GetEntryActionableKeywords(entry)
	local keys = {}
	if not entry then return keys end
	for _, key in ipairs(entry.matchedKeywords or {self:GetEntryRemovableKeyword(entry)}) do
		local word = self.db.blackWordList[key]
		if word and not word.disabled then keys[#keys+1] = key end
	end
	sort(keys)
	return keys
end

function C:RemoveBlackWord(key)
	if not key or not C.db.blackWordList[key] then return false end
	C.db.blackWordList[key] = nil
	RefreshKeywordCleanupFlag()
	return true
end

function C:ClearBlackWords()
	C.db.blackWordList = {}
	RefreshKeywordCleanupFlag()
end

function C:GetBlackWordEntries(filterType, search)
	filterType = filterType or "all"
	local q = Trim(search or ""):lower()
	local entries = {}
	local counts = {all = 0, normal = 0, lesser = 0, regex = 0, disabled = 0}
	for key, v in pairs(C.db.blackWordList) do
		local isLesser = not not v.lesser
		local isRegex = not not v.regex
		counts.all = counts.all + 1
		if v.disabled then counts.disabled = counts.disabled + 1 end
		if isLesser then counts.lesser = counts.lesser + 1 end
		if isRegex then counts.regex = counts.regex + 1 end
		if not isLesser and not isRegex then counts.normal = counts.normal + 1 end

		local matchesFilter =
			filterType == "all"
			or (filterType == "disabled" and v.disabled)
			or (filterType == "normal" and not isLesser and not isRegex)
			or (filterType == "lesser" and isLesser)
			or (filterType == "regex" and isRegex)
		if matchesFilter then
			if q == "" or key:lower():find(q, 1, true) then
				entries[#entries + 1] = {
					key = key,
					regex = isRegex, combo = v.combo,
					lesser = isLesser,
					count = v.count,
					disabled = not not v.disabled,
				}
			end
		end
	end
	sort(entries, function(a, b) return a.key < b.key end)
	return entries, counts
end

function C:ExportBlackWords()
	local keys = {}
	for key in pairs(C.db.blackWordList) do
		keys[#keys + 1] = key
	end
	sort(keys)
	local blackStringList = {}
	for _, key in ipairs(keys) do
		local v = C.db.blackWordList[key]
		blackStringList[#blackStringList + 1] = format("%s,%s,%s", key, v.regex and "r" or "", v.lesser and "l" or "") .. (v.disabled and ",d" or "")
	end
	local blackString = tconcat(blackStringList, ";")
	return blackString .. "@" .. StringHash(blackString)
end

function C:ImportBlackWords(value)
	value = Trim(value)
	if value == "" then
		return false, 0, 0, L["EmptyString"]
	end
	local wordString, hashString = value:match("^([^@]*)@([^@]+)$")
	if not wordString or tonumber(hashString) ~= StringHash(wordString) then
		return false, 0, 0, L["StringHashMismatch"]
	end
	local added, failed = 0, 0
	for piece in wordString:gmatch("[^;]+") do
		local newWord, r, l, d = piece:match("^([^,]+),(r?),(l?),?(d?)$")
		local ok, key
		if newWord then ok, key = C:AddBlackWord(newWord, r == "r", l == "l") end
		if ok then
			if d == "d" then C:SetBlackWordEnabled(key, false) end
			added = added + 1
		else
			failed = failed + 1
		end
	end
	return true, added, failed, L["ImportSuccess"]
end

function C:TestMessage(msg)
	if not B.EvaluateMessagePreview then
		return {blocked = false, threshold = C.db and C.db.lesserBlackWordThreshold or 3}
	end
	local blocked, reason, reasonType, matchedKeywords, rewritten = B:EvaluateMessagePreview(msg)
	return {
		blocked = not not blocked,
		reason = reason,
		reasonType = reasonType,
		matchedKeywords = matchedKeywords,
		rewritten = rewritten,
		threshold = C.db and C.db.lesserBlackWordThreshold or 3,
	}
end

--------------- Loot Filter API ---------------
function C:GetQualityOptions()
	local result = {}
	for i = 0, 4 do
		local colorInfo = _G.ITEM_QUALITY_COLORS and _G.ITEM_QUALITY_COLORS[i]
		local hex = colorInfo and colorInfo.hex or "|cffffffff"
		local name = _G["ITEM_QUALITY" .. i .. "_DESC"] or tostring(i)
		result[#result + 1] = {
			value = i,
			hex = hex,
			name = name,
			label = L["QualityOption" .. i] or (hex .. name .. "|r"),
		}
	end
	return result
end

function C:ParseLootInput(input, defaultType)
	if type(input) == "number" then
		local id = floor(input)
		if id > 0 then return defaultType or "ITEMS", id end
		return nil, nil
	end
	local text = Trim(input)
	if text == "" then return nil, nil end
	local itemID = text:match("|Hitem:(%d+)")
	if itemID then
		return "ITEMS", tonumber(itemID)
	end
	local currencyID = text:match("|Hcurrency:(%d+)")
	if currencyID then
		return "CURRENCY", tonumber(currencyID)
	end
	local numeric = tonumber(text)
	if numeric and numeric > 0 and floor(numeric) == numeric then
		return defaultType or "ITEMS", numeric
	end
	return nil, nil
end

function C:AddLootFilter(input, defaultType)
	local lootType, id = C:ParseLootInput(input, defaultType)
	if not lootType or not id then
		return false, "bad_id", L["BadID"]
	end
	if lootType == "ITEMS" then
		ItemInfoRequested[id] = 0
		local link = GetItemLinkByID(id)
		if link then
			ItemInfoRequested[id] = nil
			C.db.lootItemFilterList[id] = link
			return true, "added", link, lootType, id
		end
		return true, "pending", format(L["LootItemPending"], id), lootType, id
	else
		local link = GetCurrencyLink and GetCurrencyLink(id, 0)
		if link then
			C.db.lootCurrencyFilterList[id] = link
			return true, "added", link, lootType, id
		end
		return false, "not_found", format(L["NotExists"], CURRENCY, id), lootType, id
	end
end

function C:RemoveLootFilter(lootType, id)
	if not id then return false end
	local list = lootType == "CURRENCY" and C.db.lootCurrencyFilterList or C.db.lootItemFilterList
	if list[id] == nil then return false end
	list[id] = nil
	return true
end

function C:ClearLootFilters()
	C.db.lootItemFilterList = {}
	C.db.lootCurrencyFilterList = {}
end

function C:GetLootEntries(filterType)
	filterType = filterType or "all"
	local entries = {}
	local counts = {all = 0, items = 0, currency = 0}
	for id, v in pairs(C.db.lootItemFilterList) do
		counts.all = counts.all + 1
		counts.items = counts.items + 1
		if filterType == "all" or filterType == "ITEMS" then
			local link = type(v) == "string" and v or (GetItemInfo and select(2, GetItemInfo(id)))
			local icon = GetItemIconByID and GetItemIconByID(id)
			if not icon and GetItemInfo then icon = select(10, GetItemInfo(id)) end
			entries[#entries + 1] = {
				lootType = "ITEMS",
				id = id,
				link = link or format(L["LootItemFallback"], id),
				hyperlink = type(link) == "string" and link or ("item:" .. id),
				icon = icon,
			}
		end
	end
	for id, v in pairs(C.db.lootCurrencyFilterList) do
		counts.all = counts.all + 1
		counts.currency = counts.currency + 1
		if filterType == "all" or filterType == "CURRENCY" then
			local info = GetCurrencyInfo and GetCurrencyInfo(id)
			local icon = type(info) == "table" and info.iconFileID or nil
			local link = type(v) == "string" and v or (GetCurrencyLink and GetCurrencyLink(id, 0))
			entries[#entries + 1] = {
				lootType = "CURRENCY",
				id = id,
				link = link or format(L["LootCurrencyFallback"], id),
				hyperlink = "currency:" .. id,
				icon = icon,
			}
		end
	end
	sort(entries, function(a, b)
		if a.lootType ~= b.lootType then return a.lootType < b.lootType end
		return a.id < b.id
	end)
	return entries, counts
end

--------------- Blocked History API ---------------
function C:SanitizeAndTruncateMessage(msg, maxChars)
	maxChars = maxChars or 100
	local clean = type(msg) == "string" and msg or ""
	clean = clean:gsub("|H.-|h(.-)|h", "%1")
	clean = clean:gsub("|c%x%x%x%x%x%x%x%x", "")
	clean = clean:gsub("|cn[%w_]+:", "")
	clean = clean:gsub("|r", "")
	clean = clean:gsub("|A.-|a", "")

	local truncated = clean
	if #clean > maxChars then
		local len = 0
		local lastPos = 1
		for pos = 1, #clean do
			local byte = clean:byte(pos)
			if byte < 128 or byte >= 192 then
				len = len + 1
				if len == maxChars + 1 then
					lastPos = pos - 1
					break
				end
			end
		end
		if len > maxChars then
			truncated = clean:sub(1, lastPos) .. "..."
		end
	end
	return truncated, clean
end

function C:FormatTimeAgo(timestamp, now)
	now = now or GetTime()
	local timeAgo = max(0, now - (timestamp or now))
	if timeAgo < 60 then
		return format(L["SecondsAgo"], floor(timeAgo))
	elseif timeAgo < 3600 then
		return format(L["MinutesAgo"], floor(timeAgo / 60))
	else
		return format(L["HoursAgo"], floor(timeAgo / 3600))
	end
end

local function LegacyKeyword(reason)
	return reason:match("^%[关键字:%s*(.-)%]$")
		or reason:match("^%[關鍵字:%s*(.-)%]$")
		or reason:match("^%[Keyword:%s*(.-)%]$")
end

function C:InferReasonCategory(entry)
	local rt = entry and entry.reasonType
	if rt == "keyword" or rt == "lesser" then return "keyword" end
	if rt == "repeat" or rt == "crossRepeat" or rt == "burst" then return "repeat" end
	if rt == "aggressive" then return "aggressive" end
	if rt then return "other" end -- includes autoLearn, manualPlayer and structural rules
	local reason = entry and entry.reason or ""
	if LegacyKeyword(reason) or reason:find("^%[次级:") or reason:find("^%[次級:") or reason:find("^%[Lesser:") then
		return "keyword"
	elseif reason:find("重复过滤", 1, true) then
		return "repeat"
	elseif reason:find("屏蔽玩家", 1, true) or reason:find("重复消息", 1, true) or reason:find("符号过多", 1, true) or reason:find("日志/社区链接", 1, true) then
		return "aggressive"
	end
	return "other"
end

function C:GetEntryRemovableKeyword(entry)
	if not entry or not C.db or not C.db.blackWordList then return nil end
	local matched = entry.matchedKeywords
	if type(matched) == "table" and #matched == 1 then
		local k = matched[1]
		if C.db.blackWordList[k] then return k end
	end
	local reason = entry.reason or ""
	local parsed = LegacyKeyword(reason)
	if parsed and C.db.blackWordList[parsed] then
		return parsed
	end
	return nil
end

function C:GetFilteredHistory(category, search)
	category = category or "all"
	local q = Trim(search or ""):lower()
	local history = C.blockedHistory or {}
	local entries = {}
	local counts = {all = #history, keyword = 0, ["repeat"] = 0, aggressive = 0, other = 0}
	for i = 1, #history do
		local entry = history[i]
		local cat = C:InferReasonCategory(entry)
		counts[cat] = (counts[cat] or 0) + 1
		if category == "all" or category == cat then
			if q == "" then
				entries[#entries + 1] = entry
			else
				local _, cleanMsg = C:SanitizeAndTruncateMessage(entry.msg, 100)
				local hay = (tostring(entry.player or "") .. " " .. tostring(entry.reason or "") .. " " .. cleanMsg):lower()
				if hay:find(q, 1, true) then
					entries[#entries + 1] = entry
				end
			end
		end
	end
	return entries, counts
end

function C:FormatBlockedEntry(entry, now)
	local timeStr = C:FormatTimeAgo(entry.time, now)
	local displayMsg = C:SanitizeAndTruncateMessage(entry.msg, 100)
	local classColor = entry.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[entry.class]
	local color = classColor and classColor.colorStr or "ffffffff"
	return format("|cffaaaaaa[%s]|r|cffff9900%s|r |c%s%s|r: %s", timeStr, entry.reason or L["ReasonUnknown"], color, entry.player or "", displayMsg)
end

function C:ClearBlockedHistory()
	local history = C.blockedHistory
	if not history then return end
	for i = #history, 1, -1 do
		history[i] = nil
	end
	if C.OnBlockedHistoryUpdated then
		pcall(C.OnBlockedHistoryUpdated, C)
	end
end

--------------- Settings Entry, Slash Command & Blizzard Launcher ---------------
function C:OpenSettings(tabKey)
	if C.ShowUI then
		return C:ShowUI(tabKey)
	end
	if _G.Settings and _G.Settings.OpenToCategory and C.settingsCategoryID then
		_G.Settings.OpenToCategory(C.settingsCategoryID)
		return true
	end
	if _G.InterfaceOptionsFrame_OpenToCategory and C.settingsFrame then
		_G.InterfaceOptionsFrame_OpenToCategory(C.settingsFrame)
		_G.InterfaceOptionsFrame_OpenToCategory(C.settingsFrame)
		return true
	end
	print(L["NoSettingsEntry"])
	return false
end

function C:ToggleSettings(tabKey)
	if C.ToggleUI then
		return C:ToggleUI(tabKey)
	end
	return C:OpenSettings(tabKey)
end

function C:HideSettings()
	if C.HideUI then
		C:HideUI()
	end
end

-- Called by the General option; LibDBIcon owns button creation and positioning
function C:SetMinimapButtonShown(shown)
	C.db.minimap.hide = not shown
	local dbicon = C.minimapIcon
	if not dbicon then return end
	if shown then
		dbicon:Show(addonName)
	else
		dbicon:Hide(addonName)
	end
end

C.paused = false
C.filterErrorCount = 0
function C:IsPaused() return self.paused end
function C:SetPaused(value)
	self.paused = not not value
	self:UpdateMinimapIcon()
	self:RefreshInstancePublicChannels()
	self.filterErrorCount = 0
	if self.OnConfigChanged then pcall(self.OnConfigChanged, self, "paused") end
end
function C:TogglePaused() self:SetPaused(not self.paused) end

function C:IsChannelRuleEnabled(group, rule)
	local matrix = self.db and self.db.channelMatrix
	local row = matrix and matrix[group]
	return row and row[rule] or false
end

function C:MatchSystemWord(msg)
	if self.paused or not self.db.enableSystemFilter or not B:IsReadable(msg) or type(msg) ~= "string" or not next(self.db.systemWordList) then return false end
	local lower = msg:lower()
	for word in pairs(self.db.systemWordList) do
		if lower:find(word:lower(), 1, true) then return true end
	end
	return false
end

function C:AddSystemWords(text)
	local count, list = 0, self.db.systemWordList
	for piece in text:gsub("，", ","):gsub("；", ";"):gmatch("[^,;\r\n]+") do
		local word = Trim(piece)
		if word ~= "" and not list[word] then
			list[word] = true
			count = count + 1
		end
	end
	return count
end

function C:HandleSlashCommand(msg)
	local cmd = type(msg) == "string" and (msg:match("^%s*(%S*)") or ""):lower() or ""
	if cmd == "players" or cmd == "faq" or cmd == "learn" then
		C:OpenSettings(cmd)
	elseif cmd == "block" then
		local name = Trim(msg:match("^%s*%S+%s*(.*)$"))
		if name == "" then return C:OpenSettings("players") end
		local ok, result = C:AddManualBlockedPlayer(name)
		print(ok and format(L["PlayerAdded"], result) or result)
	elseif cmd == "pause" then
		C:TogglePaused()
		print("|cffff9933ECF|r", L[C.paused and "Paused" or "Resumed"])
	elseif cmd == "bubble" then
		local mode = ({off = "city", city = "all", all = "off"})[C.db.bubbleMode]
		C:SetSetting("bubbleMode", mode)
		print(L["Bubble"], L["Bubble_" .. mode])
	elseif cmd == "sys" then
		C:OpenSettings("system")
	elseif cmd == "log" or cmd == "logs" or cmd == "history" then
		C:OpenSettings("log")
	elseif cmd == "kw" or cmd == "keyword" or cmd == "keywords" or cmd == "blackword" then
		C:OpenSettings("keywords")
	elseif cmd == "loot" then
		C:OpenSettings("loot")
	elseif cmd == "general" then
		C:OpenSettings("general")
	elseif cmd == "show" or cmd == "open" then
		C:OpenSettings()
	elseif cmd == "hide" or cmd == "close" then
		C:HideSettings()
	else
		C:ToggleSettings()
	end
end

_G.SLASH_ENHANCEDCHATFILTER1 = "/ecf"
if _G.SlashCmdList then
	_G.SlashCmdList["ENHANCEDCHATFILTER"] = function(msg)
		C:HandleSlashCommand(msg)
	end
end

local function RegisterBlizzardLauncher()
	if not _G.CreateFrame then return end
	local displayName = C:GetDisplayName()
	local verText = C:FormatVersion()
	local panel = _G.CreateFrame("Frame")
	panel.name = displayName

	if panel.CreateFontString then
		local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
		if title and title.SetPoint then
			title:SetPoint("TOPLEFT", 16, -16)
			title:SetText(verText ~= "" and (displayName .. " " .. verText) or displayName)
		end
		local desc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		if desc and desc.SetPoint then
			desc:SetPoint("TOPLEFT", 16, -46)
			desc:SetWidth(520)
			if desc.SetJustifyH then desc:SetJustifyH("LEFT") end
			desc:SetText(L["BlizLauncherDesc"])
		end
	end

	local openBtn = _G.CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	if openBtn and openBtn.SetPoint then
		openBtn:SetSize(260, 32)
		openBtn:SetPoint("TOPLEFT", 16, -96)
		if openBtn.SetText then openBtn:SetText(L["OpenStandaloneSettings"]) end
		if openBtn.SetScript then
			openBtn:SetScript("OnClick", function()
				if _G.SettingsPanel and _G.SettingsPanel.IsShown and _G.SettingsPanel:IsShown() and _G.HideUIPanel then
					pcall(_G.HideUIPanel, _G.SettingsPanel)
				end
				C:OpenSettings()
			end)
		end
	end

	C.settingsFrame = panel
	if _G.Settings and _G.Settings.RegisterCanvasLayoutCategory and _G.Settings.RegisterAddOnCategory then
		local category = _G.Settings.RegisterCanvasLayoutCategory(panel, displayName)
		if category then
			_G.Settings.RegisterAddOnCategory(category)
			C.settingsCategoryID = category.GetID and category:GetID() or displayName
		end
	elseif _G.InterfaceOptions_AddCategory then
		_G.InterfaceOptions_AddCategory(panel)
	end
end

B:AddInitScript(function()
	pcall(RegisterBlizzardLauncher)
end)
