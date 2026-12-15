from fastapi import APIRouter
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error

router = APIRouter()


@router.get("/pesanan/{pesanan_id}/status", status_code=200, tags=["Pelanggan - Pesanan"])
def lihat_status_pesanan(pesanan_id: int):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_pelanggan_lihat_status_pesanan(%s)", (pesanan_id,))
            hasil = cursor.fetchone()
        return {"status": "Sukses", "data": hasil}
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
