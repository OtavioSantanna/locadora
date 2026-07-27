USING Progress.Json.ObjectModel.JsonArray FROM PROPATH.
USING Progress.Json.ObjectModel.JsonObject FROM PROPATH.

IF VALID-HANDLE(DEFAULT-WINDOW) THEN
    DEFAULT-WINDOW:VISIBLE = FALSE.

CURRENT-WINDOW:WIDTH = 160.

DEFINE BUTTON bt-pri LABEL "<<".
DEFINE BUTTON bt-ant LABEL "<".
DEFINE BUTTON bt-prox LABEL ">".
DEFINE BUTTON bt-ult LABEL ">>".
DEFINE BUTTON bt-add LABEL "Adicionar".
DEFINE BUTTON bt-mod LABEL "Modificar".
DEFINE BUTTON bt-del LABEL "Eliminar".
DEFINE BUTTON bt-save LABEL "Salvar".
DEFINE BUTTON bt-canc LABEL "Cancelar".
DEFINE BUTTON bt-sair LABEL "Sair" AUTO-ENDKEY.
DEFINE BUTTON bt-rel LABEL "Relatorio".
DEFINE BUTTON bt-exportar LABEL "Exportar".
DEFINE BUTTON bt-addItem LABEL "Adicionar".
DEFINE BUTTON bt-modItem LABEL "Modificar".
DEFINE BUTTON bt-delItem LABEL "Eliminar".

DEFINE VARIABLE cAction AS CHARACTER NO-UNDO.

DEFINE QUERY qAlug FOR Alugueis, Clientes, Cidades SCROLLING.
DEFINE QUERY qItensAluguel FOR Aluguel_filmes, Filmes.

DEFINE BROWSE bItensAluguel
    QUERY qItensAluguel
    DISPLAY
        Aluguel_filmes.codItem       COLUMN-LABEL "Item"
        Aluguel_filmes.codFilme      FORMAT ">>9"        LABEL "Filme"
        Filmes.nomFilme              FORMAT "x(25)"      LABEL "Filme" WIDTH 37
        Aluguel_filmes.numQuantidade FORMAT ">>9"        LABEL "Quantidade"
        Filmes.valFilme              FORMAT ">>>,>>9.99" LABEL "Valor"
        Aluguel_filmes.valTotal      FORMAT ">>>,>>9.99" LABEL "Total"
    WITH SEPARATORS 8 DOWN WIDTH 90.

DEFINE BUFFER bAlug FOR Alugueis.
DEFINE BUFFER bCli  FOR Clientes.
DEFINE BUFFER bCid  FOR Cidades.
DEFINE BUFFER bItem FOR Aluguel_filmes.

DEFINE FRAME f-alug
    bt-pri AT 10
    bt-ant
    bt-prox
    bt-ult SPACE(3)
    bt-add bt-mod bt-del bt-rel bt-exportar SPACE(3)
    bt-save bt-canc SPACE(3)
    bt-sair SKIP(1)
    Alugueis.codAluguel  COLON 20 LABEL "Aluguel" Alugueis.datAluguel LABEL "Data"
    Alugueis.codCliente  COLON 20 LABEL "Cliente"  Clientes.nomCliente NO-LABEL
    Clientes.codEndereco COLON 20 LABEL "Endereco"
    Cidades.codCidade    COLON 20 LABEL "Cidade"   Cidades.nomCidade NO-LABEL
    Alugueis.valAluguel  COLON 20 LABEL "Valor Total" FORMAT ">>>,>>9.99"
    Alugueis.observacao  VIEW-AS EDITOR SIZE 70 BY 1 COLON 20 LABEL "Observacao" SKIP(1)
    bItensAluguel AT ROW 12 COL 8 SKIP(1)
    SPACE(7) 
    bt-addItem
    bt-modItem
    bt-delItem
    WITH SIDE-LABELS THREE-D SIZE 150 BY 25
         VIEW-AS DIALOG-BOX TITLE "Alugueis".

ON 'choose' OF bt-pri DO:
    GET FIRST qAlug.
    RUN piOpenItens.
    RUN piMostra.
END.

ON 'choose' OF bt-ant DO:
    GET PREV qAlug.
    IF NOT AVAIL Alugueis THEN
        GET FIRST qAlug.
    RUN piOpenItens.
    RUN piMostra.
