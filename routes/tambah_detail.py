from fastapi import APIRouter
import pymysql
from config.db import get_db
from schemas.pesanan import DetailPesananInput
from utils.helpers import handle_db_error

router = APIRouter()


@router.post("/pesanan/{pesanan_id}/details", status_code=201, tags=["Pelanggan - Pesanan"])
def tambah_detail_pesanan(pesanan_id: int, payload: DetailPesananInput):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "CALL proc_detail_pesanan(%s, %s, %s, %s, %s, %s)",
                (
                    pesanan_id,
                    payload.layanan_id,
                    payload.panjang,
                    payload.lebar,
                    payload.jumlah_rangkap,
                    payload.file_url,
                ),
            )
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Item spanduk berhasil ditambahkan ke Nota #{pesanan_id}.",
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
