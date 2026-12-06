import 'package:flutter/material.dart';

import 'package:apps/components/routes/auth_routes.dart';
import 'package:apps/components/routes/super_admin_routes.dart';
import 'package:apps/components/routes/admin_routes.dart';
import 'package:apps/components/routes/kepala_upt_routes.dart';
import 'package:apps/components/routes/petugas_routes.dart';
import 'package:apps/components/routes/user_routes.dart';

final Map<String, WidgetBuilder> appRoutes = {
  ...authRoutes,
  ...superAdminRoutes,
  ...adminRoutes,
  ...kepalaUPTRoutes,
  ...petugasRoutes,
  ...userRoutes,
};
