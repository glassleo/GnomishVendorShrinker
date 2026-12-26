
local myname, ns = ...


ns.dbname = "GnomishVendorShrinkerDB"
ns.dbdefaults = {rowsize = "medium", moneyformat = "coins", splitstack = "both"}


-- The money formats are shown as this price in the dropdown
local SAMPLEPRICE = 12345678
local MONEYFORMATS = {
	"coins", "coins-space",
	"rounded", "rounded-space",
	"numbers", "numbers-space",
	"labels", "labels-space",
}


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
	AddDropdown(
		category, "GnomishVendorShrinker_SplitStack", "splitstack",
		"Stack splitting", "How to choose the number of items to buy",
		{{"button", "Button"}, {"click", "Shift-Right Click"}, {"both", "Button or Shift-Right Click"}},
		OnChange
	)
	UpdatePreview = AddRowPreview(category)

	Settings.RegisterAddOnCategory(category)
end
