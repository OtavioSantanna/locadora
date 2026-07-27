USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

DEF VAR cNomCidade AS CHARACTER FORMAT "x(30)" NO-UNDO.

ASSIGN CURRENT-WINDOW:WIDTH = 160.

DEF BUTTON bt-first LABEL "<<" BGCOLOR 1.
DEF BUTTON bt-prev  LABEL "<"  BGCOLOR 1.
DEF BUTTON bt-next  LABEL ">"  BGCOLOR 1.
DEF BUTTON bt-last  LABEL ">>" BGCOLOR 1.
DEF BUTTON bt-exit  LABEL "&Sair" AUTO-ENDKEY.
DEF BUTTON bt-add   LABEL "&Adicionar" SIZE 15 BY 1.
DEF BUTTON bt-upd   LABEL "A&lterar"   SIZE 15 BY 1.
DEF BUTTON bt-del   LABEL "&Eliminar"  SIZE 15 BY 1.
DEF BUTTON bt-save  LABEL "Sal&var"    SIZE 15 BY 1.
DEF BUTTON bt-canc  LABEL "&Cancelar"  SIZE 15 BY 1.
DEF BUTTON bt-relat LABEL "&Relat¢rio" SIZE 15 BY 1.
DEF BUTTON bt-exportar   LABEL "Exportar"        SIZE 15 BY 1.

DEF VAR cOpcao    AS CHARACTER NO-UNDO.
DEF VAR cTipRelat AS CHARACTER NO-UNDO.                                   
DEF VAR iCidadeNum  AS INTEGER   NO-UNDO.

DEF FRAME f-cliente
    bt-first              AT ROW 1.5 COL 2    bt-prev bt-next bt-last
    bt-add bt-upd bt-del bt-save bt-canc bt-relat bt-exportar
    bt-exit               AT ROW 1.5 COL 150
    Clientes.CodCliente   AT ROW 4.0 COL 30 COLON-ALIGNED 
    Clientes.NomCliente   AT ROW 5.0 COL 30 COLON-ALIGNED
    Clientes.CodEndereco  AT ROW 6.0 COL 30 COLON-ALIGNED
    Clientes.CodCidade    AT ROW 7.0 COL 30 COLON-ALIGNED
    cNomCidade            NO-LABEL AT ROW 7.0 COL 45      
    clientes.observacao  VIEW-AS EDITOR SIZE 70 BY 3 SCROLLBAR-VERTICAL
                            AT ROW 8.5 COL 30 COLON-ALIGNED
    WITH SIDE-LABELS THREE-D WIDTH 159
        TITLE "Clientes"
            VIEW-AS DIALOG-BOX
            2 DOWN.

ON 'CHOOSE':U OF bt-first DO:
    RUN pi-posiciona-cliente ("first").
END.

ON 'CHOOSE':U OF bt-last DO:
    RUN pi-posiciona-cliente ("last").
END.

ON 'CHOOSE':U OF bt-next DO:
    RUN pi-posiciona-cliente ("next").
END.

ON 'CHOOSE':U OF bt-prev DO:
    RUN pi-posiciona-cliente ("prev").
END.

ON 'choose':U OF bt-add DO:
    CLEAR FRAME f-cliente.
    ASSIGN Clientes.Observacao:SCREEN-VALUE IN FRAME f-cliente = "".
    DISPLAY (CURRENT-VALUE(seqCliente) + 1) @ Clientes.codCliente WITH FRAME f-cliente.
    RUN pi-habilita2 (INPUT "add").
END.

ON 'choose':U OF bt-upd DO:
    RUN pi-habilita2 ("upd").
END.

ON 'choose':U OF bt-del DO:
    DEF VAR lResp AS LOGICAL NO-UNDO INITIAL NO.
    MESSAGE "Deseja eliminar o Cliente" Clientes.nomCliente "?"
            UPDATE lResp
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao".
    IF  lResp = YES THEN DO:
        FIND CURRENT clientes EXCLUSIVE-LOCK NO-ERROR.
        DELETE clientes.
        APPLY "choose" TO bt-prev.
    END.
END.

