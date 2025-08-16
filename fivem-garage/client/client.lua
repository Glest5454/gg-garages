-- Modern FiveM Garage System - Client
-- Professional Job & Impound System

local QBCore = exports['qb-core']:GetCoreObject()
local currentGarage = nil
local isInGarage = false
local garageBlips = {}
local previewVehicle = nil
local previewCam = nil
local isPreviewActive = false
local previewStartTime = 0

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
        exports['qb-target']:AddBoxZone(garageId, garage.coords, 3.0, 3.0, {
            name = garageId,
            heading = 0.0,
            debugPoly = Config.Debug,
            minZ = garage.coords.z - 1,
            maxZ = garage.coords.z + 1,
        }, {
            options = {
                {
                    type = 'client',
                    event = 'garage:client:OpenGarage',
                    icon = garage.type == 'impound' and 'fas fa-car-crash' or 
                           garage.type == 'job' and 'fas fa-id-badge' or 'fas fa-car',
                    label = garage.type == 'impound' and 'Open Impound Lot' or
                            garage.type == 'job' and ('Open ' .. string.upper(garage.job) .. ' Garage') or 
                            'Open Garage',
                    garageId = garageId,
                    job = garage.job or nil
                }
            },
            distance = 3.0
        })
        
        if Config.Debug then
            print('^2[GARAGE-SYSTEM]^7 Initialized garage:', garageId, 'at', garage.coords)
        end
    end
end)

-- Check Job Access
local function HasJobAccess(garage)
    local PlayerData = QBCore.Functions.GetPlayerData()
    if not PlayerData.job then return false end
    
    if garage.type == 'job' then
        return PlayerData.job.name == garage.job
    elseif garage.type == 'impound' then
        if garage.allowedJobs then
            for _, job in ipairs(garage.allowedJobs) do
                if PlayerData.job.name == job then return true end
            end
        end
        return false
    end
    
    return true -- Public garage
end

-- Open Garage Event
RegisterNetEvent('garage:client:OpenGarage')
AddEventHandler('garage:client:OpenGarage', function(data)
    local garageId = data.garageId
    local garage = Config.Garages[garageId]
    
    if not garage then return end
    
    -- Check job access
    if not HasJobAccess(garage) then
        QBCore.Functions.Notify('You don\'t have access to this garage!', 'error')
        return
    end
    
    currentGarage = garageId
    isInGarage = true
    
    -- Stop any active preview
    ClearPreview()
    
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
            coords = garage.coords,
            job = garage.job,
            allowedJobs = garage.allowedJobs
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
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 257, true) -- Attack2
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 263, true) -- MeleeAttack1
            Wait(1)
        end
    end)
    
    if Config.Debug then
        print('^2[GARAGE-SYSTEM]^7 Opened garage:', garageId, 'type:', garage.type)
    end
end)

