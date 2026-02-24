import requests
import json
from datetime import datetime

def test_api():
    url = "http://localhost:8000/api/tables/availability"
    now_iso = datetime.utcnow().isoformat()
    try:
        res = requests.get(f"{url}?time={now_iso}")
        print(f"Status: {res.status_code}")
        data = res.json()
        print(f"Total tables returned: {len(data)}")
        if data:
            print("First table sample:")
            print(json.dumps(data[0], indent=2, ensure_ascii=False))
            
            zone_ids = set(t.get('zone_id') for t in data)
            print(f"Zone IDs in response: {zone_ids}")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    test_api()
