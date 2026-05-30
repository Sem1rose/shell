import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland

import QtQuick
import QtQuick.Layouts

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

        property real margins: 8
        property bool unhide: false
        property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
        property bool big: pill.selectedApplet !== "dashboard" || pill.dashboard.hovered
        property bool expanded: leftHoverArea.containsMouse || pill.expanded && pill.selectedApplet === "dashboard"

        z: 1
        clip: true
        implicitWidth: size
        visible: opacity > 0
        radius: implicitHeight / 2
        color: Config.colors.background
        implicitHeight: leftLay.implicitHeight
        opacity: !root.hidden || unhide || pill.unhide ? 1 : 0

        anchors.top: parent.top
        anchors.topMargin: root.margins
        anchors.rightMargin: pill.spacing
        anchors.right: root.hidden && !pill.unhide ? notificationLay.left : pill.left

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutExpo
            }
        }
        Behavior on size {
            NumberAnimation {
               	duration: 800
                easing.type: Easing.OutElastic
                easing.period: 0.8
                easing.amplitude: 1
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

        ColumnLayout {
            id: leftLay

            spacing: 0
            width: parent.width

            Icon {
                icon: Volume.inputMuted ? "mic-off" : Volume.inputVolume < 0.3 ? "mic-low" : "mic-high"
                foregroundColor: Color.changeOpacity(Volume.inputMuted ? Config.colors.secondary : Config.colors.primary, left.big || left.expanded || leftCircularScale.wavesAmplitude > 0 ? 1 : 0.5)

                implicitHeight: width
                scale: left.expanded ? 0.65 : left.big ? 0.60 : 0.6

                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: (left.size - width) / 2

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

                WavyCircularScale {
                    id: leftCircularScale

                    size: parent.width - 2
                    opacity: left.expanded ? 0 : 1

                    emptySpace: 0.15
                    acceptsInput: false
                    progress: Volume.inputVolume
                    thickness: wavesAmplitude >= 1 ? (left.big ? 4 : 3) : (left.big ? 5 : 4)

                    wavesAmplitude: 0
                    wavesFrequency: 9
                    wavesPhaseSpeed: 2
                    wavy: wavesAmplitude > 0

                    handleMargin: 0
                    handleThickness: 0
                    handleLength: left.big ? 12 : 10
                    // handleThickness: left.big ? 3.5 : 3
                    troughColor: Config.colors.secondary_container

                    anchors.centerIn: parent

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
                    Behavior on thickness {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }

                    onProgressChanged: {
                        wavesAmplitude = 1.2;
                        leftCircularScaleTimer.restart();

                        left.unhide = true;
                        leftHideTimer.restart();
                    }

                    Timer {
                        id: leftCircularScaleTimer

                        interval: 1500

                        onTriggered: {
                            leftCircularScale.wavesAmplitude = 0;
                        }
                    }
                }
            }

            FatProgress {
                id: leftVolumeScale
                visible: implicitHeight > 0

                vertical: true
                troughThickness: 10
                size: left.expanded ? 200 : 0
                progress: Volume.inputVolume || 0
                troughColor: Config.colors.secondary_container
                highlightThickness: left.implicitWidth - left.margins * 2

                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: left.expanded ? left.margins : 0

                Behavior on implicitHeight {
                    NumberAnimation {
                       	duration: 600
                        easing.type: Easing.OutElastic
                        easing.period: 1.3
                        easing.amplitude: 0.7
                    }
                }
                Behavior on Layout.bottomMargin {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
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

        property real margins: 8
        property bool unhide: false
        property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
        property bool big: pill.selectedApplet !== "dashboard" || pill.dashboard.hovered
        property bool expanded: rightHoverArea.containsMouse || pill.expanded && pill.selectedApplet === "dashboard"

        z: 1
        clip: true
        implicitWidth: size
        visible: opacity > 0
        radius: implicitHeight / 2
        color: Config.colors.background
        implicitHeight: rightLay.implicitHeight
        opacity: !root.hidden || unhide || pill.unhide ? 1 : 0

        anchors.top: parent.top
        anchors.topMargin: root.margins
        anchors.leftMargin: pill.spacing
        anchors.left: root.hidden && !pill.unhide ? notificationLay.right : pill.right

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on size {
            NumberAnimation {
               	duration: 800
                easing.type: Easing.OutElastic
                easing.period: 0.8
                easing.amplitude: 1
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

            hoverEnabled: true
            anchors.fill: parent
        }

        ColumnLayout {
            id: rightLay

            spacing: 0
            width: parent.width

            Icon {
                icon: Volume.outputMuted ? "volume-off" : Volume.outputVolume < 0.1 ? "volume-low" : Volume.outputVolume < 0.5 ? "volume-medium" : "volume-high"
                foregroundColor: Color.changeOpacity(Volume.outputMuted ? Config.colors.secondary : Config.colors.primary, right.big || right.expanded || rightCircularScale.wavesAmplitude > 0 ? 1 : 0.5)

                implicitHeight: width
                scale: right.expanded ? 0.65 : right.big ? 0.60 : 0.6

                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: (right.size - width) / 2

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

                WavyCircularScale {
                    id: rightCircularScale

                    size: parent.width - 2
                    opacity: right.expanded ? 0 : 1

                    emptySpace: 0.15
                    acceptsInput: false
                    progress: Volume.outputVolume
                    thickness: wavesAmplitude >= 1 ? (right.big ? 4 : 3) : (right.big ? 5 : 4)

                    wavesAmplitude: 0
                    wavesFrequency: 9
                    wavesPhaseSpeed: 2
                    wavy: wavesAmplitude > 0

                    handleMargin: 0
                    handleThickness: 0
                    handleLength: right.big ? 12 : 10
                    // handleThickness: right.big ? 3.5 : 3
                    troughColor: Config.colors.secondary_container

                    anchors.centerIn: parent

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
                    Behavior on thickness {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }

                    onProgressChanged: {
                        wavesAmplitude = 1.2;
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
            }

            FatProgress {
                id: rightVolumeScale

                vertical: true
                troughThickness: 10
                size: right.expanded ? 200 : 0
                progress: Volume.outputVolume || 0
                troughColor: Config.colors.secondary_container
                highlightThickness: right.implicitWidth - right.margins * 2

                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: right.expanded ? right.margins : 0

                Behavior on implicitHeight {
                    NumberAnimation {
                       	duration: 600
                        easing.type: Easing.OutElastic
                        easing.period: 1.3
                        easing.amplitude: 0.7
                    }
                }
                Behavior on Layout.bottomMargin {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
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
                collapse: root.hidden || Config.notificationsVerbosity < 2 || modelData.urgency === 0 || Config.appsCollapsedNotification.indexOf(modelData.appName) > -1
                // collapse: modelData.urgency !== 2 && (root.hidden || Config.notificationsVerbosity < 2 || modelData.urgency === 0 || Config.appsCollapsedNotification.indexOf(modelData.appName) > -1)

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
