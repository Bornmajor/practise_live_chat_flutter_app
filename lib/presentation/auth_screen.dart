import 'package:flutter/material.dart';
import 'package:practise_live_chat_flutter_app/data/message_type.dart';
import 'package:practise_live_chat_flutter_app/presentation/widgets/app_button.dart';

class AuthScreen extends StatelessWidget {
  final Function(bool) onChangeLogin;
  final Function(UserType) onSelectUserRole;

  const AuthScreen({super.key,
    required this.onChangeLogin,
    required this.onSelectUserRole,
  });

  void _handleUserRoleSelection(UserType userType) {
    onSelectUserRole(userType); // Update the selected user role in the parent widget
    onChangeLogin(true); // Update login state to true
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Authentication')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            spacing: 16.0,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Choose your role to continue", style: TextStyle(fontSize: 18),),

              // Add your authentication widgets here
              AppButton(
                onPressed: (){
                 _handleUserRoleSelection(
                  availableUserTypes.where((userType) => userType.messageType == MessageType.client).first,
                 );
              }, text: 'Client'),

              AppButton(onPressed: (){
                _handleUserRoleSelection(availableUserTypes.where((userType) => userType.messageType == MessageType.agent).first);
              }, text: 'Agent'),
            ],
          ),
        ),
      ),
    );
  }
}
