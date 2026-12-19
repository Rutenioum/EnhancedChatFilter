-- ECF Standalone Modern Settings UI
local addonName, ecf = ...
local B, L, C = unpack(ecf)

local _G = _G
local floor, format, ipairs, max, min, pairs, pcall, select, tconcat, tinsert, tostring, type =
	math.floor, format, ipairs, math.max, math.min, pairs, pcall, select, table.concat, table.insert, tostring, type

local ICON_PATH = "Interface\\AddOns\\" .. addonName .. "\\Media\\ECFIcon"
local CHECK_TEX = "Interface\\Buttons\\UI-CheckBox-Check"
local FALLBACK_ICON = 134400 -- Interface\Icons\INV_Misc_QuestionMark

local COLORS = {
	windowBg    = {0.07, 0.08, 0.10, 0.96},
	sidebarBg   = {0.05, 0.06, 0.08, 0.98},
	headerBg    = {0.09, 0.10, 0.13, 1.00},
	cardBg      = {0.11, 0.12, 0.15, 0.95},
	rowBg       = {0.09, 0.10, 0.13, 0.72},
	rowAltBg    = {0.11, 0.12, 0.16, 0.72},
	rowHoverBg  = {0.17, 0.19, 0.24, 0.90},
	inputBg     = {0.05, 0.06, 0.08, 1.00},
	border      = {0.22, 0.25, 0.30, 0.92},
	borderDim   = {0.16, 0.18, 0.22, 0.85},
	accent      = {0.88, 0.72, 0.32, 1.00},
	accentBg    = {0.88, 0.72, 0.32, 0.16},
	btnBg       = {0.15, 0.17, 0.21, 1.00},
	btnHoverBg  = {0.21, 0.24, 0.30, 1.00},
	primaryBg   = {0.58, 0.45, 0.16, 0.92},
	primaryHov  = {0.72, 0.56, 0.20, 0.98},
	danger      = {0.88, 0.30, 0.30, 1.00},
	dangerBg    = {0.42, 0.13, 0.14, 0.90},
	dangerHov   = {0.58, 0.18, 0.19, 0.96},
	success     = {0.32, 0.82, 0.48, 1.00},
	cyan        = {0.34, 0.78, 0.94, 1.00},
	text        = {0.94, 0.95, 0.97, 1.00},
	muted       = {0.62, 0.66, 0.72, 1.00},
	dim         = {0.44, 0.48, 0.54, 1.00},
}

local function SetColorTex(tex, rgba)
	if not tex then return end
	if tex.SetColorTexture then
		tex:SetColorTexture(rgba[1], rgba[2], rgba[3], rgba[4] or 1)
	elseif tex.SetTexture then
		tex:SetTexture(rgba[1], rgba[2], rgba[3], rgba[4] or 1)
	end
end

local function SetFlatBackdrop(frame, bg, border)
	local b = frame._ecfBg or {}
	frame._ecfBg = b
	if not b.fill then
		b.fill = frame:CreateTexture(nil, "BACKGROUND")
		b.fill:SetAllPoints()
	end
	SetColorTex(b.fill, bg or COLORS.cardBg)

	if not b.edges then
		b.edges = {}
		local edges = {
			{"TOPLEFT", "TOPRIGHT", 0, 1},
			{"BOTTOMLEFT", "BOTTOMRIGHT", 0, 1},
			{"TOPLEFT", "BOTTOMLEFT", 1, 0},
			{"TOPRIGHT", "BOTTOMRIGHT", 1, 0},
		}
		for i, def in ipairs(edges) do
			local e = frame:CreateTexture(nil, "BORDER")
			e:SetPoint(def[1], frame, def[1], 0, 0)
			e:SetPoint(def[2], frame, def[2], 0, 0)
			if def[3] > 0 then e:SetWidth(def[3]) end
			if def[4] > 0 then e:SetHeight(def[4]) end
			b.edges[i] = e
		end
	end
	local col = border or COLORS.border
	for _, e in ipairs(b.edges) do
		SetColorTex(e, col)
	end
	return b
end

local function SetBorderColor(frame, rgba)
	local b = frame._ecfBg
	if not b or not b.edges then return end
	for _, e in ipairs(b.edges) do SetColorTex(e, rgba) end
end

local function SetFillColor(frame, rgba)
	local b = frame._ecfBg
	if b and b.fill then SetColorTex(b.fill, rgba) end
end

local function CreateLabel(parent, text, font, color)
	local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
	if text then fs:SetText(text) end
	if color then fs:SetTextColor(color[1], color[2], color[3], color[4] or 1) end
	if fs.SetJustifyH then fs:SetJustifyH("LEFT") end
	return fs
end

local function SingleLine(label)
	if label.SetWordWrap then label:SetWordWrap(false) end
	if label.SetMaxLines then label:SetMaxLines(1) end
end

local function FitButtonLabel(label)
	label:SetPoint("LEFT", 4, 0)
	label:SetPoint("RIGHT", -4, 0)
	label:SetJustifyH("CENTER")
	SingleLine(label)
end

local function CreateButton(parent, text, width, height, variant, onClick)
	local btn = _G.CreateFrame("Button", nil, parent)
	btn:SetSize(width or 80, height or 26)
	btn._variant = variant or "default"
	btn._disabled = false

	local bg = COLORS.btnBg
	local hoverBg = COLORS.btnHoverBg
	local border = COLORS.border
	local textColor = COLORS.text

	if variant == "primary" then
		bg = COLORS.primaryBg
		hoverBg = COLORS.primaryHov
		border = COLORS.accent
	elseif variant == "danger" then
		bg = COLORS.dangerBg
		hoverBg = COLORS.dangerHov
		border = COLORS.danger
	elseif variant == "ghost" then
		bg = {0, 0, 0, 0}
		hoverBg = COLORS.rowHoverBg
		border = {0, 0, 0, 0}
	end

	SetFlatBackdrop(btn, bg, border)
	local label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	FitButtonLabel(label)
	label:SetText(text or "")
	label:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
	btn.label = label

	function btn:SetLabel(t)
		self.label:SetText(t or "")
	end

	function btn:SetDisabledState(disabled)
		self._disabled = not not disabled
		if self._disabled then
			SetFillColor(self, COLORS.inputBg)
			SetBorderColor(self, COLORS.borderDim)
			self.label:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3], 1)
		else
			SetFillColor(self, bg)
			SetBorderColor(self, border)
			self.label:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
		end
	end

	btn:SetScript("OnEnter", function(self)
		if self._disabled then return end
		SetFillColor(self, hoverBg)
	end)
	btn:SetScript("OnLeave", function(self)
		if self._disabled then return end
		SetFillColor(self, bg)
	end)
	btn:SetScript("OnClick", function(self)
		if self._disabled then return end
		if onClick then onClick(self) end
	end)
	return btn
end

local function CreatePill(parent, text, width, height, onClick)
	local btn = _G.CreateFrame("Button", nil, parent)
	btn:SetSize(width or 72, height or 24)
	btn._active = false
	SetFlatBackdrop(btn, COLORS.inputBg, COLORS.borderDim)

	local label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	FitButtonLabel(label)
	label:SetText(text or "")
	label:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
	btn.label = label

	function btn:SetActive(active)
		self._active = not not active
		if self._active then
			SetFillColor(self, COLORS.accentBg)
			SetBorderColor(self, COLORS.accent)
			self.label:SetTextColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 1)
		else
			SetFillColor(self, COLORS.inputBg)
			SetBorderColor(self, COLORS.borderDim)
			self.label:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
		end
	end

	function btn:SetLabel(t)
		self.label:SetText(t or "")
	end

	btn:SetScript("OnEnter", function(self)
		if not self._active then SetFillColor(self, COLORS.btnBg) end
	end)
	btn:SetScript("OnLeave", function(self)
		if not self._active then SetFillColor(self, COLORS.inputBg) end
	end)
	btn:SetScript("OnClick", function(self)
		if onClick then onClick(self) end
	end)
	return btn
end

local function CreateInputBox(parent, width, height, placeholder, holder)
	local box = _G.CreateFrame("EditBox", nil, parent)
	box:SetSize(width or 200, height or 26)
	box:SetAutoFocus(false)
	box:SetFontObject("ChatFontNormal")
	if box.SetTextInsets then box:SetTextInsets(8, 8, 0, 0) end
	box:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
	SetFlatBackdrop(holder or box, COLORS.inputBg, COLORS.border)

	local ph = (holder or box):CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	SingleLine(ph)
	ph:SetPoint("LEFT", 8, 0)
	ph:SetPoint("RIGHT", -8, 0)
	ph:SetJustifyH("LEFT")
	ph:SetText(placeholder or "")
	ph:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3], 1)
	box.placeholder = ph

	local function UpdatePlaceholder(self)
		local txt = self:GetText() or ""
		if txt == "" and not self:HasFocus() then
			self.placeholder:Show()
		else
			self.placeholder:Hide()
		end
	end
	box.UpdatePlaceholder = UpdatePlaceholder

	box:SetScript("OnEditFocusGained", function(self)
		SetBorderColor(holder or self, COLORS.accent)
		self.placeholder:Hide()
	end)
	box:SetScript("OnEditFocusLost", function(self)
		SetBorderColor(holder or self, COLORS.border)
		UpdatePlaceholder(self)
	end)
	box:SetScript("OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	box:SetScript("OnTextChanged", function(self, userInput)
		UpdatePlaceholder(self)
		if self._onChanged then self._onChanged(self, self:GetText() or "", userInput) end
	end)
	return box
end

local function CreateCompactCheckbox(parent, text, tooltip, onToggle)
	local btn = _G.CreateFrame("Button", nil, parent)
	btn:SetHeight(24)
	btn._checked = false

	local box = _G.CreateFrame("Frame", nil, btn)
	box:SetSize(16, 16)
	box:SetPoint("LEFT", 0, 0)
	SetFlatBackdrop(box, COLORS.inputBg, COLORS.border)

	local check = box:CreateTexture(nil, "OVERLAY")
	check:SetSize(18, 18)
	check:SetPoint("CENTER", 1, 0)
	check:SetTexture(CHECK_TEX)
	check:SetVertexColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 1)
	check:Hide()

	local label = CreateLabel(btn, text, "GameFontHighlightSmall", COLORS.text)
	label:SetPoint("LEFT", box, "RIGHT", 6, 0)

	btn.box = box
	btn.check = check
	btn.label = label

	function btn:SetChecked(val)
		self._checked = not not val
		if self._checked then
			self.check:Show()
			SetBorderColor(self.box, COLORS.accent)
			SetFillColor(self.box, COLORS.accentBg)
		else
			self.check:Hide()
			SetBorderColor(self.box, COLORS.border)
			SetFillColor(self.box, COLORS.inputBg)
		end
	end

	function btn:GetChecked()
		return self._checked
	end

	btn:SetScript("OnClick", function(self)
		self:SetChecked(not self._checked)
		if onToggle then onToggle(self._checked) end
	end)
	btn:SetScript("OnEnter", function(self)
		if tooltip and _G.GameTooltip then
			_G.GameTooltip:SetOwner(self, "ANCHOR_TOP")
			_G.GameTooltip:SetText(text, COLORS.accent[1], COLORS.accent[2], COLORS.accent[3])
			_G.GameTooltip:AddLine(tooltip, 0.9, 0.9, 0.9, true)
			_G.GameTooltip:Show()
		end
	end)
	btn:SetScript("OnLeave", function()
		if _G.GameTooltip then _G.GameTooltip:Hide() end
	end)
	return btn
end

local function CreateOptionRow(parent, title, subtitle, tooltip, opts, onToggle)
	opts = opts or {}
	local row = _G.CreateFrame("Button", nil, parent)
	row:SetHeight(opts.height or 40)
	row._checked = false
	row._disabled = false
	SetFlatBackdrop(row, {0, 0, 0, 0}, {0, 0, 0, 0})

	local indent = opts.indent or 0
	local box = _G.CreateFrame("Frame", nil, row)
	box:SetSize(18, 18)
	box:SetPoint("TOPLEFT", 8 + indent, -10)
	SetFlatBackdrop(box, COLORS.inputBg, COLORS.border)

	local check = box:CreateTexture(nil, "OVERLAY")
	check:SetSize(20, 20)
	check:SetPoint("CENTER", 1, 0)
	check:SetTexture(CHECK_TEX)
	check:SetVertexColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 1)
	check:Hide()

	local titleText = title
	if opts.dangerTag then
		titleText = title .. "  |cffff6655[" .. opts.dangerTag .. "]|r"
	end
	local titleFS = CreateLabel(row, titleText, "GameFontHighlight", COLORS.text)
	titleFS:SetPoint("TOPLEFT", box, "TOPRIGHT", 10, 2)
	titleFS:SetPoint("RIGHT", -10, 0)
	SingleLine(titleFS)

	local subFS = CreateLabel(row, subtitle or "", "GameFontHighlightSmall", COLORS.muted)
	subFS:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -2)
	subFS:SetWidth(492 - indent)
	if subFS.SetWordWrap then subFS:SetWordWrap(true) end

	row.box = box
	row.check = check
	row.titleFS = titleFS
	row.subFS = subFS

	local function RefreshVisual(self)
		if self._disabled then
			SetBorderColor(self.box, COLORS.borderDim)
			SetFillColor(self.box, COLORS.inputBg)
			self.check:SetAlpha(0.35)
			self.titleFS:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3], 1)
			self.subFS:SetTextColor(COLORS.dim[1], COLORS.dim[2], COLORS.dim[3], 1)
		else
			self.check:SetAlpha(1)
			self.titleFS:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
			self.subFS:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
			if self._checked then
				SetBorderColor(self.box, COLORS.accent)
				SetFillColor(self.box, COLORS.accentBg)
			else
				SetBorderColor(self.box, COLORS.border)
				SetFillColor(self.box, COLORS.inputBg)
			end
		end
		if self._checked then self.check:Show() else self.check:Hide() end
	end

	function row:SetChecked(val)
		self._checked = not not val
		RefreshVisual(self)
	end

	function row:SetDisabled(disabled)
		self._disabled = not not disabled
		RefreshVisual(self)
	end

	row:SetScript("OnEnter", function(self)
		if not self._disabled then
			SetFillColor(self, COLORS.rowHoverBg)
		end
		if tooltip and _G.GameTooltip then
			_G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			_G.GameTooltip:SetText(title, COLORS.accent[1], COLORS.accent[2], COLORS.accent[3])
			_G.GameTooltip:AddLine(tooltip, 0.92, 0.92, 0.92, true)
			_G.GameTooltip:Show()
		end
	end)
	row:SetScript("OnLeave", function(self)
		SetFillColor(self, {0, 0, 0, 0})
		if _G.GameTooltip then _G.GameTooltip:Hide() end
	end)
	row:SetScript("OnClick", function(self)
		if self._disabled then return end
		self:SetChecked(not self._checked)
		if onToggle then onToggle(self._checked) end
	end)
	return row
end

local function CreateSlimScrollBar(parent, onValueChanged)
	local bar = _G.CreateFrame("Slider", nil, parent)
	bar:SetWidth(8)
	bar:SetOrientation("VERTICAL")
	bar:SetMinMaxValues(0, 0)
	bar:SetValueStep(1)
	if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
	bar:SetValue(0)
	SetFlatBackdrop(bar, {0.05, 0.06, 0.08, 0.85}, COLORS.borderDim)

	local thumb = bar:CreateTexture(nil, "OVERLAY")
	thumb:SetSize(6, 36)
	SetColorTex(thumb, {0.42, 0.46, 0.54, 0.95})
	bar:SetThumbTexture(thumb)
	bar.thumb = thumb

	bar:SetScript("OnValueChanged", function(self, value)
		if onValueChanged then onValueChanged(floor(value + 0.5)) end
	end)
	return bar
