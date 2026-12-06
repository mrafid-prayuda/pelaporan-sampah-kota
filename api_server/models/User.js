// File: models/User.js
const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  nama_lengkap: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  no_handphone: { type: String, default: 'Belum Ditambahkan' },
  jenis_kelamin: { type: String, default: 'Belum Diatur' },
  foto_profile: { type: String, default: 'assets/images/icon/profile.png' },
  role: {
    type: String,
    enum: ['admin', 'kepala_upt', 'petugas', 'super_admin'],
    required: true
  },
  id_pegawai: { type: String, required: true },
  jabatan: { type: String, required: true },
  asal_upt: { type: String, default: null },
  status_tugas: {
    type: String,
    enum: ['senggang', 'bertugas', null],
    default: null
  },
  fcm_token: { type: String, default: null }
}, { timestamps: true });

module.exports = mongoose.model('User', userSchema);