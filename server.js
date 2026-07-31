const express = require('express');
const crypto = require('crypto');
const app = express();
app.use(express.json());

// Algoritma Pengundian Acak Terverifikasi (Cryptographic Seed)
app.post('/api/arisan/draw', (req, res) => {
    const { kloterId, periodNumber, eligibleMembers } = req.body;

    if (!eligibleMembers || eligibleMembers.length === 0) {
        return res.status(400).json({ error: "Tidak ada peserta terdaftar yang memenuhi syarat." });
    }

    // Generate cryptographic random seed
    const seed = crypto.randomBytes(32).toString('hex');
    const hash = crypto.createHash('sha256').update(seed + kloterId + periodNumber).digest('hex');

    // Tentukan pemenang secara objektif dari hash
    const winnerIndex = parseInt(hash.substring(0, 8), 16) % eligibleMembers.length;
    const winner = eligibleMembers[winnerIndex];

    res.json({
        success: true,
        kloterId,
        periodNumber,
        winner,
        proofOfFairness: {
            seed,
            verificationHash: hash
        }
    });
});

// Endpoint Integrasi Webhook Payment Gateway (Midtrans/Xendit)
app.post('/api/payment/webhook', (req, res) => {
    const { order_id, transaction_status, gross_amount } = req.body;

    if (transaction_status === 'settlement' || transaction_status === 'capture') {
        // Logika update status setoran anggota menjadi PAID di database
        console.log(`[PAYMENT SUCCESS] Order ID: ${order_id}, Amount: ${gross_amount}`);
    }

    res.status(200).send('OK');
});
const path = require('path');

// Menyajikan file statis (index.html)
app.use(express.static(__dirname));

app.get('*', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

app.listen(3000, () => console.log('Server Arisan VIP berjalan di port 3000'));
