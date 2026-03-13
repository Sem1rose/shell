import QtQuick
import QtQuick.Layouts

import qs.services
import "../helpers/color.js" as Color

Rectangle {
    id: root

    property real margins: 8
    property real selectedIndex: Config.notificationsVerbosity

    color: Config.colors.surface_container
    topRightRadius: (repeater.itemAt(2)?._radius + margins) || height / 2
    bottomRightRadius: (repeater.itemAt(2)?._radius + margins) || height / 2
    topLeftRadius: (repeater.itemAt(0)?._radius + margins) || height / 2
    bottomLeftRadius: (repeater.itemAt(0)?._radius + margins) || height / 2

    Layout.fillWidth: true
    Layout.horizontalStretchFactor: 2
    Layout.preferredWidth: Layout.horizontalStretchFactor

    Rectangle {
        id: selection

        property real _selectedIndex: root.selectedIndex

        y: root.margins
        height: mainLay.height
        width: height
        radius: repeater.itemAt(root.selectedIndex)?._radius || height / 3
        x: root.margins + _selectedIndex * (mainLay.height + mainLay.spacing)
        color: repeater.itemAt(root.selectedIndex)?.hovered ? Color.modifyColor(Config.colors.primary, -0.05, -0.05, null) : Config.colors.primary

        Behavior on radius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        Behavior on _selectedIndex {
            NumberAnimation {
               	duration: 500
                easing.type: Easing.OutElastic
                easing.period: 0.8
                easing.amplitude: 0.7
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    RowLayout {
        id: mainLay

        width: parent.width - root.margins * 2
        height: parent.height - root.margins * 2
        spacing: (width - 3 * height) / 2

        x: root.margins
        y: root.margins

        Repeater {
            id: repeater

            model: ["notification-important", "notification-paused", "notification-on"]

            Icon {
                required property var modelData
                required property int index

                property bool selected: index === root.selectedIndex
                property alias hovered: mouseArea.containsMouse
                property real _radius: selected ? (hovered ? implicitHeight / 3 + 3 : implicitHeight / 3) : (hovered ? implicitHeight / 2 - 3 : implicitHeight / 2)

                scale: 0.6
                icon: modelData
                radius: _radius
                implicitHeight: mainLay.height
                implicitWidth: implicitHeight
                foregroundColor: selected ? Config.colors.on_primary : (hovered ? Config.colors.on_secondary_container : Config.colors.secondary)
                backgroundColor: !selected && hovered ? Config.colors.surface_container_high : Color.changeOpacity(Config.colors.surface_container_high, 0)

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on foregroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on backgroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: mouseArea

                    enabled: root.enabled
                    hoverEnabled: root.enabled

                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        Config.notificationsVerbosity = parent.index
                    }
                }
            }
        }
    }
}
