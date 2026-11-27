import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish; // Função para navegar para o jogo

  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  static const int _totalPages = 7;
  int _currentPage = 0;

  // Controlador para o código de resgate
  final TextEditingController _codeController = TextEditingController(text: "1234");
  String? _codeError;

  // Controladores para telefone e email
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _preferredContact = "Mensagem"; // "Chamada", "Mensagem" ou "Email"
  String? _contactError;

  // Paleta de cores consistente com o Cubik
  static const Color prussianBlue = Color(0xFF1B2A4A);
  static const Color tropicalTeal = Color(0xFF008080);
  static const Color lobsterPink = Color(0xFFE85D75);
  static const Color softBg = Color(0xFFF4F6F9);

  @override
  void dispose() {
    _pageController.dispose();
    _codeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _nextPage() {
    // Página 4 (índice 3): validar código de resgate
    if (_currentPage == 3) {
      final code = _codeController.text.trim();
      if (code.length < 4) {
        setState(() {
          _codeError = "O código deve ter pelo menos 4 dígitos.";
        });
        return;
      }
      setState(() => _codeError = null);
    }

    // Página 6 (índice 5): validar telefone e email
    if (_currentPage == 5) {
      final phone = _phoneController.text.trim();
      final email = _emailController.text.trim();
      final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

      if (phone.length < 9) {
        setState(() {
          _contactError = "Introduz um número de telefone válido.";
        });
        return;
      }
      if (!emailValid) {
        setState(() {
          _contactError = "Introduz um endereço de email válido.";
        });
        return;
      }
      setState(() => _contactError = null);
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('rescue_code', _codeController.text.trim());
    await prefs.setString('user_phone', _phoneController.text.trim());
    await prefs.setString('user_email', _emailController.text.trim());
    await prefs.setString('preferred_contact', _preferredContact);
    await prefs.setBool('onboarding_done', true);

    widget.onFinish();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      body: SafeArea(
        child: Column(
          children: [
            // Barra de progresso no topo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: List.generate(_totalPages, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      decoration: BoxDecoration(
                        color: index <= _currentPage ? tropicalTeal : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Conteúdo das 7 páginas
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  _buildPage1Welcome(),
                  _buildPage2SecretCompartment(),
                  _buildPage3HowToEnter(),
                  _buildPage4SetCode(),
                  _buildPage5ReportAccess(),
                  _buildPage6ContactPreferences(),
                  _buildPage7SupportMessage(),
                ],
              ),
            ),

            // Botões inferiores (Voltar / Continuar)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text(
                        "Voltar",
                        style: TextStyle(color: prussianBlue, fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    const SizedBox(width: 60),

                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentPage == _totalPages - 1 ? lobsterPink : prussianBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      _currentPage == 0
                          ? "Continuar"
                          : _currentPage == _totalPages - 1
                              ? "Começar"
                              : "Seguinte",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PÁGINA 1: Logo, Nome e Boas-vindas
  Widget _buildPage1Welcome() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: prussianBlue,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: prussianBlue.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: const Icon(Icons.grid_view_rounded, size: 72, color: Colors.white),
          ),
          const SizedBox(height: 32),
          const Text(
            "Cubik",
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: prussianBlue,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Bem-vindo(a)",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: tropicalTeal,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Um espaço seguro pensado para ti, disfarçado no teu dia a dia.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.5),
          ),
        ],
      ),
    );
  }

  // PÁGINA 2: Explicação do Compartimento Secreto
  Widget _buildPage2SecretCompartment() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 80, color: tropicalTeal),
          const SizedBox(height: 28),
          const Text(
            "O Compartimento Secreto",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 16),
          Text(
            "À primeira vista, esta aplicação funciona como um simples jogo de puzzles.\n\nPor trás do jogo existe uma área oculta e protegida com contactos de emergência, avaliação de risco e apoio confidencial — totalmente invisível para quem mexer no teu telemóvel.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.6),
          ),
        ],
      ),
    );
  }

  // PÁGINA 3: Como entrar no painel (Código de Resgate)
  Widget _buildPage3HowToEnter() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.dialpad_rounded, size: 80, color: prussianBlue),
          const SizedBox(height: 28),
          const Text(
            "Como Aceder ao Painel",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 16),
          Text(
            "Para entrares no compartimento secreto, basta utilizares o teu Código de Resgate na área discreta do jogo.\n\nSempre que precisares de sair depressa, o botão de saída rápida fecha o painel e volta imediatamente ao jogo.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.6),
          ),
        ],
      ),
    );
  }

  // PÁGINA 4: Personalizar o Código de Resgate
  Widget _buildPage4SetCode() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.vpn_key_rounded, size: 72, color: tropicalTeal),
          const SizedBox(height: 24),
          const Text(
            "Define o Teu Código",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 12),
          Text(
            "Escolhe um código numérico que só tu conheças (mínimo 4 dígitos) para desbloquear a área de apoio:",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 8,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
              color: prussianBlue,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              counterText: "",
              errorText: _codeError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: tropicalTeal, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: tropicalTeal, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Evita datas óbvias como o teu aniversário.",
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // PÁGINA 5: Acesso às denúncias e acompanhamento próximo
  Widget _buildPage5ReportAccess() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield_outlined, size: 80, color: tropicalTeal),
          const SizedBox(height: 28),
          const Text(
            "Acompanhamento e Apoio Próximo",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 16),
          Text(
            "A aplicação terá acesso às denúncias registadas e a quem as efetuou para que a equipa de apoio possa acompanhar de perto como está a situação, avaliar a evolução e ajudar-te da melhor forma possível.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.6),
          ),
        ],
      ),
    );
  }

  // PÁGINA 6: Telefone, Email e Preferência de Contacto
  Widget _buildPage6ContactPreferences() {
    final List> contactOptions = [
      {"label": "Chamada", "icon": Icons.call_rounded},
      {"label": "Mensagem", "icon": Icons.sms_rounded},
      {"label": "Email", "icon": Icons.email_rounded},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.contact_support_rounded, size: 64, color: prussianBlue),
          const SizedBox(height: 16),
          const Text(
            "Dados de Contacto",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 8),
          Text(
            "Indica o teu telefone e email para podermos apoiar-te e acompanhar a tua situação:",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: "Telefone",
              prefixIcon: const Icon(Icons.phone_outlined, color: tropicalTeal),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email",
              prefixIcon: const Icon(Icons.mail_outline, color: tropicalTeal),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 20),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Como preferes ser contactado(a)?",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: prussianBlue),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: contactOptions.map((option) {
              final String label = option["label"] as String;
              final IconData icon = option["icon"] as IconData;
              final bool isSelected = _preferredContact == label;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => setState(() => _preferredContact = label),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? tropicalTeal : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? tropicalTeal : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            icon,
                            color: isSelected ? Colors.white : prussianBlue,
                            size: 22,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : prussianBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_contactError != null) ...[
            const SizedBox(height: 12),
            Text(
              _contactError!,
              style: const TextStyle(color: lobsterPink, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  // PÁGINA 7: Mensagem de Apoio Final
  Widget _buildPage7SupportMessage() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_rounded, size: 80, color: lobsterPink),
          const SizedBox(height: 28),
          const Text(
            "Não Estás Sozinho(a)",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: prussianBlue),
          ),
          const SizedBox(height: 16),
          Text(
            "Pedir ajuda é um ato de coragem. Estamos aqui para te apoiar com total discrição e segurança, ao teu ritmo.\n\nQuando clicares em \"Começar\", vais entrar diretamente no jogo.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.6),
          ),
        ],
      ),
    );
  }
}