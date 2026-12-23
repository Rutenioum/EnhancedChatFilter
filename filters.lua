-- ECF
local _, ecf = ...
local B, L, C = unpack(ecf)

-- Lua
local _G = _G
local format, ipairs, max, min, pairs, tconcat, tonumber, tremove = format, ipairs, max, min, pairs, table.concat, tonumber, tremove
-- WoW
local Ambiguate, C_BattleNet_GetGameAccountInfoByGUID, C_Item_GetItemQualityByID, C_Timer_After, ChatTypeInfo, GetAchievementLink, GetPlayerInfoByGUID, GetTime, C_FriendList_IsFriend, IsGUIDInGroup, IsGuildMember, RAID_CLASS_COLORS = Ambiguate, C_BattleNet.GetGameAccountInfoByGUID, C_Item.GetItemQualityByID, C_Timer and C_Timer.After, ChatTypeInfo, GetAchievementLink, GetPlayerInfoByGUID, GetTime, C_FriendList.IsFriend, IsGUIDInGroup, IsGuildMember, RAID_CLASS_COLORS

local playerName, playerServer

-- Some UTF-8 symbols that will be auto-changed
local UTF8Symbols = {
	-- Fullwidth lowercase
	["ａ"]="a", ["ｂ"]="b", ["ｃ"]="c", ["ｄ"]="d", ["ｅ"]="e", ["ｆ"]="f", ["ｇ"]="g", ["ｈ"]="h",
	["ｉ"]="i", ["ｊ"]="j", ["ｋ"]="k", ["ｌ"]="l", ["ｍ"]="m", ["ｎ"]="n", ["ｏ"]="o", ["ｐ"]="p",
	["ｑ"]="q", ["ｒ"]="r", ["ｓ"]="s", ["ｔ"]="t", ["ｕ"]="u", ["ｖ"]="v", ["ｗ"]="w", ["ｘ"]="x",
	["ｙ"]="y", ["ｚ"]="z",
	-- Cyrillic lookalikes
	["а"]="a", ["в"]="b", ["е"]="e", ["ё"]="e", ["к"]="k", ["м"]="m", ["н"]="h", ["о"]="o",
	["р"]="p", ["с"]="c", ["т"]="t", ["у"]="y", ["х"]="x", ["ѕ"]="s", ["і"]="i", ["ј"]="j",
	["А"]="A", ["В"]="B", ["Е"]="E", ["Ё"]="E", ["К"]="K", ["М"]="M", ["Н"]="H", ["О"]="O",
	["Р"]="P", ["С"]="C", ["Т"]="T", ["У"]="Y", ["Х"]="X", ["Ѕ"]="S", ["І"]="I", ["Ј"]="J",
	-- Greek lookalikes
	["α"]="a", ["β"]="b", ["ε"]="e", ["ι"]="i", ["κ"]="k", ["ν"]="v", ["ο"]="o", ["ρ"]="p",
	["τ"]="t", ["υ"]="u", ["χ"]="x", ["Α"]="A", ["Β"]="B", ["Ε"]="E", ["Ι"]="I", ["Κ"]="K",
	["Ν"]="N", ["Ο"]="O", ["Ρ"]="P", ["Τ"]="T", ["Υ"]="Y", ["Χ"]="X",
	["\226\128\139"] = "",
	["\226\128\140"] = "",
	["\226\128\141"] = "",
	["\226\128\142"] = "",
	["\226\128\143"] = "",
	["\239\187\191"] = "",
	["\226\129\160"] = "",
	["\226\128\168"] = "",
	["\226\128\169"] = "",

	['１']='1',['２']='2',['３']='3',['４']='4',['５']='5',['６']='6',['７']='7',['８']='8',['９']='9',['０']='0',['⒈']='1',['⒉']='2',['⒊']='3',['⒋']='4',['⒌']='5',['⒍']='6',['⒎']='7',['⒏']='8',['⒐']='9',['①']='1',['②']='2',['③']='3',['④']='4',['⑤']='5',['⑥']='6',['⑦']='7',['⑧']='8',['⑨']='9',['⓪']='0',['Ａ']='A',['Ｂ']='B',['Ｃ']='C',['Ｄ']='D',['Ｅ']='E',['Ｆ']='F',['Ｇ']='G',['Ｈ']='H',['Ｉ']='I',['Ｊ']='J',['Ｋ']='K',['Ｌ']='L',['Ｍ']='M',['Ｎ']='N',['Ｏ']='O',['Ｐ']='P',['Ｑ']='Q',['Ｒ']='R',['Ｓ']='S',['Ｔ']='T',['Ｕ']='U',['Ｖ']='V',['Ｗ']='W',['Ｘ']='X',['Ｙ']='Y',['Ｚ']='Z',
	['·']='',['＠']='',['＃']='',['％']='',['／']='',['＆']='',['＊']='',['－']='',['＋']='',['｜']='',['～']='',['　']='',['，']='',['。']='',['、']='',['｛']='',['｝']='',['﹏']='',['？']='',['！']='',['：']='',['；']='',['￥']='',['＝']='',['—']='',['…']='',['‖']='',['【']='',['】']='',['『']='',['』']='',['《']='',['》']='',['（']='',['）']='',['〔']='',['〕']='',['〈']='',['〉']='',['＇']='',['＂']='',['’']='',['‘']='',['“']='',['”']='',['≈']='',['︾']='',['．']='',['∴']='',['灬']='',['━']='',['↑']='',['↓']='',['→']='',['←']='',['▲']='',['丨'] = '',['〡']='',['▇']='',['√']='',['↘']='',['↙']='',['★']='',['‐']='',
	['|']='',['@']='',['!']='',['/']='',['<']='',['>']='',['"']='',['`']='',['_']='',["'"]='',['#']='',['&']='',[';']='',[':']='',['~']='',['\\']='',['=']='',['\t']='',['\n']='',['\r']='',[' ']='',
}
local RaidAlertTagList = {"%*%*.+%*%*", "EUI[:_]", "PS 死亡:", "|Hspell.+[=>%- ]+> ", "受伤源自 |Hspell", "已打断.*|Hspell", "→.?|Hspell", "打断了.+|Hspell", "打断：.+|Hspell", "打断.+>.+<", "<iLvl>", "^%-+$", "<EH>", "<友情提示>", "挂了。%("}
local QuestReportTagList = {"任务进度提示", "任务完成[%)%-]", "<大脚", "接受任务[%]:%-]", "进度:.+: %d+/%d+", "任务.*%[%d+%].+ 已完成!", "接受任务：", "任务进度:"}
B.RegexCharList = "[().%%%+%-%*?%[%]$^{}]" -- won't work on regex blackWord, but works on others

-- utf8 functions are taken and modified from utf8replace from @Phanx @Pastamancer
-- replace UTF-8 characters based on a mapping table
local function ReadCodepoint(text, pos)
	local first = text:byte(pos)
	if first < 128 then return first, 1 end
	if first < 194 or first > 244 then return nil, 1 end
	local size = first < 224 and 2 or first < 240 and 3 or 4
	local code = first % (2 ^ (7 - size))
	for i = 1, size - 1 do
		local byte = text:byte(pos+i)
		if not byte or byte < 128 or byte > 191 then return nil, 1 end
		code = code * 64 + byte - 128
	end
	if (size == 3 and code < 2048) or (size == 4 and code < 65536)
		or (code >= 0xD800 and code <= 0xDFFF) or code > 0x10FFFF then return nil, 1 end
	return code, size
end

