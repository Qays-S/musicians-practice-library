"""
Session Manager - PyQt Model for Session Data
Connects local storage to QML UI
"""

from PyQt6.QtCore import QObject, pyqtSignal, pyqtSlot, pyqtProperty
from storage.local_storage import LocalStorage
from datetime import datetime


class SessionManager(QObject):
    """Manages session data and exposes it to QML"""
    
    sessionsChanged = pyqtSignal()
    
    def __init__(self):
        super().__init__()
        self.storage = LocalStorage()
        self._current_username = None
        
    @pyqtProperty(list, notify=sessionsChanged)
    def sessions(self):
        """Return list of sessions for current user"""
        if not self._current_username:
            return []
        
        # Correct parameter order: get_sessions(limit=None, username=...)
        all_sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        
        # Convert to QML-friendly format
        qml_sessions = []
        for session in all_sessions:
            timestamp = datetime.fromisoformat(session['timestamp'])
            qml_sessions.append({
                'sessionId': session['session_id'],
                'id': session['session_id'],
                'date': timestamp.strftime("%B %d, %Y"),
                'time': timestamp.strftime("%I:%M %p"),
                'fullDate': timestamp.strftime("%B %d, %Y at %I:%M %p"),
                'overallScore': round(session['overall_score'], 1),
                'pitchScore': round(session['pitch_score'], 1),
                'timingScore': round(session['timing_score'], 1),
                'grade': session['grade'],
                'instrument': session.get('instrument', 'Unknown'),
                'referenceFile': session.get('reference_file', ''),
                'practiceFile': session.get('practice_file', ''),
                'referencePath': session.get('reference_path', ''),
                'practicePath': session.get('practice_path', ''),
                'notes': session.get('note', ''),
                'gradeColor': self._get_grade_color(session['grade']),
                'pitch_details': session.get('pitch_details', {}),
                'timing_details': session.get('timing_details', {})
            })
        
        return qml_sessions
    
    @pyqtSlot(str)
    def setCurrentUser(self, username):
        """Set the current user"""
        print(f"SessionManager: Setting current user to {username}")
        self._current_username = username
        self.sessionsChanged.emit()
    
    @pyqtSlot()
    def refresh(self):
        """Force refresh of sessions for current user"""
        print(f"SessionManager: Refreshing sessions for {self._current_username}")
        # Recreate storage instance to force reload from disk
        self.storage = LocalStorage()
        self.sessionsChanged.emit()
    
    @pyqtSlot(str, str)
    def updateNote(self, session_id, note):
        """Update note for a session"""
        success = self.storage.update_session_note(session_id, note)
        if success:
            self.sessionsChanged.emit()
        return success
    
    @pyqtSlot(str, result=str)
    def getNote(self, session_id):
        """Get note for a session"""
        return self.storage.get_session_note(session_id)
    
    @pyqtSlot(str, result=bool)
    def deleteSession(self, session_id):
        """Delete a session by ID"""
        print(f"SessionManager: Deleting session {session_id}")
        success = self.storage.delete_session(session_id)
        if success:
            self.sessionsChanged.emit()
        return success
    
    @pyqtSlot(str, int, result=list)
    def getSessionsForUser(self, username, filter_mode):
        """Get sessions for a specific user with time filter
        filter_mode: 0=All Time, 1=This Week, 2=This Month
        """
        from datetime import datetime, timedelta
        
        all_sessions = self.storage.get_sessions(limit=None, username=username)
        
        # Apply time filter
        if filter_mode > 0:
            now = datetime.now()
            if filter_mode == 1:  # This Week
                cutoff = now - timedelta(days=7)
            else:  # This Month
                cutoff = now - timedelta(days=30)
            
            all_sessions = [s for s in all_sessions 
                          if datetime.fromisoformat(s['timestamp']) >= cutoff]
        
        # Convert to QML format
        qml_sessions = []
        for session in all_sessions:
            timestamp = datetime.fromisoformat(session['timestamp'])
            qml_sessions.append({
                'sessionId': session['session_id'],
                'id': session['session_id'],
                'date': timestamp.strftime("%B %d, %Y"),
                'time': timestamp.strftime("%I:%M %p"),
                'fullDate': timestamp.strftime("%B %d, %Y at %I:%M %p"),
                'overallScore': round(session['overall_score'], 1),
                'pitchScore': round(session['pitch_score'], 1),
                'timingScore': round(session['timing_score'], 1),
                'grade': session['grade'],
                'gradeColor': self._get_grade_color(session['grade'])
            })
        
        return qml_sessions
    
    @pyqtSlot(result=int)
    def getTotalSessions(self):
        """Get total number of sessions for current user"""
        if not self._current_username:
            return 0
        # Correct parameter order
        sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        return len(sessions)
    
    @pyqtSlot(result=float)
    def getAverageScore(self):
        """Get average score for current user"""
        if not self._current_username:
            return 0.0
        
        # Correct parameter order
        sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        if not sessions:
            return 0.0
        
        total = sum(s['overall_score'] for s in sessions)
        return round(total / len(sessions), 1)
    
    def _get_grade_color(self, grade):
        """Get color for grade badge"""
        if grade in ["A+", "A", "A-"]:
            return "#28a745"
        elif grade in ["B+", "B", "B-"]:
            return "#17a2b8"
        elif grade in ["C+", "C", "C-"]:
            return "#ffc107"
        else:
            return "#dc3545"