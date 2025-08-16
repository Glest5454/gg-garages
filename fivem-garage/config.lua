Config = {}

-- Debug Mode
Config.Debug = true

-- Script Info
Config.ScriptInfo = {
    name = "Advanced Garage System",
    version = "2.0.0",
    author = "Emergent Development",
    description = "Professional FiveM Garage System with Advanced Features"
}

-- Core Settings
Config.Core = {
    framework = 'qb-core', -- 'qb-core', 'esx', 'qbox'
    target = 'qb-target', -- 'qb-target', 'ox_target', 'qtarget'
    inventory = 'qb-inventory', -- 'qb-inventory', 'ox_inventory', 'qs-inventory'
    fuel = 'qb-fuel', -- 'qb-fuel', 'ox_fuel', 'okokfuel'
    notifications = 'qb-core', -- 'qb-core', 'ox_lib', 'mythic_notify'
    progressbar = 'qb-progressbar' -- 'qb-progressbar', 'ox_lib'
}

-- UI Settings
Config.UI = {
    enabled = true,
    openKey = 38, -- E key
    showBlips = true,
    blurIntensity = 15,
    animationSpeed = 300,
    maxDisplayVehicles = 100,
    previewTime = 20000, -- 20 seconds
    enableSounds = true,
    defaultVehicleImage = 'html/img/car.png',
    showVehicleStats = true,
    showDamageDetails = true,
    enableNotifications = true,
    showDistance = true,
    showLastUsed = true,
    sortByDefault = 'name', -- 'name', 'lastUsed', 'fuel', 'damage'
    containerStyle = {
        enabled = true,
        position = 'center', -- 'center', 'left', 'right'
        width = '40vw',
        maxHeight = '75vh',
        padding = '20px',
        borderRadius = '15px',
        backdropBlur = true
    }
}

-- Vehicle Transfer System
Config.Transfer = {
    enabled = true,
    cost = 100, -- Cost per transfer
    allowedGarages = { -- Which garages can transfer to each other
        ['legion_garage'] = {'sandy_garage', 'paleto_garage'},
        ['sandy_garage'] = {'legion_garage', 'paleto_garage'},
        ['paleto_garage'] = {'legion_garage', 'sandy_garage'}
    },
    maxDistance = 5000, -- Max distance for transfers (in GTA units)
    transferTime = 30, -- Transfer time in minutes
    requirePlayer = false -- Require player to be online for transfer
}

-- Vehicle Sharing System
Config.Sharing = {
    enabled = true,
    maxSharedVehicles = 5, -- Max vehicles a player can share
    maxSharedWith = 3, -- Max people to share with per vehicle
    shareTime = 24, -- Hours before share expires
    allowKeys = true, -- Give temporary keys
    notifyOwner = true, -- Notify owner when vehicle is used
    logSharing = true -- Log all sharing activities
}

-- Advanced Impound System
Config.Impound = {
    enabled = true,
    impoundMoney = true,
    defaultPrice = 500,
    maxImpoundTime = 168, -- 7 days in hours
    autoRelease = true, -- Auto release after max time
    priceMultiplier = {
        ['compacts'] = 0.8,
        ['sedans'] = 1.0,
        ['suvs'] = 1.3,
        ['coupes'] = 1.1,
        ['muscle'] = 1.4,
        ['sports'] = 2.2,
        ['super'] = 3.5,
        ['motorcycles'] = 0.6,
        ['emergency'] = 0.3,
        ['utility'] = 0.9,
        ['vans'] = 1.1,
        ['boats'] = 1.8,
        ['helicopters'] = 4.0,
        ['planes'] = 5.0
    },
    reasons = {
        ['ILLEGAL_PARKING'] = { price = 250, description = 'Illegal Parking' },
        ['RECKLESS_DRIVING'] = { price = 500, description = 'Reckless Driving' },
        ['RACING'] = { price = 1500, description = 'Street Racing' },
        ['CRIME'] = { price = 2000, description = 'Criminal Activity' },
        ['ABANDONED'] = { price = 300, description = 'Abandoned Vehicle' }
    },
    notifications = {
        player = true,
        discord = true,
        email = false
    }
}