END.

ON 'choose' OF bt-prox DO:
    GET NEXT qAlug.
    IF NOT AVAIL Alugueis THEN
        GET LAST qAlug.
    RUN piOpenItens.
    RUN piMostra.
END.

ON 'choose' OF bt-ult DO:
    GET LAST qAlug.
    RUN piOpenItens.
    RUN piMostra.
END.

ON 'choose' OF bt-add DO:
    ASSIGN cAction = "add".

    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).

    CLEAR FRAME f-alug.
    DISPLAY
        (CURRENT-VALUE(seqAluguel) + 1) @ Alugueis.codAluguel
        TODAY @ Alugueis.datAluguel
        WITH FRAME f-alug.

    ASSIGN Alugueis.observacao:SCREEN-VALUE = "".

    APPLY "ENTRY" TO Alugueis.codCliente IN FRAME f-alug.
    HIDE BROWSE bItensAluguel.
END.

ON 'choose' OF bt-mod DO:
    ASSIGN cAction = "mod".
    RUN piHabilitaBotoes (INPUT FALSE).
    RUN piHabilitaCampos (INPUT TRUE).

    DISPLAY Alugueis.codAluguel WITH FRAME f-alug.
    RUN piMostra.
END.

ON 'choose' OF bt-del DO:
    DEFINE VARIABLE lEliminado AS LOGICAL NO-UNDO.

    RUN piEliminaAluguel (OUTPUT lEliminado).

    IF lEliminado THEN
        APPLY "choose" TO bt-pri.
END.

ON 'choose' OF bt-canc DO:
    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    
    IF AVAILABLE Alugueis THEN DO:
        RUN piMostra.
        VIEW BROWSE bItensAluguel.
        RUN piOpenItens.
    END.
    ELSE DO:
        CLEAR FRAME f-alug.
    END.
END.

ON 'leave' OF Alugueis.codCliente DO:
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    
    RUN piValidaCliente2 (INPUT Alugueis.codCliente:SCREEN-VALUE, OUTPUT lValid).
    
    IF lValid THEN DO:
        DISPLAY bCli.nomCliente @ Clientes.nomCliente 
                bCli.codEndereco @ Clientes.codEndereco 
                WITH FRAME f-alug.
        IF AVAILABLE bCid THEN
            DISPLAY bCid.nomCidade @ Cidades.nomCidade WITH FRAME f-alug.
        ELSE
            DISPLAY "*** Cidade nao cadastrada ***" @ Cidades.nomCidade WITH FRAME f-alug.
    END.
    ELSE
        DISPLAY
            "*** Cliente nao encontrado ***" @ Clientes.nomCliente
            "" @ Clientes.codEndereco
            "" @ Cidades.nomCidade
            WITH FRAME f-alug.
END.

ON 'choose' OF bt-save DO:
    DEFINE VARIABLE lValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE rNovo  AS ROWID NO-UNDO.

    RUN piValidaCliente (INPUT Alugueis.codCliente:SCREEN-VALUE, OUTPUT lValid).
    IF lValid = NO THEN DO:
        RETURN NO-APPLY.
    END.

    IF cAction = "add" THEN DO:
        CREATE bAlug.
    END.
    IF cAction = "mod" THEN DO:
        FIND FIRST bAlug
             WHERE bAlug.codAluguel = Alugueis.codAluguel
             EXCLUSIVE-LOCK NO-ERROR.
    END.

    ASSIGN
        bAlug.codCliente = INPUT Alugueis.codCliente
        bAlug.datAluguel = DATE(INPUT Alugueis.datAluguel)
        bAlug.observacao = INPUT Alugueis.observacao.

    rNovo = ROWID(bAlug).

    RUN piHabilitaBotoes (INPUT TRUE).
    RUN piHabilitaCampos (INPUT FALSE).
    RUN piOpenQuery (INPUT rNovo).
    RUN piMostra.
    VIEW BROWSE bItensAluguel.
    RUN piOpenItens.
END.

ON CHOOSE OF bt-rel DO:
    RUN relatClientes.p.
END.

ON 'choose' OF bt-addItem DO:
    RUN cadAluguelFilme.p (INPUT Alugueis.codAluguel, INPUT 0, INPUT "add").
    RUN piOpenItens.
    RUN piRecalculaTotal.
END.

