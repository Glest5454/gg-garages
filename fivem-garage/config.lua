Config = {}

-- Debug Mode
Config.Debug = true

-- Garage Types
Config.GarageTypes = {
    ['public'] = 'Public Garage',
    ['job'] = 'Job Garage',
    ['impound'] = 'Impound Lot'
}

-- Job Garages
Config.JobGarages = {
    ['police_garage'] = {
        name = 'Police Department Garage',
        coords = vector3(454.6, -1017.4, 28.4),
        spawn = vector4(438.4, -1018.3, 27.7, 90.0),
        camera = vector3(445.0, -1010.0, 35.0),
        previewCoords = vector4(448.2, -1014.8, 27.7, 180.0),
        blip = {
            sprite = 357,
            color = 29, -- Police Blue
            scale = 0.8
        },
        type = 'job',
        job = 'police',
        maxSlots = 20,
        allowedVehicleTypes = {'emergency', 'police'},
        price = 0
    },
    ['ambulance_garage'] = {
        name = 'Medical Center Garage',
        coords = vector3(307.7, -1433.4, 29.8),
        spawn = vector4(294.3, -1448.5, 29.0, 142.0),
        camera = vector3(300.0, -1440.0, 35.0),
        previewCoords = vector4(302.1, -1442.2, 29.0, 320.0),
        blip = {
            sprite = 357,
            color = 1, -- Red
            scale = 0.8
        },
        type = 'job',
        job = 'ambulance',
        maxSlots = 15,
        allowedVehicleTypes = {'emergency', 'ambulance'},
        price = 0
    },
    ['mechanic_garage'] = {
        name = 'Mechanic Shop Garage',
        coords = vector3(-347.3, -133.3, 39.0),
        spawn = vector4(-370.3, -108.4, 38.7, 206.0),
        camera = vector3(-360.0, -120.0, 45.0),
        previewCoords = vector4(-365.1, -115.8, 38.7, 160.0),
        blip = {
            sprite = 357,
            color = 17, -- Orange
            scale = 0.8
        },
        type = 'job',
        job = 'mechanic',
        maxSlots = 12,
        allowedVehicleTypes = {'utility', 'service'},
        price = 0
    }
}

-- Public Garages
Config.PublicGarages = {
    ['legion_garage'] = {
        name = 'Legion Square Garage',
        coords = vector3(215.9499, -809.698, 30.731),
        spawn = vector4(229.700, -800.1149, 30.5616, 157.87),
        camera = vector3(235.0, -805.0, 35.0),
        previewCoords = vector4(232.5, -802.8, 30.5, 250.0),
        blip = {
            sprite = 357,
            color = 3, -- Blue
            scale = 0.8
        },
        type = 'public',
        maxSlots = 10,
        price = 100
    },
    ['sandy_garage'] = {
        name = 'Sandy Shores Garage',
        coords = vector3(217.33, 2605.65, 46.04),
        spawn = vector4(216.94, 2608.44, 46.33, 14.07),
        camera = vector3(220.0, 2615.0, 50.0),
        previewCoords = vector4(218.1, 2610.2, 46.3, 180.0),
        blip = {
            sprite = 357,
            color = 2, -- Green
            scale = 0.8
        },
        type = 'public',
        maxSlots = 8,
        price = 50
    },
    ['paleto_garage'] = {
        name = 'Paleto Bay Garage',
        coords = vector3(105.40, 6613.21, 32.3973),
        spawn = vector4(110.84, 6607.82, 31.86972, 265.28),
        camera = vector3(115.0, 6610.0, 35.0),
        previewCoords = vector4(108.5, 6609.4, 31.87, 90.0),
        blip = {
            sprite = 357,
            color = 5, -- Yellow
            scale = 0.8
        },
        type = 'public',
        maxSlots = 6,
        price = 75
    }
}

-- Impound Lots
Config.ImpoundLots = {
    ['police_impound'] = {
        name = 'Police Impound Lot',
        coords = vector3(409.3, -1623.0, 29.3),
        spawn = vector4(391.4, -1619.0, 29.3, 230.0),
        camera = vector3(400.0, -1630.0, 35.0),
        previewCoords = vector4(395.2, -1622.1, 29.3, 320.0),
        blip = {
            sprite = 477,
            color = 6, -- Purple
            scale = 0.8
        },
        type = 'impound',
        maxSlots = 50,
        price = 500,
        allowedJobs = {'police', 'admin'}
    }
}

