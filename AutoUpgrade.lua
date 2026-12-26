print("AutoUpgrade: script loaded");

function OnAutoUpgradeClicked()
    local playerID = Game.GetLocalPlayer();
    if (playerID == nil or playerID < 0) then
        print("AutoUpgrade: no local player");
        return;
    end

    local player = Players[playerID];
    if (player == nil) then
        print("AutoUpgrade: no player object");
        return;
    end

    local treasury = player:GetTreasury();
    local playerUnits = player:GetUnits();
    local remainingGold = treasury:GetGoldBalance();

    -- Collect first, upgrade second
    local candidates = {};
    for _, unit in playerUnits:Members() do
        if (UnitManager.CanStartCommand(unit, UnitCommandTypes.UPGRADE, true)) then
            table.insert(candidates, unit);
        end
    end
    print("AutoUpgrade: candidates = " .. #candidates);

    local upgraded, skipped = 0, 0;
    for _, unit in ipairs(candidates) do
        local cost = 0;
        if (unit.GetUpgradeCost ~= nil) then
            cost = unit:GetUpgradeCost() or 0;
        end

        if (cost <= remainingGold) then
            UnitManager.RequestCommand(unit, UnitCommandTypes.UPGRADE);
            remainingGold = remainingGold - cost;
            upgraded = upgraded + 1;
        else
            skipped = skipped + 1;
        end
    end

    print(string.format("AutoUpgrade: done (upgraded=%d, skipped_for_gold=%d)", upgraded, skipped));
end

function Initialize()
    ContextPtr:SetHide(false);

    -- Mod UIs are normally added under /InGame/AdditionalUserInterfaces, which
    -- renders above every screen and is never bulk-hidden. Reparent our root
    -- into the HUD container instead so we share the minimap's visibility:
    -- fullscreen screens draw over the HUD, and InGame's bulk-hide (diplomacy,
    -- fullscreen map, end-game, popups, etc.) hides the HUD and this button.
    local hud = ContextPtr:LookUpControl("/InGame/HUD");
    if (hud ~= nil) then
        Controls.AutoUpgradeRoot:ChangeParent(hud);
    else
        print("AutoUpgrade: could not find /InGame/HUD; keeping default parent");
    end

    Controls.AutoUpgradeButton:RegisterCallback(Mouse.eLClick, OnAutoUpgradeClicked);
end

Initialize();
