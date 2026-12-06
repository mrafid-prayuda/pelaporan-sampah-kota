const Laporan = require('../models/Laporan');
const Masyarakat = require('../models/Masyarakat');
const User = require('../models/User');
const Upt = require('../models/Upt');
const { getMessaging } = require('firebase-admin/messaging');
const { sendNotification } = require('../utils/fcmHelper');

const buatLaporan = async (req, res) => {
    try {
        const { user_id, judul, lokasi_detail, latitude, longitude } = req.body;
        const fotoFiles = req.files['foto'] ? req.files['foto'].map(file => file.filename) : [];
        const videoFiles = req.files['video'] ? req.files['video'].map(file => file.filename) : [];
        const newLaporan = new Laporan({
            user_id,
            judul,
            lokasi_detail,
            latitude: parseFloat(latitude),
            longitude: parseFloat(longitude),
            foto: fotoFiles,
            video: videoFiles
        });
        await newLaporan.save();
        try {
            const adminUsers = await User.find({ role: 'admin', fcm_token: { $ne: null } });
            for (const admin of adminUsers) {
                const title = "Laporan Baru Masuk! 📢"; 
                const body = `Laporan: "${judul}" menunggu verifikasi Admin.`;
                sendNotification(admin.fcm_token, title, body);
            }
            console.log(`Notifikasi berhasil ditembakkan ke ${adminUsers.length} Admin`);
        } catch (fcmError) {
            console.error("Gagal mengirim notifikasi:", fcmError);
        }
        res.status(201).json({ message: 'Laporan berhasil dikirim dan disimpan!', laporan: newLaporan });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan server saat menyimpan laporan', error: error.message });
    }
};

const getLaporanByUser = async (req, res) => {
    try {
        const { user_id } = req.params;
        const laporan = await Laporan.find({ user_id }).sort({ tanggal_dibuat: -1 });
        res.status(200).json(laporan);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan server saat mengambil riwayat', error: error.message });
    }
};

const hapusLaporan = async (req, res) => {
    try {
        const { id } = req.params;
        const deletedLaporan = await Laporan.findByIdAndDelete(id);

        if (!deletedLaporan) {
            return res.status(404).json({ message: 'Laporan tidak ditemukan' });
        }
        res.status(200).json({ message: 'Laporan berhasil dihapus secara permanen!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan saat menghapus laporan', error: error.message });
    }
};

const getSemuaLaporan = async (req, res) => {
    try {
        const laporan = await Laporan.find()
            .populate({
                path: 'user_id',
                model: 'Masyarakat',
                select: 'nama_lengkap jenis_kelamin email no_handphone'
            })
            .populate({
                path: 'petugas.id_petugas',
                model: 'User',
                select: 'nama_lengkap no_handphone'
            })
            .sort({ tanggal_dibuat: -1 });
        res.status(200).json(laporan);
    } catch (error) {
        res.status(500).json({ message: 'Gagal mengambil semua data laporan', error: error.message });
    }
};

const getLaporanById = async (req, res) => {
    try {
        const { id } = req.params;
        const laporan = await Laporan.findById(id)
            .populate({
                path: 'user_id',
                model: 'Masyarakat',
                select: 'nama_lengkap jenis_kelamin email no_handphone'
            })
            .populate({
                path: 'petugas.id_petugas',
                model: 'User',
                select: 'nama_lengkap no_handphone'
            });
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });
        res.status(200).json(laporan);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan server', error: error.message });
    }
};

