import 'package:flutter/material.dart';

import '../../app/locaja_app.dart';
import '../../data/repositorio_aplicacao.dart';
import '../../theme/app_theme.dart';

class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.currentPage,
    required this.currentRole,
    required this.onNavigate,
    required this.onLogout,
    required this.onOpenMenu,
    required this.onOpenSettings,
  });

  final AppPage currentPage;
  final PerfilAcesso? currentRole;
  final ValueChanged<AppPage> onNavigate;
  final VoidCallback onLogout;
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: compact ? primary : Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: compact ? 80 : 100,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: compact ? primary : AppColors.border,
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Logo(
                          onTap: () => onNavigate(AppPage.home),
                          corTexto: compact ? Colors.white : primary,
                        ),
                        const Spacer(),
                        if (compact)
                          IconTheme(
                            data: const IconThemeData(color: Colors.white),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Configurações',
                                  onPressed: onOpenSettings,
                                  icon: const Icon(Icons.settings_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Abrir menu',
                                  onPressed: onOpenMenu,
                                  icon: const Icon(Icons.menu),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          _NavButton(
                            label: 'Início',
                            page: AppPage.home,
                            currentPage: currentPage,
                            onNavigate: onNavigate,
                          ),
                          _NavButton(
                            label: 'Motos',
                            page: AppPage.motos,
                            currentPage: currentPage,
                            onNavigate: onNavigate,
                          ),
                          _NavButton(
                            label: 'Simulação',
                            page: AppPage.simulacao,
                            currentPage: currentPage,
                            onNavigate: onNavigate,
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => onNavigate(
                              currentRole == PerfilAcesso.cliente
                                  ? AppPage.perfilCliente
                                  : currentRole == PerfilAcesso.administrador
                                  ? AppPage.painelAdmin
                                  : currentRole == PerfilAcesso.vendedor
                                  ? AppPage.painelVendedor
                                  : AppPage.entrar,
                            ),
                            icon: Icon(
                              currentRole == null
                                  ? Icons.person_outline
                                  : currentRole == PerfilAcesso.cliente
                                  ? Icons.account_circle_outlined
                                  : Icons.admin_panel_settings_outlined,
                              size: 18,
                            ),
                            label: Text(
                              currentRole == PerfilAcesso.cliente
                                  ? 'Meu perfil'
                                  : currentRole == PerfilAcesso.administrador
                                  ? 'Painel'
                                  : currentRole == PerfilAcesso.vendedor
                                  ? 'Vendedor'
                                  : 'Entrar',
                            ),
                          ),
                          if (currentRole != null)
                            IconButton(
                              tooltip: 'Sair',
                              onPressed: onLogout,
                              icon: const Icon(Icons.logout),
                            ),
                          IconButton(
                            tooltip: 'Configurações',
                            onPressed: onOpenSettings,
                            icon: const Icon(Icons.settings_outlined),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => onNavigate(AppPage.motos),
                            child: const Text('Alugar agora'),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MobileMenu extends StatelessWidget {
  const MobileMenu({
    super.key,
    required this.currentPage,
    required this.currentRole,
    required this.onNavigate,
    required this.onLogout,
  });

  final AppPage currentPage;
  final PerfilAcesso? currentRole;
  final ValueChanged<AppPage> onNavigate;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: _Logo(
                onTap: () => onNavigate(AppPage.home),
                corTexto: AppColors.primary,
              ),
            ),
            const Divider(height: 1),
            _MenuTile(
              icon: Icons.home_outlined,
              label: 'Início',
              selected: currentPage == AppPage.home,
              onTap: () => onNavigate(AppPage.home),
            ),
            _MenuTile(
              icon: Icons.two_wheeler,
              label: 'Motos',
              selected: currentPage == AppPage.motos,
              onTap: () => onNavigate(AppPage.motos),
            ),
            _MenuTile(
              icon: Icons.calculate_outlined,
              label: 'Simulação',
              selected: currentPage == AppPage.simulacao,
              onTap: () => onNavigate(AppPage.simulacao),
            ),
            if (currentRole == null)
              _MenuTile(
                icon: Icons.person_outline,
                label: 'Entrar',
                selected: currentPage == AppPage.entrar,
                onTap: () => onNavigate(AppPage.entrar),
              )
            else
              _MenuTile(
                icon: currentRole == PerfilAcesso.cliente
                    ? Icons.account_circle_outlined
                    : Icons.admin_panel_settings_outlined,
                label: currentRole == PerfilAcesso.cliente
                    ? 'Meu perfil'
                    : currentRole == PerfilAcesso.vendedor
                    ? 'Painel do vendedor'
                    : 'Painel administrativo',
                selected:
                    currentPage == AppPage.perfilCliente ||
                    currentPage == AppPage.painelAdmin ||
                    currentPage == AppPage.painelVendedor,
                onTap: () => onNavigate(
                  currentRole == PerfilAcesso.cliente
                      ? AppPage.perfilCliente
                      : currentRole == PerfilAcesso.vendedor
                      ? AppPage.painelVendedor
                      : AppPage.painelAdmin,
                ),
              ),
            if (currentRole != null)
              _MenuTile(
                icon: Icons.logout,
                label: 'Sair',
                selected: false,
                onTap: onLogout,
              ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.onTap, required this.corTexto});

  final VoidCallback onTap;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/locaja-logo.png',
              width: 112,
              height: 84,
              fit: BoxFit.contain,
              semanticLabel: 'LocaJá - início',
            ),
            const SizedBox(width: 8),
            Text(
              'LocaJá',
              style: TextStyle(
                fontFamily: 'cursive',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
                color: corTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.page,
    required this.currentPage,
    required this.onNavigate,
  });

  final String label;
  final AppPage page;
  final AppPage currentPage;
  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final selected = page == currentPage;
    return TextButton(
      onPressed: () => onNavigate(page),
      style: TextButton.styleFrom(
        foregroundColor: selected ? AppColors.primary : AppColors.muted,
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      selected: selected,
      selectedColor: AppColors.primary,
      title: Text(label),
      onTap: onTap,
    );
  }
}
