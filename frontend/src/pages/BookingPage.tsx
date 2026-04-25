import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Calendar, CheckCircle2, Clock, MapPin, Users } from 'lucide-react';
import api from '../api/client';
import { useAuth } from '../context/AuthContext';
import SeatingMap from '../components/SeatingMap';

type SelectedTable = {
    id: number;
    number: string;
};

const BookingPage: React.FC = () => {
    const { user, isLoading } = useAuth();
    const navigate = useNavigate();
    const [date, setDate] = useState(new Date().toISOString().split('T')[0]);
    const [time, setTime] = useState('18:00');
    const [guests, setGuests] = useState(2);
    const [selectedTable, setSelectedTable] = useState<SelectedTable | null>(null);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    const bookingTimeISO = date && time ? new Date(`${date}T${time}:00`).toISOString() : '';
    const formattedGuests = `${guests} ${guests === 1 ? 'гость' : guests < 5 ? 'гостя' : 'гостей'}`;
    const selectedTableId = selectedTable?.id ?? null;

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        if (isLoading) return;

        if (!user) {
            navigate('/login');
            return;
        }

        if (!selectedTableId) {
            setError('Пожалуйста, выберите столик на карте');
            return;
        }

        setLoading(true);
        setError('');

        try {
            await api.post('/bookings/', {
                table_id: selectedTableId,
                booking_time: bookingTimeISO,
                guest_count: guests,
                duration_minutes: 120
            });
            navigate('/profile');
        } catch (err: any) {
            console.error(err);
            setError(err.response?.data?.detail || 'Ошибка при бронировании');
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="min-h-screen bg-[#0a0a0a] text-white">
            <div className="container mx-auto px-4 py-10 lg:py-12">
                <div className="mx-auto max-w-7xl">
                    <div className="saray-header-section">
                        <h1 className="saray-header-title">Бронирование столиков</h1>
                        <p className="saray-header-desc">
                            Выберите дату визита, посмотрите актуальную схему зала и закрепите удобный столик
                            заранее.
                        </p>
                    </div>

                    <div className="saray-booking-layout">
                        <section className="saray-booking-map-shell">
                            <div className="saray-section-head">
                                <div>
                                    <p className="saray-section-eyebrow">Схема зала</p>
                                    <h2 className="saray-section-title">Выберите стол на карте</h2>
                                </div>
                                <div className="saray-section-chip">
                                    <MapPin size={16} />
                                    <span>Статус обновляется онлайн</span>
                                </div>
                            </div>

                            <div className="saray-booking-map-frame">
                                <SeatingMap
                                    bookingTime={bookingTimeISO}
                                    guests={guests}
                                    onTableSelect={setSelectedTable}
                                    selectedTableId={selectedTableId}
                                />
                            </div>
                        </section>

                        <aside className="saray-booking-sidebar">
                            <form onSubmit={handleSubmit} className="saray-booking-card">
                                <div className="saray-card-head">
                                    <p className="saray-section-eyebrow">Детали визита</p>
                                    <h2>Бронирование</h2>
                                    <p className="saray-card-subtitle">
                                        Заполните параметры визита, затем выберите свободный столик на схеме.
                                    </p>
                                </div>

                                {error && <div className="saray-inline-alert">{error}</div>}

                                <div className="saray-booking-summary">
                                    <div className="saray-summary-item">
                                        <Calendar size={16} />
                                        <div>
                                            <span>Дата</span>
                                            <strong>{date || 'Не выбрана'}</strong>
                                        </div>
                                    </div>
                                    <div className="saray-summary-item">
                                        <Clock size={16} />
                                        <div>
                                            <span>Время</span>
                                            <strong>{time}</strong>
                                        </div>
                                    </div>
                                    <div className="saray-summary-item">
                                        <Users size={16} />
                                        <div>
                                            <span>Гости</span>
                                            <strong>{formattedGuests}</strong>
                                        </div>
                                    </div>
                                </div>

                                <div className="saray-form-field">
                                    <label className="saray-form-label">
                                        <Calendar size={18} /> Дата
                                    </label>
                                    <input
                                        type="date"
                                        required
                                        className="saray-input-premium"
                                        value={date}
                                        onChange={e => {
                                            setDate(e.target.value);
                                            setSelectedTable(null);
                                        }}
                                    />
                                </div>

                                <div className="grid grid-cols-2 gap-4 mb-6">
                                    <div className="saray-form-field mb-0">
                                        <label className="saray-form-label">
                                            <Clock size={16} /> Время
                                        </label>
                                        <input
                                            type="time"
                                            required
                                            className="saray-input-premium"
                                            value={time}
                                            onChange={e => {
                                                setTime(e.target.value);
                                                setSelectedTable(null);
                                            }}
                                        />
                                    </div>
                                    <div className="saray-form-field mb-0">
                                        <label className="saray-form-label">
                                            <Users size={16} /> Гости
                                        </label>
                                        <input
                                            type="number"
                                            min="1"
                                            max="12"
                                            required
                                            className="saray-input-premium"
                                            value={guests}
                                            onChange={e => {
                                                setGuests(parseInt(e.target.value, 10) || 1);
                                                setSelectedTable(null);
                                            }}
                                        />
                                    </div>
                                </div>

                                <div className={`saray-status-bubble ${selectedTableId ? 'ready' : 'pending'}`}>
                                    <p className="text-sm font-semibold flex items-center gap-2">
                                        {selectedTableId ? <CheckCircle2 size={16} /> : <MapPin size={16} />}
                                        {selectedTableId ? 'Столик выбран' : 'Выберите столик на карте'}
                                    </p>
                                    <p className="saray-status-note">
                                        {selectedTable
                                            ? `Столик №${selectedTable.number} готов к подтверждению брони.`
                                            : 'На схеме отображаются свободные места на выбранные дату и время.'}
                                    </p>
                                </div>

                                <button
                                    type="submit"
                                    disabled={loading || !selectedTableId}
                                    className="saray-btn-submit"
                                >
                                    {loading ? 'Оформляем...' : 'Забронировать'}
                                </button>

                                <p className="saray-policy-text">Стандартная длительность брони: 2 часа</p>
                            </form>
                        </aside>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default BookingPage;
