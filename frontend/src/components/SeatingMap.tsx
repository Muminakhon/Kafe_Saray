import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Info, Loader2, Sofa, Square } from 'lucide-react';
import api from '../api/client';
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
    guests: number;
    onTableSelect: (table: { id: number; number: string } | null) => void;
    selectedTableId: number | null;
}

const SLOT_DURATION_MINUTES = 120;

const parseTimestamp = (value: unknown): number | null => {
    if (typeof value !== 'string' || !value) return null;

    const normalized = value.includes('T') ? value : value.replace(' ', 'T');
    const hasTimezone = /([zZ]|[+-]\d{2}:?\d{2})$/.test(normalized);
    const timestamp = Date.parse(hasTimezone ? normalized : `${normalized}Z`);
    return Number.isNaN(timestamp) ? null : timestamp;
};

const eventTouchesCurrentSlot = (message: any, bookingTime: string) => {
    const currentStart = parseTimestamp(bookingTime);
    const eventStart = parseTimestamp(message?.booking_time);

    if (currentStart === null || eventStart === null) {
        return true;
    }

    const currentEnd = currentStart + SLOT_DURATION_MINUTES * 60 * 1000;
    const eventDuration = Number(message?.duration_minutes) > 0 ? Number(message.duration_minutes) : SLOT_DURATION_MINUTES;
    const eventEnd = eventStart + eventDuration * 60 * 1000;

    return currentStart < eventEnd && currentEnd > eventStart;
};

