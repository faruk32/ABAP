CLASS LSC_ZHIMS_I_DISCH_CTVS DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

    METHODS SAVE_MODIFIED REDEFINITION.

  PRIVATE SECTION.

************************** Start: For Log Mechanism | Generated from Patient Registration Reference ********************************
************************** Start: For Log Mechanism | Generated from Patient Registration Reference ********************************
    " Constants for number range
    CONSTANTS: C_OBJECT   TYPE C LENGTH 10 VALUE 'ZNR_CTVS',
               C_INTERVAL TYPE C LENGTH 2  VALUE '01'.

    " Table name constants for scalable design
    CONSTANTS: C_HEADER_TABLE TYPE STRING VALUE 'ZIPD_DISCH_CTVS',
               C_ITEM_TABLE_1 TYPE STRING VALUE 'ZIPD_DIS_CTVSTY'.
    " ==== ADD FUTURE ITEM TABLES HERE ====
    " C_ITEM_TABLE_2 TYPE C LENGTH 30 VALUE 'ZIPD_DIS_FUTURE1',
    " C_ITEM_TABLE_3 TYPE C LENGTH 30 VALUE 'ZIPD_DIS_FUTURE2'.

    " Types for field comparison
    TYPES: BEGIN OF TY_FIELD_CHANGE,
             FIELD_NAME TYPE STRING,
             OLD_VALUE  TYPE STRING,
             NEW_VALUE  TYPE STRING,
           END OF TY_FIELD_CHANGE,
           TT_FIELD_CHANGES TYPE STANDARD TABLE OF TY_FIELD_CHANGE WITH NON-UNIQUE DEFAULT KEY.

    " Log table types
    TYPES: TT_ZCTVS_HEADER_LOG TYPE TABLE OF ZCTVS_HEADER_LOG WITH NON-UNIQUE DEFAULT KEY,
           TT_ZCTVS_ITEM_LOG   TYPE TABLE OF ZCTVS_ITEM_LOG WITH NON-UNIQUE DEFAULT KEY,
           TT_ZCTVS_FIELD_LOG  TYPE TABLE OF ZCTVS_FIELD_LOG WITH NON-UNIQUE DEFAULT KEY.

    " Method to get next log ID
    METHODS: GET_NEXT_LOG_ID
      RETURNING VALUE(RV_LOG_ID) TYPE STRING
      RAISING   CX_NUMBER_RANGES.

    " Method to generate session ID for grouping related changes
    METHODS: GET_SESSION_ID
      RETURNING VALUE(RV_SESSION_ID) TYPE STRING.

    " Header table methods
    METHODS: COMPARE_HEADER_RECORDS
      IMPORTING IR_OLD_RECORD     TYPE REF TO DATA
                IR_NEW_RECORD     TYPE REF TO DATA
      RETURNING VALUE(RT_CHANGES) TYPE TT_FIELD_CHANGES.

    METHODS: CREATE_HEADER_LOG_ENTRY
      IMPORTING IV_PATIENT_ID   TYPE STRING
                IV_ADM_ID       TYPE STRING
                IV_DISCHARGE_ID TYPE STRING
                IV_OPERATION    TYPE STRING
                IV_SESSION_ID   TYPE STRING
                IR_DATA         TYPE REF TO DATA
                IV_CHANGE_COUNT TYPE I DEFAULT 0
      RETURNING VALUE(RS_LOG)   TYPE ZCTVS_HEADER_LOG.

    " Item table methods (scalable design)
    METHODS: COMPARE_ITEM_RECORDS
      IMPORTING IR_OLD_RECORD     TYPE REF TO DATA
                IR_NEW_RECORD     TYPE REF TO DATA
                IV_TABLE_NAME     TYPE STRING
      RETURNING VALUE(RT_CHANGES) TYPE TT_FIELD_CHANGES.

    METHODS: CREATE_ITEM_LOG_ENTRY
      IMPORTING IV_PATIENT_ID   TYPE STRING
                IV_ADM_ID       TYPE STRING
                IV_DISCHARGE_ID TYPE STRING
                IV_ITEM         TYPE STRING DEFAULT '00'
                IV_TABLE_NAME   TYPE STRING
                IV_OPERATION    TYPE STRING
                IV_SESSION_ID   TYPE STRING
                IR_DATA         TYPE REF TO DATA
                IV_CHANGE_COUNT TYPE I DEFAULT 0
      RETURNING VALUE(RS_LOG)   TYPE ZCTVS_ITEM_LOG.

    " Field-level log methods (common for all tables)
    METHODS: CREATE_FIELD_LOG_ENTRIES
      IMPORTING IV_PATIENT_ID        TYPE STRING
                IV_ADM_ID            TYPE STRING
                IV_DISCHARGE_ID      TYPE STRING
                IV_ITEM              TYPE STRING DEFAULT '000000'
                IV_TABLE_NAME        TYPE STRING
                IV_OPERATION         TYPE STRING
                IV_SESSION_ID        TYPE STRING
                IV_LOG_ID            TYPE STRING
                IT_FIELD_CHANGES     TYPE TT_FIELD_CHANGES
      RETURNING VALUE(RT_FIELD_LOGS) TYPE TT_ZCTVS_FIELD_LOG.

    " Helper methods for field change tracking - Fixed missing method definitions
    METHODS: HDR_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZIPD_DISCH_CTVS
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: HDR_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZIPD_DISCH_CTVS
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE     TYPE ZIPD_DIS_CTVSTY
                IV_TABLE_NAME TYPE STRING
      CHANGING  CT_CHANGES    TYPE TT_FIELD_CHANGES.

    METHODS: ITM_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE     TYPE ZIPD_DIS_CTVSTY
                IV_TABLE_NAME TYPE STRING
      CHANGING  CT_CHANGES    TYPE TT_FIELD_CHANGES.

************************** End: For Log Mechanism ********************************



ENDCLASS.

CLASS LSC_ZHIMS_I_DISCH_CTVS IMPLEMENTATION.

  METHOD SAVE_MODIFIED.

************************** Start: For Log Mechanism | Comprehensive Implementation ********************************
    DATA: LT_HEADER_DATA     TYPE STANDARD TABLE OF ZIPD_DISCH_CTVS,
          LT_ITEM_DATA       TYPE STANDARD TABLE OF ZIPD_DIS_CTVSTY,
          LT_HEADER_LOG      TYPE STANDARD TABLE OF ZCTVS_HEADER_LOG,
          LT_ITEM_LOG        TYPE STANDARD TABLE OF ZCTVS_ITEM_LOG,
          LT_FIELD_LOG       TYPE STANDARD TABLE OF ZCTVS_FIELD_LOG,
          LS_HEADER_LOG      TYPE ZCTVS_HEADER_LOG,
          LS_ITEM_LOG        TYPE ZCTVS_ITEM_LOG,
          LV_TIMESTAMP       TYPE TZNTSTMPS,
          LV_LOG_ID          TYPE STRING,
          LV_SESSION_ID      TYPE STRING,
          LT_FIELD_CHANGES   TYPE TT_FIELD_CHANGES,
          LT_CURRENT_HEADER  TYPE STANDARD TABLE OF ZIPD_DISCH_CTVS,
          LT_ORIGINAL_HEADER TYPE STANDARD TABLE OF ZIPD_DISCH_CTVS,
          LT_CURRENT_ITEMS   TYPE STANDARD TABLE OF ZIPD_DIS_CTVSTY,
          LT_ORIGINAL_ITEMS  TYPE STANDARD TABLE OF ZIPD_DIS_CTVSTY.

    DATA: LT_DELETE_HEADER TYPE STANDARD TABLE OF ZIPD_DISCH_CTVS.

    " Get current timestamp and session ID once for all operations
    GET TIME STAMP FIELD LV_TIMESTAMP.
    LV_SESSION_ID = ME->GET_SESSION_ID( ).

    "===========================================================================
    " HANDLE HEADER CREATE OPERATIONS
    "===========================================================================
    IF CREATE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.

      LT_HEADER_DATA = CORRESPONDING #( CREATE-ZHIMS_I_DISCH_CTVS ).

      LOOP AT LT_HEADER_DATA ASSIGNING FIELD-SYMBOL(<LS_HEADER_CREATE>).

        TRY.
            " Get unique log ID for this operation
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            " Create complete log entry for CREATE
            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_HEADER_CREATE>-PAITENTID }|
              IV_ADM_ID       = |{ <LS_HEADER_CREATE>-ADM_ID }|
              IV_DISCHARGE_ID = |{ <LS_HEADER_CREATE>-DISCHARGE_ID }|
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_HEADER_CREATE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_HEADER_LOG-LOGID = LV_LOG_ID.
            LS_HEADER_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_HEADER_LOG-ZCHANGEDBY = SY-UNAME.
            LS_HEADER_LOG-TABLE_NAME = C_HEADER_TABLE.

            APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

            " Create field-level logs for all non-initial fields
            CLEAR: LT_FIELD_CHANGES.
            ME->HDR_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = <LS_HEADER_CREATE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            " Create field-level log entries
            DATA(LT_CURRENT_FIELD_LOGS) = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_HEADER_CREATE>-PAITENTID }|
              IV_ADM_ID         = |{ <LS_HEADER_CREATE>-ADM_ID }|
              IV_DISCHARGE_ID   = |{ <LS_HEADER_CREATE>-DISCHARGE_ID }|
              IV_TABLE_NAME     = C_HEADER_TABLE
              IV_OPERATION      = 'CREATE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO DATA(LX_ERROR).
            " Handle error - could log to application log if needed

        ENDTRY.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " HANDLE HEADER UPDATE OPERATIONS
    "===========================================================================
    IF UPDATE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.

      " Read original data from database
      SELECT * FROM ZIPD_DISCH_CTVS
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_DISCH_CTVS
        WHERE PAITENTID = @UPDATE-ZHIMS_I_DISCH_CTVS-PAITENTID
          AND ADM_ID = @UPDATE-ZHIMS_I_DISCH_CTVS-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_DISCH_CTVS-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_HEADER.

      LT_CURRENT_HEADER = CORRESPONDING #( UPDATE-ZHIMS_I_DISCH_CTVS ).

      LOOP AT LT_CURRENT_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_UPDATE>).

        READ TABLE LT_ORIGINAL_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_ORIGINAL>)
          WITH KEY PAITENTID = <LS_HEADER_UPDATE>-PAITENTID
                   ADM_ID = <LS_HEADER_UPDATE>-ADM_ID
                   DISCHARGE_ID = <LS_HEADER_UPDATE>-DISCHARGE_ID.

        IF <LS_HEADER_ORIGINAL> IS ASSIGNED.

          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              " Compare records to find changed fields
              LT_FIELD_CHANGES = ME->COMPARE_HEADER_RECORDS(
                IR_OLD_RECORD = REF #( <LS_HEADER_ORIGINAL> )
                IR_NEW_RECORD = REF #( <LS_HEADER_UPDATE> )
              ).

              " Only log if there are actual changes
              IF LINES( LT_FIELD_CHANGES ) > 0.

                LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ <LS_HEADER_UPDATE>-PAITENTID }|
                  IV_ADM_ID       = |{ <LS_HEADER_UPDATE>-ADM_ID }|
                  IV_DISCHARGE_ID = |{ <LS_HEADER_UPDATE>-DISCHARGE_ID }|
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( <LS_HEADER_UPDATE> )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).

                LS_HEADER_LOG-LOGID = LV_LOG_ID.
                LS_HEADER_LOG-ZCHANGEAT = LV_TIMESTAMP.
                LS_HEADER_LOG-ZCHANGEDBY = SY-UNAME.
                LS_HEADER_LOG-TABLE_NAME = C_HEADER_TABLE.

                APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ <LS_HEADER_UPDATE>-PAITENTID }|
                  IV_ADM_ID         = |{ <LS_HEADER_UPDATE>-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ <LS_HEADER_UPDATE>-DISCHARGE_ID }|
                  IV_TABLE_NAME     = C_HEADER_TABLE
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

              ENDIF.

            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
              " Handle error

          ENDTRY.

        ENDIF.

        UNASSIGN <LS_HEADER_ORIGINAL>.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " HANDLE HEADER DELETE OPERATIONS
    "===========================================================================
    IF DELETE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.

      " Read current data before deletion
