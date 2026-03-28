import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: leaderboardView
    color: "#2b2b2b"
    
    signal back()
    
    property int filterMode: 0  // 0=All Time, 1=This Week, 2=This Month
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20
        
        // Header
        RowLayout {
            Layout.fillWidth: true
            
            Text {
                text: "🏆 Leaderboard"
                font.pixelSize: 24
                font.weight: Font.Bold
                color: "#e0e0e0"
            }
            
            Item { Layout.fillWidth: true }
            
            Button {
                text: "← Back to Dashboard"
                
                background: Rectangle {
                    color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                    border.color: "#555555"
                    border.width: 1
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 13
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: back()
            }
        }
        
        // Filter buttons
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            
            Button {
                text: "All Time"
                Layout.preferredHeight: 35
                
                background: Rectangle {
                    color: filterMode === 0 ? "#6c757d" : (parent.hovered ? "#4a4a4a" : "#3c3c3c")
                    border.color: "#555555"
                    border.width: 1
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: filterMode = 0
            }
            
            Button {
                text: "This Week"
                Layout.preferredHeight: 35
                
                background: Rectangle {
                    color: filterMode === 1 ? "#6c757d" : (parent.hovered ? "#4a4a4a" : "#3c3c3c")
                    border.color: "#555555"
                    border.width: 1
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: filterMode = 1
            }
            
            Button {
                text: "This Month"
                Layout.preferredHeight: 35
                
                background: Rectangle {
                    color: filterMode === 2 ? "#6c757d" : (parent.hovered ? "#4a4a4a" : "#3c3c3c")
                    border.color: "#555555"
                    border.width: 1
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: filterMode = 2
            }
            
            Item { Layout.fillWidth: true }
        }
        
        // Leaderboard list
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            
            ColumnLayout {
                anchors.fill: parent
                spacing: 0
                
                // Header row
                Rectangle {
                    Layout.fillWidth: true
                    height: 50
                    color: "#2b2b2b"
                    radius: 8
                    
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10
                        
                        Text {
                            Layout.preferredWidth: 50
                            text: "Rank"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: "#999999"
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: "Player"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: "#999999"
                        }
                        
                        Text {
                            Layout.preferredWidth: 80
                            text: "Score"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: "#999999"
                            horizontalAlignment: Text.AlignRight
                        }
                        
                        Text {
                            Layout.preferredWidth: 60
                            text: "Grade"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: "#999999"
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
                
                // Leaderboard entries
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    
                    ListView {
                        id: leaderboardList
                        model: getLeaderboardData()
                        spacing: 0
                        
                        delegate: Rectangle {
                            width: leaderboardList.width
                            height: 60
                            color: modelData.isCurrentUser ? "#4a4a4a" : (index % 2 === 0 ? "#3c3c3c" : "#353535")
                            
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: 1
                                color: "#555555"
                            }
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 15
                                spacing: 10
                                
                                // Rank with medal
                                Text {
                                    Layout.preferredWidth: 50
                                    text: getRankDisplay(index)
                                    font.pixelSize: 18
                                    font.weight: Font.Bold
                                    color: getRankColor(index)
                                }
                                
                                // Username
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.username + (modelData.isCurrentUser ? " (You)" : "")
                                    font.pixelSize: 14
                                    font.weight: modelData.isCurrentUser ? Font.Bold : Font.Normal
                                    color: modelData.isCurrentUser ? "#ffc107" : "#e0e0e0"
                                }
                                
                                // Score
                                Text {
                                    Layout.preferredWidth: 80
                                    text: modelData.score.toFixed(1)
                                    font.pixelSize: 18
                                    font.weight: Font.Bold
                                    color: "#ffc107"
                                    horizontalAlignment: Text.AlignRight
                                }
                                
                                // Grade badge
                                Rectangle {
                                    Layout.preferredWidth: 60
                                    Layout.preferredHeight: 35
                                    color: modelData.gradeColor
                                    radius: 6
                                    
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.grade
                                        font.pixelSize: 16
                                        font.weight: Font.Bold
                                        color: "#ffffff"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    function getRankDisplay(index) {
        if (index === 0) return "🥇"
        if (index === 1) return "🥈"
        if (index === 2) return "🥉"
        return (index + 1).toString()
    }
    
    function getRankColor(index) {
        if (index === 0) return "#ffd700"
        if (index === 1) return "#c0c0c0"
        if (index === 2) return "#cd7f32"
        return "#999999"
    }
    
    function getLeaderboardData() {
        var allUsers = userManager.getAllUsernames()
        var leaderboard = []
        
        for (var i = 0; i < allUsers.length; i++) {
            var username = allUsers[i]
            var sessions = sessionManager.getSessionsForUser(username, filterMode)
            
            if (sessions.length === 0) continue
            
            // Calculate average score
            var total = 0
            for (var j = 0; j < sessions.length; j++) {
                total += sessions[j].overallScore
            }
            var avgScore = total / sessions.length
            
            leaderboard.push({
                username: username,
                score: avgScore,
                grade: sessions[0].grade,
                gradeColor: sessions[0].gradeColor,
                isCurrentUser: username === userManager.currentUsername
            })
        }
        
        // Sort by score descending
        leaderboard.sort(function(a, b) {
            return b.score - a.score
        })
        
        // Take top 10
        return leaderboard.slice(0, 10)
    }
}
