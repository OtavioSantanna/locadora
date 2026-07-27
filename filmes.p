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
DEF BUTTON bt-exportar   LABEL "Exportar"        SIZE 15 BY 1.
DEF BUTTON bt-trailer LABEL "Assistir Trailer" SIZE 20 BY 1.


DEF VAR cOpcao    AS CHARACTER NO-UNDO.
DEF VAR cTipRelat AS CHARACTER NO-UNDO.

DEF FRAME f-filme
    bt-first              AT ROW 1.5 COL 2    bt-prev bt-next bt-last
    bt-add bt-upd bt-del bt-save bt-canc bt-exportar
    bt-exit               AT ROW 1.5 COL 150
    Filmes.CodFilme       AT ROW 3.0 COL 30 COLON-ALIGNED
    Filmes.NomFilme       AT ROW 4.0 COL 30 COLON-ALIGNED
    Filmes.Genero         AT ROW 5.0 COL 30 COLON-ALIGNED
    Filmes.ValFilme       AT ROW 6.0 COL 30 COLON-ALIGNED
    Filmes.Sinopse        VIEW-AS EDITOR SIZE 70 BY 4 SCROLLBAR-VERTICAL
                            AT ROW 7.5 COL 30 COLON-ALIGNED
    Filmes.TrailerLink    AT ROW 12.5 COL 30 COLON-ALIGNED
                            LABEL "Trailer (YouTube)" FORMAT "x(60)"
    bt-trailer                                              
    WITH SIDE-LABELS THREE-D WIDTH 159
        TITLE "Filmes"
            VIEW-AS DIALOG-BOX
            2 DOWN.

ON 'CHOOSE':U OF bt-first DO:
    RUN pi-posiciona-filme ("first").
END.

ON 'CHOOSE':U OF bt-last DO:
    RUN pi-posiciona-filme ("last").
END.

ON 'CHOOSE':U OF bt-next DO:
    RUN pi-posiciona-filme ("next").
END.

ON 'CHOOSE':U OF bt-prev DO:
    RUN pi-posiciona-filme ("prev").
END.

ON 'choose':U OF bt-add DO:
    CLEAR FRAME f-filme.
    ASSIGN Filmes.Sinopse:SCREEN-VALUE IN FRAME f-filme = "".
    DISPLAY (CURRENT-VALUE(seqFilme) + 1) @ Filmes.CodFilme WITH FRAME f-filme.
    RUN pi-habilita2 (INPUT "add").
    RUN pi-atualiza-botao-trailer.
END.

ON 'choose':U OF bt-upd DO:
    RUN pi-habilita2 ("upd").
END.

ON 'choose':U OF bt-del DO:
    DEF VAR lResp AS LOGICAL NO-UNDO INITIAL NO.
    MESSAGE "Deseja eliminar o filme" Filmes.NomFilme "?"
            UPDATE lResp
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Eliminacao".
    IF  lResp = YES THEN DO:
        FIND CURRENT Filmes EXCLUSIVE-LOCK NO-ERROR.
        DELETE Filmes NO-ERROR.
        IF NOT ERROR-STATUS:ERROR THEN
            APPLY "choose" TO bt-prev.
    END.
END.

ON 'choose':U OF bt-save DO:
    RUN pi-save (cOpcao).
    RUN pi-habilita2 ("").
END.

ON 'choose':U OF bt-canc DO:
    RUN pi-habilita2 ("").
    IF AVAILABLE Filmes THEN DO:
        DISPLAY Filmes WITH FRAME f-filme.
        RUN pi-atualiza-botao-trailer.
    END.
    ELSE
        CLEAR FRAME f-filme.
END.

ON 'choose':U OF bt-exportar DO:
    RUN pi-exportar-csv.
    RUN pi-exportar-json.    
END.

ON 'LEAVE':U OF Filmes.TrailerLink IN FRAME f-filme DO:
    RUN pi-atualiza-botao-trailer.
END.

ON 'choose':U OF bt-trailer DO:
    IF Filmes.TrailerLink:SCREEN-VALUE IN FRAME f-filme <> "" AND
       Filmes.TrailerLink:SCREEN-VALUE IN FRAME f-filme <> ? THEN DO:
        OS-COMMAND NO-WAIT VALUE("start chrome.exe " + Filmes.TrailerLink:SCREEN-VALUE IN FRAME f-filme).
    END.
END.

ASSIGN cOpcao = "".
RUN pi-habilita2 ("").
APPLY "choose" TO bt-first.
WAIT-FOR ENDKEY OF FRAME f-filme.

