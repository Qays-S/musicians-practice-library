import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: chartsView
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
                text: "Progress Charts"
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
        
        // Chart
        ProgressChart {
            Layout.fillWidth: true
            Layout.fillHeight: true
            sessions: sessionManager.sessions
        }
        
        // Stats summary
        Rectangle {
            Layout.fillWidth: true
            height: 100
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            
            RowLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 30
                
                ColumnLayout {
                    spacing: 5
                    
                    Text {
                        text: "Total Sessions"
                        font.pixelSize: 12
                        color: "#999999"
                    }
                    
                    Text {
                        text: sessionManager.getTotalSessions()
                        font.pixelSize: 28
                        font.weight: Font.Bold
                        color: "#17a2b8"
                    }
                }
                
                Rectangle {
                    width: 1
                    Layout.fillHeight: true
                    color: "#555555"
                }
                
                ColumnLayout {
                    spacing: 5
                    
                    Text {
                        text: "Average Score"
                        font.pixelSize: 12
                        color: "#999999"
                    }
                    
                    Text {
                        text: sessionManager.getAverageScore().toFixed(1)
                        font.pixelSize: 28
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
                    spacing: 5
                    
                    Text {
                        text: "Trend"
                        font.pixelSize: 12
                        color: "#999999"
                    }
                    
                    Text {
                        text: getTrend()
                        font.pixelSize: 28
                        font.weight: Font.Bold
                        color: getTrendColor()
                    }
                }
                
                Item { Layout.fillWidth: true }
            }
        }
    }
    
    function getTrend() {
        var sessions = sessionManager.sessions
        if (sessions.length < 2) return "—"
        
        var recent = sessions[0].overallScore
        var older = sessions[Math.min(4, sessions.length - 1)].overallScore
        var diff = recent - older
        
        if (diff > 2) return "↑ " + diff.toFixed(1)
        if (diff < -2) return "↓ " + Math.abs(diff).toFixed(1)
        return "→ Stable"
    }
    
    function getTrendColor() {
        var sessions = sessionManager.sessions
        if (sessions.length < 2) return "#999999"
        
        var recent = sessions[0].overallScore
        var older = sessions[Math.min(4, sessions.length - 1)].overallScore
        var diff = recent - older
        
        if (diff > 2) return "#28a745"
        if (diff < -2) return "#dc3545"
        return "#999999"
    }
}
