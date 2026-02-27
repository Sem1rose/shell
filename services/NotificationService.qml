pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

import QtQuick
import QtQml

Singleton {
    id: root

    property var notifications: ListModel {}

    function createNotification(context) {
        class Notif {
            constructor(context) {
                this.body = context.body ?? "";
                this.summary = context.summary ?? "";
                this.appName = context.appName ?? "Quickshell";
                this.appIcon = context.appIcon ?? "dialog-information";
                this.urgency = context.urgency ?? 1;
                this.transient = context.transient ?? false;
                this.image = context.image ?? "";
                this.hints = context.hints ?? {};
                this.expireTimeout = context.expireTimeout ?? -1;
                this.hasInlineReply = false;
                this.inlineReplyPlaceholder = "";
                this.actions = [];
                this.id = -1;
                this.noWatcher = true;
                this.dismissFn = null;

                this.closed = {
                    "connect": (fn) => {
                        this.dismissFn = fn;
                    }
                };
                this.dismiss = () => {
                    if (this.dismissFn !== null)
                        this.dismissFn();
                };
                this.expire = () => {
                    if (this.dismissFn !== null)
                        this.dismissFn();
                };
            }
        }
        const notification = new Notif(context);

        var notifObject = {}
        root._populateNotifObject(notifObject, notification)
        if (root._checkSpam(notifObject.uid))
            return;
        if (!notification.transient)
            notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

        root._prepareNotifObject(notifObject, notification)
        root.notifications.insert(0, notifObject)
    }
    function dismissNotification(uid) {
        const index = _findIndexByUid(uid)
        if (index === -1) {
            console.error("Notification", uid, "not found")
            return;
        }

        notifications.remove(index)
    }

    function _findIndexByUid(uid) {
        for (var i = 0; i < notifications.count; i++)
            if (notifications.get(i).uid === uid)
                return i;

        return -1;
    }
    function _updateNotification(uid, notification) {
        const notifIndex = _findIndexByUid(uid)
        if (notifIndex < 0) return;

        var notifObject;
        if (!notification.transient) {
            notifObject = notificationHistory.popUid(uid);
            _populateNotifObject(notifObject, notification)
            notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)
        } else {
            notifObject = notifications.get(notifIndex)
            _populateNotifObject(notifObject, notification)
        }

        _prepareNotifObject(notifObject, notification)
        notifications.set(notifIndex, notifObject)
        notifications.move(notifIndex, 0, 1)
    }
    function _checkSpam(uid): bool {
        const index = _findIndexByUid(uid)
        if (index === -1)
            return false;

        console.log("spam")
        notifications.setProperty(index, "spam", notifications.get(index).spam + 1);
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
        notifObject["actions"] = notification.actions.map(x => {
            return {
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text
            }
        });

        delete notifObject["id"]
        delete notifObject["uid"]
        delete notifObject["time"]
        delete notifObject["spam"]
        delete notifObject["timeout"]
        delete notifObject["notification"]
        delete notifObject["changeWatcher"];
        delete notifObject["hints"]["sender-pid"]

        notifObject["uid"] = Qt.md5(JSON.stringify(notifObject));
        notifObject["id"] = notification.id
        notifObject["time"] = Time.format(Qt.ISODate, 2);
    }
    function _prepareNotifObject(notifObject, notification) {
        notifObject["spam"] = 1;
        notifObject["notification"] = notification;
        notifObject["actions"] = notification.actions.map(x => {
            return {
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text,
                "action": x
            }
        })
        notifObject["timeout"] = notification.expireTimeout === -1 ? (notification.urgency === NotificationUrgency.Low ? 3 : notification.urgency === NotificationUrgency.Normal ? 5 : 0) : notification.expireTimeout
        if (!notification.noWatcher)
            notifObject["changeWatcher"] = notificationChangeWatcher.createObject(null, {
                "uid": notifObject["uid"],
                "notification": notification,
            })
    }

    QtObject {
        id: notificationHistory

        property var dates: ({})

        function addNotifToDate(date, notifObject) {
            if (date in dates) {}
            else
                dates[date] = []

            var cloned = Object.assign({}, notifObject);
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
        id: notificationChangeWatcher

        Connections {
            property var notification
            property var uid

            target: notification

            function onSummaryChanged() {
                // console.error("summaryChanged")
                root._updateNotification(uid, notification)
            }
            function onBodyChanged() {
                // console.error("bodyChanged")
                root._updateNotification(uid, notification)
            }
            function onImageChanged() {
                // console.error("imageChanged")
                root._updateNotification(uid, notification)
            }
            // function onhintsChanged() {
            //     console.error("hintsChanged")
            //     root.updateNotification(uid, notification)
            // }
            function onAppIconChanged() {
                // console.error("appIconChanged")
                root._updateNotification(uid, notification)
            }
            function onAppNameChanged() {
                // console.error("appNameChanged")
                root._updateNotification(uid, notification)
            }
            function onActionsChanged() {
                // console.error("actionsChanged")
                root._updateNotification(uid, notification)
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
            // console.log(notification.id)
            // console.log(notification.transient)
            // console.log(notification.resident)

            var notifObject = {}
            root._populateNotifObject(notifObject, notification)
            if (root._checkSpam(notifObject.uid))
                return;
            if (!(notification.lastGeneration || notification.transient))
                notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

            root._prepareNotifObject(notifObject, notification)
            // for (var hint of Object.keys(notification.hints))
            //     console.log(hint, notification.hints[hint]);
            root.notifications.insert(0, notifObject)

            notification.tracked = true;
        }
    }

    FileView {
        id: notificationHistoryFileView
        path: Qt.resolvedUrl("../data/notification-history")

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
