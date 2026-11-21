/// Machine error codes the backend sends in `{"errors": [{"code": …}]}`
/// that the app reacts to (rather than only showing the message).
abstract final class ApiErrorCode {
  /// 422 — the order moved on before this command landed, e.g. the customer
  /// cancelled it just before the Driver accepted (audit 2026-11 §5.4).
  static const String orderTransitionInvalid = 'order-transition-invalid';

  /// 422 — the customer's delivery code is wrong (API docs §11).
  static const String otpIncorrect = 'otp-incorrect';
}
