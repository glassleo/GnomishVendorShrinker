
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


-- Fades out the color from the options to the right
function ns.GetUnavailableGradient()
	local r, g, b = CreateColorFromHexString(ns.db.unavailablecolor):GetRGB()
	return {CreateColor(r, g, b, 0.3), CreateColor(r, g, b, 0)}
end


-- Returns nil if the row should have no background
function ns.GetRowGradient(index)
	local link = GetMerchantItemLink(index)
	if link and Knowable(link) then
		if ns.knowns[link] then return nil end
		if RecipeNeedsRank(link) then return ns.GetUnavailableGradient() end
	end

	local _, _, _, _, _, isUsable = ns.GetMerchantItemInfo(index)
	return not isUsable and ns.GetUnavailableGradient() or nil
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

	local _, _, quality = C_Item.GetItemInfo(link)
	return QUALITY_COLORS[quality or 1]
end


-- Fades out the whole row if the item is already known
function ns.GetRowAlpha(index)
	local link = GetMerchantItemLink(index)
	if link and Knowable(link) and ns.knowns[link] then return ns.db.knownopacity end
	return 1
end


function ns.GetRowVertexColor(isUsable)
	if isUsable then return 1.0, 1.0, 1.0 end

	local r, g, b = CreateColorFromHexString(ns.db.unavailablecolor):GetRGB()
	return r * 0.9, g * 0.9, b * 0.9
end
