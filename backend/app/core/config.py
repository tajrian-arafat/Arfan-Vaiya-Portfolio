from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "Portfolio Platform API"
    debug: bool = True
    api_prefix: str = "/api"
    secret_key: str = "dev-secret-change-in-production"
    access_token_expire_minutes: int = 10080
    refresh_token_expire_days: int = 7
    database_url: str = "sqlite:///./data/portfolio.db"
    media_root: str = "./storage/media"
    media_url_prefix: str = "/media"
    cors_origins: str = "http://localhost:8080,http://localhost:8081,http://127.0.0.1:8080"
    preview_token_expire_minutes: int = 60
    max_upload_size_mb: int = 10
    demo_mode: bool = True

    @property
    def cors_origin_list(self) -> list[str]:
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