*      READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
*        ENTITY ZHIMS_I_DISCH_CTVS
*        ALL FIELDS WITH CORRESPONDING #( DELETE-ZHIMS_I_DISCH_CTVS )
*        RESULT DATA(LT_DELETE_HEADER).

      LT_DELETE_HEADER = CORRESPONDING #( DELETE-ZHIMS_I_DISCH_CTVS ).

      LOOP AT LT_DELETE_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_DELETE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_HEADER_DELETE>-PAITENTID }|
              IV_ADM_ID       = |{ <LS_HEADER_DELETE>-ADM_ID }|
              IV_DISCHARGE_ID = |{ <LS_HEADER_DELETE>-DISCHARGE_ID }|
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_HEADER_DELETE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_HEADER_LOG-LOGID = LV_LOG_ID.
            LS_HEADER_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_HEADER_LOG-ZCHANGEDBY = SY-UNAME.
            LS_HEADER_LOG-TABLE_NAME = C_HEADER_TABLE.

            APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

            " Create field-level logs for deleted fields
            CLEAR: LT_FIELD_CHANGES.
            ME->HDR_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = <LS_HEADER_DELETE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_HEADER_DELETE>-PAITENTID }|
              IV_ADM_ID         = |{ <LS_HEADER_DELETE>-ADM_ID }|
              IV_DISCHARGE_ID   = |{ <LS_HEADER_DELETE>-DISCHARGE_ID }|
              IV_TABLE_NAME     = C_HEADER_TABLE
              IV_OPERATION      = 'DELETE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
            " Handle error

        ENDTRY.

      ENDLOOP.

    ENDIF.

    "===========================================================================
    " HANDLE ITEM TABLE OPERATIONS (SCALABLE DESIGN)
    "===========================================================================

    " ITEM CREATE OPERATIONS
    IF CREATE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.        "ZHIMS_I_DISCH_CTVSTY_ITEM

      READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
          ENTITY ZHIMS_I_DISCH_CTVS BY \_CHILD
          ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_DISCH_CTVS )
          RESULT DATA(LT_DISCH_CTVS_ITM).

      LT_ITEM_DATA = CORRESPONDING #( LT_DISCH_CTVS_ITM ).

      LOOP AT LT_ITEM_DATA ASSIGNING FIELD-SYMBOL(<LS_ITEM_CREATE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM_CREATE>-PAITENTID }|
              IV_ADM_ID       = |{ <LS_ITEM_CREATE>-ADM_ID }|
              IV_DISCHARGE_ID = |{ <LS_ITEM_CREATE>-DISCHARGE_ID }|
              IV_ITEM         = |{ <LS_ITEM_CREATE>-ITEM }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM_CREATE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            " Create field-level logs
            CLEAR: LT_FIELD_CHANGES.
            ME->ITM_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = <LS_ITEM_CREATE>
                        IV_TABLE_NAME = C_ITEM_TABLE_1
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM_CREATE>-PAITENTID }|
              IV_ADM_ID         = |{ <LS_ITEM_CREATE>-ADM_ID }|
              IV_DISCHARGE_ID   = |{ <LS_ITEM_CREATE>-DISCHARGE_ID }|
              IV_ITEM           = |{ <LS_ITEM_CREATE>-ITEM }|
              IV_TABLE_NAME     = C_ITEM_TABLE_1
              IV_OPERATION      = 'CREATE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
            " Handle error

        ENDTRY.

      ENDLOOP.

    ENDIF.

    " ITEM UPDATE OPERATIONS
    IF UPDATE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.

      SELECT * FROM ZIPD_DIS_CTVSTY
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_DISCH_CTVS
        WHERE PAITENTID = @UPDATE-ZHIMS_I_DISCH_CTVS-PAITENTID
          AND ADM_ID = @UPDATE-ZHIMS_I_DISCH_CTVS-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_DISCH_CTVS-DISCHARGE_ID
*          AND ITEM = @UPDATE-ZHIMS_I_DISCH_CTVS-
        INTO TABLE @LT_ORIGINAL_ITEMS.

      READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
        ENTITY ZHIMS_I_DISCH_CTVS BY \_CHILD
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_DISCH_CTVS )
        RESULT DATA(LT_ITEM_DATA_UPDATE).

*      LT_ITEM_DATA = CORRESPONDING #( LT_ITEM_DATA_UPDATE ).

      LT_CURRENT_ITEMS = CORRESPONDING #( LT_ITEM_DATA_UPDATE ).

      LOOP AT LT_CURRENT_ITEMS ASSIGNING FIELD-SYMBOL(<LS_ITEM_UPDATE>).

        READ TABLE LT_ORIGINAL_ITEMS ASSIGNING FIELD-SYMBOL(<LS_ITEM_ORIGINAL>)
          WITH KEY PAITENTID = <LS_ITEM_UPDATE>-PAITENTID
                   ADM_ID = <LS_ITEM_UPDATE>-ADM_ID
                   DISCHARGE_ID = <LS_ITEM_UPDATE>-DISCHARGE_ID
                   ITEM = <LS_ITEM_UPDATE>-ITEM.

        IF <LS_ITEM_ORIGINAL> IS ASSIGNED.

          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD = REF #( <LS_ITEM_ORIGINAL> )
                IR_NEW_RECORD = REF #( <LS_ITEM_UPDATE> )
                IV_TABLE_NAME = C_ITEM_TABLE_1
              ).

              IF LINES( LT_FIELD_CHANGES ) > 0.

                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ <LS_ITEM_UPDATE>-PAITENTID }|
                  IV_ADM_ID       = |{ <LS_ITEM_UPDATE>-ADM_ID }|
                  IV_DISCHARGE_ID = |{ <LS_ITEM_UPDATE>-DISCHARGE_ID }|
                  IV_ITEM         = |{ <LS_ITEM_UPDATE>-ITEM }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_1
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( <LS_ITEM_UPDATE> )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).

                LS_ITEM_LOG-LOGID = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ <LS_ITEM_UPDATE>-PAITENTID }|
                  IV_ADM_ID         = |{ <LS_ITEM_UPDATE>-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ <LS_ITEM_UPDATE>-DISCHARGE_ID }|
                  IV_ITEM           = |{ <LS_ITEM_UPDATE>-ITEM }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_1
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

              ENDIF.

            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
              " Handle error

          ENDTRY.

        ENDIF.

        UNASSIGN <LS_ITEM_ORIGINAL>.

      ENDLOOP.

    ENDIF.

    " ITEM DELETE OPERATIONS
    IF DELETE-ZHIMS_I_DISCH_CTVS IS NOT INITIAL.

      SELECT * FROM ZIPD_DIS_CTVSTY
          FOR ALL ENTRIES IN @DELETE-ZHIMS_I_DISCH_CTVS
          WHERE PAITENTID = @DELETE-ZHIMS_I_DISCH_CTVS-PAITENTID
            AND ADM_ID = @DELETE-ZHIMS_I_DISCH_CTVS-ADM_ID
            AND DISCHARGE_ID = @DELETE-ZHIMS_I_DISCH_CTVS-DISCHARGE_ID
