import mysql.connector
from mysql.connector import Error

import os

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "user": "root",
    "password": "",
    "database": "recipeshare_db"
}


def get_connection():
    try:
        return mysql.connector.connect(**DB_CONFIG)
    except Error as err:
        print(f"Error conectando a MySQL: {err}")
        raise
