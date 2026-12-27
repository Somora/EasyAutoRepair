local addon = EasyAutoRepair
local coin=(C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
local repairFrame=CreateFrame("Frame")
local pendingRepair,merchantRepairStarted,callback
local visitPersonal,visitGuild=0,0
addon.sessionPersonal,addon.sessionGuild=0,0
local function number(v)
    return (not issecretvalue or not issecretvalue(v)) and type(v)=="number" and v>=0 and v==v
end
local function clear()
    pendingRepair=nil
    repairFrame:UnregisterAllEvents()
    repairFrame:SetScript("OnUpdate",nil)
end
local function finish(ok)
    clear()
    local done=callback;callback=nil
    if done then done(ok,visitPersonal,visitGuild) end
end
function addon:CancelPendingRepair() finish(not pendingRepair) end
function addon:HandleMerchantClosed()
    self:CancelPendingRepair()
    merchantRepairStarted=false;visitPersonal=0;visitGuild=0
end
function addon:PrintStats()
    self:Print("Confirmed this session: personal "..coin(self.sessionPersonal).."; guild "..coin(self.sessionGuild)..".")
end
local function begin(useGuild,cost)
    local money=GetMoney()
    if not number(money) then finish(false);return end
    pendingRepair={useGuild=useGuild,cost=cost,money=money,elapsed=0,checkElapsed=0}
    repairFrame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
    repairFrame:RegisterEvent("UI_ERROR_MESSAGE")
    repairFrame:SetScript("OnUpdate",function(_,dt) addon:UpdatePendingRepair(dt) end)
    local ok=pcall(RepairAllItems,useGuild)
    if not ok then addon:Print("Repair request unconfirmed. Check gear.");finish(false) end
end
function addon:TryRepairWithPlayerMoney(cost)
    if pendingRepair then return end
    if not number(cost) then finish(false);return end
    if cost<=0 then finish(true);return end
    local money=GetMoney()
    if not number(money) then finish(false);return end
    if money<cost then self:Print("Not enough money to repair.");finish(true);return end
    local cap=EasyAutoRepairDB.personalCap
    if cap>=0 and cost>math.max(0,cap-visitPersonal) then
        self:Print("Personal repair cap reached. No personal funds spent.");finish(true);return
    end
    begin(false,cost)
end
function addon:UpdatePendingRepair(dt)
    local a=pendingRepair
    if not a then return end
    if not EasyAutoRepairDB.enabled or EasyAutoRepairDB.provider~=self.PROVIDER_EAR or
       not CanMerchantRepair() or (InCombatLockdown and InCombatLockdown()) or self:IsProviderConfigurationOutOfSync() or (callback and EasyVendorSuite and EasyVendorSuite:ExternalRisk()) then
        finish(false);return
    end
    a.elapsed=a.elapsed+dt;a.checkElapsed=a.checkElapsed+dt
    if a.checkElapsed<0.1 then return end
    a.checkElapsed=0
    if a.durabilityUpdated or a.guildRejected then
        local remaining=GetRepairAllCost()
        local money=GetMoney()
        if number(remaining) and number(money) then
            local cost=a.cost-remaining
            if a.durabilityUpdated and cost>0 and money==a.money-(a.useGuild and 0 or cost) then
                clear()
                if a.useGuild then
                    visitGuild=visitGuild+cost;self.sessionGuild=self.sessionGuild+cost
                    if remaining==0 then self:Print("Repaired with guild funds.");finish(true)
                    else self:Print("Guild covered "..coin(cost)..".");self:TryRepairWithPlayerMoney(remaining) end
                else
                    visitPersonal=visitPersonal+cost;self.sessionPersonal=self.sessionPersonal+cost
                    if remaining==0 then self:Print("Repaired with personal funds for "..coin(cost)..".")
                    else self:Print("Personal funds covered "..coin(cost).."; some repairs remain.") end
                    finish(true)
                end
                return
            elseif a.guildRejected and money==a.money then
                clear();self:TryRepairWithPlayerMoney(remaining);return
            end
        end
    end
    if a.elapsed>=5 then self:Print("Repair result was not confirmed. Please check your gear.");finish(false) end
end
repairFrame:SetScript("OnEvent",function(_,event,errorType)
    local a=pendingRepair
    if not a then return end
    if event=="UPDATE_INVENTORY_DURABILITY" then a.durabilityUpdated=true
    elseif event=="UI_ERROR_MESSAGE" then
        if issecretvalue and issecretvalue(errorType) then return end
        local guildError=LE_GAME_ERR_GUILD_NOT_ENOUGH_MONEY
        local personalError=LE_GAME_ERR_NOT_ENOUGH_MONEY
        if a.useGuild and ((guildError and errorType==guildError) or (personalError and errorType==personalError)) then a.guildRejected=true
        elseif not a.useGuild and personalError and errorType==personalError then
            addon:Print("Not enough money to repair.");finish(false)
        end
    end
end)
local function needsRepair(threshold)
    -- 100 preserves historical behavior, including repairable equipment in bags.
    if threshold==100 then return true end
    if type(GetInventoryItemDurability)~="function" then return nil end
    local any=false;local low=false
    for slot=1,19 do
        local ok,current,maximum=pcall(GetInventoryItemDurability,slot)
        if not ok then return nil end
        if current~=nil or maximum~=nil then
            if not number(current) or not number(maximum) or maximum<=0 then return nil end
            any=true
            if current*100<=maximum*threshold then low=true end
        end
    end
    if not any then return false end
    return low
end
function addon:HandleMerchantShow(done)
    if merchantRepairStarted or pendingRepair then if done then done(false,0,0) end;return end
    callback=done
    if not EasyAutoRepairDB.enabled or EasyAutoRepairDB.provider~=self.PROVIDER_EAR or not CanMerchantRepair() then finish(true);return end
    if self:IsProviderConfigurationOutOfSync() or (InCombatLockdown and InCombatLockdown()) then finish(false);return end
    local total,could=GetRepairAllCost()
    if (issecretvalue and issecretvalue(could)) or not number(total) then finish(false);return end
    if not could or total<=0 then finish(true);return end
    local needed=needsRepair(EasyAutoRepairDB.durabilityThreshold)
    if needed~=true then
        if needed==nil then self:Print("Durability unavailable; no repair attempted.") end
        finish(needed~=nil);return
    end
    merchantRepairStarted=true
    if type(CanGuildBankRepair)=="function" and IsInGuild() and CanGuildBankRepair() then begin(true,total)
    else self:TryRepairWithPlayerMoney(total) end
end