end

local function CreateVirtualList(parent, width, height, rowHeight, emptyText, createRowFn, renderRowFn)
	local container = _G.CreateFrame("Frame", nil, parent)
	container:SetSize(width, height)
	SetFlatBackdrop(container, COLORS.inputBg, COLORS.border)
	container:EnableMouseWheel(true)

	local visibleCount = max(1, floor((height - 6) / rowHeight))
	local list = {
		frame = container,
		rows = {},
		data = {},
		offset = 0,
		visibleCount = visibleCount,
	}

	local emptyLabel = CreateLabel(container, emptyText or "", "GameFontHighlightSmall", COLORS.dim)
	emptyLabel:SetPoint("CENTER", 0, 0)
	emptyLabel:SetJustifyH("CENTER")
	list.emptyLabel = emptyLabel

	local scrollBar = CreateSlimScrollBar(container, function(val)
		if val ~= list.offset then
			list.offset = val
			list:Refresh()
		end
	end)
	scrollBar:SetPoint("TOPRIGHT", -3, -3)
	scrollBar:SetPoint("BOTTOMRIGHT", -3, 3)
	list.scrollBar = scrollBar

	for i = 1, visibleCount do
		local row = _G.CreateFrame("Frame", nil, container)
		row:SetPoint("TOPLEFT", 3, -3 - (i - 1) * rowHeight)
		row:SetPoint("TOPRIGHT", -14, -3 - (i - 1) * rowHeight)
		row:SetHeight(rowHeight - 1)
		SetFlatBackdrop(row, (i % 2 == 0) and COLORS.rowAltBg or COLORS.rowBg, {0, 0, 0, 0})
		row._baseBg = (i % 2 == 0) and COLORS.rowAltBg or COLORS.rowBg
		if createRowFn then createRowFn(row) end
		row:Hide()
		list.rows[i] = row
	end

	function list:Refresh()
		local total = #self.data
		local maxOffset = max(0, total - self.visibleCount)
		if self.offset > maxOffset then self.offset = maxOffset end
		if self.offset < 0 then self.offset = 0 end

		self.scrollBar:SetMinMaxValues(0, maxOffset)
		self.scrollBar:SetValue(self.offset)
		if maxOffset > 0 then
			self.scrollBar:Show()
		else
			self.scrollBar:Hide()
		end

		if total == 0 then
			self.emptyLabel:Show()
		else
			self.emptyLabel:Hide()
		end

		for i = 1, self.visibleCount do
			local idx = self.offset + i
			local row = self.rows[i]
			local item = self.data[idx]
			if item then
				row._item = item
				row:Show()
				if renderRowFn then renderRowFn(row, item, idx) end
			else
				row._item = nil
				row:Hide()
			end
		end
	end

	function list:SetData(items, keepOffset)
		self.data = items or {}
		if not keepOffset then self.offset = 0 end
		self:Refresh()
	end

	function list:SetEmptyText(t)
		self.emptyLabel:SetText(t or "")
	end

	container:SetScript("OnMouseWheel", function(_, delta)
		local total = #list.data
		local maxOffset = max(0, total - list.visibleCount)
		if maxOffset <= 0 then return end
		local step = delta > 0 and -2 or 2
		local nextVal = max(0, min(maxOffset, list.offset + step))
		if nextVal ~= list.offset then
			list.offset = nextVal
			list:Refresh()
		end
	end)

	return list
end

--------------- Main UI Construction ---------------
local ui = {
	frame = nil,
	activeTab = "general",
	kwFilter = "all",
	kwSearch = "",
	lootType = "ITEMS",
	lootFilter = "all",
	logFilter = "all",
	logSearch = "",
	linkHookInstalled = false,
	historyRefreshPending = false,
}

local function CreateConfirmModal(parent)
	local overlay = _G.CreateFrame("Frame", nil, parent)
	overlay:SetAllPoints()
	overlay:SetFrameLevel((parent:GetFrameLevel() or 1) + 20)
	overlay:EnableMouse(true)
	SetFlatBackdrop(overlay, {0, 0, 0, 0.65}, {0, 0, 0, 0})
	overlay:Hide()

	local dialog = _G.CreateFrame("Frame", nil, overlay)
	dialog:SetSize(360, 148)
	dialog:SetPoint("CENTER", 0, 10)
	SetFlatBackdrop(dialog, COLORS.windowBg, COLORS.accent)

	local titleFS = CreateLabel(dialog, "", "GameFontNormalLarge", COLORS.accent)
	titleFS:SetPoint("TOPLEFT", 18, -16)
	titleFS:SetPoint("TOPRIGHT", -18, -16)

	local msgFS = CreateLabel(dialog, "", "GameFontHighlight", COLORS.text)
	msgFS:SetPoint("TOPLEFT", 18, -46)
	msgFS:SetPoint("TOPRIGHT", -18, -46)
	if msgFS.SetWordWrap then msgFS:SetWordWrap(true) end

	local cancelBtn = CreateButton(dialog, L["Cancel"], 92, 28, "default", function()
		overlay:Hide()
	end)
	cancelBtn:SetPoint("BOTTOMRIGHT", -16, 14)

	local confirmBtn = CreateButton(dialog, L["Confirm"], 92, 28, "danger", function()
		local cb = overlay._onConfirm
		overlay:Hide()
		if cb then cb() end
	end)
	confirmBtn:SetPoint("RIGHT", cancelBtn, "LEFT", -10, 0)

	function overlay:ShowConfirm(title, message, onConfirm)
		titleFS:SetText(title or L["ConfirmAction"])
		msgFS:SetText(message or "")
		self._onConfirm = onConfirm
		self:Show()
	end

	return overlay
end

local function CreateImportExportModal(parent, onAfterTransfer)
	local overlay = _G.CreateFrame("Frame", nil, parent)
	overlay:SetAllPoints()
	overlay:SetFrameLevel((parent:GetFrameLevel() or 1) + 18)
	overlay:EnableMouse(true)
	SetFlatBackdrop(overlay, {0, 0, 0, 0.65}, {0, 0, 0, 0})
	overlay:Hide()

	local dialog = _G.CreateFrame("Frame", nil, overlay)
	dialog:SetSize(520, 310)
	dialog:SetPoint("CENTER", 0, 0)
	SetFlatBackdrop(dialog, COLORS.windowBg, COLORS.accent)

	local titleFS = CreateLabel(dialog, L["StringIO"], "GameFontNormalLarge", COLORS.accent)
	titleFS:SetPoint("TOPLEFT", 18, -14)

	local closeBtn = CreateButton(dialog, "×", 26, 26, "ghost", function() overlay:Hide() end)
	closeBtn:SetPoint("TOPRIGHT", -10, -10)

	local hintFS = CreateLabel(dialog, L["ImportExportHint"], "GameFontHighlightSmall", COLORS.muted)
	hintFS:SetPoint("TOPLEFT", 18, -40)
	hintFS:SetPoint("TOPRIGHT", -18, -40)

	local scrollHolder = _G.CreateFrame("Frame", nil, dialog)
	scrollHolder:SetPoint("TOPLEFT", 18, -62)
	scrollHolder:SetPoint("BOTTOMRIGHT", -18, 72)
	SetFlatBackdrop(scrollHolder, COLORS.inputBg, COLORS.border)

	local sf = _G.CreateFrame("ScrollFrame", nil, scrollHolder)
	sf:SetPoint("TOPLEFT", 6, -6)
	sf:SetPoint("BOTTOMRIGHT", -6, 6)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, delta)
		local cur = self:GetVerticalScroll() or 0
		local maxS = self.GetVerticalScrollRange and self:GetVerticalScrollRange() or 0
		self:SetVerticalScroll(max(0, min(maxS, cur - delta * 24)))
	end)

	local editBox = _G.CreateFrame("EditBox", nil, sf)
	editBox:SetWidth(468)
	editBox:SetHeight(160)
	editBox:SetMultiLine(true)
	editBox:SetAutoFocus(false)
	editBox:SetFontObject("ChatFontNormal")
	editBox:SetTextColor(COLORS.text[1], COLORS.text[2], COLORS.text[3], 1)
	editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	sf:SetScrollChild(editBox)

	scrollHolder:EnableMouse(true)
	scrollHolder:SetScript("OnMouseDown", function() editBox:SetFocus() end)

	local statusFS = CreateLabel(dialog, "", "GameFontHighlightSmall", COLORS.muted)
	statusFS:SetPoint("BOTTOMLEFT", 18, 48)
	statusFS:SetPoint("BOTTOMRIGHT", -18, 48)

	local exportBtn = CreateButton(dialog, L["ExportAction"], 130, 28, "primary", function()
		local str = C:ExportBlackWords()
		if onAfterTransfer then onAfterTransfer() end
		editBox:SetText(str)
		editBox:SetFocus()
		if editBox.HighlightText then editBox:HighlightText() end
		statusFS:SetTextColor(COLORS.success[1], COLORS.success[2], COLORS.success[3], 1)
		statusFS:SetText(L["ExportReadyHint"])
	end)
	exportBtn:SetPoint("BOTTOMLEFT", 18, 14)

	local importBtn = CreateButton(dialog, L["ImportAction"], 130, 28, "default", function()
		local ok, added, failed, msg = C:ImportBlackWords(editBox:GetText() or "")
		if ok then
			statusFS:SetTextColor(COLORS.success[1], COLORS.success[2], COLORS.success[3], 1)
			statusFS:SetText(format(L["ImportDetailResult"], added, failed))
			if onAfterTransfer then onAfterTransfer() end
		else
			statusFS:SetTextColor(COLORS.danger[1], COLORS.danger[2], COLORS.danger[3], 1)
			statusFS:SetText(msg or L["StringHashMismatch"])
		end
	end)
	importBtn:SetPoint("LEFT", exportBtn, "RIGHT", 10, 0)

	local doneBtn = CreateButton(dialog, L["Close"], 80, 28, "default", function()
		overlay:Hide()
	end)
	doneBtn:SetPoint("BOTTOMRIGHT", -18, 14)

	function overlay:OpenModal()
		editBox:SetText("")
		statusFS:SetText("")
		self:Show()
	end

	return overlay
end

local function FormatBlockedCount(count)
	local digits = tostring(count)
	while true do
		local grouped, changed = digits:gsub("^(%d+)(%d%d%d)", "%1,%2")
		if changed == 0 then return digits end
		digits = grouped
	end
end

local function RefreshHeaderAndSidebar()
	if not ui.frame then return end
	local stats = C:GetGeneralStats()
	if ui.pause then
		ui.pause:SetLabel(C.paused and "|cffff8844"..L["Paused"].."|r" or L["Pause"])
		SetBorderColor(ui.pause, C.paused and COLORS.danger or COLORS.border)
	end
	if ui.navBadges.system then
		local count = 0
		for _ in pairs(C.db.systemWordList) do count = count + 1 end
		ui.navBadges.system:SetText(tostring(count))
	end
	if ui.headerBadge then
		ui.headerBadge:SetText(format(L["SessionBlockedBadge"], FormatBlockedCount(stats.blockedCount)))
	end
	if ui.navBadges then
		if ui.navBadges.learn then ui.navBadges.learn:SetText(tostring(C:GetAutoLearnStats().active)) end
		if ui.navBadges.players then ui.navBadges.players:SetText(tostring(stats.manualPlayerCount)) end
		if ui.navBadges.keywords then ui.navBadges.keywords:SetText(tostring(stats.keywordCount)) end
		if ui.navBadges.log then ui.navBadges.log:SetText(tostring(stats.historyCount)) end
		if ui.navBadges.loot then
			local _, lootCounts = C:GetLootEntries("all")
			ui.navBadges.loot:SetText(tostring(lootCounts.all))
		end
	end
end

local function CreateChoiceModal(page, onSelect)
	local overlay = _G.CreateFrame("Frame", nil, page)
	overlay:SetAllPoints()
	overlay:SetFrameLevel(page:GetFrameLevel()+20)
	overlay:EnableMouse(true)
	SetFlatBackdrop(overlay, {0,0,0,0.6}, {0,0,0,0})
	overlay:Hide()
	page:SetScript("OnHide", function() overlay:Hide() end)
	if overlay.SetPropagateKeyboardInput then
		overlay:SetScript("OnKeyDown", function(self, key)
			if not InCombatLockdown() then self:SetPropagateKeyboardInput(key ~= "ESCAPE") end
			if key == "ESCAPE" then self:Hide() end
		end)
	end
	local panel = _G.CreateFrame("Frame", nil, overlay)
	panel:SetSize(252, 196)
	panel:SetPoint("CENTER")
	SetFlatBackdrop(panel, COLORS.windowBg, COLORS.accent)
	local title = CreateLabel(panel, "", "GameFontNormal", COLORS.accent)
	title:SetPoint("TOPLEFT", 16, -16)
	CreateButton(panel, "×", 24, 22, "default", function() overlay:Hide() end):SetPoint("TOPRIGHT", -10, -10)
	local options = {}
	for i, pair in ipairs(C:GetLanguageChoices()) do
		local code = pair[1]
		local btn = CreatePill(panel, pair[2], 220, 28, function()
			overlay:Hide()
			if code ~= C.db.language then onSelect(code) end
		end)
		btn:SetPoint("TOPLEFT", 16, -44-(i-1)*35)
		options[code] = btn
	end
	function overlay:Open()
		if self.SetPropagateKeyboardInput and not InCombatLockdown() then
			self:SetPropagateKeyboardInput(true)
			self:EnableKeyboard(true)
		end
		title:SetText(L["Language"])
		options.auto:SetLabel(L["LanguageAuto"])
		for code, btn in pairs(options) do btn:SetActive(code == C.db.language) end
		self:Show()
	end
	return overlay
end

