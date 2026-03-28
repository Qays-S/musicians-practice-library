"""
Local Storage Module
Saves session data as JSON file in user's home directory
"""
import json
from pathlib import Path
from datetime import datetime


class LocalStorage:
    """Simple local storage for session data using JSON"""
    
    def __init__(self):
        """Initialize local storage in project directory"""
        # Get the directory where this file is located (src/storage/)
        current_dir = Path(__file__).parent
        # Go up to project root (two levels up from src/storage/)
        project_root = current_dir.parent.parent
        self.data_file = project_root / '.musicians_library' / 'data.json'
        self.data_file.parent.mkdir(parents=True, exist_ok=True)
        self.data = self._load()
    
    def _load(self):
        """Load existing data from JSON file"""
        if self.data_file.exists():
            try:
                with open(self.data_file, 'r') as f:
                    return json.load(f)
            except json.JSONDecodeError:
                print("Warning: Could not read session data, starting fresh")
                return {"sessions": [], "users": {}}
        return {"sessions": [], "users": {}}
    
    def _save(self):
        """Save data to JSON file"""
        with open(self.data_file, 'w') as f:
            json.dump(self.data, f, indent=2)
    
    def register_user(self, first_name, last_name, username):
        """
        Register a new user
        Returns: (success: bool, message: str)
        """
        if username in self.data.get('users', {}):
            return (False, "Username already exists")
        
        if 'users' not in self.data:
            self.data['users'] = {}
        
        self.data['users'][username] = {
            'first_name': first_name,
            'last_name': last_name,
            'created_at': datetime.now().isoformat()
        }
        self._save()
        return (True, "User registered successfully")
    
    def user_exists(self, username):
        """Check if username exists"""
        return username in self.data.get('users', {})
    
    def get_user(self, username):
        """Get user data"""
        return self.data.get('users', {}).get(username)
    
    def get_all_usernames(self):
        """Get list of all usernames"""
        return list(self.data.get('users', {}).keys())
    
    def save_session(self, session_data):
        """Save a practice session"""
        if 'sessions' not in self.data:
            self.data['sessions'] = []
        
        self.data['sessions'].append(session_data)
        self._save()
    
    def get_sessions(self, limit=None, username=None):
        """
        Get sessions, optionally filtered by username
        Args:
            limit: Maximum number of sessions to return (None for all)
            username: Filter by username (None for all users)
        Returns: List of sessions, newest first
        """
        # Reload from disk to ensure fresh data
        self.data = self._load()
        
        sessions = self.data.get('sessions', [])
        
        # Filter by username if provided
        if username:
            sessions = [s for s in sessions if s.get('username') == username]
        
        # Sort by timestamp (newest first)
        sessions.sort(key=lambda x: x.get('timestamp', ''), reverse=True)
        
        # Apply limit if specified
        if limit:
            sessions = sessions[:limit]
        
        return sessions
    
    def update_session_note(self, session_id, note):
        """Update note for a specific session"""
        sessions = self.data.get('sessions', [])
        for session in sessions:
            if session.get('session_id') == session_id:
                session['note'] = note
                self._save()
                return True
        return False
    
    def get_session_note(self, session_id):
        """Get note for a specific session"""
        sessions = self.data.get('sessions', [])
        for session in sessions:
            if session.get('session_id') == session_id:
                return session.get('note', '')
        return ''
    
    def delete_session(self, session_id):
        """
        Delete a session by ID
        Returns: True if deleted, False if not found
        """
        sessions = self.data.get('sessions', [])
        initial_length = len(sessions)
        
        # Filter out the session with matching ID
        self.data['sessions'] = [s for s in sessions if s.get('session_id') != session_id]
        
        # Check if anything was deleted
        if len(self.data['sessions']) < initial_length:
            self._save()
            print(f"Deleted session: {session_id}")
            return True
        
        print(f"Session not found: {session_id}")
        return False
