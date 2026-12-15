from fastapi import APIRouter
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error

router = APIRouter()


@router.get("/layanan", status_code=200, tags=["Layanan"])
def lihat_layanan():
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_lihat_layanan()")
            hasil = cursor.fetchall()
        return {"total": len(hasil), "data": hasil}
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
