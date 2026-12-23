import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import 'estrutura_acesso.dart';
import 'formulario_codigo.dart';

/// Pede o código enviado ao criar a conta (#47). Ao terminar, fecha
/// devolvendo a [Conta].
class TelaConfirmarEmail extends StatelessWidget {
  const TelaConfirmarEmail({
    super.key,
    required this.contas,
    required this.email,
    required this.senha,
    required this.codigoEnviado,
    this.nome,
  });

  final ContasRepositorio contas;
  final String email;
  final String senha;
  final bool codigoEnviado;

  /// Preenchido quando a pessoa acabou de criar a conta.
  final String? nome;

  @override
  Widget build(BuildContext context) {
    final endereco = normalizarEmail(email);
    return EstruturaAcesso(
      titulo: 'Confirme seu e-mail',
      descricao: codigoEnviado
          ? 'Digite o código que enviamos para $endereco.'
          : 'Digite o código que enviamos para $endereco quando você criou a '
                'conta, ou peça outro.',
      mostrarVoltar: true,
      formulario: FormularioCodigo(
        codigoEnviado: codigoEnviado,
        aoReenviar: () => contas.reenviarConfirmacao(email),
        aoConfirmar: (codigo) async {
          final conta = await contas.confirmarCadastro(
            nome: nome,
            email: email,
            senha: senha,
            codigo: codigo,
          );
          if (context.mounted) Navigator.of(context).pop(conta);
        },
      ),
    );
  }
}
