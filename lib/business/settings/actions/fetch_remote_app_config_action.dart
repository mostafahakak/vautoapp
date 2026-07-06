import 'package:async_redux/async_redux.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/utils/api_errors.dart';

/// Loads dashboard-controlled defaults from [GET /api/site_contact_settings].
class FetchRemoteAppConfigAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.getSiteContactSettings();
      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        return null;
      }
      final m = parseVolvoDataMap(response.data);
      if (m == null) return null;
      final whatsapp = m['whatsapp_e164']?.toString().trim() ?? '';
      final hotline = m['tech_hotline_e164']?.toString().trim() ?? '';
      final contacts = <WinchContactData>[];
      final rawContacts = m['winch_contacts'];
      if (rawContacts is List) {
        for (final row in rawContacts) {
          if (row is Map) {
            final contact =
                WinchContactData.fromJson(Map<String, dynamic>.from(row));
            if (contact.phoneE164.isNotEmpty) contacts.add(contact);
          }
        }
      }
      if (contacts.isEmpty) {
        final p1 = m['winch_primary']?.toString().trim() ?? '';
        final p2 = m['winch_secondary']?.toString().trim() ?? '';
        if (p1.isNotEmpty) {
          contacts.add(WinchContactData(name: 'Line 1', phoneE164: p1));
        }
        if (p2.isNotEmpty) {
          contacts.add(WinchContactData(name: 'Line 2', phoneE164: p2));
        }
      }
      var def = m['app_theme_default']?.toString().trim() ?? 'light';
      if (def != 'light' && def != 'dark' && def != 'system') {
        def = 'light';
      }
      final can = m['user_can_change_theme'] != false;
      final heading = m['home_carousel_heading']?.toString() ?? '';
      var next = state.settings.copyWith(
        serverAppThemeDefault: def,
        serverUserCanChangeTheme: can,
        homeCarouselHeading: heading.trim(),
      );
      if (!can) {
        next = next.copyWith(theme: def);
      }
      return state.copyWith(
        settings: next,
        volvoData: state.volvoData.copyWith(
          whatsappE164: whatsapp,
          techHotlineE164: hotline,
          winchContacts: contacts,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
