import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { ShoppingCart } from "lucide-react";

import { useCart } from "../context/CartContext";
import CartDrawer from "../components/CartDrawer";

type Dish = {
  id: number;
  name: string;
  price: number;
  category: string;
  image: string;
};

const dishes: Dish[] = [
  {
    id: 1,
    name: "Комбо: менемен + симит + бурек",
    price: 70,
    category: "Завтраки",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSWc4HOzCtyecYDTx1cDMG7bOIIZ1aidLIKhQ&s",
  },
  {
    id: 2,
    name: "Себзели",
    price: 18,
    category: "Супы",
    image:
      "https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 3,
    name: "Мерджимек",
    price: 14,
    category: "Супы",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRJBVdZF4Wk_Z2WdMWUX5Xyqta871PMm8MsAg&s",
  },
  {
    id: 4,
    name: "Сарай пача",
    price: 22,
    category: "Супы",
    image:
      "https://images.unsplash.com/photo-1543353071-087092ec393a?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 5,
    name: "Патлиджан соус",
    price: 13,
    category: "Салаты",
    image:
      "https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 6,
    name: "Огород",
    price: 13,
    category: "Салаты",
    image:
      "https://img.iamcook.ru/old/upl/recipes/zen/u-83d906599381de8914ff9b2db7ee2be0.JPG",
  },
  {
    id: 7,
    name: "Чабан салата",
    price: 19,
    category: "Салаты",
    image:
      "https://images.unsplash.com/photo-1556910103-1c02745aae4d?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 8,
    name: "Сарма",
    price: 13,
    category: "Салаты",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT-wx2cJZZVkHJVhtoMFJ1Tlx1hUclxFfdkmA&s",
  },
  {
    id: 9,
    name: "Мясной",
    price: 15,
    category: "Салаты",
    image:
      "https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 10,
    name: "Али назик",
    price: 50,
    category: "Горячие",
    image:
      "https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 11,
    name: "Орман кебаб",
    price: 44,
    category: "Горячие",
    image:
      "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 12,
    name: "Хатай тава",
    price: 72,
    category: "Горячие",
    image:
      "https://images.unsplash.com/photo-1551183053-bf91a1d81141?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 13,
    name: "Фахита",
    price: 60,
    category: "Горячие",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR8ParQHInNHTMt76vgXa8eeBXwWIwDh-LlFg&s",
  },
  {
    id: 14,
    name: "Донер бейти",
    price: 52,
    category: "Горячие",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRyGevw_6kxkY7PaPQuRPah8ZDrMlFELEx7Hw&s",
  },
  {
    id: 15,
    name: "Эт донер",
    price: 48,
    category: "Горячие",
    image:
      "https://images.unsplash.com/photo-1618213837799-25d5552820d3?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 16,
    name: "Тавук дурум",
    price: 30,
    category: "Горячие",
    image:
      "https://www.shutterstock.com/image-photo/meat-chicken-shawarma-kebab-yogurt-260nw-2701250693.jpg",
  },
  {
    id: 17,
    name: "Эзмели кебаб",
    price: 55,
    category: "Горячие",
    image:
      "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 18,
    name: "Бонфиле",
    price: 75,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 19,
    name: "Томогавк",
    price: 125,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1551183053-bf91a1d81141?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 20,
    name: "Сарай канат",
    price: 52,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 21,
    name: "Сарай изгара",
    price: 68,
    category: "На мангале",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSEWn92dPLpcJ640t3NyAdBDEy962ulufQxzw&s",
  },
  {
    id: 22,
    name: "Шишли софра",
    price: 68,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 23,
    name: "Мангал кофте",
    price: 48,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 24,
    name: "Сарай сафрасы",
    price: 250,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 25,
    name: "Маклубе",
    price: 550,
    category: "На мангале",
    image:
      "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 26,
    name: "Пицца с грибами",
    price: 55,
    category: "Пицца",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTqk37vxM4fGQJ2BWlU-FMvJl4gsCr1njyUvw&s",
  },
  {
    id: 27,
    name: "Пицца донер",
    price: 60,
    category: "Пицца",
    image:
      "https://images.unsplash.com/photo-1601924582970-9238bcb495d9?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 28,
    name: "Пицца охотничья",
    price: 55,
    category: "Пицца",
    image:
      "https://images.unsplash.com/photo-1601924582970-9238bcb495d9?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 29,
    name: "Пиде кушбаши",
    price: 40,
    category: "Пиде",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRXSQj1WZTw863Xlhm9k21eGgdgL_w3EZ5l-Q&s",
  },
  {
    id: 30,
    name: "Пиде кырымалы",
    price: 40,
    category: "Пиде",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTU7GmCChPYA-JfO5rCaitRgFwpJfo3CNodtw&s",
  },
  {
    id: 31,
    name: "Пиде донерли",
    price: 45,
    category: "Пиде",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTpP9gw_hDZMYAcZ3anuaadvk8WWU4eG9kKLQ&s",
  },
  {
    id: 32,
    name: "Эспрессо",
    price: 8,
    category: "Кофе",
    image:
      "https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 33,
    name: "Американо",
    price: 10,
    category: "Кофе",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTWdKlmcGTTgO6FcyMxqVww0deMpil5U2wcBg&s",
  },
  {
    id: 34,
    name: "Капуччино",
    price: 18,
    category: "Кофе",
    image:
      "https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=900&q=80",
  },
  {
    id: 35,
    name: "Бардак чай",
    price: 2,
    category: "Чай",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQfkm84OQLq_QyAcHXA7TNms4I7jCncryx8Ew&s",
  },
  {
    id: 36,
    name: "Турецкий чай",
    price: 6,
    category: "Чай",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQAmg5tV1keLujrTpi2YVNNSGN6yIiWsTIayg&s",
  },
  {
    id: 37,
    name: "Зелёный чай",
    price: 4,
    category: "Чай",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTa9NtLAjc4PcFUfLpqVnN0dWF7sSI3LwEfIA&s",
  },
  {
    id: 38,
    name: "Чёрный чай",
    price: 4,
    category: "Чай",
    image:
      "https://akvo.com.ua/image/catalog/stati/140.jpg",
  },
  {
    id: 39,
    name: "Фреш яблочный",
    price: 10,
    category: "Фреши",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR9mftKFZoI5LQDEiOR4H_bvUvs_37eyzJsjg&s",
  },
  {
    id: 40,
    name: "Фреш арбузовый",
    price: 10,
    category: "Фреши",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSxNTIa4zXnLWWqoiUSQmc-bqoCmidJwmmNRQ&s",
  },
  {
    id: 41,
    name: "Фреш апельсиновый",
    price: 20,
    category: "Фреши",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTKCjHZnVBP26usN9cMHTIv6pYXvZtkzpMoKw&s",
  },
  {
    id: 42,
    name: "Фреш свекольный",
    price: 10,
    category: "Фреши",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT0Zu3pjIx3SDxYfXpzzwE1o_r-hTMMQak-qg&s",
  },
  {
    id: 43,
    name: "Мохито классический",
    price: 20,
    category: "Мохито",
    image:
      "https://img1.cookjournal.ru/2015/07/06/ce4Yt39G_orig.jpg",
  },
  {
    id: 44,
    name: "Мохито клубничный",
    price: 20,
    category: "Мохито",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQvIuE-HE2ln2veAtDUym5qISMyRyyKe5k5xA&s",
  },
  {
    id: 45,
    name: "Лимонад",
    price: 10,
    category: "Мохито",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTSlDz6sz-gf6E_ZfInZHLvCYGbiHFrY7CUlw&s",
  },
  {
    id: 46,
    name: "Катмер",
    price: 40,
    category: "Десерты",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSigmv_dm7e4Yq77VVHxSXU2F0sIB0bRr8I4w&s",
  },
  {
    id: 47,
    name: "Фисташковая баклава",
    price: 23,
    category: "Десерты",
    image:
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSnlRALE8WewqP0qsR0yLArVcVgqcfksd5qNg&s",
  },
  {
    id: 48,
    name: "Сан-Себастьян",
    price: 28,
    category: "Десерты",
    image:
      "https://menunedeli.ru/wp-content/uploads/2023/05/Chizkeyk-iz-San-Sebastyana-500350-1000x644.jpg",
  },
];

