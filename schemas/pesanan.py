from pydantic import BaseModel, Field


class PesananCreate(BaseModel):
    nama_user: str = Field(..., min_length=1, max_length=50, description="Nama pelanggan")
    no_hp_user: str = Field(
        ...,
        pattern=r"^08[0-9]{8,12}$",
        description="Nomor HP diawali 08 (10-14 digit angka)",
    )


class DetailPesananInput(BaseModel):
    layanan_id: int = Field(..., gt=0, description="ID layanan bahan")
    panjang: float = Field(..., gt=0, description="Panjang spanduk dalam meter (> 0)")
    lebar: float = Field(..., gt=0, le=10.0, description="Lebar spanduk maksimal 10.00 meter")
    jumlah_rangkap: int = Field(..., gt=0, description="Jumlah cetak minimal 1 rangkap")
    file_url: str = Field(..., min_length=1, max_length=255, description="Path atau URL file desain")


class StatusUpdateInput(BaseModel):
    status_baru: str = Field(..., pattern=r"^(Menunggu|Diproses|Selesai|Diambil)$")
