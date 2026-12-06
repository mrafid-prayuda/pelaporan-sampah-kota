const mongoose = require('mongoose');

const masyarakatSchema = new mongoose.Schema({
  nama_lengkap: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  no_handphone: { type: String, default: 'Belum Ditambahkan' },
  jenis_kelamin: { type: String, default: 'Belum Diatur' },
  foto_profile: { type: String, default: 'assets/images/icon/profile.png' },
  role: { 
    type: String, 
    default: 'masyarakat' 
  },
  fcm_token: { type: String, default: null }
}, { timestamps: true });

module.exports = mongoose.model('Masyarakat', masyarakatSchema);