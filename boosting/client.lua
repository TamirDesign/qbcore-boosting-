-- Update progress bar NUI
RegisterNetEvent('boosting:updateProgressBar')
AddEventHandler('boosting:updateProgressBar', function(class, exp, classes)
    SendNUIMessage({
        type = 'updateProgressBar',
        class = class,
        exp = exp,
        classes = classes
    })
end)
-- NUI callback for startReceivingContracts
RegisterNUICallback('startReceivingContracts', function(data, cb)
    TriggerServerEvent('boosting:startReceivingContracts')
    cb({ status = 'ok' })
end)
-- Car Boosting Client Script

-- Store Pickup Marker Logic
local pickupMarker = vector3(250.0, -800.0, 30.0) -- Change to your desired location
local showPickup = false

RegisterNetEvent('boosting:showPickupMarker')
AddEventHandler('boosting:showPickupMarker', function()
    showPickup = true
    SetNewWaypoint(pickupMarker.x, pickupMarker.y)
    TriggerEvent('chat:addMessage', { args = { '^2[Boosting]', 'Go to the pickup location to collect your item!' } })
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if showPickup then
            DrawMarker(1, pickupMarker.x, pickupMarker.y, pickupMarker.z-1.0, 0,0,0, 0,0,0, 1.5,1.5,1.0, 0,255,100,150, false,true,2,false,nil,nil,false)
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            if #(coords - pickupMarker) < 2.0 then
                DrawText3D(pickupMarker.x, pickupMarker.y, pickupMarker.z+1.0, "Press ~g~E~s~ to pick up item")
                if IsControlJustReleased(0, 38) then -- E
                    TriggerServerEvent('boosting:pickupItem')
                    showPickup = false
                end
            end
        end
    end
end)

function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

local boostingActive = false
local boostCar = nil
local deliveryBlip = nil
local deliveryPoint = vector3(0,0,0)

RegisterNetEvent('boosting:startJob')
AddEventHandler('boosting:startJob', function(carModel, carPos, deliveryVec)
    boostingActive = true
    deliveryPoint = deliveryVec
    -- Spawn car (server will handle actual spawn)
    -- Set waypoint to car
    SetNewWaypoint(carPos.x, carPos.y)
    TriggerEvent('chat:addMessage', { args = { '^2[Boosting]', 'Go to the marked car and lockpick it!' } })
end)

RegisterNetEvent('boosting:carSpawned')
AddEventHandler('boosting:carSpawned', function(vehNetId)
    boostCar = NetToVeh(vehNetId)
    -- Optionally add a blip
    local blip = AddBlipForEntity(boostCar)
    SetBlipSprite(blip, 225)
    SetBlipColour(blip, 1)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Boost Car')
    EndTextCommandSetBlipName(blip)
end)


-- Simple lockpick logic: press E near car to unlock
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if boostingActive and boostCar and DoesEntityExist(boostCar) then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local carCoords = GetEntityCoords(boostCar)
            local dist = #(playerCoords - carCoords)
            if dist < 3.0 and GetVehicleDoorLockStatus(boostCar) == 2 then
                DrawText3D(carCoords.x, carCoords.y, carCoords.z + 1.0, "Press ~g~E~s~ to lockpick")
                if IsControlJustReleased(0, 38) then -- E
                    -- Simulate lockpick (could be minigame)
                    TriggerEvent('chat:addMessage', { args = { '^3[Boosting]', 'Lockpicking...' } })
                    Citizen.Wait(2000)
                    SetVehicleDoorsLocked(boostCar, 1)
                    TriggerEvent('chat:addMessage', { args = { '^2[Boosting]', 'Car unlocked! Get in and drive to the delivery point.' } })
                    -- Set waypoint to delivery
                    SetNewWaypoint(deliveryPoint.x, deliveryPoint.y)
                    -- Add delivery blip
                    if deliveryBlip then RemoveBlip(deliveryBlip) end
                    deliveryBlip = AddBlipForCoord(deliveryPoint.x, deliveryPoint.y, deliveryPoint.z)
                    SetBlipSprite(deliveryBlip, 1)
                    SetBlipColour(deliveryBlip, 2)
                    BeginTextCommandSetBlipName('STRING')
                    AddTextComponentString('Delivery Point')
                    EndTextCommandSetBlipName(deliveryBlip)
                end
            end
            -- Check if player is in car and at delivery
            if IsPedInVehicle(playerPed, boostCar, false) then
                local distToDelivery = #(playerCoords - deliveryPoint)
                if distToDelivery < 10.0 then
                    -- Arrived at delivery
                    TriggerServerEvent('boosting:completeDelivery')
                    boostingActive = false
                    if deliveryBlip then RemoveBlip(deliveryBlip) deliveryBlip = nil end
                    if boostCar then DeleteEntity(boostCar) boostCar = nil end
                end
            end
        else
            Citizen.Wait(500)
        end
    end
end)

-- Draw 3D text helper
function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end
