import React, { useState, useEffect } from "react";
import "./App.css";

// Mock data for testing
const mockVehicles = [
  {
    id: 1,
    plate: "ABC123",
    vehicle: "adder",
    name: "Truffade Adder",
    brand: "Truffade",
    model: "Adder",
    category: "super",
    fuel: 85,
    engine: 950.5,
    body: 980.2,
    garage: "legion_garage",
    state: 1,
    drivingdistance: 15420,
    damage: { engine: 5, body: 2 },
    image: "https://images.unsplash.com/photo-1611898684848-0a9b2fbf530d?crop=entropy&cs=srgb&fm=jpg&ixid=M3w3NDk1ODB8MHwxfHNlYXJjaHwyfHxsdXh1cnklMjBzcG9ydHMlMjBjYXJzfGVufDB8fHxibHVlfDE3NTUzODE0NTF8MA&ixlib=rb-4.1.0&q=85"
  },
  {
    id: 2,
    plate: "XYZ789",
    vehicle: "zentorno",
    name: "Pegassi Zentorno",
    brand: "Pegassi",
    model: "Zentorno",
    category: "super",
    fuel: 92,
    engine: 1000.0,
    body: 1000.0,
    garage: "legion_garage",
    state: 1,
    drivingdistance: 8750,
    damage: { engine: 0, body: 0 },
    image: "https://images.unsplash.com/photo-1574174766756-eea16fad8d08?crop=entropy&cs=srgb&fm=jpg&ixid=M3w3NDk1ODB8MHwxfHNlYXJjaHwzfHxsdXh1cnklMjBzcG9ydHMlMjBjYXJzfGVufDB8fHxibHVlfDE3NTUzODE0NTF8MA&ixlib=rb-4.1.0&q=85"
  },
  {
    id: 3,
    plate: "GTA001",
    vehicle: "insurgent",
    name: "HVY Insurgent",
    brand: "HVY",
    model: "Insurgent",
    category: "off-road",
    fuel: 78,
    engine: 800.3,
    body: 750.8,
    garage: "sandy_garage",
    state: 1,
    drivingdistance: 23150,
    damage: { engine: 20, body: 25 },
    image: "https://images.unsplash.com/photo-1576933765009-9f57f43910aa?crop=entropy&cs=srgb&fm=jpg&ixid=M3w3NDk1ODB8MHwxfHNlYXJjaHw0fHxsdXh1cnklMjBzcG9ydHMlMjBjYXJzfGVufDB8fHxibHVlfDE3NTUzODE0NTF8MA&ixlib=rb-4.1.0&q=85"
  },
  {
    id: 4,
    plate: "FAST99",
    vehicle: "t20",
    name: "Progen T20",
    brand: "Progen",
    model: "T20",
    category: "super",
    fuel: 95,
    engine: 985.2,
    body: 990.1,
    garage: "legion_garage",
    state: 1,
    drivingdistance: 5280,
    damage: { engine: 1, body: 1 },
    image: "https://images.pexels.com/photos/7544433/pexels-photo-7544433.jpeg"
  },
  {
    id: 5,
    plate: "SPEED1",
    vehicle: "entityxf",
    name: "Overflod Entity XF",
    brand: "Overflod",
    model: "Entity XF",
    category: "super",
    fuel: 88,
    engine: 920.7,
    body: 945.3,
    garage: "paleto_garage",
    state: 1,
    drivingdistance: 12840,
    damage: { engine: 8, body: 5 },
    image: "https://images.unsplash.com/photo-1706474983456-75bea94eac29?crop=entropy&cs=srgb&fm=jpg&ixid=M3w3NTY2NzZ8MHwxfHNlYXJjaHwyfHxtb2Rlcm4lMjB2ZWhpY2xlc3xlbnwwfHx8Ymx1ZXwxNzU1MzgxNDU2fDA&ixlib=rb-4.1.0&q=85"
  }
];

const mockGarageInfo = {
  name: "Legion Square Garage",
  type: "public",
  maxSlots: 10,
  currentSlots: 5,
  price: 100
};

const vehicleCategories = {
  'super': 'Super Cars',
  'sports': 'Sports Cars',
  'off-road': 'Off-Road',
  'sedans': 'Sedans',
  'coupes': 'Coupes',
  'muscle': 'Muscle Cars'
};

