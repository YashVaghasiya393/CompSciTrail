import 'package:compscitrail/screens/teacher_dashboard.dart';
import 'package:compscitrail/services/auth_service.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final _auth = AuthService();
  final String region = 'scotland';
  bool _loading  = false;
  bool _obscure = true;
  String? _error ;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }
  Future<void> _submit()async{
    FocusScope.of(context).unfocus();
    final n = name.text.trim();
    final e = email.text.trim();
    final p = password.text;
    if(n.length < 2){
      setState(() {
        _error = 'Please enter your full name.';
      });
      return;
    }
    if(e.isEmpty || !e.contains("@")){
      setState(() {
        _error = 'Please enter a valid email address.';
      });
      return;
    }
    if(p.length < 8 ){
      setState(() {
        _error = 'Password must be at least 8 characters.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try{
      final user = await _auth.registerTeacher(displayName: n, email: e, password: p, region: region);
      if(!mounted)return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => TeacherDashboard(user: user),), (_) => false,);
    }on AuthException catch (e){
      setState(() {
        _error = e.message;
      });
    }catch(_){
      setState(() {
        _error = 'Could not create account. Check your connection.';
      });
    }finally{
      if(mounted){
        setState(() {
          _loading = false;
        });
      }
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      // Back Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: IconButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.arrow_back),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Create teacher account',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Public sign-up is for teachers only. Pupil and admin accounts are provisioned separately.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF475569),
                        ),
                      ),

                      const SizedBox(height: 24),


                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFFECACA),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Color(0xFFDC2626),
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF991B1B),
                                  ),
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _error = null;
                                  });
                                },
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],

                      const Text(
                        'Full name',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 6),

                      TextField(
                        controller: name,
                        enabled: !_loading,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          hint: 'e.g. Fiona MacLeod',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Email address',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 6),

                      TextField(
                        controller: email,
                        enabled: !_loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          hint: 'name@school.sch.uk',
                          prefixIcon: const Icon(Icons.mail_outline),
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Password',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 6),

                      TextField(
                        controller: password,
                        enabled: !_loading,
                        obscureText: _obscure,
                        decoration: _inputDecoration(
                          hint: 'Minimum 8 characters',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscure = !_obscure;
                              });
                            },
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'UK region',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 8),

                      const _RegionOptionTile(
                        label: 'Scotland',
                        isAvailable: true,
                        selected: true,
                      ),

                      const SizedBox(height: 8),

                      const _RegionOptionTile(
                        label: 'England',
                        isAvailable: false,
                        selected: false,
                      ),

                      const SizedBox(height: 8),

                      const _RegionOptionTile(
                        label: 'Wales',
                        isAvailable: false,
                        selected: false,
                      ),

                      const SizedBox(height: 8),

                      const _RegionOptionTile(
                        label: 'Northern Ireland',
                        isAvailable: false,
                        selected: false,
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          child: _loading
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : const Text('Create teacher account'),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Divider(),

                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already registered? '),

                          GestureDetector(
                            onTap: _loading
                                ? null
                                : () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Sign in',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

}
InputDecoration _inputDecoration({
  required String hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}){
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 14,vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Color(0xFFE2E8F0)),
    ),
    enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(10)
    ),
    focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(10)
    )
);
}
class _RegionOptionTile extends StatelessWidget {
  final String label;
  final bool isAvailable;
  final bool selected;

  const _RegionOptionTile({
    required this.label,
    required this.isAvailable,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.white : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? const Color(0xFF1E3A8A) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          // Custom radio indicator matching Stitch AI
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFCBD5E1),
                width: selected ? 5 : 1.5,
              ),
              color: isAvailable ? Colors.white : const Color(0xFFF1F5F9),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isAvailable ? FontWeight.w600 : FontWeight.w400,
                color: isAvailable
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF475569),
              ),
            ),
          ),
          if (isAvailable)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(0xFF0D9488),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Available',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF003732),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'Coming soon',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF475569),
                ),
              ),
            ),
        ],
      ),
    );
  }
}