ON 'choose':U OF bt-save DO:
    DEF VAR lCidadeValida AS LOGICAL NO-UNDO.
    
    RUN pi-valida-cidade (OUTPUT lCidadeValida).
    IF NOT lCidadeValida THEN
        RETURN NO-APPLY.
    
    RUN pi-save (cOpcao).
    RUN pi-habilita2 ("").
END.

ON 'choose':U OF bt-canc DO:
    RUN pi-habilita2 ("").
    IF AVAILABLE clientes THEN DO:
        DISPLAY clientes WITH FRAME f-cliente.
        RUN pi-busca-cidade.
    END.
    ELSE DO:
        CLEAR FRAME f-cliente.
    END.
END.

ON 'choose':U OF bt-relat DO:
    RUN relatCadCliente.p.
END.

ON 'choose':U OF bt-exportar DO:
    RUN pi-exportar-csv.
    RUN pi-exportar-json.    
END.

ON 'LEAVE':U OF Clientes.CodCidade IN FRAME f-cliente DO:
    DEF VAR iCodCidadeDigitado AS INTEGER NO-UNDO.
    
    ASSIGN iCodCidadeDigitado = INTEGER(Clientes.CodCidade:SCREEN-VALUE IN FRAME f-cliente) NO-ERROR.
    
    FIND Cidades 
        WHERE Cidades.CodCidade = iCodCidadeDigitado 
        NO-LOCK NO-ERROR.
    
    IF AVAILABLE Cidades THEN
        ASSIGN cNomCidade = Cidades.NomCidade.
    ELSE
        ASSIGN cNomCidade = "*** Cidade n∆o encontrada ***".
    
    DISPLAY cNomCidade WITH FRAME f-cliente.
END.

ASSIGN cOpcao = "".
RUN pi-habilita2 ("").
APPLY "choose" TO bt-first.
WAIT-FOR ENDKEY OF FRAME f-cliente.

PROCEDURE pi-posiciona-cliente:
    DEF INPUT PARAM cNavega AS CHARACTER.
    CASE cNavega:
        WHEN "first" THEN DO:
            FIND FIRST clientes NO-LOCK NO-ERROR.
        END.
        WHEN "last" THEN DO:
            FIND LAST clientes NO-LOCK NO-ERROR.
        END.
        WHEN "next" THEN DO:
            FIND NEXT clientes NO-LOCK NO-ERROR.
            IF  NOT AVAIL clientes THEN DO:
                RUN pi-posiciona-cliente("first").
            END.
        END.
        WHEN "prev" THEN DO:
            FIND PREV clientes NO-LOCK NO-ERROR.
            IF  NOT AVAIL clientes THEN DO:
                RUN pi-posiciona-cliente("last").
            END.
        END.
    END CASE.
    IF  AVAIL clientes THEN DO:
        DISP clientes WITH FRAME f-cliente.
        RUN pi-busca-cidade.
    END.
END PROCEDURE.

PROCEDURE pi-habilita1:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.

    ASSIGN cOpcao = pOpcao.

    IF  pOpcao = "add" 
    OR  pOpcao = "upd" THEN DO:
        DISABLE bt-first bt-prev bt-next bt-last
                bt-add bt-upd bt-del bt-relat bt-exportar bt-exit
                WITH FRAME f-cliente.
        ENABLE bt-save bt-canc WITH FRAME f-cliente.
        ENABLE Clientes.NomCliente 
               Clientes.CodEndereco 
               Clientes.CodCidade
               Clientes.Observacao
               WITH FRAME f-cliente.
    END.
    ELSE DO:
        DISABLE ALL WITH FRAME f-cliente.
        ENABLE bt-first bt-prev bt-next bt-last
               bt-add bt-upd bt-del bt-relat bt-exportar bt-exit 
               WITH FRAME f-cliente.
    END.
END PROCEDURE.

PROCEDURE pi-save:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.
    
    CASE pOpcao:
        WHEN "add" THEN DO WITH FRAME f-cliente:
            CREATE Clientes.
            ASSIGN Clientes EXCEPT CodCliente.
            
            DISPLAY Clientes.CodCliente WITH FRAME f-cliente.
        END.
        WHEN "upd" THEN DO WITH FRAME f-cliente:
            FIND CURRENT Clientes EXCLUSIVE-LOCK NO-ERROR.
            ASSIGN Clientes EXCEPT clientes.CodCliente.
        END.
    END CASE.
