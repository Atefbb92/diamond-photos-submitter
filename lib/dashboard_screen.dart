import 'package:diamond_photos_submitter/main.dart';
import 'package:diamond_photos_submitter/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:diamond_photos_submitter/user_data_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_patient.dart'; // Importez le fichier pour le formulaire

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final String userId =
      FirebaseAuth.instance.currentUser?.uid ?? "defaultUserId";

  final List<String> _titles = [
    FirebaseAuth.instance.currentUser?.displayName ?? "Tableau de bord",
    "Ajouter un Patient",
    "Patients",
  ];

  late final List<Widget> _pages = [
    DashboardView(),
    AddPatient(onSuccess: _onAddPatientSuccess),
    UserDataPage(userId: userId),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Callback function to switch to index 2
  void _onAddPatientSuccess() {
    setState(() {
      _selectedIndex = 2; // Switch to the "Patients" tab
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Déconnexion'),
          content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _logout();
              },
              child: Text('Déconnexion'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print("eeeeee");
    print(FirebaseAuth.instance.currentUser);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: Color(0xFF2969AC),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.account_circle, color: Colors.blue),
            itemBuilder: (context) =>
            [
              PopupMenuItem(value: 'logout', child: Text('Déconnexion')),
            ],
            onSelected: (value) {
              if (value == 'logout') _confirmLogout();
            },
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          _buildBottomNavigationItem(Icons.window, 'Dashboard', 0),
          _buildBottomNavigationItem(Icons.add, 'Ajouter', 1),
          _buildBottomNavigationItem(Icons.format_list_bulleted, 'Patients', 2),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        onTap: _onItemTapped,
      ),
    );
  }

  BottomNavigationBarItem _buildBottomNavigationItem(IconData icon,
      String label, int index) {
    return BottomNavigationBarItem(
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cercle derrière l'icône si l'élément est sélectionné
          if (_selectedIndex == index)
            Container(
              height: 40, // Taille du cercle
              width: 40, // Taille du cercle
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF05B4B2), // Couleur du cercle
              ),
              child: Icon(
                icon,
                color: Colors.white,
              ),
            ),
          if (_selectedIndex != index)
            Icon(
              icon,
              color: const Color(0xFF2969AC), // Couleur de l'icône lorsqu'il n'est pas sélectionné
            ),
          // Titre sous l'icône

          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF2969AC),
              fontWeight: FontWeight.w600,
            ),
          ),
          // Ligne de soulignement lorsque l'élément est sélectionné
          if (_selectedIndex == index)
            Container(
              height: 4, // Hauteur de la ligne de soulignement
              width: 88, // Largeur de la ligne de soulignement
              color: const Color(0xFF05B4B2),
              margin: const EdgeInsets.only(top: 4),
            ),
        ],
      ),
      label: "", // On masque le label pour éviter le conflit
    );
  }
}
  class DashboardView extends StatelessWidget {
  final List<_DashboardItem> _items = [
    _DashboardItem("0", "Brouillons", Image.asset('assets/images/brouillons.png', height: 50)),
    _DashboardItem("0", "En planification", Image.asset('assets/images/en_planification.png', height: 50)),
    _DashboardItem("0", "En attente de validation", Image.asset('assets/images/attente_validation.png', height: 50)),
    _DashboardItem("0", "En traitement", Image.asset('assets/images/en_traitement.png', height: 50)),
    _DashboardItem("0", "Complétés", Image.asset('assets/images/complete.png', height: 50)),
    _DashboardItem("0", "Archivés", Image.asset('assets/images/brouillons.png', height: 50)),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFFF5F7F9),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          itemCount: _items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),

          itemBuilder: (context, index) {
            final item = _items[index];
            return _buildDashboardCard(item);
          },
        ),
      ),
    );
  }

  Widget _buildDashboardCard(_DashboardItem item) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [AppColors.mintDiamond, AppColors.darkBlueDiamond],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: item.icon,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
            child: Text(
              item.count,
              style: const TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
            child: Text(
              item.label,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardItem {
  final String count;
  final String label;
  final Image icon;

  const _DashboardItem(this.count, this.label, this.icon);
}
