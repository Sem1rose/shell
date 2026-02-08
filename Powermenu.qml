import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

WrapperMouseArea {
    id: root
    margin: 15
    bottomMargin: 0

    readonly property real buttonsSize: 110
    readonly property real confirmationRadius: 30
    readonly property real topLeftRadius: (selectedAction === 0 ? buttonsSize / 3 : buttonsSize / 2) + margin
    readonly property real topRightRadius: (selectedAction === 3 ? buttonsSize / 3 : buttonsSize / 2) + margin
    readonly property real bottomLeftRadius: (showConfirmation ? confirmationRadius : (selectedAction === 0 ? buttonsSize / 3 : buttonsSize / 2)) + margin
    readonly property real bottomRightRadius: (showConfirmation ? confirmationRadius : (selectedAction === 3 ? buttonsSize / 3 : buttonsSize / 2)) + margin

    property bool showConfirmation: false
    property int selectedAction: 0

    onShowConfirmationChanged: {
        if (showConfirmation) {
            confirmationContainer.children[0].forceActiveFocus();
        } else {
            actionsContainer.children[selectedAction].forceActiveFocus();
        }
    }
    function executeAction() {
        close();
    }
    function show() {
        selectedAction = 0;
        actionsContainer.children[0].forceActiveFocus();
    }
    function hide() {
        showConfirmation = false;
    }

    signal close

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();

            event.accepted = true;
        }
    }

    ColumnLayout {
        spacing: 0

        RowLayout {
            id: actionsContainer

            spacing: root.margin
            Layout.bottomMargin: root.margin

            Rectangle {
                color: root.selectedAction === 0 ? Config.colors.primary : Config.colors.inverse_primary
                radius: root.selectedAction === 0 ? implicitHeight / 3 : implicitHeight / 2
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize

                KeyNavigation.right: parent.children[1]
                KeyNavigation.tab: parent.children[1]
                KeyNavigation.backtab: parent.children[3]

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return) {
                        root.executeAction();

                        event.accepted = true;
                    }
                }
                onFocusChanged: {
                    if (focus)
                        root.selectedAction = 0;
                }

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 0;
                        root.executeAction();
                    }
                }

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.selectedAction === 0 ? Config.colors.on_secondary : Config.colors.on_primary_container

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            Rectangle {
                color: root.selectedAction === 1 ? Config.colors.primary : Config.colors.inverse_primary
                radius: root.selectedAction === 1 ? implicitHeight / 3 : implicitHeight / 2
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize

                KeyNavigation.right: parent.children[2]
                KeyNavigation.tab: parent.children[2]
                KeyNavigation.left: parent.children[0]
                KeyNavigation.backtab: parent.children[0]

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return) {
                        root.selectedAction = 1;
                        root.showConfirmation = true;

                        event.accepted = true;
                    }
                }
                onFocusChanged: {
                    if (focus)
                        root.selectedAction = 1;
                }

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 1;
                        root.showConfirmation = true;
                    }
                }

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.selectedAction === 1 ? Config.colors.on_secondary : Config.colors.on_primary_container

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            Rectangle {
                color: root.selectedAction === 2 ? Config.colors.primary : Config.colors.inverse_primary
                radius: root.selectedAction === 2 ? implicitHeight / 3 : implicitHeight / 2
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize

                KeyNavigation.right: parent.children[3]
                KeyNavigation.tab: parent.children[3]
                KeyNavigation.backtab: parent.children[1]
                KeyNavigation.left: parent.children[1]

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return) {
                        root.selectedAction = 2;
                        root.showConfirmation = true;

                        event.accepted = true;
                    }
                }
                onFocusChanged: {
                    if (focus)
                        root.selectedAction = 2;
                }

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 2;
                        root.showConfirmation = true;
                    }
                }

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.selectedAction === 2 ? Config.colors.on_secondary : Config.colors.on_primary_container

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            Rectangle {
                color: root.selectedAction === 3 ? Config.colors.primary : Config.colors.inverse_primary
                radius: root.selectedAction === 3 ? implicitHeight / 3 : implicitHeight / 2
                implicitWidth: root.buttonsSize
                implicitHeight: root.buttonsSize

                KeyNavigation.tab: parent.children[0]
                KeyNavigation.left: parent.children[2]
                KeyNavigation.backtab: parent.children[2]

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return) {
                        root.selectedAction = 3;
                        root.showConfirmation = true;

                        event.accepted = true;
                    }
                }
                onFocusChanged: {
                    if (focus)
                        root.selectedAction = 3;
                }

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.selectedAction = 3;
                        root.showConfirmation = true;
                    }
                }

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.selectedAction === 3 ? Config.colors.on_secondary : Config.colors.on_primary_container

                    Behavior on color {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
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
                }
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
                id: confirmationContainer

                color: Config.colors.on_secondary
                implicitWidth: parent.width
                implicitHeight: 150
                radius: root.confirmationRadius

                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.margin

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.showConfirmation = false;

                        event.accepted = true;
                    }
                }

                Rectangle {
                    color: focus ? "red" : Config.colors.red_container
                    implicitHeight: 40
                    implicitWidth: 60
                    radius: parent.radius - anchors.margins

                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.margins: 15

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
                }
                Rectangle {
                    color: focus ? "green" : Config.colors.green_container
                    implicitHeight: 40
                    implicitWidth: 100
                    radius: parent.radius - anchors.margins

                    anchors.bottom: parent.bottom
                    anchors.right: parent.children[0].left
                    anchors.margins: 15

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
                }

                Text {
                    text: "Confirmation"

                    anchors.margins: 20
                    anchors.top: parent.top
                    anchors.left: parent.left

                    font.pointSize: 20
                    font.weight: 600
                    font.family: "Lexend"
                    color: Config.colors.on_primary_container
                }
            }
        }
    }
}
