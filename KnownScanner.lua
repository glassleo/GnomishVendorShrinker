
local myname, ns = ...


local function HasHeirloom(id)
	return C_Heirloom.IsItemHeirloom(id) and C_Heirloom.PlayerHasHeirloom(id)
end


local function HasMount(id)
	local mount = C_MountJournal.GetMountFromItem(id)
	return mount and select(11, C_MountJournal.GetMountInfoByID(mount))
end


local function HasPet(id)
	local species = select(13, C_PetJournal.GetPetInfoByItemID(id))
	return species and C_PetJournal.GetNumCollectedInfo(species) > 0
end


local function HasCosmetic(link)
	return C_Item.IsCosmeticItem(link) and C_TransmogCollection.PlayerHasTransmogByItemInfo(link)
end


local function IsKnownText(text)
	return text == ITEM_SPELL_KNOWN
end


-- Recipes and cosmetic sets have no simple check of their own, but say that they're
-- known in the tooltip
local function IsKnown(link)
	return ns.FindInTooltip(link, IsKnownText)
end


local function IsCollected(id, link)
	return HasHeirloom(id) or HasMount(id) or HasPet(id) or PlayerHasToy(id)
		or HasCosmetic(link) or IsKnown(link)
end


ns.knowns = setmetatable({}, {
	__index = function(t, i)
		local id = ns.ids[i]
		if not id then return end

		if IsCollected(id, i) then
			t[i] = true
			return true
		end
	end
})


-- "Requires Previous Rank"
local PREV_RANK = TOOLTIP_SUPERCEDING_SPELL_NOT_KNOWN
local function IsPrevRankText(text)
	return text == PREV_RANK
end


local function NeedsRank(link)
	return ns.FindInTooltip(link, IsPrevRankText)
end


ns.unmet_requirements = setmetatable({}, {
	__index = function(t, i)
		local id = ns.ids[i]
		if not id then return end

		if NeedsRank(i) then
			t[i] = true
			return true
		end
	end
})
