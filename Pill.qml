import Quickshell
import QtQuick
import Quickshell.Wayland

PanelWindow {
    id: root

    property int margins: 5

    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
    }
    WlrLayershell.layer: WlrLayer.Overlay

    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: mainContainer.expanded? full : mainContainer

        Region {
            item: mainContainer.hidden? null : left
        }
        Region {
            item: mainContainer.hidden? null : right
        }
    }

    MouseArea {
        id: full
        enabled: mainContainer.expanded

        anchors.fill: parent
        onClicked: {
            mainContainer.unexpand();
        }
    }

    color: "transparent"

    Item {
        id: mainContainer

        property real spacing: expanded? 8 : 5
        property bool expanded: dashboard.expanded
        property bool hidden: false

        opacity: hidden? 0 : 1
        visible: opacity > 0

        y: root.margins
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.implicitWidth
        height: pill.implicitHeight

        function hide() {
            hidden = true;
            unexpand();
        }
        function unhide() {
            hidden = false;
        }
        function toggleHide() {
            hidden = !hidden;
            unexpand();
        }
        function unexpand() {
            dashboard.unexpand()
        }

        Behavior on opacity {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }
        Behavior on spacing {
            NumberAnimation {
               	duration: 200
               	easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            id: left

            property bool expanded: leftHoverArea.containsMouse || mainContainer.expanded
            property real margins: 3
            property real size: expanded? 60 : 20 + 10 * 2

            implicitWidth: size
            implicitHeight: size + leftVolumeScale.height + (expanded? margins + 8 : 0)

            clip : true
            color: "black"
            radius: implicitHeight / 2

            anchors.right: pill.left
            anchors.rightMargin: mainContainer.spacing

            Behavior on size {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutCubic
                }
            }

            MouseArea {
                id: leftHoverArea

                anchors.fill: parent
                hoverEnabled: true
            }

            WavyCircularScale {
                id: leftCircularScale

                size: parent.implicitWidth
                opacity: left.expanded? 0 : 1
                visible: opacity > 0

                progress: Volume.inputVolume
                acceptsInput: false
                wavy: false
                thickness: 4.5
                handleLength: 0
                handleThickness: 5.5
                handleMargin: 2
                emptySpace: 0.2

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top

                Behavior on opacity {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
            }

            Rectangle {
                implicitWidth: left.expanded? 40 : 20
                implicitHeight: implicitWidth

                radius: implicitHeight / 2
                color: Volume.inputMuted? "red": "green"

                anchors.centerIn: leftCircularScale

                Behavior on implicitWidth {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Volume.inputMuted = !Volume.inputMuted
                    }
                }
            }

            FatProgress {
                id: leftVolumeScale

                progress: Volume.inputVolume || 0
                size: left.expanded? 200 : 0
                highlightThickness: parent.implicitWidth - 16
                troughThickness: 10
                vertical: true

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
                            progress.progress = newVal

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

            Rectangle {
                id: pillContainer

                color: "black"

                implicitHeight: dashboard.implicitHeight
                implicitWidth: dashboard.implicitWidth

                topLeftRadius: dashboard.topLeftRadius
                topRightRadius: dashboard.topRightRadius
                bottomLeftRadius: dashboard.bottomLeftRadius
                bottomRightRadius: dashboard.bottomRightRadius

                Dashboard {
                    id: dashboard
                    anchors.fill: parent
                }
            }
        }

        Rectangle {
            id: right

            clip : true

            property bool expanded: rightHoverArea.containsMouse || mainContainer.expanded
            property real margins: 3
            property real size: expanded? 60 : 20 + 10 * 2

            implicitWidth: size
            implicitHeight: size + rightVolumeScale.height + (expanded? margins + 8 : 0)

            color: "black"
            radius: implicitHeight / 2

            anchors.left: pill.right
            anchors.leftMargin: mainContainer.spacing

            Behavior on size {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutCubic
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
                opacity: right.expanded? 0 : 1
                visible: opacity > 0

                progress: Volume.outputVolume
                acceptsInput: false
                wavy: false
                thickness: 4.5
                handleLength: 0
                handleThickness: 5.5
                handleMargin: 2
                emptySpace: 0.2

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top

                Behavior on opacity {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
            }

            Rectangle {
                implicitWidth: right.expanded? 40 : 20
                implicitHeight: implicitWidth

                radius: implicitHeight / 2
                color: Volume.outputMuted? "red": "green"

                anchors.centerIn: rightCircularScale

                Behavior on implicitWidth {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Volume.outputMuted = !Volume.outputMuted
                    }
                }
            }

            FatProgress {
                id: rightVolumeScale

                progress: Volume.outputVolume || 0
                size: right.expanded? 200 : 0
                highlightThickness: parent.implicitWidth - 16
                troughThickness: 10
                vertical: true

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
                            progress.progress = newVal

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
