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
    property bool pinned: false
    property bool collapse: false
    property bool overrideCollapse: collapse
    property bool hasActions: modelData.actions.count > 0
    property var visibleActions: ListModel {}
    property var hiddenActions: []
    property bool hasNotif: modelData.notification !== undefined
    property bool hasProgress: modelData.hints?.value !== undefined
    property bool showActionsDropdown: root.modelData.actions.count > 4
    property bool timerEnabled: modelData.timeout && modelData.timeout > 0

    signal closed();
    signal closing();

    implicitWidth: 420
    marginReversed: true
    childVisible: root.modelData.notification === undefined
    revealAnimation: NumberAnimation {
        duration: 200
        easing.type: Easing.OutCubic

        onFinished: {
            if (root.timerEnabled) {
                dismissTimer.timeout = root.modelData.timeout;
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
            for (var i = 0; i < Math.min(modelData.actions.count, modelData.actions.count > 4 ? 3 : 4); i++)
                visibleActions.set(i, modelData.actions.get(i))
            for (var i = Math.min(modelData.actions.count, modelData.actions.count > 4 ? 3 : 4); i < visibleActions.count; i++)
                visibleActions.remove(i)

            hiddenActions = []
            if (root.modelData.actions.count > 4)
                for (var i = 3; i < root.modelData.actions.count; i++)
                    hiddenActions.push(root.modelData.actions.get(i))

            overflowActionsDropdown.model = hiddenActions
        }

        if (!root.pinned && dismissTimer.timeout !== undefined) {// && modelData.timeout !== dismissTimer.timeout) {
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

        // Timer {
        //     interval: 1000
        //     running: true
        //     repeat: true

        //     onTriggered: {
        //         console.log(JSON.stringify(actionsRepeater.model.get(0)))
        //     }
        // }

        property real margins: 12
        property real scaleFactor: 1
        property real smallRadius: 20
        property real largeRadius: 36
        property real mediumRadius: 30

        property real _margins: margins

        implicitWidth: parent.implicitWidth
        implicitHeight: columnLay.height + 2 * margins
        topLeftRadius: state === "collapsed" ? largeRadius : smallRadius
        topRightRadius: state === "collapsed" ? largeRadius : smallRadius
        bottomLeftRadius: state !== "collapsed" && (root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply) ? mediumRadius : largeRadius
        bottomRightRadius: state !== "collapsed" && (root.hasProgress || root.hasActions || root.modelData.inlineReply.hasInlineReply) ? mediumRadius : largeRadius
        color: Qt.tint(Config.colors.background, root.modelData.urgency === 0? "#00000000" : root.modelData.urgency === 1? Color.changeOpacity(Config.colors.on_primary, 0.1) : "#10ff0000")

        Layout.fillWidth: true
        transform: Scale {
            origin.x: mainContainer.width / 2
            origin.y: 0

            xScale: mainContainer.scaleFactor
            yScale: mainContainer.scaleFactor
        }
        states: [
            State {
                name: "expanded"
                when: !root.overrideCollapse

                PropertyChanges {
                    header.childVisible: true
                    icon.implicitHeight: 120
                    bodyLay.Layout.topMargin: 5
                    bodyText.font.pixelSize: 14
                    bodyText.anchors.topMargin: 5
                    summaryText.font.pixelSize: 18
                    summaryText.maximumLineCount: 2
                    mainContainer.margins: 12

                    dismissButton.Layout.rightMargin: 0
                    dismissButton.implicitHeight: header.iconHeight
                }
                ParentChange {
                    target: dismissButton
                    parent: headerLay
                }
            },
            State {
                name: "collapsed"
                when: root.overrideCollapse

                PropertyChanges {
                    header.childVisible: false
                    icon.implicitHeight: icon.radius * 2
                    bodyLay.Layout.topMargin: 0
                    bodyText.font.pixelSize: 13
                    bodyText.anchors.topMargin: 0
                    summaryText.font.pixelSize: 16
                    summaryText.maximumLineCount: 1
                    mainContainer.margins: 8

                    dismissButton.implicitHeight: 30
                    dismissButton.Layout.leftMargin: 10
                    dismissButton.Layout.rightMargin: mainContainer.largeRadius - dismissButton.radius - mainContainer._margins
                }
                ParentChange {
                    target: dismissButton
                    parent: bodyLay
                }
            }
        ]

        Behavior on topRightRadius {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }
        Behavior on topLeftRadius {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }
        Behavior on bottomRightRadius {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }
        Behavior on bottomLeftRadius {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }
        Behavior on _margins {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }

        Component.onCompleted: {
            if (root.modelData.notification)
                root.modelData.notification.closed.connect(() => {
                    hideAnim.start();
                })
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
                duration: root.hasNotif ? 150 : 0
                easing.type: Easing.OutCubic
            }
            ScriptAction {
                script: {
                    root.closing();
                }
            }
            ScriptAction {
                script: {
                    root.childVisible = false;
                }
            }
        }
        FrameAnimation {
            id: dismissTimer

            property real timeout: undefined

            onTriggered: {
                if (elapsedTime > timeout) {
                    if (root.modelData.notification)
                        root.modelData.notification.expire();

                    running = false
                }
            }
        }

        Rectangle {
            color: Config.colors.tertiary
            implicitHeight: 2
            bottomLeftRadius: 2
            bottomRightRadius: 2
            implicitWidth: dismissTimer.timeout === undefined? 0 : Math.max(0, 1 - dismissTimer.elapsedTime / dismissTimer.timeout) * (parent.width - 2 * parent.topRightRadius)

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
                if (root.timerEnabled && !overflowActionsDropdown.active && !root.pinned)
                    dismissTimer.resume()
            }
            onClicked: {
                if (mainContainer.state === "collapsed")
                    root.overrideCollapse = false
            }

            ColumnLayout {
                id: columnLay

                spacing: 0
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: mainContainer._margins
                width: parent.width - 2 * mainContainer._margins

                Revealer {
                    id: header
                    property real iconHeight: 24

                    childVisible: true
                    Layout.fillWidth: true
                    slideDirection: "top"

                    Layout.topMargin: -parent.anchors.margins + mainContainer.smallRadius - iconHeight / 2
                    Layout.leftMargin: -parent.anchors.margins + mainContainer.smallRadius - iconHeight / 2
                    Layout.rightMargin: -parent.anchors.margins + mainContainer.smallRadius - iconHeight / 2

                    RowLayout {
                        id: headerLay

                        spacing: 5
                        width: parent.width

                        Rectangle {
                            Layout.fillHeight: true
                            implicitWidth: height
                            radius: height / 2

                            color: Config.colors.surface_container

                            RoundedImage {
                                implicitWidth: parent.width - 4
                                implicitHeight: parent.height - 4
                                radius: implicitHeight / 2
                                sourceWidth: implicitWidth
                                sourceHeight: implicitHeight
                                source: Quickshell.iconPath(root.modelData.appIcon, "error")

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

                        Revealer {
                            visible: root.hasNotif && root.timerEnabled

                            margin: 1
                            slideDirection: "left"
                            Layout.fillHeight: true
                            childVisible: delMouseArea.containsMouse && mainContainer.state !== "collapsed"

                            Icon {
                                Layout.alignment: Qt.AlignRight

                                scale: 0.85
                                icon: root.pinned? "unpin" : "pin"
                                foregroundColor: pinMouseArea.containsMouse? (root.pinned ? Config.colors.primary_container : Config.colors.primary) : (root.pinned ? Config.colors.on_primary : Config.colors.surface_variant)
                                backgroundColor: root.pinned ? (pinMouseArea.containsMouse? Config.colors.on_primary_container : Config.colors.primary) : "transparent"

                                radius: 9
                                implicitHeight: header.iconHeight
                                implicitWidth: implicitHeight
                                anchors.verticalCenter: parent.verticalCenter

                                Behavior on foregroundColor {
                                    ColorAnimation {
                                        duration: 100
                                        easing.type: Easing.OutCubic
                                    }
                                }
                                Behavior on backgroundColor {
                                    ColorAnimation {
                                        duration: 100
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                MouseArea {
                                    id: pinMouseArea

                                    hoverEnabled: true
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.pinned = !root.pinned
                                        if (root.pinned)
                                            dismissTimer.reset();
                                        else {
                                            dismissTimer.timeout = root.modelData.timeout;
                                            if (!delMouseArea.containsMouse && !overflowActionsDropdown.active && dismissTimer.timeout > 0)
                                                dismissTimer.restart();
                                        }
                                    }
                                }
                            }
                        }
                        Revealer {
                            visible: root.hasNotif

                            margin: 1
                            slideDirection: "left"
                            Layout.fillHeight: true
                            Layout.rightMargin: root.overrideCollapse ? header.iconHeight + parent.spacing : 0
                            childVisible: delMouseArea.containsMouse && mainContainer.state !== "collapsed"

                            Icon {
                                Layout.alignment: Qt.AlignRight

                                icon: "collapse"
                                foregroundColor: collapseMouseArea.containsMouse? Config.colors.primary : Config.colors.surface_variant

                                implicitHeight: header.iconHeight
                                radius: implicitHeight / 2
                                implicitWidth: implicitHeight
                                anchors.verticalCenter: parent.verticalCenter

                                Behavior on foregroundColor {
                                    ColorAnimation {
                                        duration: 200
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                MouseArea {
                                    id: collapseMouseArea

                                    hoverEnabled: true
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.overrideCollapse = true
                                    }
                                }
                            }
                        }
                        Icon {
                            id: dismissButton

                            scale: root.hasNotif? 1.2 : 0.8
                            icon: root.hasNotif? "x" : "trash"
                            foregroundColor: dismissMouseArea.containsMouse? Config.colors.shadow : Config.colors.surface_variant
                            backgroundColor: dismissMouseArea.containsMouse? Qt.tint(Config.colors.inverse_primary, "#e0ff3030") : Config.colors.shadow

                            Layout.alignment: Qt.AlignRight
                            implicitHeight: header.iconHeight
                            implicitWidth: implicitHeight
                            radius: implicitHeight / 2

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
                            // Behavior on Layout.rightMargin {
                            //     NumberAnimation {
                            //        	duration: 200
                            //        	easing.type: Easing.InOutQuad
                            //     }
                            // }

                            MouseArea {
                                id: dismissMouseArea

                                hoverEnabled: true
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (root.hasNotif) {
                                        enabled = false
                                        root.modelData.notification.dismiss()
                                    } else
                                        hideAnim.start();
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    id: bodyLay

                    spacing: 7
                    Layout.topMargin: 5
                    Layout.fillWidth: true

                    Behavior on Layout.topMargin {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutQuint
                        }
                    }

                    Icon {
                        id: icon

                        implicitHeight: 120
                        implicitWidth: implicitHeight

                        Behavior on implicitHeight {
                            NumberAnimation {
                               	duration: 200
                               	easing.type: Easing.OutQuint
                            }
                        }

                        scale: 0.65
                        icon: root.modelData.hints && "qs-icon" in root.modelData.hints ? root.modelData.hints["qs-icon"] : "notification"
                        radius: mainContainer.largeRadius - mainContainer.margins
                        foregroundColor: image.visible ? "transparent" : root.modelData.urgency === 0? Config.colors.secondary : root.modelData.urgency === 1? Config.colors.primary : Config.colors.red
                        backgroundColor: image.visible ? "transparent" : Qt.tint(Config.colors.surface_container_high, root.modelData.urgency === 0? "#00000000" : root.modelData.urgency === 1? Color.changeOpacity(Config.colors.on_primary, 0.25) : "#15ff0000")

                        RoundedImage {
                            id: image
                            visible: root.modelData.image !== ""

                            stretch: true
                            sourceWidth: width
                            sourceHeight: height
                            radius: parent.radius
                            source: root.modelData.image

                            anchors.fill: parent
                        }

                        WavyCircularScale {
                            wavy: false
                            thickness: 5
                            emptySpace: 0
                            handleLength: 0
                            handleMargin: 0
                            handleThickness: 0
                            acceptsInput: false
                            troughColor: Config.colors.shadow
                            highlightColor: Config.colors.primary
                            progress: (root.modelData.hints?.value ?? 0) / 100
                            size: parent.implicitHeight + mainContainer._margins + thickness

                            visible: opacity > 0
                            opacity: mainContainer.state === "collapsed" && root.hasProgress ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation {
                                   	duration: 200
                                   	easing.type: Easing.OutCubic
                                }
                            }

                            x: -(mainContainer._margins + thickness) / 2
                            y: -(mainContainer._margins + thickness) / 2
                        }
                    }

                    ColumnLayout {
                        spacing: 0
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: summaryText.contentHeight
                            // Layout.rightMargin: root.hasNotif ? 30 : 0

                            Behavior on implicitHeight {
                                NumberAnimation {
                                   	duration: 200
                                   	easing.type: Easing.OutCubic
                                }
                            }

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
                                id: bodyText

                                anchors.fill: parent
                                anchors.topMargin: 5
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

                Revealer {
                    margin: 7
                    slideDirection: "top"
                    Layout.fillWidth: true
                    childVisible: mainContainer.state !== "collapsed" && root.hasProgress

                    Rectangle {
                        property real border: 2

                        radius: implicitHeight / 2
                        color: Config.colors.inverse_primary
                        implicitHeight: (mainContainer.mediumRadius - mainContainer._margins) * 2
                        width: parent.width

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
                }

                Revealer {
                    margin: 7
                    slideDirection: "top"
                    Layout.alignment: Qt.AlignRight
                    childVisible: mainContainer.state !== "collapsed" && root.visibleActions.count > 0

                    RowLayout {
                        spacing: 5

                        Repeater {
                            id: actionsRepeater

                            model: root.visibleActions

                            delegate: Rectangle {
                                id: actionDel

                                required property int index
                                required property var modelData

                                radius: implicitHeight / 2
                                implicitHeight: (mainContainer.mediumRadius - mainContainer._margins) * 2
                                color: actionMouseArea.containsMouse ? Config.colors.primary : Config.colors.primary_container
                                implicitWidth: root.showActionsDropdown ? Layout.maximumWidth : (actionText.visible ? actionText.implicitWidth + radius : actionIcon.anchors.leftMargin) + (actionIcon.visible ? actionIcon.implicitSize + actionIcon.anchors.leftMargin : radius)
                                Layout.maximumWidth: (columnLay.width - 3 * parent.spacing) / 4
                                // implicitWidth: (columnLay.width - 3 * parent.spacing) / 4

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

                                IconImage {
                                    id: actionIcon
                                    visible: actionDel.modelData.icon !== ""

                                    implicitSize: visible ? 28 : 0
                                    source: Quickshell.iconPath(actionDel.modelData.icon, "error")

                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.leftMargin: actionDel.radius - implicitSize / 2
                                }

                                Text {
                                    id: actionText
                                    visible: actionDel.modelData.text !== ""

                                    font.weight: 600
                                    font.pixelSize: 13
                                    font.family: "Lexend"
                                    elide: Text.ElideRight
                                    text: actionDel.modelData.text
                                    color: actionMouseArea.containsMouse? Config.colors.on_primary : Config.colors.on_primary_container
                                    horizontalAlignment: actionIcon.visible ? Text.AlignLeft : Text.AlignHCenter

                                    anchors.right: parent.right
                                    anchors.left: actionIcon.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.leftMargin: actionIcon.visible ? 4 : 0
                                    anchors.rightMargin: actionIcon.visible ? actionDel.radius / 2 : actionDel.radius

                                    // Rectangle {
                                    //     anchors.fill: parent
                                    //     color: "#20ffffff"
                                    // }
                                }
                            }
                        }

                        Dropdown {
                            id: overflowActionsDropdown
                            visible: root.showActionsDropdown

                            margins: radius
                            separatorHeightRatio: 0.6
                            radius: implicitHeight / 2
                            parentWindow: root.parentWindow
                            separatorColor: Config.colors.on_primary
                            backgroundHovered: Config.colors.primary
                            foregroundHovered: Config.colors.on_primary
                            background: Config.colors.primary_container
                            foreground: Config.colors.on_primary_container
                            implicitWidth: (columnLay.width - 3 * parent.spacing) / 4
                            implicitHeight: (mainContainer.mediumRadius - mainContainer._margins) * 2

                            onSelected: index => {
                                if (model[index].action)
                                    model[index].action.invoke();
                            }
                            onActiveChanged: {
                                if (active)
                                    dismissTimer.pause()
                                else if (root.timerEnabled && !root.pinned)
                                    dismissTimer.resume()
                            }
                        }
                    }
                }
            }
        }
    }
}
