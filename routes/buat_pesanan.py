from fastapi import APIRouter
import pymysql
from config.db import get_db
from schemas.pesanan import PesananCreate
from utils.helpers import handle_db_error

router = APIRouter()


@router.post("/pesanan", status_code=201, tags=["Pelanggan - Pesanan"])
def buat_pesanan(payload: PesananCreate):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "CALL proc_buat_pesanan(%s, %s)",
                (payload.nama_user, payload.no_hp_user),
            )
            hasil = cursor.fetchone()
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Nota pesanan #{hasil['pesanan_id']} berhasil diterbitkan.",
            "data": hasil,
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
