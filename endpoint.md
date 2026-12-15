# Dokumentasi Endpoint REST API PrintKan

Base URL lokal: `http://127.0.0.1:8000`  
Swagger UI: `http://127.0.0.1:8000/docs`

> **Catatan Hak Akses (RBAC):**  
> Endpoint bertanda **Admin** wajib menyertakan HTTP Header:  
> `X-User-Id: 12` *(ID akun ber-role `Admin` pada tabel `user`)*

---

## 1. Pelanggan & Publik

### A. Lihat Daftar Layanan
* **Method & URL:** `GET /api/layanan`
* **Stored Procedure:** `CALL proc_lihat_layanan()`

### B. Buat Nota Pesanan Baru
* **Method & URL:** `POST /api/pesanan`
* **Stored Procedure:** `CALL proc_buat_pesanan(nama_user, no_hp_user)`
* **Body (JSON):**
```json
{
  "nama_user": "Rian",
  "no_hp_user": "081311223344"
}
```

### C. Tambah Item Spanduk ke Nota
* **Method & URL:** `POST /api/pesanan/{pesanan_id}/details`
* **Stored Procedure:** `CALL proc_detail_pesanan(...)` *(memanggil `func_hitung_subtotal` & memicu Trigger `hitung_total_harga`)*
* **Body (JSON):**
```json
{
  "layanan_id": 1,
  "panjang": 3.0,
  "lebar": 2.0,
  "jumlah_rangkap": 1,
  "file_url": "D:\\desain\\spanduk_rian.pdf"
}
```

### D. Hapus 1 Item Spanduk (Hanya Jika Status `'Menunggu'`)
* **Method & URL:** `DELETE /api/pesanan/details/{detail_id}`
* **Stored Procedure:** `CALL proc_hapus_detail_pesanan(detail_id)` *(memicu Trigger `kurangi_total_harga`)*

### E. Pelanggan Cek Status Pesanan
* **Method & URL:** `GET /api/pesanan/{pesanan_id}/status`
* **Stored Procedure:** `CALL proc_pelanggan_lihat_status_pesanan(pesanan_id)`

---

## 2. Admin (Wajib Header `X-User-Id: 12`)

### A. Lihat Antrean Cetak
* **Method & URL:** `GET /api/pesanan/antrean`
* **Stored Procedure:** `CALL proc_lihat_antrean()` *(membaca `view_antrean_pesanan`)*

### B. Ubah Status Pesanan
* **Method & URL:** `PATCH /api/pesanan/{pesanan_id}/status`
* **Stored Procedure:** `CALL proc_update_status_pesanan(pesanan_id, status_baru)`
* **Body (JSON):**
```json
{
  "status_baru": "Diproses"
}
```

### C. Hapus 1 Nota Pesanan Beserta Detailnya
* **Method & URL:** `DELETE /api/pesanan/{pesanan_id}`
* **Stored Procedure:** `CALL proc_hapus_pesanan(pesanan_id)`

### D. Tambah Layanan Baru
* **Method & URL:** `POST /api/layanan`
* **Stored Procedure:** `CALL proc_tambah_layanan(nama_bahan, harga_cetak)`
* **Body (JSON):**
```json
{
  "nama_bahan": "Bahan Flexy Korea",
  "harga_cetak": 15000
}
```

### E. Ubah Data / Harga Layanan
* **Method & URL:** `PUT /api/layanan/{layanan_id}`
* **Stored Procedure:** `CALL proc_ubah_layanan(layanan_id, nama_bahan, harga_cetak)`
* **Body (JSON):**
```json
{
  "nama_bahan": "Bahan Tebal Premium",
  "harga_cetak": 12000
}
```

### F. Hapus Layanan
* **Method & URL:** `DELETE /api/layanan/{layanan_id}`
* **Stored Procedure:** `CALL proc_hapus_layanan(layanan_id)` *(memicu Trigger `trg_hapus_layanan` $\rightarrow$ `kurangi_total_harga`)*

### G. Lihat Laporan Pendapatan Multi-Periode
* **Method & URL:** `GET /api/laporan/pendapatan?periode=Harian`  
  *(Pilihan `periode`: `Harian`, `Mingguan`, `Bulanan`, `Tahunan`)*
* **Stored Procedure:** `CALL proc_lihat_laporan(periode)` *(membaca `view_laporan_pendapatan_harian`)*

### H. Hapus User Beserta Riwayat Pesanannya
* **Method & URL:** `DELETE /api/users/{user_id}`
* **Stored Procedure:** `CALL proc_hapus_user(user_id)`
