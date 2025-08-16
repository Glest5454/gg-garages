-- Advanced FiveM Garage System - Server
-- Professional Multi-Feature Garage Management System
-- Version 2.0.0 - JG Advanced Garages Style

local QBCore = exports['qb-core']:GetCoreObject()
local sharedVehicles = {} -- Vehicle sharing system
local transferQueue = {} -- Vehicle transfer queue
local garageStats = {} -- Garage statistics

-- Initialize Database
CreateThread(function()
    MySQL.ready(function()
        -- Update existing table structure
        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `player_vehicles` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `license` varchar(50) NOT NULL,
                `citizenid` varchar(50) NOT NULL,
                `vehicle` varchar(50) NOT NULL,
                `hash` varchar(50) NOT NULL,
                `mods` longtext DEFAULT NULL,
                `plate` varchar(50) NOT NULL,
                `fakeplate` varchar(50) DEFAULT NULL,
                `garage` varchar(50) DEFAULT 'legion_garage',
                `fuel` int(11) DEFAULT 100,
                `engine` float DEFAULT 1000,
                `body` float DEFAULT 1000,
                `state` int(11) DEFAULT 1,
                `depotprice` int(11) DEFAULT 0,
                `drivingdistance` int(50) DEFAULT 0,
                `status` text DEFAULT NULL,
                `balance` int(11) DEFAULT 0,
                `paymentamount` int(11) DEFAULT 0,
                `paymentsleft` int(11) DEFAULT 0,
                `financetime` int(11) DEFAULT 0,
                `impound_time` bigint(20) DEFAULT NULL,
                `impound_reason` varchar(255) DEFAULT NULL,
                `impound_officer` varchar(50) DEFAULT NULL,
                `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
                `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `plate` (`plate`),
                KEY `citizenid` (`citizenid`),
                KEY `license` (`license`),
                KEY `garage` (`garage`),
                KEY `state` (`state`)
            ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        -- Add missing columns if they don't exist
        MySQL.query('ALTER TABLE player_vehicles ADD COLUMN IF NOT EXISTS `impound_time` bigint(20) DEFAULT NULL')
        MySQL.query('ALTER TABLE player_vehicles ADD COLUMN IF NOT EXISTS `impound_reason` varchar(255) DEFAULT NULL')
        MySQL.query('ALTER TABLE player_vehicles ADD COLUMN IF NOT EXISTS `impound_officer` varchar(50) DEFAULT NULL')
        
        print('^2[GARAGE-SYSTEM]^7 Database initialized successfully!')
    end)
end)

-- Helper Functions
local function HasJobPermission(source, garage)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    
    local playerJob = Player.PlayerData.job.name
    local garageData = Config.Garages[garage]
    
    if garageData.type == 'job' then
        return playerJob == garageData.job
    elseif garageData.type == 'impound' then
        if garageData.allowedJobs then
            for _, job in ipairs(garageData.allowedJobs) do
                if playerJob == job then return true end
            end
        end
        return false
    end
    
    return true -- Public garage
end

local function CalculateImpoundPrice(vehicleData)
    if not Config.Impound.impoundMoney then return 0 end
    
    local basePrice = Config.Impound.defaultPrice
    local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
    
    if vehicleInfo and vehicleInfo.category then
        local categoryType = Config.VehicleCategories[tostring(vehicleInfo.category)]
        if categoryType and Config.Impound.priceMultiplier[categoryType.type] then
            basePrice = basePrice * Config.Impound.priceMultiplier[categoryType.type]
        end
    end
    
    return math.floor(basePrice)
end

local function GetVehicleDisplayName(vehicleName)
    local vehicleInfo = QBCore.Shared.Vehicles[vehicleName]
    if vehicleInfo then
        return vehicleInfo.name or vehicleName
    end
    return vehicleName
end

