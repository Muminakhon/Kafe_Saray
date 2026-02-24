import React, { useEffect, useState } from 'react';
import api from '../../api/client';
import { RefreshCw } from 'lucide-react';

interface OrderItem {
    dish_name: string;
    quantity: number;
    price_snapshot: number;
}

interface Order {
    id: number;
    user_id: number;
    status: string;
    total_amount: number;
    created_at: string;
    items?: OrderItem[]; // Might need to fetch details separately or join in backend
}

const statusColors: Record<string, string> = {
    CREATED: 'bg-blue-100 text-blue-700 border-blue-200',
    COOKING: 'bg-yellow-100 text-yellow-700 border-yellow-200',
    READY: 'bg-orange-100 text-orange-700 border-orange-200',
    COMPLETED: 'bg-green-100 text-green-700 border-green-200',
    CANCELLED: 'bg-red-100 text-red-700 border-red-200',
};

const AdminOrders: React.FC = () => {
    const [orders, setOrders] = useState<Order[]>([]);
    const [loading, setLoading] = useState(true);

    const fetchOrders = async () => {
        setLoading(true);
        try {
            const res = await api.get<Order[]>('/orders/admin/all'); // Need this endpoint in backend
            setOrders(res.data);
        } catch (error) {
            console.error(error);
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchOrders();
    }, []);

    const updateStatus = async (id: number, status: string) => {
        try {
            await api.patch(`/orders/${id}/status`, { status });
            fetchOrders();
        } catch (error) {
            console.error(error);
            alert("Failed to update status");
        }
    };

    return (
        <div>
            <div className="flex justify-between items-center mb-6">
                <h1 className="text-2xl font-bold text-gray-800">Active Orders</h1>
                <button onClick={fetchOrders} className="p-2 hover:bg-gray-200 rounded-full">
                    <RefreshCw size={20} />
                </button>
            </div>

            <div className="space-y-4">
                {orders.map(order => (
                    <div key={order.id} className="bg-white p-6 rounded-xl shadow-sm border border-gray-100 flex flex-col md:flex-row justify-between items-start md:items-center">
                        <div className="mb-4 md:mb-0">
                            <div className="flex items-center space-x-3 mb-2">
                                <span className="text-lg font-bold text-gray-900">Order #{order.id}</span>
                                <span className={`text-xs px-2 py-1 rounded border ${statusColors[order.status] || 'bg-gray-100'}`}>
                                    {order.status}
                                </span>
                            </div>
                            <div className="text-sm text-gray-500">
                                {new Date(order.created_at).toLocaleString()} • User #{order.user_id}
                            </div>
                            <div className="mt-2 text-sm font-medium">
                                Total: ${order.total_amount}
                            </div>
                        </div>

                        <div className="flex flex-wrap gap-2">
                            {order.status === 'CREATED' && (
                                <button
                                    onClick={() => updateStatus(order.id, 'COOKING')}
                                    className="px-4 py-2 bg-yellow-500 text-white rounded hover:bg-yellow-600 text-sm font-medium"
                                >
                                    Start Cooking
                                </button>
                            )}
                            {order.status === 'COOKING' && (
                                <button
                                    onClick={() => updateStatus(order.id, 'READY')}
                                    className="px-4 py-2 bg-orange-500 text-white rounded hover:bg-orange-600 text-sm font-medium"
                                >
                                    Mark Ready
                                </button>
                            )}
                            {order.status === 'READY' && (
                                <button
                                    onClick={() => updateStatus(order.id, 'COMPLETED')}
                                    className="px-4 py-2 bg-green-600 text-white rounded hover:bg-green-700 text-sm font-medium"
                                >
                                    Complete
                                </button>
                            )}
                            {['CREATED', 'COOKING'].includes(order.status) && (
                                <button
                                    onClick={() => updateStatus(order.id, 'CANCELLED')}
                                    className="px-4 py-2 bg-gray-200 text-gray-700 rounded hover:bg-red-100 hover:text-red-700 text-sm font-medium"
                                >
                                    Cancel
                                </button>
                            )}
                        </div>
                    </div>
                ))}

                {orders.length === 0 && (
                    <div className="text-center py-10 text-gray-500">No active orders</div>
                )}
            </div>
        </div>
    );
};

export default AdminOrders;
