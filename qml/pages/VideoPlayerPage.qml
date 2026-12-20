import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Pickers 1.0   // <--- для выбора файлов

Page {
    id: page
    allowedOrientations: Orientation.All

    property string videoPath: ""

    // Пауза при уходе со страницы
    onStatusChanged: {
        if (status !== PageStatus.Active) {
            player.pause()
        }
    }

    // Компонент выбора видео
    Component {
        id: videoPickerComponent

        FilePickerPage {
            nameFilters: [ "*.mp4", "*.avi", "*.mkv" ]

            onSelectedContentChanged: {
                if (selectedContent) {
                    page.videoPath = selectedContent
                    // Если видео не играет — запускаем
                    if (player.playbackState !== MediaPlayer.PlayingState) {
                        player.play()
                    }
                }
            }
        }
    }

    SilicaFlickable {
        anchors.fill: parent

        Video {
            id: player
            width: parent.width
            height: parent.height
            autoPlay: true
            source: page.videoPath

            onPositionChanged: {
                if (!progressSlider.pressed) {
                    progressSlider.value = position
                }
            }

            onErrorChanged: {
                console.log("ОШИБКА ВИДЕО:", errorString)
            }

            onStatusChanged: {
                console.log("СТАТУС ВИДЕО:", status)
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (player.playbackState === MediaPlayer.PlayingState) {
                        player.pause()
                    } else {
                        player.play()
                    }
                }
            }
        }

        PullDownMenu {
            id: videoSelectMenu
            quickSelect: true

            MenuItem {
                text: qsTr("Выбрать видео")
                onClicked: {
                    pageStack.push(videoPickerComponent)
                }
            }

            MenuItem {
                text: player.playbackState === MediaPlayer.PlayingState
                      ? qsTr("Пауза")
                      : qsTr("Продолжить")
                onClicked: {
                    if (player.playbackState === MediaPlayer.PlayingState) {
                        player.pause()
                    } else {
                        player.play()
                    }
                }
            }
        }
    }

    Slider {
        id: progressSlider
        width: parent.width
        anchors.bottom: parent.bottom
        anchors.margins: Theme.paddingLarge

        minimumValue: 0
        maximumValue: player.duration > 0 ? player.duration : 1

        valueText: Qt.formatTime(new Date(value), "mm:ss") + " / " +
                   Qt.formatTime(new Date(maximumValue), "mm:ss")

        onReleased: {
            player.seek(value)
        }
    }
}
