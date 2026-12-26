
local myname, ns = ...


local WIDTH = 296 -- as wide as the vendor's rows next to a scroll bar
local PADDING = 4
local TIMEWARPED_BADGE = 1166
local ITEMS = {
	{
		name = "Refreshing Spring Water", quality = 1, price = 25, isUsable = true,
		texture = "Interface\\Icons\\INV_Drink_07",
	},
	{
		name = "Traveler's Backpack", quality = 2, price = 12000, isUsable = true,
		texture = "Interface\\Icons\\INV_Misc_Bag_08",
	},
	{
		name = "Enchanted Greatsword of the Fallen Kings", quality = 3, price = 12345075,
		texture = "Interface\\Icons\\INV_Sword_04",
	},
	{
		name = "Timely Buzzbee", quality = 4, price = 0, isUsable = true,
		id = 232624, -- a mount, its icon comes from the game
		isUnlearned = true, currency = TIMEWARPED_BADGE, amount = 5000,
	},
}


local function GetGradient(item)
	if not item.isUsable then return ns.GetUnavailableGradient() end
	if item.isUnlearned then return ns.GetUnlearnedGradient() end
end


-- Updates the rows to the current options
local function Update(self)
	local layout = ns.GetRowLayout()
	for i,row in ipairs(self.rows) do
		local item = ITEMS[i]
		row:SetLayout(layout)
		if item.currency then
			local info = C_CurrencyInfo.GetCurrencyInfo(item.currency)
			row.AltCurrency:SetSampleCost(info and info.iconFileID, item.amount)
		end
		row:SetAppearance(
			item.texture or C_Item.GetItemIconByID(item.id),
			ns.qualitycolors[item.quality].. item.name, item.price,
			item.isUsable, GetGradient(item)
		)
	end
	self:SetHeight(layout.height * #ITEMS + PADDING*2)
end


-- Rows like the ones in the vendor window, but with sample items and no clicking
function ns.NewRowPreview(parent)
	-- The vendor window's list has this background and border too
	local frame = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
	frame:SetSize(WIDTH + PADDING*2, 1)

	frame.rows = {}
	for i in ipairs(ITEMS) do
		local row = ns.NewMerchantItemFrame(frame)
		row:EnableMouse(false)
		row.popout:EnableMouse(false)
		row.AltCurrency:Hide() -- shown again for items that use it

		if i == 1 then
			row:SetPoint("TOPLEFT", PADDING, -PADDING)
		else
			row:SetPoint("TOPLEFT", frame.rows[i-1], "BOTTOMLEFT")
		end
		row:SetPoint("RIGHT", -PADDING, 0)

		frame.rows[i] = row
	end

	frame.Update = Update
	frame:Update()

	return frame
end
