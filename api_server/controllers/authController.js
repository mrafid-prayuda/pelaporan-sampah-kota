const User = require('../models/User');
const Masyarakat = require('../models/Masyarakat');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const register = async (req, res) => {
    try {
        const { nama_lengkap, email, password } = req.body;
        const existingMasyarakat = await Masyarakat.findOne({ email });
        const existingUser = await User.findOne({ email });
        if (existingMasyarakat || existingUser) {
            return res.status(400).json({ message: 'Email sudah terdaftar!' });
        }
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);
        const newUser = new Masyarakat({
            nama_lengkap,
            email,
            password: hashedPassword
        });

        await newUser.save();
        res.status(201).json({ message: 'Registrasi berhasil! Silahkan Login.' });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

// BAGIAN YANG DIPERBAIKI (Menerima parameter fcmToken saat Login dan menyimpannya)
const login = async (req, res) => {
    try {
        const { email, password, fcmToken } = req.body; // Menerima fcmToken dari aplikasi Flutter

        let account = await Masyarakat.findOne({ email });
        let isMasyarakat = true;

        if (!account) {
            account = await User.findOne({ email });
            isMasyarakat = false;
        }

        if (!account) {
            return res.status(404).json({ message: 'Akun tidak ditemukan!' });
        }

        const isMatch = await bcrypt.compare(password, account.password);
        if (!isMatch) {
            return res.status(400).json({ message: 'Password salah!' });
        }

        // Simpan fcmToken ke database jika perangkat mengirimkannya
        if (fcmToken) {
            if (isMasyarakat) {
                await Masyarakat.findByIdAndUpdate(account._id, { fcm_token: fcmToken });
            } else {
                await User.findByIdAndUpdate(account._id, { fcm_token: fcmToken });
            }
        }

        const token = jwt.sign(
            {
                id: account._id,
                role: account.role,
                asal_upt: isMasyarakat ? null : account.asal_upt
            },
            process.env.JWT_SECRET,
            { expiresIn: '1d' }
        );

        res.status(200).json({
            message: 'Login berhasil!',
            token,
            user: {
                id: account._id,
                nama_lengkap: account.nama_lengkap,
                email: account.email,
                role: account.role,
                foto_profile: account.foto_profile,
                no_handphone: account.no_handphone,
                jenis_kelamin: account.jenis_kelamin,
                id_pegawai: isMasyarakat ? null : account.id_pegawai,
                jabatan: isMasyarakat ? null : account.jabatan,
                asal_upt: isMasyarakat ? null : account.asal_upt
            }
        });
    } catch (error) {
        res.status(500).json({ message: 'Terjadi kesalahan pada server', error: error.message });
    }
};

module.exports = { register, login };