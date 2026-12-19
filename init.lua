-- ECF
local _, ecf = ...
ecf[1] = {} -- Base
ecf[2] = {} -- Locales
ecf[3] = {} -- Config
local B = unpack(ecf)
B.locales, B.locale = {}, "enUS"

function B:RegisterLocale(code)
	self.locales[code] = {}
	return self.locales[code]
end

function B:ResolveLocale(choice)
	if choice == "auto" then choice = GetLocale() end
	return self.locales[choice] and choice or "enUS"
end

function B:SelectLocale(choice)
	self.locale = self:ResolveLocale(choice)
	return self.locale
end

setmetatable(ecf[2], {__index=function(_, key)
	local cur, en = B.locales[B.locale], B.locales.enUS
	if cur and cur[key] ~= nil then return cur[key] end
	if en and en[key] ~= nil then return en[key] end
	return key
end})

-- Lockdown is a UI hint. Each chat field still needs its own readability check.
function B:IsResting()
	local ok, resting = pcall(IsResting)
	return ok and self:IsReadable(resting) and not not resting
end

function B:IsChatLockedDown()
	local check = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
	if not check then return false end
	local ok, locked = pcall(check)
	return ok and self:IsReadable(locked) and locked == true
end

function B:IsReadable(...)
	if not issecretvalue then return true end
	for i = 1, select("#", ...) do
		if issecretvalue(select(i, ...)) then return false end
	end
	return true
end

function B:ApplyCommunitySetting(enabled)
	if C_CVar.GetCVar("showToastClubInvitation") ~= nil then
		C_CVar.SetCVar("showToastClubInvitation", enabled and 0 or 1)
	end
end

-- Lua
local ipairs = ipairs

--Event
local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function(self,event,...)
	for _, func in ipairs(self[event]) do func(self,event,...) end
end)

function B:AddEventScript(event, func)
	if not frame[event] then
		frame[event] = {}
		frame:RegisterEvent(event)
	end
	local t = frame[event]
	t[#t+1] = func
end

-- Init
local init = {}
B:AddEventScript("PLAYER_LOGIN", function()
	for _,f in ipairs(init) do f() end
	init = nil
end)

function B:AddInitScript(func) init[#init+1] = func end
