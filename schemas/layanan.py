from pydantic import BaseModel, Field


class LayananInput(BaseModel):
    nama_bahan: str = Field(..., min_length=1, max_length=30, description="Nama bahan spanduk")
    harga_cetak: int = Field(..., gt=0, description="Harga cetak per m2 (> 0)")
