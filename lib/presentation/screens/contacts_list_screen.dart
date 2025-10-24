import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/debouncer.dart';
import '../bloc/contact_bloc.dart';
import '../bloc/contact_event.dart';
import '../bloc/contact_state.dart';
import '../widgets/contact_list_item.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_widget.dart';
import 'contact_details_screen.dart';
import 'contact_form_screen.dart';

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 500);
  final ScrollController _scrollController = ScrollController();
  bool _isSearching = false;
  bool _showFab = true;
  late AnimationController _fabAnimationController;
  late AnimationController _searchAnimationController;
  late Animation<double> _fabAnimation;
  late Animation<double> _searchAnimation;

  @override
  void initState() {
    super.initState();
    context.read<ContactBloc>().add(LoadContactsEvent());

    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _searchAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );
    _searchAnimation = CurvedAnimation(
      parent: _searchAnimationController,
      curve: Curves.easeInOutCubic,
    );

    _fabAnimationController.forward();

    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && _showFab) {
        setState(() => _showFab = false);
      } else if (_scrollController.offset <= 100 && !_showFab) {
        setState(() => _showFab = true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    _scrollController.dispose();
    _fabAnimationController.dispose();
    _searchAnimationController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debouncer.run(() {
      if (query.trim().isEmpty) {
        context.read<ContactBloc>().add(LoadContactsEvent());
      } else {
        context.read<ContactBloc>().add(SearchContactsEvent(query));
      }
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchAnimationController.forward();
      } else {
        _searchAnimationController.reverse();
        _searchController.clear();
        context.read<ContactBloc>().add(LoadContactsEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Modern Gradient AppBar with Search
          SliverAppBar(
            expandedHeight: 200,
            floating: true,
            pinned: true,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary,
                      colorScheme.tertiary,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Animated Background Pattern
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1,
                        child: CustomPaint(
                          painter: _CirclePatternPainter(),
                        ),
                      ),
                    ),
                    // Title and Stats
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 70,
                      child: BlocBuilder<ContactBloc, ContactState>(
                        builder: (context, state) {
                          int contactCount = 0;
                          if (state is ContactsLoaded) {
                            contactCount = state.contacts.length;
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'My Contacts',
                                style: TextStyle(
                                  fontSize: isTablet ? 48 : 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10,
                                      color: Colors.black.withOpacity(0.3),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$contactCount ${contactCount == 1 ? 'Contact' : 'Contacts'}',
                                style: TextStyle(
                                  fontSize: isTablet ? 20 : 16,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _buildSearchBar(colorScheme),
              ),
            ),
          ),

          // Content
          BlocConsumer<ContactBloc, ContactState>(
            listener: (context, state) {
              if (state is ContactError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text(state.message)),
                      ],
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is ContactLoading) {
                return _buildLoadingShimmer(isTablet);
              }

              if (state is ContactsLoaded) {
                if (state.contacts.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyStateWidget(
                      message: 'No contacts yet',
                      subtitle: 'Tap + to add your first contact',
                    ),
                  );
                }

                return _buildContactsList(state.contacts, isTablet, colorScheme);
              }

              if (state is ContactSearching) {
                return _buildLoadingShimmer(isTablet);
              }

              if (state is ContactSearchResults) {
                if (state.contacts.isEmpty) {
                  return SliverFillRemaining(
                    child: EmptyStateWidget(
                      message: 'No results found',
                      subtitle: 'Try searching with different keywords',
                      icon: Icons.search_off,
                    ),
                  );
                }

                return _buildContactsList(state.contacts, isTablet, colorScheme);
              }

              if (state is ContactError) {
                return SliverFillRemaining(
                  child: ErrorDisplayWidget(
                    message: state.message,
                    onRetry: () {
                      context.read<ContactBloc>().add(LoadContactsEvent());
                    },
                  ),
                );
              }

              return const SliverFillRemaining(
                child: EmptyStateWidget(
                  message: 'No contacts yet',
                  subtitle: 'Tap + to add your first contact',
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: AnimatedScale(
          scale: _showFab ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: FloatingActionButton.extended(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      BlocProvider.value(
                    value: context.read<ContactBloc>(),
                    child: const ContactFormScreen(),
                  ),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      )),
                      child: child,
                    );
                  },
                ),
              );

              if (result == true && mounted) {
                if (!context.mounted) return;
                context.read<ContactBloc>().add(LoadContactsEvent());
              }
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Contact'),
            elevation: 8,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ColorScheme colorScheme) {
    return AnimatedBuilder(
      animation: _searchAnimation,
      builder: (context, child) {
        return Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search contacts...',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.search_rounded, color: colorScheme.primary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ContactBloc>().add(LoadContactsEvent());
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContactsList(List<dynamic> contacts, bool isTablet, ColorScheme colorScheme) {
    if (isTablet) {
      // Grid layout for tablets
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final contact = contacts[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: ContactListItem(
                  contact: contact,
                  onTap: () => _navigateToDetails(contact.id),
                ),
              );
            },
            childCount: contacts.length,
          ),
        ),
      );
    } else {
      // List layout for phones
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final contact = contacts[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 200 + (index * 30)),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 50 * (1 - value)),
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: ContactListItem(
                  contact: contact,
                  onTap: () => _navigateToDetails(contact.id),
                ),
              );
            },
            childCount: contacts.length,
          ),
        ),
      );
    }
  }

  Widget _buildLoadingShimmer(bool isTablet) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: -1.0, end: 2.0),
                        duration: const Duration(milliseconds: 1500),
                        builder: (context, value, child) {
                          return FractionallySizedBox(
                            widthFactor: 0.3,
                            alignment: Alignment(value, 0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.grey.shade200,
                                    Colors.grey.shade100,
                                    Colors.grey.shade200,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        onEnd: () {
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: 8,
        ),
      ),
    );
  }

  void _navigateToDetails(String contactId) async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            BlocProvider.value(
          value: context.read<ContactBloc>(),
          child: ContactDetailsScreen(contactId: contactId),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
              child: child,
            ),
          );
        },
      ),
    );

    // Reload contacts list when coming back from details screen
    if (mounted && context.mounted) {
      context.read<ContactBloc>().add(LoadContactsEvent());
    }
  }
}

// Custom Painter for Background Pattern
class _CirclePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.8, size.height * 0.3),
        50.0 + (i * 30),
        paint,
      );
    }

    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.2, size.height * 0.7),
        30.0 + (i * 25),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