PROCEDURE pi-posiciona-filme:
    DEF INPUT PARAM cNavega AS CHARACTER.
    CASE cNavega:
        WHEN "first" THEN DO:
            FIND FIRST Filmes NO-LOCK NO-ERROR.
        END.
        WHEN "last" THEN DO:
            FIND LAST Filmes NO-LOCK NO-ERROR.
        END.
        WHEN "next" THEN DO:
            FIND NEXT Filmes NO-LOCK NO-ERROR.
            IF  NOT AVAIL Filmes THEN DO:
                RUN pi-posiciona-filme("first").
            END.
        END.
        WHEN "prev" THEN DO:
            FIND PREV Filmes NO-LOCK NO-ERROR.
            IF  NOT AVAIL Filmes THEN DO:
                RUN pi-posiciona-filme("last").
            END.
        END.
    END CASE.
    IF  AVAIL Filmes THEN DO:
        DISP Filmes WITH FRAME f-filme.
        RUN pi-atualiza-botao-trailer.
    END.
END PROCEDURE.

PROCEDURE pi-save:
    DEF INPUT PARAM pOpcao AS CHAR NO-UNDO.
    
    CASE pOpcao:
        WHEN "add" THEN DO WITH FRAME f-filme:
            CREATE Filmes.
            ASSIGN Filmes EXCEPT CodFilme.
            
            DISPLAY Filmes.CodFilme WITH FRAME f-filme.
        END.
        WHEN "upd" THEN DO WITH FRAME f-filme:
            FIND CURRENT Filmes EXCLUSIVE-LOCK NO-ERROR.
            ASSIGN Filmes EXCEPT Filmes.CodFilme.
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
    
    ASSIGN bt-first:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-prev:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-next:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-last:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-add:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-upd:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-del:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-exportar:SENSITIVE IN FRAME f-filme = NOT lHabilita
           bt-exit:SENSITIVE IN FRAME f-filme = NOT lHabilita.
           
    ASSIGN bt-save:SENSITIVE IN FRAME f-filme = lHabilita
           bt-canc:SENSITIVE IN FRAME f-filme = lHabilita.

    ASSIGN Filmes.NomFilme:SENSITIVE IN FRAME f-filme = lHabilita
           Filmes.Genero:SENSITIVE IN FRAME f-filme = lHabilita
           Filmes.ValFilme:SENSITIVE IN FRAME f-filme = lHabilita
           Filmes.TrailerLink:SENSITIVE IN FRAME f-filme = lHabilita
           Filmes.Sinopse:SENSITIVE IN FRAME f-filme = lHabilita.

END PROCEDURE.

PROCEDURE pi-atualiza-botao-trailer:
    IF Filmes.TrailerLink:SCREEN-VALUE IN FRAME f-filme = "" OR
       Filmes.TrailerLink:SCREEN-VALUE IN FRAME f-filme = ? THEN DO:
        ASSIGN 
            bt-trailer:LABEL IN FRAME f-filme = "Sem trailer cadastrado"
            bt-trailer:SENSITIVE IN FRAME f-filme = FALSE.
    END.
    ELSE DO:
        ASSIGN 
            bt-trailer:LABEL IN FRAME f-filme = "Assistir Trailer"
            bt-trailer:SENSITIVE IN FRAME f-filme = TRUE.
    END.
END PROCEDURE.

PROCEDURE pi-exportar-csv:
    DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\filmes.csv".
    OUTPUT TO VALUE(cArq)
        CONVERT TARGET "utf-8".
    PUT UNFORMATTED
        "CodFilme;NomFilme;Sinopse;TrailerLink;ValFilme" SKIP.
    FOR EACH Filmes NO-LOCK BY Filmes.codFilme:
        PUT UNFORMATTED
            Filmes.codFilme ";"
            Filmes.nomFilme ";"
            Filmes.sinopse ";"
            Filmes.trailerLink ";"
            STRING(Filmes.valFilme)
            SKIP.
    END.
    OUTPUT CLOSE.
    OS-COMMAND NO-WAIT VALUE('notepad.exe "' + cArq + '"').
END PROCEDURE.

PROCEDURE pi-exportar-json:
DEFINE VARIABLE cArq AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
    DEFINE VARIABLE aFilme AS JsonArray NO-UNDO.
    
    ASSIGN cArq = "c:\locadora\relatorios\filmes.json".
    aFilme = NEW JsonArray().
    
    FOR EACH filmes NO-LOCK:
        oObj = NEW JsonObject().
        oObj:add("codFilme", filmes.codFilme).
        oObj:add("nomFilme", STRING(filmes.nomFilme)).
        oObj:add("sinopse", filmes.sinopse).
        oObj:add("trailerLink", filmes.trailerLink).
        oObj:add("valFilme", filmes.valFilme).
        aFilme:ADD(oObj).
    END.
    aFilme:WriteFile(INPUT cArq, INPUT YES, INPUT "utf-8").
    OS-COMMAND NO-WAIT VALUE("notepad.exe " + cArq).
END PROCEDURE


