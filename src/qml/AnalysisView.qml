import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Dialogs

Rectangle {
    id: analysisView
    color: "#2b2b2b"
    
    signal back()
    
    property string referenceFile: ""
    property string practiceFile: ""
    property bool analyzing: false
    property var results: null
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 20
        
        // Header
        RowLayout {
            Layout.fillWidth: true
            
            Text {
                text: "New Analysis"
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
        
        // File selection area
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 250
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            visible: results === null
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 20
                
                Text {
                    text: "Select Audio Files"
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    color: "#e0e0e0"
                }
                
                // Reference file
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 15
                    
                    Text {
                        text: "Reference:"
                        font.pixelSize: 13
                        color: "#999999"
                        Layout.preferredWidth: 80
                    }
                    
                    Text {
                        text: referenceFile ? referenceFile.split('/').pop().split('\\').pop() : "No file selected"
                        font.pixelSize: 12
                        color: referenceFile ? "#e0e0e0" : "#666666"
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }
                    
                    Button {
                        text: "Browse..."
                        
                        background: Rectangle {
                            color: parent.hovered ? "#5a6268" : "#6c757d"
                            radius: 6
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "#ffffff"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        onClicked: referenceFileDialog.open()
                    }
                }
                
                // Practice file
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 15
                    
                    Text {
                        text: "Practice:"
                        font.pixelSize: 13
                        color: "#999999"
                        Layout.preferredWidth: 80
                    }
                    
                    Text {
                        text: practiceFile ? practiceFile.split('/').pop().split('\\').pop() : "No file selected"
                        font.pixelSize: 12
                        color: practiceFile ? "#e0e0e0" : "#666666"
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }
                    
                    Button {
                        text: "Browse..."
                        
                        background: Rectangle {
                            color: parent.hovered ? "#5a6268" : "#6c757d"
                            radius: 6
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "#ffffff"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        onClicked: practiceFileDialog.open()
                    }
                }
                
                Item { Layout.fillHeight: true }
                
                // Analyze button
                Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 50
                    text: analyzing ? "Analyzing..." : "Analyze"
                    enabled: referenceFile && practiceFile && !analyzing
                    
                    background: Rectangle {
                        color: parent.enabled ? (parent.hovered ? "#5a6268" : "#6c757d") : "#4a4a4a"
                        radius: 8
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        color: parent.enabled ? "#ffffff" : "#666666"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    
                    onClicked: {
                        analyzing = true
                        analysisManager.startAnalysis(referenceFile, practiceFile)
                    }
                }
            }
        }
        
        // Results area
        Rectangle {
            id: resultsArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            visible: results !== null
            
            ScrollView {
                anchors.fill: parent
                anchors.margins: 20
                clip: true
                
                ColumnLayout {
                    width: parent.parent.width - 40
                    spacing: 20
                    
                    Text {
                        text: "Analysis Complete!"
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        color: "#28a745"
                    }
                    
                    // Overall score
                    Rectangle {
                        Layout.fillWidth: true
                        height: 120
                        color: "#2b2b2b"
                        radius: 8
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 20
                            
                            Text {
                                text: (results && results.overall_score !== undefined) ? results.overall_score.toFixed(1) : "0.0"
                                font.pixelSize: 56
                                font.weight: Font.Bold
                                color: "#ffc107"
                            }
                            
                            Item { Layout.fillWidth: true }
                            
                            ColumnLayout {
                                spacing: 5
                                Layout.alignment: Qt.AlignTop
                                
                                Text {
                                    text: "Overall Score"
                                    font.pixelSize: 12
                                    color: "#999999"
                                }
                                
                                Rectangle {
                                    width: 80
                                    height: 50
                                    color: "#6c757d"
                                    radius: 8
                                    
                                    Text {
                                        anchors.centerIn: parent
                                        text: (results && results.grade !== undefined) ? results.grade : ""
                                        font.pixelSize: 28
                                        font.weight: Font.Bold
                                        color: "#ffffff"
                                    }
                                }
                            }
                        }
                    }
                    
                    // Score breakdown
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15
                        
                        DetailScoreCard {
                            Layout.fillWidth: true
                            title: "Pitch Accuracy"
                            score: (results && results.pitch_score !== undefined) ? results.pitch_score : 0
                            scoreColor: "#28a745"
                        }
                        
                        DetailScoreCard {
                            Layout.fillWidth: true
                            title: "Timing Accuracy"
                            score: (results && results.timing_score !== undefined) ? results.timing_score : 0
                            scoreColor: "#ffc107"
                        }
                    }
                    
                    // Detailed breakdown (expandable)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: detailsExpanded ? detailsContentLayout.implicitHeight + 80 : 60
                        color: "#2b2b2b"
                        border.color: "#555555"
                        border.width: 1
                        radius: 8
                        
                        property bool detailsExpanded: false
                        
                        Behavior on Layout.preferredHeight {
                            NumberAnimation { duration: 300; easing.type: Easing.InOutQuad }
                        }
                        
                        ColumnLayout {
                            id: detailsContentLayout
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 15
                            
                            // Header with toggle
                            RowLayout {
                                Layout.fillWidth: true
                                
                                Text {
                                    text: "📊 Detailed Analysis"
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                    color: "#e0e0e0"
                                }
                                
                                Item { Layout.fillWidth: true }
                                
                                Button {
                                    text: parent.parent.parent.detailsExpanded ? "Hide Details ▲" : "Show Details ▼"
                                    
                                    background: Rectangle {
                                        color: parent.hovered ? "#5a6268" : "#6c757d"
                                        radius: 4
                                    }
                                    
                                    contentItem: Text {
                                        text: parent.text
                                        font.pixelSize: 11
                                        color: "#ffffff"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    
                                    onClicked: parent.parent.parent.detailsExpanded = !parent.parent.parent.detailsExpanded
                                }
                            }
                            
                            // Details content (scrollable)
                            ScrollView {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                visible: parent.parent.detailsExpanded
                                clip: true
                                
                                ColumnLayout {
                                    width: parent.parent.width
                                    spacing: 15
                                    
                                    // Pitch Details
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: pitchDetailsColumn.implicitHeight + 30
                                        color: "#3c3c3c"
                                        radius: 6
                                        
                                        ColumnLayout {
                                            id: pitchDetailsColumn
                                            anchors.fill: parent
                                            anchors.margins: 15
                                            spacing: 8
                                            
                                            Text {
                                                text: "🎵 Pitch Analysis"
                                                font.pixelSize: 13
                                                font.weight: Font.Bold
                                                color: "#28a745"
                                            }
                                            
                                            GridLayout {
                                                Layout.fillWidth: true
                                                columns: 2
                                                columnSpacing: 20
                                                rowSpacing: 5
                                                
                                                Text {
                                                    text: "Accurate Notes:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.pitch_details ? 
                                                          results.pitch_details.accurate_notes + " / " + results.pitch_details.total_notes :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Average Error:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.pitch_details ? 
                                                          results.pitch_details.average_error_cents.toFixed(2) + " cents" :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Accuracy Rate:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.pitch_details ? 
                                                          results.pitch_details.accuracy_percentage.toFixed(1) + "%" :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                            }
                                        }
                                    }
                                    
                                    // Timing Details
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: timingDetailsColumn.implicitHeight + 30
                                        color: "#3c3c3c"
                                        radius: 6
                                        
                                        ColumnLayout {
                                            id: timingDetailsColumn
                                            anchors.fill: parent
                                            anchors.margins: 15
                                            spacing: 8
                                            
                                            Text {
                                                text: "⏱️ Timing Analysis"
                                                font.pixelSize: 13
                                                font.weight: Font.Bold
                                                color: "#ffc107"
                                            }
                                            
                                            GridLayout {
                                                Layout.fillWidth: true
                                                columns: 2
                                                columnSpacing: 20
                                                rowSpacing: 5
                                                
                                                Text {
                                                    text: "Matched Notes:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.timing_details ? 
                                                          results.timing_details.matched_notes + " / " + results.timing_details.total_ref_notes :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Missed Notes:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.timing_details ? 
                                                          results.timing_details.missed_notes.toString() :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: results && results.timing_details && results.timing_details.missed_notes > 0 ? "#dc3545" : "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Extra Notes:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.timing_details ? 
                                                          results.timing_details.extra_notes.toString() :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: results && results.timing_details && results.timing_details.extra_notes > 0 ? "#dc3545" : "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Mean Error:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.timing_details ? 
                                                          results.timing_details.mean_error.toFixed(2) + " ms" :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                                
                                                Text {
                                                    text: "Timing Range:"
                                                    font.pixelSize: 11
                                                    color: "#999999"
                                                }
                                                Text {
                                                    text: results && results.timing_details ? 
                                                          results.timing_details.max_early.toFixed(0) + " to " + 
                                                          results.timing_details.max_late.toFixed(0) + " ms" :
                                                          "N/A"
                                                    font.pixelSize: 11
                                                    color: "#e0e0e0"
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Instrument selector
                    Rectangle {
                        Layout.fillWidth: true
                        height: 80
                        color: "#2b2b2b"
                        radius: 8
                        
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 10
                            
                            Text {
                                text: "Instrument"
                                font.pixelSize: 12
                                color: "#999999"
                            }
                            
                            ComboBox {
                                id: instrumentSelector
                                Layout.fillWidth: true
                                model: ["Piano", "Guitar", "Vocals", "Violin", "Drums", "Bass", "Saxophone", "Flute", "Other"]
                                
                                background: Rectangle {
                                    color: "#3c3c3c"
                                    border.color: "#555555"
                                    border.width: 1
                                    radius: 6
                                }
                                
                                contentItem: Text {
                                    text: instrumentSelector.displayText
                                    font.pixelSize: 13
                                    color: "#e0e0e0"
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 10
                                }
                            }
                        }
                    }
                    
                    // Action buttons
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 15
                        
                        Button {
                            text: "Save Session"
                            Layout.preferredWidth: 150
                            Layout.preferredHeight: 45
                            
                            background: Rectangle {
                                color: parent.hovered ? "#5a6268" : "#6c757d"
                                radius: 6
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                color: "#ffffff"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                var sessionId = analysisManager.saveSession(
                                    userManager.currentUsername,
                                    instrumentSelector.currentText
                                )
                                
                                console.log("Session saved:", sessionId)
                                
                                // Use timer to ensure save completes before refresh
                                refreshTimer.start()
                            }
                        }
                        
                        // Timer for delayed refresh
                        Timer {
                            id: refreshTimer
                            interval: 1000
                            onTriggered: {
                                console.log("Refreshing sessions and stats...")
                                // Force complete reload by resetting user
                                var currentUser = userManager.currentUsername
                                sessionManager.setCurrentUser("")
                                sessionManager.setCurrentUser(currentUser)
                                achievementManager.setCurrentUser(currentUser)
                                
                                // Emit signals to force UI updates
                                sessionManager.sessionsChanged()
                                
                                back()
                            }
                        }
                        
                        Button {
                            text: "New Analysis"
                            Layout.preferredWidth: 150
                            Layout.preferredHeight: 45
                            
                            background: Rectangle {
                                color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                                border.color: "#555555"
                                border.width: 1
                                radius: 6
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                color: "#e0e0e0"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                results = null
                                referenceFile = ""
                                practiceFile = ""
                            }
                        }
                    }
                }
            }
        }
    }
    
    // File dialogs
    FileDialog {
        id: referenceFileDialog
        title: "Select Reference Audio"
        nameFilters: ["Audio files (*.wav *.mp3)", "All files (*)"]
        onAccepted: {
            var path = selectedFile.toString()
            if (path.startsWith("file:///")) {
                path = path.substring(8)
            }
            referenceFile = path
        }
    }
    
    FileDialog {
        id: practiceFileDialog
        title: "Select Practice Audio"
        nameFilters: ["Audio files (*.wav *.mp3)", "All files (*)"]
        onAccepted: {
            var path = selectedFile.toString()
            if (path.startsWith("file:///")) {
                path = path.substring(8)
            }
            practiceFile = path
        }
    }
    
    // Connections to Python backend
    Connections {
        target: analysisManager
        
        function onAnalysisComplete(analysisResults) {
            console.log("=== QML RECEIVED ===")
            console.log("Received:", analysisResults)
            
            analyzing = false
            results = analysisResults
            console.log("Results assigned, should trigger UI update")
        }
        
        function onAnalysisError(error) {
            analyzing = false
            console.log("Error:", error)
        }
    }
    
    // Loading overlay
    Rectangle {
        anchors.fill: parent
        color: "#aa000000"
        visible: analyzing
        z: 100
        
        MouseArea {
            anchors.fill: parent
        }
        
        Rectangle {
            anchors.centerIn: parent
            width: 300
            height: 200
            color: "#2b2b2b"
            radius: 12
            border.color: "#ffc107"
            border.width: 2
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 30
                spacing: 20
                
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "🎵"
                    font.pixelSize: 64
                    
                    RotationAnimator on rotation {
                        from: 0
                        to: 360
                        duration: 2000
                        loops: Animation.Infinite
                        running: analyzing
                    }
                }
                
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Analyzing Audio..."
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    color: "#ffc107"
                }
                
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    text: "This may take 10-30 seconds\nPlease wait..."
                    font.pixelSize: 12
                    color: "#999999"
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
                
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "..."
                    font.pixelSize: 24
                    color: "#ffc107"
                    
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: analyzing
                        NumberAnimation { to: 0.3; duration: 500 }
                        NumberAnimation { to: 1.0; duration: 500 }
                    }
                }
            }
        }
    }
}
