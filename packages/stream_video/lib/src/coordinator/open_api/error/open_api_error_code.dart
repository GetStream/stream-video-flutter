mixin OpenApiErrorCode {
  static const tokenExpired = 40;
  static const tokenNotValid = 41;
  static const tokenDateIncorrect = 42;
  static const tokenSignatureIncorrect = 43;
  static const apiKeyNotFound = 2;

  static final tokenRelated = [
    tokenExpired,
    tokenNotValid,
    tokenDateIncorrect,
    tokenSignatureIncorrect,
  ];

  /// Token errors that sending the same token again can never fix.
  ///
  /// Leaves out [tokenDateIncorrect]: the token's issue time is ahead of the
  /// server clock, and a retry a moment later succeeds.
  static final tokenNotRetriable = [
    tokenExpired,
    tokenNotValid,
    tokenSignatureIncorrect,
  ];
}
