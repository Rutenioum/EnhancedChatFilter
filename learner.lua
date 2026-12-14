-- Session-independent behavior samples. Never persist the original chat text.
local _, ecf = ...
local B, _, C = unpack(ecf)
local Learner = {}
B.Learner = Learner

local floor, abs, max = math.floor, math.abs, math.max
local HOUR, DAY, INTERVAL = 3600, 86400, 300
local limits = {pre=500, plist=300, scores=500}
local db, sizes, lastAnalysis, pending
local function Count(t)
	local n = 0
	for _ in pairs(t) do n = n+1 end
	return n
end

local function Remove(pool, key)
	if db[pool][key] then
		db[pool][key] = nil
		sizes[pool] = sizes[pool]-1
	end
end

local function Forget(guid)
	for pool in pairs(limits) do Remove(pool, guid) end
end

function Learner:Forget(guid)
	Forget(guid)
	C:NotifyAutoLearn()
end

function Learner:ForgetName(key)
	for pool in pairs(limits) do
		for guid, entry in pairs(db[pool]) do
			if C:NormalizePlayerName(entry.name) == key then Forget(guid) end
		end
	end
end

function Learner:Reset()
	db = {pre={}, plist={}, scores={}}
	C.db.autoLearnDB = db
	sizes = {pre=0, plist=0, scores=0}
	lastAnalysis = time()
end

local function TrimPool(pool, now)
	local threshold = C:GetAutoLearnThreshold()
	while sizes[pool] > limits[pool] do
		local victim, priority, oldest
		for guid, entry in pairs(db[pool]) do
			local rank = 0
			if pool == "pre" and entry.learning then rank = 1 end
			if pool == "scores" and entry.score >= threshold and entry.holdUntil > now then rank = 1 end
			if not victim or rank < priority or (rank == priority and entry.updated < oldest) then
				victim, priority, oldest = guid, rank, entry.updated
			end
		end
		Remove(pool, victim)
		if pool == "pre" then Remove("plist", victim) end
		if pool == "plist" then Remove("pre", victim) end
	end
end

local function Insert(pool, guid, entry, now)
	if not db[pool][guid] then sizes[pool] = sizes[pool]+1 end
	db[pool][guid] = entry
	TrimPool(pool, now)
end

local function ExpireLearning(guid, p, window)
	if p.learning and p.pw ~= window and (window > p.pw+1 or p.pc < 20) then
		p.learning, p.hc, p.dc, p.pc = false, 0, 0, 0
		Remove("plist", guid)
	end
end

function Learner:PreLearn(guid, name, now)
	local hour, day, window = floor(now/HOUR), floor(now/DAY), floor(now/(5*DAY))
	local p = db.pre[guid]
	if not p then
		p = {learning=false, name=name, updated=now}
		Insert("pre", guid, p, now)
	end
	p.updated, p.name = now, name
	ExpireLearning(guid, p, window)
	if p.learning then
		p.pc = p.pw == window and p.pc+1 or 1
		p.pw = window
	else
		p.hc = p.hw == hour and p.hc+1 or 1
		p.dc = p.dw == day and p.dc+1 or 1
		p.hw, p.dw = hour, day
		if p.hc > 10 or p.dc > 30 then
			p.learning, p.pw, p.pc = true, window, 0
		end
	end
	return p.learning
end

local function TrimMessages(msgs, target)
	local n = Count(msgs)
	while n > target do
		local oldest
		for key, node in pairs(msgs) do
			if not oldest or node.lastTime < msgs[oldest].lastTime then oldest = key end
		end
		msgs[oldest] = nil
		n = n-1
	end
end

local icons = {["星星"]=true,["大饼"]=true,["大餅"]=true,["圆圈"]=true,["圓圈"]=true,
	["菱形"]=true,["三角"]=true,["月亮"]=true,["方块"]=true,["方塊"]=true,
	["叉叉"]=true,["十字"]=true,["骷髅"]=true,["骷髏"]=true}
local function HasIcon(msg)
	for tag in msg:gmatch("{([^{}]+)}") do
		if icons[tag] or tag:match("^[Rr][Tt][1-8]$") then return true end
	end
	return false
end