-- Garage Types
Config.GarageTypes = {
    ['public'] = {
        name = 'Public Garage',
        icon = 'fas fa-car',
        color = '#3B82F6',
        allowStorage = true,
        allowSpawn = true,
        allowTransfer = true
    },
    ['job'] = {
        name = 'Job Garage',
        icon = 'fas fa-id-badge',
        color = '#10B981',
        allowStorage = true,
        allowSpawn = true,
        allowTransfer = false
    },
    ['gang'] = {
        name = 'Gang Garage',
        icon = 'fas fa-skull',
        color = '#EF4444',
        allowStorage = true,
        allowSpawn = true,
        allowTransfer = false
    },
    ['impound'] = {
        name = 'Impound Lot',
        icon = 'fas fa-car-crash',
        color = '#F59E0B',
        allowStorage = false,
        allowSpawn = true,
        allowTransfer = false
    },
    ['private'] = {
        name = 'Private Garage',
        icon = 'fas fa-home',
        color = '#8B5CF6',
        allowStorage = true,
        allowSpawn = true,
        allowTransfer = true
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
        blip = { sprite = 357, color = 3, scale = 0.8 },
        type = 'public',
        maxSlots = 15,
        price = 100,
        vehicleTypes = {'all'},
        allowBoats = false,
        allowPlanes = false,
        allowMotorcycles = true
    },
    ['sandy_garage'] = {
        name = 'Sandy Shores Garage',
        coords = vector3(217.33, 2605.65, 46.04),
        spawn = vector4(216.94, 2608.44, 46.33, 14.07),
        camera = vector3(220.0, 2615.0, 50.0),
        previewCoords = vector4(218.1, 2610.2, 46.3, 180.0),
        blip = { sprite = 357, color = 2, scale = 0.8 },
        type = 'public',
        maxSlots = 12,
        price = 75,
        vehicleTypes = {'all'},
        allowBoats = false,
        allowPlanes = false,
        allowMotorcycles = true
    },
    ['paleto_garage'] = {
        name = 'Paleto Bay Garage',
        coords = vector3(105.40, 6613.21, 32.3973),
        spawn = vector4(110.84, 6607.82, 31.86972, 265.28),
        camera = vector3(115.0, 6610.0, 35.0),
        previewCoords = vector4(108.5, 6609.4, 31.87, 90.0),
        blip = { sprite = 357, color = 5, scale = 0.8 },
        type = 'public',
        maxSlots = 10,
        price = 50,
        vehicleTypes = {'all'},
        allowBoats = false,
        allowPlanes = false,
        allowMotorcycles = true
    },
    ['boat_garage'] = {
        name = 'Marina Boat Garage',
        coords = vector3(-794.89, -1510.87, 1.60),
        spawn = vector4(-798.66, -1507.37, -0.47, 110.0),
        camera = vector3(-790.0, -1505.0, 8.0),
        previewCoords = vector4(-795.2, -1508.1, -0.47, 200.0),
        blip = { sprite = 410, color = 3, scale = 0.8 },
        type = 'public',
        maxSlots = 20,
        price = 200,
        vehicleTypes = {'boats'},
        allowBoats = true,
        allowPlanes = false,
        allowMotorcycles = false
    },
    ['airport_garage'] = {
        name = 'Airport Hangar',
        coords = vector3(-1267.24, -3013.47, 13.94),
        spawn = vector4(-1272.5, -3004.39, 13.94, 330.0),
        camera = vector3(-1260.0, -3000.0, 20.0),
        previewCoords = vector4(-1268.1, -3008.2, 13.94, 45.0),
        blip = { sprite = 359, color = 3, scale = 0.8 },
        type = 'public',
        maxSlots = 15,
        price = 500,
        vehicleTypes = {'planes', 'helicopters'},
        allowBoats = false,
        allowPlanes = true,
        allowMotorcycles = false
    }
}

