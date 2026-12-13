# Continuar o RPG Master Set em outro chat

## Estado da fase atual

A Central da Campanha abre quando se escolhe uma mesa em **Suas campanhas**.
**Abrir cadernos** leva ao fluxo existente da mesma mesa e voltar retorna à
Central. O código da Central está em `lib/campaign_home.dart`. A integração
está em `CampaignScreen`, no arquivo `lib/main.dart`. O teste de navegação em
`test/campaigns_test.dart` cobre largura de celular e de PC.

A Central abre **Mapas**. O mestre cria um rascunho, envia uma imagem PNG ou
JPEG, abre o mapa com zoom e pode publicar ou retirar a publicação. Os jogadores
podem abrir os mapas publicados de sua mesa. Rascunhos e arquivos de imagem
usam as permissões do servidor e um bucket privado. As validações de acesso
ficam em `supabase/teste-local/mapas.sql` e usam o esquema mínimo de teste.
A migração `20261213231519_campaign_maps.sql` deve ser aplicada primeiro ao
projeto de teste, onde o fluxo de upload precisa ser conferido antes da entrega
para a mesa. A próxima etapa de Mapas é adicionar pins compartilhados e o
vínculo do pin a outro mapa liberado pelo mestre. Puzzles, Personagem e Lojas
seguem como áreas planejadas.

A versão final dos Cadernos aprovada pelo mestre
foi distribuída até a dev.34 para PC e dev.33 para Android. O commit público
`de7591d8e59f46105c9b2a9e839655dda2940410` contém esses pacotes compilados no
histórico, mas a última árvore de fonte publicada antes da Central era a
dev.29. O ZIP da dev.34 contém a versão web compilada, sem o Dart da aplicação.
Antes de distribuir uma atualização para a mesa, recupere ou reaplique as
mudanças da dev.30 à dev.34 e valide a galeria, os enquadramentos salvos,
o backup JSON das posições e os sons. Compare com os pacotes existentes.

## Prévia da Central no Windows

O ZIP de demonstração abre em `127.0.0.1:8155`, em uma origem separada
da versão usada pela mesa. Em **Suas campanhas**, selecione **Mesa de
demonstração → Mapas → Vale do Farol**. A prévia usa dados simulados no
navegador e testes de upload descartáveis. Veja o
[pacote de prévia](downloads/RPG-Master-Set-Previa-Central-Windows-x64.zip).

## Decisões para os próximos módulos

1. **Mapas.** O mestre envia uma imagem regional e publica quando desejar. Os
   jogadores podem criar pins e nomes compartilhados em mapas publicados.
   Só o mestre associa um pin a outro mapa e libera esse destino. Por exemplo,
   a partir do mapa de Baróvia, um pin pode abrir o mapa da Vila da Baróvia
   ou de Vallaki. Antes da liberação, nem o título, nem o vínculo, nem o
   arquivo da imagem privada chegam ao jogador. Proteja isso no servidor e
   teste com uma conta de mestre e de jogador. O visualizador precisa de zoom,
   movimento, pins e navegação de volta ao mapa anterior. As coordenadas do
   pin devem representar a posição relativa à imagem para funcionar no PC e
   no celular.
2. **Puzzles.** O mestre prepara, publica e pode revelar dicas. Comece por
   senha e interpretação de uma imagem, com solução compartilhada pelo grupo.
   A checagem da resposta acontece no servidor. Depois vêm as peças de imagem
   e os vínculos opcionais com pins de mapas.
3. **Ficha.** A mesa usa D&D 5e de 2014. Na criação, o jogador informa ficha,
   equipamento e moedas iniciais e o mestre aprova. Após aprovação, o jogador
   opera PV, dados de vida, equipamento e consumíveis existentes. O mestre
   visualiza e edita as fichas da campanha, inclusive inventário e moedas.
   Itens e moedas passam por compra, recompensa ou ajuste autorizado no
   servidor. Registre o responsável pela mudança. Progressão assistida vem
   depois da ficha básica.
4. **Lojas.** Catálogo baseado no material aberto da edição de 2014, itens
   próprios, lojas personalizadas, multiplicador de preços e exceções por
   item. Só o mestre publica a loja. Compra direta usa o preço publicado.
   Na negociação o mestre aceita, recusa ou propõe outro valor, inclusive zero.
   O jogador confirma o valor oferecido. Estoque, moedas e inventário mudam
   juntos, com registro da compra e proteção contra duplicação.

## Gerar e guardar a cópia do código

Depois de conferir uma etapa, faça um commit que inclua os arquivos novos
e atualize **Estado da fase atual** com o que foi verificado e o próximo passo.
Guarde a revisão no Git e gere também o ZIP com checksum em uma pasta de backup.

```sh
bash tools/backup-source.sh /caminho/para/backups
```

O script arquiva o `HEAD` com o código versionado, as artes, as fontes, o
`pubspec.lock`, os testes, o lançador de PC e os arquivos de esquema e migração.
O ZIP deixa de fora `downloads/` e os arquivos ignorados pelo Git. Revise e
confirme as alterações de trabalho que deseja incluir antes de gerar o ZIP.
Guarde o ZIP e o `.sha256` juntos e teste a extração antes de trocar de chat.

Guarde os dados das mesas e os arquivos privados em outra cópia, seguindo
o [guia do banco e armazenamento](supabase/BACKUP.md). Guarde a chave de
assinatura Android, senhas e credenciais administrativas em um cofre privado.
A chave que assinou a versão anterior é necessária para atualizar por cima um
APK instalado com o mesmo identificador. Anote onde esses materiais estão
guardados. A configuração para desenvolvimento usa o projeto de teste e a
chave publicável descrita no [README](README.md).

## Abrir um novo chat

Anexe o ZIP do código e o checksum, ou forneça o repositório e a revisão.
Se recuperar a fonte da dev.34, forneça essa cópia junto para integrar a
Central à versão aprovada do Caderno. Envie a seguinte instrução:

> Este é o RPG Master Set em Flutter. Leia `CONTINUIDADE.md`, `README.md` e
> `RETOMAR.md`. Preserve a versão do Caderno que já foi aprovada. Confira a
> revisão anexada e retome pelo próximo passo registrado em CONTINUIDADE.md.
> Use o ambiente de teste para qualquer alteração de dados.

Depois de extrair, use **Flutter 3.50.1 / Dart 3.14.0**, rode `flutter pub get`,
`flutter analyze` e `flutter test`. O README traz a configuração para executar
no navegador, compilar para Android e montar o ZIP de PC.
