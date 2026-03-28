"""
User Manager - PyQt Model for User Authentication
"""

from PyQt6.QtCore import QObject, pyqtSignal, pyqtSlot, pyqtProperty
from storage.local_storage import LocalStorage


class UserManager(QObject):
    """Manages user authentication and registration"""
    
    currentUserChanged = pyqtSignal()
    loginSuccess = pyqtSignal(str)  # username
    loginFailed = pyqtSignal(str)   # error message
    
    def __init__(self):
        super().__init__()
        self.storage = LocalStorage()
        self._current_user = None
        self._current_username = None
    
    @pyqtProperty(str, notify=currentUserChanged)
    def currentUsername(self):
        """Get current logged-in username"""
        return self._current_username or ""
    
    @pyqtProperty(str, notify=currentUserChanged)
    def currentUserFullName(self):
        """Get current user's full name"""
        if self._current_user:
            return f"{self._current_user['first_name']} {self._current_user['last_name']}"
        return ""
    
    @pyqtSlot(str, result=bool)
    def userExists(self, username):
        """Check if username exists"""
        return self.storage.user_exists(username)
    
    @pyqtSlot(str, str, str, result=bool)
    def registerUser(self, first_name, last_name, username):
        """Register a new user"""
        print(f"Registering user: {first_name} {last_name} ({username})")
        
        if self.storage.user_exists(username):
            print("Username already exists")
            self.loginFailed.emit("Username already exists")
            return False
        
        # Call storage with correct arguments
        success, message = self.storage.register_user(
            first_name.strip(), 
            last_name.strip(), 
            username.strip()
        )
        
        print(f"Registration result: {success}, {message}")
        
        if success:
            # Auto-login after successful registration
            self._login(username.strip())
        else:
            self.loginFailed.emit(message)
            
        return success
    
    @pyqtSlot(str, result=bool)
    def login(self, username):
        """Login existing user"""
        if not self.storage.user_exists(username):
            self.loginFailed.emit("User not found")
            return False
        
        self._login(username)
        return True
    
    @pyqtSlot()
    def loginAsGuest(self):
        """Login as guest user"""
        # Register guest if doesn't exist
        if not self.storage.user_exists("guest"):
            self.storage.register_user("Guest", "User", "guest")
        self._login("guest")
    
    @pyqtSlot()
    def logout(self):
        """Logout current user"""
        self._current_user = None
        self._current_username = None
        self.currentUserChanged.emit()
    
    @pyqtSlot(result=bool)
    def hasUsers(self):
        """Check if any users exist"""
        return len(self.storage.get_all_usernames()) > 0
    
    @pyqtSlot(result=list)
    def getAllUsernames(self):
        """Get list of all usernames"""
        return self.storage.get_all_usernames()
    
    def _login(self, username):
        """Internal login method"""
        self._current_username = username
        self._current_user = self.storage.get_user(username)
        self.currentUserChanged.emit()
        self.loginSuccess.emit(username)
        print(f"Login successful: {username}")