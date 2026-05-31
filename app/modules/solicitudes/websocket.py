# app/modules/solicitudes/websocket.py

print("✅ websocket.py cargado")

from fastapi import APIRouter, WebSocket, WebSocketDisconnect

from app.websockets.manager import manager

router = APIRouter()


@router.websocket("/ws/solicitudes/{solicitud_id}")
async def websocket_solicitud(
    websocket: WebSocket,
    solicitud_id: int,
):
    print(
        f"🔥 Intentando conectar WebSocket | solicitud={solicitud_id}"
    )

    try:
        await manager.connect(
            solicitud_id,
            websocket,
        )

        print(
            f"✅ WebSocket conectado | solicitud={solicitud_id}"
        )

        await websocket.send_json({
            "type": "connection_success",
            "solicitud_id": solicitud_id,
            "message": "Conectado correctamente",
        })

        print(
            f"📤 connection_success enviado | solicitud={solicitud_id}"
        )

        while True:
            data = await websocket.receive_text()

            print(
                f"📩 Mensaje recibido | solicitud={solicitud_id} | data={data}"
            )

            await websocket.send_json({
                "type": "echo",
                "solicitud_id": solicitud_id,
                "message": data,
            })

            print(
                f"📤 Echo enviado | solicitud={solicitud_id}"
            )

    except WebSocketDisconnect:
        print(
            f"❌ WebSocketDisconnect | solicitud={solicitud_id}"
        )

        manager.disconnect(
            solicitud_id,
            websocket,
        )

    except Exception as e:
        print(
            f"🚨 ERROR WEBSOCKET | solicitud={solicitud_id} | error={e}"
        )

        manager.disconnect(
            solicitud_id,
            websocket,
        )