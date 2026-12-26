
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {rowsize = "medium", moneyformat = "coins"}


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


-- Adds a row that shows a sample price in the chosen format
--
-- Returns a function that updates the sample
local SAMPLEPRICE = 12345678
local function AddPricePreview(category)
	local price = ns.NewPriceFrame(UIParent, "NumberFontNormal")
	price:Hide()
	local function Update() price:SetPrice(SAMPLEPRICE) end

	local initializer = Settings.CreateElementInitializer(
		"GnomishVendorShrinkerPricePreviewTemplate", {name = "Preview"}
	)
	function initializer:InitFrame(frame)
		price:SetParent(frame)
		price:ClearAllPoints()
		price:SetPoint("LEFT", frame, "CENTER", -40, 3)
		price:Show()
		Update()
	end
	Settings.RegisterInitializer(category, initializer)

	return Update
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

	local UpdatePreview
	AddDropdown(
		category, "GnomishVendorShrinker_MoneyFormat", "moneyformat",
		"Money display", "How gold, silver and copper prices are shown",
		{{"coins", "Default"}, {"numbers", "Compact"}},
		function()
			onchange()
			UpdatePreview()
		end
	)
	UpdatePreview = AddPricePreview(category)

	Settings.RegisterAddOnCategory(category)
end
