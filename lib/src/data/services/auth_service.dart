abstract interface class AuthService {
  Future<void> initialize();
  Future<void> requestOtp(String phoneNumber);
  Future<bool> verifyOtp(String otp);
  Future<String?> accessToken();
  Future<void> signOut();
}

class DemoAuthService implements AuthService {
  String? _phoneNumber;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestOtp(String phoneNumber) async {
    _phoneNumber = phoneNumber;
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  @override
  Future<bool> verifyOtp(String otp) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _phoneNumber != null && otp == '123456';
  }

  @override
  Future<String?> accessToken() async => null;

  @override
  Future<void> signOut() async {
    _phoneNumber = null;
  }
}
