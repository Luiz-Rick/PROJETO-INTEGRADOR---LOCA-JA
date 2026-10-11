import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../theme/app_theme.dart';

class PerfilClientePage extends StatelessWidget {
  const PerfilClientePage({super.key, required this.repository});

  final LocaJaRepository repository;

  @override
  Widget build(BuildContext context) {
    final perfil = repository.perfilCliente;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Meu perfil',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Seus dados pessoais, documentos e locacoes em um so lugar.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        icon: Icons.person_outline,
                        title: 'Informacoes pessoais',
                      ),
                      const SizedBox(height: 16),
                      _InfoGrid(
                        values: {
                          'Nome completo': perfil.nome,
                          'E-mail': perfil.email,
                          'Telefone': perfil.telefone,
                          'CPF': perfil.cpf,
                          'Endereco': perfil.endereco,
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        icon: Icons.folder_shared_outlined,
                        title: 'Documentos',
                      ),
                      const SizedBox(height: 14),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.credit_card_outlined),
                        title: const Text('Carteira Nacional de Habilitacao'),
                        subtitle: Text(perfil.cnh),
                        trailing: const Chip(label: Text('Verificada')),
                      ),
                      const Text(
                        'Os documentos sao demonstrativos nesta versao. O envio seguro sera integrado ao backend.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        icon: Icons.two_wheeler,
                        title: 'Minha moto alugada',
                      ),
                      const SizedBox(height: 14),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.two_wheeler),
                        ),
                        title: const Text('Honda CG 160 Start'),
                        subtitle: const Text(
                          'Contrato #LOC-2026-014 • Devolucao em 24/10/2026',
                        ),
                        trailing: const Chip(label: Text('Em andamento')),
                      ),
                      const Text(
                        'Contrato e datas de locacao exibidos como dados de exemplo.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: AppColors.primary),
      const SizedBox(width: 10),
      Text(title, style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.values});

  final Map<String, String> values;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 620 ? 2 : 1;
        return Wrap(
          spacing: 20,
          runSpacing: 18,
          children: [
            for (final entry in values.entries)
              SizedBox(
                width: (constraints.maxWidth - (columns - 1) * 20) / columns,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
