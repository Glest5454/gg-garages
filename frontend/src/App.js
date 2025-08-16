import React, { useState, useEffect } from "react";
import "./App.css";

// Mock data for testing - Updated for professional FiveM system
const mockVehicles = [
  {
    id: 1,
    plate: "POL001",
    vehicle: "police",
    name: "Police Cruiser",
    brand: "Vapid",
    model: "Police",
    category: "emergency",
    fuel: 85,
    engine: 950.5,
    body: 980.2,
    garage: "police_garage",
    state: 1,
    drivingdistance: 15420,
    damage: { engine: 5, body: 2 },
    impoundPrice: 0,
    impoundTime: null,
    impoundReason: null,
    impoundOfficer: null
  },
  {
    id: 2,
    plate: "AMB001",
    vehicle: "ambulance",
    name: "Ambulance",
    brand: "Brute",
    model: "Ambulance",
    category: "emergency",
    fuel: 92,
    engine: 1000.0,
    body: 1000.0,
    garage: "ambulance_garage",
    state: 1,
    drivingdistance: 8750,
    damage: { engine: 0, body: 0 },
    impoundPrice: 0,
    impoundTime: null,
    impoundReason: null,
    impoundOfficer: null
  },
  {
    id: 3,
    plate: "IMP001",
    vehicle: "zentorno",
    name: "Pegassi Zentorno",
    brand: "Pegassi",
    model: "Zentorno",
    category: "super",
    fuel: 45,
    engine: 650.3,
    body: 750.8,
    garage: "police_impound",
    state: 2,
    drivingdistance: 23150,
    damage: { engine: 35, body: 25 },
    impoundPrice: 1500,
    impoundTime: Date.now() - 3600000,
    impoundReason: "Illegal Racing",
    impoundOfficer: "J. Smith"
  },
  {
    id: 4,
    plate: "MECH01",
    vehicle: "towtruck",
    name: "Tow Truck",
    brand: "Brute",
    model: "Tow Truck",
    category: "utility",
    fuel: 78,
    engine: 850.2,
    body: 920.1,
    garage: "mechanic_garage",
    state: 1,
    drivingdistance: 45280,
    damage: { engine: 15, body: 8 },
    impoundPrice: 0,
    impoundTime: null,
    impoundReason: null,
    impoundOfficer: null
  },
  {
    id: 5,
    plate: "CIV123",
    vehicle: "adder",
    name: "Truffade Adder",
    brand: "Truffade",
    model: "Adder",
    category: "super",
    fuel: 68,
    engine: 820.7,
    body: 945.3,
    garage: "legion_garage",
    state: 1,
    drivingdistance: 12840,
    damage: { engine: 18, body: 5 },
    impoundPrice: 0,
    impoundTime: null,
    impoundReason: null,
    impoundOfficer: null
  }
];

const mockGarageTypes = {
  'police_garage': { name: "Police Department Garage", type: "job", job: "police", maxSlots: 20, currentSlots: 2, price: 0 },
  'ambulance_garage': { name: "Medical Center Garage", type: "job", job: "ambulance", maxSlots: 15, currentSlots: 1, price: 0 },
  'mechanic_garage': { name: "Mechanic Shop Garage", type: "job", job: "mechanic", maxSlots: 12, currentSlots: 1, price: 0 },
  'police_impound': { name: "Police Impound Lot", type: "impound", maxSlots: 50, currentSlots: 1, price: 500 },
  'legion_garage': { name: "Legion Square Garage", type: "public", maxSlots: 10, currentSlots: 1, price: 100 }
};

const vehicleCategories = {
  'emergency': 'Emergency',
  'super': 'Super Cars',
  'sports': 'Sports Cars',
  'utility': 'Utility',
  'sedans': 'Sedans',
  'coupes': 'Coupes',
  'muscle': 'Muscle Cars',
  'compacts': 'Compacts'
};

