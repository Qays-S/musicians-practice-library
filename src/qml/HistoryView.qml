import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: historyView
    color: "#2b2b2b"
    
    signal back()
    
    property string instrumentFilter: "All"
    
    function getFilteredSessions() {
        if (instrumentFilter === "All") {
            return sessionManager.sessions
        }
        return sessionManager.sessions.filter(function(session) {
            return session.instrument === instrumentFilter
        })
    }
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20
        
        // Header
        RowLayout {
            Layout.fillWidth: true
            
            Text {
                text: "Session History"
                font.pixelSize: 24
                font.weight: Font.Bold
                color: "#e0e0e0"
            }
            
            Item { Layout.fillWidth: true }
            
            Button {
                text: "← Back"
                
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
        
        // Instrument filter
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            
            Text {
                text: "Filter by Instrument:"
                font.pixelSize: 12
                color: "#999999"
            }
            
            ComboBox {
                id: instrumentFilterCombo
                model: ["All", "Piano", "Guitar", "Vocals", "Violin", "Drums", "Bass", "Saxophone", "Flute", "Other"]
                
                background: Rectangle {
                    color: "#3c3c3c"
                    border.color: "#555555"
                    border.width: 1
                    radius: 6
                }
                
                contentItem: Text {
                    text: instrumentFilterCombo.displayText
                    font.pixelSize: 12
                    color: "#e0e0e0"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                }
                
                onCurrentTextChanged: {
                    instrumentFilter = currentText
                }
            }
            
            Item { Layout.fillWidth: true }
        }
        
        Text {
            text: getFilteredSessions().length + " practice sessions" + 
                  (instrumentFilter !== "All" ? " (" + instrumentFilter + ")" : "")
            font.pixelSize: 13
            color: "#999999"
        }
        
        // Sessions list
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            
            ListView {
                id: sessionsList
                model: getFilteredSessions()
                spacing: 15
                clip: true
                
                delegate: SessionCard {
                    width: sessionsList.width
                    sessionData: modelData
                    
                    onClicked: {
                        sessionDetailsPopup.sessionData = modelData
                        sessionDetailsPopup.open()
                    }
                    
                    onDeleteRequested: {
                        deleteDialog.sessionToDelete = sessionId
                        deleteDialog.open()
                    }
                }
                
                // Empty state
                Component.onCompleted: {
                    if (count === 0) {
                        emptyState.visible = true
                    }
                }
            }
        }
        
        // Empty state
        Rectangle {
            id: emptyState
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "transparent"
            visible: false
            
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 20
                
                Text {
                    text: "No sessions yet"
                    font.pixelSize: 18
                    color: "#999999"
                    Layout.alignment: Qt.AlignHCenter
                }
                
                Text {
                    text: "Start analyzing your practice sessions to see them here!"
                    font.pixelSize: 13
                    color: "#666666"
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }
    }
    
    // Delete confirmation dialog
    Dialog {
        id: deleteDialog
        title: "Delete Session"
        modal: true
        anchors.centerIn: parent
        width: 400
        
        property string sessionToDelete: ""
        
        background: Rectangle {
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
        }
        
        header: Rectangle {
            width: parent.width
            height: 50
            color: "#2b2b2b"
            radius: 8
            
            Text {
                anchors.centerIn: parent
                text: "Delete Session"
                font.pixelSize: 16
                font.weight: Font.Bold
                color: "#e0e0e0"
            }
        }
        
        contentItem: ColumnLayout {
            spacing: 20
            
            Text {
                text: "Are you sure you want to delete this practice session?\nThis action cannot be undone."
                font.pixelSize: 13
                color: "#e0e0e0"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }
            
            RowLayout {
                spacing: 15
                Layout.alignment: Qt.AlignHCenter
                
                Button {
                    text: "Cancel"
                    width: 100
                    height: 40
                    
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
                    
                    onClicked: deleteDialog.close()
                }
                
                Button {
                    text: "Delete"
                    width: 100
                    height: 40
                    
                    background: Rectangle {
                        color: parent.hovered ? "#c82333" : "#dc3545"
                        radius: 6
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        color: "#ffffff"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    
                    onClicked: {
                        console.log("Deleting session:", deleteDialog.sessionToDelete)
                        var success = sessionManager.deleteSession(deleteDialog.sessionToDelete)
                        if (success) {
                            console.log("Session deleted successfully")
                        } else {
                            console.log("Failed to delete session")
                        }
                        deleteDialog.close()
                    }
                }
            }
        }
    }
    
    // Session details popup
    Popup {
        id: sessionDetailsPopup
        width: parent.width * 0.9
        height: parent.height * 0.9
        anchors.centerIn: parent
        modal: true
        
        property var sessionData: null
        
        background: Rectangle {
            color: "#2b2b2b"
            border.color: "#555555"
            border.width: 1
            radius: 8
        }
        
        SessionDetailsView {
            anchors.fill: parent
            sessionData: sessionDetailsPopup.sessionData
            onClose: sessionDetailsPopup.close()
        }
    }
}
