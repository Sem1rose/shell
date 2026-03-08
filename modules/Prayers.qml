import Quickshell
import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Rectangle {
    id: root

    property real margins: 6
    property real smallRadius: 25
    property bool canShow: PrayerTimes.currentPrayerDeltaTime !== ""

    color: "transparent"
    implicitWidth: parent.width
    bottomLeftRadius: smallRadius
    bottomRightRadius: smallRadius
    implicitHeight: mainLay.implicitHeight + margins * 2

    Connections {
        target: PrayerTimes

        function onReady() {
            prayerTimesRepeater.model = Qt.binding(() => {return Object.keys(PrayerTimes.times);})
        }
    }

    Rectangle {
        implicitWidth: parent.implicitWidth
        implicitHeight: root.implicitHeight - 10
        radius: root.radius
        color: Config.colors.primary
    }
    Rectangle {
        implicitWidth: parent.implicitWidth
        implicitHeight: timesContainer.implicitHeight + root.margins * 2
        y: timesContainer.y
        radius: root.smallRadius
        color: Config.colors.surface_container_high
    }

    ColumnLayout {
        id: mainLay

        x: root.margins
        y: root.margins
        spacing: root.margins
        width: parent.width - root.margins * 2

        Text {
            id: hijriDateText

            text: PrayerTimes.hijriDate

            font.pixelSize: 20
            font.weight: 900
            font.family: "Lexend"
            color: Config.colors.on_primary

            Layout.alignment: Qt.AlignHCenter
        }

        Item {
            id: timesContainer

            Layout.fillWidth: true
            implicitHeight: flexLay.implicitHeight
            // radius: root.radius - root.margins / 2
            // color: Config.colors.background

            FlexboxLayout {
                id: flexLay

                justifyContent: FlexboxLayout.JustifySpaceBetween

                width: parent.width
                // width: parent.width - timesContainer.margins * 2
                // x: timesContainer.margins
                // y: timesContainer.margins

                Repeater {
                    id: prayerTimesRepeater

                    model: Object.keys(PrayerTimes.times)

                    delegate: Rectangle {
                        id: del

                        required property var modelData
                        property bool selected: modelData === PrayerTimes.currentPrayer
                        property real margins: 6

                        color: selected? Config.colors.primary : Config.colors.background//surface_container_high
                        radius: root.smallRadius - root.margins
                        implicitWidth: delLay.implicitWidth + 2 * margins
                        implicitHeight: delLay.implicitHeight + 2 * margins

                        ColumnLayout {
                            id: delLay

                            spacing: 0
                            x: del.margins
                            y: del.margins

                            Rectangle {
                                implicitHeight: radius * 2
                                implicitWidth: Math.max(prayerNameText.implicitWidth + 2 * 7, 60)
                                radius: del.topLeftRadius - del.margins
                                color: del.selected ? Config.colors.shadow : Config.colors.surface_container_high

                                Text {
                                    id: prayerNameText
                                    text: del.modelData

                                    anchors.centerIn: parent
                                    font.pixelSize: 12
                                    font.weight: 900
                                    font.family: "Lexend"
                                    color: del.selected ? Config.colors.primary : Config.colors.on_secondary_container
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.topMargin: 5
                                implicitHeight: prayerTimeText.implicitHeight

                                Text {
                                    id: prayerTimeText
                                    text: Qt.formatTime(PrayerTimes.times[del.modelData], "hh:mm")

                                    anchors.centerIn: parent
                                    font.pixelSize: 17
                                    font.weight: 900
                                    font.family: "Lexend"
                                    color: del.selected? Config.colors.on_primary : Config.colors.secondary
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                implicitHeight: prayerTimeText.implicitHeight

                                Text {
                                    id: prayerDeltaTimeText
                                    text: del.selected? PrayerTimes.currentPrayerDeltaTime : ""

                                    anchors.centerIn: parent
                                    font.pixelSize: 12
                                    font.weight: 900
                                    font.family: "Lexend"
                                    color: Config.colors.on_primary
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
