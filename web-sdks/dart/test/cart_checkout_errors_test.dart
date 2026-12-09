import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/groupvan.dart';
import 'package:groupvan/src/clients/cart_client.dart';
import 'package:groupvan/src/core/http_client.dart';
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

/// A rejected checkout as Dio hands it over: the JSON body already decoded.
const Map<String, dynamic> decodedRejection = {
  'type': 'https://api.groupvan.com/errors/v3/cart',
  'title': 'Purchase order number required',
  'status': 400,
  'detail': 'This user requires a purchase_order_number to check out.',
};

void main() {
  test('checkout throws the typed error of a rejected order', () async {
    final rejection = HttpException(
      'HTTP 400 Bad Request',
      statusCode: 400,
      endpoint: '/v3/cart/checkout',
      method: 'POST',
      responseBody: decodedRejection.toString(),
      problemDetails: jsonObjectFromResponseData(decodedRejection),
    );
    final cart = GroupVANCart(_FailingCartClient(rejection));

    await expectLater(
      cart.checkout(const CheckoutRequest(cartId: 'cart-1')),
      throwsA(
        isA<HttpException>()
            .having((error) => error.statusCode, 'statusCode', 400)
            .having(
              (error) => error.problemTitle,
              'problemTitle',
              'Purchase order number required',
            )
            .having(
              (error) => error.problemDetail,
              'problemDetail',
              'This user requires a purchase_order_number to check out.',
            ),
      ),
    );
  });

  group('jsonObjectFromResponseData', () {
    test('keeps a body Dio already decoded', () {
      expect(jsonObjectFromResponseData(decodedRejection), decodedRejection);
    });

    test('decodes a JSON object left as a string', () {
      expect(
        jsonObjectFromResponseData('{"title":"Empty cart"}'),
        {'title': 'Empty cart'},
      );
    });

    test('is null for a body that is not a JSON object', () {
      expect(jsonObjectFromResponseData('<html>Bad Gateway</html>'), isNull);
      expect(jsonObjectFromResponseData('["a"]'), isNull);
      expect(jsonObjectFromResponseData(null), isNull);
    });
  });

  test('problem title and detail are null without usable problem details', () {
    final failure = HttpException(
      'HTTP 400',
      statusCode: 400,
      endpoint: '/v3/cart/checkout',
      method: 'POST',
      problemDetails: const {'title': '  ', 'detail': 7},
    );

    expect(failure.problemTitle, isNull);
    expect(failure.problemDetail, isNull);
  });
}
