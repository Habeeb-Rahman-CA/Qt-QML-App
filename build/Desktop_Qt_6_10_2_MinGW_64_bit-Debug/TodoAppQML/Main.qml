import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    visible: true
    width: 400
    height: 700
    title: "To-Do Flow"
    color: "#0F172A" // Deep modern dark blue slate

    property int pendingTasks: 0

    function updatePendingCount() {
        var pending = 0;
        for(var i = 0; i < taskModel.count; ++i) {
            if (!taskModel.get(i).done) pending++;
        }
        pendingTasks = pending;
    }

    ListModel {
        id: taskModel
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header Area
        Rectangle {
            Layout.fillWidth: true
            height: 140
            color: "transparent"
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                anchors.bottomMargin: 10
                spacing: 4

                Text {
                    text: "My Tasks"
                    color: "#FFFFFF"
                    font.pixelSize: 34
                    font.bold: true
                    font.family: "Segoe UI"
                }

                Text {
                    text: {
                        if (taskModel.count === 0) return "You're all caught up!";
                        return window.pendingTasks === 0 ? "All done! Great job!" : window.pendingTasks + " pending tasks";
                    }
                    color: "#94A3B8"
                    font.pixelSize: 16
                    font.family: "Segoe UI"
                }
            }
        }

        // Task List
        ListView {
            id: taskList
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: taskModel
            clip: true
            spacing: 12
            
            // Add margin to top and bottom inside the scrollable area
            topMargin: 10
            bottomMargin: 120 // Leave more space for input row at bottom
            
            delegate: Item {
                width: taskList.width
                height: 70

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 48
                    height: 64
                    radius: 16
                    color: "#1E293B"
                    border.width: 1
                    border.color: model.done ? "#334155" : "#3B82F6"
                    opacity: model.done ? 0.5 : 1.0

                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Behavior on border.color { ColorAnimation { duration: 200 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 16

                        // Custom Checkbox
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 12
                            border.width: 2
                            border.color: model.done ? "#10B981" : "#64748B"
                            color: model.done ? "#10B981" : "transparent"
                            
                            Behavior on color { ColorAnimation { duration: 150 } }
                            Behavior on border.color { ColorAnimation { duration: 150 } }

                            Text {
                                anchors.centerIn: parent
                                text: "✓"
                                color: "#FFFFFF"
                                font.pixelSize: 14
                                font.bold: true
                                visible: model.done
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    taskModel.setProperty(index, "done", !model.done)
                                    window.updatePendingCount()
                                }
                            }
                        }

                        // Task Title
                        Text {
                            Layout.fillWidth: true
                            text: model.title
                            color: model.done ? "#94A3B8" : "#F1F5F9"
                            font.pixelSize: 18
                            font.family: "Segoe UI"
                            font.strikeout: model.done
                            elide: Text.ElideRight

                            Behavior on color { ColorAnimation { duration: 200 } }
                        }

                        // Delete Button
                        Rectangle {
                            width: 32
                            height: 32
                            radius: 16
                            color: "transparent"
                            
                            Text {
                                anchors.centerIn: parent
                                text: "✕"
                                color: "#EF4444"
                                font.pixelSize: 18
                                font.bold: true
                                opacity: deleteArea.containsMouse ? 1.0 : 0.4
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                            }

                            MouseArea {
                                id: deleteArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    taskModel.remove(index)
                                    window.updatePendingCount()
                                }
                            }
                        }
                    }
                }
            }
            
            add: Transition {
                NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 250 }
                NumberAnimation { properties: "scale"; from: 0.8; to: 1; duration: 250; easing.type: Easing.OutBack }
            }
            remove: Transition {
                NumberAnimation { properties: "opacity"; to: 0; duration: 200 }
                NumberAnimation { properties: "scale"; to: 0.8; duration: 200 }
            }
            displaced: Transition {
                NumberAnimation { properties: "y"; duration: 250; easing.type: Easing.OutBounce }
            }
        }
    }

    // Input Area fixed at bottom
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 120
        
        // Gradient background to blend with list
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.3; color: "#0F172A" }
            GradientStop { position: 1.0; color: "#0F172A" }
        }

        RowLayout {
            anchors.centerIn: parent
            width: parent.width - 48
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                height: 54
                radius: 27
                color: "#1E293B"
                border.width: 1
                border.color: taskInput.activeFocus ? "#3B82F6" : "#334155"
                
                Behavior on border.color { ColorAnimation { duration: 200 } }

                TextInput {
                    id: taskInput
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#F1F5F9"
                    font.pixelSize: 16
                    font.family: "Segoe UI"
                    clip: true
                    
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 2
                        verticalAlignment: TextInput.AlignVCenter
                        text: "Add a new task..."
                        color: "#64748B"
                        font.pixelSize: 16
                        font.family: "Segoe UI"
                        visible: !taskInput.text && !taskInput.activeFocus
                    }

                    onAccepted: addButton.clicked()
                }
            }

            Rectangle {
                id: addButton
                width: 54
                height: 54
                radius: 27
                color: addMouseArea.pressed ? "#2563EB" : "#3B82F6"
                
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: "+"
                    color: "white"
                    font.pixelSize: 32
                    font.bold: false
                    anchors.verticalCenterOffset: -2
                }

                MouseArea {
                    id: addMouseArea
                    anchors.fill: parent
                    onClicked: {
                        if (taskInput.text.trim().length === 0) return
                        taskModel.append({ "title": taskInput.text.trim(), "done": false })
                        taskInput.text = ""
                        window.updatePendingCount()
                        taskList.positionViewAtEnd()
                    }
                }
                
                function clicked() {
                    addMouseArea.clicked(null)
                }
            }
        }
    }
}
