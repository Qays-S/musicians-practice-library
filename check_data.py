"""
Diagnostic script to check Musicians Library data storage
"""
import json
from pathlib import Path

# Check data file location
data_file = Path.home() / '.musicians_library' / 'data.json'
print(f"Looking for data file at: {data_file}")
print(f"File exists: {data_file.exists()}")

if data_file.exists():
    print(f"\nFile size: {data_file.stat().st_size} bytes")
    
    try:
        with open(data_file, 'r') as f:
            data = json.load(f)
        
        print("\n=== DATA STRUCTURE ===")
        print(f"Top-level keys: {list(data.keys())}")
        
        if 'sessions' in data:
            print(f"Number of sessions: {len(data['sessions'])}")
            if data['sessions']:
                print(f"\nFirst session keys: {list(data['sessions'][0].keys())}")
                print(f"First session username: {data['sessions'][0].get('username')}")
                print(f"First session timestamp: {data['sessions'][0].get('timestamp')}")
        
        if 'users' in data:
            print(f"\nNumber of users: {len(data['users'])}")
            print(f"Usernames: {list(data['users'].keys())}")
        
        print("\n=== FILE IS VALID JSON ===")
        
    except json.JSONDecodeError as e:
        print(f"\n!!! JSON ERROR: {e}")
    except Exception as e:
        print(f"\n!!! ERROR: {e}")
else:
    print("\n!!! FILE DOES NOT EXIST !!!")
    print(f"Directory exists: {data_file.parent.exists()}")
    if not data_file.parent.exists():
        print("Creating directory...")
        data_file.parent.mkdir(parents=True, exist_ok=True)
        print("Directory created!")

print("\n" + "="*50)
print("To use mock data:")
print(f"1. Copy mock_data.json to: {data_file}")
print("2. Restart the application")
print("="*50)
