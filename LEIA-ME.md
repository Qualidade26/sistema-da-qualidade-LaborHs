# Sistema da Qualidade (SGQ) — Labor

Versão 3.20 (Projeto SGQ redesenhado, com as telas repetidas unificadas, um dashboard em cada grupo do menu, o Esfigmos em 4 abas, a aba **Parâmetros**, o **menu em árvore com busca**, **retrabalho e descarte avulsos**, **importar e exportar planilhas em cada aba**, a **tecnovigilância com os campos da matriz LM.SQ.009**, a **Nova reclamação com o tipo Reclamação ou Tecnovigilância**, o **layout com abas das telas, ferramentas e listas em grade** e o **assistente de IA flutuante**, que gera textos, documentos e tabelas e ensina a usar o sistema; na 2.9, sem a linha de sub-abas, que repetia o menu; na 3.0, o **controle do descarte** com motivos, custos e o **painel por motivo**: o que já foi descartado e o que ainda vai ser; na 3.1, a **importação do cadastro de produtos pelo CSV do sistema da empresa**, com prévia do que foi lido, barra de progresso e relatório de erros, e as telas rápidas com milhares de produtos; na 3.2, **linha, categoria e cor do produto**, com filtros e gráficos por linha e categoria, e a **rolagem lateral** nas listas largas; na 3.3, a **ficha do registro ANVISA** com todos os SKUs, a cor de cada um e a linha, a categoria, a marca e a classe de risco aplicadas a todos os SKUs do registro de uma vez; na 3.4, as **devoluções de clientes** no Pós-venda, com a **conferência do CD** que abre a avaria, o campo **Quem causou** (fornecedor ou transportadora) e o **cadastro e a avaliação das transportadoras**; na 3.5, a **importação redesenhada**: processo registrado com o **dia de chegada no CD**, ida automática para **Aguardando inspeção**, inspeção com **amostra, motivo e destinação** de cada lote reprovado, **análise de embalagem** e o **formulário FO.SQ.008 assinado** no sistema; na 3.6, o formulário impresso **em retrato**; na 3.7, sem o critério de aceitação no formulário; na 3.8, formulário enxuto com **assinatura pelo gov.br**, **avaria sem número** e **sem o módulo CAPA**). O sistema reúne num lugar só, com o mesmo login:

- o **Sistema de gestão**: Dashboard executivo, Auditorias, Treinamentos, Gestão documental, Gestão de mudanças, Gestão de riscos, Custos da qualidade e IA corporativa;
- o **SGQ operacional**: Importação, Dump, Inspeção, Avarias, RNC, Ocorrências, Retrabalho, Recuperação, Descarte e Rastreabilidade;
- o **Pós-venda**: reclamações, devoluções de clientes e tecnovigilância;
- o **Módulo 02 · Cadastro Mestre de Produtos**, integrado à Importação, Inspeção, RNC, Avarias, Ocorrências, Retrabalho, Recuperação, Descarte e Encerramento;
- o **Módulo 03 · Regulatórios**;
- o **Módulo 04 · Esfigmomanômetros e Aferições INMETRO**, agora com a **GRU como entidade principal**;
- o **Módulo 05 · Avaliação de Fornecedores**;
- a aba **Parâmetros**, onde você edita as listas de seleção e cria campos nos formulários de cada aba.

## Arquivos

- `index.html`: o sistema completo, num arquivo só.
- `index_TESTE.html`: a mesma coisa, mas sem banco e com dados de exemplo. Entre com o usuário **nataly** e qualquer senha. O que você grava fica só no seu navegador, e o botão **↺ Zerar teste** volta aos exemplos.
- `index_TESTE_zerado.html`: o teste **sem nenhum dado de exemplo**, para lançar ou subir os seus dados do zero. Entre com **nataly** e qualquer senha. Os dados ficam separados do outro teste, e o **↺ Zerar teste** apaga tudo de novo.
- `supabase_sgq.sql`: o script do banco.
- `supabase/functions/sgq-ia/index.ts`: a função da IA corporativa (opcional, veja abaixo).

## Colocar no ar

1. Crie um projeto no Supabase.
2. No **SQL Editor**, rode o `supabase_sgq.sql` inteiro. O script cria as tabelas, as regras de acesso, o Storage das evidências e a administradora **nataly**, com a senha **123456**.
3. No começo do `index.html`, no bloco `SGQ_CONFIG`, cole a **Project URL** e a chave **anon/publishable**.
4. Publique no GitHub Pages: envie o arquivo e vá em **Settings → Pages → main / root**.

## Um dashboard em cada grupo do menu

Todo grupo do menu começa pelo seu dashboard, com os indicadores daquela área, filtro de ano e mês e cartões que abrem a tela de origem.

| Grupo | Dashboard | O que mostra |
|---|---|---|
| Sistema de gestão | Dashboard executivo | RNCs abertas, treinamentos, documentos, riscos críticos e custos da qualidade, mais um bloco de indicadores de cada aba: auditorias por resultado, aderência por área, documentos, mudanças, riscos por nível e custo por categoria |
| Importação | Dashboard (novo) | processos liberados, lotes, SKUs, itens reprovados, horas, tempo do dump até a liberação, chegadas no prazo, FUP (previstos, previsão vencida, aguardando informação), aguardando liberação, gráficos por mês, processos e reprovações por fornecedor, chegadas dos próximos 30 dias |
| Esfigmomanômetros | Dashboard | GRUs por status, unidades em processo, desmontado, aferido, reprovado, horas e os indicadores gerenciais: taxa de reprovação, aferições por hora, custo GRU por unidade e lead time da GRU. O grupo tem só Dashboard, GRUs, Acompanhamento e Histórico |
| Não conformidades | Dashboard (novo) | avarias, RNC e ocorrências abertas, sem destinação e abertas há mais de 30 dias; registradas e finalizadas no período, tempo médio até finalizar; por origem, fabricante, produto e classificação; destinação e resultado final |
| Destinação | Dashboard (novo) | retrabalhos em aberto, aguardando conferência, aguardando descarte e devoluções; taxa de recuperação, liberado na recuperação, descartado (unidades e custo); gráficos por mês e descarte por método |
| Fornecedores | Dashboard | índice médio, classificação, piores índices e, agora também, o ranking com a nota de cada critério, a média por critério e a evolução anual |
| Pós-venda | Dashboard (antes “Painel”) | indicadores das reclamações e da tecnovigilância |
| Regulatórios | Dashboard | vencimentos, alertas automáticos, amostras e ensaios |
| Cadastro mestre | Dashboard | produtos, registros ANVISA, GTIN, NCM e embalagens |

## O que foi unificado na versão 2.1

Eram telas ou dados repetidos em mais de um lugar. Agora cada coisa tem um lugar só:

- **Auditorias** ficam só no Sistema de gestão, com o filtro “De fornecedores”; os cartões do Dashboard de Fornecedores já abrem filtrados. (O módulo CAPA saiu na versão 3.8.)
- **Fabricantes e fornecedores** viraram um cadastro só, numa tela só (grupo Fornecedores), com a contagem de produtos, a exportação em Excel e a exclusão. A tela Fabricantes do Cadastro mestre saiu. Para preservar o histórico, quem tem histórico não pode ser excluído: mude a homologação para **Desqualificado**.
- **Ocorrências e Não conformidades** do grupo Fornecedores viraram uma tela só, **Ocorrências e NCs**, com filtros (RNC e avarias, ocorrências, reclamações, entregas atrasadas).
- **Indicadores** de Esfigmos e de Fornecedores entraram no Dashboard de cada grupo.
- **Nomes únicos no menu:** “Gestão documental” dos Regulatórios virou **Documentos regulatórios** (certificados e relatórios com validade). O nome “Gestão documental” fica só para POPs, ITs, formulários e manuais no Sistema de gestão. O “Dashboard executivo” existe só no Sistema de gestão, e o “Painel” do Pós-venda virou **Dashboard**.
- **Responsáveis:** as sugestões do campo Responsável juntam a lista de Responsáveis, os colaboradores ativos de Treinamentos e os nomes já usados. Ninguém precisa ser cadastrado duas vezes.
- **Validade do registro ANVISA:** quando o registro tem certificação ANVISA em Regulatórios, a validade vale a da certificação, e os produtos com o mesmo nº de registro acompanham sozinhos. No banco, isso é feito por gatilho. A tela Registros ANVISA mostra “controlada em Regulatórios” e o botão para abrir a certificação.

## O que mudou na versão 2.2

O grupo **Esfigmomanômetros** ficou só com **Dashboard, GRUs, Acompanhamento** e **Histórico**:

- **Desmontagem** e **Aferições** viraram uma tela só, o **Acompanhamento do processo**. Ela abre na GRU que está sendo aferida e mostra os SKUs dela nas 4 etapas: aguardando desmontagem, desmontados, aferido e finalizados. Tem filtro de GRU e de etapa.
- **Controle de horas** saiu do menu. As horas da desmontagem e da aferição entram sozinhas. As horas avulsas são lançadas pelo botão **⏱️ Horas** do Acompanhamento e aparecem na ficha da GRU.
- **Relatórios** e o histórico geral viraram o **Histórico de GRUs finalizadas**, com tudo de cada GRU e a exportação em Excel.

Quem já está na versão 2.1 só precisa trocar o `index.html`, porque o banco não mudou. Rodar o SQL de novo também não faz mal.

## O que mudou na versão 2.3

- Nova aba **⚙️ Parâmetros**, no fim do menu (acima de Usuários e Log). Ela substitui a tela **Listas** do Cadastro mestre: os motivos da reclamação e os responsáveis continuam lá, junto com as outras listas.
- **Para atualizar,** rode o `supabase_sgq.sql` novo e troque o `index.html`. O SQL cria a tabela dos campos e a coluna `extras` nas abas. Sem rodar o SQL, as listas funcionam, mas os campos adicionais ficam desligados (a tela avisa).

## Parâmetros: listas de seleção e campos adicionais

Escolha a aba à esquerda (elas estão agrupadas como no menu) ou use a busca. Para cada aba aparecem três blocos.

1. **Listas de seleção:** os itens das caixas de seleção da aba. Dá para incluir, tirar e mudar a ordem (↑ ↓).
   - Uma lista com o selo **Padrão do sistema** usa os itens originais. Na primeira mudança ela vira **Personalizada**, e o botão **↺ Voltar ao padrão do sistema** desfaz tudo.
   - Tirar um item não muda os registros que já usam ele: o valor continua na ficha e na caixa de seleção daquele registro.
   - **Listas que dá para editar:**
     - **Geral:** responsáveis.
     - **Pós-venda:** motivos da reclamação e canal da comunicação regulatória (tecnovigilância).
     - **Não conformidades e Destinação:** origem e classificação de avarias, RNC e ocorrências; método de descarte.
     - **Esfigmos:** motivos de reprovação e atividades das horas.
     - **Sistema de gestão:** normas de auditoria, tipos de treinamento, de documento e de mudança, e categoria de risco.
     - **Outros módulos:** tipo de fornecedor, finalidade da amostra e categorias dos documentos técnicos e regulatórios.
2. **Campos adicionais:** campos que você cria para o formulário da aba.
   - **Tipos:** texto curto, texto longo, número, data, seleção (você escreve as opções) e sim/não. O campo pode ser obrigatório e ter um texto de ajuda. A tela mostra uma prévia de como ele fica.
   - **Onde aparece:**
     - no formulário, no bloco **Campos adicionais**;
     - na ficha do registro e na busca da lista;
     - como coluna no Excel da aba.
   - **Histórico:** quando alguém muda o valor, a alteração entra no histórico do registro.
   - **Inativo** tira o campo do formulário, mas os valores já gravados continuam na ficha. **Excluir** some com o campo; os valores ficam guardados no banco.
   - Depois que algum registro foi preenchido, o tipo do campo não muda mais.
   - **Abas que aceitam campos adicionais:**
     - **Sistema de gestão:** Auditorias, Treinamentos (colaborador e treinamento), Gestão documental, Gestão de mudanças e Gestão de riscos.
     - **Importação:** FUP (PO previsto) e Inspeção (liberação do processo).
     - **Esfigmos:** GRUs e os lançamentos de desmontagem e de aferição.
     - **Não conformidades e Destinação:** Avarias, RNC, Ocorrências, Retrabalho e Descarte.
     - **Outros módulos:** Fabricantes e fornecedores, Reclamações, Certificações, Amostras, Ensaios, Produtos e Clientes.
3. **Listas fixas:** as listas que comandam regras do sistema, como status, fluxo de tratativa, destinação final, tipos de achado e órgãos. Aparecem só para consulta.

**Quem pode mudar:** o administrador, o editor e quem tem a aba **Parâmetros** com Editar. Com Ver, a pessoa só consulta. A permissão é a mesma da antiga tela Listas, então quem já tinha continua tendo.

**Exemplos na versão de teste:**
- **RNC:** Transportadora e NF de entrada.
- **GRUs:** Nº do processo INMETRO.
- **Lançamento de aferição:** Bancada e Manômetro padrão.
- **Reclamações:** Canal de entrada.
- **Produtos:** Código no ERP.
- **Lista personalizada:** a origem da RNC ganhou o item “Transporte”.

## O que mudou na versão 2.4: menu no estilo Senior

O menu lateral ficou organizado como o do Senior: seções que abrem e fecham, com pastas e telas em árvore. (Na 2.8, a seção Consulta virou o campo **Buscar tela...** no alto do menu, e a estrela foi para as Ferramentas da tela.)

| Seção | O que tem |
|---|---|
| 🔎 Consulta | Busca pelo nome da tela (sem acento, por parte do nome ou por palavras como “GRU”, “PO”, “aferição”). Enter abre a primeira. Atalho: **Ctrl+K**. |
| ⭐ Favoritos | As telas que você guardou. Para guardar, clique na estrela **☆** ao lado do nome da tela, no alto da página. O ✕ tira dos favoritos. |
| 📊 Painéis | Início, Dashboard executivo e a pasta **Dashboards** (um por módulo) |
| 🗂️ Cadastros | Pastas **Produtos** (produtos, marcas, famílias, registros ANVISA, códigos de barras, importação) e **Documentos** (técnicos e regulatórios), além de Fabricantes e fornecedores e Clientes |
| ⚙️ Processos | Uma pasta por módulo: Sistema de gestão, Importação, Esfigmomanômetros, Não conformidades, Destinação, Fornecedores, Pós-venda e Regulatórios |
| 📑 Consultas e relatórios | Rastreabilidade, Produtos certificados, IA corporativa e as pastas **Históricos** e **Relatórios** |
| 🛠️ Administração | Parâmetros, Usuários e Log |
| 🎛️ Preferências | Organizar o menu por tipo de tela (como no Senior) ou por módulo, abrir uma seção por vez, escolher a tela que abre ao entrar e recolher todas as pastas |

