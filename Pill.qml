import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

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
            item: mainContainer.hidden && !left.unhide? null : left
        }
        Region {
            item: mainContainer.hidden && !right.unhide? null : right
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
        property bool expanded: stackLayout.selectedIndex > 0 || dashboard.expanded
        property bool hidden: false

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
            if (stackLayout.selectedIndex == 0)
                dashboard.unexpand()
            else
                stackLayout.selectedIndex = 0
        }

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
            property bool big: stackLayout.selectedIndex > 0 || dashboard.hovored
            property real margins: 3
            property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2

            property bool unhide: false
            opacity: mainContainer.hidden && !unhide? 0 : 1
            visible: opacity > 0
            clip : true
            color: "black"
            radius: implicitHeight / 2

            implicitWidth: size
            implicitHeight: size + leftVolumeScale.height + (expanded? margins + 8 : 0)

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
                thickness: left.big ? 5 : 4.5
                handleLength: 0
                handleThickness: thickness + 1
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
                implicitWidth: left.expanded? 40 : left.big? 30 : 20
                implicitHeight: implicitWidth

                radius: implicitHeight / 2
                color: Volume.inputMuted? "red": "green"

                anchors.centerIn: leftCircularScale

                Behavior on implicitWidth {
                    NumberAnimation {
                       	duration: 400
                       	easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Volume.inputMuted = !Volume.inputMuted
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

            opacity: mainContainer.hidden? 0 : 1
            visible: opacity > 0
            Behavior on opacity {
                NumberAnimation {
                   	duration: 200
                   	easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: pillContainer

                color: "black"

                implicitHeight: stackLayout.implicitHeight
                implicitWidth: stackLayout.implicitWidth

                topLeftRadius: stackLayout.children[stackLayout.selectedIndex].topLeftRadius
                topRightRadius: stackLayout.children[stackLayout.selectedIndex].topRightRadius
                bottomLeftRadius: stackLayout.children[stackLayout.selectedIndex].bottomLeftRadius
                bottomRightRadius: stackLayout.children[stackLayout.selectedIndex].bottomRightRadius

                Behavior on topLeftRadius {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
                Behavior on topRightRadius {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
                Behavior on bottomLeftRadius {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }
                Behavior on bottomRightRadius {
                    NumberAnimation {
                       	duration: 200
                       	easing.type: Easing.OutQuad
                    }
                }

                Stack {
                    id: stackLayout
                    selectedIndex: 1

                    // Timer {
                    //     interval: 1000
                    //     running: true
                    //     repeat: true

                    //     property int zby: 1

                    //     onTriggered: {
                    //         stackLayout.selectedIndex += zby
                    //         if (stackLayout.selectedIndex >= stackLayout.children.length || stackLayout.selectedIndex < 0) {
                    //             zby *= -1
                    //             stackLayout.selectedIndex += 2 * zby
                    //         }
                    //     }
                    // }

                    children: [
                        Dashboard {
                            id: dashboard
                        },
                        Powermenu {
                            id: powermenu

                            onCloseApplet: {
                                stackLayout.selectedIndex = 0
                            }
                        }
                    ]
                }
            }
        }

        Rectangle {
            id: right

            property bool expanded: rightHoverArea.containsMouse || mainContainer.expanded && stackLayout.selectedIndex === 0
            property bool big: stackLayout.selectedIndex > 0 || dashboard.hovored
            property real margins: 3
            property real size: expanded ? 60 : big ? 50 : 20 + 10 * 2

            property bool unhide: false
            opacity: mainContainer.hidden && !unhide? 0 : 1
            visible: opacity > 0
            clip : true
            color: "black"
            radius: implicitHeight / 2

            implicitWidth: size
            implicitHeight: size + rightVolumeScale.height + (expanded? margins + 8 : 0)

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
                thickness: right.big ? 5 : 4.5
                handleLength: 0
                handleThickness: thickness + 1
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
                implicitWidth: right.expanded ? 40 : right.big ? 30 : 20
                implicitHeight: implicitWidth

                radius: implicitHeight / 2
                color: Volume.outputMuted? "red": "green"

                anchors.centerIn: rightCircularScale

                Behavior on implicitWidth {
                    NumberAnimation {
                       	duration: 400
                       	easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Volume.outputMuted = !Volume.outputMuted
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
