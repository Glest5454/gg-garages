-- Modern FiveM Garage System - Client
-- Samsung One UI 7 Inspired Design

local QBCore = exports['qb-core']:GetCoreObject()
local currentGarage = nil
local isInGarage = false
local garageBlips = {}
local previewVehicle = nil
local previewCam = nil

-- Initialize Garages
CreateThread(function()
    for garageId, garage in pairs(Config.Garages) do
        -- Create Blips
        local blip = AddBlipForCoord(garage.coords.x, garage.coords.y, garage.coords.z)
        SetBlipSprite(blip, garage.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, garage.blip.scale)
        SetBlipColour(blip, garage.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(garage.name)
        EndTextCommandSetBlipName(blip)
        
        garageBlips[garageId] = blip
        
        -- Create Target Zones (qb-target example)
        exports['qb-target']:AddBoxZone(garageId, garage.coords, 2.0, 2.0, {
            name = garageId,
            heading = 0.0,
            debugPoly = false,
            minZ = garage.coords.z - 1,
            maxZ = garage.coords.z + 1,
        }, {
            options = {
                {
                    type = 'client',
                    event = 'garage:client:OpenGarage',
                    icon = 'fas fa-car',
                    label = 'Open Garage',
                    garageId = garageId
                }
            },
            distance = 3.0
        })
    end
end)

-- Open Garage Event
RegisterNetEvent('garage:client:OpenGarage')
AddEventHandler('garage:client:OpenGarage', function(data)
    local garageId = data.garageId
    local garage = Config.Garages[garageId]
    
    if garage then
        currentGarage = garageId
        isInGarage = true
        
        -- Get garage info and vehicles
        TriggerServerEvent('garage:server:GetGarageInfo', garageId)
        TriggerServerEvent('garage:server:GetVehicles', garageId)
        
        -- Open UI
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openGarage',
            garage = {
                id = garageId,
                name = garage.name,
                type = garage.type,
                coords = garage.coords
            }
        })
        
        -- Disable controls
        CreateThread(function()
            while isInGarage do
                DisableControlAction(0, 1, true) -- LookLeftRight
                DisableControlAction(0, 2, true) -- LookUpDown
                DisableControlAction(0, 142, true) -- MeleeAttackAlternate
                DisableControlAction(0, 18, true) -- Enter
                DisableControlAction(0, 322, true) -- ESC
                DisableControlAction(0, 106, true) -- VehicleMouseControlOverride
                Wait(1)
            end
        end)
    end
end)

-- Receive Vehicles from Server
RegisterNetEvent('garage:client:ReceiveVehicles')
AddEventHandler('garage:client:ReceiveVehicles', function(vehicles)
    SendNUIMessage({
        action = 'receiveVehicles',
        vehicles = vehicles
    })
end)

-- Receive Garage Info
RegisterNetEvent('garage:client:ReceiveGarageInfo')
AddEventHandler('garage:client:ReceiveGarageInfo', function(garageInfo)
    SendNUIMessage({
        action = 'receiveGarageInfo',
        garageInfo = garageInfo
    })
end)

-- Spawn Vehicle
RegisterNetEvent('garage:client:SpawnVehicle')
AddEventHandler('garage:client:SpawnVehicle', function(data)
    local vehicleData = data.vehicleData
    local garage = data.garage
    
    -- Close UI first
    SetNuiFocus(false, false)
    isInGarage = false
    
    -- Clear preview
    ClearPreview()
    
    -- Spawn vehicle
    local vehicleHash = GetHashKey(vehicleData.vehicle)
    RequestModel(vehicleHash)
    
    while not HasModelLoaded(vehicleHash) do
        Wait(100)
    end
    
    local vehicle = CreateVehicle(vehicleHash, garage.spawn.x, garage.spawn.y, garage.spawn.z, garage.spawn.w, true, false)
    
    -- Apply mods if exists
    if vehicleData.mods then
        QBCore.Functions.SetVehicleProperties(vehicle, vehicleData.mods)
    end
    
    -- Set fuel and damage
    SetVehicleFuelLevel(vehicle, vehicleData.fuel + 0.0)
    SetVehicleEngineHealth(vehicle, vehicleData.engine + 0.0)
    SetVehicleBodyHealth(vehicle, vehicleData.body + 0.0)
    
    -- Set plate
    SetVehicleNumberPlateText(vehicle, vehicleData.plate)
    
    -- Give keys (QBCore example)
    TriggerEvent('qb-vehiclekeys:client:SetOwner', vehicleData.plate)
    
    SetModelAsNoLongerNeeded(vehicleHash)
    
    SendNUIMessage({
        action = 'closeGarage'
    })
end)

