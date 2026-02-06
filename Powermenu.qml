import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperMouseArea {
    id: root
    margin: 15
    bottomMargin: 0

    readonly property real buttonsSize: 110
    readonly property real confirmationRadius: 30
    readonly property real topLeftRadius: buttonsSize / 2 + margin
    readonly property real topRightRadius: buttonsSize / 2 + margin
    readonly property real bottomLeftRadius: (showConfirmation? confirmationRadius : buttonsSize / 2) + margin
    readonly property real bottomRightRadius: (showConfirmation? confirmationRadius : buttonsSize / 2) + margin

    property bool showConfirmation: false
    property int selectedAction: -1

    function executeAction() {
        closeApplet();
    }

    signal closeApplet();

    ColumnLayout {
        spacing: 0

        RowLayout {
            spacing: root.margin
            Layout.bottomMargin: root.margin

            Rectangle {
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize
                radius: implicitHeight / 2

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 0
                        root.executeAction();
                    }
                }
            }
            Rectangle {
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize
                radius: implicitHeight / 2

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 1
                        root.showConfirmation = true
                    }
                }
            }
            Rectangle {
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize
                radius: implicitHeight / 2

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 2
                        root.showConfirmation = true
                    }
                }
            }
            Rectangle {
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize
                radius: implicitHeight / 2

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 3
                        root.showConfirmation = true
                    }
                }
            }
        }

        Item {
            id: confirmation

            Layout.fillWidth: true
            clip: true

            states: [
                State {
                    name: "visible"
                    when: root.showConfirmation
                    PropertyChanges {
                        target: confirmation
                        implicitHeight: children[0].implicitHeight + root.margin
                    }
                },
                State {
                    name: "hidden"
                    when: !root.showConfirmation
                    PropertyChanges {
                        target: confirmation
                        implicitHeight: 0
                    }
                },
            ]

            transitions: [
                Transition {
                    from: "hidden"
                    to: "visible"

                    SpringAnimation {
                        property: "implicitHeight"

                        spring: 10
                        damping: 0.7
                        mass: 2
                    }
                },
                Transition {
                    from: "visible"
                    to: "hidden"
                    reversible: true

                    NumberAnimation {
                        property: "implicitHeight"

                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            ]

            Rectangle {
                implicitWidth: parent.width
                implicitHeight: 150
                radius: root.confirmationRadius

                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.margin

                Text {
                    text: "Confirmation"

                    anchors.margins: 20
                    anchors.top: parent.top
                    anchors.left: parent.left

                    font.pointSize: 20
                    font.weight: 600
                    font.family: "Lexend"
                    color: "blue"
                }

                Rectangle {
                    color: "red"
                    implicitHeight: 40
                    implicitWidth: 60
                    radius: parent.radius - anchors.margins

                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.margins: 15

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.showConfirmation = false
                            root.executeAction();
                        }
                    }
                }
                Rectangle {
                    color: "green"
                    implicitHeight: 40
                    implicitWidth: 100
                    radius: parent.radius - anchors.margins

                    anchors.bottom: parent.bottom
                    anchors.right: parent.children[1].left
                    anchors.margins: 15

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.showConfirmation = false
                            root.selectedAction = -1
                        }
                    }
                }
            }
        }
    }
}
