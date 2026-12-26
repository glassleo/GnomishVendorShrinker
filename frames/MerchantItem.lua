
local myname, ns = ...


local GAP = 4
local POPOUTHEIGHT = 21
local GRAY = "|cffbfbfbf"


local function PriceIsAltCurrency(index)
	for i=1,MAX_ITEM_COST do
		local _, _, _, currencyName = GetMerchantItemCostItem(index, i)
		if currencyName then return true end
	end
end


local function HasAllCommonBarterItems(index)
	for i=1,MAX_ITEM_COST do
		local _, _, link = GetMerchantItemCostItem(index, i)
		if link then
			local _, _, quality = C_Item.GetItemInfo(link)
			if not quality or quality >= Enum.ItemQuality.Uncommon then return false end
		end
	end
	return true
end


local function IsHeirloom(index)
	local id = GetMerchantItemID(index)
	return id and C_Heirloom.IsItemHeirloom(id)
end


local function RequiresConfirmation(index)
	if IsHeirloom(index) then return true end
	if not HasAllCommonBarterItems(index) then return true end
end


local function OnClick(self, button)
	local id = self:GetID()
	local hasaltcurrency = (GetMerchantItemCostInfo(id) > 0)

	if IsAltKeyDown() and not hasaltcurrency then
		self:BuyItem(true)

	elseif ns.db.splitstack ~= "button" and button == "RightButton" and IsShiftKeyDown() then
		ns.OpenSplitStack(self, id)

	elseif IsModifiedClick() then
		HandleModifiedItemClick(GetMerchantItemLink(id))

	elseif hasaltcurrency then
		if not PriceIsAltCurrency(id) and not RequiresConfirmation(id) then
			-- We're trading an item like [Tricky Treat], not using a "real" currency
			self:BuyItem()
		else
			self.link = GetMerchantItemLink(id)
			self.texture = self.icon:GetTexture()
			MerchantFrame_ConfirmExtendedItemCost(self)
		end

	else
		self:BuyItem()
	end
end


local function OnDragStart(self, button)
	MerchantFrame.extendedCost = nil
	PickupMerchantItem(self:GetID())
	if self.extendedCost then MerchantFrame.extendedCost = self end
end


local function OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetMerchantItem(self:GetID())
	GameTooltip_ShowCompareItem(GameTooltip)
	MerchantFrame.itemHover = self:GetID()
	if IsModifiedClick("DRESSUP") then ShowInspectCursor() else ResetCursor() end
end


local function OnLeave()
	GameTooltip:Hide()
	ResetCursor()
	MerchantFrame.itemHover = nil
end


function ns.Purchase(id, quantity)
	local _, _, _, _, available = ns.GetMerchantItemInfo(id)
	local max = GetMerchantItemMaxStack(id)

	if available > 0 and available < quantity then quantity = available end
	local purchased = 0
	while purchased < quantity do
		local buyamount = math.min(max, quantity - purchased)
		purchased = purchased + buyamount
		BuyMerchantItem(id, buyamount)
	end
end


local function BuyItem(self, fullstack)
	local id = self:GetID()
	local link = GetMerchantItemLink(id)
	if not link then return end

	local _, _, _, vendorStackSize = ns.GetMerchantItemInfo(id)
	local _, _, _, _, _, _, _, itemStackSize = C_Item.GetItemInfo(link)
	ns.Purchase(id, fullstack and itemStackSize or vendorStackSize or 1)
end


-- Everything that is visible on the row, except for the alt currency
--
--     name - the item's name
--    color - color code for the name
--   before - text to show before the name, like the number in stock
--    after - text to show after the name, like the stack size
-- gradient - colors for the background, nil for no background
--  isKnown - true if the item is already learned, which can gray out the name and icon
local function SetAppearance(self, texture, name, color, before, after, price, isUsable, gradient, isKnown)
	local isGray = isKnown and ns.db.graylearned

	if gradient then self.backdrop:SetGradient("HORIZONTAL", unpack(gradient)) end
	self.backdrop:SetShown(gradient ~= nil)

	self.icon:SetTexture(texture)
	self.icon:SetVertexColor(ns.GetRowVertexColor(isUsable or isKnown))
	self.icon:SetDesaturation(isGray and 1 or 0)

	self.ItemName:SetText(
		isGray and (GRAY.. before.. name.. after)
		or (before.. color.. name.. "|r".. after)
	)
	self.ItemPrice:SetPrice(price)

	-- End the name where the cost starts, so long names wrap instead of overlapping
	local cost = self.AltCurrency:IsShown() and self.AltCurrency or self.ItemPrice
	self.ItemName:SetPoint("RIGHT", cost, "LEFT", -GAP, 0)
