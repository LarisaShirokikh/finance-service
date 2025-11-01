from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .core.config import config

app = FastAPI(
    title=config.APIDOCS_NAME,
    description='API for manage personal finance'
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
    )


