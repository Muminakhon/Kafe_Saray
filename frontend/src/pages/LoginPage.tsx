import React, { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import api from "../api/client";
import { useAuth } from "../context/AuthContext";

const LoginPage: React.FC = () => {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");

  const { login } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");

    try {
      const formData = new FormData();
      formData.append("username", email);
      formData.append("password", password);

      const res = await api.post("/auth/login", formData, {
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
      });

      await login(res.data.access_token);
      navigate("/");
    } catch (err: any) {
      console.error(err);
      setError(err.response?.data?.detail || "Ошибка входа");
    }
  };

  return (
    <div className="main-bg">
      <div className="container">
        <div className="auth-box">
          <h2 className="auth-title">Вход</h2>

          {error && <div className="auth-error">{error}</div>}

          <form onSubmit={handleSubmit} className="auth-form">
            <input
              type="email"
              placeholder="Email"
              required
              className="auth-input"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />

            <input
              type="password"
              placeholder="Пароль"
              required
              className="auth-input"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />

            <button type="submit" className="btn-gold auth-btn-full">
              Войти
            </button>
          </form>

          <p className="auth-text">
            Нет аккаунта?{" "}
            <Link to="/register" className="auth-link">
              Регистрация
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
};

export default LoginPage;