*          AND ITEM = @UPDATE-ZHIMS_I_DISCH_CTVS-
          INTO TABLE @LT_ORIGINAL_ITEMS.

      READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
        ENTITY ZHIMS_I_DISCH_CTVS BY \_CHILD
        ALL FIELDS WITH CORRESPONDING #( DELETE-ZHIMS_I_DISCH_CTVS )
        RESULT DATA(LT_ITEM_DATA_DELETE).

      LT_CURRENT_ITEMS = CORRESPONDING #( LT_ITEM_DATA_UPDATE ).

      LOOP AT LT_CURRENT_ITEMS ASSIGNING FIELD-SYMBOL(<LS_ITEM_DELETE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM_DELETE>-PAITENTID }|
              IV_ADM_ID       = |{ <LS_ITEM_DELETE>-ADM_ID }|
              IV_DISCHARGE_ID = |{ <LS_ITEM_DELETE>-DISCHARGE_ID }|
              IV_ITEM         = |{ <LS_ITEM_DELETE>-ITEM }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM_DELETE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            " Create field-level logs for deleted fields
            CLEAR: LT_FIELD_CHANGES.
            DATA: LS_DELETE_CTVS TYPE ZIPD_DIS_CTVSTY.
            MOVE-CORRESPONDING <LS_ITEM_DELETE> TO LS_DELETE_CTVS.

            ME->ITM_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = LS_DELETE_CTVS
                        IV_TABLE_NAME = C_ITEM_TABLE_1
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM_DELETE>-PAITENTID }|
              IV_ADM_ID         = |{ <LS_ITEM_DELETE>-ADM_ID }|
              IV_DISCHARGE_ID   = |{ <LS_ITEM_DELETE>-DISCHARGE_ID }|
              IV_ITEM           = |{ <LS_ITEM_DELETE>-ITEM }|
              IV_TABLE_NAME     = C_ITEM_TABLE_1
              IV_OPERATION      = 'DELETE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
            " Handle error

        ENDTRY.

      ENDLOOP.

    ENDIF.

    " ==== PROVISION FOR FUTURE ITEM TABLES ====
    " Add similar blocks here for new item tables
    " Follow the same pattern:
    " 1. Handle CREATE operations
    " 2. Handle UPDATE operations
    " 3. Handle DELETE operations
    " Use constants C_ITEM_TABLE_2, C_ITEM_TABLE_3, etc.

    "===========================================================================
    " INSERT ALL LOG ENTRIES INTO DATABASE
    "===========================================================================

    " Insert header log entries
    IF LT_HEADER_LOG IS NOT INITIAL.
      INSERT ZCTVS_HEADER_LOG FROM TABLE @LT_HEADER_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

    " Insert item log entries
    IF LT_ITEM_LOG IS NOT INITIAL.
      INSERT ZCTVS_ITEM_LOG FROM TABLE @LT_ITEM_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

    " Insert field-level log entries
    IF LT_FIELD_LOG IS NOT INITIAL.
      INSERT ZCTVS_FIELD_LOG FROM TABLE @LT_FIELD_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

  METHOD GET_NEXT_LOG_ID.
    " Get next number from number range - Same logic as Patient Registration

    DATA: LV_OBJECT            TYPE C LENGTH 10 VALUE 'ZNR_CTVS',
          LV_INTERVAL          TYPE C LENGTH 2  VALUE '1',
          LV_QUANTITY          TYPE N LENGTH 20 VALUE '1',
          LV_NUMBER            TYPE N LENGTH 20,
          LV_RETURNED_QUANTITY TYPE N LENGTH 20.

    TRY.

        DATA(LO_GET_NUMBER) = CL_NUMBERRANGE_BUFFER=>GET_INSTANCE( ).

        LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
          EXPORTING IV_OBJECT            = LV_OBJECT
                    IV_INTERVAL          = LV_INTERVAL
                    IV_QUANTITY          = LV_QUANTITY
          IMPORTING EV_NUMBER            = LV_NUMBER
                    EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY
        ).

        SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        RV_LOG_ID = |{ LV_NUMBER }|.

      CATCH CX_NUMBER_RANGES INTO DATA(LR_ERROR).
        " Handle error
        DATA(LR_ERROR_LTXT) = LR_ERROR->GET_LONGTEXT( ).
        DATA(LR_ERROR_TXT) = LR_ERROR->GET_TEXT( ).

    ENDTRY.

  ENDMETHOD.

  METHOD GET_SESSION_ID.
    " Generate unique session ID for grouping related changes - Same as Patient Registration

    DATA: LO_SYSTEM_UUID TYPE REF TO IF_SYSTEM_UUID,
          LV_UUID_X16    TYPE SYSUUID_X16,
          LO_EXCEPTION   TYPE REF TO CX_UUID_ERROR.

    LO_SYSTEM_UUID = CL_UUID_FACTORY=>CREATE_SYSTEM_UUID( ).

    TRY.
        LV_UUID_X16 = LO_SYSTEM_UUID->CREATE_UUID_X16( ).
        RV_SESSION_ID = LV_UUID_X16.
      CATCH CX_UUID_ERROR INTO LO_EXCEPTION.
        " Handle error
    ENDTRY.

  ENDMETHOD.

  METHOD COMPARE_HEADER_RECORDS.
    " Compare old and new header records to find changed fields

    FIELD-SYMBOLS: <LS_OLD> TYPE ZIPD_DISCH_CTVS,
                   <LS_NEW> TYPE ZIPD_DISCH_CTVS.

    ASSIGN IR_OLD_RECORD->* TO <LS_OLD>.
    ASSIGN IR_NEW_RECORD->* TO <LS_NEW>.

    IF <LS_OLD> IS ASSIGNED AND <LS_NEW> IS ASSIGNED.

      " Compare each field - Header table fields
      IF <LS_OLD>-PAITENTID <> <LS_NEW>-PAITENTID.
        APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = |{ <LS_OLD>-PAITENTID }| NEW_VALUE = |{ <LS_NEW>-PAITENTID }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ADM_ID <> <LS_NEW>-ADM_ID.
        APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ <LS_OLD>-ADM_ID }| NEW_VALUE = |{ <LS_NEW>-ADM_ID }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DISCHARGE_ID <> <LS_NEW>-DISCHARGE_ID.
        APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = |{ <LS_OLD>-DISCHARGE_ID }| NEW_VALUE = |{ <LS_NEW>-DISCHARGE_ID }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ZPATIENTNAME <> <LS_NEW>-ZPATIENTNAME.
        APPEND VALUE #( FIELD_NAME = 'ZPATIENTNAME' OLD_VALUE = |{ <LS_OLD>-ZPATIENTNAME }| NEW_VALUE = |{ <LS_NEW>-ZPATIENTNAME }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DDATE <> <LS_NEW>-DDATE.
        APPEND VALUE #( FIELD_NAME = 'DDATE' OLD_VALUE = |{ <LS_OLD>-DDATE }| NEW_VALUE = |{ <LS_NEW>-DDATE }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DTIME <> <LS_NEW>-DTIME.
        APPEND VALUE #( FIELD_NAME = 'DTIME' OLD_VALUE = |{ <LS_OLD>-DTIME }| NEW_VALUE = |{ <LS_NEW>-DTIME }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DSUMM_TY <> <LS_NEW>-DSUMM_TY.
        APPEND VALUE #( FIELD_NAME = 'DSUMM_TY' OLD_VALUE = |{ <LS_OLD>-DSUMM_TY }| NEW_VALUE = |{ <LS_NEW>-DSUMM_TY }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DSUMMARY <> <LS_NEW>-DSUMMARY.
        APPEND VALUE #( FIELD_NAME = 'DSUMMARY' OLD_VALUE = |{ <LS_OLD>-DSUMMARY }| NEW_VALUE = |{ <LS_NEW>-DSUMMARY }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ATTACHMENT <> <LS_NEW>-ATTACHMENT.
        APPEND VALUE #( FIELD_NAME = 'ATTACHMENT' OLD_VALUE = 'Binary Data Changed' NEW_VALUE = 'Binary Data Changed' ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-MIMETYPE <> <LS_NEW>-MIMETYPE.
        APPEND VALUE #( FIELD_NAME = 'MIMETYPE' OLD_VALUE = |{ <LS_OLD>-MIMETYPE }| NEW_VALUE = |{ <LS_NEW>-MIMETYPE }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-FILENAME <> <LS_NEW>-FILENAME.
        APPEND VALUE #( FIELD_NAME = 'FILENAME' OLD_VALUE = |{ <LS_OLD>-FILENAME }| NEW_VALUE = |{ <LS_NEW>-FILENAME }| ) TO RT_CHANGES.
      ENDIF.

      " System fields - typically don't log these for business changes
