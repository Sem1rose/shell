import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland

import QtQuick

import qs.services
import qs.modules
import qs.widgets
import qs.widgets.progress
import "../helpers/color.js" as Color

PanelWindow {
    id: root

    property int margins: 5
    property bool hidden: false

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pill.selectedApplet !== "dashboard" || pill.expanded ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: pill.expanded ? full : pill

        Region {
            item: root.hidden && !left.unhide ? null : left
        }
        Region {
            item: root.hidden && !right.unhide ? null : right
        }
        Region {
            item: notificationLay
        }
    }

    function hide() {
        root.hidden = true;
        unexpand();
    }
    function unhide() {
        root.hidden = false;
    }
    function toggleHide() {
        root.hidden = !root.hidden;
        unexpand();
        return root.hidden;
    }
    function unexpand() {
        if (pill.selectedApplet === "dashboard")
            pill.dashboard.unexpand();
        else
            pill.selectApplet("dashboard");
    }
    function changeApplet(applet) {
        pill.selectApplet(applet)

        if (applet === "dashboard")
            pill.dashboard.toggleExpanded(false);
    }

    MouseArea {
        id: full
        enabled: pill.expanded

        anchors.fill: parent
        onClicked: {
            root.unexpand();
        }
    }

    Rectangle {
        id: left

        property real margins: 3
        property bool unhide: false
        property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
        property bool big: pill.selectedApplet !== "dashboard" || pill.dashboard.hovered
        property bool expanded: leftHoverArea.containsMouse || pill.expanded && pill.selectedApplet === "dashboard"

        z: 1
        clip: true
        visible: opacity > 0
        radius: implicitHeight / 2
        color: Config.colors.background
        opacity: !root.hidden || unhide || pill.unhide ? 1 : 0

        implicitWidth: size
        implicitHeight: size + leftVolumeScale.height + (expanded ? margins + 8 : 0)

        anchors.top: parent.top
        anchors.right: root.hidden && !pill.unhide ? notificationLay.left : pill.left
        anchors.topMargin: root.margins
        anchors.rightMargin: pill.spacing

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutExpo
            }
        }
        Behavior on size {
            NumberAnimation {
                duration: 400
                easing.type: Easing.OutCubic
            }
        }

        onExpandedChanged: {
            if (expanded)
                leftHideTimer.stop();
            else
                leftHideTimer.restart();
        }
        Timer {
            id: leftHideTimer

            interval: 1500

            onTriggered: {
                left.unhide = false;
            }
        }

        MouseArea {
            id: leftHoverArea

            anchors.fill: parent
            hoverEnabled: true
        }

        WavyCircularScale {
            id: leftCircularScale

            // visible: opacity > 0
            size: parent.implicitWidth
            opacity: left.expanded ? 0 : 1

            emptySpace: 0.15
            acceptsInput: false
            thickness: left.big ? 5 : 4
            progress: Volume.inputVolume

            wavy: wavesAmplitude > 0
            wavesAmplitude: 0
            wavesFrequency: 10
            wavesPhaseSpeed: 2

            handleThickness: left.big ? 3.5 : 3
            handleLength: left.big ? 12 : 10
            handleMargin: 2
            troughColor: Config.colors.secondary_container

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutQuad
                }
            }
            Behavior on wavesAmplitude {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }

            onProgressChanged: {
                wavesAmplitude = 1;
                leftCircularScaleTimer.restart();

                left.unhide = true;
                leftHideTimer.restart();
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    Volume.inputMuted = !Volume.inputMuted;
                }
                onWheel: wheel => {
                    Volume.inputVolume = Math.max(0, Math.min(1, Volume.inputVolume + wheel.angleDelta.y / 4000));

                    wheel.accepted = true;
                }
            }

            Timer {
                id: leftCircularScaleTimer

                interval: 1500

                onTriggered: {
                    leftCircularScale.wavesAmplitude = 0;
                }
            }
        }

        Icon {
            icon: Volume.inputMuted ? "mic-off" : Volume.inputVolume < 0.3 ? "mic-low" : "mic-high"
            foregroundColor: Color.changeOpacity(Volume.inputMuted ? Config.colors.secondary : Config.colors.primary, left.big || left.expanded || leftCircularScale.wavesAmplitude > 0 ? 1 : 0.5)

            x: (left.size - implicitWidth) / 2
            y: (left.size - implicitHeight) / 2
            implicitWidth: left.expanded ? 30 : left.big ? 27 : 23
            implicitHeight: implicitWidth

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 400
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on foregroundColor {
                ColorAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }
        }

        FatProgress {
            id: leftVolumeScale

            progress: Volume.inputVolume || 0
            size: left.expanded ? 200 : 0
            highlightThickness: parent.implicitWidth - 16
            troughThickness: 10
            vertical: true
            troughColor: Config.colors.secondary_container

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: leftCircularScale.bottom
            anchors.topMargin: 2

            Behavior on implicitHeight {
                SpringAnimation {
                    spring: 6
                    damping: 0.4
                    mass: 1
                }
            }

            property real lastVal: 0
            onValueChanged: value => {
                const newVal = parseInt(value * 30) / 30;

                if (Math.abs(lastVal - newVal) >= 0.0001) {
                    lastVal = newVal;

                    if (!interacting)
                        progress.progress = newVal;

                    Volume.inputVolume = newVal;
                }
            }

            Connections {
                target: Volume
                function onInputVolumeChanged() {
                    if (!leftVolumeScale.interacting)
                        leftVolumeScale.progress = Volume.inputVolume;
                }
            }
        }
    }

    Pill {
        id: pill

        property bool unhide: expanded || selectedApplet !== "dashboard"
        property real spacing: expanded ? 8 : 5

        parentWindow: root
        margin: root.margins
        childVisible: unhide || !root.hidden
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on spacing {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    Rectangle {
        id: right

        property real margins: 3
        property bool unhide: false
        property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
        property bool big: pill.selectedApplet !== "dashboard" || pill.dashboard.hovered
        property bool expanded: rightHoverArea.containsMouse || pill.expanded && pill.selectedApplet === "dashboard"

        z: 1
        clip: true
        visible: opacity > 0
        radius: implicitHeight / 2
        color: Config.colors.background
        opacity: !root.hidden || unhide || pill.unhide ? 1 : 0

        implicitWidth: size
        implicitHeight: size + rightVolumeScale.height + (expanded ? margins + 8 : 0)

        anchors.top: parent.top
        anchors.left: root.hidden && !pill.unhide ? notificationLay.right : pill.right
        anchors.topMargin: root.margins
        anchors.leftMargin: pill.spacing


        // states: [
        //     State {
        //         name: "pill"
        //         when: !root.hidden
        //     },
        //     State {
        //         name: "parent"
        //         when: root.hidden
        //         AnchorChanges { target: right; anchors.left: parent.right }
        //     },
        // ]
        // transitions: Transition {
        //     AnchorAnimation {
        //         duration: 300
        //         easing.type: Easing.OutElastic
        //         easing.period: 1.5
        //         easing.amplitude: 2
        //     }
        // }


        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on size {
            NumberAnimation {
                duration: 400
                easing.type: Easing.OutCubic
            }
        }

        onExpandedChanged: {
            if (expanded)
                rightHideTimer.stop();
            else
                rightHideTimer.restart();
        }
        Timer {
            id: rightHideTimer

            interval: 1500

            onTriggered: {
                right.unhide = false;
            }
        }

        MouseArea {
            id: rightHoverArea

            anchors.fill: parent
            hoverEnabled: true
        }

        WavyCircularScale {
            id: rightCircularScale

            size: parent.implicitWidth
            opacity: right.expanded ? 0 : 1

            emptySpace: 0.15
            acceptsInput: false
            thickness: left.big ? 5 : 4
            progress: Volume.outputVolume

            wavy: wavesAmplitude > 0
            wavesAmplitude: 0
            wavesFrequency: 10
            wavesPhaseSpeed: 2

            handleThickness: left.big ? 3.5 : 3
            handleLength: left.big ? 12 : 10
            handleMargin: 2
            troughColor: Config.colors.secondary_container

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutQuad
                }
            }
            Behavior on wavesAmplitude {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }

            onProgressChanged: {
                wavesAmplitude = 1;
                rightCircularScaleTimer.restart();

                right.unhide = true;
                rightHideTimer.restart();
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    Volume.outputMuted = !Volume.outputMuted;
                }
                onWheel: wheel => {
                    Volume.outputVolume = Math.max(0, Math.min(1, Volume.outputVolume + wheel.angleDelta.y / 4000));

                    wheel.accepted = true;
                }
            }

            Timer {
                id: rightCircularScaleTimer

                interval: 1600

                onTriggered: {
                    rightCircularScale.wavesAmplitude = 0;
                }
            }
        }

        Icon {
            icon: Volume.outputMuted ? "volume-off" : Volume.outputVolume < 0.1 ? "volume-low" : Volume.outputVolume < 0.5 ? "volume-medium" : "volume-high"
            foregroundColor: Color.changeOpacity(Volume.inputMuted ? Config.colors.secondary : Config.colors.primary, right.big || right.expanded || rightCircularScale.wavesAmplitude > 0 ? 1 : 0.5)

            x: (right.size - width) / 2
            y: (right.size - height) / 2
            width: right.expanded ? 35 : right.big ? 30 : 23
            height: width

            Behavior on width {
                NumberAnimation {
                    duration: 400
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on foregroundColor {
                ColorAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }
        }

        FatProgress {
            id: rightVolumeScale

            progress: Volume.outputVolume || 0
            size: right.expanded ? 200 : 0
            highlightThickness: parent.implicitWidth - 16
            troughThickness: 10
            vertical: true
            troughColor: Config.colors.secondary_container

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: rightCircularScale.bottom
            anchors.topMargin: 2

            Behavior on implicitHeight {
                SpringAnimation {
                    spring: 6
                    damping: 0.4
                    mass: 1
                }
            }

            property real lastVal: 0
            onValueChanged: value => {
                const newVal = parseInt(value * 30) / 30;

                if (Math.abs(lastVal - newVal) >= 0.0001) {
                    lastVal = newVal;

                    if (!interacting)
                        progress.progress = newVal;

                    Volume.outputVolume = newVal;
                }
            }

            Connections {
                target: Volume
                function onOutputVolumeChanged() {
                    if (!rightVolumeScale.interacting)
                        rightVolumeScale.progress = Volume.outputVolume;
                }
            }
        }
    }

    Flow {
        id: notificationLay

        spacing: 0
        flow: Flow.TopToBottom
        anchors.top: pill.bottom
        anchors.horizontalCenter: pill.horizontalCenter

        move: Transition {
            NumberAnimation {
                property: "y"
                duration: 400
                easing.type: Easing.OutElastic
                easing.period: 1.2
                easing.amplitude: 1.2
            }
        }

        Repeater {
            model: NotificationService.visibleNotifs

            delegate: Notification {
                margin: 7
                parentWindow: root
                collapse: modelData.urgency !== 2 && (root.hidden || Config.notificationsVerbosity < 2 || modelData.urgency === 0 || Config.appsCollapsedNotification.indexOf(modelData.appName) > -1)

                onClosing: {
                    NotificationService.popBackstage(false);
                }
                onClosed: {
                    NotificationService.dismissNotification(modelData.uid)
                }
            }
        }
    }
}
