-- Shared, side-effect-free text rules and short-lived chat state.
local _, ecf = ...
local B, L, C = unpack(ecf)
local S, G = {}, {}
B.SmartRules, B.BubbleGuard = S, G
local char = "[%z\1-\127\194-\244][\128-\191]*"
local function chars(text)
	local out = {}
	for c in text:gmatch(char) do out[#out+1] = c end
	return out
end

function S.Map(c, code)
	if not code then return c end
	if code == 173 or code == 0x180E or code == 0x2800 or code == 0x3164 or code == 0x20E3
		or code >= 0x300 and code <= 0x36F or code >= 0x202A and code <= 0x202E
		or code >= 0x2060 and code <= 0x206F or code >= 0xFE00 and code <= 0xFE0F
		or code >= 0xE0100 and code <= 0xE01EF or ("丿灬゛･゜"):find(c,1,true) then return "" end
	if code >= 0x2460 and code <= 0x2473 then return tostring(code-0x245F) end
	if code >= 0x24B6 and code <= 0x24E9 then code = code-0x24B6
	elseif code >= 0x1D400 and code <= 0x1D6A3 then code = (code-0x1D400)%52
	elseif code >= 0x1D7CE and code <= 0x1D7FF then return tostring((code-0x1D7CE)%10)
	else return c end
	return string.char(code < 26 and 65+code or 97+code-26)
end

function S.Clean(text)
	return (B.utf8replace(text):gsub(B.RegexCharList,""):upper())
end

local comboCache = setmetatable({}, {__mode="v"})
local function MatchPlainTerm(term, line, spaced)
	if #term <= 3 and term:match("^%w+$") then
		local pattern = table.concat(chars(term:lower())," *")
		return spaced:find("%f[%w]"..pattern.."%f[%W]") ~= nil
	end
	if term:find("^%d") or term:find("%d$") then
		local pos = 1
		while true do
			local i,j = line:find(term,pos,true)
			if not i then return false end
			if not (term:find("^%d") and i>1 and line:sub(i-1,i-1):find("%d"))
				and not (term:find("%d$") and line:sub(j+1,j+1):find("%d")) then return true end
			pos = i+1
		end
	end
	return line:find(term,1,true) ~= nil
end

function S.Matches(key, combo, line, spaced)
	if not combo then return MatchPlainTerm(key,line,spaced) end
	local parts = comboCache[key]
	if not parts then
		parts = {}
		for part in key:gmatch("[^&]+") do parts[#parts+1] = part end
		comboCache[key] = parts
	end
	for _, part in ipairs(parts) do
		if not MatchPlainTerm(part,line,spaced) then return false end
	end
	return #parts >= 2
end

local function any(text, words)
	for _, word in ipairs(words) do if text:find(word,1,true) then return true end end
end
local protectedNumbers = {"收","卖","賣","价","價","买","買","组","組","缺","来","來","等","=","＝","人","层","層","数量","數量","级","級","裝等"}
local function plain(msg, link)
	return (msg:gsub("|H(.-)|h.-|h",link):gsub("|T.-|t",""):gsub("|A.-|a",""):gsub("|K.-|k","")
		:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|cn[%w_]+:",""):gsub("|r",""):gsub("{[rR][tT][1-8]}",""))
end
function S.ExtractGuard(msg)
	local items, numbers = {}, {}
	local body = plain(msg,function(link)
		local id = link:match("^item:(%d+)")
		if id then items[#items+1] = id end
		return " "
	end)
	body = body:gsub(char,function(c) if #c>1 then
		local norm = B.utf8replace(c)
		if norm:match("^%d+$") then return norm end
	end end)
	local serial
	local prefix, tail = body:match("^(.-)(%d+)%s*$")
	if tail and not prefix:find("%.$") and not any(body,protectedNumbers) then
		local special = prefix:match("手工随缘%s*$") or prefix:match("免费代工%s*$") or prefix:match("免費代工%s*$") or prefix:match("手工隨緣%s*$")
		if (special and #tail<=4) or (#tail<=3 and #chars(S.Clean(prefix))>=6) then body,serial=prefix,tail end
	end
	for n in body:gmatch("%d+%.?%d*") do numbers[#numbers+1] = n:gsub("%.$","") end
	return table.concat(items,",").."|"..table.concat(numbers,","),serial
end

function S.Entry(text, msg)
	local guard,serial=S.ExtractGuard(msg)
	if serial and text:sub(-#serial)==serial then text=text:sub(1,-#serial-1) end
	return {text=text, guard=guard, chars=chars(text)}
end

local function grams(entry)
	if entry.grams then return entry.grams end
	local g, a = {}, entry.chars
	for i=2,#a do
		local key = a[i-1]..a[i]
		g[key] = (g[key] or 0)+1
	end
	entry.grams = g
	return g
end

function S.Compare(a,b,preview)
	if a.guard ~= b.guard then return false,"PairGuard" end
	if a.text == b.text then return true,"PairSame" end
	if #a.chars > #b.chars then a,b=b,a end
	local n,m = #a.chars,#b.chars
	if n<10 then return false,"PairShort" end
	if m>n and m-n<=3 and b.text:sub(1,#a.text)==a.text then
		local tail = true
		for i=n+1,m do
			local c=b.chars[i]
			if not c:match("^%w$") and not ("啊呀啦哦哈吧哟呢"):find(c,1,true) then tail=false end
		end
		if tail then return true,"PairTail" end
	end
	local threshold = n<=30 and 85 or 80
	if not preview and 200*(n-1)<threshold*(n+m-2) then return false end
	local ga,gb,hits=grams(a),grams(b),0
	for key,count in pairs(ga) do hits=hits+math.min(count,gb[key] or 0) end
	local score=200*hits/(n+m-2)
	return score>=threshold,"PairScore",score,threshold
end

local BG_REPEAT_WINDOW=10
local battle, split, lastSweep = {}, {}, 0
function S.Reset() battle,split,lastSweep={},{},0 end
local function Sweep(now)
	if now-lastSweep<10 then return end
	lastSweep=now
	for k,t in pairs(battle) do if now-t>=BG_REPEAT_WINDOW then battle[k]=nil end end
	for player,entry in pairs(split) do if now-entry.time>3 then split[player]=nil end end
end
function S.BattleKey(msg)
	local text=plain(msg,function(link)
		local id=link:match("^item:(%d+)")
		return id and ("ITEM"..id.."END") or ""
	end)
	local key=text:gsub("＋","+"):gsub("－","-"):gsub("／","/"):gsub("：",":"):gsub("．","."):gsub(char,function(c)
		if c:find("^[+%-%./:]$") then return c end
		return S.Clean(c)
	end)
	local n=(key..key):find(key,2,true)
	if n and n<=#key and not key:match("^[%d+%-%./:]+$") then return key:sub(1,n-1) end
	return key
end
function S.BattleRepeat(player,msg)
	local now,key=GetTime(),S.BattleKey(msg)
	if key=="" then return false end
	Sweep(now)
	local id=player.."\001"..key
	if battle[id] and now-battle[id]<BG_REPEAT_WINDOW then return true end
	battle[id]=now
	return false
end

local symbols={M="M",m="M",["Ｍ"]="M",["ｍ"]="M",["+"]="+",["＋"]="+",["~"]="~",["～"]="~",["〜"]="~"}
function S.Shorten(text)
	if #text<3 then return text end
	local a=chars(text)
	if table.concat(a)~=text then return text end
	if #text>=12 then
		local pi={0}
		for i=2,#a do
			local k=pi[i-1]
			while k>0 and a[k+1]~=a[i] do k=pi[k] end
			pi[i]=k+(a[k+1]==a[i] and 1 or 0)
		end
		local n=#a-pi[#a]
		if n>=2 and 2*n<=#a and not (a[n]:match("%d") and a[1]:match("%d")) then
			local letters=0
			for i=1,n do if a[i]:match("%a") or (#a[i]==3 and a[i]>="一" and a[i]<="鿿") then letters=letters+1 end end
			if letters>=2 and #table.concat(a,"",1,n)>=6 then
				while n>0 and (a[n]==" " or a[n]=="　") do n=n-1 end
				for i=#a,n+1,-1 do a[i]=nil end
			end
		end
	end
	local i,out=1,{}
	while i<=#a do
		local j=i+1
		local kind=symbols[a[i]]
		if kind then while symbols[a[j]]==kind do j=j+1 end end
		out[#out+1]=a[i]
		if j==i+2 then out[#out+1]=a[i+1] end
		i=j
	end
	return table.concat(out)
end

local fold={["圖"]="图",["紙"]="纸",["價"]="价",["帶"]="带",["點"]="点",["來"]="来",["屬"]="属",["傷"]="伤",["強"]="强",["療"]="疗",["護"]="护",["雙"]="双",["單"]="单",["靴"]="靴",["選"]="选",["麼"]="么",["擊"]="击",["頭"]="头",["劍"]="剑",["銀"]="银",["區"]="区",["費"]="费",["賣"]="卖",["靈"]="灵",["爐"]="炉",["體"]="体",["專"]="专",["業"]="业"}
local slots={"头","肩","披风","披風","胸","衣","腕","手","腿","裤","鞋","靴","武器","盾","戒指","剑","杖","副手","护甲片"}
local attributes={"敏","力","耐","智","精","属","法强","法伤","治疗","攻强","攻击","暴击","爆击","命中","速","防","生命","法力","躲闪","闪避","抗","伤害","全能","回蓝","闪","强度","法术"}
local services={"代工","带料","来料","点交易","交易我","免费","手工","随缘","材料","自备","全图纸","全套","专业","站街","低价","平价"}
local function hits(text,words)
	local total=0
	for _,word in ipairs(words) do local _,n=text:gsub(word,""); total=total+n end
	return total
end
local heads={["附"]="魔",["全"]="图纸",["全图"]="纸",["真"]="人"}
local function City(event,player,text)
	local service=any(text,services)
	if player and (event=="CHAT_MSG_SAY" or event=="CHAT_MSG_EMOTE") then
		local now=GetTime()
		Sweep(now)
		local prev=split[player]
		split[player]=nil
		if #text<=24 then
			for head,tail in pairs(heads) do
				if text:sub(-#head)==head then split[player]={time=now,tail=tail} end
			end
		end
		if prev and now-prev.time<=3 and text:sub(1,#prev.tail)==prev.tail and service then return "SplitAd" end
	end
	if #text>=30 and not text:find("哪件") and not text:find("怎么选") and select(2,text:gsub("%d+",""))>=3 then
		local parts,attrs=hits(text,slots),hits(text,attributes)
		if (parts>=4 and attrs>=7) or (parts>=3 and service and attrs>=3) then return "EnchantAd" end
	end
	if (not event or event=="CHAT_MSG_SAY" or event=="CHAT_MSG_YELL") and text:find("水") then
		local price=text:gsub("一金","1金"):gsub("壹金","1金"):gsub("金","G")
		if (" "..price.." "):find("[^%d%.]1G[^%d]") or (" "..price.." "):find("[^%d%.]1%.0+G[^%d]") then return "WaterAd" end
	end
end
local suffix={[""]=true,PLS=true,PLZ=true,M=true,QS=true,MS=true,FS=true,XD=true}
function S.Special(event,player,spaced)
	local db=C.db
	if not db.enableCityAdFilter and not db.enableRestBuffFilter then return end
	if event and event~="CHAT_MSG_CHANNEL" and event~="CHAT_MSG_SAY" and event~="CHAT_MSG_YELL"
		and event~="CHAT_MSG_EMOTE" and event~="CHAT_MSG_TEXT_EMOTE" then return end
	local text=spaced:gsub(char,fold):upper():gsub(" ","")
	if db.enableCityAdFilter then
		local key=City(event,player,text)
		if key then return L[key],"cityAd" end
	end
	if db.enableRestBuffFilter and (not event or event=="CHAT_MSG_SAY" or event=="CHAT_MSG_YELL") and B:IsResting() then
		if any(text,{"王者","智慧","智力","力量","爪子","抓子"}) then return L["RestBuffReason"],"restBuff" end
		for tail in spaced:upper():gmatch("%f[%a]B *U *F *F?(%a*)") do
			if suffix[tail] then return L["RestBuffReason"],"restBuff" end
		end
	end
end

function B:EvaluatePairPreview(a,b)
	local result={a=C:TestMessage(a),b=C:TestMessage(b)}
	if result.a.blocked or result.b.blocked then
		result.reason=result.a.reason or result.b.reason
		return result
	end
	local function entry(msg,preview)
		local text=preview.rewritten or msg
		local _,line=S.Normalize(text)
		local e=S.Entry(line,text)
		e.preview=table.concat(e.chars,"",1,math.min(32,#e.chars))
		return e
	end
	result.left,result.right=entry(a,result.a),entry(b,result.b)
	local same,key,score,threshold=S.Compare(result.left,result.right,true)
	result.duplicate,result.score,result.threshold=same,score,threshold
	result.reason=score and format(L[key],score,threshold) or L[key]
	return result
end

-- Bubble keys expire independently of the chat history and repeat caches.
local blocked,own,faded={},{},{}
local cache=setmetatable({}, {__mode="k"})
local poll=CreateFrame("Frame")
poll:Hide()
function G:MakeBubbleKey(text)
	local before=text:match("^(.-)|H")
	local function clean(s)
		local _,key=S.Normalize(s)
		return S.Clean(key):gsub("附魔附魔","附魔")
	end
	local prefix=before and clean(before)
	return clean(text),prefix and #prefix>=12 and ("\001"..prefix) or nil
end

local function matches(keys,key,short,now)
	if (keys[key] or 0)>now then return true end
	for k,expires in pairs(keys) do
		if expires>now then
			local prefix=k:sub(1,1)=="\001"
			local raw=prefix and k:sub(2) or k
			if prefix and key:sub(1,#raw)==raw or short and #key>=6 and raw:sub(1,#key)==key then return true end
		end
	end
	return false
end
local function safe(f)
	if not B:IsReadable(f) or not f then return false end
	if f.IsForbidden then
		local flag=f:IsForbidden()
		if not B:IsReadable(flag) or flag then return false end
	end
	if f.IsProtected then
		local flag=f:IsProtected()
		if not B:IsReadable(flag) or flag then return false end
	end
	return true
end
local function restore(f)
	if faded[f] and safe(f) then
		local alpha=f:GetAlpha()
		if B:IsReadable(alpha) then
			if alpha==0 then f:SetAlpha(faded[f]) end
			faded[f]=nil
		end
	end
end
local function inspect(parent,now,seen)
	if not safe(parent) then return end
	local f=parent:GetChildren()
	if not safe(f) then return end
	seen[f]=true
	local label=f.String or f.Text or (f.GetFontString and f:GetFontString())
	if not safe(label) then return end
	local text,alpha=label:GetText(),f:GetAlpha()
	if not B:IsReadable(text,alpha) or type(text)~="string" or type(alpha)~="number" then return end
	local info=cache[label]
	if not info or info.text~=text then
		info={text=text,key=G:MakeBubbleKey(text),short=text:match("%.%.%.$") or text:match("…$")}
		cache[label]=info
	end
	if matches(blocked,info.key,info.short,now) and not matches(own,info.key,info.short,now) then
		faded[f]=faded[f] or alpha
		if alpha~=0 then f:SetAlpha(0) end
	else
		restore(f)
	end
end
function G:Refresh()
	local now,seen=GetTime(),{}
	for _,keys in ipairs({blocked,own}) do
		for key,expires in pairs(keys) do if expires<=now then keys[key]=nil end end
	end
	if next(blocked) and C_ChatBubbles and C_ChatBubbles.GetAllChatBubbles then
		local ok,frames=pcall(C_ChatBubbles.GetAllChatBubbles,false)
		if ok and B:IsReadable(frames) and type(frames)=="table" then
			for _,parent in pairs(frames) do pcall(inspect,parent,now,seen) end
		end
	end
	for f in pairs(faded) do if not seen[f] then pcall(restore,f) end end
	if not next(blocked) and not next(own) then poll:Hide() end
end
function G:RestoreAll()
	blocked,own={},{}
	for f in pairs(faded) do pcall(restore,f) end
	poll:Hide()
end
function G:Register(text,mine)
	local key,prefix=self:MakeBubbleKey(text)
	local expires=GetTime()+15
	for _,k in ipairs({key,prefix}) do
		if k~="" then
			if mine then own[k],blocked[k]=expires,nil
			elseif not own[k] or own[k]<=expires-15 then blocked[k]=expires end
		end
	end
	poll:Show()
	if mine then self:Refresh() end
end
local elapsed=0
poll:SetScript("OnUpdate",function(_,dt)
	elapsed=elapsed+dt
	if elapsed>=0.1 then elapsed=0; pcall(G.Refresh,G) end
end)
