import { useEffect, useMemo, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { ShoppingCart } from "lucide-react";

import api from "../api/client";
import CartDrawer from "../components/CartDrawer";
import { useCart } from "../context/CartContext";
import { Dish } from "../types";

interface Category {
  id: number;
  name: string;
}

interface MenuLocationState {
  category?: string;
  targetDish?: string;
}

const ALL_CATEGORY_VALUE = "__ALL__";
const ALL_CATEGORY_LABEL = "Все";

const CATEGORY_ORDER = [
  "Завтраки",
  "Супы",
  "Салаты",
  "Горячие блюда",
  "Горячие",
  "Донер",
  "На мангале",
  "Пицца",
  "Кофе",
  "Чай",
  "Мохито",
  "Десерты",
];

const HIDDEN_CATEGORY_TERMS = [
  "пиде",
  "бургеры",
  "фреши",
  "фреши и напитки",
  "на мангале (предзаказ",
  "предзаказ",
];

const normalizeText = (value = "") => value.trim().toLowerCase();

const isHiddenCategory = (name?: string | null) => {
  const normalized = normalizeText(name ?? "");
  return HIDDEN_CATEGORY_TERMS.some((term) => normalized.includes(term));
};

const isHiddenDish = (dish: Dish) => {
  const categoryName = dish.category?.name ?? "";
  const dishName = dish.name ?? "";
  const normalizedDishName = normalizeText(dishName);

  return (
    !categoryName ||
    isHiddenCategory(categoryName) ||
    HIDDEN_CATEGORY_TERMS.some((term) => normalizedDishName.includes(term)) ||
    normalizedDishName.includes("бургер")
  );
};

const getCategoryOrderIndex = (category: string) => {
  const normalized = normalizeText(category).replace(" блюда", "");
  return CATEGORY_ORDER.findIndex((item) => normalized.includes(normalizeText(item).replace(" блюда", "")));
};

const getDishImage = (dish: Dish) => {
  if (dish.image_url && dish.image_url !== "\\N" && dish.image_url.length > 5) {
    return dish.image_url;
  }

  return null;
};

const imageHasPriceBadge = (imageUrl: string | null) => {
  return imageUrl === "/menu/Breakfast/1_breakfast.png" || imageUrl === "/menu/Breakfast/3_breakfast.png";
};

export default function MenuPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const locationState = (location.state as MenuLocationState | null) ?? null;
  const { addToCart, items } = useCart();

  const [selectedCategory, setSelectedCategory] = useState(ALL_CATEGORY_VALUE);
  const [cartOpen, setCartOpen] = useState(false);
  const [dishes, setDishes] = useState<Dish[]>([]);
  const [categories, setCategories] = useState<string[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchMenu = async () => {
      try {
        const [dishesRes, categoriesRes] = await Promise.all([
          api.get("/dishes/?size=200&in_stock=true"),
          api.get("/categories/"),
        ]);

        const fetchedDishes: Dish[] = (dishesRes.data?.items ?? []).filter(
          (dish: Dish) => !isHiddenDish(dish) && Boolean(getDishImage(dish)),
        );

        const fetchedCategories = Array.isArray(categoriesRes.data)
          ? categoriesRes.data
              .map((category: Category) => category.name?.trim())
              .filter((name: string | undefined): name is string => Boolean(name))
              .filter((name: string) => !isHiddenCategory(name))
          : [];

        const uniqueCategories = Array.from(new Set(fetchedCategories));

        const sortedCategories = uniqueCategories.sort((a, b) => {
          const indexA = getCategoryOrderIndex(a);
          const indexB = getCategoryOrderIndex(b);

          if (indexA === -1 && indexB === -1) return a.localeCompare(b);
          if (indexA === -1) return 1;
          if (indexB === -1) return -1;
          return indexA - indexB;
        });

        setDishes(fetchedDishes);
        setCategories(sortedCategories);
      } catch (error) {
        console.error("Failed to fetch menu:", error);
        setDishes([]);
        setCategories([]);
      } finally {
        setLoading(false);
      }
    };

    fetchMenu();
  }, []);

  useEffect(() => {
    if (!locationState?.category || isHiddenCategory(locationState.category)) {
      return;
    }

    setSelectedCategory(locationState.category);
  }, [locationState]);

  const filteredDishes = useMemo(() => {
    if (selectedCategory === ALL_CATEGORY_VALUE) {
      return dishes;
    }

    return dishes.filter((dish) => dish.category?.name?.trim() === selectedCategory);
  }, [dishes, selectedCategory]);

  useEffect(() => {
    if (loading || selectedCategory === ALL_CATEGORY_VALUE) {
      return;
    }

    const categoryExists = categories.includes(selectedCategory);
    const hasMatchingDishes = dishes.some(
      (dish) => dish.category?.name?.trim() === selectedCategory,
    );

    if (!categoryExists && !hasMatchingDishes) {
      setSelectedCategory(ALL_CATEGORY_VALUE);
    }
  }, [categories, dishes, loading, selectedCategory]);

  useEffect(() => {
    if (!locationState?.targetDish || loading) {
      return;
    }

    const timer = window.setTimeout(() => {
      const normalizedTarget = normalizeText(locationState.targetDish);
      const targetDish = dishes.find((dish) => normalizeText(dish.name) === normalizedTarget);

      if (!targetDish) {
        return;
      }

      const dishElement = document.getElementById(`dish-${targetDish.id}`);
      if (!dishElement) {
        return;
      }

      dishElement.scrollIntoView({ behavior: "smooth", block: "center" });
      dishElement.classList.add("highlight-card");
      window.setTimeout(() => dishElement.classList.remove("highlight-card"), 2000);
    }, 300);

    return () => window.clearTimeout(timer);
  }, [dishes, loading, locationState]);

  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);

  return (
    <div className="main-bg">
      <div className="container">
        <div className="menu-topbar">
          <button className="back-btn" onClick={() => navigate("/")}>
            ← Назад
          </button>

          <button className="menu-cart-btn" onClick={() => setCartOpen(true)}>
            <ShoppingCart size={18} />
            <span>Корзина</span>
            {cartCount > 0 && <b className="menu-cart-badge">{cartCount}</b>}
          </button>
        </div>

        <h1 className="menu-title">Меню</h1>

        <div className="category-row">
          <button
            className={selectedCategory === ALL_CATEGORY_VALUE ? "cat-btn active" : "cat-btn"}
            onClick={() => setSelectedCategory(ALL_CATEGORY_VALUE)}
          >
            {ALL_CATEGORY_LABEL}
          </button>

          {categories.map((category) => (
            <button
              key={category}
              className={category === selectedCategory ? "cat-btn active" : "cat-btn"}
              onClick={() => setSelectedCategory(category)}
            >
              {category}
            </button>
          ))}
        </div>

        {loading ? (
          <div className="flex justify-center items-center py-20">
            <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-gold"></div>
            <p className="ml-4 text-white/60">Загрузка меню...</p>
          </div>
        ) : filteredDishes.length === 0 ? (
          <div className="py-20 text-center text-white/70">
            Для выбранной категории пока нет блюд.
          </div>
        ) : (
          <div className="menu-grid">
            {filteredDishes.map((dish) => {
              const displayName = dish.name.replace(/\s*\(.*?\)\s*/, "").trim();
              const imageUrl = getDishImage(dish);

              return (
                <div key={dish.id} id={`dish-${dish.id}`} className="menu-card">
                  <div className="menu-img-container">
                    {imageUrl && (
                      <img
                        src={imageUrl}
                        alt={dish.name}
                        className={`menu-img ${imageHasPriceBadge(imageUrl) ? "menu-img-hide-price" : ""}`}
                        loading="lazy"
                        decoding="async"
                      />
                    )}
                  </div>

                  <div className="menu-card-body">
                    <h3 className="menu-card-title">{displayName}</h3>
                    <p className="menu-cat">{dish.category?.name ?? "Saray Choice"}</p>

                    <div className="menu-separator"></div>

                    <div className="menu-bottom">
                      <div className="menu-price-block">
                        <span className="price-num">{Math.round(dish.price)}</span>
                        <span className="price-label">сомони</span>
                      </div>

                      <button
                        className="menu-add-btn"
                        onClick={() => {
                          addToCart(dish);
                          setCartOpen(true);
                        }}
                      >
                        Добавить
                      </button>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>

      <CartDrawer isOpen={cartOpen} onClose={() => setCartOpen(false)} />
    </div>
  );
}
