import React, { useEffect, useState } from 'react';
import api from '../../api/client';
import { Dish, PaginatedDishes } from '../../types';
import { Plus, Edit, Trash, X } from 'lucide-react';

const AdminDishes: React.FC = () => {
    const [dishes, setDishes] = useState<Dish[]>([]);
    const [isModalOpen, setIsModalOpen] = useState(false);
    const [page, setPage] = useState(1);
    const [editingDish, setEditingDish] = useState<Partial<Dish> | null>(null);

    const fetchDishes = async () => {
        try {
            const res = await api.get<PaginatedDishes>(`/dishes/?page=${page}&size=50`); // Fetch 50 for admin
            setDishes(res.data.items);
        } catch (error) {
            console.error(error);
        }
    };

    useEffect(() => {
        fetchDishes();
    }, [page]);

    const handleDelete = async (id: number) => {
        if (confirm('Are you sure you want to delete this dish?')) {
            try {
                await api.delete(`/dishes/${id}`);
                fetchDishes();
            } catch (error) {
                console.error(error);
                alert('Failed to delete');
            }
        }
    };

    const handleSave = async (e: React.FormEvent) => {
        e.preventDefault();
        try {
            if (editingDish?.id) {
                await api.put(`/dishes/${editingDish.id}`, editingDish);
            } else {
                await api.post('/dishes/', editingDish);
            }
            setIsModalOpen(false);
            setEditingDish(null);
            fetchDishes();
        } catch (error) {
            console.error(error);
            alert('Failed to save');
        }
    };

    const openModal = (dish?: Dish) => {
        setEditingDish(dish || {
            name: '',
            price: 0,
            description: '',
            is_available: true
        });
        setIsModalOpen(true);
    };

    return (
        <div>
            <div className="flex justify-between items-center mb-6">
                <h1 className="text-2xl font-bold text-gray-800">Dishes Management</h1>
                <button
                    onClick={() => openModal()}
                    className="flex items-center space-x-2 bg-orange-600 text-white px-4 py-2 rounded-lg hover:bg-orange-700"
                >
                    <Plus size={18} />
                    <span>Add Dish</span>
                </button>
            </div>

            <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
                <table className="w-full text-left">
                    <thead className="bg-gray-50 border-b border-gray-100">
                        <tr>
                            <th className="p-4 font-semibold text-gray-600">Name</th>
                            <th className="p-4 font-semibold text-gray-600">Price</th>
                            <th className="p-4 font-semibold text-gray-600">Status</th>
                            <th className="p-4 font-semibold text-gray-600">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {dishes.map(dish => (
                            <tr key={dish.id} className="border-b border-gray-50 hover:bg-gray-50">
                                <td className="p-4 font-medium text-gray-900">{dish.name}</td>
                                <td className="p-4 text-gray-600">${dish.price}</td>
                                <td className="p-4">
                                    <span className={`px-2 py-1 rounded text-xs ${dish.is_available ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'}`}>
                                        {dish.is_available ? 'Available' : 'Out of Stock'}
                                    </span>
                                </td>
                                <td className="p-4 flex space-x-2">
                                    <button onClick={() => openModal(dish)} className="p-2 text-blue-600 hover:bg-blue-50 rounded">
                                        <Edit size={16} />
                                    </button>
                                    <button onClick={() => handleDelete(dish.id)} className="p-2 text-red-600 hover:bg-red-50 rounded">
                                        <Trash size={16} />
                                    </button>
                                </td>
                            </tr>
                        ))}
                    </tbody>
                </table>
            </div>

            {/* Modal */}
            {isModalOpen && (
                <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
                    <div className="bg-white p-6 rounded-xl w-full max-w-lg shadow-2xl">
                        <div className="flex justify-between items-center mb-6">
                            <h2 className="text-xl font-bold">{editingDish?.id ? 'Edit Dish' : 'New Dish'}</h2>
                            <button onClick={() => setIsModalOpen(false)} className="p-1 hover:bg-gray-100 rounded">
                                <X size={20} />
                            </button>
                        </div>
                        <form onSubmit={handleSave} className="space-y-4">
                            <div>
                                <label className="block text-sm font-medium mb-1">Name</label>
                                <input
                                    className="w-full border rounded px-3 py-2 outline-none focus:ring-2 focus:ring-orange-500"
                                    value={editingDish?.name}
                                    onChange={e => setEditingDish({ ...editingDish, name: e.target.value })}
                                    required
                                />
                            </div>
                            <div>
                                <label className="block text-sm font-medium mb-1">Price</label>
                                <input
                                    type="number"
                                    step="0.01"
                                    className="w-full border rounded px-3 py-2 outline-none focus:ring-2 focus:ring-orange-500"
                                    value={editingDish?.price}
                                    onChange={e => setEditingDish({ ...editingDish, price: parseFloat(e.target.value) })}
                                    required
                                />
                            </div>
                            <div>
                                <label className="block text-sm font-medium mb-1">Description</label>
                                <textarea
                                    className="w-full border rounded px-3 py-2 outline-none focus:ring-2 focus:ring-orange-500"
                                    value={editingDish?.description || ''}
                                    onChange={e => setEditingDish({ ...editingDish, description: e.target.value })}
                                />
                            </div>
                            <div>
                                <label className="flex items-center space-x-2">
                                    <input
                                        type="checkbox"
                                        checked={editingDish?.is_available}
                                        onChange={e => setEditingDish({ ...editingDish, is_available: e.target.checked })}
                                        className="rounded text-orange-600 focus:ring-orange-500"
                                    />
                                    <span className="text-sm font-medium">Available</span>
                                </label>
                            </div>
                            <div className="flex justify-end space-x-2 pt-4">
                                <button
                                    type="button"
                                    onClick={() => setIsModalOpen(false)}
                                    className="px-4 py-2 border rounded hover:bg-gray-50"
                                >
                                    Cancel
                                </button>
                                <button
                                    type="submit"
                                    className="px-4 py-2 bg-orange-600 text-white rounded hover:bg-orange-700"
                                >
                                    Save
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            )}
        </div>
    );
};

export default AdminDishes;