*      IF <LS_OLD>-ZCREATEDBY <> <LS_NEW>-ZCREATEDBY.
*        APPEND VALUE #( FIELD_NAME = 'ZCREATEDBY' OLD_VALUE = |{ <LS_OLD>-ZCREATEDBY }| NEW_VALUE = |{ <LS_NEW>-ZCREATEDBY }| ) TO RT_CHANGES.
*      ENDIF.

    ENDIF.

  ENDMETHOD.

  METHOD CREATE_HEADER_LOG_ENTRY.
    " Create a complete header log entry from the data reference

    FIELD-SYMBOLS: <LS_SOURCE> TYPE ZIPD_DISCH_CTVS.

    " Initialize log entry with basic info
    RS_LOG-CLIENT = SY-MANDT.
    RS_LOG-PAITENTID = IV_PATIENT_ID.
    RS_LOG-ADM_ID = IV_ADM_ID.
    RS_LOG-DISCHARGE_ID = IV_DISCHARGE_ID.
    RS_LOG-CHANGING_OPERATION = IV_OPERATION.
    RS_LOG-SESSION_ID = IV_SESSION_ID.
    RS_LOG-CHANGE_COUNT = IV_CHANGE_COUNT.

    " Copy data from source using field symbols
    ASSIGN IR_DATA->* TO <LS_SOURCE>.
    IF <LS_SOURCE> IS ASSIGNED.
      MOVE-CORRESPONDING <LS_SOURCE> TO RS_LOG.
    ENDIF.

  ENDMETHOD.

  METHOD COMPARE_ITEM_RECORDS.
    " Compare old and new item records to find changed fields
    " Scalable design - can handle different item tables

    FIELD-SYMBOLS: <LS_OLD> TYPE ZIPD_DIS_CTVSTY,
                   <LS_NEW> TYPE ZIPD_DIS_CTVSTY.

    ASSIGN IR_OLD_RECORD->* TO <LS_OLD>.
    ASSIGN IR_NEW_RECORD->* TO <LS_NEW>.

    IF <LS_OLD> IS ASSIGNED AND <LS_NEW> IS ASSIGNED.

      CASE IV_TABLE_NAME.
        WHEN C_ITEM_TABLE_1. " ZIPD_DIS_CTVSTY
          " Compare fields specific to CTVS Type Item table
          IF <LS_OLD>-PAITENTID <> <LS_NEW>-PAITENTID.
            APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = |{ <LS_OLD>-PAITENTID }| NEW_VALUE = |{ <LS_NEW>-PAITENTID }| ) TO RT_CHANGES.
          ENDIF.

          IF <LS_OLD>-ADM_ID <> <LS_NEW>-ADM_ID.
            APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ <LS_OLD>-ADM_ID }| NEW_VALUE = |{ <LS_NEW>-ADM_ID }| ) TO RT_CHANGES.
          ENDIF.

          IF <LS_OLD>-DISCHARGE_ID <> <LS_NEW>-DISCHARGE_ID.
            APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = |{ <LS_OLD>-DISCHARGE_ID }| NEW_VALUE = |{ <LS_NEW>-DISCHARGE_ID }| ) TO RT_CHANGES.
          ENDIF.

          IF <LS_OLD>-ITEM <> <LS_NEW>-ITEM.
            APPEND VALUE #( FIELD_NAME = 'ITEM' OLD_VALUE = |{ <LS_OLD>-ITEM }| NEW_VALUE = |{ <LS_NEW>-ITEM }| ) TO RT_CHANGES.
          ENDIF.

          IF <LS_OLD>-DOCTOR <> <LS_NEW>-DOCTOR.
            APPEND VALUE #( FIELD_NAME = 'DOCTOR' OLD_VALUE = |{ <LS_OLD>-DOCTOR }| NEW_VALUE = |{ <LS_NEW>-DOCTOR }| ) TO RT_CHANGES.
          ENDIF.

          IF <LS_OLD>-DISCIPLINE <> <LS_NEW>-DISCIPLINE.
            APPEND VALUE #( FIELD_NAME = 'DISCIPLINE' OLD_VALUE = |{ <LS_OLD>-DISCIPLINE }| NEW_VALUE = |{ <LS_NEW>-DISCIPLINE }| ) TO RT_CHANGES.
          ENDIF.

          " ==== ADD FUTURE ITEM TABLES HERE ====
          " WHEN C_ITEM_TABLE_2.
          "   " Add field comparisons for second item table
          " WHEN C_ITEM_TABLE_3.
          "   " Add field comparisons for third item table

        WHEN OTHERS.
          " Handle unknown table - could log an error

      ENDCASE.

    ENDIF.

  ENDMETHOD.

  METHOD CREATE_ITEM_LOG_ENTRY.
    " Create a complete item log entry from the data reference

    FIELD-SYMBOLS: <LS_SOURCE> TYPE ANY.

    " Initialize log entry with basic info
    RS_LOG-CLIENT = SY-MANDT.
    RS_LOG-PAITENTID = IV_PATIENT_ID.
    RS_LOG-ADM_ID = IV_ADM_ID.
    RS_LOG-DISCHARGE_ID = IV_DISCHARGE_ID.
    RS_LOG-ITEM = ( IV_ITEM + 10 ).
    RS_LOG-TABLE_NAME = IV_TABLE_NAME.
    RS_LOG-CHANGING_OPERATION = IV_OPERATION.
    RS_LOG-SESSION_ID = IV_SESSION_ID.
    RS_LOG-CHANGE_COUNT = IV_CHANGE_COUNT.

    " Copy data from source using field symbols
    ASSIGN IR_DATA->* TO <LS_SOURCE>.
    IF <LS_SOURCE> IS ASSIGNED.
      MOVE-CORRESPONDING <LS_SOURCE> TO RS_LOG.
    ENDIF.

  ENDMETHOD.

  METHOD CREATE_FIELD_LOG_ENTRIES.
    " Create field-level log entries - Common for all tables

    DATA: LS_FIELD_LOG TYPE ZCTVS_FIELD_LOG,
          LV_TIMESTAMP TYPE TZNTSTMPS.

    GET TIME STAMP FIELD LV_TIMESTAMP.

    LOOP AT IT_FIELD_CHANGES INTO DATA(LS_CHANGE).

      CLEAR: LS_FIELD_LOG.

      LS_FIELD_LOG-CLIENT = SY-MANDT.
      LS_FIELD_LOG-LOGID = IV_LOG_ID.
      LS_FIELD_LOG-PAITENTID = IV_PATIENT_ID.
      LS_FIELD_LOG-ADM_ID = IV_ADM_ID.
      LS_FIELD_LOG-DISCHARGE_ID = IV_DISCHARGE_ID.
      LS_FIELD_LOG-ITEM = ( IV_ITEM + 10 ).
      LS_FIELD_LOG-TABLE_NAME = IV_TABLE_NAME.
      LS_FIELD_LOG-FIELD_NAME = LS_CHANGE-FIELD_NAME.
      LS_FIELD_LOG-CHANGING_OPERATION = IV_OPERATION.
      LS_FIELD_LOG-OLD_VALUE = LS_CHANGE-OLD_VALUE.
      LS_FIELD_LOG-NEW_VALUE = LS_CHANGE-NEW_VALUE.
      LS_FIELD_LOG-SESSION_ID = IV_SESSION_ID.
      LS_FIELD_LOG-ZCHANGEAT = LV_TIMESTAMP.
      LS_FIELD_LOG-ZCHANGEDBY = SY-UNAME.

      APPEND LS_FIELD_LOG TO RT_FIELD_LOGS.

    ENDLOOP.

  ENDMETHOD.

  " ===========================================================================
  " HELPER METHODS FOR FIELD CHANGE TRACKING
  " ===========================================================================

  METHOD HDR_FIELD_CHANGES_CREATE.
    " Add all non-initial header fields for CREATE operation

    IF IS_CREATE-PAITENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAITENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZPATIENTNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZPATIENTNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZPATIENTNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DTIME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DTIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DSUMM_TY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DSUMM_TY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DSUMM_TY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DSUMMARY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DSUMMARY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DSUMMARY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ATTACHMENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ATTACHMENT' OLD_VALUE = '' NEW_VALUE = 'Binary Data Added' ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MIMETYPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MIMETYPE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MIMETYPE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-FILENAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'FILENAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-FILENAME }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD HDR_FIELD_CHANGES_DELETE.
    " Add all non-initial header fields for DELETE operation

    IF IS_DELETE-PAITENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = |{ IS_DELETE-PAITENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZPATIENTNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZPATIENTNAME' OLD_VALUE = |{ IS_DELETE-ZPATIENTNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DDATE' OLD_VALUE = |{ IS_DELETE-DDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DTIME' OLD_VALUE = |{ IS_DELETE-DTIME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DSUMM_TY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DSUMM_TY' OLD_VALUE = |{ IS_DELETE-DSUMM_TY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DSUMMARY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DSUMMARY' OLD_VALUE = |{ IS_DELETE-DSUMMARY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ATTACHMENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ATTACHMENT' OLD_VALUE = 'Binary Data Deleted' NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MIMETYPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MIMETYPE' OLD_VALUE = |{ IS_DELETE-MIMETYPE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-FILENAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'FILENAME' OLD_VALUE = |{ IS_DELETE-FILENAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM_FIELD_CHANGES_CREATE.
    " Add all non-initial item fields for CREATE operation - Scalable design

    CASE IV_TABLE_NAME.
      WHEN C_ITEM_TABLE_1. " ZIPD_DIS_CTVSTY
        IF IS_CREATE-PAITENTID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAITENTID }| ) TO CT_CHANGES.
        ENDIF.
        IF IS_CREATE-ADM_ID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
        ENDIF.
        IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
        ENDIF.
        IF IS_CREATE-ITEM IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'ITEM' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITEM }| ) TO CT_CHANGES.
        ENDIF.
        IF IS_CREATE-DOCTOR IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DOCTOR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DOCTOR }| ) TO CT_CHANGES.
        ENDIF.
        IF IS_CREATE-DISCIPLINE IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DISCIPLINE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCIPLINE }| ) TO CT_CHANGES.
        ENDIF.

        " ==== ADD FUTURE ITEM TABLES HERE ====
        " WHEN C_ITEM_TABLE_2.
        "   " Add field changes for second item table
        " WHEN C_ITEM_TABLE_3.
        "   " Add field changes for third item table

    ENDCASE.

  ENDMETHOD.

  METHOD ITM_FIELD_CHANGES_DELETE.
    " Add all non-initial item fields for DELETE operation - Scalable design

    CASE IV_TABLE_NAME.
      WHEN C_ITEM_TABLE_1. " ZIPD_DIS_CTVSTY
        IF IS_DELETE-PAITENTID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'PAITENTID' OLD_VALUE = |{ IS_DELETE-PAITENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.
        IF IS_DELETE-ADM_ID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.
        IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.
        IF IS_DELETE-ITEM IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'ITEM' OLD_VALUE = |{ IS_DELETE-ITEM }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.
        IF IS_DELETE-DOCTOR IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DOCTOR' OLD_VALUE = |{ IS_DELETE-DOCTOR }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.
        IF IS_DELETE-DISCIPLINE IS NOT INITIAL.
          APPEND VALUE #( FIELD_NAME = 'DISCIPLINE' OLD_VALUE = |{ IS_DELETE-DISCIPLINE }| NEW_VALUE = '' ) TO CT_CHANGES.
        ENDIF.

        " ==== ADD FUTURE ITEM TABLES HERE ====
        " WHEN C_ITEM_TABLE_2.
        "   " Add field changes for second item table
        " WHEN C_ITEM_TABLE_3.
        "   " Add field changes for third item table

    ENDCASE.

  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

ENDCLASS.

CLASS LHC_ZHIMS_I_DISCH_CTVS DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_DISCH_CTVS RESULT RESULT.
    METHODS DISCH_PRINT FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_DISCH_CTVS~DISCH_PRINT.
    METHODS SYS_FIELDS_ITEM FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_DISCH_CTVS~SYS_FIELDS_ITEM.
    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_DISCH_CTVS RESULT RESULT.
*    METHODS disch_print FOR DETERMINE ON SAVE
*      IMPORTING keys FOR zhims_i_disch_ctvs~disch_print.

    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_DISCH_CTVS RESULT RESULT.
    METHODS MANDATORY_FIELD FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_DISCH_CTVS~MANDATORY_FIELD.

    METHODS EARLYNUMBERING_CHILD FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_DISCH_CTVS\_CHILD.


    DATA:
      MO_HTTP_DESTINATION TYPE REF TO IF_HTTP_DESTINATION,
      MV_CLIENT           TYPE REF TO IF_WEB_HTTP_CLIENT.
    DATA:
    MV_USE_DEST_SRV TYPE ABAP_BOOLEAN.
    METHODS:
      __CLOSE_REQUEST,
      __CONV_PATH
        IMPORTING
                  IV_PATH        TYPE STRING
        RETURNING VALUE(RV_PATH) TYPE STRING,
      __GET_REQUEST
        RETURNING VALUE(RO_REQUEST) TYPE REF TO IF_WEB_HTTP_REQUEST,
      __JSON2ABAP
        IMPORTING
          IR_INPUT_DATA TYPE DATA
        CHANGING
          CR_ABAP_DATA  TYPE DATA,
      __EXECUTE
        IMPORTING
                  I_METHOD           TYPE IF_WEB_HTTP_CLIENT=>METHOD
        RETURNING VALUE(RO_RESPONSE) TYPE REF TO IF_WEB_HTTP_RESPONSE.

ENDCLASS.

CLASS LHC_ZHIMS_I_DISCH_CTVS IMPLEMENTATION.

  METHOD __CLOSE_REQUEST.

  ENDMETHOD.

  METHOD __CONV_PATH.

  ENDMETHOD.

  METHOD __GET_REQUEST.
    RO_REQUEST = MV_CLIENT->GET_HTTP_REQUEST( ).
    RO_REQUEST->SET_HEADER_FIELDS( VALUE #(
      ( NAME = 'Accept' VALUE = 'application/json, text/plain, */*'  )
      ( NAME = 'Content-Type' VALUE = 'application/json;charset=utf-8'  )
    ) ).
  ENDMETHOD.

  METHOD __JSON2ABAP.
    DATA(LO_INPUT_STRUCT)   = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_STRUCTDESCR=>DESCRIBE_BY_DATA( P_DATA = IR_INPUT_DATA ) ).
    DATA(LO_TARGET_STRUCT)  = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_STRUCTDESCR=>DESCRIBE_BY_DATA( P_DATA = CR_ABAP_DATA ) ).
    LOOP AT LO_INPUT_STRUCT->COMPONENTS ASSIGNING FIELD-SYMBOL(<LS_COMPONENT>).
      IF LINE_EXISTS( LO_TARGET_STRUCT->COMPONENTS[ NAME = <LS_COMPONENT>-NAME ] ).
        ASSIGN COMPONENT <LS_COMPONENT>-NAME OF STRUCTURE IR_INPUT_DATA TO FIELD-SYMBOL(<FIELD_IN_DATA>).
        ASSIGN COMPONENT <LS_COMPONENT>-NAME OF STRUCTURE CR_ABAP_DATA TO FIELD-SYMBOL(<FIELD_OUT_DATA>).
        IF LO_TARGET_STRUCT->COMPONENTS[ NAME = <LS_COMPONENT>-NAME ]-TYPE_KIND = CL_ABAP_TYPEDESCR=>TYPEKIND_XSTRING.
          <FIELD_OUT_DATA> = CL_WEB_HTTP_UTILITY=>DECODE_X_BASE64( <FIELD_IN_DATA>->* ).
        ELSE.
          <FIELD_OUT_DATA> = <FIELD_IN_DATA>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD __EXECUTE.
    TRY.
        RO_RESPONSE = MV_CLIENT->EXECUTE( I_METHOD = I_METHOD ).
        DATA(RESPONSE_BODY) = RO_RESPONSE->GET_TEXT( ).
        DATA(RESPONSE_HEADERS) = RO_RESPONSE->GET_HEADER_FIELDS( ).
      CATCH CX_WEB_MESSAGE_ERROR.

      CATCH CX_WEB_HTTP_CLIENT_ERROR INTO DATA(LO_HTTP_ERROR).

    ENDTRY.
  ENDMETHOD.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.


    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDDISCVT'
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).

    READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
            ENTITY ZHIMS_I_DISCH_CTVS ALL FIELDS WITH
            CORRESPONDING #( KEYS ) RESULT DATA(LT_DISCH).