const categories = ["Все", ...Array.from(new Set(dishes.map((d) => d.category)))];

export default function MenuPage() {
  const navigate = useNavigate();

  const [selectedCategory, setSelectedCategory] = useState("Все");
  const [cartOpen, setCartOpen] = useState(false);

  const { addToCart, items } = useCart();

  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);

  const filteredDishes =
    selectedCategory === "Все"
      ? dishes
      : dishes.filter((d) => d.category === selectedCategory);

  return (
    <div className="main-bg">
      <div className="container">
        {/* TOP BAR */}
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

        {/* CATEGORY FILTER */}
        <div className="category-row">
          {categories.map((cat) => (
            <button
              key={cat}
              className={cat === selectedCategory ? "cat-btn active" : "cat-btn"}
              onClick={() => setSelectedCategory(cat)}
            >
              {cat}
            </button>
          ))}
        </div>

        {/* DISHES */}
        <div className="menu-grid">
          {filteredDishes.map((dish) => (
            <div key={dish.id} className="menu-card">
              <img src={dish.image} alt={dish.name} className="menu-img" />

              <div className="menu-card-body">
                <h3 className="menu-card-title">{dish.name}</h3>
                <p className="menu-cat">{dish.category}</p>

                <div className="menu-bottom">
                  <span className="menu-price">{dish.price} сомони</span>

                  <button
                    className="btn-gold small"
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
          ))}
        </div>
      </div>

      {/* CART DRAWER */}
      <CartDrawer isOpen={cartOpen} onClose={() => setCartOpen(false)} />
    </div>
  );
}
