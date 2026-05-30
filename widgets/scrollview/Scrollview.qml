import Quickshell.Widgets

import QtQuick


ClippingRectangle {
    id: root

    default property Item child
    property bool addScrollBar: flickable.contentHeight > height
    property real vOvershoot: Math.abs(flickable.verticalOvershoot)

    property alias contentY: flickable.contentY
    property alias atYBeginning: flickable.atYBeginning
    property alias atYEnd: flickable.atYEnd
    property alias contentHeight: flickable.contentHeight

    clip: true

    function returnToBounds() {
        flickable.returnToBounds();
    }

    Component.onCompleted: {
        child.parent = flickable.contentItem
    }

    Flickable {
        id: flickable

        width: parent.width
        height: parent.height
        contentHeight: root.child.height
        contentWidth: implicitWidth
        acceptedButtons: Qt.NoButton
        boundsMovement: Flickable.StopAtBounds
        boundsBehavior: Flickable.DragAndOvershootBounds

        transform: Scale {
            origin.x: 0
            origin.y: flickable.atYBeginning? 0 : flickable.height

            yScale: Math.exp(root.vOvershoot / 1500)
        }
        rebound: Transition {
            SequentialAnimation {
                NumberAnimation {
                    target: root
                    property: "vOvershoot"
                    to: 0
                    duration: 600
                    easing.type: Easing.OutElastic
                    easing.period: 0.5
                    easing.amplitude: 2
                }
                ScriptAction {
                    script: {root.vOvershoot = Qt.binding(() => {return Math.abs(flickable.verticalOvershoot)})}
                }
            }
        }
    }
}
