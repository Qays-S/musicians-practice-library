import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: achievementsView
    color: "#2b2b2b"
    
    signal back()
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20
        
        // Header
        RowLayout {
            Layout.fillWidth: true
            
            Text {
                text: "🏅 Achievements & Streaks"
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
        
        // Streak stats
        Rectangle {
            Layout.fillWidth: true
            height: 120
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            
            RowLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 30
                
                ColumnLayout {
                    spacing: 8
                    
                    Text {
                        text: "🔥 Current Streak"
                        font.pixelSize: 14
                        color: "#999999"
                    }
                    
                    Text {
                        text: achievementManager.getCurrentStreak() + " days"
                        font.pixelSize: 32
                        font.weight: Font.Bold
                        color: "#ffc107"
                    }
                }
                
                Rectangle {
                    width: 1
                    Layout.fillHeight: true
                    color: "#555555"
                }
                
                ColumnLayout {
                    spacing: 8
                    
                    Text {
                        text: "⭐ Longest Streak"
                        font.pixelSize: 14
                        color: "#999999"
                    }
                    
                    Text {
                        text: achievementManager.getLongestStreak() + " days"
                        font.pixelSize: 32
                        font.weight: Font.Bold
                        color: "#28a745"
                    }
                }
                
                Rectangle {
                    width: 1
                    Layout.fillHeight: true
                    color: "#555555"
                }
                
                ColumnLayout {
                    spacing: 8
                    
                    Text {
                        text: "🏆 Achievements"
                        font.pixelSize: 14
                        color: "#999999"
                    }
                    
                    Text {
                        text: achievementManager.getUnlockedCount() + " / " + achievementManager.getTotalAchievements()
                        font.pixelSize: 32
                        font.weight: Font.Bold
                        color: "#17a2b8"
                    }
                }
                
                Item { Layout.fillWidth: true }
            }
        }
        
        // Achievements grid
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            
            Flow {
                width: parent.width
                spacing: 15
                
                Repeater {
                    model: achievementManager.getAchievements()
                    
                    Rectangle {
                        width: (parent.width - 15) / 2
                        height: 160
                        color: modelData.unlocked ? "#3c3c3c" : "#2b2b2b"
                        border.color: modelData.unlocked ? "#ffc107" : "#555555"
                        border.width: modelData.unlocked ? 2 : 1
                        radius: 8
                        opacity: modelData.unlocked ? 1.0 : 0.6
                        
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 8
                            
                            // Icon and title
                            RowLayout {
                                spacing: 10
                                
                                Text {
                                    text: modelData.icon
                                    font.pixelSize: 32
                                }
                                
                                ColumnLayout {
                                    spacing: 2
                                    
                                    Text {
                                        text: modelData.title
                                        font.pixelSize: 14
                                        font.weight: Font.Bold
                                        color: modelData.unlocked ? "#ffc107" : "#999999"
                                    }
                                    
                                    Text {
                                        text: modelData.unlocked ? "UNLOCKED" : "LOCKED"
                                        font.pixelSize: 10
                                        color: modelData.unlocked ? "#28a745" : "#666666"
                                    }
                                }
                                
                                Item { Layout.fillWidth: true }
                            }
                            
                            // Description
                            Text {
                                Layout.fillWidth: true
                                text: modelData.description
                                font.pixelSize: 11
                                color: "#999999"
                                wrapMode: Text.WordWrap
                            }
                            
                            // Progress bar
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 6
                                    color: "#2b2b2b"
                                    radius: 3
                                    
                                    Rectangle {
                                        width: parent.width * (modelData.progress / modelData.goal)
                                        height: parent.height
                                        color: modelData.unlocked ? "#28a745" : "#6c757d"
                                        radius: 3
                                    }
                                }
                                
                                Text {
                                    text: modelData.progress + " / " + modelData.goal
                                    font.pixelSize: 9
                                    color: "#666666"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
