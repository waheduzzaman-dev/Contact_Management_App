import 'package:flutter/material.dart';

import '../Model/contact.dart';
import '../db/database_helper.dart';
import 'add_contact.dart';
import 'edit_contact.dart';
import 'settings.dart';

class TaskHomepage extends StatefulWidget {
  final ThemeMode currentTheme;
  final Function(ThemeMode) onThemeChanged;

  const TaskHomepage({
    super.key,
    required this.currentTheme,
    required this.onThemeChanged,
  });

  @override
  State<TaskHomepage> createState() => _TaskHomepageState();
}

class _TaskHomepageState extends State<TaskHomepage> {
  final TextEditingController searchController = TextEditingController();

  final FocusNode searchFocusNode = FocusNode();

  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];

  bool isLoading = true;
  bool showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();

    searchController.addListener(searchContacts);
    loadContacts();
  }

  @override
  void dispose() {
    searchController.removeListener(searchContacts);
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  // =========================
  // LOAD CONTACTS
  // =========================

  Future<void> loadContacts() async {
    try {
      final data = showFavoritesOnly
          ? await DatabaseHelper.instance.getFavoriteContacts()
          : await DatabaseHelper.instance.getContacts();

      if (!mounted) return;

      setState(() {
        contacts = data;
        filteredContacts = data;
        isLoading = false;
      });

      searchContacts();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load contacts: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // SEARCH
  // =========================

  void searchContacts() {
    final query = searchController.text.toLowerCase().trim();

    if (!mounted) return;

    setState(() {
      if (query.isEmpty) {
        filteredContacts = List.from(contacts);
      } else {
        filteredContacts = contacts.where((contact) {
          return contact.name.toLowerCase().contains(query) ||
              contact.phone.toLowerCase().contains(query) ||
              contact.email.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  // =========================
  // TOP SEARCH BUTTON
  // =========================

  void openSearch() {
    searchFocusNode.requestFocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Type a name, phone or email to search'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // =========================
  // SORT A-Z
  // =========================

  void sortAZ() {
    setState(() {
      filteredContacts.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    });
  }

  // =========================
  // SORT Z-A
  // =========================

  void sortZA() {
    setState(() {
      filteredContacts.sort(
        (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
      );
    });
  }

  // =========================
  // CLEAR SEARCH
  // =========================

  void clearSearch() {
    searchController.clear();

    searchFocusNode.unfocus();

    setState(() {
      filteredContacts = List.from(contacts);
    });
  }

  // =========================
  // TOP THREE DOT MENU
  // =========================

  void showTopMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),

              const Text(
                'Contact Options',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              ListTile(
                leading: const Icon(
                  Icons.sort_by_alpha,
                  color: Color(0xFF5146D8),
                ),
                title: const Text('Sort A-Z'),
                onTap: () {
                  Navigator.pop(context);
                  sortAZ();
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.sort_by_alpha,
                  color: Color(0xFF5146D8),
                ),
                title: const Text('Sort Z-A'),
                onTap: () {
                  Navigator.pop(context);
                  sortZA();
                },
              ),

              ListTile(
                leading: const Icon(Icons.clear_all, color: Colors.red),
                title: const Text('Clear Search'),
                onTap: () {
                  Navigator.pop(context);
                  clearSearch();
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // =========================
  // ADD CONTACT
  // =========================

  Future<void> addContact() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddContact()),
    );

    if (result == true) {
      await loadContacts();
    }
  }

  // =========================
  // EDIT CONTACT
  // =========================

  Future<void> editContact(Contact contact) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditContact(contact: contact)),
    );

    if (result == true) {
      await loadContacts();
    }
  }

  // =========================
  // FAVORITE
  // =========================

  Future<void> toggleFavorite(Contact contact) async {
    if (contact.id == null) return;

    try {
      final updatedContact = Contact(
        id: contact.id,
        name: contact.name,
        phone: contact.phone,
        email: contact.email,
        address: contact.address,
        isFavorite: !contact.isFavorite,
      );

      await DatabaseHelper.instance.updateContact(updatedContact);

      await loadContacts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updatedContact.isFavorite
                ? '${contact.name} added to favorites'
                : '${contact.name} removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Favorite update failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // DELETE
  // =========================

  Future<void> deleteContact(Contact contact) async {
    if (contact.id == null) return;

    try {
      await DatabaseHelper.instance.deleteContact(contact.id!);

      await loadContacts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${contact.name} deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // DELETE CONFIRMATION
  // =========================

  Future<void> confirmDelete(Contact contact) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Contact'),
          content: Text(
            'Are you sure you want to delete '
            '${contact.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await deleteContact(contact);
    }
  }

  // =========================
  // DRAWER ADD
  // =========================

  Future<void> openAddFromDrawer() async {
    Navigator.pop(context);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddContact()),
    );

    if (result == true) {
      await loadContacts();
    }
  }

  // =========================
  // FAVORITES
  // =========================

  Future<void> openFavorites() async {
    Navigator.pop(context);

    setState(() {
      showFavoritesOnly = true;
      isLoading = true;
    });

    await loadContacts();
  }

  // =========================
  // ALL CONTACTS
  // =========================

  Future<void> openAllContacts() async {
    Navigator.pop(context);

    setState(() {
      showFavoritesOnly = false;
      isLoading = true;
    });

    await loadContacts();
  }

  // =========================
  // SETTINGS
  // =========================

  void openSettings() {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsPage(
          currentTheme: widget.currentTheme,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  // =========================
  // ABOUT APP
  // =========================

  void showAboutApp() {
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'About App',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contact Management',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 8),

              Text(
                'A simple and easy contact management application.',
                style: TextStyle(color: Colors.grey),
              ),

              SizedBox(height: 20),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.email_outlined, color: Color(0xFF5146D8)),
                  SizedBox(width: 12),
                  Expanded(child: Text('anik15-5544@diu.edu.bd')),
                ],
              ),

              SizedBox(height: 12),

              Row(
                children: [
                  Icon(Icons.phone_outlined, color: Color(0xFF5146D8)),
                  SizedBox(width: 12),
                  Text('+880 1518382003'),
                ],
              ),

              SizedBox(height: 20),

              Text('Version 1.0', style: TextStyle(color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),

        title: Text(
          showFavoritesOnly ? 'Favorites' : 'My Contacts',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),

        actions: [
          // TOP SEARCH
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: openSearch,
          ),

          // TOP THREE DOT
          IconButton(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert),
            onPressed: showTopMenu,
          ),
        ],
      ),

      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                color: const Color(0xFF5146D8),

                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.groups, color: Colors.white, size: 55),

                    SizedBox(height: 15),

                    Text(
                      'My Contacts',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 5),

                    Text(
                      'Manage your friends easily',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),

              // MY CONTACTS
              ListTile(
                leading: const Icon(Icons.people, color: Color(0xFF5146D8)),
                title: const Text('My Contacts'),
                selected: !showFavoritesOnly,
                selectedTileColor: const Color(0xFFE9E7FF),
                onTap: openAllContacts,
              ),

              // FAVORITES
              ListTile(
                leading: const Icon(Icons.star, color: Colors.amber),
                title: const Text('Favorites'),
                selected: showFavoritesOnly,
                selectedTileColor: const Color(0xFFE9E7FF),
                onTap: openFavorites,
              ),

              // ADD CONTACT
              ListTile(
                leading: const Icon(Icons.person_add),
                title: const Text('Add Contact'),
                onTap: openAddFromDrawer,
              ),

              const Divider(),

              // ABOUT
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About App'),
                onTap: showAboutApp,
              ),

              // SETTINGS
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: openSettings,
              ),
            ],
          ),
        ),
      ),

      body: Column(
        children: [
          // SEARCH BOX
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),

            child: TextField(
              controller: searchController,

              focusNode: searchFocusNode,

              decoration: InputDecoration(
                hintText: 'Search contacts...',

                prefixIcon: const Icon(Icons.search),

                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: clearSearch,
                      )
                    : const Icon(Icons.search),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          // CONTACT LIST
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredContacts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(
                          showFavoritesOnly
                              ? Icons.star_border
                              : Icons.contact_page_outlined,

                          size: 90,

                          color: Colors.indigo.shade100,
                        ),

                        const SizedBox(height: 20),

                        Text(
                          showFavoritesOnly
                              ? 'No favorite contacts'
                              : contacts.isEmpty
                              ? 'No contacts yet'
                              : 'No contacts found',

                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadContacts,

                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),

                      itemCount: filteredContacts.length,

                      itemBuilder: (context, index) {
                        final contact = filteredContacts[index];

                        final firstLetter = contact.name.isNotEmpty
                            ? contact.name[0].toUpperCase()
                            : '?';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),

                          elevation: 2,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),

                          child: ListTile(
                            // CARD CLICK = EDIT
                            onTap: () {
                              editContact(contact);
                            },

                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),

                            leading: CircleAvatar(
                              radius: 25,

                              backgroundColor: const Color(0xFFE9E7FF),

                              child: Text(
                                firstLetter,

                                style: const TextStyle(
                                  color: Color(0xFF5146D8),
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            title: Text(
                              contact.name,

                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                const SizedBox(height: 4),

                                Text(contact.phone),

                                if (contact.email.isNotEmpty)
                                  Text(contact.email),
                              ],
                            ),

                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,

                              children: [
                                // FAVORITE
                                IconButton(
                                  icon: Icon(
                                    contact.isFavorite
                                        ? Icons.star
                                        : Icons.star_border,

                                    color: contact.isFavorite
                                        ? Colors.amber
                                        : Colors.grey,
                                  ),

                                  onPressed: () {
                                    toggleFavorite(contact);
                                  },
                                ),

                                // DELETE
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert),

                                  onSelected: (value) {
                                    if (value == 'delete') {
                                      confirmDelete(contact);
                                    }
                                  },

                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'delete',

                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),

                                          SizedBox(width: 12),

                                          Text('Delete'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),

      // =========================
      // ADD BUTTON
      // =========================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF5146D8),

        onPressed: addContact,

        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
