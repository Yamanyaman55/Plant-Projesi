import React, { useState, useEffect } from 'react';
import axios from 'axios';
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell, CartesianGrid, AreaChart, Area, PieChart, Pie, Legend } from 'recharts';
import { Activity, ShieldAlert, CheckCircle, Map, Cpu, Sparkles, TrendingUp, PieChart as PieChartIcon, AlertOctagon } from 'lucide-react';
import { MapContainer, TileLayer, Marker, Popup } from 'react-leaflet';
import { motion } from 'framer-motion';
import 'leaflet/dist/leaflet.css';
import L from 'leaflet';
import icon from 'leaflet/dist/images/marker-icon.png';
import iconShadow from 'leaflet/dist/images/marker-shadow.png';

let DefaultIcon = L.icon({
    iconUrl: icon,
    shadowUrl: iconShadow,
    iconSize: [25, 41],
    iconAnchor: [12, 41]
});
L.Marker.prototype.options.icon = DefaultIcon;

const COLORS = ['#8b5cf6', '#ec4899', '#06b6d4', '#10b981', '#f59e0b', '#3b82f6', '#f43f5e'];

const containerVariants = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: { staggerChildren: 0.1 }
  }
};

const itemVariants = {
  hidden: { y: 30, opacity: 0, scale: 0.95 },
  visible: {
    y: 0,
    opacity: 1,
    scale: 1,
    transition: { type: "spring", stiffness: 100, damping: 15 }
  }
};