- **Contadores:** os números vermelhos (certificações em alerta, devoluções a conferir, POs aguardando inspeção) aparecem na tela, na pasta e na seção.
- **Onde estou:** quando um link leva a outra tela, o menu abre a seção e a pasta dela.
- **Recolher:** o botão **◂** da barra “Menu” recolhe o menu e deixa só a coluna de ícones. Clicar num ícone abre o menu de novo, já na seção.
- **Rodapé:** mostra a empresa, o ambiente e a versão: `Labor | Produção | SGQ 2.7` (ou `Teste`, na versão de teste).
- **O que fica salvo:** cada pessoa tem as suas preferências, os favoritos e as pastas abertas, guardados no navegador que ela usa. O banco não mudou: quem já está na 2.3 só troca o `index.html`.
- **Usuários com acesso limitado:** só aparecem as seções e pastas com telas liberadas para a pessoa.

## O que mudou na versão 3.20: aferição por SKU como no demonstrativo anual

Em **Painéis › Dashboards › Esfigmomanômetros**, o gráfico dos aferidos ficou no formato do demonstrativo anual:
- **Quantidade aferida por SKU:** uma coluna por SKU, do maior para o menor, com a quantidade em cima. Embaixo, uma faixa traz o código em destaque e a descrição. Até 14 SKUs; o resto entra em "Outros". Vale o ano todo do filtro.
- **Três totais do ano**, logo abaixo, em números: total aferido (un.), custo das GRUs (R$, GRUs com data no ano) e horas-homem de todo o processo. Ficam como números, e não como barras lado a lado, porque são unidades diferentes.
- Os Paretos das reprovações (por motivo e por SKU) continuam como na 3.19.
- A 3.20 **não muda o banco**: só troque o `index.html`.

## O que mudou na versão 3.19: Pareto no dashboard de esfigmomanômetros

Em **Painéis › Dashboards › Esfigmomanômetros**:
- **Aferidos por SKU no ano:** um gráfico de Pareto com a quantidade aferida de cada SKU no ano escolhido, do maior para o menor volume. A linha laranja mostra o % acumulado, e as barras escuras são os SKUs que somam 80% das unidades aferidas. Vale o ano todo, mesmo com um mês escolhido no filtro.
- **Pareto das reprovações**, no período do filtro:
  - **por motivo da reprovação:** os motivos em azul forte são os que somam os primeiros 80% das reprovações, onde agir primeiro;
  - **por SKU:** quais produtos concentram as reprovações.
- Esses Paretos substituem o gráfico simples "Reprovações por motivo". Passe o mouse numa barra para ver a quantidade, o % do total e o acumulado.
- Até 12 SKUs no gráfico dos aferidos e 8 itens nos de reprovação; o que passar disso entra em "Outros".
- A 3.19 **não muda o banco**: só troque o `index.html`.

## O que mudou na versão 3.18: PDF do relatório anual e teste zerado

- **📄 Baixar PDF** no Relatório anual: o PDF é gerado no próprio navegador e baixado como arquivo, sem a janela de impressão. Sai em A4 deitado, com o resumo do ano na primeira página e uma página para cada parte, com os números, os gráficos, a fonte (planilha ou sistema) e o número das páginas.
- **🖨 Imprimir** passou a funcionar: antes a impressão saía em branco, porque a regra de impressão do sistema mostra só a área de impressão. Agora o relatório vai para essa área, sem o menu e sem os botões.
- **Teste zerado** (`index_TESTE_zerado.html`): o mesmo sistema de teste, sem os dados de exemplo.
- A 3.18 **não muda o banco**: só troque o `index.html`.

## O que mudou na versão 3.17: Relatório anual da Qualidade

### 📑 Relatório anual (Painéis)
Todo o processo da Qualidade no ano, no formato do demonstrativo anual apresentado à diretoria.
- **Resumo do ano no alto:** quantidade que chegou (unidades, processos e lotes), horas de atividades da qualidade, aferidos e valor gasto com GRU, custo de descarte, retrabalhos e RNCs.
- **Seis partes:**
  - 📦 **Chegadas no ano:** unidades, processos/POs, lotes e horas de inspeção; unidades e processos por mês; fornecedores.
  - ⏱️ **Horas de atividades da qualidade:** horas por atividade e por mês (inspeção, esfigmos, retrabalho da equipe Qualidade e descarte).
  - 📏 **Demonstrativo anual de aferição:** quantidade aferida por código, aferidos por mês, valor gasto com GRU, horas-homem, reprovados e o texto "No ano de …, aferimos …".
  - 🗑️ **Demonstrativo de descarte:** custo total, custo com ambiental, custo das NFs, lotes, SKUs e notas; custo por motivo; custo mensal do produto; custo ambiental por mês (destinação + mão de obra).
  - 🔧 **Indicadores de retrabalho:** país de origem, retrabalho por fabricante, causa, custo com insumo e custo terceirizado por fabricante, horas-homem por fabricante em Qualidade, Logística e Terceirizado.
  - ⚠️ **Ocorrências e RNC:** por mês, origem das ocorrências, causa das RNCs e situação (abertas e fechadas).
- **Este ano pelas planilhas, a partir de 2027 pelo sistema:**
  - **⬆ Subir planilha:** a planilha mãe de uma parte ou o **📄 Modelo das planilhas** preenchido (uma aba por parte). O cabeçalho é achado pelos nomes das colunas; aceita R$, datas ou o nome do mês, horas em número ou h:mm:ss, e ignora a linha de TOTAL.
  - A prévia mostra as partes reconhecidas, as linhas do ano, as de outro ano (ficam de fora) e as linhas com erro.
  - Cada parte mostra de onde vêm os números (📄 Planilha ou 🖥️ Dados do sistema). *Usar os dados do sistema* tira a planilha daquela parte.
  - Sem planilha, a parte sai dos dados do sistema daquele ano. Em 2027 não precisa fazer nada.
- **Exportar Excel** (resumo + uma aba por parte) e **🖨 Imprimir / PDF** (sem o menu e os botões).

### Campos novos para 2027 sair completo do sistema
- **Retrabalho › Concluir:** custo com insumo (R$) e custo terceirizado (R$).
- **Retrabalho › Lançar o dia:** equipe (Qualidade, Logística ou Terceirizado); vem Qualidade.
- **Descarte › Descartar:** mão de obra ambiental (R$, total), dividida pelas caixas.

### Para atualizar
- Rode a **seção 29** do `supabase_sgq.sql` e troque o `index.html`. Nada é apagado. A seção cria a tabela das planilhas do relatório anual e as colunas dos campos novos (os dias já lançados ficam como equipe Qualidade).
- **Permissão nova** em Administração › Usuários: **Gestão · Relatório anual** (editar = subir e tirar as planilhas do ano).
- Sem o SQL, o relatório mostra os dados do sistema e avisa; os campos novos são gravados sem as colunas que faltam.

## O que mudou na versão 3.16: Diagnóstico da Qualidade, novos registros e montagem dos esfigmos

### 🩺 Diagnóstico da Qualidade (Painéis)
Uma tela para a reunião semanal com a diretoria: como está a qualidade hoje, processo a processo.
- **Semana:** de segunda a domingo, com ◀ ▶ para ver as semanas anteriores.
- **Resumo no alto:**
  - processos liberados;
  - não conformidades abertas na semana;
  - unidades aferidas (com os períodos do INMETRO);
  - unidades aguardando montagem (com os dias de trabalho);
  - certificações a vencer em 90 dias;
  - novos registros em processo.
- **🚦 Pontos de atenção:**
  - certificações vencidas ou vencendo em até 30 dias sem renovação;
  - não conformidades abertas há mais de 30 dias ou sem destinação;
  - retrabalhos atrasados;
  - montagem com mais de 5 dias de trabalho;
  - exigências nos novos registros;
  - tecnovigilância em aberto;
  - processos aguardando inspeção há mais de 3 dias.
- **Uma área por processo:** Importação, Não conformidades, Retrabalho e descarte, Esfigmomanômetros, Regulatório e Pós-venda. Cada área tem:
  - **4 números da semana**;
  - **O que aconteceu**, por exemplo: a RNC da semana com SKU, PO, problema, causa, o retrabalho que ela gerou, a situação e a última anotação ("fornecedor notificado");
  - **Texto sugerido pelo sistema**, pronto para ler na reunião;
  - **💬 Comentário do gestor:** "✨ Usar o texto sugerido" copia o texto para você ajustar, e "💾 Salvar" guarda o comentário daquela semana, com quem salvou e quando. Quem só vê a tela lê o comentário.
- **Esfigmomanômetros:** mostra a **demanda de montagem**. Ex.: 8.000 un. = 160 caixas = 160:00:00 de trabalho, com os dias úteis para 1, 2, 3, 4 e 6 pessoas.

### 🆕 Novos registros (Regulatórios)
- **Etapas:** Documentação → Solicitado / protocolado → Em verificação no órgão → Exigência → Concedido. Há também *Indeferido / cancelado*.
- **Cards:** em processo, já enviados ao órgão (solicitados, em verificação ou com exigência), falta enviar (na documentação) e concedidos no ano. As caixas das etapas filtram a lista.
- **Cadastro:**
  - órgão, tipo, código do produto (a descrição e o fabricante vêm do cadastro), protocolo, previsão e responsável;
  - **▶ próxima etapa** em cada linha, ou **↪ Mudar etapa** na ficha, com a data e a observação, por exemplo a exigência;
  - cada mudança fica no histórico.
- **Concedido:** pede o nº do registro e a validade, e já cadastra a certificação em *Certificações*, que passa a ser acompanhada nos vencimentos.
- **⬆ Importar / Exportar Excel:** para subir os pedidos que já estão em andamento (ex.: os 60 de hoje).

### 🧰 Montagem dos esfigmos e horas em h:mm:ss
- **Etapa de montagem:** depois da aferição, os aprovados vão para montagem. Há o botão *🧰 Lançar montagem* e *Montar* em cada SKU do Acompanhamento.
  - A GRU só fica **Finalizada** quando tudo o que foi aprovado foi montado. Enquanto isso, fica **Em Montagem**.
  - As GRUs que já estavam finalizadas continuam finalizadas, sem montagem.
- **Fluxo operacional:** Aguardando desmontagem → Desmontado → Aferidos / Montagem (aguardando montagem) → Finalizado (montados).
- **Horas:** passam a ser lançadas e mostradas em **h:mm:ss** (ex.: 1:30:00 ou 0:45:30) nos lançamentos e nas horas avulsas dos esfigmos. Também aceita 1h30min, 45min e 30s.
- **Tempo da montagem:** **1 caixa de 50 un. em 1:00:00** (72 s por unidade), 2 pessoas e jornada de 8:00:00. Ao lançar a montagem, o tempo já vem estimado, e você pode ajustar. Os parâmetros mudam em *⚙ Ajustar tempo, pessoas e jornada*, no Diagnóstico.

### Para atualizar
- Rode a **seção 28** do `supabase_sgq.sql` e troque o `index.html`. Nada é apagado. A seção cria:
  - a etapa de montagem, com a trava de não montar mais do que foi aprovado;
  - o status *Em Montagem*;
  - a marca nas GRUs já finalizadas para elas não reabrirem;
  - o tempo da montagem;
  - os novos registros e os comentários do diagnóstico.
- **Permissões novas** em Administração › Usuários: **Gestão · Diagnóstico da Qualidade** (editar = escrever o comentário do gestor) e **Regulatórios · Novos registros**. Administradores e editores já têm as duas.
- Sem o SQL, as telas novas avisam, e as GRUs continuam fechando na aferição.

## O que mudou na versão 3.15: GRU com a regra de faixas, quantidade que preenche o valor e itens por planilha

### Faixas de preço da GRU (regra oficial)
- **Como calcula:** cada faixa cobra o valor por unidade só sobre as unidades que caem nela.

  | Faixa (unidades) | Até (unidades) | Valor por unidade (R$) |
  |---|---|---|
  | 1 a 10 | 10 | 12,52 |
  | 11 a 100 | 100 | 7,51 |
  | 101 a 299 | 299 | 5,84 |
  | 300 ou mais | — | 4,03 |

  Exemplo: 17.500 un. = 10 × 12,52 + 90 × 7,51 + 199 × 5,84 + 17.201 × 4,03 = **R$ 71.283,29**.
- **Editar:** na tela **GRUs**, a tabela é editável como no print: *Até (unidades)* e *Valor por unidade (R$)*, mais **+ Faixa**, 🗑 e **Salvar faixas**. A alteração fica no histórico, com o antes e o depois. O **Simular quantidade** mostra a conta faixa a faixa.
- **Quais GRUs mudam:** mudar as faixas vale para as novas GRUs. Nas que já existem, use **↻ Recalcular com faixas atuais** dentro da GRU.

### Nova GRU
- **Campos:** nº da GRU, data, pagamento (A emitir, Emitida, Paga), data do pagamento, **quantidade da GRU**, **valor da GRU**, vencimento e observação. Preencher a data do pagamento já marca **Paga**.
- **Quantidade e valor:** digite a quantidade (17.500, 17,500 ou 17500) e o valor é preenchido pelas faixas, com a conta embaixo. Dá para mudar o valor à mão. O valor fica gravado na GRU; deixado vazio, a GRU usa o valor pelas faixas atuais.
- **Itens x quantidade:** o formulário mostra se os itens somam a quantidade da GRU (✓) ou quantas unidades sobram ou faltam. Salva assim mesmo, com aviso.
- **Nº do processo INMETRO:** saiu do formulário. O SQL deixa esse campo adicional inativo; os valores já gravados continuam guardados.

### Itens da GRU por planilha
- **⬆ Subir planilha dos itens:** Excel ou CSV com **SKU**, **lote** e **quantidade**. A descrição é opcional; sem ela, vem do cadastro. O sistema acha o cabeçalho sozinho, mesmo com um título em cima.
- **Linhas repetidas:** mesmo SKU e lote são somados. Um lote que já está na GRU fica com a quantidade da planilha.
- **Linhas de fora:** linhas sem lote ou com quantidade inválida ficam numa lista. SKU fora do cadastro de produtos entra, com aviso.
- **Quantidade da GRU:** sem quantidade digitada, a soma dos itens vira a quantidade da GRU e já preenche o valor.
- **📄 Modelo da planilha:** baixa o formato pronto.

