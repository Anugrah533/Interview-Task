import 'package:flutter/material.dart';
import 'package:totalx_task/model/user_model.dart';

import 'package:cached_network_image/cached_network_image.dart';

class UserListItem extends StatelessWidget {
  final UserModel user;
  UserListItem(this.user);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: user.imageUrl != null
          ? CircleAvatar(
        backgroundImage: CachedNetworkImageProvider(user.imageUrl!),
      )
          : CircleAvatar(child: Icon(Icons.person)),
      title: Text(user.name),
      subtitle: Text('Phone: ${user.phone} | Age: ${user.age}'),
    );
  }
}
