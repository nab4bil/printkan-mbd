from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.get(
    "/pesanan/antrean",
    status_code=200,
    tags=["Admin - Pesanan"],
    dependencies=[Depends(verifikasi_admin)],
)
def lihat_antrean():
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_lihat_antrean()")
            hasil = cursor.fetchall()
        return {"total": len(hasil), "data": hasil}
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
