import { useState, useEffect, useRef } from "react";
import { Mic, MicOff } from "lucide-react";
import { useWebSocket } from "../hooks/useWebSocket";
import { useAuth } from "../context/AuthContext";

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
  const { user } = useAuth();

  const [messages, setMessages] = useState<Message[]>([
    {
      role: "ai",
      text: "Здравствуйте! Я ваш помощник в Saray, всегда к вашим услугам.\nЧем могу быть полезен?",
    },
  ]);

  const token = localStorage.getItem("token");
  const { lastMessage, readyState, sendMessage: sendWSMessage } = useWebSocket(
    user && token ? `/ws/ai/chat?token=${encodeURIComponent(token)}` : null
  );

  const chatEndRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, open]);

  // Handle incoming WebSocket messages
  useEffect(() => {
    if (lastMessage) {
      if (lastMessage.type === "processing") {
        setLoading(true);
      } else if (lastMessage.type === "content") {
        setLoading(false);
        setMessages((prev) => {
          const last = prev[prev.length - 1];
          if (last && last.role === "ai" && last.text !== "...") {
            const newMessages = [...prev];
            newMessages[newMessages.length - 1] = {
              ...last,
              text: lastMessage.full_text,
            };
            return newMessages;
          } else {
            // Replace "..." placeholder if it exists, otherwise add new
            const filtered = (last && last.text === "...") ? prev.slice(0, -1) : prev;
            return [...filtered, { role: "ai", text: lastMessage.delta }];
          }
        });
      } else if (lastMessage.type === "done") {
        setLoading(false);
      } else if (lastMessage.type === "error") {
        setLoading(false);
        const errorText = `Ошибка: ${lastMessage.message}`;
        setMessages((prev) => {
          if (prev.length > 0 && prev[prev.length - 1].text === errorText) {
            return prev;
          }
          return [...prev, { role: "ai", text: errorText }];
        });
      }
    }
  }, [lastMessage]);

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
    setLoading(true);

    sendWSMessage({ message: userText });
  };

  const statusColor =
    readyState === WebSocket.OPEN ? "#4ade80" :
      readyState === WebSocket.CONNECTING ? "#fbbf24" : "#f87171";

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
              <div className="saray-ai-status" style={{ display: "flex", alignItems: "center" }}>
                {!token ? (
                  <span style={{ color: "#9ca3af", fontSize: "12px" }}>Вы не вошли в систему</span>
                ) : (
                  <>
                    <span
                      className="status-dot"
                      style={{
                        display: "inline-block",
                        width: "8px",
                        height: "8px",
                        borderRadius: "50%",
                        backgroundColor: statusColor,
                        marginRight: "6px"
                      }}
                    />
                    Онлайн • помощник
                  </>
                )}
              </div>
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
            <div className="saray-ai-message ai thinking">Думаю...</div>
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
            &gt;
          </button>
        </div>
      </div>
    </>
  );
}
