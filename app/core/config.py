import os
from pydantic import BaseSettings, field_validator

class Settings(BaseSettings):
    PROJECT_NAME: str
    API_V1_STR: str = ''
    APIDOCS_NAME: str = ''  # must be evaluated by validator
    SECRET_KEY: bytes = os.urandom(32)
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 43200 / 60  # There are seconds in the specs
    REFRESH_TOKEN_EXPIRE_MINUTES: int = 30240  # Three weeks
    ADMIN_ACCESS_TOKEN_EXPIRE_MINUTES: int = 720  # Same as above 43200 / 60
    ADMIN_REFRESH_TOKEN_EXPIRE_MINUTES: int = 30420  # Three weeks
    # database info
    POSTGRES_USER: str
    POSTGRES_PASSWORD: str
    POSTGRES_HOST: str = ''
    POSTGRES_DB: str
    POSTGRES_SOCKET: str = ''
    POSTGRES_PORT: int
    SQLALCHEMY_DATABASE_URI: str = ''  # must be evaluated by validator
    # database pool settings
    SQLALCHEMY_DATABASE_POOL_SIZE: int = 20  # at LOW load: total = pool_size
    SQLALCHEMY_DATABASE_MAX_OVERFLOW: int = 10  # at PEAK load: total = pool_size + max_overflow
    SQLALCHEMY_DATABASE_POOL_RECYCLE: int = 30  # automatically close stale connections after this time
    SQLALCHEMY_DATABASE_POOL_TIMEOUT: int = 30  # how long to wait for connection to be open

    # Redis info
    REDIS_SCHEME: str = 'redis'  # redis or rediss for scheme://
    REDIS_HOST: str = 'localhost'
    REDIS_PORT: int = 6379
    REDIS_USERNAME: str
    REDIS_PASSWORD: str
    REDIS_URI: str = ''  # must be evaluated by validator

    @field_validator('SQLALCHEMY_DATABASE_URI', always=True, pre=True)
    def form_postgres_dsn(cls, value, values):  # noqa
        pg_user = values['POSTGRES_USER']
        pg_password = values['POSTGRES_PASSWORD']
        pg_host = values['POSTGRES_HOST']
        pg_db = values['POSTGRES_DB']
        pg_port = values['POSTGRES_PORT']
        pg_sock = values['POSTGRES_SOCKET']
        base_uri = f'postgresql://{pg_user}:{pg_password}@{pg_host}/{pg_db}'
        if pg_host:
            args_part = f'?port={pg_port}' if pg_port else ''
        else:
            args_part = f'?host={pg_sock}'
        return f'{base_uri}{args_part}'

    @field_validator('REDIS_URI', always=True, pre=True)
    def form_redis_dsn(cls, value, values):  # noqa
        scheme = values['REDIS_SCHEME']
        user = values['REDIS_USERNAME']
        password = values['REDIS_PASSWORD']
        host = values['REDIS_HOST']
        port = values['REDIS_PORT']
        return f'{scheme}://{user}:{password}@{host}:{port}'

    @field_validator('API_V1_STR', always=True, pre=True)
    def form_api_root(cls, value, values):
        project = values['PROJECT_NAME'].lower()
        return f'/{project}api'

config = Settings()