pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

import QtQuick
import QtQml

Singleton {
    id: root

    readonly property int maxVisibleNotifs: 3

    property list<var> backstageNotifs: []
    property var visibleNotifs: ListModel {}
    property var verbosity: Config.notificationsVerbosity

    function createNotification(context) {
        const notification = notif.createObject(null, context);

        var notifObject = ({})
        _populateNotifObject(notifObject, notification)

        if (root._checkSpam(notifObject.uid))
            return;
        if (!notification.transient)
            notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

        _prepareNotifObject(notifObject, notification)

        notifObject.notification.closed.connect(_dismissBackstage);
        // backstageNotifs.splice(0, 0, notifObject)
        backstageNotifs.push(notifObject)
        popBackstage(true);
    }
    function dismissNotification(uid) {
        var index = _findIndexByUid(uid)
        if (index < 0) {
            console.error("Notification", uid, "not found")
            return;
        }

        visibleNotifs.remove(index)
    }
    function popBackstage(allAvailable) {
        var backstageIndex = -1;
        do {
            if (backstageNotifs.length === 0) break;
            if (allAvailable && visibleNotifs.count >= maxVisibleNotifs) break;

            for (var urg = 2; urg >= (verbosity === 0 ? 2 : 0); urg--) {
                backstageIndex = backstageNotifs.findIndex(x => x.urgency === urg)
                if (backstageIndex !== -1)
                    break;
            }
            if (backstageIndex === -1)
                break;

            /* WHY DOESN"T THIS WORK!!!! */
            // const notifObject = backstageNotifs.splice(backstageIndex, 1)[0]
            /* shitass language */
            backstageNotifs.push(backstageNotifs.splice(backstageIndex, 1)[0])
            const notifObject = backstageNotifs.pop();
            notifObject.notification.closed.disconnect(root._dismissBackstage);

            // visibleNotifs.append(notifObject); // alternative: notifications appear from the bottom
            visibleNotifs.insert(0, notifObject);
            _updateNotification(notifObject.uid, notifObject.notification)
        } while (allAvailable)
    }

    function _findIndexByUid(uid) {
        for (var i = 0; i < visibleNotifs.count; i++)
            if (visibleNotifs.get(i).uid === uid)
                return i;

        return -1;
    }
    function _updateNotification(uid, notification) {
        var notifIndex = _findIndexByUid(uid)
        if (notifIndex < 0) return;

        var notifObject = ({});
        if (!notification.transient) {
            notifObject = notificationHistory.popUid(uid);
            _populateNotifObject(notifObject, notification)
            notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)
        } else {
            notifObject = Object.assign({}, visibleNotifs.get(notifIndex))
            _populateNotifObject(notifObject, notification)
        }

        _prepareNotifObject(notifObject, notification)
        visibleNotifs.set(notifIndex, notifObject)
        visibleNotifs.move(notifIndex, 0, 1)
    }
    function _dismissBackstage(notifObject) {
        var index = backstageNotifs.indexOf(notifObject)
        if (index < 0) {
            console.error("Backstage notification", notifObject.uid, "not found")
            return;
        }
        backstageNotifs.splice(index, 1)
    }
    function _checkSpam(uid): bool {
        var index = _findIndexByUid(uid)
        var backstage = false;
        if (index < 0) {
            index = backstageNotifs.findIndex(x => x.uid === uid)
            backstage = true;
            if (index < 0) return;
        }

        console.log("spam")
        if (backstage)
            backstageNotifs[index]["spam"] = (backstageNotifs[index]["spam"] ?? 0) + 1;
        else
            visibleNotifs.setProperty(index, "spam", visibleNotifs.get(index).spam + 1);

        return true;
    }
    function _populateNotifObject(notifObject, notification) {
        notifObject["body"] = notification.body
        notifObject["summary"] = notification.summary
        notifObject["appName"] = notification.appName
        notifObject["appIcon"] = notification.appIcon
        notifObject["urgency"] = notification.urgency
        notifObject["image"] = notification.image
        notifObject["inlineReply"] = { "hasInlineReply" : notification.hasInlineReply, "placeholderText": notification.inlineReplyPlaceholder}
        notifObject["hints"] = notification.hints
        notifObject["actions"] = notification.actions.filter(x => x.text.trim() !== "" || (x.hasActionIcons && x.identifier.trim() !== "")).map(x => {
            return ({
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text
            })
        });

        delete notifObject["id"]
        delete notifObject["uid"]
        delete notifObject["time"]
        delete notifObject["spam"]
        delete notifObject["timeout"]
        delete notifObject["notification"]
        delete notifObject["hints"]["sender-pid"]

        notifObject["uid"] = Qt.md5(JSON.stringify(notifObject));
        notifObject["id"] = notification.id
        notifObject["time"] = Time.format(Qt.ISODate, 2);
    }
    function _prepareNotifObject(notifObject, notification) {
        notifObject["spam"] = 1;
        notifObject["notification"] = notification;
        notifObject["actions"] = notification.actions.filter(x => x.text.trim() !== "" || (x.hasActionIcons && x.identifier.trim() !== "")).map(x => {
            return ({
                "action": x,
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text,
            })
        })
        notifObject["timeout"] = notification.expireTimeout === -1 ? (notification.urgency === NotificationUrgency.Low ? 1.5 : notification.urgency === NotificationUrgency.Normal ? 3 : 0) : notification.expireTimeout > 1000 ? notification.expireTimeout / 1000 : notification.expireTimeout
    }

    onVerbosityChanged: {
        popBackstage(true)
    }
    QtObject {
        id: notificationHistory

        property var dates: ({})

        function addNotifToDate(date, notifObject) {
            if (date in dates) {}
            else
                dates[date] = []

            var cloned = Object.assign(({}), notifObject);
            dates[date].splice(0, 0, cloned);

            notificationHistoryFileView.setText(JSON.stringify(dates));
        }
        function checkUidExists(uid): bool {
            for (var i = 0; i >= -1; i--) {
                var d = Time.now;
                d.setDate(d.getDate() + i)
                const date = Qt.formatDate(d, Qt.ISODate)
                if (date in dates)
                    if (dates[date].some(x => x.uid === uid))
                        return true
            }

            return false;
        }
        function popUid(uid): var {
            for (var i = 0; i >= -1; i--) {
                var d = Time.now;
                d.setDate(d.getDate() + i)
                const date = Qt.formatDate(d, Qt.ISODate)
                if (date in dates) {
                    const index = dates[date].findIndex(x => x.uid === uid);
                    if (index > -1) {
                        const ret = dates[date].splice(index, 1)[0];
                        notificationHistoryFileView.setText(JSON.stringify(dates));

                        return ret;
                    }
                }
            }

            return null;
        }
    }
    Component {
        id: notif

        QtObject {
            property int id: -1
            property var body: ""
            property var summary: ""
            property var appName: "Quickshell"
            property var appIcon: "dialog-information"
            property int urgency: 1
            property var image: ""
            property var hints: ({})
            property int expireTimeout: -1
            property bool hasInlineReply: false
            property var inlineReplyPlaceholder: ""
            property list<var> actions: []

            signal closed();

            function dismiss() {
                closed();
            }
            function expire() {
                closed();
            }
        }
    }

    Variants {
        model: {
            var x = []
            for (var i = 0; i < root.visibleNotifs.count; i++)
                x.push(root.visibleNotifs.get(i))

            return x;
        }

        Connections {
            required property var modelData

            target: modelData.notification

            function onSummaryChanged() {
                // console.error("summaryChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onBodyChanged() {
                // console.error("bodyChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onImageChanged() {
                // console.error("imageChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onHintsChanged() {
                // console.error("hintsChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onAppIconChanged() {
                // console.error("appIconChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onAppNameChanged() {
                // console.error("appNameChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
            function onActionsChanged() {
                // console.error("actionsChanged")
                root._updateNotification(modelData.uid, modelData.notification)
            }
        }
    }

    NotificationServer {
        id: notificationServer

        bodySupported: true
        imageSupported: true
        actionsSupported: true
        bodyMarkupSupported: true
        bodyImagesSupported: false
        actionIconsSupported: true
        inlineReplySupported: true
        bodyHyperlinksSupported: true

        onNotification: notification => {
            var notifObject = ({})
            root._populateNotifObject(notifObject, notification)

            if (root._checkSpam(notifObject.uid))
                return;
            if (!(notification.lastGeneration || notification.transient))
                notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

            root._prepareNotifObject(notifObject, notification)
            notifObject.notification.closed.connect(root._dismissBackstage);
            // root.backstageNotifs.splice(0, 0, notifObject) // alternative: newest notification shown first
            root.backstageNotifs.push(notifObject)
            root.popBackstage(true);

            notification.tracked = true;
        }
    }

    FileView {
        id: notificationHistoryFileView
        path: Qt.resolvedUrl("../data/history/notification")

        printErrors: false
        onLoaded: {
            notificationHistory.dates = JSON.parse(data())
        }
        onLoadFailed: error => {
            console.warn("Unable to read the notification history:", FileViewError.toString(error))

            Quickshell.execDetached(['sh', '-c', `echo "{}" > '${path.substring(7)}'`])
        }
    }
}