*    IF lt_disch IS NOT INITIAL.
*      DATA(ls_disch) = lt_disch[ 1 ].
    LOOP AT LT_DISCH INTO DATA(LS_DISCH).

      SELECT SINGLE * FROM ZIPD_DISWARD
      WHERE PATIENTID = @LS_DISCH-PAITENTID
      AND ADMISSIONID = @LS_DISCH-ADM_ID
*      AND dischargeid = @ls_disch-Zdischargeid
      INTO @DATA(LS_DISWARD).

      SELECT SINGLE * FROM ZIPD_DISCH_CTVS WHERE ADM_ID = @LS_DISCH-ADM_ID
     AND DISCHARGE_ID = @LS_DISCH-DISCHARGE_ID AND PAITENTID = @LS_DISCH-PAITENTID
       INTO @DATA(LS_DISDB).

      APPEND VALUE #(
    %TKY = LS_DISCH-%TKY


   %ACTION-EDIT  = COND #( WHEN (   LS_DISWARD-DISWARDID IS INITIAL
                                   AND LS_AUTH-UPDATEFLAG = ABAP_TRUE )
                                   OR LS_DISDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %UPDATE = COND #(  WHEN (   LS_DISWARD-DISWARDID IS INITIAL
                                   AND LS_AUTH-UPDATEFLAG = ABAP_TRUE )
                                   OR LS_DISDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %DELETE = COND #(  WHEN (   LS_DISWARD-DISWARDID IS INITIAL
                                   AND LS_AUTH-DELETEFLAG = ABAP_TRUE )
                                   OR LS_DISDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
    %ACTION-DISCH_PRINT  = COND #( WHEN LS_DISCH-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
