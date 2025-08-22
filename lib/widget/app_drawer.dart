import 'package:flutter/material.dart';
// Removed: import 'package:flutter_svg/flutter_svg.dart'; // No longer needed for Material Icons
import 'package:tvapp/screens/direct_upload.dart';
import 'package:tvapp/screens/view_direct_uploaded.dart';
import 'package:tvapp/screens/view_uploaded_file.dart';
import 'package:tvapp/login_page.dart'; // Import LoginPage for logout
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';



String _getInitials(String? fullName) {
  if (fullName == null || fullName.trim().isEmpty) return '';

  List<String> names = fullName.trim().split(' ');
  String first = names.isNotEmpty ? names[0][0].toUpperCase() : '';
  String last = names.length > 1 ? names[1][0].toUpperCase() : '';

  return first + last;
}

// Common Drawer for both Admin and Reporter
class AppDrawer extends StatelessWidget {

  final String userName;

  const AppDrawer({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          SizedBox(
            height: 180, // You can adjust this
            child: UserAccountsDrawerHeader(
              accountName: Text(userName),
              accountEmail: null,
              currentAccountPicture: LayoutBuilder(
                builder: (context, constraints) {
                  double maxSize = constraints.maxHeight * 0.6; // Avatar fits safely
                  return CircleAvatar(
                    radius: maxSize / 2,
                    backgroundColor: Colors.white,
                    child: Text(
                      _getInitials(userName),
                      style: TextStyle(
                        fontSize: maxSize * 0.45, // Font size relative to avatar
                        color: Colors.blue,
                      ),
                    ),
                  );
                },
              ),
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('lib/images/new_background.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
    leading: SvgPicture.asset(
      'lib/images/direct_upload.svg',
      height: 24, // size of the icon
      width: 24,
       // optional: match theme
    ),
    title: const Text('Direct Upload',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),),
    onTap: () {
    Navigator.pop(context); // Close the drawer
    Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const DirectUploadFilePage()),
    );
    },
    ),
      ),
      Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
            leading: SvgPicture.asset('lib/images/view_uploaded.svg',
              height: 24, // size of the icon
              width: 24,
            ), // Reverted to Material Icon
            title: const Text('View Direct Uploaded',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),),
            onTap: () {
              Navigator.pop(context); // Close the drawer
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ViewDirectUploadedPage()));
            },
          ),
      ),
          // ListTile(
          //   leading: const Icon(Icons.cloud_upload), // Reverted to Material Icon
          //   title: const Text('Upload Document'),
          //   onTap: () {
          //     Navigator.pop(context); // Close the drawer
          //     Navigator.push(context, MaterialPageRoute(builder: (context) => const UploadFilePage()));
          //   },
          // ),
      Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
            leading: SvgPicture.asset('lib/images/assignment.svg',
              height: 24, // size of the icon
              width: 24,
            ), // Reverted to Material Icon
            title: const Text('View Assignments',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),),
            onTap: () {
              Navigator.pop(context); // Close the drawer
              Navigator.push(context, MaterialPageRoute(builder: (context) => ViewUploadedFilePage(userRole: userName)));
            },
          ),
      ),

      // Card(
      //   elevation: 2,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      //   child: ListTile(
      //       leading: SvgPicture.asset('lib/images/setting.svg',
      //       height: 32,
      //       width: 32,
      //       ), // Reverted to Material Icon
      //       title: const Text('Settings',
      //         style: TextStyle(
      //           fontSize: 16,
      //           fontWeight: FontWeight.bold,
      //         ),),
      //       onTap: () {
      //         Navigator.of(context).push(
      //           MaterialPageRoute(builder: (context) => const SettingPage()),
      //         );
      //       },
      //     ),
      // ),
      Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
            leading: SvgPicture.asset('lib/images/logout.svg',
            height: 26,
                width: 26,
            ),
            title: const Text('Logout',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),),
            onTap: () async {
              final storage = FlutterSecureStorage();
              await storage.deleteAll();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                    (route) => false,
              );
            },
          ),
      ),


        ],
      ),
    );
  }
}
