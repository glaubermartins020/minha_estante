import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/estante_view_model.dart';

class LoginTela extends StatefulWidget {
  const LoginTela({super.key});

  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _modoCadastro = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _submeter() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<EstanteViewModel>();
    if (_modoCadastro) {
      await vm.cadastrar(
        email: _emailController.text,
        senha: _senhaController.text,
      );
    } else {
      await vm.entrar(
        email: _emailController.text,
        senha: _senhaController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstanteViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_modoCadastro
            ? 'Criar Conta — Minha Estante'
            : 'Entrar — Minha Estante'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail'),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Informe um e-mail válido'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _senhaController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha'),
                validator: (v) => (v == null || v.length < 6)
                    ? 'A senha deve ter ao menos 6 caracteres'
                    : null,
              ),
              const SizedBox(height: 16),
              if (vm.mensagemErro != null) ...[
                Text(
                  vm.mensagemErro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: vm.processandoAcao ? null : _submeter,
                  child: vm.processandoAcao
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_modoCadastro ? 'Cadastrar' : 'Entrar'),
                ),
              ),
              TextButton(
                onPressed: vm.processandoAcao
                    ? null
                    : () => setState(() => _modoCadastro = !_modoCadastro),
                child: Text(
                  _modoCadastro
                      ? 'Já tem conta? Fazer login'
                      : 'Não tem conta? Cadastre-se',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
