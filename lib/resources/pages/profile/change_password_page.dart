import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/body_params/change_password_.dart';
import 'package:survey_app/app/models/response/dynamic_form.dart';
import 'package:survey_app/app/networking/auth_api_service.dart';

import '../../../app/models/extends/rest_data.dart';

class ChangePasswordPage extends NyStatefulWidget {
  static RouteView path = ("/change-password", (_) => ChangePasswordPage());

  ChangePasswordPage({super.key})
    : super(child: () => _ChangePasswordPageState());
}

class _ChangePasswordPageState extends NyPage<ChangePasswordPage> {
  //ChangePasswordRequest passwordData;
  final _formKey = GlobalKey<FormBuilderState>();
  late final FormColumn _oldPasswordColumn;
  late final FormColumn _newPasswordColumn;
  late final FormColumn _confirmNewPasswordColumn;

  get init => () async {
    _initializeFormColumns();
  };

  void _initializeFormColumns() {
    _oldPasswordColumn = FormColumn(
      id: 0,
      nameEn: "",
      nameVn: "Mật khẩu cũ",
      tableId: 0,
      require: true,
      columnName: 'old_password',
      dataType: 'character varying',
    );
    _newPasswordColumn = FormColumn(
      id: 1,
      nameEn: "",
      nameVn: "Mật khâủ mới",
      tableId: 0,
      require: true,
      columnName: 'new_password',
      dataType: 'character varying',
    );
    _confirmNewPasswordColumn = FormColumn(
      id: 2,
      nameEn: "",
      nameVn: "Xác nhận mật khẩu",
      tableId: 0,
      require: true,
      columnName: 'confirm_new_password',
      dataType: 'character varying',
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    //inforData = data();

    return Scaffold(
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(
          context,
        ).unfocus(), // Dismiss keyboard when tapping outside
        child: FormBuilder(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSection(
                children: [
                  _buildInputField(_oldPasswordColumn),
                  _buildInputField(_newPasswordColumn),
                  _buildInputField(_confirmNewPasswordColumn),
                ],
              ),

              const SizedBox(height: 20),

              _buildPasswordGuide(),

              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Lưu thay đổi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Đổi mật khẩu'),
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
      ),
    );
  }

  Widget _buildSection({
    //required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //Text(title),
        Card(child: Column(children: children)),
      ],
    );
  }

  bool _obscurePassword = true;

  Widget _buildPasswordGuide() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 22),

              const SizedBox(width: 8),

              Text(
                'Yêu cầu mật khẩu',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          _buildPasswordRule('Ít nhất 6 ký tự'),

          _buildPasswordRule('Không vượt quá 100 ký tự'),

          _buildPasswordRule('Nên bao gồm chữ hoa, chữ thường và số'),

          _buildPasswordRule('Không nên sử dụng mật khẩu dễ đoán'),
        ],
      ),
    );
  }

  Widget _buildPasswordRule(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 18,
            color: Colors.green.shade600,
          ),

          const SizedBox(width: 8),

          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildInputField(FormColumn column) {
    final isConfirmPassword = column.columnName == 'confirm_new_password';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FormBuilderTextField(
        name: column.columnName ?? 'field_${column.id}',

        initialValue: '',

        obscureText: _obscurePassword,

        keyboardType: TextInputType.visiblePassword,

        decoration: InputDecoration(
          labelText: column.nameVn,

          hintText: 'Nhập ${column.nameVn?.toLowerCase()}',

          prefixIcon: const Icon(Icons.lock_outline, size: 22),

          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),

          filled: true,
          fillColor: Colors.grey.shade50,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.blue, width: 1.5),
          ),
        ),

        validator: FormBuilderValidators.compose([
          if (column.require == true)
            FormBuilderValidators.required(
              errorText: 'Không được để trống ${column.nameVn?.toLowerCase()}',
            ),

          FormBuilderValidators.minLength(
            6,
            errorText: 'Mật khẩu phải có ít nhất 6 ký tự',
          ),

          FormBuilderValidators.maxLength(
            100,
            errorText: 'Mật khẩu không được vượt quá 100 ký tự',
          ),

          if (isConfirmPassword)
            (value) {
              final newPassword =
                  _formKey.currentState?.fields['new_password']?.value;

              if (value != newPassword) {
                return 'Xác nhận mật khẩu không khớp';
              }

              return null;
            },
        ]),
      ),
    );
  }

  void _handleSave() async {
    FocusScope.of(context).unfocus(); // Dismiss keyboard when saving
    _formKey.currentState?.save();
    if (_formKey.currentState?.validate() == true) {
      Map<String, dynamic> formData = _formKey.currentState!.value;
      try {
        var req = ChangePasswordRequest(
          oldPasswd: formData["old_password"]?.toString() ?? "",
          newPasswd: formData["new_password"]?.toString() ?? "",
          confirmNewPasswd: formData["confirm_new_password"]?.toString() ?? "",
        );
        RestData<ChangePasswordRequest>? response = await api<AuthApiService>(
          (request) => request.changePassword(req),
        );
        if (response?.data != null && response?.isSuccess == false) {
          showToastDanger(title: response?.metadata ?? "Đã có lỗi xảy ra");
        } else {
          showToastSuccess(title: "Đổi mật khẩu thành công");
          if (mounted) {
            Navigator.pop(context, true);
          }
        }
      } catch (e) {
        if (e is DioException && e.response != null) {
          final errorData = e.response?.data;
          if (errorData != null) {}
        }
        String errorMessage = "Mật khẩu cũ không đúng hoặc đã có lỗi xảy ra.";

        if (e.toString().contains("Mật khẩu cũ") ||
            e.toString().contains("password_invalid")) {
          errorMessage = "Mật khẩu cũ không chính xác, vui lòng thử lại!";
        } else {
          errorMessage = e.toString();
        }

        showToastDanger(title: errorMessage);
      }
    }
  }
}
