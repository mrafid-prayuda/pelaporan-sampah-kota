require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const connectDB = require('./config/database');
const authRoutes = require('./routes/authRoutes');
const superAdminRoutes = require('./routes/superAdminRoutes');
const laporanRoutes = require('./routes/laporanRoutes');
const userRoutes = require('./routes/userRoutes');
const { initializeApp, cert } = require('firebase-admin/app');

const app = express();

app.use(cors());
app.use(express.json());
app.use('/public', express.static(path.join(__dirname, 'public')));

try {
    const serviceAccount = require('./config/firebase-services-account.json');
    initializeApp({
        credential: cert(serviceAccount)
    });
    console.log("🔥 Firebase Admin SDK berhasil diinisialisasi.");
} catch (error) {
    console.error("⚠️ Gagal inisialisasi Firebase Admin:", error.message);
}

connectDB();

app.use('/api/auth', authRoutes);
app.use('/api/superadmin', superAdminRoutes);
app.use('/api/laporan', laporanRoutes);
app.use('/api/user', userRoutes);

app.get('/', (req, res) => {
    res.send('🚀 API Server LaporBersih menyala dengan mantap!');
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server telah berjalan di Port ${PORT}`);
    console.log(`🌐 Akses API http://localhost:${PORT} telah dibuka!`);
});