### Telas mais limpas
- **GRUs:** ficaram só os filtros **Abertas · Finalizada · Todas**, na mesma linha dos botões. Saíram os filtros por status e a caixa de busca; para buscar, use os filtros de cada coluna da tabela. Ao abrir pelo card do painel, o status aparece com ✕ para tirar.
- **Acompanhamento (no formato do fluxo operacional):**
  - no alto, a GRU e os botões *Lançar desmontagem*, *Lançar aferição*, *Horas* e *Ficha da GRU*;
  - **⏱️ Fluxo operacional:** quatro caixas grandes ligadas por setas, *Aguardando desmontagem → Desmontado → Aferidos → Finalizado*, que somam a quantidade da GRU. Clicar numa caixa mostra na tabela só os SKUs daquela etapa; o ✕ volta para todos;
  - **Processamento operacional:** uma barra com a porcentagem aferida;
  - **📋 Controle de produtos:** a tabela com Item (SKU), Descrição, Lote, Qtd. total, Aguard., Desm., Afer., Status e os botões Desmontar e Aferir, com busca e **Exportar planilha**;
  - os **lançamentos** ficam recolhidos embaixo (clique para abrir).
- **Correção no modo teste:** quando uma versão nova atualizava os dados de exemplo já salvos no navegador, um erro fazia os exemplos serem criados de novo por cima, e tudo duplicava (ex.: uma GRU com o dobro de SKUs e 840 desmontados numa GRU de 540 un.). Isso foi corrigido. Para limpar os dados de teste que já duplicaram, clique em **↺ Zerar teste**.
- **Desmontados aguardando aferição:** não passa mais da quantidade do item, mesmo com lançamentos repetidos.

### Para atualizar
- Rode a **seção 27** do `supabase_sgq.sql` e troque o `index.html`. Nada é apagado.
  - A seção cria a quantidade na GRU e coloca as faixas da regra **se ainda não houver nenhuma**. Se você já tinha faixas cadastradas, confira na tela GRUs e ajuste para as do quadro acima.
  - Também deixa inativo o campo adicional do nº do processo INMETRO.
- Sem o SQL, a GRU é salva sem a quantidade (o valor é gravado) e o sistema avisa.

## O que mudou na versão 3.14: formulário FO.LG.007 no Descarte

- Em **Destinação › Descarte**, a tela ganhou a vista **📄 Formulário FO.LG.007**, ao lado de *📋 Controle do descarte* e *📊 Painel por motivo*. É o mesmo formulário do Estoque de Amostra: *Formulário de Solicitação para Destinação de Materiais*, Revisão 02. O menu não mudou.
- **+ Novo formulário:**
  - **Classificação:** escolha **🔴 Perfurocortante**, **🟢 Não perfurocortante** ou **🔴🟢 Os dois juntos**. Cada botão mostra quantos itens do saldo tem.
  - **Itens:** entram sozinhos os itens do **saldo atual** do descarte daquela classificação. Dá para desmarcar um a um ou com *Marcar todos / Desmarcar todos*. Um item que já está num formulário emitido não aparece de novo.
  - **Classificação do item:** vem do descarte ou, se ele não tiver, do cadastro do produto. Um item sem classificação fica de fora até ser classificado ali mesmo (*Perfuro / Não perfuro*). A classificação grava no descarte e, para quem edita produtos, no cadastro, e o item já entra marcado.
  - **Valores:** a quantidade é em caixas, e o custo vem da **base de valores** (custo por caixa do cadastro). Um item sem custo entra com R$ 0,00 e o sistema avisa.
  - **Partes 1.0, 2.0 e 4.0:** solicitante, data e motivo (Descarte, Doação, Uso Interno, Treinamento, Abastecimento, Avaria, Outros); responsável pela baixa, data, armazém de origem e destino; observações; os três autorizadores (Controladoria, Qualidade, Logística). Os nomes repetem os do último formulário.
- **Os dois juntos:** a parte 3.0 vem em dois blocos, Perfurocortante e Não perfurocortante, cada um com quantidade de itens, caixas e subtotal. No fim vem o **TOTAL** geral.
- **Número:** `FO.LG.007-AAAA-NNNN`.
- **🔗 Juntar selecionados em um só:** marque 2 ou mais formulários ainda não baixados. Os originais são excluídos e o novo recebe outro número, com os blocos separados se forem de classificações diferentes.
- **📥 Excel** e **📄 PDF**, no formulário aberto e em cada linha da lista, no layout do FO.LG.007, com o logo:
  - **PDF:** gerado no próprio navegador, com *Página 1 de N*. Quando os itens não cabem, continua na página seguinte com o cabeçalho repetido e a parte 3.0 marcada *(continuação)*.
  - **Excel:** tem a fórmula do custo total em cada linha.
- **🗑 Dar baixa (descartar itens):** abre o mesmo *Marcar como descartado* do controle, já com o número do formulário como **documento**, a data da baixa e a observação. Ao confirmar, os itens saem do saldo e entram no **descartado do ano**, e o formulário fica **Baixado** (com data e quem deu a baixa). Um formulário baixado só abre e baixa Excel/PDF.
- **Excluir:** um formulário emitido pode ser excluído; os itens continuam no saldo. Tudo fica no histórico de cada item e no log.

### Para atualizar

- Rode a **seção 26** do `supabase_sgq.sql` (cria a tabela `sgq_desc_formularios`; nada é apagado) e troque o `index.html`. Sem o SQL, a vista do formulário mostra um aviso e o resto do Descarte funciona normal.
- O Excel usa a biblioteca ExcelJS, carregada na hora pela internet (como no Estoque de Amostra); o PDF não precisa de nada.

## O que mudou na versão 3.13: Importação › Processos finalizados e histórico anterior

- No menu, **Importação** ganhou o item **Processos finalizados** (depois de Inspeção). O resto do menu não mudou, e a Inspeção continua com a aba *Liberados e finalizados*.
- A tela junta todos os processos **liberados e finalizados**: os que a inspeção liberou no sistema e o **histórico anterior** subido por planilha.
  - **Filtros:** ano e mês da liberação, fornecedor, origem (sistema ou histórico importado) e busca (PO, NF, dump, processo, SKU, lote, laudo).
  - **Cards:** processos finalizados, lotes e quantidade, lotes reprovados e o tempo médio da chegada no CD até a liberação.
  - **Lista:** clique para abrir o PO; **📄 FO.SQ.008** abre o formulário dos liberados no sistema; **Exportar Excel**.
- **⬆ Subir histórico** (para quem edita a inspeção):
  - **Formato:** Excel ou CSV com uma linha por lote (o PO se repete) ou uma linha por processo. Só a coluna **PO** é obrigatória.
  - **Colunas reconhecidas pelo nome:** processo, fornecedor, NF, nº dump, chegada no CD, data de liberação, inspetor (ou liberado por), laudo, horas, SKU, descrição, fabricante, lote, quantidade, fabricação, validade, resultado (Aprovado/Reprovado) e observação. Data completa ou só mês/ano.
  - **Modelo da planilha:** baixa um exemplo pronto.
  - **Prévia:** mostra os processos e lotes que entram. PO que já existe no sistema e linhas com erro ficam de fora e podem ser baixadas em Excel.
  - **Como entra:** como *Processo liberado e finalizado*, marcado **Histórico importado** (sem o formulário FO.SQ.008 do sistema). A partir daí, conta nos indicadores (Início, Dashboard da Importação, fornecedores) pela data de liberação. A ficha do PO mostra a marca.
- No Exportar Excel dos processos, um PO sem itens agora sai numa linha (antes ficava de fora).

### Para atualizar

- Rode a **seção 25** do `supabase_sgq.sql` (campo que marca o histórico importado; nada é apagado) e troque o `index.html`. Sem o SQL, a tela funciona, mas não sobe histórico (o sistema avisa).

## O que mudou na versão 3.12: retrabalho com acompanhamento dia a dia e simulação

A tela **Destinação › Retrabalho** ganhou três visões no alto: **📋 Retrabalhos** (a lista de sempre), **📈 Acompanhamento** e **🧮 Simulação**.

### 📈 Acompanhamento (como o dos esfigmomanômetros)

- Abre no retrabalho **em andamento agora**; troque no seletor (em andamento, aguardando e os concluídos mais recentes).
- Mostra:
  - as etapas **Aguardando › Em execução › Concluído**;
  - a barra de progresso (**feito × total**, em unidades e caixas master) com a marca do **esperado até hoje** pela estimativa, e se está **adiantado ou atrasado** (em dias);
  - os cards **Feito**, **Falta**, **Dias trabalhados** (de ~N estimados), **Horas-homem** (das estimadas), **Ritmo** (unidades por dia e minutos por caixa, contra o estimado) e **Previsão de término** no ritmo atual (dias úteis);
  - o gráfico **realizado × planejado** (unidades acumuladas por dia útil);
  - a tabela dos **dias lançados**, com acumulado, %, pessoas, quem fez, horas-homem e unidades por hora, e **Exportar Excel**.
- **➕ Lançar o dia**, ao fim de cada dia:
  - data e **quantidade feita** (em caixas master, pacotes de venda ou unidades; o sistema converte);
  - **quem fez** (nomes separados por vírgula; as pessoas são contadas sozinhas);
  - **pessoas** e **horas por pessoa** (as horas-homem saem sozinhas, e dá para digitar o total);
  - observação.
- O primeiro dia lançado **inicia** o retrabalho. ✎ corrige e 🗑 exclui um dia, e tudo fica no histórico. No **✔ Concluir**, as horas e a data já vêm dos dias lançados.

### 🧮 Simulação

- Você informa:
  - a quantidade a retrabalhar (caixas master, pacotes de venda ou unidades);
  - as **unidades por pacote de venda** e **por caixa master** (o SKU puxa do cadastro: quantidade por embalagem e quantidade máster);
  - os **minutos para fazer 1** caixa master, pacote ou unidade;
  - a **jornada**, os **colaboradores** e o **início**.
- O **RESUMO GERAL** sai na hora: pacotes de venda, total em unidades, caixas master, **tempo estimado (horas)**, **equivalência em dias úteis** e **término previsto** (dias úteis de segunda a sexta, sem feriados). Exemplo: 76 caixas master × 400 un. (25 por pacote), 240 min por caixa = 1.216 pacotes, 30.400 un., 304 h, 38 dias úteis com 8 h/dia e 1 colaborador.
- A tabela **Com mais gente** mostra os dias e o término com 1 a 5 colaboradores.
- **📋 Copiar resumo** copia o texto do RESUMO GERAL.
- **💾 Salvar** grava a estimativa num retrabalho aberto (e pode trocar a quantidade dele) ou abre um retrabalho novo já preenchido. A partir daí, o acompanhamento compara o realizado com a estimativa, e **Rever a estimativa** volta para a simulação com os dados.

### Para atualizar

- Rode a **seção 24** do `supabase_sgq.sql` (tabela dos dias do retrabalho e a estimativa; nada é apagado) e troque o `index.html`. Sem o SQL, a simulação funciona, mas não dá para lançar os dias nem salvar a estimativa (o sistema avisa).

## O que mudou na versão 3.11: descarte por demanda (saldo atual)

### Relatório da demanda

- Em **Destinação › Descarte**, o botão **⬆ Relatório da demanda** sobe o Excel ou o CSV do relatório de cada demanda, com **código, descrição, lote, fab., val., quantidade (em caixas) e motivo**. O sistema acha as colunas pelo nome (Cód. Produto, Fab., Val., Qtde…), ignora linhas em branco e a linha de TOTAL, e aceita data completa ou só mês/ano (fab. 03/2025 = 01/03/2025; val. 03/2030 = 31/03/2030).
- Antes de subir, dê um **nome à demanda** (ex.: *Demanda 16/12/2026*) e confira a **prévia**: custo por caixa e total de cada linha, o que está **sem motivo**, **sem valor na base** ou com **SKU fora do cadastro**, e as linhas com erro (data impossível, quantidade inválida), que ficam de fora e podem ser baixadas em Excel. Linha igual a um item que já está no saldo (mesmo código, lote, validade e caixas) fica de fora, a não ser que você marque para subir.
- O **custo** é preenchido sozinho: caixas × custo por caixa do cadastro de produtos. A descrição, o fabricante, o país e o perfurocortante vêm do cadastro quando o relatório não traz.
- O **motivo** do relatório vira um motivo da lista (Vencido, Estoque, Desvio de Qualidade…), e o texto original fica como detalhe. **Sem motivo, o item sobe assim mesmo** e aparece como **Sem motivo**, para você definir depois.

### Saldo atual e descartado do ano

- Os itens entram no **Saldo atual** (*Aguardando descarte*) e **não contam como descartados**.
- Na lista, marque os itens (ou filtre a demanda e marque todos) e use:
  - **🏷 Definir motivo**;
  - **🗑️ Marcar como descartado:** data, método e MTR/CDF. O custo e as horas da destinação são divididos entre os itens pelas caixas.
- A partir da **data do descarte**, o item sai do saldo e entra no **descartado do ano**. O valor do material fica congelado nesse momento.
- O **Painel por motivo** também conta os descartados **pela data do descarte**. As entradas e o que ainda está no saldo continuam pelo mês de entrada.
- Filtros novos: **Sem motivo** e **Demanda**. A ficha e o Excel mostram a fabricação e a demanda.

### Base de valores

- O botão **⬆ Base de valores** (para quem edita o cadastro de produtos) sobe um Excel ou CSV com **código e valor por caixa**. Ele atualiza o **custo unitário no cadastro de produtos**, com histórico, e por padrão também o custo dos itens que ainda estão no saldo. Código que não está no cadastro fica de fora, numa lista para baixar.

### Para atualizar

- Rode a **seção 23** do `supabase_sgq.sql` (fabricação e demanda no descarte; nada é apagado) e troque o `index.html`. Sem o SQL, o relatório sobe, mas sem a fabricação e o nome da demanda (o sistema avisa).

## O que mudou na versão 3.10: etiqueta GS1-128 em paisagem

- **Layout novo, em paisagem e só com o essencial**, nesta ordem:
  - **PO**;
  - **SKU**, descrição abreviada e a **quantidade do palete** (ou da caixa), em destaque, só o número;
  - **lote, fabricação e validade**;
  - o **código GS1-128**, com o texto legível embaixo;
  - em letra bem pequena no rodapé, o palete (ex.: *Palete 2 de 2 · quebra · 22 cx × 50 un.*) e quantos paletes fechados e de quebra o lote tem.
- Saíram o cabeçalho da empresa, a NF, o fabricante e a chegada no CD.
- **Tamanhos:** 15 × 10 cm (padrão), 10 × 7,5 cm e 10 × 5 cm. A de 15 × 10 tem duas opções:
  - **rolo de 10 cm:** a página vai como 10 × 15 e a etiqueta sai girada 90°, como nas térmicas de 4 polegadas;
  - **papel deitado:** a página vai como 15 × 10.
