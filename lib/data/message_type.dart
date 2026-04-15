enum MessageType { client, agent }

class UserType {
  MessageType messageType;
  String userKey;

  UserType({required this.messageType, required this.userKey});
}

List<UserType> availableUserTypes = [
  UserType(messageType: MessageType.client, userKey: "Opq4qP_tfuTyyKhqfy2"),
  UserType(messageType: MessageType.agent, userKey: "Opq40nY_fFBCt1AtWPJ"),
];
