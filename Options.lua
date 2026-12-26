
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {rowsize = "medium"}


-- `onchange` is called after the player picks a different row size
function ns.RegisterOptions(onchange)
	local category = Settings.RegisterVerticalLayoutCategory("Gnomish Vendor Shrinker")

	local setting = Settings.RegisterAddOnSetting(
		category, "GnomishVendorShrinker_RowSize", "rowsize", ns.db,
		Settings.VarType.String, "Row size", ns.dbdefaults.rowsize
	)
	setting:SetValueChangedCallback(onchange)

	local function GetOptions()
		local container = Settings.CreateControlTextContainer()
		container:Add("small", "Small")
		container:Add("medium", "Medium")
		container:Add("large", "Large")
		return container:GetData()
	end
	Settings.CreateDropdown(category, setting, GetOptions, "The size of the rows in the vendor list")

	Settings.RegisterAddOnCategory(category)
end
