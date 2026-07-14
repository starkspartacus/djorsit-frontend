import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'uploadthing_client.dart';

final uploadThingClientProvider = Provider<UploadThingClient>(
  (ref) => UploadThingClient(),
);
