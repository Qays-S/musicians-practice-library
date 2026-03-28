import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: sessionCard
    height: noteText.visible ? 200 : 160
    color: "#3c3c3c"
    border.color: "#555555"
    border.width: 1
    radius: 8
    
    property var sessionData: null
    
    signal clicked()
    signal deleteRequested(string sessionId)
    
    // Hover effect
    states: State {
        name: "hovered"
        when: mouseArea.containsMouse
        PropertyChanges { target: sessionCard; color: "#4a4a4a" }
    }
    
    transitions: Transition {
        ColorAnimation { duration: 150 }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sessionCard.clicked()
    }
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 10
        
        // Header row (date and grade)
        RowLayout {
            Layout.fillWidth: true
            spacing: 15
            
            ColumnLayout {
                spacing: 3
                
                Text {
                    text: sessionData ? sessionData.date : ""
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    color: "#e0e0e0"
                }
                
                Text {
                    text: sessionData ? sessionData.time : ""
                    font.pixelSize: 11
                    color: "#999999"
                }
                
                Text {
                    text: sessionData && sessionData.instrument ? "🎵 " + sessionData.instrument : ""
                    font.pixelSize: 10
                    color: "#ffc107"
                }
            }
            
            Item { Layout.fillWidth: true }
            
            // Delete button
            Button {
                id: deleteButton
                width: 35
                height: 35
                
                background: Rectangle {
                    color: parent.hovered ? "#c82333" : "#dc3545"
                    radius: 6
                    opacity: deleteButton.hovered ? 1.0 : 0.9
                }
                
                contentItem: Text {
                    text: "🗑️"
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    
                    onClicked: {
                        mouse.accepted = true
                        sessionCard.deleteRequested(sessionData.sessionId)
                    }
                }
            }
            
            // Grade badge
            Rectangle {
                width: 50
                height: 40
                color: sessionData ? sessionData.gradeColor : "#6c757d"
                radius: 6
                
                Text {
                    anchors.centerIn: parent
                    text: sessionData ? sessionData.grade : ""
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    color: "#ffffff"
                }
            }
        }
        
        // Files
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3
            
            Text {
                text: "Reference: " + (sessionData ? sessionData.referenceFile : "")
                font.pixelSize: 11
                color: "#999999"
                elide: Text.ElideMiddle
                Layout.fillWidth: true
            }
            
            Text {
                text: "Practice: " + (sessionData ? sessionData.practiceFile : "")
                font.pixelSize: 11
                color: "#999999"
                elide: Text.ElideMiddle
                Layout.fillWidth: true
            }
        }
        
        // Note preview
        Rectangle {
            id: noteText
            Layout.fillWidth: true
            height: (sessionData && sessionData.notes !== "") ? 30 : 0
            color: "#2b2b2b"
            radius: 4
            visible: sessionData && sessionData.notes !== ""
            
            Text {
                anchors.fill: parent
                anchors.margins: 8
                text: sessionData && sessionData.notes ? "Note: " + sessionData.notes.substring(0, 80) + (sessionData.notes.length > 80 ? "..." : "") : ""
                font.pixelSize: 10
                color: "#999999"
                elide: Text.ElideRight
            }
        }
        
        // Scores row
        RowLayout {
            Layout.fillWidth: true
            spacing: 15
            
            ScoreDisplay {
                label: "Overall"
                score: sessionData ? sessionData.overallScore : 0
                scoreColor: "#ffc107"
            }
            
            ScoreDisplay {
                label: "Pitch"
                score: sessionData ? sessionData.pitchScore : 0
                scoreColor: "#28a745"
            }
            
            ScoreDisplay {
                label: "Timing"
                score: sessionData ? sessionData.timingScore : 0
                scoreColor: "#ffc107"
            }
        }
    }
}
