from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from ..core.websocket import manager

router = APIRouter(prefix="/ws", tags=["General WS"])

@router.websocket("/admin")
async def websocket_admin(websocket: WebSocket):
    """
    WebSocket for admin notifications (new orders, bookings).
    """
    await manager.connect(websocket, "admin")
    try:
        while True:
            # Admins usually just listen, but we keep the connection open
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket, "admin")

@router.websocket("/tables")
async def websocket_tables(websocket: WebSocket):
    """
    WebSocket for frontend clients to receive real-time table status updates.
    """
    await manager.connect(websocket, "tables")
    try:
        while True:
            # Clients just listen for broadcasts
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket, "tables")
