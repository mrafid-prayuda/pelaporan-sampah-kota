const mongoose = require('mongoose');

const uptSchema = new mongoose.Schema({
    nama_upt: { type: String, required: true },
    alamat_upt: { type: String, required: true },
    kepala_upt_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true }
}, { timestamps: true });

module.exports = mongoose.model('Upt', uptSchema);