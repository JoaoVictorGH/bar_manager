import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Conceito B — Dark-First / Operação Noturna Confortável
  static const Color primary = Color(0xFFF2A93B);
  static const Color primaryLight = Color(0xFFFFC15B);
  static const Color primaryDark = Color(0xFFB66C0D);
  static const Color primaryContainer = Color(0xFF3A2910);

  static const Color secondary = Color(0xFF55C98A);
  static const Color secondaryLight = Color(0xFF7AD8A4);
  static const Color secondaryDark = Color(0xFF168653);
  static const Color secondaryContainer = Color(0xFF0E3824);

  static const Color tertiary = Color(0xFF3B82F6);
  static const Color tertiaryContainer = Color(0xFF002A6B);

  static const Color background = Color(0xFF101722);
  static const Color backgroundEnd = Color(0xFF101722);
  static const Color backgroundLight = Color(0xFFF3F5F7);

  static const Color surface = Color(0xFF1C2735);
  static const Color surfaceLight = Color(0xFFE9EDF2);
  static const Color surfaceSecondary = Color(0xFF273547);
  static const Color surfaceTertiary = Color(0xFF273547);
  static const Color surfaceVariant = Color(0xFF273547);

  static const Color card = Color(0xFF1C2735);
  static const Color cardElevated = Color(0xFF273547);
  static const Color cardLight = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFFAAB7C6);
  static const Color textTertiary = Color(0xFF647386);
  static const Color textOnPrimary = Color(0xFF101722);
  static const Color textDark = Color(0xFF17212D);

  static const Color success = Color(0xFF55C98A);
  static const Color error = Color(0xFFFF7777);
  static const Color warning = Color(0xFFFFC15B);
  static const Color info = Color(0xFF3B82F6);

  static const Color statusEmAndamento = Color(0xFF3B82F6);
  static const Color statusFinalizado = Color(0xFF22C55E);
  static const Color statusCancelado = error;
  static const Color statusEsgotado = error;
  static const Color statusPendente = warning;
  static const Color statusPreparando = Color(0xFFFF8A00);
  static const Color statusPronto = Color(0xFF22C55E);
  static const Color statusEntregue = Color(0xFF3B82F6);

  static const Color border = Color(0xFF344152);
  static const Color borderLight = Color(0xFFDCE2E9);
  static const Color divider = Color(0xFF344152);

  static const Color shadow = Color(0x00000000);
  static const Color overlay = Color(0xB3121212);
  static const Color shimmer = Color(0xFF2E2E32);

  static const Color moduleDashboard = primary;
  static const Color modulePedidos = primary;
  static const Color moduleProdutos = Color(0xFF6D5EBA);
  static const Color moduleCardapio = Color(0xFF23885A);
  static const Color moduleEstoque = Color(0xFFB86908);
  static const Color moduleCaixa = Color(0xFF23885A);
  static const Color moduleRelatorios = Color(0xFF2879A7);
  static const Color moduleConfiguracoes = Color(0xFF6B625F);
  static const Color moduleInsumos = Color(0xFFC04D73);
  static const Color moduleDespesas = Color(0xFFBE2F2A);

  static const LinearGradient gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD65248), Color(0xFF711B17)],
  );
  static const LinearGradient gradientSecondary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
  );
  static const LinearGradient gradientInfo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
  );
  static const LinearGradient gradientWarning = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
  );
  static const LinearGradient gradientError = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
  );
  static const LinearGradient gradientPurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  );
  static const LinearGradient gradientCyan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
  );
  static const LinearGradient gradientSuccess = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
  );
  static const LinearGradient gradientEmerald = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );

  static const LinearGradient gradientBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF111111), Color(0xFF181818)],
  );

  static Color moduleColor(String module) {
    switch (module) {
      case 'dashboard':
        return moduleDashboard;
      case 'pedidos':
        return modulePedidos;
      case 'produtos':
        return moduleProdutos;
      case 'cardapio':
        return moduleCardapio;
      case 'estoque':
        return moduleEstoque;
      case 'caixa':
        return moduleCaixa;
      case 'relatorios':
        return moduleRelatorios;
      case 'configuracoes':
        return moduleConfiguracoes;
      default:
        return primary;
    }
  }

  static LinearGradient moduleGradient(String module) {
    switch (module) {
      case 'dashboard':
        return gradientPrimary;
      case 'pedidos':
        return gradientInfo;
      case 'produtos':
        return gradientPurple;
      case 'cardapio':
        return gradientSecondary;
      case 'estoque':
        return gradientWarning;
      case 'caixa':
        return gradientEmerald;
      case 'relatorios':
        return gradientCyan;
      case 'configuracoes':
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B7280), Color(0xFF4B5563)],
        );
      default:
        return gradientPrimary;
    }
  }
}
