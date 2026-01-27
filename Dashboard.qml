import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperMouseArea {
    id: pillContainer

    property real pillHeight: pillItemHeight + margins * 2
    property real pillExpandedWidth: 400
    property bool payloadVisible: false
    property bool expanded: false

    property alias pillItemWidth: quickGlance.pillItemWidth
    property alias margins: quickGlance.margins
    property alias pillItemHeight: quickGlance.pillItemHeight

    property real topLeftRadius
    property real bottomLeftRadius
    property real topRightRadius
    property real bottomRightRadius

    hoverEnabled: true
    onClicked: mouse => {
        if (mouse.y <= quickGlance.height) {
            if (expanded) {
                expanded = false;
            } else {
                expanded = true;
            }
        }
    }
    onEntered: {
        payloadVisible = true;
    }
    onExited: {
        if (!expanded) {
            payloadVisible = false;
        }
    }

    width: contentContainer.width
    height: contentContainer.height

    Behavior on margins {
        SpringAnimation {
            spring: 10
            damping: 0.7
            mass: 2
        }
    }
    Behavior on pillItemHeight {
        SpringAnimation {
            spring: 6
            damping: 0.4
            mass: 1
        }
    }
    Behavior on pillItemWidth {
        SpringAnimation {
            spring: 6
            damping: 0.4
            mass: 1
        }
    }

    // margins: pillContainer.payloadVisible ? 15 : 10
    // pillItemHeight: pillContainer.payloadVisible ? 24 : 20
    // pillItemWidth: pillContainer.payloadVisible ? 70 : 60

    topLeftRadius: pillContainer.pillHeight / 2
    topRightRadius: pillContainer.pillHeight / 2
    bottomLeftRadius: pillContainer.payloadVisible ? 50 : pillContainer.pillHeight / 2
    bottomRightRadius: pillContainer.payloadVisible ? 50 : pillContainer.pillHeight / 2

    ColumnLayout {
        id: contentContainer

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        QuickGlance {
            id: quickGlance
            Layout.fillWidth: true

            fontSize: pillContainer.payloadVisible ? 14 : 12
            pillItemHeight: pillContainer.payloadVisible ? 24 : 20
            pillItemWidth: pillContainer.payloadVisible ? 70 : 60
            margins: pillContainer.payloadVisible ? 15 : 10
        }

        Rectangle {
            clip: true
            color: "blue"
            radius: 50 - pillContainer.margins

            Layout.margins: 15
            Layout.topMargin: 0
            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || pillContainer.payloadVisible

            implicitWidth: pillContainer.payloadVisible && payload.hasPlayers ? pillContainer.pillExpandedWidth + 2 * margin : 0
            implicitHeight: pillContainer.payloadVisible && payload.hasPlayers ? payload.implicitHeight + margin : 0

            Behavior on implicitWidth {
                SpringAnimation {
                    spring: 8
                    damping: 0.6
                    mass: 2
                }
            }
            Behavior on implicitHeight {
                SpringAnimation {
                    spring: 10
                    damping: 0.5
                    mass: 1
                }
            }

            MediaPlayer {
                id: payload
            }
            // Column {
            //     id: payload
            //     spacing: pillContainer.margins
            //     anchors.horizontalCenter: parent.horizontalCenter // important
            //     width: parent.width

            //     WavyCircularScale {
            //         size: 100
            //         anchors.horizontalCenter: parent.horizontalCenter
            //     }
            //     WavyScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            //     FatScale {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            //     FatProgress {
            //         size: parent.width

            //         anchors.horizontalCenter: parent.horizontalCenter
            //         anchors.topMargin: pillContainer.margins
            //     }
            // }
        }
    }
}
