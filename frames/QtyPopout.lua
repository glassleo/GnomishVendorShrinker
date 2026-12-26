
local myname, ns = ...


-- The item is remembered from when the box was opened, because the row can show
-- another item by the time the player confirms
local function SplitStack(self, qty)
	ns.Purchase(self.splitid, qty)
end


-- Lets the player type how many to buy, in a box next to `owner`
function ns.OpenSplitStack(owner, id)
	if not GetMerchantItemLink(id) then return end

	owner.splitid = id
	owner.SplitStack = SplitStack
	StackSplitFrame:OpenStackSplitFrame(250, owner, "LEFT", "RIGHT")
end


function ns.CloseSplitStack(owner)
	if StackSplitFrame.owner == owner and StackSplitFrame:IsVisible() then
		StackSplitFrame:Hide()
	end
end


local function OnClick(self, button)
	ns.OpenSplitStack(self, self:GetParent():GetID())
end


function ns.NewQtyPopoutFrame(parent)
	local frame = CreateFrame("Button", nil, parent)

	frame:SetNormalTexture("Interface\\PaperDollInfoFrame\\UI-GearManager-FlyoutButton")
	frame:SetHighlightTexture("Interface\\PaperDollInfoFrame\\UI-GearManager-FlyoutButton")
	frame:GetNormalTexture():SetTexCoord(0.15625, 0.5, 0.84375, 0.5, 0.15625, 0, 0.84375, 0)
	frame:GetHighlightTexture():SetTexCoord(0.15625, 1, 0.84375, 1, 0.15625, 0.5, 0.84375, 0.5)

	frame:SetScript("OnClick", OnClick)
	frame:SetScript("OnHide", ns.CloseSplitStack)

	return frame
end
