
local myname, ns = ...



local RECIPE = C_Item.GetItemClassInfo(Enum.ItemClass.Recipe)
local GARRISON_ICONS = {[1001489] = true, [1001490] = true, [1001491] = true}


-- Cosmetic items, and items that teach a whole set
local function IsCosmetic(link)
	return C_Item.IsCosmeticItem(link) or C_Item.GetItemLearnTransmogSet(link)
end


local function Knowable(link)
	local id = ns.ids[link]
	if not id then return false end
	if C_Heirloom.IsItemHeirloom(id) then return true end
	if C_MountJournal.GetMountFromItem(id) then return true end
	if C_PetJournal.GetPetInfoByItemID(id) then return true end
	if select(2, C_ToyBox.GetToyInfo(id)) then return true end
	if IsCosmetic(link) then return true end

	local _, _, _, _, _, class, _, _, _, texture = C_Item.GetItemInfo(link)
	if class == RECIPE or GARRISON_ICONS[texture] then return true end
end


local function RecipeNeedsRank(link)
	local _, _, _, _, _, class = C_Item.GetItemInfo(link)
	if class ~= RECIPE then return end
	return ns.unmet_requirements[link]
end


-- Also used by the preview in the options
ns.unusablegradient = {CreateColor(1, 0, 0, 0.3), CreateColor(1, 0, 0, 0)} -- red
ns.unlearnedgradient = {CreateColor(0.5, 0.5, 1, 1), CreateColor(0, 0, 1, 0)} -- blue


-- Returns nil if the row should have no background
function ns.GetRowGradient(index)
	local link = GetMerchantItemLink(index)
	if not (link and Knowable(link)) then
		local _, _, _, _, _, isUsable = ns.GetMerchantItemInfo(index)
		return not isUsable and ns.unusablegradient or nil
	end

	if ns.knowns[link] then
		return nil
	elseif RecipeNeedsRank(link) then
		return ns.unusablegradient
	else
		return ns.unlearnedgradient
	end
end


local QUALITY_COLORS = setmetatable({}, {
	__index = function(t,i)
		-- GetItemQualityColor only takes numbers, so fall back to white
		local _, _, _, hex = C_Item.GetItemQualityColor(tonumber(i) or 1)
		t[i] = "|c".. hex
		return "|c".. hex
	end
})
ns.qualitycolors = QUALITY_COLORS


function ns.GetRowTextColor(index)
	local link = GetMerchantItemLink(index)
	if not link then return QUALITY_COLORS.default end

	-- Grey out if already known
	if Knowable(link) and ns.knowns[link] then return QUALITY_COLORS[0] end

	local _, _, quality = C_Item.GetItemInfo(link)
	return QUALITY_COLORS[quality or 1]
end


function ns.GetRowVertexColor(isUsable)
	if isUsable then return 1.0, 1.0, 1.0
	else             return 0.9, 0.0, 0.0
	end
end
