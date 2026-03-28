import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: detailsView
    color: themeManager.bgDark
    
    property var sessionData: null
    
    signal close()
    
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.topMargin: 20
        anchors.bottomMargin: 20
        anchors.rightMargin: 0
        spacing: 15
        
        // Header
        ColumnLayout {
            spacing: 5
            
            Text {
                text: "Session Details"
                font.pixelSize: 20
                font.weight: Font.Bold
                color: themeManager.textPrimary
            }
            
            Text {
                text: sessionData ? sessionData.fullDate : ""
                font.pixelSize: 12
                color: themeManager.textSecondary
            }
        }
        
        // Scrollable content
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            
            ColumnLayout {
                width: parent.width - 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                spacing: 15
                
                // Overall score card
                Rectangle {
                    Layout.fillWidth: true
                    height: 120
                    color: themeManager.bgMedium
                    border.color: themeManager.border
                    border.width: 1
                    radius: 8
                    
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 20
                        
                        // Score
                        ColumnLayout {
                            spacing: 5
                            
                            Text {
                                text: "Overall Score"
                                font.pixelSize: 12
                                color: themeManager.textSecondary
                            }
                            
                            Text {
                                text: sessionData ? sessionData.overallScore.toFixed(1) : "0.0"
                                font.pixelSize: 48
                                font.weight: Font.Bold
                                color: "#ffc107"
                            }
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        // Grade badge
                        ColumnLayout {
                            spacing: 5
                            Layout.alignment: Qt.AlignTop
                            
                            Text {
                                text: "Grade"
                                font.pixelSize: 11
                                color: themeManager.textSecondary
                            }
                            
                            Rectangle {
                                width: 60
                                height: 45
                                color: sessionData ? sessionData.gradeColor : "#6c757d"
                                radius: 6
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: sessionData ? sessionData.grade : ""
                                    font.pixelSize: 22
                                    font.weight: Font.Bold
                                    color: "#ffffff"
                                }
                            }
                        }
                    }
                }
                
                // Audio Players
                AudioPlayer {
                    Layout.fillWidth: true
                    label: "Reference Audio"
                    audioPath: sessionData ? sessionData.referencePath : ""
                }
                
                AudioPlayer {
                    Layout.fillWidth: true
                    label: "Practice Audio"
                    audioPath: sessionData ? sessionData.practicePath : ""
                }
                
                // Pitch card
                DetailScoreCard {
                    Layout.fillWidth: true
                    title: "Pitch Accuracy"
                    score: sessionData ? sessionData.pitchScore : 0
                    scoreColor: "#28a745"
                }
                
                // Timing card
                DetailScoreCard {
                    Layout.fillWidth: true
                    title: "Timing Accuracy"
                    score: sessionData ? sessionData.timingScore : 0
                    scoreColor: "#ffc107"
                }
                
                // Detailed Analysis Section (from saved data)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: detailsExpanded ? sessionDetailsContentLayout.implicitHeight + 80 : 60
                    color: "#2b2b2b"
                    border.color: "#555555"
                    border.width: 1
                    radius: 8
                    
                    property bool detailsExpanded: false
                    
                    Behavior on Layout.preferredHeight {
                        NumberAnimation { duration: 300; easing.type: Easing.InOutQuad }
                    }
                    
                    ColumnLayout {
                        id: sessionDetailsContentLayout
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
                        
                        // Details content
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
                                    Layout.preferredHeight: sessionPitchDetailsColumn.implicitHeight + 30
                                    color: "#3c3c3c"
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: sessionPitchDetailsColumn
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
                                                text: sessionData && sessionData.pitch_details ? 
                                                      sessionData.pitch_details.accurate_notes + " / " + sessionData.pitch_details.total_notes :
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
                                                text: sessionData && sessionData.pitch_details ? 
                                                      sessionData.pitch_details.average_error_cents.toFixed(2) + " cents" :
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
                                                text: sessionData && sessionData.pitch_details ? 
                                                      sessionData.pitch_details.accuracy_percentage.toFixed(1) + "%" :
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
                                    Layout.preferredHeight: sessionTimingDetailsColumn.implicitHeight + 30
                                    color: "#3c3c3c"
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: sessionTimingDetailsColumn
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
                                                text: sessionData && sessionData.timing_details ? 
                                                      sessionData.timing_details.matched_notes + " / " + sessionData.timing_details.total_ref_notes :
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
                                                text: sessionData && sessionData.timing_details ? 
                                                      sessionData.timing_details.missed_notes.toString() :
                                                      "N/A"
                                                font.pixelSize: 11
                                                color: sessionData && sessionData.timing_details && sessionData.timing_details.missed_notes > 0 ? "#dc3545" : "#e0e0e0"
                                            }
                                            
                                            Text {
                                                text: "Extra Notes:"
                                                font.pixelSize: 11
                                                color: "#999999"
                                            }
                                            Text {
                                                text: sessionData && sessionData.timing_details ? 
                                                      sessionData.timing_details.extra_notes.toString() :
                                                      "N/A"
                                                font.pixelSize: 11
                                                color: sessionData && sessionData.timing_details && sessionData.timing_details.extra_notes > 0 ? "#dc3545" : "#e0e0e0"
                                            }
                                            
                                            Text {
                                                text: "Mean Error:"
                                                font.pixelSize: 11
                                                color: "#999999"
                                            }
                                            Text {
                                                text: sessionData && sessionData.timing_details ? 
                                                      sessionData.timing_details.mean_error.toFixed(2) + " ms" :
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
                                                text: sessionData && sessionData.timing_details ? 
                                                      sessionData.timing_details.max_early.toFixed(0) + " to " + 
                                                      sessionData.timing_details.max_late.toFixed(0) + " ms" :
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
                
                // Notes card
                Rectangle {
                    Layout.fillWidth: true
                    height: 200
                    color: themeManager.bgMedium
                    border.color: themeManager.border
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 15
                        spacing: 10
                        
                        Text {
                            text: "Session Notes"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            color: themeManager.textPrimary
                        }
                        
                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            
                            TextArea {
                                id: notesArea
                                placeholderText: "Add notes about this session..."
                                wrapMode: TextArea.Wrap
                                color: themeManager.textPrimary
                                
                                background: Rectangle {
                                    color: themeManager.bgDark
                                    border.color: themeManager.border
                                    border.width: 1
                                    radius: 4
                                }
                                
                                Component.onCompleted: {
                                    if (sessionData && sessionData.notes) {
                                        text = sessionData.notes
                                    }
                                }
                            }
                        }
                        
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            
                            Button {
                                text: "Save Note"
                                Layout.preferredWidth: 100
                                
                                background: Rectangle {
                                    color: parent.hovered ? themeManager.accentHover : themeManager.accent
                                    radius: 6
                                }
                                
                                contentItem: Text {
                                    text: parent.text
                                    font.pixelSize: 12
                                    color: "#ffffff"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                
                                onClicked: {
                                    if (sessionData) {
                                        sessionManager.updateNote(sessionData.id, notesArea.text)
                                        notesArea.text = ""  // Clear the text area
                                        saveStatus.visible = true
                                        saveTimer.start()
                                    }
                                }
                            }
                            
                            Text {
                                id: saveStatus
                                text: "✓ Saved"
                                font.pixelSize: 11
                                color: "#28a745"
                                visible: false
                            }
                            
                            Timer {
                                id: saveTimer
                                interval: 2000
                                onTriggered: saveStatus.visible = false
                            }
                        }
                    }
                }
                
                // Scoring Guide (expandable reference card)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: guideExpanded ? guideContentLayout.implicitHeight + 80 : 60
                    color: themeManager.bgMedium
                    border.color: themeManager.border
                    border.width: 1
                    radius: 8
                    
                    property bool guideExpanded: false
                    
                    Behavior on Layout.preferredHeight {
                        NumberAnimation { duration: 300; easing.type: Easing.InOutQuad }
                    }
                    
                    ColumnLayout {
                        id: guideContentLayout
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 15
                        
                        // Header with toggle
                        RowLayout {
                            Layout.fillWidth: true
                            
                            Text {
                                text: "📖 Scoring Guide"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: themeManager.textPrimary
                            }
                            
                            Item { Layout.fillWidth: true }
                            
                            Button {
                                text: parent.parent.parent.guideExpanded ? "Hide Guide ▲" : "Show Guide ▼"
                                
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
                                
                                onClicked: parent.parent.parent.guideExpanded = !parent.parent.parent.guideExpanded
                            }
                        }
                        
                        // Guide content
                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            visible: parent.parent.guideExpanded
                            clip: true
                            
                            ColumnLayout {
                                width: parent.parent.width
                                spacing: 20
                                
                                // Overall Score Guide
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: overallGuideColumn.implicitHeight + 30
                                    color: themeManager.bgDark
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: overallGuideColumn
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        spacing: 10
                                        
                                        Text {
                                            text: "🎯 Overall Score"
                                            font.pixelSize: 13
                                            font.weight: Font.Bold
                                            color: "#ffc107"
                                        }
                                        
                                        Text {
                                            text: "Your overall score combines pitch accuracy (60%) and timing accuracy (40%).\n\n" +
                                                  "✨ 90-100 (A): Excellent! Professional-level performance\n" +
                                                  "🌟 80-89 (B): Great job! Strong fundamentals\n" +
                                                  "👍 70-79 (C): Good work! Room for polish\n" +
                                                  "📚 60-69 (D): Keep practicing! You're improving\n" +
                                                  "💪 Below 60 (F): Don't give up! Focus on the basics"
                                            font.pixelSize: 13
                                            color: themeManager.textSecondary
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                                
                                // Pitch Guide
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: pitchGuideColumn.implicitHeight + 30
                                    color: themeManager.bgDark
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: pitchGuideColumn
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        spacing: 10
                                        
                                        Text {
                                            text: "🎵 Pitch Accuracy"
                                            font.pixelSize: 13
                                            font.weight: Font.Bold
                                            color: "#28a745"
                                        }
                                        
                                        Text {
                                            text: "Measures how close you hit the target notes.\n\n" +
                                                  "📐 What is a 'cent'?\n" +
                                                  "A cent is 1/100th of a semitone. There are 100 cents between C and C#.\n\n" +
                                                  "✨ 0-5 cents: Perfect! Nearly exact pitch\n" +
                                                  "🎯 5-15 cents: Excellent! Very accurate\n" +
                                                  "👍 15-30 cents: Good! Slightly noticeable\n" +
                                                  "📚 30-50 cents: Practice needed! Clearly off-pitch\n" +
                                                  "⚠️ Above 50 cents: Needs work! Wrong note territory\n\n" +
                                                  "💡 Tip: Most listeners can't detect differences under 10 cents!"
                                            font.pixelSize: 13
                                            color: themeManager.textSecondary
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                                
                                // Timing Guide
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: timingGuideColumn.implicitHeight + 30
                                    color: themeManager.bgDark
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: timingGuideColumn
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        spacing: 10
                                        
                                        Text {
                                            text: "⏱️ Timing Accuracy"
                                            font.pixelSize: 13
                                            font.weight: Font.Bold
                                            color: "#ffc107"
                                        }
                                        
                                        Text {
                                            text: "Measures when you play notes relative to the reference.\n\n" +
                                                  "📐 What is 'ms' (milliseconds)?\n" +
                                                  "1 second = 1,000 milliseconds. Human reaction time is ~200-250ms.\n\n" +
                                                  "✨ 0-20ms: Perfect! Superhuman timing\n" +
                                                  "🎯 20-50ms: Excellent! Barely noticeable\n" +
                                                  "👍 50-100ms: Good! Slight rush or drag\n" +
                                                  "📚 100-200ms: Practice needed! Noticeably early/late\n" +
                                                  "⚠️ Above 200ms: Needs work! Significantly off-time\n\n" +
                                                  "📊 Timing Range:\n" +
                                                  "Shows your earliest and latest notes (negative = early, positive = late)\n\n" +
                                                  "🎯 Matched Notes: Notes that aligned with the reference\n" +
                                                  "❌ Missed Notes: Expected notes you didn't play\n" +
                                                  "➕ Extra Notes: Notes you played that weren't in the reference\n\n" +
                                                  "💡 Tip: Professional musicians typically stay within ±30ms!"
                                            font.pixelSize: 13
                                            color: themeManager.textSecondary
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                                
                                // Grade Guide
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: gradeGuideColumn.implicitHeight + 30
                                    color: themeManager.bgDark
                                    radius: 6
                                    
                                    ColumnLayout {
                                        id: gradeGuideColumn
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        spacing: 10
                                        
                                        Text {
                                            text: "📊 Understanding Your Grade"
                                            font.pixelSize: 13
                                            font.weight: Font.Bold
                                            color: "#17a2b8"
                                        }
                                        
                                        Text {
                                            text: "Your letter grade reflects your overall performance:\n\n" +
                                                  "🏆 A (90-100): Concert-ready! You nailed it\n" +
                                                  "🌟 B (80-89): Performance-ready with minor polish\n" +
                                                  "💪 C (70-79): Good foundation, keep refining\n" +
                                                  "📚 D (60-69): Basic skills present, needs practice\n" +
                                                  "🎯 F (Below 60): Focus on fundamentals first\n\n" +
                                                  "💡 Remember: Progress matters more than perfection!\n" +
                                                  "Track your improvement over time to see real growth."
                                            font.pixelSize: 13
                                            color: themeManager.textSecondary
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        // Close button
        Item { Layout.preferredHeight: 20 }
        
        Button {
            Layout.alignment: Qt.AlignLeft
            text: "Close"
            Layout.preferredWidth: 120
            Layout.leftMargin: 20
            
            background: Rectangle {
                color: parent.hovered ? themeManager.accentHover : themeManager.accent
                radius: 6
            }
            
            contentItem: Text {
                text: parent.text
                font.pixelSize: 13
                color: "#ffffff"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            onClicked: close()
        }
        
        Item { Layout.preferredHeight: 10 }
    }
}
