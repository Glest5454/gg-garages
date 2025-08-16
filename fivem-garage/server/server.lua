-- Advanced FiveM Garage System - Server
-- Professional Multi-Feature Garage Management System
-- Version 2.0.0 - JG Advanced Garages Style

local QBCore = exports['qb-core']:GetCoreObject()
local sharedVehicles = {} -- Vehicle sharing system
local transferQueue = {} -- Vehicle transfer queue
local garageStats = {} -- Garage statistics

-- Initialize Database with Enhanced Schema
CreateThread(function()
    MySQL.ready(function()
        -- Main vehicles table with enhancements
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
                `last_used` bigint(20) DEFAULT NULL,
                `total_distance` bigint(20) DEFAULT 0,
                `total_usage` int(11) DEFAULT 0,
                `avg_fuel` int(11) DEFAULT 100,
                `repairs` int(11) DEFAULT 0,
                `modifications` longtext DEFAULT NULL,
                `insurance` tinyint(1) DEFAULT 0,
                `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
                `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `plate` (`plate`),
                KEY `citizenid` (`citizenid`),
                KEY `license` (`license`),
                KEY `garage` (`garage`),
                KEY `state` (`state`),
                KEY `last_used` (`last_used`)
            ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        -- Vehicle sharing table
        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `vehicle_sharing` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `vehicle_id` int(11) NOT NULL,
                `owner_citizenid` varchar(50) NOT NULL,
                `shared_with_citizenid` varchar(50) NOT NULL,
                `shared_at` timestamp DEFAULT CURRENT_TIMESTAMP,
                `expires_at` timestamp NULL DEFAULT NULL,
                `permissions` varchar(255) DEFAULT 'drive',
                `active` tinyint(1) DEFAULT 1,
                PRIMARY KEY (`id`),
                KEY `vehicle_id` (`vehicle_id`),
                KEY `owner_citizenid` (`owner_citizenid`),
                KEY `shared_with_citizenid` (`shared_with_citizenid`),
                FOREIGN KEY (`vehicle_id`) REFERENCES `player_vehicles`(`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        -- Vehicle transfer table
        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `vehicle_transfers` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `vehicle_id` int(11) NOT NULL,
                `from_garage` varchar(50) NOT NULL,
                `to_garage` varchar(50) NOT NULL,
                `citizenid` varchar(50) NOT NULL,
                `cost` int(11) DEFAULT 0,
                `started_at` timestamp DEFAULT CURRENT_TIMESTAMP,
                `eta` timestamp NOT NULL,
                `status` enum('pending','in_transit','completed','cancelled') DEFAULT 'pending',
                PRIMARY KEY (`id`),
                KEY `vehicle_id` (`vehicle_id`),
                KEY `citizenid` (`citizenid`),
                FOREIGN KEY (`vehicle_id`) REFERENCES `player_vehicles`(`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        -- Garage statistics table
        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `garage_statistics` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `garage_id` varchar(50) NOT NULL,
                `citizenid` varchar(50) NOT NULL,
                `total_spawns` int(11) DEFAULT 0,
                `total_stores` int(11) DEFAULT 0,
                `last_access` timestamp DEFAULT CURRENT_TIMESTAMP,
                `favorite_vehicle` varchar(50) DEFAULT NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `garage_citizen` (`garage_id`, `citizenid`),
                KEY `citizenid` (`citizenid`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        -- Garage logs table
        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `garage_logs` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `citizenid` varchar(50) NOT NULL,
                `vehicle_plate` varchar(50) NOT NULL,
                `action` varchar(50) NOT NULL,
                `garage_id` varchar(50) NOT NULL,
                `details` text DEFAULT NULL,
                `timestamp` timestamp DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                KEY `citizenid` (`citizenid`),
                KEY `vehicle_plate` (`vehicle_plate`),
                KEY `action` (`action`),
                KEY `timestamp` (`timestamp`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
        ]])
        
        print('^2[ADVANCED-GARAGE]^7 Database initialized successfully!')
        
        if Config.Debug then
            print('^3[ADVANCED-GARAGE]^7 Debug mode enabled')
        end
    end)
end)

