from fastapi import APIRouter, Depends, Query
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.get(
    "/laporan/pendapatan",
    status_code=200,
    tags=["Admin - Laporan"],
    dependencies=[Depends(verifikasi_admin)],
)
def lihat_laporan_pendapatan(
    periode: str = Query("Harian", pattern="^(Harian|Mingguan|Bulanan|Tahunan)$"),
):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_lihat_laporan(%s)", (periode,))
            hasil = cursor.fetchall()
        return {"periode": periode, "total_baris": len(hasil), "data": hasil}
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
