import os
from google import genai
from dotenv import load_dotenv

# Force reload from d:\KAFE\.env
env_path = "d:/KAFE/.env"
if os.path.exists(env_path):
    print(f"Found .env at {env_path}")
    # override=True is crucial if the variable is already set in the shell
    load_dotenv(env_path, override=True)
else:
    print(f"ERROR: .env not found at {env_path}")

api_key = os.getenv("GEMINI_API_KEY")
print(f"Testing API Key: {api_key[:10]}...{api_key[-10:] if api_key else 'NONE'}")

if not api_key:
    print("ERROR: GEMINI_API_KEY is empty!")
    exit(1)

client = genai.Client(api_key=api_key)

try:
    response = client.models.generate_content(
        model="gemini-2.0-flash",
        contents="Hello"
    )
    print("Success! AI is working with this key.")
except Exception as e:
    print("FAILED:")
    print(e)
