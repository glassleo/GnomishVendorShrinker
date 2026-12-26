
local myname, ns = ...


-- Unpacks the table from C_MerchantFrame.GetItemInfo into the values our frames
-- use: name, texture, price, stackCount, numAvailable, isUsable, extendedCost
function ns.GetMerchantItemInfo(index)
	local info = C_MerchantFrame.GetItemInfo(index)
	if not info then return nil, nil, 0, 0, 0, false, false end

	local name, texture, available = info.name, info.texture, info.numAvailable
	if info.currencyID then
		-- The vendor is selling a currency, not an item
		name, texture, available = CurrencyContainerUtil.GetCurrencyContainerInfo(
			info.currencyID, available, name, texture
		)
	end

	return name, texture, info.price, info.stackCount, available,
		info.isPurchasable and info.isUsable, info.hasExtendedCost
end
