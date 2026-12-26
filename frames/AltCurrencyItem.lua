
local myname, ns = ...


local ICONSIZE, PADDING = 17, 2
local icons, texts = {}, {}
local indexes, ids = {}, {}


local function OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetMerchantCostItem(indexes[self], ids[self])
end


local function OnLeave()
	GameTooltip:Hide()
	ResetCursor()
end


local function GetCurencyCount(item)
	local currencyid = tonumber(item:match("currency:(%d+)"))
	if currencyid then
		local info = C_CurrencyInfo.GetCurrencyInfo(currencyid)
		return info and info.quantity
	end

	for _,id in ipairs(C_MerchantFrame.GetMerchantCurrencies() or {}) do
		local info = C_CurrencyInfo.GetCurrencyInfo(id)
		if info and info.name == item then return info.quantity end
	end
end


local function GetQtyOwned(item)
	local id = ns.ids[item]
	if id then return C_Item.GetItemCount(id, true) or 0 end

	return GetCurencyCount(item) or 0
end


local function GetTextColor(price, link)
	if link and (GetQtyOwned(link) < price) then return "|cffff2020" end
	return ""
end


-- `color` is an optional color code.  Returns the width that the cost takes up.
local function SetCost(self, texture, amount, font, color)
	icons[self]:SetTexture(texture)
	texts[self]:SetFontObject(font)
	texts[self]:SetText((color or "").. ns.BreakUpNumber(amount))
	self:Show()

	return texts[self]:GetStringWidth() + PADDING + ICONSIZE
end


local function SetValue(self, i, j, font)
	indexes[self], ids[self] = i, j

	local texture, price, link, name = GetMerchantItemCostItem(i, j)
	self:SetCost(texture, price, font, GetTextColor(price, (link or name)))
end


function ns.NewAltCurrencyItemFrame(parent)
	local frame = CreateFrame("Frame", nil, parent)
	frame:SetSize(ICONSIZE, ICONSIZE)

	local text = frame:CreateFontString(nil, nil, "NumberFontNormal")
	text:SetPoint("LEFT")
	texts[frame] = text

	local icon = frame:CreateTexture()
	icon:SetSize(ICONSIZE, ICONSIZE)
	icon:SetPoint("LEFT", text, "RIGHT", PADDING, 0)
	icons[frame] = icon

	frame.SetCost = SetCost
	frame.SetValue = SetValue
	frame.SizeToFit = ns.SizeToFit

	frame:EnableMouse(true)
	frame:SetScript("OnEnter", OnEnter)
	frame:SetScript("OnLeave", OnLeave)

	return frame
end
