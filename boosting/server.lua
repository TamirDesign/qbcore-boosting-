-- Send store items (with picture) to client
-- Store purchased items for pickup
local pendingPickups = {}

RegisterNetEvent('boosting:openShop')
AddEventHandler('boosting:openShop', function()
    local src = source
    local items = {}
    for k, v in pairs(StoreConfig.Items) do
        table.insert(items, {
            id = k,
            name = v.name,
            description = v.description,
            price = v.price,
            type = v.type,
            picture = v.picture or ''
        })
    end
    TriggerClientEvent('boosting:showShop', src, items)
end)

-- Handle item purchase: save for pickup and notify client
RegisterNetEvent('boosting:buyItem')
AddEventHandler('boosting:buyItem', function(itemId)
    local src = source
    pendingPickups[src] = pendingPickups[src] or {}
    table.insert(pendingPickups[src], itemId)
    -- Send pickup location to client
    TriggerClientEvent('boosting:showPickupMarker', src)
end)

-- Handle pickup at marker
RegisterNetEvent('boosting:pickupItem')
AddEventHandler('boosting:pickupItem', function()
    local src = source
    if pendingPickups[src] and #pendingPickups[src] > 0 then
        for _, itemId in ipairs(pendingPickups[src]) do
            -- Give item (replace with your inventory logic)
            -- Example: exports['qb-core']:AddItem(src, itemId, 1)
            TriggerClientEvent('chat:addMessage', src, { args = { '^2[Boosting]', 'You picked up: '..itemId } })
        end
        pendingPickups[src] = nil
    else
        TriggerClientEvent('chat:addMessage', src, { args = { '^1[Boosting]', 'No items to pick up.' } })
    end
end)
-- Start receiving contracts event
RegisterNetEvent('boosting:startReceivingContracts')
AddEventHandler('boosting:startReceivingContracts', function()
    local src = source
    -- For demo: immediately start a boost job
    ExecuteCommand('startboost '..src)
end)

-- Car Boosting Server Script

-- Load config
local config = require 'config'

-- Simple player data (replace with DB for production)
local playerData = {}



RegisterCommand('startboost', function(source, args, raw)
    -- Get player class (default 1)
    local class = playerData[source] and playerData[source].class or 1
    -- Find available cars for class
    local availableCars = {}
    for _, car in ipairs(BoostingConfig.Cars) do
        if car.minLevel <= class then
            table.insert(availableCars, car)
        end
    end
    if #availableCars == 0 then
        TriggerClientEvent('chat:addMessage', source, { args = { '^1[Boosting]', 'No cars available for your class.' } })
        return
    end
    -- Pick random car and delivery
    local car = availableCars[math.random(#availableCars)]
    local carModel = car.model
    local carLabel = car.label
    local carPos = vector3(215.76 + math.random(-10,10), -810.12 + math.random(-10,10), 30.73)
    local deliveryVec = BoostingConfig.DeliveryPoints[math.random(#BoostingConfig.DeliveryPoints)]
    -- Store job info for player
    playerData[source] = playerData[source] or { class = 1, exp = 0 }
    playerData[source].currentJob = { car = car, delivery = deliveryVec }
    TriggerClientEvent('boosting:startJob', source, carModel, carPos, deliveryVec)
    -- Spawn car
    local veh = CreateVehicle(carModel, carPos.x, carPos.y, carPos.z, 0.0, true, false)
    SetVehicleDoorsLocked(veh, 2)
    local netId = NetworkGetNetworkIdFromEntity(veh)
    TriggerClientEvent('boosting:carSpawned', source, netId)
end, false)


RegisterNetEvent('boosting:completeDelivery')
AddEventHandler('boosting:completeDelivery', function()
    local src = source
    if not playerData[src] or not playerData[src].currentJob then return end
    local car = playerData[src].currentJob.car
    -- Reward logic
    local money = car.reward
    local reputation = car.rep
    local crypto = car.crypto
    -- Class/exp logic
    playerData[src].exp = (playerData[src].exp or 0) + reputation
    -- Class up check
    local newClass = playerData[src].class or 1
    for class, v in pairs(BoostingConfig.Classes) do
        if playerData[src].exp >= v.exp and class > newClass then
            newClass = class
        end
    end
    if newClass > (playerData[src].class or 1) then
        playerData[src].class = newClass
        TriggerClientEvent('chat:addMessage', src, { args = { '^2[Boosting]', 'Class up! You are now '..BoostingConfig.Classes[newClass].name } })
    end
    -- Example: add money (replace with your own export or function)
    -- exports['your_economy']:addMoney(src, money)
    -- exports['your_rep']:addRep(src, reputation)
    -- exports['your_crypto']:addCrypto(src, crypto)
    TriggerClientEvent('chat:addMessage', src, { args = { '^2[Boosting]', 'Delivery complete! You received $'..money..', +'..reputation..' rep, +'..crypto..' crypto.' } })
    playerData[src].currentJob = nil
end)