const GarageSystem = () => {
  const [isOpen, setIsOpen] = useState(true);
  const [currentGarageType, setCurrentGarageType] = useState('police_garage');
  const [vehicles, setVehicles] = useState([]);
  const [filteredVehicles, setFilteredVehicles] = useState([]);
  const [selectedVehicle, setSelectedVehicle] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [isPreviewActive, setIsPreviewActive] = useState(false);
  const [garageInfo, setGarageInfo] = useState(null);

  // Filter vehicles by garage type
  useEffect(() => {
    const garageVehicles = mockVehicles.filter(vehicle => {
      if (currentGarageType === 'police_impound') {
        return vehicle.state === 2; // Impounded vehicles
      }
      return vehicle.garage === currentGarageType;
    });
    
    setVehicles(garageVehicles);
    setGarageInfo(mockGarageTypes[currentGarageType]);
  }, [currentGarageType]);

  // Filter vehicles based on search and category
  useEffect(() => {
    let filtered = vehicles;
    
    if (searchTerm) {
      filtered = filtered.filter(vehicle => 
        vehicle.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        vehicle.plate.toLowerCase().includes(searchTerm.toLowerCase()) ||
        vehicle.brand.toLowerCase().includes(searchTerm.toLowerCase())
      );
    }
    
    if (selectedCategory !== 'all') {
      filtered = filtered.filter(vehicle => vehicle.category === selectedCategory);
    }
    
    setFilteredVehicles(filtered);
  }, [searchTerm, selectedCategory, vehicles]);

  const handleSpawnVehicle = (vehicleId) => {
    const vehicle = vehicles.find(v => v.id === vehicleId);
    if (vehicle) {
      if (garageInfo.type === 'impound' && vehicle.impoundPrice > 0) {
        alert(`Vehicle retrieved from impound for $${vehicle.impoundPrice}\nSpawning: ${vehicle.name} (${vehicle.plate})`);
      } else {
        alert(`Spawning ${vehicle.name} (${vehicle.plate})`);
      }
      // In real FiveM, this would call: window.postMessage({ action: 'spawnVehicle', vehicleId }, '*');
    }
  };

  const handlePreviewVehicle = (vehicle) => {
    setSelectedVehicle(vehicle);
    setIsPreviewActive(true);
    // In real FiveM, this would call: window.postMessage({ action: 'previewVehicle', vehicleHash: vehicle.vehicle }, '*');
  };

  const stopPreview = () => {
    setIsPreviewActive(false);
    setSelectedVehicle(null);
    // In real FiveM, this would call: window.postMessage({ action: 'stopPreview' }, '*');
  };

  const closeGarage = () => {
    setIsOpen(false);
    // In real FiveM, this would call: window.postMessage({ action: 'closeGarage' }, '*');
  };

  const getConditionColor = (value) => {
    if (value >= 90) return 'text-green-400';
    if (value >= 70) return 'text-yellow-400';
    if (value >= 50) return 'text-orange-400';
    return 'text-red-400';
  };

  const getDamageColor = (damage) => {
    if (damage <= 10) return 'text-green-400';
    if (damage <= 25) return 'text-yellow-400';
    if (damage <= 50) return 'text-orange-400';
    return 'text-red-400';
  };

  const getGarageIcon = (type) => {
    switch(type) {
      case 'job':
        return (
          <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 6H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V8a2 2 0 00-2-2h-5m-4 0V5a2 2 0 114 0v1m-4 0a2 2 0 104 0m-5 8a2 2 0 100-4 2 2 0 000 4zm0 0c1.306 0 2.417.835 2.83 2M9 14a3.001 3.001 0 00-6 0h6zm6-6a2 2 0 100-4 2 2 0 000 4zm0 0c1.306 0 2.417.835 2.83 2M15 14a3.001 3.001 0 00-6 0h6z" />
          </svg>
        );
      case 'impound':
        return (
          <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
          </svg>
        );
      default:
        return (
          <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
          </svg>
        );
    }
  };

  const formatTime = (timestamp) => {
    if (!timestamp) return 'N/A';
    const date = new Date(timestamp);
    return date.toLocaleDateString() + ' ' + date.toLocaleTimeString();
  };

  if (!isOpen) {
    return (
      <div className="min-h-screen bg-gray-900 flex items-center justify-center p-4">
        <div className="text-center">
          <h2 className="text-2xl font-bold text-white mb-6">FiveM Garage System Test</h2>
          <div className="grid grid-cols-2 md:grid-cols-3 gap-3 mb-6">
            {Object.entries(mockGarageTypes).map(([key, garage]) => (
              <button 
                key={key}
                onClick={() => {
                  setCurrentGarageType(key);
                  setIsOpen(true);
                }}
                className="px-4 py-3 bg-gray-800 hover:bg-gray-700 text-white rounded-lg font-medium transition-all duration-200 text-sm"
              >
                {garage.name}
              </button>
            ))}
          </div>
        </div>
      </div>
    );
  }

  if (!garageInfo) return null;

  return (
    <div className="min-h-screen bg-gray-900 text-white overflow-hidden">
      {/* Header */}
      <div className="bg-gray-800 border-b border-gray-700 px-6 py-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <div className="w-12 h-12 bg-blue-600 rounded-lg flex items-center justify-center">
              {getGarageIcon(garageInfo.type)}
            </div>
            <div>
              <h1 className="text-xl font-bold text-white">{garageInfo.name}</h1>
              <div className="flex items-center space-x-4 text-sm text-gray-400">
                <span>{garageInfo.currentSlots}/{garageInfo.maxSlots} vehicles</span>
                <span className={`px-2 py-1 rounded text-xs font-medium ${
                  garageInfo.type === 'job' ? 'bg-blue-900 text-blue-300' :
                  garageInfo.type === 'impound' ? 'bg-red-900 text-red-300' :
                  'bg-green-900 text-green-300'
                }`}>
                  {garageInfo.type.toUpperCase()}
                </span>
                {garageInfo.job && <span>Job: {garageInfo.job.toUpperCase()}</span>}
              </div>
            </div>
          </div>
          <div className="flex items-center space-x-3">
            <select
              value={currentGarageType}
              onChange={(e) => setCurrentGarageType(e.target.value)}
              className="px-3 py-2 bg-gray-700 border border-gray-600 rounded-lg text-sm text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
            >
              {Object.entries(mockGarageTypes).map(([key, garage]) => (
                <option key={key} value={key}>{garage.name}</option>
              ))}
            </select>
            <button 
              onClick={closeGarage}
              className="w-10 h-10 bg-gray-700 hover:bg-gray-600 rounded-lg flex items-center justify-center transition-colors duration-200"
            >
              <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
        </div>
      </div>

      {/* Search and Filter */}
      <div className="bg-gray-800 border-b border-gray-700 px-6 py-4">
        <div className="flex flex-col sm:flex-row gap-4">
          <div className="flex-1">
            <div className="relative">
              <svg className="absolute left-3 top-1/2 transform -translate-y-1/2 w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
              </svg>
              <input
                type="text"
                placeholder="Search vehicles..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full pl-10 pr-4 py-2 bg-gray-700 border border-gray-600 rounded-lg text-white placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>
          </div>
          <select
            value={selectedCategory}
            onChange={(e) => setSelectedCategory(e.target.value)}
            className="px-4 py-2 bg-gray-700 border border-gray-600 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500 min-w-[140px]"
          >
            <option value="all">All Categories</option>
            {Object.entries(vehicleCategories).map(([key, value]) => (
              <option key={key} value={key}>{value}</option>
            ))}
          </select>
        </div>
      </div>

      {/* Vehicle Grid */}
      <div className="p-6">
        {filteredVehicles.length === 0 ? (
          <div className="text-center py-20">
            <div className="w-16 h-16 bg-gray-700 rounded-full mx-auto mb-4 flex items-center justify-center">
              <svg className="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
              </svg>
            </div>
            <h3 className="text-lg font-medium text-gray-300 mb-2">No Vehicles Found</h3>
            <p className="text-gray-400">Try adjusting your search or filter criteria</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-4">
            {filteredVehicles.map((vehicle) => (
              <div key={vehicle.id} className="bg-gray-800 rounded-lg border border-gray-700 hover:border-gray-600 transition-all duration-200 overflow-hidden">
                {/* Vehicle Image */}
                <div className="relative h-40 bg-gray-700 flex items-center justify-center">
                  <img 
                    src="/html/img/car.png" 
                    alt={vehicle.name}
                    className="w-16 h-16 opacity-50"
                    onError={(e) => {
                      e.target.style.display = 'none';
                    }}
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-gray-800 via-transparent to-transparent opacity-60" />
                  
                  {/* Category Badge */}
                  <div className="absolute top-3 left-3">
                    <span className="px-2 py-1 bg-gray-900 bg-opacity-80 text-xs font-medium text-gray-300 rounded">
                      {vehicleCategories[vehicle.category] || vehicle.category}
                    </span>
                  </div>

                  {/* Plate */}
                  <div className="absolute top-3 right-3">
                    <span className="px-2 py-1 bg-yellow-600 text-yellow-100 text-xs font-mono font-bold rounded">
                      {vehicle.plate}
                    </span>
                  </div>

                  {/* Impound Badge */}
                  {garageInfo.type === 'impound' && (
                    <div className="absolute bottom-3 left-3">
                      <span className="px-2 py-1 bg-red-600 text-white text-xs font-bold rounded">
                        IMPOUNDED
                      </span>
                    </div>
                  )}

                  {/* Preview Button */}
                  <button 
                    onClick={() => handlePreviewVehicle(vehicle)}
                    className="absolute bottom-3 right-3 w-8 h-8 bg-gray-900 bg-opacity-80 hover:bg-opacity-100 rounded-full flex items-center justify-center text-white transition-all duration-200"
                  >
                    <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                    </svg>
                  </button>
                </div>

                {/* Vehicle Info */}
                <div className="p-4">
                  <div className="mb-3">
                    <h3 className="font-bold text-white text-sm mb-1">{vehicle.name}</h3>
                    <p className="text-xs text-gray-400">{vehicle.brand}</p>
                  </div>

                  {/* Impound Info */}
                  {garageInfo.type === 'impound' && vehicle.impoundTime && (
                    <div className="mb-3 p-2 bg-red-900 bg-opacity-30 rounded border border-red-800">
                      <div className="text-xs text-red-300 space-y-1">
                        <div><span className="font-medium">Reason:</span> {vehicle.impoundReason}</div>
                        <div><span className="font-medium">Officer:</span> {vehicle.impoundOfficer}</div>
                        <div><span className="font-medium">Time:</span> {formatTime(vehicle.impoundTime)}</div>
                        {vehicle.impoundPrice > 0 && (
                          <div><span className="font-medium">Fee:</span> ${vehicle.impoundPrice}</div>
                        )}
                      </div>
                    </div>
                  )}

                  {/* Stats */}
                  <div className="space-y-2 mb-4">
                    <div className="flex justify-between items-center text-xs">
                      <span className="text-gray-400">Fuel</span>
                      <span className={getConditionColor(vehicle.fuel)}>{vehicle.fuel}%</span>
                    </div>
                    <div className="w-full h-1.5 bg-gray-700 rounded-full">
                      <div 
                        className={`h-full rounded-full transition-all duration-300 ${
                          vehicle.fuel >= 90 ? 'bg-green-500' :
                          vehicle.fuel >= 70 ? 'bg-yellow-500' :
                          vehicle.fuel >= 50 ? 'bg-orange-500' : 'bg-red-500'
                        }`}
                        style={{ width: `${vehicle.fuel}%` }}
                      />
                    </div>

                    <div className="flex justify-between items-center text-xs">
                      <span className="text-gray-400">Engine</span>
                      <span className={getConditionColor(vehicle.engine / 10)}>{Math.round(vehicle.engine / 10)}%</span>
                    </div>
                    <div className="w-full h-1.5 bg-gray-700 rounded-full">
                      <div 
                        className={`h-full rounded-full transition-all duration-300 ${
                          vehicle.engine >= 900 ? 'bg-green-500' :
                          vehicle.engine >= 700 ? 'bg-yellow-500' :
                          vehicle.engine >= 500 ? 'bg-orange-500' : 'bg-red-500'
                        }`}
                        style={{ width: `${vehicle.engine / 10}%` }}
                      />
                    </div>
                  </div>

                  {/* Additional Stats */}
                  <div className="flex justify-between items-center text-xs text-gray-400 mb-4">
                    <span>Distance: {vehicle.drivingdistance?.toLocaleString() || 0} km</span>
                    <span className={getDamageColor(vehicle.damage.engine + vehicle.damage.body)}>
                      Damage: {vehicle.damage.engine + vehicle.damage.body}%
                    </span>
                  </div>

                  {/* Action Button */}
                  <button 
                    onClick={() => handleSpawnVehicle(vehicle.id)}
                    className={`w-full py-2 rounded-lg font-medium text-sm transition-all duration-200 ${
                      garageInfo.type === 'impound' && vehicle.impoundPrice > 0
                        ? 'bg-yellow-600 hover:bg-yellow-700 text-white'
                        : 'bg-blue-600 hover:bg-blue-700 text-white'
                    }`}
                  >
                    {garageInfo.type === 'impound' 
                      ? (vehicle.impoundPrice > 0 ? `Retrieve ($${vehicle.impoundPrice})` : 'Retrieve Vehicle')
                      : 'Spawn Vehicle'
                    }
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Preview Modal */}
      {isPreviewActive && selectedVehicle && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-black bg-opacity-80" onClick={stopPreview} />
          <div className="relative z-10 bg-gray-800 rounded-lg border border-gray-700 p-6 max-w-md w-full">
            <div className="text-center">
              <div className="w-12 h-12 bg-blue-600 rounded-lg mx-auto mb-4 flex items-center justify-center">
                <svg className="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                </svg>
              </div>
              <h3 className="text-lg font-bold text-white mb-2">Previewing Vehicle</h3>
              <p className="text-gray-300 mb-1">{selectedVehicle.name}</p>
              <p className="text-sm text-gray-400 mb-6">Plate: {selectedVehicle.plate}</p>
              
              <div className="flex space-x-3">
                <button 
                  onClick={stopPreview}
                  className="flex-1 py-2 bg-gray-700 hover:bg-gray-600 text-white font-medium rounded-lg transition-colors duration-200"
                >
                  Stop Preview
                </button>
                <button 
                  onClick={() => {
                    stopPreview();
                    handleSpawnVehicle(selectedVehicle.id);
                  }}
                  className={`flex-1 py-2 font-medium rounded-lg transition-colors duration-200 ${
                    garageInfo.type === 'impound' && selectedVehicle.impoundPrice > 0
                      ? 'bg-yellow-600 hover:bg-yellow-700 text-white'
                      : 'bg-blue-600 hover:bg-blue-700 text-white'
                  }`}
                >
                  Spawn Now
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default GarageSystem;