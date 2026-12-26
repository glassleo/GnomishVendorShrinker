
local myname, ns = ...


-- Calls `test` with the left-hand text of each line in a link's tooltip.
-- Returns true as soon as a test passes
function ns.FindInTooltip(link, test)
	local data = C_TooltipInfo.GetHyperlink(link)
	if not data then return false end

	for _,line in ipairs(data.lines) do
		if line.leftText and test(line.leftText) then return true end
	end

	return false
end
