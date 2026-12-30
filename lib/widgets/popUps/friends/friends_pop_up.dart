import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/popUps/friends/services/friends_pop_up_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Pop-up de Amigos (`06 · Pop-ups, Modais e Selects — Bloco 1`).
///
/// Toda lógica de filtro, convites e pedidos é delegada para [IFriendsPopUpService].
class FriendsPopUp extends StatefulWidget {
  final IFriendsPopUpService? service;
  final ValueChanged<FriendEntry>? onChallengeFriend;

  const FriendsPopUp({
    super.key,
    this.service,
    this.onChallengeFriend,
  });

  @override
  State<FriendsPopUp> createState() => _FriendsPopUpState();
}

class _FriendsPopUpState extends State<FriendsPopUp> {
  late final IFriendsPopUpService _service;
  late final bool _ownsService;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? FriendsPopUpService();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _handleAddFriend() {
    final sent = _service.sendFriendRequest(_searchController.text);
    if (sent) {
      _searchController.clear();
      _service.updateSearchQuery('');
    }
  }

  void _handleChallenge(FriendEntry friend) {
    if (widget.onChallengeFriend != null) {
      widget.onChallengeFriend!(friend);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 410,
      maxHeight: 356,
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //? Abas Amigos / Pedidos + Fechar
              SizedBox(
                height: 34.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _FriendsTabPill(
                          label: 'AMIGOS (${_service.onlineCount})',
                          icon: AppIcons.friends,
                          isActive: _service.activeTab == FriendsTab.friends,
                          onTap: () => _service.selectTab(FriendsTab.friends),
                        ),
                        SizedBox(width: 6.w),
                        _FriendsTabPill(
                          label: 'Pedidos',
                          badgeCount: _service.pendingCount,
                          isActive: _service.activeTab == FriendsTab.requests,
                          onTap: () => _service.selectTab(FriendsTab.requests),
                        ),
                      ],
                    ),
                    StarryCloseButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.r),

              //? Campo de busca/adição por código (#0000) ou nome
              SizedBox(
                height: 38.r,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF140C29),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: const Color(0xFF39286B),
                            width: 1.6,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.search,
                              size: 13.r,
                              color: const Color(0xFFB8A6E8),
                            ),
                            SizedBox(width: 7.w),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: _service.updateSearchQuery,
                                onSubmitted: (_) => _handleAddFriend(),
                                style: AppTypography.uiBody(
                                  size: 11,
                                  color: const Color(0xFFFFF9EE),
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: 'Cód. Amigo (#0000) ou Nome...',
                                  hintStyle: AppTypography.uiBody(
                                    size: 11,
                                    color: const Color(0xFF8D7CB8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _handleAddFriend,
                        child: Container(
                          width: 44.w,
                          height: 38.r,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF54C2FF),
                            borderRadius: AppRadius.sharpBorder,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.20),
                              width: AppStroke.hairline,
                            ),
                          ),
                          child: Icon(
                            AppIcons.userPlus,
                            size: 16.r,
                            color: const Color(0xFF120B24),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_service.feedbackMessage != null) ...[
                SizedBox(height: 6.r),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.r,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x2E33E8B2),
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: const Color(0x8833E8B2),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Text(
                    _service.feedbackMessage!,
                    style: AppTypography.uiBold(
                      size: 10,
                      color: const Color(0xFFC7FFEE),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 10.r),

              //? Lista de Amigos ou Pedidos Pendentes
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _service.activeTab == FriendsTab.friends
                      ? _FriendsListView(
                          key: const ValueKey<String>('friends_list'),
                          friends: _service.visibleFriends,
                          onChallenge: _handleChallenge,
                        )
                      : _RequestsListView(
                          key: const ValueKey<String>('requests_list'),
                          requests: _service.pendingRequests,
                          onAccept: _service.acceptRequest,
                          onDecline: _service.declineRequest,
                        ),
                ),
              ),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 200.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}

