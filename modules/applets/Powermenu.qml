import Quickshell
import Quickshell.Io
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import "../../helpers/color.js" as Color
import qs.widgets

WrapperMouseArea {
    id: root

    margin: 15
    bottomMargin: 0

    readonly property string name: "powermenu"
    readonly property real confirmationRadius: 40
    readonly property real topLeftRadius: (selectedAction === 0 ? buttonsSize / 3 : buttonsSize / 2) + margin
    readonly property real topRightRadius: (selectedAction === 3 ? buttonsSize / 3 : buttonsSize / 2) + margin
    readonly property real bottomLeftRadius: (showConfirmation ? confirmationRadius : (selectedAction === 0 ? buttonsSize / 3 : buttonsSize / 2)) + margin
    readonly property real bottomRightRadius: (showConfirmation ? confirmationRadius : (selectedAction === 3 ? buttonsSize / 3 : buttonsSize / 2)) + margin

    property real buttonsSize: 75
    property real iconScale: 0.45
    property real iconSelectedScale: 0.6
    property color buttonSelectedColor: Config.colors.primary
    property color iconSelectedColor: Config.colors.on_primary
    property color buttonColor: Config.colors.surface_container_high
    property color iconColor: Color.modifyValue(Config.colors.surface_bright, 0.4)

    property int selectedAction: 0
    property bool showConfirmation: false
    function executeAction() {
        switch (selectedAction) {
        case 0:
            process.exec(["sleep", "0.25"])
        break;
        case 1:
            process.exec(["sleep", "0.25"])
        break;
        case 2:
            process.exec(["sh", "-c", "for id in $(niri msg -j windows | jq -r '.[].id'); do niri msg action close-window --id $id; done; sleep 0.25"])
        break;
        case 3:
            process.exec(["sh", "-c", "for id in $(niri msg -j windows | jq -r '.[].id'); do niri msg action close-window --id $id; done; sleep 0.25"])
        break;
        }

        close();
    }
    function show() {
        selectedAction = 0;
        actionsContainer.children[0].forceActiveFocus();
        buttonsSize = 110
    }
    function hide() {
        showConfirmation = false;
        buttonsSize = 75
    }

    signal close();

    property real _buttonsSize: buttonsSize
    Behavior on _buttonsSize {
        NumberAnimation {
           	duration: 500

            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.3, 2.0, 0.25, 0.7, 1, 1]
            // easing.type: Easing.OutBack
            // easing.period: 0.9
            // easing.amplitude: 1.5
            // easing.overshoot: 2
        }
    }
    onShowConfirmationChanged: {
        if (showConfirmation) {
            confirmationContainer.children[0].forceActiveFocus();
        } else {
            actionsContainer.children[selectedAction].forceActiveFocus();
        }
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();

            event.accepted = true;
        }
    }

    Process {
        id: process

        onExited: (code, status) => {
            if (root.selectedAction === 0)
                Quickshell.execDetached(["loginctl", "lock-session"])
            // else if (root.selectedAction === 1)
            //     Quickshell.execDetached(["systemctl", "suspend"])
            else if (root.selectedAction === 2)
                Quickshell.execDetached(["systemctl", "reboot"])
            else if (root.selectedAction === 3)
                Quickshell.execDetached(["systemctl", "poweroff"])
        }
    }

    ColumnLayout {
        spacing: 0

        RowLayout {
            id: actionsContainer

            spacing: root.margin
            Layout.bottomMargin: root.margin

            Repeater {
                model: 4

                Icon {
                    required property int index
                    property bool selected: root.selectedAction === index

                    scale: selected ? root.iconSelectedScale : root.iconScale
                    implicitWidth: root._buttonsSize
                    implicitHeight: root._buttonsSize
                    radius: selected ? root.buttonsSize / 3 : root.buttonsSize / 2
                    backgroundColor: selected ? root.buttonSelectedColor : root.buttonColor
                    foregroundColor: selected ? root.iconSelectedColor : root.iconColor
                    icon: index === 0 ? "lock" : index === 1 ? "suspend" : index === 2 ? "restart" : "poweroff"

                    // for some reason this doesn't work with Repeater
                    // KeyNavigation.right: index === 3 ? parent.children[index] : parent.children[index + 1]
                    // KeyNavigation.tab: parent.children[index === 3 ? 0 : index + 1]
                    // KeyNavigation.left: index === 0 ? parent.children[index] : parent.children[index - 1]
                    // KeyNavigation.backtab: parent.children[index === 0 ? 3 : index - 1]

                    Behavior on scale {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on radius {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on backgroundColor {
                        ColorAnimation {
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on foregroundColor {
                        ColorAnimation {
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                    }

                    Keys.onPressed: event => {
                        switch (event.key) {
                            case Qt.Key_Return:
                                if (index === 0)
                                    root.executeAction()
                                else {
                                    root.selectedAction = index;
                                    root.showConfirmation = true;
                                }

                                event.accepted = true;
                            break;
                            case Qt.Key_Right:
                                root.selectedAction = Math.min(3, index + 1);

                                event.accepted = true;
                            break;
                            case Qt.Key_Left:
                                root.selectedAction = Math.max(0, index - 1);

                                event.accepted = true;
                            break;
                            case Qt.Key_Up:
                                root.selectedAction = 0;

                                event.accepted = true;
                            break;
                            case Qt.Key_Down:
                                root.selectedAction = 3;

                                event.accepted = true;
                            break;
                            case Qt.Key_Tab:
                                root.selectedAction = index === 3 ? 0 : index + 1;

                                event.accepted = true;
                            break;
                            case Qt.Key_Backtab:
                                root.selectedAction = index === 0 ? 3 : index - 1;

                                event.accepted = true;
                            default:
                            break;
                        }
                    }
                    onSelectedChanged: {
                        if (selected)
                            focus = true;
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.selectedAction = parent.index;

                            if (parent.index === 0)
                                root.executeAction();
                            else {
                                root.showConfirmation = true;
                                confirmationContainer.children[0].forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }

        Revealer {
            id: confirmation

            margin: root.margin
            Layout.fillWidth: true
            slideDirection: "bottom"
            childVisible: root.showConfirmation

            Rectangle {
                id: confirmationContainer

                color: Config.colors.on_secondary
                implicitWidth: parent.width
                implicitHeight: 150
                radius: root.confirmationRadius

                // anchors.bottom: parent.bottom
                // anchors.bottomMargin: root.margin

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.showConfirmation = false;

                        event.accepted = true;
                    }
                }

                Rectangle {
                    color: focus ? Config.colors.primary : Config.colors.primary_container
                    implicitHeight: 40
                    implicitWidth: confirmText.contentWidth + 30
                    radius: implicitHeight / 2

                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.margins: parent.radius - radius

                    KeyNavigation.tab: parent.children[1]
                    KeyNavigation.backtab: parent.children[1]
                    KeyNavigation.left: parent.children[1]

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Return) {
                            root.showConfirmation = false;
                            root.executeAction();

                            event.accepted = true;
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.showConfirmation = false;
                            root.executeAction();
                        }
                    }

                    Text {
                        id: confirmText
                        text: "Confirm"
                        anchors.centerIn: parent

                        font.pixelSize: 15
                        font.weight: 900
                        font.family: "Lexend"
                        color: parent.focus ? Config.colors.on_primary : Config.colors.on_primary_container
                    }
                }
                Rectangle {
                    color: focus ? Config.colors.tertiary : Config.colors.tertiary_container
                    implicitHeight: 40
                    implicitWidth: cancelText.contentWidth + 30
                    radius: implicitHeight / 2

                    anchors.bottom: parent.bottom
                    anchors.right: parent.children[0].left
                    anchors.margins: parent.radius - radius
                    anchors.rightMargin: 10

                    KeyNavigation.tab: parent.children[0]
                    KeyNavigation.backtab: parent.children[0]
                    KeyNavigation.right: parent.children[0]

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Return) {
                            root.showConfirmation = false;

                            event.accepted = true;
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            root.showConfirmation = false;
                        }
                    }

                    Text {
                        id: cancelText
                        text: "Cancel"
                        anchors.centerIn: parent

                        font.pixelSize: 15
                        font.weight: 900
                        font.family: "Lexend"
                        color: parent.focus ? Config.colors.on_tertiary : Config.colors.on_tertiary_container
                    }
                }

                Text {
                    text: root.selectedAction === 1? "Suspend" : root.selectedAction === 2? "Reboot" : "Shutdown"

                    anchors.margins: 30
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right

                    font.pixelSize: 25
                    font.weight: 600
                    font.family: "Lexend"
                    color: Config.colors.secondary
                }
            }
        }
    }
}
