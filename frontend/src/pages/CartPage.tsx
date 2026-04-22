import React, { useState } from "react";
import { useCart } from "../context/CartContext";
import { useAuth } from "../context/AuthContext";
import { useNavigate } from "react-router-dom";
import api from "../api/client";
import {
  Trash2,
  Plus,
  Minus,
  ArrowLeft,
  ShoppingCart,
  PhoneCall,
  X,
} from "lucide-react";

const CartPage: React.FC = () => {
  const { items, removeFromCart, updateQuantity, clearCart, total } = useCart();
  const { user, isLoading } = useAuth();
  const navigate = useNavigate();

  const [loading, setLoading] = useState(false);
  const [showOrderModal, setShowOrderModal] = useState(false);
  const [lastOrder, setLastOrder] = useState<any>(null);

  const restaurantPhone = "+992934447730"; // <-- сюда номер ресторана

  const handleCheckout = async () => {
    if (isLoading) return; // Wait for auth to finish

    if (!user) {
      navigate("/login");
      return;
    }

    setLoading(true);

    try {
      const orderData = {
        items: items.map((item) => ({
          dish_id: item.dish.id,
          quantity: item.quantity,
        })),
      };

      // Corrected API path: baseURL already includes /api
      const response = await api.post("/orders/", orderData);
      setLastOrder(response.data);

      clearCart();
      setShowOrderModal(true);
    } catch (error: any) {
      console.error(error);
      const message = error.response?.data?.detail || "Ошибка оформления заказа. Пожалуйста, попробуйте очистить корзину и добавить товары снова.";
      alert(`${message}`);
    } finally {
      setLoading(false);
    }
  };

  const handleCall = () => {
    window.location.href = `tel:${restaurantPhone}`;
  };

  if (items.length === 0 && !showOrderModal) {
    return (
      <div className="main-bg">
        <div className="container" style={{ paddingTop: "60px" }}>
          <h1 className="cart-title">
            <ShoppingCart size={34} /> Корзина
          </h1>

          <div className="cart-empty">
            <p>Корзина пока пустая</p>

            <button className="btn-gold" onClick={() => navigate("/menu")}>
              Перейти в меню
            </button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="main-bg">
      <div className="container cart-container">
        {/* HEADER */}
        <div className="cart-header">
          <button className="cart-back" onClick={() => navigate("/menu")}>
            <ArrowLeft size={18} /> Назад в меню
          </button>

          <h1 className="cart-title">
            <ShoppingCart size={34} /> Корзина
          </h1>
        </div>

        <div className="cart-grid">
          {/* LEFT SIDE ITEMS */}
          <div className="cart-items">
            {items.map((item) => (
              <div key={item.dish.id} className="cart-card">
                <div className="cart-img">
                  <img
                    src={
                      item.dish.image_url ||
                      "https://via.placeholder.com/150"
                    }
                    alt={item.dish.name}
                  />
                </div>

                <div className="cart-info">
                  <h3>{item.dish.name}</h3>
                  <p className="cart-price">{item.dish.price} сомони</p>

                  <div className="cart-actions">
                    <div className="qty-control">
                      <button
                        onClick={() =>
                          updateQuantity(item.dish.id, item.quantity - 1)
                        }
                      >
                        <Minus size={16} />
                      </button>

                      <span>{item.quantity}</span>

                      <button
                        onClick={() =>
                          updateQuantity(item.dish.id, item.quantity + 1)
                        }
                      >
                        <Plus size={16} />
                      </button>
                    </div>

                    <button
                      className="delete-btn"
                      onClick={() => removeFromCart(item.dish.id)}
                    >
                      <Trash2 size={18} />
                    </button>
                  </div>
                </div>

                <div className="cart-sum">
                  {(item.dish.price * item.quantity).toFixed(2)} сомони
                </div>
              </div>
            ))}
          </div>

          {/* RIGHT SIDE SUMMARY */}
          <div className="cart-summary">
            <h2>Итого</h2>

            <div className="summary-row">
              <span>Сумма:</span>
              <b>{total.toFixed(2)} сомони</b>
            </div>

            <div className="summary-row">
              <span>Доставка:</span>
              <b>0 сомони</b>
            </div>

            <div className="summary-total">
              <span>К оплате:</span>
              <b>{total.toFixed(2)} сомони</b>
            </div>

            <button
              className="btn-checkout"
              onClick={handleCheckout}
              disabled={loading}
            >
              {loading ? "Оформляем..." : "Оформить заказ"}
            </button>

            <button className="btn-clear" onClick={clearCart}>
              Очистить корзину
            </button>
          </div>
        </div>
      </div>

      {/* =======================
          ORDER SUCCESS MODAL
      ======================= */}
      {showOrderModal && (
        <div className="order-modal-backdrop">
          <div className="order-modal">
            <div className="order-modal-header">
              <h2>Заказ принят</h2>

              <button
                className="order-modal-close"
                onClick={() => setShowOrderModal(false)}
              >
                <X size={20} />
              </button>
            </div>

            <div className="order-receipt">
              <div className="saray-receipt-top">
                <div className="saray-brand">SARAY CAFE</div>
                <div className="saray-tagline">Добро пожаловать</div>
                <div className="saray-date">{new Date().toLocaleString('ru-RU')}</div>
                
                <div className="saray-receipt-header">
                  <span className="saray-receipt-label">ЗАКАЗ №</span>
                  <span className="saray-receipt-id">{lastOrder?.id}</span>
                </div>
              </div>
              
              <div className="saray-receipt-divider-bold"></div>
              
              <div className="saray-receipt-items">
                {lastOrder?.items?.map((item: any, idx: number) => (
                  <div key={idx} className="saray-receipt-item">
                    <div className="saray-item-main">
                      <span className="saray-item-name">{item.dish_name || 'Блюдо'}</span>
                    </div>
                    <div className="saray-item-details">
                      <span className="saray-item-qty">{item.quantity} шт x {item.unit_price}</span>
                      <span className="saray-item-subtotal">{item.unit_price * item.quantity} TJS</span>
                    </div>
                  </div>
                ))}
              </div>
              
              <div className="saray-receipt-divider-bold"></div>
              
              <div className="saray-receipt-footer">
                <span className="saray-footer-label">ИТОГО К ОПЛАТЕ:</span>
                <span className="saray-receipt-total">{lastOrder?.total_amount} TJS</span>
              </div>
              
              <div className="saray-receipt-thanks">
                Приятного аппетита!
              </div>
            </div>

            <p className="order-modal-text text-center mt-4">
              Ваш заказ успешно оформлен.
              Позвоните администратору и сообщите номер вашего заказа для подтверждения.
            </p>

            <div className="order-modal-actions">
              <button className="btn-gold order-call-btn" onClick={handleCall}>
                <PhoneCall size={18} /> Позвонить
              </button>

              <button
                className="order-secondary-btn"
                onClick={() => {
                  setShowOrderModal(false);
                  navigate("/menu");
                }}
              >
                Вернуться в меню
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default CartPage;
