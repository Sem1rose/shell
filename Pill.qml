import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import QtQuick

import qs.services
import qs.widgets
import qs.widgets.progress

PanelWindow {
    id: root

    property int margins: 5

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: stackLayout.selectedIndex !== 0 || mainContainer.expanded ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: mainContainer.expanded ? full : mainContainer

        Region {
            item: mainContainer.hidden && !left.unhide ? null : left
        }
        Region {
            item: mainContainer.hidden && !right.unhide ? null : right
        }
    }

    IpcHandler {
        target: "pill"

        function dashboard(): void {
            stackLayout.selectedIndex = 0;
            dashboard.toggleExpanded(false);
        }
        function powerMenu(): void {
            stackLayout.selectedIndex = 1;
        }
        function incVolume(): void {
            Volume.outputVolume = Math.min(1, Volume.outputVolume + 0.05);
        }
        function decVolume(): void {
            Volume.outputVolume = Math.max(0, Volume.outputVolume - 0.05);
        }
        function toggleVolumeMute(): void {
            Volume.outputMuted = !Volume.outputMuted;
        }
    }

    function hide() {
        mainContainer.hidden = true;
        unexpand();
    }
    function unhide() {
        mainContainer.hidden = false;
    }
    function toggleHide() {
        mainContainer.hidden = !mainContainer.hidden;
        unexpand();
    }
    function unexpand() {
        if (stackLayout.selectedIndex == 0)
            dashboard.unexpand();
        else
            stackLayout.selectedIndex = 0;
    }

    MouseArea {
        id: full
        enabled: mainContainer.expanded

        anchors.fill: parent
        onClicked: {
            root.unexpand();
        }
    }

    Item {
        id: mainContainer

        property real spacing: expanded ? 8 : 5
        property bool expanded: stackLayout.selectedIndex > 0 || dashboard.expanded
        property bool hidden: false

        y: root.margins
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.implicitWidth
        height: pill.implicitHeight

        Behavior on spacing {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        // Timer {
        //     interval: 1000
        //     running: true
        //     repeat: true

        //     onTriggered: {
        //         mainContainer.hidden = !mainContainer.hidden
        //     }
        // }

        Rectangle {
            id: left

            property bool expanded: leftHoverArea.containsMouse || mainContainer.expanded && stackLayout.selectedIndex === 0
            property bool big: stackLayout.selectedIndex > 0 || dashboard.hovered
            property real margins: 3
            property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
            property bool unhide: false

            clip: true
            visible: opacity > 0
            radius: implicitHeight / 2
            color: Config.colors.background
            opacity: mainContainer.hidden && !unhide ? 0 : 1

            implicitWidth: size
            implicitHeight: size + leftVolumeScale.height + (expanded ? margins + 8 : 0)

            anchors.right: pill.left
            anchors.rightMargin: mainContainer.spacing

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
                    leftHideTimer.stop();
                else
                    leftHideTimer.restart();
            }
            Timer {
                id: leftHideTimer

                interval: 1500

                onTriggered: {
                    left.unhide = false
                }
            }

            MouseArea {
                id: leftHoverArea

                anchors.fill: parent
                hoverEnabled: true
            }

            WavyCircularScale {
                id: leftCircularScale

                visible: opacity > 0
                size: parent.implicitWidth
                opacity: left.expanded ? 0 : 1

                handleLength: 0
                handleMargin: 2
                emptySpace: 0.2
                wavesAmplitude: 0
                wavesFrequency: 10
                wavesPhaseSpeed: 2
                acceptsInput: false
                wavy: wavesAmplitude > 0
                thickness: left.big ? 5 : 4
                progress: Volume.inputVolume
                handleThickness: thickness + 1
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
                    wavesAmplitude = 1
                    leftCircularScaleTimer.restart();

                    left.unhide = true
                    leftHideTimer.restart();
                }

                Timer {
                    id: leftCircularScaleTimer

                    interval: 1500

                    onTriggered: {
                        leftCircularScale.wavesAmplitude = 0
                    }
                }
            }

            SvgIcon {
                iconName: Volume.inputMuted ? "mic-off-rounded" : Volume.inputVolume < 0.3 ? "mic-outline-rounded" : "mic-rounded"
                fillColor: Volume.inputMuted ? Config.colors.secondary : Config.colors.primary
                strokeWidth: 0
                opacity: left.big || left.expanded || leftCircularScale.wavesAmplitude > 0 ? 1 : 0.5

                x: (left.size - width) / 2
                y: (left.size - height) / 2
                width: left.expanded || left.big ? 33 : 23
                height: width

                Behavior on width {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
                Behavior on fillColor {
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
                anchors.topMargin: parent.margins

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

        Item {
            id: pill

            implicitHeight: pillContainer.implicitHeight
            implicitWidth: pillContainer.implicitWidth

            opacity: mainContainer.hidden ? 0 : 1
            visible: opacity > 0
            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: pillContainer

                color: Config.colors.background

                implicitHeight: stackLayout.implicitHeight
                implicitWidth: stackLayout.implicitWidth

                topLeftRadius: stackLayout.children[stackLayout.selectedIndex].topLeftRadius
                topRightRadius: stackLayout.children[stackLayout.selectedIndex].topRightRadius
                bottomLeftRadius: stackLayout.children[stackLayout.selectedIndex].bottomLeftRadius
                bottomRightRadius: stackLayout.children[stackLayout.selectedIndex].bottomRightRadius

                Behavior on topLeftRadius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on topRightRadius {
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
                Behavior on bottomRightRadius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                Stack {
                    id: stackLayout

                    onSelectedItemChanged: (last, current) => {
                        children[last].hide();
                        children[current].show();
                    }

                    // Timer {
                    //     interval: 2000
                    //     running: true
                    //     repeat: true

                    //     property int zby: 1

                    //     onTriggered: {
                    //         var x = stackLayout.selectedIndex;
                    //         x += zby
                    //         if (x >= stackLayout.children.length || x < 0) {
                    //             zby *= -1
                    //             x += 2 * zby
                    //         }

                    //         stackLayout.selectedIndex = x;
                    //     }
                    // }

                    children: [
                        Dashboard {
                            id: dashboard
                        },
                        Powermenu {
                            id: powermenu

                            onClose: {
                                stackLayout.selectedIndex = 0;
                            }
                        }
                    ]
                }
            }
        }

        Rectangle {
            id: right

            property bool expanded: rightHoverArea.containsMouse || mainContainer.expanded && stackLayout.selectedIndex === 0
            property bool big: stackLayout.selectedIndex > 0 || dashboard.hovered
            property real margins: 3
            property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
            property bool unhide: false

            clip: true
            visible: opacity > 0
            radius: implicitHeight / 2
            color: Config.colors.background
            opacity: mainContainer.hidden && !unhide ? 0 : 1

            implicitWidth: size
            implicitHeight: size + rightVolumeScale.height + (expanded ? margins + 8 : 0)

            anchors.left: pill.right
            anchors.leftMargin: mainContainer.spacing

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
                    right.unhide = false
                }
            }

            MouseArea {
                id: rightHoverArea

                anchors.fill: parent
                hoverEnabled: true
            }

            WavyCircularScale {
                id: rightCircularScale

                visible: opacity > 0
                size: parent.implicitWidth
                opacity: right.expanded ? 0 : 1

                handleLength: 0
                handleMargin: 2
                emptySpace: 0.2
                wavesAmplitude: 0
                wavesFrequency: 10
                wavesPhaseSpeed: 2
                acceptsInput: false
                wavy: wavesAmplitude > 0
                thickness: right.big ? 5 : 4
                progress: Volume.outputVolume
                handleThickness: thickness + 1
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
                    wavesAmplitude = 1
                    rightCircularScaleTimer.restart();

                    right.unhide = true
                    rightHideTimer.restart();
                }

                Timer {
                    id: rightCircularScaleTimer

                    interval: 1600

                    onTriggered: {
                        rightCircularScale.wavesAmplitude = 0
                    }
                }
            }

            SvgIcon {
                iconName: Volume.outputMuted ? "volume-mute-outline-rounded" : Volume.outputVolume < 0.1 ? "volume-off-outline-rounded" : Volume.outputVolume < 0.5 ? "volume-down-outline-rounded" : "volume-up-outline-rounded"
                fillColor: Volume.outputMuted ? Config.colors.secondary : Config.colors.primary
                strokeWidth: 0
                opacity: right.big || right.expanded || rightCircularScale.wavesAmplitude > 0 ? 1 : 0.5

                x: (right.size - width) / 2
                y: (right.size - height) / 2
                width: left.expanded || left.big ? 33 : 23
                height: width

                Behavior on width {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }
                Behavior on fillColor {
                    ColorAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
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
                anchors.topMargin: parent.margins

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
    }
}
