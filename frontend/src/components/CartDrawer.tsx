import { X, Minus, Plus, Trash2 } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { useCart } from "../context/CartContext";

interface CartDrawerProps {
  isOpen: boolean;
  onClose: () => void;
}

export default function CartDrawer({ isOpen, onClose }: CartDrawerProps) {
  const navigate = useNavigate();
  const { items, total, updateQuantity, removeFromCart, clearCart } = useCart();

  return (
    <>
      {/* BACKDROP */}
      <div
        className={`cart-backdrop ${isOpen ? "show" : ""}`}
        onClick={onClose}
      ></div>

      {/* DRAWER */}
      <div className={`cart-drawer ${isOpen ? "open" : ""}`}>
        <div className="cart-drawer-header">
          <h2>Корзина</h2>
          <button className="cart-close-btn" onClick={onClose}>
            <X size={22} />
          </button>
        </div>

        {items.length === 0 ? (
          <div className="cart-empty">
            <p>Корзина пустая</p>
            <span>Добавь блюдо из меню</span>
          </div>
        ) : (
          <div className="cart-items">
            {items.map((item) => (
              <div className="cart-item" key={item.dish.id}>
                <div className="cart-item-info">
                  <h4>{item.dish.name}</h4>
                  <p>{item.dish.price} сомони</p>
                </div>

                <div className="cart-controls">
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

                  <button
                    className="trash-btn"
                    onClick={() => removeFromCart(item.dish.id)}
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}

        {/* FOOTER */}
        {items.length > 0 && (
          <div className="cart-footer">
            <div className="cart-total">
              <span>Итого:</span>
              <b>{total} сомони</b>
            </div>

            <button
              className="cart-checkout-btn"
              onClick={() => {
                onClose();
                navigate("/cart");
              }}
            >
              Оформить заказ
            </button>

            <button className="cart-clear-btn" onClick={clearCart}>
              Очистить корзину
            </button>
          </div>
        )}
      </div>
    </>
  );
}
