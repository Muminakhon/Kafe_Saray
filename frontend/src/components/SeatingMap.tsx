import React, { useState, useEffect, useRef } from 'react';
import api from '../api/client';
import { Sofa, Square, Info, Loader2 } from 'lucide-react';
import { useWebSocket } from '../hooks/useWebSocket';

interface Table {
    id: number;
    number: string;
    capacity: number;
    x: number;
    y: number;
    width: number;
    height: number;
    type: string;
    shape: string;
    is_available: boolean;
    zone_id: number;
}

interface Zone {
    id: number;
    name: string;
}

interface SeatingMapProps {
    bookingTime: string;
    onTableSelect: (tableId: number | null) => void;
    selectedTableId: number | null;
}

const SeatingMap: React.FC<SeatingMapProps> = ({ bookingTime, onTableSelect, selectedTableId }) => {
    const [zones, setZones] = useState<Zone[]>([]);
    const [activeZoneId, setActiveZoneId] = useState<number | null>(null);
    const [tables, setTables] = useState<Table[]>([]);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState<string | null>(null);

    const { lastMessage } = useWebSocket('/ws/tables');
    const lastProcessedMessageRef = useRef<any>(null);

    useEffect(() => {
        if (lastMessage && lastMessage.type === 'TABLE_STATUS_CHANGED') {
            setTables(prev => prev.map(t =>
                t.id === lastMessage.table_id
                    ? { ...t, is_available: lastMessage.status === 'FREE' }
                    : t
            ));

            if (lastProcessedMessageRef.current !== lastMessage) {
                if (selectedTableId === lastMessage.table_id && lastMessage.status === 'BOOKED') {
                    onTableSelect(null);
                    alert('К сожалению, этот столик только что забронировали. Пожалуйста, выберите другой.');
                }
                lastProcessedMessageRef.current = lastMessage;
            }
        }
    }, [lastMessage, selectedTableId, onTableSelect]);

    useEffect(() => {
        const fetchZones = async () => {
            try {
                const res = await api.get('/zones/');
                setZones(res.data);
                if (res.data.length > 0) setActiveZoneId(res.data[0].id);
            } catch (err: any) {
                console.error("Failed to fetch zones", err);
                setError("Ошибка при загрузке зон");
            }
        };
        fetchZones();
    }, []);

    useEffect(() => {
        const fetchAvailability = async () => {
            if (!bookingTime) return;
            setLoading(true);
            setError(null);
            try {
                const res = await api.get(`/tables/availability?time=${bookingTime}`);
                if (res.data && Array.isArray(res.data)) {
                    setTables(res.data);
                    console.log(`Loaded ${res.data.length} tables`);
                } else {
                    setError("Некорректный ответ от сервера");
                }
            } catch (err: any) {
                console.error("Failed to fetch availability", err);
                setError("Ошибка при получении доступности столиков");
            } finally {
                setLoading(false);
            }
        };
        fetchAvailability();
    }, [bookingTime]);

    const activeTables = tables.filter(t => t.zone_id === activeZoneId);

    return (
        <div className="saray-map-container">
            {error && (
                <div className="bg-red-500/10 text-red-400 p-4 rounded-xl border border-red-500/20 text-center text-sm mb-4">
                    {error}
                </div>
            )}

            <div className="saray-map-tabs">
                {zones.map(z => (
                    <button
                        key={z.id}
                        onClick={() => { setActiveZoneId(z.id); onTableSelect(null); }}
                        className={`saray-map-tab ${activeZoneId === z.id ? 'active' : ''}`}
                    >
                        {z.name}
                    </button>
                ))}
            </div>

            <div className="saray-map-area">
                {loading && (
                    <div className="saray-map-loader">
                        <Loader2 className="animate-spin text-[#d7a44f]" size={40} />
                        <p className="font-bold tracking-widest text-xs uppercase mt-2">Подбираем столики...</p>
                    </div>
                )}

                {!loading && activeTables.length === 0 && !error && (
                    <div className="absolute inset-0 flex flex-col items-center justify-center text-gray-500 gap-4">
                        <Info size={48} className="opacity-20" />
                        <p className="italic">В этой зоне пока нет столиков или они на профилактике.</p>
                    </div>
                )}

                <div className="saray-map-viewport">
                    <div className="saray-map-grid" style={{ width: '1300px', height: '600px', position: 'relative' }}>
                        {activeTables.map(t => {
                            const isSelected = selectedTableId === t.id;
                            const isSofa = t.type === 'SOFA';
                            const isRound = t.shape === 'ROUND';

                            return (
                                <div
                                    key={t.id}
                                    onClick={() => t.is_available && onTableSelect(isSelected ? null : t.id)}
                                    className={`saray-table-node ${isSofa ? 'sofa' : 'standard'} ${isSelected ? 'selected' : ''} ${!t.is_available ? 'occupied' : ''}`}
                                    style={{
                                        left: `${t.x}px`,
                                        top: `${t.y}px`,
                                        width: isSofa ? '135px' : '95px',
                                        height: '95px',
                                        borderRadius: isRound ? '50%' : isSofa ? '30px' : '16px',
                                        zIndex: 100,
                                        boxShadow: isSelected ? '0 0 25px rgba(255, 255, 240, 0.6)' : '0 2px 10px rgba(0, 0, 0, 0.3)'
                                    }}
                                    title={`${t.type === 'SOFA' ? 'Диван' : 'Стол'} ${t.number} (${t.capacity} чел.)`}
                                >
                                    <div className="node-icon" style={{ color: 'black' }}>
                                        {isSofa ? <Sofa size={24} /> : <Square size={20} />}
                                    </div>
                                    <div className="node-number" style={{ color: 'black' }}>{t.number}</div>
                                    <div className="node-cap" style={{ color: 'black', fontWeight: 'bold' }}>{t.capacity} мест</div>

                                    {!t.is_available && <div className="node-status">Занят</div>}
                                </div>
                            );
                        })}
                    </div>
                </div>
            </div>

            <div className="saray-map-legend">
                <div className="legend-item">
                    <div className="legend-dot free"></div>
                    <span>Свободно</span>
                </div>
                <div className="legend-item">
                    <div className="legend-dot occupied"></div>
                    <span>Занято</span>
                </div>
                <div className="legend-item">
                    <div className="legend-dot selected"></div>
                    <span>Ваш выбор</span>
                </div>
                <div className="legend-item info">
                    <Info size={14} />
                    <span>Прокрутите карту, чтобы увидеть все столики</span>
                    <span className="ml-2 text-[10px] opacity-40">({activeTables.length} объектов)</span>
                </div>
            </div>
        </div>
    );
};

export default SeatingMap;
