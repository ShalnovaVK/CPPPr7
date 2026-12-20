import QtQuick 2.6 // <--- Лучше использовать 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Multimedia 1.0
import "../assets"

Page {
    property string filePath: StandardPaths.temp + "/test.wav"
    AudioRecorder {
        id: audioRecorder
        outputLocation: filePath
        onStateChanged: {
            if (state === AudioRecorder.StoppedState) {
                audioPlayer.source = "";
                audioPlayer.source = filePath;
            }
        }
    }

    Audio {
        id: audioPlayer
        source: ""
        autoLoad: false
    }

    Column {
        anchors.fill: parent
        // ДОБАВЛЕНО: Отступаем снизу, чтобы текст не залез под кнопки
        anchors.bottomMargin: buttonsRow.height + Theme.paddingLarge
        spacing: Theme.paddingLarge

        PageHeader { title: qsTr("Dictaphone") }

        ValueDisplay {
            id: recordInfo
            label: qsTr("Recorded duration")
            value: {
                var dur = (audioRecorder.duration > 0) ? audioRecorder.duration : audioPlayer.duration;
                return qsTr("%1 s").arg(Math.max(0, Math.floor(dur / 1000)));
            }
            width: parent.width
        }
        Slider {
            id: playInfo
            label: qsTr("Player position")
            width: parent.width
            minimumValue: 0
            maximumValue: audioPlayer.duration || 1
            value: audioPlayer.position
            valueText: qsTr("%1 s").arg(value / 1000)
            enabled: false
            down: true
            handleVisible: false
        }
    }

    Row {
        id: buttonsRow
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: Theme.paddingLarge
        }
        spacing: Theme.paddingLarge

        // --- КНОПКИ ЗАПИСИ ---
        IconButton {
            id: recordStartButton
            icon.source: "image://theme/icon-m-call-recording-on"
            onClicked: {
                console.log("Нажимаю запись. Состояние до:", audioRecorder.state)
                audioRecorder.record()
                console.log("Нажал. Состояние после:", audioRecorder.state)
            }
            onStateChanged: {
                console.log("state:", state, "error:", error, "errorString:", errorString)

            }
        }
        IconButton {
            id: recordPauseButton
            icon.source: "image://theme/icon-m-pause"
            visible: false
            onClicked: audioRecorder.pause()
        }
        IconButton {
            id: recordStopButton
            icon.source: "image://theme/icon-m-call-recording-off"
            visible: false
            onClicked: audioRecorder.stop()
        }

        // --- КНОПКИ ВОСПРОИЗВЕДЕНИЯ ---
        IconButton {
            id: playStartButton
            icon.source: "image://theme/icon-m-play"
            onClicked: audioPlayer.play()
        }
        IconButton {
            id: playPauseButton
            icon.source: "image://theme/icon-m-pause"
            visible: false
            onClicked: audioPlayer.pause()
        }
        IconButton {
            id: playStopButton
            icon.source: "image://theme/icon-m-clear"
            visible: false
            onClicked: audioPlayer.stop()
        }

        // --- МАГИЯ ПЕРЕКЛЮЧЕНИЯ КНОПОК (ИСПРАВЛЕНО) ---
        states: [
            // 1. Идет запись
            State {
                when: audioRecorder.state === AudioRecorder.RecordingState
                PropertyChanges { target: recordStartButton; visible: false }
                PropertyChanges { target: recordPauseButton; visible: true }
                PropertyChanges { target: recordStopButton; visible: true }
                PropertyChanges { target: playStartButton; visible: false }
                PropertyChanges { target: playPauseButton; visible: false }
                PropertyChanges { target: playStopButton; visible: false }
            },
            // 2. Запись на паузе
            State {
                when: audioRecorder.state === AudioRecorder.PausedState
                PropertyChanges { target: recordStartButton; visible: true } // <--- Показываем старт
                PropertyChanges { target: recordPauseButton; visible: false } // <--- Скрываем паузу
                PropertyChanges { target: recordStopButton; visible: true }
                PropertyChanges { target: playStartButton; visible: false }
            },
            // 3. Идет воспроизведение
            State {
                when: audioPlayer.playbackState === Audio.PlayingState
                PropertyChanges { target: recordStartButton; visible: false }
                PropertyChanges { target: recordPauseButton; visible: false }
                PropertyChanges { target: recordStopButton; visible: false }
                PropertyChanges { target: playStartButton; visible: false }
                PropertyChanges { target: playPauseButton; visible: true }
                PropertyChanges { target: playStopButton; visible: true }
                PropertyChanges { target: playInfo; down: false }
            },
            // 4. Воспроизведение на паузе
            State {
                when: audioPlayer.playbackState === Audio.PausedState
                PropertyChanges { target: recordStartButton; visible: false }
                PropertyChanges { target: playStartButton; visible: true } // <--- Показываем старт
                PropertyChanges { target: playPauseButton; visible: false } // <--- Скрываем паузу
                PropertyChanges { target: playStopButton; visible: true }
                PropertyChanges { target: playInfo; down: false }
            }
        ]
    }
}
