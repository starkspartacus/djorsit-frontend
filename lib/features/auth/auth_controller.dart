import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../api/api.dart';
import '../../data/models.dart';



/// État de session de l'application.

enum AuthStatus { unknown, authenticated, unauthenticated }



class AuthState {

  const AuthState({required this.status, this.user});



  final AuthStatus status;

  final AppUser? user;



  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;



  static const unknown = AuthState(status: AuthStatus.unknown);

  static const unauthenticated = AuthState(status: AuthStatus.unauthenticated);



  AuthState authenticatedWith(AppUser user) =>

      AuthState(status: AuthStatus.authenticated, user: user);

}



/// Gère l'authentification et la session courante (utilisateur connecté).

class AuthController extends Notifier<AuthState> {

  AuthApi get _auth => ref.read(authApiProvider);

  UsersApi get _users => ref.read(usersApiProvider);



  @override

  AuthState build() {

    ApiClient.instance.onSessionExpired = () {

      state = AuthState.unauthenticated;

    };

    _bootstrap();

    return AuthState.unknown;

  }



  /// Offline-first : profil cache immédiat, puis refresh réseau si possible.

  Future<void> _bootstrap() async {

    final hasSession = await TokenStorage.instance.hasSession;

    if (!hasSession) {

      state = AuthState.unauthenticated;

      return;

    }



    final cached = await OfflineStore.instance.readUserProfile();

    if (cached != null) {

      state = AuthState.unknown.authenticatedWith(AppUser.fromJson(cached));

    }



    try {

      final me = await _users.me();

      final user = AppUser.fromJson(me);

      await OfflineStore.instance.writeUserProfile(me);

      state = AuthState.unknown.authenticatedWith(user);

    } catch (_) {

      if (cached != null) return;

      await TokenStorage.instance.clear();

      state = AuthState.unauthenticated;

    }

  }



  Future<void> _persistUser(Map<String, dynamic> userJson) async {

    await OfflineStore.instance.writeUserProfile(userJson);

  }



  Future<void> login({

    required String phone,

    required String password,

  }) async {

    final res = await _auth.login(phone: phone, password: password);

    await _persistUser(res.user);

    state = AuthState.unknown.authenticatedWith(AppUser.fromJson(res.user));

  }



  Future<void> register({

    required String fullName,

    required String phone,

    required String password,

    required UserRole role,

    String? referralCode,

  }) async {

    final res = await _auth.register(

      fullName: fullName,

      phone: phone,

      password: password,

      role: role.apiValue,

      referralCode: referralCode,

    );

    await _persistUser(res.user);

    state = AuthState.unknown.authenticatedWith(AppUser.fromJson(res.user));

  }



  Future<void> logout() async {

    try {

      await _auth.logout();

    } finally {

      await TokenStorage.instance.clear();

      await OfflineStore.instance.clearUserProfile();

      await OfflineStore.instance.clearAll();

      state = AuthState.unauthenticated;

    }

  }



  Future<void> refreshUser() async {

    try {

      final me = await _users.me();

      await _persistUser(me);

      state = AuthState.unknown.authenticatedWith(AppUser.fromJson(me));

    } catch (_) {

      // Conserve le profil cache en offline.

    }

  }

}



final authControllerProvider =

    NotifierProvider<AuthController, AuthState>(AuthController.new);



final currentUserProvider =

    Provider<AppUser?>((ref) => ref.watch(authControllerProvider).user);

