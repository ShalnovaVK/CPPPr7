#include <auroraapp.h>
#include <QtQuick>
#include <QtQml>               // <--- Обязательно!
#include "audiorecorder.h"

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("ru.template"));
    application->setApplicationName(QStringLiteral("Progect7"));


    qmlRegisterType<AudioRecorder>("Multimedia", 1, 0, "AudioRecorder");

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/Progect7.qml")));
    view->show();

    return application->exec();
}
