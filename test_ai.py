import asyncio
import os
import sys
from google import genai
from dotenv import load_dotenv

load_dotenv(override=True)

# Добавляем путь к backend, если нужно
sys.path.append(os.path.join(os.getcwd(), "backend"))

async def test_ai():
    # ВАЖНО: Если вы в регионе с ограничениями, укажите свой прокси здесь
    # Пример: "http://127.0.0.1:1080" или "http://user:pass@ip:port"
    proxy_url = None  # Замените на строку с адресом прокси, если ошибка повторится
    
    # Ключ (загружаем из .env файла)
    api_key = os.getenv("GEMINI_API_KEY")
    if not api_key:
        print("ERROR: Переменная GEMINI_API_KEY не найдена в .env")
        return
    
    print(f"DEBUG: Testing key: '{api_key[:10]}...'")

    try:
        # Настраиваем клиент с учетом возможного прокси
        client = genai.Client(
            api_key=api_key,
            http_options={'proxy': proxy_url} if proxy_url else None
        )
        
        print("DEBUG: Attempting to generate content...")
        
        # Запрос к Gemini
        response = client.models.generate_content(
            model="gemini-2.0-flash",
            contents="Say hello"
        )
        
        if response and response.text:
            print(f"DEBUG: Success! Response: {response.text}")
        else:
            print("DEBUG: Received empty response.")
            
    except Exception as e:
        print(f"ERROR: Gemini API failed: {e}")
        print("\nСОВЕТ: Если ошибка 'getaddrinfo failed' осталась, "
              "проверьте интернет-соединение или включите системный VPN.")

if __name__ == "__main__":
    asyncio.run(test_ai())