local S = B.SmartRules
function B.utf8replace(s, spaced)
	local pos, t = 1, {}
	local mapping = UTF8Symbols

	while pos <= #s do
		local b = s:byte(pos)
		local charbytes
		if b <= 127 then
			charbytes = 1
		elseif b <= 223 then
			charbytes = 2
		elseif b <= 239 then
			charbytes = 3
		else
			charbytes = 4
		end
		local c = s:sub(pos, pos + charbytes - 1)
		local mapped = mapping[c]
		if not mapped and charbytes>1 then mapped=S.Map(c,ReadCodepoint(c,1)) end
		if spaced and (c:match("[%p%s]") or charbytes>1 and ("，。！？：；（）【】、　＋－＆／～…《》"):find(c,1,true)) then
			if not (c=="." and s:sub(pos-1,pos-1):match("%d") and s:sub(pos+1,pos+1):match("%d")) then mapped=" " end
		end
		c = mapped or c
		if c ~= "" then t[#t+1] = c end
		pos = pos + charbytes
	end

	return tconcat(t)
end

local function SendMessage(event, msg)
	local info = ChatTypeInfo[event:sub(10)]
	for i = 1, NUM_CHAT_WINDOWS do
		local ChatFrames = _G["ChatFrame"..i]
		if ChatFrames and ChatFrames:IsEventRegistered(event) then
			ChatFrames:AddMessage(msg, info.r, info.g, info.b)
		end
	end
end

local REPEAT_WINDOW, MAX_REPEAT_PER_PLAYER, MAX_REPEAT_PLAYERS = 30, 5, 300
local repeatCache, repeatPlayers, lastRepeatSweep = {}, 0, 0

local function SweepRepeatCache(now, needsSlot)
	local oldest, oldestTime
	for name, bucket in pairs(repeatCache) do
		if now - bucket.lastTime > REPEAT_WINDOW then
			repeatCache[name] = nil
			repeatPlayers = repeatPlayers - 1
		elseif not oldestTime or bucket.lastTime < oldestTime then
			oldest, oldestTime = name, bucket.lastTime
		end
	end
	if needsSlot and repeatPlayers >= MAX_REPEAT_PLAYERS then
		repeatCache[oldest] = nil
		repeatPlayers = repeatPlayers - 1
	end
	lastRepeatSweep = now
end

local function IsPlayerRepeat(player, text, eventType, raw)
	local now = GetTime()
	local needsSlot = not repeatCache[player]
	local elapsed = now - lastRepeatSweep
	if elapsed >= 30 or (repeatPlayers >= 200 and elapsed > 1)
		or (needsSlot and repeatPlayers >= MAX_REPEAT_PLAYERS) then
		SweepRepeatCache(now, needsSlot)
	end
	local bucket = repeatCache[player]
	if not bucket then
		bucket = {entries = {}}
		repeatCache[player] = bucket
		repeatPlayers = repeatPlayers + 1
	end
	local entries = bucket.entries
	while entries[1] and now - entries[1].time > REPEAT_WINDOW do
		tremove(entries, 1)
	end

	-- Rapid public posts share a separate timer. Only allowed messages start a cooldown.
	if eventType == 3 and bucket.lastChannel and now - bucket.lastChannel < 0.6 then
		bucket.lastChannel = now
		return true
	end
	local current = S.Entry(text,raw)
	for i = #entries, 1, -1 do
		if S.Compare(entries[i],current) then return true end
	end
	if #entries >= MAX_REPEAT_PER_PLAYER then tremove(entries, 1) end
	current.time = now
	entries[#entries+1] = current
	bucket.lastTime = now
	if eventType == 3 then bucket.lastChannel = now end
	return false
end

--------------- Filters ---------------
-- Blocked players: have been filtered many times
-- Record how many times players are filterd
local blockedPlayers, blockedMsgs = {}, {}
setmetatable(blockedPlayers, {__index=function() return 0 end})
setmetatable(blockedMsgs, {__index=function() return 0 end})
local initTime

-- Blocked message history for UI display
local blockedHistory = {}
C.sessionBlockedCount = 0
local MAX_BLOCKED_HISTORY = 500

-- Load DB
-- Blocked players data is stored per server. So we wont wipe other servers data.
local function LoadBlockedPlayers()
	initTime = GetTime()
	if not C.db.blockedPlayers[playerServer] then C.db.blockedPlayers[playerServer] = {} end
	for name,v in pairs(C.db.blockedPlayers[playerServer]) do
		blockedPlayers[name] = v
	end
	if not C.db.blockedMsgs[playerServer] then C.db.blockedMsgs[playerServer] = {} end
	for msg,v in pairs(C.db.blockedMsgs[playerServer]) do
		blockedMsgs[msg] = v
	end
end

-- Save DB when logout, at least 5min session is required
local function SaveBlockedPlayers()
	if not initTime then return end
	local playersDB = C.db.blockedPlayers[playerServer]
	local msgsDB = C.db.blockedMsgs[playerServer]
	local loginTime = GetTime() - initTime
	if loginTime > 300 then -- 5min
		for name,v in pairs(blockedPlayers) do
			local result = playersDB[name] or 0
			result = (v - result) * loginTime / 600 + result - 1
			if result > 0 then
				playersDB[name] = min(result,100)
			else
				playersDB[name] = nil
			end
		end
		for msg,v in pairs(blockedMsgs) do
			local result = msgsDB[msg] or 0
			result = (v - result) * loginTime / 600 + result - 1
			if result > 0 then
				msgsDB[msg] = min(result,100)
			else
				msgsDB[msg] = nil
			end
		end
	else
		for name,v in pairs(blockedPlayers) do if not playersDB[name] then playersDB[name] = v end end
		for msg,v in pairs(blockedMsgs) do if not msgsDB[msg] then msgsDB[msg] = v end end
	end
end
B:AddEventScript("PLAYER_LOGOUT", SaveBlockedPlayers)

-- Add reported players to blocked list
B:AddEventScript("PLAYER_REPORT_SUBMITTED", function(_,_,guid)
	if not B:IsReadable(guid) or not guid or guid == "" then return end
	local _,_,_,_,_,name,server = GetPlayerInfoByGUID(guid)
	if not name then return end -- check nil
	if server ~= "" and server ~= playerServer then name = name.."-"..server end
	blockedPlayers[name] = 20
end)

-- Languages that player understand
local availableLanguages = {
	[""] = true,
}

-- Chat Events
local chatEvents = {["CHAT_MSG_WHISPER"] = 1, ["CHAT_MSG_SAY"] = 2, ["CHAT_MSG_YELL"] = 2, ["CHAT_MSG_EMOTE"] = 2, ["CHAT_MSG_TEXT_EMOTE"] = 2, ["CHAT_MSG_CHANNEL"] = 3, ["CHAT_MSG_PARTY"] = 4, ["CHAT_MSG_PARTY_LEADER"] = 4, ["CHAT_MSG_RAID"] = 4, ["CHAT_MSG_RAID_LEADER"] = 4, ["CHAT_MSG_RAID_WARNING"] = 4, ["CHAT_MSG_INSTANCE_CHAT"] = 4, ["CHAT_MSG_INSTANCE_CHAT_LEADER"] = 4, ["CHAT_MSG_DND"] = 5}

local function IsRaidMarker(tag)
	local id = tag:lower()
	if id:match("^rt[1-8]$") then return true end
	local index = _G.ICON_TAG_LIST and _G.ICON_TAG_LIST[id]
	return type(index) == "number" and index >= 1 and index <= 8
end

-- Positive letter ranges keep digits, punctuation and pictographs out of the guard.
local function IsLetter(c)
	return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)
		or (c >= 0xC0 and c <= 0x2AF and c ~= 0xD7 and c ~= 0xF7)
		or (c >= 0x391 and c <= 0x3A9) or (c >= 0x3B1 and c <= 0x3C9)
		or (c >= 0x400 and c <= 0x481) or (c >= 0x3041 and c <= 0x3096)
		or (c >= 0x30A1 and c <= 0x30FA) or (c >= 0x3400 and c <= 0x4DBF)
		or (c >= 0x4E00 and c <= 0x9FFF) or (c >= 0xAC00 and c <= 0xD7A3)
		or (c >= 0xFF21 and c <= 0xFF3A) or (c >= 0xFF41 and c <= 0xFF5A)
		or (c >= 0x20000 and c <= 0x2FA1F)
end

-- Share the same UTF-8 validation and letter ranges with the learner.
B.ReadCodepoint, B.IsLetter = ReadCodepoint, IsLetter

local function IsEmoteTag(tag)
	if #tag > 18 or tag:match("^[Rr][Tt]%d+$") or tag:find("[%s%c|:/\\]") then return false end
	local pos, count, limit, letter = 1, 0, 12, false
	while pos <= #tag do
		local code, size = ReadCodepoint(tag, pos)
		if not code or code == 0x3000 or code == 0xA0 then return false end
		if code > 127 then limit = 6 end
		if count >= limit then return false end
		if IsLetter(code) then letter = true end
		pos, count = pos + size, count + 1
	end
	return letter
end

local function NormalizeMessage(msg)
	-- remove color/hypelink
	local filterString = msg:gsub("|H.-|h(.-)|h","%1"):gsub("|A.-|a",""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|cn[%w_]+:",""):gsub("|r","")
	-- Count actual chat tags before punctuation and spaces are stripped.
	local markers, emotes = 0, 0
	if filterString:find("{", 1, true) then
		filterString = filterString:gsub("{([^{}]+)}", function(tag)
			if IsRaidMarker(tag) then
				markers = markers + 1
				return ""
			elseif IsEmoteTag(tag) then
				emotes = emotes + 1
			end
		end)
	end
	if filterString:find("|T", 1, true) then
		local textures
		filterString, textures = filterString:gsub("|TInterface[\\/]TargetingFrame[\\/]UI%-RaidTargetingIcon_[1-8]:[^|]*|t", "")
		markers = markers + textures
		filterString, textures = filterString:gsub("|T[^|]+|t", "")
		emotes = emotes + textures
	end
	local spaced = B.utf8replace(filterString,true):lower():gsub(" +"," ")
	filterString = B.utf8replace(filterString)
	-- use upper to help repeatFilter, non-regex only
	local msgLine = filterString:gsub(B.RegexCharList, ""):upper()
	-- Keep a usable repeat key even when every byte was a symbol.
	if msgLine == "" then msgLine = msg end
	return filterString, msgLine, markers >= 2, emotes, spaced
end
S.Normalize = NormalizeMessage

local EVENT_CHANNEL_GROUP = {}
for event, id in pairs(chatEvents) do
	EVENT_CHANNEL_GROUP[event] = ({"whisper", "say", "channel"})[id]
	if id == 4 then
		EVENT_CHANNEL_GROUP[event] = event:match("^CHAT_MSG_(%a+)"):lower()
	end
end

local crossCache, inserts, lastSweep = {}, 0, 0
local function IsCrossRepeat(line, player, raw)
	if #line < 6 or line == "进组" then return false end
	line = line .. "\001" .. S.ExtractGuard(raw)
	local now, window = GetTime(), C.db.crossRepeatWindow
	-- Sweep in batches. A busy channel must not evict still-active messages.
	if now - lastSweep >= 30 or inserts >= 200 then
		for key, entry in pairs(crossCache) do
			if now - entry.stamp >= window then crossCache[key] = nil end
		end
		lastSweep, inserts = now, 0
	end
	local previous = crossCache[line]
	if not previous or now - previous.stamp >= window then
		if not previous then inserts = inserts + 1 end
		crossCache[line] = {stamp = now, player = player}
		return false
	end
	-- Slide the window without replacing the original sender.
	previous.stamp = now
	return previous.player ~= player
end

local function MatchesWord(v, k, filterString, msgLine, spaced)
	if v.disabled then return false end
	if not v.regex then return S.Matches(k,v.combo,msgLine,spaced) end
	local ok, match = pcall(string.find, filterString, k)
	return ok and match
end

local function CountTradeLinks(msg)
	if type(msg) ~= "string" then return 0 end
	local count = 0
	if msg:find("|Henchant:", 1, true) then
		local _, n = msg:gsub("|Henchant:", "")
		count = count + n
	end
	if msg:find("|Htrade:", 1, true) then
		local _, n = msg:gsub("|Htrade:", "")
		count = count + n
	end
	return count
end

local function TradeLinkReason(msg)
	if not C.db.enableTradeLinkFilter then return end
	local count = CountTradeLinks(msg)
	if count >= C.db.tradeLinkThreshold then
		return format(L["ReasonTooManyTradeLinks"], count)
	end
end

local function CountItemLinks(msg)
	if type(msg) ~= "string" or not msg:find("|Hitem:", 1, true) then return 0 end
	local _, count = msg:gsub("|Hitem:", "")
	return count
end

local function ItemLinkReason(msg)
	if not C.db.enableItemLinkFilter then return end
	local count = CountItemLinks(msg)
	if count >= C.db.itemLinkThreshold then return format(L["ReasonTooManyItemLinks"], count) end
end

local BURST_WINDOW, BURST_THRESHOLD = 1, 3
local burstCache, burstPlayers, lastBurstSweep = {}, 0, 0

local function IsBurstSpam(player)
	local now = GetTime()
	if now - lastBurstSweep >= 30 or (burstPlayers >= 200 and now - lastBurstSweep > BURST_WINDOW) then
		for name, times in pairs(burstCache) do
			if now - times[#times] > BURST_WINDOW then
				burstCache[name] = nil
				burstPlayers = burstPlayers - 1
			end
		end
		lastBurstSweep = now
	end
	local times = burstCache[player]
	if not times then
		times = {}
		burstCache[player] = times
		burstPlayers = burstPlayers + 1
	end
	while times[1] and (#times >= BURST_THRESHOLD or now - times[1] > BURST_WINDOW) do
		tremove(times, 1)
	end
	times[#times+1] = now
	return #times >= BURST_THRESHOLD
end

local function ECFfilter(event,msg,player,flags,isExempt,isTrusted,guid,channelIndex)
	local Event, group = chatEvents[event], EVENT_CHANNEL_GROUP[event]
	-- don't filter player/system/GM/DEV
	-- player == "" in local defense channel
	if (player and player == playerName) or player == "" or flags == "GM" or flags == "DEV" then return end

	local filterString, msgLine, tooManyMarkers, emoteCount, spaced = NormalizeMessage(msg)

	local db = C.db
	local learn = player and db.enableAutoLearn and Event <= 3 and not isTrusted and type(guid) == "string"
		and guid ~= "" and B:IsReadable(channelIndex) and not C:IsPlayerAutoLearnWhitelisted(player)
	local now
	if learn then
		now = time()
		local chan = event:sub(10)
		if event == "CHAT_MSG_CHANNEL" and type(channelIndex) == "number" then chan = channelIndex end
		if event == "CHAT_MSG_TEXT_EMOTE" then chan = "EMOTE" end
		B.Learner:Observe(guid, player, chan, msg, msgLine, now)
	end
	if db.enableSymbolFilter and Event <= 3 and not isTrusted and tooManyMarkers then
		return msgLine, L["ReasonTooManySymbols"], "symbol"
	end
	if Event <= 3 and not isTrusted then
		if db.enableEmoteTagFilter and emoteCount >= db.emoteTagThreshold then
			return msgLine, format(L["ReasonTooManyEmotes"], emoteCount), "emoteTag"
		end
		local reason = ItemLinkReason(msg)
		if reason then return msgLine, reason, "itemLink" end
		reason = TradeLinkReason(msg)
		if reason then return msgLine, reason, "tradeLink" end
	end
	if learn then
		local blocked, score = B.Learner:ShouldBlock(guid, player, now)
		if blocked then return msgLine, format(L["ReasonAutoLearnFmt"], score), "autoLearn" end
	end
	if player and db.enableAggressive and Event <= 3 and not isTrusted then
		if blockedPlayers[player] >= 3 then
			return msgLine, L["ReasonBlockedPlayer"], "aggressive"
		elseif blockedMsgs[msgLine] >= 3 then
			return msgLine, L["ReasonRepeatMsg"], "aggressive"
		elseif msg:find("|Hjournal") or msg:find("|HclubTicket") then
			return msgLine, L["ReasonJournalClubLink"], "aggressive"
		end
	end

	-- DND and auto-reply
	if db.enableDND and (player or flags) and ((Event <= 3 and flags == "DND") or Event == 5) and not isExempt then return msgLine, L["ReasonDND"], "dnd" end

	-- blackWord Filter
	if C:IsChannelRuleEnabled(group, "keyword") and not isExempt then
		local count = 0
		local lesserKeywords = {}
		for k,v in pairs(db.blackWordList) do
			if MatchesWord(v, k, filterString, msgLine, spaced) then
				if v.lesser then
					count = count + 1
					lesserKeywords[#lesserKeywords+1] = k
				else
					if C.shouldEnableKeywordCleanup then
						v.count = (v.count or 0) + 1
						db.totalBlackWordsFiltered = db.totalBlackWordsFiltered + 1
					end
					return msgLine, format(L[v.combo and "ReasonComboFmt" or "ReasonKeywordFmt"], k), "keyword", {k}
				end
			end
		end
		if count >= db.lesserBlackWordThreshold then
			return msgLine, format(L["ReasonLesserFmt"], tconcat(lesserKeywords, ",")), "lesser", lesserKeywords
		end
	end

	-- raidAlert
	if db.addonRAF and (Event <= 2 or Event == 4) then
		for _,tag in ipairs(RaidAlertTagList) do
			if msg:find(tag) then return msgLine, L["ReasonRaidAlert"], "raidAlert" end
		end
	end
	-- questReport and partyAnnounce
	if db.addonQRF and (Event <= 2 or Event == 4) then
		for _,tag in ipairs(QuestReportTagList) do
			if msg:find(tag) then return msgLine, L["ReasonQuestReport"], "questReport" end
		end
	end

	if not player or isExempt or not C:IsChannelRuleEnabled(group, "repeat") then return end
	if db.enableRepeat and group=="instance" and C.instanceKind=="battleground" then
		if S.BattleRepeat(player,msg) then return msgLine,L["ReasonRepeatFilter"],"repeat" end
		return
	end
	local public = event == "CHAT_MSG_CHANNEL" or event == "CHAT_MSG_SAY" or event == "CHAT_MSG_YELL"
	local dedupLine, collapsed = msgLine, nil
	if public and db.enableMergeRepeat then
		local changed, text = B:CollapseRepeatedSegments(msg)
		if changed then
			collapsed = text
			if db.enableCrossRepeat or db.enableRepeat then
				local _, normalized = NormalizeMessage(text)
				dedupLine = normalized
			end
		end
	end
	if public and db.enableCrossRepeat and IsCrossRepeat(dedupLine, player, collapsed or msg) then
		return msgLine, L["ReasonCrossRepeat"], "crossRepeat"
	end
	if db.enableBurstFilter and Event <= 3 and not isTrusted and IsBurstSpam(player) then
		return msgLine, L["ReasonBurstFilter"], "burst"
	end
	if db.enableRepeat and IsPlayerRepeat(player, dedupLine, Event, collapsed or msg) then
		return msgLine, L["ReasonRepeatFilter"], "repeat"
	end
	return nil, nil, nil, nil, collapsed
end

local function SameWindow(chars, start, width)
	for i = start, start + width - 1 do
		if chars[i] ~= chars[i+width] then return false end
	end
	return true
end

local function CollapsePass(text)
	local chars, ends, seen = {}, {}, {}
	local pos, unique, lastLetter = 1, 0, 0
	local letters = {}
	while pos <= #text do
		local code, size = ReadCodepoint(text, pos)
		if not code then return text end
		if code ~= 32 and code ~= 0x3000 then
			local i = #chars + 1
			chars[i], ends[i] = code, pos + size - 1
			if not seen[code] then seen[code], unique = true, unique + 1 end
			if IsLetter(code) then lastLetter = i end
			letters[i] = lastLetter
		end
		pos = pos + size
	end
	local n = #chars
	if n < 6 or lastLetter == 0 or unique > n * 0.72 then return text end

	local pieces, start, keep = {}, 1, 1
	while start <= n - 5 do
		local nextStart = start + 1
		for width = min(60, math.floor((n-start+1)/2)), 3, -1 do
			if letters[start+width-1] < start then break end
			if chars[start] == chars[start+width] and SameWindow(chars, start, width) then
				local finish = start + 2 * width - 1
				while finish + width <= n and SameWindow(chars, finish-width+1, width) do
					finish = finish + width
				end
				pieces[#pieces+1] = text:sub(keep, ends[start+width-1])
				keep, nextStart = ends[finish]+1, finish+1
				break
			end
		end
		start = nextStart
	end
	if keep == 1 then return text end
	pieces[#pieces+1] = text:sub(keep)
	return tconcat(pieces)
end

local function CollapseTextSegment(text)
	local short = #text < 12
	text = S.Shorten(text)
	if short then return text end
	for pass = 1, 3 do
		if #text < 6 then break end
		local shorter = CollapsePass(text)
		if shorter == text then break end
		text = shorter
	end
	return text
end

local controlEnds = {T = "|t", A = "|a", K = "|k"}
local function ReadEscape(msg, pos)
	local kind = msg:sub(pos+1, pos+1)
	if kind == "|" or kind == "n" or kind == "r" then return pos+1 end
	if controlEnds[kind] then
		local _, finish = msg:find(controlEnds[kind], pos+2, true)
		return finish
	end
	local colorEnd
	if kind == "c" then
		local _, finish = msg:find("^|c%x%x%x%x%x%x%x%x", pos)
		if not finish then _, finish = msg:find("^|cn[%w_]+:", pos) end
		if not finish then return end
		colorEnd = finish
		pos = finish+1
		if msg:sub(pos,pos+1) ~= "|H" then return colorEnd end
	elseif kind ~= "H" then
		return
	end
	local _, label = msg:find("|h", pos+2, true)
	if not label then return end
	local _, finish = msg:find("|h", label+1, true)
	if not finish then return end
	if colorEnd then
		if msg:sub(finish+1,finish+2) ~= "|r" then return colorEnd end
		finish = finish+2
	end
	return finish, true
end

function B:CollapseRepeatedSegments(msg)
	if not self:IsReadable(msg) or type(msg) ~= "string" or #msg < 3 then return false, msg end
	if not msg:find("|", 1, true) then
		local result = CollapseTextSegment(msg)
		return result ~= msg, result
	end

	-- Stream protected tokens. Delay whitespace until the next link is known.
	local parts, pos, previousLink = {}, 1, nil
	while pos <= #msg do
		local pipe = msg:find("|", pos, true)
		local text = msg:sub(pos, pipe and pipe-1 or #msg)
		if not pipe then
			parts[#parts+1] = CollapseTextSegment(text)
			break
		end
		local finish, link = ReadEscape(msg, pipe)
		if not finish then return false, msg end
		local token = msg:sub(pipe, finish)
		if not (link and token == previousLink and text:gsub("　", ""):match("^%s*$")) then
			parts[#parts+1] = CollapseTextSegment(text)
			parts[#parts+1] = token
		end
		previousLink = link and token or nil
		pos = finish+1
	end
	local result = tconcat(parts)
	return result ~= msg, result
end

-- Read-only evaluation for the UI rule tester (no side effects on stats/history/repeat cache)
function B:EvaluateMessagePreview(msg)
	if not B:IsReadable(msg) or type(msg) ~= "string" or msg == "" then return false end
	local filterString, msgLine, tooManyMarkers, emoteCount, spaced = NormalizeMessage(msg)
	local db = C.db

	if C:MatchesAllowWord(msgLine) then return false end
	if db.enableSymbolFilter and tooManyMarkers then
		return true, L["ReasonTooManySymbols"], "symbol"
	end
	if db.enableEmoteTagFilter and emoteCount >= db.emoteTagThreshold then
		return true, format(L["ReasonTooManyEmotes"], emoteCount), "emoteTag"
	end
	local reason = ItemLinkReason(msg)
	if reason then return true, reason, "itemLink" end
	reason = TradeLinkReason(msg)
	if reason then return true, reason, "tradeLink" end
	if db.enableAggressive and (msg:find("|Hjournal") or msg:find("|HclubTicket")) then
		return true, L["ReasonJournalClubLink"], "aggressive"
	end

	local count = 0
	local lesserKeywords = {}
	for k,v in pairs(db.blackWordList) do
		if MatchesWord(v, k, filterString, msgLine, spaced) then
			if v.lesser then
				count = count + 1
				lesserKeywords[#lesserKeywords+1] = k
			else
				return true, format(L[v.combo and "ReasonComboFmt" or "ReasonKeywordFmt"], k), "keyword", {k}
			end
		end
	end
	if count >= db.lesserBlackWordThreshold then
		return true, format(L["ReasonLesserFmt"], tconcat(lesserKeywords, ",")), "lesser", lesserKeywords
	end

	if db.addonRAF then
		for _,tag in ipairs(RaidAlertTagList) do
			if msg:find(tag) then return true, L["ReasonRaidAlert"], "raidAlert" end
		end
	end
	if db.addonQRF then
		for _,tag in ipairs(QuestReportTagList) do
			if msg:find(tag) then return true, L["ReasonQuestReport"], "questReport" end
		end
	end

	local rewritten
	if db.enableMergeRepeat then
		local changed, text = self:CollapseRepeatedSegments(msg)
		if changed then rewritten = text end
	end
	return false, nil, nil, count > 0 and lesserKeywords or nil, rewritten
end

-- Read class and level together so logging a filtered line needs no second lookup.
local function ReadPlayerInfo(guid)
	if not B:IsReadable(guid) or type(guid) ~= "string" or guid == "" or type(GetPlayerInfoByGUID) ~= "function" then return end
	local ok, _, class, _, _, _, _, _, level = pcall(GetPlayerInfoByGUID, guid)
	if not ok then return end
	if not B:IsReadable(class) then class = nil end
	if not B:IsReadable(level) then level = nil end
	return class, level
end

local function RecordBlockedHistory(player, class, msg, event, reason, reasonType, matchedKeywords)
	table.insert(blockedHistory, 1, {
		time = GetTime(),
		player = player,
		class = class,
		msg = msg,
		event = event,
		reason = reason or L["ReasonUnknown"],
		reasonType = reasonType or "other",
		matchedKeywords = matchedKeywords,
	})
	C.sessionBlockedCount = C.sessionBlockedCount + 1
	if #blockedHistory > MAX_BLOCKED_HISTORY then
		table.remove(blockedHistory)
	end
	if C.OnBlockedHistoryUpdated then
		pcall(C.OnBlockedHistoryUpdated, C)
	end
end

local function ReplyToBlockedWhisper(target)
	local text = C:GetBlockAutoReplyText()
	if text == "" then return end
	local send = C_ChatInfo and C_ChatInfo.SendChatMessage or _G.SendChatMessage
	if not send then return end
	send(text, "WHISPER", nil, target)
end

local function InstanceType(api)
	if not api then return end
	local ok, _, kind = pcall(api)
	if ok and B:IsReadable(kind) and type(kind) == "string" then return kind end
end

local function CurrentInstanceKind()
	local kind = InstanceType(GetInstanceInfo) or InstanceType(IsInInstance)
	if kind == "party" or kind == "raid" then return "dungeon" end
	if kind == "pvp" then return "battleground" end
	return "none"
end

local publicNames = {"世界","交易","综合","綜合","寻求组队","尋求組隊","大脚","大腳",
	"world","trade","general","lookingforgroup","lfg"}
local function ChannelBaseLower(name)
	return name:gsub("^%s*%d+%.%s*", ""):lower()
end

local function IsManagedPublicChannel(name)
	if type(name) ~= "string" or C:IsChannelAllowed(name) then return false end
	name = ChannelBaseLower(name)
	for _, word in ipairs(publicNames) do
		if name:find(word, 1, true) then return true end
	end
	return false
end

local function WindowContains(target, ok, ...)
	if not ok then return nil end
	for i = 1, select("#", ...) do
		local item = select(i, ...)
		if B:IsReadable(item) and type(item) == "string" and ChannelBaseLower(item) == target then
			return true
		end
	end
	return false
end

local function HasWindowChannel(index, name)
	if not GetChatWindowChannels then return nil end
	return WindowContains(ChannelBaseLower(name), pcall(GetChatWindowChannels, index))
end

local function ChangeChannel(index, name, restore)
	if HasWindowChannel(index, name) == restore then return true end
	local frame = _G["ChatFrame"..index]
	local method = restore and "AddChannel" or "RemoveChannel"
	local function Try(api, target, raw)
		if not api or not target then return false end
		local ok, result = pcall(api, target, name)
		-- Wrappers can return nil on both success and failure. Verify the actual subscription.
		if GetChatWindowChannels then return HasWindowChannel(index, name) == restore end
		if not ok or not B:IsReadable(result) or result == false then return false end
		return not restore or (raw and result ~= nil) or false
	end
	if Try(_G["ChatFrame_"..method], frame)
		or Try(frame and frame[method], frame)
		or Try(ChatFrameUtil and ChatFrameUtil[method], frame) then return true end
	if restore then return Try(AddChatWindowChannel, index, true) end
	return Try(RemoveChatWindowChannel, index, true)
end

local function HideInstanceChannels(saved)
	if not GetChatWindowChannels then return end
	local seen = {}
	for _, entry in ipairs(saved) do seen[entry.frame..":"..ChannelBaseLower(entry.channel)] = true end
	local function Scan(index, ok, ...)
		if not ok then return end
		for i = 1, select("#", ...) do
			local name = select(i, ...)
			if B:IsReadable(name) and IsManagedPublicChannel(name) and ChangeChannel(index, name, false) then
				local key = index..":"..ChannelBaseLower(name)
				if not seen[key] then
					saved[#saved+1] = {frame=index, channel=name}
					seen[key] = true
				end
			end
		end
	end
	for index = 1, NUM_CHAT_WINDOWS or 10 do Scan(index, pcall(GetChatWindowChannels, index)) end
end

local restoreToken, restoring, pendingNotice = 0, false, false

function C:RestoreInstanceChannels()
	if restoring then return end
	restoring = true
	local saved = self.db.instanceHiddenChannels
	for i = #saved, 1, -1 do
		local entry = saved[i]
		if ChangeChannel(entry.frame, entry.channel, true) then table.remove(saved, i) end
	end
	self.instancePublicHidden = false
	restoring = false
	if #saved == 0 then restoreToken = restoreToken + 1 end
end

local function RetryRestoreChannels(announce)
	if not C.db or C.instancePublicHidden or restoring then return end
	local saved = C.db.instanceHiddenChannels
	if #saved == 0 then return end
	C:RestoreInstanceChannels()
	if C.OnInstanceChannelsChanged then pcall(C.OnInstanceChannelsChanged, C) end
	if #saved == 0 then
		pendingNotice = false
		if announce then print("|cffff9933ECF|r", L["ChannelsRestored"]) end
	end
end

local function ScheduleRestoreRetry()
	if not C_Timer or not C_Timer.After then return end
	restoreToken = restoreToken + 1
	local token = restoreToken
	local function Retry()
		if token == restoreToken then RetryRestoreChannels(true) end
	end
	C_Timer.After(1.5, Retry)
	C_Timer.After(4, Retry)
end

local function OnChannelEvent()
	RetryRestoreChannels(true)
end
B:AddEventScript("CHAT_MSG_CHANNEL_NOTICE", OnChannelEvent)
B:AddEventScript("CHANNEL_UI_UPDATE", OnChannelEvent)

function C:RefreshInstancePublicChannels()
	local kind, previous = CurrentInstanceKind(), self.instancePublicHidden
	local hide = not self:IsPaused() and ((kind == "dungeon" and self.db.hidePublicInDungeon)
		or (kind == "battleground" and self.db.hidePublicInBattleground))
	if kind ~= self.instanceKind then S.Reset() end
	self.instanceKind = kind
	self.instancePublicHidden = hide
	local saved = self.db.instanceHiddenChannels
	if hide then
		pendingNotice = false
		restoreToken = restoreToken + 1
		for i=#saved,1,-1 do
			local entry=saved[i]
			if self:IsChannelAllowed(entry.channel) and ChangeChannel(entry.frame,entry.channel,true) then table.remove(saved,i) end
		end
		HideInstanceChannels(saved)
	elseif #saved > 0 then
		self:RestoreInstanceChannels()
		if #saved > 0 then ScheduleRestoreRetry() end
	end
	if hide and not previous then
		print("|cffff9933ECF|r", L[kind == "dungeon" and "DungeonHidden" or "BattlegroundHidden"])
	elseif not hide and (previous or (pendingNotice and #saved == 0)) then
		-- A zone refresh can finish a pending restore before the channel notice arrives.
		pendingNotice = #saved > 0
		print("|cffff9933ECF|r", L[pendingNotice and "ChannelsPending" or "ChannelsRestored"])
	end
	if self.OnInstanceChannelsChanged then pcall(self.OnInstanceChannelsChanged, self) end
end

local function RefreshChannels()
	S.Reset()
	C:RefreshInstancePublicChannels()
end
B:AddEventScript("PLAYER_ENTERING_WORLD", RefreshChannels)
B:AddEventScript("ZONE_CHANGED_NEW_AREA", RefreshChannels)
B:AddEventScript("PLAYER_LOGOUT", function() C:RestoreInstanceChannels() end)

local prevLineID, prevEvent, filterResult, filterRewrittenMsg
C.sessionSecretSkipped = 0
local lastSecretTick, lastSecretEvent
local function RecordSecretSkipped(event, lineReadable)
	-- Readable IDs have already passed the normal multi-window cache.
	if not lineReadable then
		local tick = GetTime()
		if tick == lastSecretTick and event == lastSecretEvent then return end
		lastSecretTick, lastSecretEvent = tick, event
	end
	C.sessionSecretSkipped = C.sessionSecretSkipped + 1
	if C.OnBlockedHistoryUpdated then pcall(C.OnBlockedHistoryUpdated, C) end
end

local function IsMine(player,guid)
	if player and player == playerName then return true end
	if guid and guid ~= "" and UnitGUID then
		local ok, own=pcall(UnitGUID,"player")
		return ok and B:IsReadable(own) and guid==own
	end
end

local function Relationships(guid)
	local friend,guild,group
	if guid and guid~="" then
		friend = C_BattleNet_GetGameAccountInfoByGUID(guid)
		if not B:IsReadable(friend) then return false,false end
		if not friend then friend=C_FriendList_IsFriend(guid) end
		guild,group = IsGuildMember(guid),IsGUIDInGroup(guid)
		if not B:IsReadable(friend,guild,group) then return false,false end
	end
	local ex=C.db.exemptions
	return friend or guild or group,(ex.friends and friend) or (ex.guild and guild) or (ex.group and group)
end

local function ShouldCheckLevel(event, player, guid, flags, trusted)
	if not C.db.enableLowLevelFilter or trusted then return false end
	if event ~= "CHAT_MSG_CHANNEL" and event ~= "CHAT_MSG_SAY" and event ~= "CHAT_MSG_YELL" then return false end
	if type(player) ~= "string" or player == "" or flags == "GM" or flags == "DEV" then return false end
	return B:IsReadable(guid) and type(guid) == "string" and guid:match("^Player%-.") and not IsMine(player, guid)
end

local function EvaluateChat(event, msg, lineReadable, player, language, display, channel, flags, _, channelIndex, base, _, _, guid)
	if not B:IsReadable(flags) then flags = nil end
	if not B:IsReadable(guid) then guid = nil end
	if not B:IsReadable(channelIndex) then channelIndex = nil end
	local readable = B:IsReadable(msg)
	local emote = event=="CHAT_MSG_EMOTE" or event=="CHAT_MSG_TEXT_EMOTE"
	if emote and guid and guid~="" and not guid:match("^Player%-") then return end
	local original=msg
	if B:IsReadable(player) then
		if readable and event=="CHAT_MSG_TEXT_EMOTE" then
			local short=Ambiguate(player,"none")
			if msg:sub(1,#player)==player then msg=msg:sub(#player+1)
			elseif msg:sub(1,#short)==short then msg=msg:sub(#short+1) end
		end
		local manual = player ~= "" and flags ~= "GM" and flags ~= "DEV" and C:IsPlayerManuallyBlocked(player)
		player = Ambiguate(player, "none")
		if manual and player ~= playerName then
			if event == "CHAT_MSG_WHISPER" and C.db.enableBlockAutoReply == true then
				pcall(ReplyToBlockedWhisper, player)
			end
			RecordBlockedHistory(player, ReadPlayerInfo(guid), readable and original or L["SecretMsgPlaceholder"], event,
				L["ReasonManualBlockedPlayer"], "manualPlayer")
			return true
		end
	else
		player = nil
	end
	if event=="CHAT_MSG_CHANNEL" then
		if C:IsChannelAllowed(base) or C:IsChannelAllowed(channel) or C:IsChannelAllowed(display) then return end
		if C.instancePublicHidden and (not B:IsReadable(base,channel,display)
			or IsManagedPublicChannel(base) or IsManagedPublicChannel(channel) or IsManagedPublicChannel(display)) then return true end
	end
	if not readable then
		RecordSecretSkipped(event, lineReadable)
		return
	end
	if not player and IsMine(nil,guid) then
		return
	end
	if next(C.db.allowWordList) and C:MatchesAllowWord(select(2,NormalizeMessage(msg))) then return end
	if player and C.db.enableLanguage and B:IsReadable(language) and not availableLanguages[language] then
		RecordBlockedHistory(player, ReadPlayerInfo(guid), original, event, L["ReasonLanguage"], "language")
		return true
	end

	local isTrusted, exempt = Relationships(guid)
	local checkLevel = ShouldCheckLevel(event, player, guid, flags, isTrusted)
	local class
	if checkLevel then
		local level
		class, level = ReadPlayerInfo(guid)
		if type(level) == "number" and level >= 1 and level <= 10 and level % 1 == 0 then
			RecordBlockedHistory(player, class, original, event, L["ReasonLowLevel"], "lowLevel")
			return true
		end
	end
	local result, reason, reasonType, keys, collapsed = ECFfilter(event,msg,player,flags,exempt,isTrusted,guid,channelIndex)
	if result then
		if player and not isTrusted and reasonType ~= "autoLearn" then
			blockedPlayers[player] = blockedPlayers[player] + 1
			blockedMsgs[result] = blockedMsgs[result] + 1
		end
		if not checkLevel then class = ReadPlayerInfo(guid) end
		RecordBlockedHistory(player or L["SecretPlayerPlaceholder"], class, original, event, reason, reasonType, keys)
		return true
	elseif collapsed then
		return false, L["MergeRepeatPrefix"] .. collapsed
	end
end

local function RunPreECFfilter(self, event, msg, ...)
	local lineID = select(10, ...)
	local lineReadable = B:IsReadable(lineID)
	if not lineReadable or not lineID then
		return EvaluateChat(event, msg, lineReadable, ...)
	end
	if lineID == prevLineID and event == prevEvent then
		return filterResult, filterRewrittenMsg, true
	end
	-- Reserve a fail-open result in case evaluation raises on the first window.
	prevLineID, prevEvent, filterResult, filterRewrittenMsg = lineID, event, nil, nil
	filterResult, filterRewrittenMsg = EvaluateChat(event, msg, lineReadable, ...)
	return filterResult, filterRewrittenMsg
end

local MAX_FILTER_ERRORS = 5
local function ReportFilterError(err)
	local detail = B:IsReadable(err) and tostring(err) or "?"
	print("|cffff9933ECF|r", format(L["FilterErrorSkipped"], detail))
end

local function PreECFfilter(self, event, msg, ...)
	if C:IsPaused() then return end
	local ok, block, rewritten, cached = pcall(RunPreECFfilter, self, event, msg, ...)
	if not ok then
		C.filterErrorCount = C.filterErrorCount + 1
		if C.filterErrorCount == 1 then pcall(ReportFilterError, block) end
		if C.filterErrorCount >= MAX_FILTER_ERRORS then
			C:SetPaused(true)
			pcall(print, "|cffff5555ECF|r", L["FilterAutoPaused"])
		end
		return
	end
	if not cached then C.filterErrorCount = 0 end
	if block then return true end
	if rewritten then return false, rewritten, ... end
end

-- MonsterSayFilter
-- Turn off MSF in certain quests. Chat msg are repeated but important in these quests.
local MSFOffQuestT = {[42880] = true, [54090]=true,} -- 42880: Meeting their Quota; 54090: Toys For Destruction
local MSFOffQuestFlag = false

--TODO: If player uses hearthstone to leave questzone, QUEST_REMOVED is not fired.
local function QuestChanged(self,event,questId)
	if MSFOffQuestT[questId] then MSFOffQuestFlag = event == "QUEST_ACCEPTED" end
end
B:AddEventScript("QUEST_ACCEPTED", QuestChanged)
B:AddEventScript("QUEST_REMOVED", QuestChanged)

local MSL, MSLPos, lastMSID, lastMSIDResult = {}, 1, nil, false
local function MonsterFilter(self,_,msg,_,_,_,_,_,_,_,_,_,lineID)
	if C:IsPaused() then return end
	if not B:IsReadable(msg, lineID) then return end
	if not C.db.enableMSF or MSFOffQuestFlag then return end
	if not lineID or lineID ~= lastMSID then -- for multi chat tabs, check only once
		lastMSID = lineID

		for _, v in ipairs(MSL) do
			if v == msg then
				lastMSIDResult = true
				return true
			end
		end
		MSL[MSLPos] = msg
		MSLPos = MSLPos + 1
		if MSLPos > 7 then MSLPos = MSLPos - 7 end
		lastMSIDResult = false
	end
	return lastMSIDResult
end

-- System Message
local SystemFilterTag = {
	-- !!! Always add parentheses since gsub() has two return values !!! (xxx:gsub())
}
B:AddInitScript(function()
	if UnitLevel("player") == GetMaxPlayerLevel() then -- spell learn, only when max level
		local SSFilterStrings = {
			(ERR_LEARN_ABILITY_S:gsub("%%s","(.*)")),
			(ERR_LEARN_SPELL_S:gsub("%%s","(.*)")),
			(ERR_SPELL_UNLEARNED_S:gsub("%%s","(.*)")),
			(ERR_LEARN_PASSIVE_S:gsub("%%s","(.*)")),
			(ERR_PET_SPELL_UNLEARNED_S:gsub("%%s","(.*)")),
			(ERR_PET_LEARN_ABILITY_S:gsub("%%s","(.*)")),
			(ERR_PET_LEARN_SPELL_S:gsub("%%s","(.*)")),
		}
		local i = #SystemFilterTag
		for j, s in ipairs(SSFilterStrings) do SystemFilterTag[i+j] = s end
	end
end)

local function SystemMsgFilter(self,_,msg)
	if C:IsPaused() then return end
	if not B:IsReadable(msg) then return end
	for _, s in ipairs(SystemFilterTag) do if msg:find(s) then return true end end
	if C:MatchSystemWord(msg) then return true end
end

-- Achievement Filter
local achievements, achievementIdx = {}, {}
local function AchievementReady()
	local id = achievementIdx[1]
	local area, guild = {}, {}
	for guid,entry in pairs(achievements[id]) do
		local event = entry.event
		local _,class,_,_,_,name,server = GetPlayerInfoByGUID(guid)
		if B:IsReadable(name, server, class) and name and class and RAID_CLASS_COLORS[class] then
			if server and server ~= "" and server ~= playerServer then name = name.."-"..server end
			local s = format("|c%s|Hplayer:%s|h%s|h|r", RAID_CLASS_COLORS[class].colorStr, name, name)
			if event == "CHAT_MSG_ACHIEVEMENT" then
				area[#area+1] = s
			else
				guild[#guild+1] = s
			end
		else
			SendMessage(event, entry.msg)
		end
	end
	if #area > 0 then SendMessage("CHAT_MSG_ACHIEVEMENT", format(L["GotAchievement"], tconcat(area, L["And"]), GetAchievementLink(id))) end
	if #guild > 0 then SendMessage("CHAT_MSG_GUILD_ACHIEVEMENT", format(L["GotAchievement"], tconcat(guild, L["And"]), GetAchievementLink(id))) end
	achievements[id] = nil
	tremove(achievementIdx, 1)
end

local function AchievementFilter(self, event, msg, _, _, _, _, _, _, _, _, _, _, guid)
	if not C_Timer_After then return false end
	if C:IsPaused() then return end
	if not B:IsReadable(msg, guid) then return end
	if not C.db.enableCFA or not guid or not guid:find("Player") then return end
	local id = tonumber(msg:match("|Hachievement:(%d+)"))
	if not id then return end
	if not achievements[id] then
		achievements[id] = {}
		achievementIdx[#achievementIdx+1] = id
		C_Timer_After(0.5, AchievementReady)
	end
	local stat = achievements[id][guid]
	if not stat or (stat.event == "CHAT_MSG_ACHIEVEMENT" and event == "CHAT_MSG_GUILD_ACHIEVEMENT") then
		achievements[id][guid] = {event = event, msg = msg}
	end
	return true
end

-- Loot Filter
local function lootItemFilter(self,_,msg)
	if C:IsPaused() then return end
	if not B:IsReadable(msg) then return end
	local itemID = tonumber(msg:match("|Hitem:(%d+)"))
	if not itemID then return end -- pet cages don't have 'item'
	if C.db.lootItemFilterList[itemID] then return true end
	local quality = C_Item_GetItemQualityByID(itemID)
	if quality and quality < C.db.lootQualityMin then return true end
end

local function lootCurrecyFilter(self,_,msg)
	if C:IsPaused() then return end
	if not B:IsReadable(msg) then return end
	local currencyID = tonumber(msg:match("|Hcurrency:(%d+)"))
	if C.db.lootCurrencyFilterList[currencyID] then return true end
end

local function DeclinePartyInvite()
	local decline = C_PartyInfo and C_PartyInfo.DeclineInvite or DeclineGroup
	if decline then decline() end
	StaticPopup_Hide("PARTY_INVITE")
end

local function IsStranger(guid)
	return not (C_BattleNet_GetGameAccountInfoByGUID(guid) or C_FriendList_IsFriend(guid) or IsGuildMember(guid))
end

B:AddEventScript("PARTY_INVITE_REQUEST", function(self, _, inviterName, _, _, _, _, _, guid)
	if C:IsPaused() or not C.db then return end
	if C:IsPlayerManuallyBlocked(inviterName) then return DeclinePartyInvite() end
	if C.db.enableInvite and B:IsReadable(guid) and guid and guid ~= "" and IsStranger(guid) then
		DeclinePartyInvite()
	end
end)

B:AddEventScript("GROUP_INVITE_CONFIRMATION", function()
	if C:IsPaused() or not C.db or not GetNextPendingInviteConfirmation or not RespondToInviteConfirmation then return end
	if not C.db.enableInvite and not next(C.db.manualBlockedPlayers) then return end
	local guid = GetNextPendingInviteConfirmation()
	if not B:IsReadable(guid) or not guid or guid == "" then return end
	local manual = false
	if GetInviteConfirmationInfo then
		local ok, _, name = pcall(GetInviteConfirmationInfo, guid)
		manual = ok and C:IsPlayerManuallyBlocked(name)
	end
	if manual or (C.db.enableInvite and IsStranger(guid)) then
		RespondToInviteConfirmation(guid, false)
		StaticPopup_Hide("GROUP_INVITE_CONFIRMATION")
	end
end)

local function ExtractMenuTarget(data)
	if not B:IsReadable(data) or type(data) ~= "table" then return end
	local unit = data.unit
	if not B:IsReadable(unit) then return end
	local name, server
	if unit and unit ~= "" then
		if UnitIsPlayer then
			local player = UnitIsPlayer(unit)
			if not B:IsReadable(player) or not player then return end
		end
		if UnitIsUnit then
			local own = UnitIsUnit(unit, "player")
			if not B:IsReadable(own) or own then return end
		end
		name, server = C:GetUnitPlayerName(unit)
		if not name then return end
	end
	if not B:IsReadable(name, server) then return end
	if not name or name == "" then
		if not B:IsReadable(data.name, data.chatTarget, data.server) then return end
		name, server = data.name, data.server
		if not name or name == "" then name = data.chatTarget end
	end
	local key, display = C:NormalizePlayerName(name, server)
	if key and not C:IsOwnPlayer(key) then return display end
end

local function AddPlayerMenu(_, root, data)
	if not root or not root.CreateButton then return end
	local ok, name = pcall(ExtractMenuTarget, data)
	if not ok or not name then return end
	local blocked = C:IsPlayerManuallyBlocked(name)
	if root.CreateDivider then root:CreateDivider() end
	root:CreateButton(L[blocked and "MenuUnblockPlayer" or "MenuBlockPlayer"], function()
		local state, result = C:ToggleManualBlockedPlayer(name)
		if state == nil then print(result)
		else print(format(L[state and "PlayerAdded" or "PlayerRemoved"], result)) end
	end)
end

B:AddInitScript(function()
	if not Menu or not Menu.ModifyMenu then return end
	for _, tag in ipairs({"MENU_UNIT_FRIEND", "MENU_UNIT_CHAT_ROSTER", "MENU_UNIT_PLAYER",
		"MENU_UNIT_PARTY", "MENU_UNIT_RAID_PLAYER", "MENU_UNIT_TARGET",
		"MENU_UNIT_FOCUS", "MENU_UNIT_ENEMY_PLAYER"}) do
		pcall(Menu.ModifyMenu, tag, AddPlayerMenu)
	end
end)

local cities = {
	"暴风城","暴風城","stormwind","奥格瑞玛","奧格瑪","orgrimmar","铁炉堡","鐵爐堡","ironforge",
	"达纳苏斯","達納蘇斯","darnassus","幽暗城","undercity","雷霆崖","thunder bluff",
	"银月城","銀月城","silvermoon","埃索达","艾克索達","exodar","沙塔斯","撒塔斯","shattrath",
	"达拉然","達拉然","dalaran","伯拉勒斯","波拉勒斯","boralus","祖达萨","達薩亞洛","dazar'alor",
	"奥利波斯","奧睿博司","oribos","瓦德拉肯","沃卓肯","valdrakken","多恩诺嘉尔","多恩諾加","dornogal",
	"锦绣谷","恆春谷","vale of eternal blossoms","七星殿","七星廟","seven stars","双月殿","雙月廟","two moons",
}
local initialChatBubbles
local function CurrentZone()
	local zone
	for _, key in ipairs({"GetZoneText", "GetMinimapZoneText", "GetSubZoneText"}) do
		local ok, name = pcall(_G[key])
		if ok and B:IsReadable(name) and type(name) == "string" and name ~= "" then
			zone = zone or name
			local lower = name:lower()
			for _, city in ipairs(cities) do
				if lower:find(city, 1, true) then return name, true end
			end
		end
	end
	return zone or "?", false
end

local bubbleOverride = false

local function ReadBubbleSetting()
	local ok, value = pcall(C_CVar and C_CVar.GetCVar or GetCVar, "chatBubbles")
	if ok and B:IsReadable(value) and (value == "0" or value == "1" or value == 0 or value == 1) then
		initialChatBubbles = tostring(value)
	end
end

local function SetBubbleOverride(hide)
	if not hide and not bubbleOverride then return end
	-- Never sample our own override as the original setting.
	if hide and not bubbleOverride and not initialChatBubbles then ReadBubbleSetting() end
	local target = hide and "0" or initialChatBubbles or "1"
	local ok, result = pcall(C_CVar and C_CVar.SetCVar or SetCVar, "chatBubbles", target)
	if ok and result ~= false then bubbleOverride = hide end
end

function C:ApplyBubbleMode(restore)
	if not self.db then return end
	local zone, city = CurrentZone()
	local mode = self.db.bubbleMode
	if restore or mode ~= "off" then
		SetBubbleOverride(mode == "all" or (mode == "city" and city))
	end
	self.bubbleZone, self.bubbleHidden = zone, bubbleOverride
	if self.OnBubbleChanged then pcall(self.OnBubbleChanged, self) end
end

B:AddEventScript("PLAYER_LOGOUT", function() SetBubbleOverride(false) end)

local function UpdateZone() C:ApplyBubbleMode() end
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA"}) do
	B:AddEventScript(event, UpdateZone)
end

B:AddInitScript(function()
	ReadBubbleSetting()
	UpdateZone()
	RefreshChannels()
	if UIErrorsFrame and UIErrorsFrame.AddMessage then
		local original = UIErrorsFrame.AddMessage
		UIErrorsFrame.AddMessage = function(frame, text, ...)
			if not C:IsPaused() and C.db.enableUIErrorsFilter and next(C.db.systemWordList) and B:IsReadable(text) then
				local success, blocked = pcall(C.MatchSystemWord, C, text)
				if success and blocked then return end
			end
			return original(frame, text, ...)
		end
	end
end)

-- init
B:AddInitScript(function()
	playerName, playerServer = GetUnitName("player"), GetRealmName()
	if C:IsForeverClient() then playerName = C:GetUnitPlayerName("player") or playerName end
	LoadBlockedPlayers()
	for i=1, GetNumLanguages() do availableLanguages[GetLanguageByIndex(i)] = true end
	-- Disable community invite
	B:ApplyCommunitySetting(C.db.enableCommunity)
	-- In case db is not ready
	local ChatFrame_AddMessageEventFilter = ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter or _G.ChatFrame_AddMessageEventFilter
	for event in pairs(chatEvents) do ChatFrame_AddMessageEventFilter(event, PreECFfilter) end
	ChatFrame_AddMessageEventFilter("CHAT_MSG_MONSTER_SAY", MonsterFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_MONSTER_EMOTE", MonsterFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", SystemMsgFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_ACHIEVEMENT", AchievementFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD_ACHIEVEMENT", AchievementFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_LOOT", lootItemFilter)
	ChatFrame_AddMessageEventFilter("CHAT_MSG_CURRENCY", lootCurrecyFilter)
end)

-- Export blocked history for config UI
C.blockedHistory = blockedHistory
