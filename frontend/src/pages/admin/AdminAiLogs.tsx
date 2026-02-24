import React, { useEffect, useState } from 'react';
import api from '../../api/client';
import { Bot } from 'lucide-react';

interface AiLog {
    id: number;
    action: string;
    details: string;
    timestamp: string;
    user_id?: number;
}

const AdminAiLogs: React.FC = () => {
    const [logs, setLogs] = useState<AiLog[]>([]);

    const fetchLogs = async () => {
        try {
            const res = await api.get<AiLog[]>('/ai/logs'); // Need this endpoint
            setLogs(res.data);
        } catch (error) {
            console.error(error);
        }
    };

    useEffect(() => {
        fetchLogs();
    }, []);

    return (
        <div>
            <div className="flex justify-between items-center mb-6">
                <h1 className="text-2xl font-bold text-gray-800">AI Activity Logs</h1>
                <div className="text-orange-600">
                    <Bot size={24} />
                </div>
            </div>

            <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6 space-y-4">
                {logs.length === 0 ? (
                    <p className="text-center text-gray-400">No logs available.</p>
                ) : (
                    logs.map(log => (
                        <div key={log.id} className="border-b last:border-0 pb-3 border-gray-100">
                            <div className="flex justify-between text-xs text-gray-500 mb-1">
                                <span>{new Date(log.timestamp).toLocaleString()}</span>
                                <span>User: {log.user_id || 'Anon'}</span>
                            </div>
                            <div className="flex items-start space-x-3">
                                <span className="bg-blue-100 text-blue-800 text-xs px-2 py-0.5 rounded font-mono uppercase">
                                    {log.action}
                                </span>
                                <p className="text-sm text-gray-800">{log.details}</p>
                            </div>
                        </div>
                    ))
                )}
            </div>
        </div>
    );
};

export default AdminAiLogs;