- Na etiqueta de 15 × 10, as barras do código ficam com **0,5 mm** (4 pontos a 203 dpi, 6 a 300 dpi), o mínimo que o GS1 pede para etiquetas logísticas, mesmo com lote com letras.

### Para atualizar

- Só troque o `index.html`. O banco é o mesmo da 3.9: se ainda não rodou a seção 22 do `supabase_sgq.sql`, rode.

## O que mudou na versão 3.9: paletes no Dump e etiquetas GS1-128

### Divisão em paletes

- No **Dump**, as listas *Processos registrados* e *Dumps registrados* têm a coluna **Paletes** (📦 com o total; ⚠ quando falta dado no cadastro), há o botão **📦 Paletes** ao lado de *Dump registrada*, e a ficha do PO mostra o resumo com o botão **📦 Divisão em paletes e etiquetas GS1-128**.
- A tela pega a quantidade de cada item que está chegando e divide pelo **cadastro do produto**:
  - **caixas = quantidade ÷ un. por caixa** (campo *Quantidade máster (un. por caixa)*);
  - **paletes fechados = caixas ÷ caixas por palete** (campo novo *Caixas por palete (palete fechado)*); o que sobra é a **quebra**.
  - Exemplo: 2.800 ÷ 50 = 56 caixas → **1 palete fechado** de 34 caixas (1.700 un.) + **quebra de 22 caixas** (1.100 un.) = 2 paletes.
  - Quantidade que não fecha caixa vira **caixa incompleta** dentro do palete de quebra (ex.: 1.020 ÷ 50 = 20 caixas + 1 caixa com 20 un.).
  - Cada lote fica em palete separado. Mostra o total do PO (paletes, fechados, quebras, caixas) e baixa tudo em Excel.
- Item com cadastro incompleto aparece em destaque com o que falta e o botão **✎ Completar cadastro** (ou **➕ Cadastrar produto**, já com código, descrição e fabricante do PO). Ao salvar, volta para a divisão.

### Etiquetas GS1-128

- Na mesma tela: **uma etiqueta por palete** (palete 1 de 2 · fechado / quebra, com caixas × un. = total) ou **uma por caixa** (caixa 21 de 21 · incompleta), com 1 a 4 cópias de cada (desde a 3.10, em paisagem: veja acima).
- O código de barras é **GS1-128** com **(01) GTIN-14** da caixa máster (campo *GTIN/DUN master*; EAN-13 vira GTIN-14 com zero à esquerda), **(17) validade AAMMDD** e **(10) lote** — o mesmo conteúdo da etiqueta usada hoje. A etiqueta traz também produto, SKU, fabricante, lote, validade, fabricação, chegada no CD, PO e NF.
- Escolha a resolução da impressora (**203 ou 300 dpi**): cada barra do código sai com um número inteiro de pontos, sem distorção. Na impressora: papel do tamanho escolhido, margem nenhuma, escala 100%.
- O sistema **não gera etiqueta** com GTIN de dígito verificador errado, sem validade ou com lote fora do padrão GS1 (até 20 caracteres, sem espaço nem acento). Imprimir fica registrado no histórico do PO.

### Cadastro de produtos

- Campo novo **Caixas por palete (palete fechado)** no bloco Logístico; o rótulo da quantidade máster agora diz **(un. por caixa)**. A ficha mostra quantas unidades tem o palete fechado, o Dashboard do cadastro ganhou o indicador **Sem paletização**, e a importação reconhece colunas como “Caixas por palete”, “Un. por caixa” e “DUN14”.

### Para atualizar

- Rode a **seção 22** do `supabase_sgq.sql` (ou o arquivo inteiro: nada é apagado) e troque o `index.html`. Sem o SQL, a divisão funciona, mas o campo *Caixas por palete* não é gravado (o sistema avisa).

## O que mudou na versão 3.8: formulário enxuto, assinatura pelo gov.br, avaria sem número e sem CAPA

### Formulário FO.SQ.008

- **Identificação do recebimento** só com **fabricante, PO, NF de entrada, chegada no CD e lotes**. Saíram o fornecedor, a data de registro da dump, a data da inspeção e as quantidades recebida, liberada e segregada (as quantidades continuam por lote no resultado, e a data da inspeção na parte de responsáveis).
- Saiu a seção **Plano de amostragem** (e o campo na aba Dados da inspeção). A amostra continua por lote. As seções agora são: 1 Identificação · 2 Análise de embalagem · 3 Resultado por lote · 4 Ocorrências · 5 Conclusão · 6 Responsáveis e assinatura.

### Assinatura pelo gov.br

- A assinatura **não é mais feita dentro do sistema** (saíram o quadro de assinatura e a senha). Na aba **4 · Conclusão e liberação**, sem pendências, use **✔ Concluir e liberar o processo**: o formulário é gerado e guardado (com quem liberou, data e hora e o código de verificação) e o PO vai para **Processo liberado e finalizado**.
- Depois, abra o formulário, use **🖨 Imprimir / salvar PDF** e **assine o PDF pelo gov.br**. O formulário já sai com o espaço “assinatura digital gov.br” do responsável pela inspeção e liberação.
- A situação intermediária passou a se chamar **Inspecionado · aguardando liberação**. Só o administrador pode reabrir um processo liberado; nesse caso, gere e assine o novo PDF.

### Avaria sem número

- A avaria **não é mais controlada por número**: o código AV-0000 não aparece em nenhuma tela, ficha, lista, Excel, rastreio ou formulário. Ela aparece como **Avaria**, com data, origem, produto e lote. A lista de avarias não tem mais a coluna Código, e na planilha a coluna CÓDIGO fica em branco nas avarias. RNC, ocorrência, retrabalho, descarte e devolução continuam com número.

### Módulo CAPA removido

- Saíram a tela **CAPA** do menu, os botões **🎯 Abrir CAPA** (RNC, avaria, ocorrência, reclamação, devolução, transportadora, fornecedor, mudança e risco), a abertura automática de CAPA pelas auditorias, os cartões e gráficos de CAPA (Início, Dashboard executivo, Não conformidades, Fornecedores), a importação de CAPA, as listas de CAPA em Parâmetros, o contador do menu e as respostas da IA sobre CAPA.
- As CAPAs já registradas **continuam guardadas no banco** (tabelas capa e capa_acoes), só não aparecem mais. Nas auditorias, os achados antigos mantêm o vínculo guardado.

### Para atualizar

- Só troque o `index.html`. **Não muda o banco** nem a função sgq-ia.

## O que mudou na versão 3.7: formulário sem o critério de aceitação

- A seção 2 do FO.SQ.008 passou a ser só **Plano de amostragem** (amostra por lote e plano); o texto do critério de aceitação saiu do formulário. Vale também para os formulários já assinados, e o código de verificação continua conferindo.
- **Para atualizar:** só troque o `index.html`. Não muda o banco nem a função sgq-ia.

## O que mudou na versão 3.6: formulário FO.SQ.008 impresso em retrato

- O formulário FO.SQ.008 (prévia, formulário assinado e **🖨 Imprimir / salvar PDF**) passou de A4 deitado para **A4 em retrato (em pé)**, com “Pág. X de Y” no rodapé.
- Saíram do formulário o **nº da dump** e o **processo** (continuam no sistema, na ficha do PO e no Excel).
- Para caber na largura: a identificação do recebimento ficou em 4 colunas (com as quantidades recebida, liberada e segregada); no resultado por lote, o motivo, o registro (AV/RNC) e a destinação do lote reprovado aparecem numa linha logo abaixo dele. A conclusão e a assinatura não se dividem entre páginas.
- O conteúdo, as regras e a assinatura não mudaram. Os formulários já assinados também passam a abrir e imprimir em retrato, e o código de verificação continua conferindo (ele vale para os dados, não para o layout).
- **Para atualizar:** só troque o `index.html`. Não muda o banco nem a função sgq-ia.

## O que mudou na versão 3.5: importação redesenhada e formulário FO.SQ.008 assinado

> Na versão 3.8, a assinatura passou a ser feita pelo **gov.br** (veja acima): o que esta seção diz sobre o quadro de assinatura e a senha não vale mais.

### O que era o “Processo liberado” e o que mudou

Até a 3.4, o PO ia para **Aguardando liberação** no momento em que a dump era registrada, e para **Processo liberado** quando alguém clicava em *Liberar processo*, sem formulário. “Processo liberado” queria dizer só “inspeção encerrada no sistema”. Agora cada etapa tem um nome que diz o que aconteceu:

| Etapa | Quando muda | O que quer dizer |
|---|---|---|
| **Previsto** | o PO entra no FUP | ainda sem dump |
| **Processo registrado** | **📥 Dump registrada**, com o **dia de chegada no CD** | a carga tem dia para chegar |
| **Aguardando inspeção** | **sozinho, no dia da chegada** | chegou ao CD e falta inspecionar. Na inspeção aparece *Em inspeção* e, com todos os lotes inspecionados, *Inspecionado · aguardando assinatura* |
| **Processo liberado e finalizado** | **✍ Assinar e liberar** | inspeção concluída e formulário FO.SQ.008 assinado |

As telas Dump e Inspeção mostram, no alto, **Como o processo anda**: quantos POs estão em cada etapa (clique para abrir a tela).

### Dump: processo registrado com o dia de chegada

- **📥 Dump registrada** pede o **dia de chegada no CD** (obrigatório; vem a previsão do FUP), o nº da dump, a **NF de entrada** e uma observação. A tela explica o que vai acontecer: com data futura o PO fica *Processo registrado*; com a data de hoje (ou passada) vai direto para *Aguardando inspeção*.
- No dia da chegada, o primeiro acesso de quem tem permissão na Importação passa o PO para **Aguardando inspeção** e registra no histórico “Chegou ao CD (automático)”. Mesmo antes disso, as telas já o mostram como aguardando inspeção.
- **Processos registrados · aguardando a chegada**: os que ainda vão chegar. Na ficha do PO, **📅 Chegada no CD** muda a data (o motivo fica no histórico), **✔ Chegou hoje** adianta a chegada e **↩ Desfazer o dump** devolve o PO ao FUP (só antes de inspecionar).
- **Dumps registrados** mostra o registro da dump, a chegada no CD e a situação de cada PO. O prazo dos fornecedores e o painel da Importação passam a comparar a previsão com o **dia de chegada** (e o tempo **Chegada › liberação**).

### Inspeção em 4 abas

A inspeção abre numa ficha com quatro abas; cada aba mostra se está completa (✔). A análise e os dados são gravados enquanto você preenche (“✔ salvo”), então dá para parar e continuar depois.

1. **Lotes**: a **amostra por lote** (vem da última inspeção; preenche todas as linhas e dá para mudar em cada uma). **✔ Aprovar** grava a amostra; **✔ Aprovar os pendentes** aprova de uma vez os lotes que atenderam a todos os critérios; **✎** completa lote, quantidade, fabricação e validade.
2. **Análise de embalagem**: os 11 critérios do FO.SQ.008 em **C / NC / N/A** para embalagem primária, secundária e caixa master. Partículas no blister e sujidades no produto só existem na **embalagem primária**: nos outros níveis ficam **N/A fixo**. **✔ Marcar o que falta como C** agiliza; toda **NC** pede observação.
3. **Dados da inspeção**: data, inspetor(es), horas, laudo, NF, **plano de amostragem**, **condição da carga na descarga** (sem avaria / com avaria + o que foi encontrado) e observações.
4. **Conclusão e assinatura**: a lista do que falta para assinar (cada item leva à aba certa), a conclusão calculada pelos resultados, as quantidades liberada e segregada, os campos adicionais da inspeção (Parâmetros) e **✍ Assinar e liberar o processo**.

O botão de assinar só libera sem pendências: todos os lotes com resultado; lote, quantidade recebida e validade preenchidos; amostra em todos; **todo lote reprovado com destinação**; análise de embalagem completa, com as NC descritas; data, inspetor e horas; e a condição da carga. Carga com avaria e nenhum lote reprovado gera um aviso (não trava): se a avaria atinge algum lote, reprove a quantidade afetada.

### Reprovação: motivo e destinação ligados à aba Destinação

- **✕ Reprovar** pede: quantidade reprovada (parcial divide o lote em parte aprovada e parte segregada, como antes), amostra, **motivo** (lista **Motivos da reprovação na inspeção** em Parâmetros: Caixa master avariada, Embalagem secundária danificada, Rotulagem ilegível ou incorreta, Divergência de lote / validade...), o que foi encontrado, o registro (motivo de avaria sugere **Avaria**; os outros, **RNC**), a classificação e quem causou.
- **Destinação da quantidade reprovada**:
  - **📦 Readequação de caixas** → abre o **Retrabalho** (Destinação › Retrabalho) com “Readequação de caixas: troca da caixa / embalagem avariada”, executor e local. O recuperado passa pela Recuperação; a perda vai para o Descarte.
  - **🗑️ Descarte** → abre o **Descarte** (Destinação › Descarte) com o motivo e a classificação do material.
  - **↩️ Devolução ao fornecedor** → o registro fica *Aguardando devolução*.
  - **⏳ Definir depois** → o registro fica aberto, com o link **definir destinação** na linha do lote (abre a destinação e volta para a inspeção).
- O motivo e a destinação aparecem na linha do lote, na ficha do PO, no Excel (colunas MOTIVO e DESTINAÇÃO) e no formulário.

### Assinatura e formulário FO.SQ.008 (Revisão 05)

- **✍ Assinar e liberar**: assinatura no quadro (dedo, caneta ou mouse), a declaração “realizei ou acompanhei esta inspeção” e a **senha do sistema** (confirma que é a pessoa logada). Ficam gravados: nome, data e hora, a imagem da assinatura e um **código de verificação**.
- O formulário é guardado **como foi assinado**: se depois alguém mudar um cadastro, o formulário não muda. Ao abrir, o sistema confere o código e mostra “✔ conferido” (ou avisa se não confere). O banco não deixa mudar um formulário assinado; só o **administrador** pode **↩ Reabrir** o processo (com motivo; o histórico guarda quem tinha assinado e o código).
- **📄 Prévia do formulário** durante a inspeção (com a marca “PRÉVIA · NÃO ASSINADO”) e **📄 Formulário** nos processos liberados: **🖨 Imprimir / salvar PDF** (A4 em retrato, com “Pág. X de Y”) ou **↗ Abrir em outra aba**. Processos liberados antes da 3.5 abrem o formulário montado com os dados do sistema, marcado “sem assinatura eletrônica”.

O que mudou no formulário em relação à Rev. 04, para não gerar dúvida:

