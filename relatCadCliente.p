DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.

ASSIGN cArq = "c:\locadora\relatorios\RelatorioClientes.txt".
OUTPUT TO VALUE(cArq)
    CONVERT TARGET "utf-8".

PUT UNFORMATTED
    "==============================================================" SKIP
    "              RELATORIO DE CLIENTES" SKIP
    "==============================================================" SKIP(2).

FOR EACH Clientes NO-LOCK BY Clientes.codCliente:
    FIND FIRST Cidades NO-LOCK
        WHERE Cidades.codCidade = Clientes.codCidade
        NO-ERROR.
    PUT UNFORMATTED
        "Codigo....: " Clientes.codCliente SKIP
        "Nome......: " Clientes.nomCliente SKIP
        "Endereco..: " Clientes.codEndereco SKIP
        "Cidade....: "
            (IF AVAILABLE Cidades THEN Cidades.nomCidade ELSE "")
        SKIP
        "UF........: "
            (IF AVAILABLE Cidades THEN Cidades.codUF ELSE "")
        SKIP
        FILL("-",60) SKIP.
END.

OUTPUT CLOSE.
OS-COMMAND NO-WAIT VALUE(
    'notepad.exe "' + cArq + '"'
).
