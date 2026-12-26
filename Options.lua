
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {iconsize = "small"}


-- `onchange` is called after the player picks a different icon size
function ns.RegisterOptions(onchange)
	local category = Settings.RegisterVerticalLayoutCategory("Gnomish Vendor Shrinker")

	local setting = Settings.RegisterAddOnSetting(
		category, "GnomishVendorShrinker_IconSize", "iconsize", ns.db,
		Settings.VarType.String, "Icon size", ns.dbdefaults.iconsize
	)
	setting:SetValueChangedCallback(onchange)

	local function GetOptions()
		local container = Settings.CreateControlTextContainer()
		container:Add("small", "Small")
		container:Add("large", "Large")
		return container:GetData()
	end
	Settings.CreateDropdown(category, setting, GetOptions, "The size of the item icons in the vendor list")

	Settings.RegisterAddOnCategory(category)
end
