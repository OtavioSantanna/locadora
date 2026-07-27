&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME DEFAULT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-1 RECT-1 bt-sair bt-cidades ~
bt-alugueis bt-clientes bt-relat-cli bt-filmes bt-relat-alugueis 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-alugueis 
     LABEL "Alugueis" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-cidades 
     LABEL "Cidades" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-clientes 
     LABEL "Clientes" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-filmes 
     LABEL "Filmes" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-relat-alugueis 
     LABEL "Relatorio de Alugueis" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-relat-cli 
     LABEL "Relatorio de Clientes" 
     SIZE 30 BY 1.91.

DEFINE BUTTON bt-sair AUTO-END-KEY 
     LABEL "Sair" 
     SIZE 20 BY 1.91.

DEFINE IMAGE IMAGE-1
     FILENAME "C:/locadora/assets/logo.jpg":U
     STRETCH-TO-FIT
     SIZE 12.8 BY 3.05.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 153 BY 3.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     bt-sair AT ROW 1.95 COL 131 WIDGET-ID 22 NO-TAB-STOP 
     bt-cidades AT ROW 7.67 COL 41 WIDGET-ID 8
     bt-alugueis AT ROW 7.67 COL 81 WIDGET-ID 14
     bt-clientes AT ROW 10.52 COL 41 WIDGET-ID 10
     bt-relat-cli AT ROW 10.52 COL 81 WIDGET-ID 16
     bt-filmes AT ROW 13.38 COL 41 WIDGET-ID 12
     bt-relat-alugueis AT ROW 13.38 COL 81 WIDGET-ID 18
     "Github: https://github.com/OtavioSantanna" VIEW-AS TEXT
          SIZE 52 BY 1.19 AT ROW 21.67 COL 99 WIDGET-ID 28
     "E-mail: otavio.santana085@gmail.com" VIEW-AS TEXT
          SIZE 39 BY 1.19 AT ROW 21.67 COL 59.4 WIDGET-ID 26
     "Feito pro: OTµVIO SANTANA POSSENTI" VIEW-AS TEXT
          SIZE 52 BY 1.19 AT ROW 21.71 COL 3.8 WIDGET-ID 24
          FGCOLOR 12 
     "Video Locadora Progress" VIEW-AS TEXT
          SIZE 42 BY 1.67 AT ROW 2.19 COL 21 WIDGET-ID 6
     IMAGE-1 AT ROW 1.48 COL 3 WIDGET-ID 2
     RECT-1 AT ROW 1.24 COL 2 WIDGET-ID 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 154.8 BY 22.1 WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Videolocadora VL"
         HEIGHT             = 22.1
         WIDTH              = 154.8
         MAX-HEIGHT         = 48.05
         MAX-WIDTH          = 384
         VIRTUAL-HEIGHT     = 48.05
         VIRTUAL-WIDTH      = 384
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME DEFAULT-FRAME
   FRAME-NAME                                                           */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Videolocadora VL */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Videolocadora VL */
DO:
    APPLY "CLOSE":U TO THIS-PROCEDURE.
    QUIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-alugueis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-alugueis C-Win
ON CHOOSE OF bt-alugueis IN FRAME DEFAULT-FRAME /* Alugueis */
DO:
  RUN alugueis.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-cidades
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cidades C-Win
ON CHOOSE OF bt-cidades IN FRAME DEFAULT-FRAME /* Cidades */
DO:
  RUN cidades.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-clientes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-clientes C-Win
ON CHOOSE OF bt-clientes IN FRAME DEFAULT-FRAME /* Clientes */
DO:
  RUN clientes.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-filmes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-filmes C-Win
ON CHOOSE OF bt-filmes IN FRAME DEFAULT-FRAME /* Filmes */
DO:
  RUN filmes.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-relat-alugueis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-relat-alugueis C-Win
ON CHOOSE OF bt-relat-alugueis IN FRAME DEFAULT-FRAME /* Relatorio de Alugueis */
DO:
  RUN relatClientes.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-relat-cli
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-relat-cli C-Win
ON CHOOSE OF bt-relat-cli IN FRAME DEFAULT-FRAME /* Relatorio de Clientes */
DO:
  RUN relatCadCliente.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-sair
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-sair C-Win
ON CHOOSE OF bt-sair IN FRAME DEFAULT-FRAME /* Sair */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  QUIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  ENABLE IMAGE-1 RECT-1 bt-sair bt-cidades bt-alugueis bt-clientes bt-relat-cli 
         bt-filmes bt-relat-alugueis 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

