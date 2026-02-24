import httpx
import asyncio

async def test_ai_chat():
    url = "http://127.0.0.1:8000/api/ai/chat"
    payload = {"message": "Привет! Что у вас в меню?"}
    
    print(f"Testing AI endpoint: {url}")
    try:
        async with httpx.AsyncClient(timeout=30.0) as client:
            response = await client.post(url, json=payload)
            print(f"Status Code: {response.status_code}")
            if response.status_code == 200:
                print("Response data:")
                print(response.json())
            else:
                print(f"Error: {response.text}")
    except Exception as e:
        print(f"Failed to connect to backend: {e}")

if __name__ == "__main__":
    asyncio.run(test_ai_chat())
