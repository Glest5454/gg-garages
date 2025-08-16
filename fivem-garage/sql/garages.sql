-- Modern FiveM Garage System Database Schema
-- Compatible with oxmysql and QBCore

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
    `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
    `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `plate` (`plate`),
    KEY `citizenid` (`citizenid`),
    KEY `license` (`license`),
    KEY `garage` (`garage`),
    KEY `state` (`state`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create garage statistics table
CREATE TABLE IF NOT EXISTS `garage_stats` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `garage_id` varchar(50) NOT NULL,
    `total_vehicles` int(11) DEFAULT 0,
    `active_vehicles` int(11) DEFAULT 0,
    `last_updated` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `garage_id` (`garage_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default garage stats
INSERT INTO `garage_stats` (`garage_id`, `total_vehicles`, `active_vehicles`) VALUES
('legion_garage', 0, 0),
('sandy_garage', 0, 0),
('paleto_garage', 0, 0)
ON DUPLICATE KEY UPDATE garage_id = garage_id;

-- Create indexes for better performance
CREATE INDEX idx_vehicle_lookup ON player_vehicles (citizenid, garage, state);
CREATE INDEX idx_plate_lookup ON player_vehicles (plate, state);
CREATE INDEX idx_garage_vehicles ON player_vehicles (garage, state);

-- Sample data for testing (optional)
INSERT INTO `player_vehicles` (`license`, `citizenid`, `vehicle`, `hash`, `plate`, `garage`, `fuel`, `engine`, `body`, `state`) VALUES
('license:1234567890abcdef', 'ABC12345', 'police', '2046537925', 'POL001', 'police_garage', 85, 950.5, 980.2, 1),
('license:1234567890abcdef', 'ABC12345', 'ambulance', '1171614426', 'AMB001', 'ambulance_garage', 92, 1000.0, 1000.0, 1),
('license:1234567890abcdef', 'ABC12345', 'towtruck', '2971866336', 'MECH01', 'mechanic_garage', 78, 850.2, 920.1, 1),
('license:1234567890abcdef', 'ABC12345', 'zentorno', '2045593551', 'IMP001', 'police_impound', 45, 650.3, 750.8, 2),
('license:1234567890abcdef', 'ABC12345', 'adder', '3078201489', 'CIV123', 'legion_garage', 68, 820.7, 945.3, 1)
ON DUPLICATE KEY UPDATE plate = plate;