ON 'choose' OF bt-modItem DO:
    RUN cadAluguelFilme.p (INPUT Alugueis.codAluguel, INPUT Aluguel_filmes.codItem, INPUT "mod").
    RUN piOpenItens.
    RUN piRecalculaTotal.
END.

ON 'choose' OF bt-delItem DO:
    IF AVAILABLE Aluguel_filmes THEN DO:
        FIND FIRST bItem EXCLUSIVE-LOCK
            WHERE bItem.codItem = Aluguel_filmes.codItem
            AND   bItem.codAluguel = Aluguel_filmes.codAluguel NO-ERROR.
        IF AVAILABLE bItem THEN
            DELETE bItem.
        RUN piOpenItens.
        RUN piRecalculaTotal.
    END.
END.

ON 'choose':U OF bt-exportar DO:
    RUN pi-exportar-csv.
    RUN pi-exportar-json.
END.

RUN piOpenQuery (?).
RUN piHabilitaBotoes (INPUT TRUE).
RUN piOpenItens.
APPLY "choose" TO bt-pri.

IF NOT AVAILABLE Alugueis THEN
    VIEW FRAME f-alug.

DO ON ERROR UNDO, LEAVE:
    WAIT-FOR WINDOW-CLOSE OF FRAME f-alug.
END.

PROCEDURE piOpenItens:
    OPEN QUERY qItensAluguel FOR EACH Aluguel_filmes NO-LOCK
        WHERE Aluguel_filmes.codAluguel = Alugueis.codAluguel,
        FIRST Filmes NO-LOCK WHERE Filmes.codFilme = Aluguel_filmes.codFilme.
END PROCEDURE.

PROCEDURE piRecalculaTotal:
    DEFINE VARIABLE dTotal AS DECIMAL NO-UNDO INITIAL 0.
    DEFINE BUFFER bAlugRecalc FOR Alugueis.

    FOR EACH Aluguel_filmes NO-LOCK
        WHERE Aluguel_filmes.codAluguel = Alugueis.codAluguel:
        ASSIGN dTotal = dTotal + Aluguel_filmes.valTotal.
    END.

    FIND bAlugRecalc
        WHERE bAlugRecalc.codAluguel = Alugueis.codAluguel
        EXCLUSIVE-LOCK NO-ERROR.
    IF AVAILABLE bAlugRecalc THEN
        ASSIGN bAlugRecalc.valAluguel = dTotal.

    DISPLAY Alugueis.valAluguel WITH FRAME f-alug.
END PROCEDURE.

PROCEDURE piMostra:
    IF AVAILABLE Alugueis THEN DO:
        DISPLAY
            Alugueis.codAluguel
            Alugueis.datAluguel
            Alugueis.codCliente
            Clientes.nomCliente
            Clientes.codEndereco
            Cidades.codCidade
            Cidades.nomCidade
            Alugueis.valAluguel
            Alugueis.observacao
            WITH FRAME f-alug.
    END.
    ELSE DO:
        CLEAR FRAME f-alug.
        ASSIGN Alugueis.observacao:SCREEN-VALUE IN FRAME f-alug = "".
    END.
END PROCEDURE.

PROCEDURE piOpenQuery:
    DEFINE INPUT PARAMETER pRowid AS ROWID NO-UNDO.
    
    DEFINE VARIABLE iCodAluguelAlvo AS INTEGER NO-UNDO.
    DEFINE BUFFER bAlugTemp FOR Alugueis.
    
    IF pRowid <> ? THEN DO:
        FIND bAlugTemp WHERE ROWID(bAlugTemp) = pRowid NO-LOCK NO-ERROR.
        IF AVAILABLE bAlugTemp THEN
            iCodAluguelAlvo = bAlugTemp.codAluguel.
    END.
    ELSE IF AVAILABLE Alugueis THEN
        iCodAluguelAlvo = Alugueis.codAluguel.

    OPEN QUERY qAlug FOR EACH Alugueis,
                     FIRST Clientes WHERE Clientes.codCliente = Alugueis.codCliente,
                     FIRST Cidades WHERE Cidades.codCidade = Clientes.codCidade.

    IF iCodAluguelAlvo <> 0 AND iCodAluguelAlvo <> ? THEN DO:
        GET FIRST qAlug.
        DO WHILE AVAILABLE Alugueis AND Alugueis.codAluguel <> iCodAluguelAlvo:
            GET NEXT qAlug.
        END.
        IF NOT AVAILABLE Alugueis THEN
            GET FIRST qAlug.
    END.
    ELSE
        GET FIRST qAlug.
