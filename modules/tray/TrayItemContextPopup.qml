import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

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

    property real popupPadding: 10
    property real popupRadius: 26
    property real popupItemHeight: Math.max((popupRadius - popupPadding) * 2, 32)
    property real popupItemMargins: 3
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
    anchor.margins.left: submenu? -popupPadding - 5 : -rightMargin
    anchor.margins.top: submenu? -popupPadding : (pinned ? 0 : 1) * topMargin
    anchor.margins.bottom: (pinned ? -1 : 0) * topMargin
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

        submenuPopup = Windows.tryGetPopupsWindow(root.screen)?.openTrayItemSubmenuAt(parentEntry, popupId + _submenuId.toString(), menu);
        selectedEntry = parentEntry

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
            submenuPopup = Windows.tryGetPopupsWindow(root.screen)?.openTrayItemSubmenuAt(parentEntry, popupId + _submenuId.toString(), menu);
            selectedEntry = parentEntry

            _submenuId++;
        }
    }
    function changeSelectedEntry(entry: var) {
        hideSubmenu();
        selectedEntry = entry;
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

        clip: true
        radius: root.popupRadius
        topRightRadius: root.pinned || root.submenu? undefined : 14
        opacity: 0
        color: "red"
        implicitWidth: _widthFactor * root.maxWidth
        implicitHeight: _heightFactor * (clippingContainer.implicitHeight + 2 * root.popupPadding)

        anchors.right: parent.right
        anchors.top: parent.top

        Rectangle {
            id: scrollTrough
            visible: flickable.addScrollBar

            radius: implicitWidth / 2
            implicitWidth: root.scrollBarThickness
            implicitHeight: parent.implicitHeight - 3 * root.popupRadius

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: clippingContainer.right
            anchors.leftMargin: root.scrollBarMargin
            clip: true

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
                color: "orange"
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

                            Layout.alignment: Qt.AlignHCenter

                            color: selected? "magenta" : "green"
                            radius: root.popupRadius - root.popupPadding
                            implicitHeight: modelData.isSeparator? 2 : root.popupItemHeight
                            implicitWidth: modelData.isSeparator? 100 : flickable.implicitWidth
                            enabled: modelData.enabled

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
                                    } else {
                                    }
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        if (del.modelData.hasChildren) {
                                            root.toggleSubmenu(del, del.modelData);
                                        } else {


                                            root.triggered();
                                            root.hide();
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: del.modelData.hasChildren
                                text: "A"
                                color: "black"
                                font.bold: true
                                anchors.top: del.top
                                anchors.left: del.left
                            }
                        }
                    }

                    Rectangle {
                        id: pinUnpin
                        enabled: !root.submenu
                        visible: enabled

                        property bool selected: root.selectedEntry === pinUnpin

                        Layout.alignment: Qt.AlignHCenter

                        color: selected? "magenta" : "green"
                        radius: root.popupRadius - root.popupPadding
                        implicitHeight: root.popupItemHeight
                        implicitWidth: flickable.implicitWidth

                        MouseArea {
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

                        Text {
                            text: root.pinned? "U" : "P"
                            color: "black"
                            font.bold: true
                            anchors.centerIn: pinUnpin
                        }
                    }
                }
            }
        }
    }
}
