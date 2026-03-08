pragma Singleton

import Quickshell
import Quickshell.Io

import QtQuick

import qs.services
import qs.widgets

Singleton {
    id: root

    property var hijriDate: ""
    property var currentPrayer
    property var currentPrayerDeltaTime
    property var times: ({})
    property var prayerReminderDelta: ({
        "Fajr": 7,
        "Dhuhr": 10,
        "Asr": 10,
        "Maghrib": 11,
        "Isha": 10
    })

    property bool _ready: false
    signal ready();
    signal prayerTimeNow(prayer: var);
    signal prayerReminderNow(prayer: var, reminderTime: var);

    onPrayerTimeNow: prayer => {
        NotificationService.createNotification({
            "summary": prayer + " prayer is now!",
            "hints": {
                "qs-icon": "prayer"
            }
        })
    }
    onPrayerReminderNow: (prayer, reminderTime) => {
        NotificationService.createNotification({
            "urgency": 2,
            "expireTimeout": 60,
            "summary": prayer + " prayer",
            "body": reminderTime + " minutes has passed!",
            "hints": {
                "qs-icon": "prayer"
            }
        })
    }

    function recacheTimings() {
        api.url = `https://api.aladhan.com/v1/calendar/${Time.format("yyyy")}/${Time.format("M")}`;
        api.doPoll();
    }
    function readCachedTimings(text) {
        const data = JSON.parse(text);

        if (data[0].date.gregorian.month.number != Time.format("M")) {
            recacheTimings();

            return;
        }

        for (var day = parseInt(Time.format("d")) - 1; day >= 0; day--) {
            if (data.length <= day) {
                console.warn("unable to fetch cached prayer times for day", day, ", falling back to the previous day...")

                continue
            }

            for (var x of ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"])
                root.times[x] = Date.fromLocaleTimeString(Qt.locale(), data[day].timings[x].substring(0, 5), "hh:mm")

            hijriDate = `${data[day].date.hijri.day} ${data[day].date.hijri.month.ar} ${data[day].date.hijri.year}`

            break;
        }

        update();
    }
    function update() {
        if (Object.keys(times).length < 5) {
            console.warn("prayer times incomplete, updating...")
            readCachedTimings(cachedTimes.text())

            return;
        }

        var currentPrayerIndex = 0
        while (currentPrayerIndex < Object.values(times).length && Time.now > Object.values(times)[currentPrayerIndex]) currentPrayerIndex ++;
        currentPrayer = Object.keys(times)[Math.max(0, currentPrayerIndex - 1)]

        updateDelta();
        if (!_ready) {
            _ready = true
            ready();
        }
    }
    function updateDelta() {
        const currentPrayerIndex = Object.keys(times).indexOf(currentPrayer);
        var deltaMinutes = null;
        if (currentPrayerIndex == 4 && Time.now > times[currentPrayer]) {
            if (Time.now - times[currentPrayer] <= 1000 * 60 * 30)
                deltaMinutes = (Time.now - times[currentPrayer]) / 60000
        } else if (0 > Time.now - times[currentPrayer] && Time.now - times[currentPrayer] >= -1 * 1000 * 60 * 30)
            deltaMinutes = (Time.now - times[currentPrayer]) / 60000
        else if (Time.now - times[Object.keys(times)[currentPrayerIndex + 1]] >= -1 * 1000 * 60 * 30) {
            currentPrayer = Object.keys(times)[currentPrayerIndex + 1];
            deltaMinutes = (Time.now - times[currentPrayer]) / 60000
        } else if (Time.now - times[currentPrayer] > 0 && Time.now - times[currentPrayer] <= 1000 * 60 * 30)
            deltaMinutes = (Time.now - times[currentPrayer]) / 60000

        if (deltaMinutes === null)
            currentPrayerDeltaTime = ""
        else if (deltaMinutes === 0) {
            currentPrayerDeltaTime = "now"
            prayerTimeNow(currentPrayer);
        } else {
            currentPrayerDeltaTime = `${deltaMinutes >= 0 ? "+" : "-"}${Math.round(Math.abs(deltaMinutes))}m`

            if (deltaMinutes > 0)
                if (deltaMinutes === prayerReminderDelta[currentPrayer])
                    prayerReminderNow(currentPrayer, prayerReminderDelta[currentPrayer])
        }
    }

    Connections {
        target: Time

        function onDateChanged() {
            root.readCachedTimings(cachedTimes.text());
        }
        function onTimeChanged() {
            root.updateDelta();
        }
    }

    Api {
        id: api

        query: {
            "latitude": Config.superSecretStuff.latitude,
            "longitude": Config.superSecretStuff.longitude,
            "method": Config.superSecretStuff.method,
            "calendarMethod": Config.superSecretStuff.calendarMethod,
            "adjustment": Config.superSecretStuff.adjustment
        }

        onPolled: output => {
            const parsed = JSON.parse(output)
            if (parsed.code !== 200 || parsed.status !== "OK") {
                console.log("Error while polling aladhan api:", parsed.code, parsed.status, parsed.data)

                doPollDelayed(1000)

                return;
            }

            cachedTimes.setText(JSON.stringify(parsed.data))
            root.readCachedTimings(JSON.stringify(parsed.data))
        }
    }

    FileView {
        id: cachedTimes

        path: Qt.resolvedUrl("../data/prayer-times-cache")
        preload: true
        printErrors: false
        onFileChanged: reload()

        onLoaded: {
            root.readCachedTimings(text());
        }
        onLoadFailed: error => {
            if (FileViewError.toString(error) !== "Success") {
                console.warn("Unable to open the prayer times cache:", FileViewError.toString(error))

                Quickshell.execDetached(['sh', '-c', `echo "" > ${path.substring(7)}`])

                root.recacheTimings();
            }
        }
        onSaveFailed: error => {
            if (FileViewError.toString(error) !== "Success") {
                console.warn("Unable to save the prayer times cache:", FileViewError.toString(error))
            }
        }
    }
}
