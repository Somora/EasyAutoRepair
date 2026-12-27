local addon=EasyAutoRepair
EasyVendorSuite:Register("repair",{
    enabled=function() return EasyAutoRepairDB and EasyAutoRepairDB.vendorSuite==true end,
    setEnabled=function(v) if EasyAutoRepairDB then EasyAutoRepairDB.vendorSuite=v end end,
    external=function()
        local db=EasyAutoRepairDB
        if not db then return true end
        if db.enabled and db.provider~=addon.PROVIDER_EAR then return true end
        return (addon:IsElvUIAvailable() and addon:GetElvUIAutoRepairMode()~="NONE")
            or (addon:IsZygorAvailable() and addon:GetZygorAutoRepairMode()~=1) or false
    end,
    stats=function() return addon.sessionPersonal,addon.sessionGuild end,
    start=function(done)
        addon:MaybePromptForProviderSelection("merchant")
        addon:HandleMerchantShow(done)
    end,
    cancel=function() addon:CancelPendingRepair() end,
})