1. **Conclusão única e coerente com a inspeção**: sai dos resultados (Aprovado / Aprovado com restrição / Reprovado). Não existe mais “Outros”, e não dá para marcar “dentro dos critérios” com avaria registrada sem dizer o que aconteceu com ela.
2. **Avaria e NC com destino**: a Rev. 04 dizia na observação que havia uma caixa master avariada, mas todos os lotes estavam conformes e não dizia o que foi feito. Agora a seção 5 liga cada ocorrência ao lote, à quantidade, ao registro (AV/RNC) e à destinação.
3. **Quantidades em todos os lotes**: recebida, amostra, liberada e segregada, com total. Na Rev. 04 o “Total de unidades” ficou em branco; agora o sistema não assina sem a quantidade recebida.
4. **Plano de amostragem** escrito no formulário (seção 2).
5. **Análise com um campo por nível** (C, NC ou N/A), em vez de 9 colunas de X, e **N/A fixo** onde o critério não existe (partículas no blister e sujidades só na embalagem primária). “Quantidade de produto” virou “quantidade de unidades por embalagem indicada e conferida (ex.: C/500)”.
6. Saiu a coluna “Aplica todas as verificações acima?”, que confundia: o resultado é por lote.
7. **NF em campo próprio** (na Rev. 04 estava junto do PO), mais a chegada no CD e a **data da inspeção**.
8. **Quem assina**: um único responsável pela inspeção e liberação, com assinatura eletrônica (no lugar de “Responsável” + “Visto”, que ficou em branco), e os inspetores separados.
9. **Datas sem confusão**: o cabeçalho mostra a **vigência do modelo** (11/12/2026); as datas da inspeção estão nas seções 1 e 7. O rodapé traz o controle de revisões (Rev. 04 de 25/06/2026 e Rev. 05).

O cabeçalho sai como **FO.SQ.008 · Revisão 05 · vigência 11/12/2026**. Se o controle de documentos aprovar outro número ou data, isso é ajustado no sistema.

### Permissões

- Quem tem **Inspeção** com edição inspeciona, reprova com destinação (o banco deixa abrir o retrabalho e o descarte da reprovação) e assina. **Reabrir** um processo finalizado é só do administrador.

### Para atualizar

1. Rode o `supabase_sgq.sql` novo no Supabase (SQL Editor): ele cria a etapa **registrado** e os campos `data_chegada`, `nf`, `checklist`, `inspecao`, a assinatura e o formulário em `sgq_pos`, e `qtd_inspecionada`, `motivo` e `destinacao` em `sgq_po_itens` (seção 21). Os POs que já tinham dump recebem o dia de chegada igual à data da dump. Nada é apagado e pode rodar mais de uma vez.
2. Troque o `index.html`. Sem o SQL novo, o sistema funciona como antes (a data da dump vale como chegada e o processo é liberado sem assinatura) e as telas avisam para rodar o SQL.
3. No `index_TESTE.html`, o PO **IMP00074-SR** (o do formulário Rev. 04, com os 23 lotes) está aguardando inspeção, com a quantidade recebida em branco como no formulário original: dá para ver o que o sistema pede antes de assinar.

## O que mudou na versão 3.4: devoluções de clientes, quem causou e transportadoras

### Pós-venda › Devoluções de clientes

- Tela nova em **Processos › Pós-venda › Devoluções de clientes**. Cada devolução tem o número **DV-0001** e segue o fluxo **Cadastro › Conferência no CD › Qualidade › Resolução**, que aparece no andamento da ficha.
- **➕ Nova devolução**: cliente, NF de devolução e de venda, motivo (lista **Motivos da devolução** em Parâmetros), reclamação (nº do ticket, opcional), valor da NF, transportadora, CT-e, volumes, observação, evidências e os **itens** (SKU, descrição, lote e quantidade; o SKU puxa a descrição do cadastro). A NF de devolução não se repete para o mesmo cliente. Na ficha da reclamação há **📦 Registrar devolução**, que já vem com o cliente, o produto e o lote.
- **📦 Conferência do CD**: data de chegada, transportadora, CT-e, volumes recebidos e se chegou caixa avariada. Com avaria: volumes avariados, **ressalva anotada no CT-e** (sem ela fica difícil cobrar da transportadora), **quem causou** (vem Transportadora), gravidade, descrição e a quantidade avariada de cada item. **Cada item avariado abre uma avaria** em Não conformidades (origem “Devolução de cliente”), ligada à devolução, com quem causou e a transportadora. Refazer a conferência atualiza a mesma avaria, sem duplicar.
- **Qualidade**: a avaria segue o caminho de sempre (tratativa, destinação, retrabalho, recuperação, descarte). A ficha da avaria mostra a devolução e as fotos da conferência.
- **💰 Resolução**: crédito ao cliente, troca, reposição, sem crédito... (lista **Resolução da devolução**). A devolução fica **Encerrada** quando tem a resolução e as avarias dela estão finalizadas.
- Lista com indicadores (aguardando conferência, na Qualidade, aguardando resolução, com avaria, avarias a cada 100 volumes), filtros por situação, ano, transportadora e motivo, busca por cliente, NF, CT-e, SKU e lote. O menu mostra quantas devoluções aguardam a conferência.
- **📊 Painel**: devoluções por mês e por motivo, **avarias por transportadora** (a cada 100 volumes, com a meta), avarias sem ressalva, por cliente e quem causou. **Exportar painel (Excel)**.
- **Exportar Excel** sai com uma linha por item; **⬆ Importar** aceita a sua planilha do mesmo jeito: as linhas com a mesma NF de devolução e o mesmo cliente viram uma devolução, com os itens. Com avaria, volumes ou data de chegada preenchidos, a devolução entra como conferida e conta na avaliação da transportadora (a importação não abre avarias). Aceita nomes de coluna parecidos (NF, CT-e/CTE, Data de recebimento, Código do produto, QTD...).
- A rastreabilidade acha a devolução pela NF, pelo CT-e, pelo código DV ou pelo SKU/lote; o dashboard do Pós-venda ganhou o quadro das devoluções.

### Quem causou: decide quem é avaliado

- Avarias, RNC e ocorrências ganharam **Quem causou** (Fornecedor, Transportadora, Cliente ou CD (interno)) e **Transportadora**. Em branco, vale a **sugestão pela origem**: Inspeção de importação, Fornecedor / fabricante e Recebimento → Fornecedor; Transporte e Devolução de cliente → Transportadora; Armazenagem, Movimentação interna, Processo interno, Expedição e Inventário → CD (interno); outra origem → Fornecedor, se tiver fabricante.
- A **avaliação de fornecedores** passa a contar só as RNC/avarias (e os retrabalhos e horas delas) em que **quem causou = Fornecedor**. As da transportadora vão para a avaliação de transportadoras; as do cliente e do CD não contam para ninguém. Em **Ocorrências e NCs por fornecedor**, as que não contam aparecem marcadas “não conta”.
- **Atenção:** avarias antigas com origem Transporte, Devolução de cliente, Armazenagem ou Movimentação interna deixam de contar para o fornecedor (pela sugestão da origem). Se alguma foi mesmo do fornecedor, abra e escolha **Quem causou = Fornecedor**. As avaliações já registradas não mudam; o cálculo automático muda.
- O dashboard de Não conformidades mostra **Quem causou** e as **causadas pela transportadora**; o “Por fabricante” conta só o que o fornecedor causou. O Excel das avarias, RNC e ocorrências tem QUEM CAUSOU, TRANSPORTADORA e DEVOLUÇÃO.
- Se você já tinha criado em Parâmetros um campo adicional chamado **Transportadora**, ele continua valendo: o formulário mostra só ele, a importação manda a coluna para ele e a avaliação lê a transportadora dele.

### Retrabalho: tudo num lugar, com a origem

- O **Retrabalho** continua um só: o da importação (fornecedor) e o das avarias das devoluções (transportadora). A lista ganhou a coluna **Quem causou** (com a transportadora e a devolução DV), o filtro **Quem causou** e, no alto, as horas do ano por quem causou. A ficha do retrabalho mostra quem causou e o link da devolução. O Excel tem QUEM CAUSOU e TRANSPORTADORA.

### Fornecedores › Transportadoras

- Tela nova em **Processos › Fornecedores › Transportadoras**: **cadastro** (nome, CNPJ, contato, e-mail, telefone, ativa/inativa, observação e campos adicionais) e **avaliação por período** (ano + anual, semestre ou trimestre). A transportadora informada numa devolução ou avaria entra no cadastro sozinha; **⬆ Importar** sobe uma lista.
- Para cada transportadora: devoluções conferidas, volumes, volumes avariados, **avarias a cada 100 volumes** (volumes avariados ÷ volumes recebidos × 100), avarias sem ressalva no CT-e, avarias/RNC que ela causou (inclusive as que não vieram de devolução), retrabalho em horas e **custo** (horas × custo da hora da operação dos Custos da qualidade + material descartado). Situação **Dentro da meta** / **Fora da meta**.
- **Meta**: até **2** avarias a cada 100 volumes (padrão). Quem edita as avaliações de fornecedores muda em **✎ Meta**.
- Na ficha: desempenho no período, cadastro, devoluções, avarias causadas, histórico e **🎯 Abrir CAPA** (origem “Avaliação de transportadora”). Mudar o nome leva junto as devoluções e avarias dela. **Exportar avaliação (Excel)** com a avaliação e as avarias causadas.
- O assistente e a IA conhecem as devoluções e as transportadoras, e os pontos de atenção avisam a transportadora fora da meta e a devolução parada sem conferência.

### Permissões novas

- **Pós-venda · Devoluções de clientes** (`pv.devol`) e **Fornecedores · Transportadoras** (`forn.transp`). Administradores e editores já têm; para usuários personalizados, libere em **Usuários**. Quem faz a conferência no CD precisa de `pv.devol` com edição (o banco deixa essa pessoa abrir a avaria da devolução).

### Para atualizar

1. Rode o `supabase_sgq.sql` novo no Supabase (SQL Editor): ele cria as tabelas `sgq_devolucoes` e `sgq_transportadoras` e os campos `causador`, `transportadora` e `devolucao_id` nas não conformidades (seção 20). Nada é apagado e pode rodar mais de uma vez.
2. Troque o `index.html`. Sem o SQL novo, o sistema funciona como antes e as telas de Devoluções e Transportadoras avisam para rodar o SQL.

## O que mudou na versão 3.3: ficha do registro ANVISA e dados aplicados a todos os SKUs

### Clique no registro para ver os SKUs

- Em **Cadastro mestre › Registros ANVISA**, clique na linha do registro: abre a **ficha do registro** com todos os SKUs dele (inclusive os inativos, no fim da lista), com **código, produto, cor (com a bolinha), linha / categoria, marca, classe de risco e fabricante**. O código abre o produto, que ganha o botão **← Registro** para voltar.
- No alto da ficha: situação e validade do registro, fabricante e os botões **🏛️ Certificação** ou **✎ Validade**.
- Na ficha do produto, o Registro ANVISA tem o link **ver os N SKUs do registro**.

### Cor e busca na lista de registros

- Em **Produtos vinculados**, cada SKU aparece com a cor (bolinha + nome).
- As colunas novas **Linha / categoria** e **Marca · classe** mostram o valor comum do registro, “Hospitalar (2 sem)” quando falta em alguns SKUs ou “vários” quando os SKUs estão diferentes (passe o mouse para ver quais).
- A busca acha pela **cor, linha, categoria, marca e classe** (ex.: “azul” mostra os registros com SKU azul). A lista de produtos sem registro também mostra a cor.

### Linha, categoria, marca e classe de risco por registro

- Na ficha do registro, o quadro **Dados do registro** mostra o que já está em cada campo (igual em todos ou os valores diferentes, com a quantidade de SKUs).
- Preencha **linha, categoria, marca e/ou classe de risco** e clique em **Aplicar**: vale para **todos os SKUs marcados** (todos vêm marcados; desmarque o que não deve mudar). Campo em branco não muda nada.
- Antes de aplicar, a ficha mostra o que vai mudar (“Linha em 2 SKUs · Classe de risco em 3 SKUs”). Só os SKUs com diferença são gravados, cada um com o registro no **Histórico** do produto. A mesma grafia vale (hospitalar vira Hospitalar), e marca nova entra no cadastro de Marcas.
- Quem só tem permissão de ver os Registros ANVISA vê a ficha sem os campos de edição.

### Para atualizar

1. Troque o `index.html`. **O banco não mudou desde a 3.2** (linha, categoria e cor são da seção 19 do SQL; se ainda não rodou o `supabase_sgq.sql` da 3.2, rode antes: sem ele, marca e classe de risco funcionam, mas linha e categoria avisam para rodar o SQL).

## O que mudou na versão 3.2: linha, categoria e cor do produto; rolagem lateral nas listas

### Linha, categoria e cor no cadastro do produto

- Três campos novos na **Identificação** do produto: **Linha** (ex.: Hospitalar), **Categoria** (ex.: Anestesia) e **Cor** (para os produtos que têm cor).
- As sugestões ficam em **Parâmetros › Produtos** (listas Linhas de produto, Categorias de produto e Cores). O que já está nos produtos também aparece como sugestão. Dá para digitar um valor novo.
- **Mesma grafia para todos:** “hospitalar”, “HOSPITALAR” e “Hospitalar” viram a mesma linha (vale a grafia da lista dos Parâmetros ou a que já está no cadastro). Assim os filtros e os gráficos não se dividem por diferença de escrita.
- No formulário, ao escolher a linha, as categorias **já usadas nessa linha** aparecem primeiro. A cor mostra a bolinha da cor (Azul, Branco, Verde claro, Transparente...; “Azul/Branco” mostra as duas).

### Separar por linha e categoria

- **Produtos:** filtros **Linha** e **Categoria** no alto da lista, com a quantidade de produtos em cada um. Escolhida a linha, o filtro de categoria mostra **só as categorias dela**. “Sem linha” e “Sem categoria” acham o que falta classificar.
- A lista ganhou a coluna **Linha / categoria**; a cor aparece com a bolinha embaixo do nome do produto. A busca também encontra pela cor (“azul”, “transparente”).
- **Dashboard do cadastro:** cards de Linhas e Categorias (com quantos produtos estão sem) e os gráficos **Produtos por linha** e **Produtos por categoria**.
- Ficha do produto, **Exportar Excel**, modelo de importação e o resumo enviado à **IA** (produtos por linha e categoria) já incluem os campos.
- **Importação:** as colunas LINHA, CATEGORIA e COR da planilha ou do CSV entram com a mesma grafia; a prévia mostra quantos produtos ficaram em cada linha e categoria. (“CATEGORIA DE RISCO” não é confundida com a categoria.)

### Rolagem lateral nas listas largas

