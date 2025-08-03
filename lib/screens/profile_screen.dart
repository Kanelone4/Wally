import 'package:flutter/material.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:wally/utils/app_colors.dart';
import 'package:wally/models/user_profile.dart';
import 'package:wally/screens/edit_profile_screen.dart'; // NOUVEL IMPORT

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final userId = _supabaseService.currentUser?.id;
      if (userId != null) {
        _userProfile = await _supabaseService.getUserProfile(userId);
      }
    } catch (e) {
      print('Erreur lors de la récupération du profil: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement du profil: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      await _supabaseService.signOut();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de déconnexion: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _navigateToEditProfile() async {
    final bool? updated = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(initialProfile: _userProfile),
      ),
    );
    if (updated == true) {
      _fetchUserProfile(); // Recharger le profil si des modifications ont été faites
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        actions: [ // NOUVEAU: Bouton d'édition
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.primaryBlue),
            onPressed: _navigateToEditProfile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: AppColors.primaryBlue,
                child: Icon(Icons.person, size: 80, color: AppColors.textLight),
              ),
              const SizedBox(height: 20),
              Text(
                '${_userProfile?.firstName ?? ''} ${_userProfile?.lastName ?? ''}'.trim().isEmpty
                    ? (_userProfile?.email ?? 'Non connecté')
                    : '${_userProfile?.firstName ?? ''} ${_userProfile?.lastName ?? ''}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              if (_userProfile?.firstName != null || _userProfile?.lastName != null)
                const SizedBox(height: 10),
              if (_userProfile?.email != null)
                Text(
                  _userProfile!.email,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textDark.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _signOut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Se déconnecter',
                  style: TextStyle(fontSize: 18, color: AppColors.textLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
