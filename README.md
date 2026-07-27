# 🎬 Video Locadora

Sistema de controle para uma vídeo locadora, desenvolvido em **Progress OpenEdge (ABL)**, contemplando o cadastro de clientes, filmes, cidades e o controle de aluguéis, incluindo o controle financeiro dos clientes.

---

## 🎥 Demonstração do Projeto

<p align="center">
  <a href="https://www.youtube.com/watch?v=7xqVrWCZFc8" target="_blank">
    <img
      src="https://img.youtube.com/vi/7xqVrWCZFc8/maxresdefault.jpg"
      alt="Vídeo demonstrativo do projeto"
      width="800"
    />
  </a>
</p>

<p align="center">
  <strong>▶️ Clique na imagem para assistir ao vídeo demonstrativo no YouTube.</strong>
</p>

---

## 📋 Sobre o Projeto

O sistema permite:

- Cadastro de **Cidades**, **Clientes** e **Filmes**
- Controle de **Aluguéis**, associando múltiplos filmes a cada aluguel
- Validações de integridade (cliente/cidade/filme válidos antes de gravar)
- Bloqueio de exclusão de registros que estejam em uso em outras tabelas
- Eliminação em cascata dos itens de um aluguel ao eliminar o aluguel
- Exportação de dados em **JSON** e **CSV**
- Relatórios de dados cadastrais de clientes e de aluguéis por cliente

---
## 📁 Estrutura de Pastas

```
C:\locadora\
├── 1 - menu.bat          → Executável principal do sistema (Rode este .bat para iniciar).
├── Arquivos .p/.w        → Códigos gerais do sistema
├── parametros.pf         → Arquivo de configuração de sessão do Progress
├── dados\videoloc.df     → Estrutura do banco de dados
└── relatorios\           → Pasta onde os relatórios gerados são salvos
```

---

## 🗄️ Estrutura do Banco de Dados

O banco é composto pelas seguintes tabelas:

| Tabela | Descrição |
|---|---|
| `Cidades` | Cadastro de cidades |
| `Clientes` | Cadastro de clientes, vinculados a uma cidade |
| `Filmes` | Cadastro de filmes disponíveis para locação |
| `Alugueis` | Cabeçalho do aluguel, vinculado a um cliente |
| `Aluguel_filmes` | Itens do aluguel (filmes alugados em cada aluguel) |

Cada tabela possui sua própria sequência para geração automática de códigos (`seqCidade`, `seqCliente`, `seqFilme`, `seqAluguel`).

O arquivo de definição do banco (`videoloc.df`) está incluído neste repositório/pacote.

---

## ⚙️ Como Executar o Projeto

### Pré-requisitos

- Progress OpenEdge instalado (com `prowin.exe` disponível em `C:\Progress\OpenEdge\bin\`)

### Passo a passo

1. **Baixe o arquivo `.zip`** deste projeto e extraia o conteúdo.

2. **Copie a pasta `locadora`** extraída para a raiz do drive `C:`, de forma que o caminho final fique:
   ```
   C:\locadora\
   ```

3. **Crie a pasta do banco de dados**, se ainda não existir:
   ```
   C:\dados\
   ```

4. **Crie o banco de dados vazio** `videoloc.db` dentro de `C:\dados\`, utilizando o arquivo de estrutura `videoloc.df` incluído no projeto (via Progress Data Dictionary ou pelo utilitário `prodb`/`dbutil`, conforme o ambiente disponível).

5. **Execute o sistema**: dentro da pasta `C:\locadora\`, dê duplo clique no arquivo:
   ```
   1 - menu.bat
   ```

   Isso abrirá automaticamente o menu principal do sistema, sem necessidade de abrir o Progress Editor manualmente.

---

## 🖥️ Navegação no Sistema

A partir do menu principal, é possível acessar as telas de cadastro:

- **Cidades**
- **Clientes**
- **Filmes**
- **Aluguéis**

Todas as telas de cadastro seguem o mesmo padrão de navegação e botões:

| Botão | Função |
|---|---|
| `<<` | Vai para o primeiro registro |
| `<` | Vai para o registro anterior |
| `>` | Vai para o próximo registro |
| `>>` | Vai para o último registro |
| Adicionar | Cria um novo registro |
| Modificar | Altera o registro atual |
| Eliminar | Remove o registro atual |
| Salvar | Grava as alterações (inclusão ou alteração) |
| Cancelar | Cancela a inclusão/alteração em andamento |
| Exportar | Gera arquivos `.json` e `.csv` com os dados da tabela |
| Sair | Fecha a tela |

---

## 📁 Estrutura de Pastas

```
C:\locadora\
├── 1 - menu.bat          → Executável principal do sistema
├── parametros.pf         → Arquivo de configuração de sessão do Progress
├── videoloc.df           → Estrutura do banco de dados
├── telas\                → Programas-fonte (.p / .w) das telas do sistema
└── relatorios\           → Pasta onde os relatórios gerados são salvos
```

---

## 👤 Autor

Projeto desenvolvido como trabalho acadêmico para a disciplina de banco de dados / Progress OpenEdge.
