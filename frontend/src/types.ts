export interface User {
    id: number;
    email: string;
    full_name?: string;
    phone_number?: string;
    role_id?: number;
    role_name?: UserRole | string;
    created_at: string;
}

export interface Token {
    access_token: string;
    token_type: string;
}

export enum UserRole {
    USER = "USER",
    ADMIN = "ADMIN",
    STAFF = "STAFF"
}

export interface Category {
    id: number;
    name: string;
    display_order: number;
}

export interface Dish {
    id: number;
    name: string;
    description?: string;
    price: number;
    image_url?: string;
    is_available: boolean;
    category_id?: number;
    category?: Category;
}

export interface PaginatedDishes {
    items: Dish[];
    total: number;
    page: number;
    size: number;
}
