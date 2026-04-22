from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime
from .models import ChatSender


class ChatMessageCreate(BaseModel):
    content: str
    session_id: Optional[int] = None


class ChatMessageRead(BaseModel):
    sender: ChatSender
    content: str
    created_at: datetime

    class Config:
        from_attributes = True


class ChatSessionRead(BaseModel):
    id: int
    messages: List[ChatMessageRead]

    class Config:
        from_attributes = True


class AiResponse(BaseModel):
    response: str
    session_id: int


class AiLogRead(BaseModel):
    id: int
    action: str
    details: Optional[str] = None
    timestamp: datetime
    user_id: Optional[int] = None

    class Config:
        from_attributes = True