- Quando a lista tem mais colunas do que cabe na tela (ex.: Produtos num notebook), ela rola **para o lado dentro da caixa**, com a barra de rolagem sempre à vista embaixo da lista e o aviso “Há mais colunas à direita”. O título das colunas fica fixo ao rolar para baixo. Shift + rodinha do mouse também rola para o lado.
- As informações ficam numa linha só (sem espremer as colunas); em tela larga, o aviso some sozinho.

### Para atualizar

1. Rode o `supabase_sgq.sql` novo inteiro no **SQL Editor** (seção 19: cria as colunas linha, categoria e cor em pv_produtos). Nada é apagado.
2. Troque o `index.html`.
3. Se trocar o `index.html` antes de rodar o SQL, o cadastro continua funcionando; só ao preencher linha, categoria ou cor aparece o aviso para rodar o SQL (e a importação com essas colunas para na hora, sem gravar pela metade).

## O que mudou na versão 3.1: importar o cadastro inteiro de produtos (CSV) com segurança

Feito para subir a base completa (milhares de códigos) exportada do sistema da empresa em **CSV**.

### Leitura do CSV

- O SGQ agora lê o CSV sozinho, sem passar pelo leitor do Excel, que estragava dois tipos de valor: **número com vírgula decimal** (custo "12,50" virava 1250 e peso "0,250" virava 250) e **código com zero à esquerda** ("0408" virava 408).
- Reconhece o separador (; , tabulação ou |), o texto com acento em **UTF-8 ou Windows-1252** (o padrão do Excel e dos ERPs), campos entre aspas (com ; ou vírgula dentro) e linhas de título acima do cabeçalho.
- Números: 12,50 · 1.234,56 · R$ 1.234,56 · 1,234.56 (padrão americano, quando o arquivo usa ponto decimal). Datas impossíveis (31/02) ficam em branco em vez de travar a gravação.
- Vale para todas as importações (reclamações, FUP, GRUs, abas com ⬆ Importar), não só a de produtos.

### Prévia: confira antes de gravar

- Além de novos e para atualizar (contados direto no banco, na hora), a prévia mostra **como cada coluna foi lida**: separador e decimal do arquivo; na coluna **Ativo/Situação**, “A” → Sim, “I” → Não, “Inativo”, “Bloqueado”... → Não; valor que o sistema não reconhece **fica como está** (antes, qualquer valor diferente de S/Sim/1 desativava o produto); números e datas inválidos (ficam em branco) e códigos repetidos (vale a última linha).
- A tabela da prévia mostra fabricante, registro, **custo**, **peso** e **Ativo** já convertidos, para bater o olho antes de importar.
- Célula vazia continua sem apagar nada; produto novo sem Ativo entra **ativo** (antes, uma célula vazia em Ativo fazia o banco recusar o bloco inteiro de 500 produtos).

### Gravação

- Novos de 500 em 500; se o banco recusar um bloco, o sistema separa até achar só a(s) linha(s) com problema: as outras entram.
- Atualizações 6 de cada vez, só com as colunas que mudaram (antes, uma por vez: 2 mil produtos levavam vários minutos).
- **Barra de progresso** (“Gravando 3.500 de 7.210”); a janela não fecha no meio e o navegador avisa se você tentar sair da página.
- No fim, o **resumo**: cadastrados, atualizados, sem mudança e com erro, com o motivo de cada linha recusada e **Baixar erros (Excel)**. Se a internet cair, a gravação para e avisa: importe a mesma planilha de novo (o que já entrou vira atualização).
- O histórico de cada produto é gravado em lote; fabricantes, marcas e famílias novos entram sem duplicar (Medix e MEDIX são o mesmo).

### Telas rápidas com milhares de produtos

- Buscas por código, contagens por fabricante/marca/família e certificações por produto usam índices (antes, cada linha varria o cadastro inteiro).
- **Produtos certificados**, **Códigos de barras** e **Produtos sem registro** (Registros ANVISA) passam a ter páginas de 100.
- Medido com 7.210 produtos e 600 fabricantes: Produtos certificados caiu de 0,8 s para menos de 0,05 s; Painel executivo, Fornecedores e Avaliação de fornecedores, de 0,3–0,6 s para 0,05–0,2 s.

### Para atualizar

1. Troque o `index.html`. **O banco não mudou** (não precisa rodar SQL).
2. Na versão de teste (`index_TESTE.html`), que guarda os dados no navegador, o limite é de uns 5 MB: com a base inteira de produtos ele pode encher, e agora aparece um aviso em vez de perder os dados sem avisar. Para a base real, use a versão de produção.

## O que mudou na versão 3.0: controle do descarte e painel por motivo

A planilha de controle do descarte agora fica dentro do sistema, na tela **Destinação › Descarte**, em duas visões no alto da tela.

### 📋 Controle do descarte

- Cada descarte tem os campos da planilha: **mês de entrada**, **motivo**, **classificação do material**, produto (código e modelo comercializado), lote, **caixas**, **validade**, **perfurocortante**, **fabricante**, **país de origem**, **custo unitário** e **custo total** (caixas × unitário, calculado sozinho), **baixa de estoque**, **horas-homem da Qualidade**, detalhe do motivo e observação.
- **Motivos** (lista nos Parâmetros): Vencido, Importação, Devolução, Desvio de Qualidade, Estoque, Certificação, Nacional e o novo **Reciclável** (material que dá para reciclar). Motivo Reciclável já classifica o material como **Reciclável**.
- No **Novo descarte**, o código do produto puxa do cadastro a descrição, o fabricante, o país, se é perfurocortante e o custo unitário.
- O descarte que nasce de uma avaria, RNC ou ocorrência (destinação Descarte) e a perda do retrabalho e da recuperação já entram com o motivo sugerido pela origem, os dados do produto e o custo. Na destinação Descarte, você confirma o motivo e a classificação.
- Na lista: filtros por situação, motivo e classificação, busca por produto, lote, fabricante, MTR/CDF... e o botão **Descartar** em cada linha (registra a data, o método e o documento MTR/CDF: o processo fica finalizado). **✎ Editar** na ficha completa os dados a qualquer momento (nos descartes que vêm de uma não conformidade, o produto, o lote e as caixas ficam travados).
- **Exportar Excel** sai na mesma ordem da planilha de controle, com o CÓDIGO do descarte.
- **⬆ Importar** aceita a planilha de controle como ela é: ANO no alto (ex.: ANO 2026), cabeçalho em qualquer linha, títulos com quebra de linha, Mês só com o nome (Agosto), país “0”, valores com R$. Sem a coluna MOTIVO, o motivo sai da Observação (Avaria de Importação → Importação, Devolução avaria → Devolução, Avaria Nacional → Nacional, Desvio de Qualidade...). **Processo de descarte finalizado** Sim/Não vira Descartado/Aguardando descarte. Com o CÓDIGO (DS-0012) e “atualizar o cadastro”, a linha atualiza o descarte que já existe (ex.: marcar vários como finalizados de uma vez).

### 📊 Painel por motivo

- Filtros por ano e mês de entrada, motivo, classificação e perfurocortante; medir por **caixas**, **valor (R$)** ou **registros**.
- Cards: entraram no descarte, **descartados**, **a descartar**, recicláveis, perfurocortantes e horas-homem.
- Gráficos com o que já foi descartado (azul) e o que ainda vai ser descartado (laranja): **por motivo**, **por mês de entrada**, **por produto** e **por fabricante**.
- **Resumo por motivo** (o cálculo da planilha): registros, caixas descartadas e a descartar, valor descartado e a descartar, valor total e % do valor.
- **Exportar painel (Excel)** baixa o resumo e as linhas do período.
- O valor do material também passa a entrar nos **Custos da qualidade** (falha interna) e no resumo enviado à **IA corporativa**; o assistente responde “quanto descartamos por motivo?”.

### Para atualizar

1. Rode o `supabase_sgq.sql` novo inteiro no **SQL Editor** (seção 18: cria os campos do controle do descarte). Nada é apagado.
2. Troque o `index.html`. Sem rodar o SQL, o descarte novo dá erro ao salvar.
3. Os descartes antigos aparecem no painel com o motivo sugerido pela origem (aparece “sugerido pelo sistema” na ficha); ao editar ou registrar o descarte, o motivo fica gravado.

## O que mudou na versão 2.9: sem informação repetida

- **Saiu a linha de sub-abas** que ficava abaixo das Ferramentas: ela repetia as telas que o menu já mostra (ex.: Dashboard, Reclamações, Nova reclamação, Tecnovigilância, Relatórios).
- As telas do módulo ficam só no menu. Cada tela aberta pelo menu (ou pela busca, ou por um link) aparece como uma aba no alto, ao lado da aba Início, como antes.
- Para atualizar: troque o `index.html`. Não precisa rodar SQL nem publicar a função `sgq-ia` de novo (quem ainda está na 2.7 publica a função da 2.8, que é a mesma).

## O que mudou na versão 2.8: layout com abas e assistente de IA

### Layout novo

- **Menu (NAVEGAÇÃO):** azul-escuro, com um ícone redondo em cada seção. A seção da tela aberta fica destacada em azul e a tela fica marcada na árvore. O campo **Buscar tela...** fica no alto do menu (atalho **Ctrl+K**; as setas ↑ ↓ escolhem e o Enter abre). O **«** recolhe o menu.
- **Abas das telas:** cada tela aberta ganha uma aba no alto (até 8; passando disso, a mais antiga fecha). A aba **Início** é fixa. O **×** ou o botão do meio do mouse fecha a aba. As abas ficam guardadas para a próxima vez, em cada navegador.
- **FERRAMENTAS:** **?** abre a ajuda da tela no assistente, **⟳** atualiza os dados sem recarregar a página, **☆** guarda nos favoritos e **⊠** fecha a aba. Ao lado ficam o nome da tela e o botão **Perguntar à IA**.
- **Sub-abas:** as telas do mesmo módulo apareciam logo abaixo, com o número de pendências. (Saíram na 2.9, porque repetiam o menu.)
- **Seu nome** (canto superior direito) abre o menu com **Alterar senha** e **Sair**.
- **Listas em grade:** títulos das colunas em azul-marinho, fixos ao rolar; clique no título para ordenar (▲ crescente, ▼ decrescente, o 3º clique volta à ordem original; datas e números pelo valor); os campos abaixo dos títulos filtram por coluna; 50 linhas por página, com |◀ ◀◀ 1 2 ▶▶ ▶| e “Exibindo 1–50 de N”. A ordem e os filtros de cada lista ficam guardados enquanto o sistema está aberto. Reclamações e Produtos mantêm a paginação própria, com o rodapé no mesmo padrão.
- Os indicadores (cards) têm a borda colorida em cima e a página usa a largura toda da tela.

### Assistente de IA flutuante

- Botão redondo azul no canto inferior direito, em todas as telas e para todos os usuários. Abre o chat sem sair da tela: **⤢** amplia, **🗑** começa uma conversa nova, **Esc** fecha. A bolinha verde indica a IA conectada; a amarela, o modo guia.
- **Gera o que for pedido:** e-mails, POPs, ITs, relatórios, atas, comunicados, planos de ação (5W2H), análises de causa (5 porquês, Ishikawa, 8D), checklists, treinamentos e tabelas. Cada resposta tem **📋 Copiar**, **📄 Word**, **📊 Excel** (quando tem tabela) e **🖨 Imprimir/PDF**.
- **Analisa os números do SGQ**, com o mesmo resumo de dados de antes (sem anexos e sem documentos).
- **Ensina a usar o sistema:** guia de uso com o passo a passo de todas as telas e dos fluxos (não conformidade, importação, pós-venda, CAPA, esfigmos, planilhas, permissões). Os links da resposta abrem a tela. As sugestões mudam conforme a tela aberta.
- Ao entrar, um balão dá uma dica de uso (uma vez por sessão).
- A tela **IA corporativa** mostra o mesmo chat em tela cheia, com as análises automáticas ao lado.
- **Sem a IA ativada**, ou para quem não tem acesso à aba IA corporativa, o assistente responde pelo guia de uso (e, para quem tem acesso, pelas regras locais com os números). Pedidos de texto explicam que a IA precisa ser ativada.
- No **`index_TESTE.html`** o assistente vem ligado a uma IA de demonstração, com respostas de exemplo (e-mail, POP, plano 5W2H) marcadas como “Modo teste”, para você ver os botões de Word e Excel funcionando.

### Para atualizar

1. Troque o `index.html` no GitHub Pages e copie para ele a **URL**, a **chave** e o `iaFuncao` do bloco `SGQ_CONFIG` do arquivo antigo.
2. **Publique de novo a função `sgq-ia`** com o `supabase/functions/sgq-ia/index.ts` novo (Edge Functions → sgq-ia → Code → colar → Deploy; ou `supabase functions deploy sgq-ia`). Ela agora gera conteúdo livre, usa o guia de uso e responde mais longo. Opcional: o secret `SGQ_IA_MAX_TOKENS` (padrão 4096).
3. Não precisa rodar SQL.

## O que mudou na versão 2.7

### Nova reclamação: Reclamação ou Tecnovigilância

No topo da aba **Nova reclamação** fica a escolha do **tipo de registro**: **📮 Reclamação** ou **🩺 Tecnovigilância** (no lugar do Sim/Não que ficava no meio do formulário).

- Escolhendo **Tecnovigilância**, abrem no fim do formulário os campos da matriz LM.SQ.009: notificação, local da ocorrência, modelo e componente, ocorrência e códigos (blocos 1 a 5).
- **Nenhum campo é obrigatório.** O título e o botão viram “Nova tecnovigilância” e “Cadastrar tecnovigilância”.
- O **cadastro ANVISA** vem do produto escolhido e a **notificação recebida em** acompanha a data de abertura, até alguém digitar outro valor.
- As conferências continuam: data no futuro, ocorrência depois do recebimento e nº de notificação repetido.
- O que foi preenchido aparece na tela de Tecnovigilância e no histórico de notificação.

### Editar depois

- **Editar dados** (na ficha da reclamação) mostra os mesmos campos, já preenchidos, para completar ou corrigir. A investigação e a conclusão (bloco 6) não aparecem ali e continuam como estavam.
- A tela de **Tecnovigilância** continua com todos os campos, inclusive a investigação e a conclusão. As duas telas gravam no mesmo lugar.
- Cada mudança fica no histórico de notificação (ex.: “Campos: setor, modelo”).
- Trocar o tipo para Reclamação **não apaga** os dados da tecnovigilância: voltando para Tecnovigilância, eles aparecem de novo.

Não precisa rodar SQL.

## O que mudou na versão 2.6

### Aba Reclamações

Saiu o botão **➕ Nova reclamação** da aba Reclamações. O cadastro continua na aba **Nova reclamação** do menu (Processos › Pós-venda), sem mudança.

### Tecnovigilância com os campos da matriz LM.SQ.009