class _FriendsTabPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final int? badgeCount;
  final bool isActive;
  final VoidCallback onTap;

  const _FriendsTabPill({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 34.r,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color:
                isActive ? const Color(0xFF33E8B2) : const Color(0xFF181033),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: isActive
                  ? Colors.white.withValues(alpha: 0.20)
                  : const Color(0xFF39286B),
              width: isActive ? AppStroke.hairline : 1.6,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13.r,
                  color: isActive
                      ? const Color(0xFF120B24)
                      : const Color(0xFFD7CAF5),
                ),
                SizedBox(width: 5.w),
              ],
              Text(
                label,
                style: AppTypography.uiBold(
                  size: isActive ? 12.5 : 11.5,
                  color: isActive
                      ? const Color(0xFF120B24)
                      : const Color(0xFFD7CAF5),
                ),
              ),
              if (badgeCount != null && badgeCount! > 0) ...[
                SizedBox(width: 5.w),
                Container(
                  width: 18.r,
                  height: 18.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B81),
                    borderRadius: AppRadius.sharpBorder,
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTypography.stat(
                      size: 10,
                      color: const Color(0xFFFFF9EE),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendsListView extends StatelessWidget {
  final List<FriendEntry> friends;
  final ValueChanged<FriendEntry> onChallenge;

  const _FriendsListView({
    super.key,
    required this.friends,
    required this.onChallenge,
  });

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) {
      return Center(
        child: Text(
          'Nenhum duelista encontrado.',
          style: AppTypography.uiBody(size: 11.5),
        ),
      );
    }

    return ListView.separated(
      itemCount: friends.length,
      separatorBuilder: (_, _) => SizedBox(height: 7.r),
      itemBuilder: (context, index) {
        final friend = friends[index];
        return Container(
          height: 50.r,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: const Color(0xFF1E143D),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32.r,
                      height: 32.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF322361),
                        border: Border.all(
                          color: friend.isOnline
                              ? const Color(0xFF33E8B2)
                              : const Color(0xFF5B4A8A),
                          width: 1.8,
                        ),
                      ),
                      child: Icon(
                        AppIcons.crown,
                        size: 14.r,
                        color: friend.isOnline
                            ? const Color(0xFFFFE169)
                            : const Color(0xFF8D7CB8),
                      ),
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  friend.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBold(
                                    size: 11.5,
                                    color: const Color(0xFFFFF9EE),
                                  ),
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                friend.tag,
                                style: AppTypography.bubbleButton(
                                  size: 9.5,
                                  color: const Color(0xFFEAE4F8),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            friend.statusLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBody(
                              size: 9.5,
                              color: friend.isOnline
                                  ? const Color(0xFF33E8B2)
                                  : const Color(0xFF8D7CB8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (friend.isOnline)
                StarryBubbleButton(
                  label: 'DESAFIAR',
                  icon: AppIcons.classic,
                  height: 28,
                  fontSize: 10,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  showBubbleHighlights: false,
                  onTap: () => onChallenge(friend),
                )
              else
                Text(
                  'Offline',
                  style: AppTypography.bubbleButton(
                    size: 9.5,
                    color: const Color(0xFF6E5F96),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RequestsListView extends StatelessWidget {
  final List<FriendRequestEntry> requests;
  final ValueChanged<String> onAccept;
  final ValueChanged<String> onDecline;

  const _RequestsListView({
    super.key,
    required this.requests,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return Center(
        child: Text(
          'Nenhum pedido de amizade pendente.',
          style: AppTypography.uiBody(size: 11.5),
        ),
      );
    }

    return ListView.separated(
      itemCount: requests.length,
      separatorBuilder: (_, _) => SizedBox(height: 7.r),
      itemBuilder: (context, index) {
        final req = requests[index];
        return Container(
          height: 52.r,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: const Color(0xFF1E143D),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: const Color(0x8854C2FF),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          req.name,
                          style: AppTypography.uiBold(size: 11.5),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          req.tag,
                          style: AppTypography.bubbleButton(size: 9.5),
                        ),
                      ],
                    ),
                    Text(
                      req.divisionLabel,
                      style: AppTypography.uiBody(
                        size: 9.5,
                        color: const Color(0xFF54C2FF),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _RequestActionButton(
                    icon: AppIcons.check,
                    background: const Color(0xFF33E8B2),
                    iconColor: const Color(0xFF120B24),
                    onTap: () => onAccept(req.id),
                  ),
                  SizedBox(width: 6.w),
                  _RequestActionButton(
                    icon: AppIcons.close,
                    background: const Color(0xFF4A1A34),
                    iconColor: const Color(0xFFFF9EAE),
                    onTap: () => onDecline(req.id),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RequestActionButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color iconColor;
  final VoidCallback onTap;

  const _RequestActionButton({
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28.r,
          height: 28.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.sharpBorder,
          ),
          child: Icon(icon, size: 14.r, color: iconColor),
        ),
      ),
    );
  }
}
