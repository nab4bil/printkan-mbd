import os
from dotenv import load_dotenv
import pymysql

load_dotenv()


def get_db():
    return pymysql.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        user=os.getenv("DB_USER", "api_printkan"),
        password=os.getenv("DB_PASSWORD", ""),
        database=os.getenv("DB_NAME", "printkan"),
        port=int(os.getenv("DB_PORT", 3306)),
        cursorclass=pymysql.cursors.DictCursor,
    )
