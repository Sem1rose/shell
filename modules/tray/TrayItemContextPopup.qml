import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import qs.helpers

PopupWindow {
    id: root

    required property var anchorItem
    required property var menu
    property var popupId: ""
    property bool submenu: false
    property real rightMargin
    property real topMargin
    property bool pinned: false

    property real maxWidth: 200
    property real maxHeight: 250

    property real popupPadding: 8
    property real popupRadius: 24
    property real popupItemHeight: Math.max((popupRadius - popupPadding) * 2, 32)
    property real popupItemMargins: 5
    property real scrollBarThickness: 6
    property real scrollBarheight: 100
    property real scrollBarMargin: 4

    signal triggered();
    signal shown();
    signal showing();
    signal hiding();
    signal hidden();

    color: "transparent"
    visible: mainLay.opacity > 0
    implicitWidth: 1.25 * maxWidth
    implicitHeight: 1.25 * maxHeight

    anchor.item: anchorItem
    anchor.edges: Edges.Left | (pinned ? Edges.Bottom : Edges.Top)
    anchor.gravity: Edges.Left | Edges.Bottom
    anchor.adjustment: PopupAdjustment.Slide
    // anchor.margins.left: submenu? -popupPadding - 5 : -rightMargin
    anchor.margins.top: submenu? -popupPadding : 0
    // anchor.margins.bottom: (pinned ? -1 : 0) * topMargin
    mask: Region {
        item: mainLay
    }

    Component.onCompleted: {
        show();
    }

    function show() {
        hideAnimation.stop();
        showing();
        showAnimation.start();
    }
    function hide() {
        showAnimation.stop();
        hiding();
        hideAnimation.start();
        hideSubmenu();
    }
    function finalizeHide() {
        // console.log("popup", popupId, "hidden")
    }

    property var selectedEntry: null
    property var submenuPopup: null
    property int _submenuId: 0
    function spawnSubmenu(parentEntry: var, menu: var) {
        if (parentEntry === selectedEntry && submenuPopup !== null)
            return;

        hideSubmenu();

        selectedEntry = parentEntry
        submenuPopup = Windows.tryGetPopupsWindow(root.screen)?.openTrayItemSubmenuAt(parentEntry, popupId + _submenuId.toString(), menu);

        _submenuId++;
    }
    function hideSubmenu() {
        if (submenuPopup !== null)
            submenuPopup.hide();

        submenuPopup = null;
    }
    function toggleSubmenu(parentEntry: var, menu: var) {
        if (submenuPopup !== null) {
            hideSubmenu();
        } else {
            selectedEntry = parentEntry
            submenuPopup = Windows.tryGetPopupsWindow(root.screen)?.openTrayItemSubmenuAt(parentEntry, popupId + _submenuId.toString(), menu);

            _submenuId++;
        }
    }
    function changeSelectedEntry(entry: var) {
        selectedEntry = entry;
        hideSubmenu();
    }

    ParallelAnimation {
        id: showAnimation

        NumberAnimation {
           	target: mainLay
           	property: "_heightFactor"
            to: 1
           	duration: 400
            easing.type: Easing.OutElastic
            easing.period: 1.1
        }
        NumberAnimation {
           	target: mainLay
           	property: "_widthFactor"
            to: 1
           	duration: 500
            easing.type: Easing.OutElastic
            easing.period: 0.8
            easing.amplitude: 0.7
        }
        NumberAnimation {
           	target: mainLay
           	property: "opacity"
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
        }

        onFinished: {
            root.shown();
        }
    }
    ParallelAnimation {
        id: hideAnimation

        NumberAnimation {
           	target: mainLay
           	property: "_heightFactor"
            to: root.submenu? 1 : 0
           	duration: 200
           	easing.type: Easing.OutCubic
        }
        NumberAnimation {
           	target: mainLay
           	property: "_widthFactor"
            to: 0
           	duration: 200
           	easing.type: Easing.OutCubic
        }
        NumberAnimation {
           	target: mainLay
           	property: "opacity"
            to: 0
            duration: 200
            easing.type: Easing.OutQuint
        }

        onFinished: {
            root.finalizeHide();
            root.hidden();
        }
    }

    QsMenuOpener {
        id: menuOpener

        menu: root.menu
    }

    Rectangle {
        id: mainLay

        property real _heightFactor: root.submenu? 1 : 0
        property real _widthFactor: 0

        radius: root.popupRadius
        topRightRadius: root.pinned || root.submenu? undefined : 14
        opacity: 0
        color: Config.colors.background
        implicitWidth: _widthFactor * root.maxWidth
        implicitHeight: _heightFactor * (clippingContainer.implicitHeight + 2 * root.popupPadding)

        anchors.right: parent.right
        anchors.rightMargin: submenu? popupPadding + 5 : rightMargin
        anchors.top: parent.top
        anchors.topMargin: submenu? 0 : topMargin


        // Icon {
        //     id: pinUnpin
        //     visible: !root.submenu

        //     z: 1
        //     radius: 6
        //     scale: 0.8
        //     icon: root.pinned? "\u0045" : "\u0046"
        //     foregroundColor: pinUnpinMouseArea.containsMouse? Config.colors.primary : (root.pinned ? Config.colors.on_primary : Config.colors.primary)
        //     backgroundColor: pinUnpinMouseArea.containsMouse? Config.colors.inverse_primary : (root.pinned ? Config.colors.primary : Config.colors.surface_container_highest)
        //     implicitWidth: 20
        //     implicitHeight: 20

        //     anchors.right: parent.right

        //     Behavior on foregroundColor {
        //         ColorAnimation {
        //            	duration: 300
        //             easing.type: Easing.OutExpo
        //         }
        //     }
        //     Behavior on backgroundColor {
        //         ColorAnimation {
        //            	duration: 300
        //             easing.type: Easing.OutExpo
        //         }
        //     }

        //     MouseArea {
        //         id: pinUnpinMouseArea
        //         anchors.fill: parent

        //         hoverEnabled: true
        //         cursorShape: Qt.PointingHandCursor

        //         onClicked: mouse => {
        //             if (root.pinned)
        //                 Config.trayUnpinItem(root.popupId)
        //             else
        //                 Config.trayPinItem(root.popupId)

        //             root.triggered();
        //             root.hide();
        //         }
        //     }
        // }

        Rectangle {
            id: scrollTrough
            visible: flickable.addScrollBar
            clip: true

            color: Config.colors.surface_bright
            radius: implicitWidth / 2
            implicitWidth: root.scrollBarThickness
            implicitHeight: parent.implicitHeight - 3 * root.popupRadius

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: clippingContainer.right
            anchors.leftMargin: root.scrollBarMargin

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                property bool interacting: false
                property real pressPerc: 0
                property real startingPerc: 0

                function getPressPercentage(y: real): real {
                    return Math.min(scrollTrough.implicitHeight - scrollHandle.implicitHeight, Math.max(0, y - scrollHandle.implicitHeight / 2)) / (scrollTrough.implicitHeight - scrollHandle.implicitHeight)
                }

                onPressed: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        interacting = true;
                        root.hideSubmenu()

                        if (mouse.y > scrollHandle.y && mouse.y < scrollHandle.y + scrollHandle.implicitHeight) {
                            pressPerc = mouse.y / (scrollTrough.implicitHeight - scrollHandle.implicitHeight)
                            startingPerc = Math.max(0, Math.min(1, flickable.visibleArea.yPosition / (1 - flickable.visibleArea.heightRatio)))
                        } else {
                            flickable.contentY = getPressPercentage(mouse.y) * (flickable.contentHeight - flickable.implicitHeight) + flickable.originY
                            flickable.returnToBounds();

                            pressPerc = mouse.y / (scrollTrough.implicitHeight - scrollHandle.implicitHeight);
                            startingPerc = getPressPercentage(mouse.y)
                        }

                        mouse.accepted = true
                    }
                }
                onMouseYChanged: mouse => {
                    if (interacting) {
                        const perc = mouse.y / (scrollTrough.implicitHeight - scrollHandle.implicitHeight)
                        const delta = perc - pressPerc
                        const newPerc = Math.max(0, Math.min(1, startingPerc + delta))

                        flickable.contentY = newPerc * (flickable.contentHeight - flickable.implicitHeight) + flickable.originY
                        flickable.returnToBounds();
                    }
                }
                onReleased: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        interacting = false
                    }
                }
            }

            Rectangle {
                id: scrollHandle

                enabled: false
                color: Config.colors.secondary
                radius: implicitWidth / 2
                implicitWidth: parent.implicitWidth
                implicitHeight: root.scrollBarheight

                y: Math.max(0, Math.min(1, flickable.visibleArea.yPosition / (1 - flickable.visibleArea.heightRatio))) * (parent.implicitHeight - implicitHeight)
                anchors.horizontalCenter: parent.horizontalCenter

                transform: Scale {
                    origin.x: 0
                    origin.y: flickable.atYBeginning? 0 : scrollHandle.implicitHeight

                    yScale: Math.exp(-flickable._vOvershoot / 1500)
                }
            }
        }

        ClippingRectangle {
            id: clippingContainer

            color: "transparent"
            radius: root.popupRadius - root.popupPadding
            implicitHeight: flickable.implicitHeight
            implicitWidth: parent.implicitWidth - 2 * root.popupPadding - (flickable.addScrollBar? root.scrollBarThickness + 2 * root.scrollBarMargin - root.popupPadding : 0)

            topRightRadius: radius
            bottomRightRadius: radius

            anchors.top: parent.top
            anchors.topMargin: root.popupPadding
            anchors.left: parent.left
            anchors.leftMargin: root.popupPadding

            Flickable {
                id: flickable

                property real _vOvershoot: Math.abs(verticalOvershoot)
                property bool addScrollBar: colLay.implicitHeight > root.maxHeight - 2 * root.popupPadding

                implicitWidth: parent.width
                implicitHeight: Math.max(0, Math.min(colLay.implicitHeight, root.maxHeight - 2 * root.popupPadding))
                contentHeight: colLay.implicitHeight
                contentWidth: colLay.implicitWidth
                acceptedButtons: Qt.NoButton
                boundsMovement: Flickable.StopAtBounds
                boundsBehavior: Flickable.DragAndOvershootBounds

                anchors.top: parent.top
                anchors.left: parent.left
                transform: Scale {
                    origin.x: 0
                    origin.y: flickable.atYBeginning? 0 : flickable.implicitHeight

                    yScale: Math.exp(flickable._vOvershoot / 1500)
                }
                rebound: Transition {
                    SequentialAnimation {
                        NumberAnimation {
                            target: flickable
                            property: "_vOvershoot"
                            to: 0
                            duration: 600
                            easing.type: Easing.OutElastic
                            easing.period: 0.5
                            easing.amplitude: 2
                        }
                        ScriptAction {
                            script: {flickable._vOvershoot = Qt.binding(() => {return Math.abs(flickable.verticalOvershoot)})}
                        }
                    }
                }

                ColumnLayout {
                    id: colLay
                    spacing: root.popupItemMargins

                    Repeater {
                        model: menuOpener.children

                        delegate: Rectangle {
                            id: del

                            required property QsMenuEntry modelData
                            property bool selected: root.selectedEntry === del

                            color: modelData.isSeparator? Config.colors.surface_bright : selected? Config.colors.primary : modelData.enabled? Config.colors.surface_container : "transparent"
                            radius: root.popupRadius - root.popupPadding
                            implicitHeight: modelData.isSeparator? 2 : modelData.enabled? root.popupItemHeight : text.contentHeight * 1.5
                            implicitWidth: modelData.isSeparator? 100 : flickable.implicitWidth
                            enabled: modelData.enabled

                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: modelData.isSeparator? 2 : 0
                            Layout.bottomMargin: modelData.isSeparator? 2 : 0


                            Behavior on color {
                                ColorAnimation {
                                   	duration: 300
                                    easing.type: Easing.OutExpo
                                }
                            }

                            RowLayout {
                                id: miscContainer

                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: del.radius / 2

                                Icon {
                                    id: chevronIcon
                                    visible: del.modelData.hasChildren

                                    foregroundColor: del.selected? Config.colors.primary : modelData.enabled? Config.colors.on_surface : Config.colors.background
                                    backgroundColor: del.selected? Config.colors.primary_container : modelData.enabled? Config.colors.surface_bright : Config.colors.surface_container_highest
                                    radius: implicitHeight / 2
                                    scale: 1.5

                                    icon: "\u0042"
                                    implicitWidth: del.radius
                                    implicitHeight: implicitWidth

                                    Behavior on foregroundColor {
                                        ColorAnimation {
                                           	duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                    Behavior on rotation {
                                        NumberAnimation {
                                           	duration: 400
                                            easing.type: Easing.OutBack
                                        }
                                    }

                                    Connections {
                                        target: root

                                        function onSubmenuPopupChanged() {
                                            if (del.selected)
                                                chevronIcon.rotation += root.submenuPopup !== null ? 180 : -180;
                                            else
                                                chevronIcon.rotation = 0;
                                        }
                                    }
                                }

                                Rectangle {
                                    id: checkBox
                                    visible: del.modelData.buttonType !== 0

                                    property bool isCheckBox: del.modelData.buttonType === 1
                                    property bool checked: del.modelData.checkState === 2

                                    implicitWidth: del.radius
                                    implicitHeight: implicitWidth
                                    radius: isCheckBox ? implicitHeight / 3 : implicitHeight
                                    color: !isCheckBox? "transparent" : (checkBox.checked? (del.selected? Config.colors.on_primary : modelData.enabled ? Config.colors.primary : Color.modifyValue(Config.colors.surface_bright, 0.3)) : "transparent")

                                    border {
                                        color: del.selected? Config.colors.background : modelData.enabled? Config.colors.on_surface : (isCheckBox? Config.colors.surface_bright : Color.modifyValue(Config.colors.surface_bright, 0.3))
                                        width: checked && isCheckBox? 0 : 2
                                    }

                                    Behavior on color {
                                        ColorAnimation {
                                           	duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                    Behavior on border.color {
                                        ColorAnimation {
                                           	duration: 200
                                            easing.type: Easing.OutCubic
                                        }
                                    }

                                    Icon {
                                        icon: "\u0044"
                                        foregroundColor: checkBox.isCheckBox && checkBox.checked? (del.selected? Config.colors.primary : modelData.enabled ? Config.colors.on_primary : Config.colors.background) : "transparent"
                                        backgroundColor: !checkBox.isCheckBox && checkBox.checked? (del.selected? Config.colors.on_primary : modelData.enabled ? Config.colors.primary : Color.modifyValue(Config.colors.surface_bright, 0.3)) : "transparent"

                                        scale: 1.4
                                        y: (parent.implicitHeight - implicitHeight) / 2
                                        x: (parent.implicitWidth - implicitWidth) / 2
                                        radius: checkBox.radius
                                        implicitHeight: parent.implicitHeight - (checkBox.isCheckBox ? 0 : 8)
                                        implicitWidth: parent.implicitWidth - (checkBox.isCheckBox ? 0 : 8)

                                        Behavior on backgroundColor {
                                            ColorAnimation {
                                               	duration: 200
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                        Behavior on foregroundColor {
                                            ColorAnimation {
                                               	duration: 200
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                    }

                                }

                                RoundedImage {
                                    id: icon
                                    visible: del.modelData.icon !== null && del.modelData.icon !== ""

                                    source: del.modelData.icon

                                    radius: implicitHeight / 3
                                    implicitWidth: del.radius
                                    implicitHeight: implicitWidth
                                }
                            }

                            Text {
                                id: text
                                visible: !del.modelData.isSeparator

                                text: del.modelData.text
                                color: del.selected? Config.colors.on_primary : modelData.enabled? Config.colors.on_surface : Color.modifyValue(Config.colors.surface_container_highest, 0.5)

                                font.family: "Lexend"
                                font.pixelSize: 12
                                font.weight: 600
                                horizontalAlignment: modelData.enabled? Text.AlignLeft : Text.AlignHCenter
                                elide: Text.ElideRight

                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: miscContainer.right
                                anchors.leftMargin: del.radius / 2
                                anchors.right: parent.right
                                anchors.rightMargin: del.radius
                                anchors.margins: del.radius

                                Behavior on color {
                                    ColorAnimation {
                                       	duration: 200
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            MouseArea {
                                enabled: del.modelData.enabled && !del.modelData.isSeparator
                                anchors.fill: parent

                                hoverEnabled: true
                                cursorShape: del.modelData.isSeparator ? Qt.ArrowCursor : Qt.PointingHandCursor

                                onContainsMouseChanged: {
                                    if (containsMouse) {
                                        if (del.modelData.hasChildren) {
                                            root.spawnSubmenu(del, del.modelData);
                                        } else {
                                            root.changeSelectedEntry(del);
                                        }
                                    }
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        if (del.modelData.hasChildren) {
                                            root.toggleSubmenu(del, del.modelData);
                                        } else {
                                            del.modelData.triggered();

                                            root.triggered();
                                            root.hide();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: pinUnpin
                        enabled: !root.submenu
                        visible: enabled

                        property bool selected: root.selectedEntry === pinUnpin

                        Layout.alignment: Qt.AlignHCenter

                        radius: 6
                        implicitHeight: 20
                        implicitWidth: implicitHeight
                        color: pinUnpinMouseArea.containsMouse? Config.colors.inverse_primary : (root.pinned ? Config.colors.primary : Config.colors.surface_container_highest)

                        Behavior on color {
                            ColorAnimation {
                               	duration: 300
                                easing.type: Easing.OutExpo
                            }
                        }

                        MouseArea {
                            id: pinUnpinMouseArea
                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onContainsMouseChanged: {
                                if (containsMouse) {
                                    root.changeSelectedEntry(pinUnpin);
                                } else {
                                }
                            }
                            onClicked: mouse => {
                                if (root.pinned)
                                    Config.trayUnpinItem(root.popupId)
                                else
                                    Config.trayPinItem(root.popupId)

                                root.triggered();
                                root.hide();
                            }
                        }

                        Icon {
                            scale: 0.8
                            icon: root.pinned? "\u0045" : "\u0046"
                            foregroundColor: pinUnpinMouseArea.containsMouse? Config.colors.primary : (root.pinned ? Config.colors.on_primary : Config.colors.primary)

                            implicitHeight: parent.implicitHeight
                            implicitWidth: implicitHeight

                            Behavior on backgroundColor {
                                ColorAnimation {
                                   	duration: 300
                                    easing.type: Easing.OutExpo
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
