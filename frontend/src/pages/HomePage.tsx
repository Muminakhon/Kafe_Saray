import { useNavigate } from "react-router-dom";
import { MapPin, Phone, Mail, Instagram, Facebook } from "lucide-react";
import logo from "../assets/saray.png";
import { useEffect, useState } from "react";
import { useCart } from "../context/CartContext";
import AiChatWidget from "../components/AiChatWidget";
import aboutImg from "../assets/fon.jpg";
import { getSiteSettings, SiteSettings } from "../api/settings";

export default function HomePage() {
  const navigate = useNavigate();
  const { items } = useCart();

  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);

  const texts = [
    "Добро пожаловать в кафе Saray",
    "Место, где всегда уютно",
    "Вкус Турции в каждом блюде",
    "Бронируйте столик онлайн",
  ];

  const [textIndex, setTextIndex] = useState(0);
  const [settings, setSettings] = useState<SiteSettings>({});

  useEffect(() => {
    const fetchSettings = async () => {
      const data = await getSiteSettings();
      setSettings(data);
    };
    fetchSettings();

    const interval = setInterval(() => {
      setTextIndex((prev) => (prev + 1) % texts.length);
    }, 3000);

    return () => clearInterval(interval);
  }, []);

  return (
    <div className="main-bg">
      <div className="container">

        {/* HEADER */}

        <div className="header">
          <div className="logo">
            <img src={logo} alt="Saray Logo" className="logo-img" />
          </div>

          <div className="header-actions">
            <button className="btn-gold" onClick={() => navigate("/login")}>
              Вход
            </button>

            <button
              className="btn-gold"
              onClick={() => navigate("/register")}
            >
              Регистрация
            </button>

            {/* CART BUTTON */}
            <button
              className="btn-gold"
              onClick={() => navigate("/cart")}
            >
              🛒 Корзина
              {cartCount > 0 && (
                <span className="cart-badge">{cartCount}</span>
              )}
            </button>


          </div>
        </div>

        {/* HERO */}

        <div className="hero">
          <h1>{settings.hero_title || "Saray"}</h1>

          <p key={textIndex} className="hero-text-animate">
            {texts[textIndex]}
          </p>

          <div className="hero-buttons">
            <button className="btn-gold" onClick={() => navigate("/menu")}>
              Меню
            </button>

            <button className="btn-gold" onClick={() => navigate("/menu")}>
              Заказать
            </button>

            <button
              className="btn-gold"
              onClick={() => navigate("/booking")}
            >
              Забронировать
            </button>
          </div>
        </div>

        {/* WHY SARAY */}
        <div className="gold-line"></div>
        <section className="why-section">
          <h2 className="section-title">Почему выбирают Saray?</h2>

          <div className="why-grid">
            <div className="why-card">
              <h3>🍽 Турецкая кухня</h3>
              <p>Аутентичные блюда по оригинальным рецептам.</p>
            </div>

            <div className="why-card">
              <h3>✨ Атмосфера</h3>
              <p>Интерьер, уют и сервис как в настоящем ресторане.</p>
            </div>

            <div className="why-card">
              <h3>⚡ Быстро и удобно</h3>
              <p>Добавляйте блюда в корзину и оформляйте заказ за минуту.</p>
            </div>

            <div className="why-card">
              <h3>⭐ Качество</h3>
              <p>Только свежие продукты и высокая культура приготовления.</p>
            </div>
          </div>
        </section>

        {/* POPULAR DISHES */}
        <div className="gold-line"></div>
        <h2 className="section-title">Популярные блюда</h2>

        <div className="carousel">
          <div className="carousel-track">
            {[
              {
                img: "https://img.freepik.com/free-photo/top-view-rice-with-carrot-cooked-with-lamb-served-with-yogurt-salad_141793-2449.jpg?semt=ais_hybrid&w=740&q=80",
                name: "Плов",
                desc: "Очень вкусный плов",
                price: "300 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1544025162-d76694265947",
                name: "Шашлык",
                desc: "Сочный и ароматный",
                price: "450 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1542826438-bd32f43d626f",
                name: "Чизкейк",
                desc: "Нежный десерт",
                price: "250 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&fit=crop&w=900&q=80",
                name: "Стейк",
                desc: "Горячий и сочный",
                price: "600 сомони",
              },
            ].map((dish, index) => (
              <div className="card wide" key={index}>
                <img src={dish.img} alt={dish.name} />
                <h3>{dish.name}</h3>
                <p>{dish.desc}</p>
                <div className="price">{dish.price}</div>

                <button className="btn-gold" onClick={() => navigate("/menu")}>
                  Заказать
                </button>
              </div>
            ))}

            {/* duplicate for smooth loop */}
            {[
              {
                img: "https://img.freepik.com/free-photo/top-view-rice-with-carrot-cooked-with-lamb-served-with-yogurt-salad_141793-2449.jpg?semt=ais_hybrid&w=740&q=80",
                name: "Плов",
                desc: "Очень вкусный плов",
                price: "300 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1544025162-d76694265947",
                name: "Шашлык",
                desc: "Сочный и ароматный",
                price: "450 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1542826438-bd32f43d626f",
                name: "Чизкейк",
                desc: "Нежный десерт",
                price: "250 сомони",
              },
              {
                img: "https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&fit=crop&w=900&q=80",
                name: "Стейк",
                desc: "Горячий и сочный",
                price: "600 сомони",
              },
            ].map((dish, index) => (
              <div className="card wide" key={"dup-" + index}>
                <img src={dish.img} alt={dish.name} />
                <h3>{dish.name}</h3>
                <p>{dish.desc}</p>
                <div className="price">{dish.price}</div>

                <button className="btn-gold" onClick={() => navigate("/menu")}>
                  Заказать
                </button>
              </div>

            ))}
          </div>
        </div>

        {/* ABOUT SECTION */}
        <section id="about" className="about-modern">
          <div className="gold-line"></div>

          <h2 className="about-title">О нас</h2>

          <div className="about-grid">
            <div className="about-text-card">
              <p className="about-text">
                {settings.about_highlight || "Saray — это место, где восточное гостеприимство встречается с настоящей турецкой кухней. Мы создаём атмосферу уюта, вкуса и тепла в самом сердце Худжанда."}
              </p>

              <p className="about-text light">
                {settings.about_light || "Наши повара используют только свежие ингредиенты и традиционные рецепты. Каждое блюдо готовится с любовью, будь то сочный шашлык, ароматный плов или нежнейшая пахлава."}
              </p>

              <div className="about-stats">
                <div className="stat-box">
                  <h3>10+</h3>
                  <p>Лет опыта</p>
                </div>

                <div className="stat-box">
                  <h3>50+</h3>
                  <p>Блюд</p>
                </div>

                <div className="stat-box">
                  <h3>5k+</h3>
                  <p>Гостей</p>
                </div>
              </div>
            </div>

            <div className="about-image-box">
              <img
                src={aboutImg} alt="Cafe Interior"
              />
              <div className="about-image-overlay"></div>

              <div className="about-image-text">
                <h3>Атмосфера Saray</h3>
                <p>Элегантный интерьер, вкусная еда и уютная музыка.</p>
              </div>
            </div>
          </div>

          <div className="gold-line bottom"></div>
        </section>

        {/* FOOTER */}
        <footer className="footer-modern">
          <div className="footer-line"></div>

          <div className="footer-content">
            <div className="footer-col">
              <h3 className="footer-logo">{settings.hero_title || "Saray"}</h3>
              <p className="footer-text">
                {settings.footer_text || "Окунитесь в атмосферу настоящего Востока. Мы готовим блюда турецкой кухни с любовью, качеством и традициями."}
              </p>

              <div className="footer-socials">
                <a href="#" className="social-btn">
                  <Instagram size={18} />
                </a>
                <a href="#" className="social-btn">
                  <Facebook size={18} />
                </a>
              </div>
            </div>

            <div className="footer-col">
              <h4 className="footer-title">Контакты</h4>

              <div className="footer-contact">
                <MapPin size={18} />
                <span>{settings.contact_address || "20-й микрорайон, 78, Худжанд"}</span>
              </div>

              <div className="footer-contact">
                <Phone size={18} />
                <span>{settings.contact_phone || "+992 93 444 77 30"}</span>
              </div>

              <div className="footer-contact">
                <Mail size={18} />
                <span>{settings.contact_email || "info@cafesaray.tj"}</span>
              </div>
            </div>

            <div className="footer-col">
              <h4 className="footer-title">Мы на карте</h4>

              <div className="footer-map-box">
                <iframe
                  src="https://maps.google.com/maps?q=40.299275,69.618267&hl=ru;z=14&output=embed"
                  width="100%"
                  height="100%"
                  style={{ border: 0 }}
                  allowFullScreen
                  loading="lazy"
                  referrerPolicy="no-referrer-when-downgrade"
                  title="Cafe Location"
                ></iframe>
              </div>
            </div>
          </div>

          <div className="footer-bottom">
            <p>&copy; {new Date().getFullYear()} Saray Cafe. Все права защищены.</p>
          </div>
        </footer>
        <AiChatWidget />

      </div>
    </div>
  );
}
