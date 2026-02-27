import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import "../helpers/color.js" as Color
import qs.services
import qs.widgets
import qs.widgets.progress

Revealer {
    id: root

    required property var modelData
    property bool hasActions: modelData.actions.count > 0
    property bool hasProgress: "value" in modelData.hints
    property bool timerEnabled: modelData.timeout && modelData.timeout > 0

    margin: 7
    implicitWidth: 420
    marginReversed: true
    childVisible: root.modelData.notification === undefined
    revealAnimation: NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            if (root.timerEnabled && !delMouseArea.containsMouse)
                dismissTimer.restart();
        }
    }
    hideAnimation: NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            NotificationService.dismissNotification(root.modelData.uid)
        }
    }

    Component.onCompleted: {
        childVisible = true;
    }

    Rectangle {
        id: mainContainer

        property real margins: 10
        property bool hasNotif: root.modelData.notification !== undefined
        property real scaleFactor: 1
        property real smallRadius: 20
        property real mediumRadius: 28
        property real largeRadius: 40

        color: Config.colors.background
        implicitWidth: parent.implicitWidth
        implicitHeight: columnLay.height + 2 * margins
        topLeftRadius: smallRadius
        topRightRadius: smallRadius
        bottomLeftRadius: root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply ? mediumRadius : largeRadius
        bottomRightRadius: root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply ? mediumRadius : largeRadius

        Layout.fillWidth: true

        transform: Scale {
            origin.x: mainContainer.width / 2
            origin.y: 0

            xScale: mainContainer.scaleFactor
            yScale: mainContainer.scaleFactor
        }

        SequentialAnimation {
            id: hideAnim

            NumberAnimation {
                target: mainContainer
                property: "scaleFactor"
                to: 0.85
                duration: 150
                easing.type: Easing.OutCubic
            }
            ScriptAction {
                script: {
                    root.childVisible = false;
                }
            }
        }

        Component.onCompleted: {
            if (root.modelData.notification)
                root.modelData.notification.closed.connect(() => {
                    hideAnim.start();
                })
        }

        Timer {
            id: dismissTimer

            interval: root.modelData.timeout * 1000

            onTriggered: {
                if (modelData.notification)
                    modelData.notification.expire();
            }
        }

        MouseArea {
            id: delMouseArea

            hoverEnabled: true
            anchors.fill: parent

            onEntered: {
                dismissTimer.stop()
            }
            onExited: {
                if (root.timerEnabled)
                    dismissTimer.start()
            }

            ColumnLayout {
                id: columnLay

                spacing: 0
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: mainContainer.margins
                width: parent.width - 2 * mainContainer.margins

                RowLayout {
                    spacing: 5
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24
                    Layout.topMargin: -parent.anchors.margins + mainContainer.smallRadius - height / 2
                    Layout.leftMargin: -parent.anchors.margins + mainContainer.smallRadius - height / 2
                    Layout.rightMargin: -parent.anchors.margins + mainContainer.smallRadius - height / 2

                    Rectangle {
                        Layout.fillHeight: true
                        implicitWidth: height
                        radius: height / 2

                        color: Config.colors.surface_container

                        RoundedImage {
                            source: Quickshell.iconPath(root.modelData.appIcon, "error")
                            radius: implicitHeight / 2
                            implicitWidth: parent.width - 4
                            implicitHeight: parent.height - 4

                            anchors.margins: 2
                            anchors.top: parent.top
                            anchors.left: parent.left
                        }
                    }

                    Item {
                        implicitHeight: 16
                        Layout.fillWidth: true

                        Text {
                            text: root.modelData.appName || "unknown"
                            font.weight: 600
                            font.family: "Lexend"
                            elide: Text.ElideRight
                            minimumPixelSize: 0
                            font.pixelSize: 15
                            fontSizeMode: Text.VerticalFit
                            color: Config.colors.primary

                            height: parent.height
                            width: parent.width - spamText.contentWidth - 10
                        }

                        Text {
                            id: spamText

                            visible: root.modelData.spam > 1
                            text: visible ? `(${root.modelData.spam})` : ""
                            font.weight: 600
                            font.pixelSize: 15
                            minimumPixelSize: 0
                            font.family: "Lexend"
                            color: Config.colors.tertiary
                            fontSizeMode: Text.VerticalFit

                            height: parent.height
                            anchors.right: parent.right
                        }
                    }

                    Icon {
                        Layout.alignment: Qt.AlignRight
                        visible: mainContainer.hasNotif

                        scale: 1.15
                        icon: "x"
                        foregroundColor: dismissMouseArea.containsMouse? Config.colors.shadow : Config.colors.surface_variant
                        backgroundColor: dismissMouseArea.containsMouse? Qt.tint(Config.colors.inverse_primary, "#e0ff3030") : Config.colors.shadow

                        Layout.fillHeight: true
                        implicitWidth: height
                        radius: height / 2

                        Behavior on foregroundColor {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }
                        Behavior on backgroundColor {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }

                        MouseArea {
                            id: dismissMouseArea

                            hoverEnabled: true
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.modelData.notification.dismiss()
                                enabled = false
                            }
                        }
                    }
                }

                RowLayout {
                    spacing: 7
                    Layout.fillWidth: true
                    Layout.topMargin: 5

                    Icon {
                        implicitHeight: 120
                        implicitWidth: implicitHeight

                        scale: 0.6
                        icon: "notification"
                        radius: mainContainer.largeRadius - mainContainer.margins
                        foregroundColor: image.visible ? "transparent" : Config.colors.tertiary
                        backgroundColor: image.visible ? "transparent" : Config.colors.surface_container_high

                        RoundedImage {
                            id: image
                            visible: root.modelData.image !== ""

                            source: root.modelData.image
                            radius: mainContainer.radius - mainContainer.margins

                            anchors.fill: parent
                        }
                    }

                    ColumnLayout {
                        spacing: 5

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        // Layout.topMargin: 5
                        // Layout.rightMargin: 5
                        // Layout.bottomMargin: 5

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: summaryText.contentHeight
                            // Layout.rightMargin: mainContainer.hasNotif ? 30 : 0

                            Text {
                                id: summaryText

                                // text: "abcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefgh"
                                // text: del.modelData.id
                                text: root.modelData.summary
                                font.weight: 700
                                font.pixelSize: 18
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                                font.family: "Lexend"
                                elide: Text.ElideRight
                                color: Config.colors.primary

                                width: parent.width
                                anchors.top: parent.top
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Text {
                                anchors.fill: parent
                                // text: "abcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefghabcdefgh"
                                // text: del.modelData.uid
                                text: root.modelData.body
                                font.pixelSize: 14
                                wrapMode: Text.Wrap
                                font.family: "Lexend"
                                elide: Text.ElideRight

                                color: Config.colors.on_secondary_container

                                width: parent.width
                                anchors.top: parent.top
                            }
                        }
                    }
                }

                FatProgress {
                    visible: root.hasProgress

                    size: 0
                    progress: (root.modelData.hints["value"] ?? 0) / 100
                    Layout.topMargin: 7
                    acceptsInput: false
                    Layout.fillWidth: true
                    highlightColor: Config.colors.primary
                    troughColor: Config.colors.shadow
                    highlightThickness: troughThickness - 8
                    troughThickness: (mainContainer.mediumRadius - mainContainer.margins) * 2
                }

                RowLayout {
                    spacing: 5
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignRight

                    Repeater {
                        model: root.modelData.actions

                        delegate: Rectangle {
                            id: actionDel

                            required property var modelData

                            color: actionMouseArea.containsMouse? Config.colors.primary : Config.colors.primary_container
                            radius: implicitHeight / 2
                            implicitHeight: (mainContainer.mediumRadius - mainContainer.margins) * 2
                            implicitWidth: actionText.implicitWidth + actionIcon.implicitHeight / 2 + (actionIcon.visible? 2 : 0) + radius * 2

                            Layout.topMargin: 7
                            Layout.fillWidth: true
                            // Layout.maximumWidth: 100

                            Behavior on color {
                                ColorAnimation {
                                   	duration: 100
                                    easing.type: Easing.OutCubic
                                }
                            }

                            MouseArea {
                                id: actionMouseArea

                                anchors.fill: parent
                                cursorShape: actionDel.modelData.action? Qt.PointingHandCursor : undefined
                                hoverEnabled: true

                                onClicked: {
                                    if (actionDel.modelData.action)
                                        actionDel.modelData.action.invoke();
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                width: parent.width
                                spacing: 0

                                IconImage {
                                    id: actionIcon
                                    visible: actionDel.modelData.icon !== ""

                                    source: Quickshell.iconPath(actionDel.modelData.icon, "error")
                                    implicitSize: visible ? parent.height - 10 : 0
                                    Layout.leftMargin: actionDel.radius - implicitSize / 2

                                    // Rectangle {
                                    //     anchors.fill: parent
                                    //     color: "#50ffffff"
                                    // }
                                }
                                Text {
                                    id: actionText

                                    text: actionDel.modelData.text
                                    color: actionMouseArea.containsMouse? Config.colors.on_primary : Config.colors.on_primary_container
                                    font.weight: 600
                                    font.pixelSize: 13
                                    font.family: "Lexend"
                                    elide: Text.ElideRight

                                    Layout.fillWidth: true
                                    Layout.leftMargin: actionIcon.visible ? Math.max(10, actionDel.width / 2 - actionIcon.width - actionIcon.Layout.leftMargin - Math.min(contentWidth, width) / 2) : Math.max(0, actionDel.width / 2 - Math.min(contentWidth, width) / 2)
                                    Layout.rightMargin: 10

                                    // Rectangle {
                                    //     anchors.fill: parent
                                    //     color: "#50ffffff"
                                    // }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
