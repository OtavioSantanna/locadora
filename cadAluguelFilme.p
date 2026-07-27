DEFINE INPUT PARAMETER pCodAluguel AS INTEGER NO-UNDO.
DEFINE INPUT PARAMETER pCodItem    AS INTEGER NO-UNDO.
DEFINE INPUT PARAMETER pAction     AS CHARACTER NO-UNDO.

DEFINE BUTTON bt-save LABEL "Salvar".
DEFINE BUTTON bt-canc LABEL "Cancelar".

DEFINE VARIABLE cNomFilme AS CHARACTER FORMAT "x(30)" NO-UNDO.

DEFINE BUFFER bItem  FOR Aluguel_filmes.
DEFINE BUFFER bFilme FOR Filmes.

DEFINE FRAME f-item
    Aluguel_filmes.codFilme      COLON 20 LABEL "Filme" cNomFilme NO-LABEL SKIP
    Aluguel_filmes.numQuantidade COLON 20 LABEL "Quantidade" SKIP
    Aluguel_filmes.valTotal      COLON 20 LABEL "Valor Total" SKIP(1)
    bt-save bt-canc
    WITH SIDE-LABELS THREE-D SIZE 60 BY 8
         VIEW-AS DIALOG-BOX TITLE "Filmes A Alugar".

IF pAction = "mod" THEN DO:
    FIND Aluguel_filmes
        WHERE Aluguel_filmes.codAluguel = pCodAluguel
        AND   Aluguel_filmes.codItem = pCodItem
        NO-LOCK NO-ERROR.
    IF AVAILABLE Aluguel_filmes THEN DO:
        FIND FIRST Filmes WHERE Filmes.codFilme = Aluguel_filmes.codFilme NO-LOCK NO-ERROR.
        IF AVAILABLE Filmes THEN
            ASSIGN cNomFilme = Filmes.nomFilme.
        DISPLAY
            Aluguel_filmes.codFilme
            cNomFilme
            Aluguel_filmes.numQuantidade
            Aluguel_filmes.valTotal
            WITH FRAME f-item.
    END.
END.

ON 'leave' OF Aluguel_filmes.codFilme IN FRAME f-item DO:
    DEFINE VARIABLE iCodFilme AS INTEGER NO-UNDO.

    iCodFilme = INTEGER(Aluguel_filmes.codFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.

    FIND FIRST bFilme WHERE bFilme.codFilme = iCodFilme NO-LOCK NO-ERROR.
    IF NOT AVAILABLE bFilme THEN DO:
        MESSAGE "Codigo de filme invalido!" VIEW-AS ALERT-BOX ERROR.
        ASSIGN cNomFilme = "".
    END.
    ELSE
        ASSIGN cNomFilme = bFilme.nomFilme.

    DISPLAY cNomFilme WITH FRAME f-item.
    RUN piCalculaTotal.
END.

ON 'leave' OF Aluguel_filmes.numQuantidade IN FRAME f-item DO:
    RUN piCalculaTotal.
END.

ON 'choose' OF bt-save DO:
    DEFINE VARIABLE iCodFilme AS INTEGER NO-UNDO.
    DEFINE VARIABLE iProxItem AS INTEGER NO-UNDO.

    iCodFilme = INTEGER(Aluguel_filmes.codFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.

    FIND FIRST bFilme WHERE bFilme.codFilme = iCodFilme NO-LOCK NO-ERROR.
    IF NOT AVAILABLE bFilme THEN DO:
        MESSAGE "Nao e possivel salvar. Codigo de filme invalido!" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.

    IF pAction = "add" THEN DO:
        FOR LAST bItem NO-LOCK WHERE bItem.codAluguel = pCodAluguel:
            iProxItem = bItem.codItem + 1.
        END.
        IF iProxItem = 0 THEN iProxItem = 1.

        CREATE bItem.
        ASSIGN
            bItem.codAluguel = pCodAluguel
            bItem.codItem    = iProxItem.
    END.
    ELSE DO:
        FIND FIRST bItem
            WHERE bItem.codAluguel = pCodAluguel
            AND   bItem.codItem = pCodItem
            EXCLUSIVE-LOCK NO-ERROR.
    END.

    ASSIGN
        bItem.codFilme      = iCodFilme
        bItem.numQuantidade = INTEGER(Aluguel_filmes.numQuantidade:SCREEN-VALUE IN FRAME f-item)
        bItem.valTotal      = DECIMAL(Aluguel_filmes.valTotal:SCREEN-VALUE IN FRAME f-item).

    APPLY "WINDOW-CLOSE" TO FRAME f-item.
END.

ON 'choose' OF bt-canc DO:
    APPLY "WINDOW-CLOSE" TO FRAME f-item.
END.

PROCEDURE piCalculaTotal:
    DEFINE VARIABLE iCodFilme  AS INTEGER NO-UNDO.
    DEFINE VARIABLE iQtd       AS INTEGER NO-UNDO.
    DEFINE VARIABLE dValTotal  AS DECIMAL NO-UNDO.

    iCodFilme = INTEGER(Aluguel_filmes.codFilme:SCREEN-VALUE IN FRAME f-item) NO-ERROR.
    iQtd      = INTEGER(Aluguel_filmes.numQuantidade:SCREEN-VALUE IN FRAME f-item) NO-ERROR.

    FIND FIRST bFilme WHERE bFilme.codFilme = iCodFilme NO-LOCK NO-ERROR.
    IF AVAILABLE bFilme THEN
        ASSIGN dValTotal = bFilme.valFilme * iQtd.
    ELSE
        ASSIGN dValTotal = 0.

    DISPLAY dValTotal @ Aluguel_filmes.valTotal WITH FRAME f-item.
END PROCEDURE.

ENABLE Aluguel_filmes.codFilme
       Aluguel_filmes.numQuantidade
       Aluguel_filmes.valTotal
       bt-save bt-canc
       WITH FRAME f-item.

WAIT-FOR WINDOW-CLOSE OF FRAME f-item.