-- Only run on a new hash. Skip malformed byte sequences and link metadata.
local function SymbolHeavy(msg)
	local text = msg:gsub("|H.-|h(.-)|h","%1"):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|cn[%w_]+:",""):gsub("|r","")
	local symbols, letters = 0, 0
	local pos = 1
	while pos <= #text do
		local code, size = B.ReadCodepoint(text, pos)
		if code then
			if B.IsLetter(code) or (code >= 48 and code <= 57) or (code >= 0xFF10 and code <= 0xFF19) then
				letters = letters+1
			elseif code > 32 and code ~= 0x3000 then
				symbols = symbols+1
			end
		end
		pos = pos+size
	end
	return symbols > 0 and (letters == 0 or (symbols >= 6 and symbols >= letters))
end

local function SampleBucket(buckets, slot, stamp, chan, diff)
	local bucket = buckets[slot]
	if not bucket or bucket.stamp ~= stamp then
		bucket = {cnt=0, pcnt=0, stamp=stamp, lastPeriod=0}
		buckets[slot] = bucket
	end
	if diff > 0 and diff <= 600 and bucket.lastPeriod > 0 and bucket.chan == chan
		and abs(diff - bucket.lastPeriod) / diff < 0.25 then
		bucket.pcnt = bucket.pcnt+1
	end
	if diff > 0 then bucket.lastPeriod = diff end
	bucket.cnt, bucket.chan = bucket.cnt+1, chan
end

function Learner:RecordSample(guid, name, chan, msg, normalized, now)
	local player = db.plist[guid]
	if not player then
		player = {name=name, updated=now, msgs={}}
		Insert("plist", guid, player, now)
		if not db.plist[guid] then return end
	end
	player.updated, player.name = now, name
	local key = tostring(chan)..":"..B:StringHash(normalized)
	local node = player.msgs[key]
	if not node then
		TrimMessages(player.msgs, 19)
		node = {hour={}, week={}, lastTime=now, hasIcon=HasIcon(msg),
			hasLink=msg:find("|Hitem:",1,true) ~= nil, spamLike=SymbolHeavy(msg)}
		player.msgs[key] = node
	end
	local diff = now - node.lastTime
	local minutes, day = floor(now/120), floor(now/DAY)
	SampleBucket(node, "all", 0, chan, diff)
	SampleBucket(node.hour, minutes%30, minutes, chan, diff)
	SampleBucket(node.week, day%7, day, chan, diff)
	node.lastTime = now
end

-- Rows are sorted by inclusive lower bound. See the 1.4.0 implementation notes.
local PERIOD = {{0.4,0.02,0.1,0.2},{0.6,0.05,0.3,0.5},{0.8,0.1,1,1},{0.9,0.2,2,2}}
local SHARE = {{0,1},{0.25,2},{0.5,4},{0.75,6},{1,10}}
local RATE_FACTOR = {{0,1},{45,1},{90,2},{180,3},{360,4},{720,8},{1000,10}}
local BOT_TO_SCORE = {{0.1,0.05},{0.3,0.2},{0.6,0.5},{1,1},{2,2},{4,3.3},{8,4},{16,6},{32,8},{64,10}}
local RATE_TO_SCORE = {{16,0.01},{30,0.05},{45,0.15},{90,0.3},{180,0.6},{360,1},{720,1.5},{1000,2}}
local FEATURE_TO_SCORE = {{10,0.02},{20,0.05},{45,0.15},{90,0.3},{180,0.5},{360,1}}
local SCORE_HOLD_SECONDS = {
	{0.01,1800},{0.05,HOUR},{0.1,2*HOUR},{0.2,3*HOUR},{0.3,6*HOUR},{0.6,12*HOUR},
	{1,DAY},{4,2*DAY},{6,10*DAY},{8,30*DAY},{10,60*DAY},{20,100*DAY},{30,200*DAY},
	{40,5*365*DAY},{50,10*365*DAY},
}

local function Lookup(rows, value, column)
	for i = #rows, 1, -1 do
		if value >= rows[i][1] then return rows[i][column or 2] end
	end
	return 0
end

local function PeriodScore(buckets, current, span, column)
	local points, rate, total, periodic = 0, 0, 0, 0
	for _, bucket in pairs(buckets) do
		local age = current - bucket.stamp
		if age >= 0 and age < span and bucket.cnt > 0 then
			rate, total = rate + bucket.cnt, total+1
			if bucket.cnt >= 5 and bucket.pcnt >= 4 then
				periodic = periodic+1
				points = points + Lookup(PERIOD, bucket.pcnt/bucket.cnt, column)
			end
		end
	end
	if column == 2 and total > 0 then
		points = points * Lookup(SHARE, periodic/total) * Lookup(RATE_FACTOR, rate)
	end
	return points, rate
