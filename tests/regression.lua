-- Run from the addon directory with Lua 5.1: lua tests/regression.lua
local failures, total = 0, 0
local function test(name, f)
 total = total + 1
 local ok, err = pcall(f)
 print((ok and 'PASS ' or 'FAIL ') .. name .. (ok and '' or ': '..tostring(err)))
 if not ok then failures = failures + 1 end
end

local function makeMockWidget(events, labels)
 local function newObject(kind, name)
  local o = {
   _kind = kind, _name = name, _shown = true, _text = '', _val = 0,
   _scripts = {}, _focus = false, _level = 1, _height = 462, _width = 562,
  }
  function o:RegisterEvent(e) events[e] = self end
  function o:SetScript(ev, cb) self._scripts[ev] = cb; if ev == 'OnEvent' then self.cb = cb end end
  function o:GetScript(ev) return self._scripts[ev] end
  function o:SetSize(w, h) self._width, self._height = w, h end
  function o:SetWidth(w) self._width = w end
  function o:SetHeight(h) self._height = h end
  function o:GetHeight() return self._height end
  function o:GetWidth() return self._width end
  function o:SetPoint(...) self._point={...} end
  function o:GetPoint() return unpack(self._point) end
  function o:ClearAllPoints() self._point=nil end
  function o:SetScale(scale) self.scale=scale end
  function o:SetAllPoints() end
  function o:Show() self._shown = true end
  function o:Hide() self._shown = false end
  function o:IsShown() return self._shown end
  function o:EnableMouse(value) self.mouseEnabled=value end
  function o:SetPropagateKeyboardInput(val) self.propagate=val end
  function o:EnableKeyboard(val) self.keyboard=val end
  function o:EnableMouseWheel() end
  function o:SetMovable() end
  function o:SetClampedToScreen() end
  function o:SetFrameStrata() end
  function o:SetFrameLevel(l) self._level = l end
  function o:GetFrameLevel() return self._level end
  function o:RegisterForDrag() end
  function o:StartMoving() end
  function o:StopMovingOrSizing() end
  function o:SetAutoFocus() end
  function o:SetFontObject() end
  function o:SetTextInsets() end
  function o:SetTextColor(...) self.rgba={...} end
  function o:SetJustifyH() end
  function o:SetWordWrap(value) self.wrap=value end
  function o:SetMaxLines(n) self.maxLines=n end
  function o:SetMultiLine() end
  function o:SetText(t) self._text = t or '' end
  function o:GetText() return self._text end
  function o:SetFocus() self._focus = true end
  function o:ClearFocus() self._focus = false end
  function o:HasFocus() return self._focus end
  function o:HighlightText() end
  function o:SetColorTexture() end
  function o:SetTexture() end
  function o:SetVertexColor() end
  function o:SetTexCoord() end
  function o:SetAlpha() end
  function o:SetOrientation() end
  function o:SetMinMaxValues(a, b) self._min, self._max = a, b end
  function o:SetValueStep() end
  function o:SetObeyStepOnDrag() end
  function o:SetValue(v) self._val = v end
  function o:GetValue() return self._val end
  function o:SetThumbTexture() end
  function o:SetScrollChild(c) self._child = c end
  function o:SetVerticalScroll(v) self._scroll = v end
  function o:GetVerticalScroll() return self._scroll or 0 end
  function o:GetVerticalScrollRange() return 100 end
  function o:CreateTexture() return newObject('Texture') end
  function o:CreateFontString()
   local label = newObject('FontString')
   label.parent = self
   function label:GetStringHeight() return self.measuredHeight or 0 end
   labels[#labels+1] = label
   return label
  end
  return o
 end
 return newObject
end

local function setup(modern, saved, noLibs, failRegistration, withUI, locale, readBubble, toc, noPlayerInfo, syncPresets)
 local env = setmetatable({}, {__index = _G})
 env.InCombatLockdown=function() return false end
 env._G = env
 env.format, env.max, env.min, env.tremove = string.format, math.max, math.min, table.remove
 local events, filters, timers, output = {}, {}, {}, {}
 env.labels = {}
 local newObject = makeMockWidget(events, env.labels)
 env.widgets = {}
 env.CreateFrame = function(kind, name, parent)
  local widget = newObject(kind, name)
  widget.parent = parent
  env.widgets[#env.widgets+1] = widget
  return widget
 end
 env.UIParent = newObject('Frame', 'UIParent')
 env.UISpecialFrames = {}
 env.SlashCmdList = {}
 env.GameTooltip = {
  SetOwner = function() end, SetText = function() end, AddLine = function() end,
  SetHyperlink = function() end, Show = function() end, Hide = function() end,
 }
 env.hooksecurefunc = function() end
 env.ChatEdit_InsertLink = function() end
 env.now = 100
 env.GetTime = function() return env.now end
 env.GetZoneText = function() return env.zone end
 env.UIErrorsFrame = {AddMessage = function(_, text, color) return text, color end}
 env.filters = filters
 env.time=function() return env.now end
 env.menus={}
 if modern then
  env.Menu={ModifyMenu=function(tag,callback) env.menus[tag]=callback end}
  env.UnitIsUnit=function(unit) return unit=='player' end
  env.UnitIsPlayer=function(unit) return unit~='npc' end
  env.GetBuildInfo=function() return 'version','build','date',toc end
  env.UnitName=function(unit)
   if toc==16001 then
    if unit=='player' then return '自','己' end
    return '问','世间'
   end
   if unit=='player' then return 'Self','Realm' end
   return 'Other','Realm'
  end
 end
 env.GetUnitName = function() return 'Self' end
 env.GetRealmName = function() return 'Realm' end
 env.UnitLevel = function() return 60 end
 env.GetMaxPlayerLevel = function() return 60 end
 env.GetLocale = function() return locale or 'zhCN' end
 env.GetNumLanguages = function() return 1 end
 env.GetLanguageByIndex = function() return 'Common' end
 env.Ambiguate = function(s) return s:gsub('%-Realm$', '') end
 env.C_BattleNet = {GetGameAccountInfoByGUID = function() end}
 env.C_FriendList = {IsFriend = function(g) return g == 'Player-friend' end}
 env.IsGuildMember = function(g) return g == 'Player-guild' end
 env.IsGUIDInGroup = function(g) return g == 'Player-group' end
 env.C_Timer = {After = function(_, f) timers[#timers+1] = f end}
 env.itemCache = {[12345] = '|cff0070dd|Hitem:12345|h[Sword]|h|r'}
 env.C_Item = {
  GetItemInfo = function(id)
   local link = env.itemCache[id]
   if link then return 'Item' .. tostring(id), link end
  end,
  GetItemQualityByID = function() end,
  GetItemIconByID = function() return 135328 end,
 }
 env.GetItemInfo = env.C_Item.GetItemInfo
 if modern then env.GetItemInfo = false end
 env.C_CurrencyInfo = {
  GetCurrencyLink = function(id) if id == 7 or id == 999 then return '|cffffffff|Hcurrency:'..id..'|h[Currency]|h|r' end end,
  GetCurrencyInfo = function() return {iconFileID = 133784} end,
 }
 env.C_AddOns = {
  GetAddOnMetadata = function(_, field)
   if field == 'Title' then return 'EnhancedChatFilter Forever' end
   if field == 'Version' then return '1.7.2' end
  end,
 }
 env.C_CVar = {GetCVar = function(key)
  if key=='chatBubbles' and readBubble then return readBubble() end
  return '1'
 end, SetCVar = function(_, v) env.toast = v end}
 env.SetCVar = env.C_CVar.SetCVar
 env.GetAchievementLink = function(id) return '|Hachievement:'..id..'|h[Achievement]|h' end
 env.infoCalls=0
 if not noPlayerInfo then
  env.GetPlayerInfoByGUID=function()
   env.infoCalls=env.infoCalls+1
   if env.missingPlayer then return end
   if env.level=='throws' then error('unavailable') end
   if env.level==nil or env.level=='seven' then return 'Warrior','WARRIOR',nil,nil,nil,'Other','' end
   return 'Warrior','WARRIOR',nil,nil,nil,'Other','',env.level
  end
 end
 env.RAID_CLASS_COLORS = {WARRIOR = {colorStr = 'ffffffff'}}
 env.ChatTypeInfo = {ACHIEVEMENT={r=1,g=1,b=1}, GUILD_ACHIEVEMENT={r=1,g=1,b=1}}
 env.NUM_CHAT_WINDOWS = 1
 env.ChatFrame1 = {IsEventRegistered=function() return true end, AddMessage=function(_,s) output[#output+1]=s end}
 env.ChatFrame_AddMessageEventFilter = function(e,f) filters[e] = f end
 if modern then
  env.ChatFrameUtil = {AddMessageEventFilter=env.ChatFrame_AddMessageEventFilter}
  env.ChatFrame_AddMessageEventFilter = false
 end
 env.ITEM_QUALITY_COLORS = {}
 for i=0,4 do env.ITEM_QUALITY_COLORS[i]={hex=''}; env['ITEM_QUALITY'..i..'_DESC']='Quality' end
 for _,k in ipairs({'ERR_LEARN_ABILITY_S','ERR_LEARN_SPELL_S','ERR_SPELL_UNLEARNED_S','ERR_LEARN_PASSIVE_S','ERR_PET_SPELL_UNLEARNED_S','ERR_PET_LEARN_ABILITY_S','ERR_PET_LEARN_SPELL_S'}) do env[k]=k..'%s' end
 env.notes = {}
 env.print = function(_,msg) table.insert(env.notes,msg) end
 env.issecretvalue = function(v) return type(v)=='table' and v.secret == true end
 env.DeclineGroup = function() env.declined = true end
 env.StaticPopup_Hide = function() end
 local dbicon = {registered = {}, shown = {}, registerCount = 0}
 function dbicon:IsRegistered(n) return self.registered[n] ~= nil end
 function dbicon:Register(n, obj, db)
  if failRegistration then error('simulated minimap creation failure') end
  self.registered[n] = {object = obj, db = db}
  self.registerCount = self.registerCount + 1
 end
 function dbicon:Show(n) self.shown[n] = true end
 function dbicon:Hide(n) self.shown[n] = false end
 env.dbicon = dbicon
 local ldb = {}
 function ldb:NewDataObject(name, obj) env.broker, env.brokerName = obj, name return obj end
 env.LibStub = function(major)
  if noLibs and (major == 'LibDataBroker-1.1' or major == 'LibDBIcon-1.0') then return nil end
  if major == 'LibDataBroker-1.1' then return ldb end
  if major == 'LibDBIcon-1.0' then return dbicon end
  return nil
 end
 env.Settings = {
  RegisterCanvasLayoutCategory = function(panel, name)
   env.registeredBlizPanel = panel
   return {GetID = function() return name end}
  end,
  RegisterAddOnCategory = function(cat) env.registeredCategory = cat end,
  OpenToCategory = function(id) env.openedCategory = id end,
 }
 env.ecfDB = saved
 local ns = {}
 local files = {'init.lua','Locales/enUS.lua','Locales/zhCN.lua','Locales/zhTW.lua','config.lua','learner.lua'}
 if withUI ~= false then files[#files+1] = 'ui.lua' end
 files[#files+1] = 'minimap.lua'
 files[#files+1] = 'smart.lua'
 files[#files+1] = 'filters.lua'
 for _,file in ipairs(files) do
  local f = assert(io.open(file,'rb')); local src=f:read('*a'); f:close()
  local chunk = assert(loadstring((src:gsub('^\239\187\191','')), '@'..file)); setfenv(chunk,env); chunk('EnhancedChatFilterForever',ns)
 end
 local function fire(e,...) local f=assert(events[e],e); f.cb(f,e,...) end
 -- Legacy fixtures supply their own keyword lists.
 local sync = ns[3].SyncDefaultKeywordPresets
 if not syncPresets then ns[3].SyncDefaultKeywordPresets = function() return 0 end end
 fire('PLAYER_LOGIN')
 ns[3].SyncDefaultKeywordPresets = sync
 local function chat(e,msg,id,guid,player)
  return filters[e]({},e,msg,player or 'Other','Common','', '', '',0,0,'',0,id,guid or 'Player-other',0)
 end
 return ns[3],chat,env,timers,output,fire,ns[1]
end

-- Core filter & persistence tests
test('namespaced item API',function() local c=setup(true,{lootItemFilterList={[71096]=true,[49655]=true}}); local list=c:GetLootEntries('ITEMS'); assert(#list==2) end)
test('uncached loot passes',function() local _,chat=setup(); assert(not chat('CHAT_MSG_LOOT','|Hitem:123|h[item]|h',1)) end)
test('achievement GUID and merge',function() local _,chat,_,timers,out=setup(); assert(chat('CHAT_MSG_ACHIEVEMENT','|Hachievement:123|h[ach]|h',1)); assert(#timers==1); timers[1](); assert(#out==1) end)
test('first line zero filters and counts once',function() local c,chat=setup(); c.db.blackWordList.SPAM={}; assert(chat('CHAT_MSG_CHANNEL','spam',0)); assert(chat('CHAT_MSG_CHANNEL','spam',0)); assert(#c.blockedHistory==1) end)
test('friend keyword exemption',function() local c,chat=setup(); c.db.blackWordList.SPAM={}; assert(not chat('CHAT_MSG_CHANNEL','spam',1,'Player-friend')) end)
test('secret chat passes without processing',function() local c,chat=setup(); assert(not chat('CHAT_MSG_CHANNEL',{secret=true},1)); assert(#c.blockedHistory==0) end)
test('invalid import does not throw',function() local c=setup(); local ok=c:ImportBlackWords('broken'); assert(not ok) end)
test('export import roundtrip',function() local c=setup(); c:BatchAddBlackWords('alpha, beta',false,false); local s=c:ExportBlackWords(); c:ClearBlackWords(); local ok,added=c:ImportBlackWords(s); assert(ok and added==2 and c.db.blackWordList.ALPHA and c.db.blackWordList.BETA) end)
test('history UTF8 boundary',function() local c=setup(); local s=c:FormatBlockedEntry({msg=string.rep('中',101),player='Other',time=99},100); assert(s:sub(-303)==string.rep('中',100)..'...') end)
test('short Chinese history stays whole',function() local c=setup(); local s=c:FormatBlockedEntry({msg=string.rep('中',40),player='Other',time=99},100); assert(s:sub(-120)==string.rep('中',40)) end)
test('community toggle applies immediately',function() local c,_,env=setup(); c:SetSetting('enableCommunity',true); assert(env.toast==0) end)
test('stranger invite and friend exemption',function() local c,_,env,_,_,fire=setup(); c.db.enableInvite=true; fire('PARTY_INVITE_REQUEST','Friend',false,false,false,true,false,'Player-friend'); assert(not env.declined); fire('PARTY_INVITE_REQUEST','Other',false,false,false,true,false,'Player-other'); assert(env.declined) end)
test('invalid saved Lua pattern cannot break chat',function() local c,chat=setup(); c.db.blackWordList['[']={regex=true}; assert(not chat('CHAT_MSG_CHANNEL','hello',1)) end)
test('invalid new Lua pattern rejected',function() local c=setup(); local ok=c:AddBlackWord('[',true,false); assert(not ok and not c.db.blackWordList['[']) end)
test('achievement missing player data keeps original',function() local _,chat,env,timers,out=setup()
 env.missingPlayer=true
 local msg='|Hachievement:123|h[ach]|h'; assert(chat('CHAT_MSG_ACHIEVEMENT',msg,1)); timers[1](); assert(out[1]==msg)
end)
test('different events do not reuse filter result',function() local c,chat=setup(); c.db.blackWordList.SPAM={}; assert(chat('CHAT_MSG_CHANNEL','spam',1)); assert(not chat('CHAT_MSG_SAY','hello',1)) end)
test('self messages exempt',function() local c,chat=setup(); c.db.blackWordList.SPAM={}; assert(not chat('CHAT_MSG_CHANNEL','spam',1,nil,'Self')) end)
test('guild aggressive exemption',function() local c,chat=setup(); c.db.enableAggressive=true; assert(not chat('CHAT_MSG_CHANNEL','|Hjournal:1|h[Test]|h',1,'Player-guild')) end)
test('group aggressive exemption',function() local c,chat=setup(); c.db.enableAggressive=true; assert(not chat('CHAT_MSG_CHANNEL','|Hjournal:1|h[Test]|h',1,'Player-group')) end)
test('repeat filter',function() local _,chat=setup(); assert(not chat('CHAT_MSG_SAY','hello',1)); assert(chat('CHAT_MSG_SAY','hello',2)) end)
test('lesser keyword threshold',function() local c,chat=setup(); c.db.blackWordList={ONE={lesser=true},TWO={lesser=true}}; c.db.lesserBlackWordThreshold=2; assert(chat('CHAT_MSG_SAY','one two',1)) end)
test('DND message filter',function() local _,chat=setup(); assert(chat('CHAT_MSG_DND','busy',1)) end)
test('language toggle',function() local c,chat=setup(); c.db.enableLanguage=true; assert(not chat('CHAT_MSG_SAY','hello',1)); c.db.enableLanguage=false; assert(not chat('CHAT_MSG_SAY','different',2)) end)
test('raid alert filter',function() local c,chat=setup(); c.db.addonRAF=true; assert(chat('CHAT_MSG_PARTY','**warning**',1)) end)
test('quest report filter',function() local c,chat=setup(); c.db.addonQRF=true; assert(chat('CHAT_MSG_PARTY','任务进度: 1/3',1)) end)
test('monster repeat and multiple windows',function() local c,chat=setup(); c.db.enableMSF=true; assert(not chat('CHAT_MSG_MONSTER_SAY','roar',1)); assert(not chat('CHAT_MSG_MONSTER_SAY','roar',1)); assert(chat('CHAT_MSG_MONSTER_SAY','roar',2)) end)
test('system spell filter',function() local _,chat=setup(); assert(chat('CHAT_MSG_SYSTEM','ERR_LEARN_SPELL_STest',1)) end)
test('explicit loot and currency filters',function() local c,chat=setup(); c.db.lootItemFilterList[123]=true; c.db.lootCurrencyFilterList[7]=true; assert(chat('CHAT_MSG_LOOT','|Hitem:123|h[item]|h',1)); assert(chat('CHAT_MSG_CURRENCY','|Hcurrency:7|h[cur]|h',2)) end)
test('missing item info retains saved filter',function() local c,_,_,_,_,fire=setup(false,{lootItemFilterList={[71096]=true}}); fire('GET_ITEM_INFO_RECEIVED',71096,false); assert(c.db.lootItemFilterList[71096]) end)
test('session total is independent of retained history and resets on reload',function()
 local c,chat=setup()
 c.db.blackWordList.SPAM={}
 for i=1,501 do
  assert(chat('CHAT_MSG_CHANNEL','spam',i))
  assert(chat('CHAT_MSG_CHANNEL','spam',i))
 end
 local stats=c:GetGeneralStats()
 assert(stats.blockedCount==501 and stats.historyCount==500)
 c:ClearBlockedHistory()
 stats=c:GetGeneralStats()
 assert(stats.blockedCount==501 and stats.historyCount==0)
 assert(chat('CHAT_MSG_CHANNEL','spam',502))
 assert(c:GetGeneralStats().blockedCount==502 and c:GetGeneralStats().historyCount==1)
 local fresh=setup(false,c.db)
 assert(fresh:GetGeneralStats().blockedCount==0)
end)

test('header groups thousands while log badge uses retained size',function()
 local c,chat,env,timers=setup()
 c.db.blackWordList.SPAM={}
 for i=1,1000 do chat('CHAT_MSG_CHANNEL','spam',i) end
 assert(c:ShowUI('general'))
 local function findLabel(text)
  for _,label in ipairs(env.labels) do if label:GetText()==text then return label end end
  error('missing label '..text)
 end
 local header=findLabel('本次已拦截：1,000 条')
 local totals=0
 for _,label in ipairs(env.labels) do
  if tostring(label:GetText()):find('1,000',1,true) then totals=totals+1 end
 end
 assert(totals==1)
 local badge=findLabel('500')
 c:ClearBlockedHistory()
 timers[#timers]()
 assert(badge:GetText()=='0' and header:GetText()=='本次已拦截：1,000 条')
 chat('CHAT_MSG_CHANNEL','spam',1001)
 timers[#timers]()
 assert(header:GetText()=='本次已拦截：1,001 条' and badge:GetText()=='1')
end)

test('history capped at 500 and clear works',function() local c,chat=setup(); c.db.blackWordList.SPAM={}; for i=1,501 do chat('CHAT_MSG_CHANNEL','spam',i) end; assert(#c.blockedHistory==500); local all=c:GetFilteredHistory('all',''); assert(#all==500); c:ClearBlockedHistory(); assert(#c.blockedHistory==0) end)
test('logout retains filter history',function() local c,chat,env,_,_,fire=setup(); c.db.blackWordList.SPAM={}; chat('CHAT_MSG_CHANNEL','spam',1); fire('PLAYER_LOGOUT'); assert(env.ecfDB==c.db); assert(c.db.blockedPlayers.Realm.Other==1) end)
test('all chat paths pass secret text',function() local _,chat=setup(); for _,e in ipairs({'CHAT_MSG_MONSTER_SAY','CHAT_MSG_SYSTEM','CHAT_MSG_ACHIEVEMENT','CHAT_MSG_LOOT','CHAT_MSG_CURRENCY'}) do assert(not chat(e,{secret=true},1)) end end)
test('restricted sender and GUID still allow content filtering',function()
 local c,chat,env=setup()
 local secret={secret=true}
 c.db.blackWordList.SPAM={}
 assert(chat('CHAT_MSG_CHANNEL','spam',1,nil,secret))
 assert(c.blockedHistory[1].player=='[受限玩家]')
 assert(chat('CHAT_MSG_CHANNEL','spam',2,secret))
 env.UnitGUID=function() return 'self' end
 assert(not chat('CHAT_MSG_CHANNEL','spam',3,'self',secret))
 assert(#c.blockedHistory==2 and c.sessionSecretSkipped==0)
end)
test('guild achievement takes priority and duplicates merge',function() local _,chat,_,timers,out=setup(); local msg='|Hachievement:123|h[ach]|h'; chat('CHAT_MSG_ACHIEVEMENT',msg,1); chat('CHAT_MSG_GUILD_ACHIEVEMENT',msg,2); chat('CHAT_MSG_GUILD_ACHIEVEMENT',msg,2); assert(#timers==1); timers[1](); assert(#out==1) end)
test('history strips named epic color',function()
 local c=setup()
 local text=c:FormatBlockedEntry({msg='before |cnIQ4:|Hitem:123|h[Weapon]|h|r after',player='Other',time=99},100)
 assert(text:match(': (.*)$')=='before [Weapon] after')
end)
test('history strips mixed nested colors',function()
 local c=setup()
 local text=c:FormatBlockedEntry({msg='|cffa335ee紫色|r |cnWHITE_FONT_COLOR:外层|cnIQ4:武器|r正文|r',player='Other',time=99},100)
 assert(text:match(': (.*)$')=='紫色 外层武器正文')
end)
test('history truncates visible Chinese after color cleanup',function()
 local c=setup()
 local text=c:FormatBlockedEntry({msg=string.rep('中',98)..'|cnIQ4:|Hitem:123|h紫剑|h|r后续',player='Other',time=99},100)
 assert(text:match(': (.*)$')==string.rep('中',98)..'紫剑...')
end)
test('blocked player uses class color and resets before text',function()
 local c,chat,env=setup(); env.RAID_CLASS_COLORS.WARRIOR.colorStr='ffc79c6e'
 c.db.blackWordList.SPAM={}; chat('CHAT_MSG_CHANNEL','spam',1)
 assert(c:FormatBlockedEntry(c.blockedHistory[1],100):find('|cffc79c6eOther|r: spam',1,true))
end)
test('unknown class and older history use white',function()
 local c,chat,env=setup(); env.missingPlayer=true
 c.db.blackWordList.SPAM={}; chat('CHAT_MSG_CHANNEL','spam',1)
 assert(c:FormatBlockedEntry(c.blockedHistory[1],100):find('|cffffffffOther|r: spam',1,true))
 assert(c:FormatBlockedEntry({msg='old',player='Other',time=99},100):find('|cffffffffOther|r: old',1,true))
end)
test('legacy config gains minimap defaults', function()
 local c = setup(false, {enableDND = false, blackWordList = {SPAM = {}}})
 assert(type(c.db.minimap) == 'table')
 assert(c.db.minimap.hide == false)
 assert(c.db.minimap.minimapPos == 225)
 assert(c.db.enableDND == false)
 assert(c.db.blackWordList.SPAM)
end)
test('non-table minimap field is repaired alone', function()
 local c = setup(false, {minimap = 'broken', enableAggressive = true, blackWordList = {ONE = {lesser = true}}})
 assert(type(c.db.minimap) == 'table' and c.db.minimap.hide == false)
 assert(c.db.enableAggressive == true)
 assert(c.db.blackWordList.ONE.lesser)
end)
test('unknown saved fields dropped without touching filters', function()
 local c = setup(false, {ghostField = 1, blackWordList = {SPAM = {}}, blockedPlayers = {}})
 assert(c.db.ghostField == nil)
 assert(c.db.blackWordList.SPAM)
end)
test('minimap button registers once', function()
 local c, _, env = setup()
 assert(env.dbicon.registerCount == 1)
 assert(env.dbicon.registered.EnhancedChatFilterForever.db == c.db.minimap)
 c:SetupMinimapButton()
 c:SetupMinimapButton()
 assert(env.dbicon.registerCount == 1)
end)
test('left click toggles standalone UI', function()
 local _, _, env = setup()
 env.broker.OnClick(env.broker, 'LeftButton')
 assert(env.UISpecialFrames[1] == 'EnhancedChatFilterForeverFrame')
end)
test('non-left click does not open settings', function()
 local _, _, env = setup()
 env.broker.OnClick(env.broker, 'RightButton')
 assert(#env.UISpecialFrames == 0)
end)
test('settings fallback uses blizzard options when UI unavailable', function()
 local c, _, env = setup(false, nil, false, false, false)
 c:OpenSettings()
 assert(env.openedCategory == '拯救世界频道 (ECF)')
end)
test('minimap toggle hides and shows button', function()
 local c, _, env = setup()
 assert(c:GetSetting('minimapButton') == true)
 c:SetSetting('minimapButton', false)
 assert(c.db.minimap.hide == true and env.dbicon.shown.EnhancedChatFilterForever == false)
 c:SetSetting('minimapButton', true)
 assert(c.db.minimap.hide == false and env.dbicon.shown.EnhancedChatFilterForever == true)
end)
test('hidden state is honoured on login', function()
 local c, _, env = setup(false, {minimap = {hide = true, minimapPos = 90}})
 assert(c.db.minimap.hide == true)
 assert(env.dbicon.registered.EnhancedChatFilterForever.db.hide == true)
 assert(c:GetSetting('minimapButton') == false)
end)
test('missing libraries skip button but keep filtering', function()
 local c, chat, env = setup(false, nil, true)
 assert(env.broker == nil)
 c.db.blackWordList.SPAM = {}
 assert(chat('CHAT_MSG_CHANNEL', 'spam', 1))
end)
test('minimap registration failure does not stop chat filtering', function()
 local c, chat = setup(false, nil, false, true)
 assert(c.minimapIcon == nil)
 c.db.blackWordList.SPAM = {}
 assert(chat('CHAT_MSG_CHANNEL', 'spam', 1))
end)

-- New UI & config feature tests
test('slash command /ecf registered and routes tabs', function()
 local _, _, env = setup()
 assert(env.SLASH_ENHANCEDCHATFILTER1 == '/ecf')
 assert(type(env.SlashCmdList.ENHANCEDCHATFILTER) == 'function')
 env.SlashCmdList.ENHANCEDCHATFILTER('log')
 assert(env.UISpecialFrames[1] == 'EnhancedChatFilterForeverFrame')
 env.SlashCmdList.ENHANCEDCHATFILTER('kw')
 env.SlashCmdList.ENHANCEDCHATFILTER('loot')
 env.SlashCmdList.ENHANCEDCHATFILTER('hide')
end)
test('batch add supports Chinese comma, semicolon, newline and preserves comma in regex', function()
 local c = setup()
 local added, failed = c:BatchAddBlackWords('代练，金币; WTS\n带本；团本', false, false)
 assert(added == 5 and #failed == 0)
 assert(c.db.blackWordList['代练'] and c.db.blackWordList['金币'] and c.db.blackWordList['WTS'] and c.db.blackWordList['带本'] and c.db.blackWordList['团本'])
 local rAdded = c:BatchAddBlackWords('%d+,%d+\nfoo%d+', true, false)
 assert(rAdded == 2 and c.db.blackWordList['%d+,%d+'] and c.db.blackWordList['foo%d+'])
end)
test('keyword filter and search counts', function()
 local c = setup()
 c:AddBlackWord('alpha', false, false)
 c:AddBlackWord('beta', false, true)
 c:AddBlackWord('gamma%d+', true, false)
 local all, counts = c:GetBlackWordEntries('all', '')
 assert(#all == 3 and counts.normal == 1 and counts.lesser == 1 and counts.regex == 1)
 local lesser = c:GetBlackWordEntries('lesser', '')
 assert(#lesser == 1 and lesser[1].key == 'BETA')
 local searched = c:GetBlackWordEntries('all', 'alp')
 assert(#searched == 1 and searched[1].key == 'ALPHA')
end)
test('rule tester previews accurately without side effects', function()
 local c = setup()
 c:AddBlackWord('代练', false, false)
 c:AddBlackWord('包团', false, true)
 c:AddBlackWord('躺尸', false, true)
 c:SetSetting('lesserBlackWordThreshold', 2)
 local r1 = c:TestMessage('纯手工代练速刷')
 assert(r1.blocked and r1.reasonType == 'keyword' and r1.matchedKeywords[1] == '代练')
 local r2 = c:TestMessage('今天包团吗')
 assert(not r2.blocked and r2.matchedKeywords and #r2.matchedKeywords == 1)
 local r3 = c:TestMessage('包团躺尸一条龙')
 assert(r3.blocked and r3.reasonType == 'lesser')
 local r4 = c:TestMessage('正常组队打本')
 assert(not r4.blocked)
 assert(#c.blockedHistory == 0)
end)
test('loot input parses IDs and hyperlinks across types', function()
 local c = setup()
 local t1, id1 = c:ParseLootInput('|cff0070dd|Hitem:12345|h[Sword]|h|r', 'CURRENCY')
 assert(t1 == 'ITEMS' and id1 == 12345)
 local t2, id2 = c:ParseLootInput('|cffffffff|Hcurrency:999|h[Currency]|h|r', 'ITEMS')
 assert(t2 == 'CURRENCY' and id2 == 999)
 local t3, id3 = c:ParseLootInput(' 71096 ', 'ITEMS')
 assert(t3 == 'ITEMS' and id3 == 71096)
 local badT = c:ParseLootInput('not-an-id', 'ITEMS')
 assert(badT == nil)
 local ok, status = c:AddLootFilter('|cff0070dd|Hitem:12345|h[Sword]|h|r', 'CURRENCY')
 assert(ok and status == 'added' and c.db.lootItemFilterList[12345] == '|cff0070dd|Hitem:12345|h[Sword]|h|r')
end)
test('loot item add handles immediate cached and async received paths', function()
 local c, _, env, _, _, fire = setup()
 local ok1, st1, info1 = c:AddLootFilter('12345', 'ITEMS')
 assert(ok1 and st1 == 'added' and info1 == env.itemCache[12345] and c.db.lootItemFilterList[12345] == env.itemCache[12345])

 local ok2, st2 = c:AddLootFilter('54321', 'ITEMS')
 assert(ok2 and st2 == 'pending' and c.db.lootItemFilterList[54321] == nil)
 env.itemCache[54321] = '|cffa335ee|Hitem:54321|h[AsyncBlade]|h|r'
 fire('GET_ITEM_INFO_RECEIVED', 54321, true)
 assert(c.db.lootItemFilterList[54321] == env.itemCache[54321])

 local ok3, st3 = c:AddLootFilter('99999', 'ITEMS')
 assert(ok3 and st3 == 'pending')
 fire('GET_ITEM_INFO_RECEIVED', 99999, false)
 assert(c.db.lootItemFilterList[99999] == nil)
end)
test('blocked history metadata, category filtering, and false-positive keyword removal', function()
 local c, chat = setup()
 c:AddBlackWord('代练', false, false)
 chat('CHAT_MSG_CHANNEL', '专业代练', 1)
 chat('CHAT_MSG_SAY', 'hello world', 2)
 chat('CHAT_MSG_SAY', 'hello world', 3)
 local kwEntries, counts = c:GetFilteredHistory('keyword', '')
 assert(counts.all == 2 and counts.keyword == 1 and counts['repeat'] == 1)
 assert(#kwEntries == 1 and kwEntries[1].reasonType == 'keyword')
 local removable = c:GetEntryRemovableKeyword(kwEntries[1])
 assert(removable == '代练')
 assert(c:RemoveBlackWord(removable))
 assert(c:GetEntryRemovableKeyword(kwEntries[1]) == nil)
end)
test('UI live refresh hook throttles cleanly when open', function()
 local c, chat, _, timers = setup()
 assert(c:ShowUI('log'))
 c:AddBlackWord('SPAM', false, false)
 chat('CHAT_MSG_CHANNEL', 'spam 1', 1)
 chat('CHAT_MSG_CHANNEL', 'spam 2', 2)
 assert(#timers == 1)
 timers[1]()
 c:HideUI()
end)
test('display name and SemVer version formatting', function()
 local c = setup()
 assert(c:GetDisplayName() == '拯救世界频道 (ECF)')
 assert(c:GetVersion() == '1.7.2')
 assert(c:FormatVersion() == 'v1.7.2')
end)
test('enUS acts as default fallback locale on English clients', function()
 local _,_,_,_,_,_,b=setup(false,nil,false,false,true,'enUS')
 assert(b.locale=='enUS' and b.locales.enUS.TabGeneral=='General' and b.locales.enUS.TabKeywords=='Keywords')
end)
test('all locale keys exist in enUS, zhCN, and zhTW', function()
 local _,_,_,_,_,_,b=setup()
 local enUS,zhCN,zhTW=b.locales.enUS,b.locales.zhCN,b.locales.zhTW
 local missing = {}
 for _, file in ipairs({'config.lua', 'ui.lua', 'minimap.lua', 'smart.lua', 'filters.lua'}) do
  local f = assert(io.open(file, 'rb')); local src = f:read('*a'); f:close()
  for key in src:gmatch('L%["([^"]+)"%]') do
   if not enUS[key] then missing[#missing+1] = 'enUS:' .. key end
   if not zhCN[key] then missing[#missing+1] = 'zhCN:' .. key end
   if not zhTW[key] then missing[#missing+1] = 'zhTW:' .. key end
  end
 end
 assert(#missing == 0, 'Missing locale keys: ' .. table.concat(missing, ', '))
end)

for _, keyword in ipairs({false,true}) do
 for _, repeatRule in ipairs({false,true}) do
  test('legacy migration '..tostring(keyword)..' '..tostring(repeatRule), function()
   local c,chat = setup(false,{blackWordFilterGroup=keyword,repeatFilterGroup=repeatRule})
   c:AddBlackWord('spam')
   for i,event in ipairs({'PARTY_LEADER','RAID_WARNING','INSTANCE_CHAT_LEADER'}) do
    local e = 'CHAT_MSG_'..event
    assert((not not chat(e,'spam',i,nil,event)) == keyword)
    assert(not chat(e,'hello',i+10,nil,event))
    assert((not not chat(e,'hello',i+20,nil,event)) == repeatRule)
   end
   assert(c.db.channelMatrix.channel.keyword and c.db.channelMatrix.say['repeat'])
  end)
 end
end

test('repair invalid fields without losing custom choices',function()
 local c = setup(false,{channelMatrix={say={keyword=false},party=3},exemptions={guild=true,friends=8},
  systemWordList={['']=true,[3]=true},crossRepeatWindow=900,bubbleMode=2})
 assert(not c.db.channelMatrix.say.keyword and c.db.channelMatrix.party['repeat'])
 assert(c.db.exemptions.friends and c.db.exemptions.guild and not next(c.db.systemWordList))
 assert(c.db.crossRepeatWindow==60 and c.db.bubbleMode=='city')
 c:SetSetting('crossRepeatWindow',1)
 assert(c.db.crossRepeatWindow==5)
end)

test('trusted players and unknown language log once without scoring',function()
 local c,chat,env,_,_,fire=setup()
 c:AddBlackWord('spam')
 for i,g in ipairs({'guild','group','friend'}) do
  c.db.exemptions.friends=false
  assert(chat('CHAT_MSG_CHANNEL','spam',i,'Player-'..g))
  assert(chat('CHAT_MSG_CHANNEL','spam',i,'Player-'..g))
  assert(#c.blockedHistory==i)
 end
 c.db.enableLanguage=true
 for i=1,2 do
  assert(env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY','abc','Other-Realm','Other','','','',0,0,'',0,12,'Player-other'))
 end
 assert(#c.blockedHistory==4 and c.blockedHistory[1].player=='Other' and c.blockedHistory[1].reasonType=='language')
 fire('PLAYER_LOGOUT')
 assert(not next(c.db.blockedPlayers.Realm) and not next(c.db.blockedMsgs.Realm))
end)

test('exemptions preserve addon reports and language rules',function()
 local c,chat=setup()
 c.db.exemptions.guild=true
 c.db.addonRAF=true
 c:AddBlackWord('spam')
 assert(not chat('CHAT_MSG_SAY','spam',1,'Player-guild'))
 assert(not chat('CHAT_MSG_DND','busy',2,'Player-guild'))
 assert(chat('CHAT_MSG_SAY','**alert**',3,'Player-guild'))
 assert(c.blockedHistory[1].reasonType=='raidAlert')
end)

test('named colors, invisible characters and English reasons',function()
 local c,chat=setup(false,nil,false,false,true,'enUS')
 c:AddBlackWord('spam')
 for i,char in ipairs({'\226\128\139','\226\128\140','\226\128\141','\226\128\142','\226\128\143','\239\187\191','\226\129\160','\226\128\168','\226\128\169'}) do
  local s='s|cnITEM_EPIC_COLOR:p'..char..'am|r'
  assert(chat('CHAT_MSG_SAY',s,i) and c:TestMessage(s).blocked)
  assert(c.blockedHistory[1].reason=='[Keyword: SPAM]')
 end
end)

test('punctuation and invalid tags pass the marker filter',function()
 local c,chat=setup()
 c.db.enableBurstFilter=false -- isolate this rule from rapid submissions
 c.db.enableRepeat=false
 for i,s in ipairs({'+++++','!!!!!!!','~~~~~~~','=1','⭐⭐⭐⭐','{rt0}{rt9}{rt10}','{r t1}{rt1}','{rt1}!!!!!'}) do
  local msg=string.rep('!',40)..s
  assert(not c:TestMessage(msg).blocked and not chat('CHAT_MSG_SAY',msg,i))
 end
end)

test('all eight raid markers share the two-marker threshold',function()
 local c,chat,env=setup()
 c.db.enableBurstFilter=false -- isolate this rule from rapid submissions
 c.db.enableRepeat=false
 for i=1,8 do
  local tag='{rt'..i..'}'
  assert(not c:TestMessage(tag).blocked and not chat('CHAT_MSG_CHANNEL',tag,i))
  assert(c:TestMessage(tag..tag).blocked and chat('CHAT_MSG_CHANNEL',tag..tag,i+10))
 end
 env.ICON_TAG_LIST={star=1}
 for i,s in ipairs({'{rt2}来人{rt6}','{RT8}{rt1}{rt2}','{star}{rt3}',[=[|TInterface\TargetingFrame\UI-RaidTargetingIcon_1:0|t{rt2}]=]}) do
  assert(c:TestMessage(s).reasonType=='symbol' and chat('CHAT_MSG_WHISPER',s,30+i))
 end
end)

test('raid marker exemptions and independent toggle',function()
 local c,chat=setup()
 c.db.enableRepeat=false -- isolate the marker rule from same-sender repeats
 local s='{rt1}{rt8}'
 assert(not chat('CHAT_MSG_SAY',s,10,'Player-guild'))
 assert(not chat('CHAT_MSG_SAY',s,11,'Player-friend'))
 assert(not chat('CHAT_MSG_PARTY',s,12))
 assert(c:TestMessage(s).blocked and chat('CHAT_MSG_SAY',s,1))
 assert(c.blockedHistory[1].reasonType=='symbol')
 assert(not chat('CHAT_MSG_SAY',s,2,'Player-group'))
 c.db.enableSymbolFilter=false
 c.db.enableAggressive=true
 assert(not c:TestMessage(s).blocked and not chat('CHAT_MSG_SAY',s,3,nil,'Different'))
end)

test('keyword states, three and four columns, log actions and reactivation',function()
 local c,chat=setup()
 c:AddBlackWord('a',false,true)
 c:AddBlackWord('b',false,true)
 c.db.lesserBlackWordThreshold=2
 assert(chat('CHAT_MSG_SAY','a b',1))
 local entry=c.blockedHistory[1]
 assert(#c:GetEntryActionableKeywords(entry)==2)
 c:ToggleBlackWord('A')
 assert(not chat('CHAT_MSG_SAY','a b',2) and not c:TestMessage('a b').blocked)
 assert(#c:GetEntryActionableKeywords(entry)==1)
 local data=c:ExportBlackWords()
 assert(data:find('A,,l,d;B,,l@',1,true))
 c:ClearBlackWords()
 assert(c:ImportBlackWords(data))
 local words,counts=c:GetBlackWordEntries('disabled')
 assert(counts.disabled==1 and words[1].key=='A' and c:GetGeneralStats().enabledKeywordCount==1)
 local ok,key,restored=c:AddBlackWord('a')
 assert(ok and restored and not c.db.blackWordList[key].lesser and c:TestMessage('a').blocked)
end)

test('cleanup protects disabled words and excludes them from threshold',function()
 local words={OFF={disabled=true}}
 for i=1,50 do words['W'..i]={} end
 local c=setup(false,{blackWordList=words,totalBlackWordsFiltered=1001})
 assert(not c.shouldEnableKeywordCleanup and words.W1)
 words.W51={}
 setup(false,c.db)
 assert(words.OFF.disabled and not words.W1)
end)

test('system chat, red text, fallback and pause',function()
 local c,chat,env=setup()
 local frame=env.UIErrorsFrame
 assert(c:AddSystemWords('a.b，a.b;test\nxyz')==3)
 assert(chat('CHAT_MSG_SYSTEM','A.B',1) and not chat('CHAT_MSG_SYSTEM','axb',2))
 assert(frame:AddMessage('TEST')==nil)
 assert(frame:AddMessage({secret=true}).secret)
 c.db.enableUIErrorsFilter=false
 assert(frame:AddMessage('test')=='test')
 c.db.enableUIErrorsFilter=true
 c:HandleSlashCommand('pause')
 assert(not chat('CHAT_MSG_SYSTEM','test',3) and frame:AddMessage('test')=='test')
 c:SetPaused(false)
 c.MatchSystemWord=function() error('mock failure') end
 local text,color=frame:AddMessage('test',42)
 assert(text=='test' and color==42)
end)

test('bubble cities, zone transitions and original value',function()
 local c,_,env,_,_,fire=setup()
 local writes={}
 env.C_CVar.SetCVar=function(k,v) assert(k=='chatBubbles'); writes[#writes+1]=v end
 fire('ZONE_CHANGED')
 assert(#writes==0)
 assert(c.db.bubbleMode=='city')
 for _,zone in ipairs({'暴风城','奧格瑪','STORMWIND City'}) do
  env.zone=zone
  fire('ZONE_CHANGED_NEW_AREA')
  assert(writes[#writes]=='0')
 end
 env.zone='Elsewhere'
 fire('PLAYER_ENTERING_WORLD')
 assert(writes[#writes]=='1')
 c:HandleSlashCommand('bubble')
 assert(writes[#writes]=='0')
 fire('PLAYER_LOGOUT')
 assert(writes[#writes]=='1')
 c:HandleSlashCommand('bubble')
 assert(writes[#writes]=='1')
end)

test('pause all message routes and modern invitation API',function()
 local c,chat,env,timers,_,fire=setup()
 c.db.enableInvite=true
 c.db.enableMSF=true
 c:AddBlackWord('spam')
 env.C_PartyInfo={DeclineInvite=function() env.modernDecline=true end}
 c:SetPaused(true)
 for event in pairs(env.filters) do
  for id=1,2 do assert(not chat(event,'spam |Hitem:71096|h |Hachievement:123|h',id)) end
 end
 local function invite() fire('PARTY_INVITE_REQUEST','Other',false,false,false,true,false,'Player-other') end
 invite()
 assert(not env.modernDecline and not env.declined and #timers==0 and not c.db.paused)
 c:TogglePaused()
 invite()
 assert(env.modernDecline and not env.declined and chat('CHAT_MSG_SAY','spam',3))
end)

test('public sticky dedup, short exemptions, normalization and expiry',function()
 local c,chat,env=setup()
 c.db.enableBurstFilter=false -- isolate this rule from rapid submissions
 c.db.enableRepeat=false
 c.db.enableCrossRepeat=true
 for _,s in ipairs({'1','++','进组','abcde'}) do
  assert(not chat('CHAT_MSG_SAY',s,1))
  assert(not chat('CHAT_MSG_YELL',s,2))
 end
 assert(not chat('CHAT_MSG_CHANNEL','ABCDEF',3))
 env.now=114
 assert(chat('CHAT_MSG_SAY','a bcdef',4,nil,'Two'))
 env.now=128
 assert(chat('CHAT_MSG_YELL','ABCDEF',5,nil,'Three'))
 assert(c.blockedHistory[1].reasonType=='crossRepeat' and c:InferReasonCategory(c.blockedHistory[1])=='repeat')
 assert(not chat('CHAT_MSG_EMOTE','abcdef',6))
 assert(not chat('CHAT_MSG_SAY','abcdef',7,'Player-friend'))
 env.now=143
 assert(not chat('CHAT_MSG_CHANNEL','abcdef',8))
end)

local function repeatSetup()
 local c,chat,env,_,_,_,base=setup()
 c.db.enableRepeat,c.db.enableBurstFilter,c.db.enableCrossRepeat=true,false,false
 c.db.enableAutoLearn=false
 return c,chat,env,base
end

test('personal repeats use a fixed 30 second cooldown in busy channels',function()
 local _,chat,env=repeatSetup()
 local function post(t,msg)
  env.now=t
  return chat('CHAT_MSG_SAY',msg or 'group wanted',t)
 end
 assert(not post(100))
 for i=1,60 do assert(not chat('CHAT_MSG_SAY','offer'..i,i,nil,'P'..i)) end
 assert(post(120))
 assert(post(130,'group wantedx'))
 assert(not post(131))
 assert(post(150))
 assert(not post(162))
end)

test('personal repeat retains five allowed messages with independent expiry',function()
 local _,chat,env=repeatSetup()
 for i=1,5 do
  env.now=99+i
  assert(not chat('CHAT_MSG_SAY','word'..i,i))
 end
 assert(chat('CHAT_MSG_SAY','word1',6))
 assert(not chat('CHAT_MSG_SAY','word6',7))
 assert(not chat('CHAT_MSG_SAY','word1',8))
 env.now=133
 assert(chat('CHAT_MSG_SAY','word4',9))
 assert(not chat('CHAT_MSG_SAY','word3',10))
 env.now=134
 assert(not chat('CHAT_MSG_SAY','word4',11))
 assert(chat('CHAT_MSG_SAY','word6',12))
end)

test('personal repeat evicts the oldest sender at capacity',function()
 local _,chat,env=repeatSetup()
 for i=1,301 do
  env.now=100+i/100
  if i==301 then assert(chat('CHAT_MSG_SAY','wanted',401,nil,'P1')) end
  assert(not chat('CHAT_MSG_SAY','wanted',i,nil,'P'..i))
 end
 assert(chat('CHAT_MSG_SAY','wanted',302,nil,'P2'))
 assert(not chat('CHAT_MSG_SAY','wanted',303,nil,'P1'))
end)

test('personal repeat compares Unicode characters and length bounds',function()
 local _,chat=repeatSetup()
 local function check(a,b,id,hit)
  assert(not chat('CHAT_MSG_SAY',a,id,nil,'P'..id))
  assert((not not chat('CHAT_MSG_SAY',b,id+1,nil,'P'..id))==hit,id)
 end
 check('甲乙丙丁戊己庚辛壬癸','甲乙丙丁戊己庚辛壬天',1,true)
 check('甲乙丙丁戊己庚辛壬癸','甲乙丙丁戊己庚辛天地',3,false)
 check('abcdefghi天','abcdefghi龙',5,true)
 check('甲乙丙丁戊己庚辛ab','甲乙丙丁戊己庚辛cd',7,false)
 check('abcdefghij','abcdefgh',9,false)
 check('abcdefghij','abcdefghi',11,false)
end)

test('personal public throttle still blocks distinct messages under 0.6 seconds',function()
 local _,chat,env=repeatSetup()
 assert(not chat('CHAT_MSG_CHANNEL','first',1))
 env.now=100.5
 assert(chat('CHAT_MSG_CHANNEL','second',2))
 env.now=101
 assert(chat('CHAT_MSG_CHANNEL','third',3))
 env.now=101.7
 assert(not chat('CHAT_MSG_CHANNEL','fourth',4))
 env.now=130.1
 assert(not chat('CHAT_MSG_CHANNEL','first',5))
end)

test('say does not start the public channel throttle',function()
 local _,chat,env=repeatSetup()
 assert(not chat('CHAT_MSG_SAY','first',1))
 env.now=100.2
 assert(not chat('CHAT_MSG_CHANNEL','second',2))
end)

test('collapsed content drives both repeat rules with one merge per message',function()
 for _,cross in ipairs({false,true}) do
  local c,chat,env,b=repeatSetup()
  c.db.enableRepeat,c.db.enableCrossRepeat=not cross,cross
  local calls,orig=0,b.CollapseRepeatedSegments
  function b:CollapseRepeatedSegments(msg)
   calls=calls+1
   return orig(self,msg)
  end
  local s='来奶萨'
  local blocked,text=chat('CHAT_MSG_SAY',s:rep(3),1,nil,'Alpha')
  assert(not blocked and text=='[|cff55ccf0简|r] '..s and calls==1)
  for i=2,3 do
   env.now=100+i
   assert(chat('CHAT_MSG_SAY',s:rep(4-i),i,nil,cross and 'Beta' or 'Alpha'))
   assert(c.blockedHistory[1].reasonType==(cross and 'crossRepeat' or 'repeat') and calls==i)
  end
 end
end)

test('same sender repeats use the personal repeat rule',function()
 local c,chat=setup()
 c.db.enableRepeat,c.db.enableCrossRepeat=true,true
 assert(not chat('CHAT_MSG_SAY','abcdef',1))
 assert(chat('CHAT_MSG_SAY','abcdef',2))
 assert(c.blockedHistory[1].reasonType=='repeat')
end)

test('cross repeat keeps first sender until sliding window expires',function()
 local c,chat,env=setup()
 c.db.enableRepeat,c.db.enableBurstFilter,c.db.enableCrossRepeat=false,false,true
 local function send(name,id)
  return chat('CHAT_MSG_SAY',id==3 and 'a bcdef' or 'ABCDEF',id,'Player-'..name,name)
 end
 assert(not send('Alice',1))
 env.now=114
 assert(not send('Alice',2))
 env.now=121
 assert(send('Bob',3) and send('Chris',4))
 assert(c.blockedHistory[1].reasonType=='crossRepeat' and c.blockedHistory[2].reasonType=='crossRepeat')
 assert(not send('Alice',5))
 env.now=136
 assert(not send('Bob',6) and not send('Bob',7))
 assert(send('Alice',8))
end)

test('cross repeat respects disabled channels for reads and writes',function()
 local c,chat=setup()
 c.db.enableRepeat,c.db.enableCrossRepeat=false,true
 c.db.channelMatrix.say['repeat']=false
 assert(not chat('CHAT_MSG_CHANNEL','abcdef',1,nil,'First'))
 assert(not chat('CHAT_MSG_YELL','abcdef',2,nil,'Second'))
 assert(not chat('CHAT_MSG_SAY','ghijkl',3,nil,'First'))
 assert(not chat('CHAT_MSG_CHANNEL','ghijkl',4,nil,'Second'))
 assert(chat('CHAT_MSG_CHANNEL','abcdef',5,nil,'Second'))
end)

test('cross repeat alone enables repeat matrix controls',function()
 local c,_,env=setup()
 c.db.enableRepeat,c.db.enableMergeRepeat,c.db.enableBurstFilter,c.db.enableCrossRepeat=false,false,false,true
 assert(c:ShowUI('general'))
 local boxes={}
 for _,w in ipairs(env.widgets) do
  if w._point and w._point[1]=='TOPLEFT' and w._point[2]==456 and w:GetWidth()==24 then
   assert(w.mouseEnabled)
   boxes[#boxes+1]=w
  end
 end
 assert(#boxes==6)
 c:SetSetting('enableCrossRepeat',false)
 for _,box in ipairs(boxes) do assert(not box.mouseEnabled) end
end)

test('active cross-player keys survive cache sweeps',function()
 local c,chat=setup()
 c.db.enableBurstFilter=false -- isolate this rule from rapid submissions
 c.db.enableRepeat=false
 c.db.enableCrossRepeat=true
 for i=1,410 do assert(not chat('CHAT_MSG_CHANNEL','message'..i,i)) end
 assert(chat('CHAT_MSG_CHANNEL','message1',411,nil,'Another'))
end)

test('system tab, log actions and keyword picker',function()
 local c,chat,env=setup()
 c:HandleSlashCommand('sys')
 local function click(label)
  for _,btn in ipairs(env.widgets) do
   if btn.label and btn.label:GetText()==label and btn:GetScript('OnClick') then
    btn:GetScript('OnClick')(btn)
    return
   end
  end
  error('button missing '..label)
 end
 click('添加常见预设')
 assert(next(c.db.systemWordList))
 c:AddBlackWord('spam')
 chat('CHAT_MSG_SAY','spam',1)
 assert(c:ShowUI('log'))
 click('停用词')
 assert(c.db.blackWordList.SPAM.disabled)
 c:BatchAddBlackWords('aa,bb,cc',false,true)
 chat('CHAT_MSG_SAY','aa bb cc',2)
 c:ShowUI('log')
 click('选择停用')
 click('AA')
 assert(c.db.blackWordList.AA.disabled)
 click('前往关键词页')
 click('频道设置 →')
 click('暂停过滤')
 assert(c.paused)
end)

test('bubble retry preserves an original zero and tolerates UI errors',function()
 local reads=0
 local c,_,env,_,_,fire=setup(false,nil,false,false,true,nil,function()
  reads=reads+1
  if reads>1 then return '0' end
 end)
 local writes={}
 env.C_CVar.SetCVar=function(k,v) assert(k=='chatBubbles'); writes[#writes+1]=v end
 c.OnBubbleChanged=function() error('mock failure') end
 c:SetSetting('bubbleMode','all')
 fire('ZONE_CHANGED')
 c:SetSetting('bubbleMode','off')
 assert(reads==2 and #writes==3 and writes[3]=='0')
end)

test('unknown bubble value restores only after a successful hide',function()
 local c,_,env,_,_,fire=setup(false,nil,false,false,true,nil,function() end)
 local writes={}
 env.C_CVar.SetCVar=function(k,v) writes[#writes+1]=v end
 c:SetSetting('bubbleMode','city')
 c:SetSetting('bubbleMode','off')
 assert(#writes==0)
 c:SetSetting('bubbleMode','city')
 env.zone='Stormwind'
 fire('ZONE_CHANGED')
 env.zone='Forest'
 fire('ZONE_CHANGED')
 assert(writes[1]=='0' and writes[2]=='1')
 c:SetSetting('bubbleMode','all')
 fire('PLAYER_LOGOUT')
 assert(writes[3]=='0' and writes[4]=='1')
end)

test('failed bubble write never forces bubbles on',function()
 local c,_,env=setup(false,nil,false,false,true,nil,function() error('unavailable') end)
 local writes=0
 env.C_CVar.SetCVar=function() writes=writes+1; return false end
 c:SetSetting('bubbleMode','all')
 c:SetSetting('bubbleMode','off')
 assert(writes==1 and not c.bubbleHidden)
end)

test('restored keyword counts and mixed batch feedback',function()
 local c=setup()
 c.db.blackWordList.A={count=8,disabled=true,lesser=false}
 local n,failed,keys,restored=c:BatchAddBlackWords('a,b,bad!')
 assert(n==2 and #failed==1 and #keys==2 and restored==1)
 assert(c.db.blackWordList.A.count==8 and not c.db.blackWordList.A.disabled)
 c:SetBlackWordEnabled('A',false)
 c:AddBlackWord('a',false,true)
 assert(not c.db.blackWordList.A.count)
 assert(select(4,c:BatchAddBlackWords(nil))==0)
end)

test('three legacy keyword log formats',function()
 local c=setup()
 c:AddBlackWord('abc')
 for _,reason in ipairs({'[关键字:ABC]','[關鍵字:ABC]','[Keyword: ABC]'}) do
  local entry={reason=reason}
  assert(c:InferReasonCategory(entry)=='keyword' and c:GetEntryActionableKeywords(entry)[1]=='ABC')
 end
 for _,reason in ipairs({'[次级:A,B]','[次級:A,B]','[Lesser: A,B]'}) do
  assert(c:InferReasonCategory({reason=reason})=='keyword')
 end
end)

test('paused state survives UI error and missing channel config',function()
 local c=setup()
 c.OnConfigChanged=function() error('mock failure') end
 c:SetPaused(true)
 assert(c:IsPaused())
 c.db.channelMatrix=nil
 assert(not c:IsChannelRuleEnabled('say','keyword'))
 c.db=nil
 assert(not c:IsChannelRuleEnabled('say','keyword'))
end)

test('system input has fixed border, blank area focus and scroll reset',function()
 local c,_,env=setup()
 assert(c:ShowUI('system'))
 local input
 for _,w in ipairs(env.widgets) do
  if w._kind=='EditBox' and w:GetScript('OnCursorChanged') and w:GetWidth()==318 then input=w end
 end
 local scroll=input.parent
 local holder=scroll.parent
 assert(holder._ecfBg and not input._ecfBg)
 for _,frame in ipairs({holder,scroll}) do
  input:ClearFocus()
  frame:GetScript('OnMouseDown')(frame)
  assert(input:HasFocus())
 end
 input:SetText('alpha\nbeta\ngamma')
 input:GetScript('OnCursorChanged')(input,0,-55,1,16)
 assert(scroll:GetVerticalScroll()>0)
 for _,w in ipairs(env.widgets) do
  if w.parent==holder.parent and w._kind=='Button' and w:GetWidth()==64 then w:GetScript('OnClick')(w) end
 end
 assert(c.db.systemWordList.gamma and input:GetText()=='' and scroll:GetVerticalScroll()==0)
end)

test('merge defaults, migration and independent switch',function()
 local c=setup(false,{enableRepeat=false})
 assert(c.db.enableMergeRepeat and not c.db.enableRepeat)
 assert(setup(false,{enableMergeRepeat='oops'}).db.enableMergeRepeat)
 local off,chat=setup(false,{enableMergeRepeat=false})
 assert(not off.db.enableMergeRepeat and not off:TestMessage('来奶萨来奶萨').rewritten)
 assert(select(2,chat('CHAT_MSG_CHANNEL','来奶萨来奶萨',1))==nil)
end)

test('collapse consecutive phrases with space variants and intact suffixes',function()
 local c=setup()
 for input,expected in pairs({
  ['25H奥杜尔来奶萨来奶萨来奶萨']='25H奥杜尔来奶萨',
  ['全通来T 全通来T 全通来T']='全通来T',
  ['来奶萨　来奶萨 来奶萨 速进']='来奶萨 速进',
  ['Need healer Need healer now']='Need healer now',
  ['找坦克找坦克，来奶萨来奶萨！']='找坦克，来奶萨！',
  ['😀組隊中組隊中🚀']='😀組隊中🚀',
  ['abcdefabcdefabcdefabcdef']='abcdef', ['++++++']='+', ['------++++++------++++++']='------+------+',
 }) do
  local result=c:TestMessage(input)
  assert(not result.blocked and result.rewritten==expected,input..' -> '..tostring(result.rewritten))
 end
 assert(c.sessionBlockedCount==0 and #c.blockedHistory==0)
end)

test('protect short messages, prices, punctuation, emoji and malformed bytes',function()
 local _,_,_,_,_,_,base=setup()
 for _,s in ipairs({'收购 1000000G','888888888888888','１２３１２３','！！！？？？！！！？？？',
  '哈哈','哈哈哈哈','abcabc','😊😊😊😊😊😊','Hello 👩‍🚀 今天好','\255abcdefabcdef','|Hitem:123|h[abcabcabcabc]','|Tmissingabcdefabcdef'}) do
  local changed,text=base:CollapseRepeatedSegments(s)
  assert(not changed and text==s,s)
 end
 local secret={secret=true}
 local changed,text=base:CollapseRepeatedSegments(secret)
 assert(not changed and text==secret)
end)

test('deduplicate only byte-identical adjacent whole links',function()
 local c=setup(false,{itemLinkThreshold=4})
 local link='|Hitem:12345:0:0:0:0|h[紫剑]|h'
 for _,s in ipairs({link,'|cffa335ee'..link..'|r','|cnITEM_EPIC_COLOR:'..link..'|r'}) do
  assert(c:TestMessage('出售 '..s..' '..s..'　'..s..' 100G').rewritten=='出售 '..s..' 100G')
  assert(not c:TestMessage(s..' 和 '..s).rewritten)
  assert(not c:TestMessage(s..s:gsub('12345','12346')).rewritten)
 end
end)

test('keep control sequences and link display names intact',function()
 local c=setup()
 local controls='|Tfoofoofoofoo:16|t|Abarbarbarbar|a|Kabcabcabcabc|k|n||'
 local link='|Hspell:123|h[来奶萨来奶萨]|h'
 local text=controls..link..'|cff00ff00来奶萨来奶萨|r'
 assert(c:TestMessage(text).rewritten==controls..link..'|cff00ff00来奶萨|r')
 assert(not c:TestMessage('来奶萨|n来奶萨').rewritten)
end)

test('chat returns every argument and reuses only matching line and event',function()
 local c,_,env,_,_,_,base=setup()
 local calls,original=0,base.CollapseRepeatedSegments
 function base:CollapseRepeatedSegments(s)
  calls=calls+1
  return original(self,s)
 end
 local function pack(...) return {n=select('#',...),...} end
 local args=pack('Other-Realm','Common',nil,'channel','',0,7,'test',0,0,'Player-other',false,nil,42,'end',nil)
 for i=1,2 do
  args[15]='window'..i
  local out=pack(env.filters.CHAT_MSG_CHANNEL({},'CHAT_MSG_CHANNEL','来奶萨来奶萨',unpack(args,1,args.n)))
  assert(out.n==args.n+2 and out[1]==false and out[2]=='[|cff55ccf0简|r] 来奶萨')
  for j=1,args.n do assert(out[j+2]==args[j],j) end
 end
 assert(calls==1 and c.sessionBlockedCount==0 and #c.blockedHistory==0)
 assert(select(2,env.filters.CHAT_MSG_WHISPER({},'CHAT_MSG_WHISPER','来奶萨来奶萨',unpack(args,1,args.n)))==nil)
end)

test('merge follows repeat column even when same-player filtering is off',function()
 local c,chat=setup()
 c.db.enableBurstFilter=false -- isolate this rule from rapid submissions
 c.db.enableRepeat=false
 local s='来奶萨来奶萨'
 for i,event in ipairs({'CHAT_MSG_CHANNEL','CHAT_MSG_SAY','CHAT_MSG_YELL'}) do
  assert(select(2,chat(event,s,i)))
 end
 c.db.channelMatrix.say['repeat']=false
 assert(select(2,chat('CHAT_MSG_YELL',s,4))==nil)
 c.db.channelMatrix.channel['repeat']=false
 assert(select(2,chat('CHAT_MSG_CHANNEL',s,5))==nil)
 for i,event in ipairs({'CHAT_MSG_EMOTE','CHAT_MSG_PARTY','CHAT_MSG_RAID','CHAT_MSG_WHISPER','CHAT_MSG_INSTANCE_CHAT'}) do
  assert(select(2,chat(event,s,i+10))==nil)
 end
end)

test('merge excludes self, staff, exempt relationships and paused chat',function()
 local c,chat,env=setup()
 c.db.enableRepeat=false
 c.db.exemptions.guild,c.db.exemptions.group=true,true
 local s='来奶萨来奶萨'
 for i,id in ipairs({'friend','guild','group'}) do
  assert(select(2,chat('CHAT_MSG_SAY',s,i,'Player-'..id))==nil)
 end
 assert(select(2,chat('CHAT_MSG_SAY',s,4,nil,'Self'))==nil)
 for i,flag in ipairs({'GM','DEV'}) do
  assert(select(2,env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY',s,'Other','Common','','',flag,0,0,'',0,10+i,'Player-other'))==nil)
 end
 c:SetPaused(true)
 assert(select(2,chat('CHAT_MSG_SAY',s,20))==nil)
end)

test('filter before merge and keep original blocked text',function()
 local c,chat=setup()
 local s='来奶萨来奶萨'
 c:AddBlackWord(s)
 assert(chat('CHAT_MSG_SAY',s,1)==true and not c:TestMessage(s).rewritten)
 assert(c.blockedHistory[1].msg==s and c.sessionBlockedCount==1)
 c:ClearBlackWords()
 assert(select(2,chat('CHAT_MSG_SAY',s,2)))
 assert(chat('CHAT_MSG_SAY',s,3)==true)
 assert(c.blockedHistory[1].reasonType=='repeat' and c.blockedHistory[1].msg==s and c.sessionBlockedCount==2)
end)

test('live rule tester shows shortened text without logging',function()
 local c,_,env=setup()
 assert(c:ShowUI('keywords'))
 for _,w in ipairs(env.widgets) do
  if w._kind=='EditBox' and w:GetWidth()==460 and w._onChanged then
   w:SetText('来奶萨来奶萨')
   w._onChanged(w,w:GetText())
  end
 end
 for _,label in ipairs(env.labels) do
  if label:GetText()=='放行（已精简重复内容：来奶萨）' then
   assert(c.sessionBlockedCount==0)
   return
  end
 end
 error('missing shortened preview')
end)

test('1.3 migration and corrupt fields',function()
 local c=setup(false,{manualBlockedPlayers={a={name='Alice',added='5'},b=false,[1]={name='Bad'},empty={name=' '}},
  ui={scale=4,point={point='TOP',relativePoint='CENTER',x=0/0,y=0}},enableItemLinkFilter=1,itemLinkThreshold='9'})
 assert(c.db.ui.scale==1.25 and not c.db.ui.point)
 assert(c.db.enableItemLinkFilter==true and c.db.itemLinkThreshold==6)
 assert(c:GetGeneralStats().manualPlayerCount==1 and c.db.manualBlockedPlayers.alice.added==5)
 local old=setup(false,{enableMergeRepeat=false,blackWordList={OLD={disabled=true}},ui=false,manualBlockedPlayers=7})
 assert(old.db.ui.scale==1 and old.db.itemLinkThreshold==3 and not old.db.enableMergeRepeat)
 assert(old.db.blackWordList.OLD.disabled and not next(old.db.manualBlockedPlayers))
end)

test('player names, self rejection, cross-realm isolation and reload',function()
 local c=setup()
 assert(not c:AddManualBlockedPlayer('Self-Realm'))
 assert(not c:AddManualBlockedPlayer(' ') and not c:AddManualBlockedPlayer({secret=true}))
 c:HandleSlashCommand('block  First   Last ')
 assert(c:IsPlayerManuallyBlocked('FIRST LAST','Realm'))
 assert(not c:AddManualBlockedPlayer('first last'))
 assert(c:AddManualBlockedPlayer('Bob','Realm') and c:IsPlayerManuallyBlocked('Bob-rEalm'))
 assert(not c:IsPlayerManuallyBlocked('Bob-Elsewhere'))
 assert(c:AddManualBlockedPlayer('Bob-Other Realm') and c:IsPlayerManuallyBlocked('bob','OtherRealm'))
 local copy=setup(false,c.db)
 local entries,total=copy:GetManualBlockedPlayerEntries('boB')
 assert(#entries==2 and total==3 and entries[1].name=='Bob')
 assert(copy:RemoveManualBlockedPlayer('First Last') and not copy:IsPlayerManuallyBlocked('first last'))
 copy:ClearManualBlockedPlayers()
 assert(copy:GetGeneralStats().manualPlayerCount==0)
end)

test('manual blocks override relationships, language and matrix without scoring',function()
 local c,chat,env,_,_,fire=setup()
 c:AddManualBlockedPlayer('Other')
 c.db.exemptions.guild=true
 c.db.exemptions.group=true
 c.db.enableLanguage=true
 for i,g in ipairs({'friend','guild','group','other'}) do
  assert(chat('CHAT_MSG_PARTY','hello',i,'Player-'..g))
  assert(chat('CHAT_MSG_PARTY','hello',i,'Player-'..g))
 end
 assert(env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY','test','Other','unknown','','','',0,0,'',0,5,'Player-other'))
 assert(c.sessionBlockedCount==5 and c.blockedHistory[1].reasonType=='manualPlayer')
 assert(not env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY','test','Other','Common','','','GM',0,0,'',0,6,'Player-other'))
 c:SetPaused(true)
 assert(not chat('CHAT_MSG_CHANNEL','hello',7))
 fire('PLAYER_LOGOUT')
 assert(not next(c.db.blockedPlayers.Realm) and not next(c.db.blockedMsgs.Realm))
end)

test('manual invitations ignore stranger setting and honor pause',function()
 local c,_,env,_,_,fire=setup()
 c:AddManualBlockedPlayer('First Last')
 assert(not c.db.enableInvite)
 fire('PARTY_INVITE_REQUEST','First Last',false,false,false,true,false,'Player-friend')
 assert(env.declined)
 env.declined=false
 fire('PARTY_INVITE_REQUEST',{secret=true})
 assert(not env.declined)
 env.GetNextPendingInviteConfirmation=function() return 'Player-friend' end
 env.GetInviteConfirmationInfo=function() return 1,'First Last','Player-friend' end
 env.RespondToInviteConfirmation=function(guid,v) assert(guid=='Player-friend' and v==false); env.declined=true end
 fire('GROUP_INVITE_CONFIRMATION')
 assert(env.declined)
 env.declined=false
 c:SetPaused(true)
 fire('GROUP_INVITE_CONFIRMATION')
 fire('PARTY_INVITE_REQUEST','First Last')
 assert(not env.declined)
end)

test('five player menus, toggle, protected values, NPC and self',function()
 local c,_,env=setup(true)
 local function button(tag,data)
  local root={CreateButton=function(self,text,fn) self.action=fn end}
  env.menus['MENU_UNIT_'..tag](nil,root,data)
  return root.action
 end
 for _,tag in ipairs({'FRIEND','CHAT_ROSTER','PLAYER','PARTY','RAID_PLAYER'}) do
  assert(not button(tag,{unit='npc'}) and not button(tag,{unit='player'}))
  assert(not button(tag,{name='Self'}) and not button(tag,{name={secret=true}}))
  assert(not button(tag,{unit={secret=true}}))
  button(tag,{unit='target'})()
  assert(c:IsPlayerManuallyBlocked('Other'))
  button(tag,{name='Other-Realm'})()
  assert(not c:IsPlayerManuallyBlocked('Other'))
 end
 button('CHAT_ROSTER',{chatTarget='First Last'})()
 assert(c:IsPlayerManuallyBlocked('First Last'))
end)

test('item counts before collapse, thresholds, marker priority and preview',function()
 local c,chat=setup()
 c.db.enableRepeat=false
 local item='|cffa335ee|Hitem:123:0|h[Sword]|h|r'
 assert(not chat('CHAT_MSG_CHANNEL',item:rep(2),1))
 assert(chat('CHAT_MSG_CHANNEL',item:rep(3),2))
 assert(c.blockedHistory[1].reasonType=='itemLink' and c.blockedHistory[1].msg==item:rep(3))
 assert(c:TestMessage(item:rep(5)).reason=='[物品链接过多(5)]')
 assert(c:TestMessage('{rt1}{rt2}'..item:rep(5)).reasonType=='symbol')
 assert(not c:TestMessage(('|Hspell:123|h[x]|h'):rep(6)).blocked)
 c:SetSetting('itemLinkThreshold',1)
 assert(c.db.itemLinkThreshold==2 and c:TestMessage(item:rep(2)).blocked)
 c:SetSetting('itemLinkThreshold',7)
 assert(c.db.itemLinkThreshold==6 and not c:TestMessage(item:rep(5)).blocked)
 c:SetSetting('enableItemLinkFilter',false)
 assert(c:TestMessage(item:rep(6)).rewritten==item)
end)

test('new loot defaults, damaged settings and saved item filters',function()
 local c=setup()
 local entries,counts=c:GetLootEntries('ITEMS')
 assert(not next(c.db.lootItemFilterList) and #entries==0 and counts.all==0)
 local d=setup(false,{lootItemFilterList=false,itemLinkThreshold='bad',tradeLinkThreshold=0/0,enableTradeLinkFilter=1})
 assert(not next(d.db.lootItemFilterList) and d.db.itemLinkThreshold==3)
 assert(d.db.tradeLinkThreshold==3 and d.db.enableTradeLinkFilter)
 local old=setup(false,{lootItemFilterList={[71096]=true},itemLinkThreshold=4,tradeLinkThreshold=7,enableTradeLinkFilter=false})
 assert(old.db.lootItemFilterList[71096] and old.db.itemLinkThreshold==4)
 assert(old.db.tradeLinkThreshold==6 and not old.db.enableTradeLinkFilter)
end)

test('profession links mixed counts, logs, preview and priority',function()
 local c,chat=setup()
 local recipe,book='|Henchant:1|h[A]|h','|Htrade:2|h[B]|h'
 local msg=book..recipe:rep(2)
 assert(c.db.enableTradeLinkFilter and c.db.tradeLinkThreshold==3)
 assert(not chat('CHAT_MSG_CHANNEL',book..recipe,1))
 assert(chat('CHAT_MSG_CHANNEL',msg,2))
 local e=c.blockedHistory[1]
 assert(e.reasonType=='tradeLink' and e.reason=='[专业/附魔链接过多(3)]' and c:InferReasonCategory(e)=='other')
 assert(c:TestMessage(msg).reason==e.reason)
 assert(c:TestMessage(recipe:rep(3)).reasonType=='tradeLink')
 assert(c:TestMessage(msg..('|Hitem:3|h[C]|h'):rep(3)).reasonType=='itemLink')
 assert(not c:TestMessage(book..recipe..('|Hspell:1|h[S]|h'):rep(6)).blocked)
end)

test('profession threshold bounds and switch',function()
 local c,chat=setup()
 local book='|Htrade:2|h[B]|h'
 for i=1,6 do
  c:SetSetting('tradeLinkThreshold',i)
  assert(c:TestMessage(book:rep(i)).reasonType=='tradeLink')
  if i>1 then assert(not c:TestMessage(book:rep(i-1)).blocked) end
 end
 c:SetSetting('tradeLinkThreshold',0)
 assert(c.db.tradeLinkThreshold==1 and chat('CHAT_MSG_SAY',book,1))
 c:SetSetting('tradeLinkThreshold',9)
 assert(c.db.tradeLinkThreshold==6)
 c:SetSetting('enableTradeLinkFilter',false)
 assert(not c:TestMessage(book:rep(6)).blocked and not chat('CHAT_MSG_YELL',book:rep(6),2))
end)

test('profession channel and trusted exemptions and pause',function()
 local c,chat=setup()
 local msg=('|Henchant:1|h[A]|h'):rep(3)
 c.db.enableRepeat=false
 for i,e in ipairs({'CHANNEL','SAY','YELL','EMOTE','TEXT_EMOTE','WHISPER'}) do
  assert(chat('CHAT_MSG_'..e,msg,i) and c.blockedHistory[1].reasonType=='tradeLink')
 end
 for i,e in ipairs({'PARTY','RAID','INSTANCE_CHAT'}) do assert(not chat('CHAT_MSG_'..e,msg,i+10)) end
 for i,g in ipairs({'friend','guild','group'}) do assert(not chat('CHAT_MSG_CHANNEL',msg,i+20,'Player-'..g)) end
 c:SetPaused(true)
 assert(not chat('CHAT_MSG_CHANNEL',msg,40))
end)

test('item links by channel, relationship and pause',function()
 local c,chat=setup()
 local msg=''
 for i=1,5 do msg=msg..'|Hitem:'..i..'|h[x]|h' end
 c.db.enableRepeat=false
 for i,event in ipairs({'CHANNEL','SAY','YELL','EMOTE','WHISPER'}) do assert(chat('CHAT_MSG_'..event,msg,i)) end
 for i,event in ipairs({'PARTY','RAID','INSTANCE_CHAT'}) do assert(not chat('CHAT_MSG_'..event,msg,i+10)) end
 for i,g in ipairs({'friend','guild','group'}) do assert(not chat('CHAT_MSG_CHANNEL',msg,i+20,'Player-'..g)) end
 c:SetPaused(true)
 assert(not chat('CHAT_MSG_CHANNEL',msg,40))
end)

test('scale, drag, persistence and reset',function()
 local c,_,env=setup()
 assert(c:ShowUI('general'))
 local frame,header
 for _,w in ipairs(env.widgets) do
  if w._name=='EnhancedChatFilterForeverFrame' then frame=w end
  if w:GetScript('OnDragStop') then header=w end
 end
 c:SetSetting('uiScale',0.1)
 assert(frame.scale==0.8)
 c:SetSetting('uiScale',1.13)
 assert(frame.scale==1.15)
 frame:SetPoint('TOPLEFT',env.UIParent,'TOPLEFT',32.2,-19.6)
 header:GetScript('OnDragStop')(header)
 assert(c.db.ui.point.y==-20)
 local copy,_,env2=setup(false,c.db)
 assert(copy:ShowUI('faq'))
 for _,w in ipairs(env2.widgets) do
  if w._name=='EnhancedChatFilterForeverFrame' then
   assert(w.scale==1.15 and w._point[4]==32)
   copy:ResetWindowLayout()
   assert(w.scale==1 and w._point[1]=='CENTER' and not copy.db.ui.point)
   return
  end
 end
 error('missing window')
end)

local function presetLogin(locale,db,added)
 local c,_,env,_,_,_,base=setup(false,db,false,false,false,locale,nil,nil,nil,true)
 assert(#env.notes==(added>0 and 1 or 0),#env.notes)
 if added>0 then assert(env.notes[1]==string.format(base.locales[locale].PresetAutoSynced,added)) end
 return c
end

test('default presets sync once and match new normal and combo words',function()
 for locale,full in pairs({zhCN='图全',zhTW='圖全'}) do
  local c=presetLogin(locale,nil,65)
  assert(c:GetGeneralStats().keywordCount==65 and not c.db.blackWordList['十年老牌'])
  for _,msg in ipairs({full,'大水1G','吃螃蟹','懂的都懂'}) do assert(c:TestMessage(msg).blocked,msg) end
  presetLogin(locale,c.db,0)
  c.db.syncedPresetKeys=nil
  presetLogin(locale,c.db,0)
 end
 local en=presetLogin('enUS',nil,0)
 assert(not next(en.db.blackWordList) and not next(en.db.syncedPresetKeys))
end)

test('enchant preset matches dot variants in preview and chat',function()
 for _,locale in ipairs({'zhCN','zhTW'}) do
  local c,chat=setup(false,nil,false,false,false,locale,nil,nil,nil,true)
  assert(c.db.blackWordList['附[%.%s]+[魔磨]'].regex)
  for i,msg in ipairs({'附.魔','附.磨','附 魔','附 磨','附 的','附 私','附 魂','附 神','附!魔'}) do
   assert((not not c:TestMessage(msg).blocked)==(i<=2),msg)
   assert((not not chat('CHAT_MSG_SAY',msg,i,nil,'Seller'..i))==(i<=2),msg)
  end
 end
end)

test('upgrade preserves custom entries and repairs sync markers',function()
 local db={blackWordList={['图全']={lesser=true,count=7,disabled=true},['吃螃蟹']={regex=true,count=9}}}
 local c=presetLogin('zhCN',db,63)
 local a,b=db.blackWordList['图全'],db.blackWordList['吃螃蟹']
 assert(a.disabled and a.lesser and a.count==7 and b.regex and b.count==9)
 db.syncedPresetKeys={[1]=true,['']=true,bad=1}
 presetLogin('zhCN',db,0)
 assert(not db.syncedPresetKeys[1] and not db.syncedPresetKeys[''] and not db.syncedPresetKeys.bad)
 db.syncedPresetKeys=false
 presetLogin('zhCN',db,0)
 assert(db.syncedPresetKeys['图全'])
end)

test('deleted defaults stay deleted across incremental sync and manual restore',function()
 local c=presetLogin('zhCN',nil,65)
 c:RemoveBlackWord('图全')
 c=presetLogin('zhCN',c.db,0)
 assert(not c.db.blackWordList['图全'])
 c:ClearBlackWords()
 c=presetLogin('zhCN',c.db,0)
 assert(not next(c.db.blackWordList))
 c.db.syncedPresetKeys['大水&1G']=nil
 c=presetLogin('zhCN',c.db,1)
 assert(c:GetGeneralStats().keywordCount==1 and c.db.blackWordList['大水&1G'].combo)
 c.db.syncedPresetKeys['图全']=nil
 assert(c:ImportKeywordPresets()==64 and c.db.syncedPresetKeys['图全'])
 assert(c:ImportKeywordPresets({'guild'})==10 and not c.db.syncedPresetKeys['十年老牌'])
end)

test('Chinese packs validate, preserve disabled words and skip duplicates',function()
 for _,locale in ipairs({'zhCN','zhTW'}) do
  local c=setup(false,nil,false,false,true,locale)
  c.db.blackWordList['附魔']={disabled=true,count=9}
  local added,skipped=c:ImportKeywordPresets({'enchant'})
  assert(added==21 and skipped==1)
  added,skipped=c:ImportKeywordPresets()
  assert(added==43 and skipped==22)
  assert(c.db.blackWordList['附魔'].disabled and c.db.blackWordList['附魔'].count==9 and not c.db.blackWordList['附魔'].lesser)
  assert(c.db.blackWordList[locale=='zhCN' and '代.+练' or '代.+練'].regex)
  added,skipped=c:ImportKeywordPresets()
  assert(added==0 and skipped==65)
  local packs=c:GetKeywordPresets()
  assert(#packs==4 and packs[4].id=='guild' and packs[4].defaultChecked==false)
  assert(c:ImportKeywordPresets({guild=true})==10 and c:GetGeneralStats().keywordCount==75)
 end
end)

test('new tabs, menu commands and localized preset controls',function()
 for _,locale in ipairs({'enUS','zhCN','zhTW'}) do
  local c,_,env=setup(false,nil,false,false,true,locale)
  local function click(label)
   for _,w in ipairs(env.widgets) do
    if w.label and w.label:GetText()==label and w:GetScript('OnClick') then
     w:GetScript('OnClick')(w)
     return true
    end
   end
  end
  assert(c:ShowUI('players'))
  c:HandleSlashCommand('block First Last')
  c:HandleSlashCommand('block')
  c:HandleSlashCommand('players')
  assert(c:ShowUI('keywords'))
  if locale=='enUS' then
   assert(not click('Presets') and c:ImportKeywordPresets()==0)
  else
   assert(click(locale=='zhCN' and '常用预设' or '常用預設'))
   assert(click(locale=='zhCN' and '合并导入' or '合併匯入'))
   assert(c:GetGeneralStats().keywordCount==65)
  end
  c:HandleSlashCommand('faq')
  assert(click('FAQ'))
 end
end)

test('player page adds, searches, removes and confirms clearing',function()
 local c,_,env=setup()
 assert(c:ShowUI('players'))
 local input,search,clear,confirm
 for _,w in ipairs(env.widgets) do
  if w._kind=='EditBox' and w:GetWidth()==392 then input=w end
  if w._kind=='EditBox' and w:GetWidth()==310 then search=w end
  if w.label and w.label:GetText()=='清空' and w:GetWidth()==86 then clear=w end
  if w.label and w.label:GetText()=='确定' and w:GetWidth()==92 then confirm=w end
 end
 local function click(w) w:GetScript('OnClick')(w) end
 for _,name in ipairs({'Alice','First Last'}) do
  input:SetText(name)
  input:GetScript('OnEnterPressed')(input)
 end
 assert(c:GetGeneralStats().manualPlayerCount==2)
 search:SetText('last')
 search._onChanged()
 for _,w in ipairs(env.widgets) do
  if w.label and w.label:GetText()=='×' and w.parent.nameText and w.parent:IsShown() then
   assert(w.parent._item.name=='First Last')
   click(w)
   break
  end
 end
 assert(not c:IsPlayerManuallyBlocked('First Last') and c:IsPlayerManuallyBlocked('Alice'))
 click(clear)
 assert(c:IsPlayerManuallyBlocked('Alice'))
 click(confirm)
 assert(not next(c.db.manualBlockedPlayers))
end)

test('stepper buttons honor item filter switch and scale reset',function()
 local c,_,env=setup()
 assert(c:ShowUI('general'))
 local emote,link,trade,scale,reset
 for _,w in ipairs(env.widgets) do
  if w.label and w.label:GetText()=='+' and w:GetWidth()==24 then
   if w.parent:GetHeight()==30 then
    if not emote then emote=w elseif not link then link=w else trade=w end
   end
   if w.parent:GetHeight()==34 then scale=w end
  end
  if w.label and w.label:GetText()=='重置窗口' then reset=w end
 end
 local function click(w) w:GetScript('OnClick')(w) end
 c:SetSetting('enableEmoteTagFilter',false)
 click(emote)
 assert(c.db.emoteTagThreshold==3)
 c:SetSetting('enableEmoteTagFilter',true)
 click(emote)
 assert(c.db.emoteTagThreshold==4)
 c:SetSetting('enableItemLinkFilter',false)
 click(link)
 assert(c.db.itemLinkThreshold==3)
 click(trade)
 assert(c.db.tradeLinkThreshold==4)
 c:SetSetting('enableTradeLinkFilter',false)
 click(trade)
 assert(c.db.tradeLinkThreshold==4)
 c:SetSetting('enableItemLinkFilter',true)
 click(link)
 assert(c.db.itemLinkThreshold==4)
 click(scale)
 assert(c.db.ui.scale==1.05)
 click(reset)
 assert(c.db.ui.scale==1)
end)

test('FAQ measures again after hidden zero heights and clamps old scroll offsets',function()
 local c,_,env=setup()
 assert(c:ShowUI('general'))
 local questions={}
 for _,label in ipairs(env.labels) do
  local card=label.parent
  if card.question==label then
   assert(card:GetHeight()==126 and card.answer._point[3]==-68)
   label.measuredHeight=60
   card.answer.measuredHeight=100
   questions[#questions+1]=card
  end
 end
 assert(#questions==4)
 local content=questions[1].parent
 local sf=content.parent
 local bar
 for _,w in ipairs(env.widgets) do
  if w.parent==sf.parent and w._kind=='Slider' then bar=w end
 end
 assert(bar:IsShown() and bar._max==82)
 assert(c:ShowUI('faq'))
 assert(questions[1]:GetHeight()==202 and questions[1].answer._point[3]==-86)
 assert(questions[2]._point[3]==-212 and questions[3]._point[3]==-424 and questions[4]._point[3]==-636)
 assert(content:GetHeight()==848 and bar:IsShown() and bar._max==386)
 sf:SetVerticalScroll(150)
 for _,card in ipairs(questions) do
  card.question.measuredHeight=-1
  card.answer.measuredHeight=20
 end
 assert(c:ShowUI('general') and c:ShowUI('faq'))
 assert(questions[1]:GetHeight()==104 and content:GetHeight()==456)
 assert(not bar:IsShown() and bar:GetValue()==0 and sf:GetVerticalScroll()==0)
end)

test('Forever split unit names match chat and all eight menu tags',function()
 local c,chat,env=setup(true,nil,false,false,true,nil,nil,16001)
 assert(c:IsForeverClient() and c:GetUnitPlayerName('player')=='自 己')
 assert(not c:AddManualBlockedPlayer('自 己') and not c:AddManualBlockedPlayer('Self'))
 local function action(tag,data)
  local root={CreateButton=function(self,_,fn) self.fn=fn end}
  env.menus['MENU_UNIT_'..tag](nil,root,data)
  return root.fn
 end
 for _,tag in ipairs({'FRIEND','CHAT_ROSTER','PLAYER','PARTY','RAID_PLAYER','TARGET','FOCUS','ENEMY_PLAYER'}) do
  assert(not action(tag,{unit='player'}) and not action(tag,{unit='npc'}))
  assert(not action(tag,{name='自 己'}))
  assert(action(tag,{unit='target'}))
 end
 action('TARGET',{unit='target'})()
 assert(c:IsPlayerManuallyBlocked('问 世间') and not c:IsPlayerManuallyBlocked('问-世间'))
 assert(chat('CHAT_MSG_SAY','hello',1,nil,'问 世间'))
 assert(c.blockedHistory[1].reasonType=='manualPlayer')
 action('CHAT_ROSTER',{name='问 世间'})()
 assert(not c:IsPlayerManuallyBlocked('问 世间'))
 c:AddBlackWord('spam')
 assert(not chat('CHAT_MSG_SAY','spam',2,nil,'自 己'))
 env.UnitName=function() return '问',{secret=true} end
 assert(not action('FOCUS',{unit='focus',name='Unrelated'}))
end)

test('realm guard, full names, client boundaries and non-Forever realm preservation',function()
 local c,_,env=setup(true)
 env.UnitName=function() return 'Alex','New Realm' end
 for _,toc in ipairs({15999,16000,19999,20000}) do
  env.GetBuildInfo=function() return nil,nil,nil,toc end
  local name,server=c:GetUnitPlayerName('focus')
  if toc>=16000 and toc<20000 then assert(name=='Alex New Realm' and server==nil)
  else assert(name=='Alex' and server=='New Realm') end
 end
 env.GetBuildInfo=function() return nil,nil,nil,16001 end
 env.UnitName=function() return 'Alex','r Ealm' end
 local name,server=c:GetUnitPlayerName('target')
 assert(name=='Alex' and not server)
 env.UnitName=function() return 'First Last','Last' end
 assert(c:GetUnitPlayerName('target')=='First Last')
end)

test('fullwidth, Greek and Cyrillic lookalikes normalize without changing numbers',function()
 local c,chat,_,_,_,_,base=setup()
 assert(base.utf8replace('ａｂｃｄｅｆｇｈｉｊｋｌｍｎｏｐｑｒｓｔｕｖｗｘｙｚ')=='abcdefghijklmnopqrstuvwxyz')
 assert(base.utf8replace('авеёкмнорстухѕіјАВЕЁКМНОРСТУХЅІЈ')=='abeekmhopctyxsijABEEKMHOPCTYXSIJ')
 assert(base.utf8replace('αβεικνορτυχΑΒΕΙΚΝΟΡΤΥΧ')=='abeikvoptuxABEIKNOPTYX')
 c:BatchAddBlackWords('vx,cope,100治疗,65法强')
 for i,s in ipairs({'νχ','ｖｘ','Vх','соре','100治疗','65法强'}) do
  assert(chat('CHAT_MSG_CHANNEL',s,i))
  assert(c.blockedHistory[1].reasonType=='keyword' and c:TestMessage(s).blocked)
 end
end)

test('burst defaults, continuous sliding window, duplicate callbacks and expiry',function()
 local c,chat,env=setup(false,{enableBurstFilter='bad',enableRepeat=false,enableMergeRepeat=false})
 assert(c.db.enableBurstFilter)
 for i,t in ipairs({100,100.5,101,101.2,101.4}) do
  env.now=t
  for window=1,3 do assert((not not chat('CHAT_MSG_CHANNEL','line'..i,i))==(i>=3)) end
 end
 assert(c.sessionBlockedCount==3 and c.blockedHistory[1].reasonType=='burst')
 assert(c:InferReasonCategory(c.blockedHistory[1])=='repeat')
 env.now=102.41
 assert(not chat('CHAT_MSG_CHANNEL','again',6))
 assert(not chat('CHAT_MSG_WHISPER','two',7))
 assert(chat('CHAT_MSG_YELL','three',8))
 assert(not chat('CHAT_MSG_SAY','other',9,nil,'Another'))
end)

test('default burst filter coexists with existing channel throttling',function()
 local c,chat,env=setup()
 assert(c.db.enableBurstFilter and c.db.enableRepeat)
 assert(not chat('CHAT_MSG_CHANNEL','alpha',1))
 env.now=100.25
 assert(chat('CHAT_MSG_CHANNEL','bravo',2))
 assert(c.blockedHistory[1].reasonType=='repeat')
 env.now=100.75
 assert(chat('CHAT_MSG_CHANNEL','charlie',3))
 assert(c.blockedHistory[1].reasonType=='burst')
 env.now=102
 assert(not chat('CHAT_MSG_CHANNEL','delta',4))
 assert(c.filterErrorCount==0)
end)

test('burst excludes trusted players, groups, paused and disabled channels',function()
 local c,chat=setup(false,{enableRepeat=false})
 for i=1,5 do
  for _,g in ipairs({'friend','guild','group'}) do assert(not chat('CHAT_MSG_SAY','t'..i,i,'Player-'..g,g)) end
  for _,e in ipairs({'PARTY','RAID','INSTANCE_CHAT'}) do assert(not chat('CHAT_MSG_'..e,'msg'..i,i)) end
 end
 c.db.channelMatrix.say['repeat']=false
 for i=1,4 do assert(not chat('CHAT_MSG_SAY','say'..i,i)) end
 c:SetPaused(true)
 for i=1,4 do assert(not chat('CHAT_MSG_CHANNEL','paused'..i,i)) end
 c:SetPaused(false)
 c:SetSetting('enableBurstFilter',false)
 for i=1,4 do assert(not chat('CHAT_MSG_WHISPER','off'..i,i)) end
 c:SetSetting('enableBurstFilter',true)
 assert(not chat('CHAT_MSG_WHISPER','one',5))
 assert(not chat('CHAT_MSG_WHISPER','two',6))
 assert(chat('CHAT_MSG_WHISPER','three',7))
end)

test('burst sweep preserves active senders, expires idle senders and respects cross-repeat priority',function()
 local c,chat,env=setup(false,{enableRepeat=false})
 for i=1,205 do assert(not chat('CHAT_MSG_SAY','hey',i,nil,'p'..i)) end
 env.now=100.8
 assert(not chat('CHAT_MSG_SAY','second',206,nil,'p1'))
 assert(chat('CHAT_MSG_SAY','third',207,nil,'p1'))
 env.now=132
 assert(not chat('CHAT_MSG_SAY','fresh',208,nil,'p1'))
 assert(not chat('CHAT_MSG_SAY','second fresh',211,nil,'p1'))
 c.db.enableCrossRepeat=true
 assert(not chat('CHAT_MSG_SAY','abcdef',209,nil,'p2'))
 assert(chat('CHAT_MSG_SAY','abcdef',210,nil,'p1'))
 assert(c.blockedHistory[1].reasonType=='crossRepeat')
end)

test('errors fail open, do not double count tabs and auto pause on five failures',function()
 local c,chat,env,_,_,_,base=setup()
 local saved,notes=base.utf8replace,{}
 env.print=function(_,text) notes[#notes+1]=text end
 base.utf8replace=function() error('test failure') end
 for i=1,5 do
  for n=1,2 do assert(not chat('CHAT_MSG_SAY','test',i)) end
  assert(c:IsPaused()==(i==5))
 end
 assert(#notes==2 and notes[1]:find('test failure',1,true) and notes[2]:find('/ecf pause',1,true))
 assert(c.sessionBlockedCount==0 and #c.blockedHistory==0)
 base.utf8replace=saved
 c:HandleSlashCommand('pause')
 c:AddBlackWord('spam')
 assert(chat('CHAT_MSG_SAY','spam',6) and not c:IsPaused())
end)

test('successful message and manual resume reset consecutive error streaks',function()
 local c,chat,env,_,_,_,base=setup()
 local saved,notices=base.utf8replace,0
 env.print=function() notices=notices+1 end
 local function fail() error('failed') end
 for n=1,3 do
  base.utf8replace=fail
  for i=1,4 do assert(not chat('CHAT_MSG_SAY','test',n*10+i)) end
  assert(not c:IsPaused() and notices==n)
  if n==1 then
   base.utf8replace=saved
   assert(not chat('CHAT_MSG_SAY','normal',19))
  else
   c:SetPaused(true)
   c:SetPaused(false)
  end
 end
end)

local function train(b,env,guid,name)
 local l=b.Learner
 for i=1,10 do l:Observe(guid,name,'SAY','ad','AD',100) end
 for i=1,25 do
  env.now=100+i*120
  l:Observe(guid,name,'SAY','ad','AD',env.now)
 end
 l:Analyze(env.now)
end

test('learning defaults, silent periodic promotion and live thresholds',function()
 local c,_,env,_,out,_,b=setup()
 local n=#out
 assert(c.db.enableAutoLearn and c.db.autoLearnLevel==4)
 train(b,env,'g','Other')
 local e=c.db.autoLearnDB.scores.g
 assert(e.bot==2 and e.score==2.02 and e.holdUntil==env.now+86400)
 for i,v in ipairs({0.02,0.3,1,2,3.3}) do
  c:SetSetting('autoLearnLevel',i)
  assert(c:GetAutoLearnThreshold()==v and b.Learner:ShouldBlock('g','Other')==(i<5))
 end
 assert(#out==n)
end)

test('learning admission, daily reset, inactivity and five day exit',function()
 local c,_,_,_,_,_,b=setup()
 local l=b.Learner
 for i=1,30 do assert(not l:PreLearn('g','Test',i*600)) end
 assert(l:PreLearn('g','Test',18600))
 for i=1,10 do assert(not l:PreLearn('d','Day',86399)) end
 assert(not l:PreLearn('d','Day',86400) and c.db.autoLearnDB.pre.d.dc==1)
 l:Compact(432000)
 assert(not next(c.db.autoLearnDB.pre))
end)

test('learning expires inactive scores only after hold',function()
 local c,_,env,_,_,_,b=setup()
 train(b,env,'g','Other')
 local expiry=c.db.autoLearnDB.scores.g.holdUntil
 b.Learner:Analyze(expiry-1)
 assert(b.Learner:ShouldBlock('g','Other',expiry-1))
 assert(not b.Learner:ShouldBlock('g','Other',expiry))
 assert(c:GetAutoLearnStats().identified==0)
end)

test('learning icon, rate multiplier and stale buckets',function()
 local _,_,_,_,_,_,b=setup()
 local n={hour={[0]={stamp=0,cnt=20,pcnt=0}},week={},all={cnt=0,pcnt=0},lastTime=100,hasIcon=true}
 local p={msgs={a=n}}
 assert(b.Learner:Score(p,100)==0.07)
 n.hour[0].cnt,n.hour[0].pcnt=90,81
 local score,bot=b.Learner:Score(p,100)
 assert(bot==4 and score==4.2)
 n.week[0]={stamp=0,cnt=10,pcnt=9}
 score,bot=b.Learner:Score(p,3600)
 assert(score==0 and bot==2)
 score,bot=b.Learner:Score(p,604800)
 assert(score==0 and bot==0)
end)

test('learning channel scope, trusted exemptions and pause',function()
 local c,chat,env=setup()
 env.missingPlayer=true
 for i,event in ipairs({'SAY','YELL','EMOTE','TEXT_EMOTE','WHISPER','CHANNEL','PARTY','RAID','INSTANCE_CHAT'}) do
  chat('CHAT_MSG_'..event,'text'..i,i,'Player-'..i)
  assert((c.db.autoLearnDB.pre['Player-'..i]~=nil)==(i<=6),event)
 end
 for i,g in ipairs({'friend','guild','group'}) do chat('CHAT_MSG_SAY','text',20+i,'Player-'..g) end
 c:SetPaused(true)
 chat('CHAT_MSG_SAY','text',30,'Player-paused')
 c:SetPaused(false)
 c:SetSetting('enableAutoLearn',false)
 chat('CHAT_MSG_SAY','text',31,'Player-off')
 assert(c:GetAutoLearnStats().observing==6)
end)

test('learning log and session count are isolated from aggressive scoring',function()
 local c,chat,env,_,_,fire,b=setup()
 train(b,env,'Player-other','Other')
 env.missingPlayer=true
 assert(chat('CHAT_MSG_SAY','hello',75))
 local e=c.blockedHistory[1]
 assert(e.reasonType=='autoLearn' and e.reason:find('2.0',1,true) and c:InferReasonCategory(e)=='other')
 assert(c.sessionBlockedCount==1)
 fire('PLAYER_LOGOUT')
 for _,t in pairs(c.db.blockedPlayers) do assert(not t.Other) end
 for _,t in pairs(c.db.blockedMsgs) do assert(not next(t)) end
end)

test('learning whitelist removes scores, survives reset and is independent of keywords',function()
 local c,chat,env,_,_,_,b=setup()
 train(b,env,'Player-other','First Last')
 assert(c:AddAutoLearnWhitelist('First Last'))
 assert(c:GetAutoLearnStats().identified==0 and not chat('CHAT_MSG_SAY','hello',21,'Player-other','First Last'))
 c:ClearAutoLearnData()
 assert(c:IsPlayerAutoLearnWhitelisted('First Last'))
 c.db.blackWordList.SPAM={}
 assert(chat('CHAT_MSG_SAY','spam',22,'Player-other','First Last'))
 assert(not next(c.db.autoLearnDB.pre))
 assert(c:RemoveAutoLearnWhitelist('First Last'))
end)

test('learning caps pre, players, hashes and saved scores',function()
 local scores={}
 for i=1,501 do scores['g'..i]={name='Other',updated=i,score=i==501 and 1 or 3,holdUntil=5000} end
 local c,_,_,_,_,_,b=setup(false,{autoLearnDB={scores=scores}})
 local l=b.Learner
 assert(l:Stats().identified==500 and not c.db.autoLearnDB.scores.g501)
 for i=1,501 do l:Observe('g'..i,'Other','SAY','a','A',i) end
 assert(l:Stats().observing==500)
 for i=1,301 do
  for j=1,11 do l:Observe('p'..i,'Other','SAY','a','A',600+i) end
 end
 assert(l:Stats().learning==300 and not c.db.autoLearnDB.plist.p1)
 for i=1,31 do l:Observe('p301','Other','SAY','secret'..i,'secret'..i,910+i) end
 local n=0
 for k in pairs(c.db.autoLearnDB.plist.p301.msgs) do n=n+1; assert(k:match('^SAY:%d+$')) end
 assert(n==20 and l:Score(c.db.autoLearnDB.plist.p301,950)==0)
end)

test('learning reload and corrupt data repair',function()
 local c,_,env,_,_,_,b=setup()
 train(b,env,'g','Other')
 c.db.autoLearnDB.pre.bad=false
 c.db.autoLearnDB.scores.bad={name='Bad',updated=100,score='bad'}
 c.db.autoLearnDB.plist.g.msgs.bad={}
 local d=setup(false,c.db)
 assert(d:GetAutoLearnStats().active==1 and d:GetAutoLearnStats().learning==1)
 assert(not d.db.autoLearnDB.pre.bad and not d.db.autoLearnDB.plist.g.msgs.bad)
end)

test('learning deferred analysis and synchronous fallback',function()
 local c,_,env,timers,_,_,b=setup()
 env.now=500
 for i=1,30 do b.Learner:Observe('g','Other','SAY','a','A',env.now) end
 assert(#timers==1 and not c.db.autoLearnDB.scores.g)
 timers[1]()
 assert(c.db.autoLearnDB.scores.g)
 for i=1,30 do b.Learner:Observe('h','Second','SAY','a','A',env.now) end
 env.C_Timer=nil
 env.now=900
 b.Learner:Observe('g','Other','SAY','a','A',env.now)
 assert(c.db.autoLearnDB.scores.h.updated==900 and c.db.autoLearnDB.scores.g.updated==500)
end)

test('learning sees blocked keyword traffic, respects item priority and skips manual blocks',function()
 local c,chat,env,_,_,_,b=setup()
 c.db.blackWordList.SPAM={}
 for i=1,35 do
  env.now=100+(i-1)*100
  assert(chat('CHAT_MSG_CHANNEL','spam',i))
 end
 b.Learner:Analyze(env.now)
 assert(c:GetAutoLearnStats().active==1)
 env.now=env.now+2
 assert(chat('CHAT_MSG_CHANNEL',('|Hitem:123|h[item]|h'):rep(4),36))
 assert(c.blockedHistory[1].reasonType=='itemLink')
 env.now=env.now+2
 assert(chat('CHAT_MSG_CHANNEL','other text',37))
 assert(c.blockedHistory[1].reasonType=='autoLearn')
 assert(c:AddManualBlockedPlayer('Manual'))
 assert(chat('CHAT_MSG_SAY','spam',38,'Player-manual','Manual'))
 assert(not c.db.autoLearnDB.pre['Player-manual'])
end)

test('learning separates channel hashes, detects static features and replaces old slots',function()
 local c,_,_,_,_,_,b=setup()
 local l=b.Learner
 for i=1,11 do l:Observe('g','Other',1,'{rt8}|Hitem:123|h[x]|h','X',100) end
 l:Observe('g','Other',2,'!!!!!!','X',100)
 local msgs=c.db.autoLearnDB.plist.g.msgs
 local a=msgs['1:'..b:StringHash('X')]
 assert(a.hasIcon and a.hasLink and msgs['2:'..b:StringHash('X')].spamLike)
 l:RecordSample('g','Other',1,'x','X',3700)
 assert(a.hour[0].cnt==1 and a.hour[0].stamp==30)
 l:RecordSample('g','Other',1,'x','X',604900)
 assert(a.week[0].cnt==1 and a.week[0].stamp==7)
end)

test('learning UI renders identified and whitelisted players in all locales',function()
 for _,locale in ipairs({'enUS','zhCN','zhTW'}) do
  local c,_,env,_,_,_,b=setup(false,nil,false,false,true,locale)
  train(b,env,'g','First Last')
  c:HandleSlashCommand('learn')
  local function click(text)
   for _,btn in ipairs(env.widgets) do
    if btn.label and btn.label:GetText()==text and btn:GetScript('OnClick') then
     btn:GetScript('OnClick')(btn)
     return
    end
   end
   error('missing '..text)
  end
  click(locale=='enUS' and 'Whitelist' or locale=='zhCN' and '白名单' or '白名單')
  assert(c:IsPlayerAutoLearnWhitelisted('First Last'))
  assert(c:GetAutoLearnStats().whitelisted==1)
 end
end)

local function widget(env,text,width)
 for _,w in ipairs(env.widgets) do
  if (not width or w:GetWidth()==width) and ((text and w.label and w.label:GetText()==text) or
   (not text and w._kind=='EditBox')) then return w end
 end
 error('missing widget '..tostring(text)..' '..tostring(width))
end

local function clickWidget(env,text,width)
 local w=widget(env,text,width)
 w:GetScript('OnClick')(w)
 return w
end

test('enUS learning strictness labels, selection and reload',function()
 local c,_,env,_,_,_,base=setup(false,nil,false,false,true,'enUS')
 local labels={'Strictest','Strict','Moderate','Lenient','Most Lenient'}
 local thresholds={0.02,0.30,1,2,3.30}
 local pills={}
 assert(c:ShowUI('learn') and c.db.autoLearnLevel==4)
 for i,label in ipairs(labels) do
  assert(base.locales.enUS['LearnLevel'..i]==label)
  local pill=widget(env,i..' '..label,102)
  assert(pill:GetHeight()==26 and pill.label.wrap==false)
  assert(pill._point[2]==14+(i-1)*108 and pill._point[3]==-50)
  assert(pill._active==(i==4))
  pills[i]=pill
 end
 for i,pill in ipairs(pills) do
  pill:GetScript('OnClick')(pill)
  assert(c.db.autoLearnLevel==i and c:GetAutoLearnThreshold()==thresholds[i])
  for j,other in ipairs(pills) do assert(other._active==(i==j)) end
  local copy,_,reloaded=setup(false,c.db,false,false,true,'enUS')
  assert(copy:ShowUI('learn') and copy.db.autoLearnLevel==i)
  assert(widget(reloaded,i..' '..labels[i],102)._active)
 end
end)

test('city default, stale config cleanup and bubble rotation',function()
 local c=setup(false,{bubbleCityMigrated=true,bubbleMode='smart',enableCityAdFilter=true,enableRestBuffFilter=true})
 assert(c.db.bubbleMode=='city' and c.db.enableCityAdFilter==nil and c.db.enableRestBuffFilter==nil)
 c:SetSetting('bubbleMode','smart')
 assert(c.db.bubbleMode=='city' and c:GetGeneralStats().totalFilters==20)
 for _,mode in ipairs({'all','off','city'}) do
  c:HandleSlashCommand('bubble')
  assert(c.db.bubbleMode==mode)
 end
 for _,mode in ipairs({'off','all'}) do
  local c=setup(false,{bubbleMode=mode})
  assert(c.db.bubbleMode=='city' and c.db.bubbleCityMigrated)
  c:SetSetting('bubbleMode',mode)
  assert(setup(false,c.db).db.bubbleMode==mode)
 end
 assert(setup(false,{bubbleCityMigrated=true,bubbleMode=8}).db.bubbleMode=='city')
end)

test('language follows client, persists and selects matching presets',function()
 local c,_,_,_,_,_,b=setup(false,{language='bad'},false,false,true,'frFR')
 assert(c.db.language=='auto' and b.locale=='enUS' and #c:GetLanguageChoices()==4)
 assert(not c:IsChineseLocale() and #c:GetKeywordPresets()==0)
 c:SetSetting('language','zhTW')
 assert(c:GetKeywordPresets()[1].lesser[2]=='100治療')
 local saved=setup(false,c.db,false,false,true,'enUS')
 assert(saved:IsChineseLocale() and saved:GetKeywordPresets()[1].lesser[2]=='100治療')
 c:SetSetting('language','zhCN')
 assert(c:GetKeywordPresets()[1].lesser[2]=='100治疗')
 b.locales.zhCN.ReasonTooManyEmotes=nil
 assert(c:TestMessage(('{abc}'):rep(3)).reason=='[Too many emotes (3)]')
 c:SetSetting('language','enUS')
 assert(not c:IsChineseLocale())
end)

test('overview stats, log shortcut and language selection',function()
 local c,_,env=setup()
 c:AddBlackWord('hello')
 assert(c:ShowUI('general'))
 local old=c:GetGeneralStats()
 assert(old.totalFilters==20)
 local function label(text)
  for _,v in ipairs(env.labels) do if v:GetText()==text then return v end end
  error('missing '..text)
 end
 label('关键词：1 条')
 local filter=label('已启用过滤：'..old.enabledFilters..' / 20')
 c:SetSetting('enableEmoteTagFilter',false)
 assert(filter:GetText()=='已启用过滤：'..(old.enabledFilters-1)..' / 20')
 local notice
 env.print=function(t) notice=t end
 local lang=clickWidget(env,'自动（简体中文）  ›')
 local overlay=widget(env,'English',220).parent.parent
 assert(overlay:IsShown() and overlay.keyboard and overlay.propagate)
 overlay:GetScript('OnKeyDown')(overlay,'ESCAPE')
 assert(not overlay:IsShown() and not overlay.propagate and c.db.language=='auto')
 clickWidget(env,'自动（简体中文）  ›')
 clickWidget(env,'English',220)
 assert(c.db.language=='enUS' and lang.label:GetText()=='English  ›' and notice:find('/reload',1,true))
 label('Language changed. Type /reload to apply.')
 clickWidget(env,'查看拦截日志 →')
end)

test('keyword edit validates first and preserves state',function()
 local c=setup()
 c.db.blackWordList={SPAM={disabled=true,count=42},TAKEN={}}
 assert(not c:UpdateBlackWord('SPAM','taken'))
 assert(not c:UpdateBlackWord('SPAM','[',true))
 assert(not c:UpdateBlackWord('SPAM','  '))
 assert(not c:UpdateBlackWord('missing','word'))
 assert(c.db.blackWordList.SPAM.count==42)
 local ok,k=c:UpdateBlackWord('SPAM','  new  ')
 assert(ok and k=='NEW' and not c.db.blackWordList.SPAM)
 assert(c.db.blackWordList.NEW.disabled and c.db.blackWordList.NEW.count==42)
 assert(c:UpdateBlackWord('NEW','sp.m',true,true))
 local entry=c.db.blackWordList['sp.m']
 assert(entry.regex and entry.lesser and entry.disabled and not entry.count)
end)

test('inline keyword editor supports conflict, Enter, Escape and delete',function()
 local c,_,env=setup()
 c:AddBlackWord('alpha',true,true)
 c:AddBlackWord('beta')
 assert(c:ShowUI('keywords'))
 local function edit(key)
  for _,w in ipairs(env.widgets) do
   if w.editBtn and w._item and w._item.key==key then
    w.editBtn:GetScript('OnClick')(w.editBtn)
    return w
   end
  end
  error('missing keyword '..key)
 end
 edit('alpha')
 local input=widget(env,nil,258)
 assert(input:GetText()=='alpha' and input:HasFocus())
 assert(widget(env,'正则',64):GetChecked() and widget(env,'次级',64):GetChecked())
 clickWidget(env,'正则',64)
 clickWidget(env,'次级',64)
 input:SetText('beta')
 clickWidget(env,'保存',56)
 assert(input:GetText()=='beta' and input:GetWidth()==258)
 input:SetText('gamma')
 input:GetScript('OnEnterPressed')(input)
 assert(c:TestMessage('gamma').blocked and input:GetWidth()==314 and input:GetText()=='')
 edit('GAMMA')
 input:GetScript('OnEscapePressed')(input)
 assert(input:GetWidth()==314)
 edit('GAMMA')
 clickWidget(env,'取消',52)
 assert(input:GetWidth()==314)
 local row=edit('GAMMA')
 row.delBtn:GetScript('OnClick')(row.delBtn)
 assert(not c.db.blackWordList.GAMMA and input:GetWidth()==314)
end)

test('whisper reply is opt-in, once per line and pause aware',function()
 local c,chat,env=setup()
 local sent={}
 env.C_ChatInfo=env.C_ChatInfo or {}
 env.C_ChatInfo.SendChatMessage=function(msg,kind,lang,target)
  assert(kind=='WHISPER' and not lang and msg=='busy')
  sent[#sent+1]=target
 end
 assert(c:AddManualBlockedPlayer('Other'))
 assert(c:AddManualBlockedPlayer('Next-Far'))
 local function whisper(id,name)
  return chat('CHAT_MSG_WHISPER','hello',id,nil,name)
 end
 assert(whisper(1))
 c:SetSetting('enableBlockAutoReply',true)
 assert(whisper(2))
 c:SetSetting('blockAutoReplyText','busy')
 for i,event in ipairs({'SAY','CHANNEL','YELL','PARTY'}) do assert(chat('CHAT_MSG_'..event,'hello',i+2)) end
 assert(#sent==0)
 assert(whisper(7) and whisper(7) and whisper(8,'Next-Far'))
 assert(#sent==2 and sent[1]=='Other' and sent[2]=='Next-Far')
 assert(whisper(9) and #sent==3 and sent[3]=='Other')
 assert(whisper(10) and #sent==4 and sent[4]=='Other')
 assert(whisper(10) and #sent==4)
 c:SetPaused(true)
 assert(not whisper(11) and #sent==4)
end)

test('reply UI cleans escapes, trims UTF-8 and tolerates API errors',function()
 local c,chat,env=setup()
 assert(c:ShowUI('players'))
 local box=widget(env,nil,458)
 box:SetText('  |cffff0000a\nb\r|r  ')
 box:GetScript('OnEditFocusLost')(box)
 assert(c.db.blockAutoReplyText=='cffff0000abr')
 box:SetText('ab'..('好'):rep(60))
 box:GetScript('OnEnterPressed')(box)
 assert(c.db.blockAutoReplyText=='ab'..('好'):rep(59))
 clickWidget(env,'自动回复已屏蔽玩家的密语')
 assert(c.db.enableBlockAutoReply)
 assert(c:AddManualBlockedPlayer('Other'))
 local n=0
 env.SendChatMessage=function() n=n+1; error('protected') end
 for i=1,6 do
  assert(chat('CHAT_MSG_WHISPER','hello',i))
 end
 assert(n==6 and not c:IsPaused() and c.sessionBlockedCount==6)
end)

test('emote tags and textures count together with separate raid markers',function()
 local c,chat=setup()
 local msg='{天使}{生气}{大笑}'
 assert(c.db.enableEmoteTagFilter and c.db.emoteTagThreshold==3)
 assert(c:TestMessage(msg).reason=='[表情过多(3)]' and chat('CHAT_MSG_CHANNEL',msg,1))
 local e=c.blockedHistory[1]
 assert(e.reasonType=='emoteTag' and c:InferReasonCategory(e)=='other')
 assert(not c:TestMessage('哈哈{微笑}{大笑}').blocked)
 assert(c:TestMessage('{rt1}{rt2}'..msg).reasonType=='symbol')
 assert(c:TestMessage(('|Ticon:12|t'):rep(3)).reasonType=='emoteTag')
 assert(c:TestMessage('{smile}{微笑}|Ticon:12|t').reasonType=='emoteTag')
 assert(not c:TestMessage('{123}{---}{a b}{abc:def}{a/b}{a\\b}{abcdefghijklm}{微笑}{rt1}').blocked)
 c:SetSetting('enableSymbolFilter',false)
 assert(not c:TestMessage(('|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_2:0|t'):rep(3)).blocked)
 c:SetSetting('emoteTagThreshold',1)
 assert(c.db.emoteTagThreshold==2 and c:TestMessage('{a}{b}').blocked)
 c:SetSetting('emoteTagThreshold',9)
 assert(c.db.emoteTagThreshold==6 and not c:TestMessage(msg).blocked)
 c:SetSetting('enableEmoteTagFilter',false)
 assert(not c:TestMessage(msg..msg).blocked)
end)

test('long English emotes match in preview and raw chat',function()
 local c,chat=setup()
 local names={'biglaugh','despise','dreamsmile','embarrass','excited','grimace','innocent',
  'meditate','miserable','suprise','surprise','surrender','victory','volunteer','wronged'}
 local missing={}
 for i,name in ipairs(names) do
  local msg='{微笑}{大笑}{'..name..'}'
  if c:TestMessage(msg).reasonType~='emoteTag' or not chat('CHAT_MSG_CHANNEL',msg,i)
   or c.blockedHistory[1].reasonType~='emoteTag' then missing[#missing+1]=name end
 end
 assert(#missing==0,table.concat(missing,', '))
end)

test('emote limits distinguish ASCII, mixed text and UTF-8 bytes',function()
 local c=setup()
 local function check(tag,expected)
  local result=c:TestMessage('{微笑}{大笑}{'..tag..'}')
  assert((result.reasonType=='emoteTag')==expected,tag)
 end
 for _,tag in ipairs({'abcdefg','abcdefghijkl','a12345678901','微笑微笑微笑','abcde笑','笑abcde'}) do check(tag,true) end
 for _,tag in ipairs({'abcdefghijklm','abcdef笑','笑abcdef','微笑微笑微笑微','笑笑笑笑笑😀',
  '123456789012','abc defgh','abcd:efgh','abcd/efgh','rt12345678','rt8'}) do check(tag,false) end
end)

test('emote scope and relationship exemptions',function()
 local c,chat=setup()
 c.db.enableRepeat,c.db.enableBurstFilter,c.db.enableCrossRepeat=false,false,false
 local msg='{天使}{生气}{大笑}'
 for i,e in ipairs({'PARTY','RAID','INSTANCE_CHAT'}) do assert(not chat('CHAT_MSG_'..e,msg,i)) end
 for i,g in ipairs({'friend','guild','group'}) do assert(not chat('CHAT_MSG_CHANNEL',msg,10+i,'Player-'..g)) end
 for i,e in ipairs({'SAY','YELL','WHISPER','CHANNEL'}) do assert(chat('CHAT_MSG_'..e,msg,20+i)) end
end)

test('invalid new settings repair safely and preserve valid disabled options',function()
 local c=setup(false,{bubbleCityMigrated=true,bubbleMode='off',language=false,
  enableEmoteTagFilter='no',emoteTagThreshold=0/0,enableBlockAutoReply='yes',blockAutoReplyText={}})
 assert(c.db.language=='auto' and c.db.bubbleMode=='off')
 assert(c.db.enableEmoteTagFilter and c.db.emoteTagThreshold==3)
 assert(not c.db.enableBlockAutoReply and c:GetBlockAutoReplyText()=='')
 c:SetSetting('enableEmoteTagFilter',false)
 c:SetSetting('blockAutoReplyText',('字'):rep(61))
 local saved=setup(false,c.db)
 assert(not saved.db.enableEmoteTagFilter and #saved.db.blockAutoReplyText==180)
end)

test('whisper reply excludes privileged senders and handles same-realm aliases',function()
 local c,chat,env=setup()
 c:AddManualBlockedPlayer('Other')
 c:SetSetting('blockAutoReplyText','busy')
 c:SetSetting('enableBlockAutoReply',true)
 local sent={}
 env.SendChatMessage=function(_,_,_,target) sent[#sent+1]=target end
 for i,flag in ipairs({'GM','DEV'}) do
  env.filters.CHAT_MSG_WHISPER({},'CHAT_MSG_WHISPER','hi','Other','Common','','',flag,0,0,'',0,i,'Player-other',0)
 end
 assert(#sent==0)
 assert(chat('CHAT_MSG_WHISPER','hi',3,nil,'Other-Realm'))
 assert(chat('CHAT_MSG_WHISPER','hi',4,nil,'Other'))
 assert(#sent==2 and sent[1]=='Other' and sent[2]=='Other')
end)

test('emote tags preserve keyword text and pause skips filtering',function()
 local c,chat=setup()
 c:AddBlackWord('微笑')
 assert(c:TestMessage('{微笑}').reasonType=='keyword')
 c:SetPaused(true)
 assert(not chat('CHAT_MSG_SAY','{a}{b}{c}',1))
end)

test('general cards reflow on measurement and keep channel jump aligned',function()
 local c,_,env=setup(false,nil,false,false,true,'enUS')
 assert(c:ShowUI('general'))
 local marker,emotes,matrix
 for _,label in ipairs(env.labels) do
  if label:GetText()=='Raid marker filter' then marker=label.parent end
  if label:GetText()=='Excessive emotes' then emotes=label.parent end
  if label:GetText()=='Channel rules' then matrix=label.parent end
 end
 local content=matrix.parent
 local scroll=content.parent
 local h,top,y=content:GetHeight(),matrix._point[3],emotes._point[3]
 assert(marker:GetHeight()==40 and marker.subFS.wrap and marker.subFS:GetWidth()==492)
 assert(marker.titleFS.wrap==false)
 marker.subFS.measuredHeight=26
 c:OnConfigChanged()
 assert(marker:GetHeight()==56 and emotes._point[3]==y-16)
 assert(content:GetHeight()==h+16 and matrix._point[3]==top-16)
 assert(c:ShowUI('keywords'))
 clickWidget(env,'Channels →')
 assert(scroll:GetVerticalScroll()==16-top)
 marker.subFS.measuredHeight=12
 c:OnConfigChanged()
 assert(content:GetHeight()==h and matrix._point[3]==top and marker:GetHeight()==40)
end)

test('single line placeholders stay on fixed holders across locales',function()
 for _,loc in ipairs({'enUS','zhCN','zhTW'}) do
  local c,_,env=setup(false,nil,false,false,true,loc)
  for _,tab in ipairs({'general','keywords','players','learn','system','loot','log','faq'}) do assert(c:ShowUI(tab)) end
  for _,w in ipairs(env.widgets) do
   if w.placeholder then assert(w.placeholder.wrap==false and w.placeholder.maxLines==1) end
  end
  local input=widget(env,nil,318)
  local ph=input.placeholder
  assert(ph.parent==input.parent.parent)
  input:SetFocus()
  input:GetScript('OnEditFocusGained')(input)
  assert(not ph:IsShown())
  input:ClearFocus()
  input:GetScript('OnEditFocusLost')(input)
  assert(ph:IsShown())
 end
end)

test('English toolbar geometry and eight full keyword rows',function()
 local c,_,env=setup(false,nil,false,false,true,'enUS')
 for i=1,100 do c.db.blackWordList['TEST'..i]={lesser=true} end
 assert(c:ShowUI('keywords'))
 local function check(text,width)
  local w=widget(env,text,width)
  assert(w.label.wrap==false and w.label.maxLines==1,text)
  return w
 end
 local last=check('Off(0)',52)
 check('Lesser(100)',70)
 check('All(100)',56)
 check('Basic(0)',62)
 check('Regex(0)',64)
 local search=widget(env,nil,100)
 local right=search:GetWidth()+check('Import/Exp',80):GetWidth()+check('Clear',48):GetWidth()+10
 assert(last._point[2]+last:GetWidth()+right==554)
 local n=0
 for _,w in ipairs(env.widgets) do if w.editBtn and w:IsShown() then n=n+1 end end
 assert(n==8)
 assert(c:ShowUI('learn'))
 check('Identified (0)',118)
 check('Whitelist (0)',114)
 assert(c:ShowUI('loot'))
 check('Currency',72)
 check('Currency(0)',104)
 assert(c:ShowUI('log'))
 check('Keyword(0)',98)
 check('Repeat(0)',88)
 local other=check('Other(0)',82)
 assert(other._point[2]+other:GetWidth()==440)
end)

test('secret skips deduplicate by readable ID or tick and preserve cached results',function()
 local c,chat,env=setup()
 local s={secret=true}
 for i=1,2 do assert(not chat('CHAT_MSG_CHANNEL',s,1,s,s)) end
 assert(c.sessionSecretSkipped==1)
 for i=1,2 do assert(not chat('CHAT_MSG_CHANNEL',s,s,s,s)) end
 env.now=101
 assert(not chat('CHAT_MSG_CHANNEL',s,s))
 assert(c:GetGeneralStats().secretSkipped==3 and #c.blockedHistory==0)
 assert(chat('CHAT_MSG_CHANNEL','{rt1}{rt2}',2))
 assert(not chat('CHAT_MSG_CHANNEL',s,s))
 assert(chat('CHAT_MSG_CHANNEL','{rt1}{rt2}',2))
 assert(#c.blockedHistory==1 and c.filterErrorCount==0)
end)

test('secret whisper body is never retained and manual reply fires once',function()
 local c,chat,env=setup()
 local sent,s=0,{secret=true}
 env.C_ChatInfo={SendChatMessage=function() sent=sent+1 end}
 c:AddManualBlockedPlayer('Other')
 c:SetSetting('enableBlockAutoReply',true)
 c:SetSetting('blockAutoReplyText','busy')
 for i=1,2 do assert(chat('CHAT_MSG_WHISPER',s,1,s)) end
 assert(sent==1 and #c.blockedHistory==1 and c.sessionSecretSkipped==0)
 assert(c.blockedHistory[1].msg=='[受限消息]' and c.blockedHistory[1].player=='Other')
 for _,v in pairs(c.blockedHistory[1]) do assert(v~=s) end
end)

test('anonymous messages run only content checks and skip repeat or learning',function()
 local c,chat,env,_,_,_,base=setup()
 local s={secret=true}
 base.Learner.Observe=function() error('anonymous learning') end
 for i,msg in ipairs({'{rt1}{rt8}','{laugh}{laugh}{laugh}',('|Hitem:3|h[C]|h'):rep(3),('|Henchant:1|h[A]|h'):rep(3)}) do
  assert(chat('CHAT_MSG_CHANNEL',msg,i,nil,s),msg)
 end
 for i=5,12 do
  assert(not chat('CHAT_MSG_CHANNEL','sample repeated text',i,nil,s) and c.filterErrorCount==0)
 end
 assert(#c.blockedHistory==4)
end)

test('restricted auxiliaries skip language but keep keyword matching',function()
 local c,_,env=setup()
 local s={secret=true}
 c.db.enableLanguage=true
 c:AddBlackWord('sale')
 local f=env.filters.CHAT_MSG_CHANNEL
 assert(f({},'CHAT_MSG_CHANNEL','sale','Other',s,'','',s,0,s,'',0,s,s))
 assert(c.blockedHistory[1].reasonType=='keyword')
 assert(not f({},'CHAT_MSG_CHANNEL','ordinary','Other',s,'','',s,0,s,'',0,2,s))
 assert(c.filterErrorCount==0)
end)

local logStatusText={
 zhCN={'实时自动刷新（最多 500 条）','实时刷新 · 受限跳过 %d 条'},
 zhTW={'即時自動重新整理（最多 500 條）','即時更新 · 受限跳過 %d 條'},
 enUS={'Live refresh (max 500)','Live · Restricted skips %d'},
}

local function logStatusFixture(locale)
 local c,chat,env,timers,_,_,base=setup(false,nil,false,false,true,locale)
 c:AddBlackWord('spam')
 assert(c:ShowUI('log'))
 local search=widget(env,nil,260)
 local bar=search.parent
 local status,hint
 for _,label in ipairs(env.labels) do
  if label.parent==bar and label:GetWidth()==292 then status=label end
 end
 for _,w in ipairs(env.widgets) do
  if w.parent==bar and w:GetWidth()==292 then hint=w end
 end
 assert(status and hint and status._point[1]=='RIGHT' and status.wrap==false)
 local function check(expected)
  assert(status:GetText()==expected,locale..' got '..status:GetText()..' expected '..expected)
 end
 local function fill()
  for i=1,94 do assert(chat('CHAT_MSG_SAY',i<=12 and 'spam needle' or 'spam',490+i)) end
  timers[#timers]()
 end
 local function seed()
  for i=1,490 do assert(chat('CHAT_MSG_SAY','{rt1}{rt2}',i)) end
  fill()
 end
 local function filter(text)
  search:SetText(text)
  search:GetScript('OnTextChanged')(search,true)
 end
 return {c=c,chat=chat,env=env,timers=timers,L=base.locales[locale],page=bar.parent,
  hint=hint,check=check,seed=seed,filter=filter,fill=fill}
end

test('A1 A2 live log status stays fixed across capacity, category and search changes',function()
 for locale,text in pairs(logStatusText) do
  local t=logStatusFixture(locale)
  t.check(text[1])
  assert(t.chat('CHAT_MSG_SAY','{rt1}{rt2}',1))
  t.timers[#t.timers]()
  assert(#t.c.blockedHistory==1)
  t.check(text[1])
  for i=2,490 do assert(t.chat('CHAT_MSG_SAY','{rt1}{rt2}',i)) end
  t.fill()
  t.check(text[1])
  local function label(value)
   for _,v in ipairs(t.env.labels) do if v:GetText()==value then return v end end
   error('missing label '..value)
  end
  label(string.format(t.L.SessionBlockedBadge,'584'))
  label('500')
  local all=widget(t.env,t.L.FilterAll..'(500)',72)
  local kw=clickWidget(t.env,t.L.LogCatKeyword..'(94)',98)
  assert(kw._active)
  t.check(text[1])
  for _,case in ipairs({{'needle',12},{'absent',0},{'',94}}) do
   t.filter(case[1])
   local entries=t.c:GetFilteredHistory('keyword',case[1])
   assert(#entries==case[2])
   assert(label(t.L.NoSearchMatches):IsShown()==(case[2]==0))
   assert(all.label:GetText()==t.L.FilterAll..'(500)' and kw.label:GetText()==t.L.LogCatKeyword..'(94)')
   t.check(text[1])
  end
 end
end)

test('A3 A4 restricted count is independent of filtered and retained sizes',function()
 for locale,text in pairs(logStatusText) do
  local t=logStatusFixture(locale)
  t.seed()
  clickWidget(t.env,t.L.LogCatKeyword..'(94)',98)
  t.filter('needle')
  assert(#t.c:GetFilteredHistory('keyword','needle')==12 and #t.c.blockedHistory==500)
  local function lock(value)
   t.env.C_ChatInfo={InChatMessagingLockdown=function() return value end}
   t.page:GetScript('OnUpdate')(t.page,1)
  end
  lock(true)
  t.check(string.format(text[2],0))
  assert(t.hint:IsShown())
  lock(false)
  t.check(text[1])
  assert(not t.hint:IsShown())
  for i=1,3 do assert(not t.chat('CHAT_MSG_SAY',{secret=true},584+i)) end
  t.timers[#t.timers]()
  t.check(string.format(text[2],3))
  lock(true)
  lock(false)
  t.check(string.format(text[2],3))
  local tip={}
  function tip:SetOwner(owner) self.owner=owner end
  function tip:SetText(value) self.text=value end
  function tip:Show() self.visible=true end
  function tip:Hide() self.visible=false end
  t.env.GameTooltip=tip
  t.hint:GetScript('OnEnter')(t.hint)
  assert(t.hint:IsShown() and tip.visible and tip.owner==t.hint and tip.text==t.L.SecretHelp)
  t.hint:GetScript('OnLeave')(t.hint)
  assert(not tip.visible)
 end
end)

test('A5 disabling a word takes precedence and clearing logs preserves session totals',function()
 for locale,text in pairs(logStatusText) do
  local t=logStatusFixture(locale)
  assert(t.chat('CHAT_MSG_SAY','spam',1))
  t.timers[#t.timers]()
  clickWidget(t.env,t.L.DisableWord,82)
  assert(t.c.db.blackWordList.SPAM.disabled)
  t.check(string.format(t.L.WordDisabled,'SPAM'))
  assert(t.chat('CHAT_MSG_SAY','{rt1}{rt2}',2))
  t.timers[#t.timers]()
  t.check(text[1])
  clickWidget(t.env,t.L.ClearHistory,76)
  clickWidget(t.env,t.L.Confirm,92)
  t.check(text[1])
  assert(#t.c.blockedHistory==0 and t.c.sessionBlockedCount==2)
  assert(widget(t.env,t.L.FilterAll..'(0)',72))
 end
end)

test('lockdown status handles unavailable, restricted and failing APIs',function()
 local c,chat,env=setup()
 local s={secret=true}
 assert(not c:GetGeneralStats().chatLockedDown)
 env.C_ChatInfo={InChatMessagingLockdown=function() return s end}
 assert(not c:GetGeneralStats().chatLockedDown)
 env.C_ChatInfo.InChatMessagingLockdown=function() error('unavailable') end
 assert(not c:GetGeneralStats().chatLockedDown)
 env.C_ChatInfo.InChatMessagingLockdown=function() return true end
 assert(c:GetGeneralStats().chatLockedDown)
 chat('CHAT_MSG_CHANNEL',s,1)
 assert(c:ShowUI('log'))
 for _,v in ipairs(env.labels) do if (v:GetText() or ''):find('受限跳过 1') then return end end
 error('missing restriction status')
end)

test('public channels follow instance settings and original windows',function()
 local c,chat,env,_,out,fire=setup()
 local kind='party'
 local removed,added={},{}
 env.GetInstanceInfo=function() return 'zone',kind end
 env.NUM_CHAT_WINDOWS=2
 env.ChatFrame1={id=1}
 env.ChatFrame2={id=2}
 local windows={{'4. 大脚世界频道',1,'Private',2,'Trade',3},{'Trade',1,'綜合',2,{secret=true}}}
 env.GetChatWindowChannels=function(i) return unpack(windows[i]) end
 env.ChatFrame_RemoveChannel=function(frame,name)
  local list=windows[frame.id]
  for i,value in ipairs(list) do
   if value==name then table.remove(list,i); removed[frame.id..name]=true; return end
  end
 end
 env.ChatFrame_AddChannel=function(frame,name)
  assert(removed[frame.id..name])
  table.insert(windows[frame.id],name)
  added[#added+1]=frame.id..name
 end
 fire('PLAYER_ENTERING_WORLD')
 assert(not c.db.hidePublicInDungeon and not c.db.hidePublicInBattleground and not next(removed))
 c:SetSetting('hidePublicInDungeon',true)
 local saved=c.db.instanceHiddenChannels
 assert(#saved==4 and not removed['1Private'])
 local n=#out
 fire('ZONE_CHANGED_NEW_AREA')
 assert(#saved==4 and #out==n)
 local nextID=100
 local function check(base,channel)
  nextID=nextID+1
  return env.filters.CHAT_MSG_CHANNEL({},'CHAT_MSG_CHANNEL','text','Other','Common','',channel,'',0,0,base,0,nextID,'g')
 end
 assert(check('World','') and check('','LFG') and check({secret=true},''))
 assert(not check('Private','Private'))
 for i,event in ipairs({'PARTY','RAID','INSTANCE_CHAT','GUILD','WHISPER','SAY','YELL'}) do
  local e='CHAT_MSG_'..event
  if env.filters[e] then assert(not chat(e,'message '..event,i,'guid'..i,'Other'..i),e) end
 end
 c:SetPaused(true)
 assert(#added==4 and #saved==0 and not check('Trade',''))
 c:SetPaused(false)
 assert(#saved==4)
 kind='raid'
 fire('PLAYER_ENTERING_WORLD')
 assert(#saved==4)
 kind='pvp'
 fire('ZONE_CHANGED_NEW_AREA')
 assert(#saved==0 and #added==8)
 c:SetSetting('hidePublicInBattleground',true)
 assert(#saved==4)
 c:SetSetting('hidePublicInBattleground',false)
 assert(#saved==0)
 c:SetSetting('hidePublicInBattleground',true)
 fire('PLAYER_LOGOUT')
 assert(#saved==0 and #added==16)
end)

test('saved subscriptions survive failed restores and retry outdoors',function()
 local c,_,env,_,_,fire=setup(false,{hidePublicInDungeon=1,instanceHiddenChannels={
  {frame=2,channel='General'},{frame=2,channel='General'},false,{frame=0,channel='X'},{frame=1,channel=''}}})
 local saved=c.db.instanceHiddenChannels
 assert(not c.db.hidePublicInDungeon and #saved==1)
 env.AddChatWindowChannel=function() return false end
 fire('PLAYER_ENTERING_WORLD')
 assert(#saved==1)
 env.AddChatWindowChannel=function(index,name) assert(index==2 and name=='General'); return true end
 fire('PLAYER_ENTERING_WORLD')
 assert(#saved==0)
 env.NUM_CHAT_WINDOWS=2
 env.GetInstanceInfo=function() error('missing') end
 env.IsInInstance=function() return true,'party' end
 local channel='LookingForGroup'
 env.GetChatWindowChannels=function(index) if index==2 then return channel end end
 env.RemoveChatWindowChannel=function(i,name) assert(i==2 and name==channel); channel=nil end
 c:SetSetting('hidePublicInDungeon',true)
 assert(#saved==1)
 env.IsInInstance=function() return true,'arena' end
 env.AddChatWindowChannel=function(i,name) assert(i==2 and name=='LookingForGroup'); channel=name end
 fire('ZONE_CHANGED_NEW_AREA')
 assert(#saved==0 and not c.instancePublicHidden)
end)

local function channelScenario()
 local c,_,env,_,_,fire,base=setup()
 local state={kind='pvp',names={'综合','4. 大脚世界频道','交易'},ready={},jobs={},notes={},calls=0}
 env.GetInstanceInfo=function() return 'zone',state.kind end
 env.GetChatWindowChannels=function() return unpack(state.names) end
 env.ChatFrame_RemoveChannel=function(_,name)
  for i,v in ipairs(state.names) do if v==name then table.remove(state.names,i); return end end
 end
 env.ChatFrame_AddChannel=function(_,name)
  state.calls=state.calls+1
  if state.ready[name] then table.insert(state.names,name) end
 end
 env.C_Timer.After=function(delay,fn) state.jobs[delay]=fn end
 env.print=function(_,msg) table.insert(state.notes,msg) end
 c:SetSetting('hidePublicInBattleground',true)
 state.saved=c.db.instanceHiddenChannels
 assert(#state.saved==3 and #state.names==0)
 state.L=base.locales.zhCN
 function state:leave()
  self.kind='none'
  fire('PLAYER_ENTERING_WORLD')
 end
 return state,env,fire,c
end

test('nil add keeps pending channels until both notice events complete the restore',function()
 local s,env,fire,c=channelScenario()
 local refreshed=0
 c.OnInstanceChannelsChanged=function() refreshed=refreshed+1 end
 s:leave()
 assert(#s.saved==3 and #s.names==0 and s.notes[2]==s.L.ChannelsPending)
 s.ready['综合'],s.ready['4. 大脚世界频道']=true,true
 fire('CHAT_MSG_CHANNEL_NOTICE')
 assert(#s.names==2 and #s.saved==1 and s.saved[1].channel=='交易' and #s.notes==2)
 s.ready['交易']=true
 fire('CHANNEL_UI_UPDATE')
 assert(#s.names==3 and #s.saved==0 and s.notes[3]==s.L.ChannelsRestored and refreshed==3)
 local calls=s.calls
 fire('CHANNEL_UI_UPDATE')
 fire('CHAT_MSG_CHANNEL_NOTICE')
 s.jobs[1.5](); s.jobs[4]()
 assert(#s.notes==3 and s.calls==calls and refreshed==3)
end)

test('returning to a city completes pending trade restore before the notice',function()
 local s,_,fire=channelScenario()
 s.ready['综合'],s.ready['4. 大脚世界频道']=true,true
 s:leave()
 assert(#s.saved==1 and s.notes[2]==s.L.ChannelsPending)
 s.ready['交易']=true
 fire('ZONE_CHANGED_NEW_AREA')
 fire('CHAT_MSG_CHANNEL_NOTICE')
 fire('ZONE_CHANGED_NEW_AREA')
 assert(#s.saved==0 and #s.notes==3 and s.notes[3]==s.L.ChannelsRestored)
end)

test('first and second timed retries restore without channel events',function()
 local s=channelScenario()
 s:leave()
 s.ready['综合']=true
 s.jobs[1.5]()
 assert(#s.saved==2 and #s.names==1 and #s.notes==2)
 s.ready['交易'],s.ready['4. 大脚世界频道']=true,true
 s.jobs[4]()
 assert(#s.saved==0 and #s.names==3 and s.notes[3]==s.L.ChannelsRestored)
end)

test('battle re-entry invalidates previous delayed callbacks across later exits',function()
 local s,env,fire=channelScenario()
 s:leave()
 local old=s.jobs
 s.jobs={}
 s.kind='pvp'
 fire('PLAYER_ENTERING_WORLD')
 local calls=s.calls
 old[1.5](); fire('CHANNEL_UI_UPDATE')
 assert(s.calls==calls and #s.saved==3)
 s:leave()
 calls=s.calls
 old[4]()
 assert(s.calls==calls)
 s.ready['交易']=true
 s.jobs[1.5]()
 assert(#s.saved==2)
end)

test('window state takes priority over wrapper results and numbered names',function()
 local s,env,fire=channelScenario()
 s.names={'3. 综合','大脚世界频道','交易'}
 s:leave()
 assert(s.calls==0 and #s.saved==0)
 local c,_,e,_,_,event=setup(false,{instanceHiddenChannels={{frame=1,channel='4. WORLD'}}})
 e.GetChatWindowChannels=function() return 2,'world' end
 event('CHANNEL_UI_UPDATE')
 assert(#c.db.instanceHiddenChannels==0)
end)

test('frame method, utility and raw fallback follow actual state in order',function()
 for depth=1,4 do
  local c,_,env,_,_,fire=setup()
  local current,calls='Trade',{}
  env.GetInstanceInfo=function() return 'zone','party' end
  env.GetChatWindowChannels=function() return current end
  env.ChatFrameUtil={}
  local function handler(level,adding)
   return function(target,name)
    assert(target==(level==4 and 1 or env.ChatFrame1) and name=='Trade')
    calls[#calls+1]=level
    if level<depth then
     if level==1 then error('wrapper unavailable') end
     return true
    end
    if adding then current='2. TRADE' else current=nil end
    fire('CHANNEL_UI_UPDATE')
   end
  end
  for _,method in ipairs({'AddChannel','RemoveChannel'}) do
   local adding=method=='AddChannel'
   env['ChatFrame_'..method]=handler(1,adding)
   env.ChatFrame1[method]=handler(2,adding)
   env.ChatFrameUtil[method]=handler(3,adding)
   env[adding and 'AddChatWindowChannel' or 'RemoveChatWindowChannel']=handler(4,adding)
  end
  c:SetSetting('hidePublicInDungeon',true)
  assert(not current and #c.db.instanceHiddenChannels==1 and #calls==depth)
  c:SetSetting('hidePublicInDungeon',false)
  assert(current=='2. TRADE' and #c.db.instanceHiddenChannels==0 and #calls==depth*2)
  for i,v in ipairs(calls) do assert(v==(i-1)%depth+1) end
 end
end)

test('without readback only explicit raw restore success clears pending entries',function()
 local c,_,env,_,_,fire=setup(false,{instanceHiddenChannels={{frame=1,channel='Trade'}}})
 env.ChatFrame_AddChannel=function() return true end
 env.AddChatWindowChannel=function() end
 fire('CHANNEL_UI_UPDATE')
 assert(#c.db.instanceHiddenChannels==1)
 env.AddChatWindowChannel=function() return true end
 env.GetChatWindowChannels=function() error('not ready') end
 fire('CHANNEL_UI_UPDATE')
 assert(#c.db.instanceHiddenChannels==1)
 env.GetChatWindowChannels=nil
 fire('CHANNEL_UI_UPDATE')
 assert(#c.db.instanceHiddenChannels==0)
end)

test('combo edits, full-width delimiter, disabled import and log actions',function()
 local c,chat=setup()
 local ok,k=c:AddBlackWord('单15 ＆ 双25 & 单15',false,true)
 assert(ok and k=='单15&双25' and c.db.blackWordList[k].combo and not c.db.blackWordList[k].lesser)
 assert(not c:AddBlackWord('a&A') and not c:AddBlackWord('a&&b'))
 assert(c:TestMessage('双25，单15').blocked and not c:TestMessage('单15').blocked)
 assert(chat('CHAT_MSG_SAY','双25 单15',1))
 local log=c.blockedHistory[1]
 assert(log.reasonType=='keyword' and log.reason:find('组合') and c:GetEntryActionableKeywords(log)[1]==k)
 c:SetBlackWordEnabled(k,false)
 local data=c:ExportBlackWords()
 c:ClearBlackWords()
 assert(c:ImportBlackWords(data))
 assert(c.db.blackWordList[k].combo and c.db.blackWordList[k].disabled)
 assert(c:UpdateBlackWord(k,'alpha',false,true))
 assert(c.db.blackWordList.ALPHA.lesser and not c.db.blackWordList.ALPHA.combo)
 assert(c:UpdateBlackWord('ALPHA','A&B',true,false))
 assert(c.db.blackWordList['A&B'].regex and not c.db.blackWordList['A&B'].combo)
end)

test('Unicode ornaments, invisible controls, word and numeric boundaries',function()
 local c=setup()
 c:AddBlackWord('FM')
 c:AddBlackWord('15敏')
 c:AddBlackWord('鞋8')
 for _,msg in ipairs({'FM','F M','ＦＭ','ⓕⓜ','𝐅𝐌','F́M','F️M','F⠀M','FㅤM','F󠄀M','F丿M','⑮敏','鞋⑧'}) do
  assert(c:TestMessage(msg).blocked,msg)
 end
 for _,msg in ipairs({'LFM','FMS','115敏','鞋80'}) do assert(not c:TestMessage(msg).blocked,msg) end
end)

test('repeat guards prices, group numbers, item IDs and short texts',function()
 local c,chat,_,_,_,_,base=setup()
 local rules=base.SmartRules
 local function entry(msg)
  local _,line=rules.Normalize(msg)
  return rules.Entry(line,msg)
 end
 local function compare(a,b,expected)
  local result,extra=rules.Compare(entry(a),entry(b))
  assert(result==expected and extra==nil,a..' '..b)
 end
 compare('卖水1.5G','卖水1.6G',false)
 compare('收水1.5','收水15',false)
 compare('4=1','4=2',false)
 compare('来1','来2',false)
 compare('一二三四五六七八九十组队来1','一二三四五六七八九十组队来2',false)
 compare('|Hitem:15:0|h[剑]|h','|Hitem:16:0|h[剑]|h',false)
 compare('来T','来奶',false)
 compare('abcdefghij','abcdefghijxyz',true)
 compare('abcdefghij手工随缘9999','abcdefghij手工随缘8888',true)
 compare('abcdefghij123','abcdefghij456',true)
 compare('abcdefghijklmno','abcdefXhijklmno',true)
 compare('abcdefghijklmno','abcdefXXijklmno',false)
 assert(c.sessionBlockedCount==0 and not chat('CHAT_MSG_SAY','abcdefghij',1))
end)

test('live repeat guards identical labels and differing prices',function()
 local c,chat,env=repeatSetup()
 for i,msg in ipairs({'|Hitem:1|h[剑]|h','|Hitem:2|h[剑]|h','卖水1.5','卖水15'}) do
  env.now=100+i
  assert(not chat('CHAT_MSG_SAY',msg,i))
 end
 assert(chat('CHAT_MSG_SAY','|Hitem:1|h[剑]|h',5))
end)

test('battle reports preserve numeric separators and cooldown never slides',function()
 local c,chat,env,_,_,fire,b=setup()
 c.db.channelMatrix.instance["repeat"]=true
 c.db.enableRepeat=true
 env.GetInstanceInfo=function() return 'BG','pvp' end
 fire('PLAYER_ENTERING_WORLD')
 local e='CHAT_MSG_INSTANCE_CHAT'
 assert(not chat(e,'守冰血！守冰血！守冰血！',1))
 env.now=109
 assert(chat(e,'守冰血',2))
 assert(not chat(e,'守冰血',3,nil,'Next'))
 env.now=110
 assert(not chat(e,'守冰血',4))
 for i,msg in ipairs({'+2','-2','1/2','12','1.2','1:2'}) do assert(not chat(e,msg,i+10),msg) end
 assert(chat(e,'+2',25))
 fire('PLAYER_ENTERING_WORLD')
 assert(not chat(e,'+2',26))
 assert(b.SmartRules.BattleKey('|Hitem:1|h[X]|h')~=b.SmartRules.BattleKey('|Hitem:2|h[X]|h'))
end)

test('KMP partial tails and symbol compression leave escape tokens intact',function()
 local c,chat=setup()
 assert(c:TestMessage('abcdefabcdefabc').rewritten=='abcdef')
 assert(c:TestMessage('MｍM ＋++ 〜~～').rewritten=='M ＋ 〜')
 for _,token in ipairs({'|Hitem:3|h[MMM]|h','|T+++|t','|A~~~|a','|Kmmm|k'}) do
  assert(c:TestMessage('+++'..token..'~~~').rewritten=='+'..token..'~')
 end
 for i,e in ipairs({'WHISPER','PARTY','RAID','INSTANCE_CHAT'}) do
  assert(not select(2,chat('CHAT_MSG_'..e,'+++',i)))
 end
end)

test('emote sender name and NPC exclusions',function()
 local c,chat=setup()
 c:AddBlackWord('Other')
 assert(not chat('CHAT_MSG_TEXT_EMOTE','Other waves',1))
 assert(not chat('CHAT_MSG_EMOTE','Other',2,'Creature-1'))
 assert(chat('CHAT_MSG_TEXT_EMOTE','Other waves at Other',3))
end)

test('manual block precedes allow channels and words, including hidden subscriptions',function()
 local c,_,env,_,_,fire=setup()
 env.GetInstanceInfo=function() return 'raid','raid' end
 local channel='World'
 env.GetChatWindowChannels=function() return channel end
 env.RemoveChatWindowChannel=function() channel=nil end
 env.AddChatWindowChannel=function(_,name) channel=name end
 c:SetSetting('hidePublicInDungeon',true)
 assert(#c.db.instanceHiddenChannels==1)
 c:SetAllowChannelsFromText('4. World；Test')
 assert(c:IsChannelAllowed('1. WORLD') and #c.db.instanceHiddenChannels==0)
 c:SetAllowWordsFromText('okay,Hello；hello')
 assert(c:GetAllowWordCount()==2)
 c:AddBlackWord('spam')
 local function send(msg,channel,id)
  return env.filters.CHAT_MSG_CHANNEL({},'CHAT_MSG_CHANNEL',msg,'Other','Common','','','',0,0,channel,0,id,'Player-X')
 end
 assert(not send('spam','World',1) and not send('spam okay','Test2',2))
 assert(not c:TestMessage('hello spam').blocked)
 c:AddManualBlockedPlayer('Other')
 assert(send('spam okay','World',3) and c.blockedHistory[1].reasonType=='manualPlayer')
end)

test('localized titles, minimap feedback and footer geometry',function()
 for locale,name in pairs({enUS='EnhancedChatFilter Forever',zhCN='拯救世界频道 (ECF)',zhTW='拯救世界頻道 (ECF)'}) do
  local c,_,env=setup(false,nil,false,false,true,locale)
  assert(c:GetDisplayName()==name)
  local gray
  c.minimapIcon.GetMinimapButton=function() return {icon={SetDesaturated=function(_,v) gray=v end}} end
  env.broker.OnClick(nil,'RightButton')
  assert(c:IsPaused() and gray and env.broker.text:find(name,1,true))
  c:SetPaused(false)
  assert(gray==false)
  if locale=='enUS' then
   c:ShowUI('keywords')
   local allow=clickWidget(env,'Allow (0)',108)
   assert(allow._point[2]==-12)
   assert(widget(env,nil,452))
   local sample=widget(env,nil,460)
   assert(sample._point[1]=='RIGHT' and sample._point[4]==-12)
   c:ShowUI('general')
   for i,label in ipairs({'Leave unchanged','Hide in cities','Hide everywhere'}) do
    local pill=widget(env,label,166)
    assert(pill._point[2]==14+(i-1)*174)
   end
  end
 end
end)

test('Chinese learning labels and preset types match the selected language',function()
 for locale,labels in pairs({
  zhCN={'最严格','较严格','适中','较宽松','最宽松'},
  zhTW={'最嚴格','較嚴格','適中','較寬鬆','最寬鬆'},
 }) do
  local c,_,_,_,_,_,base=setup(false,nil,false,false,true,locale)
  for i,label in ipairs(labels) do assert(base.locales[locale]['LearnLevel'..i]==label) end
  local tw=locale=='zhTW'
  local job=tw and '打工滿' or '打工满'
  local gear=tw and '裝等提升' or '装等提升'
  assert(c:ImportKeywordPresets()==65)
  local words=c.db.blackWordList
  assert(not words[job].lesser and not words[job].regex and c:TestMessage(job).blocked)
  for _,key in ipairs({'佬哥','真人',gear}) do
   assert(words[key].lesser and not words[key].regex and not c:TestMessage(key).blocked)
  end
  assert(c:TestMessage('佬哥真人'..gear).blocked)
  assert(not words['十年老牌'] and not words['小姐姐相伴'])
  assert(c:ImportKeywordPresets({'guild'})==10)
  for _,key in ipairs({'十年老牌','小姐姐相伴'}) do
   assert(not words[key].lesser and not words[key].regex and c:TestMessage(key).blocked)
  end
 end
end)

test('Chinese preset counts, combo badges and water price boundaries',function()
 for locale,word in pairs({zhCN='卖水',zhTW='賣水'}) do
  local c,chat=setup(false,nil,false,false,true,locale)
  assert(not c:TestMessage(word..'1G').blocked)
  local sizes={22,10,33,10}
  local packs=c:GetKeywordPresets()
  assert(#packs==4)
  for i,pack in ipairs(packs) do
   assert(#(pack.normal or {})+#(pack.lesser or {})+#(pack.regex or {})==sizes[i])
  end
  assert(c:ImportKeywordPresets()==65)
  local list=c:GetBlackWordEntries('normal','&')
  assert(#list==6)
  for _,v in ipairs(list) do assert(v.combo) end
  for i,price in ipairs({'1G','①金','11G','21金'}) do
   local msg=word..price
   local expected=i<=2
   assert(c:TestMessage(msg).blocked==expected,msg)
   assert((not not chat('CHAT_MSG_SAY',msg,i,nil,'Seller'..i))==expected,msg)
  end
 end
end)

test('low level defaults, migration, translated rows and saved toggle',function()
 for locale,title in pairs({zhCN='屏蔽1-10级小号发言',zhTW='封鎖1-10級分身發言',enUS='Filter levels 1–10'}) do
  local c,chat,env,_,_,_,base=setup(false,nil,false,false,true,locale)
  assert(c.db.enableLowLevelFilter and c:ShowUI('general'))
  local labels=base.locales[locale]
  local row,dnd,symbol
  for _,v in ipairs(env.labels) do
   if v:GetText()==title then row=v.parent end
   if v:GetText()==labels.DND then dnd=v.parent end
   if v:GetText()==labels.Symbols then symbol=v.parent end
  end
  assert(row and row.subFS:GetText()==labels.LowLevelHint and labels.LowLevelTooltip~='')
  assert(dnd._point[3]>row._point[3] and row._point[3]>symbol._point[3])
  local stats=c:GetGeneralStats()
  assert(stats.totalFilters==20)
  local top=symbol._point[3]
  row.subFS.measuredHeight=26
  c:OnConfigChanged()
  assert(row:GetHeight()==56 and symbol._point[3]==top-16)
  env.level=10
  assert(chat('CHAT_MSG_SAY','hello',1) and c.blockedHistory[1].reason==labels.ReasonLowLevel)
  row:GetScript('OnClick')(row)
  assert(not c.db.enableLowLevelFilter and c:GetGeneralStats().enabledFilters==stats.enabledFilters-1)
  assert(not chat('CHAT_MSG_SAY','hello',2) and env.infoCalls==1)
  local copy=setup(false,c.db)
  assert(copy.db.enableLowLevelFilter==false and copy.db.bubbleMode=='city')
 end
 for _,value in ipairs({1,'false',{},true}) do
  local c=setup(false,{enableLowLevelFilter=value,bubbleCityMigrated=true,bubbleMode='all'})
  assert(c.db.enableLowLevelFilter==true and c.db.bubbleMode=='all')
 end
 assert(setup(false,{enableRepeat=false}).db.enableLowLevelFilter==true)
end)

test('low level exact boundaries, one lookup per line and no cache across levels',function()
 for _,event in ipairs({'CHAT_MSG_CHANNEL','CHAT_MSG_SAY','CHAT_MSG_YELL'}) do
  local c,chat,env,_,_,fire,base=setup()
  local observed=0
  base.Learner.Observe=function() observed=observed+1 end
  c.db.enableAggressive=true
  for i,level in ipairs({1,9,10}) do
   env.level=level
   for window=1,2 do assert(chat(event,'same text',i)) end
   local e=c.blockedHistory[1]
   assert(e.reasonType=='lowLevel' and e.msg=='same text' and e.event==event and e.class=='WARRIOR')
   assert(e.reason=='[发言者等级为 1–10 级]' and c:InferReasonCategory(e)=='other')
   assert(env.infoCalls==i and c.sessionBlockedCount==i and #c.blockedHistory==i and observed==0)
  end
  env.level=11
  assert(not chat(event,'same text',4) and env.infoCalls==4 and observed==1)
  fire('PLAYER_LOGOUT')
  assert(not next(c.db.blockedPlayers.Realm) and not next(c.db.blockedMsgs.Realm))
 end
 local c,chat,env=setup()
 c.db.enableCrossRepeat=true
 env.level=10
 assert(chat('CHAT_MSG_CHANNEL','cross player duplicate',1))
 env.level=11
 assert(not chat('CHAT_MSG_CHANNEL','cross player duplicate',2,'Player-next','Next'))
end)

test('low level missing, malformed and restricted data fall through to content rules',function()
 for _,v in ipairs({'absent','throws','seven',{secret=true},'10',0,-1,2.5,11,0/0,math.huge,false}) do
  local c,chat,env=setup(false,nil,false,false,false,nil,nil,nil,v=='absent')
  env.level=v
  c:AddBlackWord('spam')
  assert(not chat('CHAT_MSG_SAY','ordinary',1))
  assert(chat('CHAT_MSG_SAY','spam',2) and c.blockedHistory[1].reasonType=='keyword')
  assert(env.infoCalls==(v=='absent' and 0 or 2) and c.filterErrorCount==0)
 end
 local c,_,env=setup()
 env.level=1
 c.db.enableBurstFilter=false -- Three GUID cases share a sender and timestamp.
 local function send(id,guid)
  return env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY','test '..id,'Other','Common','','','',0,0,'',0,id,guid)
 end
 assert(not send(1,nil) and not send(2,'Creature-1') and not send(3,{secret=true}))
 assert(env.infoCalls==0 and c.filterErrorCount==0)
end)

test('low level exclusions avoid querying player info',function()
 local c,chat,env=setup()
 env.level=1
 env.UnitGUID=function() return 'Player-self' end
 c.db.exemptions={friends=false,guild=false,group=false}
 c.db.enableBurstFilter=false
 c.db.enableRepeat=false
 c.db.enableCrossRepeat=false
 for i,event in ipairs({'WHISPER','EMOTE','TEXT_EMOTE','PARTY','PARTY_LEADER','RAID','RAID_LEADER','RAID_WARNING','INSTANCE_CHAT','INSTANCE_CHAT_LEADER'}) do
  assert(not chat('CHAT_MSG_'..event,'other '..i,i),event)
 end
 for i,guid in ipairs({'Player-friend','Player-group','Player-guild','Player-self'}) do
  assert(not chat('CHAT_MSG_SAY','trusted '..i,20+i,guid))
 end
 assert(not chat('CHAT_MSG_SAY','mine',31,nil,'Self'))
 assert(not chat('CHAT_MSG_SAY','empty',32,nil,''))
 assert(not chat('CHAT_MSG_SAY','unknown',33,nil,{secret=true}))
 assert(not chat('CHAT_MSG_SAY',{secret=true},34))
 for i,flag in ipairs({'GM','DEV'}) do
  assert(not env.filters.CHAT_MSG_YELL({},'CHAT_MSG_YELL','hello','Other','Common','','',flag,0,0,'',0,40+i,'Player-x'))
 end
 c:SetAllowChannelsFromText('World')
 assert(not env.filters.CHAT_MSG_CHANNEL({},'CHAT_MSG_CHANNEL','ok','Other','Common','','','',0,0,'World',0,51,'Player-x'))
 c:SetAllowWordsFromText('allowed')
 assert(not chat('CHAT_MSG_SAY','allowed',52))
 c:SetSetting('enableLowLevelFilter',false)
 assert(not chat('CHAT_MSG_SAY','ordinary',53))
 assert(env.infoCalls==0 and c.filterErrorCount==0)
end)

test('manual and language reasons precede level while level precedes content',function()
 local c,chat,env=setup()
 env.level=1
 c:AddBlackWord('spam')
 c:AddManualBlockedPlayer('Other')
 assert(chat('CHAT_MSG_CHANNEL','spam',1) and c.blockedHistory[1].reasonType=='manualPlayer')
 c.db.enableLanguage=true
 assert(env.filters.CHAT_MSG_SAY({},'CHAT_MSG_SAY','spam','Next','Unknown','','','',0,0,'',0,2,'Player-next'))
 assert(c.blockedHistory[1].reasonType=='language')
 c.db.enableLanguage=false
 assert(chat('CHAT_MSG_SAY','spam',3,'Player-next','Next') and c.blockedHistory[1].reasonType=='lowLevel')
 assert(env.infoCalls==3)
end)

test('L01 L02 low level history, search and single bracket pair in all locales',function()
 local reasons={zhCN='[发言者等级为 1–10 级]',zhTW='[發言者等級為 1–10 級]',enUS='[Sender is level 1–10]'}
 for locale,expected in pairs(reasons) do
  local c,chat,env,_,_,_,base=setup(false,nil,false,false,true,locale)
  env.level=10
  assert(chat('CHAT_MSG_SAY','hello',1))
  local entry=c.blockedHistory[1]
  assert(entry.reason==expected,locale..' '..entry.reason)
  assert(entry.reasonType=='lowLevel' and c:InferReasonCategory(entry)=='other')
  local text=c:FormatBlockedEntry(entry,env.now)
  assert(text:find(expected,1,true) and not text:find('['..expected..']',1,true))
  local found=c:GetFilteredHistory('other',expected:sub(2,-2))
  assert(#found==1 and found[1]==entry)
  env.level=11
  c:AddBlackWord('alpha')
  assert(chat('CHAT_MSG_SAY','alpha',2))
  local hit=c.blockedHistory[1]
  assert(hit.reason==string.format(base.locales[locale].ReasonKeywordFmt,'ALPHA'))
  assert(c:GetEntryActionableKeywords(hit)[1]=='ALPHA')
  c:SetBlackWordEnabled('ALPHA',false)
  assert(#c:GetEntryActionableKeywords(hit)==0)
 end
end)

local function keywordFeedback(locale)
 local c,_,env,_,_,_,base=setup(false,nil,false,false,true,locale or 'zhCN')
 local labels=base.locales[base.locale]
 local jobs,after={},env.C_Timer.After
 env.C_Timer.After=function(delay,callback)
  if delay==3 or delay==5 then jobs[#jobs+1]={seconds=delay,run=callback}
  else after(delay,callback) end
 end
 assert(c:ShowUI('keywords'))
 local status
 for _,label in ipairs(env.labels) do
  if label:GetText()==labels.KeywordAddDefaultHint then status=label; break end
 end
 assert(status and status.rgba)
 local page=status.parent.parent
 local input=widget(env,nil,314)
 local colors={muted=status.rgba,success={0.32,0.82,0.48,1},danger={0.88,0.30,0.30,1},accent={0.88,0.72,0.32,1}}
 local function check(text,color)
  assert(status:GetText()==text,tostring(status:GetText())..' expected '..text)
  for i=1,4 do assert(status.rgba[i]==colors[color][i],color) end
 end
 local function submit(text,click)
  input:SetText(text)
  if click then clickWidget(env,labels.Add,70) else input:GetScript('OnEnterPressed')(input) end
 end
 local function row(key)
  for _,w in ipairs(env.widgets) do
   if w.editBtn and w._item and w._item.key==key then return w end
  end
  error('missing keyword '..key)
 end
 local function action(key,button)
  local btn=row(key)[button]
  btn:GetScript('OnClick')(btn)
 end
 local function expire(seconds,key)
  local job=jobs[#jobs]
  assert(job and job.seconds==seconds,'expected '..seconds..' second feedback timer')
  job.run()
  if key then check(string.format(labels.KeywordEditing,key),'accent')
  else check(labels.KeywordAddDefaultHint,'muted') end
 end
 return {c=c,env=env,L=labels,page=page,input=input,jobs=jobs,check=check,submit=submit,action=action,expire=expire}
end

test('K01 add button, Enter and batch restore help and color after three seconds',function()
 local t=keywordFeedback()
 for i,text in ipairs({'alpha','beta','gamma,delta'}) do
  t.submit(text,i==1)
  t.check(string.format(t.L.BatchAddSuccess,i==3 and 2 or 1),'success')
  t.expire(3)
 end
 assert(t.c:TestMessage('alpha').blocked and t.c:GetGeneralStats().keywordCount==4)
end)

test('K02 K03 identical results do not share timers or change input state',function()
 local t=keywordFeedback()
 t.submit('alpha')
 t.submit('beta')
 assert(#t.jobs==2)
 t.input:SetText('next')
 t.input:SetFocus()
 local regex=clickWidget(t.env,t.L.Regex,64)
 t.jobs[1].run()
 t.check(string.format(t.L.BatchAddSuccess,1),'success')
 t.expire(3)
 assert(t.input:HasFocus() and t.input:GetText()=='next' and regex:GetChecked())
 assert(t.c:GetGeneralStats().keywordCount==2)
end)

test('K04 K05 editing persists through conflicts, cancel, Escape and corrected save',function()
 local t=keywordFeedback()
 t.submit('alpha,beta')
 t.action('ALPHA','editBtn')
 t.jobs[1].run()
 t.check(string.format(t.L.KeywordEditing,'ALPHA'),'accent')
 t.submit('beta')
 t.check(string.format(t.L.KeywordDuplicate,'BETA'),'danger')
 t.expire(5,'ALPHA')
 assert(t.input:GetText()=='beta' and t.input:GetWidth()==258)
 for _,mode in ipairs({'cancel','escape','save'}) do
  if mode~='cancel' then t.action('ALPHA','editBtn') end
  t.submit('beta')
  local stale=t.jobs[#t.jobs]
  assert(stale.seconds==5)
  if mode=='cancel' then clickWidget(t.env,t.L.Cancel,52)
  elseif mode=='escape' then t.input:GetScript('OnEscapePressed')(t.input)
  else t.submit('gamma') end
  stale.run()
  if mode=='save' then
   t.check(string.format(t.L.KeywordUpdated,'GAMMA'),'success')
   t.expire(3)
  else t.check(t.L.KeywordAddDefaultHint,'muted') end
 end
 assert(t.c.db.blackWordList.GAMMA and not t.c.db.blackWordList.ALPHA)
end)

test('K06 rejected, partial and empty input feedback',function()
 local t=keywordFeedback()
 t.submit('bad!')
 t.check(string.format(t.L.KeywordAddRejected,'bad!'),'danger')
 t.expire(5)
 assert(t.input:GetText()=='bad!')
 t.submit('alpha,bad!')
 t.check(string.format(t.L.KeywordAddPartial,1,1,'bad!'),'accent')
 t.expire(5)
 t.submit('')
 t.check(t.L.KeywordEmptyHint,'muted')
 t.expire(3)
 assert(t.c:GetGeneralStats().keywordCount==1)
end)

test('K07 reactivation and merging presets restore the same help label',function()
 local t=keywordFeedback()
 t.c:AddBlackWord('alpha')
 for i,text in ipairs({'alpha','alpha,bad!'}) do
  t.c:SetBlackWordEnabled('ALPHA',false)
  t.submit(text)
  t.check(string.format(t.L.KeywordRestored,1,1,i-1),i==1 and 'success' or 'accent')
  t.expire(i==1 and 3 or 5)
  assert(not t.c.db.blackWordList.ALPHA.disabled)
 end
 clickWidget(t.env,t.L.KeywordPresets,86)
 clickWidget(t.env,t.L.MergePresets,108)
 t.check(string.format(t.L.PresetResult,65,0),'success')
 t.expire(3)
 assert(t.c:GetGeneralStats().keywordCount==66)
end)

test('K08 delete another word, edit target, external removal and clear',function()
 local t=keywordFeedback()
 t.submit('alpha,beta,gamma,delta')
 t.action('ALPHA','editBtn')
 t.input:SetText('draft')
 t.action('BETA','delBtn')
 t.check(string.format(t.L.KeywordRemoved,'BETA'),'muted')
 t.expire(3,'ALPHA')
 assert(t.input:GetText()=='draft')
 t.action('ALPHA','delBtn')
 t.expire(3)
 t.action('GAMMA','editBtn')
 t.c:RemoveBlackWord('GAMMA')
 t.page:Refresh()
 t.check(t.L.KeywordAddDefaultHint,'muted')
 t.action('DELTA','editBtn')
 clickWidget(t.env,t.L.ClearUp,48)
 clickWidget(t.env,t.L.Confirm,92)
 t.check(t.L.KeywordsCleared,'muted')
 t.expire(3)
 assert(not next(t.c.db.blackWordList))
end)

test('K09 refresh preserves feedback, hide invalidates it and closes lazy modals',function()
 for _,locale in ipairs({'zhCN','zhTW'}) do
  local t=keywordFeedback(locale)
  t.submit('alpha')
  local old=t.jobs[1]
  t.page:Refresh()
  t.check(string.format(t.L.BatchAddSuccess,1),'success')
  clickWidget(t.env,t.L.KeywordPresets,86)
  local presets=widget(t.env,t.L.MergePresets,108).parent.parent
  assert(presets:IsShown())
  t.page:GetScript('OnHide')(t.page)
  assert(not presets:IsShown())
  t.check(t.L.KeywordAddDefaultHint,'muted')
  t.page:Refresh()
  t.submit('beta')
  old.run()
  t.check(string.format(t.L.BatchAddSuccess,1),'success')
  t.action('ALPHA','editBtn')
  t.submit('beta')
  clickWidget(t.env,string.format(t.L.AllowCount,0),92)
  local allow=widget(t.env,t.L.ClearUp,90).parent.parent
  assert(allow:IsShown())
  t.page:GetScript('OnHide')(t.page)
  assert(not allow:IsShown() and t.input:GetText()=='beta')
  t.check(string.format(t.L.KeywordEditing,'ALPHA'),'accent')
 end
end)

test('K10 no timer restores help immediately without losing the word',function()
 local t=keywordFeedback()
 t.env.C_Timer=nil
 t.submit('alpha')
 t.check(t.L.KeywordAddDefaultHint,'muted')
 assert(t.c:TestMessage('alpha').blocked)
end)

print(string.format('%d/%d passed',total-failures,total))
assert(failures==0,'regression failures')
