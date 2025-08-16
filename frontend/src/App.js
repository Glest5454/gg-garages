import React, { useState, useEffect } from "react";
import "./App.css";

// Enhanced mock data with advanced features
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
    lastUsed: Date.now() - 3600000,
    statistics: {
      totalDistance: 45280,
      totalUsage: 156,
      avgFuel: 78,
      repairs: 3
    },
    sharing: {
      enabled: false,
      sharedWith: [],
      owner: "ABC12345"
    },
    modifications: {
      engine: 2,
      brakes: 1,
      transmission: 1,
      turbo: false
    }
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
    lastUsed: Date.now() - 7200000,
    statistics: {
      totalDistance: 23450,
      totalUsage: 89,
      avgFuel: 85,
      repairs: 1
    },
    sharing: {
      enabled: true,
      sharedWith: ["DEF67890"],
      owner: "ABC12345"
    },
    modifications: {
      engine: 3,
      brakes: 2,
      transmission: 2,
      turbo: true
    }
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
    impoundReason: "Street Racing",
    impoundOfficer: "Officer J. Smith",
    transferStatus: null,
    lastUsed: Date.now() - 86400000,
    statistics: {
      totalDistance: 67890,
      totalUsage: 234,
      avgFuel: 65,
      repairs: 8
    },
    sharing: {
      enabled: false,
      sharedWith: [],
      owner: "GHI34567"
    }
  },
  {
    id: 4,
    plate: "BOAT01",
    vehicle: "seashark",
    name: "Seashark",
    brand: "Speedophile",
    model: "Seashark",
    category: "boats",
    fuel: 78,
    engine: 850.2,
    body: 920.1,
    garage: "boat_garage",
    state: 1,
    drivingdistance: 12480,
    damage: { engine: 15, body: 8 },
    lastUsed: Date.now() - 1800000,
    statistics: {
      totalDistance: 34670,
      totalUsage: 78,
      avgFuel: 72,
      repairs: 2
    },
    sharing: {
      enabled: true,
      sharedWith: ["JKL78901"],
      owner: "ABC12345"
    }
  },
  {
    id: 5,
    plate: "HELI01",
    vehicle: "maverick",
    name: "Maverick",
    brand: "Maibatsu",
    model: "Maverick",
    category: "helicopters",
    fuel: 68,
    engine: 920.7,
    body: 945.3,
    garage: "airport_garage",
    state: 1,
    drivingdistance: 8540,
    damage: { engine: 8, body: 5 },
    lastUsed: Date.now() - 5400000,
    statistics: {
      totalDistance: 78340,
      totalUsage: 45,
      avgFuel: 75,
      repairs: 1
    },
    transferStatus: {
      from: "airport_garage",
      to: "sandy_garage",
      eta: Date.now() + 1800000,
      cost: 100
    }
  }
];

const mockGarageTypes = {
  'police_garage': { 
    name: "Police Department Garage", 
    type: "job", 
    job: "police", 
    maxSlots: 25, 
    currentSlots: 1, 
    price: 0,
    features: ['spawn', 'store', 'preview', 'statistics']
  },
  'ambulance_garage': { 
    name: "Medical Center Garage", 
    type: "job", 
    job: "ambulance", 
    maxSlots: 20, 
    currentSlots: 1, 
    price: 0,
    features: ['spawn', 'store', 'preview', 'sharing']
  },
  'police_impound': { 
    name: "Police Impound Lot", 
    type: "impound", 
    maxSlots: 100, 
    currentSlots: 1, 
    price: 500,
    features: ['retrieve', 'preview', 'information']
  },
  'boat_garage': { 
    name: "Marina Boat Garage", 
    type: "public", 
    maxSlots: 20, 
    currentSlots: 1, 
    price: 200,
    features: ['spawn', 'store', 'preview', 'transfer', 'sharing']
  },
  'airport_garage': { 
    name: "Airport Hangar", 
    type: "public", 
    maxSlots: 15, 
    currentSlots: 1, 
    price: 500,
    features: ['spawn', 'store', 'preview', 'transfer']
  }
};

