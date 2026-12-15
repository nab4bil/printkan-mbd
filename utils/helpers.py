from fastapi import Header, HTTPException
import pymysql
from config.db import get_db


def handle_db_error(e: pymysql.MySQLError):
    code = e.args[0] if len(e.args) > 0 else 500
    message = e.args[1] if len(e.args) > 1 else str(e)
    if code in (1644, 1062, 1452, 1265, 1048):
        raise HTTPException(status_code=400, detail=message)
    raise HTTPException(status_code=500, detail=f"Database Error ({code}): {message}")


def verifikasi_admin(x_user_id: int = Header(..., alias="X-User-Id")):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_cek_role_user(%s)", (x_user_id,))
            user = cursor.fetchone()
            if not user:
                raise HTTPException(status_code=404, detail="User ID tidak terdaftar di sistem.")
            if user["role"] != "Admin":
                raise HTTPException(
                    status_code=403,
                    detail="Akses Ditolak: Operasi ini memerlukan hak akses role 'Admin'.",
                )
            return user
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