-- NUI Callbacks
RegisterNUICallback('closeGarage', function(data, cb)
    SetNuiFocus(false, false)
    isInGarage = false
    ClearPreview()
    cb('ok')
end)

RegisterNUICallback('spawnVehicle', function(data, cb)
    if currentGarage then
        TriggerServerEvent('garage:server:SpawnVehicle', data.vehicleId, currentGarage)
    end
    cb('ok')
end)

RegisterNUICallback('previewVehicle', function(data, cb)
    PreviewVehicle(data.vehicleHash, data.vehicleName)
    cb('ok')
end)

RegisterNUICallback('stopPreview', function(data, cb)
    ClearPreview()
    cb('ok')
end)

-- Preview Vehicle Function
function PreviewVehicle(vehicleHash, vehicleName)
    if not currentGarage then return end
    
    local garage = Config.Garages[currentGarage]
    if not garage then return end
    
    -- Clear existing preview
    ClearPreview()
    
    -- Request model
    local hash = GetHashKey(vehicleHash)
    RequestModel(hash)
    
    while not HasModelLoaded(hash) do
        Wait(100)
    end
    
    -- Create preview vehicle
    previewVehicle = CreateVehicle(hash, garage.camera.x, garage.camera.y, garage.camera.z, 0.0, false, false)
    SetEntityAlpha(previewVehicle, 200, false)
    SetVehicleDoorsLocked(previewVehicle, 2)
    SetEntityCanBeDamaged(previewVehicle, false)
    SetEntityInvincible(previewVehicle, true)
    FreezeEntityPosition(previewVehicle, true)
    SetModelAsNoLongerNeeded(hash)
    
    -- Create camera
    previewCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 
        garage.camera.x + 5.0, garage.camera.y + 5.0, garage.camera.z + 2.0,
        -10.0, 0.0, GetEntityHeading(previewVehicle) + 45.0,
        50.0, false, 0)
    
    SetCamActive(previewCam, true)
    RenderScriptCams(true, true, 1000, true, false)
    
    -- Auto-rotate camera
    CreateThread(function()
        local rotation = 0.0
        while previewCam do
            rotation = rotation + 0.5
            if rotation >= 360.0 then rotation = 0.0 end
            
            local x = garage.camera.x + (math.cos(math.rad(rotation)) * 8.0)
            local y = garage.camera.y + (math.sin(math.rad(rotation)) * 8.0)
            local z = garage.camera.z + 2.0
            
            SetCamCoord(previewCam, x, y, z)
            PointCamAtEntity(previewCam, previewVehicle, 0.0, 0.0, 0.0, true)
            
            Wait(50)
        end
    end)
    
    -- Auto-stop preview after configured time
    SetTimeout(Config.UI.previewTime, function()
        ClearPreview()
    end)
end

-- Clear Preview Function
function ClearPreview()
    if previewVehicle then
        DeleteVehicle(previewVehicle)
        previewVehicle = nil
    end
    
    if previewCam then
        RenderScriptCams(false, true, 1000, true, false)
        DestroyCam(previewCam, false)
        previewCam = nil
    end
end

-- Store Vehicle Event
RegisterNetEvent('garage:client:StoreVehicle')
AddEventHandler('garage:client:StoreVehicle', function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        QBCore.Functions.Notify('You need to be in a vehicle!', 'error')
        return
    end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    local vehicleProps = QBCore.Functions.GetVehicleProperties(vehicle)
    
    -- Find closest garage
    local playerCoords = GetEntityCoords(ped)
    local closestGarage = nil
    local closestDistance = math.huge
    
    for garageId, garage in pairs(Config.Garages) do
        local distance = #(playerCoords - garage.coords)
        if distance < closestDistance and distance < 10.0 then
            closestDistance = distance
            closestGarage = garageId
        end
    end
    
    if closestGarage then
        DeleteVehicle(vehicle)
        TriggerServerEvent('garage:server:StoreVehicle', plate, closestGarage, vehicleProps)
    else
        QBCore.Functions.Notify('You need to be near a garage!', 'error')
    end
end)

-- Vehicle Stored Confirmation
RegisterNetEvent('garage:client:VehicleStored')
AddEventHandler('garage:client:VehicleStored', function()
    -- Vehicle successfully stored
end)

-- Commands
RegisterCommand('storecar', function()
    TriggerEvent('garage:client:StoreVehicle')
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        ClearPreview()
        for _, blip in pairs(garageBlips) do
            RemoveBlip(blip)
        end
    end
end)