*                                  and ls_auth-readflag = abap_true
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
    ) TO RESULT.

      CLEAR: LS_DISCH, LS_DISWARD.
    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CHILD.

    SELECT PAITENTID AS P_ID, ITEM AS ITEMNO FROM ZIPD_DIS_CTVTYDT
    FOR ALL ENTRIES IN @ENTITIES
   WHERE PAITENTID = @ENTITIES-PAITENTID
    INTO TABLE @DATA(LT_TAB).

    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEMNO ) FROM @LT_TAB AS ITEMKEYS
       WHERE P_ID = @LS_FINAL_KEY-PAITENTID
       INTO @DATA(LV_SLNO).

      SORT : LS_FINAL_KEY-%TARGET BY ITEM ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM).

        LV_SLNO += 1.
        LS_ITEM-ITEM = LV_SLNO.
        LS_ITEM-PAITENTID = LS_FINAL_KEY-PAITENTID.
        APPEND VALUE #( %CID = LS_ITEM-%CID  %IS_DRAFT = LS_ITEM-%IS_DRAFT %KEY = LS_ITEM-%KEY )
        TO MAPPED-ZHIMS_I_DISCH_CTVSTY_ITEM.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD DISCH_PRINT.

    TYPES :
      BEGIN OF TY_SCHEMA_BODY,
        XSD_SCHEMA  TYPE XSTRING,
        SCHEMA_NAME TYPE C LENGTH 30,
        NOTE        TYPE C LENGTH 280,
      END OF TY_SCHEMA_BODY,
      BEGIN OF TY_SCHEMA_BODY_IN,
        XSD_SCHEMA  TYPE STRING,
        SCHEMA_NAME TYPE C LENGTH 30,
        NOTE        TYPE C LENGTH 280,
      END OF TY_SCHEMA_BODY_IN,
      BEGIN OF TY_TEMPLATE_BODY,
        XDP_TEMPLATE        TYPE XSTRING,
        TEMPLATE_NAME       TYPE C LENGTH 30,
        DESCRIPTION         TYPE C LENGTH 280,
        NOTE                TYPE C LENGTH 280,
        LOCALE              TYPE C LENGTH 6,
        LANGUAGE            TYPE C LENGTH 280,
        MASTER_LANGUAGE     TYPE C LENGTH 280,
        BUSINESS_AREA       TYPE C LENGTH 280,
        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
      END OF TY_TEMPLATE_BODY,
      BEGIN OF TY_TEMPLATE_BODY_IN,
        XDP_TEMPLATE        TYPE STRING,
        TEMPLATE_NAME       TYPE C LENGTH 30,
        DESCRIPTION         TYPE C LENGTH 280,
        NOTE                TYPE C LENGTH 280,
        LOCALE              TYPE C LENGTH 6,
        LANGUAGE            TYPE C LENGTH 280,
        MASTER_LANGUAGE     TYPE C LENGTH 280,
        BUSINESS_AREA       TYPE C LENGTH 280,
        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
      END OF TY_TEMPLATE_BODY_IN,
      BEGIN OF TY_FORM_BODY,
        FORM_NAME   TYPE C LENGTH 30,
        DESCRIPTION TYPE C LENGTH 280,
        NOTE        TYPE C LENGTH 30,
      END OF TY_FORM_BODY,
      BEGIN OF TY_VERSION_HISTORY,
        VERSION_OBJECT_ID      TYPE STRING,
        VERSION_NUMBER         TYPE STRING,
        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
        LAST_MODIFICATION_DATE TYPE STRING,
      END OF TY_VERSION_HISTORY.


    TYPES: BEGIN OF TY_XML,

             PAT_NAME    TYPE C LENGTH 80,
             BED_NO      TYPE ZALLOC_BED,
             ADD         TYPE C LENGTH 50,
             PH_NO       TYPE ZPHONE_NO,
             SEEN_BY     TYPE ZDOCTORNAME,
             INP_NO      TYPE ZADM_ID,
             REF_BY      TYPE ZDOCTORNAME,
             ADM_DATE    TYPE ZDATE,
             ADM_TIME    TYPE ZTIME,
             CATE        TYPE C LENGTH 30,
             AGE         TYPE ZAGE,
             SEX         TYPE ZGENDER,
             DIS_DATE    TYPE ZDATE,
             DIS_TIME    TYPE ZTIME,
             PAT_ID      TYPE ZPATIENT_ID,
             DESCRIBTION TYPE C LENGTH 500,
             INP_NO2     TYPE ZADM_ID,
             PAT_NAME2   TYPE C LENGTH 80,
             BED_NO2     TYPE ZALLOC_BED,
             ADD2        TYPE C LENGTH 50,
             PH_NO2      TYPE ZPHONE_NO,
             SEEN_BY2    TYPE ZDOCTORNAME,
             REF_BY2     TYPE ZDOCTORNAME,
             ADM_DT2     TYPE ZDATE,
             ADM_TIME2   TYPE ZTIME,
             CATE2       TYPE C LENGTH 30,
             AGE2        TYPE ZAGE,
             SEX2        TYPE ZGENDER,
             DIS_DATE2   TYPE ZDATE,
             DIS_TIME2   TYPE ZTIME,
             PAT_ID2     TYPE ZPATIENT_ID,

           END OF TY_XML.
    DATA : IT_XML TYPE STANDARD TABLE OF TY_XML,
           WA_XML TYPE TY_XML
           .
    TYPES: BEGIN OF TY_XML_CTVS,

             PAT_NAME    TYPE C LENGTH 120,
             BED_NO      TYPE ZALLOC_BED,
             ADD         TYPE C LENGTH 120,
             PH_NO       TYPE ZPHONE_NO,

             INP_NO      TYPE ZADM_ID,

             ADM_DATE    TYPE ZDATE,
             ADM_TIME    TYPE ZTIME,
             CATE        TYPE C LENGTH 30,
             AGE         TYPE C LENGTH 40,
             SEX         TYPE ZGENDER,
             DIS_DATE    TYPE ZDATE,
             DIS_TIME    TYPE ZTIME,
             PAT_ID      TYPE ZPATIENT_ID,
             DESCRIBTION TYPE ZIPD_DISCH_CTVS-DSUMMARY,
             REF_BY      TYPE C LENGTH 200,
*             inp_no2     TYPE zadm_id,
*             pat_name2   TYPE c LENGTH 80,
*             bed_no2     TYPE zalloc_bed,
*             add2        TYPE c LENGTH 50,
*             ph_no2      TYPE zphone_no,
*
*             adm_dt2     TYPE zdate,
*             adm_time2   TYPE ztime,
*             cate2       TYPE c LENGTH 30,
*             age2        TYPE zage,
*             sex2        TYPE zgender,
*             dis_date2   TYPE zdate,
*             dis_time2   TYPE ztime,
*             pat_id2     TYPE zpatient_id,

           END OF TY_XML_CTVS.

    TYPES: BEGIN OF TY_XML_CTVS_ITEM,
             REF_BY TYPE ZDOCTORNAME,
*           seen_by     TYPE zdoctorname,
*           seen_by2    TYPE zdoctorname,
*           ref_by2     TYPE zdoctorname,

           END OF TY_XML_CTVS_ITEM.
    DATA : IT_XML_CTVS       TYPE STANDARD TABLE OF TY_XML_CTVS,
           WA_XML_CTVS       TYPE TY_XML_CTVS,
           IT_XML_CTVS_ITEM  TYPE STANDARD TABLE OF TY_XML_CTVS_ITEM,
           WA_XML_CTVS_ITEM  TYPE TY_XML_CTVS_ITEM,

           TT_TEMPLATES_CTVS TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,

           TT_FORMS_CTVS     TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,

           TT_VERSIONS_CTVS  TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.

    DATA: RS_FORM_CTVS TYPE TY_FORM_BODY.
    DATA: RS_TEMPLATE_CTVS TYPE TY_TEMPLATE_BODY.
    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
    DATA TPUSER TYPE STRING.
    DATA TPPASSWORD TYPE STRING.

    DATA: E_MONTHS TYPE I,
          E_DAYS   TYPE I,
          E_YEARS  TYPE I,
          E_YEAR   TYPE STRING,
          E_MONTH  TYPE STRING,
          E_DAY    TYPE STRING.

