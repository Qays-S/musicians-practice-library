"""
Network Client Module
Handles communication with key-value server including audio file uploads

TODO: Coordinate with Nathan on final API implementation
"""

import socket
import json
import base64
import os


class NetworkClient:
    """Client for communicating with key-value server"""
    
    def __init__(self, host='localhost', port=8080):
        """
        Initialize network client
        
        Args:
            host: server hostname or IP
            port: server port number (coordinate with Nathan)
        """
        self.host = host
        self.port = port
        self.socket = None
        self.token = None
        self.username = None
    
    def connect(self):
        """
        Establish connection to server
        
        Returns:
            bool: True if connected successfully
        """
        try:
            self.socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            self.socket.connect((self.host, self.port))
            print(f"Connected to server at {self.host}:{self.port}")
            return True
        except Exception as e:
            print(f"Connection failed: {e}")
            return False
    
    def disconnect(self):
        """Close connection to server"""
        if self.socket:
            self.socket.close()
            self.socket = None
            self.token = None
            print("Disconnected from server")
    
    def _send_request(self, request_dict):
        """
        Send JSON request and receive response
        
        Args:
            request_dict: Dictionary to send as JSON
        
        Returns:
            dict: Response from server
        
        NOTE: Message format to be confirmed with Nathan
        """
        try:
            request_json = json.dumps(request_dict)
            self.socket.sendall(request_json.encode('utf-8'))
            
            response_data = self.socket.recv(4096)
            response = json.loads(response_data.decode('utf-8'))
            return response
        except Exception as e:
            print(f"Request failed: {e}")
            return {"status": "error", "message": str(e)}
    
    def login(self, username, password):
        """
        Authenticate with server
        
        Args:
            username: user's username
            password: user's password
        
        Returns:
            bool: True if authentication successful
        
        TODO: Confirm auth protocol with Nathan
        """
        request = {
            "action": "login",
            "username": username,
            "password": password
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            self.token = response.get("token")
            self.username = username
            print(f"Authenticated as {username}")
            return True
        
        print(f"Login failed: {response.get('message', 'Unknown error')}")
        return False
    
    def upload_audio_file(self, file_path, file_type='reference'):
        """
        Upload audio file to server
        
        Args:
            file_path: path to audio file
            file_type: 'reference' or 'practice'
        
        Returns:
            str: file_id from server, or None if failed
        
        NOTE: Discuss file size limits with Nathan
        """
        if not self.token:
            print("Not authenticated")
            return None
        
        try:
            # Read audio file as binary
            with open(file_path, 'rb') as f:
                audio_data = f.read()
            
            # Encode as base64 for JSON transport
            audio_base64 = base64.b64encode(audio_data).decode('utf-8')
            
            filename = os.path.basename(file_path)
            
            request = {
                "action": "upload_audio",
                "token": self.token,
                "filename": filename,
                "file_type": file_type,
                "data": audio_base64
            }
            
            print(f"Uploading {file_type} audio: {filename}")
            response = self._send_request(request)
            
            if response.get("status") == "success":
                file_id = response.get("file_id")
                print(f"Upload successful: {file_id}")
                return file_id
            
            print(f"Upload failed: {response.get('message', 'Unknown error')}")
            return None
            
        except Exception as e:
            print(f"Upload failed: {e}")
            return None
    
    def save_session(self, session_data):
        """
        Save session metadata to server
        
        Args:
            session_data: dict with session information
        
        Returns:
            bool: True if saved successfully
        """
        if not self.token:
            print("Not authenticated")
            return False
        
        request = {
            "action": "save_session",
            "token": self.token,
            "session_data": session_data
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            print("Session saved successfully")
            return True
        
        print(f"Save failed: {response.get('message', 'Unknown error')}")
        return False
    
    def save_session_with_audio(self, session_data, ref_audio_path, practice_audio_path):
        """
        Save complete session including audio files
        
        Args:
            session_data: session metadata dict
            ref_audio_path: path to reference audio file
            practice_audio_path: path to practice audio file
        
        Returns:
            bool: True if saved successfully
        """
        if not self.token:
            print("Not authenticated")
            return False
        
        # Upload reference audio
        print("Uploading reference audio...")
        ref_file_id = self.upload_audio_file(ref_audio_path, 'reference')
        if not ref_file_id:
            print("Failed to upload reference audio")
            return False
        
        # Upload practice audio
        print("Uploading practice audio...")
        practice_file_id = self.upload_audio_file(practice_audio_path, 'practice')
        if not practice_file_id:
            print("Failed to upload practice audio")
            return False
        
        # Add file IDs to session data
        session_data['reference_file_id'] = ref_file_id
        session_data['practice_file_id'] = practice_file_id
        session_data['reference_file'] = os.path.basename(ref_audio_path)
        session_data['practice_file'] = os.path.basename(practice_audio_path)
        
        # Save session with file references
        return self.save_session(session_data)
    
    def get_sessions(self, limit=10, offset=0):
        """
        Get list of user's sessions
        
        Args:
            limit: max number of sessions to return
            offset: pagination offset
        
        Returns:
            list: list of session dictionaries
        """
        if not self.token:
            print("Not authenticated")
            return []
        
        request = {
            "action": "get_session_history",
            "token": self.token,
            "limit": limit,
            "offset": offset
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            return response.get("sessions", [])
        
        print(f"Get sessions failed: {response.get('message', 'Unknown error')}")
        return []
    
    def get_session(self, session_id):
        """
        Get details of specific session
        
        Args:
            session_id: ID of session to retrieve
        
        Returns:
            dict: session data, or None if failed
        """
        if not self.token:
            print("Not authenticated")
            return None
        
        request = {
            "action": "get_session",
            "token": self.token,
            "session_id": session_id
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            return response.get("session_data")
        
        print(f"Get session failed: {response.get('message', 'Unknown error')}")
        return None
    
    def delete_session(self, session_id):
        """
        Delete a session
        
        Args:
            session_id: ID of session to delete
        
        Returns:
            bool: True if deleted successfully
        """
        if not self.token:
            print("Not authenticated")
            return False
        
        request = {
            "action": "delete_session",
            "token": self.token,
            "session_id": session_id
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            print(f"Session {session_id} deleted")
            return True
        
        print(f"Delete failed: {response.get('message', 'Unknown error')}")
        return False
    
    def download_audio_file(self, file_id, save_path):
        """
        Download audio file from server
        
        Args:
            file_id: server's file ID
            save_path: where to save the file locally
        
        Returns:
            bool: True if downloaded successfully
        
        TODO: Implement when Nathan adds download endpoint
        """
        if not self.token:
            print("Not authenticated")
            return False
        
        request = {
            "action": "download_audio",
            "token": self.token,
            "file_id": file_id
        }
        
        response = self._send_request(request)
        
        if response.get("status") == "success":
            audio_base64 = response.get("data")
            audio_data = base64.b64decode(audio_base64)
            
            with open(save_path, 'wb') as f:
                f.write(audio_data)
            
            print(f"Downloaded to {save_path}")
            return True
        
        print(f"Download failed: {response.get('message', 'Unknown error')}")
        return False


# Questions to discuss with Nathan:
"""
IMPORTANT: Coordinate these details with Nathan before implementation

1. CONNECTION:
   - Port number? (default: 8080)
   - TCP sockets or HTTP REST API?
   
2. MESSAGE FORMAT:
   - One JSON per request?
   - Newline-delimited JSON?
   - Length-prefixed messages?
   - Max message size?
   
3. AUTHENTICATION:
   - Token format?
   - Token expiration time?
   - Refresh token mechanism?
   
4. AUDIO STORAGE:
   - Base64 encoding in JSON (simple but large)?
   - Separate binary upload endpoint?
   - Max file size per upload?
   - Where does Nathan store files? (filesystem? database?)
   
5. ERROR CODES:
   - What error codes will Nathan's server return?
   - "invalid_token", "session_not_found", etc.
   
6. RESPONSE FORMAT:
   - All responses: {"status": "success/error", "message": "...", ...}?
   - Or different format?
"""


if __name__ == "__main__":
    print("NetworkClient ready for implementation")
    print("\nNext steps:")
    print("  1. Meet with Nathan to finalize API details")
    print("  2. Update this file based on his server implementation")
    print("  3. Test basic operations (login, save, retrieve)")
    print("  4. Integrate with GUI")
    print("\nSee questions at bottom of file to discuss with Nathan")