-- Combine all garages
Config.Garages = {}
for k, v in pairs(Config.PublicGarages) do
    Config.Garages[k] = v
end
for k, v in pairs(Config.JobGarages) do
    Config.Garages[k] = v
end
for k, v in pairs(Config.ImpoundLots) do
    Config.Garages[k] = v
end

-- Impound Settings
Config.Impound = {
    enabled = true,
    impoundMoney = true, -- Para karşılığı geri alma
    defaultPrice = 500,
    priceMultiplier = {
        ['compacts'] = 1.0,
        ['sedans'] = 1.2,
        ['suvs'] = 1.5,
        ['coupes'] = 1.3,
        ['muscle'] = 1.4,
        ['sports'] = 2.0,
        ['super'] = 3.0,
        ['motorcycles'] = 0.8,
        ['emergency'] = 0.5
    },
    autoImpoundTime = 7200000, -- 2 hours in milliseconds
    maxImpoundTime = 86400000 -- 24 hours max
}

-- Vehicle Categories
Config.VehicleCategories = {
    ['0'] = { name = 'Compacts', type = 'compacts' },
    ['1'] = { name = 'Sedans', type = 'sedans' },
    ['2'] = { name = 'SUVs', type = 'suvs' },
    ['3'] = { name = 'Coupes', type = 'coupes' },
    ['4'] = { name = 'Muscle', type = 'muscle' },
    ['5'] = { name = 'Sports Classics', type = 'sports' },
    ['6'] = { name = 'Sports', type = 'sports' },
    ['7'] = { name = 'Super', type = 'super' },
    ['8'] = { name = 'Motorcycles', type = 'motorcycles' },
    ['9'] = { name = 'Off-road', type = 'offroad' },
    ['10'] = { name = 'Industrial', type = 'industrial' },
    ['11'] = { name = 'Utility', type = 'utility' },
    ['12'] = { name = 'Vans', type = 'vans' },
    ['14'] = { name = 'Boats', type = 'boats' },
    ['15'] = { name = 'Helicopters', type = 'helicopters' },
    ['16'] = { name = 'Planes', type = 'planes' },
    ['18'] = { name = 'Emergency', type = 'emergency' },
    ['19'] = { name = 'Military', type = 'military' }
}

-- Job Vehicle Access
Config.JobVehicles = {
    ['police'] = {
        'police',
        'police2', 
        'police3',
        'police4',
        'policeb',
        'policet',
        'sheriff',
        'sheriff2'
    },
    ['ambulance'] = {
        'ambulance',
        'firetruk',
        'lguard'
    },
    ['mechanic'] = {
        'towtruck',
        'towtruck2',
        'flatbed',
        'slamvan3'
    }
}

-- UI Settings
Config.UI = {
    openKey = 38, -- E key
    blurIntensity = 15,
    animationSpeed = 300,
    maxDisplayVehicles = 50,
    previewTime = 15000, -- 15 seconds
    enableSounds = true,
    defaultVehicleImage = 'html/img/car.png',
    showVehicleStats = true,
    showDamageDetails = true,
    enableNotifications = true
}

-- Preview Settings
Config.Preview = {
    enabled = true,
    autoRotate = true,
    rotationSpeed = 0.5,
    cameraDistance = 8.0,
    cameraHeight = 2.0,
    enableCameraControls = false,
    showVehicleInfo = true,
    maxPreviewTime = 30000 -- 30 seconds max
}

-- Database Settings
Config.Database = {
    table = 'player_vehicles',
    autoUpdate = true,
    cleanupInterval = 3600000, -- 1 hour
    saveInterval = 300000, -- 5 minutes
    enableBackup = true
}

-- Permissions
Config.Permissions = {
    ['admin'] = {
        'garage.admin',
        'garage.impound.access',
        'garage.impound.free',
        'garage.vehicle.add',
        'garage.vehicle.remove',
        'garage.stats.view'
    },
    ['police'] = {
        'garage.job.police',
        'garage.impound.access',
        'garage.vehicle.impound'
    },
    ['ambulance'] = {
        'garage.job.ambulance'
    },
    ['mechanic'] = {
        'garage.job.mechanic',
        'garage.vehicle.repair'
    }
}

-- Webhook Settings (Discord)
Config.Webhooks = {
    enabled = false,
    impound = '',
    spawn = '',
    admin = ''
}