import React, { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import api from "../api/client";
import { useAuth } from "../context/AuthContext";

const RegisterPage: React.FC = () => {
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const { login } = useAuth();
  const navigate = useNavigate();

  const handleRegister = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setSuccess("");

    try {
      // 1. Create account
      await api.post("/auth/register", {
        full_name: fullName,
        email: email,
        password: password,
      });

      setSuccess("Регистрация успешна! Входим в систему...");

      // 2. Login immediately to get token
      const res = await api.post("/auth/login", new URLSearchParams({
        username: email,
        password: password,
      }), {
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
      });

      // 3. Update AuthContext and go Home
      await login(res.data.access_token);
      navigate("/");
    } catch (err: any) {
      console.error(err);
      setError(err.response?.data?.detail || "Ошибка регистрации");
    }
  };

  return (
    <div className="main-bg">
      <div className="container">
        <div className="auth-box">
          <h2 className="auth-title">Регистрация</h2>

          {error && <div className="auth-error">{error}</div>}
          {success && <div className="auth-success">{success}</div>}

          <form onSubmit={handleRegister} className="auth-form">
            <input
              type="text"
              placeholder="Ваше имя"
              value={fullName}
              onChange={(e) => setFullName(e.target.value)}
              required
              className="auth-input"
            />

            <input
              type="email"
              placeholder="Email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              className="auth-input"
            />

            <input
              type="password"
              placeholder="Пароль"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              className="auth-input"
            />

            <button type="submit" className="btn-gold auth-btn-full">
              Зарегистрироваться
            </button>
          </form>

          <p className="auth-text">
            Уже есть аккаунт?{" "}
            <Link to="/login" className="auth-link">
              Войти
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
};

export default RegisterPage;
