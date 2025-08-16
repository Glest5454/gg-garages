Config = {}

-- Garage Locations
Config.Garages = {
    ['legion_garage'] = {
        name = 'Legion Square Garage',
        coords = vector3(215.9499, -809.698, 30.731),
        spawn = vector4(229.700, -800.1149, 30.5616, 157.87),
        camera = vector3(235.0, -805.0, 35.0),
        blip = {
            sprite = 357,
            color = 3,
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
        blip = {
            sprite = 357,
            color = 2,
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
        blip = {
            sprite = 357,
            color = 5,
            scale = 0.8
        },
        type = 'public',
        maxSlots = 6,
        price = 75
    }
}

-- Vehicle Categories
Config.VehicleCategories = {
    ['0'] = 'Compacts',
    ['1'] = 'Sedans', 
    ['2'] = 'SUVs',
    ['3'] = 'Coupes',
    ['4'] = 'Muscle',
    ['5'] = 'Sports Classics',
    ['6'] = 'Sports',
    ['7'] = 'Super',
    ['8'] = 'Motorcycles',
    ['9'] = 'Off-road',
    ['10'] = 'Industrial',
    ['11'] = 'Utility',
    ['12'] = 'Vans',
    ['14'] = 'Boats',
    ['15'] = 'Helicopters',
    ['16'] = 'Planes'
}

-- UI Settings
Config.UI = {
    openKey = 38, -- E key
    blurIntensity = 15,
    animationSpeed = 300,
    maxDisplayVehicles = 50,
    previewTime = 10000, -- 10 seconds
    enableSounds = true
}

-- Database Settings
Config.Database = {
    table = 'player_vehicles',
    autoUpdate = true,
    cleanupInterval = 3600000 -- 1 hour
}