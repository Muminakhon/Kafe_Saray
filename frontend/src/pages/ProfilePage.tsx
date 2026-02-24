import React, { useEffect, useState } from 'react';
import api from '../api/client';
import { useAuth } from '../context/AuthContext';
import { UserRole } from '../types';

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

    if (loading) return <div className="p-8 text-center">Loading profile...</div>;

    return (
        <div className="max-w-4xl mx-auto space-y-8">
            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100 flex justify-between items-center">
                <div>
                    <h1 className="text-2xl font-bold text-gray-800">{user?.full_name || 'User'}</h1>
                    <p className="text-gray-500">{user?.email}</p>
                    <span className="inline-block bg-gray-100 text-gray-600 text-xs px-2 py-1 rounded mt-2">{user?.role_id}</span>
                </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
                {/* Orders */}
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h2 className="text-xl font-bold mb-4">My Orders</h2>
                    {orders.length === 0 ? (
                        <p className="text-gray-500">No orders yet.</p>
                    ) : (
                        <div className="space-y-4">
                            {orders.map(order => (
                                <div key={order.id} className="border-b last:border-0 pb-3">
                                    <div className="flex justify-between">
                                        <span className="font-semibold">Order #{order.id}</span>
                                        <span className={`text-sm px-2 py-0.5 rounded ${order.status === 'COMPLETED' ? 'bg-green-100 text-green-700' :
                                                order.status === 'CANCELLED' ? 'bg-red-100 text-red-700' : 'bg-blue-100 text-blue-700'
                                            }`}>{order.status}</span>
                                    </div>
                                    <div className="flex justify-between text-sm text-gray-600 mt-1">
                                        <span>{new Date(order.created_at).toLocaleDateString()}</span>
                                        <span className="font-medium">${order.total_amount}</span>
                                    </div>
                                </div>
                            ))}
                        </div>
                    )}
                </div>

                {/* Bookings */}
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h2 className="text-xl font-bold mb-4">My Bookings</h2>
                    {bookings.length === 0 ? (
                        <p className="text-gray-500">No bookings yet.</p>
                    ) : (
                        <div className="space-y-4">
                            {bookings.map(booking => (
                                <div key={booking.id} className="border-b last:border-0 pb-3">
                                    <div className="flex justify-between">
                                        <span className="font-semibold">Table {booking.table_id} ({booking.guest_count} guests)</span>
                                        <span className={`text-sm px-2 py-0.5 rounded ${booking.status === 'CONFIRMED' ? 'bg-green-100 text-green-700' :
                                                booking.status === 'CANCELLED' ? 'bg-red-100 text-red-700' : 'bg-yellow-100 text-yellow-700'
                                            }`}>{booking.status}</span>
                                    </div>
                                    <div className="text-sm text-gray-600 mt-1">
                                        {new Date(booking.booking_time).toLocaleString()}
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
