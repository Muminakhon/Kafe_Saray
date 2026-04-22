import React, { useEffect, useState } from 'react';
import api from '../../api/client';
import { Check, X, Calendar } from 'lucide-react';

interface Booking {
    id: number;
    user_id: number;
    table_id: number;
    table_number?: string;
    booking_time: string;
    guest_count: number;
    status: string;
    created_at: string;
    user?: { email: string }; // Optional if we fetch user details
}

const AdminBookings: React.FC = () => {
    const [bookings, setBookings] = useState<Booking[]>([]);

    const fetchBookings = async () => {
        try {
            const res = await api.get<Booking[]>('/bookings/all');
            setBookings(res.data);
        } catch (error) {
            console.error(error);
        }
    };

    useEffect(() => {
        fetchBookings();
    }, []);

    const updateStatus = async (id: number, status: string) => {
        const actionText = status === 'CONFIRMED' ? 'подтвердить' : 'отменить';
        if (confirm(`Вы уверены, что хотите ${actionText} бронь #${id}?`)) {
            try {
                const endpoint = status === 'CONFIRMED' 
                    ? `/bookings/${id}/confirm` 
                    : `/bookings/${id}/cancel`;
                
                await api.post(endpoint);
                fetchBookings();
            } catch (error) {
                console.error(error);
                alert("Ошибка при обновлении статуса");
            }
        }
    };

    return (
        <div>
            <div className="flex justify-between items-center mb-6">
                <h1 className="text-2xl font-bold text-gray-800">Bookings Management</h1>
                <div className="flex items-center space-x-2 text-gray-500 bg-white px-3 py-2 rounded-lg border">
                    <Calendar size={18} />
                    <span>Today</span>
                </div>
            </div>

            <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
                <table className="w-full text-left">
                    <thead className="bg-gray-50 border-b border-gray-100">
                        <tr>
                            <th className="p-4 font-semibold text-gray-600">ID</th>
                            <th className="p-4 font-semibold text-gray-600">User</th>
                            <th className="p-4 font-semibold text-gray-600">Time</th>
                            <th className="p-4 font-semibold text-gray-600">Table (Guests)</th>
                            <th className="p-4 font-semibold text-gray-600">Status</th>
                            <th className="p-4 font-semibold text-gray-600">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {bookings.map(booking => (
                            <tr key={booking.id} className="border-b border-gray-50 hover:bg-gray-50">
                                <td className="p-4">#{booking.id}</td>
                                <td className="p-4">{booking.user?.email || booking.user_id}</td>
                                <td className="p-4">{new Date(booking.booking_time).toLocaleString()}</td>
                                <td className="p-4">Table {booking.table_number || booking.table_id} ({booking.guest_count}p)</td>
                                <td className="p-4">
                                    <span className={`px-2 py-1 rounded text-xs ${booking.status === 'CONFIRMED' ? 'bg-green-100 text-green-700' :
                                            booking.status === 'CANCELLED' ? 'bg-red-100 text-red-700' : 'bg-yellow-100 text-yellow-700'
                                        }`}>
                                        {booking.status}
                                    </span>
                                </td>
                                <td className="p-4 flex space-x-2">
                                    {booking.status === 'PENDING' && (
                                        <>
                                            <button
                                                onClick={() => updateStatus(booking.id, 'CONFIRMED')}
                                                className="p-1 bg-green-100 text-green-600 rounded hover:bg-green-200"
                                                title="Confirm"
                                            >
                                                <Check size={18} />
                                            </button>
                                            <button
                                                onClick={() => updateStatus(booking.id, 'CANCELLED')}
                                                className="p-1 bg-red-100 text-red-600 rounded hover:bg-red-200"
                                                title="Cancel"
                                            >
                                                <X size={18} />
                                            </button>
                                        </>
                                    )}
                                    {booking.status === 'CONFIRMED' && (
                                        <button
                                            onClick={() => updateStatus(booking.id, 'CANCELLED')}
                                            className="p-1 bg-red-100 text-red-600 rounded hover:bg-red-200"
                                            title="Cancel"
                                        >
                                            <X size={18} />
                                        </button>
                                    )}
                                </td>
                            </tr>
                        ))}
                    </tbody>
                </table>
                {bookings.length === 0 && (
                    <p className="text-center text-gray-400 py-6">No bookings found.</p>
                )}
            </div>
        </div>
    );
};

export default AdminBookings;