**********************************************************************************************************
    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).

    READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
     ENTITY ZHIMS_I_DISCH_CTVS
     ALL FIELDS
     WITH CORRESPONDING #(  KEYS )
     RESULT DATA(IT_CTVS_PDF).

    READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
    ENTITY ZHIMS_I_DISCH_CTVS BY \_CHILD
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(IT_ITEM_PDF).
*    SORT it_rcpt_pdf BY slno.

    LOOP AT IT_CTVS_PDF ASSIGNING FIELD-SYMBOL(<FS_CTVS_PDF>).
      SELECT SINGLE ZFNAME, ZMNAME, ZLNAME, ZRELIGION,
                    ZSTR_ADR,ZLOCALITY, ZPS, ZCITY, ZPIN_CODE, ZMOB, ZGENDER
                     FROM ZPATIENT_REG
        WHERE CUSTOMERID EQ @<FS_CTVS_PDF>-PAITENTID INTO ( @DATA(LV_FNAME), @DATA(LV_MNAME), @DATA(LV_LNAME), @DATA(LV_RELIGION), @DATA(LV_STR_ADD),
                                                            @DATA(LV_LOCAL), @DATA(LV_PS), @DATA(LV_CITY), @DATA(LV_PIN_CODE), @DATA(LV_MOBILE), @WA_XML_CTVS-SEX ).

      CONCATENATE LV_FNAME LV_MNAME LV_LNAME INTO WA_XML_CTVS-PAT_NAME SEPARATED BY SPACE.
      CONCATENATE LV_STR_ADD LV_LOCAL LV_PS LV_CITY LV_PIN_CODE INTO WA_XML_CTVS-ADD SEPARATED BY SPACE.

      SELECT SINGLE FULL_NAME, KP2_PHONE, ZAGE , ZGENDER, ADM_DATE, ADM_TIME, ALLOC_BED FROM ZHIMS_I_IPD_ADM
      WHERE PATIENT_ID EQ @<FS_CTVS_PDF>-PAITENTID INTO @DATA(LV_ADM).

      SELECT SINGLE *
       FROM ZPATIENT_REG
       WHERE CUSTOMERID EQ @<FS_CTVS_PDF>-PAITENTID INTO  @DATA(WA_PAT_REG).
      DATA(OBJ_CLASS) = NEW ZDATE_TO_AGE(  ).

      OBJ_CLASS->DATE_TO_AGE( EXPORTING I_FROM_DATE = WA_PAT_REG-ZDOB I_TO_DATE = SYS_DATE IMPORTING E_AGE_YEARS = E_YEARS E_AGE_MONTHS = E_MONTHS E_AGE_DAYS = E_DAYS ).

      E_YEAR = E_YEARS.
      E_MONTH = E_MONTHS.
      E_DAY = E_DAYS.

*      CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_dis_chrg_summ-age SEPARATED BY space.

      IF WA_PAT_REG-ZDOB IS INITIAL.
        SHIFT WA_PAT_REG-ZAGE LEFT DELETING LEADING '0'.
        CONCATENATE WA_PAT_REG-ZAGE WA_PAT_REG-ZAGE_UNIT INTO WA_XML_CTVS-AGE SEPARATED BY SPACE.
      ELSE.

        IF E_YEAR IS INITIAL OR E_MONTH IS INITIAL.
          CONCATENATE E_DAY 'Days' INTO WA_XML_CTVS-AGE SEPARATED BY SPACE.
        ELSEIF E_YEAR IS INITIAL.
          CONCATENATE E_MONTH 'Months' E_DAY 'Days' INTO WA_XML_CTVS-AGE SEPARATED BY SPACE.
        ELSE.
          CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_XML_CTVS-AGE SEPARATED BY SPACE.

        ENDIF.

      ENDIF.

      SELECT SINGLE CURRENTBED1 FROM ZMIS_BED_ALLOCATION_C WHERE ADMID = @<FS_CTVS_PDF>-ADM_ID
      INTO @DATA(LV_BED).
      SELECT SINGLE ALLOC_BED FROM ZIPD_ADM
      WHERE ADM_ID = @<FS_CTVS_PDF>-ADM_ID
      INTO @DATA(LV_ADM_BED).

      DATA LV_CURRBED TYPE ZALLOC_BED.
      IF LV_BED IS NOT INITIAL.
        LV_CURRBED = LV_BED.
      ELSE.
        LV_CURRBED = LV_ADM_BED.
      ENDIF.

      WA_XML_CTVS-BED_NO = LV_CURRBED.

      SELECT SINGLE ZEFFECTDT, ZEFFECTTIME FROM ZHIMS_I_IPD_DISCHARGE
      WHERE ZPATIENTID EQ @<FS_CTVS_PDF>-PAITENTID INTO @DATA(LV_DISCH).

      WA_XML_CTVS-INP_NO       = <FS_CTVS_PDF>-ADM_ID.
*      wa_xml_ctvs-pat_name     = lv_adm-full_name.
*      wa_xml_ctvs-bed_no       = lv_adm-alloc_bed.
      WA_XML_CTVS-PAT_ID       = <FS_CTVS_PDF>-PAITENTID.
*      wa_xml_ctvs-add          = lv_add .
      WA_XML_CTVS-PH_NO        = LV_MOBILE.
*        wa_xml_ctvs-cate =
*      wa_xml_ctvs-age = lv_adm-zage.
*      wa_xml_ctvs-sex = wa_pat_reg-zgender.
*      wa_xml_ctvs-dis_date = lv_disch-zeffectdt.
*      wa_xml_ctvs-adm_time = lv_disch-zeffecttime.
      WA_XML_CTVS-DIS_DATE = <FS_CTVS_PDF>-DDATE.
      WA_XML_CTVS-DIS_TIME = <FS_CTVS_PDF>-DTIME.
      WA_XML_CTVS-ADM_DATE = LV_ADM-ADM_DATE.
      WA_XML_CTVS-ADM_TIME = LV_ADM-ADM_TIME.
      WA_XML_CTVS-DESCRIBTION = <FS_CTVS_PDF>-DSUMMARY.
*      TRY.
*          wa_xml_ctvs-rec_by    = cl_abap_context_info=>get_user_description( ).
*        CATCH cx_abap_context_info_error.
*          "handle exception
*      ENDTRY.
*      wa_xml_ctvs-inp_no2       = <fs_ctvs_pdf>-adm_id.
*      wa_xml_ctvs-pat_name2     = lv_adm-full_name.
*      wa_xml_ctvs-bed_no2       = lv_adm-alloc_bed.
*      wa_xml_ctvs-pat_id2       = <fs_ctvs_pdf>-paitentid.
*      wa_xml_ctvs-add2          = lv_add .
*      wa_xml_ctvs-ph_no2        = lv_adm-kp2_phone.
*
*      wa_xml_ctvs-adm_dt2 = lv_adm-adm_date.
*      wa_xml_ctvs-adm_time2 = lv_adm-adm_time.
*        wa_xml_ctvs-cate2 =
*      wa_xml_ctvs-age2 = lv_adm-zage.
*      wa_xml_ctvs-sex2 = lv_adm-zgender.
*      wa_xml_ctvs-dis_date2 = lv_disch-zeffectdt.
*      wa_xml_ctvs-adm_time2 = lv_disch-zeffecttime.

      DATA: LV_COUNT TYPE I VALUE 1.
      SORT : IT_ITEM_PDF BY Item ASCENDING.
      LOOP AT IT_ITEM_PDF ASSIGNING FIELD-SYMBOL(<FS_ITEM_PDFS>).

        IF LV_COUNT LE 5.
          IF WA_XML_CTVS-REF_BY IS INITIAL.
            WA_XML_CTVS-REF_BY = <FS_ITEM_PDFS>-DOCTOR.
          ELSE.
            CONCATENATE  WA_XML_CTVS-REF_BY ','  <FS_ITEM_PDFS>-DOCTOR INTO WA_XML_CTVS-REF_BY SEPARATED BY SPACE.
          ENDIF.
          LV_COUNT = LV_COUNT + 1.
        ENDIF.

*        wa_xml_ctvs_item-ref_by       = <fs_item_pdfs>-doctor.
*        wa_xml_ctvs_item-seen_by       = <fs_item_pdfs>-doctor.
*        wa_xml_ctvs_item-ref_by2       = <fs_item_pdfs>-doctor.
*        wa_xml_ctvs_item-seen_by2       = <fs_item_pdfs>-doctor.

*        APPEND wa_xml_ctvs_item TO it_xml_ctvs_item.
*        CLEAR: wa_xml_ctvs_item.
      ENDLOOP.

*      if wa_xml_ctvs is not INITIAL.
*       MOVE-CORRESPONDING it_xml_ctvs_item to wa_xml_ctvs-
*      ENDIF.

      DATA(LO_XML_CONV2) = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
      LO_XML_CONV2 = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
      CALL TRANSFORMATION ZTRANS_IPD_DISCH_CTVS SOURCE ROOT = WA_XML_CTVS  RESULT XML LO_XML_CONV2.


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(LO_HTTP_DESTINATION) =
               CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .

          "adding headers
          DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
          LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
          (  NAME = 'Authorization' VALUE = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  NAME = 'Accept' VALUE = 'application/json' )
          (  NAME = 'token_type' VALUE = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).


          DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
          DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
          DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).


          DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
          DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).

          HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
                                ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
                                ).
          LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES>).
            LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES>-NAME I_PATH = <FS_COOKIES>-PATH I_VALUE = <FS_COOKIES>-VALUE
                                                           I_DOMAIN = <FS_COOKIES>-DOMAIN I_EXPIRES = <FS_COOKIES>-EXPIRES I_SECURE = <FS_COOKIES>-SECURE ).
          ENDLOOP.
          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).

          "set request method and execute request
          DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
          DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
          DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).

        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
          "error handling
      ENDTRY.

      SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).

      LOOP AT ITAB INTO DATA(LS_TAB).

        IF SY-TABIX EQ 1.
          SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(W_LEN) = STRLEN( LS_TAB ).
          W_LEN = W_LEN - 1.
*        subtract 1 from W_LEN.
          DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.

        ENDIF.

      ENDLOOP.
