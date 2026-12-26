
local myname, ns = ...


local COINGAP, NUMBERGAP = 2, 4
local COINS = {
	{atlas = "coin-gold", value = 10000},
	{atlas = "coin-silver", value = 100},
	{atlas = "coin-copper", value = 1},
}


-- Like BreakUpLargeNumbers, but with spaces: 1 234 567
local function BreakUpWithSpaces(amount)
	local text = string.format("%d", amount)
	local first = (#text - 1) % 3 + 1
	return text:sub(1, first).. text:sub(first + 1):gsub("%d%d%d", " %0")
end


-- Converts a price in copper into a colored string like 1,234g 56s 78c.  Like ns.GSC,
-- it leaves out silver and copper on very large prices.
local function LabeledGSC(cash, breakup)
	local g, s, c = floor(cash/10000), floor(cash/100)%100, cash%100
	if g > 99999 then s, c = 0, 0 end

	local parts = {}
	if g > 0 then table.insert(parts, "|cffffd700".. breakup(g).. "g|r") end
	if s > 0 then table.insert(parts, "|cffc7c7cf".. s.. "s|r") end
	if c > 0 then table.insert(parts, "|cffeda55f".. c.. "c|r") end
	return table.concat(parts, " ")
end


-- Rounds a price up to whole gold, or to whole silver if it's less than 1 gold
local function RoundUp(cash)
	local unit = cash >= 10000 and 10000 or cash >= 100 and 100 or 1
	return math.ceil(cash / unit) * unit
end


-- Every format in the options.  The ones with `text` are drawn as that text, the
-- others with coins.
local FORMATS = {
	coins = {},
	rounded = {round = true},
	numbers = {text = function(cash, breakup) return ns.GSC(cash, nil, breakup) end},
	labels = {text = LabeledGSC},
}
for _,name in ipairs({"coins", "rounded", "numbers", "labels"}) do
	local format = FORMATS[name]
	format.breakup = BreakUpLargeNumbers
	FORMATS[name.. "-space"] = {
		round = format.round, text = format.text, breakup = BreakUpWithSpaces,
	}
end


-- Returns the price as text, with the coins as icons in it (or letters in
-- colorblind mode)
function ns.GetPriceText(price, formatname)
	local format = FORMATS[formatname] or FORMATS.coins
	if format.round then price = RoundUp(price) end
	if format.text then return format.text(price, format.breakup) end

	-- The first number is the only one that can be large
	local text = GetMoneyString(price)
	return (text:gsub("^%d+", function(amount) return format.breakup(tonumber(amount)) end))
end


-- The coins are separate textures.  With icons inside the text (as made by
-- GetMoneyString) the game measures the width wrong, and the coins don't line up
-- from row to row.
local function SetCoins(self, price, breakup)
	local x, last = 0
	for i=3,1,-1 do
		local coin, value = self.coins[i], COINS[i].value
		local amount = floor(price / value)
		if i > 1 then amount = amount % 100 end

		coin.icon:SetShown(amount > 0)
		coin.text:SetShown(amount > 0)
		if amount > 0 then
			if x > 0 then x = x + NUMBERGAP end
			coin.icon:SetPoint("RIGHT", -x, 0)
			x = x + self.coinsize + COINGAP

			-- Reserve two digits, so the next coin is in the same place on every row
			coin.text:SetText("00")
			local width = coin.text:GetStringWidth()
			coin.text:SetText(breakup(amount))
			coin.text:SetPoint("RIGHT", -x, 0)

			last = x + coin.text:GetStringWidth()
			x = x + math.max(width, coin.text:GetStringWidth())
		end
	end
	return last
end


local function SetPrice(self, price)
	for _,coin in ipairs(self.coins) do
		coin.icon:Hide()
		coin.text:Hide()
	end
	self.text:SetText("")

	local width = 0
	if price > 0 then
		local format = FORMATS[ns.db.moneyformat] or FORMATS.coins
		if format.text or GetCVarBool("colorblindMode") then
			self.text:SetText(ns.GetPriceText(price, ns.db.moneyformat))
			width = self.text:GetStringWidth()
		else
			if format.round then price = RoundUp(price) end
			width = SetCoins(self, price, format.breakup)
		end
	end
	self:SetWidth(math.max(width, 1))
end


local function SetFont(self, font)
	self.text:SetFontObject(font)
	local _, height = self.text:GetFont()
	self.coinsize = floor(height + 0.5) - 1
	for _,coin in ipairs(self.coins) do
		coin.text:SetFontObject(font)
		coin.icon:SetSize(self.coinsize, self.coinsize)
	end
end


function ns.NewPriceFrame(parent, font)
	local frame = CreateFrame("Frame", nil, parent)
	frame:SetSize(1, 16)

	frame.text = frame:CreateFontString(nil, nil, font)
	frame.text:SetPoint("RIGHT")

	frame.coins = {}
	for i,info in ipairs(COINS) do
		local icon = frame:CreateTexture(nil, "ARTWORK")
		icon:SetAtlas(info.atlas)
		frame.coins[i] = {icon = icon, text = frame:CreateFontString(nil, nil, font)}
	end

	frame.SetFont = SetFont
	frame.SetPrice = SetPrice
	frame:SetFont(font)

	return frame
end
