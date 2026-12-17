from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()

# @router.delete(
#     "/users/{user_id}",
#     status_code=200,
#     tags=["Admin - Users"],
#     dependencies=[Depends(verifikasi_admin)],
# )
# def hapus_user(user_id: int):
#     conn = get_db()
#     try:
#         with conn.cursor() as cursor:
#             cursor.execute("CALL proc_hapus_user(%s)", (user_id,))
#         conn.commit()
#         return {
#             "status": "Sukses",
#             "pesan": f"User #{user_id} beserta seluruh riwayat pesanannya berhasil dihapus.",
#         }
#     except pymysql.MySQLError as e:
#         conn.rollback()
#         handle_db_error(e)
#     finally:
#         conn.close()


@router.get(
    "/users",
    status_code=200,
    tags=["Admin - Users"],
    dependencies=[Depends(verifikasi_admin)],
)
def lihat_user():
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute("CALL proc_lihat_user()")
            hasil = cursor.fetchall()
        return {"total": len(hasil), "data": hasil,}
    except pymysql.MySQLError as e:
        handle_db_error(e)
    finally:
        conn.close()
    
