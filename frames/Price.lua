
local myname, ns = ...


local COINGAP, NUMBERGAP = 2, 4
local COINS = {
	{atlas = "coin-gold", value = 10000},
	{atlas = "coin-silver", value = 100},
	{atlas = "coin-copper", value = 1},
}


-- Converts a price in copper into a colored string like 1,234g 56s 78c.  Like ns.GSC,
-- it leaves out silver and copper on very large prices.
function ns.LabeledGSC(cash)
	local g, s, c = floor(cash/10000), floor(cash/100)%100, cash%100
	if g > 99999 then s, c = 0, 0 end

	local parts = {}
	if g > 0 then table.insert(parts, "|cffffd700".. BreakUpLargeNumbers(g).. "g|r") end
	if s > 0 then table.insert(parts, "|cffc7c7cf".. s.. "s|r") end
	if c > 0 then table.insert(parts, "|cffeda55f".. c.. "c|r") end
	return table.concat(parts, " ")
end


-- Rounds a price up to whole gold, or to whole silver if it's less than 1 gold
function ns.RoundUpPrice(cash)
	local unit = cash >= 10000 and 10000 or cash >= 100 and 100 or 1
	return math.ceil(cash / unit) * unit
end


-- The coins are separate textures.  With icons inside the text (as made by
-- GetMoneyString) the game measures the width wrong, and the coins don't line up
-- from row to row.
local function SetCoins(self, price)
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
			coin.text:SetText(BreakUpLargeNumbers(amount))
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

	if ns.db.moneyformat == "rounded" then price = ns.RoundUpPrice(price) end

	local width = 0
	if price > 0 then
		if ns.db.moneyformat == "numbers" then
			self.text:SetText(ns.GSC(price))
			width = self.text:GetStringWidth()
		elseif ns.db.moneyformat == "labels" then
			self.text:SetText(ns.LabeledGSC(price))
			width = self.text:GetStringWidth()
		elseif GetCVarBool("colorblindMode") then
			-- Uses letters instead of coins
			self.text:SetText(GetMoneyString(price, true))
			width = self.text:GetStringWidth()
		else
			width = SetCoins(self, price)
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
