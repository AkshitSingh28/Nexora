import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'firebase_options.dart';
import 'theme/link_theme.dart';

import 'opportunities.dart';

part 'app_core.dart';
part 'discover_tracker_community.dart';
part 'profile_services.dart';
part 'opportunity_flow.dart';
part 'campus_event_flow.dart';
part 'settings_account.dart';
part 'freelance_flow.dart';
part 'freelance_market.dart';
part 'shared_widgets.dart';
part 'carbon_ui.dart';
part 'nexora_ui.dart';
part 'daily_draft.dart';
part 'proof_of_work.dart';
part 'reviews.dart';
part 'intelligence.dart';
part 'ai.dart';
part 'capture.dart';
part 'recruiter.dart';