const GarageSystem = () => {
  const [isOpen, setIsOpen] = useState(true);
  const [vehicles, setVehicles] = useState(mockVehicles);
  const [filteredVehicles, setFilteredVehicles] = useState(mockVehicles);
  const [selectedVehicle, setSelectedVehicle] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [isPreviewActive, setIsPreviewActive] = useState(false);
  const [garageInfo, setGarageInfo] = useState(mockGarageInfo);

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
      alert(`Spawning ${vehicle.name} (${vehicle.plate})`);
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
    if (value >= 90) return 'text-emerald-400';
    if (value >= 70) return 'text-yellow-400';
    if (value >= 50) return 'text-orange-400';
    return 'text-red-400';
  };

  const getDamageColor = (damage) => {
    if (damage <= 10) return 'text-emerald-400';
    if (damage <= 25) return 'text-yellow-400';
    if (damage <= 50) return 'text-orange-400';
    return 'text-red-400';
  };

  if (!isOpen) {
    return (
      <div className="min-h-screen bg-gray-900 flex items-center justify-center">
        <button 
          onClick={() => setIsOpen(true)}
          className="px-8 py-4 bg-blue-600 hover:bg-blue-700 text-white rounded-xl font-medium transition-all duration-200"
        >
          Open Garage System
        </button>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-blue-900/20 to-slate-900 text-white overflow-hidden">
      {/* Background Pattern */}
      <div className="fixed inset-0 opacity-5">
        <div className="absolute inset-0" style={{
          backgroundImage: `url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%23ffffff' fill-opacity='0.1'%3E%3Ccircle cx='30' cy='30' r='2'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")`
        }} />
      </div>

      {/* Main Container */}
      <div className="relative z-10 min-h-screen backdrop-blur-3xl bg-black/20">
        {/* Header */}
        <div className="border-b border-white/10 backdrop-blur-xl bg-white/5">
          <div className="max-w-7xl mx-auto px-6 py-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center space-x-4">
                <div className="w-10 h-10 rounded-2xl bg-gradient-to-r from-blue-500 to-purple-600 flex items-center justify-center">
                  <svg className="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                  </svg>
                </div>
                <div>
                  <h1 className="text-2xl font-bold bg-gradient-to-r from-white to-gray-300 bg-clip-text text-transparent">
                    {garageInfo.name}
                  </h1>
                  <p className="text-sm text-gray-400">
                    {garageInfo.currentSlots}/{garageInfo.maxSlots} vehicles • {garageInfo.type}
                  </p>
                </div>
              </div>
              <button 
                onClick={closeGarage}
                className="w-10 h-10 rounded-xl bg-white/10 hover:bg-white/20 backdrop-blur-sm transition-all duration-200 flex items-center justify-center border border-white/10"
              >
                <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
          </div>
        </div>

        {/* Search and Filter Bar */}
        <div className="sticky top-0 z-20 border-b border-white/10 backdrop-blur-xl bg-white/5">
          <div className="max-w-7xl mx-auto px-6 py-4">
            <div className="flex flex-col sm:flex-row gap-4">
              {/* Search */}
              <div className="relative flex-1">
                <svg className="absolute left-4 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
                </svg>
                <input
                  type="text"
                  placeholder="Search vehicles..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="w-full pl-12 pr-4 py-3 rounded-2xl bg-white/10 backdrop-blur-sm border border-white/10 text-white placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-blue-500/50 focus:border-blue-500/50 transition-all duration-200"
                />
              </div>
              
              {/* Category Filter */}
              <select
                value={selectedCategory}
                onChange={(e) => setSelectedCategory(e.target.value)}
                className="px-4 py-3 rounded-2xl bg-white/10 backdrop-blur-sm border border-white/10 text-white focus:outline-none focus:ring-2 focus:ring-blue-500/50 focus:border-blue-500/50 transition-all duration-200 min-w-[160px]"
              >
                <option value="all" className="bg-gray-800">All Categories</option>
                {Object.entries(vehicleCategories).map(([key, value]) => (
                  <option key={key} value={key} className="bg-gray-800">{value}</option>
                ))}
              </select>
            </div>
          </div>
        </div>

        {/* Vehicle Grid */}
        <div className="max-w-7xl mx-auto px-6 py-6">
          {filteredVehicles.length === 0 ? (
            <div className="text-center py-20">
              <div className="w-20 h-20 rounded-full bg-white/10 backdrop-blur-sm mx-auto mb-4 flex items-center justify-center">
                <svg className="w-10 h-10 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                </svg>
              </div>
              <h3 className="text-xl font-medium text-gray-300 mb-2">No Vehicles Found</h3>
              <p className="text-gray-400">Try adjusting your search or filter criteria</p>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
              {filteredVehicles.map((vehicle) => (
                <div key={vehicle.id} className="group">
                  <div className="rounded-3xl bg-white/5 backdrop-blur-xl border border-white/10 overflow-hidden hover:bg-white/10 hover:border-white/20 transition-all duration-300 hover:scale-[1.02] hover:shadow-2xl hover:shadow-blue-500/10">
                    {/* Vehicle Image */}
                    <div className="relative h-48 overflow-hidden">
                      <img 
                        src={vehicle.image} 
                        alt={vehicle.name}
                        className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-transparent to-transparent" />
                      
                      {/* Category Badge */}
                      <div className="absolute top-4 left-4">
                        <span className="px-3 py-1 rounded-full text-xs font-medium bg-black/40 backdrop-blur-sm text-white border border-white/20">
                          {vehicleCategories[vehicle.category] || vehicle.category}
                        </span>
                      </div>

                      {/* Plate */}
                      <div className="absolute top-4 right-4">
                        <span className="px-3 py-1 rounded-lg text-xs font-mono font-bold bg-yellow-500/20 text-yellow-300 border border-yellow-500/30 backdrop-blur-sm">
                          {vehicle.plate}
                        </span>
                      </div>

                      {/* Preview Button */}
                      <button 
                        onClick={() => handlePreviewVehicle(vehicle)}
                        className="absolute bottom-4 right-4 w-10 h-10 rounded-full bg-black/40 backdrop-blur-sm border border-white/20 flex items-center justify-center text-white hover:bg-white/20 transition-all duration-200"
                      >
                        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                        </svg>
                      </button>
                    </div>

                    {/* Vehicle Info */}
                    <div className="p-6">
                      <div className="mb-4">
                        <h3 className="text-lg font-bold text-white mb-1">{vehicle.name}</h3>
                        <p className="text-sm text-gray-400">{vehicle.brand}</p>
                      </div>

                      {/* Stats Grid */}
                      <div className="grid grid-cols-2 gap-4 mb-4">
                        <div className="space-y-2">
                          <div className="flex justify-between items-center">
                            <span className="text-xs text-gray-400">Fuel</span>
                            <span className={`text-xs font-medium ${getConditionColor(vehicle.fuel)}`}>
                              {vehicle.fuel}%
                            </span>
                          </div>
                          <div className="w-full h-2 rounded-full bg-white/10">
                            <div 
                              className={`h-full rounded-full transition-all duration-300 ${
                                vehicle.fuel >= 90 ? 'bg-emerald-400' :
                                vehicle.fuel >= 70 ? 'bg-yellow-400' :
                                vehicle.fuel >= 50 ? 'bg-orange-400' : 'bg-red-400'
                              }`}
                              style={{ width: `${vehicle.fuel}%` }}
                            />
                          </div>
                        </div>

                        <div className="space-y-2">
                          <div className="flex justify-between items-center">
                            <span className="text-xs text-gray-400">Engine</span>
                            <span className={`text-xs font-medium ${getConditionColor(vehicle.engine / 10)}`}>
                              {Math.round(vehicle.engine / 10)}%
                            </span>
                          </div>
                          <div className="w-full h-2 rounded-full bg-white/10">
                            <div 
                              className={`h-full rounded-full transition-all duration-300 ${
                                vehicle.engine >= 900 ? 'bg-emerald-400' :
                                vehicle.engine >= 700 ? 'bg-yellow-400' :
                                vehicle.engine >= 500 ? 'bg-orange-400' : 'bg-red-400'
                              }`}
                              style={{ width: `${vehicle.engine / 10}%` }}
                            />
                          </div>
                        </div>
                      </div>

                      {/* Additional Stats */}
                      <div className="flex justify-between items-center text-xs text-gray-400 mb-4">
                        <span>Distance: {vehicle.drivingdistance?.toLocaleString() || 0} km</span>
                        <span className={getDamageColor(vehicle.damage.engine + vehicle.damage.body)}>
                          Damage: {vehicle.damage.engine + vehicle.damage.body}%
                        </span>
                      </div>

                      {/* Spawn Button */}
                      <button 
                        onClick={() => handleSpawnVehicle(vehicle.id)}
                        className="w-full py-3 rounded-2xl bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white font-medium transition-all duration-200 hover:scale-[1.02] active:scale-[0.98] flex items-center justify-center space-x-2"
                      >
                        <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8" />
                        </svg>
                        <span>Spawn Vehicle</span>
                      </button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Preview Modal */}
        {isPreviewActive && selectedVehicle && (
          <div className="fixed inset-0 z-50 flex items-center justify-center">
            <div className="absolute inset-0 bg-black/80 backdrop-blur-sm" onClick={stopPreview} />
            <div className="relative z-10 bg-white/10 backdrop-blur-xl rounded-3xl border border-white/20 p-8 max-w-md w-full mx-4">
              <div className="text-center">
                <div className="w-16 h-16 rounded-full bg-gradient-to-r from-blue-500 to-purple-600 mx-auto mb-4 flex items-center justify-center">
                  <svg className="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                  </svg>
                </div>
                <h3 className="text-xl font-bold text-white mb-2">Previewing Vehicle</h3>
                <p className="text-gray-300 mb-2">{selectedVehicle.name}</p>
                <p className="text-sm text-gray-400 mb-6">Plate: {selectedVehicle.plate}</p>
                <div className="flex space-x-3">
                  <button 
                    onClick={stopPreview}
                    className="flex-1 py-3 rounded-xl bg-white/10 hover:bg-white/20 text-white font-medium transition-all duration-200 border border-white/10"
                  >
                    Stop Preview
                  </button>
                  <button 
                    onClick={() => {
                      stopPreview();
                      handleSpawnVehicle(selectedVehicle.id);
                    }}
                    className="flex-1 py-3 rounded-xl bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white font-medium transition-all duration-200"
                  >
                    Spawn Now
                  </button>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default GarageSystem;