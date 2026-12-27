local addon = EasyAutoRepair

local strlower = strlower
local strmatch = strmatch
local strtrim = strtrim

function addon:PrintStatus()
    local status = self:GetStatusText(EasyAutoRepairDB.enabled)
    local provider = self:GetProviderLabel(EasyAutoRepairDB.provider)
    local elvUIStatus = EasyAutoRepairDB.elvUIDetected and "detected" or "not detected"
    local zygorStatus = EasyAutoRepairDB.zygorDetected and "detected" or "not detected"

    self:Print("Durability threshold: "..EasyAutoRepairDB.durabilityThreshold.."%; personal cap: "..(EasyAutoRepairDB.personalCap<0 and "unlimited" or (EasyAutoRepairDB.personalCap/10000).." gold")..".")
    self:Print("Auto repair is " .. status .. ". Provider: " .. provider .. ". ElvUI: " .. elvUIStatus .. ". Zygor: " .. zygorStatus .. ".")
end

SLASH_EASYAUTOREPAIR1 = "/ear"
SlashCmdList.EASYAUTOREPAIR = function(msg)
    msg = strlower(strtrim(msg or ""))

    if msg=="stats" then addon:PrintStats();return end
    local threshold=tonumber(msg:match("^threshold%s+(%d+)$"))
    if threshold and threshold<=100 then
        EasyAutoRepairDB.durabilityThreshold=threshold
        addon:Print("Durability threshold: "..threshold.."%.")
        return
    end
    local capText=msg:match("^cap%s+(%S+)$")
    if capText then
        local amount=tonumber(capText)
        if capText=="off" then EasyAutoRepairDB.personalCap=-1
        elseif amount and amount>=0 and amount<=100000 and amount*10000==math.floor(amount*10000) then EasyAutoRepairDB.personalCap=math.floor(amount*10000)
        else addon:Print("Use /ear cap <0-100000 gold> or /ear cap off.");return end
        addon:Print("Personal cap: "..(EasyAutoRepairDB.personalCap<0 and "unlimited" or (EasyAutoRepairDB.personalCap/10000).." gold")..".")
        return
    end
    if msg == "on" then
        EasyAutoRepairDB.enabled = true
        addon:SyncProviderState(false)
        addon:Print("Auto repair is now enabled.")
        return
    end

    if msg == "off" then
        EasyAutoRepairDB.enabled = false
        addon:SyncProviderState(false)
        addon:Print("Auto repair is now disabled.")
        return
    end

    if msg == "status" then
        addon:MaybePromptForProviderSelection("status")
        addon:PrintStatus()
        return
    end

    if msg == "" or msg == "toggle" then
        EasyAutoRepairDB.enabled = not EasyAutoRepairDB.enabled
        addon:SyncProviderState(false)
        addon:Print("Auto repair is now " .. addon:GetStatusText(EasyAutoRepairDB.enabled) .. ".")
        return
    end

    local provider = strmatch(msg, "^provider%s+(%S+)$")
    if provider == addon.PROVIDER_EAR or provider == "ear" then
        addon:SetProvider(addon.PROVIDER_EAR)
        return
    end

    if provider == addon.PROVIDER_ELVUI then
        addon:SetProvider(addon.PROVIDER_ELVUI)
        return
    end

    if provider == addon.PROVIDER_ZYGOR then
        addon:SetProvider(addon.PROVIDER_ZYGOR)
        return
    end

    addon:Print("Usage: /ear, /ear on, /ear off, /ear toggle, /ear status, /ear provider easyautorepair, /ear provider elvui, /ear provider zygor, /ear threshold 0-100, /ear cap <gold|off>, or /ear stats.")
end
