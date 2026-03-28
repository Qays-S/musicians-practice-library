import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: dashboard
    color: "#2b2b2b"
    
    signal newAnalysis()
    signal viewHistory()
    signal showProgressCharts()
    signal showLeaderboard()
    signal showAchievements()
    signal logout()
    
    ScrollView {
        anchors.fill: parent
        anchors.margins: 30
        
        ColumnLayout {
            width: parent.width
            spacing: 30
            
            // Welcome Header
            ColumnLayout {
                spacing: 10
                
                Text {
                    text: "Welcome back, " + userManager.currentUserFullName
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    color: "#e0e0e0"
                }
                
                Text {
                    text: "What would you like to do today?"
                    font.pixelSize: 14
                    color: "#999999"
                }
            }
            
            // Stats Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 20
                
                StatCard {
                    Layout.fillWidth: true
                    title: "Total Sessions"
                    value: sessionManager.getTotalSessions()
                    icon: "🎵"
                }
                
                StatCard {
                    Layout.fillWidth: true
                    title: "Average Score"
                    value: sessionManager.getAverageScore().toFixed(1)
                    icon: "⭐"
                }
            }
            
            // Spacer between stats and action cards
            Item { Layout.preferredHeight: 10 }
            
            // Action Cards with emojis
            DashboardCard {
                Layout.fillWidth: true
                title: "View Session History"
                description: "See all your past practice sessions and scores"
                icon: "📊"
                onClicked: viewHistory()
            }
            
            DashboardCard {
                Layout.fillWidth: true
                title: "Progress Charts"
                description: "Track your improvement over time with visualizations"
                icon: "📈"
                onClicked: showProgressCharts()
            }
            
            DashboardCard {
                Layout.fillWidth: true
                title: "Leaderboard"
                description: "See how you rank against other musicians"
                icon: "🏆"
                onClicked: showLeaderboard()
            }
            
            DashboardCard {
                Layout.fillWidth: true
                title: "Achievements & Streaks"
                description: "Track your progress and unlock badges"
                icon: "🏅"
                onClicked: showAchievements()
            }
            
            DashboardCard {
                Layout.fillWidth: true
                title: "New Analysis"
                description: "Analyze a new practice session"
                icon: "🎹"
                highlighted: true
                onClicked: newAnalysis()
            }
            
            Item { Layout.fillHeight: true }
            
            // Bottom Buttons
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 15
                
                Button {
                    text: "Switch User"
                    onClicked: logout()
                    
                    background: Rectangle {
                        color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                        radius: 6
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "#e0e0e0"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                
                Button {
                    text: "Logout"
                    onClicked: logout()
                    
                    background: Rectangle {
                        color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                        radius: 6
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "#e0e0e0"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
