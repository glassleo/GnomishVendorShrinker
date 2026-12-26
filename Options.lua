
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {rowsize = "medium", moneyformat = "coins"}


-- The money formats are shown as this price in the dropdown
local SAMPLEPRICE = 12345678


-- `choices` is a list of {value, label} pairs
local function AddDropdown(category, variable, key, name, tooltip, choices, onchange)
	local setting = Settings.RegisterAddOnSetting(
		category, variable, key, ns.db,
		Settings.VarType.String, name, ns.dbdefaults[key]
	)
	setting:SetValueChangedCallback(onchange)

	local function GetOptions()
		local container = Settings.CreateControlTextContainer()
		for _,choice in ipairs(choices) do container:Add(unpack(choice)) end
		return container:GetData()
	end
	Settings.CreateDropdown(category, setting, GetOptions, tooltip)
end


-- `onchange` is called after the player changes any option
function ns.RegisterOptions(onchange)
	local category = Settings.RegisterVerticalLayoutCategory("Gnomish Vendor Shrinker")

	AddDropdown(
		category, "GnomishVendorShrinker_RowSize", "rowsize",
		"Row size", "The size of the rows in the vendor list",
		{{"small", "Small"}, {"medium", "Medium"}, {"large", "Large"}},
		onchange
	)
	AddDropdown(
		category, "GnomishVendorShrinker_MoneyFormat", "moneyformat",
		"Money display", "How gold, silver and copper prices are shown",
		{{"coins", GetMoneyString(SAMPLEPRICE, true)}, {"numbers", ns.GSC(SAMPLEPRICE)}},
		onchange
	)

	Settings.RegisterAddOnCategory(category)
end
