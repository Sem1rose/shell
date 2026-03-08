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
    required property var parentWindow
    property bool hasActions: modelData.actions.count > 0
    property var actions: ({ "visible": [], "hidden": [] })
    property bool hasProgress: modelData.hints?.value !== undefined
    property bool showActionsDropdown: root.modelData.actions.count > 4
    property bool timerEnabled: modelData.timeout && modelData.timeout > 0

    signal closing();
    signal closed();

    implicitWidth: 420
    marginReversed: true
    childVisible: root.modelData.notification === undefined
    revealAnimation: NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            if (root.timerEnabled) {
                dismissTimer.timeout = modelData.timeout;
                if (!delMouseArea.containsMouse && !overflowActionsDropdown.active && dismissTimer.timeout > 0)
                    dismissTimer.restart();
                else
                    dismissTimer.reset();
            }
        }
    }
    hideAnimation: NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            root.closed();
        }
    }

    onModelDataChanged: {
        if (hasActions) {
            actions["visible"] = []
            for (var i = 0; i < Math.min(root.modelData.actions.count, root.modelData.actions.count > 4 ? 3 : 4); i++)
                actions["visible"].push(root.modelData.actions.get(i))

            actionsRepeater.model = root.actions["visible"]

            actions["hidden"] = []
            if (root.modelData.actions.count > 4) {
                for (var i = 3; i < root.modelData.actions.count; i++)
                    actions["hidden"].push(root.modelData.actions.get(i))
            }

            overflowActionsDropdown.model = actions["hidden"]
        }

        if (dismissTimer.timeout !== undefined) {// && modelData.timeout !== dismissTimer.timeout) {
            dismissTimer.timeout = modelData.timeout;
            if (!delMouseArea.containsMouse && !overflowActionsDropdown.active && dismissTimer.timeout > 0)
                dismissTimer.restart();
            else
                dismissTimer.reset();
        }

        overflowActionsDropdown.closePopup();
    }

    Component.onCompleted: {
        childVisible = true;
    }

    Rectangle {
        id: mainContainer

        property real margins: 12
        property real scaleFactor: 1
        property real smallRadius: 20
        property real largeRadius: 40
        property real mediumRadius: 30
        property bool hasNotif: root.modelData.notification !== undefined

        implicitWidth: parent.implicitWidth
        implicitHeight: columnLay.height + 2 * margins
        topLeftRadius: smallRadius
        topRightRadius: smallRadius
        bottomLeftRadius: root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply ? mediumRadius : largeRadius
        bottomRightRadius: root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply ? mediumRadius : largeRadius
        color: Qt.tint(Config.colors.background, root.modelData.urgency === 0? "#00000000" : root.modelData.urgency === 1? Color.changeOpacity(Config.colors.on_primary, 0.1) : "#10ff0000")

        Layout.fillWidth: true

        transform: Scale {
            origin.x: mainContainer.width / 2
            origin.y: 0

            xScale: mainContainer.scaleFactor
            yScale: mainContainer.scaleFactor
        }

        SequentialAnimation {
            id: hideAnim

            ScriptAction {
                script: {
                    overflowActionsDropdown.closePopup();
                }
            }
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
                    root.closing();
                })
        }

        FrameAnimation {
            id: dismissTimer

            property real timeout: undefined

            onTriggered: {
                if (elapsedTime > timeout) {
                    if (modelData.notification)
                        modelData.notification.expire();

                    running = false
                }
            }
        }

        Rectangle {
            color: Config.colors.tertiary
            implicitHeight: 2
            bottomLeftRadius: 2
            bottomRightRadius: 2
            implicitWidth: dismissTimer.timeout === undefined? (parent.width - 2 * parent.smallRadius) : Math.max(0, 1 - dismissTimer.elapsedTime / dismissTimer.timeout) * (parent.width - 2 * parent.smallRadius)

            anchors.horizontalCenter: parent.horizontalCenter
        }

        MouseArea {
            id: delMouseArea

            hoverEnabled: true
            anchors.fill: parent

            onEntered: {
                dismissTimer.pause()
            }
            onExited: {
                if (root.timerEnabled && !overflowActionsDropdown.active)
                    dismissTimer.resume()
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

                            text: root.modelData.spam ? (root.modelData.spam > 1 ? `(${root.modelData.spam})` : "") : root.modelData.time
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

                        scale: mainContainer.hasNotif? 1.2 : 0.8
                        icon: mainContainer.hasNotif? "x" : "trash"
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
                                if (mainContainer.hasNotif) {
                                    root.modelData.notification.dismiss()
                                    enabled = false
                                } else {
                                    hideAnim.start();
                                    root.closing();
                                }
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

                        scale: 0.65
                        icon: root.modelData.hints && "qs-icon" in root.modelData.hints ? root.modelData.hints["qs-icon"] : "notification"
                        radius: mainContainer.largeRadius - mainContainer.margins
                        foregroundColor: image.visible ? "transparent" : root.modelData.urgency === 0? Config.colors.secondary : root.modelData.urgency === 1? Config.colors.primary : Config.colors.red
                        backgroundColor: image.visible ? "transparent" : Qt.tint(Config.colors.surface_container_high, root.modelData.urgency === 0? "#00000000" : root.modelData.urgency === 1? Color.changeOpacity(Config.colors.on_primary, 0.25) : "#15ff0000")

                        RoundedImage {
                            id: image
                            visible: root.modelData.image !== ""

                            source: root.modelData.image
                            radius: mainContainer.largeRadius - mainContainer.margins

                            anchors.fill: parent
                        }
                    }

                    ColumnLayout {
                        spacing: 5

                        Layout.fillWidth: true
                        Layout.fillHeight: true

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

                Rectangle {
                    visible: root.hasProgress

                    property real border: 2

                    radius: implicitHeight / 2
                    color: Config.colors.inverse_primary
                    implicitHeight: (mainContainer.mediumRadius - mainContainer.margins) * 2

                    Layout.topMargin: 7
                    Layout.fillWidth: true

                    FatProgress {
                        id: valueProgress

                        size: parent.width - parent.border * 2
                        troughThickness: parent.height - parent.border * 2
                        highlightThickness: troughThickness - parent.border * 2
                        progress: (root.modelData.hints?.value ?? 0) / 100
                        acceptsInput: false
                        highlightColor: Config.colors.primary
                        troughColor: Config.colors.shadow

                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: parent.border
                    }
                }

                RowLayout {
                    spacing: 5
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignRight

                    Repeater {
                        id: actionsRepeater

                        delegate: Rectangle {
                            id: actionDel

                            required property int index
                            required property var modelData

                            color: actionMouseArea.containsMouse? Config.colors.primary : Config.colors.primary_container
                            radius: implicitHeight / 2
                            implicitHeight: (mainContainer.mediumRadius - mainContainer.margins) * 2
                            implicitWidth: actionText.implicitWidth + (actionIcon.visible? 2 + actionIcon.implicitSize + actionIcon.Layout.leftMargin : radius) + radius

                            Layout.topMargin: 7
                            Layout.maximumWidth: (columnLay.width - 3 * 5) / 4
                            Layout.fillWidth: showActionsDropdown

                            Behavior on color {
                                ColorAnimation {
                                   	duration: 100
                                    easing.type: Easing.OutCubic
                                }
                            }

                            MouseArea {
                                id: actionMouseArea

                                hoverEnabled: true
                                anchors.fill: parent
                                cursorShape: actionDel.modelData.action? Qt.PointingHandCursor : undefined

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

                                    implicitSize: 30
                                    source: Quickshell.iconPath(actionDel.modelData.icon, "error")

                                    Layout.leftMargin: actionDel.radius - implicitSize / 2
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
                                    Layout.rightMargin: actionDel.radius
                                    Layout.leftMargin: actionIcon.visible ? 2 : actionDel.radius
                                }
                            }
                        }
                    }

                    Dropdown {
                        id: overflowActionsDropdown
                        visible: root.showActionsDropdown

                        parentWindow: root.parentWindow
                        margins: radius
                        background: Config.colors.primary_container
                        backgroundHovered: Config.colors.primary
                        foreground: Config.colors.on_primary_container
                        foregroundHovered: Config.colors.on_primary
                        separatorHeightRatio: 0.6
                        separatorColor: Config.colors.on_primary

                        radius: implicitHeight / 2
                        implicitHeight: (mainContainer.mediumRadius - mainContainer.margins) * 2

                        Layout.topMargin: 7
                        Layout.fillWidth: true

                        onSelected: index => {
                            if (model[index].action)
                                model[index].action.invoke();
                        }
                        onActiveChanged: {
                            if (active)
                                dismissTimer.pause()
                            else if (root.timerEnabled)
                                dismissTimer.resume()
                        }
                    }
                }
            }
        }
    }
}
