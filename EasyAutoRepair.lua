local ADDON_NAME = ...

EasyAutoRepair = EasyAutoRepair or {}

EasyAutoRepair.ADDON_NAME = ADDON_NAME
EasyAutoRepair.PREFIX = "|cff33ff99EasyAutoRepair|r: "
EasyAutoRepair.PROVIDER_EAR = "easyautorepair"
EasyAutoRepair.PROVIDER_ELVUI = "elvui"
EasyAutoRepair.PROVIDER_ZYGOR = "zygor"
EasyAutoRepair.ELVUI_ADDON_NAME = "ElvUI"
EasyAutoRepair.POPUP_NAME = "EASYAUTOREPAIR_PROVIDER_SELECT"
EasyAutoRepair.defaults = {
    enabled = true,
    durabilityThreshold = 100,
    personalCap = -1,
    provider = "easyautorepair",
    elvUIDetected = false,
    zygorDetected = false,
    providerPromptSignature = "",
    providerPromptSignatures = {},
    zygorAutoRepairMode = nil,
}

local frame = CreateFrame("Frame")
EasyAutoRepair.promptedSessionSignature = nil

function EasyAutoRepair:Print(message)
    print(self.PREFIX .. message)
end

function EasyAutoRepair:GetStatusText(enabled)
    return enabled and "enabled" or "disabled"
end

function EasyAutoRepair:InitializeDatabase()
    EasyAutoRepairDB = EasyAutoRepairDB or {}

    for key, value in pairs(self.defaults) do
        if EasyAutoRepairDB[key] == nil then
            EasyAutoRepairDB[key] = value
        end
    end

    local d=EasyAutoRepairDB.durabilityThreshold
    if type(d)~="number" or d<0 or d>100 or d~=math.floor(d) then EasyAutoRepairDB.durabilityThreshold=100 end
    local c=EasyAutoRepairDB.personalCap
    if type(c)~="number" or c< -1 or c>1000000000 or c~=math.floor(c) then EasyAutoRepairDB.personalCap=-1 end
    if type(EasyAutoRepairDB.providerPromptSignatures) ~= "table" then
        EasyAutoRepairDB.providerPromptSignatures = {}
    end

    if type(EasyAutoRepairDB.providerPromptSignature) == "string" and EasyAutoRepairDB.providerPromptSignature ~= "" then
        EasyAutoRepairDB.providerPromptSignatures[EasyAutoRepairDB.providerPromptSignature] = true
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_CLOSED")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "MERCHANT_CLOSED" or event == "PLAYER_LEAVING_WORLD" then
        EasyAutoRepair:HandleMerchantClosed()
        return
    end

    if event == "ADDON_LOADED" then
        if arg1 == EasyAutoRepair.ADDON_NAME then
            EasyAutoRepair:InitializeDatabase()
        elseif arg1 == EasyAutoRepair.ELVUI_ADDON_NAME and EasyAutoRepairDB then
            EasyAutoRepair:SyncProviderState(false)
        end
        return
    end

    if event == "PLAYER_LOGIN" then
        EasyAutoRepair:SyncProviderState(false)
        EasyAutoRepair:Print("Loaded. Use /ear status or /ear provider easyautorepair|elvui|zygor.")
        if EasyAutoRepair:IsElvUIAvailable() then
            EasyAutoRepair:Print("ElvUI detected. Preferred repair provider: " .. EasyAutoRepair:GetProviderLabel(EasyAutoRepairDB.provider) .. ".")
        end
        if EasyAutoRepair:IsZygorAvailable() then
            EasyAutoRepair:Print("Zygor detected. Preferred repair provider: " .. EasyAutoRepair:GetProviderLabel(EasyAutoRepairDB.provider) .. ".")
        end
        EasyAutoRepair:MaybePromptForProviderSelection("login")
        return
    end

    if event == "MERCHANT_SHOW" then
        EasyAutoRepair:MaybePromptForProviderSelection("merchant")
        if not (EasyVendorSuite and EasyVendorSuite:Enabled()) then EasyAutoRepair:HandleMerchantShow() end
    end
end)