A tela de tecnovigilância (Pós-venda › Tecnovigilância, ou **🩺 Abrir tecnovigilância** na ficha da reclamação) ganhou os campos da **Matriz de Controle de Notificação (LM.SQ.009)**, em 6 blocos:

| Bloco | Campos |
|---|---|
| 1 · Notificação | Classificação (queixa técnica ou evento adverso), nº da notificação (Notivisa), data da notificação, notificação recebida em, data da ocorrência, canal, nº do SAC, cadastro ANVISA |
| 2 · Notificante e local | Reclamante, cidade e UF (vêm da reclamação), setor, procedimento e a opção **notificante confidencial** |
| 3 · Produto | Código, produto, marca, fabricante, lote, validade, quantidade e nota fiscal (vêm da reclamação), **modelo / medida** e **componente afetado** |
| 4 · Ocorrência | Descrição do problema, comunicação ao fornecedor (e a data), determinação de evento adverso, descrição do evento |
| 5 · Códigos | Código de nível 1 e de nível 2 na notificação; código 1 e código 2 após a notificação |
| 6 · Investigação e conclusão | RNC vinculada, conclusão (confirmada, provável, inconclusiva, descartada), comunicações feitas, parecer final e **análise concluída** (com a data) |

O que a reclamação já tinha (cliente, cidade, UF, código, produto, marca, fabricante, lote) não é digitado de novo: aparece na tela e sai na matriz.

Conferências ao salvar:

- data da ocorrência, do recebimento, da notificação e da comunicação ao fornecedor **não podem estar no futuro**;
- a ocorrência **não pode ser depois do recebimento** da notificação;
- o **mesmo nº de notificação** não entra em duas reclamações (espaços e tabulações são tirados);
- para marcar **análise concluída**, precisa de classificação, conclusão e parecer final.

As listas (descrição do problema, componente afetado, setor, procedimento e canal) ficam em **Parâmetros › Tecnovigilância** e começam com os valores usados na matriz. Escolher de uma lista evita o mesmo valor escrito de vários jeitos (na planilha de 2026 há, por exemplo, “Enfermaria”, “Engermaria” e “Eenfermaria”).

### Exportar a matriz

Na tela de Tecnovigilância, **Exportar matriz (LM.SQ.009)** gera o Excel com as **27 colunas da matriz, na mesma ordem** (N.°, notificação recebida em, data da ocorrência, nº da notificação... até histórico e conclusão), e depois o que o sistema guarda a mais (nº da reclamação, componente afetado, parecer...). Leva o que está filtrado na tela.

- **Notificante confidencial:** reclamante, cidade e UF saem como “Confidencial”.
- **SAC em branco:** sai “Não”.
- **Histórico:** “Análise concluída” ou “Em investigação pela empresa”.

### Rastreabilidade e RNC

- A **Rastreabilidade** acha pelo **nº da notificação** e mostra na linha do tempo a ocorrência, o recebimento da notificação e a conclusão, junto com a RNC vinculada.
- A ficha da **RNC** mostra quando ela está vinculada a uma tecnovigilância, com o link.

### Outros ajustes

- Uma janela aberta por cima de outra (ex.: tecnovigilância › RNC vinculada) começa do topo.
- O foco automático de uma janela não tira mais o cursor de quem já começou a digitar em outro campo.

### Banco

Não precisa rodar SQL: os campos novos ficam no campo `tv` (jsonb) da reclamação, que já existe.

## O que mudou na versão 2.5

### Retrabalho e descarte sem uma não conformidade

As telas **Retrabalho** e **Descarte** ganharam os botões **➕ Novo retrabalho** e **➕ Novo descarte**. Servem para o que não veio de uma avaria, RNC ou ocorrência: material achado no inventário, produto vencido no estoque, caixa danificada no recebimento.

- **Origem:** cada lançamento avulso tem uma origem (Inventário, Estoque, Recebimento, Vencimento, Devolução de cliente, Outro). A lista fica em **Parâmetros › Retrabalho** (ou Descarte) e pode ser editada.
- **Mesmo fluxo:** o retrabalho avulso segue igual ao que nasce de uma RNC: **Iniciar › Concluir** (recuperado + perda). O recuperado passa pela **Recuperação** e a perda vira um descarte.
- **Descarte na hora:** no Novo descarte, marque **“O material já foi descartado”** para registrar a data, o método e o MTR/CDF no mesmo passo.
- **Editar e excluir:** enquanto não foi concluído (retrabalho) ou descartado (descarte), o avulso tem o botão **✎ Editar**. O administrador também pode excluir.
- **Nas listas:** a coluna **Origem** mostra o código da não conformidade (RNC-0010) ou a origem do avulso (Inventário). A busca encontra pela origem, e o Excel leva a mesma coluna.

### Importar e exportar em cada aba

As abas de cadastro e de processo têm agora **⬆ Importar** ao lado do **Exportar Excel**:

| Onde | Importar | Exportar |
|---|---|---|
| Avarias, RNC, Ocorrências | ✔ | já existia |
| Retrabalho | ✔ | ✔ (novo) |
| Descarte | ✔ | já existia |
| Recuperação | — | ✔ (novo) |
| CAPA, Auditorias, Gestão documental (lista mestra), Gestão de riscos, Custos da qualidade | ✔ | já existia |
| Treinamentos (aba Colaboradores), Gestão de mudanças | ✔ | ✔ (novo) |
| Fabricantes e fornecedores, Certificações | ✔ | já existia |
| Controle de amostras, Ensaios laboratoriais, Clientes | ✔ | ✔ (novo) |
| GRUs (Esfigmos) | já existia | ✔ (novo) |
| Produtos | ✔ (atalho para a Importação de produtos) | já existia |

Como importar:

1. Clique em **⬆ Importar** e depois em **⬇ Baixar modelo**. O modelo tem as colunas da aba (as com * são obrigatórias) e uma aba **Instruções**, que explica cada coluna e lista as opções aceitas.
2. Preencha uma linha por registro e escolha o arquivo (Excel ou CSV).
3. O sistema confere **linha a linha antes de gravar** e mostra o que entra e o que tem problema (ex.: “linha 7: QUANTIDADE não é número”). Só as linhas certas são gravadas.

Regras da importação:

- **Datas** em dd/mm/aaaa; **números** aceitam vírgula (1.234,50); **Sim/Não** aceita S, N, X.
- **Seleções** aceitam maiúsculas e minúsculas e palavras sem acento (“concluido” vira “Concluído”). Onde a lista é sugestão (origem, método, norma), outro valor também entra.
- **Campos adicionais** (Parâmetros) entram como colunas com o nome do campo: já vêm no modelo.
- **Cadastros com chave** (colaborador, documento, fornecedor, certificação, cliente): se já existir, você escolhe **ignorar a linha** ou **atualizar o cadastro**. Atualizar só muda as colunas preenchidas.
- **Processos entram abertos:** CAPA na Análise de causa, auditoria Planejada, mudança Solicitada, avaria/RNC/ocorrência Aberta (a destinação é feita na tela). Para trazer histórico já resolvido, use a situação **Encerrado** ou **Liberado** com a destinação.
- **Retrabalho concluído** na planilha: o recuperado entra como já liberado e a perda fica só registrada.
- O que já foi exportado volta pela importação (as colunas são reconhecidas). Atenção: importar de novo cria registros repetidos, menos nos cadastros com chave.

A exportação leva o que está filtrado na tela, com as mesmas colunas do modelo.

### Menu azul

O fundo do menu ficou azul-marinho, e só as abas das seções (Consulta, Favoritos, Painéis...) ficaram em azul-claro.

### Banco

Rode o `supabase_sgq.sql` novo (seção 17): ele libera o retrabalho e o descarte sem não conformidade e cria a coluna de origem. Sem isso, o **Novo retrabalho** e o **Novo descarte** dão erro.

## Atualizar a partir da versão anterior

1. Rode o `supabase_sgq.sql` novo inteiro no **SQL Editor**, por cima do banco que já existe. Nada é apagado.
2. Troque o `index.html` no GitHub Pages pelo novo e copie para ele a **URL** e a **chave** do bloco `SGQ_CONFIG` do arquivo antigo.

O que acontece com os dados antigos:

- **Auditorias e planos de ação de fornecedores** (Módulo 05) são copiados sozinhos para as novas telas de **Auditorias** e **CAPA**.
- **GRUs da versão anterior** continuam na lista. As GRUs pagas ou emitidas entram como **Finalizadas**, e as que estavam em andamento ficam como **Aguardando Desmontagem**, sem itens (dá para completar ou excluir).
- **Lotes e movimentações de esfigmos** do modelo antigo (por lote) ficam guardados no banco, mas não aparecem mais: o fluxo novo começa pela GRU. Se eram só testes, não é preciso fazer nada. Se eram dados reais, me mande a planilha e eu monto a importação.

## IA corporativa (opcional)

Sem configurar nada, o **assistente** (botão azul no canto da tela) já ensina a usar o sistema pelo guia de uso, e a tela **IA corporativa** mostra as análises automáticas (tendências, pontos de atenção) e responde perguntas por regras locais. Para gerar textos, documentos e tabelas e ter respostas livres, com a IA da Anthropic:

1. No Supabase, abra **Edge Functions → Deploy a new function → Via Editor**, dê o nome **sgq-ia**, cole o conteúdo de `supabase/functions/sgq-ia/index.ts` e publique.
2. Em **Edge Functions → Secrets**, cadastre `ANTHROPIC_API_KEY` com a chave da API da Anthropic (console.anthropic.com). Opcionais: `SGQ_IA_MODELO` para trocar o modelo (padrão `claude-sonnet-5-5`) e `SGQ_IA_MAX_TOKENS` para o tamanho máximo da resposta (padrão 4096).
3. No `index.html`, no bloco `SGQ_CONFIG`, preencha `iaFuncao: 'sgq-ia'`.

A chave fica guardada no Supabase e nunca vai para o `index.html`. A função só responde para usuário ativo e com acesso à aba **IA corporativa**. Junto com a pergunta vão um resumo dos números do sistema (sem anexos e sem documentos), a tela aberta e o guia de uso das telas liberadas para a pessoa; o guia fica em cache entre as perguntas, o que deixa a resposta mais rápida e mais barata. O uso da API é cobrado pela Anthropic.

## Sistema de gestão

**Dashboard executivo:** RNCs abertas, CAPAs em atraso, aderência aos treinamentos, documentos com revisão vencida, riscos críticos e custos da qualidade. Também mostra reclamações, fornecedores críticos, certificações em alerta, mudanças, auditorias atrasadas, GRUs abertas e os destaques da IA. Cada cartão abre a tela correspondente.

**CAPA (ação corretiva e preventiva):** um CAPA só para o sistema inteiro, com as etapas **Origem › Causa raiz › Plano de ação › Execução › Eficácia › Encerramento**.
- Abre a partir de RNC, avaria, ocorrência, reclamação, auditoria, avaliação de fornecedor, risco e mudança. O botão **🎯 Abrir CAPA** aparece na ficha de cada um, e a CAPA guarda o link para a origem.
- Causa raiz por 5 Porquês, Ishikawa (6M), árvore de falhas ou outro método.
- Cada ação do plano tem responsável e prazo. Para marcar como concluída, é obrigatório informar a evidência.
- **Eficácia:** se for ineficaz, a CAPA volta para a análise de causa. Só encerra depois de comprovada a eficácia, e isso vale também no banco.
- CAPA com prazo vencido (da CAPA ou de qualquer ação) aparece como **atrasada**, com um número vermelho no menu.

**Auditorias:** internas, de fornecedores e de certificações, com norma, escopo, auditor, equipe, nota, resultado, custo, conclusão e relatório anexado.
- Os achados são NC maior, NC menor, observação e oportunidade de melhoria.
- Ao salvar a auditoria como **Realizada**, cada NC maior ou NC menor **abre uma CAPA automaticamente**, com prazo de 30 dias (maior) ou 60 dias (menor).
- As auditorias de fornecedor entram na avaliação do fornecedor (critério Auditorias).

**Treinamentos:**
- **Matriz de competências:** colaborador × treinamento, com ✓ em dia, ! vence em 30 dias ou nova revisão do documento, ✕ pendente ou vencido.
- **Treinamentos obrigatórios por função** (ou para todos) e validade em meses.
- **Alertas** de pendentes, vencidos e a vencer, com o botão para registrar.
- **Registro em grupo:** o botão “Marcar quem tem pendência” já seleciona os participantes.

**Gestão documental:** POPs, ITs, formulários, manuais, políticas e planos, com código, área, elaborador, revisor e aprovador.
- O fluxo é **Rascunho › Em aprovação › Vigente › Obsoleto**, com o arquivo de cada revisão.
- Só o aprovador do documento (ou o administrador) aprova. Se reprovar, a revisão volta para rascunho com o motivo.
- Revisão periódica (por exemplo, a cada 24 meses), com alerta de revisão vencida. A lista mestra sai em Excel.
- Quando o documento **exige treinamento**, a aprovação de uma revisão nova deixa o treinamento pendente na matriz para as funções envolvidas.

**Gestão de mudanças:** **Solicitação › Avaliação de impacto › Aprovação › Implantação › Verificação › Encerramento**.
- A avaliação de impacto **regulatório** (notificação ao órgão, registros, certificações, rotulagem) e de **qualidade** (nível, validação e treinamento) é obrigatória antes de enviar para aprovação e antes da implantação. O banco também impede.
- Da mudança, dá para registrar o risco e abrir CAPA.

**Gestão de riscos (FMEA):** **Severidade × Ocorrência × Detecção**, de 1 a 10 cada, dão o **RPN**.

| RPN | Nível |
|---|---|
| 200 ou mais | Crítico |
| 120 a 199 (ou severidade 9–10) | Alto |
| 60 a 119 | Médio |
| abaixo de 60 | Baixo |

A tela também tem a matriz S × O, o risco residual depois das ações, os maiores RPN e o botão para abrir CAPA.

**Custos da qualidade:** separados em prevenção, avaliação, falha interna e falha externa. Muitos entram sozinhos:

| Origem | Categoria | Cálculo |
|---|---|---|
| Retrabalho concluído | Falha interna | horas × custo da hora da operação |
| Descarte | Falha interna | custo da destinação + quantidade × custo unitário do produto |
| Pós-venda: devolução, reposição, bonificação, crédito | Falha externa | valor da ação informado na reclamação |
| Inspeção de importação | Avaliação | horas × custo da hora da Qualidade |
| GRU, ensaios e auditorias | Avaliação | valor de cada um |
| Treinamentos | Prevenção | horas × custo da hora da Qualidade |

- Os outros custos (calibração, consultoria, frete de devolução, recall) entram como **lançamento manual**.
- O custo da hora fica em **Parâmetros**. O custo unitário vem do Cadastro mestre de produtos (campo novo **Custo unitário**).