const SeatingMap: React.FC<SeatingMapProps> = ({ bookingTime, guests, onTableSelect, selectedTableId }) => {
    const [zones, setZones] = useState<Zone[]>([]);
    const [activeZoneId, setActiveZoneId] = useState<number | null>(null);
    const [tables, setTables] = useState<Table[]>([]);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState<string | null>(null);
    const [liveNotice, setLiveNotice] = useState<string | null>(null);

    const { lastMessage } = useWebSocket('/ws/tables');
    const lastProcessedMessageRef = useRef<any>(null);

    const fetchAvailability = useCallback(async ({ showLoader = true } = {}) => {
        if (!bookingTime) return;

        if (showLoader) {
            setLoading(true);
        }
        setError(null);
        setLiveNotice(null);

        try {
            const res = await api.get('/tables/availability', {
                params: { time: bookingTime, guest_count: guests }
            });
            if (Array.isArray(res.data)) {
                setTables(res.data);
            } else {
                setError('РќРµРєРѕСЂСЂРµРєС‚РЅС‹Р№ РѕС‚РІРµС‚ РѕС‚ СЃРµСЂРІРµСЂР°');
            }
        } catch (err: any) {
            console.error('Failed to fetch availability', err);
            setError('РћС€РёР±РєР° РїСЂРё РїРѕР»СѓС‡РµРЅРёРё РґРѕСЃС‚СѓРїРЅРѕСЃС‚Рё СЃС‚РѕР»РёРєРѕРІ');
        } finally {
            if (showLoader) {
                setLoading(false);
            }
        }
    }, [bookingTime, guests]);

    useEffect(() => {
        if (lastMessage && lastMessage.type === 'TABLE_STATUS_CHANGED') {
            if (lastProcessedMessageRef.current !== lastMessage) {
                const touchesCurrentSlot = eventTouchesCurrentSlot(lastMessage, bookingTime);

                if (touchesCurrentSlot) {
                    fetchAvailability({ showLoader: false });
                }

                if (
                    touchesCurrentSlot &&
                    selectedTableId === lastMessage.table_id &&
                    lastMessage.status === 'BOOKED'
                ) {
                    onTableSelect(null);
                    setLiveNotice('Выбранный столик только что заняли. Пожалуйста, выберите другой.');
                }
                lastProcessedMessageRef.current = lastMessage;
            }
        }
    }, [bookingTime, fetchAvailability, lastMessage, onTableSelect, selectedTableId]);

    useEffect(() => {
        const fetchZones = async () => {
            try {
                const res = await api.get('/zones/');
                setZones(res.data);
                if (res.data.length > 0) {
                    setActiveZoneId(res.data[0].id);
                }
            } catch (err: any) {
                console.error('Failed to fetch zones', err);
                setError('Ошибка при загрузке зон');
            }
        };

        fetchZones();
    }, []);

    useEffect(() => {
        const fetchAvailability = async () => {
            if (!bookingTime) return;

            setLoading(true);
            setError(null);
            setLiveNotice(null);

            try {
                const res = await api.get('/tables/availability', {
                    params: { time: bookingTime, guest_count: guests }
                });
                if (Array.isArray(res.data)) {
                    setTables(res.data);
                } else {
                    setError('Некорректный ответ от сервера');
                }
            } catch (err: any) {
                console.error('Failed to fetch availability', err);
                setError('Ошибка при получении доступности столиков');
            } finally {
                setLoading(false);
            }
        };

        fetchAvailability();
    }, [bookingTime, guests]);

    const activeTables = tables.filter(table => table.zone_id === activeZoneId);
    const freeTablesCount = activeTables.filter(table => table.is_available).length;

    return (
        <div className="saray-map-container">
            {(error || liveNotice) && (
                <div className={`saray-map-notice ${error ? 'error' : ''}`}>
                    <Info size={16} />
                    <span>{error || liveNotice}</span>
                </div>
            )}

            <div className="saray-map-toolbar">
                <div className="saray-map-tabs">
                    {zones.map(zone => (
                        <button
                            key={zone.id}
                            type="button"
                            onClick={() => {
                                setActiveZoneId(zone.id);
                                onTableSelect(null);
                            }}
                            className={`saray-map-tab ${activeZoneId === zone.id ? 'active' : ''}`}
                        >
                            {zone.name}
                        </button>
                    ))}
                </div>

                <div className="saray-map-meta">
                    <span>{freeTablesCount} свободно</span>
                    <span>{activeTables.length} всего</span>
                </div>
            </div>

            <div className="saray-map-area">
                {loading && (
                    <div className="saray-map-loader">
                        <Loader2 className="animate-spin text-[#d7a44f]" size={32} />
                        <p>Подбираем доступные столики...</p>
                    </div>
                )}

                {!loading && activeTables.length === 0 && !error && (
                    <div className="absolute inset-0 flex flex-col items-center justify-center text-gray-500 gap-4">
                        <Info size={40} className="opacity-25" />
                        <p className="max-w-md text-center text-sm leading-6">
                            В этой зоне пока нет доступных столиков на выбранное время.
                        </p>
                    </div>
                )}

                <div className="saray-map-viewport">
                    <div className="saray-map-grid" style={{ width: '1300px', height: '600px', position: 'relative' }}>
                        {activeTables.map(table => {
                            const isSelected = selectedTableId === table.id;
                            const isSofa = table.type === 'SOFA';
                            const isRound = table.shape === 'ROUND';
                            const nodeWidth = table.width > 1 ? table.width * 92 : isSofa ? 96 : 84;
                            const nodeHeight = table.height > 1 ? table.height * 92 : 84;

                            return (
                                <div
                                    key={table.id}
                                    onClick={() =>
                                        table.is_available &&
                                        onTableSelect(isSelected ? null : { id: table.id, number: table.number })
                                    }
                                    className={`saray-table-node ${isSofa ? 'sofa' : 'standard'} ${isSelected ? 'selected' : ''} ${!table.is_available ? 'occupied' : ''}`}
                                    style={{
                                        left: `${table.x}px`,
                                        top: `${table.y}px`,
                                        width: `${nodeWidth}px`,
                                        height: `${nodeHeight}px`,
                                        borderRadius: isRound ? '50%' : isSofa ? '26px' : '18px'
                                    }}
                                    title={`${table.type === 'SOFA' ? 'Диван' : 'Стол'} ${table.number} (${table.capacity} мест)`}
                                >
                                    <div className="node-icon">
                                        {isSofa ? <Sofa size={22} /> : <Square size={18} />}
                                    </div>
                                    <div className="node-number">{table.number}</div>
                                    <div className="node-cap">{table.capacity} мест</div>

                                    {!table.is_available && <div className="node-status">Занят</div>}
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
                    <span>Карту можно прокручивать, чтобы увидеть весь зал.</span>
                </div>
            </div>
        </div>
    );
};

export default SeatingMap;