const updateStatusLaporan = async (req, res) => {
    try {
        const { id } = req.params;
        const { status, catatan_petugas, id_petugas } = req.body;
        const laporan = await Laporan.findById(id).populate('user_id');
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });
        if (id_petugas) {
            const petugasIndex = laporan.petugas.findIndex(p => p.id_petugas.toString() === id_petugas);
            if (petugasIndex !== -1) {
                laporan.petugas[petugasIndex].status_tugas = status;
                if (catatan_petugas) {
                    laporan.petugas[petugasIndex].catatan = catatan_petugas;
                } else if (status.toLowerCase() === 'diproses' || status.toLowerCase() === 'konfirmasi') {
                    laporan.petugas[petugasIndex].catatan = 'Petugas telah Konfirmasi Perintah Penugasan.';
                }
            }
            const adaYangDiproses = laporan.petugas.some(p => p.status_tugas.toLowerCase() === 'diproses' || p.status_tugas.toLowerCase() === 'konfirmasi');
            if (adaYangDiproses && laporan.status !== 'Selesai') {
                laporan.status = 'Diproses';
            }
        } else {
            laporan.status = status;
        }
        await laporan.save();
        if (status === 'Tervalidasi' && laporan.user_id && laporan.user_id.fcm_token) {
            const titleNotif = "LaporBersih";
            const bodyNotif = `Halo ${laporan.user_id.nama_lengkap}, Laporan "${laporan.judul}" Kamu telah di Validasi Dinas Lingkungan Hidup!`;
            sendNotification(laporan.user_id.fcm_token, titleNotif, bodyNotif);
        }
        res.status(200).json({ message: 'Status berhasil diupdate', laporan });
    } catch (error) {
        res.status(500).json({ message: 'Error server', error: error.message });
    }
};

const forwardLaporanKeUPT = async (req, res) => {
    try {
        const { id } = req.params;
        const { upt_ids } = req.body;
        const laporan = await Laporan.findByIdAndUpdate(
            id,
            { ditugaskan_ke: upt_ids },
            { new: true }
        );
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });

        for (const uptId of upt_ids) {
            const upt = await Upt.findById(uptId);
            if (upt) {
                const kepalaUpt = await User.findById(upt.kepala_upt_id);
                if (kepalaUpt && kepalaUpt.fcm_token) {
                    const title = "Panggilan Tugas dari Pusat! 🚨";
                    const body = `Halo Kepala UPT ${upt.nama_upt}, ada delegasi tugas penanganan laporan sampah baru dari Pusat DLH. Mohon segera atur petugas!`;
                    sendNotification(kepalaUpt.fcm_token, title, body);
                }
            }
        }

        res.status(200).json({ message: 'Laporan berhasil diteruskan ke UPT!', laporan });
    } catch (error) {
        res.status(500).json({ message: 'Error server', error: error.message });
    }
};

const getLaporanByUpt = async (req, res) => {
    try {
        const { upt_id } = req.params;
        const laporan = await Laporan.find({ ditugaskan_ke: upt_id })
            .populate({
                path: 'user_id',
                model: 'Masyarakat',
                select: 'nama_lengkap jenis_kelamin email no_handphone'
            })
            .populate({
                path: 'petugas.id_petugas',
                model: 'User',
                select: 'nama_lengkap no_handphone'
            })
            .sort({ tanggal_dibuat: -1 });
        res.status(200).json(laporan);
    } catch (error) {
        res.status(500).json({ message: 'Gagal mengambil data laporan UPT', error: error.message });
    }
};

const getLaporanByPetugas = async (req, res) => {
    try {
        const petugasId = req.params.id;
        const laporan = await Laporan.find({
            "petugas.id_petugas": petugasId,
            status: { $in: ['ditugaskan', 'pending', 'diproses', 'Diproses', 'selesai', 'Selesai', 'ditolak', 'Ditolak'] }
        })
            .populate({
                path: 'petugas.id_petugas',
                model: 'User',
                select: 'nama_lengkap no_handphone'
            })
            .populate({
                path: 'user_id',
                model: 'Masyarakat',
                select: 'nama_lengkap email no_handphone'
            })
            .sort({ tanggal_dibuat: -1 });
        res.status(200).json(laporan);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan server', error: error.message });
    }
};

