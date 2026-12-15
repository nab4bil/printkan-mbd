from fastapi import FastAPI
from routes import api_router

app = FastAPI(
    title="API Sistem PrintKan",
    description="RESTful API berbasis Stored Procedure (EXECUTE-only) untuk sistem percetakan spanduk PrintKan.",
    version="2.0",
)

app.include_router(api_router)
