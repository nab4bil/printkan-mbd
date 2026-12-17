from fastapi import APIRouter

from routes.buat_pesanan import router as buat_pesanan_router
from routes.tambah_detail import router as tambah_detail_router
from routes.hapus_detail import router as hapus_detail_router
from routes.lihat_status_pesanan import router as lihat_status_pesanan_router
from routes.lihat_antrean import router as lihat_antrean_router
from routes.update_status import router as update_status_router
from routes.hapus_pesanan import router as hapus_pesanan_router
from routes.lihat_layanan import router as lihat_layanan_router
from routes.tambah_layanan import router as tambah_layanan_router
from routes.ubah_layanan import router as ubah_layanan_router
from routes.hapus_layanan import router as hapus_layanan_router
from routes.lihat_laporan import router as lihat_laporan_router
from routes.hapus_user import router as hapus_user_router
from routes.lihat_user import router as lihat_user_router
from routes.lihat_data_user import router as lihat_data_user_router


api_router = APIRouter(prefix="/api")

# Rute statis didaftarkan lebih dulu sebelum rute berparameter
api_router.include_router(lihat_antrean_router)
api_router.include_router(buat_pesanan_router)
api_router.include_router(tambah_detail_router)
api_router.include_router(hapus_detail_router)
api_router.include_router(lihat_status_pesanan_router)
api_router.include_router(update_status_router)
api_router.include_router(hapus_pesanan_router)

api_router.include_router(lihat_layanan_router)
api_router.include_router(tambah_layanan_router)
api_router.include_router(ubah_layanan_router)
api_router.include_router(hapus_layanan_router)

api_router.include_router(lihat_laporan_router)
api_router.include_router(hapus_user_router)
api_router.include_router(lihat_user_router)
api_router.include_router(lihat_data_user_router)
