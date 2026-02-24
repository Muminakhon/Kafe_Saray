import React from 'react';

const AdminDashboard: React.FC = () => {
    return (
        <div>
            <h1 className="text-3xl font-bold text-gray-800 mb-6">Dashboard</h1>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h3 className="text-gray-500 text-sm font-medium">Total Orders</h3>
                    <p className="text-3xl font-bold text-gray-900 mt-2">1,234</p>
                    <span className="text-green-500 text-xs font-medium">↑ 12% from last month</span>
                </div>
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h3 className="text-gray-500 text-sm font-medium">Total Revenue</h3>
                    <p className="text-3xl font-bold text-gray-900 mt-2">$45,231</p>
                    <span className="text-green-500 text-xs font-medium">↑ 8% from last month</span>
                </div>
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h3 className="text-gray-500 text-sm font-medium">Active Bookings</h3>
                    <p className="text-3xl font-bold text-gray-900 mt-2">23</p>
                    <span className="text-blue-500 text-xs font-medium">For today</span>
                </div>
                <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                    <h3 className="text-gray-500 text-sm font-medium">AI Interactions</h3>
                    <p className="text-3xl font-bold text-gray-900 mt-2">854</p>
                    <span className="text-orange-500 text-xs font-medium">Last 24 hours</span>
                </div>
            </div>

            <div className="mt-8 bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h2 className="text-lg font-bold mb-4">Recent Activity</h2>
                <div className="text-gray-500 text-center py-10">
                    Activity feed coming soon...
                </div>
            </div>
        </div>
    );
};

export default AdminDashboard;
