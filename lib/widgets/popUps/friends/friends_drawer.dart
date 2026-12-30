import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/popUps/friends/services/friends_pop_up_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Drawer retrátil lateral direito de Amigos na Home (`07 - Fluxo MLBB · 01`):
/// permite convidar, assistir ou entrar em salas sem sair do lobby.
class FriendsDrawer extends StatefulWidget {
  final IFriendsPopUpService? service;
  final VoidCallback onClose;
  final ValueChanged<FriendEntry> onInviteOrJoinFriend;

  const FriendsDrawer({
    super.key,
    this.service,
    required this.onClose,
    required this.onInviteOrJoinFriend,
  });

  @override
  State<FriendsDrawer> createState() => _FriendsDrawerState();
}

class _FriendsDrawerState extends State<FriendsDrawer> {
  late final IFriendsPopUpService _service;
  late final bool _ownsService;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? FriendsPopUpService.mlbbDrawer();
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

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _service.ownPlayerCode));
    _service.copyOwnCode();
  }

  void _quickAddFriend() {
    final query = _searchController.text.trim();
    _service.sendFriendRequest(query.isEmpty ? '#4820' : query);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 316.w,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF01C123A), Color(0xFA110926)],
        ),
        border: Border(
          left: BorderSide(
            color: Color(0x557EFFD9),
            width: 1.3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xB3090514),
            blurRadius: 28,
            offset: Offset(-8, 0),
          ),
        ],
      ),
      child: SafeArea(
        left: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 10.r, 12.w, 10.r),
          child: ListenableBuilder(
            listenable: _service,
            builder: (context, _) {
              final tab = _service.activeTab;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //? Cabeçalho: Amigos + 4 ONLINE + Adicionar + Fechar
                  Row(
                    children: [
                      Icon(
                        AppIcons.friends,
                        size: 16.r,
                        color: const Color(0xFF7EFFD9),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Amigos',
                        style: AppTypography.sectionTitle(
                          size: 16,
                          color: Colors.white,
                        ).copyWith(letterSpacing: 0.2),
                      ),
                      SizedBox(width: 7.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.r,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x3814B88A),
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(
                            color: const Color(0x8863FFD0),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Text(
                          '${_service.onlineCount} ONLINE',
                          style: AppTypography.uiBold(
                            size: 8.5,
                            color: const Color(0xFF9EFFE0),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _DrawerIconBox(
                        icon: AppIcons.userPlus,
                        tooltip: 'Adicionar Amigo',
                        onTap: _quickAddFriend,
                      ),
                      SizedBox(width: 6.w),
                      _DrawerIconBox(
                        icon: AppIcons.close,
                        tooltip: 'Fechar Drawer',
                        onTap: widget.onClose,
                      ),
                    ],
                  ),
                  SizedBox(height: 8.r),

                  //? Abas: Online (N) | Pedidos [N] | Recentes
                  Row(
                    children: [
                      Expanded(
                        child: _DrawerTabPill(
                          label: 'Online (${_service.onlineCount})',
                          isActive: tab == FriendsTab.friends,
                          onTap: () => _service.selectTab(FriendsTab.friends),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: _DrawerTabPill(
                          label: 'Pedidos',
                          badgeCount: _service.pendingCount,
                          isActive: tab == FriendsTab.requests,
                          onTap: () => _service.selectTab(FriendsTab.requests),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: _DrawerTabPill(
                          label: 'Recentes',
                          isActive: tab == FriendsTab.recent,
                          onTap: () => _service.selectTab(FriendsTab.recent),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.r),

                  //? Busca: Buscar amigo ou #tag...
                  Container(
                    height: 28.r,
                    padding: EdgeInsets.symmetric(horizontal: 9.w),
                    decoration: BoxDecoration(
                      color: const Color(0xB3120B24),
                      borderRadius: BorderRadius.circular(7.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: AppStroke.hairline,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: _service.updateSearchQuery,
                            maxLines: 1,
                            cursorColor: const Color(0xFF7EFFD9),
                            style: AppTypography.uiBody(
                              size: 9.5,
                              color: Colors.white,
                            ).copyWith(height: 1.0),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: 'Buscar amigo ou #tag...',
                              hintStyle: AppTypography.uiBody(
                                size: 9.5,
                                color: const Color(0xFFA698CC),
                              ).copyWith(height: 1.0),
                            ),
                          ),
                        ),
                        Icon(
                          AppIcons.search,
                          size: 12.r,
                          color: const Color(0xFFD8D0EC),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.r),

                  //? Lista dinâmica da aba selecionada
                  Expanded(
                    child: switch (tab) {
                      FriendsTab.friends => _buildFriendsList(
                          _service.visibleFriends,
                          highlightFirst: true,
                        ),
                      FriendsTab.recent => _buildFriendsList(
                          _service.recentDuelists,
                          highlightFirst: false,
                        ),
                      FriendsTab.requests => _buildRequestsList(),
                    },
                  ),

                  //? Feedback rápido (se houver)
                  if (_service.feedbackMessage != null) ...[
                    SizedBox(height: 5.r),
                    Text(
                      _service.feedbackMessage!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.uiBold(
                        size: 9,
                        color: const Color(0xFF7EFFD9),
                      ),
                    ),
                  ],
                  SizedBox(height: 6.r),

                  //? Rodapé: Seu código: #0482 | Copiar ID
                  Container(
                    height: 30.r,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      color: const Color(0xB3191036),
                      borderRadius: BorderRadius.circular(7.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                        width: AppStroke.hairline,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                AppIcons.sparkles,
                                size: 12.r,
                                color: const Color(0xFFDF9EFF),
                              ),
                              SizedBox(width: 5.w),
                              Flexible(
                                child: Text(
                                  'Seu código: ${_service.ownPlayerCode}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBold(
                                    size: 9.5,
                                    color: const Color(0xFFE7DDFC),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6.w),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _copyCode,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.copy,
                                  size: 11.r,
                                  color: const Color(0xFF63FFD0),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  _service.ownCodeCopied
                                      ? 'Copiado!'
                                      : 'Copiar ID',
                                  style: AppTypography.bubbleButton(
                                    size: 10.5,
                                    color: const Color(0xFF63FFD0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFriendsList(
    List<FriendEntry> friends, {
    required bool highlightFirst,
  }) {
    if (friends.isEmpty) {
      return Center(
        child: Text(
          'Nenhum duelista encontrado.',
          style: AppTypography.uiBody(
            size: 10.5,
            color: const Color(0xFFA698CC),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: friends.length,
      separatorBuilder: (_, _) => SizedBox(height: 6.r),
      itemBuilder: (context, index) {
        final friend = friends[index];
        final featured = highlightFirst && index == 0;
        return _DrawerFriendCard(
          friend: friend,
          featured: featured,
          onActionTap: () => widget.onInviteOrJoinFriend(friend),
        );
      },
    );
  }

  Widget _buildRequestsList() {
    final requests = _service.pendingRequests;
    if (requests.isEmpty) {
      return Center(
        child: Text(
          'Sem pedidos pendentes.',
          style: AppTypography.uiBody(
            size: 10.5,
            color: const Color(0xFFA698CC),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: requests.length,
      separatorBuilder: (_, _) => SizedBox(height: 6.r),
      itemBuilder: (context, index) {
        final req = requests[index];
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.r),
          decoration: BoxDecoration(
            color: const Color(0xB3221545),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            req.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBold(
                              size: 10.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          req.tag,
                          style: AppTypography.uiBody(
                            size: 9,
                            color: const Color(0xFFA698CC),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      req.divisionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        size: 9,
                        color: const Color(0xFF9EFFE0),
                      ).copyWith(height: 1.1),
                    ),
                  ],
                ),
              ),
              _DrawerIconBox(
                icon: AppIcons.check,
                tooltip: 'Aceitar pedido',
                color: const Color(0xFF33E8B2),
                onTap: () => _service.acceptRequest(req.id),
              ),
              SizedBox(width: 5.w),
              _DrawerIconBox(
                icon: AppIcons.close,
                tooltip: 'Recusar pedido',
                color: const Color(0xFFFF788B),
                onTap: () => _service.declineRequest(req.id),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DrawerFriendCard extends StatelessWidget {
  final FriendEntry friend;
  final bool featured;
  final VoidCallback onActionTap;

  const _DrawerFriendCard({
    required this.friend,
    required this.featured,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isJoin = friend.activityKind == FriendActivityKind.customRoom;
    final isSpectate = friend.activityKind == FriendActivityKind.inDuel;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.r),
      decoration: BoxDecoration(
        gradient: featured
            ? const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0x5214B88A), Color(0x441B1238)],
              )
            : null,
        color: featured ? null : const Color(0xA620143D),
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(
          color: featured
              ? const Color(0xAA4DFFBE)
              : Colors.white.withValues(alpha: 0.17),
          width: featured ? 1.1 : AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30.r,
            height: 30.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xCC160E2E),
              borderRadius: BorderRadius.circular(7.r),
              border: Border.all(
                color: friend.avatarAccent.withValues(alpha: 0.75),
                width: 1.2,
              ),
            ),
            child: Text(
              friend.avatarInitial,
              style: AppTypography.sectionTitle(
                size: 13.5,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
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
                          size: 10.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      friend.divisionLabel,
                      style: AppTypography.uiBold(
                        size: 8.5,
                        color: friend.avatarAccent,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.r),
                Row(
                  children: [
                    Container(
                      width: 5.5.r,
                      height: 5.5.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSpectate
                            ? const Color(0xFFFFC14D)
                            : (friend.isOnline
                                ? const Color(0xFF33E8B2)
                                : const Color(0xFF7B7099)),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        friend.statusLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBody(
                          size: 8.5,
                          color: const Color(0xFFC4B6E3),
                        ).copyWith(height: 1.0),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 5.w),
          ElementMedallionBadge(
            assetPath: friend.elementAssetPath,
            size: 15,
            showGlow: false,
            borderWidth: 1.0,
          ),
          SizedBox(width: 6.w),
          if (featured)
            StarryBubbleButton(
              label: friend.actionLabel,
              width: 62,
              height: 24,
              fontSize: 9.5,
              useExcalifont: false,
              showBubbleHighlights: false,
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              onTap: onActionTap,
            )
          else
            MouseRegion(
              cursor: friend.isOnline
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: GestureDetector(
                onTap: friend.isOnline ? onActionTap : null,
                child: Container(
                  width: 58.w,
                  height: 24.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isJoin
                        ? const Color(0x4414B88A)
                        : const Color(0xCC2C1D54),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: isJoin
                          ? const Color(0xAA4DFFBE)
                          : Colors.white.withValues(alpha: 0.24),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Text(
                    friend.actionLabel,
                    style: AppTypography.uiBold(
                      size: 9,
                      color: isJoin
                          ? const Color(0xFF9EFFE0)
                          : const Color(0xFFE7DDFC),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DrawerTabPill extends StatelessWidget {
  final String label;
  final int badgeCount;
  final bool isActive;
  final VoidCallback onTap;

  const _DrawerTabPill({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 26.r,
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? null : const Color(0xB3221545),
            gradient: isActive
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: isActive
                  ? const Color(0xDDFFFFFF)
                  : Colors.white.withValues(alpha: 0.18),
              width: AppStroke.hairline,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.uiBold(
                    size: 9.5,
                    color: isActive ? Colors.white : const Color(0xFFD8D0EC),
                  ),
                ),
                if (badgeCount > 0) ...[
                  SizedBox(width: 4.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.5.w,
                      vertical: 1.r,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D79),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppTypography.stat(
                        size: 8,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerIconBox extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _DrawerIconBox({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 24.r,
            height: 24.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xB3281A4F),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
                width: AppStroke.hairline,
              ),
            ),
            child: Icon(icon, size: 13.r, color: color),
          ),
        ),
      ),
    );
  }
}
