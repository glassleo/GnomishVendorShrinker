
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {
	rowsize = "medium", moneyformat = "coins", separator = "comma", splitstack = "both",
	unavailablecolor = "ffff0000", knownopacity = 0.35,
}


-- The money formats are shown as this price in the dropdown.  It's too small to have a
-- separator, since that is a setting of its own.
local SAMPLEPRICE = 1234567
local MONEYFORMATS = {"coins", "rounded", "numbers", "labels"}

local SAMPLENUMBER = 1234567
local SEPARATORS = {"comma", "space"}


-- In 1.0.0 the separator was part of the money format, like "coins-space"
local function UpgradeSettings()
	local format = ns.db.moneyformat:match("^(%a+)-space$")
	if format then ns.db.moneyformat, ns.db.separator = format, "space" end
end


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


-- The color is saved as a string like "ffff0000", alpha first.  The color picker doesn't
-- have opacity, so the alpha is not used.
local function AddColor(category, variable, key, name, tooltip, onchange)
	local setting = Settings.RegisterAddOnSetting(
		category, variable, key, ns.db,
		Settings.VarType.String, name, ns.dbdefaults[key]
	)
	setting:SetValueChangedCallback(onchange)
	Settings.CreateColorSwatch(category, setting, tooltip)
end


-- A slider in steps of 5%, saved as a number from 0 to 1
local function AddOpacity(category, variable, key, name, tooltip, onchange)
	local setting = Settings.RegisterAddOnSetting(
		category, variable, key, ns.db,
		Settings.VarType.Number, name, ns.dbdefaults[key]
	)
	setting:SetValueChangedCallback(onchange)

	local options = Settings.CreateSliderOptions(0.1, 1, 0.05)
	options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, FormatPercentageRounded)
	Settings.CreateSlider(category, setting, options, tooltip)
end


-- Adds sample rows that follow the options
--
-- Returns a function that updates them
local function AddRowPreview(category)
	local preview = ns.NewRowPreview(UIParent)
	preview:Hide()

	local initializer = Settings.CreateElementInitializer(
		"GnomishVendorShrinkerPreviewTemplate", {name = "Preview"}
	)

	function initializer:GetExtent()
		return preview:GetHeight()
	end

	local container
	function initializer:InitFrame(frame)
		container = frame
		preview:SetParent(frame)
		preview:ClearAllPoints()
		preview:SetPoint("TOPLEFT", frame, "TOP", -46, 0)
		preview:Show()
	end

	Settings.RegisterInitializer(category, initializer)

	return function()
		preview:Update()
		if container then container:SetHeight(preview:GetHeight()) end
	end
end


-- `onchange` is called after the player changes any option
function ns.RegisterOptions(onchange)
	UpgradeSettings()

	local category = Settings.RegisterVerticalLayoutCategory("Gnomish Vendor Shrinker")

	local UpdatePreview
	local function OnChange()
		onchange()
		UpdatePreview()
	end

	Settings.RegisterInitializer(category, CreateSettingsListSectionHeaderInitializer("Appearance"))
	AddDropdown(
		category, "GnomishVendorShrinker_RowSize", "rowsize",
		"Size", "The size of the rows in the vendor list",
		{{"small", "Small"}, {"medium", "Medium"}, {"large", "Large"}},
		OnChange
	)

	local moneychoices = {}
	for _,format in ipairs(MONEYFORMATS) do
		table.insert(moneychoices, {format, ns.GetPriceText(SAMPLEPRICE, format)})
	end
	AddDropdown(
		category, "GnomishVendorShrinker_MoneyFormat", "moneyformat",
		"Money format", "How gold, silver and copper prices are shown",
		moneychoices,
		OnChange
	)

	local separatorchoices = {}
	for _,separator in ipairs(SEPARATORS) do
		table.insert(separatorchoices, {separator, ns.BreakUpNumber(SAMPLENUMBER, separator)})
	end
	AddDropdown(
		category, "GnomishVendorShrinker_Separator", "separator",
		"Large numbers", "How thousands are separated in large prices",
		separatorchoices,
		OnChange
	)
	AddColor(
		category, "GnomishVendorShrinker_UnavailableColor", "unavailablecolor",
		"Unavailable items", "The highlight for items you can't use",
		OnChange
	)
	AddOpacity(
		category, "GnomishVendorShrinker_KnownOpacity", "knownopacity",
		"Known item opacity", "How visible recipes, mounts, pets, toys, cosmetics and heirlooms are when you already have them",
		OnChange
	)
	AddDropdown(
		category, "GnomishVendorShrinker_SplitStack", "splitstack",
		"Stack splitting", "How to choose the number of items to buy",
		{{"button", "Button"}, {"click", "Shift-Right Click"}, {"both", "Button or Shift-Right Click"}},
		OnChange
	)
	UpdatePreview = AddRowPreview(category)

	Settings.RegisterAddOnCategory(category)
end
