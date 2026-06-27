import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:diamond_photos_submitter/user_data_page.dart';
import 'package:diamond_photos_submitter/utils/AppColors.dart';
import 'package:diamond_photos_submitter/widgets/dashboard_card.dart';
import 'add_patient.dart'; 
import 'providers/auth_provider.dart';
import 'providers/patient_provider.dart';
import 'providers/language_provider.dart';
import 'l10n/localization.dart';
import 'main.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final GlobalKey<UserDataPageState> _userDataPageKey = GlobalKey<UserDataPageState>();

  @override
  void initState() {
    super.initState();
  }

  List<Widget> get _pages => [
    const DashboardView(),
    AddPatient(onSuccess: _onAddPatientSuccess),
    const UserDataPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Callback function to switch to index 2
  void _onAddPatientSuccess(String patientId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userId != null) {
      // Actually fetch the new list from backend so the patient exists
      await Provider.of<PatientProvider>(context, listen: false).fetchPatients(authProvider.userId!);
    }

    setState(() {
      _selectedIndex = 2;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _userDataPageKey.currentState?.loadAndNavigateToPatientDetails(patientId);
    });
  }

  void _logout() {
    Provider.of<AuthProvider>(context, listen: false).logout();
    // main.dart will naturally push us out!
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('logoutConfirmTitle')),
          content: Text(AppLocalizations.of(context).translate('logoutConfirmMessage')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context).translate('cancelButton')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _logout();
              },
              child: Text(AppLocalizations.of(context).translate('logoutConfirmTitle')),
            ),
          ],
        );
      },
    );
  }

  void _deleteAccount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userId != null) {
      bool success = await authProvider.deleteAccount(authProvider.userId!);
      if (success) {
        // La méthode logout de AuthService est déjà appelée en cas de succès
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la suppression du compte.")),
        );
      }
    }
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Supprimer le compte", style: TextStyle(color: Colors.red)),
          content: const Text("Êtes-vous sûr de vouloir supprimer définitivement votre compte ? Cette action est irréversible et supprimera vos accès."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context).translate('cancelButton')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAccount();
              },
              child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.userId;
    
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localization = AppLocalizations.of(context);
    
    final _titles = [
      localization.translate('dashboardTitle'),
      localization.translate('addPatientTitle'),
      localization.translate('patientsTitle'),
    ];

    if (userId == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
          DropdownButtonHideUnderline(
            child: DropdownButton<Locale>(
              value: languageProvider.locale ?? const Locale('fr'),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
              dropdownColor: Colors.white,
              onChanged: (Locale? newLocale) {
                if (newLocale != null) {
                  languageProvider.changeLanguage(newLocale);
                }
              },
              items: const [
                DropdownMenuItem(
                  value: Locale('fr'),
                  child: Text('🇫🇷 FR', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
                DropdownMenuItem(
                  value: Locale('en'),
                  child: Text('🇬🇧 EN', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
                DropdownMenuItem(
                  value: Locale('de'),
                  child: Text('🇩🇪 DE', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: Icon(Icons.account_circle, color: Colors.blue),
            itemBuilder: (context) =>
            [
              PopupMenuItem(value: 'logout', child: Text(localization.translate('logoutConfirmTitle'))),
              const PopupMenuItem(value: 'delete_account', child: Text("Supprimer mon compte", style: TextStyle(color: Colors.red))),
            ],
            onSelected: (value) {
              if (value == 'logout') _confirmLogout();
              if (value == 'delete_account') _confirmDeleteAccount();
            },
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          _buildBottomNavigationItem(Icons.window, localization.translate('dashboardTitle'), 0),
          _buildBottomNavigationItem(Icons.add, localization.translate('addPatientTitle'), 1),
          _buildBottomNavigationItem(Icons.format_list_bulleted, localization.translate('patientsTitle'), 2),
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
class DashboardView extends StatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  _DashboardViewState createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<PatientProvider>(context, listen: false).fetchPatients(auth.userId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final patientProvider = Provider.of<PatientProvider>(context);
    
    if (patientProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final statusCounts = patientProvider.statusCounts;
    
    final localization = AppLocalizations.of(context);
    
    // Using mapping instead of _DashboardItem object
    final List<Map<String, dynamic>> items = [
      {"count": "${statusCounts[0]}", "label": localization.translate('brouillons'), "icon": Image.asset('assets/images/brouillons.png', height: 50)},
      {"count": "${statusCounts[1]}", "label": localization.translate('enPlanification'), "icon": Image.asset('assets/images/en_planification.png', height: 50)},
      {"count": "${statusCounts[2]}", "label": localization.translate('attenteValidation'), "icon": Image.asset('assets/images/attente_validation.png', height: 50)},
      {"count": "${statusCounts[3]}", "label": localization.translate('enProduction'), "icon": Image.asset('assets/images/en_production.png', height: 50)},
      {"count": "${statusCounts[4]}", "label": localization.translate('enTraitement'), "icon": Image.asset('assets/images/en_traitement.png', height: 50)},
      {"count": "${statusCounts[5]}", "label": localization.translate('termine'), "icon": Image.asset('assets/images/complete.png', height: 50)},
    ];

    return Container(
      color: const Color(0xFFF5F7F9),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount;
            double aspectRatio;

            if (constraints.maxWidth >= 1200) {
              crossAxisCount = 6;
              aspectRatio = 1.0;
            } else if (constraints.maxWidth >= 800) {
              crossAxisCount = 3;
              aspectRatio = 1.2;
            } else if (constraints.maxWidth >= 600) {
              crossAxisCount = 3;
              aspectRatio = 1.0;
            } else {
              crossAxisCount = 2;
              aspectRatio = 1.0;
            }

            return GridView.builder(
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return DashboardCard(
                  count: item["count"],
                  label: item["label"],
                  icon: item["icon"],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
