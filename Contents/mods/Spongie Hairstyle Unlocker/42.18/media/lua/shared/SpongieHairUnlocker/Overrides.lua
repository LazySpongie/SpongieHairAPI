require "TimedActions/ISCutHair";
require "TimedActions/ISWearClothing";


---@diagnostic disable-next-line: duplicate-set-field
function ISCutHair:complete()
	local newHairStyle = getHairStylesInstance():FindMaleStyle(self.hairStyle)
	if self.character:isFemale() then
		newHairStyle = getHairStylesInstance():FindFemaleStyle(self.hairStyle)
	end

	if newHairStyle:getName():contains("Bald")then
		self.character:getHumanVisual():setHairColor(self.character:getHumanVisual():getNaturalHairColor())
	end

	local resetHairGrowingTime = true

	-- if we're attaching our hair we need to set the non attached model, or if we untie, we reset our model
	if newHairStyle:isAttachedHair() and not self.character:getHumanVisual():getNonAttachedHair() then
		self.character:getHumanVisual():setNonAttachedHair(self.character:getHumanVisual():getHairModel());
		resetHairGrowingTime = false
	end
	if self.character:getHumanVisual():getNonAttachedHair() and not newHairStyle:isAttachedHair() then
		self.character:getHumanVisual():setNonAttachedHair(nil);
		resetHairGrowingTime = false
	end
	self.character:getHumanVisual():setHairModel(self.hairStyle)
	self.character:resetModel()

	--if we dont check this then hair growth will be reset when switching to and from tied hairs
	if resetHairGrowingTime then
		self.character:resetHairGrowingTime();
	end

	
	local SpongieHairAPI = require("SpongieHairUnlocker/SpongieHairAPI")
	
	local hair = newHairStyle:getName()
	local usedHairgel = false
	if SpongieHairAPI:NeedHairGel(hair) then
		local hairgel = self.character:getInventory():getItemFromType("Hairgel", true, true)
		if hairgel then
			hairgel:UseAndSync()
			usedHairgel = true
		end
	end
	if SpongieHairAPI:NeedHairSpray(hair) and not usedHairgel then
		local hairspray = self.character:getInventory():getItemFromType("Hairspray2", true, true)
		if hairspray then
			hairspray:UseAndSync();
		end
	end
	sendHumanVisual(self.character)
	return true
end


local function doClothing(character, item)
	local bodylocation = item:getBodyLocation()
	if bodylocation == "" then return end

	character:setWornItem(bodylocation, item);
	
	local itemName = item:getName()

	local isHat = (bodylocation == ItemBodyLocation.HAT or bodylocation == ItemBodyLocation.FULL_HAT)
	if not isHat then return end
	
	local isBandanaOrVisor = itemName:contains("Band") or itemName:contains("Visor")
	if isBandanaOrVisor then return end

	local SpongieHairAPI = require("SpongieHairUnlocker/SpongieHairAPI")
	local flatHair = SpongieHairAPI:GetFlatHair(character:getHumanVisual():getHairModel())

	if not flatHair then return end

	character:getHumanVisual():setHairModel(flatHair)
	character:resetModel()
end


---@diagnostic disable-next-line: duplicate-set-field
function ISWearClothing:complete()
    if self.item == nil then
        return false
    end
	if self:isAlreadyEquipped(self.item) then
		return false;
	end

	-- kludge for knapsack sprayers
	if self.item:hasTag(ItemTag.REPLACE_PRIMARY) then
		if self.character:getPrimaryHandItem() then
			self.character:removeFromHands(self.character:getPrimaryHandItem())
		end
		self.character:setPrimaryHandItem(self.item)
	end
	
	if (instanceof(self.item, "InventoryContainer") or self.item:hasTag(ItemTag.WEARABLE)) and self.item:canBeEquipped() ~= "" then
		self.character:removeFromHands(self.item);
		self.character:setWornItem(self.item:canBeEquipped(), self.item);

	elseif self.item:getCategory() == "Clothing" or self.item:getCategory() == "AlarmClock" then
		doClothing(self.character, self.item)
	end
	return true;
end