**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(LO_HTTP_DESTINATION2) =
               CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCH_CTVS' ).

          "create HTTP client by destination
          DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .

          "adding headers
          DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
          LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
          (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
          (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).


          DATA LR_DATA_SER TYPE REF TO DATA.
          LR_DATA_SER = /UI2/CL_JSON=>GENERATE(
            JSON = LV_RESPONSE2
            PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
          ).
          IF LR_DATA_SER IS BOUND.
            ASSIGN LR_DATA_SER->* TO FIELD-SYMBOL(<DATA3>).
            __JSON2ABAP(
              EXPORTING
                IR_INPUT_DATA = <DATA3>
              CHANGING
                CR_ABAP_DATA = RS_FORM_CTVS
            ).

          ENDIF.
        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
          "error handling
      ENDTRY.


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(LO_HTTP_DESTINATION3) =
               CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCH_CTVS/templates/ZIPD_DISCH_CTVS' ).

          "create HTTP client by destination
          DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .

          "adding headers
          DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
          LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
          (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
          (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  NAME = 'Accept' VALUE = 'application/json' )
          (  NAME = 'Content-Type' VALUE = 'application/json' )
           ) ).

          TRY.
              LO_WEB_HTTP_REQUEST3->SET_TEXT(
              '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
            CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).

          ENDTRY.
          DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
          "error handling
      ENDTRY.

      DATA LR_DATA4 TYPE REF TO DATA.
      LR_DATA4 = /UI2/CL_JSON=>GENERATE(
        JSON = LV_RESPONSE3
        PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
      ).
      IF LR_DATA4 IS BOUND.
        ASSIGN LR_DATA4->* TO FIELD-SYMBOL(<DATA4>).
        __JSON2ABAP(
            EXPORTING
              IR_INPUT_DATA = <DATA4>
            CHANGING
              CR_ABAP_DATA = RS_TEMPLATE_CTVS
        ).
      ENDIF.





**********************************************************************

      DATA(LS_OUTPUT) = LO_XML_CONV2->GET_OUTPUT(  ).
**********************************************************************
      TRY.
          CL_FP_ADS_UTIL=>RENDER_PDF(
            EXPORTING
              IV_LOCALE       = 'en_US'
*              iv_pq_name      = 'PRINT_QUEUE'
              IV_XML_DATA     = LS_OUTPUT
              IV_XDP_LAYOUT   = RS_TEMPLATE_CTVS-XDP_TEMPLATE
              IS_OPTIONS      = VALUE #(
                TRACE_LEVEL = 2 "Use 0 in production environment
              )
            IMPORTING
              EV_TRACE_STRING = DATA(LV_TRACE)
              EV_PDF          = DATA(LV_PDF)
          ).
*        cl_fp_ads_util=>render_pdf(
*
*          EXPORTING
*            iv_locale       = 'en_US'
**            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template-xdp_template
*            is_options      = VALUE #(
*              trace_level = 4 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdf          = DATA(lv_pdf)
*            ev_pages        = DATA(lv_pages)
*
*         ).

        CATCH CX_FP_ADS_UTIL.
          "handle exception
      ENDTRY.
      DATA LV_ITEMNO TYPE N.
      LV_ITEMNO += 1.
      <FS_CTVS_PDF>-ATTACHMENT = LV_PDF.
      <FS_CTVS_PDF>-MIMETYPE = 'APPLICATION/PDF'.

      CONCATENATE <FS_CTVS_PDF>-ADM_ID 'CTVS' LV_ITEMNO '.PDF' INTO <FS_CTVS_PDF>-FILENAME.


      MODIFY ENTITY IN LOCAL MODE ZHIMS_I_DISCH_CTVS
       UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME  )

           WITH VALUE #( ( %KEY = <FS_CTVS_PDF>-%KEY
                        %IS_DRAFT = <FS_CTVS_PDF>-%IS_DRAFT

                         ATTACHMENT = <FS_CTVS_PDF>-ATTACHMENT
                         MIMETYPE = <FS_CTVS_PDF>-MIMETYPE
                         FILENAME = <FS_CTVS_PDF>-FILENAME

                    %CONTROL = VALUE #(
                         ATTACHMENT    = IF_ABAP_BEHV=>MK-ON
                         MIMETYPE      = IF_ABAP_BEHV=>MK-ON
                         FILENAME      = IF_ABAP_BEHV=>MK-ON

                  )  ) )
       REPORTED DATA(REPORT_PDF)
       FAILED DATA(FAILED_PDF).



    ENDLOOP.
    CLEAR : LV_ITEMNO.

  ENDMETHOD.

  METHOD SYS_FIELDS_ITEM.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO DATE DATA(SYS_DATE).


    READ ENTITY  IN LOCAL MODE ZHIMS_I_DISCH_CTVS ALL FIELDS WITH
    CORRESPONDING #( KEYS )
    RESULT DATA(DISCH_CTVS)
    FAILED DATA(DISCH_CTVS_READ_FAILED).


    MODIFY ENTITY IN LOCAL MODE
    ZHIMS_I_DISCH_CTVS

   UPDATE
   FIELDS ( DDATE DTIME ) WITH
     VALUE #( FOR CTVS IN DISCH_CTVS (

                   %KEY = CTVS-%KEY
                   %IS_DRAFT = CTVS-%IS_DRAFT
*                   paitentid = ctvs-paitentid
                   DDATE = SYS_DATE
                   DTIME = SYSTIME_LOCAL
                %CONTROL = VALUE #(

                   DDATE    = IF_ABAP_BEHV=>MK-ON
                   DTIME    = IF_ABAP_BEHV=>MK-ON
                  ) ) ).

  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.

    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDDISCVT'
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF REQUESTED_AUTHORIZATIONS-%CREATE = IF_ABAP_BEHV=>MK-ON.
      IF LS_AUTH-CREATEFLAG = ABAP_TRUE.
        RESULT-%CREATE =  IF_ABAP_BEHV=>AUTH-ALLOWED.
      ELSE.
        RESULT-%CREATE =  IF_ABAP_BEHV=>AUTH-UNAUTHORIZED .
      ENDIF.
    ENDIF.
*    IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
    IF REQUESTED_AUTHORIZATIONS-%DELETE = IF_ABAP_BEHV=>MK-ON.
      IF LS_AUTH-DELETEFLAG = ABAP_TRUE.
        RESULT-%DELETE =  IF_ABAP_BEHV=>AUTH-ALLOWED.
      ELSE.
        RESULT-%DELETE =  IF_ABAP_BEHV=>AUTH-UNAUTHORIZED .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD MANDATORY_FIELD.

    DATA PERMISSION_REQUEST TYPE STRUCTURE FOR PERMISSIONS REQUEST ZHIMS_I_DISCH_CTVS.
    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_DISCH_CTVS.
    DATA(DESCRIPTION_PERMISSION_REQUEST) = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA_REF( REF #( PERMISSION_REQUEST-%FIELD ) ) ).
    DATA(COMPONENTS_PERMISSION_REQUEST) = DESCRIPTION_PERMISSION_REQUEST->GET_COMPONENTS(  ).

    LOOP AT COMPONENTS_PERMISSION_REQUEST INTO DATA(COMPONENT_PERMISSION_REQUEST).
      PERMISSION_REQUEST-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF ZHIMS_I_DISCH_CTVS IN LOCAL MODE
    ENTITY ZHIMS_I_DISCH_CTVS
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    LOOP AT ENTITIES INTO DATA(ENTITY).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY ZHIMS_I_DISCH_CTVS
                FROM VALUE #( ( %KEY = ENTITY-%KEY  ) )
                REQUEST PERMISSION_REQUEST
                RESULT DATA(PERMISSION_RESULT)
                FAILED DATA(FAILED_PERMISSION_RESULT)
                REPORTED DATA(REPORTED_PERMISSION_RESULT).

      LOOP AT COMPONENTS_PERMISSION_REQUEST INTO COMPONENT_PERMISSION_REQUEST.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( PERMISSION_RESULT-INSTANCES[ KEY ENTITY %KEY = ENTITY-%KEY  ]-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY OR
             PERMISSION_RESULT-GLOBAL-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>FC-F-MANDATORY ) AND
             ENTITY-(COMPONENT_PERMISSION_REQUEST-NAME) IS INITIAL.

          APPEND VALUE #( %TKY = ENTITY-%TKY ) TO FAILED-ZHIMS_I_DISCH_CTVS.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR REPORTED_PATIENT.
          REPORTED_PATIENT-%TKY = ENTITY-%TKY.
          REPORTED_PATIENT-%ELEMENT-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
          DATA(ERROR_NAME) = CONV SXCO_AD_OBJECT_NAME(  COMPONENT_PERMISSION_REQUEST-NAME ).
          DATA(ERROR_LABLE) = CONV STRING( '' ).
          TRY.
              ERROR_LABLE = XCO_CP_ABAP_REPOSITORY=>OBJECT->DTEL->FOR( |{ COMPONENT_PERMISSION_REQUEST-NAME }| )->CONTENT( )->GET_HEADING_FIELD_LABEL(  )-TEXT.
            CATCH CX_ROOT.
              ERROR_LABLE = ERROR_NAME.
          ENDTRY.
          REPORTED_PATIENT-%MSG = NEW_MESSAGE_WITH_TEXT(
            SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
            TEXT     = |Mandatory field { ERROR_LABLE } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_DISCH_CTVS.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
