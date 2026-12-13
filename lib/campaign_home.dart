import 'package:material_ui/material_ui.dart';

class CampaignHomeScreen extends StatelessWidget {
  const CampaignHomeScreen({
    super.key,
    required this.campaignName,
    required this.onOpenNotebook,
    required this.onOpenMaps,
    required this.onBack,
  });

  final String campaignName;
  final VoidCallback onOpenNotebook;
  final VoidCallback onOpenMaps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xff101524),
        appBar: AppBar(
          backgroundColor: const Color(0xff101524),
          foregroundColor: const Color(0xfffff4e4),
          leading: BackButton(onPressed: onBack),
          title: const Text('Central da campanha'),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(wide ? 32 : 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              'assets/brand/adventurers.png',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -.35),
                              excludeFromSemantics: true,
                            ),
                          ),
                          const Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomLeft,
                                  end: Alignment.topRight,
                                  colors: [
                                    Color(0xff101524),
                                    Color(0xbd101524),
                                    Color(0x35101524),
                                  ],
                                  stops: [0, .48, 1],
                                ),
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: wide ? 350 : 320,
                              minWidth: double.infinity,
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(wide ? 44 : 22),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      campaignName,
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                            fontFamily: 'Cinzel Decorative',
                                            fontWeight: FontWeight.w900,
                                            fontSize: wide ? 43 : 28,
                                            color: const Color(0xfffff4e4),
                                            shadows: const [
                                              Shadow(blurRadius: 12),
                                            ],
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: onOpenMaps,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xfffff4e4),
                                      backgroundColor: const Color(0xad101524),
                                    ),
                                    icon: const Icon(Icons.map_outlined),
                                    label: const Text('Mapas'),
                                  ),
                                  const SizedBox(height: 18),
                                  FilledButton.icon(
                                    onPressed: onOpenNotebook,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xffffd89d),
                                      foregroundColor: const Color(0xff241808),
                                    ),
                                    icon: const Icon(Icons.menu_book_outlined),
                                    label: const Text('Abrir cadernos'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Em desenvolvimento',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xffdce4fa),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: Icon(Icons.extension_outlined),
                          label: Text('Puzzles'),
                        ),
                        Chip(
                          avatar: Icon(Icons.person_outline),
                          label: Text('Personagem'),
                        ),
                        Chip(
                          avatar: Icon(Icons.storefront_outlined),
                          label: Text('Lojas'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
