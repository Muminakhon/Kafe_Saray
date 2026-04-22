import { useNavigate } from "react-router-dom";
import { MapPin, Phone, Mail, Instagram, Facebook } from "lucide-react";
import logo from "../assets/saray_logo.jpg";
import { useEffect, useRef, useState } from "react";
import { useCart } from "../context/CartContext";
import { useAuth } from "../context/AuthContext";
import AiChatWidget from "../components/AiChatWidget";
import aboutImg from "../assets/fon.jpg";
import { getSiteSettings, SiteSettings } from "../api/settings";

export default function HomePage() {
  const { user, isAuthenticated, logout } = useAuth();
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
  const heroVideoRef = useRef<HTMLVideoElement | null>(null);

  const popularDishes = [
    {
      img: "/menu/Grill/33_mangal.jpg",
      name: "Атеш кулеси",
      desc: "Мясное шоу",
      category: "На мангале",
      targetDish: "Атеш кулеси"
    },
    {
      img: "/menu/Grill/35_mangal.jpg",
      name: "Сарай специал",
      desc: "Шедевр шефа",
      category: "На мангале",
      targetDish: "Сарай специал"
    },
    {
      img: "/menu/Grill/36_mangal.jpg",
      name: "Султан софрасы (4/6 перс)",
      desc: "Царский пир",
      category: "На мангале",
      targetDish: "Султан софрасы (4/6 перс)"
    },
    {
      img: "/menu/Grill/32_mangal.jpg",
      name: "Султан софрасы (2/4 перс)",
      desc: "Для компании",
      category: "На мангале",
      targetDish: "Султан софрасы (2/4 перс)"
    },
    {
      img: "/menu/Grill/34_mangal.jpg",
      name: "Карышык кебаб",
      desc: "Микс гриль",
      category: "На мангале",
      targetDish: "Карышык кебаб"
    },
  ];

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

  useEffect(() => {
    const video = heroVideoRef.current;
    if (!video) return;

    video.muted = true;
    video.defaultMuted = true;
    video.playsInline = true;

    const playVideo = () => {
      const playPromise = video.play();
      if (playPromise) {
        playPromise.catch(() => {
          // Mobile browsers may wait for the first user gesture.
        });
      }
    };

    const handleVisibilityChange = () => {
      if (!document.hidden) {
        playVideo();
      }
    };

    playVideo();
    window.addEventListener("touchstart", playVideo, { once: true, passive: true });
    window.addEventListener("pointerdown", playVideo, { once: true });
    document.addEventListener("visibilitychange", handleVisibilityChange);

    return () => {
      window.removeEventListener("touchstart", playVideo);
      window.removeEventListener("pointerdown", playVideo);
      document.removeEventListener("visibilitychange", handleVisibilityChange);
    };
  }, []);

  return (
    <>
      <div className="main-bg">
        <video
          ref={heroVideoRef}
          src="/saray_video_bg.mp4"
          autoPlay
          loop
          muted
          playsInline
          preload="auto"
          poster={aboutImg}
          aria-hidden="true"
          tabIndex={-1}
          className="video-bg"
        ></video>
        <div className="video-fade-bottom"></div>
        <div className="container">

          {/* HEADER */}

          <div className="header">
            <div className="logo">
              <img src={logo} alt="Saray Logo" className="logo-img" loading="eager" decoding="async" />
            </div>

            <div className="header-actions">
              {!isAuthenticated ? (
                <>
                  <button className="btn-gold" onClick={() => navigate("/login")}>
                    Вход
                  </button>

                  <button
                    className="btn-gold"
                    onClick={() => navigate("/register")}
                  >
                    Регистрация
                  </button>
                </>
              ) : (
                <>
                  <button className="btn-gold" onClick={() => navigate("/profile")}>
                    {user?.full_name || "Профиль"}
                  </button>

                  <button
                    className="btn-gold"
                    onClick={logout}
                  >
                    Выйти
                  </button>
                </>
              )}

              {/* CART BUTTON */}
              <button
                className="btn-gold"
                onClick={() => navigate("/cart")}
              >
                Корзина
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
        </div>
      </div>

      <div className="emerald-content">
        <div className="container">
          {/* WHY SARAY */}
          <div className="gold-line"></div>
          <section className="why-section">
            <h2 className="section-title">Почему выбирают Saray?</h2>

            <div className="why-grid">
              <div className="why-card">
                <h3>Турецкая кухня</h3>
                <p>Аутентичные блюда по оригинальным рецептам.</p>
              </div>

              <div className="why-card">
                <h3>Атмосфера</h3>
                <p>Интерьер, уют и сервис как в настоящем ресторане.</p>
              </div>

              <div className="why-card">
                <h3>Быстро и удобно</h3>
                <p>Добавляйте блюда в корзину и оформляйте заказ за минуту.</p>
              </div>

              <div className="why-card">
                <h3>Качество</h3>
                <p>Только свежие продукты и высокая культура приготовления.</p>
              </div>
            </div>
          </section>

          {/* POPULAR DISHES */}
          <div className="gold-line"></div>
          <h2 className="section-title">Популярные блюда</h2>

          <div className="carousel">
            <div className="carousel-track">
              {popularDishes.map((dish, index) => (
                <div className="card wide" key={index}>
                  <img src={dish.img} alt={dish.name} loading="lazy" decoding="async" />
                  <h3>{dish.name}</h3>
                  <p>{dish.desc}</p>

                  <button
                    className="btn-gold"
                    onClick={() => navigate("/menu", { state: { category: dish.category } })}
                  >
                    Заказать
                  </button>
                </div>
              ))}

              {/* duplicate for smooth loop */}
              {popularDishes.map((dish, index) => (
                <div className="card wide" key={"dup-" + index}>
                  <img src={dish.img} alt={dish.name} loading="lazy" decoding="async" />
                  <h3>{dish.name}</h3>
                  <p>{dish.desc}</p>

                  <button
                    className="btn-gold"
                    onClick={() => navigate("/menu", { state: { category: dish.category } })}
                  >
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
                  loading="lazy"
                  decoding="async"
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
                  <a
                    href={settings.instagram_url || "https://www.instagram.com/saray_cafe_tj/"}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="social-btn"
                  >
                    <Instagram size={18} />
                  </a>
                  <a
                    href={settings.facebook_url || "https://www.facebook.com/SARAYCAFETJ/"}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="social-btn"
                  >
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
    </>
  );
}
