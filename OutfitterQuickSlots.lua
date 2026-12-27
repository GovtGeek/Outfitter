Outfitter.FlyoutsUnavailable = EquipmentFlyoutFrame == nil
Outfitter._FlyoutQuickSlots = {}
----------------------------------------
function Outfitter._FlyoutQuickSlots:Construct()
	for _, vSlotName in ipairs(Outfitter.cSlotNames) do
		local vSlotButton = _G["Character"..vSlotName]
		if vSlotButton then
			Outfitter:HookScript(vSlotButton, "PreClick", function (...) self:PreClick(...) end)
			Outfitter:HookScript(vSlotButton, "PostClick", function (...) self:PostClick(...) end)
		end
	end

	local vFlyoutSettings = PaperDollItemsFrame.flyoutSettings or {} -- flyoutSettings are only in live
	Outfitter._FlyoutQuickSlots._getItemsFunc = function (pSlotID, pItemTable, ...)
		-- Remove items on the player from the choices
		for vLocation, vItemID in next, pItemTable do
			local vOnPlayer = bit.band(vLocation, ITEM_INVENTORY_LOCATION_PLAYER + ITEM_INVENTORY_LOCATION_BAGS + ITEM_INVENTORY_LOCATION_BANK) == ITEM_INVENTORY_LOCATION_PLAYER
			if vOnPlayer then pItemTable[vLocation] = nil end
		end
	end

	-- Assume that if getItemsFunc is nil that we created vFlyoutSettings as {} and don't have anything to hook to
	if vFlyoutSettings.getItemsFunc then
		hooksecurefunc(vFlyoutSettings, "getItemsFunc", Outfitter._FlyoutQuickSlots._getItemsFunc)
		--hooksecurefunc(vFlyoutSettings, "postGetItemsFunc", Outfitter._FlyoutQuickSlots._postGetItemsFunc)
	end
end

function Outfitter._FlyoutQuickSlots:PreClick(pButton, ...)
	if not Outfitter.Settings.Options.QuickslotFlyouts or Outfitter.FlyoutsUnavailable then return end
	self.CurrentInventorySlot = Outfitter.cSlotIDToInventorySlot[pButton:GetID()]
end

function Outfitter._FlyoutQuickSlots:PostClick(pButton, ...)
	if not Outfitter.Settings.Options.QuickslotFlyouts or Outfitter.FlyoutsUnavailable then return end
	local vSlotItemLink = Outfitter:GetInventorySlotIDLink(pButton.id or pButton:GetID())

	if EquipmentFlyoutFrame:IsVisible() and EquipmentFlyoutFrame.button == pButton then
		EquipmentFlyoutFrame:Hide()

	-- If there's an item on the cursor after clicking or the slot is empty then open the flyout
	elseif CursorHasItem() or not vSlotItemLink then
		pButton.popoutButton.flyoutLocked = true
		EquipmentFlyout_Show(pButton)
		EquipmentFlyoutPopoutButton_SetReversed(pButton.popoutButton, true)
	end
end

----------------------------------------
----------------------------------------

function Outfitter:InitializeQuickSlots()
	Outfitter.QuickSlots = Outfitter:New(Outfitter._FlyoutQuickSlots)
end

Outfitter:RegisterOutfitEvent("OUTFITTER_INIT", function () Outfitter:InitializeQuickSlots() end)