function App() {
  const [stats, setStats] = useState({ total_scans: 0, diseases: [] });
  const [mapData, setMapData] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [statsResponse, mapResponse] = await Promise.all([
          axios.get('http://127.0.0.1:8000/stats'),
          axios.get('http://127.0.0.1:8000/map-data')
        ]);
        setStats(statsResponse.data);
        setMapData(mapResponse.data);
      } catch (error) {
        console.error('Error fetching data:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  const healthyCount = stats.diseases.find(d => d.name.toLowerCase().includes('sağlıklı'))?.count || 0;
  const riskCount = stats.total_scans - healthyCount;

  // Process mapData to generate Time Series Data
  const timeDataMap = {};
  mapData.forEach(scan => {
    const dateObj = new Date(scan.timestamp);
    const dateStr = dateObj.toLocaleDateString('tr-TR', { day: '2-digit', month: 'short' });
    if (!timeDataMap[dateStr]) timeDataMap[dateStr] = 0;
    timeDataMap[dateStr]++;
  });
  
  const timeSeriesData = Object.keys(timeDataMap).map(date => ({
    date,
    count: timeDataMap[date]
  })).sort((a, b) => new Date(a.date) - new Date(b.date));

  // Process for Pie Chart (Top 5 diseases)
  const pieData = [...stats.diseases].sort((a, b) => b.count - a.count).slice(0, 5);

  // Calculate Unique Diseased Fields
  const diseasedFields = new Set(
    mapData
      .filter(scan => scan.class_name && !scan.class_name.toLowerCase().includes('sağlıklı'))
      .map(scan => `${scan.latitude},${scan.longitude}`)
  ).size;

  return (
    <>
      <div className="mesh-bg"></div>
      <div className="min-h-screen text-slate-100 p-4 md:p-8 relative z-10">
        
        <motion.header 
          initial={{ y: -30, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ duration: 0.6, ease: "easeOut" }}
          className="mb-12 flex items-center justify-between"
        >
          <div>
            <div className="flex items-center gap-3">
              <div className="bg-gradient-to-tr from-violet-500 to-fuchsia-500 p-3 rounded-2xl shadow-[0_0_20px_rgba(139,92,246,0.4)]">
                <Sparkles size={32} className="text-white" />
              </div>
              <h1 className="text-5xl font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-violet-400 via-fuchsia-400 to-sky-400 drop-shadow-sm">
                AgroVision
              </h1>
            </div>
            <p className="text-slate-300 mt-3 font-semibold tracking-widest text-sm uppercase ml-16 opacity-80">Yeni Nesil Tarımsal İstihbarat</p>
          </div>
          <div className="hidden sm:flex items-center gap-3 bg-white/10 backdrop-blur-md px-5 py-2.5 rounded-full border border-white/20 shadow-lg">
            <div className="w-2.5 h-2.5 rounded-full bg-emerald-400 animate-pulse shadow-[0_0_10px_rgba(52,211,153,0.8)]"></div>
            <span className="text-sm font-bold tracking-wide text-slate-100">Bağlantı Aktif</span>
          </div>
        </motion.header>

        {loading ? (
          <div className="flex justify-center items-center h-64">
            <div className="relative">
              <div className="animate-spin rounded-full h-20 w-20 border-t-4 border-b-4 border-fuchsia-500"></div>
              <div className="absolute inset-0 flex items-center justify-center">
                <div className="h-10 w-10 bg-fuchsia-500/30 rounded-full blur-xl"></div>
              </div>
            </div>
          </div>
        ) : (
          <motion.main 
            variants={containerVariants}
            initial="hidden"
            animate="visible"
            className="max-w-[1500px] mx-auto space-y-10"
          >
            
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
              
              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] hover:-translate-y-2 transition-all duration-300 group">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-sky-300/80 text-sm uppercase tracking-widest font-black">Toplam İşlem</p>
                    <p className="text-5xl font-black mt-3 text-white drop-shadow-lg">{stats.total_scans}</p>
                  </div>
                  <div className="bg-gradient-to-br from-sky-400 to-indigo-500 p-4 rounded-2xl shadow-[0_10px_25px_rgba(14,165,233,0.4)] group-hover:scale-110 transition-transform duration-300">
                    <Activity size={32} className="text-white" />
                  </div>
                </div>
              </motion.div>

              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] hover:-translate-y-2 transition-all duration-300 group relative overflow-hidden">
                <div className="absolute top-0 right-0 w-32 h-32 bg-pink-500/10 blur-3xl rounded-full -mr-10 -mt-10"></div>
                <div className="flex items-center justify-between relative z-10">
                  <div>
                    <p className="text-pink-300/80 text-sm uppercase tracking-widest font-black">Risk Tespit</p>
                    <p className="text-5xl font-black mt-3 text-white drop-shadow-lg">{riskCount}</p>
                  </div>
                  <div className="bg-gradient-to-br from-pink-500 to-rose-600 p-4 rounded-2xl shadow-[0_10px_25px_rgba(236,72,153,0.4)] group-hover:scale-110 transition-transform duration-300">
                    <ShieldAlert size={32} className="text-white" />
                  </div>
                </div>
              </motion.div>

              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] hover:-translate-y-2 transition-all duration-300 group relative overflow-hidden">
                <div className="absolute top-0 right-0 w-32 h-32 bg-red-500/20 blur-3xl rounded-full -mr-10 -mt-10 animate-pulse"></div>
                <div className="absolute bottom-0 left-0 w-24 h-24 bg-orange-500/10 blur-2xl rounded-full -ml-8 -mb-8"></div>
                <div className="flex items-center justify-between relative z-10">
                  <div>
                    <p className="text-red-300/90 text-sm uppercase tracking-widest font-black">Hastalıklı Tarla</p>
                    <p className="text-5xl font-black mt-3 text-white drop-shadow-[0_0_15px_rgba(239,68,68,0.5)]">{diseasedFields}</p>
                  </div>
                  <div className="bg-gradient-to-br from-red-500 to-orange-600 p-4 rounded-2xl shadow-[0_10px_30px_rgba(239,68,68,0.6)] group-hover:scale-110 group-hover:rotate-12 transition-transform duration-300">
                    <AlertOctagon size={32} className="text-white" />
                  </div>
                </div>
              </motion.div>

              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] hover:-translate-y-2 transition-all duration-300 group">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-emerald-300/80 text-sm uppercase tracking-widest font-black">Sağlıklı Ekin</p>
                    <p className="text-5xl font-black mt-3 text-white drop-shadow-lg">{healthyCount}</p>
                  </div>
                  <div className="bg-gradient-to-br from-emerald-400 to-teal-600 p-4 rounded-2xl shadow-[0_10px_25px_rgba(16,185,129,0.4)] group-hover:scale-110 transition-transform duration-300">
                    <CheckCircle size={32} className="text-white" />
                  </div>
                </div>
              </motion.div>

            </div>

            {/* Satellite Map Component - HUGE & TOP */}
            <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] flex flex-col h-[600px] relative overflow-hidden col-span-1 lg:col-span-2">
              <div className="absolute -top-10 -right-10 w-64 h-64 bg-sky-500/10 blur-3xl rounded-full"></div>
              <div className="absolute -bottom-10 -left-10 w-64 h-64 bg-violet-500/10 blur-3xl rounded-full"></div>
              <h2 className="text-3xl font-bold mb-6 text-white flex items-center gap-4">
                <Map className="text-sky-400" size={36} /> Canlı Uydu Takip Radarı
              </h2>
              <div className="flex-1 w-full rounded-[1.5rem] overflow-hidden border border-white/10 relative z-10 shadow-2xl">
                <MapContainer center={[39.92077, 32.85411]} zoom={5} style={{ height: '100%', width: '100%' }}>
                  <TileLayer
                    url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}"
                    attribution='&copy; <a href="https://www.esri.com/">Esri</a>, i-cubed, USDA, AEX, GeoEye, Getmapping, Aerogrid, IGN, IGP, UPR-EGP, and the GIS User Community'
                  />
                  {/* Overlay for City Names and Borders */}
                  <TileLayer
                    url="https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}"
                  />
                  {mapData.map((marker) => (
                    <Marker key={marker.id} position={[marker.latitude, marker.longitude]}>
                      <Popup>
                        <div className="font-sans px-2 py-1">
                          <strong className="text-violet-600 block mb-1 text-base">{marker.class_name}</strong>
                          <span className="text-xs text-slate-500 font-medium">{new Date(marker.timestamp).toLocaleString('tr-TR')}</span>
                        </div>
                      </Popup>
                    </Marker>
                  ))}
                </MapContainer>
              </div>
            </motion.div>

            {/* Bottom 3 Charts */}
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
              
              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] flex flex-col relative overflow-hidden h-[450px]">
                <div className="absolute -bottom-10 -left-10 w-40 h-40 bg-violet-500/10 blur-3xl rounded-full"></div>
                <h2 className="text-2xl font-bold mb-8 text-white flex items-center gap-3">
                  <Activity className="text-violet-400" size={28} /> Hastalık Dağılım Grafiği
                </h2>
                <div className="flex-1 w-full mt-2 relative z-10">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart data={stats.diseases} margin={{ top: 10, right: 10, left: -20, bottom: 60 }}>
                      <defs>
                        {COLORS.map((color, index) => (
                          <linearGradient id={`colorUv-${index}`} x1="0" y1="0" x2="0" y2="1" key={index}>
                            <stop offset="0%" stopColor={color} stopOpacity={1}/>
                            <stop offset="100%" stopColor={color} stopOpacity={0.3}/>
                          </linearGradient>
                        ))}
                      </defs>
                      <CartesianGrid strokeDasharray="4 4" stroke="rgba(255,255,255,0.1)" vertical={false} />
                      <XAxis 
                        dataKey="name" 
                        stroke="#cbd5e1" 
                        tick={{ fill: '#cbd5e1', fontSize: 11, fontWeight: 500 }}
                        angle={-45}
                        textAnchor="end"
                        tickMargin={10}
                        axisLine={false}
                        tickLine={false}
                      />
                      <YAxis stroke="#cbd5e1" tick={{ fill: '#cbd5e1', fontSize: 13, fontWeight: 500 }} axisLine={false} tickLine={false} />
                      <Tooltip 
                        cursor={{ fill: 'rgba(255,255,255,0.05)' }}
                        contentStyle={{ backgroundColor: 'rgba(15, 23, 42, 0.8)', backdropFilter: 'blur(12px)', borderColor: 'rgba(255,255,255,0.2)', borderRadius: '16px', color: '#fff', boxShadow: '0 10px 25px rgba(0,0,0,0.3)' }}
                        itemStyle={{ color: '#fff', fontWeight: 'bold', fontSize: '16px' }}
                      />
                      <Bar dataKey="count" radius={[8, 8, 0, 0]} maxBarSize={45}>
                        {stats.diseases.map((entry, index) => (
                          <Cell key={`cell-${index}`} fill={`url(#colorUv-${index % COLORS.length})`} />
                        ))}
                      </Bar>
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              </motion.div>
              
              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] flex flex-col h-[450px] relative overflow-hidden">
                <div className="absolute -top-10 -left-10 w-40 h-40 bg-pink-500/10 blur-3xl rounded-full"></div>
                <h2 className="text-2xl font-bold mb-8 text-white flex items-center gap-3">
                  <PieChartIcon className="text-pink-400" size={28} /> En Çok Görülen 5 Hastalık
                </h2>
                <div className="flex-1 w-full relative z-10 flex items-center justify-center">
                  <ResponsiveContainer width="100%" height="100%">
                    <PieChart>
                      <Pie
                        data={pieData}
                        cx="50%"
                        cy="45%"
                        innerRadius={80}
                        outerRadius={120}
                        paddingAngle={5}
                        dataKey="count"
                        stroke="none"
                      >
                        {pieData.map((entry, index) => (
                          <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                        ))}
                      </Pie>
                      <Tooltip 
                        contentStyle={{ backgroundColor: 'rgba(15, 23, 42, 0.8)', backdropFilter: 'blur(12px)', borderColor: 'rgba(255,255,255,0.2)', borderRadius: '16px', color: '#fff' }}
                      />
                      <Legend verticalAlign="bottom" height={36} iconType="circle" wrapperStyle={{ fontSize: '12px', color: '#cbd5e1' }} />
                    </PieChart>
                  </ResponsiveContainer>
                </div>
              </motion.div>

              <motion.div variants={itemVariants} className="glass-panel p-8 rounded-[2rem] flex flex-col h-[450px] relative overflow-hidden lg:col-span-1">
                <div className="absolute -top-10 -right-10 w-40 h-40 bg-emerald-500/10 blur-3xl rounded-full"></div>
                <h2 className="text-2xl font-bold mb-8 text-white flex items-center gap-3">
                  <TrendingUp className="text-emerald-400" size={28} /> Zaman İçinde Tarama Yoğunluğu
                </h2>
                <div className="flex-1 w-full mt-2 relative z-10">
                  <ResponsiveContainer width="100%" height="100%">
                    <AreaChart data={timeSeriesData} margin={{ top: 10, right: 10, left: -20, bottom: 20 }}>
                      <defs>
                        <linearGradient id="colorCount" x1="0" y1="0" x2="0" y2="1">
                          <stop offset="5%" stopColor="#10b981" stopOpacity={0.8}/>
                          <stop offset="95%" stopColor="#10b981" stopOpacity={0}/>
                        </linearGradient>
                      </defs>
                      <CartesianGrid strokeDasharray="4 4" stroke="rgba(255,255,255,0.1)" vertical={false} />
                      <XAxis dataKey="date" stroke="#cbd5e1" tick={{ fill: '#cbd5e1', fontSize: 12 }} axisLine={false} tickLine={false} />
                      <YAxis stroke="#cbd5e1" tick={{ fill: '#cbd5e1', fontSize: 12 }} axisLine={false} tickLine={false} />
                      <Tooltip 
                        contentStyle={{ backgroundColor: 'rgba(15, 23, 42, 0.8)', backdropFilter: 'blur(12px)', borderColor: 'rgba(255,255,255,0.2)', borderRadius: '16px', color: '#fff' }}
                        itemStyle={{ color: '#fff', fontWeight: 'bold' }}
                      />
                      <Area type="monotone" dataKey="count" stroke="#10b981" strokeWidth={4} fillOpacity={1} fill="url(#colorCount)" />
                    </AreaChart>
                  </ResponsiveContainer>
                </div>
              </motion.div>

            </div>

          </motion.main>
        )}
      </div>
    </>
  );
}

export default App;