end

function Learner:Score(player, now)
	local bot, peak, total, links, iconsCount, symbols = 0, 0, 0, 0, 0, 0
	local hour, day = floor(now/120), floor(now/DAY)
	for _, node in pairs(player.msgs) do
		if now - node.lastTime < 7*DAY then
			local short, rate = PeriodScore(node.hour, hour, 30, 2)
			local medium = PeriodScore(node.week, day, 7, 3)
			local all = node.all
			bot = bot + short + medium
			if all.pcnt >= 100 and all.cnt > 0 then bot = bot + Lookup(PERIOD, all.pcnt/all.cnt, 4) end
			peak, total = max(peak, rate), total+rate
			if node.hasLink then links = links+rate end
			if node.hasIcon then iconsCount = iconsCount+rate end
			if node.spamLike then symbols = symbols+rate end
		end
	end
	if peak <= 15 and total <= 30 then return 0, bot end
	local score = Lookup(BOT_TO_SCORE, bot) + Lookup(RATE_TO_SCORE, peak) + Lookup(RATE_TO_SCORE, total)
		+ Lookup(FEATURE_TO_SCORE, links) + Lookup(FEATURE_TO_SCORE, iconsCount) + Lookup(FEATURE_TO_SCORE, symbols)
	return floor(score*100+0.5)/100, bot
end

function Learner:Compact(now)
	for guid, p in pairs(db.pre) do
		ExpireLearning(guid, p, floor(now/(5*DAY)))
		if not p.learning and now-p.updated > HOUR then Remove("pre", guid) end
	end
	for guid, player in pairs(db.plist) do
		for key, node in pairs(player.msgs) do
			if now-node.lastTime >= 7*DAY then player.msgs[key] = nil end
		end
		if not next(player.msgs) then Remove("plist", guid) end
	end
	for guid, entry in pairs(db.scores) do
		if not db.plist[guid] and now >= entry.holdUntil then Remove("scores", guid) end
	end
	for pool in pairs(limits) do TrimPool(pool, now) end
end

local function UpdateScore(guid, now)
	local player, old = db.plist[guid], db.scores[guid]
	local score, bot = 0, 0
	if player then score, bot = Learner:Score(player, now) end
	if old and score <= old.score and now < old.holdUntil then return end
	if score > 0 then
		Insert("scores", guid, {name=player.name, score=score, bot=bot, updated=now,
			holdUntil=now+Lookup(SCORE_HOLD_SECONDS, score)}, now)
	else
		Remove("scores", guid)
	end
end

function Learner:Analyze(now)
	if C:IsPaused() or not C.db.enableAutoLearn then return end
	now = now or time()
	lastAnalysis = now
	self:Compact(now)
	for guid in pairs(db.plist) do UpdateScore(guid, now) end
	C:NotifyAutoLearn()
end

local function RunAnalysis()
	pending = false
	pcall(Learner.Analyze, Learner, time())
end

local function Schedule(now)
	if pending or C:IsPaused() or not C.db.enableAutoLearn or now-lastAnalysis < INTERVAL then return end
	pending = true
	if C_Timer and C_Timer.After then C_Timer.After(2, RunAnalysis) else RunAnalysis() end
end

function Learner:Observe(guid, name, chan, msg, normalized, now)
	if not C.db.enableAutoLearn or C:IsPaused() or not B:IsReadable(guid,name,chan,msg,normalized)
		or type(guid) ~= "string" or guid == "" or C:IsPlayerAutoLearnWhitelisted(name) then return end
	local isNew = not db.pre[guid]
	local sampled = db.plist[guid] ~= nil
	if self:PreLearn(guid, name, now) then self:RecordSample(guid, name, chan, msg, normalized, now) end
	if isNew or sampled ~= (db.plist[guid] ~= nil) then C:NotifyAutoLearn(true) end
	Schedule(now)
end

function Learner:ShouldBlock(guid, name, now)
	if C:IsPaused() or not C.db.enableAutoLearn or not B:IsReadable(guid,name) then return false end
	local entry = db.scores[guid]
	if not entry or C:IsPlayerAutoLearnWhitelisted(name) then return false end
	now = now or time()
	if now >= entry.holdUntil then
		UpdateScore(guid, now)
		entry = db.scores[guid]
		C:NotifyAutoLearn()
	end
	if entry then return entry.score >= C:GetAutoLearnThreshold(), entry.score end
	return false
