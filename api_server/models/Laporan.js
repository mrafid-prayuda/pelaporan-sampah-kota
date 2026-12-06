const mongoose = require('mongoose');

const laporanSchema = new mongoose.Schema({
    user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Masyarakat', required: true },
    judul: { type: String, required: true },
    lokasi_detail: { type: String, required: true },
    latitude: { type: Number, required: true },
    longitude: { type: Number, required: true },
    foto: [{ type: String }],
    video: [{ type: String }],
    status: {
        type: String,
        default: 'Menunggu',
        enum: ['Menunggu', 'Tervalidasi', 'ditugaskan', 'pending', 'Diproses', 'Selesai', 'Ditolak']
    },
    ditugaskan_ke: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Upt' }],
    tanggal_dibuat: { type: Date, default: Date.now },

    petugas: [{
        id_petugas: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
        status_tugas: { type: String, default: 'Menunggu' },
        catatan: { type: String, default: 'Petugas belum merespon Perintah Penugasan.' },
        foto_bukti: { type: String },
        video_bukti: { type: String }
    }],

    tgl_pengangkutan: { type: String },
    waktu_pengangkutan: { type: String }
});

module.exports = mongoose.model('Laporan', laporanSchema);