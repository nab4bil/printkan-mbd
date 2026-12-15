from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from schemas.layanan import LayananInput
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.put(
    "/layanan/{layanan_id}",
    status_code=200,
    tags=["Admin - Layanan"],
    dependencies=[Depends(verifikasi_admin)],
)
def ubah_layanan(layanan_id: int, payload: LayananInput):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "CALL proc_ubah_layanan(%s, %s, %s)",
                (layanan_id, payload.nama_bahan, payload.harga_cetak),
            )
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Layanan #{layanan_id} berhasil diperbarui.",
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
