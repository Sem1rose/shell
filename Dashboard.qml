import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperMouseArea {
    id: pillContainer

    property real pillHeight: pillItemHeight + margins * 2
    property real pillExpandedWidth: 400

    property bool payloadVisible: false
    property bool hovored: false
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
            hovored = true;
            payloadVisible = payload.hasPlayers;

            if (expanded) {
                expanded = false;
            } else {
                expanded = true;
            }
        }
    }
    onEntered: {
        hovored = true;
        payloadVisible = payload.hasPlayers;
    }
    onExited: {
        if (!expanded) {
            hovored = false;
            payloadVisible = false;
        }
    }

    width: contentContainer.width
    height: contentContainer.height

    Behavior on margins {
        // SpringAnimation {
        //     spring: 10
        //     damping: 0.8
        //     mass: 2
        // }
        NumberAnimation {
           	duration: 500
           	easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.2, 1.8, 0.5, 0.8, 1, 1]
        }
    }
    Behavior on pillItemHeight {
        // SpringAnimation {
        //     spring: 6
        //     damping: 0.4
        //     mass: 1
        // }
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuad
        }
    }
    Behavior on pillItemWidth {
        // SpringAnimation {
        //     spring: 6
        //     damping: 0.4
        //     mass: 1
        // }
        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutQuad
        }
    }

    // margins: pillContainer.payloadVisible ? 15 : 10
    // pillItemHeight: pillContainer.payloadVisible ? 24 : 20
    // pillItemWidth: pillContainer.payloadVisible ? 70 : 60

    topLeftRadius: pillContainer.pillHeight / 2
    topRightRadius: pillContainer.pillHeight / 2
    bottomLeftRadius: pillContainer.hovored ? 50 : pillContainer.pillHeight / 2
    bottomRightRadius: pillContainer.hovored ? 50 : pillContainer.pillHeight / 2

    ColumnLayout {
        id: contentContainer

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        QuickGlance {
            id: quickGlance
            Layout.fillWidth: true

            fontSize: pillContainer.hovored ? 14 : 12
            pillItemHeight: pillContainer.hovored ? 26 : 20
            pillItemWidth: pillContainer.hovored ? 70 : 60
            margins: pillContainer.hovored ? 15 : 10
        }

        Rectangle {
            clip: true
            color: "blue"
            radius: 50 - pillContainer.margins

            Layout.margins: pillContainer.payloadVisible && payload.hasPlayers ? 15 : 0
            Layout.topMargin: 0

            Layout.alignment: Qt.AlignHCenter
            visible: height > 0 || pillContainer.payloadVisible

            implicitWidth: pillContainer.payloadVisible && payload.hasPlayers ? pillContainer.pillExpandedWidth : 60 * 3 + 10 * 4
            implicitHeight: pillContainer.payloadVisible && payload.hasPlayers ? payload.implicitHeight : 0

            Behavior on Layout.margins {
                NumberAnimation {
                   	duration: 300
                   	easing.type: Easing.OutCubic
                }
            }
            Behavior on implicitWidth {
                SpringAnimation {
                    spring: 8
                    damping: 0.55
                    mass: 2
                }
            }
            Behavior on implicitHeight {
                SpringAnimation {
                    spring: 12
                    damping: 0.8
                    mass: 2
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
