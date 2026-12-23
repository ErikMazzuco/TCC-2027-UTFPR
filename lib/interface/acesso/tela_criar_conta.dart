import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../formulario.dart';
import '../privacidade/tela_privacidade.dart';
import '../tema.dart';
import 'campo_senha.dart';
import 'estrutura_acesso.dart';
import 'tela_confirmar_email.dart';

/// Ao terminar, fecha devolvendo a [Conta] criada.
class TelaCriarConta extends StatefulWidget {
  const TelaCriarConta({super.key, required this.contas});

  final ContasRepositorio contas;

  @override
  State<TelaCriarConta> createState() => _TelaCriarContaState();
}

class _TelaCriarContaState extends State<TelaCriarConta>
    with EnvioDeFormulario {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  /// Consentimento informado e expresso (LGPD, Art. 7º, I e Art. 8º).
  /// Nunca vem pré-marcado.
  bool _aceitouPrivacidade = false;
  bool _erroConsentimento = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  void _abrirPrivacidade() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TelaPrivacidade.aviso()),
    );
  }

  void _criar() {
    if (!_aceitouPrivacidade) {
      formulario.currentState?.validate();
      setState(() {
        jaTentouEnviar = true;
        _erroConsentimento = true;
      });
      return;
    }
    enviar(() async {
      Conta? conta;
      try {
        conta = await widget.contas.criar(
          nome: _nome.text,
          email: _email.text,
          senha: _senha.text,
        );
      } on ConfirmacaoNecessaria catch (pendente) {
        if (!mounted) return;
        conta = await Navigator.of(context).push(
          MaterialPageRoute<Conta>(
            builder: (_) => TelaConfirmarEmail(
              contas: widget.contas,
              nome: _nome.text,
              email: _email.text,
              senha: _senha.text,
              codigoEnviado: pendente.codigoEnviado,
            ),
          ),
        );
      }
      // Sem conta, a pessoa voltou para corrigir o cadastro.
      if (mounted && conta != null) Navigator.of(context).pop(conta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final cores = Theme.of(context).colorScheme;

    return PopScope(
      // Evita sair no meio da gravação e ficar sem saber se a conta existe.
      canPop: !enviando,
      child: EstruturaAcesso(
        titulo: 'Criar conta',
        descricao: widget.contas.nuvemAtiva
            ? 'Sua conta fica neste aparelho e na conta online, para você '
                  'continuar de onde parou em qualquer lugar.'
            : 'Sua conta fica salva só neste aparelho.',
        mostrarVoltar: true,
        formulario: Form(
          key: formulario,
          autovalidateMode: modoValidacao,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nome,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: validarNome,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  validator: validarEmail,
                ),
                const SizedBox(height: 16),
                CampoSenha(
                  rotulo: 'Senha',
                  ajuda: widget.contas.nuvemAtiva
                      ? 'Pelo menos $tamanhoMinimoSenha caracteres.'
                      : 'Pelo menos $tamanhoMinimoSenha caracteres. '
                            'Anote: não dá para recuperar.',
                  controlador: _senha,
                  validar: validarSenhaNova,
                  nova: true,
                ),
                const SizedBox(height: 16),
                CampoSenha(
                  rotulo: 'Repita a senha',
                  controlador: _confirmacao,
                  validar: (valor) =>
                      valor == _senha.text ? null : 'As senhas não são iguais',
                  nova: true,
                  aoConcluir: _criar,
                ),
                const SizedBox(height: 16),
                Material(
                  color: context.cores.cartao,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: _erroConsentimento
                          ? cores.error
                          : context.cores.bordaSuave,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: enviando
                            ? null
                            : () => setState(() {
                                _aceitouPrivacidade = !_aceitouPrivacidade;
                                if (_aceitouPrivacidade) {
                                  _erroConsentimento = false;
                                }
                              }),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 12, 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _aceitouPrivacidade,
                                onChanged: enviando
                                    ? null
                                    : (valor) => setState(() {
                                        _aceitouPrivacidade = valor ?? false;
                                        if (_aceitouPrivacidade) {
                                          _erroConsentimento = false;
                                        }
                                      }),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    'Li e concordo com o Aviso de Privacidade '
                                    '(LGPD) para o tratamento dos meus dados.',
                                    style: textos.bodySmall?.copyWith(
                                      color: context.cores.tinta,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 12, 6),
                        child: TextButton.icon(
                          onPressed: enviando ? null : _abrirPrivacidade,
                          icon: const Icon(
                            Icons.privacy_tip_outlined,
                            size: 18,
                          ),
                          label: const Text('Ler Aviso de Privacidade'),
                        ),
                      ),
                      if (_erroConsentimento)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 12, 10),
                          child: Text(
                            'Aceite o Aviso de Privacidade (LGPD) para criar '
                            'sua conta.',
                            style: textos.bodySmall?.copyWith(
                              color: cores.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                BotaoEnviar(
                  texto: 'Criar conta',
                  enviando: enviando,
                  erro: erro,
                  aoEnviar: _criar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
