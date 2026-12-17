import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/progresso_repositorio.dart';
import '../../dominio/conta.dart';
import '../../dominio/privacidade.dart';
import '../tema.dart';

/// Tela de transparência e direitos do titular segundo a LGPD (Lei nº
/// 13.709/2018).
///
/// Use [TelaPrivacidade.aviso] para leitura do Aviso de Privacidade antes do
/// cadastro ou no onboarding, e [TelaPrivacidade.central] para que a pessoa
/// conectada consulte, exporte ou exclua seus dados locais.
class TelaPrivacidade extends StatefulWidget {
  const TelaPrivacidade.aviso({super.key})
    : conta = null,
      contas = null,
      progresso = null,
      conquistas = null,
      aoAlterarConta = null,
      aoExcluirConta = null;

  const TelaPrivacidade.central({
    super.key,
    required Conta this.conta,
    required ContasRepositorio this.contas,
    required ProgressoRepositorio this.progresso,
    required ConquistasRepositorio this.conquistas,
    required ValueChanged<Conta> this.aoAlterarConta,
    required VoidCallback this.aoExcluirConta,
  });

  final Conta? conta;
  final ContasRepositorio? contas;
  final ProgressoRepositorio? progresso;
  final ConquistasRepositorio? conquistas;
  final ValueChanged<Conta>? aoAlterarConta;
  final VoidCallback? aoExcluirConta;

  @override
  State<TelaPrivacidade> createState() => _TelaPrivacidadeState();
}

class _TelaPrivacidadeState extends State<TelaPrivacidade> {
  late Conta? _conta = widget.conta;
  bool _processando = false;

  bool get _ehCentral => _conta != null;

  String _formatarData(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/${data.year}';

  Future<void> _confirmarConsentimento() async {
    final conta = _conta;
    if (conta == null || _processando) return;
    setState(() => _processando = true);
    try {
      final atualizada = await widget.contas!.registrarConsentimento(conta.id);
      if (!mounted) return;
      setState(() => _conta = atualizada);
      widget.aoAlterarConta?.call(atualizada);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Consentimento registrado neste aparelho.'),
        ),
      );
    } catch (e) {
      debugPrint('$e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível registrar o consentimento.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  Future<void> _exportarDados() async {
    final conta = _conta;
    if (conta == null || _processando) return;
    setState(() => _processando = true);
    try {
      final (licoes, quizzes, trofeus) = await (
        widget.progresso!.concluidas(conta.id),
        widget.progresso!.resultadosQuiz(conta.id),
        widget.conquistas!.obtidas(conta.id),
      ).wait;
      final json = gerarExportacaoDadosLgpd(
        conta: conta,
        licoesConcluidas: licoes,
        resultadosQuiz: quizzes,
        conquistas: trofeus,
      );
      if (!mounted) return;
      final copiou = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Seus dados (JSON)'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: SelectableText(
                json,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Fechar'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: json));
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copiar JSON'),
            ),
          ],
        ),
      );
      if (copiou == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dados copiados para a área de transferência.'),
          ),
        );
      }
    } catch (e) {
      debugPrint('$e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível exportar seus dados.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  Future<void> _excluirConta() async {
    final conta = _conta;
    if (conta == null || _processando) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir conta e dados?'),
        content: const Text(
          'Esta ação é definitiva e remove deste aparelho e da conta online '
          'sua conta, foto, redes sociais, lições concluídas, resultados de '
          'quizzes e troféus. Não é possível desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir definitivamente'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _processando = true);
    try {
      await widget.contas!.excluirConta(conta.id);
      if (!mounted) return;
      widget.aoExcluirConta?.call();
    } catch (e) {
      debugPrint('$e');
      if (mounted) {
        setState(() => _processando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível excluir a conta.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;
    final conta = _conta;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _ehCentral ? 'Privacidade e dados (LGPD)' : 'Aviso de Privacidade',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.cores.verdeSuave,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: context.cores.destaque,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Lei Geral de Proteção de Dados (Lei nº 13.709/2018) '
                            '· Versão $versaoAvisoPrivacidade',
                            style: textos.labelLarge?.copyWith(
                              color: context.cores.tinta,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (conta != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Resumo dos seus dados neste aparelho',
                      style: textos.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.cores.cartao,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.cores.bordaSuave),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LinhaDado(rotulo: 'Nome', valor: conta.nome),
                          _LinhaDado(rotulo: 'E-mail', valor: conta.email),
                          _LinhaDado(
                            rotulo: 'Foto de perfil',
                            valor: conta.foto != null
                                ? 'Salva sem metadados EXIF'
                                : 'Não informada',
                          ),
                          _LinhaDado(
                            rotulo: 'Redes sociais',
                            valor: conta.redes.isEmpty
                                ? 'Nenhuma'
                                : '${conta.redes.length} cadastrada(s)',
                          ),
                          _LinhaDado(
                            rotulo: 'Consentimento LGPD',
                            valor: conta.consentimentoLgpdEm != null
                                ? 'Registrado em '
                                      '${_formatarData(conta.consentimentoLgpdEm!)} '
                                      '(${conta.versaoPrivacidade ?? versaoAvisoPrivacidade})'
                                : 'Pendente de registro nesta versão',
                          ),
                          if (conta.consentimentoLgpdEm == null) ...[
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: _processando
                                  ? null
                                  : _confirmarConsentimento,
                              child: const Text('Confirmar consentimento'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _processando ? null : _exportarDados,
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Exportar meus dados (JSON)'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  for (final secao in secoesPrivacidadeLgpd) ...[
                    Text(
                      secao.titulo,
                      style: textos.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.cores.destaque,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      secao.conteudo,
                      style: textos.bodyMedium?.copyWith(
                        color: context.cores.tinta,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  if (conta != null) ...[
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Revogação e eliminação de dados (Art. 18, VI e IX)',
                      style: textos.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cores.error,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Você pode apagar definitivamente sua conta e todo o '
                      'progresso, neste aparelho e na conta online.',
                      style: textos.bodyMedium?.copyWith(
                        color: context.cores.tintaSuave,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _processando ? null : _excluirConta,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cores.error,
                        side: BorderSide(color: cores.error, width: 1.5),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Excluir minha conta e dados'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinhaDado extends StatelessWidget {
  const _LinhaDado({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: textos.labelSmall?.copyWith(color: context.cores.tintaSuave),
          ),
          Text(
            valor,
            style: textos.bodyMedium?.copyWith(
              color: context.cores.tinta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
