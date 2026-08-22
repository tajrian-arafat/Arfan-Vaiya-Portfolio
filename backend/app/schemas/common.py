from datetime import datetime
from typing import Generic, TypeVar

from pydantic import BaseModel, ConfigDict, EmailStr, Field

T = TypeVar("T")


class ApiResponse(BaseModel, Generic[T]):
    data: T


class ApiError(BaseModel):
    code: str
    message: str
    details: list[str] = Field(default_factory=list)


class ErrorResponse(BaseModel):
    error: ApiError


class MediaOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    filename: str
    original_name: str
    mime_type: str
    size_bytes: int
    alt_text: str | None = None
    url: str


class TimestampOut(BaseModel):
    created_at: datetime
    updated_at: datetime


class PublishableOut(BaseModel):
    status: str
    sort_order: int
    published_at: datetime | None = None
