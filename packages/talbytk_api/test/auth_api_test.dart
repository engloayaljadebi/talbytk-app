import 'package:test/test.dart';
import 'package:talbytk_api/talbytk_api.dart';


/// tests for AuthApi
void main() {
  final instance = TalbytkApi().getAuthApi();

  group(AuthApi, () {
    // Review status for active business memberships of the authenticated user. The user account itself remains active while its business is reviewed. This endpoint never exposes reviewers, private notes, or other users' data
    //
    //Future<AuthBusinessApprovals200Response> authBusinessApprovals() async
    test('test authBusinessApprovals', () async {
      // TODO
    });

    // تسجيل الدخول
    //
    // يصدر رمز Bearer للجهاز.  تنتهي صلاحية الرمز حسب إعداد الخادم إذا فُعّل.  بيانات الدخول غير الصحيحة ترجع 401.  الحساب غير النشط يرجع 403.
    //
    //Future<AuthLogin200Response> authLogin(LoginRequest loginRequest) async
    test('test authLogin', () async {
      // TODO
    });

    // تسجيل خروج الجهاز الحالي فقط
    //
    // يلغي رمز Bearer المستخدم في الطلب، وتظل رموز الأجهزة الأخرى صالحة.
    //
    //Future<AuthLogout200Response> authLogout() async
    test('test authLogout', () async {
      // TODO
    });

    // بيانات المستخدم الحالي
    //
    // يتطلب رمزًا صالحًا وحسابًا نشطًا.  الرمز المنتهي أو الملغى يرجع 401.  الحساب غير النشط يرجع 403 مع ACCOUNT_INACTIVE.
    //
    //Future<AuthMe200Response> authMe() async
    test('test authMe', () async {
      // TODO
    });

    // إنشاء حساب جديد
    //
    //Future<AuthRegister201Response> authRegister(RegisterRequest registerRequest) async
    test('test authRegister', () async {
      // TODO
    });

    // Public list of selectable categories for mobile registration
    //
    //Future<AuthRegistrationCategories200Response> authRegistrationCategories() async
    test('test authRegistrationCategories', () async {
      // TODO
    });

    // Update the authenticated user's basic profile identity
    //
    //Future<AuthMe200Response> authUpdateProfile({ UpdateProfileRequest updateProfileRequest }) async
    test('test authUpdateProfile', () async {
      // TODO
    });

  });
}