-- Receive Vehicles from Server
RegisterNetEvent('garage:client:ReceiveVehicles')
AddEventHandler('garage:client:ReceiveVehicles', function(vehicles)
    if Config.Debug then
        print('^2[GARAGE-SYSTEM]^7 Received vehicles:', #vehicles)
    end
    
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
    
    -- Check if spawn location is clear
    local spawnCoords = vector3(garage.spawn.x, garage.spawn.y, garage.spawn.z)
    local nearbyVehicles = GetVehiclesInArea(spawnCoords, 3.0)
    
    for i = 1, #nearbyVehicles do
        local veh = nearbyVehicles[i]
        if DoesEntityExist(veh) and GetPedInVehicleSeat(veh, -1) == 0 then
            DeleteVehicle(veh)
        end
    end
    
    local vehicle = CreateVehicle(vehicleHash, garage.spawn.x, garage.spawn.y, garage.spawn.z, garage.spawn.w, true, false)
    
    -- Wait for vehicle to exist
    local timeout = 0
    while not DoesEntityExist(vehicle) and timeout < 5000 do
        Wait(10)
        timeout = timeout + 10
    end
    
    if DoesEntityExist(vehicle) then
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
        
        -- Set player in vehicle
        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        
        -- Give keys (QBCore example)
        TriggerEvent('qb-vehiclekeys:client:SetOwner', vehicleData.plate)
        
        -- Notification
        local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
        local vehicleName = vehicleInfo and vehicleInfo.name or vehicleData.vehicle
        QBCore.Functions.Notify('Vehicle spawned: ' .. vehicleName, 'success')
        
        if Config.Debug then
            print('^2[GARAGE-SYSTEM]^7 Vehicle spawned:', vehicleData.vehicle, 'plate:', vehicleData.plate)
        end
    else
        QBCore.Functions.Notify('Failed to spawn vehicle!', 'error')
    end
    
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
    
    if Config.Debug then
        print('^2[GARAGE-SYSTEM]^7 Garage closed')
    end
    
    cb('ok')
end)

RegisterNUICallback('spawnVehicle', function(data, cb)
    if currentGarage then
        TriggerServerEvent('garage:server:SpawnVehicle', data.vehicleId, currentGarage)
    end
    cb('ok')
end)

RegisterNUICallback('previewVehicle', function(data, cb)
    if not currentGarage then
        cb('error')
        return
    end
    
    PreviewVehicle(data.vehicleHash, data.vehicleName, data.vehicleId)
    cb('ok')
end)

RegisterNUICallback('stopPreview', function(data, cb)
    ClearPreview()
    cb('ok')
end)

-- Preview Vehicle Function
function PreviewVehicle(vehicleHash, vehicleName, vehicleId)
    if not currentGarage then return end
    
    local garage = Config.Garages[currentGarage]
    if not garage or not garage.previewCoords then return end
    
    -- Clear existing preview
    ClearPreview()
    
    -- Request model
    local hash = GetHashKey(vehicleHash)
    RequestModel(hash)
    
    local timeout = 0
    while not HasModelLoaded(hash) and timeout < 5000 do
        Wait(100)
        timeout = timeout + 100
    end
    
    if not HasModelLoaded(hash) then
        QBCore.Functions.Notify('Failed to load vehicle model!', 'error')
        return
    end
    
    -- Create preview vehicle at preview coordinates
    local previewCoords = garage.previewCoords
    previewVehicle = CreateVehicle(hash, previewCoords.x, previewCoords.y, previewCoords.z, previewCoords.w, false, false)
    
    -- Vehicle settings
    SetEntityAlpha(previewVehicle, 200, false)
    SetVehicleDoorsLocked(previewVehicle, 2)
    SetEntityCanBeDamaged(previewVehicle, false)
    SetEntityInvincible(previewVehicle, true)
    FreezeEntityPosition(previewVehicle, true)
    SetVehicleEngineOn(previewVehicle, false, true, false)
    SetVehicleLights(previewVehicle, 2)
    
    -- Create camera
    local cameraCoords = garage.camera
    previewCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 
        cameraCoords.x, cameraCoords.y, cameraCoords.z,
        -10.0, 0.0, GetEntityHeading(previewVehicle) + 45.0,
        50.0, false, 0)
    
    SetCamActive(previewCam, true)
    RenderScriptCams(true, true, 1000, true, false)
    
    isPreviewActive = true
    previewStartTime = GetGameTimer()
    
    -- Auto-rotate camera if enabled
    if Config.Preview.autoRotate then
        CreateThread(function()
            local rotation = 0.0
            while previewCam and DoesEntityExist(previewVehicle) and isPreviewActive do
                rotation = rotation + Config.Preview.rotationSpeed
                if rotation >= 360.0 then rotation = 0.0 end
                
                local distance = Config.Preview.cameraDistance
                local height = Config.Preview.cameraHeight
                local x = previewCoords.x + (math.cos(math.rad(rotation)) * distance)
                local y = previewCoords.y + (math.sin(math.rad(rotation)) * distance)
                local z = previewCoords.z + height
                
                SetCamCoord(previewCam, x, y, z)
                PointCamAtEntity(previewCam, previewVehicle, 0.0, 0.0, 0.0, true)
                
                -- Check if preview time exceeded
                if GetGameTimer() - previewStartTime > Config.Preview.maxPreviewTime then
                    ClearPreview()
                    break
                end
                
                Wait(50)
            end
        end)
    end
    
    SetModelAsNoLongerNeeded(hash)
    
    -- Auto-stop preview after configured time
    if Config.UI.previewTime and Config.UI.previewTime > 0 then
        SetTimeout(Config.UI.previewTime, function()
            if isPreviewActive then
                ClearPreview()
            end
        end)
    end
    
    if Config.Debug then
        print('^2[GARAGE-SYSTEM]^7 Preview started for vehicle:', vehicleHash)
    end
end

-- Clear Preview Function
function ClearPreview()
    if previewVehicle and DoesEntityExist(previewVehicle) then
        DeleteVehicle(previewVehicle)
        previewVehicle = nil
    end
    
    if previewCam then
        RenderScriptCams(false, true, 1000, true, false)
        DestroyCam(previewCam, false)
        previewCam = nil
    end
    
    isPreviewActive = false
    previewStartTime = 0
    
    -- Notify UI that preview stopped
    SendNUIMessage({
        action = 'previewStopped'
    })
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
        if garage.type ~= 'impound' then -- Can't store in impound
            local distance = #(playerCoords - garage.coords)
            if distance < closestDistance and distance < 10.0 then
                closestDistance = distance
                closestGarage = garageId
            end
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
    if Config.Debug then
        print('^2[GARAGE-SYSTEM]^7 Vehicle stored successfully')
    end
end)

-- Helper function to get vehicles in area
function GetVehiclesInArea(coords, area)
    local vehicles = {}
    local handle, vehicle = FindFirstVehicle()
    local success
    
    repeat
        local vehicleCoords = GetEntityCoords(vehicle)
        local distance = #(coords - vehicleCoords)
        
        if distance <= area then
            table.insert(vehicles, vehicle)
        end
        
        success, vehicle = FindNextVehicle(handle)
    until not success
    
    EndFindVehicle(handle)
    return vehicles
end

-- Commands
RegisterCommand('storecar', function()
    TriggerEvent('garage:client:StoreVehicle')
end)

RegisterCommand('clearpreview', function()
    if isPreviewActive then
        ClearPreview()
        QBCore.Functions.Notify('Preview cleared', 'success')
    else
        QBCore.Functions.Notify('No active preview', 'error')
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        ClearPreview()
        SetNuiFocus(false, false)
        for _, blip in pairs(garageBlips) do
            RemoveBlip(blip)
        end
    end
end)

-- Debug command
if Config.Debug then
    RegisterCommand('garageinfo', function()
        if currentGarage then
            local garage = Config.Garages[currentGarage]
            print('^2[GARAGE-SYSTEM DEBUG]^7')
            print('Current Garage: ' .. currentGarage)
            print('Type: ' .. garage.type)
            print('Name: ' .. garage.name)
            if garage.job then print('Job: ' .. garage.job) end
            print('Coords: ' .. garage.coords)
            print('Preview Coords: ' .. tostring(garage.previewCoords))
        else
            print('^1[GARAGE-SYSTEM DEBUG]^7 Not in any garage')
        end
    end)
end