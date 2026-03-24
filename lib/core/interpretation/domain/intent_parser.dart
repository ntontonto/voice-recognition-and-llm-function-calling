import 'app_intent.dart';

abstract interface class IntentParser {
  AppIntent? parse(String utterance);
}
