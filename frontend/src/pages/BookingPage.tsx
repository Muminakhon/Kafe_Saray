import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import api from '../api/client';
import { useAuth } from '../context/AuthContext';
import SeatingMap from '../components/SeatingMap';
import { Calendar, Users, Clock, MapPin } from 'lucide-react';

const BookingPage: React.FC = () => {
    const { user } = useAuth();
    const navigate = useNavigate();
    const [date, setDate] = useState(new Date().toISOString().split('T')[0]);
    const [time, setTime] = useState('18:00');
    const [guests, setGuests] = useState(2);
    const [selectedTableId, setSelectedTableId] = useState<number | null>(null);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    const bookingTimeISO = date && time ? new Date(`${date}T${time}:00`).toISOString() : '';

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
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
            const bookingData = {
                table_id: selectedTableId,
                booking_time: bookingTimeISO,
                guest_count: guests,
                duration_minutes: 120
            };

            await api.post('/bookings/', bookingData);
            navigate('/profile');
        } catch (err: any) {
            console.error(err);
            setError(err.response?.data?.detail || 'Ошибка при бронировании');
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="container mx-auto px-4 py-12 bg-[#0a0a0a] min-h-screen text-white">
            <div className="max-w-6xl mx-auto">
                <div className="saray-header-section">
                    <h1 className="saray-header-title">Бронирование столиков</h1>
                    <p className="saray-header-desc">
                        Выберите идеальное место для вашего вечера в Saray. Зал или терраса — комфорт гарантирован.
                    </p>
                </div>

                <div className="grid grid-cols-1 lg:grid-cols-3 gap-10 items-start">
                    {/* КАРТА */}
                    <div className="lg:col-span-2 order-2 lg:order-1">
                        <div className="bg-[#141414] rounded-2xl p-6 border border-[#d7a44f]/20 shadow-2xl">
                            <div className="flex items-center gap-3 mb-6">
                                <MapPin className="text-[#d7a44f]" />
                                <h2 className="text-xl font-bold">Карта заведения</h2>
                            </div>
                            <SeatingMap
                                bookingTime={bookingTimeISO}
                                onTableSelect={setSelectedTableId}
                                selectedTableId={selectedTableId}
                            />
                        </div>
                    </div>

                    {/* ФОРМА */}
                    <div className="order-1 lg:order-2">
                        <form onSubmit={handleSubmit} className="saray-booking-card">
                            <h2>Детали визита</h2>

                            {error && (
                                <div className="bg-red-500/10 text-red-400 p-4 rounded-xl mb-6 text-sm border border-red-500/20 animate-shake">
                                    {error}
                                </div>
                            )}

                            <div className="saray-form-field">
                                <label className="saray-form-label">
                                    <Calendar size={18} /> Дата
                                </label>
                                <input
                                    type="date"
                                    required
                                    className="saray-input-premium"
                                    value={date}
                                    onChange={e => { setDate(e.target.value); setSelectedTableId(null); }}
                                />
                            </div>

                            <div className="grid grid-cols-2 gap-5 mb-6">
                                <div className="saray-form-field mb-0">
                                    <label className="saray-form-label">
                                        <Clock size={16} /> Время
                                    </label>
                                    <input
                                        type="time"
                                        required
                                        className="saray-input-premium"
                                        value={time}
                                        onChange={e => { setTime(e.target.value); setSelectedTableId(null); }}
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
                                        onChange={e => setGuests(parseInt(e.target.value))}
                                    />
                                </div>
                            </div>

                            <div className={`saray-status-bubble ${selectedTableId ? 'ready' : 'pending'}`}>
                                <p className="text-sm font-bold flex items-center gap-2">
                                    {selectedTableId ? (
                                        <>✨ Столик выбран!</>
                                    ) : (
                                        <>📍 Выберите стол на карте</>
                                    )}
                                </p>
                                {selectedTableId && (
                                    <p className="text-[11px] mt-1 opacity-80 uppercase tracking-tighter font-extrabold text-white">
                                        Вы выбрали идеальное место. Завершите бронирование.
                                    </p>
                                )}
                            </div>

                            <button
                                type="submit"
                                disabled={loading || !selectedTableId}
                                className="saray-btn-submit"
                            >
                                {loading ? 'Оформляем...' : 'Забронировать'}
                            </button>

                            <p className="saray-policy-text">
                                Гарантированное время брони: 2 часа
                            </p>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default BookingPage;
