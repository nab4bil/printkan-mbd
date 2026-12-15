from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.delete(
    "/pesanan/{pesanan_id}",
    status_code=200,
    tags=["Admin - Pesanan"],
    dependencies=[Depends(verifikasi_admin)],
)
def hapus_pesanan(pesanan_id: int):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_hapus_pesanan(%s)", (pesanan_id,))
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Nota pesanan #{pesanan_id} beserta seluruh rinciannya berhasil dihapus.",
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