-- Job Garages
Config.JobGarages = {
    ['police_garage'] = {
        name = 'Police Department Garage',
        coords = vector3(454.6, -1017.4, 28.4),
        spawn = vector4(438.4, -1018.3, 27.7, 90.0),
        camera = vector3(445.0, -1010.0, 35.0),
        previewCoords = vector4(448.2, -1014.8, 27.7, 180.0),
        blip = { sprite = 357, color = 29, scale = 0.8 },
        type = 'job',
        job = 'police',
        grades = {0, 1, 2, 3, 4}, -- Allowed grades
        maxSlots = 25,
        price = 0,
        vehicleTypes = {'emergency', 'police'},
        allowedVehicles = {
            'police', 'police2', 'police3', 'police4', 'policeb', 'policet',
            'sheriff', 'sheriff2', 'polmav', 'predator'
        }
    },
    ['ambulance_garage'] = {
        name = 'Medical Center Garage',
        coords = vector3(307.7, -1433.4, 29.8),
        spawn = vector4(294.3, -1448.5, 29.0, 142.0),
        camera = vector3(300.0, -1440.0, 35.0),
        previewCoords = vector4(302.1, -1442.2, 29.0, 320.0),
        blip = { sprite = 357, color = 1, scale = 0.8 },
        type = 'job',
        job = 'ambulance',
        grades = {0, 1, 2, 3, 4},
        maxSlots = 20,
        price = 0,
        vehicleTypes = {'emergency', 'ambulance'},
        allowedVehicles = {
            'ambulance', 'firetruk', 'lguard', 'ambulance2'
        }
    },
    ['mechanic_garage'] = {
        name = 'Mechanic Shop Garage',
        coords = vector3(-347.3, -133.3, 39.0),
        spawn = vector4(-370.3, -108.4, 38.7, 206.0),
        camera = vector3(-360.0, -120.0, 45.0),
        previewCoords = vector4(-365.1, -115.8, 38.7, 160.0),
        blip = { sprite = 357, color = 17, scale = 0.8 },
        type = 'job',
        job = 'mechanic',
        grades = {0, 1, 2, 3},
        maxSlots = 15,
        price = 0,
        vehicleTypes = {'utility', 'service'},
        allowedVehicles = {
            'towtruck', 'towtruck2', 'flatbed', 'slamvan3', 'utillitruck'
        }
    }
}

-- Gang Garages
Config.GangGarages = {
    ['ballas_garage'] = {
        name = 'Ballas Gang Garage',
        coords = vector3(85.44, -1959.92, 21.12),
        spawn = vector4(78.29, -1948.34, 20.74, 320.0),
        camera = vector3(82.0, -1955.0, 25.0),
        previewCoords = vector4(80.1, -1952.2, 20.74, 250.0),
        blip = { sprite = 357, color = 27, scale = 0.8 },
        type = 'gang',
        gang = 'ballas',
        maxSlots = 20,
        price = 0,
        vehicleTypes = {'all'},
        hideBlip = true -- Hide from non-gang members
    },
    ['vagos_garage'] = {
        name = 'Vagos Gang Garage',
        coords = vector3(331.99, -2012.78, 22.35),
        spawn = vector4(325.12, -2006.43, 22.35, 140.0),
        camera = vector3(330.0, -2010.0, 26.0),
        previewCoords = vector4(327.5, -2008.1, 22.35, 200.0),
        blip = { sprite = 357, color = 46, scale = 0.8 },
        type = 'gang',
        gang = 'vagos',
        maxSlots = 20,
        price = 0,
        vehicleTypes = {'all'},
        hideBlip = true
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
        blip = { sprite = 477, color = 6, scale = 0.8 },
        type = 'impound',
        maxSlots = 100,
        price = 500,
        allowedJobs = {'police', 'admin'},
        autoImpound = true,
        allowPublicAccess = true -- Players can retrieve their own vehicles
    },
    ['sandy_impound'] = {
        name = 'Sandy Shores Impound',
        coords = vector3(1728.21, 3719.99, 34.17),
        spawn = vector4(1722.5, 3713.2, 34.17, 200.0),
        camera = vector3(1725.0, 3715.0, 38.0),
        previewCoords = vector4(1724.1, 3716.3, 34.17, 160.0),
        blip = { sprite = 477, color = 6, scale = 0.8 },
        type = 'impound',
        maxSlots = 50,
        price = 300,
        allowedJobs = {'police', 'admin'},
        autoImpound = false,
        allowPublicAccess = true
    }
}

-- Private Garages (Integration with housing)
Config.PrivateGarages = {
    enabled = true,
    maxSlots = 5, -- Default slots for private garages
    price = 0, -- No cost for private garage usage
    allowUpgrades = true,
    upgradePrice = 500, -- Price per additional slot
    maxUpgrades = 10, -- Max additional slots
    houseIntegration = {
        enabled = true,
        script = 'qb-houses', -- 'qb-houses', 'qs-housing', 'ox_housing'
        autoCreate = true -- Auto create garage when house is purchased
    }
}

