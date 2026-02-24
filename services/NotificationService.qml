pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

import QtQuick
import QtQml

Singleton {
    id: root

    property var notifications: ListModel {}

    function dismissNotification(uid) {
        const index = findIndexByUid(uid)
        if (index === -1) {
            console.error("Notification", uid, "not found")
            return;
        }

        notifications.remove(index)
    }
    function findIndexByUid(uid) {
        for (var i = 0; i < notifications.count; i++)
            if (notifications.get(i).uid === uid)
                return i;

        return -1;
    }
    function addNotification(notifObject, notification) {
        notifObject.notification = notification;
        notifObject.actions = notification.actions.map(x => {
            return {
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text,
                "action": x,
            }
        });
        notifObject.timeout = notification.expireTimeout === -1 ? (notification.urgency === NotificationUrgency.Low ? 3 : notification.urgency === NotificationUrgency.Normal ? 5 : 0) : notification.expireTimeout
        notifObject.spam = 1;
        // for (var hint of Object.keys(notification.hints))
        //     console.log(hint, notification.hints[hint]);

        notification.summaryChanged.connect(() => {
            // console.error("summaryChanged")
            root.updateNotification(notifObject.uid, notification)
        })
        notification.bodyChanged.connect(() => {
            // console.error("bodyChanged")
            root.updateNotification(notifObject.uid, notification)
        })
        notification.imageChanged.connect(() => {
            // console.error("imageChanged")
            root.updateNotification(notifObject.uid, notification)
        })
        // notification.hintsChanged.connect(() => {
        //     console.error("hintsChanged")
        //     root.updateNotification(notifObject.uid, notification)
        // })
        notification.appIconChanged.connect(() => {
            // console.error("appIconChanged")
            root.updateNotification(notifObject.uid, notification)
        })
        notification.appNameChanged.connect(() => {
            // console.error("appNameChanged")
            root.updateNotification(notifObject.uid, notification)
        })
        notification.actionsChanged.connect(() => {
            // console.error("actionsChanged")
            root.updateNotification(notifObject.uid, notification)
        })

        notifications.insert(0, notifObject)
    }
    function updateNotification(uid, notification) {
        var notifObject = notificationHistory.popUid(uid);

        notifObject.appName = notification.appName
        notifObject.appIcon = notification.appIcon
        notifObject.summary = notification.summary
        notifObject.body = notification.body
        notifObject.image = notification.image
        notifObject.inlineReply = { "hasInlineReply" : notification.hasInlineReply, "placeholderText": notification.inlineReplyPlaceholder}
        notifObject.hints = notification.hints
        notifObject.urgency = notification.urgency
        delete notifObject.hints["sender-pid"]
        notifObject.actions = notification.actions.map(x => {
            return {
                "icon": notification.hasActionIcons ? x.identifier : "",
                "text": x.text
            }
        })
        delete notifObject.uid
        delete notifObject.id
        delete notifObject.time

        notifObject.uid = Qt.md5(JSON.stringify(notifObject));
        notifObject.id = notification.id;
        notifObject.time = Time.format(Qt.ISODate, 2);

        notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

        var notifIndex = findIndexByUid(uid)
        notifications.set(notifIndex, {
            "spam": 1,
            "timeout": notification.expireTimeout === -1 ? (notification.urgency === NotificationUrgency.Low ? 3 : notification.urgency === NotificationUrgency.Normal ? 5 : 0) : notification.expireTimeout,
            "actions": notification.actions.map(x => {
                return {
                    "icon": notification.hasActionIcons ? x.identifier : "",
                    "text": x.text,
                    "action": x,
                }
            })
        })
        notifications.move(notifIndex, 0)
    }
    function checkSpam(uid): bool {
        const index = findIndexByUid(uid)
        if (index === -1)
            return false;

        console.log("spam")
        notifications.setProperty(index, "spam", notifications.get(index).spam + 1);
        return true;
    }

    NotificationServer {
        id: notificationServer

        bodyHyperlinksSupported: true
        bodyMarkupSupported: true
        bodyImagesSupported: false
        actionIconsSupported: true
        inlineReplySupported: true
        bodySupported: true
        imageSupported: true
        actionsSupported: true

        onNotification: notification => {
            // console.log(notification.id)

            var notifObject = {
                "appName": notification.appName,
                "appIcon": notification.appIcon,
                "summary": notification.summary,
                "body": notification.body,
                "image": notification.image,
                "inlineReply": { "hasInlineReply" : notification.hasInlineReply, "placeholderText": notification.inlineReplyPlaceholder},
                "urgency": notification.urgency,
                "actions": notification.actions.map(x => {
                    return {
                        "icon": notification.hasActionIcons ? x.identifier : "",
                        "text": x.text
                    }
                }),
                "hints": notification.hints,
            }
            delete notifObject.hints["sender-pid"]
            notifObject.uid = Qt.md5(JSON.stringify(notifObject));
            if (root.checkSpam(notifObject.uid))
                return;
            notifObject.id = notification.id;
            notifObject.time = Time.format(Qt.ISODate, 2);

            notificationHistory.addNotifToDate(Time.format(Qt.ISODate, 1), notifObject)

            root.addNotification(notifObject, notification)
            // console.log("image:", notification.image, "-", "inlineReplyPlaceholder:", notification.inlineReplyPlaceholder, "-", "appIcon:", notification.appIcon, "-", "desktopEntry:", notification.desktopEntry, "-", "id:", notification.id, "-", "transient:", notification.transient, "-", "appName:", notification.appName, "-", "expireTimeout:", notification.expireTimeout);

            notification.tracked = true;
        }
    }

    FileView {
        path: Qt.resolvedUrl("../data/notification-history")

        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            console.warn("Unable to read the notification history:", FileViewError.toString(error))

            Quickshell.execDetached(['sh', '-c', `echo "{}" > '${path.substring(7)}'`])
        }

        JsonAdapter {
            id: notificationHistory

            property var dates: ({})

            function addNotifToDate(date, notifObject) {
                if (date in dates) {}
                else
                    dates[date] = []

                dates[date].splice(0, 0, notifObject);

                adapterUpdated();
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
                            adapterUpdated();

                            return ret;
                        }
                    }
                }

                return null;
            }
        }
    }
}