END PROCEDURE.

PROCEDURE piHabilitaBotoes:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-alug:
       ASSIGN bt-pri:SENSITIVE  = pEnable
              bt-ant:SENSITIVE  = pEnable
              bt-prox:SENSITIVE = pEnable
              bt-ult:SENSITIVE  = pEnable
              bt-sair:SENSITIVE = pEnable
              bt-add:SENSITIVE  = pEnable
              bt-mod:SENSITIVE  = pEnable
              bt-del:SENSITIVE  = pEnable
              bt-rel:SENSITIVE  = pEnable
              bt-exportar:SENSITIVE = pEnable
              bt-addItem:SENSITIVE = pEnable
              bt-delItem:SENSITIVE = pEnable
              bt-modItem:SENSITIVE = pEnable
              bItensAluguel:SENSITIVE = pEnable
              bt-save:SENSITIVE = NOT pEnable
              bt-canc:SENSITIVE = NOT pEnable.
    END.
END PROCEDURE.

PROCEDURE piHabilitaCampos:
    DEFINE INPUT PARAMETER pEnable AS LOGICAL NO-UNDO.

    DO WITH FRAME f-alug:
       ASSIGN Alugueis.datAluguel:SENSITIVE = pEnable
              Alugueis.codCliente:SENSITIVE = pEnable
              Alugueis.observacao:SENSITIVE = pEnable
              Clientes.nomCliente:SENSITIVE = FALSE
              Clientes.codEndereco:SENSITIVE = FALSE
              Cidades.codCidade:SENSITIVE = FALSE
              Cidades.nomCidade:SENSITIVE = FALSE.
    END.
END PROCEDURE.

PROCEDURE piValidaCliente:
    DEFINE INPUT PARAMETER pCodCliente AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER pValid AS LOGICAL NO-UNDO INITIAL NO.

    DEFINE VARIABLE iCodCliente AS INTEGER NO-UNDO.

    iCodCliente = INTEGER(pCodCliente) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "Codigo de cliente invalido!" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    FIND FIRST bCli WHERE bCli.codCliente = iCodCliente NO-LOCK NO-ERROR.
    IF NOT AVAILABLE bCli THEN DO:
        MESSAGE "Cliente" pCodCliente "nao existe!" VIEW-AS ALERT-BOX ERROR.
        ASSIGN pValid = NO.
    END.
    ELSE
        ASSIGN pValid = YES.
END PROCEDURE.

PROCEDURE piEliminaAluguel:
    DEFINE OUTPUT PARAMETER pEliminado AS LOGICAL NO-UNDO INITIAL NO.

    DEFINE VARIABLE lConf AS LOGICAL NO-UNDO.
    DEFINE BUFFER bAluguel FOR Alugueis.

    MESSAGE "Confirma a eliminacao do aluguel" Alugueis.codAluguel "e todos os seus itens?"
            UPDATE lConf
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao".

    IF NOT lConf THEN
        RETURN.

    FIND bAluguel
        WHERE bAluguel.codAluguel = Alugueis.codAluguel
        EXCLUSIVE-LOCK NO-ERROR.

    IF AVAILABLE bAluguel THEN DO:
        DELETE bAluguel NO-ERROR.
        IF NOT ERROR-STATUS:ERROR THEN
            ASSIGN pEliminado = YES.
    END.
END PROCEDURE.

PROCEDURE piValidaCliente2:
    DEFINE INPUT PARAMETER pCodCliente AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER pValid AS LOGICAL NO-UNDO INITIAL NO.
    
    DEFINE VARIABLE iCodCliente AS INTEGER NO-UNDO.
    
    iCodCliente = INTEGER(pCodCliente) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN
        RETURN.
    
    FIND FIRST bCli WHERE bCli.codCliente = iCodCliente NO-LOCK NO-ERROR.
    IF AVAILABLE bCli THEN DO:
        FIND FIRST bCid WHERE bCid.codCidade = bCli.codCidade NO-LOCK NO-ERROR.
        IF AVAILABLE bCid THEN
            ASSIGN pValid = YES.
    END.