end


local function SetValue(self, i)
	self:SetID(i)
	self:Show()

	local name, itemTexture, itemPrice, itemStackCount, numAvailable, isUsable, extendedCost = ns.GetMerchantItemInfo(i)
	local link = GetMerchantItemLink(i)

	self.AltCurrency:SetValue(i)
	self:SetAppearance(
		itemTexture, name or "<Loading item data>", ns.GetRowTextColor(i),
		numAvailable > -1 and ("["..numAvailable.."] ") or "",
		itemStackCount > 1 and (" x"..itemStackCount) or "",
		itemPrice, isUsable, ns.GetRowGradient(i), ns.IsRowKnown(i)
	)

	-- Read by MerchantFrame_ConfirmExtendedItemCost
	self.name, self.price = name, itemPrice
	self.showNonrefundablePrompt = not C_MerchantFrame.IsMerchantItemRefundable(i)

	if extendedCost then
		self.link, self.texture, self.extendedCost = link, itemTexture, true
	end
	if itemPrice > 0 then
		self.Price = itemPrice
	end
	if extendedCost and (itemPrice <= 0) then
		self.Price = 0
	elseif not extendedCost then
		self.extendedCost = nil
	end
end


local function SetLayout(self, layout)
	self:SetHeight(layout.height)
	self.iconframe:SetSize(layout.icon, layout.icon)
	self.ItemName:SetFontObject(layout.namefont)
	self.ItemName:SetMaxLines(layout.namelines)
	self.ItemPrice:SetFont(layout.pricefont)
	self.AltCurrency.font = layout.pricefont

	-- Without the arrow button, the price moves to the edge of the row
	local hasbutton = ns.db.splitstack ~= "click"
	self.popout:SetShown(hasbutton)
	if hasbutton then
		self.ItemPrice:SetPoint("RIGHT", self.popout, "LEFT", -2, 0)
	else
		self.ItemPrice:SetPoint("RIGHT", -4, 0)
	end
end


function ns.NewMerchantItemFrame(parent)
	local frame = CreateFrame("Button", nil, parent)

	frame:SetHighlightTexture("Interface\\HelpFrame\\HelpFrameButton-Highlight")
	frame:GetHighlightTexture():SetTexCoord(0, 1, 0, 0.578125)

	frame:RegisterForClicks("AnyUp")
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnClick", OnClick)
	frame:SetScript("OnDragStart", OnDragStart)
	frame:SetScript("OnEnter", OnEnter)
	frame:SetScript("OnLeave", OnLeave)
	frame:SetScript("OnHide", ns.CloseSplitStack)

	frame.BuyItem = BuyItem
	frame.SetAppearance = SetAppearance
	frame.SetValue = SetValue
	frame.SetLayout = SetLayout

	local backdrop = frame:CreateTexture(nil, "BACKGROUND")
	backdrop:SetAllPoints()
	backdrop:SetTexture("Interface\\Tooltips\\UI-Tooltip-Background")
	frame.backdrop = backdrop

	local icon = CreateFrame('Frame', nil, frame)
	icon:SetPoint('LEFT', 2, 0)
	frame.iconframe = icon

	frame.icon = icon:CreateTexture(nil, "BORDER")
	frame.icon:SetAllPoints()

	local popout = ns.NewQtyPopoutFrame(frame)
	popout:SetPoint("RIGHT")
	popout:SetSize(POPOUTHEIGHT/2, POPOUTHEIGHT)
	frame.popout = popout

	local ItemPrice = ns.NewPriceFrame(frame, "NumberFontNormal")
	frame.ItemPrice = ItemPrice

	local AltCurrency = ns.NewAltCurrencyFrame(frame)
	AltCurrency:SetPoint("RIGHT", ItemPrice, "LEFT")
	frame.AltCurrency = AltCurrency

	local ItemName = frame:CreateFontString(nil, nil, "GameFontNormalSmall")
	ItemName:SetPoint("LEFT", icon, "RIGHT", GAP, 0)
	ItemName:SetJustifyH("LEFT")
	frame.ItemName = ItemName

	return frame
end
