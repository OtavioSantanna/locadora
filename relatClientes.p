DEF VAR cArquivo AS CHARACTER NO-UNDO.
cArquivo = "c:\locadora\relatorios\RelatorioClientes.txt".
OUTPUT TO VALUE(cArquivo)
    CONVERT TARGET "ibm850".

PUT UNFORMATTED
    "==============================================================" SKIP
    "               RELATORIO DE ALUGUEIS POR CLIENTE" SKIP
    "==============================================================" SKIP(2).

FOR EACH Clientes NO-LOCK:
    FIND FIRST Cidades NO-LOCK
        WHERE Cidades.codCidade = Clientes.codCidade
        NO-ERROR.

    PUT UNFORMATTED
        "Cliente.....: " Clientes.codCliente SKIP
        "Nome........: " Clientes.nomCliente SKIP
        "Endereco....: " Clientes.codEndereco SKIP
        "Cidade......: "
            (IF AVAILABLE Cidades THEN Cidades.nomCidade ELSE "Nao cadastrada")
        SKIP(1).

    IF CAN-FIND(FIRST Alugueis
                WHERE Alugueis.codCliente = Clientes.codCliente) THEN DO:
        FOR EACH Alugueis NO-LOCK
            WHERE Alugueis.codCliente = Clientes.codCliente:

            PUT UNFORMATTED
                "Aluguel....: " Alugueis.codAluguel SKIP
                "Data........: "
                STRING(Alugueis.datAluguel,"99/99/9999") SKIP
                "Observacao..: " Alugueis.observacao SKIP(1).

            PUT UNFORMATTED
                "--------------------------------------------------------------" SKIP
                "Item" AT 1
                "Filme" AT 7
                "Qtde" AT 35
                "Valor" AT 46
                SKIP
                "--------------------------------------------------------------" SKIP.

            FOR EACH Aluguel_Filmes NO-LOCK
                WHERE Aluguel_Filmes.codAluguel = Alugueis.codAluguel:
                FIND FIRST Filmes NO-LOCK
                    WHERE Filmes.codFilme = Aluguel_Filmes.codFilme
                    NO-ERROR.

                PUT UNFORMATTED
                    Aluguel_Filmes.codItem AT 1 FORMAT "9999"
                    (IF AVAILABLE Filmes THEN Filmes.nomFilme ELSE "Filme nao encontrado")
                        AT 7 FORMAT "x(25)"
                    Aluguel_Filmes.numQuantidade AT 34 FORMAT ">>9"
                    Aluguel_Filmes.valTotal AT 42 FORMAT "->>>,>>9.99"
                    SKIP.
            END.

            PUT UNFORMATTED
                "--------------------------------------------------------------" SKIP
                "Total do aluguel: "
                STRING(Alugueis.valAluguel,"->>>,>>9.99")
                SKIP(2).
        END.
    END.
    ELSE DO:
        PUT UNFORMATTED
            "Nenhum aluguel encontrado."
            SKIP(2).
    END.

    PUT UNFORMATTED
        "==============================================================" SKIP(2).
END.

OUTPUT CLOSE.
OS-COMMAND NO-WAIT VALUE(
    'notepad.exe "' + cArquivo + '"'
).
