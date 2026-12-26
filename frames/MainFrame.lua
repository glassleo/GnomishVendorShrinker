
local myname, ns = ...


local ItemSearch = ns.LibItemSearch
ns.LibItemSearch = nil


local NUMROWS = 14


function ns.NewMainFrame()
	local GVS = CreateFrame("frame", nil, MerchantBuyBackItem)

	local search = ns.NewSearchField(GVS)

	local rows = {}
	for i=1,NUMROWS do
		local row = ns.NewMerchantItemFrame(GVS)

		if i == 1 then
			row:SetPoint("TOPLEFT")
		else
			row:SetPoint("TOPLEFT", rows[i-1], "BOTTOMLEFT")
			row:SetPoint("RIGHT", rows[i-1])
		end

		rows[i] = row
	end

	local scrollbar
	local function Refresh()
		local searchstring = search:GetText()
		local matches = {}
		for i=1,GetMerchantNumItems() do
			if ItemSearch:Find(GetMerchantItemLink(i), searchstring) then
				table.insert(matches, i)
			end
		end

		scrollbar:SetRows(#matches, NUMROWS)

		-- The other rows are anchored to the first, so they all follow its width
		rows[1]:SetPoint("RIGHT", scrollbar:IsShown() and -19 or 0, 0)

		for i,row in ipairs(rows) do
			local index = matches[scrollbar.offset + i]
			if index then row:SetValue(index) else row:Hide() end
		end
	end

	scrollbar = ns.NewScrollBar(GVS, 5, Refresh)
	scrollbar:SetPoint("TOPRIGHT", -5, -2)
	scrollbar:SetPoint("BOTTOMRIGHT", -5, 2)

	search:SetScript("OnTextChanged", Refresh)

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