END PROCEDURE.


PROCEDURE pi-exportar-json:
    DEFINE VARIABLE cArq   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oObj   AS JsonObject NO-UNDO.
    DEFINE VARIABLE oItem  AS JsonObject NO-UNDO.
    DEFINE VARIABLE aAlug  AS JsonArray NO-UNDO.
    DEFINE VARIABLE aItens AS JsonArray NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\alugueis.json".
    aAlug = NEW JsonArray().
    
    FOR EACH Alugueis NO-LOCK BY Alugueis.codAluguel:
        FIND FIRST Clientes 
            WHERE Clientes.codCliente = Alugueis.codCliente 
            NO-LOCK NO-ERROR.
        
        oObj = NEW JsonObject().
        oObj:add("codAluguel", Alugueis.codAluguel).
        oObj:add("datAluguel", STRING(Alugueis.datAluguel)).
        oObj:add("codCliente", Alugueis.codCliente).
        IF AVAILABLE Clientes THEN
            oObj:add("nomCliente", Clientes.nomCliente).
        oObj:add("valAluguel", Alugueis.valAluguel).
        oObj:add("observacao", Alugueis.observacao).
        
        aItens = NEW JsonArray().
        
        FOR EACH Aluguel_filmes NO-LOCK 
            WHERE Aluguel_filmes.codAluguel = Alugueis.codAluguel
            BY Aluguel_filmes.codItem:
            
            FIND FIRST Filmes 
                WHERE Filmes.codFilme = Aluguel_filmes.codFilme 
                NO-LOCK NO-ERROR.
            
            oItem = NEW JsonObject().
            oItem:add("codItem", Aluguel_filmes.codItem).
            oItem:add("codFilme", Aluguel_filmes.codFilme).
            IF AVAILABLE Filmes THEN
                oItem:add("nomFilme", Filmes.nomFilme).
            oItem:add("numQuantidade", Aluguel_filmes.numQuantidade).
            oItem:add("valTotal", Aluguel_filmes.valTotal).
            
            aItens:add(oItem).
        END.
        
        oObj:add("itens", aItens).
        aAlug:add(oObj).
    END.
    
    aAlug:WriteFile(INPUT cArq, INPUT YES, INPUT "utf-8").
    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
END PROCEDURE.

PROCEDURE pi-exportar-csv:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\alugueis.csv".
    OUTPUT TO VALUE(cArq)
        CONVERT TARGET "utf-8".
    PUT UNFORMATTED
        "CodAluguel;DatAluguel;CodCliente;NomCliente;ValAluguel;Observacao;CodItem;CodFilme;NomFilme;NumQuantidade;ValTotal" SKIP.
    
    FOR EACH Alugueis NO-LOCK BY Alugueis.codAluguel:
        FIND FIRST Clientes 
            WHERE Clientes.codCliente = Alugueis.codCliente 
            NO-LOCK NO-ERROR.
        
        FOR EACH Aluguel_filmes NO-LOCK 
            WHERE Aluguel_filmes.codAluguel = Alugueis.codAluguel
            BY Aluguel_filmes.codItem:
            
            FIND FIRST Filmes 
                WHERE Filmes.codFilme = Aluguel_filmes.codFilme 
                NO-LOCK NO-ERROR.
            
            PUT UNFORMATTED
                Alugueis.codAluguel ";"
                Alugueis.datAluguel ";"
                Alugueis.codCliente ";".
            IF AVAILABLE Clientes THEN
                PUT UNFORMATTED Clientes.nomCliente ";".
            ELSE
                PUT UNFORMATTED ";".
            PUT UNFORMATTED
                STRING(Alugueis.valAluguel) ";"
                REPLACE(Alugueis.observacao, CHR(10), " ") ";"
                Aluguel_filmes.codItem ";"
                Aluguel_filmes.codFilme ";".
            IF AVAILABLE Filmes THEN
                PUT UNFORMATTED Filmes.nomFilme ";".
            ELSE
                PUT UNFORMATTED ";".
            PUT UNFORMATTED
                Aluguel_filmes.numQuantidade ";"
                STRING(Aluguel_filmes.valTotal)
                SKIP.
        END.
    END.
    
    OUTPUT CLOSE.
    OS-COMMAND NO-WAIT VALUE('notepad.exe "' + cArq + '"').
END PROCEDURE.


