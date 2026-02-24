import { useState, useEffect, useRef } from "react";
import { Mic, MicOff } from "lucide-react";

type Message = {
  role: "user" | "ai";
  text: string;
};

export default function AiChatWidget() {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const [isListening, setIsListening] = useState(false);
  const recognitionRef = useRef<any>(null);

  const [messages, setMessages] = useState<Message[]>([
    {
      role: "ai",
      text: "Здравствуйте! Я ваш помощник в Saray, всегда к вашим услугам.\nЧем могу быть полезен? 😊",
    },
  ]);

  const chatEndRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, open]);

  useEffect(() => {
    const SpeechRecognition = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
    if (SpeechRecognition) {
      const recognition = new SpeechRecognition();
      recognition.continuous = false;
      recognition.interimResults = false;
      recognition.lang = "ru-RU";

      recognition.onresult = (event: any) => {
        const transcript = event.results[0][0].transcript;
        setInput(transcript);
        setIsListening(false);
      };

      recognition.onerror = () => {
        setIsListening(false);
      };

      recognition.onend = () => {
        setIsListening(false);
      };

      recognitionRef.current = recognition;
    }
  }, []);

  const toggleListening = () => {
    if (isListening) {
      recognitionRef.current?.stop();
    } else {
      setIsListening(true);
      recognitionRef.current?.start();
    }
  };

  const sendMessage = async () => {
    if (!input.trim()) return;

    const userText = input;
    setInput("");

    setMessages((prev) => [...prev, { role: "user", text: userText }]);

    try {
      setLoading(true);

      const res = await fetch("/api/ai/chat", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: userText }),
      });

      if (!res.ok) {
        throw new Error("Ошибка сервера");
      }

      const data = await res.json();

      setMessages((prev) => [
        ...prev,
        { role: "ai", text: data.reply || "Ошибка: нет ответа 😢" },
      ]);
    } catch (error) {
      setMessages((prev) => [
        ...prev,
        { role: "ai", text: "❌ Сервер недоступен 😭" },
      ]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <>
      {/* КНОПКА */}
      <button className="saray-ai-btn" onClick={() => setOpen(true)}>
        Saray AI
      </button>

      {/* ОКНО */}
      <div className={`saray-ai-window ${open ? "open" : ""}`}>
        <div className="saray-ai-header">
          <div className="saray-ai-user">
            <div className="saray-ai-avatar">S</div>
            <div>
              <div className="saray-ai-name">Saray AI</div>
              <div className="saray-ai-status">Онлайн • помощник</div>
            </div>
          </div>

          <button className="saray-ai-close" onClick={() => setOpen(false)}>
            ✕
          </button>
        </div>

        <div className="saray-ai-body">
          {messages.map((msg, index) => (
            <div
              key={index}
              className={`saray-ai-message ${msg.role === "user" ? "user" : "ai"}`}
            >
              {msg.text}
            </div>
          ))}

          {loading && (
            <div className="saray-ai-message ai"> Думаю...</div>
          )}

          <div ref={chatEndRef}></div>
        </div>

        <div className="saray-ai-footer">
          <input
            className="saray-ai-input"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder="Напиши сообщение..."
            onKeyDown={(e) => e.key === "Enter" && sendMessage()}
          />

          <button
            className={`saray-ai-mic ${isListening ? "listening" : ""}`}
            onClick={toggleListening}
            title={isListening ? "Остановить запись" : "Голосовой ввод"}
          >
            {isListening ? <MicOff size={20} /> : <Mic size={20} />}
          </button>

          <button className="saray-ai-send" onClick={sendMessage} disabled={isListening}>
            ➤
          </button>
        </div>
      </div>
    </>
  );
}
