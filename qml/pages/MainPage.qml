import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: mainPage
    objectName: "mainPage"
    allowedOrientations: Orientation.All

    // Заголовок страницы
    PageHeader {
        id: header
        title: qsTr("Мультимедиа")
    }

    // Колонка с кнопками для перехода к заданиям
    Column {
        anchors.centerIn: parent
        width: parent.width - (Theme.paddingLarge * 2)
        spacing: Theme.paddingLarge

        // Задание 2: Sound Effect
        Button {
            width: parent.width
            text: qsTr("1. Sound Effect (Звук выстрела)")
            onClicked: pageStack.push(Qt.resolvedUrl("SoundEffectPage.qml"))
        }

        // Задание 3: Video Player
        Button {
            width: parent.width
            text: qsTr("2. Video Player (Видео)")
            onClicked: pageStack.push(Qt.resolvedUrl("VideoPlayerPage.qml"))
        }

        // Задание 4: Playlist
        Button {
            width: parent.width
            text: qsTr("3. Playlist (Плейлист)")
            // Раскомментируй, когда создашь этот файл:
            onClicked: pageStack.push(Qt.resolvedUrl("PlayListPage.qml"))
        }

        // Задание 5: Dictaphone
        Button {
            width: parent.width
            text: qsTr("4. Dictaphone (Диктофон)")
            // Раскомментируй, когда создашь этот файл:
            onClicked: pageStack.push(Qt.resolvedUrl("DictaphonePage.qml"))
        }
    }
}
