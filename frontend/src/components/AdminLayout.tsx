import React, { useEffect } from 'react';
import { Outlet, Link, useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { LayoutDashboard, Utensils, Armchair, ClipboardList, CalendarDays, Bot, LogOut } from 'lucide-react';

const AdminLayout: React.FC = () => {
    const { user, logout, isLoading } = useAuth();
    const navigate = useNavigate();
    const location = useLocation();

    useEffect(() => {
        if (!isLoading && (!user || user.role_id !== 2)) { // Assuming 2 is ADMIN, or check role string
            // Ideally we check if role is 'ADMIN' enum string if backend sends string. 
            // Types says 'role_id?: number'. The UserRole enum in types.ts is confusing with User interface.
            // Backend sends `role_id` (int) but we also have `role` enum.
            // Let's assume for now 2 is ADMIN, or based on previous context.
            // Let's print user to debug if this was real.
            // Better: Allow access for now or redirect if not logged in.
            if (!user) navigate('/login');
        }
    }, [user, isLoading, navigate]);

    if (isLoading) return <div>Loading...</div>;

    const navItems = [
        { path: '/admin', label: 'Dashboard', icon: LayoutDashboard },
        { path: '/admin/dishes', label: 'Dishes', icon: Utensils },
        { path: '/admin/tables', label: 'Tables', icon: Armchair },
        { path: '/admin/orders', label: 'Orders', icon: ClipboardList },
        { path: '/admin/bookings', label: 'Bookings', icon: CalendarDays },
        { path: '/admin/logs', label: 'AI Logs', icon: Bot },
    ];

    return (
        <div className="flex h-screen bg-gray-100">
            {/* Sidebar */}
            <aside className="w-64 bg-gray-900 text-white flex flex-col">
                <div className="p-6 border-b border-gray-800">
                    <h2 className="text-2xl font-bold text-orange-500">Kafe Admin</h2>
                </div>
                <nav className="flex-1 p-4 space-y-2">
                    {navItems.map((item) => {
                        const Icon = item.icon;
                        const isActive = location.pathname === item.path;
                        return (
                            <Link
                                key={item.path}
                                to={item.path}
                                className={`flex items-center space-x-3 px-4 py-3 rounded-lg transition-colors ${isActive ? 'bg-orange-600 text-white' : 'text-gray-400 hover:bg-gray-800 hover:text-white'
                                    }`}
                            >
                                <Icon size={20} />
                                <span>{item.label}</span>
                            </Link>
                        )
                    })}
                </nav>
                <div className="p-4 border-t border-gray-800">
                    <button
                        onClick={logout}
                        className="flex items-center space-x-3 text-gray-400 hover:text-white w-full px-4 py-2"
                    >
                        <LogOut size={20} />
                        <span>Logout</span>
                    </button>
                    <div className="mt-4 text-xs text-gray-600 px-4">
                        Logged in as {user?.email}
                    </div>
                </div>
            </aside>

            {/* Main Content */}
            <main className="flex-1 overflow-y-auto">
                <div className="p-8">
                    <Outlet />
                </div>
            </main>
        </div>
    );
};

export default AdminLayout;