const vehicleCategories = {
  'emergency': 'Emergency',
  'super': 'Super Cars',
  'boats': 'Boats',
  'helicopters': 'Helicopters',
  'sports': 'Sports Cars',
  'utility': 'Utility'
};

const AdvancedGarageSystem = () => {
  const [isOpen, setIsOpen] = useState(false);
  const [currentGarageType, setCurrentGarageType] = useState('police_garage');
  const [vehicles, setVehicles] = useState([]);
  const [filteredVehicles, setFilteredVehicles] = useState([]);
  const [selectedVehicle, setSelectedVehicle] = useState(null);
  const [activeTab, setActiveTab] = useState('vehicles'); // vehicles, statistics, management
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [sortBy, setSortBy] = useState('name');
  const [isPreviewActive, setIsPreviewActive] = useState(false);
  const [garageInfo, setGarageInfo] = useState(null);
  const [transferModal, setTransferModal] = useState(false);
  const [shareModal, setShareModal] = useState(false);

  // Filter vehicles by garage type
  useEffect(() => {
    const garageVehicles = mockVehicles.filter(vehicle => {
      if (currentGarageType === 'police_impound') {
        return vehicle.state === 2;
      }
      return vehicle.garage === currentGarageType;
    });
    
    setVehicles(garageVehicles);
    setGarageInfo(mockGarageTypes[currentGarageType]);
  }, [currentGarageType]);

  // Enhanced filtering and sorting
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

    // Sort vehicles
    filtered = filtered.sort((a, b) => {
      switch(sortBy) {
        case 'name':
          return a.name.localeCompare(b.name);
        case 'lastUsed':
          return (b.lastUsed || 0) - (a.lastUsed || 0);
        case 'fuel':
          return b.fuel - a.fuel;
        case 'damage':
          return (a.damage.engine + a.damage.body) - (b.damage.engine + b.damage.body);
        default:
          return 0;
      }
    });
    
    setFilteredVehicles(filtered);
  }, [searchTerm, selectedCategory, vehicles, sortBy]);

  const handleAction = (vehicle, action) => {
    switch(action) {
      case 'spawn':
      case 'retrieve':
        if (garageInfo.type === 'impound' && vehicle.impoundPrice > 0) {
          alert(`Vehicle retrieved from impound for $${vehicle.impoundPrice}\n${action === 'spawn' ? 'Spawning' : 'Retrieving'}: ${vehicle.name} (${vehicle.plate})`);
        } else {
          alert(`${action === 'spawn' ? 'Spawning' : 'Retrieving'} ${vehicle.name} (${vehicle.plate})`);
        }
        break;
      case 'transfer':
        setSelectedVehicle(vehicle);
        setTransferModal(true);
        break;
      case 'share':
        setSelectedVehicle(vehicle);
        setShareModal(true);
        break;
    }
  };

  const handlePreviewVehicle = (vehicle) => {
    setSelectedVehicle(vehicle);
    setIsPreviewActive(true);
  };

  const stopPreview = () => {
    setIsPreviewActive(false);
    setSelectedVehicle(null);
  };

  const closeGarage = () => {
    setIsOpen(false);
    stopPreview();
  };

  const openGarage = () => {
    setIsOpen(true);
  };

  const getConditionColor = (value) => {
    if (value >= 90) return 'text-green-400';
    if (value >= 70) return 'text-yellow-400';
    if (value >= 50) return 'text-orange-400';
    return 'text-red-400';
  };

  const formatTime = (timestamp) => {
    if (!timestamp) return 'Never';
    const now = Date.now();
    const diff = now - timestamp;
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(minutes / 60);
    const days = Math.floor(hours / 24);

    if (days > 0) return `${days}d ago`;
    if (hours > 0) return `${hours}h ago`;
    if (minutes > 0) return `${minutes}m ago`;
    return 'Just now';
  };

  const getGarageIcon = (type) => {
    const icons = {
      'job': '👮',
      'impound': '🔒',
      'public': '🏢',
      'gang': '💀',
      'private': '🏠'
    };
    return icons[type] || '🚗';
  };

  // Start Screen
  if (!isOpen) {
    return (
      <div className="min-h-screen bg-gray-900 flex items-center justify-center p-4">
        <div className="text-center max-w-4xl">
          <h1 className="text-4xl font-bold text-white mb-4">🚗 Advanced Garage System</h1>
          <p className="text-gray-400 mb-8">Professional FiveM garage management with advanced features</p>
          
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 mb-8">
            {Object.entries(mockGarageTypes).map(([key, garage]) => (
              <div key={key} 
                   onClick={() => {
                     setCurrentGarageType(key);
                     openGarage();
                   }}
                   className="bg-gray-800 hover:bg-gray-700 border border-gray-600 rounded-lg p-6 cursor-pointer transition-all duration-200 hover:scale-105">
                <div className="text-2xl mb-2">{getGarageIcon(garage.type)}</div>
                <h3 className="text-lg font-semibold text-white mb-2">{garage.name}</h3>
                <p className="text-sm text-gray-400 mb-3">{garage.currentSlots}/{garage.maxSlots} vehicles</p>
                <div className="flex flex-wrap gap-1">
                  {garage.features?.map(feature => (
                    <span key={feature} className="px-2 py-1 bg-blue-600 text-xs text-white rounded">
                      {feature}
                    </span>
                  ))}
                </div>
              </div>
            ))}
          </div>
          
          <div className="text-sm text-gray-500">
            <p>✨ Features: Vehicle Transfer • Sharing System • Advanced Statistics • Multi-Type Support</p>
          </div>
        </div>
      </div>
    );
  }

  if (!garageInfo) return null;

  return (
    <>
      {/* Backdrop */}
      <div className="fixed inset-0 bg-black bg-opacity-50 backdrop-blur-sm z-40" onClick={closeGarage}></div>
      
      {/* Main Container */}
      <div className="garage-container">
        <div className="bg-gray-800 rounded-t-2xl border-b border-gray-700">
          {/* Header */}
          <div className="px-6 py-4 border-b border-gray-700">
            <div className="flex items-center justify-between">
              <div className="flex items-center space-x-4">
                <div className="text-2xl">{getGarageIcon(garageInfo.type)}</div>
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
              <div className="flex items-center space-x-2">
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
                  ✕
                </button>
              </div>
            </div>
          </div>

          {/* Tabs */}
          <div className="px-6 py-2">
            <div className="flex space-x-4">
              {['vehicles', 'statistics', 'management'].map(tab => (
                <button
                  key={tab}
                  onClick={() => setActiveTab(tab)}
                  className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors ${
                    activeTab === tab 
                      ? 'bg-blue-600 text-white' 
                      : 'text-gray-400 hover:text-white hover:bg-gray-700'
                  }`}
                >
                  {tab.charAt(0).toUpperCase() + tab.slice(1)}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Content Area */}
        <div className="flex-1 overflow-hidden">
          {activeTab === 'vehicles' && (
            <>
              {/* Search and Filter */}
              <div className="bg-gray-800 border-b border-gray-700 px-6 py-4">
                <div className="flex flex-col sm:flex-row gap-3">
                  <div className="flex-1">
                    <input
                      type="text"
                      placeholder="Search vehicles..."
                      value={searchTerm}
                      onChange={(e) => setSearchTerm(e.target.value)}
                      className="w-full px-4 py-2 bg-gray-700 border border-gray-600 rounded-lg text-white placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm"
                    />
                  </div>
                  <select
                    value={selectedCategory}
                    onChange={(e) => setSelectedCategory(e.target.value)}
                    className="px-3 py-2 bg-gray-700 border border-gray-600 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm min-w-[120px]"
                  >
                    <option value="all">All Types</option>
                    {Object.entries(vehicleCategories).map(([key, value]) => (
                      <option key={key} value={key}>{value}</option>
                    ))}
                  </select>
                  <select
                    value={sortBy}
                    onChange={(e) => setSortBy(e.target.value)}
                    className="px-3 py-2 bg-gray-700 border border-gray-600 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-blue-500 text-sm min-w-[120px]"
                  >
                    <option value="name">Sort by Name</option>
                    <option value="lastUsed">Sort by Last Used</option>
                    <option value="fuel">Sort by Fuel</option>
                    <option value="damage">Sort by Condition</option>
                  </select>
                </div>
              </div>

              {/* Vehicle Grid */}
              <div className="flex-1 overflow-y-auto p-6">
                {filteredVehicles.length === 0 ? (
                  <div className="text-center py-12">
                    <div className="text-4xl mb-4">🚗</div>
                    <h3 className="text-lg font-medium text-gray-300 mb-2">No Vehicles Found</h3>
                    <p className="text-gray-400 text-sm">Try adjusting your search or filter criteria</p>
                  </div>
                ) : (
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {filteredVehicles.map((vehicle) => (
                      <div key={vehicle.id} className="bg-gray-700 rounded-lg border border-gray-600 hover:border-gray-500 transition-all duration-200 p-4">
                        {/* Vehicle Header */}
                        <div className="flex justify-between items-start mb-3">
                          <div className="flex-1">
                            <div className="flex items-center gap-2 mb-1">
                              <h3 className="font-bold text-white text-sm">{vehicle.name}</h3>
                              <span className="px-2 py-1 bg-yellow-600 text-yellow-100 text-xs font-mono font-bold rounded">
                                {vehicle.plate}
                              </span>
                            </div>
                            <p className="text-xs text-gray-400">{vehicle.brand} • Last used: {formatTime(vehicle.lastUsed)}</p>
                          </div>
                          <button 
                            onClick={() => handlePreviewVehicle(vehicle)}
                            className="w-8 h-8 bg-gray-600 hover:bg-gray-500 rounded-full flex items-center justify-center text-white transition-colors"
                          >
                            👁
                          </button>
                        </div>

                        {/* Transfer Status */}
                        {vehicle.transferStatus && (
                          <div className="mb-3 p-2 bg-blue-900 bg-opacity-30 rounded border border-blue-800">
                            <div className="text-xs text-blue-300">
                              🚚 Transferring to {vehicle.transferStatus.to} • ETA: {formatTime(vehicle.transferStatus.eta)}
                            </div>
                          </div>
                        )}

                        {/* Impound Info */}
                        {garageInfo.type === 'impound' && vehicle.impoundTime && (
                          <div className="mb-3 p-2 bg-red-900 bg-opacity-30 rounded border border-red-800">
                            <div className="text-xs text-red-300 space-y-1">
                              <div><span className="font-medium">Reason:</span> {vehicle.impoundReason}</div>
                              <div><span className="font-medium">Officer:</span> {vehicle.impoundOfficer}</div>
                              {vehicle.impoundPrice > 0 && (
                                <div><span className="font-medium">Fee:</span> ${vehicle.impoundPrice}</div>
                              )}
                            </div>
                          </div>
                        )}

                        {/* Sharing Status */}
                        {vehicle.sharing?.enabled && (
                          <div className="mb-3 p-2 bg-green-900 bg-opacity-30 rounded border border-green-800">
                            <div className="text-xs text-green-300">
                              🤝 Shared with {vehicle.sharing.sharedWith.length} player(s)
                            </div>
                          </div>
                        )}

                        {/* Stats */}
                        <div className="grid grid-cols-2 gap-3 mb-3">
                          <div>
                            <div className="flex justify-between items-center text-xs mb-1">
                              <span className="text-gray-400">Fuel</span>
                              <span className={getConditionColor(vehicle.fuel)}>{vehicle.fuel}%</span>
                            </div>
                            <div className="w-full h-1.5 bg-gray-600 rounded-full">
                              <div 
                                className={`h-full rounded-full transition-all duration-300 ${
                                  vehicle.fuel >= 90 ? 'bg-green-500' :
                                  vehicle.fuel >= 70 ? 'bg-yellow-500' :
                                  vehicle.fuel >= 50 ? 'bg-orange-500' : 'bg-red-500'
                                }`}
                                style={{ width: `${vehicle.fuel}%` }}
                              />
                            </div>
                          </div>

                          <div>
                            <div className="flex justify-between items-center text-xs mb-1">
                              <span className="text-gray-400">Engine</span>
                              <span className={getConditionColor(vehicle.engine / 10)}>{Math.round(vehicle.engine / 10)}%</span>
                            </div>
                            <div className="w-full h-1.5 bg-gray-600 rounded-full">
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
                        </div>

                        {/* Action Buttons */}
                        <div className="flex gap-2">
                          <button 
                            onClick={() => handleAction(vehicle, garageInfo.type === 'impound' ? 'retrieve' : 'spawn')}
                            className={`flex-1 py-2 rounded-lg font-medium text-xs transition-colors ${
                              garageInfo.type === 'impound' && vehicle.impoundPrice > 0
                                ? 'bg-yellow-600 hover:bg-yellow-700 text-white'
                                : 'bg-blue-600 hover:bg-blue-700 text-white'
                            }`}
                          >
                            {garageInfo.type === 'impound' 
                              ? (vehicle.impoundPrice > 0 ? `Retrieve ($${vehicle.impoundPrice})` : 'Retrieve')
                              : 'Spawn'
                            }
                          </button>
                          
                          {garageInfo.features?.includes('transfer') && (
                            <button 
                              onClick={() => handleAction(vehicle, 'transfer')}
                              className="px-3 py-2 bg-purple-600 hover:bg-purple-700 text-white rounded-lg font-medium text-xs transition-colors"
                            >
                              🚚
                            </button>
                          )}
                          
                          {garageInfo.features?.includes('sharing') && (
                            <button 
                              onClick={() => handleAction(vehicle, 'share')}
                              className="px-3 py-2 bg-green-600 hover:bg-green-700 text-white rounded-lg font-medium text-xs transition-colors"
                            >
                              🤝
                            </button>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </>
          )}

          {activeTab === 'statistics' && (
            <div className="p-6">
              <div className="text-center py-12">
                <div className="text-4xl mb-4">📊</div>
                <h3 className="text-lg font-medium text-gray-300 mb-2">Vehicle Statistics</h3>
                <p className="text-gray-400 text-sm">Advanced statistics and analytics coming soon...</p>
              </div>
            </div>
          )}

          {activeTab === 'management' && (
            <div className="p-6">
              <div className="text-center py-12">
                <div className="text-4xl mb-4">⚙️</div>
                <h3 className="text-lg font-medium text-gray-300 mb-2">Garage Management</h3>
                <p className="text-gray-400 text-sm">Garage management tools coming soon...</p>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Preview Modal */}
      {isPreviewActive && selectedVehicle && (
        <div className="fixed inset-0 z-60 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-black bg-opacity-80" onClick={stopPreview} />
          <div className="relative z-10 bg-gray-800 rounded-lg border border-gray-700 p-6 max-w-md w-full">
            <div className="text-center">
              <div className="text-3xl mb-4">👁</div>
              <h3 className="text-lg font-bold text-white mb-2">Previewing Vehicle</h3>
              <p className="text-gray-300 mb-1">{selectedVehicle.name}</p>
              <p className="text-sm text-gray-400 mb-6">Plate: {selectedVehicle.plate}</p>
              
              <div className="flex space-x-3">
                <button 
                  onClick={stopPreview}
                  className="flex-1 py-2 bg-gray-700 hover:bg-gray-600 text-white font-medium rounded-lg transition-colors"
                >
                  Stop Preview
                </button>
                <button 
                  onClick={() => {
                    stopPreview();
                    handleAction(selectedVehicle, garageInfo.type === 'impound' ? 'retrieve' : 'spawn');
                  }}
                  className={`flex-1 py-2 font-medium rounded-lg transition-colors ${
                    garageInfo.type === 'impound' && selectedVehicle.impoundPrice > 0
                      ? 'bg-yellow-600 hover:bg-yellow-700 text-white'
                      : 'bg-blue-600 hover:bg-blue-700 text-white'
                  }`}
                >
                  {garageInfo.type === 'impound' ? 'Retrieve Now' : 'Spawn Now'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </>
  );
};

export default AdvancedGarageSystem;