-- Vehicle Categories (Enhanced)
Config.VehicleCategories = {
    ['0'] = { name = 'Compacts', type = 'compacts', icon = 'fas fa-car' },
    ['1'] = { name = 'Sedans', type = 'sedans', icon = 'fas fa-car' },
    ['2'] = { name = 'SUVs', type = 'suvs', icon = 'fas fa-truck' },
    ['3'] = { name = 'Coupes', type = 'coupes', icon = 'fas fa-car-side' },
    ['4'] = { name = 'Muscle', type = 'muscle', icon = 'fas fa-car' },
    ['5'] = { name = 'Sports Classics', type = 'sports', icon = 'fas fa-car-side' },
    ['6'] = { name = 'Sports', type = 'sports', icon = 'fas fa-car-side' },
    ['7'] = { name = 'Super', type = 'super', icon = 'fas fa-rocket' },
    ['8'] = { name = 'Motorcycles', type = 'motorcycles', icon = 'fas fa-motorcycle' },
    ['9'] = { name = 'Off-road', type = 'offroad', icon = 'fas fa-truck-pickup' },
    ['10'] = { name = 'Industrial', type = 'industrial', icon = 'fas fa-truck' },
    ['11'] = { name = 'Utility', type = 'utility', icon = 'fas fa-wrench' },
    ['12'] = { name = 'Vans', type = 'vans', icon = 'fas fa-shuttle-van' },
    ['14'] = { name = 'Boats', type = 'boats', icon = 'fas fa-ship' },
    ['15'] = { name = 'Helicopters', type = 'helicopters', icon = 'fas fa-helicopter' },
    ['16'] = { name = 'Planes', type = 'planes', icon = 'fas fa-plane' },
    ['18'] = { name = 'Emergency', type = 'emergency', icon = 'fas fa-ambulance' },
    ['19'] = { name = 'Military', type = 'military', icon = 'fas fa-fighter-jet' }
}

-- Preview Settings (Enhanced)
Config.Preview = {
    enabled = true,
    autoRotate = true,
    rotationSpeed = 0.5,
    cameraDistance = 8.0,
    cameraHeight = 2.0,
    enableCameraControls = true,
    showVehicleInfo = true,
    maxPreviewTime = 30000, -- 30 seconds max
    enableLights = true,
    enableEngine = false,
    quality = 'high', -- 'low', 'medium', 'high'
    effects = {
        enableParticles = false,
        enableReflections = true,
        enableShadows = true
    }
}

-- Statistics System
Config.Statistics = {
    enabled = true,
    trackUsage = true,
    trackDistance = true,
    trackFuel = true,
    trackDamage = true,
    trackRepairs = true,
    showToPlayer = true,
    resetMonthly = true,
    exportData = true
}

-- Backup System
Config.Backup = {
    enabled = true,
    interval = 300000, -- 5 minutes
    maxBackups = 10,
    autoRestore = true,
    logBackups = true
}

-- Security Settings
Config.Security = {
    antiDuplication = true,
    antiSpawnPileup = true,
    maxSpawnAttempts = 3,
    spawnCooldown = 5000, -- 5 seconds
    logSuspiciousActivity = true,
    enableRateLimiting = true,
    maxRequestsPerMinute = 10
}

-- Webhook Settings (Discord)
Config.Webhooks = {
    enabled = false,
    urls = {
        garage = '',
        impound = '',
        admin = '',
        security = '',
        statistics = ''
    },
    colors = {
        success = 65280,
        error = 16711680,
        warning = 16776960,
        info = 255
    }
}

-- Language System
Config.Language = {
    current = 'tr', -- 'en', 'tr', 'de', 'fr', 'es'
    allowPlayerChoice = true,
    fallback = 'en'
}

-- Integration Settings
Config.Integrations = {
    qb_vehiclekeys = true,
    cd_garage = false,
    jg_advancedgarages = false,
    okokgarage = false,
    garage_v = false
}

-- Combine all garages
Config.Garages = {}
for k, v in pairs(Config.PublicGarages) do
    Config.Garages[k] = v
end
for k, v in pairs(Config.JobGarages) do
    Config.Garages[k] = v
end
for k, v in pairs(Config.GangGarages) do
    Config.Garages[k] = v
end
for k, v in pairs(Config.ImpoundLots) do
    Config.Garages[k] = v
end

-- Advanced Features Toggle
Config.Features = {
    vehicleTransfer = true,
    vehicleSharing = true,
    advancedStatistics = true,
    garageManagement = true,
    privateGarages = true,
    gangGarages = true,
    impoundSystem = true,
    backupSystem = true,
    webhookIntegration = false,
    multiLanguage = true
}