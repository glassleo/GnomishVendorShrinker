
local myname, ns = ...


local WIDTH = 296 -- as wide as the vendor's rows next to a scroll bar
local PADDING = 4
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
		name = "Enchanted Greatsword of the Fallen Kings", quality = 3, price = 125075,
		texture = "Interface\\Icons\\INV_Sword_04",
	},
}


-- Updates the rows to the current options
local function Update(self)
	local layout = ns.GetRowLayout()
	for i,row in ipairs(self.rows) do
		local item = ITEMS[i]
		row:SetLayout(layout)
		row:SetAppearance(
			item.texture, ns.qualitycolors[item.quality].. item.name, item.price,
			item.isUsable, not item.isUsable and ns.unusablegradient or nil
		)
	end
	self:SetHeight(layout.height * #ITEMS + PADDING*2)
end


-- Rows like the ones in the vendor window, but with made up items and no clicking
function ns.NewRowPreview(parent)
	-- The vendor window's list has this background and border too
	local frame = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
	frame:SetSize(WIDTH + PADDING*2, 1)

	frame.rows = {}
	for i in ipairs(ITEMS) do
		local row = ns.NewMerchantItemFrame(frame)
		row:EnableMouse(false)
		row.popout:EnableMouse(false)
		row.popout:SetScript("OnHide", nil)
		row.AltCurrency:Hide()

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
