
local myname, ns = ...


-- Tells the scrollbar how many rows exist and how many can be seen at once.
-- Keeps the current offset, unless it is now past the end of the list
local function SetRows(self, total, visible)
	if total == self.total and visible == self.visible then return end
	self.total, self.visible = total, visible

	self.maxoffset = math.max(0, total - visible)
	self.offset = math.min(self.offset, self.maxoffset)

	local scrollable = self.maxoffset > 0
	self.updating = true
	self:SetPanExtentPercentage(scrollable and self.step / self.maxoffset or 0)
	self:SetVisibleExtentPercentage(scrollable and visible / total or 1)
	self:SetScrollPercentage(scrollable and self.offset / self.maxoffset or 0)
	self.updating = nil
end


local function OnScroll(self, percentage)
	if self.updating then return end

	local offset = math.floor(percentage * self.maxoffset + 0.5)
	if offset == self.offset then return end

	self.offset = offset
	self.callback()
end


-- Creates a scrollbar that moves in whole rows, using Blizzard's slim style.
-- It hides itself when there is nothing to scroll.
--
-- Set `scrollbar.step` to the number of rows the arrows and mouse wheel move.
-- `callback` is called when the user scrolls to a different row, read the new
-- position from `scrollbar.offset`
function ns.NewScrollBar(parent, callback)
	local f = CreateFrame("EventFrame", nil, parent, "MinimalScrollBar")

	f.step, f.callback = 1, callback
	f.offset, f.maxoffset = 0, 0
	f.wheelPanScalar = 1 -- Blizzard's default moves two steps per wheel click
	f.SetRows = SetRows

	f:RegisterCallback("OnScroll", OnScroll, f)
	f:SetHideIfUnscrollable(true)

	return f
end
