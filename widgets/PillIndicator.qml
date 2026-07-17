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

Rectangle {
    id: root

    required property real volume
    required property bool muted
    required property bool pillUnhide
    required property real rootMargins
    required property var pillSelectedApplet
    required property bool pillDashboardHovered
    required property var updateVolume
    required property var updateMuted
    property real wheelMultiplier: 1.0

    property alias icon: ifon.icon

    property real margins: expanded? 8 : 6;
    property bool unhide: false
    property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2
    property bool big: mouseArea.containsMouse || pillSelectedApplet !== "dashboard" || pillDashboardHovered
    property bool expanded: pill.expanded && pillSelectedApplet === "dashboard"

    z: 1
    clip: true
    implicitWidth: size
    visible: opacity > 0
    radius: implicitWidth / 2
    color: Config.colors.background
    implicitHeight: lay.implicitHeight
    opacity: !Config.pillHidden || unhide || pillUnhide ? 1 : 0

    anchors.top: parent.top
    anchors.topMargin: rootMargins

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
            hideTimer.stop();
        else
            hideTimer.restart();
    }

    Timer {
        id: hideTimer

        interval: 1500

        onTriggered: {
            root.unhide = false;

            if (!mouseArea.containsMouse)
                circularScale.wavesAmplitude = 0;
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onWheel: wheel => {
            root.updateVolume(Math.max(0, Math.min(1, root.volume + wheel.angleDelta.y / 4000 * root.wheelMultiplier)));

            wheel.accepted = true;
        }
        onClicked: {
            root.updateMuted(!root.muted);
        }
        // onContainsMouseChanged: {
        //     if (containsMouse)
        //         circularScale.wavesAmplitude = 1.2;
        //     else
        //         circularScale.wavesAmplitude = 0;
        // }
    }

    ColumnLayout {
        id: lay

        spacing: 0
        width: parent.width

        Icon {
            id: ifon

            foregroundColor: Color.changeOpacity(root.muted ? Config.colors.secondary : Config.colors.primary, root.big || root.expanded || circularScale.wavesAmplitude > 0 ? 1 : 0.5)
            implicitHeight: width
            scale: root.expanded ? 0.65 : 0.6

            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: (root.size - width) / 2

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
                id: circularScale

                size: parent.width - 2
                opacity: root.expanded || mouseArea.containsMouse ? 0 : 1

                emptySpace: 0.15
                acceptsInput: false
                progress: root.volume || 0
                thickness: wavesAmplitude >= 1 ? (root.big ? 4 : 3) : (root.big ? 5 : 4)

                wavesAmplitude: 0
                wavesFrequency: 9
                wavesPhaseSpeed: 2
                wavy: wavesAmplitude > 0

                handleMargin: 0
                handleThickness: 0
                handleLength: root.big ? 12 : 10
                // handleThickness: root.big ? 3.5 : 3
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

                    root.unhide = true;
                    hideTimer.restart();
                }
            }
        }

        FatProgress {
            id: volumeScale
            visible: implicitHeight > 0

            vertical: true
            troughThickness: 10
            size: root.expanded? 200 : mouseArea.containsMouse ? 150 : 0
            progress: root.volume || 0
            troughColor: Config.colors.secondary_container
            highlightThickness: root.implicitWidth - root.margins * 2

            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: size > 0? root.margins : 0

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
            onValueChanged: volume => {
                const newVal = parseInt(volume * 30) / 30;

                if (Math.abs(lastVal - newVal) >= 0.0001) {
                    lastVal = newVal;

                    if (!interacting)
                        progress = newVal;

                    root.updateVolume(newVal);
                }
            }

            Connections {
                target: root
                function onVolumeChanged() {
                    if (!volumeScale.interacting)
                        volumeScale.progress = volume;
                }
            }
        }
    }
}