-- Get Player Vehicles
RegisterServerEvent('garage:server:GetVehicles')
AddEventHandler('garage:server:GetVehicles', function(garageId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    -- Check job permission
    if not HasJobPermission(source, garageId) then
        TriggerClientEvent('QBCore:Notify', source, 'You don\'t have access to this garage!', 'error')
        return
    end
    
    local citizenid = Player.PlayerData.citizenid
    local garageData = Config.Garages[garageId]
    local query = ''
    local queryParams = {}
    
    if garageData.type == 'impound' then
        -- Get impounded vehicles
        query = 'SELECT * FROM player_vehicles WHERE citizenid = ? AND state = 2'
        queryParams = {citizenid}
    else
        -- Get vehicles in this garage
        query = 'SELECT * FROM player_vehicles WHERE citizenid = ? AND garage = ? AND state = 1'
        queryParams = {citizenid, garageId}
    end
    
    MySQL.query(query, queryParams, function(result)
        local vehicles = {}
        if result and #result > 0 then
            for i = 1, #result do
                local vehicleData = result[i]
                local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
                
                if vehicleInfo then
                    local impoundPrice = 0
                    if garageData.type == 'impound' then
                        impoundPrice = CalculateImpoundPrice(vehicleData)
                    end
                    
                    vehicles[#vehicles + 1] = {
                        id = vehicleData.id,
                        plate = vehicleData.plate,
                        vehicle = vehicleData.vehicle,
                        hash = vehicleData.hash,
                        name = GetVehicleDisplayName(vehicleData.vehicle),
                        brand = vehicleInfo.brand or 'Unknown',
                        model = vehicleInfo.model or vehicleData.vehicle,
                        category = vehicleInfo.category or 'unknown',
                        fuel = vehicleData.fuel or 100,
                        engine = vehicleData.engine or 1000,
                        body = vehicleData.body or 1000,
                        mods = vehicleData.mods and json.decode(vehicleData.mods) or {},
                        garage = vehicleData.garage,
                        state = vehicleData.state,
                        drivingdistance = vehicleData.drivingdistance or 0,
                        impoundPrice = impoundPrice,
                        impoundTime = vehicleData.impound_time,
                        impoundReason = vehicleData.impound_reason,
                        impoundOfficer = vehicleData.impound_officer,
                        damage = {
                            engine = math.floor((1000 - (vehicleData.engine or 1000)) / 10),
                            body = math.floor((1000 - (vehicleData.body or 1000)) / 10)
                        }
                    }
                end
            end
        end
        
        TriggerClientEvent('garage:client:ReceiveVehicles', source, vehicles)
    end)
end)

-- Spawn Vehicle
RegisterServerEvent('garage:server:SpawnVehicle')
AddEventHandler('garage:server:SpawnVehicle', function(vehicleId, garageId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local garageData = Config.Garages[garageId]
    
    MySQL.query('SELECT * FROM player_vehicles WHERE id = ? AND citizenid = ?', {
        vehicleId, citizenid
    }, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            local canSpawn = false
            local updateQuery = ''
            local updateParams = {}
            
            if garageData.type == 'impound' then
                -- Check if player can afford impound fee
                local impoundPrice = CalculateImpoundPrice(vehicleData)
                if impoundPrice > 0 then
                    if Player.PlayerData.money.cash >= impoundPrice then
                        Player.Functions.RemoveMoney('cash', impoundPrice)
                        TriggerClientEvent('QBCore:Notify', source, 'Vehicle released from impound for $' .. impoundPrice, 'success')
                        canSpawn = true
                    elseif Player.PlayerData.money.bank >= impoundPrice then
                        Player.Functions.RemoveMoney('bank', impoundPrice)
                        TriggerClientEvent('QBCore:Notify', source, 'Vehicle released from impound for $' .. impoundPrice, 'success')
                        canSpawn = true
                    else
                        TriggerClientEvent('QBCore:Notify', source, 'You need $' .. impoundPrice .. ' to release this vehicle!', 'error')
                        return
                    end
                else
                    canSpawn = true
                end
                
                updateQuery = 'UPDATE player_vehicles SET state = 0, garage = ?, impound_time = NULL, impound_reason = NULL, impound_officer = NULL WHERE id = ?'
                updateParams = {garageId, vehicleId}
            else
                canSpawn = vehicleData.state == 1
                updateQuery = 'UPDATE player_vehicles SET state = 0 WHERE id = ?'
                updateParams = {vehicleId}
            end
            
            if canSpawn then
                MySQL.update(updateQuery, updateParams, function(affectedRows)
                    if affectedRows > 0 then
                        TriggerClientEvent('garage:client:SpawnVehicle', source, {
                            vehicleData = vehicleData,
                            garage = garageData
                        })
                        
                        if Config.Debug then
                            print('^2[GARAGE-SYSTEM]^7 Vehicle spawned:', vehicleData.vehicle, 'for player:', citizenid)
                        end
                    else
                        TriggerClientEvent('QBCore:Notify', source, 'Failed to spawn vehicle!', 'error')
                    end
                end)
            else
                TriggerClientEvent('QBCore:Notify', source, 'Vehicle is not available!', 'error')
            end
        else
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle not found!', 'error')
        end
    end)
end)

-- Store Vehicle
RegisterServerEvent('garage:server:StoreVehicle')
AddEventHandler('garage:server:StoreVehicle', function(plate, garageId, vehicleProps)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Check job permission
    if not HasJobPermission(source, garageId) then
        TriggerClientEvent('QBCore:Notify', source, 'You can\'t store vehicles in this garage!', 'error')
        return
    end
    
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ? AND citizenid = ?', {
        plate, citizenid
    }, function(result)
        if result and #result > 0 then
            local updateQuery = [[
                UPDATE player_vehicles 
                SET state = 1, garage = ?, fuel = ?, engine = ?, body = ?, mods = ?, 
                    impound_time = NULL, impound_reason = NULL, impound_officer = NULL
                WHERE plate = ? AND citizenid = ?
            ]]
            
            MySQL.update(updateQuery, {
                garageId,
                vehicleProps.fuel or 100,
                vehicleProps.engine or 1000,
                vehicleProps.body or 1000,
                json.encode(vehicleProps.mods or {}),
                plate,
                citizenid
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('QBCore:Notify', source, 'Vehicle stored successfully!', 'success')
                    TriggerClientEvent('garage:client:VehicleStored', source)
                else
                    TriggerClientEvent('QBCore:Notify', source, 'Failed to store vehicle!', 'error')
                end
            end)
        else
            TriggerClientEvent('QBCore:Notify', source, 'This vehicle doesn\'t belong to you!', 'error')
        end
    end)
end)

-- Impound Vehicle (Police Command)
RegisterServerEvent('garage:server:ImpoundVehicle')
AddEventHandler('garage:server:ImpoundVehicle', function(plate, reason)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local playerJob = Player.PlayerData.job.name
    
    -- Check if player has permission to impound
    if playerJob ~= 'police' and not QBCore.Functions.HasPermission(source, 'admin') then
        TriggerClientEvent('QBCore:Notify', source, 'You don\'t have permission to impound vehicles!', 'error')
        return
    end
    
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ?', {plate}, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            local impoundTime = os.time() * 1000 -- Current time in milliseconds
            
            MySQL.update([[
                UPDATE player_vehicles 
                SET state = 2, garage = 'police_impound', impound_time = ?, impound_reason = ?, impound_officer = ?
                WHERE plate = ?
            ]], {
                impoundTime,
                reason or 'Vehicle impounded by police',
                Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
                plate
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('QBCore:Notify', source, 'Vehicle impounded successfully!', 'success')
                    
                    -- Notify vehicle owner if online
                    local targetPlayer = QBCore.Functions.GetPlayerByCitizenId(vehicleData.citizenid)
                    if targetPlayer then
                        TriggerClientEvent('QBCore:Notify', targetPlayer.PlayerData.source, 'Your vehicle (' .. plate .. ') has been impounded!', 'error')
                    end
                    
                    if Config.Debug then
                        print('^3[GARAGE-SYSTEM]^7 Vehicle impounded:', plate, 'by officer:', Player.PlayerData.charinfo.firstname)
                    end
                else
                    TriggerClientEvent('QBCore:Notify', source, 'Failed to impound vehicle!', 'error')
                end
            end)
        else
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle not found in database!', 'error')
        end
    end)
end)

-- Get Garage Info
RegisterServerEvent('garage:server:GetGarageInfo')
AddEventHandler('garage:server:GetGarageInfo', function(garageId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local garage = Config.Garages[garageId]
    
    if garage then
        local query = ''
        local queryParams = {}
        
        if garage.type == 'impound' then
            query = 'SELECT COUNT(*) as count FROM player_vehicles WHERE citizenid = ? AND state = 2'
            queryParams = {citizenid}
        else
            query = 'SELECT COUNT(*) as count FROM player_vehicles WHERE citizenid = ? AND garage = ? AND state = 1'
            queryParams = {citizenid, garageId}
        end
        
        MySQL.query(query, queryParams, function(result)
            local vehicleCount = result and result[1] and result[1].count or 0
            
            TriggerClientEvent('garage:client:ReceiveGarageInfo', source, {
                id = garageId,
                name = garage.name,
                type = garage.type,
                maxSlots = garage.maxSlots,
                currentSlots = vehicleCount,
                price = garage.price,
                job = garage.job,
                allowedJobs = garage.allowedJobs
            })
        end)
    end
end)

-- Admin Commands
RegisterCommand('addvehicle', function(source, args, rawCommand)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    if Player.PlayerData.job.name ~= 'admin' and not QBCore.Functions.HasPermission(source, 'admin') then
        return
    end
    
    local targetId = tonumber(args[1])
    local vehicleName = args[2]
    local garageId = args[3] or 'legion_garage'
    local targetPlayer = QBCore.Functions.GetPlayer(targetId)
    
    if targetPlayer and vehicleName then
        local plate = 'ADM'..math.random(1000, 9999)
        local vehicleInfo = QBCore.Shared.Vehicles[vehicleName]
        
        if vehicleInfo then
            MySQL.insert([[
                INSERT INTO player_vehicles (license, citizenid, vehicle, hash, plate, garage, fuel, engine, body, state)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ]], {
                targetPlayer.PlayerData.license,
                targetPlayer.PlayerData.citizenid,
                vehicleName,
                tostring(GetHashKey(vehicleName)),
                plate,
                garageId,
                100,
                1000.0,
                1000.0,
                1
            })
            
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle added successfully!', 'success')
            TriggerClientEvent('QBCore:Notify', targetId, 'You received a new vehicle: ' .. vehicleInfo.name, 'success')
        end
    end
end, false)

RegisterCommand('impoundvehicle', function(source, args, rawCommand)
    if not args[1] then
        TriggerClientEvent('QBCore:Notify', source, 'Usage: /impoundvehicle [plate] [reason]', 'error')
        return
    end
    
    local plate = args[1]:upper()
    local reason = table.concat(args, ' ', 2) or 'Vehicle impounded by police'
    
    TriggerServerEvent('garage:server:ImpoundVehicle', plate, reason)
end, false)