END PROCEDURE.

PROCEDURE pi-habilita2:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.

    DEF VAR lHabilita AS LOGICAL NO-UNDO INITIAL FALSE.

    ASSIGN cOpcao = pOpcao.

    IF  pOpcao = "add" 
    OR  pOpcao = "upd" THEN DO:
        ASSIGN lHabilita = TRUE.
    END.
    
    ASSIGN bt-first:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-prev:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-next:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-last:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-add:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-upd:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-del:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-relat:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-exportar:SENSITIVE IN FRAME f-cliente = NOT lHabilita
           bt-exit:SENSITIVE IN FRAME f-cliente = NOT lHabilita.
           
    ASSIGN bt-save:SENSITIVE IN FRAME f-cliente = lHabilita
           bt-canc:SENSITIVE IN FRAME f-cliente = lHabilita.

    ASSIGN clientes.nomCliente:sensitive in frame f-cliente = lHabilita.
           Clientes.codEndereco:sensitive in frame f-cliente = lHabilita.
           Clientes.codCidade:sensitive in frame f-cliente = lHabilita.
           Clientes.observacao:sensitive in frame f-cliente = lHabilita.

END PROCEDURE.

PROCEDURE pi-busca-cidade:
    DEF VAR lCidadeAchada AS LOGICAL NO-UNDO.
    
    FIND Cidades 
        WHERE Cidades.CodCidade = Clientes.CodCidade 
        NO-LOCK NO-ERROR.
    
    IF AVAILABLE Cidades THEN
        ASSIGN cNomCidade = Cidades.NomCidade + " - " + Cidades.CodUF.
    ELSE
        ASSIGN cNomCidade = "*** Cidade n∆o encontrada ***".
    
    DISPLAY cNomCidade WITH FRAME f-cliente.
END PROCEDURE.

PROCEDURE pi-valida-cidade:
    DEF OUTPUT PARAM pValid AS LOGICAL NO-UNDO INITIAL NO.
    
    DEF VAR iCodCidade AS INTEGER NO-UNDO.
    
    ASSIGN iCodCidade = INTEGER(Clientes.CodCidade:SCREEN-VALUE IN FRAME f-cliente) NO-ERROR.
    
    FIND Cidades 
        WHERE Cidades.CodCidade = iCodCidade 
        NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE Cidades THEN DO:
        MESSAGE "C¢digo de cidade inv†lido. Verifique o c¢digo informado."
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        ASSIGN pValid = NO.
    END.
    ELSE
        ASSIGN pValid = YES.
END PROCEDURE.

PROCEDURE pi-exportar-csv:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\clientes.csv".
    OUTPUT TO VALUE(cArq)
        CONVERT TARGET "utf-8".
    PUT UNFORMATTED
        "CodCliente;NomCliente;CodEndereco;CodCidade;Observacao" SKIP.
    FOR EACH Clientes NO-LOCK BY Clientes.codCliente:
        PUT UNFORMATTED
            Clientes.codCliente ";"
            Clientes.nomCliente ";"
            Clientes.codEndereco ";"
            Clientes.codCidade ";"
            Clientes.observacao
            SKIP.
    END.
    OUTPUT CLOSE.
    OS-COMMAND NO-WAIT VALUE('notepad.exe "' + cArq + '"').
END PROCEDURE.

PROCEDURE pi-exportar-json:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
    DEFINE VARIABLE aCliente AS JsonArray NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\clientes.json".
    aCliente = NEW JsonArray().
    
    FOR EACH Clientes NO-LOCK:
        oObj = NEW JsonObject().
        oObj:add("codCliente", Clientes.codCliente).
        oObj:add("nomCliente", STRING(Clientes.nomCliente)).
        oObj:add("codEndereco", Clientes.codEndereco).
        oObj:add("codCidade", Clientes.codCidade).
        oObj:add("observacao", Clientes.observacao).
        aCliente:ADD(oObj).
    END.
    aCliente:WriteFile(INPUT cArq, INPUT YES, INPUT "utf-8").
    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
END PROCEDURE.