end

function Learner:Stats()
	local active, threshold = 0, C:GetAutoLearnThreshold()
	if C.db.enableAutoLearn and not C:IsPaused() then
		for _, e in pairs(db.scores) do
			if e.score >= threshold then active = active+1 end
		end
	end
	return {observing=sizes.pre-sizes.plist, learning=sizes.plist, active=active, threshold=threshold,
		identified=sizes.scores, whitelisted=Count(C.db.autoLearnWhitelist)}
end

function Learner:GetEntries(search)
	local entries, query = {}, (search or ""):lower()
	for guid, e in pairs(db.scores) do
		if e.name:lower():find(query, 1, true) then
			entries[#entries+1] = {guid=guid, name=e.name, score=e.score, holdUntil=e.holdUntil}
		end
	end
	table.sort(entries, function(a,b)
		if a.score == b.score then return a.name < b.name end
		return a.score > b.score
	end)
	return entries
end

-- Reconstruct only known fields. Corrupt or unrecognized saved data is discarded.
local function Number(n)
	return type(n) == "number" and n >= 0 and n < math.huge
end

local function CleanBucket(b)
	if type(b) ~= "table" or not Number(b.cnt) or not Number(b.pcnt) or b.pcnt > b.cnt
		or not Number(b.stamp) or not Number(b.lastPeriod)
		or (not Number(b.chan) and type(b.chan) ~= "string") then return end
	return {cnt=b.cnt, pcnt=b.pcnt, stamp=b.stamp, lastPeriod=b.lastPeriod, chan=b.chan}
end

local function CleanSlots(slots, span)
	local result = {}
	for i = 0, span-1 do
		local b = CleanBucket(slots[i])
		if b and b.stamp%span == i then result[i] = b end
	end
	return result
end

local function CleanMessages(source)
	local msgs = {}
	for k, n in pairs(source) do
		if type(k) == "string" and k:match("^[%w_]+:%d+$") and type(n) == "table" and Number(n.lastTime)
			and type(n.hour) == "table" and type(n.week) == "table" then
			local all = CleanBucket(n.all)
			if all then
				msgs[k] = {all=all, hour=CleanSlots(n.hour,30), week=CleanSlots(n.week,7),
					lastTime=n.lastTime, hasIcon=n.hasIcon==true, hasLink=n.hasLink==true, spamLike=n.spamLike==true}
			end
		end
	end
	TrimMessages(msgs, 20)
	return msgs
end

local function ValidEntry(guid, e)
	return type(guid) == "string" and guid ~= "" and type(e) == "table" and Number(e.updated)
		and type(e.name) == "string" and C:NormalizePlayerName(e.name) and not C:IsPlayerAutoLearnWhitelisted(e.name)
end

B:AddInitScript(function()
	local saved = C.db.autoLearnDB
	Learner:Reset()
	local now = time()
	for guid, p in pairs(saved.pre) do
		if ValidEntry(guid,p) and Number(p.hc) and Number(p.dc) and Number(p.hw) and Number(p.dw)
			and type(p.learning) == "boolean" and (not p.learning or (Number(p.pw) and Number(p.pc))) then
			Insert("pre", guid, {name=p.name, updated=p.updated, learning=p.learning, hc=p.hc, dc=p.dc,
				hw=p.hw, dw=p.dw, pw=p.learning and p.pw or nil, pc=p.learning and p.pc or nil}, now)
		end
	end
	for guid, p in pairs(saved.plist) do
		if db.pre[guid] and db.pre[guid].learning and ValidEntry(guid,p) and type(p.msgs) == "table" then
			local msgs = CleanMessages(p.msgs)
			if next(msgs) then Insert("plist", guid, {name=p.name, updated=p.updated, msgs=msgs}, now) end
		end
	end
	for guid, e in pairs(saved.scores) do
		if ValidEntry(guid,e) and Number(e.score) and e.score > 0 and Number(e.holdUntil) then
			Insert("scores", guid, {name=e.name, updated=e.updated, score=e.score,
				holdUntil=e.holdUntil, bot=Number(e.bot) and e.bot or 0}, now)
		end
	end
	Learner:Compact(now)
	for guid, e in pairs(db.scores) do
		if now >= e.holdUntil then UpdateScore(guid, now) end
	end
	if C_Timer and C_Timer.NewTicker then
		Learner.ticker = C_Timer.NewTicker(30, function() Schedule(time()) end)
	end
end)