local function BuildGeneralPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()

	local sf = _G.CreateFrame("ScrollFrame", nil, page)
	sf:SetPoint("TOPLEFT", 0, 0)
	sf:SetPoint("BOTTOMRIGHT", -12, 0)
	sf:EnableMouseWheel(true)

	local content = _G.CreateFrame("Frame", nil, sf)
	content:SetWidth(548)
	sf:SetScrollChild(content)

	local scrollBar = CreateSlimScrollBar(page, function(val)
		sf:SetVerticalScroll(val)
	end)
	scrollBar:SetPoint("TOPRIGHT", 0, 0)
	scrollBar:SetPoint("BOTTOMRIGHT", 0, 0)

	local summary = _G.CreateFrame("Frame", nil, content)
	summary:SetSize(548, 52)
	summary:SetPoint("TOPLEFT", 0, 0)
	SetFlatBackdrop(summary, COLORS.cardBg, COLORS.border)
	local statFilters = CreateLabel(summary, "", "GameFontHighlight", COLORS.text)
	statFilters:SetPoint("LEFT", 16, 0)
	local statKeywords = CreateLabel(summary, "", "GameFontHighlight", COLORS.text)
	statKeywords:SetPoint("LEFT", 210, 0)
	CreateButton(summary, L["ViewBlockedLog"], 110, 26, "primary", function()
		ui:SelectTab("log")
	end):SetPoint("RIGHT", -12, 0)

	local languageButton, languageHint, modal
	local function CreateLanguageRow(card)
		local row = _G.CreateFrame("Frame", nil, card)
		row:SetHeight(46)
		CreateLabel(row, L["Language"], "GameFontNormal", COLORS.text):SetPoint("TOPLEFT", 12, -5)
		languageHint = CreateLabel(row, L["SubLanguage"], "GameFontHighlightSmall", COLORS.muted)
		languageHint:SetPoint("TOPLEFT", 12, -22)
		languageHint:SetWidth(338)
		SingleLine(languageHint)
		languageButton = CreateButton(row, "", 166, 26, "default", function()
			if not modal then
				modal = CreateChoiceModal(page, function(code)
					C:SetSetting("language", code)
					languageHint:SetText(L["LanguageReloadHint"])
					print("|cffff9933ECF|r "..L["LanguageReloadHint"])
				end)
			end
			modal:Open()
		end)
		languageButton:SetPoint("RIGHT", -12, 0)
		return row
	end

	local cards = {}
	local rows = {}
	local steppers = {}
	local function CreateStepper(card, item)
		local row = _G.CreateFrame("Frame", nil, card)
		row:SetHeight(item.height)
		CreateLabel(row, item.title, "GameFontHighlightSmall", COLORS.muted):SetPoint("LEFT", 36, 0)
		local function Step(delta, x)
			local btn = CreateButton(row, delta > 0 and "+" or "-", 24, 22, "default", function()
				C:SetSetting(item.key, C:GetSetting(item.key) + delta)
			end)
			btn:SetPoint("LEFT", x, 0)
			return btn
		end
		local down, up = Step(-item.step, 212), Step(item.step, 310)
		local label = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.text)
		label:SetPoint("CENTER", row, "LEFT", 273, 0)
		if item.key == "uiScale" then
			CreateButton(row, L["ResetLayout"], 128, 24, "default", function()
				C:ResetWindowLayout()
			end):SetPoint("RIGHT", -12, 0)
		end
		steppers[#steppers+1] = function()
			local value = C:GetSetting(item.key)
			local disabled = item.depends and not C.db[item.depends]
			label:SetText(format(item.fmt, floor(value * item.factor + 0.5)))
			label:SetAlpha(disabled and 0.4 or 1)
			down:SetDisabledState(disabled or value <= item.low)
			up:SetDisabledState(disabled or value >= item.high)
		end
		return row
	end

	local instanceStatus
	local function AddSectionCard(title, items)
		local card = _G.CreateFrame("Frame", nil, content)
		card:SetWidth(548)
		local sectionRows = {}
		cards[#cards+1] = {frame=card, rows=sectionRows}
		SetFlatBackdrop(card, COLORS.cardBg, COLORS.borderDim)

		local header = CreateLabel(card, title, "GameFontNormal", COLORS.accent)
		header:SetPoint("TOPLEFT", 14, -10)

		local divider = card:CreateTexture(nil, "BORDER")
		divider:SetPoint("TOPLEFT", 12, -28)
		divider:SetPoint("TOPRIGHT", -12, -28)
		divider:SetHeight(1)
		SetColorTex(divider, COLORS.borderDim)

		for _, item in ipairs(items) do
			local row
			if item.key == "instanceStatus" then
				row = _G.CreateFrame("Frame", nil, card)
				instanceStatus = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.muted)
				instanceStatus:SetPoint("LEFT", 10, 0)
				instanceStatus:SetWidth(510)
				SingleLine(instanceStatus)
			elseif item.key == "language" then
				row = CreateLanguageRow(card)
			elseif item.step then
				row = CreateStepper(card, item)
			else
				row = CreateOptionRow(card, item.title, item.subtitle, item.tooltip, item, function(checked)
					C:SetSetting(item.key, checked)
				end)
				rows[item.key] = row
			end
			sectionRows[#sectionRows+1] = {frame=row, height=item.height or 40}
		end
	end

	AddSectionCard(L["SectionChatClean"], {
		{key = "enableDND", title = L["DND"], subtitle = L["SubDND"], tooltip = L["DNDfilterTooltip"]},
		{key = "enableSymbolFilter", title = L["Symbols"], subtitle = L["SymbolHint"], tooltip = L["SymbolHint"]},
		{key = "enableEmoteTagFilter", title = L["EmoteTags"], subtitle = L["EmoteTagsHint"], tooltip = L["EmoteTagsTooltip"]},
		{key = "emoteTagThreshold", depends = "enableEmoteTagFilter", title = L["LinkThreshold"], height = 30, step = 1, low = 2, high = 6, fmt = L["EmoteCountFmt"], factor = 1},
		{key = "enableItemLinkFilter", title = L["ItemLinks"], subtitle = L["ItemLinksHint"], tooltip = L["ItemLinksTooltip"]},
		{key = "itemLinkThreshold", depends = "enableItemLinkFilter", title = L["LinkThreshold"], height = 30, step = 1, low = 2, high = 6, fmt = L["LinksFmt"], factor = 1},
		{key = "enableTradeLinkFilter", title = L["TradeLinks"], subtitle = L["TradeLinksHint"], tooltip = L["TradeLinksTooltip"]},
		{key = "tradeLinkThreshold", depends = "enableTradeLinkFilter", title = L["LinkThreshold"], height = 30, step = 1, low = 1, high = 6, fmt = L["LinksFmt"], factor = 1},
		{key="enableCityAdFilter", title=L["CityAdTitle"], subtitle=L["CityAdHint"]},
		{key="enableRestBuffFilter", title=L["RestBuffTitle"], subtitle=L["RestBuffHint"]},
		{key = "enableCFA", title = L["Achievement"], subtitle = L["SubAchievement"], tooltip = L["AchievementFilterTooltip"]},
		{key = "enableAggressive", title = L["Aggressive"], subtitle = L["SubAggressive"], tooltip = L["AggressiveTooltip"], dangerTag = L["HighFalsePositiveTag"]},
		{key = "enableMSF", title = L["MonsterSay"], subtitle = L["SubMonsterSay"], tooltip = L["MonsterSayFilterTooltip"]},
		{key = "enableLanguage", title = L["BlockOtherLanguages"], subtitle = L["SubOtherLanguages"], tooltip = L["BlockOtherLanguagesTooltip"]},
	})

	AddSectionCard(L["RepeatOptions"], {
		{key = "enableRepeat", title = L["RepeatFilter"], subtitle = L["SubRepeatFilter"], tooltip = L["RepeatFilterTooltips"]},
		{key = "enableCrossRepeat", title = L["Cross"], subtitle = L["CrossHint"], tooltip = L["CrossHint"]},
		{key = "enableMergeRepeat", title = L["MergeRepeat"], subtitle = L["SubMergeRepeat"], tooltip = L["MergeRepeatTooltip"]},
		{key = "enableBurstFilter", title = L["BurstFilter"], subtitle = L["SubBurstFilter"], tooltip = L["BurstFilterTooltip"]},
	})

	local function Card(title, height)
		local card = _G.CreateFrame("Frame", nil, content)
		card:SetSize(548, height)
		cards[#cards+1] = {frame=card, height=height}
		SetFlatBackdrop(card, COLORS.cardBg, COLORS.borderDim)
		CreateLabel(card, title, "GameFontNormal", COLORS.accent):SetPoint("TOPLEFT", 14, -12)
		return card
	end

	local window = Card(L["Window"], 40)
	local seconds = CreateLabel(window, "", "GameFontHighlight", COLORS.text)
	seconds:SetPoint("RIGHT", -56, 0)
	local function Step(delta, x)
		local button = CreateButton(window, delta > 0 and "+" or "-", 24, 24, "default", function()
			C:SetSetting("crossRepeatWindow", C.db.crossRepeatWindow + delta)
		end)
		button:SetPoint("RIGHT", x, 0)
		return button
	end
	local minus, plus = Step(-1, -108), Step(1, -12)
	local matrixTop
	local matrix = Card(L["Matrix"], 252)
	function page:JumpToChannels()
		sf:SetVerticalScroll(matrixTop)
		scrollBar:SetValue(matrixTop)
	end
	local cells = {}
	for col, rule in ipairs({"keyword", "repeat"}) do
		local x = 220 + col * 110
		CreateLabel(matrix, L["Rule_"..rule], "GameFontNormal", COLORS.text):SetPoint("TOPLEFT", x, -12)
		for i, group in ipairs({"channel","say","whisper","party","raid","instance"}) do
			local top = -34 - (i-1)*28
			if col == 1 then
				CreateLabel(matrix, L["Channel_"..group], "GameFontHighlight", COLORS.text):SetPoint("TOPLEFT", 14, top-5)
			end
			local box = CreateCompactCheckbox(matrix, "", nil, function(value)
				C.db.channelMatrix[group][rule] = value
			end)
			box:SetWidth(24)
			box:SetPoint("TOPLEFT", x+16, top)
			cells[#cells+1] = function()
				local enabled = rule ~= "repeat" or C.db.enableRepeat or C.db.enableCrossRepeat or C.db.enableMergeRepeat or C.db.enableBurstFilter
				box:SetChecked(C:IsChannelRuleEnabled(group, rule))
				box:EnableMouse(enabled)
				box:SetAlpha(enabled and 1 or 0.35)
			end
		end
	end
	local divider = matrix:CreateTexture(nil,"BORDER")
	divider:SetPoint("TOPLEFT",14,-205)
	divider:SetSize(520,1)
	SetColorTex(divider,COLORS.borderDim)
	CreateLabel(matrix,L["AllowChannels"],"GameFontHighlight",COLORS.text):SetPoint("TOPLEFT",14,-221)
	local channels=CreateInputBox(matrix,330,26,L["AllowHint"])
	channels:SetPoint("TOPLEFT",124,-215)
	local function SaveChannels()
		local text=channels:GetText() or ""
		if text~=C:GetAllowChannelsText() then C:SetAllowChannelsFromText(text) end
		channels:SetText(C:GetAllowChannelsText())
	end
	local lost=channels:GetScript("OnEditFocusLost")
	channels:SetScript("OnEditFocusLost",function(self) lost(self); SaveChannels() end)
	channels:SetScript("OnEnterPressed",function(self) SaveChannels(); self:ClearFocus() end)
	CreateButton(matrix,L["Save"],72,26,"default",SaveChannels):SetPoint("TOPRIGHT",-14,-215)
	cells[#cells+1]=function()
		if not channels:HasFocus() then channels:SetText(C:GetAllowChannelsText()) end
	end
	local relations = Card(L["Exemptions"], 94)
	local exemptionHint = CreateLabel(relations, L["ExemptionHint"], "GameFontHighlightSmall", COLORS.muted)
	exemptionHint:SetPoint("TOPLEFT", 14, -34)
	exemptionHint:SetWidth(520)
	SingleLine(exemptionHint)
	for i, key in ipairs({"friends", "guild", "group"}) do
		local box = CreateCompactCheckbox(relations, L["Ex_"..key], nil, function(value)
			C.db.exemptions[key] = value
		end)
		box:SetWidth(170)
		box:SetPoint("TOPLEFT", 14+(i-1)*174, -56)
		cells[#cells+1] = function() box:SetChecked(C.db.exemptions[key]) end
	end
	local bubble = Card(L["Bubble"], 104)
	for i, mode in ipairs({"off", "smart", "city", "all"}) do
		local pill = CreatePill(bubble, L["Bubble_"..mode], 124, 26, function() C:SetSetting("bubbleMode", mode) end)
		pill:SetPoint("TOPLEFT", 14+(i-1)*132, -34)
		cells[#cells+1] = function() pill:SetActive(C.db.bubbleMode == mode) end
	end
	local zone = CreateLabel(bubble, "", "GameFontHighlightSmall", COLORS.muted)
	zone:SetPoint("TOPLEFT", 14, -74)
	zone:SetWidth(520)
	SingleLine(zone)
	function C:OnBubbleChanged()
		zone:SetText(format(L["Zone"], self.bubbleZone or "?") .. (self.db.bubbleMode=="smart" and L["SmartZone"] or self.bubbleHidden and L["Hidden"] or ""))
	end

	AddSectionCard(L["SectionInstanceChannels"], {
		{key="hidePublicInDungeon", title=L["HideDungeon"], subtitle=L["PublicSub"]},
		{key="hidePublicInBattleground", title=L["HideBattleground"], subtitle=L["GroupSub"]},
		{key="instanceStatus", height=24},
	})
	function C:OnInstanceChannelsChanged()
		local text = L["Instance_" .. (self.instanceKind or "none")]
		if self.instancePublicHidden then
			text = text .. format(L["ChannelsHidden"], #self.db.instanceHiddenChannels)
		elseif #self.db.instanceHiddenChannels > 0 then
			text = text .. " · " .. L["ChannelsPending"]
		end
		instanceStatus:SetText(text)
	end

	AddSectionCard(L["SectionSocialAddons"], {
		{key = "enableInvite", title = L["BlockStrangersInvite"], subtitle = L["SubStrangersInvite"], tooltip = L["BlockStrangersInviteTooltip"]},
		{key = "enableCommunity", title = L["BlockCommunityInvite"], subtitle = L["SubCommunityInvite"], tooltip = L["BlockCommunityInviteTooltip"]},
		{key = "addonRAF", title = L["RaidAlert"], subtitle = L["SubRaidAlert"], tooltip = L["RaidAlertFilterTooltip"]},
		{key = "addonQRF", title = L["QuestReport"], subtitle = L["SubQuestReport"], tooltip = L["QuestReportFilterTooltip"]},
	})

	AddSectionCard(L["SectionInterface"], {
		{key = "minimapButton", title = L["MinimapButton"], subtitle = L["SubMinimapButton"], tooltip = L["MinimapButtonTooltip"]},
		{key = "uiScale", title = L["WindowScale"], height = 34, step = 0.05, low = 0.8, high = 1.25, fmt = "%d%%", factor = 100},
		{key = "language", height = 46},
	})

	local totalHeight
	local function LayoutCards()
		local offset = 62
		for _, card in ipairs(cards) do
			local frame = card.frame
			if frame == matrix then matrixTop = offset end
			frame:ClearAllPoints()
			frame:SetPoint("TOPLEFT", 0, -offset)
			local height = card.height
			if card.rows then
				height = 32
				for _, entry in ipairs(card.rows) do
					local row = entry.frame
					local sub = row.subFS
					local measured = sub and sub.GetStringHeight and sub:GetStringHeight() or 0
					local h = measured > 16 and max(entry.height, floor(measured + 30)) or entry.height
					row:ClearAllPoints()
					row:SetPoint("TOPLEFT", 4, -height)
					row:SetPoint("TOPRIGHT", -4, -height)
					row:SetHeight(h)
					height = height + h
				end
				height = height + 8
				frame:SetHeight(height)
			end
			offset = offset + height + 10
		end
		totalHeight = offset
		content:SetHeight(totalHeight)
		local viewH = sf:GetHeight()
		if not viewH or viewH <= 0 then viewH = 462 end
		local maxScroll = max(0, totalHeight - viewH)
		scrollBar:SetMinMaxValues(0, maxScroll)
		if maxScroll > 0 then scrollBar:Show() else scrollBar:Hide() end
		local scroll = min(sf:GetVerticalScroll() or 0, maxScroll)
		sf:SetVerticalScroll(scroll)
		scrollBar:SetValue(scroll)
	end
	LayoutCards()

	sf:SetScript("OnMouseWheel", function(self, delta)
		local viewH = self:GetHeight()
		if not viewH or viewH <= 0 then viewH = 462 end
		local maxScroll = max(0, totalHeight - viewH)
		if maxScroll <= 0 then return end
		local cur = self:GetVerticalScroll() or 0
		local nextVal = max(0, min(maxScroll, cur - delta * 32))
		self:SetVerticalScroll(nextVal)
		scrollBar:SetValue(nextVal)
	end)

	function page:RefreshStats()
		local stats = C:GetGeneralStats()
		statFilters:SetText(format(L["SummaryEnabledFilters"], stats.enabledFilters, stats.totalFilters))
		statKeywords:SetText(format(L["SummaryKeywords"], stats.keywordCount))
	end

	function page:Refresh()
		self:RefreshStats()
		languageButton:SetLabel(C:GetLanguageDisplayLabel(C.db.language).."  ›")
		for key, row in pairs(rows) do
			row:SetChecked(C:GetSetting(key))
		end
		for _, update in ipairs(steppers) do update() end
		for _, update in ipairs(cells) do update() end
		local n = C.db.crossRepeatWindow
		seconds:SetText(format(L["Seconds"], n))
		minus:SetDisabledState(not C.db.enableCrossRepeat or n <= 5)
		plus:SetDisabledState(not C.db.enableCrossRepeat or n >= 60)
		C:OnBubbleChanged()
		C:OnInstanceChannelsChanged()
		LayoutCards()
		RefreshHeaderAndSidebar()
	end

	return page
end

local function KeywordModal(page,height)
	local overlay = _G.CreateFrame("Frame", nil, page)
	overlay:SetAllPoints()
	overlay:SetFrameLevel(page:GetFrameLevel()+20)
	overlay:EnableMouse(true)
	SetFlatBackdrop(overlay, {0,0,0,0.60}, {0,0,0,0})
	overlay:Hide()
	local previous=page:GetScript("OnHide")
	page:SetScript("OnHide", function(self)
		overlay:Hide()
		if previous then previous(self) end
	end)

	local panel = _G.CreateFrame("Frame", nil, overlay)
	panel:SetSize(492, height)
	panel:SetPoint("CENTER", 0, 0)
	SetFlatBackdrop(panel, COLORS.windowBg, COLORS.accent)
	return overlay,panel
end

local function CreateAllowWordsModal(page)
	local overlay,panel=KeywordModal(page,316)
	local title=CreateLabel(panel,"","GameFontNormalLarge",COLORS.accent)
	title:SetPoint("TOPLEFT",16,-14)
	local help=CreateLabel(panel,L["AllowHelp"],"GameFontHighlightSmall",COLORS.muted)
	help:SetPoint("TOPLEFT",16,-44)
	help:SetWidth(460)
	help:SetWordWrap(true)
	local holder=_G.CreateFrame("Frame",nil,panel)
	holder:SetSize(460,182)
	holder:SetPoint("TOPLEFT",16,-78)
	holder:EnableMouse(true)
	local scroller=_G.CreateFrame("ScrollFrame",nil,holder)
	scroller:SetSize(452,174)
	scroller:SetPoint("CENTER")
	scroller:EnableMouseWheel(true)
	scroller:SetScript("OnMouseWheel",function(self,d)
		self:SetVerticalScroll(max(0,min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-d*18)))
	end)
	local input=CreateInputBox(scroller,452,174,"",holder)
	input:SetMultiLine(true)
	scroller:SetScrollChild(input)
	local function focus() input:SetFocus() end
	holder:SetScript("OnMouseDown",focus)
	scroller:EnableMouse(true)
	scroller:SetScript("OnMouseDown",focus)
	input:SetScript("OnCursorChanged",function(_,_,y,_,h)
		local offset=scroller:GetVerticalScroll()
		if -y<offset then scroller:SetVerticalScroll(-y)
		elseif -y+h>offset+174 then scroller:SetVerticalScroll(-y+h-174) end
	end)
	local function commit(text)
		C:SetAllowWordsFromText(text)
		overlay:Hide()
		page:RefreshFooter()
	end
	CreateButton(panel,L["ClearUp"],90,26,"default",function() commit("") end):SetPoint("BOTTOMLEFT",16,14)
	CreateButton(panel,L["Save"],90,26,"primary",function() commit(input:GetText()) end):SetPoint("BOTTOMRIGHT",-114,14)
	CreateButton(panel,L["Cancel"],90,26,"default",function() overlay:Hide() end):SetPoint("BOTTOMRIGHT",-16,14)
	function overlay:Open()
		title:SetText(format(L["AllowCount"],C:GetAllowWordCount()))
		input:SetText((C:GetAllowWordsText():gsub(", ","\n")))
		self:Show()
		scroller:SetVerticalScroll(0)
	end
	return overlay
end

local function CreatePairTesterModal(page)
	local overlay,panel=KeywordModal(page,360)
	CreateLabel(panel,L["Compare"],"GameFontNormalLarge",COLORS.accent):SetPoint("TOPLEFT",16,-16)
	local a=CreateInputBox(panel,460,28,L["PairA"])
	local b=CreateInputBox(panel,460,28,L["PairB"])
	a:SetPoint("TOPLEFT",16,-50)
	b:SetPoint("TOPLEFT",16,-88)
	local sf=_G.CreateFrame("ScrollFrame",nil,panel)
	sf:SetPoint("TOPLEFT",16,-130)
	sf:SetSize(460,172)
	local content=_G.CreateFrame("Frame",nil,sf)
	content:SetWidth(460)
	sf:SetScrollChild(content)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel",function(self,d)
		self:SetVerticalScroll(max(0,min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-d*24)))
	end)
	local result=CreateLabel(content,"","GameFontHighlight",COLORS.text)
	result:SetWidth(452)
	result:SetPoint("TOPLEFT")
	result:SetWordWrap(true)
	local function Update()
		local left,right=a:GetText() or "",b:GetText() or ""
		local text=L["PairA"].." + "..L["PairB"]
		if left~="" and right~="" then
			local data=C:TestMessagePair(left,right)
			if data.left then
				local function describe(label,e)
					return label.." · "..e.preview.."\n"..L["GuardLabel"].." · "..e.guard:gsub("|"," / ")
				end
				text=L[data.duplicate and "PairDuplicate" or "PairDifferent"].." · "..data.reason.."\n\n"..
					describe(L["PairA"],data.left).."\n\n"..describe(L["PairB"],data.right)
			else
				text=L["PairA"].." · "..(data.a.reason or L["RuleTesterPassed"]).."\n\n"..
					L["PairB"].." · "..(data.b.reason or L["RuleTesterPassed"])
			end
		end
		result:SetText(text)
		content:SetHeight(max(172,result:GetStringHeight() or 0))
		sf:SetVerticalScroll(0)
	end
	a._onChanged,b._onChanged=Update,Update
	CreateButton(panel,L["Close"],88,26,"default",function() overlay:Hide() end):SetPoint("BOTTOMRIGHT",-16,14)
	function overlay:Open(text)
		b:SetText("")
		a:SetText(text or "")
		self:Show()
		Update()
	end
	return overlay
end

local function CreatePresetKeywordsModal(page, onImport)
	local overlay,panel=KeywordModal(page,424)
	CreateLabel(panel, L["KeywordPresets"], "GameFontNormalLarge", COLORS.accent):SetPoint("TOPLEFT", 16, -14)
	CreateLabel(panel, L["PresetHelp"], "GameFontHighlightSmall", COLORS.muted):SetPoint("TOPLEFT", 16, -42)
	local boxes = {}
	local submit = CreateButton(panel, L["MergePresets"], 108, 26, "primary", function()
		local selected = {}
		for id, box in pairs(boxes) do selected[id] = box:GetChecked() end
		overlay:Hide()
		onImport(C:ImportKeywordPresets(selected))
	end)
	submit:SetPoint("BOTTOMRIGHT", -114, 12)
	CreateButton(panel, L["Cancel"], 88, 26, "default", function() overlay:Hide() end):SetPoint("BOTTOMRIGHT", -16, 12)
	local function Update()
		for _, box in pairs(boxes) do
			if box:GetChecked() then return submit:SetDisabledState(false) end
		end
		submit:SetDisabledState(true)
	end
	local sf = _G.CreateFrame("ScrollFrame", nil, panel)
	sf:SetPoint("TOPLEFT", 16, -62)
	sf:SetPoint("BOTTOMRIGHT", -30, 48)
	sf:EnableMouseWheel(true)
	local content = _G.CreateFrame("Frame", nil, sf)
	content:SetWidth(446)
	sf:SetScrollChild(content)
	local bar = CreateSlimScrollBar(panel, function(value) sf:SetVerticalScroll(value) end)
	bar:SetPoint("TOPRIGHT", -14, -62)
	bar:SetPoint("BOTTOMRIGHT", -14, 48)
	local groups, limit = {}, 0
	for i, pack in ipairs(C:GetKeywordPresets()) do
		local box = CreateCompactCheckbox(content, pack.title, nil, Update)
		box:SetWidth(440)
		box:SetChecked(pack.defaultChecked ~= false)
		boxes[pack.id] = box
		local words = {}
		for _, kind in ipairs({"regex", "normal", "lesser"}) do
			for _, word in ipairs(pack[kind] or {}) do words[#words+1] = word end
		end
		local preview = CreateLabel(content, tconcat(words, "、"), "GameFontHighlightSmall", COLORS.muted)
		preview:SetWidth(420)
		preview:SetWordWrap(true)
		preview:SetPoint("TOPLEFT", box, "TOPLEFT", 22, -26)
		groups[i] = {box=box, preview=preview}
	end
	local function Layout()
		local height = 0
		for _, group in ipairs(groups) do
			group.box:ClearAllPoints()
			group.box:SetPoint("TOPLEFT", 0, -height)
			local h = group.preview.GetStringHeight and group.preview:GetStringHeight() or 0
			height = height + 36 + (h > 0 and h or 56)
		end
		content:SetHeight(height)
		local view = sf:GetHeight() or 0
		limit = max(0, height - (view > 0 and view or 314))
		bar:SetMinMaxValues(0, limit)
		bar:SetValue(0)
		sf:SetVerticalScroll(0)
		if limit > 0 then bar:Show() else bar:Hide() end
		Update()
	end
	sf:SetScript("OnMouseWheel", function(_, delta)
		bar:SetValue(max(0, min(limit, bar:GetValue()-delta*32)))
	end)
	overlay:SetScript("OnShow", Layout)
	Layout()
	return overlay
end

local function BuildKeywordsPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()

	-- 1. Add Card
	local addCard = _G.CreateFrame("Frame", nil, page)
	addCard:SetPoint("TOPLEFT", 0, 0)
	addCard:SetPoint("TOPRIGHT", 0, 0)
	addCard:SetHeight(74)
	SetFlatBackdrop(addCard, COLORS.cardBg, COLORS.borderDim)

	local kwInput = CreateInputBox(addCard, 314, 28, L["KeywordInputPlaceholder"])
	kwInput:SetPoint("TOPLEFT", 12, -10)

	local regexCheck = CreateCompactCheckbox(addCard, L["Regex"], L["RegexTooltip"])
	regexCheck:SetSize(64, 24)
	regexCheck:SetPoint("LEFT", kwInput, "RIGHT", 10, 0)

	local lesserCheck = CreateCompactCheckbox(addCard, L["LesserShort"], L["LesserBlackWordTooltip"])
	lesserCheck:SetSize(64, 24)
	lesserCheck:SetPoint("LEFT", regexCheck, "RIGHT", 6, 0)

	local statusLabel = CreateLabel(addCard, L["KeywordAddDefaultHint"], "GameFontHighlightSmall", COLORS.muted)
	SingleLine(statusLabel)
	statusLabel:SetPoint("BOTTOMLEFT", 12, 8)
	statusLabel:SetPoint("BOTTOMRIGHT", -12, 8)

	local function SetFeedback(text, color)
		statusLabel:SetTextColor(color[1], color[2], color[3], 1)
		statusLabel:SetText(text)
	end

	local editingKey, addBtn, cancelBtn
	local function SetEditing(item)
		editingKey = item and item.key
		kwInput:SetWidth(item and 258 or 314)
		kwInput:SetText(editingKey or "")
		regexCheck:SetChecked(item and item.regex)
		lesserCheck:SetChecked(item and item.lesser)
		addBtn:SetWidth(item and 56 or 70)
		addBtn:SetLabel(item and L["Save"] or L["Add"])
		if item then
			cancelBtn:Show()
			SetFeedback(format(L["KeywordEditing"], editingKey), COLORS.accent)
			kwInput:SetFocus()
		else
			cancelBtn:Hide()
			kwInput:ClearFocus()
			SetFeedback(L["KeywordAddDefaultHint"], COLORS.muted)
		end
		kwInput:UpdatePlaceholder()
	end
	function page:CancelEdit()
		if editingKey then
			SetEditing(nil)
			self:RefreshListOnly(true)
		end
	end

	local function SubmitKeywords()
		local raw = kwInput:GetText() or ""
		local isRegex = regexCheck:GetChecked()
		local isLesser = lesserCheck:GetChecked()
		if editingKey then
			local ok, result = C:UpdateBlackWord(editingKey, raw, isRegex, isLesser)
			if not ok then
				SetFeedback(result, COLORS.danger)
				return
			end
			SetEditing(nil)
			SetFeedback(format(L["KeywordUpdated"], result), COLORS.success)
			page:Refresh()
			return
		end
		local added, failed, _, restored = C:BatchAddBlackWords(raw, isRegex, isLesser)
		if added > 0 then
			kwInput:SetText("")
			kwInput:UpdatePlaceholder()
			regexCheck:SetChecked(false)
			lesserCheck:SetChecked(false)
			if restored > 0 then
				SetFeedback(format(L["KeywordRestored"], added, restored, #failed), #failed > 0 and COLORS.accent or COLORS.success)
			elseif #failed > 0 then
				SetFeedback(format(L["KeywordAddPartial"], added, #failed, tconcat(failed, ", ")), COLORS.accent)
			else
				SetFeedback(format(L["BatchAddSuccess"], added), COLORS.success)
			end
			page:Refresh()
		elseif #failed > 0 then
			SetFeedback(format(L["KeywordAddRejected"], tconcat(failed, ", ")), COLORS.danger)
		else
			SetFeedback(L["KeywordEmptyHint"], COLORS.muted)
		end
	end

	addBtn = CreateButton(addCard, L["Add"], 70, 28, "primary", SubmitKeywords)
	addBtn:SetPoint("TOPRIGHT", -12, -10)
	cancelBtn = CreateButton(addCard, L["Cancel"], 52, 28, "default", function() page:CancelEdit() end)
	cancelBtn:SetPoint("RIGHT", addBtn, "LEFT", -6, 0)
	cancelBtn:Hide()
	kwInput:SetScript("OnEscapePressed", function(self)
		if editingKey then page:CancelEdit() else self:ClearFocus() end
	end)
	kwInput:SetScript("OnEnterPressed", SubmitKeywords)

	-- 2. Filter & Action Bar
	local bar = _G.CreateFrame("Frame", nil, page)
	bar:SetPoint("TOPLEFT", 0, -82)
	bar:SetPoint("TOPRIGHT", 0, -82)
	bar:SetHeight(28)

	local pills = {}
	local pillDefs = {
		{key = "all", width = 56},
		{key = "normal", width = 62},
		{key = "lesser", width = 70},
		{key = "regex", width = 64},
		{key = "disabled", width = 52},
	}
	local pillX = 0
	for _, def in ipairs(pillDefs) do
		local p = CreatePill(bar, "", def.width, 26, function()
			ui.kwFilter = def.key
			page:Refresh()
		end)
		p:SetPoint("LEFT", pillX, 0)
		pills[def.key] = p
		pillX = pillX + def.width + 3
	end

	local clearBtn = CreateButton(bar, L["ClearUp"], 48, 26, "danger", function()
		ui.confirmModal:ShowConfirm(
			L["ClearUp"],
			format(L["DoYouWantToClear"], L["BlackList"]),
			function()
				C:ClearBlackWords()
				if editingKey then SetEditing(nil) end
				SetFeedback(L["KeywordsCleared"], COLORS.muted)
				page:Refresh()
			end
		)
	end)
	clearBtn:SetPoint("RIGHT", 0, 0)

	local ioBtn = CreateButton(bar, L["ImportExportBtn"], 80, 26, "default", function()
		ui.ioModal:OpenModal()
	end)
	ioBtn:SetPoint("RIGHT", clearBtn, "LEFT", -5, 0)

	local searchBox = CreateInputBox(bar, 100, 26, L["SearchKeywordsPlaceholder"])
	searchBox:SetPoint("RIGHT", ioBtn, "LEFT", -5, 0)
	searchBox._onChanged = function(_, text)
		ui.kwSearch = text or ""
		page:RefreshListOnly()
	end
	page.searchBox = searchBox

	-- 3. Virtualized Keyword List
	local list = CreateVirtualList(
		page, 562, 208, 25, L["NoKeywordsYet"],
		function(row)
			row.wordFS = CreateLabel(row, "", "GameFontHighlight", COLORS.text)
			row.toggle = CreateCompactCheckbox(row, "", nil, function(value)
				C:SetBlackWordEnabled(row._item.key, value)
				page:RefreshListOnly(true)
				page:RefreshFooter()
			end)
			row.toggle:SetSize(16, 16)
			row.toggle:SetPoint("LEFT", 8, 0)
			row.wordFS:SetPoint("LEFT", 32, 0)
			row.wordFS:SetWidth(222)
			if row.wordFS.SetWordWrap then row.wordFS:SetWordWrap(false) end

			row.tagFS = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.accent)
			row.tagFS:SetPoint("LEFT", 260, 0)
			row.tagFS:SetWidth(106)

			row.countFS = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.dim)
			row.countFS:SetPoint("RIGHT", -84, 0)
			row.countFS:SetJustifyH("RIGHT")

			row.editBtn = CreateButton(row, L["Edit"], 42, 20, "default", function()
				if not row._item then return end
				SetEditing(row._item)
				page:RefreshListOnly(true)
			end)
			row.editBtn:SetPoint("RIGHT", -34, 0)
			row.delBtn = CreateButton(row, "×", 24, 20, "danger", function()
				local item = row._item
				if item and C:RemoveBlackWord(item.key) then
					if editingKey == item.key then SetEditing(nil) end
					SetFeedback(format(L["KeywordRemoved"], item.key), COLORS.muted)
					page:Refresh()
				end
			end)
			row.delBtn:SetPoint("RIGHT", -6, 0)

			row:EnableMouse(true)
			row:SetScript("OnEnter", function(self) SetFillColor(self, COLORS.rowHoverBg) end)
			row:SetScript("OnLeave", function(self)
				SetFillColor(self, self._item and self._item.key == editingKey and COLORS.accentBg or self._baseBg)
			end)
		end,
		function(row, item)
			SetFillColor(row, item.key == editingKey and COLORS.accentBg or row._baseBg)
			row.toggle:SetChecked(not item.disabled)
			row.wordFS:SetAlpha(item.disabled and 0.5 or 1)
			row.wordFS:SetText((item.disabled and "["..L["Disabled"].."] " or "") .. item.key)
			local tags = {}
			if item.lesser then tags[#tags + 1] = "|cffffb84d[" .. L["LesserShort"] .. "]|r" end
			if item.combo then tags[#tags+1] = "|cff55ccf0["..L["Combo"].."]|r" end
			if item.regex then tags[#tags + 1] = "|cffb580ff[" .. L["Regex"] .. "]|r" end
			row.tagFS:SetText(tconcat(tags, " "))
			if item.count and item.count > 0 then
				row.countFS:SetText(format(L["HitCount"], item.count))
			else
				row.countFS:SetText("")
			end
		end
	)
	list.frame:SetPoint("TOPLEFT", 0, -118)

	-- 4. Footer: Options + Rule Tester
	local footer = _G.CreateFrame("Frame", nil, page)
	footer:SetPoint("TOPLEFT", 0, -334)
	footer:SetPoint("BOTTOMRIGHT", 0, 0)
	SetFlatBackdrop(footer, COLORS.cardBg, COLORS.borderDim)

	if C:IsChineseLocale() then
		local modal
		CreateButton(footer, L["KeywordPresets"], 86, 24, "default", function()
			if not modal then
				modal = CreatePresetKeywordsModal(page, function(added, skipped)
					if editingKey then SetEditing(nil) end
					SetFeedback(format(L["PresetResult"], added, skipped), COLORS.success)
					page:Refresh()
				end)
			end
			modal:Show()
		end):SetPoint("TOPRIGHT", -12, -8)
	end

	local allowModal,pairModal
	local chinese=C:IsChineseLocale()
	local allowButton=CreateButton(footer,"",chinese and 92 or 108,24,"default",function()
		allowModal=allowModal or CreateAllowWordsModal(page)
		allowModal:Open()
	end)
	allowButton:SetPoint("TOPRIGHT",chinese and -106 or -12,-8)
	local groupCheck = CreateButton(footer, L["ChannelsLink"], 94, 24, "default", function()
		ui:SelectTab("general")
		ui.pages.general:JumpToChannels()
	end)
	groupCheck:SetSize(94, 24)
	groupCheck:SetPoint("TOPLEFT", 12, -8)

	local cleanupCheck = CreateCompactCheckbox(footer, L["AutoCleanupKeywords"], L["AutoCleanupKeywordsTooltip"], function(val)
		C:SetSetting("autoCleanup", val)
	end)
	cleanupCheck:SetSize(chinese and 110 or 126, 24)
	cleanupCheck:SetPoint("LEFT", groupCheck, "RIGHT", 6, 0)

	local threshLabel = CreateLabel(footer, L["LesserThresholdShort"], "GameFontHighlightSmall", COLORS.muted)
	threshLabel:SetPoint("LEFT", cleanupCheck, "RIGHT", 6, 0)

	local threshValFS = CreateLabel(footer, "3", "GameFontHighlight", COLORS.accent)
	threshValFS:SetJustifyH("CENTER")
	threshValFS:SetWidth(24)

	local minusBtn = CreateButton(footer, "-", 22, 22, "default", function()
		C:SetSetting("lesserBlackWordThreshold", (C:GetSetting("lesserBlackWordThreshold") or 3) - 1)
		page:RefreshFooter()
	end)
	minusBtn:SetPoint("LEFT", threshLabel, "RIGHT", 6, 0)
	threshValFS:SetPoint("LEFT", minusBtn, "RIGHT", 2, 0)

	local plusBtn = CreateButton(footer, "+", 22, 22, "default", function()
		C:SetSetting("lesserBlackWordThreshold", (C:GetSetting("lesserBlackWordThreshold") or 3) + 1)
		page:RefreshFooter()
	end)
	plusBtn:SetPoint("LEFT", threshValFS, "RIGHT", 2, 0)

	local div = footer:CreateTexture(nil, "BORDER")
	div:SetPoint("TOPLEFT", 12, -38)
	div:SetPoint("TOPRIGHT", -12, -38)
	div:SetHeight(1)
	SetColorTex(div, COLORS.borderDim)

	local testTitle = CreateLabel(footer, L["RuleTesterLabel"], "GameFontNormal", COLORS.accent)
	testTitle:SetPoint("TOPLEFT", 12, -49)

	local testInput = CreateInputBox(footer, 368, 26, L["RuleTesterPlaceholder"])
	testInput:SetPoint("LEFT", testTitle, "RIGHT", 8, 0)
	testInput:SetPoint("RIGHT", footer, "RIGHT", -98, 0)
	CreateButton(footer,L["Compare"],78,26,"default",function()
		pairModal=pairModal or CreatePairTesterModal(page)
		pairModal:Open(testInput:GetText())
	end):SetPoint("RIGHT",footer,"TOPRIGHT",-12,-56)

	local testResult = CreateLabel(footer, L["RuleTesterIdle"], "GameFontHighlightSmall", COLORS.muted)
	testResult:SetPoint("TOPLEFT", 12, -82)
	testResult:SetPoint("BOTTOMRIGHT", -12, 8)
	if testResult.SetWordWrap then testResult:SetWordWrap(true) end

	local function UpdateTestResult()
		local text = testInput:GetText() or ""
		if text == "" then
			testResult:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
			testResult:SetText(L["RuleTesterIdle"])
			return
		end
		local res = C:TestMessage(text)
		if res.blocked then
			testResult:SetTextColor(COLORS.danger[1], COLORS.danger[2], COLORS.danger[3], 1)
			testResult:SetText(format(L["RuleTesterBlocked"], res.reason or ""))
		elseif res.rewritten then
			testResult:SetTextColor(COLORS.cyan[1], COLORS.cyan[2], COLORS.cyan[3], 1)
			testResult:SetText(format(L["RuleTesterMerged"], res.rewritten))
		elseif res.matchedKeywords and #res.matchedKeywords > 0 then
			testResult:SetTextColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 1)
			testResult:SetText(format(L["RuleTesterPartialLesser"], #res.matchedKeywords, res.threshold, tconcat(res.matchedKeywords, ", ")))
		else
			testResult:SetTextColor(COLORS.success[1], COLORS.success[2], COLORS.success[3], 1)
			testResult:SetText(L["RuleTesterPassed"])
		end
	end
	testInput._onChanged = UpdateTestResult

	function page:RefreshFooter()
		allowButton:SetLabel(format(L["AllowCount"],C:GetAllowWordCount()))
		cleanupCheck:SetChecked(C:GetSetting("autoCleanup"))
		local thr = C:GetSetting("lesserBlackWordThreshold") or 3
		threshValFS:SetText(tostring(thr))
		minusBtn:SetDisabledState(thr <= 2)
		plusBtn:SetDisabledState(thr >= 5)
		UpdateTestResult()
	end

	function page:RefreshListOnly(keep)
		if editingKey and not C.db.blackWordList[editingKey] then SetEditing(nil) end
		local entries, counts = C:GetBlackWordEntries(ui.kwFilter, ui.kwSearch)
		pills.all:SetLabel(format("%s(%d)", L["FilterAll"], counts.all))
		pills.normal:SetLabel(format("%s(%d)", L["FilterNormal"], counts.normal))
		pills.lesser:SetLabel(format("%s(%d)", L["LesserShort"], counts.lesser))
		pills.disabled:SetLabel(format("%s(%d)", L["DisabledShort"], counts.disabled))
		pills.regex:SetLabel(format("%s(%d)", L["Regex"], counts.regex))
		for k, p in pairs(pills) do p:SetActive(k == ui.kwFilter) end
		clearBtn:SetDisabledState(counts.all == 0)
		list:SetEmptyText(ui.kwSearch ~= "" and L["NoSearchMatches"] or L["NoKeywordsYet"])
		list:SetData(entries, keep)
	end

	function page:Refresh()
		self:RefreshListOnly()
		self:RefreshFooter()
		ui.pages.general:RefreshStats()
		RefreshHeaderAndSidebar()
	end

	function page:FocusSearch(filterKey, query)
		if filterKey then ui.kwFilter = filterKey end
		ui.kwSearch = query or ""
		searchBox:SetText(ui.kwSearch)
		searchBox:UpdatePlaceholder()
		self:Refresh()
	end

	return page
end

local function BuildPlayersPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()
	local panel = _G.CreateFrame("Frame", nil, page)
	panel:SetSize(562, 68)
	panel:SetPoint("TOPLEFT", 0, 0)
	SetFlatBackdrop(panel, COLORS.cardBg, COLORS.borderDim)
	local input = CreateInputBox(panel, 392, 28, L["PlayerPlaceholder"])
	input:SetPoint("TOPLEFT", 12, -8)
	local status = CreateLabel(panel, L["PlayerHelp"], "GameFontHighlightSmall", COLORS.muted)
	status:SetPoint("BOTTOMLEFT", 12, 9)
	status:SetWidth(538)
	status:SetWordWrap(false)
	local function Add()
		local ok, result = C:AddManualBlockedPlayer(input:GetText())
		status:SetText(ok and format(L["PlayerAdded"], result) or result)
		if ok then
			input:SetText("")
			input:UpdatePlaceholder()
		end
	end
	input:SetScript("OnEnterPressed", Add)
	CreateButton(panel, L["AddPlayer"], 136, 28, "primary", Add):SetPoint("TOPRIGHT", -12, -8)
	local replyPanel = _G.CreateFrame("Frame", nil, page)
	replyPanel:SetSize(562, 76)
	replyPanel:SetPoint("TOPLEFT", 0, -76)
	SetFlatBackdrop(replyPanel, COLORS.cardBg, COLORS.borderDim)
	local enabled = CreateCompactCheckbox(replyPanel, L["BlockAutoReplyEnable"], L["BlockAutoReplyHint"], function(value)
		C:SetSetting("enableBlockAutoReply", value)
	end)
	enabled:SetWidth(530)
	enabled:SetPoint("TOPLEFT", 12, -6)
	local reply = CreateInputBox(replyPanel, 458, 28, L["BlockAutoReplyPlaceholder"])
	reply:SetPoint("BOTTOMLEFT", 12, 10)
	local function SaveReply(clearFocus)
		local text = reply:GetText() or ""
		if text ~= C.db.blockAutoReplyText then
			C:SetSetting("blockAutoReplyText", text)
			status:SetText(L["ReplySaved"])
		end
		reply:SetText(C:GetBlockAutoReplyText())
		if clearFocus and reply:HasFocus() then reply:ClearFocus() end
		reply:UpdatePlaceholder()
	end
	local lost = reply:GetScript("OnEditFocusLost")
	reply:SetScript("OnEditFocusLost", function(self)
		lost(self)
		SaveReply()
	end)
	reply:SetScript("OnEnterPressed", function() SaveReply(true) end)
	CreateButton(replyPanel, L["Save"], 72, 28, "primary", function() SaveReply(true) end):SetPoint("BOTTOMRIGHT", -12, 10)

	local search = CreateInputBox(page, 310, 28, L["PlayerSearch"])
	search:SetPoint("TOPLEFT", 0, -160)
	search._onChanged = function() page:Refresh() end
	local count = CreateLabel(page, "", "GameFontHighlightSmall", COLORS.muted)
	count:SetPoint("TOPLEFT", 326, -168)
	local clear = CreateButton(page, L["ClearUp"], 86, 26, "danger", function()
		ui.confirmModal:ShowConfirm(L["ClearUp"], L["ClearPlayers"], function()
			C:ClearManualBlockedPlayers()
			status:SetText(L["PlayerHelp"])
		end)
	end)
	clear:SetPoint("TOPRIGHT", 0, -161)
	local list = CreateVirtualList(page, 562, 266, 28, L["NoPlayers"], function(row)
		row.nameText = CreateLabel(row, "", "GameFontHighlight", COLORS.text)
		row.nameText:SetWidth(335)
		row.nameText:SetWordWrap(false)
		row.nameText:SetPoint("LEFT", 12, 0)
		row.added = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.muted)
		row.added:SetPoint("RIGHT", -48, 0)
		CreateButton(row, "×", 24, 20, "danger", function()
			local item = row._item
			if item and C:RemoveManualBlockedPlayer(item.key) then status:SetText(format(L["PlayerRemoved"], item.name)) end
		end):SetPoint("RIGHT", -6, 0)
	end, function(row, item)
		row.nameText:SetText(item.name)
		local stamp = item.added
		local now = time and time() or 0
		local text = "—"
		if stamp > 0 and stamp <= now then
			if now - stamp < 86400 then text = C:FormatTimeAgo(stamp, now)
			elseif date then text = date("%Y-%m-%d", stamp) end
		end
		row.added:SetText(text)
	end)
	list.frame:SetPoint("TOPLEFT", 0, -196)
	function page:Refresh(keep)
		enabled:SetChecked(C.db.enableBlockAutoReply)
		reply:SetAlpha(C.db.enableBlockAutoReply and 1 or 0.55)
		if not reply:HasFocus() then
			reply:SetText(C:GetBlockAutoReplyText())
			reply:UpdatePlaceholder()
		end
		local query = search:GetText() or ""
		local entries, total = C:GetManualBlockedPlayerEntries(query)
		count:SetText(format("%d / %d", #entries, total))
		clear:SetDisabledState(total == 0)
		list:SetEmptyText(query ~= "" and L["NoSearchMatches"] or L["NoPlayers"])
		list:SetData(entries, keep)
		RefreshHeaderAndSidebar()
	end
	return page
end

function C:OnManualBlockedPlayersChanged()
	if not ui.frame or not ui.frame:IsShown() then return end
	if ui.activeTab == "players" then ui.pages.players:Refresh(true)
	else RefreshHeaderAndSidebar() end
end

local function HoldLabel(seconds)
	if seconds >= 86400 then return format(L["LearnDays"], math.ceil(seconds/86400)) end
	if seconds >= 3600 then return format(L["LearnHours"], math.ceil(seconds/3600)) end
	return format(L["LearnMinutes"], max(1, math.ceil(seconds/60)))
end

local function BuildLearnPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()
	local panel = _G.CreateFrame("Frame", nil, page)
	panel:SetSize(562, 128)
	panel:SetPoint("TOPLEFT", 0, 0)
	SetFlatBackdrop(panel, COLORS.cardBg, COLORS.borderDim)
	local toggle = CreateOptionRow(panel, L["LearnEnable"], L["LearnHint"], L["LearnTooltip"], {}, function(value)
		C:SetSetting("enableAutoLearn", value)
	end)
	toggle:SetPoint("TOPLEFT", 4, -4)
	toggle:SetPoint("TOPRIGHT", -4, -4)
	local levels = {}
	for i = 1, 5 do
		local pill = CreatePill(panel, i.." "..L["LearnLevel"..i], 102, 26, function()
			C:SetSetting("autoLearnLevel", i)
		end)
		pill:SetPoint("TOPLEFT", 14+(i-1)*108, -50)
		levels[i] = pill
	end
	local summary = CreateLabel(panel, "", "GameFontHighlightSmall", COLORS.muted)
	summary:SetPoint("BOTTOMLEFT", 14, 18)
	summary:SetWidth(406)
	SingleLine(summary)
	local reset = CreateButton(panel, L["LearnReset"], 116, 26, "danger", function()
		ui.confirmModal:ShowConfirm(L["LearnReset"], L["LearnResetConfirm"], function() C:ClearAutoLearnData() end)
	end)
	reset:SetPoint("BOTTOMRIGHT", -14, 10)

	local white = false
	local toolbar = _G.CreateFrame("Frame", nil, page)
	toolbar:SetPoint("TOPLEFT", 0, -136)
	toolbar:SetSize(562, 30)
	local identified = CreatePill(toolbar, "", 118, 26, function() white = false; page:Refresh() end)
	identified:SetPoint("LEFT", 0, 0)
	local allowed = CreatePill(toolbar, "", 114, 26, function() white = true; page:Refresh() end)
	allowed:SetPoint("LEFT", 124, 0)
	local search = CreateInputBox(toolbar, 316, 26, L["LearnSearch"])
	search:SetPoint("RIGHT", 0, 0)
	search._onChanged = function() page:Refresh() end
	local edit = _G.CreateFrame("Frame", nil, toolbar)
	edit:SetSize(316, 30)
	edit:SetPoint("RIGHT", 0, 0)
	local input = CreateInputBox(edit, 176, 26, L["LearnName"])
	input:SetPoint("LEFT", 0, 0)
	local function Add()
		local ok, err = C:AddAutoLearnWhitelist(input:GetText())
		if not ok then summary:SetText("|cffff9966"..err.."|r"); return end
		input:SetText("")
		input:UpdatePlaceholder()
	end
	input:SetScript("OnEnterPressed", Add)
	CreateButton(edit, L["Add"], 62, 26, "primary", Add):SetPoint("LEFT", 182, 0)
	local clear = CreateButton(edit, L["ClearUp"], 66, 26, "danger", function()
		ui.confirmModal:ShowConfirm(L["ClearUp"], L["LearnClearConfirm"], function() C:ClearAutoLearnWhitelist() end)
	end)
	clear:SetPoint("RIGHT", 0, 0)

	local list = CreateVirtualList(page, 562, 288, 28, L["LearnEmpty"], function(row)
		row.player = CreateLabel(row, "", "GameFontHighlight", COLORS.text)
		row.player:SetPoint("LEFT", 10, 0)
		row.player:SetWordWrap(false)
		row.score = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.text)
		row.score:SetPoint("LEFT", 192, 0)
		row.status = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.muted)
		row.status:SetPoint("LEFT", 248, 0)
		row.allow = CreateButton(row, L["LearnAllow"], 88, 22, "default", function()
			C:AddAutoLearnWhitelist(row._item.name)
		end)
		row.allow:SetPoint("RIGHT", -38, 0)
		CreateButton(row, "×", 24, 20, "danger", function()
			local item = row._item
			if white then C:RemoveAutoLearnWhitelist(item.key) else B.Learner:Forget(item.guid) end
		end):SetPoint("RIGHT", -6, 0)
	end, function(row, item)
		row.player:SetText(item.name)
		row.player:SetWidth(white and 228 or 175)
		local now = time()
		if white then
			row.score:SetText("")
			row.allow:Hide()
			local stamp = item.added
			local when = "—"
			if stamp > 0 and stamp <= now then
				if now-stamp < 86400 then when = C:FormatTimeAgo(stamp, now)
				elseif date then when = date("%Y-%m-%d", stamp) end
			end
			row.status:SetText(when)
		else
			row.allow:Show()
			row.score:SetText(format("%.2f", item.score))
			local active = C.db.enableAutoLearn and not C:IsPaused() and item.score >= C:GetAutoLearnThreshold()
			local status = L["LearnWatching"]
			if active then
				local remaining = item.holdUntil - now
				status = "|cffff8855"..L["LearnBlocking"]..(remaining > 0 and " · "..HoldLabel(remaining) or "").."|r"
			end
			row.status:SetText(status)
		end
	end)
	list.frame:SetPoint("TOPLEFT", 0, -174)
	function page:RefreshSummary()
		local stats = C:GetAutoLearnStats()
		toggle:SetChecked(C.db.enableAutoLearn)
		for i, pill in ipairs(levels) do pill:SetActive(i == C.db.autoLearnLevel) end
		summary:SetText(format(L["LearnSummary"], stats.threshold, stats.observing, stats.learning, stats.active))
		reset:SetDisabledState(stats.observing+stats.learning+stats.identified == 0)
		identified:SetLabel(format(L["LearnIdentified"], stats.identified))
		allowed:SetLabel(format(L["LearnWhite"], stats.whitelisted))
		identified:SetActive(not white)
		allowed:SetActive(white)
		clear:SetDisabledState(stats.whitelisted == 0)
	end
	function page:Refresh(keep)
		self:RefreshSummary()
		local data
		if white then
			search:Hide()
			edit:Show()
			data = C:GetAutoLearnWhitelistEntries()
			list:SetEmptyText(L["LearnWhiteEmpty"])
		else
			edit:Hide()
			search:Show()
			local query = search:GetText() or ""
			data = B.Learner:GetEntries(query)
			list:SetEmptyText(query ~= "" and L["NoSearchMatches"] or L["LearnEmpty"])
		end
		list:SetData(data, keep)
		RefreshHeaderAndSidebar()
	end
	return page
end

function C:OnAutoLearnUpdated(countsOnly)
	if not ui.frame or not ui.frame:IsShown() then return end
	if countsOnly then
		if ui.activeTab == "learn" then ui.pages.learn:RefreshSummary() end
		return
	end
	if ui.activeTab == "learn" then ui.pages.learn:Refresh(true)
	elseif ui.navBadges.learn then ui.navBadges.learn:SetText(tostring(self:GetAutoLearnStats().active)) end
end

local function BuildFaqPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()
	local sf = _G.CreateFrame("ScrollFrame", nil, page)
	sf:SetPoint("TOPLEFT", 0, 0)
	sf:SetPoint("BOTTOMRIGHT", -12, 0)
	sf:EnableMouseWheel(true)
	local content = _G.CreateFrame("Frame", nil, sf)
	content:SetWidth(548)
	sf:SetScrollChild(content)
	local bar = CreateSlimScrollBar(page, function(value) sf:SetVerticalScroll(value) end)
	bar:SetPoint("TOPRIGHT", 0, 0)
	bar:SetPoint("BOTTOMRIGHT", 0, 0)
	local cards, limit = {}, 0
	for i = 1, 4 do
		local card = _G.CreateFrame("Frame", nil, content)
		card:SetWidth(548)
		SetFlatBackdrop(card, COLORS.cardBg, COLORS.borderDim)
		local function Paragraph(key, font, color)
			local label = CreateLabel(card, L[key..i], font, color)
			label:SetWidth(516)
			label:SetWordWrap(true)
			return label
		end
		card.question = Paragraph("FaqQuestion", "GameFontNormal", COLORS.accent)
		card.question:SetPoint("TOPLEFT", 16, -14)
		card.answer = Paragraph("FaqAnswer", "GameFontHighlight", COLORS.text)
		cards[i] = card
	end

	local function TextHeight(label)
		local h = label.GetStringHeight and label:GetStringHeight() or 0
		return h > 0 and h or 42
	end

	-- Hidden font strings can report zero until the tab is visible.
	local function Layout()
		local height = 0
		for _, card in ipairs(cards) do
			card:ClearAllPoints()
			card:SetPoint("TOPLEFT", 0, -height)
			local answerTop = 14 + TextHeight(card.question) + 12
			card.answer:ClearAllPoints()
			card.answer:SetPoint("TOPLEFT", 16, -answerTop)
			local bottom = answerTop + TextHeight(card.answer) + 16
			card:SetHeight(bottom)
			height = height + bottom + 10
		end
		content:SetHeight(height)
		local view = sf:GetHeight() or 0
		limit = max(0, height - (view > 0 and view or 462))
		local offset = min(limit, max(0, sf:GetVerticalScroll() or 0))
		bar:SetMinMaxValues(0, limit)
		bar:SetValue(offset)
		sf:SetVerticalScroll(offset)
		if limit > 0 then bar:Show() else bar:Hide() end
	end
	Layout()
	sf:SetScript("OnMouseWheel", function(_, delta)
		bar:SetValue(max(0, min(limit, bar:GetValue()-delta*32)))
	end)
	function page:Refresh()
		Layout()
		RefreshHeaderAndSidebar()
	end
	return page
end

local function BuildSystemPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()
	local function Panel(top, height)
		local panel = _G.CreateFrame("Frame", nil, page)
		panel:SetSize(562, height)
		panel:SetPoint("TOPLEFT", 0, top)
		SetFlatBackdrop(panel, COLORS.cardBg, COLORS.borderDim)
		return panel
	end
	local settings = Panel(0, 68)
	local checks = {}
	for i, key in ipairs({"enableSystemFilter", "enableUIErrorsFilter"}) do
		local check = CreateCompactCheckbox(settings, L[key], nil, function(value) C:SetSetting(key, value) end)
		check:SetSize(530, 24)
		check:SetPoint("TOPLEFT", 14, -8-(i-1)*28)
		checks[key] = check
	end
	local add = Panel(-76, 78)
	local holder = _G.CreateFrame("Frame", nil, add)
	holder:SetSize(322, 34)
	holder:SetPoint("TOPLEFT", 12, -8)
	holder:EnableMouse(true)
	local scroller = _G.CreateFrame("ScrollFrame", nil, holder)
	scroller:SetSize(318, 30)
	scroller:SetPoint("CENTER", 0, 0)
	scroller:EnableMouseWheel(true)
	scroller:SetScript("OnMouseWheel", function(self, delta)
		self:SetVerticalScroll(max(0, min(self:GetVerticalScrollRange(), self:GetVerticalScroll() - delta*16)))
	end)
	local input = CreateInputBox(scroller, 318, 30, L["SystemHint"], holder)
	local function FocusInput() input:SetFocus() end
	holder:SetScript("OnMouseDown", FocusInput)
	scroller:EnableMouse(true)
	scroller:SetScript("OnMouseDown", FocusInput)
	input:SetMultiLine(true)
	scroller:SetScrollChild(input)
	input:SetScript("OnCursorChanged", function(_, _, y, _, height)
		local offset, selfHeight = scroller:GetVerticalScroll(), scroller:GetHeight()
		if -y < offset then scroller:SetVerticalScroll(-y)
		elseif -y + height > offset + selfHeight then scroller:SetVerticalScroll(-y + height - selfHeight) end
	end)
	local status = CreateLabel(add, L["SystemHelp"], "GameFontHighlightSmall", COLORS.muted)
	status:SetPoint("BOTTOMLEFT", 12, 10)
	status:SetWidth(538)
	SingleLine(status)
	local function Submit(text)
		status:SetText(format(L["SystemAdded"], C:AddSystemWords(text)))
		page:Refresh()
	end
	CreateButton(add, L["Add"], 64, 28, "primary", function()
		Submit(input:GetText())
		input:SetText("")
		input:UpdatePlaceholder()
		scroller:SetVerticalScroll(0)
	end):SetPoint("TOPLEFT", 342, -10)
	CreateButton(add, L["Presets"], 136, 28, "default", function()
		Submit(L["SystemPreset"])
	end):SetPoint("TOPRIGHT", -12, -10)
	local search = CreateInputBox(page, 460, 26, L["SearchSystem"])
	search:SetPoint("TOPLEFT", 0, -164)
	search._onChanged = function() page:Refresh() end
	local clear = CreateButton(page, L["ClearUp"], 92, 26, "danger", function()
		ui.confirmModal:ShowConfirm(L["ClearUp"], format(L["DoYouWantToClear"], L["TabSystem"]), function()
			C.db.systemWordList = {}
			page:Refresh()
		end)
	end)
	clear:SetPoint("TOPRIGHT", 0, -164)
	local list = CreateVirtualList(page, 562, 262, 28, L["EmptySystem"], function(row)
		row.word = CreateLabel(row, "", "GameFontHighlight", COLORS.text)
		row.word:SetPoint("LEFT", 10, 0)
		row.word:SetWidth(480)
		row.word:SetWordWrap(false)
		CreateButton(row, "×", 24, 20, "danger", function()
			C.db.systemWordList[row._item] = nil
			page:Refresh(true)
		end):SetPoint("RIGHT", -6, 0)
	end, function(row, word) row.word:SetText(word) end)
	list.frame:SetPoint("TOPLEFT", 0, -200)
	function page:Refresh(keep)
		for key, check in pairs(checks) do check:SetChecked(C.db[key]) end
		local words, query = {}, (search:GetText() or ""):lower()
		for word in pairs(C.db.systemWordList) do
			if word:lower():find(query, 1, true) then words[#words+1] = word end
		end
		table.sort(words)
		clear:SetDisabledState(not next(C.db.systemWordList))
		list:SetEmptyText(query ~= "" and L["NoSearchMatches"] or L["EmptySystem"])
		list:SetData(words, keep)
		RefreshHeaderAndSidebar()
	end
	return page
end

local function BuildLootPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()

	-- 1. Quality Filter Card
	local qCard = _G.CreateFrame("Frame", nil, page)
	qCard:SetPoint("TOPLEFT", 0, 0)
	qCard:SetPoint("TOPRIGHT", 0, 0)
	qCard:SetHeight(76)
	SetFlatBackdrop(qCard, COLORS.cardBg, COLORS.borderDim)

	local qTitle = CreateLabel(qCard, L["LootQualityFilter"], "GameFontNormal", COLORS.accent)
	qTitle:SetPoint("TOPLEFT", 12, -10)

	local qSub = CreateLabel(qCard, L["LootQualityFilterTooltips"], "GameFontHighlightSmall", COLORS.muted)
	qSub:SetPoint("LEFT", qTitle, "RIGHT", 10, 0)
	qSub:SetPoint("RIGHT", -12, 0)
	SingleLine(qSub)

	local qualityBtns = {}
	local qOpts = C:GetQualityOptions()
	local qW = 104
	for i, opt in ipairs(qOpts) do
		local btn = CreatePill(qCard, opt.label, qW, 28, function()
			C:SetSetting("lootQualityMin", opt.value)
			page:Refresh()
		end)
		btn:SetPoint("TOPLEFT", 12 + (i - 1) * (qW + 5), -36)
		qualityBtns[opt.value] = btn
	end

	-- 2. Add / Drop Card
	local addCard = _G.CreateFrame("Frame", nil, page)
	addCard:SetPoint("TOPLEFT", 0, -84)
	addCard:SetPoint("TOPRIGHT", 0, -84)
	addCard:SetHeight(84)
	addCard:EnableMouse(true)
	SetFlatBackdrop(addCard, COLORS.cardBg, COLORS.border)

	local itemTypeBtn = CreatePill(addCard, _G.ITEMS or L["LootTypeItem"], 56, 28, function()
		ui.lootType = "ITEMS"
		page:RefreshTypePills()
	end)
	itemTypeBtn:SetPoint("TOPLEFT", 12, -12)

	local currTypeBtn = CreatePill(addCard, _G.CURRENCY or L["LootTypeCurrency"], 72, 28, function()
		ui.lootType = "CURRENCY"
		page:RefreshTypePills()
	end)
	currTypeBtn:SetPoint("LEFT", itemTypeBtn, "RIGHT", 4, 0)

	local lootInput = CreateInputBox(addCard, 336, 28, L["LootInputPlaceholder"])
	lootInput:SetPoint("LEFT", currTypeBtn, "RIGHT", 8, 0)
	lootInput:SetPoint("RIGHT", addCard, "RIGHT", -90, 0)
	ui.lootInput = lootInput

	local lootStatus = CreateLabel(addCard, L["LootDropHint"], "GameFontHighlightSmall", COLORS.muted)
	lootStatus:SetPoint("BOTTOMLEFT", 12, 10)
	lootStatus:SetPoint("BOTTOMRIGHT", -12, 10)
	SingleLine(lootStatus)

	local function SetLootFeedback(msg, color)
		lootStatus:SetTextColor(color[1], color[2], color[3], 1)
		lootStatus:SetText(msg)
	end
	page.SetLootFeedback = SetLootFeedback

	local function SubmitLoot(rawInput, forcedType)
		local ok, status, info = C:AddLootFilter(rawInput or lootInput:GetText() or "", forcedType or ui.lootType)
		if ok then
			lootInput:SetText("")
			lootInput:UpdatePlaceholder()
			if status == "pending" then
				SetLootFeedback(info, COLORS.accent)
			else
				SetLootFeedback(format(L["LootAddSuccess"], tostring(info)), COLORS.success)
			end
			page:Refresh()
		else
			SetLootFeedback(info or L["BadID"], COLORS.danger)
		end
	end

	local addBtn = CreateButton(addCard, L["Add"], 70, 28, "primary", function() SubmitLoot() end)
	addBtn:SetPoint("TOPRIGHT", -12, -12)
	lootInput:SetScript("OnEnterPressed", function() SubmitLoot() end)

	local function HandleCursorDrop()
		if not _G.GetCursorInfo then return end
		local infoType, itemID = _G.GetCursorInfo()
		if infoType == "item" and itemID then
			if _G.ClearCursor then _G.ClearCursor() end
			SubmitLoot(itemID, "ITEMS")
		end
	end
	addCard:SetScript("OnReceiveDrag", HandleCursorDrop)
	addCard:SetScript("OnMouseUp", HandleCursorDrop)
	lootInput:SetScript("OnReceiveDrag", HandleCursorDrop)
	addCard:SetScript("OnEnter", function(self)
		if _G.GetCursorInfo and select(1, _G.GetCursorInfo()) == "item" then
			SetBorderColor(self, COLORS.accent)
		end
	end)
	addCard:SetScript("OnLeave", function(self)
		SetBorderColor(self, COLORS.border)
	end)

	-- Safe Shift+Click hyperlink insertion when lootInput has focus
	if not ui.linkHookInstalled and _G.hooksecurefunc and _G.ChatEdit_InsertLink then
		ui.linkHookInstalled = true
		_G.hooksecurefunc("ChatEdit_InsertLink", function(text)
			if ui.frame and ui.frame:IsShown() and ui.lootInput and ui.lootInput:HasFocus() and type(text) == "string" then
				ui.lootInput:SetText(text)
				ui.lootInput:UpdatePlaceholder()
			end
		end)
	end

	-- 3. Filter & Clear Bar
	local bar = _G.CreateFrame("Frame", nil, page)
	bar:SetPoint("TOPLEFT", 0, -176)
	bar:SetPoint("TOPRIGHT", 0, -176)
	bar:SetHeight(28)

	local lootPills = {}
	local defs = {
		{key = "all", width = 76},
		{key = "ITEMS", width = 84},
		{key = "CURRENCY", width = 104},
	}
	local px = 0
	for _, d in ipairs(defs) do
		local p = CreatePill(bar, "", d.width, 26, function()
			ui.lootFilter = d.key
			page:Refresh()
		end)
		p:SetPoint("LEFT", px, 0)
		lootPills[d.key] = p
		px = px + d.width + 6
	end

	local clearBtn = CreateButton(bar, L["ClearUp"], 68, 26, "danger", function()
		ui.confirmModal:ShowConfirm(
			L["ClearUp"],
			format(L["DoYouWantToClear"], L["LootFilter"]),
			function()
				C:ClearLootFilters()
				SetLootFeedback(L["LootCleared"], COLORS.muted)
				page:Refresh()
			end
		)
	end)
	clearBtn:SetPoint("RIGHT", 0, 0)

	-- 4. Virtualized Loot List
	local list = CreateVirtualList(
		page, 562, 250, 30, L["NoLootFilters"],
		function(row)
			row.iconTex = row:CreateTexture(nil, "ARTWORK")
			row.iconTex:SetSize(22, 22)
			row.iconTex:SetPoint("LEFT", 8, 0)
			if row.iconTex.SetTexCoord then row.iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92) end

			row.nameFS = CreateLabel(row, "", "GameFontHighlight", COLORS.text)
			row.nameFS:SetPoint("LEFT", row.iconTex, "RIGHT", 8, 0)
			row.nameFS:SetWidth(310)
			if row.nameFS.SetWordWrap then row.nameFS:SetWordWrap(false) end

			row.metaFS = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.muted)
			row.metaFS:SetPoint("RIGHT", -44, 0)
			row.metaFS:SetJustifyH("RIGHT")

			row.delBtn = CreateButton(row, "×", 24, 22, "danger", function()
				local item = row._item
				if item and C:RemoveLootFilter(item.lootType, item.id) then
					SetLootFeedback(format(L["LootRemoved"], item.id), COLORS.muted)
					page:Refresh()
				end
			end)
			row.delBtn:SetPoint("RIGHT", -6, 0)

			row:EnableMouse(true)
			row:SetScript("OnEnter", function(self)
				SetFillColor(self, COLORS.rowHoverBg)
				if self._item and self._item.hyperlink and _G.GameTooltip then
					_G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					pcall(_G.GameTooltip.SetHyperlink, _G.GameTooltip, self._item.hyperlink)
					_G.GameTooltip:Show()
				end
			end)
			row:SetScript("OnLeave", function(self)
				SetFillColor(self, self._baseBg)
				if _G.GameTooltip then _G.GameTooltip:Hide() end
			end)
		end,
		function(row, item)
			row.iconTex:SetTexture(item.icon or FALLBACK_ICON)
			row.nameFS:SetText(item.link)
			local typeTag = item.lootType == "CURRENCY" and (_G.CURRENCY or L["LootTypeCurrency"]) or (_G.ITEMS or L["LootTypeItem"])
			row.metaFS:SetText(format("%s · ID: %d", typeTag, item.id))
		end
	)
	list.frame:SetPoint("TOPLEFT", 0, -212)

	function page:RefreshTypePills()
		itemTypeBtn:SetActive(ui.lootType == "ITEMS")
		currTypeBtn:SetActive(ui.lootType == "CURRENCY")
	end

	function page:Refresh()
		local curQ = C:GetSetting("lootQualityMin") or 0
		for val, btn in pairs(qualityBtns) do
			btn:SetActive(val == curQ)
		end
		self:RefreshTypePills()
		local entries, counts = C:GetLootEntries(ui.lootFilter)
		lootPills.all:SetLabel(format("%s(%d)", L["FilterAll"], counts.all))
		lootPills.ITEMS:SetLabel(format("%s(%d)", _G.ITEMS or L["LootTypeItem"], counts.items))
		lootPills.CURRENCY:SetLabel(format("%s(%d)", _G.CURRENCY or L["LootTypeCurrency"], counts.currency))
		for k, p in pairs(lootPills) do p:SetActive(k == ui.lootFilter) end
		clearBtn:SetDisabledState(counts.all == 0)
		list:SetData(entries, false)
		RefreshHeaderAndSidebar()
	end

	return page
end

local function BuildLogPage(parent)
	local page = _G.CreateFrame("Frame", nil, parent)
	page:SetAllPoints()

	-- 1. Category Filter Bar
	local bar1 = _G.CreateFrame("Frame", nil, page)
	bar1:SetPoint("TOPLEFT", 0, 0)
	bar1:SetPoint("TOPRIGHT", 0, 0)
	bar1:SetHeight(28)

	local pills = {}
	local defs = {
		{key = "all", label = L["FilterAll"], width = 72},
		{key = "keyword", label = L["LogCatKeyword"], width = 98},
		{key = "repeat", label = L["LogCatRepeat"], width = 88},
		{key = "aggressive", label = L["LogCatAggressive"], width = 84},
		{key = "other", label = L["LogCatOther"], width = 82},
	}
	local px = 0
	for _, d in ipairs(defs) do
		local p = CreatePill(bar1, d.label, d.width, 26, function()
			ui.logFilter = d.key
			page:Refresh(false)
		end)
		p:SetPoint("LEFT", px, 0)
		pills[d.key] = p
		px = px + d.width + 4
	end

	local clearBtn = CreateButton(bar1, L["ClearHistory"], 76, 26, "danger", function()
		ui.confirmModal:ShowConfirm(
			L["ClearHistory"],
			L["ConfirmClearHistory"],
			function()
				C:ClearBlockedHistory()
				page:Refresh(false)
			end
		)
	end)
	clearBtn:SetPoint("RIGHT", 0, 0)

	-- 2. Search & Live Status Bar
	local bar2 = _G.CreateFrame("Frame", nil, page)
	bar2:SetPoint("TOPLEFT", 0, -36)
	bar2:SetPoint("TOPRIGHT", 0, -36)
	bar2:SetHeight(28)

	local searchBox = CreateInputBox(bar2, 260, 26, L["SearchLogPlaceholder"])
	searchBox:SetPoint("LEFT", 0, 0)
	searchBox._onChanged = function(_, text)
		ui.logSearch = text or ""
		page:Refresh(false)
	end

	local statusFS = CreateLabel(bar2, "", "GameFontHighlightSmall", COLORS.muted)
	statusFS:SetPoint("RIGHT", 0, 0)
	statusFS:SetWidth(292)
	SingleLine(statusFS)
	statusFS:SetJustifyH("RIGHT")

	local customNotice
	local hint = _G.CreateFrame("Frame", nil, bar2)
	hint:SetPoint("RIGHT", 0, 0)
	hint:SetSize(292, 20)
	hint:EnableMouse(true)
	hint:SetScript("OnEnter", function(self)
		if _G.GameTooltip then
			_G.GameTooltip:SetOwner(self, "ANCHOR_TOP")
			_G.GameTooltip:SetText(L["SecretHelp"], 1, 1, 1, true)
			_G.GameTooltip:Show()
		end
	end)
	hint:SetScript("OnLeave", function() if _G.GameTooltip then _G.GameTooltip:Hide() end end)
	local locked, elapsed = false, 0
	page:SetScript("OnUpdate", function(_, dt)
		elapsed = elapsed + dt
		if elapsed < 1 then return end
		elapsed = 0
		if locked ~= B:IsChatLockedDown() then page:Refresh(true) end
	end)
	local picker = _G.CreateFrame("Frame", nil, page)
	picker:SetAllPoints()
	picker:SetFrameLevel(page:GetFrameLevel()+20)
	picker:EnableMouse(true)
	SetFlatBackdrop(picker, {0,0,0,0.72}, COLORS.border)
	picker:Hide()
	page:SetScript("OnHide", function() picker:Hide() end)
	local panel = _G.CreateFrame("Frame", nil, picker)
	panel:SetSize(360, 280)
	panel:SetPoint("CENTER", 0, 0)
	SetFlatBackdrop(panel, COLORS.windowBg, COLORS.accent)
	CreateLabel(panel, L["ChooseHint"], "GameFontNormal", COLORS.accent):SetPoint("TOPLEFT", 14, -14)
	local choices = CreateVirtualList(panel, 332, 188, 26, "", function(row)
		row.box = CreateCompactCheckbox(row, "", nil, function(value)
			C:SetBlackWordEnabled(row._item, value)
			page:Refresh(true)
		end)
		row.box:SetPoint("LEFT", 6, 0)
		row.box:SetWidth(300)
		row.box.label:SetWidth(270)
		row.box.label:SetWordWrap(false)
	end, function(row, key)
		row.box.label:SetText(key)
		row.box:SetChecked(not C.db.blackWordList[key].disabled)
	end)
	choices.frame:SetPoint("TOPLEFT", 14, -40)
	CreateButton(panel, L["ToKeywords"], 160, 26, "primary", function()
		picker:Hide()
		ui:SelectTab("keywords")
		ui.pages.keywords:FocusSearch("all", "")
	end):SetPoint("BOTTOMLEFT", 14, 12)
	CreateButton(panel, L["Close"], 84, 26, "default", function() picker:Hide() end):SetPoint("BOTTOMRIGHT", -14, 12)

	-- 3. Virtualized Log List (full 500 records)
	local list = CreateVirtualList(
		page, 562, 390, 48, L["NoBlockedMessages"],
		function(row)
			row.headerFS = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.text)
			row.headerFS:SetPoint("TOPLEFT", 10, -6)
			row.headerFS:SetPoint("TOPRIGHT", -96, -6)
			if row.headerFS.SetWordWrap then row.headerFS:SetWordWrap(false) end

			row.msgFS = CreateLabel(row, "", "GameFontHighlightSmall", COLORS.muted)
			row.msgFS:SetPoint("TOPLEFT", 10, -25)
			row.msgFS:SetPoint("TOPRIGHT", -10, -25)
			if row.msgFS.SetWordWrap then row.msgFS:SetWordWrap(false) end

			row.actionBtn = CreateButton(row, "", 82, 20, "default", function()
				local item = row._item
				if not item then return end
				local keys = C:GetEntryActionableKeywords(item)
				if #keys == 0 then return end
				if item.matchedKeywords and #item.matchedKeywords > 1 then
					local all = {}
					for _, key in ipairs(item.matchedKeywords) do
						if C.db.blackWordList[key] then all[#all+1] = key end
					end
					table.sort(all)
					choices:SetData(all)
					picker:Show()
				else
					C:SetBlackWordEnabled(keys[1], false)
					customNotice = format(L["WordDisabled"], keys[1])
					page:Refresh(true)
				end
			end)
			row.actionBtn:SetPoint("TOPRIGHT", -6, -4)
			row.actionBtn:Hide()

			row:EnableMouse(true)
			row:SetScript("OnEnter", function(self)
				SetFillColor(self, COLORS.rowHoverBg)
				local item = self._item
				if item and _G.GameTooltip then
					local _, fullClean = C:SanitizeAndTruncateMessage(item.msg, 100)
					local classColor = item.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[item.class]
					local color = classColor and classColor.colorStr or "ffffffff"
					_G.GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					_G.GameTooltip:SetText(format("|c%s%s|r  |cffaaaaaa(%s)|r", color, item.player or "", C:FormatTimeAgo(item.time)))
					_G.GameTooltip:AddLine(item.reason or L["ReasonUnknown"], 1.0, 0.72, 0.25, true)
					_G.GameTooltip:AddLine(fullClean, 0.94, 0.95, 0.97, true)
					_G.GameTooltip:Show()
				end
			end)
			row:SetScript("OnLeave", function(self)
				SetFillColor(self, self._baseBg)
				if _G.GameTooltip then _G.GameTooltip:Hide() end
			end)
		end,
		function(row, item)
			local timeStr = C:FormatTimeAgo(item.time)
			local displayMsg = C:SanitizeAndTruncateMessage(item.msg, 100)
			local classColor = item.class and _G.RAID_CLASS_COLORS and _G.RAID_CLASS_COLORS[item.class]
			local color = classColor and classColor.colorStr or "ffffffff"
			local cat = C:InferReasonCategory(item)
			local reasonColor = "ffffaa33"
			if cat == "keyword" then
				reasonColor = "ffff7755"
			elseif cat == "repeat" then
				reasonColor = "ff55ccf0"
			elseif cat == "aggressive" then
				reasonColor = "ffcc88ff"
			end
			row.headerFS:SetText(format("|cff99a0aa[%s]|r |c%s%s|r  |c%s%s|r", timeStr, reasonColor, item.reason or L["ReasonUnknown"], color, item.player or ""))
			row.msgFS:SetText(displayMsg)

			if #C:GetEntryActionableKeywords(item) > 0 then
				local multi = item.matchedKeywords and #item.matchedKeywords > 1
				row.actionBtn:SetLabel(L[multi and "Choose" or "DisableWord"])
				row.actionBtn:Show()
			else
				row.actionBtn:Hide()
			end
		end
	)
	list.frame:SetPoint("TOPLEFT", 0, -72)

	function page:Refresh(keepOffset)
		local entries, counts = C:GetFilteredHistory(ui.logFilter, ui.logSearch)
		pills.all:SetLabel(format("%s(%d)", L["FilterAll"], counts.all))
		pills.keyword:SetLabel(format("%s(%d)", L["LogCatKeyword"], counts.keyword))
		pills["repeat"]:SetLabel(format("%s(%d)", L["LogCatRepeat"], counts["repeat"]))
		pills.aggressive:SetLabel(format("%s(%d)", L["LogCatAggressive"], counts.aggressive))
		pills.other:SetLabel(format("%s(%d)", L["LogCatOther"], counts.other))
		for k, p in pairs(pills) do p:SetActive(k == ui.logFilter) end
		clearBtn:SetDisabledState(counts.all == 0)

		locked = B:IsChatLockedDown()
		local restricted = locked or C.sessionSecretSkipped > 0
		if restricted then hint:Show() else hint:Hide() end
		if customNotice then
			statusFS:SetTextColor(COLORS.success[1], COLORS.success[2], COLORS.success[3], 1)
			statusFS:SetText(customNotice)
			customNotice = nil
		else
			statusFS:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
			statusFS:SetText(format(L[restricted and "LogRestricted" or "LogLiveStatus"], #entries, counts.all, C.sessionSecretSkipped))
		end

		list:SetEmptyText((ui.logSearch ~= "" or ui.logFilter ~= "all") and L["NoSearchMatches"] or L["NoBlockedMessages"])
		list:SetData(entries, keepOffset)
		RefreshHeaderAndSidebar()
	end

	return page
end

function C:ApplyWindowLayout()
	local frame = ui.frame
	if not frame then return end
	local layout = self.db.ui
	if frame.SetScale then frame:SetScale(layout.scale) end
	if frame.ClearAllPoints then frame:ClearAllPoints() end
	local p = layout.point
	if p then
		frame:SetPoint(p.point, _G.UIParent, p.relativePoint, p.x, p.y)
	else
		frame:SetPoint("CENTER", 0, 20)
	end
end

local function EnsureMainFrame()
	if ui.frame then return ui.frame end
	if not _G.CreateFrame then return nil end

	local frame = _G.CreateFrame("Frame", "EnhancedChatFilterForeverFrame", _G.UIParent)
	frame:SetSize(760, 540)
	if frame.SetFrameStrata then frame:SetFrameStrata("DIALOG") end
	if frame.SetMovable then frame:SetMovable(true) end
	if frame.SetClampedToScreen then frame:SetClampedToScreen(true) end
	frame:EnableMouse(true)
	SetFlatBackdrop(frame, COLORS.windowBg, COLORS.border)
	frame:Hide()

	if _G.UISpecialFrames then
		local exists = false
		for _, name in ipairs(_G.UISpecialFrames) do
			if name == "EnhancedChatFilterForeverFrame" then exists = true break end
		end
		if not exists then tinsert(_G.UISpecialFrames, "EnhancedChatFilterForeverFrame") end
	end

	-- Top Header Bar (draggable)
	local header = _G.CreateFrame("Frame", nil, frame)
	header:SetPoint("TOPLEFT", 1, -1)
	header:SetPoint("TOPRIGHT", -1, -1)
	header:SetHeight(46)
	header:EnableMouse(true)
	if header.RegisterForDrag then header:RegisterForDrag("LeftButton") end
	header:SetScript("OnDragStart", function() if frame.StartMoving then frame:StartMoving() end end)
	header:SetScript("OnDragStop", function()
		if frame.StopMovingOrSizing then frame:StopMovingOrSizing() end
		if frame.GetPoint then
			local point, _, relativePoint, x, y = frame:GetPoint(1)
			C:SaveWindowPosition(point, relativePoint, x, y)
		end
	end)
	SetFlatBackdrop(header, COLORS.headerBg, {0, 0, 0, 0})

	local headerLine = header:CreateTexture(nil, "BORDER")
	headerLine:SetPoint("BOTTOMLEFT", 0, 0)
	headerLine:SetPoint("BOTTOMRIGHT", 0, 0)
	headerLine:SetHeight(1)
	SetColorTex(headerLine, COLORS.border)

	local icon = header:CreateTexture(nil, "ARTWORK")
	icon:SetSize(24, 24)
	icon:SetPoint("LEFT", 14, 0)
	icon:SetTexture(ICON_PATH)
	if icon.SetTexCoord then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end

	local titleFS = CreateLabel(header, C:GetDisplayName(), "GameFontNormalLarge", COLORS.accent)
	titleFS:SetPoint("LEFT", icon, "RIGHT", 10, 0)

	local verFS = CreateLabel(header, C:FormatVersion(), "GameFontHighlightSmall", COLORS.muted)
	verFS:SetPoint("LEFT", titleFS, "RIGHT", 8, -1)

	local closeBtn = CreateButton(header, "×", 28, 28, "ghost", function() frame:Hide() end)
	closeBtn:SetPoint("RIGHT", -10, 0)

	local headerBadge = CreateLabel(header, "", "GameFontHighlightSmall", COLORS.cyan)
	ui.pause = CreateButton(header, "", 126, 26, "default", function() C:TogglePaused() end)
	ui.pause:SetPoint("RIGHT", closeBtn, "LEFT", -8, 0)
	headerBadge:SetPoint("RIGHT", ui.pause, "LEFT", -10, 0)
	headerBadge:SetJustifyH("RIGHT")
	ui.headerBadge = headerBadge

	-- Left Sidebar
	local sidebar = _G.CreateFrame("Frame", nil, frame)
	sidebar:SetPoint("TOPLEFT", 1, -47)
	sidebar:SetPoint("BOTTOMLEFT", 1, 1)
	sidebar:SetWidth(166)
	SetFlatBackdrop(sidebar, COLORS.sidebarBg, {0, 0, 0, 0})

	local sideLine = sidebar:CreateTexture(nil, "BORDER")
	sideLine:SetPoint("TOPRIGHT", 0, 0)
	sideLine:SetPoint("BOTTOMRIGHT", 0, 0)
	sideLine:SetWidth(1)
	SetColorTex(sideLine, COLORS.border)

	local navDefs = {
		{key = "general", label = L["TabGeneral"]},
		{key = "keywords", label = L["TabKeywords"], badge = true},
		{key = "players", label = L["TabPlayers"], badge = true},
		{key = "learn", label = L["TabLearn"], badge = true},
		{key = "system", label = L["TabSystem"], badge = true},
		{key = "loot", label = L["TabLoot"], badge = true},
		{key = "log", label = L["TabLog"], badge = true},
		{key = "faq", label = L["TabFAQ"]},
	}
	ui.navButtons = {}
	ui.navBadges = {}

	for i, def in ipairs(navDefs) do
		local nav = _G.CreateFrame("Button", nil, sidebar)
		nav:SetPoint("TOPLEFT", 8, -12 - (i - 1) * 36)
		nav:SetPoint("TOPRIGHT", -8, -12 - (i - 1) * 36)
		nav:SetHeight(32)
		SetFlatBackdrop(nav, {0, 0, 0, 0}, {0, 0, 0, 0})

		local indicator = nav:CreateTexture(nil, "OVERLAY")
		indicator:SetPoint("TOPLEFT", 0, -4)
		indicator:SetPoint("BOTTOMLEFT", 0, 4)
		indicator:SetWidth(3)
		SetColorTex(indicator, COLORS.accent)
		indicator:Hide()
		nav.indicator = indicator

		local label = CreateLabel(nav, def.label, "GameFontHighlight", COLORS.muted)
		label:SetPoint("LEFT", 14, 0)
		nav.label = label

		if def.badge then
			local badge = CreateLabel(nav, "0", "GameFontHighlightSmall", def.key == "log" and COLORS.cyan or COLORS.dim)
			badge:SetPoint("RIGHT", -10, 0)
			badge:SetJustifyH("RIGHT")
			ui.navBadges[def.key] = badge
		end

		nav:SetScript("OnEnter", function(self)
			if ui.activeTab ~= def.key then SetFillColor(self, COLORS.rowHoverBg) end
		end)
		nav:SetScript("OnLeave", function(self)
			if ui.activeTab ~= def.key then SetFillColor(self, {0, 0, 0, 0}) end
		end)
		nav:SetScript("OnClick", function()
			ui:SelectTab(def.key)
		end)
		ui.navButtons[def.key] = nav
	end

	local sideHint = CreateLabel(sidebar, L["SidebarSlashHint"], "GameFontHighlightSmall", COLORS.dim)
	sideHint:SetPoint("BOTTOMLEFT", 14, 14)
	sideHint:SetPoint("BOTTOMRIGHT", -14, 14)
	if sideHint.SetWordWrap then sideHint:SetWordWrap(true) end

	-- Right Content Area
	local contentArea = _G.CreateFrame("Frame", nil, frame)
	contentArea:SetPoint("TOPLEFT", 182, -62)
	contentArea:SetPoint("BOTTOMRIGHT", -16, 16)

	ui.confirmModal = CreateConfirmModal(frame)
	ui.pages = {
		general  = BuildGeneralPage(contentArea),
		keywords = BuildKeywordsPage(contentArea),
		players  = BuildPlayersPage(contentArea),
		learn    = BuildLearnPage(contentArea),
		faq      = BuildFaqPage(contentArea),
		system   = BuildSystemPage(contentArea),
		loot     = BuildLootPage(contentArea),
		log      = BuildLogPage(contentArea),
	}
	ui.ioModal = CreateImportExportModal(frame, function()
		ui.pages.keywords:CancelEdit()
		ui.pages.keywords:Refresh()
	end)

	ui.frame = frame
	C:ApplyWindowLayout()
	return frame
end

function ui:SelectTab(tabKey)
	if not ui.frame then return end
	if not ui.pages[tabKey] then tabKey = "general" end
	ui.activeTab = tabKey
	for key, page in pairs(ui.pages) do
		if key == tabKey then
			page:Show()
			if page.Refresh then page:Refresh() end
		else
			page:Hide()
		end
	end
	for key, nav in pairs(ui.navButtons) do
		if key == tabKey then
			SetFillColor(nav, COLORS.accentBg)
			nav.indicator:Show()
			nav.label:SetTextColor(COLORS.accent[1], COLORS.accent[2], COLORS.accent[3], 1)
		else
			SetFillColor(nav, {0, 0, 0, 0})
			nav.indicator:Hide()
			nav.label:SetTextColor(COLORS.muted[1], COLORS.muted[2], COLORS.muted[3], 1)
		end
	end
end

--------------- Public UI Entrypoints on C ---------------
function C:ShowUI(tabKey)
	local ok, frame = pcall(EnsureMainFrame)
	if not ok or not frame then
		print(L["UIInitFailed"], tostring(frame))
		return false
	end
	frame:Show()
	ui:SelectTab(tabKey or ui.activeTab or "general")
	return true
end

function C:HideUI()
	if ui.frame then ui.frame:Hide() end
end

function C:ToggleUI(tabKey)
	if ui.frame and ui.frame:IsShown() then
		if tabKey and tabKey ~= ui.activeTab then
			ui:SelectTab(tabKey)
			return true
		end
		ui.frame:Hide()
		return false
	end
	return C:ShowUI(tabKey)
end

function C:OnBlockedHistoryUpdated()
	if not ui.frame or not ui.frame:IsShown() then return end
	if ui.historyRefreshPending then return end
	local doRefresh = function()
		ui.historyRefreshPending = false
		if not ui.frame or not ui.frame:IsShown() then return end
		RefreshHeaderAndSidebar()
		if ui.activeTab == "log" and ui.pages.log then
			ui.pages.log:Refresh(true)
		end
	end
	if _G.C_Timer and _G.C_Timer.After then
		ui.historyRefreshPending = true
		_G.C_Timer.After(0.15, doRefresh)
	else
		doRefresh()
	end
end

function C:OnLootFilterUpdated(id, link)
	if not ui.frame or not ui.frame:IsShown() then return end
	RefreshHeaderAndSidebar()
	if ui.activeTab == "loot" and ui.pages.loot then
		if link and ui.pages.loot.SetLootFeedback then
			ui.pages.loot.SetLootFeedback(format(L["LootAddSuccess"], link), COLORS.success)
		end
		ui.pages.loot:Refresh()
	end
end

function C:OnConfigChanged()
	if not ui.frame or not ui.frame:IsShown() then return end
	local active = ui.pages and ui.pages[ui.activeTab]
	if active and active.Refresh then active:Refresh() end
end
