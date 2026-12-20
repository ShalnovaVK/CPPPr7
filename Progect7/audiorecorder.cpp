#include "audiorecorder.h"
#include <QAudioEncoderSettings>

AudioRecorder::AudioRecorder(QObject *parent) : QAudioRecorder(parent)
{
    qDebug() << "AudioRecorder создан";
    // Настраиваем качество и формат записи, как просили в задании
    QAudioEncoderSettings audioSettings;
    audioSettings.setCodec("audio/PCM");
    audioSettings.setQuality(QMultimedia::HighQuality);

    this->setEncodingSettings(audioSettings);
    this->setContainerFormat("wav");
}
