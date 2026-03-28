#!/usr/bin/env python3
"""
Musicians Library - PyQt6 + QML Version
Main Entry Point

Run with: python3 src/main.py
"""

import sys
import os
from pathlib import Path

# Silence Qt warnings
os.environ["QT_LOGGING_RULES"] = "*.debug=false;qt.qml.connections=false"
os.environ["QT_QUICK_CONTROLS_STYLE"] = "Basic"

from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQml import QQmlApplicationEngine
from PyQt6.QtCore import QUrl

# Add src directory to path
sys.path.insert(0, str(Path(__file__).parent))

# Import models
from models.session_manager import SessionManager
from models.user_manager import UserManager
from models.analysis_manager import AnalysisManager
from models.achievement_manager import AchievementManager
from models.theme_manager import ThemeManager


def main():
    """Initialize and run the application"""
    app = QGuiApplication(sys.argv)
    app.setApplicationName("Musicians Library")
    app.setOrganizationName("Appalachian State")
    
    # Create QML engine
    engine = QQmlApplicationEngine()
    
    # Create and register models
    session_manager = SessionManager()
    user_manager = UserManager()
    analysis_manager = AnalysisManager()
    achievement_manager = AchievementManager()
    theme_manager = ThemeManager()
    
    # Set context properties (accessible from QML)
    context = engine.rootContext()
    context.setContextProperty("sessionManager", session_manager)
    context.setContextProperty("userManager", user_manager)
    context.setContextProperty("analysisManager", analysis_manager)
    context.setContextProperty("achievementManager", achievement_manager)
    context.setContextProperty("themeManager", theme_manager)
    
    # Load main QML file
    qml_file = Path(__file__).parent / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))
    
    if not engine.rootObjects():
        print("Failed to load QML")
        return -1
    
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())