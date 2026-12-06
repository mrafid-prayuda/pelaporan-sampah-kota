const User = require('../models/User');
const Upt = require('../models/Upt');
const Laporan = require('../models/Laporan');
const bcrypt = require('bcryptjs');

const buatAkunPegawai = async (req, res) => {
    try {
        const { id_pegawai, nama_lengkap, email, password, no_handphone, jenis_kelamin, jabatan, role } = req.body;

        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ message: 'Email sudah terdaftar!' });
        }

        const existingId = await User.findOne({ id_pegawai });
        if (existingId) {
            return res.status(400).json({ message: 'Nomor ID Pegawai sudah terdaftar!' });
        }

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const newUser = new User({
            id_pegawai,
            nama_lengkap,
            email,
            password: hashedPassword,
            no_handphone,
            jenis_kelamin,
            jabatan,
            role,
            foto_profile: 'assets/images/icon/profile.png'
        });

        await newUser.save();
        res.status(201).json({ message: 'Akun pegawai berhasil dibuat!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const getSemuaAkunPegawai = async (req, res) => {
    try {
        const pegawai = await User.find({
            role: { $in: ['admin', 'kepala_upt', 'petugas'] }
        }).sort({ createdAt: -1 });
        res.status(200).json(pegawai);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const hapusAkunPegawai = async (req, res) => {
    try {
        const { id } = req.params;
        const deletedUser = await User.findByIdAndDelete(id);

        if (!deletedUser) {
            return res.status(404).json({ message: 'Akun tidak ditemukan!' });
        }
        res.status(200).json({ message: 'Akun berhasil dihapus permanen!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const cariKepalaUpt = async (req, res) => {
    try {
        const { id_pegawai } = req.params;

        const kepalaUpt = await User.findOne({ id_pegawai: id_pegawai, role: 'kepala_upt' });
        if (!kepalaUpt) {
            return res.status(404).json({ message: 'Data Kepala UPT tidak ditemukan!' });
        }

        const cekUptExisting = await Upt.findOne({ kepala_upt_id: kepalaUpt._id });
        if (cekUptExisting) {
            return res.status(400).json({ message: 'Kepala UPT ini sudah memimpin UPT lain!' });
        }

        res.status(200).json(kepalaUpt);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const tambahFolderUpt = async (req, res) => {
    try {
        const { nama_upt, alamat_upt, kepala_upt_id } = req.body;

        const newUpt = new Upt({
            nama_upt,
            alamat_upt,
            kepala_upt_id
        });
        await newUpt.save();

        await User.findByIdAndUpdate(kepala_upt_id, {
            asal_upt: newUpt._id,
            status_tugas: 'Aktif'
        });

        res.status(201).json({ message: 'Folder UPT berhasil dibuat dan Kepala UPT telah ditugaskan!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const getSemuaUpt = async (req, res) => {
    try {
        const upts = await Upt.find().populate('kepala_upt_id', 'nama_lengkap').lean();

        for (let upt of upts) {
            const jumlahPetugas = await User.countDocuments({ asal_upt: upt._id, role: 'petugas' });
            upt.jumlah_petugas = jumlahPetugas;
        }

        res.status(200).json(upts);
    } catch (error) {
        res.status(500).json({ message: 'Gagal mengambil data UPT', error: error.message });
    }
};

const getPegawaiByUpt = async (req, res) => {
    try {
        const { uptId } = req.params;

        const upt = await Upt.findById(uptId).populate('kepala_upt_id');
        if (!upt) {
            return res.status(404).json({ message: 'Data UPT tidak ditemukan!' });
        }
        const petugasList = await User.find({ asal_upt: uptId, role: 'petugas' })
            .sort({ createdAt: -1 })
            .lean();
        let petugasWithStatus = [];
        for (let petugas of petugasList) {
            const tugasPetugas = await Laporan.find({ "petugas.id_petugas": petugas._id });
            petugas.status_tugas = 'senggang';
            if (tugasPetugas && tugasPetugas.length > 0) {
                for (let tugas of tugasPetugas) {
                    if (
                        tugas.status.toLowerCase() === 'ditugaskan' ||
                        tugas.status.toLowerCase() === 'pending' ||
                        tugas.status.toLowerCase() === 'diproses'
                    ) {
                        petugas.status_tugas = 'bertugas';
                        break;
                    }
                }
            }
            petugasWithStatus.push(petugas);
        }
        res.status(200).json({
            upt: upt,
            kepala_upt: upt.kepala_upt_id,
            petugas: petugasWithStatus
        });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const cariPetugas = async (req, res) => {
    try {
        const { id_pegawai } = req.params;
        const petugas = await User.findOne({ id_pegawai: id_pegawai, role: 'petugas' });
        if (!petugas) {
            return res.status(404).json({ message: 'Data Petugas tidak ditemukan!' });
        }
        if (petugas.asal_upt != null) {
            return res.status(400).json({ message: 'Petugas ini sudah bertugas di UPT lain!' });
        }
        res.status(200).json(petugas);
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const tambahPetugasMassal = async (req, res) => {
    try {
        const { upt_id, petugas_ids } = req.body;
        await User.updateMany(
            { _id: { $in: petugas_ids } },
            {
                $set: {
                    asal_upt: upt_id,
                    status_tugas: 'Aktif'
                }
            }
        );
        res.status(200).json({ message: 'Semua petugas berhasil ditambahkan ke UPT!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

const removePegawaiDariUpt = async (req, res) => {
    try {
        const { id } = req.params;

        const user = await User.findById(id);
        if (!user) {
            return res.status(404).json({ message: 'Data Pegawai tidak ditemukan!' });
        }
        user.asal_upt = null;
        user.status_tugas = null;
        await user.save();

        res.status(200).json({ message: 'Pegawai berhasil dihapus dari UPT!' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

module.exports = {
    buatAkunPegawai,
    getSemuaAkunPegawai,
    hapusAkunPegawai,
    cariKepalaUpt,
    tambahFolderUpt,
    getSemuaUpt,
    getPegawaiByUpt,
    cariPetugas,
    tambahPetugasMassal,
    removePegawaiDariUpt
};