**IA corporativa:** análises automáticas (tendências dos últimos 3 meses contra os 3 anteriores, fornecedor com mais RNC, produto mais reclamado, CAPAs atrasadas, riscos sem ação, documentos e treinamentos vencidos, peso das falhas no custo) e perguntas em linguagem natural. Veja acima como ativar a IA completa.

## Fluxo geral: FUP › Dump › Inspeção › Tratativa › Finalização

**Importação**
- **FUP · Previstos:** cadastre os POs na mão ou importe a planilha com 3 a 6 meses de pedidos. A planilha precisa ter estas colunas: PO, SKU, fabricante, descrição, lote, quantidade, data de fabricação, validade e previsão de chegada no CD. A previsão pode ser de no máximo 6 meses à frente. Quando falta algum dado, o PO entra assim mesmo, marcado como **aguardando informação**.
- **Dump:** o botão **Dump registrada**, com o dia de chegada no CD, passa o PO para **Processo registrado**; no dia da chegada ele vai sozinho para **Aguardando inspeção**. Dali também saem a **divisão em paletes** (fechados e quebra) e as **etiquetas GS1-128** (versão 3.9).
- **Inspeção:** cada item é marcado como **Conforme** ou **Não conforme**.
  - Na reprovação parcial, o item vira duas linhas. Por exemplo: chegaram 1.500, aprova 1.400 e reprova 100.
  - A parte reprovada abre automaticamente uma **RNC** ou uma **Avaria**.
  - Com todos os itens inspecionados, você informa as horas, quem inspecionou e o laudo, e o processo fica **liberado**.

**Não conformidades (Avarias, RNC, Ocorrências):** cada registro passa por **Registro → Tratativa → Destinação → Finalização**. A tratativa tem causa, ação imediata, ação corretiva, responsável e prazo. Também dá para anexar evidências e ver o histórico.

**Regra crítica:** nenhum registro pode ser encerrado sem destinação final. Isso é garantido também no banco. As destinações são:

| Destinação | Caminho | Status final |
|---|---|---|
| Retrabalho | Retrabalho → Recuperação (conferência) → Liberado | **Liberado** (recuperado) |
| Retrabalho com perda | a perda vai para Descarte | **Encerrado** (recuperado parcial + perda) |
| Descarte | Descarte com MTR/CDF | **Encerrado** (perda) |
| Devolução ao fornecedor | NF de devolução | **Encerrado** (devolvido) |
| Liberado no estado | justificativa + aprovador | **Liberado** |

**Destinação**
- **Retrabalho:** iniciar e concluir, informando a quantidade recuperada, a perda e as horas.
- **Recuperação:** a Qualidade confere o material recuperado e libera. O que for reprovado nessa conferência vai para descarte.
- **Descarte:** registra data, método, empresa, documento (MTR/CDF), custo e evidências.

**Rastreabilidade:** digite um PO, SKU, lote ou código (por exemplo, RNC-0001) para ver a linha do tempo inteira, incluindo as reclamações do pós-venda daquele lote.

**Início:** mostra os indicadores da inspeção do mês (processos, laudos, SKUs distintos, lotes e horas) e o fluxo atual de cada etapa. Também mostra os gráficos mensais e a lista de **registros sem destinação final**.

## Cadastro mestre (Módulo 02)

É a fonte única dos produtos para todo o sistema: FUP, inspeção, não conformidades, pós-venda e regulatório usam este cadastro.

- **Dashboard:** produtos ativos e inativos; produtos por fabricante, marca, país e família; registro ANVISA (com, vencido, vencendo); tecnovigilância; perfurocortantes; GTIN e NCM.
- **Produtos:** os dados de identificação, regulatórios e logísticos, separados em blocos.
  - Os regulatórios incluem registro e validade, classe de risco, tecnovigilância, perfurocortante e estéril.
  - Os logísticos incluem os três GTIN, NCM, embalagens (quantidade máster = un. por caixa), **caixas por palete** (divisão em paletes e etiquetas GS1-128 do Dump), peso, dimensões, armazenagem, vida útil e o **custo unitário** (usado nos custos da qualidade).
  - A ficha de cada produto mostra também as certificações, reclamações, não conformidades e documentos dele.
- **Marcas e Famílias:** quando um produto usa um nome novo, ele entra sozinho no cadastro. Quando você renomeia, os produtos são atualizados. Os **fabricantes** ficam na tela **Fabricantes e fornecedores** (grupo Fornecedores), que é o mesmo cadastro.
- **Registros ANVISA:** agrupa os produtos por registro e mostra os vencidos e os que vencem em até 180 dias. Quando o registro tem certificação ANVISA em Regulatórios, a validade é a da certificação. Quando não tem, dá para atualizar a validade de todos os produtos daquele registro de uma vez.
- **Códigos de barras:** confere o dígito verificador do GTIN e avisa quando o mesmo código aparece em mais de um produto.
- **Documentos técnicos:** ficha técnica, IFU, FISPQ, laudos e certificados, com categoria e validade.
- **Importação:** pelo Excel, com um modelo para baixar. Código que já existe é atualizado, mas célula vazia não apaga o que já está no cadastro.
- **Histórico de alterações:** registra cada mudança: campo, valor antigo, valor novo, quem mudou e quando.

## Regulatórios (Módulo 03)

- **Certificações:** UL Solutions, ANVISA, INMETRO, CE Marking e ISO, com os produtos certificados de cada uma, a validade e a manutenção periódica (por exemplo, o follow-up trimestral da UL).
- **Alertas automáticos** antes do vencimento. Eles aparecem no Dashboard, no menu (número em vermelho) e no Início:

  | Dias antes do vencimento | Alerta |
  |---|---|
  | 365 | Abertura do processo |
  | 180 | Confirmação de amostras |
  | 120 | Documentos do fabricante |
  | 90 | Início do processo regulatório |
  | 60 | Alerta crítico |
  | 30 | Alerta de risco |

- **Processo de renovação:** a ficha da certificação mostra as etapas acima. Você conclui cada uma e, no fim, informa a nova validade em **Concluir renovação**.
- **Produtos certificados:** uma tabela com cada produto e as certificações por órgão, com filtros para ver o que está sem certificação ou com certificação vencida.
- **Controle de amostras:** a amostra passa por Solicitada ao fabricante → Recebida → Enviada ao laboratório → Recebida pelo laboratório. Cada passo grava a data e o rastreio.
- **Ensaios laboratoriais:** laboratório, norma, previsão, resultado, relatório e custo.
- **Documentos regulatórios:** certificados, relatórios de ensaio, declarações e protocolos, com validade e aviso de vencimento.
- **Histórico** de tudo o que foi feito e **Relatórios** com a situação por órgão, os vencimentos dos próximos 12 meses e a exportação em Excel.

## Esfigmomanômetros e Aferições INMETRO (Módulo 04)

A **GRU é a entidade principal**. Cada GRU tem itens (SKU, lote e quantidade), e cada item passa por **Desmontagem › Aferição** (aprovados e reprovados). O controle de selo foi removido.

**Status da GRU**, calculados sozinhos pelos itens:

| Status | Quando |
|---|---|
| Aguardando Desmontagem | nada desmontado ainda |
| Em Desmontagem | desmontagem começou, nenhuma aferição |
| Em Aferição | aferição começou, nenhum item finalizado |
| Parcialmente Finalizada | pelo menos um item finalizado (toda a quantidade aferida), mas não todos |
| Finalizada | **só quando o último item é finalizado**: a GRU fecha sozinha, com a data |

Se uma aferição for apagada, a GRU volta ao status certo. No banco real isso é feito por gatilho, então vale mesmo com várias pessoas lançando ao mesmo tempo.

O menu de Esfigmos tem só 4 abas:

1. **Dashboard:** GRUs por status, unidades em processo, desmontado, aferido, reprovado, GRUs finalizadas e horas no período. Também traz os indicadores gerenciais: taxa de reprovação, aferições por hora, custo GRU por unidade, lead time da GRU e GRUs finalizadas por mês.
2. **GRUs:** cadastro da GRU com nº, data, itens (SKU, descrição, lote e quantidade), pagamento (a emitir, emitida, paga), vencimento e valor pago.
   - Importa a planilha esfigmos.xlsx: uma linha por item, com GRU, SKU, descrição, lote, quantidade e, se houver, data, desmontados, aferidos e reprovados.
   - Mantém as **faixas de preço**: valor da GRU = valor fixo + valor por unidade × quantidade total da GRU. Se o valor pago for informado, ele prevalece. A tela tem um simulador.
3. **Acompanhamento:** mostra a **GRU que está sendo aferida agora** e os SKUs dela.
   - **Filtro de GRU:** escolha qualquer GRU, em andamento ou finalizada. O botão **↩ GRU em andamento agora** volta para a atual.
   - **As 4 etapas do processo:** Aguardando desmontagem, Desmontados (aguardando aferição), Aferido e Finalizados, com as unidades de cada uma. Clicar numa etapa mostra só os SKUs dela. Dá para buscar por SKU, descrição, lote ou marca.
   - **Cartão de cada SKU:** descrição, lote, fabricante, marca e registro ANVISA, vindos do Cadastro mestre. Mostra também a barra do processo, as quantidades (aguardando desmontagem, desmontados, aferido, aprovados, reprovados), o último lançamento e os botões **🔧 Desmontar** e **📏 Aferir**.
   - **Lançamentos:**
     - O sistema não deixa desmontar mais do que o item tem, nem aferir mais do que foi desmontado.
     - Na aferição, aprovados + reprovados precisa fechar com a quantidade, e a reprovação pede um motivo. Os reprovados viram **RNC** com um clique.
     - As horas da desmontagem e da aferição entram sozinhas. O botão **⏱️ Horas** lança horas avulsas (recebimento, montagem, documentação).
     - A lista dos lançamentos da GRU fica no fim da tela.
4. **Histórico:** as **GRUs finalizadas**, com filtro por ano e mês da finalização, situação do pagamento e busca por GRU, SKU ou lote.
   - **Indicadores:** GRUs finalizadas, aprovados, reprovados, valor, lead time médio e horas.
   - **Ao clicar numa GRU:** abre tudo dela, em itens (quantidade, aprovados, reprovados, períodos), períodos de desmontagem e aferição, semanas de aferição, responsáveis, horas, aferições por hora, valor (pago ou pelas faixas), pagamento, motivos de reprovação, RNC e observação. O botão **Ficha completa** abre todos os lançamentos e o histórico de alterações.
   - **Por SKU** e **Reprovações por motivo**.
   - **Exportar Excel**, com as abas GRUs finalizadas, Itens, Lançamentos e Por mês.

## Avaliação de Fornecedores (Módulo 05)

O fornecedor é o mesmo cadastro de fabricantes do Cadastro mestre. A ficha de cada fornecedor traz:

- homologação, risco e próxima reavaliação;
- o desempenho do ano;
- avaliações, auditorias e CAPAs;
- as certificações, RNCs, reclamações e POs dele.

**Avaliação automática.** O sistema calcula sozinho os critérios a partir dos dados que já existem; só os dois de atendimento são nota manual (0 a 10). Os pesos são os da especificação e podem ser ajustados.

| Critério | Peso | Como é calculado |
|---|---|---|
| Não conformidades | 30% | lotes reprovados na inspeção + RNC/avarias ÷ lotes inspecionados |
| Reclamações | 20% | −10 pontos por reclamação procedente |
| Retrabalhos | 15% | retrabalhos ÷ lotes |
| Horas impactadas | 5% | −2 pontos por hora de retrabalho |
| Entregas no prazo | 10% | % dos POs com dump até a previsão |
| Atendimento comercial | 5% | nota manual de 0 a 10 |
| Atendimento técnico | 5% | nota manual de 0 a 10 |
| Certificações vigentes | 5% | % das certificações do fornecedor que estão vigentes |
| Auditorias | 5% | média das notas das auditorias no período |

- Critério sem dados no período fica fora do cálculo, e o peso dele é redistribuído entre os outros.
- A avaliação é registrada por período: anual, semestre ou trimestre.

**Classificação:**

| Índice | Classificação |
|---|---|
| 95% a 100% | Excelente |
| 90% a 94,99% | Muito Bom |
| 80% a 89,99% | Atenção |
| 70% a 79,99% | Ruim |
| Abaixo de 70% | Crítico |

Quando a avaliação fica em Atenção, Ruim ou Crítico, o sistema oferece abrir uma **CAPA** já ligada ao fornecedor.

**Telas:**

- **Dashboard:** índice médio, classificação, piores índices, ranking com a nota de cada critério, média por critério e evolução das avaliações anuais.
- **Fabricantes e fornecedores:** o cadastro único (homologação, risco, índice, produtos), com exportação em Excel.
- **Avaliações:** avaliação automática por período.
- **Ocorrências e NCs:** RNC, avarias e ocorrências ligadas ao fornecedor, mais as reclamações do pós-venda e as entregas atrasadas.
- **Relatórios:** scorecard do ano, avaliações registradas, auditorias e CAPAs, tudo em Excel.
- As **auditorias de fornecedor** e as **CAPAs de fornecedor** ficam nas telas Auditorias e CAPA do Sistema de gestão (filtro por fornecedor). A ficha do fornecedor tem os botões para abrir uma ou outra.

## Regras de contagem da inspeção

- Cada PO liberado conta como **1 processo** e **1 laudo**.
- **Lotes:** conta cada item que entrou. Quando um item é dividido em aprovado e reprovado, as duas partes contam uma vez só.
- **SKUs:** conta os SKUs distintos no período.

## Perfis

- **Administrador:** acesso a tudo.
- **Editor:** lança e trata tudo, menos Usuários e Log.
- **Visualizador:** só consulta.
- **Personalizado:** você escolhe cada aba e se a pessoa só vê ou também edita.

As abas novas aparecem em **Usuários** para liberar por pessoa: Dashboard executivo, IA corporativa, CAPA, Auditorias, Treinamentos, Gestão documental, Gestão de mudanças, Gestão de riscos, Custos da qualidade e os Dashboards de Importação, Não conformidades e Destinação. Quem tem perfil personalizado precisa receber essas abas. Em Esfigmos, **Acompanhamento · desmontagem** e **Acompanhamento · aferição** liberam a tela de acompanhamento; com Editar, a pessoa lança cada etapa. **Histórico de GRUs finalizadas** libera o histórico. As antigas permissões “Fornecedores · Auditorias” e “Fornecedores · Planos de ação” saíram: para essas pessoas, libere **Auditorias** e **CAPA**. A permissão “Cadastro mestre · Listas de seleção” agora se chama **Parâmetros · listas de seleção e campos adicionais das abas**.
