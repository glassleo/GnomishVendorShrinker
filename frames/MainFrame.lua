
local myname, ns = ...


local ItemSearch = ns.LibItemSearch
ns.LibItemSearch = nil


-- The rows always fill the same height, so larger rows means fewer of them
local LAYOUTS = {
	small = {
		rows = 14, height = 21, icon = 17, step = 5,
		namefont = "GameFontNormalSmall", namelines = 2,
		pricefont = "NumberFontNormal",
		costfont = "NumberFontNormalSmall",
	},
	medium = {
		rows = 10, height = 29.4, icon = 24, step = 4,
		namefont = "GameFontNormalSmall2", namelines = 2,
		pricefont = "NumberFontNormal",
		costfont = "NumberFontNormalSmall",
	},
	large = {
		rows = 7, height = 42, icon = 34, step = 3,
		namefont = "GameFontNormal", namelines = 3,
		pricefont = "NumberFontNormalLarge",
		costfont = "NumberFontNormal",
	},
}
local MAXROWS = LAYOUTS.small.rows


function ns.GetRowLayout()
	return LAYOUTS[ns.db.rowsize] or LAYOUTS.medium
end


function ns.NewMainFrame()
	local GVS = CreateFrame("frame", nil, MerchantBuyBackItem)

	local search = ns.NewSearchField(GVS)

	local rows = {}
	for i=1,MAXROWS do
		local row = ns.NewMerchantItemFrame(GVS)

		if i == 1 then
			row:SetPoint("TOPLEFT")
		else
			row:SetPoint("TOPLEFT", rows[i-1], "BOTTOMLEFT")
			row:SetPoint("RIGHT", rows[i-1])
		end

		rows[i] = row
	end

	local layout, scrollbar
	local function Refresh()
		local searchstring = search:GetText()
		local matches = {}
		for i=1,GetMerchantNumItems() do
			if ItemSearch:Find(GetMerchantItemLink(i), searchstring) then
				table.insert(matches, i)
			end
		end

		scrollbar:SetRows(#matches, layout.rows)

		-- The other rows are anchored to the first, so they all follow its width
		rows[1]:SetPoint("RIGHT", scrollbar:IsShown() and -19 or 0, 0)

		for i,row in ipairs(rows) do
			local index = i <= layout.rows and matches[scrollbar.offset + i]
			if index then row:SetValue(index) else row:Hide() end
		end
	end

	scrollbar = ns.NewScrollBar(GVS, Refresh)
	scrollbar:SetPoint("TOPRIGHT", -5, -2)
	scrollbar:SetPoint("BOTTOMRIGHT", -5, 2)

	local function ApplyLayout()
		layout = ns.GetRowLayout()
		scrollbar.step = layout.step
		for _,row in ipairs(rows) do row:SetLayout(layout) end
	end
	ApplyLayout()

	function GVS:ApplyOptions()
		ApplyLayout()
		if self:IsVisible() then Refresh() end
	end

	search:HookScript("OnTextChanged", Refresh)

	GVS:EnableMouseWheel(true)
	GVS:SetScript("OnMouseWheel", function(self, value)
		scrollbar:OnMouseWheel(value)
	end)
	GVS:SetScript("OnEvent", Refresh)
	GVS:SetScript("OnShow", function(self)
		scrollbar:ScrollToBegin()
		Refresh()

		GVS:RegisterEvent("BAG_UPDATE")
		GVS:RegisterEvent("MERCHANT_UPDATE")
		GVS:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
	end)
	GVS:SetScript("OnHide", GVS.UnregisterAllEvents)

	return GVS
end
