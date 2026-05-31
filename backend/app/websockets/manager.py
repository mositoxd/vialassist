# app/websockets/manager.py

from fastapi import WebSocket
from typing import Dict, List
import json


class WebSocketManager:
    def __init__(self):
        # solicitud_id -> lista de conexiones
        self.active_connections: Dict[int, List[WebSocket]] = {}

    async def connect(
        self,
        solicitud_id: int,
        websocket: WebSocket,
    ):
        await websocket.accept()

        if solicitud_id not in self.active_connections:
            self.active_connections[solicitud_id] = []

        self.active_connections[solicitud_id].append(websocket)

        print(
            f"WS conectado | solicitud={solicitud_id} | "
            f"total={len(self.active_connections[solicitud_id])}"
        )

    def disconnect(
        self,
        solicitud_id: int,
        websocket: WebSocket,
    ):
        if solicitud_id not in self.active_connections:
            return

        try:
            self.active_connections[solicitud_id].remove(websocket)
        except ValueError:
            pass

        if not self.active_connections[solicitud_id]:
            del self.active_connections[solicitud_id]

        print(
            f"WS desconectado | solicitud={solicitud_id}"
        )

    async def send_to_solicitud(
        self,
        solicitud_id: int,
        data: dict,
    ):
        """
        Envía un mensaje a TODOS los conectados
        de una solicitud específica.
        """

        connections = self.active_connections.get(
            solicitud_id,
            [],
        )

        disconnected = []

        for connection in connections:
            try:
                await connection.send_json(data)
            except Exception:
                disconnected.append(connection)

        for connection in disconnected:
            self.disconnect(
                solicitud_id,
                connection,
            )

    async def broadcast_to_solicitud(
        self,
        solicitud_id: int,
        data: dict,
    ):
        await self.send_to_solicitud(
            solicitud_id,
            data,
        )

    def total_connections(self) -> int:
        return sum(
            len(connections)
            for connections in self.active_connections.values()
        )

    def get_stats(self):
        return {
            "salas": len(self.active_connections),
            "conexiones": self.total_connections(),
        }


manager = WebSocketManager()