import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: chartContainer
    color: "#3c3c3c"
    border.color: "#555555"
    border.width: 1
    radius: 8
    
    property var sessions: []
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15
        
        Text {
            text: "Progress Over Time"
            font.pixelSize: 18
            font.weight: Font.Bold
            color: "#e0e0e0"
        }
        
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#2b2b2b"
            radius: 6
            
            Canvas {
                id: canvas
                anchors.fill: parent
                anchors.margins: 20
                
                onPaint: {
                    if (!sessions || sessions.length === 0) return
                    
                    var ctx = getContext("2d")
                    ctx.reset()
                    
                    var w = width
                    var h = height
                    var padding = 40
                    
                    // Background
                    ctx.fillStyle = "#2b2b2b"
                    ctx.fillRect(0, 0, w, h)
                    
                    // Get data points (reverse to show oldest first)
                    var data = []
                    for (var i = sessions.length - 1; i >= 0; i--) {
                        data.push({
                            overall: sessions[i].overallScore,
                            pitch: sessions[i].pitchScore,
                            timing: sessions[i].timingScore,
                            date: sessions[i].date
                        })
                    }
                    
                    if (data.length === 0) return
                    
                    // Calculate scale
                    var chartWidth = w - padding * 2
                    var chartHeight = h - padding * 2
                    var xStep = chartWidth / Math.max(data.length - 1, 1)
                    
                    // Draw grid
                    ctx.strokeStyle = "#3c3c3c"
                    ctx.lineWidth = 1
                    for (var i = 0; i <= 10; i++) {
                        var y = padding + (chartHeight * i / 10)
                        ctx.beginPath()
                        ctx.moveTo(padding, y)
                        ctx.lineTo(w - padding, y)
                        ctx.stroke()
                    }
                    
                    // Draw Y-axis labels
                    ctx.fillStyle = "#999999"
                    ctx.font = "10px sans-serif"
                    ctx.textAlign = "right"
                    for (var i = 0; i <= 10; i++) {
                        var score = 100 - (i * 10)
                        var y = padding + (chartHeight * i / 10)
                        ctx.fillText(score.toString(), padding - 10, y + 4)
                    }
                    
                    // Helper function to draw line
                    function drawLine(values, color) {
                        ctx.strokeStyle = color
                        ctx.lineWidth = 2
                        ctx.beginPath()
                        
                        for (var i = 0; i < values.length; i++) {
                            var x = padding + (i * xStep)
                            var y = padding + chartHeight - (values[i] / 100 * chartHeight)
                            
                            if (i === 0) {
                                ctx.moveTo(x, y)
                            } else {
                                ctx.lineTo(x, y)
                            }
                        }
                        ctx.stroke()
                        
                        // Draw points
                        ctx.fillStyle = color
                        for (var i = 0; i < values.length; i++) {
                            var x = padding + (i * xStep)
                            var y = padding + chartHeight - (values[i] / 100 * chartHeight)
                            ctx.beginPath()
                            ctx.arc(x, y, 4, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }
                    
                    // Draw lines
                    var overallScores = data.map(d => d.overall)
                    var pitchScores = data.map(d => d.pitch)
                    var timingScores = data.map(d => d.timing)
                    
                    drawLine(timingScores, "#ffc107")
                    drawLine(pitchScores, "#28a745")
                    drawLine(overallScores, "#17a2b8")
                }
            }
        }
        
        // Legend
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 20
            
            RowLayout {
                spacing: 8
                Rectangle {
                    width: 20
                    height: 3
                    color: "#17a2b8"
                }
                Text {
                    text: "Overall"
                    font.pixelSize: 11
                    color: "#e0e0e0"
                }
            }
            
            RowLayout {
                spacing: 8
                Rectangle {
                    width: 20
                    height: 3
                    color: "#28a745"
                }
                Text {
                    text: "Pitch"
                    font.pixelSize: 11
                    color: "#e0e0e0"
                }
            }
            
            RowLayout {
                spacing: 8
                Rectangle {
                    width: 20
                    height: 3
                    color: "#ffc107"
                }
                Text {
                    text: "Timing"
                    font.pixelSize: 11
                    color: "#e0e0e0"
                }
            }
        }
    }
    
    // Redraw when sessions change
    onSessionsChanged: {
        canvas.requestPaint()
    }
    
    Component.onCompleted: {
        canvas.requestPaint()
    }
}
