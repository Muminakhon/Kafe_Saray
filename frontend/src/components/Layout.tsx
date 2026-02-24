import React from 'react';
import { Outlet, Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { getSiteSettings, SiteSettings } from '../api/settings';

const Layout: React.FC = () => {
    const { user, logout } = useAuth();
    const [settings, setSettings] = React.useState<SiteSettings>({});

    React.useEffect(() => {
        const fetchSettings = async () => {
            const data = await getSiteSettings();
            setSettings(data);
        };
        fetchSettings();
    }, []);

    return (
        <div className="min-h-screen bg-gray-50 flex flex-col">
            <header className="bg-white shadow-sm">
                <div className="container mx-auto px-4 py-3 flex justify-between items-center">
                    <Link to="/" className="text-xl font-bold text-orange-600">{settings.hero_title || "Saray"}</Link>

                    <nav className="flex gap-4 items-center">
                        <Link to="/" className="text-gray-600 hover:text-gray-900">Menu</Link>
                        {user ? (
                            <>
                                <span className="text-gray-900 font-medium">Hello, {user.full_name || user.email}</span>
                                <button onClick={logout} className="text-red-500 hover:text-red-700">Logout</button>
                            </>
                        ) : (
                            <Link to="/login" className="text-blue-600 hover:text-blue-800">Login</Link>
                        )}
                    </nav>
                </div>
            </header>

            <main className="flex-grow container mx-auto px-4 py-8">
                <Outlet />
            </main>

            <footer className="bg-gray-800 text-white py-8 mt-auto">
                <div className="container mx-auto px-4 grid grid-cols-1 md:grid-cols-3 gap-8 text-center md:text-left">
                    <div>
                        <h3 className="text-xl font-bold mb-4">{settings.hero_title || "Saray"}</h3>
                        <p className="text-gray-400">
                            {settings.footer_text || "The best place to enjoy authentic Turkish cuisine."}
                        </p>
                    </div>
                    <div>
                        <h3 className="text-xl font-bold mb-4">Location</h3>
                        <p className="text-gray-400">
                            20th microdistrict, 78<br />
                            Khujand, Tajikistan
                        </p>
                    </div>
                    <div>
                        <h3 className="text-xl font-bold mb-4">Contacts</h3>
                        <p className="text-gray-400">
                            Phone: {settings.contact_phone || "+992 92 777 77 77"}<br />
                            Email: {settings.contact_email || "info@cafesaray.tj"}
                        </p>
                    </div>
                </div>
                <div className="container mx-auto px-4 mt-8 pt-8 border-t border-gray-700 text-center text-gray-500">
                    &copy; {new Date().getFullYear()} {settings.hero_title || "Saray"}. All rights reserved.
                </div>
            </footer>
        </div>
    );
};

export default Layout;
