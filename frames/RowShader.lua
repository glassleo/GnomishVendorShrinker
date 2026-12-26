
local myname, ns = ...



local RECIPE = C_Item.GetItemClassInfo(Enum.ItemClass.Recipe)
local UNLEARNED_OPACITY, UNAVAILABLE_OPACITY = 0.45, 0.3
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


-- The same hue and brightness, but as saturated as possible.  Grays are not changed.
local function Saturate(r, g, b)
	local low, high = math.min(r, g, b), math.max(r, g, b)
	if low == high then return r, g, b end

	local scale = high / (high - low)
	return (r - low) * scale, (g - low) * scale, (b - low) * scale
end


-- Fades out a color from the options to the right
local function NewGradient(hexcolor, opacity)
	local r, g, b = CreateColorFromHexString(hexcolor):GetRGB()
	local r2, g2, b2 = Saturate(r, g, b)
	return {CreateColor(r, g, b, opacity), CreateColor(r2, g2, b2, 0)}
end


-- Returns nil if this highlight is turned off
function ns.GetUnlearnedGradient()
	return ns.db.showunlearned and NewGradient(ns.db.unlearnedcolor, UNLEARNED_OPACITY) or nil
end


function ns.GetUnavailableGradient()
	return NewGradient(ns.db.unavailablecolor, UNAVAILABLE_OPACITY)
end


-- Returns nil if the row should have no background
function ns.GetRowGradient(index)
	local link = GetMerchantItemLink(index)
	if link and Knowable(link) then
		if ns.knowns[link] then return nil end
		if RecipeNeedsRank(link) then return ns.GetUnavailableGradient() end

		local gradient = ns.GetUnlearnedGradient()
		if gradient then return gradient end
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

	-- Grey out if already known
	if Knowable(link) and ns.knowns[link] then return QUALITY_COLORS[0] end

	local _, _, quality = C_Item.GetItemInfo(link)
	return QUALITY_COLORS[quality or 1]
end


function ns.GetRowVertexColor(isUsable)
	if isUsable then return 1.0, 1.0, 1.0 end

	local r, g, b = CreateColorFromHexString(ns.db.unavailablecolor):GetRGB()
	return r * 0.9, g * 0.9, b * 0.9
end
