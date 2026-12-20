-- Shared, side-effect-free text rules and short-lived chat state.
local _, ecf = ...
local B = ecf[1]
local S = {}
B.SmartRules = S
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

function S.Compare(a,b)
	if a.guard ~= b.guard then return false end
	if a.text == b.text then return true end
	if #a.chars > #b.chars then a,b=b,a end
	local n,m = #a.chars,#b.chars
	if n<10 then return false end
	if m>n and m-n<=3 and b.text:sub(1,#a.text)==a.text then
		local tail = true
		for i=n+1,m do
			local c=b.chars[i]
			if not c:match("^%w$") and not ("啊呀啦哦哈吧哟呢"):find(c,1,true) then tail=false end
		end
		if tail then return true end
	end
	local threshold = n<=30 and 85 or 80
	if 200*(n-1)<threshold*(n+m-2) then return false end
	local ga,gb,hits=grams(a),grams(b),0
	for key,count in pairs(ga) do hits=hits+math.min(count,gb[key] or 0) end
	local score=200*hits/(n+m-2)
	return score>=threshold
end

local BG_REPEAT_WINDOW=10
local battle, lastSweep = {}, 0
function S.Reset() battle,lastSweep={},0 end
local function Sweep(now)
	if now-lastSweep<10 then return end
	lastSweep=now
	for k,t in pairs(battle) do if now-t>=BG_REPEAT_WINDOW then battle[k]=nil end end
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
