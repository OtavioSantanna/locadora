USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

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
DEF BUTTON bt-exportar LABEL "Exportar" SIZE 15 BY 1.

DEF VAR cOpcao    AS CHARACTER NO-UNDO.
DEF VAR cTipRelat AS CHARACTER NO-UNDO.
DEF VAR iCidadeNum  AS INTEGER   NO-UNDO.

DEF FRAME f-cidade
    bt-first              AT ROW 1.5 COL 2    bt-prev bt-next bt-last
    bt-add bt-upd bt-del bt-save bt-canc bt-exportar
    bt-exit               AT ROW 1.5 COL 150
    cidades.codCidade     AT ROW 3.0 COL 30 COLON-ALIGNED
    cidades.nomCidade      AT ROW 4.0 COL 30 COLON-ALIGNED
    cidades.CodUF          AT ROW 5.0 COL 30 COLON-ALIGNED
    WITH SIDE-LABELS THREE-D WIDTH 159
        TITLE "Cidades"
            VIEW-AS DIALOG-BOX
            2 DOWN.

ON 'CHOOSE':U OF bt-first DO:
    RUN pi-posiciona-cidade ("first").
END.

ON 'CHOOSE':U OF bt-last DO:
    RUN pi-posiciona-cidade ("last").
END.

ON 'CHOOSE':U OF bt-next DO:
    RUN pi-posiciona-cidade ("next").
END.

ON 'CHOOSE':U OF bt-prev DO:
    RUN pi-posiciona-cidade ("prev").
END.

ON 'choose':U OF bt-add DO:
    CLEAR FRAME f-cidade.
    DISPLAY (CURRENT-VALUE(seqCidade) + 1) @ Cidades.CodCidade WITH FRAME f-cidade.
    RUN pi-habilita2 (INPUT "add").
END.

ON 'choose':U OF bt-upd DO:
    RUN pi-habilita2 ("upd").
END.

ON 'choose':U OF bt-del DO:
    DEF VAR lResp AS LOGICAL NO-UNDO INITIAL NO.
    MESSAGE "Deseja eliminar a cidade" cidades.nomCidade "?"
            UPDATE lResp
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao".
    IF  lResp = YES THEN DO:
        FIND CURRENT cidades EXCLUSIVE-LOCK NO-ERROR.
        DELETE cidades.
        APPLY "choose" TO bt-prev.
    END.
END.

ON 'choose':U OF bt-save DO:
    RUN pi-save (cOpcao).
    RUN pi-habilita2 ("").
END.

ON 'choose':U OF bt-canc DO:
    RUN pi-habilita2 ("").
END.

ON 'choose':U OF bt-exportar DO:
    RUN pi-exportar-csv.
    RUN pi-exportar-json.
END.


ASSIGN cOpcao = "".
RUN pi-habilita2 ("").
APPLY "choose" TO bt-first.
WAIT-FOR ENDKEY OF FRAME f-cidade.

PROCEDURE pi-posiciona-cidade:
    DEF INPUT PARAM cNavega AS CHARACTER.
    CASE cNavega:
        WHEN "first" THEN DO:
            FIND FIRST cidades NO-LOCK NO-ERROR.
        END.
        WHEN "last" THEN DO:
            FIND LAST cidades NO-LOCK NO-ERROR.
        END.
        WHEN "next" THEN DO:
            FIND NEXT cidades NO-LOCK NO-ERROR.
            IF  NOT AVAIL cidades THEN DO:
                RUN pi-posiciona-cidade("first").
            END.
        END.
        WHEN "prev" THEN DO:
            FIND PREV cidades NO-LOCK NO-ERROR.
            IF  NOT AVAIL cidades THEN DO:
                RUN pi-posiciona-cidade("last").
            END.
        END.
    END CASE.
    IF  AVAIL cidades THEN DO:
        DISP cidades WITH FRAME f-cidade.
    END.
END PROCEDURE.

PROCEDURE pi-habilita1:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.

    ASSIGN cOpcao = pOpcao.

    IF  pOpcao = "add" 
    OR  pOpcao = "upd" THEN DO:
        DISABLE bt-first bt-prev bt-next bt-last
                bt-add bt-upd bt-del bt-exportar bt-exit
                WITH FRAME f-cidade.
        ENABLE bt-save bt-canc WITH FRAME f-cidade.
        ENABLE Cidades.NomCidade 
               Cidades.CodUF
               WITH FRAME f-cidade.
    END.
    ELSE DO:
        DISABLE ALL WITH FRAME f-cidade.
        ENABLE bt-first bt-prev bt-next bt-last
               bt-add bt-upd bt-del bt-exportar bt-exit 
               WITH FRAME f-cidade.
    END.
