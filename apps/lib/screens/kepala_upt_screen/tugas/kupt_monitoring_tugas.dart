import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/components/body_kupt_monitoring_tugas.dart';

class KUPTMonitoringProgressTugas extends StatelessWidget {
  const KUPTMonitoringProgressTugas({super.key});
  static String routeName = '/kupt-monitoring-progress-tugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyKUPTMonitoringProgressTugas(),
    );
  }
}
