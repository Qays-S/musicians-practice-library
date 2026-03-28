"""
Achievement Manager - Tracks streaks and achievements
"""

from PyQt6.QtCore import QObject, pyqtSignal, pyqtSlot, pyqtProperty
from storage.local_storage import LocalStorage
from datetime import datetime, timedelta


class AchievementManager(QObject):
    """Manages user achievements and streaks"""
    
    achievementsChanged = pyqtSignal()
    
    def __init__(self):
        super().__init__()
        self.storage = LocalStorage()
        self._current_username = None
    
    @pyqtSlot(str)
    def setCurrentUser(self, username):
        """Set the current user"""
        self._current_username = username
        self.achievementsChanged.emit()
    
    @pyqtSlot(result=int)
    def getCurrentStreak(self):
        """Get current practice streak in days"""
        if not self._current_username:
            return 0
        
        sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        if not sessions:
            return 0
        
        # Sort by date (newest first)
        sessions.sort(key=lambda s: s['timestamp'], reverse=True)
        
        # Check streak from today backwards
        streak = 0
        current_date = datetime.now().date()
        
        for session in sessions:
            session_date = datetime.fromisoformat(session['timestamp']).date()
            
            # Check if this session is on the expected date
            expected_date = current_date - timedelta(days=streak)
            
            if session_date == expected_date:
                streak += 1
                # Move to previous day if we found a session for current expected date
                if streak == 1 or session_date < current_date:
                    current_date = session_date
            elif session_date < expected_date:
                # Gap in streak
                break
        
        return streak
    
    @pyqtSlot(result=int)
    def getLongestStreak(self):
        """Get longest streak ever achieved"""
        if not self._current_username:
            return 0
        
        sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        if not sessions:
            return 0
        
        # Sort by date (oldest first)
        sessions.sort(key=lambda s: s['timestamp'])
        
        max_streak = 0
        current_streak = 1
        last_date = datetime.fromisoformat(sessions[0]['timestamp']).date()
        
        for session in sessions[1:]:
            session_date = datetime.fromisoformat(session['timestamp']).date()
            
            if session_date == last_date + timedelta(days=1):
                current_streak += 1
                max_streak = max(max_streak, current_streak)
            elif session_date != last_date:
                current_streak = 1
            
            last_date = session_date
        
        return max(max_streak, current_streak)
    
    @pyqtSlot(result=list)
    def getAchievements(self):
        """Get all achievements with unlock status"""
        if not self._current_username:
            return []
        
        sessions = self.storage.get_sessions(limit=None, username=self._current_username)
        total_sessions = len(sessions)
        
        # Calculate stats
        current_streak = self.getCurrentStreak()
        longest_streak = self.getLongestStreak()
        
        avg_score = 0
        if sessions:
            avg_score = sum(s['overall_score'] for s in sessions) / len(sessions)
        
        perfect_scores = sum(1 for s in sessions if s['overall_score'] >= 95)
        
        # Define achievements
        achievements = [
            # Session milestones
            {
                'id': 'first_session',
                'title': 'First Steps',
                'description': 'Complete your first practice session',
                'icon': '🎵',
                'unlocked': total_sessions >= 1,
                'progress': min(total_sessions, 1),
                'goal': 1
            },
            {
                'id': '10_sessions',
                'title': 'Dedicated',
                'description': 'Complete 10 practice sessions',
                'icon': '🎹',
                'unlocked': total_sessions >= 10,
                'progress': min(total_sessions, 10),
                'goal': 10
            },
            {
                'id': '50_sessions',
                'title': 'Committed',
                'description': 'Complete 50 practice sessions',
                'icon': '🎼',
                'unlocked': total_sessions >= 50,
                'progress': min(total_sessions, 50),
                'goal': 50
            },
            {
                'id': '100_sessions',
                'title': 'Century',
                'description': 'Complete 100 practice sessions',
                'icon': '💯',
                'unlocked': total_sessions >= 100,
                'progress': min(total_sessions, 100),
                'goal': 100
            },
            
            # Streak achievements
            {
                'id': '3_day_streak',
                'title': 'Getting Started',
                'description': 'Practice for 3 days in a row',
                'icon': '🔥',
                'unlocked': longest_streak >= 3,
                'progress': min(current_streak, 3),
                'goal': 3
            },
            {
                'id': '7_day_streak',
                'title': 'Week Warrior',
                'description': 'Practice for 7 days in a row',
                'icon': '⭐',
                'unlocked': longest_streak >= 7,
                'progress': min(current_streak, 7),
                'goal': 7
            },
            {
                'id': '30_day_streak',
                'title': 'Monthly Master',
                'description': 'Practice for 30 days in a row',
                'icon': '🏆',
                'unlocked': longest_streak >= 30,
                'progress': min(current_streak, 30),
                'goal': 30
            },
            
            # Score achievements
            {
                'id': 'first_a',
                'title': 'Grade A',
                'description': 'Score an A or higher',
                'icon': '🌟',
                'unlocked': any(s['overall_score'] >= 90 for s in sessions),
                'progress': 1 if any(s['overall_score'] >= 90 for s in sessions) else 0,
                'goal': 1
            },
            {
                'id': 'perfectionist',
                'title': 'Perfectionist',
                'description': 'Score 95+ on 10 sessions',
                'icon': '💎',
                'unlocked': perfect_scores >= 10,
                'progress': min(perfect_scores, 10),
                'goal': 10
            },
            {
                'id': 'high_avg',
                'title': 'Consistent Excellence',
                'description': 'Maintain an average score of 85+',
                'icon': '👑',
                'unlocked': avg_score >= 85 and total_sessions >= 5,
                'progress': int(avg_score) if total_sessions >= 5 else 0,
                'goal': 85
            }
        ]
        
        return achievements
    
    @pyqtSlot(result=int)
    def getUnlockedCount(self):
        """Get number of unlocked achievements"""
        achievements = self.getAchievements()
        return sum(1 for a in achievements if a['unlocked'])
    
    @pyqtSlot(result=int)
    def getTotalAchievements(self):
        """Get total number of achievements"""
        return len(self.getAchievements())
