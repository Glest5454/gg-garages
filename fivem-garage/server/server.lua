-- Modern FiveM Garage System - Server
-- Samsung One UI 7 Inspired Design

local QBCore = exports['qb-core']:GetCoreObject()

-- Initialize Database
CreateThread(function()
    MySQL.ready(function()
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
                PRIMARY KEY (`id`),
                KEY `plate` (`plate`),
                KEY `citizenid` (`citizenid`),
                KEY `license` (`license`)
            ) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4;
        ]])
        print('^2[GARAGE-SYSTEM]^7 Database initialized successfully!')
    end)
end)

-- Get Player Vehicles
RegisterServerEvent('garage:server:GetVehicles')
AddEventHandler('garage:server:GetVehicles', function(garageId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    MySQL.query('SELECT * FROM player_vehicles WHERE citizenid = ? AND garage = ? AND state = 1', {
        citizenid, garageId
    }, function(result)
        local vehicles = {}
        if result and #result > 0 then
            for i = 1, #result do
                local vehicleData = result[i]
                local vehicleInfo = QBCore.Shared.Vehicles[vehicleData.vehicle]
                
                if vehicleInfo then
                    vehicles[#vehicles + 1] = {
                        id = vehicleData.id,
                        plate = vehicleData.plate,
                        vehicle = vehicleData.vehicle,
                        hash = vehicleData.hash,
                        name = vehicleInfo.name or vehicleData.vehicle,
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
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    MySQL.query('SELECT * FROM player_vehicles WHERE id = ? AND citizenid = ? AND state = 1', {
        vehicleId, citizenid
    }, function(result)
        if result and #result > 0 then
            local vehicleData = result[i]
            
            -- Update vehicle state to out (0)
            MySQL.update('UPDATE player_vehicles SET state = 0 WHERE id = ?', {
                vehicleId
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('garage:client:SpawnVehicle', source, {
                        vehicleData = vehicleData,
                        garage = Config.Garages[garageId]
                    })
                    
                    TriggerClientEvent('QBCore:Notify', source, 'Vehicle spawned successfully!', 'success')
                else
                    TriggerClientEvent('QBCore:Notify', source, 'Failed to spawn vehicle!', 'error')
                end
            end)
        else
            TriggerClientEvent('QBCore:Notify', source, 'Vehicle not found!', 'error')
        end
    end)
end)

-- Store Vehicle
RegisterServerEvent('garage:server:StoreVehicle')
AddEventHandler('garage:server:StoreVehicle', function(plate, garageId, vehicleProps)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    MySQL.query('SELECT * FROM player_vehicles WHERE plate = ? AND citizenid = ?', {
        plate, citizenid
    }, function(result)
        if result and #result > 0 then
            local updateQuery = [[
                UPDATE player_vehicles 
                SET state = 1, garage = ?, fuel = ?, engine = ?, body = ?, mods = ?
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

-- Get Garage Info
RegisterServerEvent('garage:server:GetGarageInfo')
AddEventHandler('garage:server:GetGarageInfo', function(garageId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    local garage = Config.Garages[garageId]
    
    if garage then
        MySQL.query('SELECT COUNT(*) as count FROM player_vehicles WHERE citizenid = ? AND garage = ? AND state = 1', {
            citizenid, garageId
        }, function(result)
            local vehicleCount = result and result[1] and result[1].count or 0
            
            TriggerClientEvent('garage:client:ReceiveGarageInfo', source, {
                name = garage.name,
                type = garage.type,
                maxSlots = garage.maxSlots,
                currentSlots = vehicleCount,
                price = garage.price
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
    local targetPlayer = QBCore.Functions.GetPlayer(targetId)
    
    if targetPlayer and vehicleName then
        local plate = 'ADMIN'..math.random(1000, 9999)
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
                'legion_garage',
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