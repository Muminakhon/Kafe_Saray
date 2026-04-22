import React, { useEffect, useState } from 'react';
import api from '../api/client';
import { useAuth } from '../context/AuthContext';
import { ShoppingBag, Calendar, User as UserIcon, Clock, MapPin, AlertCircle } from 'lucide-react';

interface Order {
    id: number;
    total_amount: number;
    status: string;
    created_at: string;
    items: any[];
}

interface Booking {
    id: number;
    booking_time: string;
    status: string;
    guest_count: number;
    table_id: number;
    table_number: string;
}

const ProfilePage: React.FC = () => {
    const { user } = useAuth();
    const [orders, setOrders] = useState<Order[]>([]);
    const [bookings, setBookings] = useState<Booking[]>([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        const fetchData = async () => {
            try {
                const [ordersRes, bookingsRes] = await Promise.all([
                    api.get<Order[]>('/orders/my'),
                    api.get<Booking[]>('/bookings/my')
                ]);
                setOrders(ordersRes.data);
                setBookings(bookingsRes.data);
            } catch (error) {
                console.error(error);
            } finally {
                setLoading(false);
            }
        };

        if (user) fetchData();
    }, [user]);

    const getStatusBadge = (status: string) => {
        const s = status.toUpperCase();
        if (s === 'PENDING') return <span className="status-badge status-pending">В ожидании</span>;
        if (s === 'CONFIRMED' || s === 'COMPLETED') return <span className="status-badge status-confirmed">Подтверждено</span>;
        if (s === 'CANCELLED') return <span className="status-badge status-cancelled">Отменено</span>;
        return <span className="status-badge">{status}</span>;
    };

    if (loading) return (
        <div className="saray-profile-container flex items-center justify-center">
            <div className="text-[#d7a44f] flex flex-col items-center gap-4">
                <Clock className="animate-spin" size={48} />
                <p className="font-bold tracking-widest text-xs uppercase">Загружаем профиль...</p>
            </div>
        </div>
    );

    return (
        <div className="saray-profile-container">
            {/* PROFILE INFO */}
            <div className="saray-profile-info">
                <div className="saray-avatar-large">
                    {user?.full_name?.charAt(0) || user?.email?.charAt(0).toUpperCase()}
                </div>
                <div className="text-center">
                    <h1 className="saray-profile-name">{user?.full_name || 'Гость'}</h1>
                    <p className="text-white/60 text-sm mt-1">{user?.email}</p>
                </div>

                <div className="flex gap-4 mt-2">
                    <div className="bg-white/5 border border-white/10 px-4 py-2 rounded-xl text-xs text-white/80 flex items-center gap-2">
                        <UserIcon size={14} className="text-[#d7a44f]" />
                        Личный кабинет
                    </div>
                </div>
            </div>

            <div className="saray-grid-section">
                {/* BOOKINGS */}
                <div className="saray-section-card">
                    <h2 className="saray-section-title">
                        <Calendar className="text-[#d7a44f]" size={20} />
                        Мои бронирования
                    </h2>

                    {bookings.length === 0 ? (
                        <div className="text-center py-10 text-white/40">
                            <AlertCircle className="mx-auto mb-3 opacity-20" size={48} />
                            <p>У вас пока нет активных бронирований</p>
                        </div>
                    ) : (
                        <div className="saray-list-wrapper">
                            {bookings.map(booking => (
                                <div key={booking.id} className="saray-list-item">
                                    <div className="flex justify-between items-start mb-3">
                                        <div className="flex items-center gap-3">
                                            <div className="w-10 h-10 rounded-lg bg-[#d7a44f]/10 border border-[#d7a44f]/20 flex items-center justify-center text-[#d7a44f]">
                                                <MapPin size={18} />
                                            </div>
                                            <div>
                                                <h3 className="font-bold text-white">Столик {booking.table_number || booking.table_id}</h3>
                                                <p className="text-[10px] text-white/40 uppercase tracking-tighter">На {booking.guest_count} персон(ы)</p>
                                            </div>
                                        </div>
                                        {getStatusBadge(booking.status)}
                                    </div>

                                    <div className="item-meta">
                                        <div className="flex items-center gap-2">
                                            <Calendar size={14} className="text-[#d7a44f]" />
                                            {new Date(booking.booking_time).toLocaleDateString()}
                                        </div>
                                        <div className="flex items-center gap-2">
                                            <Clock size={14} className="text-[#d7a44f]" />
                                            {new Date(booking.booking_time).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                                        </div>
                                    </div>

                                    {booking.status.toUpperCase() === 'PENDING' && (
                                        <div className="mt-4 p-3 bg-[#d7a44f]/5 border border-[#d7a44f]/10 rounded-xl text-[11px] text-[#f5d27a]/70 italic text-center">
                                            Ожидайте подтверждения от менеджера
                                        </div>
                                    )}
                                </div>
                            ))}
                        </div>
                    )}
                </div>

                {/* ORDERS */}
                <div className="saray-section-card">
                    <h2 className="saray-section-title">
                        <ShoppingBag className="text-[#d7a44f]" size={20} />
                        Мои заказы
                    </h2>

                    {orders.length === 0 ? (
                        <div className="text-center py-10 text-white/40">
                            <ShoppingBag className="mx-auto mb-3 opacity-20" size={48} />
                            <p>Список заказов пуст</p>
                        </div>
                    ) : (
                        <div className="saray-list-wrapper">
                            {orders.map(order => (
                                <div key={order.id} className="saray-list-item">
                                    <div className="flex justify-between items-start mb-3">
                                        <div className="flex items-center gap-3">
                                            <div className="w-10 h-10 rounded-lg bg-white/5 border border-white/10 flex items-center justify-center text-[#d7a44f]">
                                                <ShoppingBag size={18} />
                                            </div>
                                            <div>
                                                <h3 className="font-bold text-white">Заказ #{order.id}</h3>
                                                <p className="text-[10px] text-white/40 uppercase tracking-tighter">{new Date(order.created_at).toLocaleDateString()}</p>
                                            </div>
                                        </div>
                                        {getStatusBadge(order.status)}
                                    </div>

                                    <div className="receipt-items mini mt-3 mb-3">
                                        {order.items?.map((item, idx) => (
                                            <div key={idx} className="flex justify-between text-[10px] text-white/60 border-b border-white/5 py-1">
                                                <span>{item.dish_name || 'Блюдо'} x{item.quantity}</span>
                                                <span>{item.unit_price * item.quantity} TJS</span>
                                            </div>
                                        ))}
                                    </div>

                                    <div className="item-meta items-center pt-2 border-t border-white/10">
                                        <span className="text-xs uppercase tracking-widest text-white/30">Сумма к оплате:</span>
                                        <span className="item-price text-lg">{order.total_amount} TJS</span>
                                    </div>
                                </div>
                            ))}
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
};

export default ProfilePage;

