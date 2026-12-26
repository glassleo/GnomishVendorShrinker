
local myname, ns = ...


local function NewItemFrame(self, i)
	local item = self.NewAltCurrencyItemFrame(self.parent)

	if i == 1 then
		item:SetPoint("LEFT")
	else
		item:SetPoint("LEFT", self[i-1], "RIGHT")
	end

	self[i] = item
	return item
end


local itemframesets = {}
local function SetValue(self, i)
	local items = itemframesets[self]
	for _,item in ipairs(items) do item:Hide() end

	local num = GetMerchantItemCostInfo(i)
	self:SetShown(num > 0)

	if num > 0 then
		for j=1,num do items[j]:SetValue(i, j, self.font) end
		self:SizeToFit()
	end
end


-- Shows a cost that isn't from the vendor, for the preview in the options.  SizeToFit
-- only works while the frame is visible, and the preview is also updated when hidden.
local function SetSampleCost(self, texture, amount)
	local item = itemframesets[self][1]
	item:EnableMouse(false) -- its tooltip only works for the vendor's items
	self:SetSize(item:SetCost(texture, amount, self.font), item:GetHeight())
	self:Show()
end


local frames = {}
local MT = {__index = NewItemFrame}
function ns.NewAltCurrencyFrame(parent)
	local frame = CreateFrame("Frame", nil, parent)
	frame:SetSize(1,1)

	local t = {
		parent = frame,
		NewAltCurrencyItemFrame = ns.NewAltCurrencyItemFrame,
	}
	itemframesets[frame] = setmetatable(t, MT)

	frame.SetValue = SetValue
	frame.SetSampleCost = SetSampleCost
	frame.SizeToFit = ns.SizeToFit

	return frame
end
