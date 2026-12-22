import 'dart:math';

import '../constants/app_constants.dart';

/// A Surah number from 1 to 114, each equally likely ([Random.nextInt] is
/// uniform). Earlier picks have no influence, so a repeat is possible.
int randomSurahNumber(Random random) => random.nextInt(kSurahCount) + 1;
