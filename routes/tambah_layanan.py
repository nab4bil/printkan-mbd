from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from schemas.layanan import LayananInput
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.post(
    "/layanan",
    status_code=201,
    tags=["Admin - Layanan"],
    dependencies=[Depends(verifikasi_admin)],
)
def tambah_layanan(payload: LayananInput):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "CALL proc_tambah_layanan(%s, %s)",
                (payload.nama_bahan, payload.harga_cetak),
            )
            hasil = cursor.fetchone()
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Layanan '{payload.nama_bahan}' berhasil ditambahkan.",
            "data": hasil,
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
