import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15

ApplicationWindow {
    id: root
    width: 900
    height: 960
    visible: true
    title: "Musicians Library"
    color: themeManager.bgDark
    
    // Theme colors
    property color bgDark: "#2b2b2b"
    property color bgMedium: "#3c3c3c"
    property color bgLight: "#4a4a4a"
    property color textPrimary: "#e0e0e0"
    property color textDim: "#999999"
    property color accent: "#6c757d"
    property color accentHover: "#5a6268"
    property color success: "#28a745"
    property color warning: "#ffc107"
    property color border: "#555555"
    
    // Signal handlers - handle login/register success globally
    Connections {
        target: userManager
        function onLoginSuccess(username) {
            console.log("User logged in:", username)
            sessionManager.setCurrentUser(username)
            achievementManager.setCurrentUser(username)
            themeManager.setCurrentUser(username)
            // Push dashboard
            viewStack.push(dashboardView)
        }
    }
    
    // View stack
    StackView {
        id: viewStack
        anchors.fill: parent
        initialItem: welcomeView
        
        // Welcome Screen
        Component {
            id: welcomeView
            WelcomeScreen {
                onProceed: {
                    if (userManager.hasUsers()) {
                        viewStack.push(loginView)
                    } else {
                        viewStack.push(registerView)
                    }
                }
                onExit: Qt.quit()
            }
        }
        
        // Login Screen
        Component {
            id: loginView
            LoginScreen {
                onRegisterRequested: viewStack.push(registerView)
            }
        }
        
        // Register Screen
        Component {
            id: registerView
            RegisterScreen {
                onBackToLogin: viewStack.pop()
            }
        }
        
        // Dashboard
        Component {
            id: dashboardView
            Dashboard {
                onNewAnalysis: viewStack.push(analysisView)
                onViewHistory: viewStack.push(historyView)
                onShowProgressCharts: viewStack.push(progressChartsView)
                onShowLeaderboard: viewStack.push(leaderboardView)
                onShowAchievements: viewStack.push(achievementsView)
                onLogout: {
                    userManager.logout()
                    viewStack.clear()
                    viewStack.push(welcomeView)
                }
            }
        }
        
        // Analysis View
        Component {
            id: analysisView
            AnalysisView {
                onBack: viewStack.pop()
            }
        }
        
        // History View
        Component {
            id: historyView
            HistoryView {
                onBack: viewStack.pop()
            }
        }
        
        // Progress Charts View
        Component {
            id: progressChartsView
            ProgressChartsView {
                onBack: viewStack.pop()
            }
        }
        
        // Leaderboard View
        Component {
            id: leaderboardView
            LeaderboardView {
                onBack: viewStack.pop()
            }
        }
        
        // Achievements View
        Component {
            id: achievementsView
            AchievementsView {
                onBack: viewStack.pop()
            }
        }
    }
}
