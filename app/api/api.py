from fastapi import APIRouter

from app.api.routers import auth, wallets


api_router = APIRouter()

api_router.include_router(auth.router, prefix='/auth', tags=["auth"])    
api_router.include_router(wallets.router, prefix="/wallets", tags=["wallets"])