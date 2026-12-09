import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/groupvan.dart';
import 'package:groupvan/src/clients/cart_client.dart';
import 'package:groupvan/src/core/response.dart';

class _FailingCartClient implements CartClient {
  _FailingCartClient(this.failure);

  final Exception failure;

  @override
  Future<Result<CheckoutResponse>> checkout({
    required CheckoutRequest request,
  }) async => Failure(failure);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('checkout throws the typed error of a rejected order', () async {
    final rejection = HttpException(
      'HTTP 400 Bad Request',
      statusCode: 400,
      endpoint: '/v3/cart/checkout',
      method: 'POST',
      responseBody: '{"title":"Purchase order number required"}',
    );
    final cart = GroupVANCart(_FailingCartClient(rejection));

    await expectLater(
      cart.checkout(const CheckoutRequest(cartId: 'cart-1')),
      throwsA(
        isA<HttpException>()
            .having((error) => error.statusCode, 'statusCode', 400)
            .having(
              (error) => error.responseBody,
              'responseBody',
              contains('Purchase order number required'),
            ),
      ),
    );
  });
}