const tugaskanPetugas = async (req, res) => {
    try {
        const { id } = req.params;
        const { petugas_ids, tgl_pengangkutan, waktu_pengangkutan, status } = req.body;
        const petugasData = petugas_ids.map(id => ({
            id_petugas: id,
            status_tugas: 'Menunggu',
            catatan: 'Petugas belum merespon Perintah Penugasan.'
        }));
        const laporan = await Laporan.findByIdAndUpdate(
            id,
            {
                petugas: petugasData,
                tgl_pengangkutan: tgl_pengangkutan,
                waktu_pengangkutan: waktu_pengangkutan,
                status: status
            },
            { new: true }
        );
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });

        for (const idPetugas of petugas_ids) {
            const petugas = await User.findById(idPetugas);
            if (petugas && petugas.fcm_token) {
                const formattedDate = new Date(tgl_pengangkutan).toLocaleDateString('id-ID');
                const title = "Tugas Lapangan Baru! 🚚";
                const body = `Halo ${petugas.nama_lengkap}, Anda ditugaskan oleh Kepala UPT untuk melakukan pengangkutan sampah pada tanggal ${formattedDate} jam ${waktu_pengangkutan}. Buka aplikasi untuk Konfirmasi!`;

                sendNotification(petugas.fcm_token, title, body);
            }
        }

        res.status(200).json({ message: 'Jadwal dan Petugas berhasil diatur!', laporan });
    } catch (error) {
        res.status(500).json({ message: 'Error server saat mengatur jadwal', error: error.message });
    }
};

const tambahPetugasLaporan = async (req, res) => {
    try {
        const { id } = req.params;
        const { petugas_ids_baru } = req.body;
        const laporan = await Laporan.findById(id);
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });
        const petugasBaruData = petugas_ids_baru.map(id_petugas => ({
            id_petugas: id_petugas,
            status_tugas: 'Menunggu',
            catatan: 'Petugas belum merespon Perintah Penugasan.'
        }));
        laporan.petugas.push(...petugasBaruData);
        await laporan.save();
        for (const idPetugas of petugas_ids_baru) {
            const petugas = await User.findById(idPetugas);
            if (petugas && petugas.fcm_token) {
                const title = "Tugas Lapangan Tambahan! 🚚";
                const body = `Halo ${petugas.nama_lengkap}, Anda ditambahkan sebagai petugas bantuan untuk pengangkutan sampah. Buka aplikasi untuk info detail!`;
                sendNotification(petugas.fcm_token, title, body);
            }
        }
        res.status(200).json({ message: 'Petugas tambahan berhasil dimasukkan!', laporan });
    } catch (error) {
        res.status(500).json({ message: 'Error server saat menambah petugas', error: error.message });
    }
};

const selesaiTugas = async (req, res) => {
    try {
        const { id } = req.params;
        const { id_petugas } = req.body;
        const laporan = await Laporan.findById(id);
        if (!laporan) return res.status(404).json({ message: 'Laporan tidak ditemukan' });
        const petugasIndex = laporan.petugas.findIndex(p => p.id_petugas.toString() === id_petugas);
        if (petugasIndex !== -1) {
            laporan.petugas[petugasIndex].status_tugas = 'Selesai';
            laporan.petugas[petugasIndex].catatan = 'Petugas telah melakukan Konfirmasi penyelesaian Tugas Pengangkutan.';
            if (req.files && req.files['foto_bukti']) {
                laporan.petugas[petugasIndex].foto_bukti = req.files['foto_bukti'][0].filename;
            }
            if (req.files && req.files['video_bukti']) {
                laporan.petugas[petugasIndex].video_bukti = req.files['video_bukti'][0].filename;
            }
        }
        laporan.status = 'Selesai';
        await laporan.save();
        res.status(200).json({ message: 'Tugas berhasil diselesaikan dan bukti tersimpan!', laporan });
    } catch (error) {
        res.status(500).json({ message: 'Error server saat menyelesaikan tugas', error: error.message });
    }
};

module.exports = {
    buatLaporan,
    getLaporanByUser,
    hapusLaporan,
    getSemuaLaporan,
    updateStatusLaporan,
    forwardLaporanKeUPT,
    getLaporanByUpt,
    getLaporanByPetugas,
    tugaskanPetugas,
    getLaporanById,
    tambahPetugasLaporan,
    selesaiTugas
};