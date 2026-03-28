"""
Theme Manager - Manages light/dark theme preferences
"""

from PyQt6.QtCore import QObject, pyqtSignal, pyqtSlot, pyqtProperty
from storage.local_storage import LocalStorage
import json
from pathlib import Path


class ThemeManager(QObject):
    """Manages theme preferences"""
    
    themeChanged = pyqtSignal()
    
    def __init__(self):
        super().__init__()
        self.storage = LocalStorage()
        self._current_username = None
        self._is_dark_mode = True  # Default to dark
        self._load_theme()
    
    def _load_theme(self):
        """Load theme preference from file"""
        theme_file = Path.home() / '.musicians_library' / 'theme.json'
        if theme_file.exists():
            try:
                with open(theme_file, 'r') as f:
                    data = json.load(f)
                    if self._current_username and self._current_username in data:
                        self._is_dark_mode = data[self._current_username]
            except:
                pass
    
    def _save_theme(self):
        """Save theme preference to file"""
        theme_file = Path.home() / '.musicians_library' / 'theme.json'
        theme_file.parent.mkdir(exist_ok=True)
        
        data = {}
        if theme_file.exists():
            try:
                with open(theme_file, 'r') as f:
                    data = json.load(f)
            except:
                pass
        
        if self._current_username:
            data[self._current_username] = self._is_dark_mode
            
        with open(theme_file, 'w') as f:
            json.dump(data, f)
    
    @pyqtSlot(str)
    def setCurrentUser(self, username):
        """Set current user and load their theme"""
        self._current_username = username
        self._load_theme()
        self.themeChanged.emit()
    
    @pyqtProperty(bool, notify=themeChanged)
    def isDarkMode(self):
        """Get whether dark mode is enabled"""
        return self._is_dark_mode
    
    @pyqtSlot()
    def toggleTheme(self):
        """Toggle between light and dark theme"""
        self._is_dark_mode = not self._is_dark_mode
        self._save_theme()
        self.themeChanged.emit()
    
    # Color properties
    @pyqtProperty(str, notify=themeChanged)
    def bgDark(self):
        return "#2b2b2b" if self._is_dark_mode else "#f8f9fa"
    
    @pyqtProperty(str, notify=themeChanged)
    def bgMedium(self):
        return "#3c3c3c" if self._is_dark_mode else "#ffffff"
    
    @pyqtProperty(str, notify=themeChanged)
    def bgLight(self):
        return "#4a4a4a" if self._is_dark_mode else "#e9ecef"
    
    @pyqtProperty(str, notify=themeChanged)
    def textPrimary(self):
        return "#e0e0e0" if self._is_dark_mode else "#212529"
    
    @pyqtProperty(str, notify=themeChanged)
    def textSecondary(self):
        return "#999999" if self._is_dark_mode else "#6c757d"
    
    @pyqtProperty(str, notify=themeChanged)
    def border(self):
        return "#555555" if self._is_dark_mode else "#dee2e6"
    
    @pyqtProperty(str, notify=themeChanged)
    def accent(self):
        return "#6c757d" if self._is_dark_mode else "#0d6efd"
    
    @pyqtProperty(str, notify=themeChanged)
    def accentHover(self):
        return "#5a6268" if self._is_dark_mode else "#0b5ed7"