import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../acesso/estrutura_acesso.dart';
import '../formulario.dart';
import '../tema.dart';
import 'tela_privacidade.dart';

/// Pede o consentimento (LGPD, Art. 7º, I e Art. 8º) de contas que ainda não
/// o registraram, como as criadas pelo Google (#61) ou antes da versão 5 do
/// banco, e quando o Aviso de Privacidade muda de versão. Sem ele, a pessoa só
/// pode sair ou excluir a conta.
class TelaConsentimento extends StatefulWidget {
  const TelaConsentimento({
    super.key,
    required this.conta,
    required this.contas,
    required this.aoConsentir,
    required this.aoSair,
    required this.aoExcluirConta,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ValueChanged<Conta> aoConsentir;
  final VoidCallback aoSair;
  final VoidCallback aoExcluirConta;

  @override
  State<TelaConsentimento> createState() => _TelaConsentimentoState();
}

class _TelaConsentimentoState extends State<TelaConsentimento> {
  /// Nunca vem pré-marcado.
  bool _aceitou = false;
  bool _enviando = false;
  String? _erro;

  /// Uma conta nova, criada pelo Google, ainda não tem o que manter.
  String get _oQueContinua => widget.conta.consentimentoLgpdEm == null
      ? ''
      : ' Sua conta e seu progresso continuam como estão.';

  void _marcar(bool valor) {
    setState(() {
      _aceitou = valor;
      if (valor) _erro = null;
    });
  }

  void _lerAviso() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TelaPrivacidade.aviso()),
    );
  }

  Future<void> _continuar() async {
    if (!_aceitou) {
      setState(() => _erro = 'Marque a caixa acima para continuar.');
      return;
    }
    setState(() {
      _enviando = true;
      _erro = null;
    });
    try {
      final conta = await widget.contas.registrarConsentimento(widget.conta.id);
      if (mounted) widget.aoConsentir(conta);
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _erro = 'Não foi possível registrar o consentimento. Tente de novo.';
      });
    }
  }

  Future<void> _excluir() async {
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

    setState(() => _enviando = true);
    try {
      await widget.contas.excluirConta(widget.conta.id);
      if (mounted) widget.aoExcluirConta();
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _erro = 'Não foi possível excluir a conta.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return EstruturaAcesso(
      titulo: 'Antes de continuar',
      descricao:
          '${widget.conta.primeiroNome}, leia o Aviso de Privacidade e '
          'confirme que concorda com ele.',
      formulario: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ele explica quais dados o FitTrilha guarda, onde ficam e como '
            'você pode exportá-los ou excluí-los.$_oQueContinua',
            style: textos.bodyMedium?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _enviando ? null : _lerAviso,
              icon: const Icon(Icons.privacy_tip_outlined, size: 18),
              label: const Text('Ler Aviso de Privacidade'),
            ),
          ),
          const SizedBox(height: 8),
          // Caixa e texto juntos: tocar em qualquer um marca a caixa.
          MergeSemantics(
            child: InkWell(
              onTap: _enviando ? null : () => _marcar(!_aceitou),
              borderRadius: BorderRadius.circular(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _aceitou,
                    onChanged: _enviando
                        ? null
                        : (valor) => _marcar(valor ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, right: 8),
                      child: Text(
                        'Li e concordo com o Aviso de Privacidade (LGPD) para '
                        'o tratamento dos meus dados.',
                        style: textos.bodyMedium?.copyWith(height: 1.35),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          BotaoEnviar(
            texto: 'Continuar',
            enviando: _enviando,
            aoEnviar: _continuar,
            erro: _erro,
          ),
          const SizedBox(height: 16),
          Text(
            'Se não concordar, você pode sair ou excluir sua conta e os dados '
            'dela.',
            textAlign: TextAlign.center,
            style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _enviando ? null : widget.aoSair,
            child: const Text('Sair da conta'),
          ),
          TextButton(
            onPressed: _enviando ? null : _excluir,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir minha conta e dados'),
          ),
        ],
      ),
    );
  }
}
