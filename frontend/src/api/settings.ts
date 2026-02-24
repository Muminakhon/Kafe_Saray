import api from './client';

export interface SiteSettings {
    [key: string]: string;
}

export const getSiteSettings = async (): Promise<SiteSettings> => {
    try {
        const response = await api.get('/settings/');
        return response.data;
    } catch (error) {
        console.error('Failed to fetch site settings', error);
        return {};
    }
};
