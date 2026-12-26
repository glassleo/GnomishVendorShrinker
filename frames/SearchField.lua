
local myname, ns = ...


-- GameTooltip is shared with the whole UI, so its fonts have to be put back
local oldfonts = {}
local function RestoreTooltip()
  for line,font in pairs(oldfonts) do line:SetFontObject(font) end
  oldfonts = {}
end


local function ShrinkTooltip()
  RestoreTooltip()
  for i=1,GameTooltip:NumLines() do
    for _,side in ipairs({"Left", "Right"}) do
      local line = _G["GameTooltipText".. side.. i]
      local font = line and line:GetFontObject()
      if font then
        oldfonts[line] = font
        line:SetFontObject(i == 1 and GameTooltipText or GameTooltipTextSmall)
      end
    end
  end
end


function ns.NewSearchField(parent)
  -- The same template that the auction house search box is built on.  It has its
  -- own scripts, so hook ours in instead of replacing them.
  local editbox = CreateFrame("EditBox", nil, parent, "SearchBoxTemplate")
  editbox:SetSize(105, 22)
  editbox:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 55, 14)

  editbox:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
    GameTooltip:AddLine("Enter an item name to search")
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("Type search:", "bop   boe   bou", nil,nil,nil, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "boa   quest", 1,1,1, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "ilvl>=378  ilvl=359", 1,1,1, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "q=rare   q<4", 1,1,1, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "t:leather   t:shield", 1,1,1, 1,1,1)
    GameTooltip:AddDoubleLine("Modifiers:", "&   Match both", nil,nil,nil, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "|   Match either", 1,1,1, 1,1,1)
    GameTooltip:AddDoubleLine(" ", "!   Do not match", 1,1,1, 1,1,1)
    ShrinkTooltip()
    GameTooltip:Show()
  end)

  editbox:HookScript("OnLeave", function()
    GameTooltip:Hide()
    RestoreTooltip()
  end)
  editbox:HookScript("OnShow", function(self) self:SetText("") end)

  return editbox
end
