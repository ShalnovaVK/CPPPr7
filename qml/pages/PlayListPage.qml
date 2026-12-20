import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Pickers 1.0

Page {
    id: page
    allowedOrientations: Orientation.All

    property var metaBySource: ({})

    Audio {
        id: audioPlayer
        playlist: Playlist {
            id: playlist
            PlaylistItem { source: "../../soundeffects/gun.wav" }
            PlaylistItem { source: "../../soundeffects/track2.mp3" }
        }
    }

    Component.onCompleted: {
        // Для теста пропишем ключи, совпадающие с тем, как QML их хранит
        var path1 = "file:///usr/share/ru.template.Progect7/soundeffects/track2.mp3"

        metaBySource[path1] = {
            "title": "Мой звук",
            "fileName": "gun.wav"
        }
    }

    Component {
           id: filePickerComponent
           FilePickerPage {
               nameFilters: [ "*.mp3", "*.wav", "*.ogg" ]

               // Для FilePickerPage сигнал выбора один (selectedContent)
               onSelectedContentChanged: {
                   if (selectedContent) {
                       var fileUrl = selectedContent;
                       var fileUrlStr = fileUrl.toString();
                       var fileName = fileUrlStr.split('/').pop();

                       metaBySource[fileUrlStr] = {
                           "title": fileName,
                           "fileName": fileName
                       };

                       playlist.addItem(fileUrl);
                       audioPlayer.play();
                   }
               }
           }
       }

    PageHeader {
        id: header
        title: "Плейлист"
        extraContent.children: [
            IconButton {
                icon.source: "image://theme/icon-m-add"
                anchors.verticalCenter: parent.verticalCenter
                onClicked: pageStack.push(filePickerComponent)
            }
        ]
    }

    ListView {
        id: playlistView
        anchors.top: header.bottom
        anchors.bottom: buttonsRow.top
        anchors.left: parent.left
        anchors.right: parent.right
        clip: true
        model: playlist

        delegate: ListItem {
            width: playlistView.width
            contentHeight: Theme.itemSizeMedium

            Label {
                text: {
                    // Ищем в словаре по точному совпадению
                    if (metaBySource[model.source.toString()]) {
                        return metaBySource[model.source.toString()].title;
                    }

                    // Если не нашли - берем строку и отрезаем путь (ИСПРАВЛЕНО: toString())
                    var sourceStr = model.source.toString();
                    if (sourceStr) {
                        return sourceStr.split('/').pop();
                    }
                    return "Трек " + index;
                }
                font.bold: (index === audioPlayer.playlist.currentIndex)
                color: font.bold ? Theme.highlightColor : Theme.primaryColor
                anchors.verticalCenter: parent.verticalCenter
                x: Theme.horizontalPageMargin
                width: parent.width - (Theme.horizontalPageMargin * 2)
                truncationMode: TruncationMode.Elide
            }

            onClicked: {
                audioPlayer.playlist.currentIndex = index;
                audioPlayer.play();
            }

            menu: ContextMenu {
                MenuItem {
                    text: "Удалить из плейлиста"
                    onClicked: {
                        var key = model.source.toString();
                        audioPlayer.playlist.removeItem(index);
                        if (metaBySource[key]) {
                            delete metaBySource[key];
                        }
                    }
                }
            }
        }
    }

    Row {
        id: buttonsRow
        width: parent.width
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.paddingLarge

        IconButton {
            icon.source: "image://theme/icon-m-shuffle"
            onClicked: {
                if (audioPlayer.playlist.itemCount > 0) {
                    var randomIndex = Math.floor(Math.random() * audioPlayer.playlist.itemCount);
                    audioPlayer.playlist.currentIndex = randomIndex;
                    audioPlayer.play();
                }
            }
        }
        IconButton {
            icon.source: "image://theme/icon-m-previous"
            onClicked: {
                if (audioPlayer.playlist.currentIndex > 0) {
                    audioPlayer.playlist.currentIndex--;
                    audioPlayer.play();
                }
            }
        }
        IconButton {
            icon.source: "image://theme/icon-m-next"
            onClicked: {
                if (audioPlayer.playlist.currentIndex < audioPlayer.playlist.itemCount - 1) {
                    audioPlayer.playlist.currentIndex++;
                    audioPlayer.play();
                }
            }
        }
    }
}