END PROCEDURE.

PROCEDURE pi-save:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.
    
    CASE pOpcao:
        WHEN "add" THEN DO WITH FRAME f-cidade:
            CREATE Cidades.
            ASSIGN Cidades EXCEPT CodCidade.
            
            DISPLAY Cidades.CodCidade WITH FRAME f-cidade.
        END.
        WHEN "upd" THEN DO WITH FRAME f-cidade:
            FIND CURRENT Cidades EXCLUSIVE-LOCK NO-ERROR.
            ASSIGN Cidades EXCEPT CodCidade.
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
    
    ASSIGN bt-first:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-prev:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-next:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-last:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-add:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-upd:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-del:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-exportar:SENSITIVE IN FRAME f-cidade = NOT lHabilita
           bt-exit:SENSITIVE IN FRAME f-cidade = NOT lHabilita.
           
    ASSIGN bt-save:SENSITIVE IN FRAME f-cidade = lHabilita
           bt-canc:SENSITIVE IN FRAME f-cidade = lHabilita.

    ASSIGN cidades.nomCidade:sensitive in frame f-cidade = lHabilita.
           cidades.CodUF:sensitive in frame f-cidade = lHabilita.

END PROCEDURE.

PROCEDURE pi-relat:
    DEF INPUT PARAM cTipRelat AS CHARACTER NO-UNDO.
    
    DEF BUFFER bfCidade FOR cidades.
    DEF VAR cArq AS CHAR NO-UNDO.
    ASSIGN cArq = SESSION:TEMP-DIRECTORY + "relatCidades." + cTipRelat.
    OUTPUT TO value(cArq).
    FOR EACH bfCidade NO-LOCK:
        IF cTipRelat = "txt" THEN DO:
            DISP bfCidade.codCidade bfCidade.nomCidade.
        END.
        ELSE DO:
            PUT UNFORMATTED
                bfCidade.codCidade ";" bfCidade.nomCidade ";" bfCidade.codUF SKIP.
        END.
    END.
    OUTPUT CLOSE.
    OS-COMMAND NO-WAIT VALUE("notepad " + cArq).
END PROCEDURE.

PROCEDURE pi-imprime-json:
    DEF VAR oObj  AS JsonObject NO-UNDO.
    DEF VAR aList AS JsonArray  NO-UNDO.

    DEF VAR cTmp  AS CHAR NO-UNDO.

    DEF BUFFER bfCidade FOR cidades.
    
    aList = NEW JsonArray().
    FOR EACH bfCidade FIELDS(codCidad nomCidade codUF) NO-LOCK:
        oObj = NEW JsonObject().
        oObj:ADD("codCidade", bfCidade.codCidade).
        oObj:ADD("Nome", bfCidade.nomCidade).
        oObj:ADD("CodigoUF", bfCidade.codUF).
        aList:ADD(oObj).
    END.
    aList:WriteFile(SESSION:TEMP-DIRECTORY + "clientes.json", YES).
    OS-COMMAND NO-WAIT VALUE("notepad " + SESSION:TEMP-DIRECTORY + "clientes.json").
    DELETE OBJECT aList.
END PROCEDURE.

PROCEDURE pi-exportar-csv:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\cidades.csv".
    OUTPUT TO VALUE(cArq)
        CONVERT TARGET "utf-8".
    PUT UNFORMATTED
        "CodCidade;NomCidade;CodUF" SKIP.
    FOR EACH Cidades NO-LOCK BY Cidades.codCidade:
        PUT UNFORMATTED
            Cidades.codCidade ";"
            Cidades.nomCidade ";"
            Cidades.codUF
            SKIP.
    END.
    OUTPUT CLOSE.
    OS-COMMAND NO-WAIT VALUE('notepad.exe "' + cArq + '"').
END PROCEDURE.

PROCEDURE pi-exportar-json:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
    DEFINE VARIABLE aCidade AS JsonArray NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\cidades.json".
    aCidade = NEW JsonArray().
    
    FOR EACH Cidades NO-LOCK:
        oObj = NEW JsonObject().
        oObj:add("codCidade", Cidades.codCidade).
        oObj:add("nomCidade", STRING(Cidades.nomCidade)).
        oObj:add("codUF", Cidades.codUF).
        aCidade:ADD(oObj).
    END.
    aCidade:WriteFile(INPUT cArq, INPUT YES, INPUT "utf-8").
    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
END PROCEDURE.




