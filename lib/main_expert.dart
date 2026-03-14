import 'src/config/app_config.dart';
import 'src/expert/expert_app.dart';

Future<void> main() {
  const demo = bool.fromEnvironment('DEMO_EXPERT', defaultValue: true);
  return bootstrapExpert(demo ? AppConfig.demo : AppConfig.production);
}