-- Advanced Helper Functions
local function HasGarageAccess(source, garageId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    
    local playerJob = Player.PlayerData.job.name
    local playerGang = Player.PlayerData.gang.name
    local garageData = Config.Garages[garageId]
    
    if not garageData then return false end
    
    -- Public garage access
    if garageData.type == 'public' then return true end
    
    -- Job garage access
    if garageData.type == 'job' then
        if playerJob ~= garageData.job then return false end
        if garageData.grades then
            local playerGrade = Player.PlayerData.job.grade.level
            local hasAccess = false
            for _, grade in ipairs(garageData.grades) do
                if grade == playerGrade then
                    hasAccess = true
                    break
                end
            end
            return hasAccess
        end
        return true
    end
    
    -- Gang garage access
    if garageData.type == 'gang' then
        return playerGang == garageData.gang
    end
    
    -- Impound access
    if garageData.type == 'impound' then
        if garageData.allowPublicAccess then return true end
        if garageData.allowedJobs then
            for _, job in ipairs(garageData.allowedJobs) do
                if playerJob == job then return true end
            end
        end
        return false
    end
    
    -- Private garage access (house integration)
    if garageData.type == 'private' then
        -- TODO: Add house ownership check
        return true
    end
    
    return false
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
    
    -- Check for specific impound reason pricing
    if vehicleData.impound_reason then
        for reason, data in pairs(Config.Impound.reasons) do
            if vehicleData.impound_reason:find(reason) then
                basePrice = data.price
                break
            end
        end
    end
    
    return math.floor(basePrice)
end

local function LogGarageAction(citizenid, plate, action, garageId, details)
    if not Config.Features.garageManagement then return end
    
    MySQL.insert('INSERT INTO garage_logs (citizenid, vehicle_plate, action, garage_id, details) VALUES (?, ?, ?, ?, ?)', {
        citizenid, plate, action, garageId, details or ''
    })
end

local function UpdateGarageStats(citizenid, garageId, action, vehicleName)
    if not Config.Features.advancedStatistics then return end
    
    MySQL.query('SELECT * FROM garage_statistics WHERE garage_id = ? AND citizenid = ?', {
        garageId, citizenid
    }, function(result)
        if result and #result > 0 then
            local stats = result[1]
            local spawns = action == 'spawn' and (stats.total_spawns + 1) or stats.total_spawns
            local stores = action == 'store' and (stats.total_stores + 1) or stats.total_stores
            
            MySQL.update('UPDATE garage_statistics SET total_spawns = ?, total_stores = ?, last_access = NOW(), favorite_vehicle = ? WHERE id = ?', {
                spawns, stores, vehicleName, stats.id
            })
        else
            local spawns = action == 'spawn' and 1 or 0
            local stores = action == 'store' and 1 or 0
            
            MySQL.insert('INSERT INTO garage_statistics (garage_id, citizenid, total_spawns, total_stores, favorite_vehicle) VALUES (?, ?, ?, ?, ?)', {
                garageId, citizenid, spawns, stores, vehicleName
            })
        end
    end)
end

-- Get Enhanced Vehicle Data
local function GetEnhancedVehicleData(vehicleData)
    local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
    if not vehicleInfo then return nil end
    
    local impoundPrice = 0
    local category = Config.VehicleCategories[tostring(vehicleInfo.category)]
    
    -- Calculate impound price if needed
    if vehicleData.state == 2 then
        impoundPrice = CalculateImpoundPrice(vehicleData)
    end
    
    return {
        id = vehicleData.id,
        plate = vehicleData.plate,
        vehicle = vehicleData.vehicle,
        hash = vehicleData.hash,
        name = vehicleInfo.name or vehicleData.vehicle,
        brand = vehicleInfo.brand or 'Unknown',
        model = vehicleInfo.model or vehicleData.vehicle,
        category = vehicleInfo.category or 'unknown',
        categoryName = category and category.name or 'Unknown',
        categoryIcon = category and category.icon or 'fas fa-car',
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
        lastUsed = vehicleData.last_used,
        totalDistance = vehicleData.total_distance or vehicleData.drivingdistance or 0,
        totalUsage = vehicleData.total_usage or 0,
        avgFuel = vehicleData.avg_fuel or 100,
        repairs = vehicleData.repairs or 0,
        modifications = vehicleData.modifications and json.decode(vehicleData.modifications) or {},
        insurance = vehicleData.insurance == 1,
        damage = {
            engine = math.floor((1000 - (vehicleData.engine or 1000)) / 10),
            body = math.floor((1000 - (vehicleData.body or 1000)) / 10)
        },
        sharing = {
            enabled = false,
            sharedWith = {},
            owner = vehicleData.citizenid
        },
        transferStatus = nil
    }
end

-- Enhanced Get Player Vehicles
RegisterServerEvent('garage:server:GetVehicles')
AddEventHandler('garage:server:GetVehicles', function(garageId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    -- Check access permission
    if not HasGarageAccess(source, garageId) then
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
                local vehicleData = GetEnhancedVehicleData(result[i])
                if vehicleData then
                    -- Check for sharing
                    if Config.Features.vehicleSharing then
                        MySQL.query('SELECT * FROM vehicle_sharing WHERE vehicle_id = ? AND active = 1', {
                            vehicleData.id
                        }, function(shareResult)
                            if shareResult and #shareResult > 0 then
                                vehicleData.sharing.enabled = true
                                for _, share in ipairs(shareResult) do
                                    table.insert(vehicleData.sharing.sharedWith, share.shared_with_citizenid)
                                end
                            end
                        end)
                    end
                    
                    -- Check for transfer status
                    if Config.Features.vehicleTransfer then
                        MySQL.query('SELECT * FROM vehicle_transfers WHERE vehicle_id = ? AND status = "in_transit"', {
                            vehicleData.id
                        }, function(transferResult)
                            if transferResult and #transferResult > 0 then
                                local transfer = transferResult[1]
                                vehicleData.transferStatus = {
                                    from = transfer.from_garage,
                                    to = transfer.to_garage,
                                    eta = transfer.eta,
                                    cost = transfer.cost
                                }
                            end
                        end)
                    end
                    
                    vehicles[#vehicles + 1] = vehicleData
                end
            end
        end
        
        TriggerClientEvent('garage:client:ReceiveVehicles', source, vehicles)
        
        if Config.Debug then
            print('^2[ADVANCED-GARAGE]^7 Sent', #vehicles, 'vehicles to player', citizenid, 'for garage', garageId)
        end
    end)
end)

-- Enhanced Spawn Vehicle
RegisterServerEvent('garage:server:SpawnVehicle')
AddEventHandler('garage:server:SpawnVehicle', function(vehicleId, garageId)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local garageData = Config.Garages[garageId]
    
    -- Security: Rate limiting
    if Config.Security.enableRateLimiting then
        -- TODO: Implement rate limiting
    end
    
    MySQL.query('SELECT * FROM player_vehicles WHERE id = ? AND citizenid = ?', {
        vehicleId, citizenid
    }, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            local canSpawn = false
            local updateQuery = ''
            local updateParams = {}
            local cost = 0
            
            if garageData.type == 'impound' then
                -- Handle impound retrieval
                cost = CalculateImpoundPrice(vehicleData)
                if cost > 0 then
                    if Player.PlayerData.money.cash >= cost then
                        Player.Functions.RemoveMoney('cash', cost)
                        canSpawn = true
                    elseif Player.PlayerData.money.bank >= cost then
                        Player.Functions.RemoveMoney('bank', cost)
                        canSpawn = true
                    else
                        TriggerClientEvent('QBCore:Notify', source, 'You need $' .. cost .. ' to retrieve this vehicle!', 'error')
                        return
                    end
                else
                    canSpawn = true
                end
                
                updateQuery = 'UPDATE player_vehicles SET state = 0, garage = ?, impound_time = NULL, impound_reason = NULL, impound_officer = NULL, last_used = ? WHERE id = ?'
                updateParams = {garageId, os.time() * 1000, vehicleId}
                
                -- Log impound retrieval
                LogGarageAction(citizenid, vehicleData.plate, 'impound_retrieve', garageId, json.encode({
                    cost = cost,
                    reason = vehicleData.impound_reason
                }))
            else
                canSpawn = vehicleData.state == 1
                updateQuery = 'UPDATE player_vehicles SET state = 0, last_used = ?, total_usage = total_usage + 1 WHERE id = ?'
                updateParams = {os.time() * 1000, vehicleId}
                
                -- Log regular spawn
                LogGarageAction(citizenid, vehicleData.plate, 'spawn', garageId, json.encode({
                    vehicle = vehicleData.vehicle
                }))
            end
            
            if canSpawn then
                MySQL.update(updateQuery, updateParams, function(affectedRows)
                    if affectedRows > 0 then
                        -- Update statistics
                        local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
                        UpdateGarageStats(citizenid, garageId, 'spawn', vehicleInfo and vehicleInfo.name or vehicleData.vehicle)
                        
                        TriggerClientEvent('garage:client:SpawnVehicle', source, {
                            vehicleData = vehicleData,
                            garage = garageData
                        })
                        
                        if cost > 0 then
                            TriggerClientEvent('QBCore:Notify', source, 'Vehicle retrieved for $' .. cost, 'success')
                        else
                            TriggerClientEvent('QBCore:Notify', source, 'Vehicle spawned successfully!', 'success')
                        end
                        
                        if Config.Debug then
                            print('^2[ADVANCED-GARAGE]^7 Vehicle spawned:', vehicleData.vehicle, 'for player:', citizenid, 'cost:', cost)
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

-- Enhanced Store Vehicle
RegisterServerEvent('garage:server:StoreVehicle')
AddEventHandler('garage:server:StoreVehicle', function(plate, garageId, vehicleProps)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Check access permission
    if not HasGarageAccess(source, garageId) then
        TriggerClientEvent('QBCore:Notify', source, 'You can\'t store vehicles in this garage!', 'error')
        return
    end
    
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ? AND citizenid = ?', {
        plate, citizenid
    }, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            
            -- Calculate new statistics
            local newDistance = (vehicleData.drivingdistance or 0) + (vehicleProps.drivingdistance or 0)
            local newTotalDistance = (vehicleData.total_distance or 0) + (vehicleProps.drivingdistance or 0)
            
            local updateQuery = [[
                UPDATE player_vehicles 
                SET state = 1, garage = ?, fuel = ?, engine = ?, body = ?, mods = ?, 
                    impound_time = NULL, impound_reason = NULL, impound_officer = NULL,
                    last_used = ?, drivingdistance = ?, total_distance = ?, 
                    total_usage = total_usage + 1, avg_fuel = (avg_fuel + ?) / 2
                WHERE plate = ? AND citizenid = ?
            ]]
            
            MySQL.update(updateQuery, {
                garageId,
                vehicleProps.fuel or 100,
                vehicleProps.engine or 1000,
                vehicleProps.body or 1000,
                json.encode(vehicleProps.mods or {}),
                os.time() * 1000,
                newDistance,
                newTotalDistance,
                vehicleProps.fuel or 100,
                plate,
                citizenid
            }, function(affectedRows)
                if affectedRows > 0 then
                    -- Log store action
                    LogGarageAction(citizenid, plate, 'store', garageId, json.encode({
                        vehicle = vehicleData.vehicle,
                        fuel = vehicleProps.fuel,
                        condition = {
                            engine = vehicleProps.engine,
                            body = vehicleProps.body
                        }
                    }))
                    
                    -- Update statistics
                    local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
                    UpdateGarageStats(citizenid, garageId, 'store', vehicleInfo and vehicleInfo.name or vehicleData.vehicle)
                    
                    TriggerClientEvent('QBCore:Notify', source, 'Vehicle stored successfully!', 'success')
                    TriggerClientEvent('garage:client:VehicleStored', source)
                    
                    if Config.Debug then
                        print('^2[ADVANCED-GARAGE]^7 Vehicle stored:', vehicleData.vehicle, 'in garage:', garageId)
                    end
                else
                    TriggerClientEvent('QBCore:Notify', source, 'Failed to store vehicle!', 'error')
                end
            end)
        else
            TriggerClientEvent('QBCore:Notify', source, 'This vehicle doesn\'t belong to you!', 'error')
        end
    end)
end)

-- Vehicle Transfer System
RegisterServerEvent('garage:server:TransferVehicle')
AddEventHandler('garage:server:TransferVehicle', function(vehicleId, fromGarage, toGarage)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not Config.Features.vehicleTransfer then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    -- Check if transfer is allowed
    if Config.Transfer.allowedGarages[fromGarage] then
        local allowed = false
        for _, garage in ipairs(Config.Transfer.allowedGarages[fromGarage]) do
            if garage == toGarage then
                allowed = true
                break
            end
        end
        if not allowed then
            TriggerClientEvent('QBCore:Notify', source, 'Transfer not allowed between these garages!', 'error')
            return
        end
    end
    
    -- Calculate cost and ETA
    local cost = Config.Transfer.cost
    local eta = os.time() + (Config.Transfer.transferTime * 60) -- Convert minutes to seconds
    
    if Player.PlayerData.money.cash >= cost then
        Player.Functions.RemoveMoney('cash', cost)
    elseif Player.PlayerData.money.bank >= cost then
        Player.Functions.RemoveMoney('bank', cost)
    else
        TriggerClientEvent('QBCore:Notify', source, 'You need $' .. cost .. ' for the transfer!', 'error')
        return
    end
    
    -- Create transfer record
    MySQL.insert('INSERT INTO vehicle_transfers (vehicle_id, from_garage, to_garage, citizenid, cost, eta, status) VALUES (?, ?, ?, ?, ?, FROM_UNIXTIME(?), "in_transit")', {
        vehicleId, fromGarage, toGarage, citizenid, cost, eta
    }, function(transferId)
        -- Update vehicle garage after ETA
        SetTimeout(Config.Transfer.transferTime * 60 * 1000, function()
            MySQL.update('UPDATE player_vehicles SET garage = ? WHERE id = ?', {toGarage, vehicleId})
            MySQL.update('UPDATE vehicle_transfers SET status = "completed" WHERE id = ?', {transferId})
            
            -- Notify player if online
            local targetPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
            if targetPlayer then
                TriggerClientEvent('QBCore:Notify', targetPlayer.PlayerData.source, 'Vehicle transfer completed!', 'success')
            end
        end)
        
        TriggerClientEvent('QBCore:Notify', source, 'Vehicle transfer started! ETA: ' .. Config.Transfer.transferTime .. ' minutes', 'info')
        LogGarageAction(citizenid, 'TRANSFER', 'transfer_start', fromGarage, json.encode({
            to_garage = toGarage,
            cost = cost,
            eta = eta
        }))
    end)
end)

-- Vehicle Sharing System
RegisterServerEvent('garage:server:ShareVehicle')
AddEventHandler('garage:server:ShareVehicle', function(vehicleId, targetCitizenid, duration)
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not Config.Features.vehicleSharing then return end
    
    local citizenid = Player.PlayerData.citizenid
    duration = duration or Config.Sharing.shareTime
    
    -- Check if vehicle belongs to player
    MySQL.query('SELECT * FROM player_vehicles WHERE id = ? AND citizenid = ?', {
        vehicleId, citizenid
    }, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            local expiresAt = os.time() + (duration * 3600) -- Convert hours to seconds
            
            -- Create sharing record
            MySQL.insert('INSERT INTO vehicle_sharing (vehicle_id, owner_citizenid, shared_with_citizenid, expires_at, permissions) VALUES (?, ?, ?, FROM_UNIXTIME(?), "drive")', {
                vehicleId, citizenid, targetCitizenid, expiresAt
            }, function()
                TriggerClientEvent('QBCore:Notify', source, 'Vehicle shared successfully!', 'success')
                
                -- Notify target player if online
                local targetPlayer = QBCore.Functions.GetPlayerByCitizenId(targetCitizenid)
                if targetPlayer then
                    TriggerClientEvent('QBCore:Notify', targetPlayer.PlayerData.source, 'A vehicle has been shared with you!', 'info')
                end
                
                LogGarageAction(citizenid, vehicleData.plate, 'share', vehicleData.garage, json.encode({
                    shared_with = targetCitizenid,
                    duration = duration
                }))
            end)
        else
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle not found!', 'error')
        end
    end)
end)

-- Enhanced Impound Vehicle (Police Command)
RegisterServerEvent('garage:server:ImpoundVehicle')
AddEventHandler('garage:server:ImpoundVehicle', function(plate, reason, impoundLot))
    local source = source
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local playerJob = Player.PlayerData.job.name
    impoundLot = impoundLot or 'police_impound'
    reason = reason or 'Vehicle impounded by police'
    
    -- Check permission
    if playerJob ~= 'police' and not QBCore.Functions.HasPermission(source, 'admin') then
        TriggerClientEvent('QBCore:Notify', source, 'You don\'t have permission to impound vehicles!', 'error')
        return
    end
    
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ?', {plate}, function(result)
        if result and #result > 0 then
            local vehicleData = result[1]
            local impoundTime = os.time() * 1000
            local officerName = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
            
            MySQL.update([[
                UPDATE player_vehicles 
                SET state = 2, garage = ?, impound_time = ?, impound_reason = ?, impound_officer = ?
                WHERE plate = ?
            ]], {
                impoundLot, impoundTime, reason, officerName, plate
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('QBCore:Notify', source, 'Vehicle impounded successfully!', 'success')
                    
                    -- Notify vehicle owner if online
                    local targetPlayer = QBCore.Functions.GetPlayerByCitizenId(vehicleData.citizenid)
                    if targetPlayer then
                        TriggerClientEvent('QBCore:Notify', targetPlayer.PlayerData.source, 'Your vehicle (' .. plate .. ') has been impounded!', 'error')
                    end
                    
                    -- Log impound action
                    LogGarageAction(vehicleData.citizenid, plate, 'impound', impoundLot, json.encode({
                        reason = reason,
                        officer = officerName,
                        impound_time = impoundTime
                    }))
                    
                    if Config.Debug then
                        print('^3[ADVANCED-GARAGE]^7 Vehicle impounded:', plate, 'by officer:', officerName, 'reason:', reason)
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

-- Get Enhanced Garage Info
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
            
            -- Get garage statistics
            local garageStats = {}
            if Config.Features.advancedStatistics then
                MySQL.query('SELECT * FROM garage_statistics WHERE garage_id = ? AND citizenid = ?', {
                    garageId, citizenid
                }, function(statsResult)
                    if statsResult and #statsResult > 0 then
                        garageStats = statsResult[1]
                    end
                    
                    TriggerClientEvent('garage:client:ReceiveGarageInfo', source, {
                        id = garageId,
                        name = garage.name,
                        type = garage.type,
                        maxSlots = garage.maxSlots,
                        currentSlots = vehicleCount,
                        price = garage.price,
                        job = garage.job,
                        gang = garage.gang,
                        allowedJobs = garage.allowedJobs,
                        features = {
                            transfer = Config.Features.vehicleTransfer and garage.type ~= 'impound',
                            sharing = Config.Features.vehicleSharing and garage.type ~= 'impound',
                            statistics = Config.Features.advancedStatistics
                        },
                        statistics = garageStats
                    })
                end)
            else
                TriggerClientEvent('garage:client:ReceiveGarageInfo', source, {
                    id = garageId,
                    name = garage.name,
                    type = garage.type,
                    maxSlots = garage.maxSlots,
                    currentSlots = vehicleCount,
                    price = garage.price,
                    job = garage.job,
                    gang = garage.gang,
                    allowedJobs = garage.allowedJobs,
                    features = {
                        transfer = Config.Features.vehicleTransfer and garage.type ~= 'impound',
                        sharing = Config.Features.vehicleSharing and garage.type ~= 'impound',
                        statistics = Config.Features.advancedStatistics
                    }
                })
            end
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
                INSERT INTO player_vehicles (license, citizenid, vehicle, hash, plate, garage, fuel, engine, body, state, last_used)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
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
                1,
                os.time() * 1000
            })
            
            LogGarageAction(targetPlayer.PlayerData.citizenid, plate, 'admin_add', garageId, json.encode({
                admin = Player.PlayerData.citizenid,
                vehicle = vehicleName
            }))
            
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle added successfully!', 'success')
            TriggerClientEvent('QBCore:Notify', targetId, 'You received a new vehicle: ' .. vehicleInfo.name, 'success')
        else
            TriggerClientEvent('QBCore:Notify', source, 'Invalid vehicle name!', 'error')
        end
    else
        TriggerClientEvent('QBCore:Notify', source, 'Usage: /addvehicle [playerid] [vehiclename] [garage]', 'error')
    end
end, false)

RegisterCommand('impoundvehicle', function(source, args, rawCommand)
    if not args[1] then
        TriggerClientEvent('QBCore:Notify', source, 'Usage: /impoundvehicle [plate] [reason] [impound_lot]', 'error')
        return
    end
    
    local plate = args[1]:upper()
    local reason = table.concat(args, ' ', 2, #args - 1) or 'Vehicle impounded by police'
    local impoundLot = args[#args] or 'police_impound'
    
    -- Check if last argument is a valid impound lot
    if not Config.Garages[impoundLot] or Config.Garages[impoundLot].type ~= 'impound' then
        reason = table.concat(args, ' ', 2) or 'Vehicle impounded by police'
        impoundLot = 'police_impound'
    end
    
    TriggerServerEvent('garage:server:ImpoundVehicle', plate, reason, impoundLot)
end, false)

-- Cleanup and maintenance
if Config.Backup.enabled then
    CreateThread(function()
        while true do
            Wait(Config.Backup.interval)
            
            -- Cleanup expired shares
            MySQL.execute('DELETE FROM vehicle_sharing WHERE expires_at < NOW() AND expires_at IS NOT NULL')
            
            -- Cleanup completed transfers older than 24 hours
            MySQL.execute('DELETE FROM vehicle_transfers WHERE status = "completed" AND started_at < DATE_SUB(NOW(), INTERVAL 1 DAY)')
            
            -- Auto-release vehicles past max impound time
            if Config.Impound.autoRelease then
                MySQL.query('SELECT * FROM player_vehicles WHERE state = 2 AND impound_time < ?', {
                    (os.time() - (Config.Impound.maxImpoundTime * 3600)) * 1000
                }, function(result)
                    if result and #result > 0 then
                        for _, vehicle in ipairs(result) do
                            MySQL.update('UPDATE player_vehicles SET state = 1, garage = "legion_garage", impound_time = NULL, impound_reason = "Auto-released", impound_officer = NULL WHERE id = ?', {
                                vehicle.id
                            })
                        end
                        if Config.Debug then
                            print('^3[ADVANCED-GARAGE]^7 Auto-released', #result, 'vehicles from impound')
                        end
                    end
                end)
            end
            
            if Config.Debug then
                print('^2[ADVANCED-GARAGE]^7 Maintenance cycle completed')
            end
        end
    end)
end

-- Export functions for other scripts
exports('GetVehicleData', function(plate)
    local p = promise.new()
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ?', {plate}, function(result)
        if result and #result > 0 then
            p:resolve(GetEnhancedVehicleData(result[1]))
        else
            p:resolve(nil)
        end
    end)
    return Citizen.Await(p)
end)

exports('IsVehicleShared', function(plate, citizenid)
    local p = promise.new()
    MySQL.query([[
        SELECT vs.* FROM vehicle_sharing vs 
        JOIN player_vehicles pv ON vs.vehicle_id = pv.id 
        WHERE pv.plate = ? AND vs.shared_with_citizenid = ? AND vs.active = 1
    ]], {plate, citizenid}, function(result)
        p:resolve(result and #result > 0)
    end)
    return Citizen.Await(p)
end)

print('^2[ADVANCED-GARAGE]^7 Server initialized with advanced features!')