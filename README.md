# Lane для Windows

Flutter-проект. Сборка:

    flutter config --enable-windows-desktop
    flutter create --platforms=windows .
    flutter pub get
    flutter run -d windows        # запуск
    flutter build windows         # готовое приложение: build\windows\x64\runner\Release\

Нужны: Flutter SDK, Visual Studio с компонентом "Desktop development with C++",
а также включённый "Режим разработчика" Windows (для плагинов Flutter).
`flutter create` добавит папку windows/ и не тронет lib/ и pubspec.yaml.

Подключение каталога музыки: lib/repository.dart (интерфейс MusicRepository) и lib/app.dart.
