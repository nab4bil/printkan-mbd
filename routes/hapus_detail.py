from fastapi import APIRouter
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error

router = APIRouter()


@router.delete("/pesanan/details/{detail_id}", status_code=200, tags=["Pelanggan - Pesanan"])
def hapus_detail_pesanan(detail_id: int):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_hapus_detail_pesanan(%s)", (detail_id,))
            hasil = cursor.fetchone()
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Item detail #{detail_id} berhasil dihapus.",
            "data_nota_terbaru": hasil,
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
