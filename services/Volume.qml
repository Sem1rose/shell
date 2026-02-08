pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    property real inputVolume: Pipewire.defaultAudioSource?.audio?.volume || 0
    property bool inputMuted: Pipewire.defaultAudioSource?.audio?.muted || false

    property real outputVolume: Pipewire.defaultAudioSink?.audio?.volume || 0
    property bool outputMuted: Pipewire.defaultAudioSink?.audio?.muted || false

    Connections {
        target: Pipewire.defaultAudioSink

        function onReadyChanged() {
            // objectTracker.objects.push(Pipewire.defaultAudioSink.audio);
            defaultSinkConnection.target = Pipewire.defaultAudioSink.audio;
            defaultSinkConnection.enabled = true;
        }
    }
    Connections {
        target: Pipewire.defaultAudioSource

        function onReadyChanged() {
            // objectTracker.objects.push(Pipewire.defaultAudioSource.audio);
            defaultSourceConnection.target = Pipewire.defaultAudioSource.audio;
            defaultSourceConnection.enabled = true;
        }
    }

    Connections {
        id: defaultSinkConnection
        enabled: Pipewire.defaultAudioSink?.ready || false
        target: Pipewire.defaultAudioSink?.audio || null

        function onVolumeChanged() {
            root.outputVolume = Pipewire.defaultAudioSink.audio.volume
        }
        function onMutedChanged() {
            root.outputMuted = Pipewire.defaultAudioSink.audio.muted
        }
    }

    Connections {
        id: defaultSourceConnection
        enabled: Pipewire.defaultAudioSource?.ready || false
        target: Pipewire.defaultAudioSource?.audio || null

        function onVolumeChanged() {
            root.inputVolume = Pipewire.defaultAudioSource.audio.volume
        }
        function onMutedChanged() {
            root.inputMuted = Pipewire.defaultAudioSource.audio.muted
        }
    }

    PwObjectTracker {
        id: objectTracker
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    onOutputVolumeChanged: {
        Pipewire.defaultAudioSink.audio.volume = outputVolume
    }
    onOutputMutedChanged: {
        Pipewire.defaultAudioSink.audio.muted = outputMuted
    }

    onInputVolumeChanged: {
        Pipewire.defaultAudioSource.audio.volume = inputVolume
    }
    onInputMutedChanged: {
        Pipewire.defaultAudioSource.audio.muted = inputMuted
    }
}
