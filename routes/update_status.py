from fastapi import APIRouter, Depends
import pymysql
from config.db import get_db
from schemas.pesanan import StatusUpdateInput
from utils.helpers import handle_db_error, verifikasi_admin

router = APIRouter()


@router.patch(
    "/pesanan/{pesanan_id}/status",
    status_code=200,
    tags=["Admin - Pesanan"],
    dependencies=[Depends(verifikasi_admin)],
)
def update_status_pesanan(pesanan_id: int, payload: StatusUpdateInput):
    conn = get_db()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "CALL proc_update_status_pesanan(%s, %s)",
                (pesanan_id, payload.status_baru),
            )
        conn.commit()
        return {
            "status": "Sukses",
            "pesan": f"Status Nota #{pesanan_id} berhasil diubah menjadi '{payload.status_baru}'.",
        }
    except pymysql.MySQLError as e:
        conn.rollback()
        handle_db_error(e)
    finally:
        conn.close()
