class AuthInput {
  String username = '';
  String password = '';

  void changeUsername(String value) => username = value.trim();
  void changePassword(String value) => password = value;
}
