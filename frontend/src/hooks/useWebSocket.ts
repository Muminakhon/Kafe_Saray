import { useEffect, useRef, useState, useCallback } from 'react';

export type WSMessage = {
    type: string;
    [key: string]: any;
};

export function useWebSocket(url: string | null) {
    const [lastMessage, setLastMessage] = useState<WSMessage | null>(null);
    const [readyState, setReadyState] = useState<number>(WebSocket.CLOSED);
    const socketRef = useRef<WebSocket | null>(null);

    const connect = useCallback(() => {
        if (!url) return;

        // Auto-prepend ws:// if not present and handle relative URLs if needed
        const socketUrl = url.startsWith('ws')
            ? url
            : `${window.location.protocol === 'https:' ? 'wss:' : 'ws:'}//${window.location.host}${url}`;

        const socket = new WebSocket(socketUrl);
        socketRef.current = socket;

        socket.onopen = () => {
            setReadyState(WebSocket.OPEN);
            console.log('WS Connected:', socketUrl);
        };

        socket.onclose = () => {
            setReadyState(WebSocket.CLOSED);
            console.log('WS Disconnected:', socketUrl);
            // Auto-reconnect after 3 seconds
            setTimeout(connect, 3000);
        };

        socket.onmessage = (event) => {
            try {
                const data = JSON.parse(event.data);
                setLastMessage(data);
            } catch (err) {
                console.error('WS Message Parse Error:', err);
            }
        };

        socket.onerror = (err) => {
            console.error('WS Error:', err);
        };
    }, [url]);

    useEffect(() => {
        if (url) {
            connect();
        }
        return () => {
            if (socketRef.current) {
                socketRef.current.close();
            }
        };
    }, [url, connect]);

    const sendMessage = useCallback((message: any) => {
        if (socketRef.current && socketRef.current.readyState === WebSocket.OPEN) {
            socketRef.current.send(JSON.stringify(message));
        } else {
            console.warn('WS Not Open. Message not sent:', message);
        }
    }, []);

    return { lastMessage, readyState, sendMessage };
}
