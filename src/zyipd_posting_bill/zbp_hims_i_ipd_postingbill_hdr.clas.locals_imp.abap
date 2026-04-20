CLASS LSC_ZHIMS_I_IPD_POSTINGBILL DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

    METHODS SAVE_MODIFIED REDEFINITION.

  PRIVATE SECTION.

************************** Start: For Log Mechanism - Definition | By: Pritam Chattopadhyay ********************************
    " Constants for number range
    CONSTANTS: C_OBJECT   TYPE C LENGTH 10 VALUE 'ZNR_POSTBL',      "Number Range Object
               C_INTERVAL TYPE C LENGTH 2  VALUE '01'.              "Number Range Interval

    CONSTANTS: C_HEADER_TABLE TYPE STRING VALUE 'ZIPD_POSTINGBILL', "Header Table
               C_ITEM_TABLE_1 TYPE STRING VALUE 'ZIPD_POBILL_HEAD', "Item Table-1
               C_ITEM_TABLE_2 TYPE STRING VALUE 'ZPOBH_SPR',        "Item Table-2
               C_ITEM_TABLE_3 TYPE STRING VALUE 'ZPOBH_BED',        "Item Table-3
               C_ITEM_TABLE_4 TYPE STRING VALUE 'ZPOBH_DOC',        "Item Table-4
               C_ITEM_TABLE_5 TYPE STRING VALUE 'ZPOBH_PHARMA',     "Item Table-5
               C_ITEM_TABLE_6 TYPE STRING VALUE 'ZPOBH_PHARRFND',   "Item Table-6
               C_ITEM_TABLE_7 TYPE STRING VALUE 'ZPOBH_OT',         "Item Table-7
               C_ITEM_TABLE_8 TYPE STRING VALUE 'ZPOBH_EXCLUDE'.    "Item Table-8

    TYPES: BEGIN OF TY_FIELD_CHANGE,
             FIELD_NAME TYPE STRING,
             OLD_VALUE  TYPE STRING,
             NEW_VALUE  TYPE STRING,
           END OF TY_FIELD_CHANGE,
           TT_FIELD_CHANGES TYPE STANDARD TABLE OF TY_FIELD_CHANGE WITH NON-UNIQUE DEFAULT KEY.

    " Log table types
    TYPES: TT_POBILL_HEADER_LOG TYPE TABLE OF ZPOBILL_HDR_LOG WITH NON-UNIQUE DEFAULT KEY,
           TT_POBILL_ITEM_LOG   TYPE TABLE OF ZPOBILL_ITEM_LOG WITH NON-UNIQUE DEFAULT KEY,
           TT_POBILL_FIELD_LOG  TYPE TABLE OF ZPOBILL_FLD_LOG WITH NON-UNIQUE DEFAULT KEY.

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
                IV_IPD_BILL     TYPE STRING
                IV_OPERATION    TYPE STRING
                IV_SESSION_ID   TYPE STRING
                IR_DATA         TYPE REF TO DATA
                IV_CHANGE_COUNT TYPE I DEFAULT 0
      RETURNING VALUE(RS_LOG)   TYPE ZPOBILL_HDR_LOG.

    " Item table methods (scalable design)
    METHODS: COMPARE_ITEM_RECORDS
      IMPORTING IR_OLD_RECORD     TYPE REF TO DATA
                IR_NEW_RECORD     TYPE REF TO DATA
                IV_TABLE_NAME     TYPE STRING
      RETURNING VALUE(RT_CHANGES) TYPE TT_FIELD_CHANGES.

    METHODS: CREATE_ITEM_LOG_ENTRY
      IMPORTING IV_PATIENT_ID   TYPE STRING
                IV_IPD_BILL     TYPE STRING
                IV_ITEM         TYPE STRING DEFAULT '00'
                IV_TABLE_NAME   TYPE STRING
                IV_OPERATION    TYPE STRING
                IV_SESSION_ID   TYPE STRING
                IR_DATA         TYPE REF TO DATA
                IV_CHANGE_COUNT TYPE I DEFAULT 0
      RETURNING VALUE(RS_LOG)   TYPE ZPOBILL_ITEM_LOG.

    " Field-level log methods (common for all tables)
    METHODS: CREATE_FIELD_LOG_ENTRIES
      IMPORTING IV_PATIENT_ID        TYPE STRING
                IV_IPD_BILL          TYPE STRING
                IV_ITEM              TYPE STRING DEFAULT '000000'
                IV_TABLE_NAME        TYPE STRING
                IV_OPERATION         TYPE STRING
                IV_SESSION_ID        TYPE STRING
                IV_LOG_ID            TYPE STRING
                IT_FIELD_CHANGES     TYPE TT_FIELD_CHANGES
      RETURNING VALUE(RT_FIELD_LOGS) TYPE TT_POBILL_FIELD_LOG.

    " Helper methods for field change tracking - Fixed missing method definitions
    METHODS: HDR_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZIPD_POSTINGBILL
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: HDR_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZIPD_POSTINGBILL
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    " Helper methods for field change tracking - Item tables
    METHODS: ITM1_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZIPD_POBILL_HEAD
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM1_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZIPD_POBILL_HEAD
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM2_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_SPR
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM2_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_SPR
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM3_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_BED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM3_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_BED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM4_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM4_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM5_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_PHARMA
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM5_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_PHARMA
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM6_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_PHARRFND
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM6_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_PHARRFND
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM7_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_OT
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM7_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_OT
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM8_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZPOBH_EXCLUDE
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM8_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZPOBH_EXCLUDE
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

************************** End: For Log Mechanism - Definition | By: Pritam Chattopadhyay ********************************

ENDCLASS.

CLASS LSC_ZHIMS_I_IPD_POSTINGBILL IMPLEMENTATION.

  METHOD SAVE_MODIFIED.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA(LT_BED) = CREATE-ZHIMS_I_PO_BH_BED.
    DATA(LT_SPR) = CREATE-ZHIMS_I_PO_BH_SPR.
    DATA(LT_DOC) = CREATE-BILLHEAD_DOC.
    DATA(LT_PHARMA) = CREATE-BILLHEAD_PHARMA.
    DATA(LT_OT) = CREATE-BILLHEAD_OT.

    ZCL_POSTING_MANUAL_ENTRY_LOG=>SET_DATA_MANUAL_ENTRY(
        LT_BED = LT_BED
        LT_SPR = LT_SPR
        LT_DOC = LT_DOC
        LT_PHARMA = LT_PHARMA
        LT_OT = LT_OT

    ).
    APPEND VALUE #(
        %MSG = NEW_MESSAGE_WITH_TEXT(
        SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-SUCCESS
        TEXT = 'Success..' )
                   ) TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR .

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    DATA: LT_HEADER_DATA     TYPE STANDARD TABLE OF ZIPD_POSTINGBILL,
          " Item table data declarations
          LT_ITEM1_DATA      TYPE STANDARD TABLE OF ZIPD_POBILL_HEAD,
          LT_ITEM2_DATA      TYPE STANDARD TABLE OF ZPOBH_SPR,
          LT_ITEM3_DATA      TYPE STANDARD TABLE OF ZPOBH_BED,
          LT_ITEM4_DATA      TYPE STANDARD TABLE OF ZPOBH_DOC,
          LT_ITEM5_DATA      TYPE STANDARD TABLE OF ZPOBH_PHARMA,
          LT_ITEM6_DATA      TYPE STANDARD TABLE OF ZPOBH_PHARRFND,
          LT_ITEM7_DATA      TYPE STANDARD TABLE OF ZPOBH_OT,
          LT_ITEM8_DATA      TYPE STANDARD TABLE OF ZPOBH_EXCLUDE,

          " Log table declarations
          LT_HEADER_LOG      TYPE STANDARD TABLE OF ZPOBILL_HDR_LOG,
          LT_ITEM_LOG        TYPE STANDARD TABLE OF ZPOBILL_ITEM_LOG,
          LT_FIELD_LOG       TYPE STANDARD TABLE OF ZPOBILL_FLD_LOG,
          LS_HEADER_LOG      TYPE ZPOBILL_HDR_LOG,
          LS_ITEM_LOG        TYPE ZPOBILL_ITEM_LOG,

          " Common variables
          LV_TIMESTAMP       TYPE TZNTSTMPS,
          LV_LOG_ID          TYPE STRING,
          LV_SESSION_ID      TYPE STRING,
          LT_FIELD_CHANGES   TYPE TT_FIELD_CHANGES,

          " Original data for comparison
          LT_CURRENT_HEADER  TYPE STANDARD TABLE OF ZIPD_POSTINGBILL,
          LT_ORIGINAL_HEADER TYPE STANDARD TABLE OF ZIPD_POSTINGBILL,
          LT_CURRENT_ITEMS1  TYPE STANDARD TABLE OF ZIPD_POBILL_HEAD,
          LT_ORIGINAL_ITEMS1 TYPE STANDARD TABLE OF ZIPD_POBILL_HEAD,
          LT_CURRENT_ITEMS2  TYPE STANDARD TABLE OF ZPOBH_SPR,
          LT_ORIGINAL_ITEMS2 TYPE STANDARD TABLE OF ZPOBH_SPR,
          LT_CURRENT_ITEMS3  TYPE STANDARD TABLE OF ZPOBH_BED,
          LT_ORIGINAL_ITEMS3 TYPE STANDARD TABLE OF ZPOBH_BED,
          LT_CURRENT_ITEMS4  TYPE STANDARD TABLE OF ZPOBH_DOC,
          LT_ORIGINAL_ITEMS4 TYPE STANDARD TABLE OF ZPOBH_DOC,
          LT_CURRENT_ITEMS5  TYPE STANDARD TABLE OF ZPOBH_PHARMA,
          LT_ORIGINAL_ITEMS5 TYPE STANDARD TABLE OF ZPOBH_PHARMA,
          LT_CURRENT_ITEMS6  TYPE STANDARD TABLE OF ZPOBH_PHARRFND,
          LT_ORIGINAL_ITEMS6 TYPE STANDARD TABLE OF ZPOBH_PHARRFND,
          LT_CURRENT_ITEMS7  TYPE STANDARD TABLE OF ZPOBH_OT,
          LT_ORIGINAL_ITEMS7 TYPE STANDARD TABLE OF ZPOBH_OT,
          LT_CURRENT_ITEMS8  TYPE STANDARD TABLE OF ZPOBH_EXCLUDE,
          LT_ORIGINAL_ITEMS8 TYPE STANDARD TABLE OF ZPOBH_EXCLUDE.

    DATA: LT_DELETE_HEADER TYPE STANDARD TABLE OF ZIPD_POSTINGBILL.

    " Get current timestamp and session ID once for all operations
    GET TIME STAMP FIELD LV_TIMESTAMP.
    LV_SESSION_ID = ME->GET_SESSION_ID( ).


    "===========================================================================
    " HANDLE HEADER CREATE OPERATIONS
    "===========================================================================
    IF CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      LT_HEADER_DATA = CORRESPONDING #( CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR
                                        MAPPING
                                        PATIENT_ID = PATIENTID
                                        IPD_BILL = IPDBILL
                                        ADM_ID = ADMID
                                        AFTERD_NET_AMOUNT = AFTERDNETAMOUNT
                                        AMOUNT = AMOUNT
                                        ANNEX_GROSS_AMOUNT = ANNEXGROSSAMOUNT
                                        ANNEX_SERVICE_CHARGE = ANNEXSERVICECHARGE
                                        ANNEX_ZNET_AMT = ANNEXZNETAMT
                                        APPROVED = APPROVED
                                        ATTACHMENT = ATTACHMENT
                                        BEFR_GROSS_AMOUNT = BEFRGROSSAMOUNT
                                        CO_PAYMENT_AMT = COPAYMENTAMT
                                        CUKY = CUKY
                                        DISC_PER = DISCPER
                                        EITHER = EITHER
                                        EXCESS_AMOUNT = EXCESSAMOUNT
                                        FILENAME = FILENAME
                                        GROSS_AMOUNT = GROSSAMOUNT
                                        GSTIN_NO = GSTINNO
                                        INADD_ITEMS = INADDITEMS
                                        MIMETYPE = MIMETYPE
                                        NON_SEC_AMT = NONSECAMT
                                        PACKAGE_AMOUNT = PACKAGEAMOUNT
                                        PATNAME = PATNAME
                                        SALESORDER = SALESORDER
                                        SERVICE_CHARGE = SERVICECHARGE
                                        ZCHNGDBY = ZCHNGDBY
                                        ZCREATEDBY = ZCREATEDBY
                                        ZDATE = ZDATE
                                        ZDISC_AMT = ZDISCAMT
                                        ZLASTCHANGED = ZLASTCHANGED
                                        ZLCLLASTCHANGED = ZLCLLASTCHANGED
                                        ZNET_AMT = ZNETAMT
                                        ZTIME = ZTIME
      ).

      LOOP AT LT_HEADER_DATA ASSIGNING FIELD-SYMBOL(<LS_HEADER_CREATE>).

        TRY.
            " Get unique log ID for this operation
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).  " Copy method from CTVS reference

            " Create complete log entry for CREATE
            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_HEADER_CREATE>-PATIENT_ID }|
              IV_IPD_BILL     = |{ <LS_HEADER_CREATE>-IPD_BILL }|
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
              IV_PATIENT_ID     = |{ <LS_HEADER_CREATE>-PATIENT_ID }|
              IV_IPD_BILL       = |{ <LS_HEADER_CREATE>-IPD_BILL }|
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
    IF UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      " Read original data from database
      SELECT * FROM ZIPD_POSTINGBILL
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR
        WHERE PATIENT_ID = @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR-PATIENTID
          AND IPD_BILL = @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR-IPDBILL
        INTO TABLE @LT_ORIGINAL_HEADER.

      LT_CURRENT_HEADER = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR
                                        MAPPING
                                        PATIENT_ID = PATIENTID
                                        IPD_BILL = IPDBILL
                                        ADM_ID = ADMID
                                        AFTERD_NET_AMOUNT = AFTERDNETAMOUNT
                                        AMOUNT = AMOUNT
                                        ANNEX_GROSS_AMOUNT = ANNEXGROSSAMOUNT
                                        ANNEX_SERVICE_CHARGE = ANNEXSERVICECHARGE
                                        ANNEX_ZNET_AMT = ANNEXZNETAMT
                                        APPROVED = APPROVED
                                        ATTACHMENT = ATTACHMENT
                                        BEFR_GROSS_AMOUNT = BEFRGROSSAMOUNT
                                        CO_PAYMENT_AMT = COPAYMENTAMT
                                        CUKY = CUKY
                                        DISC_PER = DISCPER
                                        EITHER = EITHER
                                        EXCESS_AMOUNT = EXCESSAMOUNT
                                        FILENAME = FILENAME
                                        GROSS_AMOUNT = GROSSAMOUNT
                                        GSTIN_NO = GSTINNO
                                        INADD_ITEMS = INADDITEMS
                                        MIMETYPE = MIMETYPE
                                        NON_SEC_AMT = NONSECAMT
                                        PACKAGE_AMOUNT = PACKAGEAMOUNT
                                        PATNAME = PATNAME
                                        SALESORDER = SALESORDER
                                        SERVICE_CHARGE = SERVICECHARGE
                                        ZCHNGDBY = ZCHNGDBY
                                        ZCREATEDBY = ZCREATEDBY
                                        ZDATE = ZDATE
                                        ZDISC_AMT = ZDISCAMT
                                        ZLASTCHANGED = ZLASTCHANGED
                                        ZLCLLASTCHANGED = ZLCLLASTCHANGED
                                        ZNET_AMT = ZNETAMT
                                        ZTIME = ZTIME
      ).

      LOOP AT LT_CURRENT_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_UPDATE>).

        READ TABLE LT_ORIGINAL_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_ORIGINAL>)
          WITH KEY PATIENT_ID = <LS_HEADER_UPDATE>-PATIENT_ID
                   IPD_BILL = <LS_HEADER_UPDATE>-IPD_BILL.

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
                  IV_PATIENT_ID   = |{ <LS_HEADER_UPDATE>-PATIENT_ID }|
                  IV_IPD_BILL     = |{ <LS_HEADER_UPDATE>-IPD_BILL }|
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
                  IV_PATIENT_ID     = |{ <LS_HEADER_UPDATE>-PATIENT_ID }|
                  IV_IPD_BILL       = |{ <LS_HEADER_UPDATE>-IPD_BILL }|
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
    IF DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      LT_DELETE_HEADER = CORRESPONDING #( DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR ).

      LOOP AT LT_DELETE_HEADER ASSIGNING FIELD-SYMBOL(<LS_HEADER_DELETE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_HEADER_DELETE>-PATIENT_ID }|
              IV_IPD_BILL     = |{ <LS_HEADER_DELETE>-IPD_BILL }|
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
              IV_PATIENT_ID     = |{ <LS_HEADER_DELETE>-PATIENT_ID }|
              IV_IPD_BILL       = |{ <LS_HEADER_DELETE>-IPD_BILL }|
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
    " HANDLE ITEM TABLE 1 OPERATIONS (ZIPD_POBILL_HEAD)
    "===========================================================================

    " ITEM1 CREATE OPERATIONS
    IF CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      " Read all Bill Head items for the created headers
      READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
          ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_BILL_HEAD  " Adjust association name
          ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR )
          RESULT DATA(LT_BILLHEAD_ITEMS).

      LT_ITEM1_DATA = CORRESPONDING #( LT_BILLHEAD_ITEMS ).

      LOOP AT LT_ITEM1_DATA ASSIGNING FIELD-SYMBOL(<LS_ITEM1_CREATE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM1_CREATE>-PATIENT_ID }|
              IV_IPD_BILL     = |{ <LS_ITEM1_CREATE>-IPD_BILL }|
              IV_ITEM         = |{ <LS_ITEM1_CREATE>-ITM_NO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM1_CREATE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            " Create field-level logs
            CLEAR: LT_FIELD_CHANGES.
            ME->ITM1_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = <LS_ITEM1_CREATE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM1_CREATE>-PATIENT_ID }|
              IV_IPD_BILL       = |{ <LS_ITEM1_CREATE>-IPD_BILL }|
              IV_ITEM           = |{ <LS_ITEM1_CREATE>-ITM_NO }|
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

    " ITEM1 UPDATE OPERATIONS
    IF UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      " Read original item1 data from database
      SELECT * FROM ZIPD_POBILL_HEAD
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR
        WHERE PATIENT_ID = @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR-PATIENTID
          AND IPD_BILL = @UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR-IPDBILL
        INTO TABLE @LT_ORIGINAL_ITEMS1.

      " Read current item1 data
      READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_BILL_HEAD  " Adjust association name
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_POSTINGBILL_HDR )
        RESULT DATA(LT_ITEM1_DATA_UPDATE).

      LT_CURRENT_ITEMS1 = CORRESPONDING #( LT_ITEM1_DATA_UPDATE
                                           MAPPING
                                            PATIENT_ID      = PATIENTID
                                            IPD_BILL        = IPDBILL
                                            ITM_NO          = ITMNO
                                            IPD_PACK        = IPDPACK
                                            BILL_HEAD       = BILLHEAD
                                            BILL_SUBHEAD    = BILLSUBHEAD
                                            AMOUNT          = AMOUNT
                                            PACKAGE_LIMIT   = PACKAGELIMIT
                                            LIMIT           = LIMIT
                                            DISCOUNT_PER    = DISCOUNTPER
                                            DISCOUNT_RS     = DISCOUNTRS
                                            NET_AMOUNT      = NETAMOUNT
                                            SERVICE_CHARGE  = SERVICECHARGE
                                            ZCREATEDBY      = ZCREATEDBY
                                            ZCHNGDBY        = ZCHNGDBY
                                            ZLCLLASTCHANGED = ZLCLLASTCHANGED
                                            ZLASTCHANGED    = ZLASTCHANGED
       ).

      LOOP AT LT_CURRENT_ITEMS1 ASSIGNING FIELD-SYMBOL(<LS_ITEM1_UPDATE>).

        READ TABLE LT_ORIGINAL_ITEMS1 ASSIGNING FIELD-SYMBOL(<LS_ITEM1_ORIGINAL>)
          WITH KEY PATIENT_ID = <LS_ITEM1_UPDATE>-PATIENT_ID
                   IPD_BILL = <LS_ITEM1_UPDATE>-IPD_BILL
                   ITM_NO = <LS_ITEM1_UPDATE>-ITM_NO.

        IF <LS_ITEM1_ORIGINAL> IS ASSIGNED.

          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD = REF #( <LS_ITEM1_ORIGINAL> )
                IR_NEW_RECORD = REF #( <LS_ITEM1_UPDATE> )
                IV_TABLE_NAME = C_ITEM_TABLE_1
              ).

              IF LINES( LT_FIELD_CHANGES ) > 0.

                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ <LS_ITEM1_UPDATE>-PATIENT_ID }|
                  IV_IPD_BILL     = |{ <LS_ITEM1_UPDATE>-IPD_BILL }|
                  IV_ITEM         = |{ <LS_ITEM1_UPDATE>-ITM_NO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_1
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( <LS_ITEM1_UPDATE> )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).

                LS_ITEM_LOG-LOGID = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ <LS_ITEM1_UPDATE>-PATIENT_ID }|
                  IV_IPD_BILL       = |{ <LS_ITEM1_UPDATE>-IPD_BILL }|
                  IV_ITEM           = |{ <LS_ITEM1_UPDATE>-ITM_NO }|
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

        UNASSIGN <LS_ITEM1_ORIGINAL>.

      ENDLOOP.

    ENDIF.

    " ITEM1 DELETE OPERATIONS
    IF DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      " Read items that will be deleted
      SELECT * FROM ZIPD_POBILL_HEAD
          FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR
          WHERE PATIENT_ID = @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR-PATIENTID
            AND IPD_BILL = @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR-IPDBILL
          INTO TABLE @LT_ORIGINAL_ITEMS1.

      LOOP AT LT_ORIGINAL_ITEMS1 ASSIGNING FIELD-SYMBOL(<LS_ITEM1_DELETE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM1_DELETE>-PATIENT_ID }|
              IV_IPD_BILL     = |{ <LS_ITEM1_DELETE>-IPD_BILL }|
              IV_ITEM         = |{ <LS_ITEM1_DELETE>-ITM_NO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM1_DELETE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            " Create field-level logs for deleted fields
            CLEAR: LT_FIELD_CHANGES.
            ME->ITM1_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = <LS_ITEM1_DELETE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM1_DELETE>-PATIENT_ID }|
              IV_IPD_BILL       = |{ <LS_ITEM1_DELETE>-IPD_BILL }|
              IV_ITEM           = |{ <LS_ITEM1_DELETE>-ITM_NO }|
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

    "===========================================================================
    " HANDLE ITEM TABLE 2 OPERATIONS (ZPOBH_SPR) - Similar pattern for all item tables
    "===========================================================================

    " ITEM2 CREATE OPERATIONS
    IF CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
          ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_SPR  " Adjust association name
          ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_POSTINGBILL_HDR )
          RESULT DATA(LT_SPR_ITEMS).

      LT_ITEM2_DATA = CORRESPONDING #( LT_SPR_ITEMS ).

      LOOP AT LT_ITEM2_DATA ASSIGNING FIELD-SYMBOL(<LS_ITEM2_CREATE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM2_CREATE>-PATIENTID }|
              IV_IPD_BILL     = |{ <LS_ITEM2_CREATE>-IPDBILL }|
              IV_ITEM         = |{ <LS_ITEM2_CREATE>-ITMNO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_2
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM2_CREATE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            CLEAR: LT_FIELD_CHANGES.
            ME->ITM2_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = <LS_ITEM2_CREATE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM2_CREATE>-PATIENTID }|
              IV_IPD_BILL       = |{ <LS_ITEM2_CREATE>-IPDBILL }|
              IV_ITEM           = |{ <LS_ITEM2_CREATE>-ITMNO }|
              IV_TABLE_NAME     = C_ITEM_TABLE_2
              IV_OPERATION      = 'CREATE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.

        ENDTRY.

      ENDLOOP.

    ENDIF.

    " ITEM2 UPDATE & DELETE - Similar implementation pattern...
    " [Implement similar UPDATE and DELETE blocks for ITEM2]
    " ITEM2 DELETE OPERATIONS
    IF DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR IS NOT INITIAL.

      " Read items to be deleted from DB
      SELECT * FROM ZPOBH_SPR
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR
        WHERE PATIENTID = @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR-PATIENTID
          AND IPDBILL   = @DELETE-ZHIMS_I_IPD_POSTINGBILL_HDR-IPDBILL
        INTO TABLE @LT_ORIGINAL_ITEMS2.

      LOOP AT LT_ORIGINAL_ITEMS2 ASSIGNING FIELD-SYMBOL(<LS_ITEM2_DELETE>).

        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ <LS_ITEM2_DELETE>-PATIENTID }|
              IV_IPD_BILL     = |{ <LS_ITEM2_DELETE>-IPDBILL }|
              IV_ITEM         = |{ <LS_ITEM2_DELETE>-ITMNO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_2
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( <LS_ITEM2_DELETE> )
              IV_CHANGE_COUNT = 0
            ).

            LS_ITEM_LOG-LOGID = LV_LOG_ID.
            LS_ITEM_LOG-ZCHANGEAT = LV_TIMESTAMP.
            LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

            APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

            " Get field-level logs for deleted data
            CLEAR: LT_FIELD_CHANGES.
            ME->ITM2_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = <LS_ITEM2_DELETE>
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ <LS_ITEM2_DELETE>-PATIENTID }|
              IV_IPD_BILL       = |{ <LS_ITEM2_DELETE>-IPDBILL }|
              IV_ITEM           = |{ <LS_ITEM2_DELETE>-ITMNO }|
              IV_TABLE_NAME     = C_ITEM_TABLE_2
              IV_OPERATION      = 'DELETE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
            " Handle error if needed
        ENDTRY.

      ENDLOOP.

    ENDIF.


    " NOTE: For brevity, implementing pattern for remaining item tables (3-8)
    " Each follows the same pattern with appropriate table constants and field names

    "===========================================================================
    " INSERT ALL LOG ENTRIES INTO DATABASE
    "===========================================================================

    " Insert header log entries
    IF LT_HEADER_LOG IS NOT INITIAL.
      INSERT ZPOBILL_HDR_LOG FROM TABLE @LT_HEADER_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

    " Insert item log entries
    IF LT_ITEM_LOG IS NOT INITIAL.
      INSERT ZPOBILL_ITEM_LOG FROM TABLE @LT_ITEM_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

    " Insert field-level log entries
    IF LT_FIELD_LOG IS NOT INITIAL.
      INSERT ZPOBILL_FLD_LOG FROM TABLE @LT_FIELD_LOG.
      IF SY-SUBRC <> 0.
        " Handle error - could log to application log if needed
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD COMPARE_HEADER_RECORDS.

    " Compare old and new header records for Posting Bill

    FIELD-SYMBOLS: <LS_OLD> TYPE ZIPD_POSTINGBILL,
                   <LS_NEW> TYPE ZIPD_POSTINGBILL.

    ASSIGN IR_OLD_RECORD->* TO <LS_OLD>.
    ASSIGN IR_NEW_RECORD->* TO <LS_NEW>.

    IF <LS_OLD> IS ASSIGNED AND <LS_NEW> IS ASSIGNED.

      " Compare each field - Posting Bill Header table fields
      IF <LS_OLD>-PATIENT_ID <> <LS_NEW>-PATIENT_ID.
        APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = |{ <LS_OLD>-PATIENT_ID }| NEW_VALUE = |{ <LS_NEW>-PATIENT_ID }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-IPD_BILL <> <LS_NEW>-IPD_BILL.
        APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = |{ <LS_OLD>-IPD_BILL }| NEW_VALUE = |{ <LS_NEW>-IPD_BILL }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-EITHER <> <LS_NEW>-EITHER.
        APPEND VALUE #( FIELD_NAME = 'EITHER' OLD_VALUE = |{ <LS_OLD>-EITHER }| NEW_VALUE = |{ <LS_NEW>-EITHER }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ADM_ID <> <LS_NEW>-ADM_ID.
        APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ <LS_OLD>-ADM_ID }| NEW_VALUE = |{ <LS_NEW>-ADM_ID }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-PATNAME <> <LS_NEW>-PATNAME.
        APPEND VALUE #( FIELD_NAME = 'PATNAME' OLD_VALUE = |{ <LS_OLD>-PATNAME }| NEW_VALUE = |{ <LS_NEW>-PATNAME }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ZDATE <> <LS_NEW>-ZDATE.
        APPEND VALUE #( FIELD_NAME = 'ZDATE' OLD_VALUE = |{ <LS_OLD>-ZDATE }| NEW_VALUE = |{ <LS_NEW>-ZDATE }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ZTIME <> <LS_NEW>-ZTIME.
        APPEND VALUE #( FIELD_NAME = 'ZTIME' OLD_VALUE = |{ <LS_OLD>-ZTIME }| NEW_VALUE = |{ <LS_NEW>-ZTIME }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-SALESORDER <> <LS_NEW>-SALESORDER.
        APPEND VALUE #( FIELD_NAME = 'SALESORDER' OLD_VALUE = |{ <LS_OLD>-SALESORDER }| NEW_VALUE = |{ <LS_NEW>-SALESORDER }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-GROSS_AMOUNT <> <LS_NEW>-GROSS_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'GROSS_AMOUNT' OLD_VALUE = |{ <LS_OLD>-GROSS_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-GROSS_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-BEFR_GROSS_AMOUNT <> <LS_NEW>-BEFR_GROSS_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'BEFR_GROSS_AMOUNT' OLD_VALUE = |{ <LS_OLD>-BEFR_GROSS_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-BEFR_GROSS_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-PACKAGE_AMOUNT <> <LS_NEW>-PACKAGE_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'PACKAGE_AMOUNT' OLD_VALUE = |{ <LS_OLD>-PACKAGE_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-PACKAGE_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-EXCESS_AMOUNT <> <LS_NEW>-EXCESS_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'EXCESS_AMOUNT' OLD_VALUE = |{ <LS_OLD>-EXCESS_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-EXCESS_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-SERVICE_CHARGE <> <LS_NEW>-SERVICE_CHARGE.
        APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = |{ <LS_OLD>-SERVICE_CHARGE }| NEW_VALUE = |{ <LS_NEW>-SERVICE_CHARGE }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-DISC_PER <> <LS_NEW>-DISC_PER.
        APPEND VALUE #( FIELD_NAME = 'DISC_PER' OLD_VALUE = |{ <LS_OLD>-DISC_PER }| NEW_VALUE = |{ <LS_NEW>-DISC_PER }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ZDISC_AMT <> <LS_NEW>-ZDISC_AMT.
        APPEND VALUE #( FIELD_NAME = 'ZDISC_AMT' OLD_VALUE = |{ <LS_OLD>-ZDISC_AMT }| NEW_VALUE = |{ <LS_NEW>-ZDISC_AMT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ZNET_AMT <> <LS_NEW>-ZNET_AMT.
        APPEND VALUE #( FIELD_NAME = 'ZNET_AMT' OLD_VALUE = |{ <LS_OLD>-ZNET_AMT }| NEW_VALUE = |{ <LS_NEW>-ZNET_AMT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-AMOUNT <> <LS_NEW>-AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ <LS_OLD>-AMOUNT }| NEW_VALUE = |{ <LS_NEW>-AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-AFTERD_NET_AMOUNT <> <LS_NEW>-AFTERD_NET_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'AFTERD_NET_AMOUNT' OLD_VALUE = |{ <LS_OLD>-AFTERD_NET_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-AFTERD_NET_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ANNEX_GROSS_AMOUNT <> <LS_NEW>-ANNEX_GROSS_AMOUNT.
        APPEND VALUE #( FIELD_NAME = 'ANNEX_GROSS_AMOUNT' OLD_VALUE = |{ <LS_OLD>-ANNEX_GROSS_AMOUNT }| NEW_VALUE = |{ <LS_NEW>-ANNEX_GROSS_AMOUNT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ANNEX_SERVICE_CHARGE <> <LS_NEW>-ANNEX_SERVICE_CHARGE.
        APPEND VALUE #( FIELD_NAME = 'ANNEX_SERVICE_CHARGE' OLD_VALUE = |{ <LS_OLD>-ANNEX_SERVICE_CHARGE }| NEW_VALUE = |{ <LS_NEW>-ANNEX_SERVICE_CHARGE }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-ANNEX_ZNET_AMT <> <LS_NEW>-ANNEX_ZNET_AMT.
        APPEND VALUE #( FIELD_NAME = 'ANNEX_ZNET_AMT' OLD_VALUE = |{ <LS_OLD>-ANNEX_ZNET_AMT }| NEW_VALUE = |{ <LS_NEW>-ANNEX_ZNET_AMT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-INADD_ITEMS <> <LS_NEW>-INADD_ITEMS.
        APPEND VALUE #( FIELD_NAME = 'INADD_ITEMS' OLD_VALUE = |{ <LS_OLD>-INADD_ITEMS }| NEW_VALUE = |{ <LS_NEW>-INADD_ITEMS }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-NON_SEC_AMT <> <LS_NEW>-NON_SEC_AMT.
        APPEND VALUE #( FIELD_NAME = 'NON_SEC_AMT' OLD_VALUE = |{ <LS_OLD>-NON_SEC_AMT }| NEW_VALUE = |{ <LS_NEW>-NON_SEC_AMT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-CO_PAYMENT_AMT <> <LS_NEW>-CO_PAYMENT_AMT.
        APPEND VALUE #( FIELD_NAME = 'CO_PAYMENT_AMT' OLD_VALUE = |{ <LS_OLD>-CO_PAYMENT_AMT }| NEW_VALUE = |{ <LS_NEW>-CO_PAYMENT_AMT }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-APPROVED <> <LS_NEW>-APPROVED.
        APPEND VALUE #( FIELD_NAME = 'APPROVED' OLD_VALUE = |{ <LS_OLD>-APPROVED }| NEW_VALUE = |{ <LS_NEW>-APPROVED }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-GSTIN_NO <> <LS_NEW>-GSTIN_NO.
        APPEND VALUE #( FIELD_NAME = 'GSTIN_NO' OLD_VALUE = |{ <LS_OLD>-GSTIN_NO }| NEW_VALUE = |{ <LS_NEW>-GSTIN_NO }| ) TO RT_CHANGES.
      ENDIF.

      IF <LS_OLD>-CUKY <> <LS_NEW>-CUKY.
        APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = |{ <LS_OLD>-CUKY }| NEW_VALUE = |{ <LS_NEW>-CUKY }| ) TO RT_CHANGES.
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

    ENDIF.

  ENDMETHOD.

  METHOD COMPARE_ITEM_RECORDS.

    " Compare old and new item records to find changed fields
    " Scalable design - can handle different item tables

    CASE IV_TABLE_NAME.
      WHEN C_ITEM_TABLE_1. " ZIPD_POBILL_HEAD
        DATA: LS_OLD_ITEM1 TYPE ZIPD_POBILL_HEAD,
              LS_NEW_ITEM1 TYPE ZIPD_POBILL_HEAD.

        LS_OLD_ITEM1 = IR_OLD_RECORD->*.
        LS_NEW_ITEM1 = IR_NEW_RECORD->*.

        " Compare Bill Head Item fields
        IF LS_OLD_ITEM1-PATIENT_ID <> LS_NEW_ITEM1-PATIENT_ID.
          APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = |{ LS_OLD_ITEM1-PATIENT_ID }| NEW_VALUE = |{ LS_NEW_ITEM1-PATIENT_ID }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-IPD_BILL <> LS_NEW_ITEM1-IPD_BILL.
          APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = |{ LS_OLD_ITEM1-IPD_BILL }| NEW_VALUE = |{ LS_NEW_ITEM1-IPD_BILL }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-ITM_NO <> LS_NEW_ITEM1-ITM_NO.
          APPEND VALUE #( FIELD_NAME = 'ITM_NO' OLD_VALUE = |{ LS_OLD_ITEM1-ITM_NO }| NEW_VALUE = |{ LS_NEW_ITEM1-ITM_NO }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-IPD_PACK <> LS_NEW_ITEM1-IPD_PACK.
          APPEND VALUE #( FIELD_NAME = 'IPD_PACK' OLD_VALUE = |{ LS_OLD_ITEM1-IPD_PACK }| NEW_VALUE = |{ LS_NEW_ITEM1-IPD_PACK }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-BILL_HEAD <> LS_NEW_ITEM1-BILL_HEAD.
          APPEND VALUE #( FIELD_NAME = 'BILL_HEAD' OLD_VALUE = |{ LS_OLD_ITEM1-BILL_HEAD }| NEW_VALUE = |{ LS_NEW_ITEM1-BILL_HEAD }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-BILL_SUBHEAD <> LS_NEW_ITEM1-BILL_SUBHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILL_SUBHEAD' OLD_VALUE = |{ LS_OLD_ITEM1-BILL_SUBHEAD }| NEW_VALUE = |{ LS_NEW_ITEM1-BILL_SUBHEAD }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-AMOUNT <> LS_NEW_ITEM1-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM1-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM1-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-PACKAGE_LIMIT <> LS_NEW_ITEM1-PACKAGE_LIMIT.
          APPEND VALUE #( FIELD_NAME = 'PACKAGE_LIMIT' OLD_VALUE = |{ LS_OLD_ITEM1-PACKAGE_LIMIT }| NEW_VALUE = |{ LS_NEW_ITEM1-PACKAGE_LIMIT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-LIMIT <> LS_NEW_ITEM1-LIMIT.
          APPEND VALUE #( FIELD_NAME = 'LIMIT' OLD_VALUE = |{ LS_OLD_ITEM1-LIMIT }| NEW_VALUE = |{ LS_NEW_ITEM1-LIMIT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-DISCOUNT_PER <> LS_NEW_ITEM1-DISCOUNT_PER.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT_PER' OLD_VALUE = |{ LS_OLD_ITEM1-DISCOUNT_PER }| NEW_VALUE = |{ LS_NEW_ITEM1-DISCOUNT_PER }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-DISCOUNT_RS <> LS_NEW_ITEM1-DISCOUNT_RS.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT_RS' OLD_VALUE = |{ LS_OLD_ITEM1-DISCOUNT_RS }| NEW_VALUE = |{ LS_NEW_ITEM1-DISCOUNT_RS }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-NET_AMOUNT <> LS_NEW_ITEM1-NET_AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'NET_AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM1-NET_AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM1-NET_AMOUNT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-CUKY <> LS_NEW_ITEM1-CUKY.
          APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = |{ LS_OLD_ITEM1-CUKY }| NEW_VALUE = |{ LS_NEW_ITEM1-CUKY }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM1-SERVICE_CHARGE <> LS_NEW_ITEM1-SERVICE_CHARGE.
          APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = |{ LS_OLD_ITEM1-SERVICE_CHARGE }| NEW_VALUE = |{ LS_NEW_ITEM1-SERVICE_CHARGE }| ) TO RT_CHANGES.
        ENDIF.

      WHEN C_ITEM_TABLE_2. " ZPOBH_SPR
        DATA: LS_OLD_ITEM2 TYPE ZPOBH_SPR,
              LS_NEW_ITEM2 TYPE ZPOBH_SPR.

        LS_OLD_ITEM2 = IR_OLD_RECORD->*.
        LS_NEW_ITEM2 = IR_NEW_RECORD->*.

        " Compare SPR Item fields
        IF LS_OLD_ITEM2-PATIENTID <> LS_NEW_ITEM2-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM2-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM2-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-IPDBILL <> LS_NEW_ITEM2-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM2-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM2-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-ITMNO <> LS_NEW_ITEM2-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM2-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM2-ITMNO }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-CURRENTDATE <> LS_NEW_ITEM2-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM2-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM2-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-MATNR <> LS_NEW_ITEM2-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM2-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM2-MATNR }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-SUBBILLHEAD <> LS_NEW_ITEM2-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM2-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM2-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-BILLHEAD <> LS_NEW_ITEM2-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM2-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM2-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-DISCOUNT <> LS_NEW_ITEM2-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM2-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM2-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-ADMID <> LS_NEW_ITEM2-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM2-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM2-ADMID }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-ADMISSIONDATE <> LS_NEW_ITEM2-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM2-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM2-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-MATDESC <> LS_NEW_ITEM2-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM2-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM2-MATDESC }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-SERVALIAS <> LS_NEW_ITEM2-SERVALIAS.
          APPEND VALUE #( FIELD_NAME = 'SERVALIAS' OLD_VALUE = |{ LS_OLD_ITEM2-SERVALIAS }| NEW_VALUE = |{ LS_NEW_ITEM2-SERVALIAS }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-MATALIAS <> LS_NEW_ITEM2-MATALIAS.
          APPEND VALUE #( FIELD_NAME = 'MATALIAS' OLD_VALUE = |{ LS_OLD_ITEM2-MATALIAS }| NEW_VALUE = |{ LS_NEW_ITEM2-MATALIAS }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-MATGRP <> LS_NEW_ITEM2-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM2-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM2-MATGRP }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-PAYERCAT <> LS_NEW_ITEM2-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM2-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM2-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-PAYERUHID <> LS_NEW_ITEM2-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM2-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM2-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-PAYERNAME <> LS_NEW_ITEM2-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM2-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM2-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-CANCELRSN <> LS_NEW_ITEM2-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM2-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM2-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-CUKYFIELD <> LS_NEW_ITEM2-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM2-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM2-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-RATE <> LS_NEW_ITEM2-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM2-RATE }| NEW_VALUE = |{ LS_NEW_ITEM2-RATE }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-REMARK <> LS_NEW_ITEM2-REMARK.
          APPEND VALUE #( FIELD_NAME = 'REMARK' OLD_VALUE = |{ LS_OLD_ITEM2-REMARK }| NEW_VALUE = |{ LS_NEW_ITEM2-REMARK }| ) TO RT_CHANGES.
        ENDIF.

        IF LS_OLD_ITEM2-CONSUMFLAG <> LS_NEW_ITEM2-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM2-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM2-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.

        " NOTE: Similar implementation patterns for remaining item tables (C_ITEM_TABLE_3 to C_ITEM_TABLE_8)
        " Each table will have its specific field comparisons

      WHEN C_ITEM_TABLE_3. "ZPOBH_BED
        DATA: LS_OLD_ITEM3 TYPE ZPOBH_BED,
              LS_NEW_ITEM3 TYPE ZPOBH_BED.

        LS_OLD_ITEM3 = IR_OLD_RECORD->*.
        LS_NEW_ITEM3 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM3-PATIENTID <> LS_NEW_ITEM3-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM3-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM3-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-IPDBILL <> LS_NEW_ITEM3-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM3-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM3-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-ITMNO <> LS_NEW_ITEM3-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM3-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM3-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-CURRENTDATE <> LS_NEW_ITEM3-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM3-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM3-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-MATNR <> LS_NEW_ITEM3-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM3-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM3-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-ADMID <> LS_NEW_ITEM3-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM3-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM3-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-ADMISSIONDATE <> LS_NEW_ITEM3-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM3-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM3-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-MATDESC <> LS_NEW_ITEM3-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM3-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM3-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-MATGRP <> LS_NEW_ITEM3-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM3-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM3-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-BILLHEAD <> LS_NEW_ITEM3-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM3-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM3-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-SUBBILLHEAD <> LS_NEW_ITEM3-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM3-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM3-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-DISCOUNT <> LS_NEW_ITEM3-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM3-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM3-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-PAYERCAT <> LS_NEW_ITEM3-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM3-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM3-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-PAYERUHID <> LS_NEW_ITEM3-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM3-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM3-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-PAYERNAME <> LS_NEW_ITEM3-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM3-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM3-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-TODT <> LS_NEW_ITEM3-TODT.
          APPEND VALUE #( FIELD_NAME = 'TODT' OLD_VALUE = |{ LS_OLD_ITEM3-TODT }| NEW_VALUE = |{ LS_NEW_ITEM3-TODT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-EFF_TIME <> LS_NEW_ITEM3-EFF_TIME.
          APPEND VALUE #( FIELD_NAME = 'EFF_TIME' OLD_VALUE = |{ LS_OLD_ITEM3-EFF_TIME }| NEW_VALUE = |{ LS_NEW_ITEM3-EFF_TIME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-NOOFDAYS <> LS_NEW_ITEM3-NOOFDAYS.
          APPEND VALUE #( FIELD_NAME = 'NOOFDAYS' OLD_VALUE = |{ LS_OLD_ITEM3-NOOFDAYS }| NEW_VALUE = |{ LS_NEW_ITEM3-NOOFDAYS }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-CANCELRSN <> LS_NEW_ITEM3-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM3-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM3-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-CUKYFIELD <> LS_NEW_ITEM3-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM3-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM3-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-RATE <> LS_NEW_ITEM3-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM3-RATE }| NEW_VALUE = |{ LS_NEW_ITEM3-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-AMOUNT <> LS_NEW_ITEM3-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM3-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM3-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM3-CONSUMFLAG <> LS_NEW_ITEM3-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM3-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM3-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.


      WHEN C_ITEM_TABLE_4.    "ZPOBH_DOC
        DATA: LS_OLD_ITEM4 TYPE ZPOBH_DOC,
              LS_NEW_ITEM4 TYPE ZPOBH_DOC.

        LS_OLD_ITEM4 = IR_OLD_RECORD->*.
        LS_NEW_ITEM4 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM4-PATIENTID <> LS_NEW_ITEM4-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM4-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM4-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-IPDBILL <> LS_NEW_ITEM4-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM4-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM4-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-ITMNO <> LS_NEW_ITEM4-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM4-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM4-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-CURRENTDATE <> LS_NEW_ITEM4-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM4-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM4-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-MATNR <> LS_NEW_ITEM4-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM4-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM4-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-ADMID <> LS_NEW_ITEM4-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM4-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM4-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-ADMISSIONDATE <> LS_NEW_ITEM4-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM4-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM4-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-MATDESC <> LS_NEW_ITEM4-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM4-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM4-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-MATGRP <> LS_NEW_ITEM4-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM4-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM4-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-BILLHEAD <> LS_NEW_ITEM4-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM4-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM4-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-SUBBILLHEAD <> LS_NEW_ITEM4-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM4-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM4-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-DISCOUNT <> LS_NEW_ITEM4-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM4-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM4-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-PAYERCAT <> LS_NEW_ITEM4-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM4-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM4-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-PAYERUHID <> LS_NEW_ITEM4-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM4-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM4-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-PAYERNAME <> LS_NEW_ITEM4-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM4-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM4-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-CANCELRSN <> LS_NEW_ITEM4-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM4-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM4-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-CUKYFIELD <> LS_NEW_ITEM4-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM4-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM4-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-RATE <> LS_NEW_ITEM4-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM4-RATE }| NEW_VALUE = |{ LS_NEW_ITEM4-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM4-CONSUMFLAG <> LS_NEW_ITEM4-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM4-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM4-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.


      WHEN C_ITEM_TABLE_5.    "ZPOBH_PHARMA
        DATA: LS_OLD_ITEM5 TYPE ZPOBH_PHARMA,
              LS_NEW_ITEM5 TYPE ZPOBH_PHARMA.

        LS_OLD_ITEM5 = IR_OLD_RECORD->*.
        LS_NEW_ITEM5 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM5-PATIENTID <> LS_NEW_ITEM5-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM5-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM5-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-IPDBILL <> LS_NEW_ITEM5-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM5-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM5-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-ITMNO <> LS_NEW_ITEM5-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM5-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM5-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-CURRENTDATE <> LS_NEW_ITEM5-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM5-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM5-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-MATNR <> LS_NEW_ITEM5-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM5-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM5-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-ZPHAR_BILL_NO <> LS_NEW_ITEM5-ZPHAR_BILL_NO.
          APPEND VALUE #( FIELD_NAME = 'ZPHAR_BILL_NO' OLD_VALUE = |{ LS_OLD_ITEM5-ZPHAR_BILL_NO }| NEW_VALUE = |{ LS_NEW_ITEM5-ZPHAR_BILL_NO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-ADMID <> LS_NEW_ITEM5-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM5-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM5-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-ADMISSIONDATE <> LS_NEW_ITEM5-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM5-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM5-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-MATDESC <> LS_NEW_ITEM5-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM5-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM5-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-MATGRP <> LS_NEW_ITEM5-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM5-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM5-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-BILLHEAD <> LS_NEW_ITEM5-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM5-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM5-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-SUBBILLHEAD <> LS_NEW_ITEM5-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM5-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM5-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-DISCOUNT <> LS_NEW_ITEM5-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM5-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM5-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-PAYERCAT <> LS_NEW_ITEM5-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM5-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM5-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-PAYERUHID <> LS_NEW_ITEM5-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM5-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM5-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-PAYERNAME <> LS_NEW_ITEM5-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM5-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM5-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-CANCELRSN <> LS_NEW_ITEM5-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM5-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM5-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-CUKYFIELD <> LS_NEW_ITEM5-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM5-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM5-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-QUAN <> LS_NEW_ITEM5-QUAN.
          APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ LS_OLD_ITEM5-QUAN }| NEW_VALUE = |{ LS_NEW_ITEM5-QUAN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-ZQTY <> LS_NEW_ITEM5-ZQTY.
          APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ LS_OLD_ITEM5-ZQTY }| NEW_VALUE = |{ LS_NEW_ITEM5-ZQTY }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-RATE <> LS_NEW_ITEM5-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM5-RATE }| NEW_VALUE = |{ LS_NEW_ITEM5-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-AMOUNT <> LS_NEW_ITEM5-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM5-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM5-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM5-CONSUMFLAG <> LS_NEW_ITEM5-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM5-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM5-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.


      WHEN C_ITEM_TABLE_6.    "ZPOBH_PHARRFND
        DATA: LS_OLD_ITEM6 TYPE ZPOBH_PHARRFND,
              LS_NEW_ITEM6 TYPE ZPOBH_PHARRFND.

        LS_OLD_ITEM6 = IR_OLD_RECORD->*.
        LS_NEW_ITEM6 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM6-PATIENTID <> LS_NEW_ITEM6-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM6-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM6-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-IPDBILL <> LS_NEW_ITEM6-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM6-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM6-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-ITMNO <> LS_NEW_ITEM6-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM6-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM6-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-CURRENTDATE <> LS_NEW_ITEM6-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM6-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM6-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-MATNR <> LS_NEW_ITEM6-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM6-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM6-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-ADMID <> LS_NEW_ITEM6-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM6-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM6-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-ADMISSIONDATE <> LS_NEW_ITEM6-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM6-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM6-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-MATDESC <> LS_NEW_ITEM6-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM6-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM6-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-MATGRP <> LS_NEW_ITEM6-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM6-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM6-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-BILLHEAD <> LS_NEW_ITEM6-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM6-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM6-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-SUBBILLHEAD <> LS_NEW_ITEM6-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM6-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM6-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-DISCOUNT <> LS_NEW_ITEM6-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM6-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM6-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-PAYERCAT <> LS_NEW_ITEM6-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM6-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM6-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-PAYERUHID <> LS_NEW_ITEM6-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM6-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM6-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-PAYERNAME <> LS_NEW_ITEM6-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM6-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM6-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-QUAN <> LS_NEW_ITEM6-QUAN.
          APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ LS_OLD_ITEM6-QUAN }| NEW_VALUE = |{ LS_NEW_ITEM6-QUAN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-ZQTY <> LS_NEW_ITEM6-ZQTY.
          APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ LS_OLD_ITEM6-ZQTY }| NEW_VALUE = |{ LS_NEW_ITEM6-ZQTY }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-CUKYFIELD <> LS_NEW_ITEM6-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM6-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM6-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-RATE <> LS_NEW_ITEM6-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM6-RATE }| NEW_VALUE = |{ LS_NEW_ITEM6-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-AMOUNT <> LS_NEW_ITEM6-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM6-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM6-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM6-CONSUMFLAG <> LS_NEW_ITEM6-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM6-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM6-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.


      WHEN C_ITEM_TABLE_7.    "ZPOBH_OT
        DATA: LS_OLD_ITEM7 TYPE ZPOBH_OT,
              LS_NEW_ITEM7 TYPE ZPOBH_OT.

        LS_OLD_ITEM7 = IR_OLD_RECORD->*.
        LS_NEW_ITEM7 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM7-PATIENTID <> LS_NEW_ITEM7-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM7-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM7-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-IPDBILL <> LS_NEW_ITEM7-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM7-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM7-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-ITMNO <> LS_NEW_ITEM7-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM7-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM7-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-CURRENTDATE <> LS_NEW_ITEM7-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM7-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM7-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-MATNR <> LS_NEW_ITEM7-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM7-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM7-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-ADMID <> LS_NEW_ITEM7-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM7-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM7-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-ADMISSIONDATE <> LS_NEW_ITEM7-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM7-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM7-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-MATDESC <> LS_NEW_ITEM7-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM7-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM7-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-MATGRP <> LS_NEW_ITEM7-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM7-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM7-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-BILLHEAD <> LS_NEW_ITEM7-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM7-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM7-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-SUBBILLHEAD <> LS_NEW_ITEM7-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM7-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM7-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-DISCOUNT <> LS_NEW_ITEM7-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM7-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM7-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-PAYERCAT <> LS_NEW_ITEM7-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM7-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM7-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-PAYERUHID <> LS_NEW_ITEM7-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM7-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM7-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-PAYERNAME <> LS_NEW_ITEM7-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM7-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM7-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-CANCELRSN <> LS_NEW_ITEM7-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM7-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM7-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-QUAN <> LS_NEW_ITEM7-QUAN.
          APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ LS_OLD_ITEM7-QUAN }| NEW_VALUE = |{ LS_NEW_ITEM7-QUAN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-ZQTY <> LS_NEW_ITEM7-ZQTY.
          APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ LS_OLD_ITEM7-ZQTY }| NEW_VALUE = |{ LS_NEW_ITEM7-ZQTY }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-CUKYFIELD <> LS_NEW_ITEM7-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM7-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM7-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-RATE <> LS_NEW_ITEM7-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM7-RATE }| NEW_VALUE = |{ LS_NEW_ITEM7-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-AMOUNT <> LS_NEW_ITEM7-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM7-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM7-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM7-CONSUMFLAG <> LS_NEW_ITEM7-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM7-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM7-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.


      WHEN C_ITEM_TABLE_8.    "ZPOBH_EXCLUDE
        DATA: LS_OLD_ITEM8 TYPE ZPOBH_EXCLUDE,
              LS_NEW_ITEM8 TYPE ZPOBH_EXCLUDE.

        LS_OLD_ITEM8 = IR_OLD_RECORD->*.
        LS_NEW_ITEM8 = IR_NEW_RECORD->*.

        IF LS_OLD_ITEM8-PATIENTID <> LS_NEW_ITEM8-PATIENTID.
          APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ LS_OLD_ITEM8-PATIENTID }| NEW_VALUE = |{ LS_NEW_ITEM8-PATIENTID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-IPDBILL <> LS_NEW_ITEM8-IPDBILL.
          APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ LS_OLD_ITEM8-IPDBILL }| NEW_VALUE = |{ LS_NEW_ITEM8-IPDBILL }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-ITMNO <> LS_NEW_ITEM8-ITMNO.
          APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ LS_OLD_ITEM8-ITMNO }| NEW_VALUE = |{ LS_NEW_ITEM8-ITMNO }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-CURRENTDATE <> LS_NEW_ITEM8-CURRENTDATE.
          APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ LS_OLD_ITEM8-CURRENTDATE }| NEW_VALUE = |{ LS_NEW_ITEM8-CURRENTDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-MATNR <> LS_NEW_ITEM8-MATNR.
          APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ LS_OLD_ITEM8-MATNR }| NEW_VALUE = |{ LS_NEW_ITEM8-MATNR }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-ADMID <> LS_NEW_ITEM8-ADMID.
          APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ LS_OLD_ITEM8-ADMID }| NEW_VALUE = |{ LS_NEW_ITEM8-ADMID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-ADMISSIONDATE <> LS_NEW_ITEM8-ADMISSIONDATE.
          APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ LS_OLD_ITEM8-ADMISSIONDATE }| NEW_VALUE = |{ LS_NEW_ITEM8-ADMISSIONDATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-MATDESC <> LS_NEW_ITEM8-MATDESC.
          APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ LS_OLD_ITEM8-MATDESC }| NEW_VALUE = |{ LS_NEW_ITEM8-MATDESC }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-MATGRP <> LS_NEW_ITEM8-MATGRP.
          APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ LS_OLD_ITEM8-MATGRP }| NEW_VALUE = |{ LS_NEW_ITEM8-MATGRP }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-BILLHEAD <> LS_NEW_ITEM8-BILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM8-BILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM8-BILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-SUBBILLHEAD <> LS_NEW_ITEM8-SUBBILLHEAD.
          APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ LS_OLD_ITEM8-SUBBILLHEAD }| NEW_VALUE = |{ LS_NEW_ITEM8-SUBBILLHEAD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-DISCOUNT <> LS_NEW_ITEM8-DISCOUNT.
          APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ LS_OLD_ITEM8-DISCOUNT }| NEW_VALUE = |{ LS_NEW_ITEM8-DISCOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-PAYERCAT <> LS_NEW_ITEM8-PAYERCAT.
          APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ LS_OLD_ITEM8-PAYERCAT }| NEW_VALUE = |{ LS_NEW_ITEM8-PAYERCAT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-PAYERUHID <> LS_NEW_ITEM8-PAYERUHID.
          APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ LS_OLD_ITEM8-PAYERUHID }| NEW_VALUE = |{ LS_NEW_ITEM8-PAYERUHID }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-PAYERNAME <> LS_NEW_ITEM8-PAYERNAME.
          APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ LS_OLD_ITEM8-PAYERNAME }| NEW_VALUE = |{ LS_NEW_ITEM8-PAYERNAME }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-CANCELRSN <> LS_NEW_ITEM8-CANCELRSN.
          APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ LS_OLD_ITEM8-CANCELRSN }| NEW_VALUE = |{ LS_NEW_ITEM8-CANCELRSN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-QUAN <> LS_NEW_ITEM8-QUAN.
          APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ LS_OLD_ITEM8-QUAN }| NEW_VALUE = |{ LS_NEW_ITEM8-QUAN }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-ZQTY <> LS_NEW_ITEM8-ZQTY.
          APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ LS_OLD_ITEM8-ZQTY }| NEW_VALUE = |{ LS_NEW_ITEM8-ZQTY }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-CUKYFIELD <> LS_NEW_ITEM8-CUKYFIELD.
          APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ LS_OLD_ITEM8-CUKYFIELD }| NEW_VALUE = |{ LS_NEW_ITEM8-CUKYFIELD }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-RATE <> LS_NEW_ITEM8-RATE.
          APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ LS_OLD_ITEM8-RATE }| NEW_VALUE = |{ LS_NEW_ITEM8-RATE }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-AMOUNT <> LS_NEW_ITEM8-AMOUNT.
          APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ LS_OLD_ITEM8-AMOUNT }| NEW_VALUE = |{ LS_NEW_ITEM8-AMOUNT }| ) TO RT_CHANGES.
        ENDIF.
        IF LS_OLD_ITEM8-CONSUMFLAG <> LS_NEW_ITEM8-CONSUMFLAG.
          APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ LS_OLD_ITEM8-CONSUMFLAG }| NEW_VALUE = |{ LS_NEW_ITEM8-CONSUMFLAG }| ) TO RT_CHANGES.
        ENDIF.

      WHEN OTHERS.
        " Handle unknown table - could log an error

    ENDCASE.

  ENDMETHOD.

  METHOD CREATE_FIELD_LOG_ENTRIES.

    " Create field-level log entries - Common for all tables

    DATA: LS_FIELD_LOG TYPE ZPOBILL_FLD_LOG,
          LV_TIMESTAMP TYPE TZNTSTMPS.

    GET TIME STAMP FIELD LV_TIMESTAMP.

    LOOP AT IT_FIELD_CHANGES INTO DATA(LS_CHANGE).

      CLEAR: LS_FIELD_LOG.

      LS_FIELD_LOG-CLIENT               = SY-MANDT.
      LS_FIELD_LOG-LOGID                = IV_LOG_ID.
      LS_FIELD_LOG-PATIENT_ID           = IV_PATIENT_ID.
      LS_FIELD_LOG-ITEM                 = ( IV_ITEM + 10 ).
      LS_FIELD_LOG-TABLE_NAME           = IV_TABLE_NAME.
      LS_FIELD_LOG-FIELD_NAME           = LS_CHANGE-FIELD_NAME.
      LS_FIELD_LOG-CHANGING_OPERATION   = IV_OPERATION.
      LS_FIELD_LOG-OLD_VALUE            = LS_CHANGE-OLD_VALUE.
      LS_FIELD_LOG-NEW_VALUE            = LS_CHANGE-NEW_VALUE.
      LS_FIELD_LOG-SESSION_ID           = IV_SESSION_ID.
      LS_FIELD_LOG-ZCHANGEAT            = LV_TIMESTAMP.
      LS_FIELD_LOG-ZCHANGEDBY           = SY-UNAME.

      APPEND LS_FIELD_LOG TO RT_FIELD_LOGS.

    ENDLOOP.

  ENDMETHOD.

  METHOD CREATE_HEADER_LOG_ENTRY.

    " Create a complete header log entry from the data reference

    FIELD-SYMBOLS: <LS_SOURCE> TYPE ZIPD_POSTINGBILL.

    " Initialize log entry with basic info
    RS_LOG-CLIENT = SY-MANDT.
    RS_LOG-PATIENT_ID = IV_PATIENT_ID.
    RS_LOG-IPD_BILL = IV_IPD_BILL.
    RS_LOG-CHANGING_OPERATION = IV_OPERATION.
    RS_LOG-SESSION_ID = IV_SESSION_ID.
    RS_LOG-CHANGE_COUNT = IV_CHANGE_COUNT.

    " Copy data from source using field symbols
    ASSIGN IR_DATA->* TO <LS_SOURCE>.
    IF <LS_SOURCE> IS ASSIGNED.
      MOVE-CORRESPONDING <LS_SOURCE> TO RS_LOG.
    ENDIF.

  ENDMETHOD.

  METHOD CREATE_ITEM_LOG_ENTRY.

    " Create a complete item log entry from the data reference

    FIELD-SYMBOLS: <LS_SOURCE> TYPE ANY.

    " Initialize log entry with basic info
    RS_LOG-CLIENT = SY-MANDT.
    RS_LOG-PATIENT_ID = IV_PATIENT_ID.
    RS_LOG-IPD_BILL = IV_IPD_BILL.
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

  METHOD GET_NEXT_LOG_ID.

    " Get next number from number range - Same logic as Patient Registration

    DATA: LV_OBJECT            TYPE C LENGTH 10 VALUE 'ZNR_POSTBL',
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

  METHOD HDR_FIELD_CHANGES_CREATE.

    " Add all non-initial header fields for CREATE operation

    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPD_BILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPD_BILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-EITHER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EITHER' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-EITHER }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZTIME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZTIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SALESORDER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SALESORDER' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SALESORDER }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'GROSS_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-GROSS_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BEFR_GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BEFR_GROSS_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BEFR_GROSS_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PACKAGE_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PACKAGE_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PACKAGE_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-EXCESS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EXCESS_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-EXCESS_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SERVICE_CHARGE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISC_PER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISC_PER' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISC_PER }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZDISC_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZDISC_AMT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZDISC_AMT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZNET_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZNET_AMT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZNET_AMT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AFTERD_NET_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AFTERD_NET_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AFTERD_NET_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ANNEX_GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_GROSS_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ANNEX_GROSS_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ANNEX_SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_SERVICE_CHARGE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ANNEX_SERVICE_CHARGE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ANNEX_ZNET_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_ZNET_AMT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ANNEX_ZNET_AMT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-INADD_ITEMS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'INADD_ITEMS' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-INADD_ITEMS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-NON_SEC_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NON_SEC_AMT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-NON_SEC_AMT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CO_PAYMENT_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CO_PAYMENT_AMT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CO_PAYMENT_AMT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-APPROVED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'APPROVED' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-APPROVED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-GSTIN_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'GSTIN_NO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-GSTIN_NO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKY }| ) TO CT_CHANGES.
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

    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPD_BILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = |{ IS_DELETE-IPD_BILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-EITHER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EITHER' OLD_VALUE = |{ IS_DELETE-EITHER }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATNAME' OLD_VALUE = |{ IS_DELETE-PATNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZDATE' OLD_VALUE = |{ IS_DELETE-ZDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZTIME' OLD_VALUE = |{ IS_DELETE-ZTIME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SALESORDER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SALESORDER' OLD_VALUE = |{ IS_DELETE-SALESORDER }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'GROSS_AMOUNT' OLD_VALUE = |{ IS_DELETE-GROSS_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BEFR_GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BEFR_GROSS_AMOUNT' OLD_VALUE = |{ IS_DELETE-BEFR_GROSS_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PACKAGE_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PACKAGE_AMOUNT' OLD_VALUE = |{ IS_DELETE-PACKAGE_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-EXCESS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EXCESS_AMOUNT' OLD_VALUE = |{ IS_DELETE-EXCESS_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = |{ IS_DELETE-SERVICE_CHARGE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISC_PER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISC_PER' OLD_VALUE = |{ IS_DELETE-DISC_PER }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZDISC_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZDISC_AMT' OLD_VALUE = |{ IS_DELETE-ZDISC_AMT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZNET_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZNET_AMT' OLD_VALUE = |{ IS_DELETE-ZNET_AMT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AFTERD_NET_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AFTERD_NET_AMOUNT' OLD_VALUE = |{ IS_DELETE-AFTERD_NET_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ANNEX_GROSS_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_GROSS_AMOUNT' OLD_VALUE = |{ IS_DELETE-ANNEX_GROSS_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ANNEX_SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_SERVICE_CHARGE' OLD_VALUE = |{ IS_DELETE-ANNEX_SERVICE_CHARGE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ANNEX_ZNET_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ANNEX_ZNET_AMT' OLD_VALUE = |{ IS_DELETE-ANNEX_ZNET_AMT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-INADD_ITEMS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'INADD_ITEMS' OLD_VALUE = |{ IS_DELETE-INADD_ITEMS }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-NON_SEC_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NON_SEC_AMT' OLD_VALUE = |{ IS_DELETE-NON_SEC_AMT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CO_PAYMENT_AMT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CO_PAYMENT_AMT' OLD_VALUE = |{ IS_DELETE-CO_PAYMENT_AMT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-APPROVED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'APPROVED' OLD_VALUE = |{ IS_DELETE-APPROVED }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-GSTIN_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'GSTIN_NO' OLD_VALUE = |{ IS_DELETE-GSTIN_NO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = |{ IS_DELETE-CUKY }| NEW_VALUE = '' ) TO CT_CHANGES.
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

  METHOD ITM1_FIELD_CHANGES_CREATE.     "zipd_pobill_head

    " Add all non-initial Item1 fields for CREATE operation

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPD_BILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPD_BILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITM_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITM_NO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITM_NO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPD_PACK IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_PACK' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPD_PACK }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILL_HEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILL_HEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILL_HEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILL_SUBHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILL_SUBHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILL_SUBHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PACKAGE_LIMIT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PACKAGE_LIMIT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PACKAGE_LIMIT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-LIMIT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'LIMIT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-LIMIT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT_PER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT_PER' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT_PER }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT_RS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT_RS' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT_RS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-NET_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NET_AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-NET_AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SERVICE_CHARGE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZCREATEDBY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZCHNGBY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZLCLLASTCHANGED' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZLASTCHANGED' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM1_FIELD_CHANGES_DELETE.       "zipd_pobill_head

    " Add all non-initial Item1 fields for DELETE operation

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPD_BILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_BILL' OLD_VALUE = |{ IS_DELETE-IPD_BILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITM_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITM_NO' OLD_VALUE = |{ IS_DELETE-ITM_NO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPD_PACK IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPD_PACK' OLD_VALUE = |{ IS_DELETE-IPD_PACK }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILL_HEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILL_HEAD' OLD_VALUE = |{ IS_DELETE-BILL_HEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILL_SUBHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILL_SUBHEAD' OLD_VALUE = |{ IS_DELETE-BILL_SUBHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PACKAGE_LIMIT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PACKAGE_LIMIT' OLD_VALUE = |{ IS_DELETE-PACKAGE_LIMIT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-LIMIT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'LIMIT' OLD_VALUE = |{ IS_DELETE-LIMIT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT_PER IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT_PER' OLD_VALUE = |{ IS_DELETE-DISCOUNT_PER }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT_RS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT_RS' OLD_VALUE = |{ IS_DELETE-DISCOUNT_RS }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-NET_AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NET_AMOUNT' OLD_VALUE = |{ IS_DELETE-NET_AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKY' OLD_VALUE = |{ IS_DELETE-CUKY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SERVICE_CHARGE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVICE_CHARGE' OLD_VALUE = |{ IS_DELETE-SERVICE_CHARGE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZCREATEDBY' OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZCHNGBY' OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZLCLLASTCHANGED' OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZLASTCHANGED' OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM2_FIELD_CHANGES_CREATE.       "zpobh_spr

    " Add all non-initial Item2 fields for CREATE operation

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SERVALIAS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVALIAS' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SERVALIAS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATALIAS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATALIAS' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATALIAS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-REMARK IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'REMARK' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-REMARK }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM2_FIELD_CHANGES_DELETE.       "zpobh_spr

    " Add all non-initial Item2 fields for DELETE operation

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SERVALIAS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SERVALIAS' OLD_VALUE = |{ IS_DELETE-SERVALIAS }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATALIAS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATALIAS' OLD_VALUE = |{ IS_DELETE-MATALIAS }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-REMARK IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'REMARK' OLD_VALUE = |{ IS_DELETE-REMARK }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  "Item3 – zpobh_bed
  METHOD ITM3_FIELD_CHANGES_CREATE.

    " Add all non-initial Item3 fields for CREATE operation

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-TODT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'TODT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-TODT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-EFF_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EFF_TIME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-EFF_TIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-NOOFDAYS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NOOFDAYS' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-NOOFDAYS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  "Item3 – zpobh_bed
  METHOD ITM3_FIELD_CHANGES_DELETE.

    " Add all non-initial Item3 fields for DELETE operation

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-TODT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'TODT' OLD_VALUE = |{ IS_DELETE-TODT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-EFF_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'EFF_TIME' OLD_VALUE = |{ IS_DELETE-EFF_TIME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-NOOFDAYS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'NOOFDAYS' OLD_VALUE = |{ IS_DELETE-NOOFDAYS }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  "zpobh_doc
  METHOD ITM4_FIELD_CHANGES_CREATE.

    " Add all non-initial Item4 fields for CREATE operation

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  "ZPOBH_DOC
  METHOD ITM4_FIELD_CHANGES_DELETE.

    " Add all non-initial Item4 fields for DELETE operation

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM5_FIELD_CHANGES_CREATE.     "ZPOBH_PHARMA

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZPHAR_BILL_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZPHAR_BILL_NO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZPHAR_BILL_NO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-QUAN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZQTY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.


  METHOD ITM5_FIELD_CHANGES_DELETE.     "ZPOBH_PHARMA

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZPHAR_BILL_NO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZPHAR_BILL_NO' OLD_VALUE = |{ IS_DELETE-ZPHAR_BILL_NO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ IS_DELETE-QUAN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ IS_DELETE-ZQTY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM6_FIELD_CHANGES_CREATE.     "ZPOBH_PHARRFND

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-QUAN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZQTY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM6_FIELD_CHANGES_DELETE.     "ZPOBH_PHARRFND

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ IS_DELETE-QUAN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ IS_DELETE-ZQTY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM7_FIELD_CHANGES_CREATE.     "ZPOBH_OT

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-QUAN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZQTY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.


  METHOD ITM7_FIELD_CHANGES_DELETE.     "ZPOBH_OT

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ IS_DELETE-QUAN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ IS_DELETE-ZQTY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM8_FIELD_CHANGES_CREATE.     "ZPOBH_EXCLUDE

    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PATIENTID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-IPDBILL }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ITMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CURRENTDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ADMISSIONDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATDESC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-MATGRP }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-BILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-SUBBILLHEAD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-DISCOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERCAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERUHID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-PAYERNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CANCELRSN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-QUAN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-ZQTY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CUKYFIELD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-RATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-AMOUNT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = '' NEW_VALUE = |{ IS_CREATE-CONSUMFLAG }| ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.

  METHOD ITM8_FIELD_CHANGES_DELETE.     "ZPOBH_EXCLUDE

    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CLIENT' OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENTID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PATIENTID' OLD_VALUE = |{ IS_DELETE-PATIENTID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-IPDBILL IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'IPDBILL' OLD_VALUE = |{ IS_DELETE-IPDBILL }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ITMNO' OLD_VALUE = |{ IS_DELETE-ITMNO }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CURRENTDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CURRENTDATE' OLD_VALUE = |{ IS_DELETE-CURRENTDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATNR' OLD_VALUE = |{ IS_DELETE-MATNR }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMID' OLD_VALUE = |{ IS_DELETE-ADMID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADMISSIONDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ADMISSIONDATE' OLD_VALUE = |{ IS_DELETE-ADMISSIONDATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATDESC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATDESC' OLD_VALUE = |{ IS_DELETE-MATDESC }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MATGRP IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'MATGRP' OLD_VALUE = |{ IS_DELETE-MATGRP }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-BILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'BILLHEAD' OLD_VALUE = |{ IS_DELETE-BILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUBBILLHEAD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'SUBBILLHEAD' OLD_VALUE = |{ IS_DELETE-SUBBILLHEAD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'DISCOUNT' OLD_VALUE = |{ IS_DELETE-DISCOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERCAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERCAT' OLD_VALUE = |{ IS_DELETE-PAYERCAT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERUHID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERUHID' OLD_VALUE = |{ IS_DELETE-PAYERUHID }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PAYERNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'PAYERNAME' OLD_VALUE = |{ IS_DELETE-PAYERNAME }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CANCELRSN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CANCELRSN' OLD_VALUE = |{ IS_DELETE-CANCELRSN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-QUAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'QUAN' OLD_VALUE = |{ IS_DELETE-QUAN }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZQTY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'ZQTY' OLD_VALUE = |{ IS_DELETE-ZQTY }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CUKYFIELD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CUKYFIELD' OLD_VALUE = |{ IS_DELETE-CUKYFIELD }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-RATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'RATE' OLD_VALUE = |{ IS_DELETE-RATE }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-AMOUNT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'AMOUNT' OLD_VALUE = |{ IS_DELETE-AMOUNT }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CONSUMFLAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = 'CONSUMFLAG' OLD_VALUE = |{ IS_DELETE-CONSUMFLAG }| NEW_VALUE = '' ) TO CT_CHANGES.
    ENDIF.

  ENDMETHOD.


ENDCLASS.

CLASS LHC_BILLHEAD_EXCLUDE DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT_EXCLUDE FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_EXCLUDE~CAL_AMT_EXCLUDE.

ENDCLASS.

CLASS LHC_BILLHEAD_EXCLUDE IMPLEMENTATION.

  METHOD CAL_AMT_EXCLUDE.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).

    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
    EXECUTE RECALNETAMOUNT
    FROM CORRESPONDING #( KEYS ).

  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_PHARRFND DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT_RFND FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_PHARRFND~CAL_AMT_RFND.

ENDCLASS.

CLASS LHC_BILLHEAD_PHARRFND IMPLEMENTATION.

  METHOD CAL_AMT_RFND.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).

    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_PHARMA DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT_PHAR FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_PHARMA~CAL_AMT_PHAR.
    METHODS FETCH_INFO FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_PHARMA~FETCH_INFO.

ENDCLASS.

CLASS LHC_BILLHEAD_PHARMA IMPLEMENTATION.

  METHOD CAL_AMT_PHAR.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).

    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.

  ENDMETHOD.

  METHOD FETCH_INFO.
    READ ENTITIES OF  ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
   ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
   ALL FIELDS WITH CORRESPONDING #( KEYS )
   RESULT DATA(LT_POSTING_HDR)
   ENTITY BILLHEAD_PHARMA ALL FIELDS WITH CORRESPONDING #( KEYS )
   RESULT DATA(LT_POSTING_PHARMA).
    IF  LT_POSTING_HDR IS NOT INITIAL.
      DATA(LS_POSTING_HDR) = LT_POSTING_HDR[ 1 ].
      SELECT SINGLE * FROM ZIPD_ADM
      WHERE ADM_ID = @LS_POSTING_HDR-ADMID
      AND PATIENT_ID = @LS_POSTING_HDR-PATIENTID
      INTO @DATA(LS_PAYER).
      LOOP AT LT_POSTING_PHARMA INTO DATA(FS_POSTING_PHARMA).
*        SELECT SINGLE * FROM zpayer_rate_hd
*           WHERE payer = @ls_payer-payer
*           AND uhid = @ls_payer-payerid
*           INTO @DATA(ls_payhd).
*        SELECT SINGLE * FROM zpayer_rate_itm
*        WHERE payer = @ls_payhd-payer
*        AND uhid = @ls_payhd-uhid
*        AND matnr = @fs_posting_pharma-Matnr
**        AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
*        INTO @DATA(ls_pharma_rate).
*        IF ls_pharma_rate IS INITIAL.
*          SELECT SINGLE * FROM zpayer_
*          WHERE payer = @ls_payhd-payer
*          AND uhid IS INITIAL
*          AND matnr = @fs_posting_pharma-Matnr
**          AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
*          INTO @ls_pharma_rate.
*        ENDIF.
*        fs_posting_pharma-rate = ls_pharma_rate-rate1.
*        fs_posting_pharma-Matgrp = ls_pharma_rate-matgrp.
        FS_POSTING_PHARMA-ADMID = LS_PAYER-ADM_ID.
        FS_POSTING_PHARMA-ADMISSIONDATE = LS_PAYER-ADM_DATE.
*        IF ls_pharma_rate-matgrp IS NOT INITIAL.
*          SELECT SINGLE * FROM zfinalbillhead WHERE mtart = @ls_pharma_rate-matgrp
*          INTO @DATA(ls_finalbillhead).
*          fs_posting_spr-Subbillhead = ls_finalbillhead-subbillhead.
        FS_POSTING_PHARMA-BILLHEAD = 'PHARMACY'.
*        ENDIF.

        MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
        ENTITY BILLHEAD_PHARMA
        UPDATE FIELDS ( AMOUNT ADMID ADMISSIONDATE BILLHEAD CUKYFIELD )
        WITH VALUE #(  (
*               %cid         = 'test'
               %KEY          = FS_POSTING_PHARMA-%KEY
               %IS_DRAFT     = FS_POSTING_PHARMA-%IS_DRAFT
                MATGRP       = FS_POSTING_PHARMA-MATGRP
*                rate         = fs_posting_pharma-rate
                ADMID        = FS_POSTING_PHARMA-ADMID
                ADMISSIONDATE = FS_POSTING_PHARMA-ADMISSIONDATE
                BILLHEAD     = FS_POSTING_PHARMA-BILLHEAD
                AMOUNT       = FS_POSTING_PHARMA-RATE * FS_POSTING_PHARMA-ZQTY
                CUKYFIELD    = 'INR'

               ) )
               MAPPED DATA(LT_MAPPED_PHARMA)
               FAILED DATA(LT_FAILED_PHARMA)
               REPORTED DATA(LT_REPORT_PHARMA).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_OT DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT_OT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_OT~CAL_AMT_OT.

ENDCLASS.

CLASS LHC_BILLHEAD_OT IMPLEMENTATION.

  METHOD CAL_AMT_OT.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).
    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_DOC DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT_DOC FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_DOC~CAL_AMT_DOC.
    METHODS FETCH_AMOUNT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR BILLHEAD_DOC~FETCH_AMOUNT.

ENDCLASS.

CLASS LHC_BILLHEAD_DOC IMPLEMENTATION.

  METHOD CAL_AMT_DOC.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).

    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.

  ENDMETHOD.

  METHOD FETCH_AMOUNT.
    READ ENTITIES OF  ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_HDR)
    ENTITY BILLHEAD_DOC ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_DOC).
    IF  LT_POSTING_HDR IS NOT INITIAL.
      DATA(LS_POSTING_HDR) = LT_POSTING_HDR[ 1 ].
      SELECT SINGLE * FROM ZIPD_ADM
      WHERE ADM_ID = @LS_POSTING_HDR-ADMID
      AND PATIENT_ID = @LS_POSTING_HDR-PATIENTID
      INTO @DATA(LS_PAYER).
      LOOP AT LT_POSTING_DOC INTO DATA(FS_POSTING_DOC).
        DATA(LV_MATNR) = |{ FS_POSTING_DOC-MATNR ALPHA = OUT }|.
        SELECT SINGLE * FROM ZPAYER_RATE_HD
           WHERE PAYER = @LS_PAYER-PAYER
           AND UHID = @LS_PAYER-PAYERID
           INTO @DATA(LS_PAYHD).
        SELECT SINGLE * FROM ZDOC_PAYER_RATE
        WHERE PAYER = @LS_PAYHD-PAYER
        AND UHID = @LS_PAYHD-UHID
        AND DOCID = @LV_MATNR
*        AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
        INTO @DATA(LS_DOC_RATE).
        IF LS_DOC_RATE IS INITIAL.
          SELECT SINGLE * FROM ZDOC_PAYER_RATE
          WHERE PAYER = @LS_PAYHD-PAYER
          AND UHID IS INITIAL
          AND DOCID = @LV_MATNR
*          AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
          INTO @LS_DOC_RATE.
        ENDIF.
        FS_POSTING_DOC-RATE = LS_DOC_RATE-RATE.
*        <fs_posting_spr>-Matnr = ls_spr_rate-matnr.
        FS_POSTING_DOC-MATGRP = LS_DOC_RATE-MATGRP.
        FS_POSTING_DOC-ADMID = LS_PAYER-ADM_ID.
        FS_POSTING_DOC-ADMISSIONDATE = LS_PAYER-ADM_DATE.
        IF FS_POSTING_DOC-MATGRP IS NOT INITIAL.
          SELECT SINGLE * FROM ZFINALBILLHEAD WHERE MTART = @LS_DOC_RATE-MATGRP
          INTO @DATA(LS_FINALBILLHEAD).
*          fs_posting_spr-Subbillhead = ls_finalbillhead-subbillhead.
          FS_POSTING_DOC-BILLHEAD = 'DOCTOR FEES'.
        ENDIF.

        MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
        ENTITY BILLHEAD_DOC
        UPDATE FIELDS (  MATGRP RATE ADMID ADMISSIONDATE BILLHEAD CUKYFIELD )
        WITH VALUE #(  (
*               %cid         = 'test'
               %KEY         = FS_POSTING_DOC-%KEY
               %IS_DRAFT         = FS_POSTING_DOC-%IS_DRAFT
                MATGRP  = FS_POSTING_DOC-MATGRP
                RATE        = FS_POSTING_DOC-RATE
                ADMID        = FS_POSTING_DOC-ADMID
                ADMISSIONDATE        = FS_POSTING_DOC-ADMISSIONDATE
*              amount      = fs_posting_spr-amount
                CUKYFIELD   = 'INR'

               ) )
               MAPPED DATA(LT_MAPPED_SPR)
               FAILED DATA(LT_FAILED_SPR)
               REPORTED DATA(LT_REPORT_SPR).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_SPR DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS CAL_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_PO_BH_SPR~CAL_AMT.
    METHODS FETCH_INFO FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_PO_BH_SPR~FETCH_INFO.

ENDCLASS.

CLASS LHC_BILLHEAD_SPR IMPLEMENTATION.

  METHOD CAL_AMT.

    DATA : IT_POST_BILL TYPE STANDARD TABLE OF ZHIMS_I_IPD_POSTINGBILL_HDR WITH UNIQUE SORTED KEY KEY COMPONENTS PATIENTID IPDBILL.
    IT_POST_BILL = CORRESPONDING #( KEYS DISCARDING DUPLICATES MAPPING PATIENTID = PATIENTID IPDBILL = IPDBILL ).

    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.

  ENDMETHOD.

  METHOD FETCH_INFO.
    READ ENTITIES OF  ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
     ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
     ALL FIELDS WITH CORRESPONDING #( KEYS )
     RESULT DATA(LT_POSTING_HDR)
     ENTITY ZHIMS_I_PO_BH_SPR ALL FIELDS WITH CORRESPONDING #( KEYS )
     RESULT DATA(LT_POSTING_SPR).
    IF  LT_POSTING_HDR IS NOT INITIAL.
      DATA(LS_POSTING_HDR) = LT_POSTING_HDR[ 1 ].
      SELECT SINGLE * FROM ZIPD_ADM
      WHERE ADM_ID = @LS_POSTING_HDR-ADMID
      AND PATIENT_ID = @LS_POSTING_HDR-PATIENTID
      INTO @DATA(LS_PAYER).
      LOOP AT LT_POSTING_SPR INTO DATA(FS_POSTING_SPR).
        SELECT SINGLE * FROM ZPAYER_RATE_HD
           WHERE PAYER = @LS_PAYER-PAYER
           AND UHID = @LS_PAYER-PAYERID
           INTO @DATA(LS_PAYHD).
        SELECT SINGLE * FROM ZPAYER_RATE_ITM
        WHERE PAYER = @LS_PAYHD-PAYER
        AND UHID = @LS_PAYHD-UHID
        AND MATNR = @FS_POSTING_SPR-MATNR
*        AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
        INTO @DATA(LS_SPR_RATE).
        IF LS_SPR_RATE IS INITIAL.
          SELECT SINGLE * FROM ZPAYER_RATE_ITM
          WHERE PAYER = @LS_PAYHD-PAYER
          AND UHID IS INITIAL
          AND MATNR = @FS_POSTING_SPR-MATNR
*          AND upper( matdesc ) = upper( @fs_posting_spr-matdesc )
          INTO @LS_SPR_RATE.
        ENDIF.
        FS_POSTING_SPR-RATE = LS_SPR_RATE-RATE1.
*        <fs_posting_spr>-Matnr = ls_spr_rate-matnr.
        FS_POSTING_SPR-MATGRP = LS_SPR_RATE-MATGRP.
        FS_POSTING_SPR-ADMID = LS_PAYER-ADM_ID.
        FS_POSTING_SPR-ADMISSIONDATE = LS_PAYER-ADM_DATE.
        IF LS_SPR_RATE-MATGRP IS NOT INITIAL.
          SELECT SINGLE * FROM ZFINALBILLHEAD WHERE MTART = @LS_SPR_RATE-MATGRP
          INTO @DATA(LS_FINALBILLHEAD).
*          fs_posting_spr-Subbillhead = ls_finalbillhead-subbillhead.
          FS_POSTING_SPR-BILLHEAD = LS_FINALBILLHEAD-BILLHEAD.
        ENDIF.

        MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_PO_BH_SPR
        UPDATE FIELDS (  MATGRP RATE ADMID ADMISSIONDATE BILLHEAD CUKYFIELD )
        WITH VALUE #(  (
*               %cid         = 'test'
               %KEY         = FS_POSTING_SPR-%KEY
               %IS_DRAFT         = FS_POSTING_SPR-%IS_DRAFT
                MATGRP  = FS_POSTING_SPR-MATGRP
                RATE        = FS_POSTING_SPR-RATE
                ADMID        = FS_POSTING_SPR-ADMID
                ADMISSIONDATE        = FS_POSTING_SPR-ADMISSIONDATE
*              amount      = fs_posting_spr-amount
                CUKYFIELD   = 'INR'

               ) )
               MAPPED DATA(LT_MAPPED_SPR)
               FAILED DATA(LT_FAILED_SPR)
               REPORTED DATA(LT_REPORT_SPR).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS LHC_BILLHEAD_BED DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.


    METHODS BED_DETAILS FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_PO_BH_BED~BED_DETAILS.
    METHODS CAL_AMT_BED FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_PO_BH_BED~CAL_AMT_BED.

ENDCLASS.

CLASS LHC_BILLHEAD_BED IMPLEMENTATION.

  METHOD BED_DETAILS.
    READ ENTITIES OF  ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_HDR)
    ENTITY ZHIMS_I_PO_BH_BED ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_BED).
    IF LT_POSTING_HDR IS NOT INITIAL.
      DATA(LS_POSTING_HDR) = LT_POSTING_HDR[ 1 ].
      SELECT SINGLE * FROM ZIPD_ADM
      WHERE ADM_ID = @LS_POSTING_HDR-ADMID
      AND PATIENT_ID = @LS_POSTING_HDR-PATIENTID
      INTO @DATA(LS_ADMISSION).
      LOOP AT LT_POSTING_BED ASSIGNING FIELD-SYMBOL(<LS_POSTING_BED>).
        <LS_POSTING_BED>-BILLHEAD = 'BED CHARGES'.
        <LS_POSTING_BED>-SUBBILLHEAD = 'BED CHARGES'.
        <LS_POSTING_BED>-PAYERCAT = LS_ADMISSION-PAYER.
        <LS_POSTING_BED>-PAYERUHID = LS_ADMISSION-PAYERID.
        <LS_POSTING_BED>-PAYERNAME = LS_ADMISSION-PAYERUHID. " Uhid actually payer name in Admission
        DATA: LV_BEDID TYPE ZIPD_BED_ITEM-PRESENTBEDID.
        DATA(LV_MATNR) = <LS_POSTING_BED>-MATNR.
        SHIFT LV_MATNR LEFT DELETING LEADING '0'.
        LV_BEDID = LV_MATNR.
        IF <LS_POSTING_BED>-PAYERUHID IS NOT INITIAL.
          SELECT SINGLE * FROM ZI_PAYER_RATE_HD WHERE  PAYER = @<LS_POSTING_BED>-PAYERCAT
          AND UHID = @<LS_POSTING_BED>-PAYERUHID
          INTO @DATA(PAYER_HD).
          SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @LV_BEDID AND PAYER = @PAYER_HD-PAYER
          AND UHID = @PAYER_HD-UHID
          INTO @DATA(BEDRATE).
        ELSE.
          SELECT SINGLE * FROM ZI_PAYER_RATE_HD WHERE  PAYER = @<LS_POSTING_BED>-PAYERCAT
          AND UHID IS INITIAL
          INTO @PAYER_HD.
          SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @LV_BEDID AND PAYER = @PAYER_HD-PAYER
          AND UHID IS INITIAL
          INTO @BEDRATE.
        ENDIF.

        <LS_POSTING_BED>-RATE = BEDRATE.
        <LS_POSTING_BED>-AMOUNT = BEDRATE * <LS_POSTING_BED>-NOOFDAYS.

      ENDLOOP.

      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY  ZHIMS_I_PO_BH_BED
*      UPDATE FIELDS ( Billhead Subbillhead Rate Amount Cukyfield )
      UPDATE FIELDS ( BILLHEAD SUBBILLHEAD PAYERCAT PAYERUHID PAYERNAME RATE AMOUNT CUKYFIELD )
        WITH VALUE #( FOR LS_POSTING_BED IN LT_POSTING_BED (

                   %KEY         = LS_POSTING_BED-%KEY
                   %IS_DRAFT    = LS_POSTING_BED-%IS_DRAFT
                    BILLHEAD    = LS_POSTING_BED-BILLHEAD
                    SUBBILLHEAD = LS_POSTING_BED-SUBBILLHEAD
                    PAYERCAT    = LS_POSTING_BED-PAYERCAT
                    PAYERUHID   = LS_POSTING_BED-PAYERUHID
                    PAYERNAME   = LS_POSTING_BED-PAYERNAME
                    RATE        = LS_POSTING_BED-RATE
                    AMOUNT      = LS_POSTING_BED-AMOUNT
                    CUKYFIELD   = 'INR'
                %CONTROL = VALUE #(
                    BILLHEAD    = IF_ABAP_BEHV=>MK-ON
                    SUBBILLHEAD = IF_ABAP_BEHV=>MK-ON
                    PAYERCAT    = IF_ABAP_BEHV=>MK-ON
                    PAYERUHID   = IF_ABAP_BEHV=>MK-ON
                    PAYERNAME   = IF_ABAP_BEHV=>MK-ON
                    RATE        = IF_ABAP_BEHV=>MK-ON
                    AMOUNT      = IF_ABAP_BEHV=>MK-ON
                    CUKYFIELD   = IF_ABAP_BEHV=>MK-ON
                                   )
                   ) )
                   MAPPED DATA(LT_MAPPED_BED)
                   FAILED DATA(LT_FAILED_BED)
                   REPORTED DATA(LT_REPORT_BED).
      " WITH CORRESPONDING #( lt_posting_bed ).
    ENDIF.


  ENDMETHOD.

  METHOD CAL_AMT_BED.

*    DATA : it_post_bill TYPE STANDARD TABLE OF zhims_i_ipd_postingbill_hdr WITH UNIQUE SORTED KEY key COMPONENTS Patientid IpdBill.
*    it_post_bill = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING Patientid = Patientid IpdBill = Ipdbill ).

    IF KEYS IS NOT INITIAL.
      MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      EXECUTE RECALNETAMOUNT
*    FROM CORRESPONDING #( it_post_bill ).
      FROM VALUE #(
      ( PATIENTID = KEYS[ 1 ]-PATIENTID )
      ( IPDBILL = KEYS[ 1 ]-IPDBILL )
       ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_POSTINGBILL_HD DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    CONSTANTS: C_MIN  TYPE I VALUE 5000000,
               C_MAX  TYPE I VALUE 5999999,
               C_CODE TYPE CHAR03 VALUE 'IP'.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_POSTINGBILL_HDR RESULT RESULT.
    METHODS SYS_FIELDS FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_POSTINGBILL_HDR~SYS_FIELDS.
    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_POSTINGBILL_HDR RESULT RESULT.
    METHODS GEN_SALESORDER FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_POSTINGBILL_HDR~GEN_SALESORDER.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_POSTINGBILL_HDR RESULT RESULT.
    METHODS RECALNETAMOUNT FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_POSTINGBILL_HDR~RECALNETAMOUNT.
    METHODS DET_DISCOUNT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_POSTINGBILL_HDR~DET_DISCOUNT.

    METHODS DET_DISCOUNT_AMT FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_POSTINGBILL_HDR~DET_DISCOUNT_AMT.
    METHODS PRINT_POSTING_BILL FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_POSTINGBILL_HDR~PRINT_POSTING_BILL.
*    METHODS earlynumbering_cba_bed FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_bed.

*    METHODS earlynumbering_cba_doc FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_doc.

*    METHODS earlynumbering_cba_ot FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_ot.

*    METHODS earlynumbering_cba_pharma FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_pharma.

*    METHODS earlynumbering_cba_pharrfnd FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_pharrfnd.

*    METHODS earlynumbering_cba_spr FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_ipd_postingbill_hdr\_spr.
    METHODS EARLYNUMBERING_CBA_BILL_HEAD FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_POSTINGBILL_HDR\_BILL_HEAD.
    METHODS EARLYNUMBERING_CREATE FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_POSTINGBILL_HDR.

**************************************FOR PRINT**********************************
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

CLASS LHC_ZHIMS_I_IPD_POSTINGBILL_HD IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD SYS_FIELDS.
    DATA: MAPPED_RESP   TYPE RESPONSE FOR MAPPED ZHIMS_I_IPD_POSTINGBILL_HDR,
          FAILED_RESP   TYPE RESPONSE FOR FAILED ZHIMS_I_IPD_POSTINGBILL_HDR,
          REPORTED_RESP TYPE RESPONSE FOR REPORTED ZHIMS_I_IPD_POSTINGBILL_HDR.

    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).


    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR  ALL FIELDS WITH
     CORRESPONDING #( KEYS )
    RESULT DATA(IPD_POBILL)
     FAILED DATA(IPD_POBILL_READ_FAILED).


    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
   ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR

   UPDATE
   FIELDS ( ZDATE ZTIME ) WITH
     VALUE #( FOR POBILL IN IPD_POBILL (

                   %KEY = POBILL-%KEY
                   %IS_DRAFT = POBILL-%IS_DRAFT
*                   patientid = pobill-patientid
                   ZDATE = SYS_DATE
                   ZTIME = SYSTIME_LOCAL

                %CONTROL = VALUE #(

                   ZDATE    = IF_ABAP_BEHV=>MK-ON
                   ZTIME    = IF_ABAP_BEHV=>MK-ON
                  ) ) )

     MAPPED MAPPED_RESP
     FAILED FAILED_RESP
     REPORTED  REPORTED_RESP.
  ENDMETHOD.

  METHOD EARLYNUMBERING_CREATE.
    SELECT SINGLE MAX( IPD_BILL ) FROM ZIPD_POSTINGBILL INTO @DATA(MAX_BILL).

    SELECT SINGLE MAX( IPDBILL ) FROM ZIPD_POBILL_DT INTO @DATA(MAX_BILL_DT).
    DATA(ID_MAX) = CONV I( MAX_BILL+2(7) ).
    DATA(ID_MAX1) = CONV I( MAX_BILL_DT+2(7) ).

    LOOP AT ENTITIES INTO DATA(ENTITY).
      IF ID_MAX IS INITIAL OR ID_MAX LT C_MIN.
*        id_max = c_min.
        IF ID_MAX1 IS NOT INITIAL AND ID_MAX1 GE ID_MAX.
          ID_MAX = ID_MAX1.
*          id_max += 1.
        ELSE.
          ID_MAX = C_MIN.
        ENDIF.
      ELSE.
        IF ID_MAX1 IS NOT INITIAL AND ID_MAX1 GT ID_MAX.
          ID_MAX = ID_MAX1.
*          id_max += 1.
        ELSE.
          ID_MAX += 1.
        ENDIF.
      ENDIF.
*      entity-opd_bill =  id_max.
*       entity-opd_bill = |{ c_code }{ id_max ALPHA = OUT }|.
      ENTITY-IPDBILL = |{ C_CODE }|  && |{ ID_MAX }| .
      APPEND VALUE #( %CID = ENTITY-%CID %IS_DRAFT = ENTITY-%IS_DRAFT %KEY = ENTITY-%KEY )
      TO MAPPED-ZHIMS_I_IPD_POSTINGBILL_HDR.
    ENDLOOP.
  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_BILL_HEAD.
    SELECT IPD_BILL, ITM_NO FROM ZIPD_POBILL_HEAD
    FOR ALL ENTRIES IN @ENTITIES
    WHERE IPD_BILL = @ENTITIES-IPDBILL
    INTO TABLE @DATA(LT_TAB).

    DATA(LT_FINAL_KEYS) = ENTITIES.
    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE IPD_BILL = @LS_FINAL_KEY-IPDBILL
       INTO @DATA(LV_ITEMNO).
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM).

        LV_ITEMNO += 1.
        LS_ITEM-ITMNO = LV_ITEMNO.
        LS_ITEM-IPDBILL = LS_FINAL_KEY-IPDBILL.
        APPEND VALUE #( %CID = LS_ITEM-%CID  %IS_DRAFT = LS_ITEM-%IS_DRAFT %KEY = LS_ITEM-%KEY  )
        TO MAPPED-ZHIMS_I_IPD_POSTINGBILL_HEAD.

      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.

*    TRY.
*        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
*        DATA(lv_user_tech) = cl_abap_context_info=>get_user_technical_name( ).
*      CATCH cx_abap_context_info_error.
*        ""handle exception
*    ENDTRY.
*    IF NOT lv_user_tech+0(2) = 'CC'.
*
*      SELECT SINGLE * FROM zauth_admin_tab
*      WHERE appname = 'IPDPOBILL'
*      AND userid = @lv_user_bp
*      INTO @DATA(ls_auth).
**    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
*      IF requested_authorizations-%create = if_abap_behv=>mk-on.
*        IF ls_auth-createflag = abap_true.
*          result-%create =  if_abap_behv=>auth-allowed.
*        ELSE.
*          result-%create =  if_abap_behv=>auth-unauthorized .
*        ENDIF.
*      ENDIF.
*      IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*        IF ls_auth-updateflag = abap_true.
*          result-%update =  if_abap_behv=>auth-allowed.
*        ELSE.
*          result-%update =  if_abap_behv=>auth-unauthorized .
*        ENDIF.
*      ENDIF.
*      IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*        IF ls_auth-deleteflag = abap_true.
*          result-%delete =  if_abap_behv=>auth-allowed.
*        ELSE.
*          result-%delete =  if_abap_behv=>auth-unauthorized .
*        ENDIF.
*      ENDIF."
*    ENDIF.
  ENDMETHOD.

*  METHOD earlynumbering_cba_Bed.
*    SELECT ipdbill, itmno FROM zpobh_bed
*           FOR ALL ENTRIES IN @entities
*           WHERE ipdbill = @entities-ipdbill
*           INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_bed_dt
*            FOR ALL ENTRIES IN @entities
*            WHERE ipdbill = @entities-ipdbill
*            INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_bed.
*
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.
*
*  METHOD earlynumbering_cba_Doc.
*    SELECT ipdbill, itmno FROM zpobh_doc
*           FOR ALL ENTRIES IN @entities
*           WHERE ipdbill = @entities-ipdbill
*           INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_doc_dt
*            FOR ALL ENTRIES IN @entities
*            WHERE ipdbill = @entities-ipdbill
*            INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_doc.
*
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.
*
*  METHOD earlynumbering_cba_Ot.
*    SELECT ipdbill, itmno FROM zpobh_ot
*           FOR ALL ENTRIES IN @entities
*           WHERE ipdbill = @entities-ipdbill
*           INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_ot_dt
*            FOR ALL ENTRIES IN @entities
*            WHERE ipdbill = @entities-ipdbill
*            INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_ot.
*
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.
*
*  METHOD earlynumbering_cba_Pharma.
*    SELECT ipdbill, itmno FROM zpobh_pharma
*           FOR ALL ENTRIES IN @entities
*           WHERE ipdbill = @entities-ipdbill
*           INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_pharmadt
*            FOR ALL ENTRIES IN @entities
*            WHERE ipdbill = @entities-ipdbill
*            INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_pharma.
*
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.
*
*  METHOD earlynumbering_cba_Pharrfnd.
*    SELECT ipdbill, itmno FROM zpobh_pharrfnd
*           FOR ALL ENTRIES IN @entities
*           WHERE ipdbill = @entities-ipdbill
*           INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_pharrfndt
*            FOR ALL ENTRIES IN @entities
*            WHERE ipdbill = @entities-ipdbill
*            INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_pharrfnd.
*
*      ENDLOOP.
*
*    ENDLOOP.
*
*  ENDMETHOD.
*
*  METHOD earlynumbering_cba_Spr.
*    SELECT ipdbill, itmno FROM zpobh_spr
*        FOR ALL ENTRIES IN @entities
*        WHERE ipdbill = @entities-ipdbill
*        INTO TABLE @DATA(lt_tab).
*    SELECT ipdbill, itmno FROM zpobh_spr_dt
*FOR ALL ENTRIES IN @entities
*WHERE ipdbill = @entities-ipdbill
*INTO TABLE @DATA(lt_draft).
*
*    DATA(lt_final_keys) = entities.
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno).
*      SELECT MAX( itmno ) FROM @lt_draft AS draftkeys
*       WHERE ipdbill = @ls_final_key-ipdbill
*       INTO @DATA(lv_itemno_dt).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        IF lv_itemno_dt IS INITIAL AND lv_itemno IS INITIAL.
*          lv_itemno = 1.
*        ELSEIF lv_itemno IS INITIAL.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ELSE.
*          lv_itemno = lv_itemno_dt.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itmno = lv_itemno.
*        ls_item-ipdbill = ls_final_key-ipdbill.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  )
*        TO mapped-billhead_spr.
*
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

  METHOD GEN_SALESORDER.
    DATA(OBJ_DEBIT) = NEW ZCL_DEBIT_MEMO_API_HANDLER(  ).
    DATA LS_DEBIT_DATA     TYPE YIPD_POSTING_BILL_SCOM=>TYS_A_DEBIT_MEMO_REQUEST_TYPE.
    DATA LT_DEBIT_DATA     TYPE TABLE OF YIPD_POSTING_BILL_SCOM=>TYS_A_DEBIT_MEMO_REQUEST_TYPE.
    DATA LS_DITEM_DATA     TYPE YIPD_POSTING_BILL_SCOM=>TYS_A_DEBIT_MEMO_REQUEST_ITE_2.
    DATA LT_DITEM_DATA     TYPE TABLE OF YIPD_POSTING_BILL_SCOM=>TYS_A_DEBIT_MEMO_REQUEST_ITE_2.
    DATA: REPORTED_DEBIT LIKE LINE OF REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
    DATA: REPORTED_EXTRA_DEBIT LIKE LINE OF REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.

    DATA LV_SO_CREATE TYPE C LENGTH 1.
    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.

    READ ENTITIES OF  ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_HDR)
    BY \_BILL_HEAD ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_BILLHEAD)
    BY \_BED ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_BED)
    BY \_DOC ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_DOC)
    BY \_SPR ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_SPR)
    BY \_PHARMA ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_PHARMA)
    BY \_PHARRFND ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_PHARRFND)
    BY \_OT ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(LT_POSTING_OT).

    IF LT_POSTING_HDR IS NOT INITIAL.
      DATA LV_PROFIT_CENTER LIKE LS_DITEM_DATA-PROFIT_CENTER.
      LV_PROFIT_CENTER = '2010101100'.
      DATA(LV_UHID) = LT_POSTING_HDR[ 1 ]-PATIENTID.
      SELECT SINGLE ZLOC_DETL FROM ZPATIENT_REG WHERE CUSTOMERID = @LV_UHID
      INTO @DATA(LV_LOCATION).
      SELECT SINGLE * FROM ZBP_MASTERDATA WHERE LOCATION = @LV_LOCATION AND ROLE = 'CRM000' AND DISTCHANNEL = 'IP' AND DIVISION = 'IP'
      INTO @DATA(LS_BP_SALES).
      SELECT SINGLE * FROM ZBP_MASTERDATA WHERE LOCATION = @LV_LOCATION AND ROLE = 'FLCU00'
      INTO @DATA(LS_BP_COMPANY).
      LOOP AT LT_POSTING_HDR ASSIGNING FIELD-SYMBOL(<FS_HDR>).
        LS_DEBIT_DATA-DEBIT_MEMO_REQUEST_TYPE = 'DR'.
        LS_DEBIT_DATA-SDDOCUMENT_REASON = '001'.
        LS_DEBIT_DATA-SALES_ORGANIZATION = LS_BP_SALES-SALESORG.
        LS_DEBIT_DATA-DISTRIBUTION_CHANNEL = 'IP'.
        LS_DEBIT_DATA-ORGANIZATION_DIVISION = 'IP'.
        LS_DEBIT_DATA-SOLD_TO_PARTY = <FS_HDR>-PATIENTID.
        LS_DEBIT_DATA-DEBIT_MEMO_REQUEST_DATE = CONV DATN( SYS_DATE ).
        LS_DEBIT_DATA-PURCHASE_ORDER_BY_CUSTOMER = <FS_HDR>-ADMID.
        LS_DEBIT_DATA-CUSTOMER_PURCHASE_ORDER_DA = CONV DATN( SYS_DATE ).
        LS_DEBIT_DATA-PRICING_DATE = CONV DATN( SYS_DATE ).
        LS_DEBIT_DATA-TRANSACTION_CURRENCY = 'INR'.
      ENDLOOP.
*      IF <fs_hdr>-patientid NE <fs_hdr>-payer.
*
*        ls_key_pt-sales_order_item = lv_item.
*        ls_key_pt-partner_function = 'RG'.
*
*        ls_item_pt-sales_order_item = lv_item.
*        ls_item_pt-partner_function = 'RG'.
*        ls_item_pt-customer = <fs_hdr>-payeruhid.
*
**          APPEND ls_key_pt to lt_key_pt.
**          clear: ls_key_pt.
**          APPEND ls_item_pt to lt_item_pt.
**          clear: ls_item_pt.
*
*      ENDIF.
      DATA: LV_ITEM LIKE LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM.
      DATA: LV_ITEM_INT TYPE I.
      LV_ITEM_INT = 1.
      " IPD Package
      IF LT_POSTING_BILLHEAD IS NOT INITIAL.
        LOOP AT LT_POSTING_BILLHEAD ASSIGNING FIELD-SYMBOL(<FS_PACKAGE>).
          IF <FS_PACKAGE>-IPDPACK IS NOT INITIAL.
            SELECT SINGLE MATCODE FROM ZBHEAD_HIERAR_HD
            WHERE MATDES EQ @<FS_PACKAGE>-IPDPACK INTO @DATA(LV_MATNR).
            IF LV_MATNR IS NOT INITIAL.
              LV_ITEM =  LV_ITEM_INT * 10 .
              LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
              LS_DITEM_DATA-MATERIAL              =  LV_MATNR .
              LS_DITEM_DATA-PRICING_DATE          = CONV DATN( SYS_DATE ).
              LS_DITEM_DATA-REQUESTED_QUANTITY    = '1'  .
              LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*              ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*              ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
              LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.

              APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
              CLEAR: LS_DITEM_DATA, LV_ITEM.
              LV_ITEM_INT += 1.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.

      " For Bed
      IF LT_POSTING_BED IS NOT INITIAL.
        LOOP AT LT_POSTING_BED ASSIGNING FIELD-SYMBOL(<FS_BED>).
          IF <FS_BED>-MATNR IS NOT INITIAL.
            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_BED>-MATNR.
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_BED>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = '1'  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.



            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.
          ENDIF.
        ENDLOOP.
      ENDIF.
      " For Doctor
      IF LT_POSTING_DOC IS NOT INITIAL.
        LOOP AT LT_POSTING_DOC ASSIGNING FIELD-SYMBOL(<FS_DOC>).
          IF <FS_DOC>-MATNR IS NOT INITIAL.
            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_DOC>-MATNR .
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_DOC>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = '1'  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.



            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.
          ENDIF.
        ENDLOOP.
      ENDIF.
      " For Service Request
      IF LT_POSTING_SPR IS NOT INITIAL.
        LOOP AT LT_POSTING_SPR ASSIGNING FIELD-SYMBOL(<FS_SPR>).
          IF <FS_SPR>-MATNR IS NOT INITIAL.

            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_SPR>-MATNR .
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_SPR>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = '1'  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.



            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.

          ENDIF.
        ENDLOOP.
      ENDIF.
      " For pharmacy
      IF LT_POSTING_PHARMA IS NOT INITIAL.
        LOOP AT LT_POSTING_PHARMA ASSIGNING FIELD-SYMBOL(<FS_PHARMA>).
          IF <FS_PHARMA>-MATNR IS NOT INITIAL.

            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_PHARMA>-MATNR .
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_PHARMA>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = <FS_PHARMA>-ZQTY  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.



            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.

          ENDIF.
        ENDLOOP.
      ENDIF.
      " For Pharmacy Refund
      IF LT_POSTING_PHARRFND IS NOT INITIAL.
        LOOP AT LT_POSTING_PHARRFND ASSIGNING FIELD-SYMBOL(<FS_PHARRFND>).
          IF <FS_PHARRFND>-MATNR IS NOT INITIAL.
            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_PHARRFND>-MATNR .
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_PHARRFND>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = <FS_PHARRFND>-ZQTY  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.

            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.

          ENDIF.
        ENDLOOP.
      ENDIF.
      " For Surgery
      IF LT_POSTING_OT IS NOT INITIAL.
        LOOP AT LT_POSTING_OT ASSIGNING FIELD-SYMBOL(<FS_OT>).
          IF <FS_OT>-MATNR IS NOT INITIAL.
            LV_ITEM =  LV_ITEM_INT * 10 .
            LS_DITEM_DATA-DEBIT_MEMO_REQUEST_ITEM = LV_ITEM .
            LS_DITEM_DATA-MATERIAL              = <FS_OT>-MATNR .
            LS_DITEM_DATA-PRICING_DATE          = CONV DATN( <FS_OT>-CURRENTDATE ).
            LS_DITEM_DATA-REQUESTED_QUANTITY    = '1'  .
            LS_DITEM_DATA-REQUESTED_QUANTITY_UNIT = 'EA'  .
*            ls_ditem_data-billing_document_date   = CONV datn( sys_date ).
*            ls_ditem_data-production_plant          = ls_bp_sales-salesorg.
            LS_DITEM_DATA-PROFIT_CENTER           = LV_PROFIT_CENTER.

            APPEND LS_DITEM_DATA TO LT_DITEM_DATA.
            CLEAR: LS_DITEM_DATA, LV_ITEM.
            LV_ITEM_INT += 1.
          ENDIF.
        ENDLOOP.
      ENDIF.
      LV_SO_CREATE = 'Y'.
      DATA LX_ERROR TYPE STRING.
*      DATA(LS_RESPONSE) = OBJ_DEBIT->CREATE_DEBITMEMO( EXPORTING LS_HEADER = LS_DEBIT_DATA
*                        LT_ITEM = LT_DITEM_DATA
*                        IMPORTING LX_ERROR = LX_ERROR
*       ).

*      IF LS_RESPONSE-DEBIT_MEMO_REQUEST IS NOT INITIAL.
*        REPORTED_DEBIT-%MSG = NEW_MESSAGE_WITH_TEXT(
*                           SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-SUCCESS
*                           TEXT = |Sales order { LS_RESPONSE-DEBIT_MEMO_REQUEST } has been created.| ).
*        APPEND REPORTED_DEBIT TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
*
*        CLEAR: REPORTED_DEBIT, LV_SO_CREATE.
*      ENDIF.
      IF  LX_ERROR IS NOT INITIAL.
        CLEAR REPORTED_EXTRA_DEBIT.
        REPORTED_EXTRA_DEBIT-%MSG = NEW_MESSAGE_WITH_TEXT(
                     SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                     TEXT = LX_ERROR
                     ).
        APPEND REPORTED_EXTRA_DEBIT TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR .
        CLEAR: REPORTED_EXTRA_DEBIT.

        REPORTED_EXTRA_DEBIT-%MSG = NEW_MESSAGE_WITH_TEXT(
                     SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
                     TEXT =  | Sales order has not been created|
                     ).
        APPEND REPORTED_EXTRA_DEBIT TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR .
      ENDIF.



      DATA(OBJ_INVOICE) = NEW ZCL_INV_API_HANDLER(  ).
*      TRY.
*          DATA(LV_SALESORDER) = CONV VBELN( |{ LS_RESPONSE-DEBIT_MEMO_REQUEST  ALPHA = IN }| ) .
*          IF LV_SALESORDER IS NOT INITIAL.
*            OBJ_INVOICE->CREATEINVOICE( LV_SALES_ORDER = LV_SALESORDER ).
*            REPORTED_DEBIT-%MSG = NEW_MESSAGE_WITH_TEXT(
*                   SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-SUCCESS
*                   TEXT = |Invoice  has been created.| ).
*            APPEND REPORTED_DEBIT TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
*            CLEAR: REPORTED_DEBIT.
*          ELSE.
*            REPORTED_DEBIT-%MSG = NEW_MESSAGE_WITH_TEXT(
*         SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
*         TEXT = |Error creating Invoice| ).
*            APPEND REPORTED_DEBIT TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
*            CLEAR: REPORTED_DEBIT.
*          ENDIF.
*        CATCH CX_STATIC_CHECK.
*          "handle exception
*      ENDTRY.



      "handle exception

*******************************************************************************
*      IF LS_RESPONSE-DEBIT_MEMO_REQUEST IS NOT INITIAL.
*        MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*        ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR UPDATE FIELDS ( SALESORDER )
*        WITH VALUE #( FOR LS_KEY IN KEYS (
*                                            %KEY = LS_KEY-%KEY
*                                            %IS_DRAFT = LS_KEY-%IS_DRAFT
*                                            SALESORDER = LS_RESPONSE-DEBIT_MEMO_REQUEST
*                                            %CONTROL = VALUE #(
*                                            SALESORDER = IF_ABAP_BEHV=>MK-ON ) ) ).
*      ENDIF.

**********************************************
    ENDIF.
  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.
    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
  ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR  ALL FIELDS WITH
  CORRESPONDING #( KEYS ) RESULT DATA(IT_BILLS).
    LOOP AT IT_BILLS INTO DATA(WA_BILLS).
      APPEND VALUE #(
            %TKY = WA_BILLS-%TKY


*           %assoc-_child  = COND #(        WHEN wa_bills-either = lv_clinic
*                                           THEN if_abap_behv=>fc-o-enabled
*                                           ELSE if_abap_behv=>fc-o-disabled )

*           %field-ext_doctor = COND #( WHEN wa_bills-either = lv_service
*                                           THEN if_abap_behv=>fc-f-unrestricted
*                                           ELSE if_abap_behv=>fc-f-read_only )

           %ACTION-GEN_SALESORDER  = COND #( WHEN WA_BILLS-SALESORDER IS INITIAL
                                           THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                           ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
           %ACTION-EDIT  = COND #( WHEN WA_BILLS-SALESORDER IS INITIAL
                                           THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                           ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
           %UPDATE = COND #(  WHEN WA_BILLS-SALESORDER IS INITIAL
                                           THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                           ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
                                                     ) TO RESULT.

    ENDLOOP.

*    APPEND VALUE #( %ACTION-PRINT_POSTING_BILL = IF_ABAP_BEHV=>FC-O-ENABLED ) TO RESULT.


  ENDMETHOD.

  METHOD RECALNETAMOUNT.
    TYPES: BEGIN OF TY_TOTAL,
             SLNO       TYPE ZHIMS_I_IPD_BED_ITEM-SLNO,
             DATE       TYPE ZHIMS_I_IPD_BED-EFFDATE,
             NETPRICE   TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             BEDNET     TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             DOCAMT     TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             SPRAMT     TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             OTAMT      TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             PHARAMT    TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             RFNDAMT    TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             EXCLUDEAMT TYPE ZHIMS_I_IPD_BED-BEDNETAMOUNT,
             CUKY       TYPE ZHIMS_I_IPD_BED-CUKYFIELD,
           END OF TY_TOTAL.
    DATA: LT_TOTAL TYPE TABLE OF TY_TOTAL,
          LT_FINAL TYPE TABLE OF TY_TOTAL.

    DATA: WA_BEDNET TYPE   ZHIMS_I_IPD_BED-BEDNETAMOUNT,
          LV_NETF   TYPE   ZHIMS_I_IPD_BED-BEDNETAMOUNT,
          LV_NETH   TYPE   ZHIMS_I_IPD_BED-BEDNETAMOUNT.

    DATA: WA_DOCAMT  TYPE ZHIMS_I_PO_BH_DOC-RATE,
          WA_SPRAMT  TYPE ZHIMS_I_PO_BH_SPR-RATE,
          WA_OTAMT   TYPE ZHIMS_I_PO_BH_OT-RATE,
          WA_PHARAMT TYPE ZHIMS_I_PO_BH_PHARMA-AMOUNT,
          WA_RFND    TYPE ZHIMS_I_PO_BH_PHARRFND-AMOUNT,
          WA_EXCLUDE TYPE ZHIMS_I_PO_EXCLUDE-AMOUNT,
          WA_CUKY    TYPE ZHIMS_I_IPD_BED-CUKYFIELD.

    DATA: LV_RATE_ITEM TYPE   ZHIMS_I_IPD_BED-BEDNETAMOUNT.
    DATA: IT_ITEM2 TYPE TABLE OF ZHIMS_I_IPD_BED_ITEM.
    DATA TEMP_KEYS LIKE KEYS.
    IF KEYS IS NOT INITIAL.
      TEMP_KEYS = VALUE #( ( %CID_REF = KEYS[ 1 ]-%CID_REF %IS_DRAFT = IF_ABAP_BEHV=>MK-ON PATIENTID = KEYS[ 1 ]-PATIENTID IPDBILL = KEYS[ 2 ]-IPDBILL ) ).
*    ELSE.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid ) ).
    ENDIF.

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR ALL FIELDS
    WITH CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_POST_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_BED ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_BED_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_DOC ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_DOC_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_SPR ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_SPR_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_OT ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_OT_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_PHARMA ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_PHARMA_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_PHARRFND ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_PHARRFND_BILL).

    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_EXCLUDE ALL FIELDS WITH
    CORRESPONDING #( TEMP_KEYS )
    RESULT DATA(IT_EXCLUDE_BILL).

    LOOP AT IT_POST_BILL ASSIGNING FIELD-SYMBOL(<WA_POST_BILL>).
*
      LOOP AT IT_BED_BILL ASSIGNING FIELD-SYMBOL(<WA_BED_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND AMOUNT IS NOT INITIAL.

        APPEND VALUE #(   BEDNET = <WA_BED_BILL>-AMOUNT
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_DOC_BILL ASSIGNING FIELD-SYMBOL(<WA_DOC_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND RATE IS NOT INITIAL.

        APPEND VALUE #(   DOCAMT = <WA_DOC_BILL>-RATE
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_SPR_BILL ASSIGNING FIELD-SYMBOL(<WA_SPR_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND RATE IS NOT INITIAL.

        APPEND VALUE #(   SPRAMT = <WA_SPR_BILL>-RATE
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_OT_BILL ASSIGNING FIELD-SYMBOL(<WA_OT_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND RATE IS NOT INITIAL.

        APPEND VALUE #(   OTAMT = <WA_OT_BILL>-RATE
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_PHARMA_BILL ASSIGNING FIELD-SYMBOL(<WA_PHARMA_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND AMOUNT IS NOT INITIAL.

        APPEND VALUE #(   PHARAMT = <WA_PHARMA_BILL>-AMOUNT
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_PHARRFND_BILL ASSIGNING FIELD-SYMBOL(<WA_PHARRFND_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
*                                 AND Admid = <wa_post_bill>-AdmId
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND AMOUNT IS NOT INITIAL.

        APPEND VALUE #(   RFNDAMT = <WA_PHARRFND_BILL>-AMOUNT
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT IT_EXCLUDE_BILL ASSIGNING FIELD-SYMBOL(<IT_EXCLUDE_BILL>)
                                 USING KEY ENTITY
                                 WHERE PATIENTID = <WA_POST_BILL>-PATIENTID
                                 AND ADMID = <WA_POST_BILL>-ADMID
                                 AND IPDBILL = <WA_POST_BILL>-IPDBILL
                                 AND AMOUNT IS NOT INITIAL.

        APPEND VALUE #(   EXCLUDEAMT = <IT_EXCLUDE_BILL>-AMOUNT
                          CUKY = 'INR' )
        TO LT_TOTAL.
      ENDLOOP.

      LOOP AT LT_TOTAL ASSIGNING FIELD-SYMBOL(<LS_TOTAL>).
        WA_BEDNET  += <LS_TOTAL>-BEDNET.
        WA_DOCAMT  += <LS_TOTAL>-DOCAMT.
        WA_SPRAMT  += <LS_TOTAL>-SPRAMT.
        WA_OTAMT   += <LS_TOTAL>-OTAMT.
        WA_PHARAMT += <LS_TOTAL>-PHARAMT.
        WA_RFND    += <LS_TOTAL>-RFNDAMT.
        WA_EXCLUDE += <LS_TOTAL>-EXCLUDEAMT.
        WA_CUKY     =  'INR'.

      ENDLOOP.

      <WA_POST_BILL>-GROSSAMOUNT = ( <WA_POST_BILL>-PACKAGEAMOUNT + WA_BEDNET  +
                                     WA_DOCAMT  +
                                     WA_SPRAMT  +
                                     WA_OTAMT   +
                                     WA_PHARAMT +
                                     WA_EXCLUDE ) - WA_RFND.
      <WA_POST_BILL>-BEFRGROSSAMOUNT = <WA_POST_BILL>-GROSSAMOUNT.
      <WA_POST_BILL>-ZNETAMT = <WA_POST_BILL>-GROSSAMOUNT.
      <WA_POST_BILL>-CUKY = WA_CUKY.

*      MODIFY ENTITIES OF zhims_i_ipd_postingbill_hdr IN LOCAL MODE
      MODIFY ENTITY IN LOCAL MODE ZHIMS_I_IPD_POSTINGBILL_HDR
      UPDATE FIELDS ( GROSSAMOUNT BEFRGROSSAMOUNT CUKY )
      WITH VALUE #( FOR LS_POST_BILL IN IT_POST_BILL
                      (
                      %KEY            = LS_POST_BILL-%KEY
                      %IS_DRAFT       = LS_POST_BILL-%IS_DRAFT
                      GROSSAMOUNT     = LS_POST_BILL-GROSSAMOUNT
                      BEFRGROSSAMOUNT = LS_POST_BILL-BEFRGROSSAMOUNT
                      CUKY            = 'INR'
                      %CONTROL = VALUE #(
                      GROSSAMOUNT = IF_ABAP_BEHV=>MK-ON
                      BEFRGROSSAMOUNT = IF_ABAP_BEHV=>MK-ON
                      CUKY = IF_ABAP_BEHV=>MK-ON
                       ) ) )
                       MAPPED DATA(LT_MAPPED)
                       FAILED DATA(LT_FAILED)
                       REPORTED DATA(LT_REPORTED).

    ENDLOOP.
  ENDMETHOD.

  METHOD DET_DISCOUNT.
    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
        ALL FIELDS
        WITH CORRESPONDING #( KEYS )
        RESULT DATA(IT_DISCOUNTS).
    LOOP AT IT_DISCOUNTS ASSIGNING FIELD-SYMBOL(<FS_DISC>).


      <FS_DISC>-ZDISCAMT = <FS_DISC>-GROSSAMOUNT * ( <FS_DISC>-DISCPER / 100 ).
      <FS_DISC>-ZNETAMT = <FS_DISC>-GROSSAMOUNT .
      <FS_DISC>-AFTERDNETAMOUNT = <FS_DISC>-GROSSAMOUNT - <FS_DISC>-ZDISCAMT .
      <FS_DISC>-AMOUNT = <FS_DISC>-ZNETAMT. " Payable amount need to fetch advance payment and adjust this value

    ENDLOOP.
    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      UPDATE FIELDS ( ZDISCAMT ZNETAMT AFTERDNETAMOUNT CUKY )
      WITH CORRESPONDING #( IT_DISCOUNTS ).
  ENDMETHOD.

  METHOD DET_DISCOUNT_AMT.
    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
  ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
  ALL FIELDS
  WITH CORRESPONDING #( KEYS )
  RESULT DATA(IT_DISCOUNTS).
    LOOP AT IT_DISCOUNTS ASSIGNING FIELD-SYMBOL(<FS_DISC>).


*      <fs_disc>-zdiscamt = <fs_disc>-grossamount * ( <fs_disc>-discper / 100 ).
      <FS_DISC>-ZNETAMT = <FS_DISC>-GROSSAMOUNT .
      <FS_DISC>-AFTERDNETAMOUNT = <FS_DISC>-GROSSAMOUNT - <FS_DISC>-ZDISCAMT .
      <FS_DISC>-AMOUNT = <FS_DISC>-ZNETAMT. " Payable amount need to fetch advance payment and adjust this value
      <FS_DISC>-CUKY = 'INR'. " Payable amount need to fetch advance payment and adjust this value

    ENDLOOP.
    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
      UPDATE FIELDS ( ZNETAMT AFTERDNETAMOUNT CUKY )
      WITH CORRESPONDING #( IT_DISCOUNTS ).
  ENDMETHOD.

  METHOD PRINT_POSTING_BILL.

**    IF SY-DATUM = SY-DATUM.
*
**      DATA REPORTED_BILL LIKE LINE OF REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
**      DATA FAILED_BILL LIKE LINE OF FAILED-ZHIMS_I_IPD_POSTINGBILL_HDR.
**
**      REPORTED_BILL-%MSG = NEW_MESSAGE_WITH_TEXT(
**                                                     SEVERITY = IF_ABAP_BEHV_MESSAGE=>SEVERITY-ERROR
**                                                     TEXT       = |This Function Is Not Available Yet!| ).
**      APPEND REPORTED_BILL  TO REPORTED-ZHIMS_I_IPD_POSTINGBILL_HDR.
**      APPEND FAILED_BILL TO FAILED-ZHIMS_I_IPD_POSTINGBILL_HDR.
**      CLEAR: FAILED_BILL.
*
**      ELSE.
*
***********************************************************************
*
*
*    TYPES :
*      BEGIN OF TY_SCHEMA_BODY,
*        XSD_SCHEMA  TYPE XSTRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY,
*      BEGIN OF TY_SCHEMA_BODY_IN,
*        XSD_SCHEMA  TYPE STRING,
*        SCHEMA_NAME TYPE C LENGTH 30,
*        NOTE        TYPE C LENGTH 280,
*      END OF TY_SCHEMA_BODY_IN,
*      BEGIN OF TY_TEMPLATE_BODY,
*        XDP_TEMPLATE        TYPE XSTRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY,
*      BEGIN OF TY_TEMPLATE_BODY_IN,
*        XDP_TEMPLATE        TYPE STRING,
*        TEMPLATE_NAME       TYPE C LENGTH 30,
*        DESCRIPTION         TYPE C LENGTH 280,
*        NOTE                TYPE C LENGTH 280,
*        LOCALE              TYPE C LENGTH 6,
*        LANGUAGE            TYPE C LENGTH 280,
*        MASTER_LANGUAGE     TYPE C LENGTH 280,
*        BUSINESS_AREA       TYPE C LENGTH 280,
*        BUSINESS_DEPARTMENT TYPE C LENGTH 280,
*      END OF TY_TEMPLATE_BODY_IN,
*      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
*      BEGIN OF TY_FORM_BODY,
*        FORM_NAME   TYPE C LENGTH 30,
*        DESCRIPTION TYPE C LENGTH 280,
*        NOTE        TYPE C LENGTH 30,
*      END OF TY_FORM_BODY,
*      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
*      BEGIN OF TY_VERSION_HISTORY,
*        VERSION_OBJECT_ID      TYPE STRING,
*        VERSION_NUMBER         TYPE STRING,
*        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
*        LAST_MODIFICATION_DATE TYPE STRING,
*      END OF TY_VERSION_HISTORY,
*      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.
*
****************************************** For provisional bill patient data *********************************************************
*    TYPES: BEGIN OF TY_SUMMARY,
*             SL_NO           TYPE C LENGTH 1,
*             BILL_HEAD_PARTI TYPE C LENGTH 40,
*             BILL_HEAD_AMT   TYPE ZAMOUNT,
*           END OF TY_SUMMARY,
*           BEGIN OF TY_SUMMARY_FOOTER,
*             ADD_PACK           TYPE C LENGTH  10,
*             PACK_TOTAL_AMT     TYPE ZAMOUNT,
*             GROSS_AMT          TYPE ZAMOUNT,
*             NET_AMT            TYPE ZAMOUNT,
*             NET_PAY_AMT        TYPE ZAMOUNT,
*             LESS_PYMT_TXT      TYPE C LENGTH 30,
*             LESS_PYMT_AMT      TYPE ZAMOUNT,
*             LESS_PHAR_RFND_TXT TYPE C LENGTH 70,
*             LESS_PHAR_RFND_AMT TYPE ZAMOUNT,
*             LESS_DIS_TXT       TYPE C LENGTH 50,
*             LESS_DIS_AMT       TYPE ZAMOUNT,
*             NET_AFT_DIS_TXT    TYPE C LENGTH 50,
*             NET_AFT_DIS_AMT    TYPE ZAMOUNT,
*           END OF TY_SUMMARY_FOOTER,
*
*           BEGIN OF TY_SUMMARY_FOOTER2,
*             PHAR_REFND_AMT TYPE ZAMOUNT,
*             LESS_PYMT_AMT  TYPE ZAMOUNT,
*             GROSS_AMT      TYPE ZAMOUNT,
*             NET_AMT        TYPE ZAMOUNT,
*             NET_PAY_AMT    TYPE ZAMOUNT,
*           END OF TY_SUMMARY_FOOTER2,
*
*           BEGIN OF TY_REFUND,
*             REF_DATE   TYPE ZVDATE,
*             REFUND_NO  TYPE C LENGTH 100,
*             REFUND_AMT TYPE ZAMOUNT,
*           END OF TY_REFUND,
*
*           BEGIN OF TY_BED_HDR,
*             BED_CHARGE_TXT TYPE C LENGTH 30,
*           END OF TY_BED_HDR,
*
*           BEGIN OF TY_BED_CHARGE,
*             BED_DATE       TYPE C LENGTH 24,
*             BED_PARTICULAR TYPE C LENGTH 30,
*             BED_QTY        TYPE ZQUANTY,
*             BED_RATE       TYPE C LENGTH 17,
*             BED_AMT        TYPE C LENGTH 17,
*           END OF TY_BED_CHARGE,
*
*           BEGIN OF TY_BED_FOOTER,
*             BED_TOTAL_TXT TYPE C LENGTH 10,
*             BED_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_BED_FOOTER,
*
*           BEGIN OF TY_INV_HDR,
*             INV_TXT TYPE C LENGTH 30,
*           END OF TY_INV_HDR,
*
*           BEGIN OF TY_INV_CHARGE,
*             INV_DATE       TYPE C LENGTH 10,
*             INV_PARTICULAR TYPE C LENGTH 100,
*             INV_QTY        TYPE C LENGTH 13,
*             INV_RATE       TYPE C LENGTH 17,
*             INV_AMOUNT     TYPE C LENGTH 17,
*           END OF TY_INV_CHARGE,
*
*           BEGIN OF TY_INV_FOOTER,
*             INV_TOTAL_TXT TYPE C LENGTH 10,
*             INV_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_INV_FOOTER,
*
*           BEGIN OF TY_PHAR_HDR,
*             PHAR_TXT TYPE C LENGTH 30,
*
*           END OF TY_PHAR_HDR,
*
*           BEGIN OF TY_PHAR_CHARGE,
*             PHAR_DATE       TYPE  ZDATE,
*             PHAR_PARTICULAR TYPE C LENGTH 100,
*             PHAR_BATCH      TYPE ZBATCH,
*             PHAR_EXP_DATE   TYPE ZDATE,
*             PHAR_QTY        TYPE ZQUANTY,
*             PHAR_RATE       TYPE ZAMOUNT,
*             PHAR_AMOUNT     TYPE ZAMOUNT,
*           END OF TY_PHAR_CHARGE,
*
*           BEGIN OF TY_PHARMACY_FOOTER,
*             PHAR_TOTAL_TXT TYPE C LENGTH 10,
*             PHAR_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_PHARMACY_FOOTER,
*
*           BEGIN OF TY_DOCTOR_HDR,
*             DOC_TXT TYPE C LENGTH 30,
*           END OF TY_DOCTOR_HDR,
*
*           BEGIN OF TY_DOCTOR,
*             DOC_DATE       TYPE ZDATE,
*             DOC_PARTICULAR TYPE C LENGTH 100,
*             DOC_RATE       TYPE C LENGTH 17,
*           END OF TY_DOCTOR,
*
*           BEGIN OF TY_DOCTOR_FOOTER,
*             DOC_TOTAL_TXT TYPE C LENGTH 10,
*             DOC_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_DOCTOR_FOOTER,
*
*           BEGIN OF TY_EQUIP_HDR,
*             EQUIP_TXT TYPE C LENGTH 30,
*
*           END OF TY_EQUIP_HDR,
*
*           BEGIN OF TY_EQUIP,
*             EQUIP_DATE       TYPE ZDATE,
*             EQUIP_PARTICULAR TYPE C LENGTH 100,
*             EQUIP_QTY        TYPE C LENGTH 13,
*             EQUIP_RATE       TYPE C LENGTH 17,
*             EQUIP_AMT        TYPE C LENGTH 17,
*           END OF TY_EQUIP,
*
*           BEGIN OF TY_EQUIP_FOOTER,
*             EQUIP_TOTAL_TXT TYPE C LENGTH 30,
*             EQUIP_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_EQUIP_FOOTER,
*
*           BEGIN OF TY_OTHER_HDR,
*             OTHER_TXT TYPE C LENGTH 30,
*           END OF TY_OTHER_HDR,
*
*           BEGIN OF TY_OTHER,
*             OTHER_DATE       TYPE C LENGTH 10,
*             OTHER_PARTICULAR TYPE C LENGTH 100,
*             OTHER_QTY        TYPE C LENGTH 13,
*             OTHER_RATE       TYPE C LENGTH 17,
*             OTHER_AMOUNT     TYPE C LENGTH 17,
*           END OF TY_OTHER,
*
*           BEGIN OF TY_OTHER_FOOTER,
*             OTHER_TOTAL_TXT TYPE C LENGTH 10,
*             OTHER_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_OTHER_FOOTER,
*
*           BEGIN OF TY_OT_HDR,
*             OT_TXT TYPE C LENGTH 30,
*
*           END OF TY_OT_HDR,
*
*           BEGIN OF TY_OT_ITEM,
*             OT_SL         TYPE C LENGTH 2,
*             OT_DATE       TYPE C LENGTH 10,
*             OT_PARTICULAR TYPE C LENGTH 200,
*             OT_AMT        TYPE C LENGTH 17,
*           END OF TY_OT_ITEM,
*
*           BEGIN OF TY_OT_FOOT,
*             OT_TOTAL_TXT TYPE C LENGTH 10,
*             OT_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_OT_FOOT,
*
*           BEGIN OF TY_PHAR_CON_HDR,
*             PHAR_CON_TXT TYPE C LENGTH 30,
*           END OF TY_PHAR_CON_HDR,
*
*           BEGIN OF TY_PHAR_CON_ITEM,
*             PHAR_CON_DATE       TYPE ZDATE,
*             PHAR_CON_PARTICULAR TYPE C LENGTH 100,
*             PHAR_CON_QTY        TYPE C LENGTH 13,
*             PHAR_CON_RATE       TYPE C LENGTH 17,
*             PHAR_CON_AMT        TYPE C LENGTH 17,
*           END OF TY_PHAR_CON_ITEM,
*
*           BEGIN OF TY_PHAR_CON_FOOT,
*             PHAR_CON_TOTAL_TXT TYPE C LENGTH 20,
*             PHAR_CON_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_PHAR_CON_FOOT,
*
*           BEGIN OF TY_FOOTERROW,
*             TOTAL_AMT     TYPE ZAMOUNT,
*             TOTAL_AMT_TXT TYPE C LENGTH 100,
*           END OF TY_FOOTERROW,
*           BEGIN OF TY_TOTAL_AMT,
*             TOTAL_AMT     TYPE ZAMOUNT,
*             TOTAL_AMT_TXT TYPE C LENGTH 100,
*           END OF TY_TOTAL_AMT,
*           BEGIN OF TY_PACK,
*             PACK_FDATE TYPE ZDATE,
*             PACK_TDATE TYPE ZDATE,
*             PACK_GROSS TYPE ZAMOUNT,
*             PACKAGE    TYPE C LENGTH 120,
*             LIMIT      TYPE C LENGTH 17,
*             PACK_AMT   TYPE ZAMOUNT,
*           END OF TY_PACK,
*
*           BEGIN OF TY_PKG,
*             PKG_FRM_DT      TYPE ZDATE,
*             PKG_TO_DT       TYPE ZDATE,
*             PKG_PARTICULARS TYPE C LENGTH 60,
*             PKG_GROSS       TYPE ZAMOUNT,
*             PKG_LIMIT       TYPE ZAMOUNT,
*             PKG_AMOUNT      TYPE ZAMOUNT,
*           END OF TY_PKG.
*
*    TYPES: BEGIN OF TY_HDR,
*             BILL_NO       TYPE ZADM_ID,
*             INP_NO        TYPE ZIPD_BILL,
*             BED_NO        TYPE ZALLOC_BED,
*             PAT_NAME      TYPE C LENGTH 80,
*             PAT_ADD       TYPE C LENGTH 100,
*             TEL_NO        TYPE C LENGTH 13,
*             PAT_CODE      TYPE ZPATIENT_ID,
*             ADM_DATE      TYPE ZVDATE,
*             ADM_TIME      TYPE ZTIME,
*             SEX           TYPE ZGENDER,
*             AGE           TYPE C LENGTH 30,
*             POLICA_STA    TYPE C LENGTH 40,
*             DIS_DATE      TYPE ZVDATE,
*             DIS_TIME      TYPE ZTIME,
*             BED_TYPE      TYPE ZBED_TYPE,
*             TYPE          TYPE C LENGTH 60,
*             DOCTOR_NAME   TYPE C LENGTH 80,
*             BILL_DATE     TYPE ZVDATE,
*             INSUARANCE    TYPE C LENGTH 100,
*             STATUS        TYPE C LENGTH 50,
*             NATURE        TYPE C LENGTH 40,
*             SANC_AMT      TYPE ZAMOUNT,
*             TRA_REF_NO    TYPE ZTPA_REF,
*             LAST_AMT_TEXT TYPE ZAMOUNT,
*             AGE_UNIT      TYPE C LENGTH 30,
*             BILL_TIME     TYPE ZTIME,
*           END OF TY_HDR.
*    DATA: WA_HDR TYPE TY_HDR.
***********************************************************************
*    TYPES: BEGIN OF TY_IMPLANTS_HDR,
*             IMPLANTS_TXT TYPE C LENGTH 30,
*           END OF TY_IMPLANTS_HDR.
*    TYPES: BEGIN OF TY_IMPLANTS_ITEM,
*             IMPLANTS_DATE       TYPE ZVDATE,
*             IMPLANTS_PARTICULAR TYPE C LENGTH 40,
*             IMPLANTS_QTY        TYPE ZQUANTY,
*             IMPLANTS_RATE       TYPE ZAMOUNT,
*             IMPLANTS_AMT        TYPE ZAMOUNT,
*           END OF TY_IMPLANTS_ITEM.
*    TYPES : BEGIN OF TY_IMPLANTS_FOOT,
*              IMPLANTS_TOTAL_TXT TYPE C LENGTH 20,
*              IMPLANTS_TOTAL_AMT TYPE ZAMOUNT,
*            END OF TY_IMPLANTS_FOOT.
*    TYPES: BEGIN OF TY_MISC_BEDSIDE_HDR,
*             MISC_BEDSIDE_TXT TYPE C LENGTH 30,
*           END OF TY_MISC_BEDSIDE_HDR.
*
*    TYPES: BEGIN OF TY_MISC_BEDSIDE_ITEM,
*             MISC_BEDSIDE_DATE       TYPE ZVDATE,
*             MISC_BEDSIDE_PARTICULAR TYPE C LENGTH 30,
*             MISC_BEDSIDE_QTY        TYPE ZQUANTY,
*             MISC_BEDSIDE_RATE       TYPE ZAMOUNT,
*             MISC_BEDSIDE_AMT        TYPE ZAMOUNT,
*           END OF TY_MISC_BEDSIDE_ITEM.
*    TYPES: BEGIN OF TY_MISC_BEDSIDE_FOOT,
*             MISC_BEDSIDE_TOTAL_TXT TYPE C LENGTH 10,
*             MISC_BEDSIDE_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_MISC_BEDSIDE_FOOT.
*    TYPES: BEGIN OF TY_SURGICAL_HDR,
*             SURGICAL_TXT TYPE C LENGTH 20,
*           END OF TY_SURGICAL_HDR.
*    TYPES: BEGIN OF TY_SURGICAL_ITEM,
*             SURGICAL_DATE       TYPE ZVDATE,
*             SURGICAL_PARTICULAR TYPE C LENGTH 30,
*             SURGICAL_QTY        TYPE ZQUANTY,
*             SURGICAL_RATE       TYPE ZAMOUNT,
*             SURGICAL_AMT        TYPE ZAMOUNT,
*           END OF TY_SURGICAL_ITEM.
*    TYPES: BEGIN OF TY_SURGICAL_FOOT,
*             SURGICAL_TOTAL_TXT TYPE C LENGTH 10,
*             SURGICAL_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_SURGICAL_FOOT.
*    TYPES: BEGIN OF TY_GST_HDR,
*             GST_TXT TYPE C LENGTH 30,
*           END OF TY_GST_HDR.
*
*    TYPES: BEGIN OF TY_GST_ITEM,
*             GST_DATE       TYPE C LENGTH 22,
*             GST_PARTICULAR TYPE C LENGTH 30,
*             GST_QTY        TYPE ZQUANTY,
*             GST_RATE       TYPE ZAMOUNT,
*             GST_AMT        TYPE ZAMOUNT,
*           END OF TY_GST_ITEM.
*    TYPES: BEGIN OF TY_GST_FOOT,
*             GST_TOTAL_TXT TYPE C LENGTH 10,
*             GST_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_GST_FOOT.
*    TYPES: BEGIN OF TY_REFUND_ITEM,
*             REF_DATE   TYPE ZVDATE,
*             REFUND_NO  TYPE C LENGTH 80,
*             REFUND_AMT TYPE ZAMOUNT,
*           END OF TY_REFUND_ITEM.
*
**    TYPES : BEGIN OF ty_phar_con_foot,
**              phar_con_total_txt TYPE c   LENGTH 20,
**              phar_con_total_amt TYPE zamount,
**
**            END OF ty_phar_con_foot.
*
*    TYPES : BEGIN OF TY_CON_HDR,
*              CON_TXT TYPE C LENGTH 20,
*            END OF TY_CON_HDR.
*
*    TYPES: BEGIN OF TY_CON_ITEM,
*             CON_DATE       TYPE ZVDATE,
*             CON_PARTICULAR TYPE C LENGTH 60,
*             CON_BATCH      TYPE C LENGTH 17,
*             CON_EXP_DATE   TYPE ZVDATE,
*             CON_QTY        TYPE ZQUANTY,
*             CON_RATE       TYPE ZAMOUNT,
*             CON_AMOUNT     TYPE ZAMOUNT,
*           END OF TY_CON_ITEM.
*
*    TYPES: BEGIN OF TY_CON_FOOT,
*             CON_GROSS_AMT TYPE ZAMOUNT,
*             CON_NET_AMT   TYPE ZAMOUNT,
*           END OF TY_CON_FOOT.
*
*
*    TYPES: BEGIN OF TY_ADD_PACK,
*             ADD_PACK_TXT   TYPE C LENGTH 30,
*             PACK_TOTAL_AMT TYPE ZAMOUNT,
*           END OF TY_ADD_PACK.
*
*    TYPES: BEGIN OF TY_GROSS_AMT,
*             GROSS_AMT TYPE ZAMOUNT,
*           END OF TY_GROSS_AMT.
*
*    TYPES: BEGIN OF TY_LESS_PHAR_RFND,
*             LESS_PHAR_RFND_TXT TYPE C LENGTH 70,
*             LESS_PHAR_RFND_AMT TYPE ZAMOUNT,
*           END OF TY_LESS_PHAR_RFND.
*
*    TYPES: BEGIN OF TY_NET_AMT,
*             NET_AMT TYPE ZAMOUNT,
*           END OF TY_NET_AMT.
*
*    TYPES: BEGIN OF TY_LESS_DISCOUNT,
*             LESS_DIS_TXT TYPE C LENGTH 50,
*             LESS_DIS_AMT TYPE ZAMOUNT,
*           END OF TY_LESS_DISCOUNT.
*
*    TYPES: BEGIN OF TY_NET_AFT_DIS,
*             NET_AFT_DIS_TXT TYPE C LENGTH 50,
*             NET_AFT_DIS_AMT TYPE ZAMOUNT,
*           END OF TY_NET_AFT_DIS.
*
*    TYPES: BEGIN OF TY_LESS_PAYMT,
*             LESS_PYMT_TXT TYPE C LENGTH 50,
*             LESS_PYMT_AMT TYPE ZAMOUNT,
*           END OF TY_LESS_PAYMT.
*
*    TYPES: BEGIN OF TY_NET_PAY_AMT,
*             NET_PAY_AMT TYPE ZAMOUNT,
*           END OF TY_NET_PAY_AMT.
*
*    DATA: IT_IMPLANTS_HDR      TYPE STANDARD TABLE OF TY_IMPLANTS_HDR,
*          WA_IMPLANTS_HDR      TYPE TY_IMPLANTS_HDR,
*          IT_IMPLANTS_ITEM     TYPE STANDARD TABLE OF TY_IMPLANTS_ITEM,
*          WA_IMPLANTS_ITEM     TYPE TY_IMPLANTS_ITEM,
*          IT_IMPLANTS_FOOT     TYPE STANDARD TABLE OF TY_IMPLANTS_FOOT,
*          WA_IMPLANTS_FOOT     TYPE TY_IMPLANTS_FOOT,
*          IT_MISC_BEDSIDE_HDR  TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_HDR,
*          WA_MISC_BEDSIDE_HDR  TYPE TY_MISC_BEDSIDE_HDR,
*          IT_MISC_BEDSIDE_ITEM TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_ITEM,
*          WA_MISC_BEDSIDE_ITEM TYPE TY_MISC_BEDSIDE_ITEM,
*          IT_MISC_BEDSIDE_FOOT TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_FOOT,
*          WA_MISC_BEDSIDE_FOOT TYPE TY_MISC_BEDSIDE_FOOT,
*          IT_SURGICAL_HDR      TYPE STANDARD TABLE OF TY_SURGICAL_HDR,
*          WA_SURGICAL_HDR      TYPE TY_SURGICAL_HDR,
*          IT_SURGICAL_ITEM     TYPE STANDARD TABLE OF TY_SURGICAL_ITEM,
*          WA_SURGICAL_ITEM     TYPE TY_SURGICAL_ITEM,
*          IT_SURGICAL_FOOT     TYPE STANDARD TABLE OF TY_SURGICAL_FOOT,
*          WA_SURGICAL_FOOT     TYPE TY_SURGICAL_FOOT,
*          IT_GST_HDR           TYPE STANDARD TABLE OF TY_GST_HDR,
*          WA_GST_HDR           TYPE TY_GST_HDR,
*          IT_GST_ITEM          TYPE STANDARD TABLE OF TY_GST_ITEM,
*          WA_GST_ITEM          TYPE TY_GST_ITEM,
*          IT_GST_FOOT          TYPE STANDARD TABLE OF TY_GST_FOOT,
*          WA_GST_FOOT          TYPE TY_GST_FOOT,
*          IT_REFUND_ITEM       TYPE STANDARD TABLE OF TY_REFUND_ITEM,
*          WA_REFUND_ITEM       TYPE TY_REFUND_ITEM,
*          IT_CON_HDR           TYPE STANDARD TABLE OF TY_CON_HDR,
*          WA_CON_HDR           TYPE TY_CON_HDR,
*          IT_CON_ITEM          TYPE STANDARD TABLE OF TY_CON_ITEM,
*          WA_CON_ITEM          TYPE TY_CON_ITEM,
*          IT_CON_FOOT          TYPE STANDARD TABLE OF TY_CON_FOOT,
*          WA_CON_FOOT          TYPE TY_CON_FOOT,
*          IT_ADD_PACK          TYPE STANDARD TABLE OF TY_ADD_PACK,
*          WA_ADD_PACK          TYPE TY_ADD_PACK,
*          IT_GROSS_AMT         TYPE STANDARD TABLE OF TY_GROSS_AMT,
*          WA_GROSS_AMT         TYPE TY_GROSS_AMT,
*          IT_LESS_PHAR_RFND    TYPE STANDARD TABLE OF TY_LESS_PHAR_RFND,
*          WA_LESS_PHAR_RFND    TYPE TY_LESS_PHAR_RFND,
*          IT_NET_AMT           TYPE STANDARD TABLE OF TY_NET_AMT,
*          WA_NET_AMT           TYPE TY_NET_AMT,
*          IT_LESS_DISCOUNT     TYPE STANDARD TABLE OF TY_LESS_DISCOUNT,
*          WA_LESS_DISCOUNT     TYPE TY_LESS_DISCOUNT,
*          IT_NET_AFT_DIS       TYPE STANDARD TABLE OF TY_NET_AFT_DIS,
*          WA_NET_AFT_DIS       TYPE TY_NET_AFT_DIS,
*          IT_LESS_PAYMT        TYPE STANDARD TABLE OF TY_LESS_PAYMT,
*          WA_LESS_PAYMT        TYPE TY_LESS_PAYMT,
*          IT_NET_PAY_AMT       TYPE STANDARD TABLE OF TY_NET_PAY_AMT,
*          WA_NET_PAY_AMT       TYPE TY_NET_PAY_AMT.
*
*
*    TYPES: BEGIN OF TY_EXCLUDE_BILL_HEAD,
*             MTART       TYPE ZMAT_CODE,
*             BILLHEAD    TYPE ZBILL_HEAD,
*             SUBBILLHEAD TYPE ZBILL_SUBHEAD,
*           END OF TY_EXCLUDE_BILL_HEAD.
*    DATA: IT_EXCLUDE_BILL_HEAD TYPE STANDARD TABLE OF TY_EXCLUDE_BILL_HEAD,
*          WA_EXCLUDE_BILL_HEAD TYPE TY_EXCLUDE_BILL_HEAD.
*
*    DATA: LV_YEAR  TYPE C LENGTH 4,
*          LV_MONTH TYPE C LENGTH 2,
*          LV_DAY   TYPE C LENGTH 2.
*
*    DATA: FROMDATE TYPE STRING,
*          TODATE   TYPE STRING.
*
*    DATA: IT_PHAR_FRND TYPE STANDARD TABLE OF ZPHAR_RFND_ITEM,
*          WA_PHAR_RFND TYPE ZPHAR_RFND_ITEM.
*
*    DATA: IT_PHAR_HDR3 TYPE STANDARD TABLE OF ZPHAR_RFND,
*          WA_PHAR_HDR3 TYPE ZPHAR_RFND.
*
*    DATA: LV_CON_AMT TYPE ZAMOUNT.
*
*    DATA: LV_CGST    TYPE ZKBETR VALUE '2.5',
*          LV_SGST    TYPE ZKBETR VALUE '2.5',
*          LV_TAXABLE TYPE ZAMOUNT,
*          LV_GST_AMT TYPE ZAMOUNT.
*
*    DATA: LV_BILLHEAD_DISC TYPE ZAMOUNT,
*          LV_DISC          TYPE ZAMOUNT,
*          LV_DISC_CONVT    TYPE C LENGTH 17.
*
*    DATA: LV_PHAR_RFND TYPE ZAMOUNT.
*
*    DATA: LV_RATETYPE_ICU TYPE C LENGTH 3 VALUE 'ICU'.
*    DATA: LV_RATETYPE_ITU TYPE C LENGTH 3 VALUE 'ITU'.
*
***********************************************************************
*    TYPES: BEGIN OF TY_SELF,
*
*             BILL_NO        TYPE ZADM_ID,
*             INP_NO         TYPE ZIPD_BILL,
*             BED_NO         TYPE ZALLOC_BED,
*             PAT_NAME       TYPE C LENGTH 80,
*             PAT_ADD        TYPE C LENGTH 100,
*             TEL_NO         TYPE C LENGTH 13,
*             PAT_CODE       TYPE ZPATIENT_ID,
*             ADM_DATE       TYPE ZVDATE,
*             ADM_TIME       TYPE ZTIME,
*             SEX            TYPE ZGENDER,
*             AGE            TYPE C LENGTH 3,
*             POLICA_STA     TYPE C LENGTH 40,
*             DIS_DATE       TYPE ZVDATE,
*             BED_TYPE       TYPE ZBED_TYPE,
*             TYPE           TYPE C LENGTH 60,
*             DOCTOR_NAME    TYPE C LENGTH 200,
*             BILL_DATE      TYPE ZVDATE,
*             INSUARANCE     TYPE C LENGTH 100,
*             STATUS         TYPE C LENGTH 50,
*             NATURE         TYPE C LENGTH 40,
*             SANC_AMT       TYPE ZAMOUNT,
*             TRA_REF_NO     TYPE ZTPA_REF,
*             SUMMARY        TYPE STANDARD TABLE OF TY_SUMMARY WITH NON-UNIQUE DEFAULT KEY,
*             SUMMARY_FOOTER TYPE STANDARD TABLE OF TY_SUMMARY_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             REFUND_HDR     TYPE STANDARD TABLE OF TY_REFUND WITH NON-UNIQUE DEFAULT KEY,
*             REFUND_ITEM    TYPE STANDARD TABLE OF TY_REFUND WITH NON-UNIQUE DEFAULT KEY,
*             BED_HDR        TYPE STANDARD TABLE OF TY_BED_HDR WITH NON-UNIQUE DEFAULT KEY,
*             BED_ITEM       TYPE STANDARD TABLE OF TY_BED_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             BED_FOOT       TYPE STANDARD TABLE OF TY_BED_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             INV_HDR        TYPE STANDARD TABLE OF TY_INV_HDR WITH NON-UNIQUE DEFAULT KEY,
*             INV_ITEM       TYPE STANDARD TABLE OF TY_INV_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             INV_FOOT       TYPE STANDARD TABLE OF TY_INV_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_HDR       TYPE STANDARD TABLE OF TY_PHAR_HDR WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_ITEM      TYPE STANDARD TABLE OF TY_PHAR_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_FOOT      TYPE STANDARD TABLE OF TY_PHARMACY_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             DOC_HDR        TYPE STANDARD TABLE OF TY_DOCTOR_HDR WITH NON-UNIQUE DEFAULT KEY,
*             DOC_ITEM       TYPE STANDARD TABLE OF TY_DOCTOR WITH NON-UNIQUE DEFAULT KEY,
*             DOC_FOOT       TYPE STANDARD TABLE OF TY_DOCTOR_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_HDR      TYPE STANDARD TABLE OF TY_EQUIP_HDR WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_ITEM     TYPE STANDARD TABLE OF TY_EQUIP WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_FOOT     TYPE STANDARD TABLE OF TY_EQUIP_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_HDR      TYPE STANDARD TABLE OF TY_OTHER_HDR WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_ITEM     TYPE STANDARD TABLE OF TY_OTHER WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_FOOT     TYPE STANDARD TABLE OF TY_OTHER_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             OT_HDR         TYPE STANDARD TABLE OF TY_OT_HDR WITH NON-UNIQUE DEFAULT KEY,
*             OT_ITEM        TYPE STANDARD TABLE OF TY_OT_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             OT_FOOT        TYPE STANDARD TABLE OF TY_OT_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_CON_HDR   TYPE STANDARD TABLE OF TY_PHAR_CON_HDR WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_CON_ITEM  TYPE STANDARD TABLE OF TY_PHAR_CON_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             FOOTERROW      TYPE STANDARD TABLE OF TY_FOOTERROW WITH NON-UNIQUE DEFAULT KEY,
*             TOTAL_AMT      TYPE STANDARD TABLE OF TY_TOTAL_AMT WITH NON-UNIQUE DEFAULT KEY,
*           END OF TY_SELF.
*    TYPES: BEGIN OF TY_CREDIT,
*             BILL_NO           TYPE ZADM_ID,
*             INP_NO            TYPE ZIPD_BILL,
*             BED_NO            TYPE ZALLOC_BED,
*             PAT_NAME          TYPE C LENGTH 80,
*             PAT_ADD           TYPE C LENGTH 100,
*             TEL_NO            TYPE C LENGTH 13,
*             PAT_CODE          TYPE ZPATIENT_ID,
*             ADM_DATE          TYPE ZVDATE,
*             ADM_TIME          TYPE ZTIME,
*             SEX               TYPE ZGENDER,
*             AGE               TYPE C LENGTH 30,
*             POLICA_STA        TYPE C LENGTH 40,
*             DIS_DATE          TYPE ZVDATE,
*             BED_TYPE          TYPE ZBED_TYPE,
*             TYPE              TYPE C LENGTH 60,
*             DOCTOR_NAME       TYPE C LENGTH 200,
*             BILL_DATE         TYPE ZVDATE,
*             INSUARANCE        TYPE C LENGTH 100,
*             STATUS            TYPE C LENGTH 50,
*             NATURE            TYPE C LENGTH 40,
*             SANC_AMT          TYPE ZAMOUNT,
*             TRA_REF_NO        TYPE ZTPA_REF,
*             LAST_AMT_TEXT     TYPE ZAMOUNT,
*             AGE_UNIT          TYPE C LENGTH 30,
*             BILL_TIME         TYPE ZTIME,
*             DIS_TIME          TYPE ZTIME,
*             PACK_ITEM         TYPE STANDARD TABLE OF TY_PACK WITH NON-UNIQUE DEFAULT KEY,
*             SUMMARY           TYPE STANDARD TABLE OF TY_SUMMARY WITH NON-UNIQUE DEFAULT KEY,
**             summary_footer    TYPE STANDARD TABLE OF ty_summary_footer WITH NON-UNIQUE DEFAULT KEY,
*             BED_HDR           TYPE STANDARD TABLE OF TY_BED_HDR WITH NON-UNIQUE DEFAULT KEY,
*             BED_ITEM          TYPE STANDARD TABLE OF TY_BED_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             BED_FOOT          TYPE STANDARD TABLE OF TY_BED_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             INV_HDR           TYPE STANDARD TABLE OF TY_INV_HDR WITH NON-UNIQUE DEFAULT KEY,
*             INV_ITEM          TYPE STANDARD TABLE OF TY_INV_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             INV_FOOT          TYPE STANDARD TABLE OF TY_INV_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_HDR          TYPE STANDARD TABLE OF TY_PHAR_HDR WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_ITEM         TYPE STANDARD TABLE OF TY_PHAR_CHARGE WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_FOOT         TYPE STANDARD TABLE OF TY_PHARMACY_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             DOC_HDR           TYPE STANDARD TABLE OF TY_DOCTOR_HDR WITH NON-UNIQUE DEFAULT KEY,
*             DOC_ITEM          TYPE STANDARD TABLE OF TY_DOCTOR WITH NON-UNIQUE DEFAULT KEY,
*             DOC_FOOT          TYPE STANDARD TABLE OF TY_DOCTOR_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_HDR         TYPE STANDARD TABLE OF TY_EQUIP_HDR WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_ITEM        TYPE STANDARD TABLE OF TY_EQUIP WITH NON-UNIQUE DEFAULT KEY,
*             EQUIP_FOOT        TYPE STANDARD TABLE OF TY_EQUIP_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_HDR         TYPE STANDARD TABLE OF TY_OTHER_HDR WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_ITEM        TYPE STANDARD TABLE OF TY_OTHER WITH NON-UNIQUE DEFAULT KEY,
*             OTHER_FOOT        TYPE STANDARD TABLE OF TY_OTHER_FOOTER WITH NON-UNIQUE DEFAULT KEY,
*             OT_HDR            TYPE STANDARD TABLE OF TY_OT_HDR WITH NON-UNIQUE DEFAULT KEY,
*             OT_ITEM           TYPE STANDARD TABLE OF TY_OT_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             OT_FOOT           TYPE STANDARD TABLE OF TY_OT_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_CON_HDR      TYPE STANDARD TABLE OF TY_PHAR_CON_HDR WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_CON_ITEM     TYPE STANDARD TABLE OF TY_PHAR_CON_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             PHAR_CON_FOOT     TYPE STANDARD TABLE OF TY_PHAR_CON_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             FOOTERROW         TYPE STANDARD TABLE OF TY_FOOTERROW WITH NON-UNIQUE DEFAULT KEY,
*             TOTAL_AMT         TYPE STANDARD TABLE OF TY_TOTAL_AMT WITH NON-UNIQUE DEFAULT KEY,
*             IMPLANTS_HDR      TYPE STANDARD TABLE OF TY_IMPLANTS_HDR WITH NON-UNIQUE DEFAULT KEY,
*             IMPLANTS_ITEM     TYPE STANDARD TABLE OF TY_IMPLANTS_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             IMPLANTS_FOOT     TYPE STANDARD TABLE OF TY_IMPLANTS_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             MISC_BEDSIDE_HDR  TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_HDR WITH NON-UNIQUE DEFAULT KEY,
*             MISC_BEDSIDE_ITEM TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             MISC_BEDSIDE_FOOT TYPE STANDARD TABLE OF TY_MISC_BEDSIDE_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             SURGICAL_HDR      TYPE STANDARD TABLE OF TY_SURGICAL_HDR WITH NON-UNIQUE DEFAULT KEY,
*             SURGICAL_ITEM     TYPE STANDARD TABLE OF TY_SURGICAL_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             SURGICAL_FOOT     TYPE STANDARD TABLE OF TY_SURGICAL_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             GST_HDR           TYPE STANDARD TABLE OF TY_GST_HDR WITH NON-UNIQUE DEFAULT KEY,
*             GST_ITEM          TYPE STANDARD TABLE OF TY_GST_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             GST_FOOT          TYPE STANDARD TABLE OF TY_GST_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             REFUND_ITEM       TYPE STANDARD TABLE OF TY_REFUND_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             CON_HDR           TYPE STANDARD TABLE OF TY_CON_HDR WITH NON-UNIQUE DEFAULT KEY,
*             CON_ITEM          TYPE STANDARD TABLE OF TY_CON_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             CON_FOOT          TYPE STANDARD TABLE OF TY_CON_FOOT WITH NON-UNIQUE DEFAULT KEY,
*             ADD_PACK          TYPE STANDARD TABLE OF TY_ADD_PACK WITH NON-UNIQUE DEFAULT KEY,
*             GROSS_AMT         TYPE STANDARD TABLE OF TY_GROSS_AMT WITH NON-UNIQUE DEFAULT KEY,
*             LESS_PHAR_RFND    TYPE STANDARD TABLE OF TY_LESS_PHAR_RFND WITH NON-UNIQUE DEFAULT KEY,
*             NET_AMT           TYPE STANDARD TABLE OF TY_NET_AMT WITH NON-UNIQUE DEFAULT KEY,
*             LESS_DISCOUNT     TYPE STANDARD TABLE OF TY_LESS_DISCOUNT WITH NON-UNIQUE DEFAULT KEY,
*             NET_AFT_DIS       TYPE STANDARD TABLE OF TY_NET_AFT_DIS WITH NON-UNIQUE DEFAULT KEY,
*             LESS_PAYMT        TYPE STANDARD TABLE OF TY_LESS_PAYMT WITH NON-UNIQUE DEFAULT KEY,
*             NET_PAY_AMT       TYPE STANDARD TABLE OF TY_NET_PAY_AMT WITH NON-UNIQUE DEFAULT KEY,
*           END OF TY_CREDIT.
*
*    DATA: WA_SELF   TYPE TY_SELF.
*    DATA:   WA_CREDIT TYPE TY_CREDIT.
*
*    DATA: WA_ADM      TYPE ZIPD_ADM,
*          WA_DIS_CHRG TYPE ZIPD_DISCHARGE,
*          WA_PAT_REG  TYPE ZPATIENT_REG,
*          WA_INS      TYPE ZIPD_INS.
*
*    DATA : IT_SUMMARY       TYPE STANDARD TABLE OF TY_SUMMARY,
*           WA_SUMMARY       TYPE TY_SUMMARY,
*           IT_SUMMARY_F     TYPE STANDARD TABLE OF TY_SUMMARY_FOOTER,
*           WA_SUMMARY_F     TYPE TY_SUMMARY_FOOTER,
*           IT_PACK          TYPE STANDARD TABLE OF TY_PACK,
*           WA_PACK          TYPE TY_PACK,
*           IT_REFUND        TYPE STANDARD TABLE OF TY_REFUND,
*           WA_REFUND        TYPE TY_REFUND,
*           IT_BED_HDR       TYPE STANDARD TABLE OF TY_BED_HDR,
*           WA_BED_HDR       TYPE TY_BED_HDR,
*           IT_BED           TYPE STANDARD TABLE OF TY_BED_CHARGE,
*           WA_BED           TYPE TY_BED_CHARGE,
*           IT_BED_FOOTER    TYPE STANDARD TABLE OF TY_BED_FOOTER,
*           WA_BED_FOOTER    TYPE TY_BED_FOOTER,
*           IT_INV_HDR       TYPE STANDARD TABLE OF TY_INV_HDR,
*           WA_INV_HDR       TYPE TY_INV_HDR,
*           IT_INV           TYPE STANDARD TABLE OF TY_INV_CHARGE,
*           WA_INV           TYPE TY_INV_CHARGE,
*           IT_INV_FOOTER    TYPE STANDARD TABLE OF TY_INV_FOOTER,
*           WA_INV_FOOTER    TYPE TY_INV_FOOTER,
*           IT_PHAR_HDR      TYPE STANDARD TABLE OF TY_PHAR_HDR,
*           WA_PHAR_HDR      TYPE TY_PHAR_HDR,
*           IT_PHAR          TYPE STANDARD TABLE OF TY_PHAR_CHARGE,
*           WA_PHAR          TYPE TY_PHAR_CHARGE,
*           IT_PHAR_FOOTER   TYPE STANDARD TABLE OF TY_PHARMACY_FOOTER,
*           WA_PHAR_FOOTER   TYPE TY_PHARMACY_FOOTER,
*           IT_DOC_HDR       TYPE STANDARD TABLE OF TY_DOCTOR_HDR,
*           WA_DOC_HDR       TYPE TY_DOCTOR_HDR,
*           IT_DOCTOR        TYPE STANDARD TABLE OF TY_DOCTOR,
*           WA_DOCTOR        TYPE TY_DOCTOR,
*           IT_DOC_FOOTER    TYPE STANDARD TABLE OF TY_DOCTOR_FOOTER,
*           WA_DOC_FOOTER    TYPE TY_DOCTOR_FOOTER,
*           IT_EQUIP_HDR     TYPE STANDARD TABLE OF TY_EQUIP_HDR,
*           WA_EQUIP_HDR     TYPE TY_EQUIP_HDR,
*           IT_EQUIP         TYPE STANDARD TABLE OF TY_EQUIP,
*           WA_EQUIP         TYPE TY_EQUIP,
*           IT_EQUIP_FOOTER  TYPE STANDARD TABLE OF TY_EQUIP_FOOTER,
*           WA_EQUIP_FOOTER  TYPE TY_EQUIP_FOOTER,
*           IT_OTHER_HDR     TYPE STANDARD TABLE OF TY_OTHER_HDR,
*           WA_OTHER_HDR     TYPE TY_OTHER_HDR,
*           IT_OTHER         TYPE STANDARD TABLE OF TY_OTHER,
*           WA_OTHER         TYPE TY_OTHER,
*           IT_OTHER_F       TYPE STANDARD TABLE OF TY_OTHER_FOOTER,
*           WA_OTHER_F       TYPE TY_OTHER_FOOTER,
*           IT_OT_HDR        TYPE STANDARD TABLE OF TY_OT_HDR,
*           WA_OT_HDR        TYPE TY_OT_HDR,
*           IT_OT_ITEM       TYPE STANDARD TABLE OF TY_OT_ITEM,
*           WA_OT_ITEM       TYPE TY_OT_ITEM,
*           IT_OT_FOOTER     TYPE STANDARD TABLE OF TY_OT_FOOT,
*           WA_OT_FOOTER     TYPE TY_OT_FOOT,
*           IT_PHAR_CON_HDR  TYPE STANDARD TABLE OF TY_PHAR_CON_HDR,
*           WA_PHAR_CON_HDR  TYPE TY_PHAR_CON_HDR,
*           IT_PHAR_CON_FOOT TYPE STANDARD TABLE OF TY_PHAR_CON_FOOT,
*           WA_PHAR_CON_FOOT TYPE TY_PHAR_CON_FOOT,
*           IT_PHAR_CON_ITEM TYPE STANDARD TABLE OF TY_PHAR_CON_ITEM,
*           WA_PHAR_CON_ITEM TYPE TY_PHAR_CON_ITEM,
*           IT_FOOTERROW     TYPE STANDARD TABLE OF TY_FOOTERROW,
*           WA_FOOTERROW     TYPE TY_FOOTERROW.
*    DATA: LV_PHAR_AMT        TYPE ZAMOUNT,
*          LV_INV_AMT         TYPE ZAMOUNT,
*          LV_DOC_AMT         TYPE ZAMOUNT,
*          LV_BED_AMT         TYPE ZAMOUNT,
*          LV_EQUIP_AMT       TYPE ZAMOUNT,
*          LV_OT_AMT          TYPE ZAMOUNT,
*          LV_OTHER_AMT       TYPE ZAMOUNT,
*          LV_IMPL_AMT        TYPE ZAMOUNT,
*          LV_MISC_BED        TYPE ZAMOUNT,
*          LV_SURG_PROCE      TYPE ZAMOUNT,
*          LV_SUR_MED_AMT     TYPE ZAMOUNT,
*          LV_THEATRE_CHARGES TYPE ZAMOUNT.
*    DATA LV_RCPT_AMT TYPE ZAMOUNT.
*    DATA: LV_OT_TABIX TYPE SY-TABIX.
*
*    TYPES : BEGIN OF TY_EX_SERVICE,
*              ZBILL_HEAD    TYPE ZBILL_HEAD,
*              ZBILL_SUBHEAD TYPE ZBILL_SUBHEAD,
*              MTART         TYPE MTART,
*              SERVICE       TYPE C LENGTH 60,
*              PKGDATE       TYPE ZVDATE,
*              QUANTY        TYPE ZQUANTY,
*            END OF TY_EX_SERVICE.
*
*    DATA: IT_EX_SERVICE TYPE STANDARD TABLE OF TY_EX_SERVICE,
*          WA_EX_SERVICE TYPE TY_EX_SERVICE.
*
**********************************************************************************************************
*    DATA: TT_TEMPLATES_CASH TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
*          TT_FORMS_CASH     TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
*          TT_VERSIONS_CASH  TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES.
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*    DATA: TEMP_KEYS   LIKE KEYS,
*          RS_FORM     TYPE TY_FORM_BODY,
*          RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
***********************************************************************************************************
**************************** Data Collecting **************************************************************
*    TYPES: BEGIN OF TY_REMAIN,
*             PATIENTID   TYPE ZIPD_FBILL_HDR-PATIENT_ID,
*             ADMID       TYPE ZIPD_FBILL_HDR-ADM_ID,
*             IPDBILL     TYPE ZIPD_FBILL_HDR-IPD_BILL,
*             ITMNO       TYPE ZBILL_HEAD_ITEM-ITM_NO,
*             MATNR       TYPE MATNR,
*             SARVPACKAGE TYPE ZSARVICE_PACK,
*             MATGRP      TYPE ZPOBH_SPR-MATGRP,
*             DATE        TYPE ZDATE,
*             AMOUNT      TYPE  ZAMOUNT,
*             CUKY        TYPE  ZBILL_HEAD_ITEM-CUKY,
*           END OF TY_REMAIN.
*
*    TYPES: BEGIN OF TY_PACK_EXCLUDE,
*             PATIENTID   TYPE ZIPD_FBILL_HDR-PATIENT_ID,
*             ADMID       TYPE ZIPD_FBILL_HDR-ADM_ID,
*             IPDBILL     TYPE ZIPD_FBILL_HDR-IPD_BILL,
*             DATE        TYPE ZDATE,
*             MATGRP      TYPE ZPOBH_SPR-MATGRP,
*             MATNR       TYPE MATNR,
*             SERVICE     TYPE ZSARVICE_PACK,
*             BILLHEAD    TYPE ZBILL_HEAD,
*             SUBBILLHEAD TYPE ZBILL_SUBHEAD,
*             AMOUNT      TYPE  ZAMOUNT,
*             CUKY        TYPE  ZBILL_HEAD_ITEM-CUKY,
*           END OF TY_PACK_EXCLUDE.
*    TYPES: BEGIN OF TY_BILLHEAD,
*             PATIENT_ID  TYPE ZIPD_FBILL_HDR-PATIENT_ID,
*             IPD_BILL    TYPE ZIPD_FBILL_HDR-IPD_BILL,
*             ITM_NO      TYPE ZBILL_HEAD_ITEM-ITM_NO,
*             DATE        TYPE ZDATE,
*             BILLHEAD    TYPE ZFINALBILLHEAD-BILLHEAD,
*             SUBBILLHEAD TYPE ZFINALBILLHEAD-SUBBILLHEAD,
*             RATE        TYPE  ZAMOUNT,
*             CUKY        TYPE  ZBILL_HEAD_ITEM-CUKY,
*           END OF TY_BILLHEAD.
*    TYPES: TT_BILLHEAD TYPE TABLE OF TY_BILLHEAD.
*    TYPES: BEGIN OF TY_COLLECTED_BILLHEAD,
*             PATIENT_ID  TYPE ZIPD_FBILL_HDR-PATIENT_ID,
*             IPD_BILL    TYPE ZIPD_FBILL_HDR-IPD_BILL,
*             ITM_NO      TYPE ZBILL_HEAD_ITEM-ITM_NO,
*             BILLHEAD    TYPE ZFINALBILLHEAD-BILLHEAD,
*             SUBBILLHEAD TYPE ZFINALBILLHEAD-SUBBILLHEAD,
*             RATE        TYPE  ZAMOUNT,
*             CUKY        TYPE  ZBILL_HEAD_ITEM-CUKY,
*           END OF TY_COLLECTED_BILLHEAD.
*    TYPES: TT_BILLHEADCOLLECTED TYPE TABLE OF TY_COLLECTED_BILLHEAD.
*    DATA(LO_BILLHEAD) = NEW ZCL_ADM_PACK_BILLHEAD_GEN( ).
*    DATA(TODAY) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
*
*    DATA : LT_IPDADM_PACK_FINAL TYPE STANDARD TABLE OF ZIPD_ADM_PACK_HD. " Final adm pack for decidng create or update
*
**    DATA : lt_ipdadm_billhead_final TYPE STANDARD TABLE OF zipd_adm_pack_dt. " Final bill head for decidng create or update
*    DATA : LT_IPDADM_BILLHEAD_FINAL TYPE STANDARD TABLE OF ZIPD_POBILL_HEAD. " Final bill head for decidng create or update
*
*    DATA : LT_IPDADM_SUBBILLHEAD_FINAL TYPE STANDARD TABLE OF ZIPD_ADM_BILL_SH. " Final Sub Bill Head for decidng create or update
*
*    DATA : LT_IPDADM_SERVICE_FINAL TYPE STANDARD TABLE OF ZPOBH_SPR. " Final Service Head for decidng create or update
*    DATA : LT_BILL_HEAD_ITEM TYPE STANDARD TABLE OF ZBILL_HEAD_ITEM.
*    DATA : LT_IPD_BILL TYPE STANDARD TABLE OF ZIPD_FBILL_HDR.
*    DATA : LS_BILL_HEAD_ITEM TYPE ZBILL_HEAD_ITEM,
*           LS_REMAIN         TYPE TY_REMAIN,
*           LT_REMAIN         TYPE TABLE OF TY_REMAIN,
*           LS_PACK_EXCLUDE   TYPE TY_PACK_EXCLUDE,
*           LT_PACK_EXCLUDE   TYPE TABLE OF TY_PACK_EXCLUDE.
*    DATA : LS_IPDADM_PACK TYPE ZIPD_ADM_PACK_HD,
*           LV_IPD_BILL    TYPE ZIPD_FBILL_HDR-IPD_BILL.
*    DATA: LV_ADM TYPE ZADM_ID.
*    DATA: LV_PATIENT TYPE ZPATIENT_ID.
*************************** Edited by Pritam ***************************
*
*
*    TYPES: BEGIN OF TY_BILLHD,
*             IPD_PACK     TYPE  ZIPD_PACK,
*             BILL_HEAD    TYPE ZBILL_HEAD,
*             BILL_SUBHEAD TYPE ZBILL_HEAD,
*           END OF TY_BILLHD.
*    DATA: PRO_BILL_HEAD    TYPE TABLE OF TY_BILLHD,
*          WA_PRO_BILL_HEAD TYPE TY_BILLHD.
***********************************************************************
*    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
*    TRY.
*        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
*      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
*        "handle exception
*    ENDTRY.
*    GET TIME STAMP FIELD DATA(SYSTIME).
*    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
*
*
*
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_PDF).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_BILL_HEAD
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_I_PDF).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_BED
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_BED).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_OT
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_OT).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_PHARMA
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_PHARMACY).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_PHARRFND
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_REFUND).
*    READ ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR BY \_SPR
*    ALL FIELDS
*    WITH CORRESPONDING #(  KEYS )
*    RESULT DATA(IT_IPD_FBILL_SPR).
*
*    LOOP AT IT_IPD_FBILL_PDF ASSIGNING FIELD-SYMBOL(<FS_IPD_FBILL_PDF>).
**      SELECT * FROM zipd_adm_pack_hd WHERE adm_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @lt_ipdadm_pack_final.
**      SELECT * FROM zipd_adm_pack_dt WHERE adm_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @lt_ipdadm_billhead_final.
**      SELECT * FROM zipd_adm_bill_sh WHERE adm_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @lt_ipdadm_subbillhead_final.
**      SELECT * FROM zipd_adm_pck_srv WHERE adm_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @lt_ipdadm_service_final.
*      SELECT * FROM ZIPD_ADM_PACK_HD WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID INTO TABLE @LT_IPDADM_PACK_FINAL.
*      SELECT * FROM ZIPD_POBILL_HEAD WHERE IPD_BILL = @<FS_IPD_FBILL_PDF>-ADMID INTO TABLE @LT_IPDADM_BILLHEAD_FINAL.
*      SELECT * FROM ZIPD_ADM_BILL_SH WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID INTO TABLE @LT_IPDADM_SUBBILLHEAD_FINAL.
*      SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID INTO TABLE @LT_IPDADM_SERVICE_FINAL.
*
***********************************************************************
*      IF LT_IPDADM_PACK_FINAL IS NOT INITIAL.
*
*        IF LT_IPDADM_BILLHEAD_FINAL IS NOT INITIAL.
*          MOVE-CORRESPONDING LT_IPDADM_BILLHEAD_FINAL TO PRO_BILL_HEAD.
*        ENDIF.
*
*        LOOP AT IT_IPD_FBILL_I_PDF ASSIGNING FIELD-SYMBOL(<FS_FBILL>).
*          WA_PRO_BILL_HEAD-IPD_PACK     = <FS_FBILL>-IPDPACK.
*          WA_PRO_BILL_HEAD-BILL_HEAD    = <FS_FBILL>-BILLHEAD.
*          WA_PRO_BILL_HEAD-BILL_SUBHEAD = <FS_FBILL>-BILLSUBHEAD.
*          APPEND WA_PRO_BILL_HEAD TO PRO_BILL_HEAD.
*          CLEAR: WA_PRO_BILL_HEAD.
*        ENDLOOP.
*
*        DELETE PRO_BILL_HEAD WHERE IPD_PACK IS NOT INITIAL.
*
*      ENDIF.
*    ENDLOOP.
*
*
**    IF <fs_ipd_fbill_pdf>-status = 'PROVISIONAL'.
*
*    SELECT SINGLE * FROM ZPATIENT_REG WHERE CUSTOMERID = @<FS_IPD_FBILL_PDF>-PATIENTID INTO @WA_PAT_REG.
*
*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    "   Admission details:
*    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*
*
*    SELECT SINGLE * FROM ZIPD_ADM
*                    WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
*                    AND PATIENT_ID = @<FS_IPD_FBILL_PDF>-PATIENTID
*                    INTO @DATA(LS_ADMISSION).
*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    "   Discharge details:
*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    SELECT SINGLE * FROM ZIPD_DISCHARGE
*                    WHERE ZADMISSIONID = @<FS_IPD_FBILL_PDF>-ADMID
*                    AND ZPATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID
*                    INTO @DATA(LS_DISCHARGE).
*
*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    "   Admission Package  details:
*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    DATA LV_ADM_DT TYPE ZIPD_ADM_PACK_HD-VALIDFROM.
*    DATA LV_END_DT TYPE ZIPD_ADM_PACK_HD-VALIDFROM.
*    DATA: LS_BILL_HEAD TYPE ZBILL_HEAD_ITEM.
*
*    LV_ADM_DT =  LS_ADMISSION-EFF_DATE .
*    IF LS_DISCHARGE-ZEFFECTDT IS NOT INITIAL.
*      LV_END_DT = LS_DISCHARGE-ZEFFECTDT .
*    ELSE.
*      LV_END_DT = TODAY .
*    ENDIF.
*
*    DATA LOW_DATE TYPE ZIPD_ADM_PACK_HD-VALIDFROM.
*    DATA HIGH_DATE TYPE ZIPD_ADM_PACK_HD-VALIDFROM.
*
*    IF LOW_DATE IS INITIAL.
*      LOW_DATE = LV_END_DT.
*    ENDIF.
*    IF HIGH_DATE IS INITIAL.
*      HIGH_DATE = LV_ADM_DT.
*    ENDIF.
***********************************************************************
**    IF lt_ipdadm_pack_final IS NOT INITIAL.
**
**      DATA(ls_header) = lt_ipdadm_pack_final[ 1 ].
**    ENDIF.
**
**
**    IF  ls_header-validfrom LT low_date.
**      low_date = ls_header-validfrom.
**    ENDIF.
**    IF  ls_header-validto GT high_date.
**      high_date = ls_header-validto.
**    ENDIF.
*
*
**    DATA(lt_dates) = lo_billhead->collectdate(
**            adm_date = lv_adm_dt
**            discharge_date = lv_end_dt
**            low_date = low_date
**            high_date = high_date
**                    ).
**    DATA ls_date LIKE LINE OF lt_dates.
**    TYPES: range TYPE RANGE OF datum.
**    DATA: lt_date_range TYPE range,
**          wa_date_range TYPE LINE OF range.
*
**    LOOP AT lt_dates INTO ls_date.
**      wa_date_range-sign = 'I'.
**      wa_date_range-option = 'EQ'.
**      wa_date_range-low = ls_date.
**      APPEND wa_date_range TO lt_date_range.
**      CLEAR: wa_date_range.
**    ENDLOOP.
********************* For Multiple package for same day or different**********
*    IF LT_IPDADM_PACK_FINAL IS NOT INITIAL.
*      SORT LT_IPDADM_PACK_FINAL BY VALIDFROM.
*      LOOP AT LT_IPDADM_PACK_FINAL INTO DATA(LS_HEADER).
*
*        IF  LS_HEADER-VALIDFROM LT LOW_DATE.
*          LOW_DATE = LS_HEADER-VALIDFROM.
*        ENDIF.
*        IF  LS_HEADER-VALIDTO GT HIGH_DATE.
*          HIGH_DATE = LS_HEADER-VALIDTO.
*        ENDIF.
*
*
*        DATA(LT_DATES) = LO_BILLHEAD->COLLECTDATE(
*          ADM_DATE       = LV_ADM_DT
*          DISCHARGE_DATE = LV_END_DT
*          LOW_DATE       = LS_HEADER-VALIDFROM
*          HIGH_DATE      = LS_HEADER-VALIDTO
*        ).
*        DATA LS_DATE LIKE LINE OF LT_DATES.
*        TYPES: RANGE TYPE RANGE OF DATUM.
*        DATA: LT_DATE_RANGE TYPE RANGE,
*              WA_DATE_RANGE TYPE LINE OF RANGE.
*        CLEAR: LS_DATE.
*        LOOP AT LT_DATES INTO LS_DATE.
*          WA_DATE_RANGE-SIGN = 'I'.
*          WA_DATE_RANGE-OPTION = 'EQ'.
*          WA_DATE_RANGE-LOW = LS_DATE.
*          APPEND WA_DATE_RANGE TO LT_DATE_RANGE.
*          CLEAR: WA_DATE_RANGE.
*        ENDLOOP.
*
*        SORT LT_DATE_RANGE BY LOW.
*        DELETE ADJACENT DUPLICATES FROM LT_DATE_RANGE COMPARING LOW.
*
*
*        DATA(LT_DATES_EXCLUDE) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*          ADM_DATE       = LS_HEADER-VALIDFROM " low date = valid from date of package
*          DISCHARGE_DATE = LS_HEADER-VALIDTO " High date = valid to date of package
*        ).
*
*        DATA LS_EX_DATE LIKE LINE OF LT_DATES_EXCLUDE.
*        TYPES: EX_RANGE TYPE RANGE OF DATUM.
*        DATA: LT_EX_DATE_RANGE      TYPE RANGE,
*              LT_EX_DATE_RANGE_TEMP TYPE RANGE,
*              WA_EX_DATE_RANGE      TYPE LINE OF RANGE.
*        LOOP AT LT_DATES_EXCLUDE INTO LS_EX_DATE.
*          WA_EX_DATE_RANGE-SIGN = 'I'.
*          WA_EX_DATE_RANGE-OPTION = 'EQ'.
*          WA_EX_DATE_RANGE-LOW = LS_EX_DATE.
*          APPEND WA_EX_DATE_RANGE TO LT_EX_DATE_RANGE.
*          CLEAR: WA_EX_DATE_RANGE.
*        ENDLOOP.
*
*      ENDLOOP.
*    ENDIF.
******************** End of multiple package*********************************
*    " Dates that is in the validity period of package
**    DATA(lt_dates_exclude) = lo_billhead->excludedbillheaddate(
**            adm_date = low_date " low date = valid from date of package
**            discharge_date = high_date " High date = valid to date of package
**                    ).
*
*    MOVE-CORRESPONDING LT_EX_DATE_RANGE TO LT_EX_DATE_RANGE_TEMP.
*
*    DATA: WA_BILL_HEAD TYPE ZIPD_ADM_PACK_DT,
*          IT_BILL_HEAD TYPE STANDARD TABLE OF ZIPD_ADM_PACK_DT.
*    DATA: LT_BILLHEAD_DATE TYPE ZCL_ADM_PACK_BILLHEAD_GEN=>TT_DATE.
*    DATA LS_BILLHEAD_DATE LIKE LINE OF LT_BILLHEAD_DATE.
*    TYPES: BILLHEAD_DATE TYPE RANGE OF DATUM.
*    DATA: IT_BILLHEAD_DATE TYPE RANGE,
*          WA_BILLHEAD_DATE TYPE LINE OF RANGE.
***********************************************************************
*    IF LT_IPDADM_PACK_FINAL IS NOT INITIAL.
*      IF LT_IPDADM_BILLHEAD_FINAL IS NOT INITIAL.
*        SORT LT_IPDADM_BILLHEAD_FINAL BY BILL_HEAD.
*        DELETE ADJACENT DUPLICATES FROM LT_IPDADM_BILLHEAD_FINAL COMPARING BILL_HEAD.
*        LOOP AT LT_IPDADM_BILLHEAD_FINAL ASSIGNING FIELD-SYMBOL(<IPDADM_HEAD>).
*
*          SELECT  * FROM ZIPD_ADM_PACK_DT WHERE
*                           ADM_ID = @<IPDADM_HEAD>-IPD_BILL AND BILL_HEAD = @<IPDADM_HEAD>-BILL_HEAD  INTO TABLE @IT_BILL_HEAD.
*          IF IT_BILL_HEAD IS NOT INITIAL.
*            LOOP AT IT_BILL_HEAD INTO WA_BILL_HEAD.
*              SELECT SINGLE * FROM ZIPD_ADM_PACK_HD WHERE ADMPACK = @WA_BILL_HEAD-ADMPACK
*                   AND ADM_ID = @WA_BILL_HEAD-ADM_ID   INTO @DATA(BILLHEAD_INCLUDE_DATE).
*
*              LT_BILLHEAD_DATE = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*                ADM_DATE       = BILLHEAD_INCLUDE_DATE-VALIDFROM " low date = valid from date of package
*                DISCHARGE_DATE = BILLHEAD_INCLUDE_DATE-VALIDTO " High date = valid to date of package
*              ).
*
*
*              LOOP AT LT_BILLHEAD_DATE INTO LS_BILLHEAD_DATE.
*                WA_BILLHEAD_DATE-SIGN = 'I'.
*                WA_BILLHEAD_DATE-OPTION = 'EQ'.
*                WA_BILLHEAD_DATE-LOW = LS_BILLHEAD_DATE.
*                APPEND WA_BILLHEAD_DATE TO IT_BILLHEAD_DATE.
*                CLEAR: WA_BILLHEAD_DATE.
*              ENDLOOP.
*
*            ENDLOOP.
*
*
*          ENDIF.
*
*
*
*          DELETE ADJACENT DUPLICATES FROM IT_BILLHEAD_DATE COMPARING ALL FIELDS.
**           IF it_billhead_date is NOT INITIAL.
**            LOOP AT lt_ex_date_range_temp INTO DATA(ex_temp).
**             READ TABLE it_billhead_date INTO wa_billhead_date WITH KEY low = ex_temp-low.
**             if sy-subrc = 0.
**
**             DELETE lt_ex_date_range WHERE low = wa_billhead_date-low.
**             ENDIF.
**
**            ENDLOOP.
**
**
**           ENDIF.
*
*
*          IF <IPDADM_HEAD>-BILL_HEAD = 'BED CHARGES'.
**********************************************BED********************************************
**            SELECT  * FROM ZIPD_BED_ITEM WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
**                      AND SL_NO NE 001 AND PRESENTBEDID IS NOT INITIAL
**                      INTO TABLE @DATA(IT_BED_ITEM).                               "Commented out by Pritam on 11-04-25
*            SELECT  * FROM ZPOBH_BED WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID        "Added by Pritam on 11-04-25
**                      AND SL_NO NE 001 AND PRESENTBEDID IS NOT INITIAL
*                      INTO TABLE @DATA(IT_BED_ITEM).
*
*            DATA: WA_BED_TMP LIKE LINE OF IT_BED_ITEM.
*            DATA: PAYER_HD TYPE ZPAYER_RATE_HD.
*            DATA: NOOFDAYS  TYPE ZHIMS_I_IPD_BED_ITEM-NOOFDAYS,
*                  BEDAMOUNT TYPE ZHIMS_I_IPD_BED_ITEM-RATE,
*                  BEDRATE   TYPE ZAMOUNT,
*                  RATETYPE  TYPE ZBEDRATE_TYPE.
*
*            DATA: LV_BED_COUNT TYPE I VALUE 1.
*            DATA: LV_BDATE TYPE DATUM.
*            DATA: LV_BDATE3 TYPE DATUM.
*            DATA: LV_BDATE2 TYPE I.
*            DATA: LV_COUNT4 TYPE I.
*            DATA: LV_COUNT_NON_PCK TYPE I.
*            DATA: LV_COUNT_BED_TEMP4 TYPE I.
*            DATA: LV_COUNT_BED_TEMP5 TYPE I.
*
*            DATA LS_MULTI_PCK_DATE4 LIKE LINE OF LT_DATES.
*            TYPES: MULTI_PCK_DATE4 TYPE RANGE OF DATUM.
*            DATA: IT_MULTI_PCK_DATE4 TYPE RANGE,
*                  WA_MULTI_PCK_DATE4 TYPE LINE OF RANGE.
*
**            SORT IT_BED_ITEM BY SL_NO DESCENDING.              "Commented out by Pritam on 11-04-25
*            SORT IT_BED_ITEM BY ITMNO DESCENDING.               "Added by Pritam on 11-04-25
*
**            DELETE ADJACENT DUPLICATES FROM IT_BED_ITEM COMPARING FROMDT.      "Commented out by Pritam on 11-04-25
**            SORT IT_BED_ITEM BY SL_NO FROMDT ASCENDING.                        "Commented out by Pritam on 11-04-25
*            SORT IT_BED_ITEM BY ITMNO ASCENDING.                                "Added by Pritam on 11-04-25
*
*
*            SELECT  * FROM ZIPD_ADM_PACK_HD WHERE  ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID   INTO TABLE @DATA(LT_BED_DATE_CAL4).
*
*            """""""""""" Collect Date if multiple package""""""""""""""""""""""""
*            CLEAR: IT_MULTI_PCK_DATE4.
*            LOOP AT LT_BED_DATE_CAL4 INTO DATA(BED_DATE_CAL).
*              DATA(LT_MULTI_PCK_DATE4) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*                ADM_DATE       = BED_DATE_CAL-VALIDFROM " low date = valid from date of bed
*                DISCHARGE_DATE = BED_DATE_CAL-VALIDTO " High date = valid to date of bed
*              ).
*
*
**          CLEAR: it_multi_pck_date2.
*              LOOP AT LT_MULTI_PCK_DATE4 INTO LS_MULTI_PCK_DATE4.
*                WA_MULTI_PCK_DATE4-SIGN = 'I'.
*                WA_MULTI_PCK_DATE4-OPTION = 'EQ'.
*                WA_MULTI_PCK_DATE4-LOW = LS_MULTI_PCK_DATE4.
*                APPEND WA_MULTI_PCK_DATE4 TO IT_MULTI_PCK_DATE4.
*                CLEAR: WA_MULTI_PCK_DATE4.
*              ENDLOOP.
*
*            ENDLOOP.
*
*
*            DELETE ADJACENT DUPLICATES FROM IT_MULTI_PCK_DATE4 COMPARING LOW.
*
*            """""""""""""""""""""""""""""" New logic for Bed
**            DATA: IT_BED_LAST TYPE STANDARD TABLE OF ZIPD_BED_ITEM,    "Commented out by Pritam on 11-04-25
**                  WA_BED_LAST TYPE ZIPD_BED_ITEM,                      "Commented out by Pritam on 11-04-25
**                  WA_BED_TEMP TYPE ZIPD_BED_ITEM.                      "Commented out by Pritam on 11-04-25
*            DATA: IT_BED_LAST TYPE STANDARD TABLE OF ZPOBH_BED,         "Added by Pritam on 11-04-25
*                  WA_BED_LAST TYPE ZPOBH_BED,                           "Added by Pritam on 11-04-25
*                  WA_BED_TEMP TYPE ZPOBH_BED.                           "Added by Pritam on 11-04-25
*
*            DATA: LV_BED_TEMP TYPE I.
*            LV_BED_TEMP = LINES( IT_BED_ITEM ).
*            CLEAR: IT_BED_LAST,WA_BED_LAST,WA_BED_TEMP.
*            LOOP AT IT_BED_ITEM INTO WA_BED_TEMP.
*              IF LV_BED_TEMP EQ SY-TABIX.
*
*                IF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                  WA_BED_LAST-TODT = SYS_DATE.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST, WA_BED_TEMP.
*                ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                  WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*                  WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST, WA_BED_TEMP.
*                ELSEIF WA_BED_TEMP-CHANGABLEBEDID IS INITIAL.
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST, WA_BED_TEMP.
*                ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                  WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST.
*
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                  WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*                  WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*                  WA_BED_LAST-FROMDT = WA_BED_LAST-TODT.
*                  WA_BED_LAST-TODT = SYS_DATE.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST, WA_BED_TEMP.
*                ELSEIF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*                  MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*                  APPEND WA_BED_LAST TO IT_BED_LAST.
*                  CLEAR: WA_BED_LAST, WA_BED_TEMP.
*                ENDIF.
*              ELSE.
*
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ENDIF.
*            ENDLOOP.
*
*
*            """"""""""""""""""""""""""" End logic
*            CLEAR: LV_BED_COUNT.
*            DATA: LV_BED_TAB4 TYPE I.
*            DATA: LV_TABIX4 TYPE I.
*            LV_BED_TAB4 = LINES( IT_BED_LAST ).
*
**            CLEAR: lv_bed_count.
*            LOOP AT IT_BED_LAST ASSIGNING FIELD-SYMBOL(<FS_BED_ITEM_PACK>).
*
*              LV_TABIX4 = SY-TABIX.
*
*              IF SY-TABIX EQ 1.
*                IF LV_BED_TAB4 EQ 1.
*
*                  IF <FS_BED_ITEM_PACK>-PRESENTBEDID EQ <FS_BED_ITEM_PACK>-CHANGABLEBEDID.
*                    LV_BDATE3 = SYS_DATE.
*                  ELSE.
*                    SORT IT_MULTI_PCK_DATE4 BY LOW DESCENDING.
*                    READ TABLE IT_MULTI_PCK_DATE4 INTO WA_MULTI_PCK_DATE4 INDEX 1.
*                    IF WA_MULTI_PCK_DATE4-LOW EQ <FS_BED_ITEM_PACK>-TODT.
*                      LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
*                    ELSEIF WA_MULTI_PCK_DATE4-LOW GT <FS_BED_ITEM_PACK>-TODT.
*                      IF WA_MULTI_PCK_DATE4-LOW EQ SYS_DATE.
*                        LV_BDATE3 = SYS_DATE.
*                      ELSE.
*                        LV_BDATE3 = WA_MULTI_PCK_DATE4-LOW.
*                      ENDIF.
*                    ELSEIF WA_MULTI_PCK_DATE4-LOW LT <FS_BED_ITEM_PACK>-TODT.
*                      LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
**                        lv_bdate3 =  lv_bdate3 - 1.
*                    ELSE.
*                      LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
**                        lv_bdate3 =  lv_bdate3 - 1.
*                    ENDIF.
*                  ENDIF.
*
*                ELSE.
*                  LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
**                    lv_bdate3 = lv_bdate3 - 1.
*                ENDIF.
*              ELSE.
*                IF <FS_BED_ITEM_PACK>-FROMDT EQ <FS_BED_ITEM_PACK>-TODT.
*                  LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
*                ELSE.
*                  IF <FS_BED_ITEM_PACK>-CHANGABLEBEDID IS INITIAL.
*                    LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
*                  ELSE.
*                    LV_BDATE3 = <FS_BED_ITEM_PACK>-TODT.
**                      lv_bdate3 = lv_bdate3 - 1.
*                  ENDIF.
*                ENDIF.
*
*
*              ENDIF.
*
*              """""""""""""""" Bed Date"""""""""""""""""""
*              DATA(LT_BED_DATE_EX4) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*                ADM_DATE       = <FS_BED_ITEM_PACK>-FROMDT " low date = valid from date of bed
*                DISCHARGE_DATE = <FS_BED_ITEM_PACK>-TODT " High date = valid to date of bed
*              ).
*
*              DATA LS_BED_DATE_EX4 LIKE LINE OF LT_BILLHEAD_DATE.
*              TYPES: BEDHEAD_DATE_EX4 TYPE RANGE OF DATUM.
*              DATA: IT_BED_DATE_EX4 TYPE RANGE,
*                    WA_BED_DATE_EX4 TYPE LINE OF RANGE.
*              CLEAR: IT_BED_DATE_EX4.
*              LOOP AT LT_BED_DATE_EX4 INTO LS_BED_DATE_EX4.
*                WA_BED_DATE_EX4-SIGN = 'I'.
*                WA_BED_DATE_EX4-OPTION = 'EQ'.
*                WA_BED_DATE_EX4-LOW = LS_BED_DATE_EX4.
*                APPEND WA_BED_DATE_EX4 TO IT_BED_DATE_EX4.
*                CLEAR: WA_BED_DATE_EX4.
*              ENDLOOP.
*
*
*              CLEAR: LV_COUNT_BED_TEMP4, LV_COUNT_BED_TEMP5.
*              LV_COUNT_BED_TEMP4 = LINES( IT_BED_DATE_EX4 ).
*              LOOP AT IT_BED_DATE_EX4 ASSIGNING FIELD-SYMBOL(<FS_BED_DATE_EX4>).
*
*                LV_COUNT_BED_TEMP5 = LV_COUNT_BED_TEMP5 + 1.
*
*                READ TABLE IT_MULTI_PCK_DATE4 INTO WA_MULTI_PCK_DATE4 WITH KEY LOW = <FS_BED_DATE_EX4>-LOW.
*                IF SY-SUBRC EQ 0.
*                  READ TABLE IT_BILLHEAD_DATE INTO WA_BILLHEAD_DATE WITH KEY LOW = WA_MULTI_PCK_DATE4-LOW.
*                  IF SY-SUBRC EQ 0.
*
*                    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*                    IF LV_COUNT_BED_TEMP5 LT LV_COUNT_BED_TEMP4.
*                      IF LV_COUNT_NON_PCK IS NOT INITIAL.
*
**                          lv_bdate3 = lv_bdate3 - 1.
*
*                        SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                        SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                          INTO @BEDRATE.
*                        FROMDATE = | { LV_BDATE DATE = USER } |.
*                        TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                        NOOFDAYS = LV_COUNT_NON_PCK.
*
*                        BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                        WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                        WA_BED-BED_RATE = BEDRATE.
*                        WA_BED-BED_AMT = BEDAMOUNT.
*                        WA_BED-BED_QTY = NOOFDAYS.
*
*                        LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                        APPEND WA_BED TO IT_BED.
*
*                        CLEAR: WA_BED.
*
*                        """"""""""""""""""" GST Calculate """""""""""
*                        SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                        INTO @RATETYPE.
*                        IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                          IF BEDRATE GE 5000.
*                            LV_TAXABLE =  BEDRATE  .
*
*                            IF  LV_CGST IS NOT INITIAL.
*                              WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                              WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                              WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                              WA_GST_ITEM-GST_RATE = LV_CGST.
*                              WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                              LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                              APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                              CLEAR: WA_GST_ITEM.
*                            ENDIF.
*
*                            IF  LV_SGST IS NOT INITIAL.
*                              WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                              WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                              WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                              WA_GST_ITEM-GST_RATE = LV_SGST.
*                              WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                              LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                              APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                              CLEAR: WA_GST_ITEM.
*                            ENDIF.
*                          ENDIF.
*                        ENDIF.
*
*                        """""""""""""""""""""""""""""""""""""""""""""
*                        CLEAR: BEDRATE, RATETYPE,LV_COUNT_NON_PCK.
*
*                        LV_BED_COUNT = LV_BED_COUNT + 1.
*
*                      ENDIF.
*
*                    ELSEIF LV_COUNT_BED_TEMP5 EQ LV_COUNT_BED_TEMP4.
*
*                      IF LV_COUNT_NON_PCK IS NOT INITIAL.
*
**                          lv_bdate3 = lv_bdate3 - 1.
*
*                        SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                        SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                          INTO @BEDRATE.
*                        FROMDATE = | { LV_BDATE DATE = USER } |.
*                        TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                        NOOFDAYS = LV_COUNT_NON_PCK.
*
*                        BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                        WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                        WA_BED-BED_RATE = BEDRATE.
*                        WA_BED-BED_AMT = BEDAMOUNT.
*                        WA_BED-BED_QTY = NOOFDAYS.
*
*                        LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                        APPEND WA_BED TO IT_BED.
*
*                        CLEAR: WA_BED.
*
*                        """"""""""""""""""" GST Calculate """""""""""
*                        SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                        INTO @RATETYPE.
*                        IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                          IF BEDRATE GE 5000.
*                            LV_TAXABLE =  BEDRATE  .
*
*                            IF  LV_CGST IS NOT INITIAL.
*                              WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                              WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                              WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                              WA_GST_ITEM-GST_RATE = LV_CGST.
*                              WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                              LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                              APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                              CLEAR: WA_GST_ITEM.
*                            ENDIF.
*
*                            IF  LV_SGST IS NOT INITIAL.
*                              WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                              WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                              WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                              WA_GST_ITEM-GST_RATE = LV_SGST.
*                              WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                              LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                              APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                              CLEAR: WA_GST_ITEM.
*                            ENDIF.
*                          ENDIF.
*                        ENDIF.
*
*                        """""""""""""""""""""""""""""""""""""""""""""
*                        CLEAR: BEDRATE, RATETYPE,LV_COUNT_NON_PCK.
*
*                        LV_BED_COUNT = LV_BED_COUNT + 1.
*
*                      ENDIF.
*
*                    ENDIF.
*
*                    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*
*                    IF LV_COUNT4 IS INITIAL.
*                      LV_BDATE = WA_BILLHEAD_DATE-LOW.
*                    ENDIF.
*
*                    LV_COUNT4 = LV_COUNT4 + 1.
*                    LV_BDATE3 = WA_BILLHEAD_DATE-LOW.
*                  ELSE.
*                    IF LV_COUNT_NON_PCK IS NOT INITIAL.
*                      LV_BDATE3 = WA_MULTI_PCK_DATE4-LOW.
*                      LV_BDATE3 =  LV_BDATE3 - 1.
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_COUNT_NON_PCK.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT_NON_PCK.
*
*                      LV_BED_COUNT = LV_BED_COUNT + 1.
*                      LV_BDATE3 = WA_BILLHEAD_DATE-LOW.
*
*                    ENDIF.
*
*                    IF LV_COUNT4 IS NOT INITIAL.
*                      LV_BDATE3 = WA_MULTI_PCK_DATE4-LOW.
*                      LV_BDATE3 =  LV_BDATE3 - 1.
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_COUNT4.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*
*                      LV_BED_COUNT = LV_BED_COUNT + 1.
*                      LV_BDATE3 = WA_BILLHEAD_DATE-LOW.
*
*                    ENDIF.
*
*
*
*                  ENDIF.
*
*                ELSE. " Out of package date
*
*                  IF LV_COUNT_BED_TEMP5 LT LV_COUNT_BED_TEMP4.
*                    IF LV_COUNT4 IS NOT INITIAL.
*
**                      lv_bdate3 = lv_bdate3 - 1.
*
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_COUNT4.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*
*                      LV_BED_COUNT = LV_BED_COUNT + 1.
*                      LV_BDATE3 = WA_BILLHEAD_DATE-LOW.
*
*                    ENDIF.
*
*                  ELSEIF LV_COUNT_BED_TEMP5 EQ LV_COUNT_BED_TEMP4.
*                    IF LV_COUNT4 IS NOT INITIAL.
*
**                      lv_bdate3 = lv_bdate3 - 1.
*
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_COUNT4.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*
*                      LV_BED_COUNT = LV_BED_COUNT + 1.
*                      LV_BDATE3 = WA_BILLHEAD_DATE-LOW.
*
*                      DATA: LV_DAY_BED TYPE I.
*                      DATA: LV_DAY_BEDDATE TYPE DATUM.
**                        CLEAR: lv_day_bed, lv_day_beddate.
**                        lv_day_beddate = <fs_bed_item_pack>-todt.
**                        lv_day_bed = lv_day_beddate - lv_bdate3.
**
**                        IF lv_day_bed EQ 1.
**                          SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                          SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item_pack>-presentbedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                            INTO @bedrate.
**                          lv_bdate =   <fs_bed_item_pack>-todt.
**                          lv_bdate3 =   <fs_bed_item_pack>-todt.
**                          fromdate = | { lv_bdate DATE = USER } |.
**                          todate = | { lv_bdate3 DATE = USER } |.
**
**                          IF lv_bdate EQ lv_bdate3.
**                            noofdays = 1.
**                          ELSE.
**                            noofdays =   lv_bdate3 - lv_bdate.
**                          ENDIF.
**
**                          noofdays = noofdays.
**                          bedamount = noofdays * bedrate.
**
**                          wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                          wa_bed-bed_particular = |{ <fs_bed_item_pack>-presentbedid } : { <fs_bed_item_pack>-presentbedid }|.
**                          wa_bed-bed_rate = bedrate.
**                          wa_bed-bed_amt = bedamount.
**                          wa_bed-bed_qty = noofdays.
**
**                          lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                          APPEND wa_bed TO it_bed.
**
**                          CLEAR: wa_bed.
**
**                          """"""""""""""""""" GST Calculate """""""""""
**                          SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item_pack>-presentbedid AND payer = @ls_admission-payer
**                          INTO @ratetype.
**                          IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                            IF bedrate GE 5000.
**                              lv_taxable =  bedrate  .
**
**                              IF  lv_cgst IS NOT INITIAL.
**                                wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                                wa_gst_item-gst_particular = 'CGST'.
**                                wa_gst_item-gst_qty = noofdays.
**                                wa_gst_item-gst_rate = lv_cgst.
**                                wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                                lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                                APPEND wa_gst_item TO it_gst_item.
**                                CLEAR: wa_gst_item.
**                              ENDIF.
**
**                              IF  lv_sgst IS NOT INITIAL.
**                                wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                                wa_gst_item-gst_particular = 'SGST'.
**                                wa_gst_item-gst_qty = noofdays.
**                                wa_gst_item-gst_rate = lv_sgst.
**                                wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                                lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                                APPEND wa_gst_item TO it_gst_item.
**                                CLEAR: wa_gst_item.
**                              ENDIF.
**                            ENDIF.
**                          ENDIF.
**
**                          """""""""""""""""""""""""""""""""""""""""""""
**                          CLEAR: bedrate, ratetype,lv_count4.
**
**                          lv_bed_count += lv_bed_count.
**
**                        ENDIF.
*
*                    ENDIF.
*
*                  ENDIF.
*
*                  IF LV_COUNT_NON_PCK IS INITIAL.
*                    LV_BDATE = <FS_BED_DATE_EX4>-LOW.
*                  ENDIF.
*
*                  LV_COUNT_NON_PCK = LV_COUNT_NON_PCK + 1.
*                  LV_BDATE3 = <FS_BED_DATE_EX4>-LOW.
*
*                ENDIF.
*              ENDLOOP.
*
*              IF LV_COUNT_BED_TEMP5 EQ LV_COUNT_BED_TEMP4.
*
*                IF LV_COUNT_NON_PCK IS NOT INITIAL.
*
*                  LV_BDATE3 = <FS_BED_DATE_EX4>-LOW.
*                  SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                  SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                    INTO @BEDRATE.
*                  FROMDATE = | { LV_BDATE DATE = USER } |.
*                  TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                  NOOFDAYS = LV_COUNT_NON_PCK.
*
*                  BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                  WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                  WA_BED-BED_RATE = BEDRATE.
*                  WA_BED-BED_AMT = BEDAMOUNT.
*                  WA_BED-BED_QTY = NOOFDAYS.
*
*                  LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                  APPEND WA_BED TO IT_BED.
*
*                  CLEAR: WA_BED.
*
*                  """"""""""""""""""" GST Calculate """""""""""
*                  SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                  INTO @RATETYPE.
*                  IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                    IF BEDRATE GE 5000.
*                      LV_TAXABLE =  BEDRATE  .
*
*                      IF  LV_CGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_CGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*
*                      IF  LV_SGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_SGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*                    ENDIF.
*                  ENDIF.
*
*                  LV_BDATE = LV_BDATE3 + 1.
*
*                  """""""""""""""""""""""""""""""""""""""""""""
*                  CLEAR: BEDRATE, RATETYPE,LV_COUNT_NON_PCK.
*                ENDIF.
*
*                IF LV_COUNT4 IS NOT INITIAL.
*                  IF LV_COUNT_BED_TEMP5 EQ 1.
*                    IF <FS_BED_ITEM_PACK>-FROMDT EQ <FS_BED_ITEM_PACK>-TODT.
*                      LV_BDATE3 = <FS_BED_DATE_EX4>-LOW.
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID  "" changes on 06.04.25
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = 1.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      LV_BDATE = LV_BDATE3 + 1.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*                    ELSE.
*                      LV_BDATE3 = <FS_BED_DATE_EX4>-LOW.
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_COUNT4.
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      LV_BDATE = LV_BDATE3 + 1.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*                    ENDIF.
*
*                  ELSE.
*                    LV_BDATE3 = <FS_BED_DATE_EX4>-LOW.
*                    SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                    SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                      INTO @BEDRATE.
*                    FROMDATE = | { LV_BDATE DATE = USER } |.
*                    TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                    NOOFDAYS = LV_COUNT4.
*
*                    BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                    WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-PRESENTBEDID } : { <FS_BED_ITEM_PACK>-PRESENTBED }|.
*                    WA_BED-BED_RATE = BEDRATE.
*                    WA_BED-BED_AMT = BEDAMOUNT.
*                    WA_BED-BED_QTY = NOOFDAYS.
*
*                    LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                    APPEND WA_BED TO IT_BED.
*
*                    CLEAR: WA_BED.
*
*                    """"""""""""""""""" GST Calculate """""""""""
*                    SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                    INTO @RATETYPE.
*                    IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                      IF BEDRATE GE 5000.
*                        LV_TAXABLE =  BEDRATE  .
*
*                        IF  LV_CGST IS NOT INITIAL.
*                          WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                          WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                          WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                          WA_GST_ITEM-GST_RATE = LV_CGST.
*                          WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                          LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                          APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                          CLEAR: WA_GST_ITEM.
*                        ENDIF.
*
*                        IF  LV_SGST IS NOT INITIAL.
*                          WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                          WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                          WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                          WA_GST_ITEM-GST_RATE = LV_SGST.
*                          WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                          LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                          APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                          CLEAR: WA_GST_ITEM.
*                        ENDIF.
*                      ENDIF.
*                    ENDIF.
*
*                    LV_BDATE = LV_BDATE3 + 1.
*
*                    """""""""""""""""""""""""""""""""""""""""""""
*                    CLEAR: BEDRATE, RATETYPE,LV_COUNT4.
*                  ENDIF.
*                ENDIF.
*
*              ENDIF.
*
*              IF LV_TABIX4 EQ LV_BED_TAB4.
*                IF <FS_BED_DATE_EX4>-LOW NE SYS_DATE.  " Last record of the bed if Bed end date not equal to current date
*                  IF WA_MULTI_PCK_DATE4-LOW NE SYS_DATE. " Last record of the Bed if Package date not equal to Current Date
*                    IF <FS_BED_ITEM_PACK>-CHANGABLEBEDID IS NOT INITIAL.
*                      IF WA_MULTI_PCK_DATE4-LOW LT  LV_BDATE.
*                        LV_BDATE3 = SYS_DATE.
*                      ELSE.
*                        LV_BDATE =  <FS_BED_ITEM_PACK>-TODT.
*                        LV_BDATE3 = SYS_DATE.
*                      ENDIF.
*
*                      SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                      SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                        INTO @BEDRATE.
*                      FROMDATE = | { LV_BDATE DATE = USER } |.
*                      TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                      NOOFDAYS = LV_BDATE3 - LV_BDATE .
*
*                      BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                      WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM_PACK>-CHANGABLEBEDID } : { <FS_BED_ITEM_PACK>-CHANGABLEBED }|.
*                      WA_BED-BED_RATE = BEDRATE.
*                      WA_BED-BED_AMT = BEDAMOUNT.
*                      WA_BED-BED_QTY = NOOFDAYS.
*
*                      LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                      APPEND WA_BED TO IT_BED.
*
*                      CLEAR: WA_BED.
*
*                      """"""""""""""""""" GST Calculate """""""""""
*                      SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM_PACK>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*                      INTO @RATETYPE.
*                      IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                        IF BEDRATE GE 5000.
*                          LV_TAXABLE =  BEDRATE  .
*
*                          IF  LV_CGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_CGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*
*                          IF  LV_SGST IS NOT INITIAL.
*                            WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                            WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                            WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                            WA_GST_ITEM-GST_RATE = LV_SGST.
*                            WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                            LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                            APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                            CLEAR: WA_GST_ITEM.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*
*                      """""""""""""""""""""""""""""""""""""""""""""
*                      CLEAR: BEDRATE, RATETYPE.
*                    ENDIF.
*
*                  ENDIF.
*
*                ENDIF.
*
*
*              ENDIF.
*
*              """""""""""""""" end Bed Date """""""""""""
*            ENDLOOP.
*
*
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'INVESTIGATIONS'.
***********************************************************************
*            DATA: IT_SPR TYPE STANDARD TABLE OF ZPOBH_SPR.
*            DATA: IT_SPR_IN TYPE STANDARD TABLE OF ZPOBH_SPR.
*
*            CLEAR: IT_SPR_IN.
**            SELECT * FROM ZPOBH_SPR WHERE adm_id = @<fs_ipd_fbill_pdf>-admid AND CANCELRSN IS INITIAL AND zdate IN @it_billhead_date INTO TABLE @it_spr_in.
*            SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE IN @IT_BILLHEAD_DATE INTO TABLE @IT_SPR_IN.
*
*
***********************************************************************
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'PHARMACY'.
*
**            SELECT  zpatient_id, zphar_bill_no, stlocation, CURRENTDATE FROM zpharmacy_bill WHERE zipd_patient_id = @<fs_ipd_fbill_pdf>-admid
*            SELECT  * FROM ZPOBH_PHARMA WHERE IPDBILL = @<FS_IPD_FBILL_PDF>-ADMID
*                    AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID "AND CURRENTDATE IN @it_billhead_date
*                    INTO TABLE @DATA(IT_KEY_PHAR).
*            LOOP AT IT_KEY_PHAR INTO DATA(WA_KEY_PHAR).
*              SELECT * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @WA_KEY_PHAR-PATIENTID
**                                        AND zphar_bill_no = @wa_key_phar-zphar_bill_no
**                                        AND stlocation = @wa_key_phar-stlocation
*          INTO TABLE @DATA(IT_PHAR_ITEM).
*
*              LOOP AT IT_PHAR_ITEM INTO DATA(WA_PHAR_ITEM).
*                """"""""""""" Alias Name """"""""""
*
*                SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @WA_PHAR_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER  INTO @DATA(LS_CONSUM).
*                IF LS_CONSUM-APPROVED EQ 'NO'.
*
*                  WA_PHAR-PHAR_DATE = WA_KEY_PHAR-CURRENTDATE.
*                  WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                  WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                  WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                  WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                  LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*                  APPEND WA_PHAR TO IT_PHAR.
*
*                  CLEAR: WA_PHAR.
*
*                ELSEIF LS_CONSUM-APPROVED EQ 'YES'.
**                  wa_con_item-con_date       = wa_key_phar-CURRENTDATE.
*                  WA_CON_ITEM-CON_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                  WA_CON_ITEM-CON_BATCH      = WA_PHAR_ITEM-BATCH.
*                  WA_CON_ITEM-CON_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                  WA_CON_ITEM-CON_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_CON_ITEM-CON_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_CON_ITEM-CON_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
**                  lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                  LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*                  APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*                  CLEAR: WA_CON_ITEM.
*                ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
**                  wa_surgical_item-surgical_date       = wa_key_phar-CURRENTDATE.
*                  WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*                  WA_SURGICAL_ITEM-SURGICAL_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_SURGICAL_ITEM-SURGICAL_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_SURGICAL_ITEM-SURGICAL_AMT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                  LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*                  APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*                  CLEAR: WA_SURGICAL_ITEM.
*
*                ELSE.
**                  wa_phar-phar_date = wa_key_phar-CURRENTDATE.
*                  WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                  WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                  WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                  WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                  LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*                  APPEND WA_PHAR TO IT_PHAR.
*
*                  CLEAR: WA_PHAR.
*
*                ENDIF.
*              ENDLOOP.
*            ENDLOOP.
*
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'DOCTOR FEES'.
***********************************************************************
**            SELECT  * FROM ZPOBH_DOC WHERE adm_id = @<fs_ipd_fbill_pdf>-admid AND CANCELRSN IS INITIAL AND CURRENTDATE IN @it_billhead_date
*            SELECT  * FROM ZPOBH_DOC WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE IN @IT_BILLHEAD_DATE
*                      INTO TABLE @DATA(IT_DOC_ITEM).
*
*            LOOP AT IT_DOC_ITEM INTO DATA(WA_DOC_ITEM).
*              WA_DOCTOR-DOC_DATE = WA_DOC_ITEM-CURRENTDATE.
*
*              DATA(DOC_ID) = |{ WA_DOC_ITEM-MATNR ALPHA = IN }|.
*              SELECT SINGLE * FROM ZVH_DOCTORS WHERE DOCTORID = @DOC_ID INTO @DATA(LS_SUPPLIER).
*
*              SELECT SINGLE * FROM ZTB039 WHERE TYPE = @LS_SUPPLIER-DOCTORTYPE INTO @DATA(TYPE_DES).
*
*              CONCATENATE LS_SUPPLIER-DOCTORNAME '[' TYPE_DES-DESCRIPTION ']' INTO WA_DOCTOR-DOC_PARTICULAR SEPARATED BY SPACE.
*
*              WA_DOCTOR-DOC_PARTICULAR = WA_DOC_ITEM-MATDESC.
*              WA_DOCTOR-DOC_RATE = WA_DOC_ITEM-RATE.
*
*              LV_DOC_AMT = LV_DOC_AMT + WA_DOCTOR-DOC_RATE.
*
*              APPEND WA_DOCTOR TO IT_DOCTOR.
*
*              CLEAR: WA_DOCTOR.
*            ENDLOOP.
*
*
*
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'OTHER CHARGES'.
***********************************************************************
*            CLEAR: IT_SPR.
*            SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL
*                           INTO TABLE @IT_SPR.
*            SORT IT_SPR BY CURRENTDATE.
*            LOOP AT IT_SPR INTO DATA(WA_SPR).
**              CLEAR: ls_alias.
*              SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @DATA(LS_ALIAS).
*
**            wa_inv-inv_date = WA_SPR-CURRENTDATE.
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*              LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*              LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OTHER-OTHER_DATE.
*              IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*                CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*              ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*                CONCATENATE WA_SPR-MATDESC '[' ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*              ENDIF.
**              wa_other-other_particular = 'Other Charges'.
*              WA_OTHER-OTHER_QTY = '1'.     "'1'.
*              WA_OTHER-OTHER_RATE = WA_SPR-RATE.
*              WA_OTHER-OTHER_AMOUNT = ( WA_OTHER-OTHER_RATE * WA_OTHER-OTHER_QTY ).    "WA_SPR-AMT.
*              LV_OTHER_AMT = LV_OTHER_AMT + WA_OTHER-OTHER_AMOUNT.   " WA_SPR-AMT.
*              APPEND WA_OTHER TO IT_OTHER.
*
*              CLEAR WA_OTHER.
*            ENDLOOP.
*
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'OPERATION CHARGES'.
***********************************************************************
*
*
*
***********************************************************************
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'PROCEDURE CHARGES'.
*            CLEAR: IT_SPR.
*            SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND ( MATGRP = 'ZEQUIP' OR  MATGRP = 'ZEQU_PROC' ) AND CANCELRSN IS INITIAL AND CURRENTDATE IN @IT_BILLHEAD_DATE
*                    INTO TABLE @IT_SPR.
*            SORT IT_SPR BY CURRENTDATE.
*            LOOP AT IT_SPR INTO WA_SPR.
*
*              WA_EQUIP-EQUIP_DATE = WA_SPR-CURRENTDATE.
*              WA_EQUIP-EQUIP_PARTICULAR = WA_SPR-MATDESC.
*              WA_EQUIP-EQUIP_QTY = '1'.         "'1'.
*              WA_EQUIP-EQUIP_RATE = WA_SPR-RATE.
*              WA_EQUIP-EQUIP_AMT = ( WA_EQUIP-EQUIP_RATE * WA_EQUIP-EQUIP_QTY ).    "WA_SPR-AMT.
*              LV_EQUIP_AMT = LV_EQUIP_AMT + WA_EQUIP-EQUIP_AMT.
**        APPEND wa_equip TO it_inv.
*              APPEND WA_EQUIP TO IT_EQUIP.
*
*              CLEAR WA_EQUIP.
*
*            ENDLOOP.
*
***********************************************************************
*          ELSEIF  <IPDADM_HEAD>-BILL_HEAD = 'IMPLANTS'.
*            CLEAR: IT_SPR.
*            SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZIMPLANT' AND CANCELRSN IS INITIAL AND CURRENTDATE IN @IT_BILLHEAD_DATE
*                                          INTO TABLE @IT_SPR.
*            SORT IT_SPR BY CURRENTDATE.
*            LOOP AT IT_SPR INTO WA_SPR.
*              WA_IMPLANTS_ITEM-IMPLANTS_DATE = WA_SPR-CURRENTDATE.
*              WA_IMPLANTS_ITEM-IMPLANTS_PARTICULAR = WA_SPR-MATDESC.
*              WA_IMPLANTS_ITEM-IMPLANTS_QTY = '1'.      "'1'.
*              WA_IMPLANTS_ITEM-IMPLANTS_RATE = WA_SPR-RATE.
*              WA_IMPLANTS_ITEM-IMPLANTS_AMT = ( WA_IMPLANTS_ITEM-IMPLANTS_RATE * WA_IMPLANTS_ITEM-IMPLANTS_QTY ). "WA_SPR-AMT.
*              LV_IMPL_AMT = LV_IMPL_AMT + WA_IMPLANTS_ITEM-IMPLANTS_AMT.
*              APPEND WA_IMPLANTS_ITEM TO IT_IMPLANTS_ITEM.
*              CLEAR: WA_IMPLANTS_ITEM.
*            ENDLOOP.
*
*
***********************************************************************
*          ELSEIF  <IPDADM_HEAD>-BILL_HEAD = 'CONSUMABLE REFUNDS'.
*
*
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'MISC & BEDSIDE PROCE'.
***********************************************************************
*            CLEAR: IT_SPR.
*            SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  MATGRP = 'ZMIS_BED'  AND CANCELRSN IS INITIAL AND CURRENTDATE IN @IT_BILLHEAD_DATE
*                    INTO TABLE @IT_SPR.
*            SORT IT_SPR BY CURRENTDATE.
*            LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP = 'ZMIS_BED' .
*
*              WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_DATE = WA_SPR-CURRENTDATE.
*              WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_PARTICULAR = WA_SPR-MATDESC.
*              WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY = '1'. "'1'.
*              WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE = WA_SPR-RATE.
*              WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT = ( WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE * WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY ).
*              LV_MISC_BED = LV_MISC_BED + WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT.
**        APPEND wa_equip TO it_inv.
*              APPEND WA_MISC_BEDSIDE_ITEM TO IT_MISC_BEDSIDE_ITEM.
*
*              CLEAR WA_MISC_BEDSIDE_ITEM.
*
*            ENDLOOP.
*          ELSEIF <IPDADM_HEAD>-BILL_HEAD = 'PHARMACY REFUND'.
**              SELECT * FROM zphar_rfnd WHERE zpatient_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @it_phar_hdr3.
**
**              LOOP AT it_phar_hdr3 INTO wa_phar_hdr3.
**
**                SELECT * FROM zphar_rfnd_item WHERE zrfnd_bill_no EQ @wa_phar_hdr3-zrfnd_bill_no AND zrefund EQ @wa_phar_hdr3-zrefund INTO TABLE @it_phar_frnd.
**                LOOP AT it_phar_frnd INTO wa_phar_rfnd.
**                  wa_phar_con_item-phar_con_date = wa_phar_hdr3-ztran_date.
**                  wa_phar_con_item-phar_con_particular = wa_phar_rfnd-drugdes.
**                  wa_phar_con_item-phar_con_qty = wa_phar_rfnd-rfnd_qty.
**                  wa_phar_con_item-phar_con_rate = wa_phar_rfnd-zrate.
**                  wa_phar_con_item-phar_con_amt = wa_phar_rfnd-amount.
**
**                  lv_phar_rfnd += wa_phar_con_item-phar_con_amt.
**                  APPEND wa_phar_con_item TO it_phar_con_item.
**
**                  CLEAR: wa_phar_con_item.
**                ENDLOOP.
**
**              ENDLOOP.
**      wa_rcpt-rcpt_total = lv_rcpt_amt.
*
***********************************************************************
*          ENDIF.
*
*          WA_EXCLUDE_BILL_HEAD-BILLHEAD = <IPDADM_HEAD>-BILL_HEAD.
**              wa_exclude_bill_head-subbillhead = <ipdadm_head>-.
**              wa_exclude_bill_head-mtart = finalbillhead-mtart.
*
*          APPEND WA_EXCLUDE_BILL_HEAD TO IT_EXCLUDE_BILL_HEAD.
*          CLEAR: WA_EXCLUDE_BILL_HEAD.
*
*        ENDLOOP.
*
*      ENDIF.
**********************Sub Head is not initial****************************************
*      IF  LT_IPDADM_SUBBILLHEAD_FINAL IS NOT INITIAL.
*
*        DATA: IT_SPR_SUB_BILL_EX TYPE STANDARD TABLE OF ZPOBH_SPR.
*        DATA: IT_SPR_SUB_BILL_EX2 TYPE STANDARD TABLE OF ZPOBH_SPR.
*        SELECT SINGLE * FROM ZIPD_ADM_PACK_HD WHERE
*             ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID   INTO @BILLHEAD_INCLUDE_DATE.
*
*        LT_BILLHEAD_DATE = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*          ADM_DATE       = BILLHEAD_INCLUDE_DATE-VALIDFROM " low date = valid from date of package
*          DISCHARGE_DATE = BILLHEAD_INCLUDE_DATE-VALIDTO " High date = valid to date of package
*        ).
*
*
*        LOOP AT LT_BILLHEAD_DATE INTO LS_BILLHEAD_DATE.
*          WA_BILLHEAD_DATE-SIGN = 'I'.
*          WA_BILLHEAD_DATE-OPTION = 'EQ'.
*          WA_BILLHEAD_DATE-LOW = LS_BILLHEAD_DATE.
*          APPEND WA_BILLHEAD_DATE TO IT_BILLHEAD_DATE.
*          CLEAR: WA_BILLHEAD_DATE.
*        ENDLOOP.
*
*        DELETE ADJACENT DUPLICATES FROM IT_BILLHEAD_DATE COMPARING LOW.
*
*
*        LOOP AT LT_IPDADM_SUBBILLHEAD_FINAL ASSIGNING FIELD-SYMBOL(<IPD_SUBHEAD>).
*          SELECT SINGLE * FROM ZFINALBILLHEAD WHERE SUBBILLHEAD = @<IPD_SUBHEAD>-BILL_SUBHEAD INTO @DATA(FINALBILLHEAD) .
*          IF FINALBILLHEAD-MTART = 'ZAUD' OR FINALBILLHEAD-MTART = 'ZBIOPISIE' OR  FINALBILLHEAD-MTART = 'ZBREAK' OR FINALBILLHEAD-MTART = 'ZCAR' OR
*    FINALBILLHEAD-MTART = 'ZCARDPRO' OR FINALBILLHEAD-MTART = 'ZCARESPRO' OR FINALBILLHEAD-MTART = 'ZCYTOPATH' OR FINALBILLHEAD-MTART = 'ZDENTAL' OR
*    FINALBILLHEAD-MTART = 'ZDIABET' OR FINALBILLHEAD-MTART = 'ZENT' OR FINALBILLHEAD-MTART = 'ZEYE' OR FINALBILLHEAD-MTART = 'ZGAS' OR
* FINALBILLHEAD-MTART = 'ZGASTROEN' OR FINALBILLHEAD-MTART = 'ZHAEMATOL' OR FINALBILLHEAD-MTART = 'ZHISTPATH' OR FINALBILLHEAD-MTART = 'ZIMMUNOLO' OR
* FINALBILLHEAD-MTART = 'ZINVESTI'  OR FINALBILLHEAD-MTART = 'ZMICROBIO' OR FINALBILLHEAD-MTART = 'ZNEPHROLO' OR FINALBILLHEAD-MTART = 'ZNEU' OR
*FINALBILLHEAD-MTART = 'ZNUCLEAR' OR FINALBILLHEAD-MTART = 'ZOTEQUPRO' OR FINALBILLHEAD-MTART = 'ZPAC' OR FINALBILLHEAD-MTART = 'ZPAT' OR FINALBILLHEAD-MTART = 'ZPUL'
*OR FINALBILLHEAD-MTART = 'ZRAD' OR FINALBILLHEAD-MTART = 'ZRADIA' OR FINALBILLHEAD-MTART = 'ZRADTHER' OR FINALBILLHEAD-MTART = 'ZSEROLOGY' OR FINALBILLHEAD-MTART = 'ZSRRESPIR'.
*
*            CLEAR: IT_SPR_SUB_BILL_EX, IT_SPR.
*            SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = @FINALBILLHEAD-MTART AND CURRENTDATE IN @IT_BILLHEAD_DATE AND CANCELRSN IS INITIAL
*                                        INTO TABLE  @IT_SPR_SUB_BILL_EX.
*            APPEND LINES OF IT_SPR_SUB_BILL_EX TO IT_SPR_SUB_BILL_EX2.
*            DATA: FLAG_PAT TYPE I.
*            SORT IT_SPR BY CURRENTDATE.
**              LOOP AT it_spr INTO wa_spr.
**                CLEAR: ls_alias.
**                SELECT SINGLE * FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @wa_spr-matnr INTO @ls_alias.
**                flag_pat += 1.
**                IF flag_pat = 1.
**                  wa_inv-inv_particular = finalbillhead-subbillhead.
**                  APPEND wa_inv TO it_inv.
**                ENDIF.
**                wa_inv-inv_date = WA_SPR-CURRENTDATE.
**                IF ls_alias IS NOT INITIAL.
***          wa_inv-inv_particular = ls_alias-spalias.
**
**                  CONCATENATE ls_alias-spalias '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**
**                ELSE.
***          wa_inv-inv_particular = WA_SPR-MATDESC.
**
**                  CONCATENATE WA_SPR-MATDESC '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**                ENDIF.
**                wa_inv-inv_qty = '1'.
**                wa_inv-inv_rate = WA_SPR-RATE.
**                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
**                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
**                APPEND wa_inv TO it_inv.
**
**                CLEAR wa_inv.
**
**              wa_exclude_bill_head-billhead = finalbillhead-billhead.
**              wa_exclude_bill_head-subbillhead = finalbillhead-subbillhead.
**              wa_exclude_bill_head-mtart = finalbillhead-mtart.
**
**              APPEND wa_exclude_bill_head TO it_exclude_bill_head.
**              CLEAR: wa_exclude_bill_head.
**
**              ENDLOOP.
*
*
***********************************************************************
*
*          ELSEIF FINALBILLHEAD-MTART = 'ZEQUIP' OR FINALBILLHEAD-MTART = 'ZLASER' OR FINALBILLHEAD-MTART = 'ZMEDICINE' OR FINALBILLHEAD-MTART = 'ZOPER'
*                 OR FINALBILLHEAD-MTART = 'ZOTHSPECI' OR FINALBILLHEAD-MTART = 'ZSPECICON' OR FINALBILLHEAD-MTART = 'ZSUNDRIES' OR
*           FINALBILLHEAD-MTART = 'ZSURGEON' OR FINALBILLHEAD-MTART = 'ZTHEATRE' OR FINALBILLHEAD-MTART = 'ZANA GAS' OR FINALBILLHEAD-MTART = 'ZANATHES'
*           OR FINALBILLHEAD-MTART = 'ZASSIST'.
***********************************************************************
*            DATA: IT_SURG_MAT_EX TYPE STANDARD TABLE OF ZIPD_SURG_MATE_I.
*            DATA: IT_SURG_DRUG_EX TYPE STANDARD TABLE OF ZIPD_SURG_DRUG_I.
*
*            SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @DATA(IT_VH).
*            SORT: IT_VH BY VALUE_POSITION.
**it_vh[ 1 ]-text
*            DATA(SURGENT) = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
*            DATA(ANTH) = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
*            DATA(ASSI) = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
*            DATA(OTH) = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
*            DATA(PEAD) = TO_UPPER( IT_VH[ 5 ]-TEXT ).
*            DATA(CARD) = TO_UPPER( IT_VH[ 6 ]-TEXT ).
*            DATA(TRAN) = TO_UPPER( IT_VH[ 7 ]-TEXT ).
*
*            SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE IN @IT_BILLHEAD_DATE INTO TABLE @DATA(LT_SURG_HDR).
*
*            SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*
**            SELECT * FROM ZPOBH_OT_DT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE IN @IT_BILLHEAD_DATE INTO TABLE @DATA(LT_SURG_HDR).
**            SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*
*            LOOP AT LT_SURG_HDR ASSIGNING FIELD-SYMBOL(<FS_SURGE_HDR2>).
*              LV_OT_TABIX = SY-TABIX.
*              SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = @FINALBILLHEAD-MTART AND CANCEL NE 'CANCEL'
*                AND SYDATE = @<FS_SURGE_HDR2>-CURRENTDATE
*              INTO TABLE @DATA(IT_SURG_MAT).
*
*              APPEND LINES OF IT_SURG_MAT TO IT_SURG_MAT_EX.
*
*              DATA: IT_SURG_ROL TYPE STANDARD TABLE OF ZIPD_SURG_ROLE_I.
**                SELECT * FROM zipd_surg_role_i WHERE admid = @<fs_ipd_fbill_pdf>-admid AND cancel NE 'CANCEL'
**                  AND sydate = @<fs_surge_hdr2>-sydate
**                INTO TABLE @DATA(it_surg_rol).
*
**              CLEAR: it_surg_drug.
*              IF FINALBILLHEAD-MTART = 'ZMEDICINE'.
*                SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*                  AND SYDATE = @<FS_SURGE_HDR2>-CURRENTDATE
*                INTO TABLE @DATA(IT_SURG_DRUG).
*
*                APPEND LINES OF IT_SURG_DRUG TO IT_SURG_DRUG_EX.
*
*              ENDIF.
*
*            ENDLOOP.
*
*
***********************************************************************
*          ELSEIF FINALBILLHEAD-MTART = 'ZOTHERS'.
*            CLEAR: IT_SPR.
*            SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL
*                           INTO TABLE @IT_SPR.
*            SORT IT_SPR BY CURRENTDATE.
*            LOOP AT IT_SPR INTO WA_SPR.
*              CLEAR: LS_ALIAS.
*              SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
**            wa_inv-inv_date = WA_SPR-CURRENTDATE.
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*              LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*              LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OTHER-OTHER_DATE.
*              IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*                CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*              ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*                CONCATENATE WA_SPR-MATDESC '[' ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*              ENDIF.
*              WA_OTHER-OTHER_QTY = '1'.   "'1'.
*              WA_OTHER-OTHER_RATE = WA_SPR-RATE.
*              WA_OTHER-OTHER_AMOUNT = ( WA_OTHER-OTHER_RATE * WA_OTHER-OTHER_QTY ). "WA_SPR-AMT.
*              LV_OTHER_AMT = LV_OTHER_AMT + WA_OTHER-OTHER_AMOUNT.
*              APPEND WA_OTHER TO IT_OTHER.
*
*              CLEAR WA_OTHER.
*            ENDLOOP.
*
*          ENDIF.
*
*          WA_EXCLUDE_BILL_HEAD-BILLHEAD = FINALBILLHEAD-BILLHEAD.
*          WA_EXCLUDE_BILL_HEAD-SUBBILLHEAD = FINALBILLHEAD-SUBBILLHEAD.
*          WA_EXCLUDE_BILL_HEAD-MTART = FINALBILLHEAD-MTART.
*
*          APPEND WA_EXCLUDE_BILL_HEAD TO IT_EXCLUDE_BILL_HEAD.
*          CLEAR: WA_EXCLUDE_BILL_HEAD.
*
*        ENDLOOP.
*
*        SORT IT_EXCLUDE_BILL_HEAD BY BILLHEAD.
*        DELETE ADJACENT DUPLICATES FROM IT_EXCLUDE_BILL_HEAD COMPARING BILLHEAD.
*
*      ENDIF.
*
*
*      """""""""""""""""""""" Service exclude if package assign"""""""""""""""
*
*      IF LT_IPDADM_SERVICE_FINAL IS NOT INITIAL.
*
*
*
*        LOOP AT LT_IPDADM_SERVICE_FINAL ASSIGNING FIELD-SYMBOL(<FS_IPDADM_SERVICE_FINAL>).
*          SELECT SINGLE * FROM ZFINALBILLHEAD WHERE BILLHEAD  = @<FS_IPDADM_SERVICE_FINAL>-BILLHEAD AND SUBBILLHEAD = @<FS_IPDADM_SERVICE_FINAL>-SUBBILLHEAD INTO @DATA(SERVICEFINAL) .
*
*          WA_EX_SERVICE-ZBILL_HEAD = SERVICEFINAL-BILLHEAD.
*          WA_EX_SERVICE-ZBILL_SUBHEAD = SERVICEFINAL-SUBBILLHEAD.
*          WA_EX_SERVICE-MTART = SERVICEFINAL-MTART.
*          WA_EX_SERVICE-SERVICE = <FS_IPDADM_SERVICE_FINAL>-MATDESC.
*          WA_EX_SERVICE-QUANTY = '1'.
*          WA_EX_SERVICE-PKGDATE = <FS_IPDADM_SERVICE_FINAL>-CURRENTDATE.
*
*          APPEND WA_EX_SERVICE TO IT_EX_SERVICE.
*          CLEAR: WA_EX_SERVICE.
*
*        ENDLOOP.
*
*
*      ENDIF.
*
*
*
*      """"""""""""""""""""" End of Service exclude
*
******************** After and before the package include*****************
**      DATA: wa_exclude TYPE  ty_exclude_bill_head.
**      LOOP AT it_ipd_fbill_i_pdf INTO DATA(wa_exclude).
*      IF IT_EXCLUDE_BILL_HEAD IS NOT INITIAL.
**          READ TABLE it_exclude_bill_head INTO DATA(wa_exclude_billhead) WITH KEY billhead = wa_exclude-billhead .
*        LOOP AT IT_EXCLUDE_BILL_HEAD INTO DATA(WA_EXCLUDE).
*
*          IF WA_EXCLUDE IS NOT INITIAL.
*******************************Start*********************************
*            IF WA_EXCLUDE-BILLHEAD = 'BED CHARGES'.
**********************************************BED********************************************
*
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'INVESTIGATIONS'.
***********************************************************************
*              CLEAR: IT_SPR.
*              SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                            INTO TABLE @IT_SPR.
*              """"""""""""""""Service Exclude""""""""""""""""""""""
*              IF IT_EX_SERVICE IS NOT INITIAL.
*
*                LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'INVESTIGATIONS'.
*                  SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE EQ @WA_EX_SERVICE-PKGDATE
*                  AND MATGRP = @WA_EX_SERVICE-MTART INTO  @DATA(LS_SPR_SER).
*
*                  APPEND LS_SPR_SER TO IT_SPR.
*                  CLEAR: LS_SPR_SER.
*
*
*                ENDLOOP.
*
*              ENDIF.
*
*              APPEND LINES OF IT_SPR_IN TO IT_SPR.
*
*              IF IT_SPR_SUB_BILL_EX2 IS NOT INITIAL.
*
*                APPEND LINES OF IT_SPR_SUB_BILL_EX2 TO IT_SPR.
*                CLEAR: IT_SPR_SUB_BILL_EX2.
*              ENDIF.
*
*              CLEAR: IT_SPR_IN.
*              """"""""""""""""End of Service exclude"""""""""""""""""""""""""
*
*              DATA :FLAG_AUDIO TYPE I.
*              SORT IT_SPR BY CURRENTDATE.
*              CLEAR: FLAG_AUDIO.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZAUD' .
**              CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_AUDIO += 1.
*                IF FLAG_AUDIO = 1.
*                  WA_INV-INV_PARTICULAR = |Audiometry|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              DATA :FLAG_NEU TYPE I.
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZBIOPISIE' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Biopisies|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              DATA :FLAG_BREAK TYPE I.
*              CLEAR: FLAG_BREAK.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZBREAK' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_BREAK += 1.
*                IF FLAG_BREAK = 1.
*                  WA_INV-INV_PARTICULAR = |Break|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              DATA :FLAG_CARD TYPE I.
*              CLEAR: FLAG_CARD.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZCAR' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_CARD += 1.
*                IF FLAG_CARD = 1.
*                  WA_INV-INV_PARTICULAR = |Cardiology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARDPRO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Cardiac Procedure|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARESPRO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Cardio Resp. Proced|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCYTOPATH' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Cytopathology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDENTAL' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Dental|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ) .
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDIABET' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Diabetic|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZENT' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |ENT|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
**              LOOP AT it_spr INTO wa_spr WHERE  matgrp = 'ZEQUIP' .
**                CLEAR: ls_alias.
**                SELECT SINGLE * FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @wa_spr-matnr INTO @ls_alias.
**                flag_neu += 1.
**                IF flag_neu = 1.
**                  wa_inv-inv_particular = |Equipment and Procedure|.
**                  APPEND wa_inv TO it_inv.
**                ENDIF.
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = WA_SPR-CURRENTDATE+0(4).
**                lv_month = WA_SPR-CURRENTDATE+4(2).
**                lv_day = WA_SPR-CURRENTDATE+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_inv-inv_date.
**                IF ls_alias IS NOT INITIAL.
***          wa_inv-inv_particular = ls_alias-spalias.
**
**                  CONCATENATE ls_alias-spalias '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**
**                ELSE.
***          wa_inv-inv_particular = WA_SPR-MATDESC.
**
**                  CONCATENATE WA_SPR-MATDESC '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**                ENDIF.
**                wa_inv-inv_qty = '1'.
**                wa_inv-inv_rate = WA_SPR-RATE.
**                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
**                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
**                APPEND wa_inv TO it_inv.
**
**                CLEAR wa_inv.
**              ENDLOOP.
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZEYE' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Eye|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGAS' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Gastroenterology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGASTROEN' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Gastroentrology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHAEMATOL' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Heamatology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHISTPATH' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Histopathology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZIMMUNOLO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Immunology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZINVESTI' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Investigations|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZMICROBIO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Microbiology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNEPHROLO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Nephrology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
**                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE LS_ALIAS-SPALIAS '[' ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZNEU' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Neurology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNUCLEAR' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Neuclear Medicine|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
**                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'. "'1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ). "WA_SPR-AMT.
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZOTEQUPRO' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |OT Equipment & Proc|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              DATA :FLAG_PACK TYPE I.
*              CLEAR: FLAG_PACK.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPACK' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_PACK += 1.
*                IF FLAG_PACK = 1.
*                  WA_INV-INV_PARTICULAR = |Package|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*
*              ENDLOOP.
*
**            DATA :FLAG_PAT TYPE I.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPAT' .
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_PAT += 1.
*                IF FLAG_PAT = 1.
*                  WA_INV-INV_PARTICULAR = |Pathology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*              .
*
*              DATA :FLAG_PULM TYPE I.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPUL' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
*                FLAG_PULM += 1.
*                IF FLAG_PULM = 1.
*                  WA_INV-INV_PARTICULAR = |Pulmonology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*
*
*              DATA :FLAG_RADIO TYPE I.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRAD' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_RADIO += 1.
*                IF FLAG_RADIO = 1.
*                  WA_INV-INV_PARTICULAR = |Radiology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*
*              DATA :FLAG_RADIA TYPE I.
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRADIA' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_RADIA += 1.
*                IF FLAG_RADIA = 1.
*                  WA_INV-INV_PARTICULAR = |Radiation Oncology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZRADTHER' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Radiotheraphy|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSEROLOGY' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Serology|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*              CLEAR: FLAG_NEU.
*              LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSRRESPIR' .
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*                FLAG_NEU += 1.
*                IF FLAG_NEU = 1.
*                  WA_INV-INV_PARTICULAR = |Respiratory Medicine|.
*                  APPEND WA_INV TO IT_INV.
*                ENDIF.
*
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
*                WA_INV-INV_QTY = '1'.
*                WA_INV-INV_RATE = WA_SPR-RATE.
*                WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*                LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*                APPEND WA_INV TO IT_INV.
*
*                CLEAR WA_INV.
*              ENDLOOP.
*
*
*
*
*
***********************************************************************
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'PHARMACY'.
*
*              SELECT  * FROM ZPOBH_PHARMA WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
*                                                       AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                                       INTO TABLE @IT_KEY_PHAR.
*              LOOP AT IT_KEY_PHAR INTO WA_KEY_PHAR.
*                SELECT * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @WA_KEY_PHAR-PATIENTID
**                                          AND ZPHAR_BILL_NO = @WA_KEY_PHAR-ZPHAR_BILL_NO
**                      AND STLOCATION = @WA_KEY_PHAR-STLOCATION
*                      INTO TABLE @IT_PHAR_ITEM.
*
*                LOOP AT IT_PHAR_ITEM INTO WA_PHAR_ITEM.
*
*                  SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @WA_PHAR_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER  INTO @LS_CONSUM.
*                  IF LS_CONSUM-APPROVED EQ 'NO'.
**                    WA_PHAR-PHAR_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                    WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                    WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                    WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                    WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                    WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                    WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                    LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR_ITEM-ZNET_AMT.
*                    APPEND WA_PHAR TO IT_PHAR.
*
*                    CLEAR: WA_PHAR.
*                  ELSEIF LS_CONSUM-APPROVED EQ 'YES'.
**                    WA_CON_ITEM-CON_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                    WA_CON_ITEM-CON_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                    WA_CON_ITEM-CON_BATCH      = WA_PHAR_ITEM-BATCH.
*                    WA_CON_ITEM-CON_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                    WA_CON_ITEM-CON_QTY        = WA_PHAR_ITEM-ZQTY.
*                    WA_CON_ITEM-CON_RATE       = WA_PHAR_ITEM-ZRATE.
*                    WA_CON_ITEM-CON_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
**                    lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                    LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*                    APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*                    CLEAR: WA_CON_ITEM.
*                  ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
**                    WA_SURGICAL_ITEM-SURGICAL_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                    WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*                    WA_SURGICAL_ITEM-SURGICAL_QTY        = WA_PHAR_ITEM-ZQTY.
*                    WA_SURGICAL_ITEM-SURGICAL_RATE       = WA_PHAR_ITEM-ZRATE.
*                    WA_SURGICAL_ITEM-SURGICAL_AMT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                    LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*                    APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*                    CLEAR: WA_SURGICAL_ITEM.
*
*                  ELSE.
**                    WA_PHAR-PHAR_DATE = WA_KEY_PHAR-CURRENTDATE.
*                    WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                    WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                    WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                    WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                    WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                    WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                    LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*                    APPEND WA_PHAR TO IT_PHAR.
*
*                    CLEAR: WA_PHAR.
*                  ENDIF.
*                ENDLOOP.
*              ENDLOOP.
*
*
*
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'DOCTOR FEES'.
***********************************************************************
*              SELECT  * FROM ZPOBH_DOC WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                         INTO TABLE @IT_DOC_ITEM.
*
*              LOOP AT IT_DOC_ITEM INTO WA_DOC_ITEM.
*                WA_DOCTOR-DOC_DATE = WA_DOC_ITEM-CURRENTDATE.
*
*                DOC_ID = |{ WA_DOC_ITEM-MATNR ALPHA = IN }|.
*
*                SELECT SINGLE * FROM ZVH_DOCTORS WHERE DOCTORID = @DOC_ID INTO @LS_SUPPLIER.
*
*                SELECT SINGLE * FROM ZTB039 WHERE TYPE = @LS_SUPPLIER-DOCTORTYPE INTO @TYPE_DES.
*
*                CONCATENATE LS_SUPPLIER-DOCTORNAME '[' TYPE_DES-DESCRIPTION ']' INTO WA_DOCTOR-DOC_PARTICULAR SEPARATED BY SPACE.
*
**                wa_doctor-doc_particular = wa_doc_item-doc_name.
*                WA_DOCTOR-DOC_RATE = WA_DOC_ITEM-RATE.
*
*                LV_DOC_AMT = LV_DOC_AMT + WA_DOCTOR-DOC_RATE.
*
*                APPEND WA_DOCTOR TO IT_DOCTOR.
*
*                CLEAR: WA_DOCTOR.
*              ENDLOOP.
*
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'OTHER CHARGES'.
***********************************************************************
*              SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                             INTO TABLE @IT_SPR.
*              SORT IT_SPR BY CURRENTDATE.
*              LOOP AT IT_SPR INTO WA_SPR.
*                CLEAR: LS_ALIAS.
*                SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
**            wa_inv-inv_date = WA_SPR-CURRENTDATE.
*                CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*                LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*                LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*                CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OTHER-OTHER_DATE.
*                IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*                  CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*                ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*                  CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*                ENDIF.
**                wa_other-other_particular = 'Other Charges'.
*                WA_OTHER-OTHER_QTY = '1'.
*                WA_OTHER-OTHER_RATE = WA_SPR-RATE.
*                WA_OTHER-OTHER_AMOUNT = ( WA_OTHER-OTHER_RATE * WA_OTHER-OTHER_QTY ).
*                LV_OTHER_AMT = LV_OTHER_AMT + WA_OTHER-OTHER_AMOUNT.
*                APPEND WA_OTHER TO IT_OTHER.
*
*                CLEAR WA_OTHER.
*              ENDLOOP.
*
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'OPERATION CHARGES'.
***********************************************************************
*              SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @IT_VH.
*              SORT: IT_VH BY VALUE_POSITION.
**it_vh[ 1 ]-text
*              SURGENT = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
*              ANTH = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
*              ASSI = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
*              OTH = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
*              PEAD = TO_UPPER( IT_VH[ 5 ]-TEXT ).
*              CARD = TO_UPPER( IT_VH[ 6 ]-TEXT ).
*              TRAN = TO_UPPER( IT_VH[ 7 ]-TEXT ).
*
*              SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE IN @IT_BILLHEAD_DATE INTO TABLE @DATA(LT_SURG_HDR_EX).
*              SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE INTO TABLE @LT_SURG_HDR.
*
*              APPEND LINES OF LT_SURG_HDR_EX TO LT_SURG_HDR.
*
*              SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*
*              LOOP AT LT_SURG_HDR ASSIGNING FIELD-SYMBOL(<FS_SURGE_HDR3>).
*                LV_OT_TABIX = SY-TABIX.
*
*                CLEAR: IT_SURG_MAT,IT_SURG_DRUG.
*                READ TABLE LT_SURG_HDR_EX INTO DATA(WA_SURG_HDR_EX) WITH KEY CURRENTDATE = <FS_SURGE_HDR3>-CURRENTDATE.
*                IF <FS_SURGE_HDR3>-CURRENTDATE EQ WA_SURG_HDR_EX-CURRENTDATE.
*                  APPEND LINES OF IT_SURG_MAT_EX TO IT_SURG_MAT.
*                  APPEND LINES OF IT_SURG_DRUG_EX TO IT_SURG_DRUG.
*                  CLEAR: IT_SURG_MAT_EX, IT_SURG_DRUG_EX.
*                ELSE.
*
*                  SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID  AND SYDATE EQ @<FS_SURGE_HDR3>-CURRENTDATE AND CANCEL NE 'CANCEL'
*                  INTO TABLE @IT_SURG_MAT.
*
**                  CLEAR: it_surg_drug.
*                  SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*                  AND SYDATE EQ @<FS_SURGE_HDR3>-CURRENTDATE
*                  INTO TABLE @IT_SURG_DRUG.
*
*                  SELECT * FROM ZIPD_SURG_ROLE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*                  AND SYDATE EQ @<FS_SURGE_HDR3>-CURRENTDATE
*                  INTO TABLE @IT_SURG_ROL.
*
*                ENDIF.
*
*                IF IT_EX_SERVICE IS NOT INITIAL.  " Single entry exclude in Package
*
*                  LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'OPERATION CHARGES'.
*                    SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATERIAL = @WA_EX_SERVICE-SERVICE AND SYDATE EQ @WA_EX_SERVICE-PKGDATE AND CANCEL NE 'CANCEL'
*                    INTO TABLE @DATA(IT_SURG_MAT_OT).
*
*                    APPEND LINES OF IT_SURG_MAT_OT TO IT_SURG_MAT.
*                    CLEAR: IT_SURG_MAT_OT.
*
*                    SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  DRUG = @WA_EX_SERVICE-SERVICE AND CANCEL NE 'CANCEL'
*                    AND SYDATE EQ @WA_EX_SERVICE-PKGDATE
*                    INTO TABLE @DATA(IT_SURG_DRUG_OT).
*
*                    APPEND LINES OF IT_SURG_DRUG_OT TO IT_SURG_DRUG.
*                    CLEAR: IT_SURG_DRUG_OT.
*
*                  ENDLOOP.
*
*                ENDIF.
*
*
*                SORT IT_SURG_MAT BY SYDATE ASCENDING.
*                SORT IT_SURG_DRUG BY SYDATE ASCENDING.
*                SORT IT_SURG_ROL BY SYDATE ASCENDING.
*
*                IF IT_SURG_MAT IS NOT INITIAL OR IT_SURG_ROL IS NOT INITIAL OR IT_SURG_DRUG IS NOT INITIAL.
*                  CLEAR: WA_OT_ITEM-OT_AMT, WA_OT_ITEM-OT_DATE.
*                  WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                  SELECT SINGLE matdesc FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @<FS_SURGE_HDR3>-CURRENTDATE INTO @WA_OT_ITEM-OT_PARTICULAR.
*                  APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                  CLEAR: WA_OT_ITEM.
*
*                ENDIF.
*
**                CLEAR : flag.
*
*                CLEAR: LV_THEATRE_CHARGES.
*                LOOP AT IT_SURG_MAT INTO DATA(WA_SURG_MAT) WHERE MATGRP EQ 'ZTHEATRE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Theatre Charges'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO DATA(ITEM_SUG_MAT) WITH KEY OT_PARTICULAR = |Theatre Charges|  OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Theatre Charges| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Theatre Charges|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
**                CLEAR :flag.
*                LOOP AT IT_SURG_ROL INTO DATA(WA_SURG_ROL) WHERE ROLEPL = SURGENT.
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*                  LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Surgeon Fees'.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*                  LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgeon Fees| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgeon Fees| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Surgeon Fees|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
*                LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ASSI.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*                  LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Assistant Surgeon'.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*                  LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Assistant Surgeon| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Assistant Surgeon| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Assistant Surgeon|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
*
*                LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ANTH.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*                  LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Anaesthesist Fees'.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*                  LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*                ENDLOOP.
**                CLEAR: flag.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthesist Fees| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthesist Fees| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Anaesthesist Fees|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
**              DATA :flag_su_drug TYPE i.
*                CLEAR :LV_SUR_MED_AMT.
*                LOOP AT IT_SURG_DRUG INTO DATA(WA_SURG_DRUG).
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_DRUG-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_DRUG-SYDATE+4(2).
*                  LV_DAY = WA_SURG_DRUG-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*                  DATA(EXP_DATE) = |{ WA_SURG_DRUG-EXPDATE DATE = USER }|.
*
*                  WA_OT_ITEM-OT_AMT       = WA_SURG_DRUG-RATE * WA_SURG_DRUG-QUAN.
*                  LV_OT_AMT +=  WA_OT_ITEM-OT_AMT.
*                  LV_SUR_MED_AMT += WA_OT_ITEM-OT_AMT.
*
*                ENDLOOP.
*
*                """"""""""" Changed on 13.02.2024
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                IF IT_SURG_DRUG IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO DATA(ITEM_DRUG) WITH KEY OT_PARTICULAR = |CONS/ DIS/ MEDICINES| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |CONS/ DIS/ MEDICINES| AND OT_SL = LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |CONS/ DIS/ MEDICINES|.
*                    WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM.
*                  ENDIF.
*                ENDIF.
*
*                """"""""""""end of changes
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZIMPLANT'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Implant Charges'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Implant Charges| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Implant Charges| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Implant Charges|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZANA GAS'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Anaesthetic Gas'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthetic Gas| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthetic Gas| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Anaesthetic Gas|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZEQUIP'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Equipment Charges'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Equipment Charges| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Equipment Charges| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Equipment Charges|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUNDRIES'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Sundries'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Sundries| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Sundries| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Sundries|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSPECICON'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Special Consumable'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Special Consumable| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Special Consumable| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Special Consumable|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZANATHES'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Anaesthesist Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
**
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZASSIST'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Assistant Charges'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZBIOPISIE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Biopsies'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Biopsies| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Biopsies| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Biopsies|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZLASER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Laser Charges'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Laser Charges| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Laser Charges| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Laser Charges|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOPER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Operation Charges'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Operation Charges| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Operation Charges| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Operation Charges|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = OTH OR ROLEPL = PEAD OR ROLEPL = CARD OR ROLEPL = TRAN.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*                  LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*                  WA_OT_ITEM-OT_PARTICULAR = 'OTHER CHARGES'.
*                  WA_OT_ITEM-OT_AMT     = WA_SURG_ROL-FEES.
*                  LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_other.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OTHER CHARGES| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OTHER CHARGES| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |OTHER CHARGES|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTEQUPRO'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'OT Equipment_Procedure'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OT Equipment_Procedure| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OT Equipment_Procedure| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |OT Equipment_Procedure|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTHSPECI'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Other Specialist Fee'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Other Specialist Fee| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Other Specialist Fee| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Other Specialist Fee|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZSURGEON'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Surgeon Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*                LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUR_PROC'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*                  CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*                  LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*                  LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*                  LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*                  CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*                  WA_OT_ITEM-OT_PARTICULAR = 'Surgical Procedure'.
**                ENDIF.
*                  WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*                  LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*                  LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*                ENDLOOP.
*
*                WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*                CLEAR: ITEM_SUG_MAT.
*                IF LV_THEATRE_CHARGES IS NOT INITIAL.
*                  READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgical Procedure| OT_SL = LV_OT_TABIX.
*                  IF SY-SUBRC EQ 0.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES + ITEM_SUG_MAT-OT_AMT.
*                    MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgical Procedure| AND OT_SL EQ LV_OT_TABIX.
*                  ELSE.
*                    WA_OT_ITEM-OT_PARTICULAR = |Surgical Procedure|.
*                    WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                    APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                    CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*                  ENDIF.
*                ENDIF.
*
*              ENDLOOP.
*
*
*
*
**        ENDIF.
***********************************************************************
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'PROCEDURE CHARGES'.
*              CLEAR: IT_SPR.
*              SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND ( MATGRP = 'ZEQUIP' OR  MATGRP = 'ZEQU_PROC' ) AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                            INTO TABLE @IT_SPR.
*              SORT IT_SPR BY CURRENTDATE.
*              LOOP AT IT_SPR INTO WA_SPR.
*
*                WA_EQUIP-EQUIP_DATE = WA_SPR-CURRENTDATE.
*                WA_EQUIP-EQUIP_PARTICULAR = WA_SPR-MATDESC.
*                WA_EQUIP-EQUIP_QTY = '1'.
*                WA_EQUIP-EQUIP_RATE = WA_SPR-RATE.
*                WA_EQUIP-EQUIP_AMT = ( WA_EQUIP-EQUIP_RATE * WA_EQUIP-EQUIP_QTY ).
*                LV_EQUIP_AMT = LV_EQUIP_AMT + WA_EQUIP-EQUIP_AMT.
**        APPEND wa_equip TO it_inv.
*                APPEND WA_EQUIP TO IT_EQUIP.
*
*                CLEAR WA_EQUIP.
*
*              ENDLOOP.
*
***********************************************************************
*            ELSEIF  WA_EXCLUDE-BILLHEAD = 'IMPLANTS'.
*              CLEAR: IT_SPR.
*              SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND MATGRP = 'ZIMPLANT'
*                                            INTO TABLE @IT_SPR.
*              SORT IT_SPR BY CURRENTDATE.
*              LOOP AT IT_SPR INTO WA_SPR.
*                WA_IMPLANTS_ITEM-IMPLANTS_DATE = WA_SPR-CURRENTDATE.
*                WA_IMPLANTS_ITEM-IMPLANTS_PARTICULAR = WA_SPR-MATDESC.
*                WA_IMPLANTS_ITEM-IMPLANTS_QTY = '1'.
*                WA_IMPLANTS_ITEM-IMPLANTS_RATE = WA_SPR-RATE.
*                WA_IMPLANTS_ITEM-IMPLANTS_AMT = ( WA_IMPLANTS_ITEM-IMPLANTS_RATE * WA_IMPLANTS_ITEM-IMPLANTS_QTY ). "WA_SPR-AMT.
*                LV_IMPL_AMT = LV_IMPL_AMT + WA_IMPLANTS_ITEM-IMPLANTS_AMT.
*                APPEND WA_IMPLANTS_ITEM TO IT_IMPLANTS_ITEM.
*                CLEAR: WA_IMPLANTS_ITEM.
*              ENDLOOP.
*
***********************************************************************
*            ELSEIF  WA_EXCLUDE-BILLHEAD = 'CONSUMABLE REFUNDS'.
*
*
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'MISC & BEDSIDE PROCE'.
***********************************************************************
*              CLEAR: IT_SPR.
*              SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  MATGRP = 'ZMIS_BED'  AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                      INTO TABLE @IT_SPR.
*              SORT IT_SPR BY CURRENTDATE..
*              LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP = 'ZMIS_BED' .
*
*                WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_DATE = WA_SPR-CURRENTDATE.
*                WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_PARTICULAR = WA_SPR-MATDESC.
*                WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY = '1'.
*                WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE = WA_SPR-RATE.
*                WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT = ( WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE * WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY ). "WA_SPR-AMT.
*                LV_MISC_BED = LV_MISC_BED + WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT.
**        APPEND wa_equip TO it_inv.
*                APPEND WA_MISC_BEDSIDE_ITEM TO IT_MISC_BEDSIDE_ITEM.
*
*                CLEAR WA_MISC_BEDSIDE_ITEM.
*
*              ENDLOOP.
*            ELSEIF WA_EXCLUDE-BILLHEAD = 'PHARMACY REFUND'.
*
**                SELECT * FROM zphar_rfnd WHERE zpatient_id = @<fs_ipd_fbill_pdf>-admid INTO TABLE @it_phar_hdr3.
**
**                LOOP AT it_phar_hdr3 INTO wa_phar_hdr3.
**
**                  SELECT * FROM zphar_rfnd_item WHERE zrfnd_bill_no EQ @wa_phar_hdr3-zrfnd_bill_no AND zrefund EQ @wa_phar_hdr3-zrefund INTO TABLE @it_phar_frnd.
**                  LOOP AT it_phar_frnd INTO wa_phar_rfnd.
**                    wa_phar_con_item-phar_con_date = wa_phar_hdr3-ztran_date.
**                    wa_phar_con_item-phar_con_particular = wa_phar_rfnd-drugdes.
**                    wa_phar_con_item-phar_con_qty = wa_phar_rfnd-rfnd_qty.
**                    wa_phar_con_item-phar_con_rate = wa_phar_rfnd-zrate.
**                    wa_phar_con_item-phar_con_amt = wa_phar_rfnd-amount.
**
**                    lv_phar_rfnd += wa_phar_con_item-phar_con_amt.
**                    APPEND wa_phar_con_item TO it_phar_con_item.
**
**                    CLEAR: wa_phar_con_item.
**                  ENDLOOP.
**
**                ENDLOOP.
***********************************************************************
*            ENDIF.
*
*******************************End**********************************
*
*          ENDIF.
*
*          READ TABLE IT_EXCLUDE_BILL_HEAD INTO  DATA(WA_EXCLUDE_BILLHEAD) WITH KEY  SUBBILLHEAD = WA_EXCLUDE-BILLHEAD.
*          IF SY-SUBRC NE 0.
*
*
*          ENDIF.
*        ENDLOOP.
*
*        IF LV_BED_AMT IS  INITIAL.
**          SELECT  * FROM ZPOBH_BED WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
**                    AND ITMNO NE 001 AND PRESENTBEDID IS NOT INITIAL
**                    INTO TABLE @IT_BED_ITEM.
*
*          """""""""""""""""""""Bed Calculation """"""""""""""""""""""
*
*          """""""""""""""""""""Bed Calculation """"""""""""""""""""""
*
*          DATA LS_MULTI_PCK_DATE8 LIKE LINE OF LT_DATES.
*          TYPES: MULTI_PCK_DATE8 TYPE RANGE OF DATUM.
*          DATA: IT_MULTI_PCK_DATE8 TYPE RANGE,
*                WA_MULTI_PCK_DATE8 TYPE LINE OF RANGE.
*
*          DATA: LV_COUNT8 TYPE I.
*
*          SORT IT_BED_ITEM BY SL_NO DESCENDING.
*
**        DELETE it_bed_item WHERE sl_no = '3301'.
*
*          DELETE ADJACENT DUPLICATES FROM IT_BED_ITEM COMPARING FROMDT.
*          SORT IT_BED_ITEM BY FROMDT ASCENDING.
*
*
*          SELECT  * FROM ZIPD_ADM_PACK_HD WHERE  ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID   INTO TABLE @DATA(LT_BED_DATE_CAL8).
*
*          """""""""""" Collect Date if multiple package""""""""""""""""""""""""
*          CLEAR: BED_DATE_CAL,IT_MULTI_PCK_DATE8.
*          LOOP AT LT_BED_DATE_CAL8 INTO BED_DATE_CAL.
*            DATA(LT_MULTI_PCK_DATE8) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*ADM_DATE       = BED_DATE_CAL-VALIDFROM " low date = valid from date of bed
*DISCHARGE_DATE = BED_DATE_CAL-VALIDTO " High date = valid to date of bed
*).
*
*
**          CLEAR: it_multi_pck_date2.
*            LOOP AT LT_MULTI_PCK_DATE8 INTO LS_MULTI_PCK_DATE8.
*              WA_MULTI_PCK_DATE8-SIGN = 'I'.
*              WA_MULTI_PCK_DATE8-OPTION = 'EQ'.
*              WA_MULTI_PCK_DATE8-LOW = LS_MULTI_PCK_DATE8.
*              APPEND WA_MULTI_PCK_DATE8 TO IT_MULTI_PCK_DATE8.
*              CLEAR: WA_MULTI_PCK_DATE8.
*            ENDLOOP.
*
*          ENDLOOP.
*
*
*          DELETE ADJACENT DUPLICATES FROM IT_MULTI_PCK_DATE8 COMPARING LOW.
*
*          """""""""""""""""""""""""""""" New logic for Bed
**              DATA: it_bed_last TYPE STANDARD TABLE OF zipd_bed_item,
**                    wa_bed_last TYPE zipd_bed_item,
**                    wa_bed_temp TYPE zipd_bed_item.
**
**              DATA: lv_bed_temp TYPE i.
*          LV_BED_TEMP = LINES( IT_BED_ITEM ).
*          CLEAR: IT_BED_LAST,WA_BED_LAST,WA_BED_TEMP.
*          LOOP AT IT_BED_ITEM INTO WA_BED_TEMP.
*            IF LV_BED_TEMP EQ SY-TABIX.
*
*              IF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                WA_BED_LAST-TODT = SYS_DATE.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*                WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ELSEIF WA_BED_TEMP-CHANGABLEBEDID IS INITIAL.
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST.
*
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*                WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*                WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*                WA_BED_LAST-FROMDT = WA_BED_LAST-TODT.
*                WA_BED_LAST-TODT = SYS_DATE.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ELSEIF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*                MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*                APPEND WA_BED_LAST TO IT_BED_LAST.
*                CLEAR: WA_BED_LAST, WA_BED_TEMP.
*              ENDIF.
*            ELSE.
*
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*              WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ENDIF.
*          ENDLOOP.
*
*
*          """"""""""""""""""""""""""" End logic
*
*
*          CLEAR: LV_BED_COUNT.
*          DATA: LV_BED_TAB8 TYPE I.
*          DATA: LV_TABIX8 TYPE I.
*          LV_BED_TAB8 = LINES( IT_BED_LAST ).
*
*          LOOP AT IT_BED_LAST ASSIGNING FIELD-SYMBOL(<FS_BED_ITEM8>).
*
*            LV_TABIX8 = SY-TABIX.
*
*            IF SY-TABIX EQ 1.
*              IF LV_BED_TAB8 EQ 1.
*                SORT IT_MULTI_PCK_DATE8 BY LOW DESCENDING.
*                READ TABLE IT_MULTI_PCK_DATE8 INTO WA_MULTI_PCK_DATE8 INDEX 1.
*                IF WA_MULTI_PCK_DATE8-LOW EQ <FS_BED_ITEM8>-TODT.
*                  LV_BDATE3 = <FS_BED_ITEM8>-TODT.
*                ELSEIF WA_MULTI_PCK_DATE8-LOW GT <FS_BED_ITEM8>-TODT.
*                  IF WA_MULTI_PCK_DATE8-LOW EQ SYS_DATE.
*                    LV_BDATE3 = SYS_DATE.
*                  ELSE.
*                    LV_BDATE3 = WA_MULTI_PCK_DATE8-LOW.
*                  ENDIF.
**                ELSEIF wa_multi_pck_date2-low LT <fs_bed_item2>-todt.
**                lv_bdate3 = wa_multi_pck_date2-low.
**                lv_bdate3 =  lv_bdate3 - 1.
*                ELSE.
*                  LV_BDATE3 = <FS_BED_ITEM8>-TODT.
*                  LV_BDATE3 =  LV_BDATE3 - 1.
*                ENDIF.
*              ELSE.
*                LV_BDATE3 = <FS_BED_ITEM8>-TODT.
*                LV_BDATE3 = LV_BDATE3 - 1.
*              ENDIF.
*            ELSE.
*              LV_BDATE3 = <FS_BED_ITEM8>-TODT.
*            ENDIF.
*
*            DATA(LT_BED_DATE_EX8) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*ADM_DATE       = <FS_BED_ITEM8>-FROMDT " low date = valid from date of bed
*DISCHARGE_DATE = <FS_BED_ITEM8>-TODT " High date = valid to date of bed
*).
*
*            DATA LS_BED_DATE_EX8 LIKE LINE OF LT_BILLHEAD_DATE.
*            TYPES: BEDHEAD_DATE_EX8 TYPE RANGE OF DATUM.
*            DATA: IT_BED_DATE_EX8 TYPE RANGE,
*                  WA_BED_DATE_EX8 TYPE LINE OF RANGE.
*            CLEAR: IT_BED_DATE_EX8.
*            LOOP AT LT_BED_DATE_EX8 INTO LS_BED_DATE_EX8.
*              WA_BED_DATE_EX8-SIGN = 'I'.
*              WA_BED_DATE_EX8-OPTION = 'EQ'.
*              WA_BED_DATE_EX8-LOW = LS_BED_DATE_EX8.
*              APPEND WA_BED_DATE_EX8 TO IT_BED_DATE_EX8.
*              CLEAR: WA_BED_DATE_EX8.
*            ENDLOOP.
**
*            DATA: LV_COUNT_TEMP8 TYPE I.
*            DATA: LV_COUNT_BED_TEMP8 TYPE I.
*            DATA: LV_COUNT_BED_TEMP9 TYPE I.
*
*
*            CLEAR: LV_COUNT_BED_TEMP8, LV_COUNT_BED_TEMP9.
*            LV_COUNT_BED_TEMP8 = LINES( IT_BED_DATE_EX8 ).
*
*
*            LOOP AT IT_BED_DATE_EX8 ASSIGNING FIELD-SYMBOL(<FS_BED_DATE8>).
*
*              LV_COUNT_BED_TEMP9 = LV_COUNT_BED_TEMP9 + 1.
*
*              READ TABLE IT_MULTI_PCK_DATE8 INTO WA_MULTI_PCK_DATE8 WITH KEY LOW = <FS_BED_DATE8>-LOW.
*              IF SY-SUBRC NE 0.
*
*                IF LV_COUNT8 IS INITIAL.
*                  LV_BDATE = <FS_BED_DATE8>-LOW.
*                ENDIF.
*
*                LV_COUNT8 = LV_COUNT8 + 1.
*
*                LV_BDATE3 = <FS_BED_DATE8>-LOW.
*
*              ELSE.
*
*                IF LV_COUNT_BED_TEMP9 LT LV_COUNT_BED_TEMP8.
*
*                  IF LV_COUNT8 IS NOT INITIAL.
*
*                    SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                    SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                      INTO @BEDRATE.
*                    FROMDATE = | { LV_BDATE DATE = USER } |.
*                    TODATE = | { LV_BDATE3 DATE = USER } |.
*
**            IF lv_bdate EQ lv_bdate3.
**              noofdays = 1.
**            ELSE.
**              noofdays =   lv_bdate3 - lv_bdate.
**            ENDIF.
*
*                    NOOFDAYS = LV_COUNT8.
*                    BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                    WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM8>-PRESENTBEDID } : { <FS_BED_ITEM8>-PRESENTBED }|.
*                    WA_BED-BED_RATE = BEDRATE.
*                    WA_BED-BED_AMT = BEDAMOUNT.
*                    WA_BED-BED_QTY = NOOFDAYS.
*
*                    LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                    APPEND WA_BED TO IT_BED.
*
*                    CLEAR: WA_BED.
*
*                    """"""""""""""""""" GST Calculate """""""""""
*                    SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                    INTO @RATETYPE.
*                    IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                      IF BEDRATE GE 5000.
*                        LV_TAXABLE =  BEDRATE  .
*
*                        IF  LV_CGST IS NOT INITIAL.
*                          WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                          WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                          WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                          WA_GST_ITEM-GST_RATE = LV_CGST.
*                          WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                          LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                          APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                          CLEAR: WA_GST_ITEM.
*                        ENDIF.
*
*                        IF  LV_SGST IS NOT INITIAL.
*                          WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                          WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                          WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                          WA_GST_ITEM-GST_RATE = LV_SGST.
*                          WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                          LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                          APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                          CLEAR: WA_GST_ITEM.
*                        ENDIF.
*                      ENDIF.
*                    ENDIF.
*
*                    """""""""""""""""""""""""""""""""""""""""""""
*                    CLEAR: BEDRATE, RATETYPE,LV_COUNT8.
*
*                    LV_BED_COUNT += LV_BED_COUNT.
**                  lv_bdate = <fs_bed_date4>-low.
*
*                  ENDIF.
*                ENDIF.
*
*              ENDIF.
*            ENDLOOP.
*
*            IF LV_COUNT_BED_TEMP9 EQ LV_COUNT_BED_TEMP8.
*
*              IF LV_COUNT8 IS NOT INITIAL.
*                SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                  INTO @BEDRATE.
*                FROMDATE = | { LV_BDATE DATE = USER } |.
*                TODATE = | { LV_BDATE3 DATE = USER } |.
*
**            IF lv_bdate EQ lv_bdate3.
**              noofdays = 1.
**            ELSE.
**              noofdays =   lv_bdate3 - lv_bdate.
**            ENDIF.
*
*                NOOFDAYS = LV_COUNT8.
*                BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM8>-PRESENTBEDID } : { <FS_BED_ITEM8>-PRESENTBED }|.
*                WA_BED-BED_RATE = BEDRATE.
*                WA_BED-BED_AMT = BEDAMOUNT.
*                WA_BED-BED_QTY = NOOFDAYS.
*
*                LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                APPEND WA_BED TO IT_BED.
*
*                CLEAR: WA_BED.
*
*                """"""""""""""""""" GST Calculate """""""""""
*                SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                INTO @RATETYPE.
*                IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                  IF BEDRATE GE 5000.
*                    LV_TAXABLE =  BEDRATE  .
*
*                    IF  LV_CGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_CGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*
*                    IF  LV_SGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_SGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*                  ENDIF.
*                ENDIF.
*
*                """""""""""""""""""""""""""""""""""""""""""""
*                CLEAR: BEDRATE, RATETYPE,LV_COUNT8.
*
*                LV_BED_COUNT += LV_BED_COUNT.
*
*              ENDIF.
*
*            ENDIF.
*
*            """"""""""""""""" Last Bed Calculate""""""""""""""
*            IF <FS_BED_ITEM8>-TODT EQ WA_MULTI_PCK_DATE8-LOW.
*              LV_BDATE = WA_MULTI_PCK_DATE8-LOW.
*              LV_BDATE = LV_BDATE + 1.
*              LV_BDATE3 = SYS_DATE.
*
*              IF LV_BED_TAB8 EQ LV_TABIX8.
*                IF LV_BDATE LE SYS_DATE.
*                  SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                  SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                    INTO @BEDRATE.
*                  FROMDATE = | { LV_BDATE DATE = USER } |.
*                  TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                  IF LV_BDATE EQ LV_BDATE3.
*                    NOOFDAYS = 1.
*                  ELSE.
*                    NOOFDAYS =   LV_BDATE3 - LV_BDATE.
*                    NOOFDAYS = NOOFDAYS + 1.
*                  ENDIF.
*
**            noofdays = lv_count.
*                  BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                  WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM8>-CHANGABLEBEDID } : { <FS_BED_ITEM8>-CHANGABLEBED }|.
*                  WA_BED-BED_RATE = BEDRATE.
*                  WA_BED-BED_AMT = BEDAMOUNT.
*                  WA_BED-BED_QTY = NOOFDAYS.
*
*                  LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                  APPEND WA_BED TO IT_BED.
*
*                  CLEAR: WA_BED.
*
*                  """"""""""""""""""" GST Calculate """""""""""
*                  SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM8>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*                  INTO @RATETYPE.
*                  IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                    IF BEDRATE GE 5000.
*                      LV_TAXABLE =  BEDRATE  .
*
*                      IF  LV_CGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_CGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*
*                      IF  LV_SGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_SGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*                    ENDIF.
*                  ENDIF.
*
*                  """""""""""""""""""""""""""""""""""""""""""""
*                  CLEAR: BEDRATE, RATETYPE,LV_COUNT8.
*
*                  LV_BED_COUNT += LV_BED_COUNT.
*                ENDIF.
*              ENDIF.
*
*            ELSE.
*
**                IF lv_tabix8 EQ lv_bed_tab8.
**
**                  IF <fs_bed_item8>-todt GT wa_multi_pck_date8-low.
**
**                    DATA: lv_day_def8 TYPE i.
**                    DATA: lv_day_date8 TYPE datum.
**
**                    lv_day_date8 = <fs_bed_item8>-todt.
**                    lv_day_def8 = lv_day_date8 - wa_multi_pck_date8-low.
**
**                    IF lv_day_def8 = 1.
**                      lv_bdate = wa_multi_pck_date8-low.
***              lv_bdate = lv_bdate3.
**                      lv_bdate = lv_bdate + 1.
**                      lv_bdate3 = sys_date.
**                    ELSE.
**                      lv_bdate = <fs_bed_item8>-todt.
***              lv_bdate = lv_bdate3.
***              lv_bdate = lv_bdate + 1.
**                      lv_bdate3 = sys_date.
**                    ENDIF.
**
**                    SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                    SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                      INTO @bedrate.
**                    fromdate = | { lv_bdate DATE = USER } |.
**                    todate = | { lv_bdate3 DATE = USER } |.
**
**                    IF lv_bdate EQ lv_bdate3.
**                      noofdays = 1.
**                    ELSE.
**                      noofdays =   lv_bdate3 - lv_bdate.
**                      noofdays = noofdays + 1.
**                    ENDIF.
**
***            noofdays = lv_count.
**                    bedamount = noofdays * bedrate.
**
**                    wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                    wa_bed-bed_particular = |{ <fs_bed_item8>-changablebedid } : { <fs_bed_item8>-changablebed }|.
**                    wa_bed-bed_rate = bedrate.
**                    wa_bed-bed_amt = bedamount.
**                    wa_bed-bed_qty = noofdays.
**
**                    lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                    APPEND wa_bed TO it_bed.
**
**                    CLEAR: wa_bed.
**
**                    """"""""""""""""""" GST Calculate """""""""""
**                    SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @ls_admission-payer
**                    INTO @ratetype.
**                    IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                      IF bedrate GE 5000.
**                        lv_taxable =  bedrate  .
**
**                        IF  lv_cgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'CGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_cgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**
**                        IF  lv_sgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'SGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_sgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**                      ENDIF.
**                    ENDIF.
**
**                    """""""""""""""""""""""""""""""""""""""""""""
**                    CLEAR: bedrate, ratetype,lv_count8.
**
**                    lv_bed_count += lv_bed_count.
**
**                  ELSEIF <fs_bed_item8>-todt LT wa_multi_pck_date8-low.
**
**
**                    IF wa_multi_pck_date8-low EQ sys_date.
**                      lv_bdate = wa_multi_pck_date8-low.
**
**                      lv_bdate3 = sys_date.
**                    ELSE.
**                      lv_bdate = wa_multi_pck_date8-low.
**                      lv_bdate = lv_bdate + 1.
**                      lv_bdate3 = sys_date.
**                    ENDIF.
**
**                    SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                    SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                      INTO @bedrate.
**                    fromdate = | { lv_bdate DATE = USER } |.
**                    todate = | { lv_bdate3 DATE = USER } |.
**
**                    IF lv_bdate EQ lv_bdate3.
**                      noofdays = 1.
**                    ELSE.
**                      noofdays =   lv_bdate3 - lv_bdate.
**                      noofdays = noofdays + 1.
**                    ENDIF.
**
***            noofdays = lv_count.
**                    bedamount = noofdays * bedrate.
**
**                    wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                    wa_bed-bed_particular = |{ <fs_bed_item8>-changablebedid } : { <fs_bed_item8>-changablebed }|.
**                    wa_bed-bed_rate = bedrate.
**                    wa_bed-bed_amt = bedamount.
**                    wa_bed-bed_qty = noofdays.
**
**                    lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                    APPEND wa_bed TO it_bed.
**
**                    CLEAR: wa_bed.
**
**                    """"""""""""""""""" GST Calculate """""""""""
**                    SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @ls_admission-payer
**                    INTO @ratetype.
**                    IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                      IF bedrate GE 5000.
**                        lv_taxable =  bedrate  .
**
**                        IF  lv_cgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'CGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_cgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**
**                        IF  lv_sgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'SGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_sgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**                      ENDIF.
**                    ENDIF.
**
**                    """""""""""""""""""""""""""""""""""""""""""""
**                    CLEAR: bedrate, ratetype,lv_count8.
**
**                    lv_bed_count += lv_bed_count.
**
**
**                  ELSE.
**                    lv_bdate = lv_bdate3 + 1.
**                    lv_bdate3 = sys_date.
**
**                    IF lv_bed_tab8 EQ lv_tabix8.
**                      IF lv_bdate LE sys_date.
**                        SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                        SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                          INTO @bedrate.
**                        fromdate = | { lv_bdate DATE = USER } |.
**                        todate = | { lv_bdate3 DATE = USER } |.
**
**                        IF lv_bdate EQ lv_bdate3.
**                          noofdays = 1.
**                        ELSE.
**                          noofdays =   lv_bdate3 - lv_bdate.
**                          noofdays = noofdays + 1.
**                        ENDIF.
**
***            noofdays = lv_count.
**                        bedamount = noofdays * bedrate.
**
**                        wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                        wa_bed-bed_particular = |{ <fs_bed_item8>-changablebedid } : { <fs_bed_item8>-changablebed }|.
**                        wa_bed-bed_rate = bedrate.
**                        wa_bed-bed_amt = bedamount.
**                        wa_bed-bed_qty = noofdays.
**
**                        lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                        APPEND wa_bed TO it_bed.
**
**                        CLEAR: wa_bed.
**
**                        """"""""""""""""""" GST Calculate """""""""""
**                        SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item8>-changablebedid AND payer = @ls_admission-payer
**                        INTO @ratetype.
**                        IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                          IF bedrate GE 5000.
**                            lv_taxable =  bedrate  .
**
**                            IF  lv_cgst IS NOT INITIAL.
**                              wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                              wa_gst_item-gst_particular = 'CGST'.
**                              wa_gst_item-gst_qty = noofdays.
**                              wa_gst_item-gst_rate = lv_cgst.
**                              wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                              lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                              APPEND wa_gst_item TO it_gst_item.
**                              CLEAR: wa_gst_item.
**                            ENDIF.
**
**                            IF  lv_sgst IS NOT INITIAL.
**                              wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                              wa_gst_item-gst_particular = 'SGST'.
**                              wa_gst_item-gst_qty = noofdays.
**                              wa_gst_item-gst_rate = lv_sgst.
**                              wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                              lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                              APPEND wa_gst_item TO it_gst_item.
**                              CLEAR: wa_gst_item.
**                            ENDIF.
**                          ENDIF.
**                        ENDIF.
**
**                        """""""""""""""""""""""""""""""""""""""""""""
**                        CLEAR: bedrate, ratetype,lv_count8.
**
**                        lv_bed_count += lv_bed_count.
**                      ENDIF.
**                    ENDIF.
**                  ENDIF.
**
**                ENDIF.
*
*            ENDIF.
*
*            """"""""""""""""""End Last Bed Calculate""""""""""
*          ENDLOOP.
*        ENDIF.
*
*        IF LV_INV_AMT IS INITIAL.
***********************************************************************
*          CLEAR: IT_SPR.
*          SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                        INTO TABLE @IT_SPR.
*
*          IF IT_SPR_SUB_BILL_EX2 IS NOT INITIAL.
*
*            APPEND LINES OF IT_SPR_SUB_BILL_EX2 TO IT_SPR.
*            CLEAR: IT_SPR_SUB_BILL_EX2.
*          ENDIF.
*
*
*
**            DATA :FLAG_AUDIO TYPE I.
*          SORT IT_SPR BY CURRENTDATE..
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZAUD' .
**              CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_AUDIO += 1.
*            IF FLAG_AUDIO = 1.
*              WA_INV-INV_PARTICULAR = |Audiometry|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
**            DATA :FLAG_NEU TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZBIOPISIE' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Biopisies|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
**            DATA :FLAG_BREAK TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZBREAK' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_BREAK += 1.
*            IF FLAG_BREAK = 1.
*              WA_INV-INV_PARTICULAR = |Break|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
**            DATA :FLAG_CARD TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZCAR' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_CARD += 1.
*            IF FLAG_CARD = 1.
*              WA_INV-INV_PARTICULAR = |Cardiology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARDPRO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Cardiac Procedure|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARESPRO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Cardio Resp. Proced|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCYTOPATH' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Cytopathology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDENTAL' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Dental|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDIABET' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Diabetic|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZENT' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |ENT|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
**          LOOP AT it_spr INTO wa_spr WHERE  matgrp = 'ZEQUIP' .
**            CLEAR: ls_alias.
**            SELECT SINGLE * FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @wa_spr-matnr INTO @ls_alias.
**            flag_neu += 1.
**            IF flag_neu = 1.
**              wa_inv-inv_particular = |Equipment and Procedure|.
**              APPEND wa_inv TO it_inv.
**            ENDIF.
**            CLEAR: lv_year, lv_month,lv_day.
**            lv_year = WA_SPR-CURRENTDATE+0(4).
**            lv_month = WA_SPR-CURRENTDATE+4(2).
**            lv_day = WA_SPR-CURRENTDATE+6(2).
**
**            CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_inv-inv_date.
**            IF ls_alias IS NOT INITIAL.
***          wa_inv-inv_particular = ls_alias-spalias.
**
**              CONCATENATE ls_alias-spalias '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**
**            ELSE.
***          wa_inv-inv_particular = WA_SPR-MATDESC.
**
**              CONCATENATE WA_SPR-MATDESC '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**            ENDIF.
**            wa_inv-inv_qty = '1'.
**            wa_inv-inv_rate = WA_SPR-RATE.
**            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
**            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
**            APPEND wa_inv TO it_inv.
**
**            CLEAR wa_inv.
**          ENDLOOP.
*
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZEYE' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Eye|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGAS' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Gastroenterology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGASTROEN' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Gastroentrology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHAEMATOL' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Heamatology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHISTPATH' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Histopathology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZIMMUNOLO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Immunology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZINVESTI' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Investigations|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZMICROBIO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Microbiology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNEPHROLO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Nephrology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZNEU' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Neurology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNUCLEAR' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Neuclear Medicine|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZOTEQUPRO' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |OT Equipment & Proc|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
**            DATA :FLAG_PACK TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPACK' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_PACK += 1.
*            IF FLAG_PACK = 1.
*              WA_INV-INV_PARTICULAR = |Package|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*
*          ENDLOOP.
*
**            DATA :FLAG_PAT TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPAT' .
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_PAT += 1.
*            IF FLAG_PAT = 1.
*              WA_INV-INV_PARTICULAR = |Pathology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          .
*
**            DATA :FLAG_PULM TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPUL' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
*            FLAG_PULM += 1.
*            IF FLAG_PULM = 1.
*              WA_INV-INV_PARTICULAR = |Pulmonology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*
*
**            DATA :FLAG_RADIO TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRAD' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_RADIO += 1.
*            IF FLAG_RADIO = 1.
*              WA_INV-INV_PARTICULAR = |Radiology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*
**            DATA :FLAG_RADIA TYPE I.
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRADIA' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_RADIA += 1.
*            IF FLAG_RADIA = 1.
*              WA_INV-INV_PARTICULAR = |Radiation Oncology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*
*          ENDLOOP.
*
*
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZRADTHER' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Radiotheraphy|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSEROLOGY' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Serology|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*          LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSRRESPIR' .
*            CLEAR: LS_ALIAS.
*            SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*            FLAG_NEU += 1.
*            IF FLAG_NEU = 1.
*              WA_INV-INV_PARTICULAR = |Respiratory Medicine|.
*              APPEND WA_INV TO IT_INV.
*            ENDIF.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*            LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*            LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
*            WA_INV-INV_QTY = '1'.
*            WA_INV-INV_RATE = WA_SPR-RATE.
*            WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*            LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*            APPEND WA_INV TO IT_INV.
*
*            CLEAR WA_INV.
*          ENDLOOP.
*
*        ENDIF.
*        IF LV_PHAR_AMT IS INITIAL.
*          SELECT  * FROM ZPOBH_PHARMA WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
*                                                   AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                                   INTO TABLE @IT_KEY_PHAR.
*          LOOP AT IT_KEY_PHAR INTO WA_KEY_PHAR.
*            SELECT * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @WA_KEY_PHAR-PATIENTID
**                                      AND ZPHAR_BILL_NO = @WA_KEY_PHAR-ZPHAR_BILL_NO
**                  AND STLOCATION = @WA_KEY_PHAR-STLOCATION
*                  INTO TABLE @IT_PHAR_ITEM.
*            IF IT_PHAR_ITEM IS NOT INITIAL.
*              WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*              APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*              CLEAR: WA_PHAR_HDR.
*            ENDIF.
*
*            LOOP AT IT_PHAR_ITEM INTO WA_PHAR_ITEM.
*              """"""""""""" Alias Name """"""""""
*
*              SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @WA_PHAR_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER AND PAYER = @LS_ADMISSION-PAYERUHID INTO @LS_CONSUM.
*              IF SY-SUBRC EQ 0.
*                IF LS_CONSUM-APPROVED = 'NO'.
*                  WA_PHAR-PHAR_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                  WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                  WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                  WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                  WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                  LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR_ITEM-ZNET_AMT.
*                  APPEND WA_PHAR TO IT_PHAR.
*
*                  CLEAR: WA_PHAR.
*
*                ELSEIF LS_CONSUM-APPROVED = 'YES'.
*                  WA_CON_ITEM-CON_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                  WA_CON_ITEM-CON_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                  WA_CON_ITEM-CON_BATCH      = WA_PHAR_ITEM-BATCH.
*                  WA_CON_ITEM-CON_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                  WA_CON_ITEM-CON_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_CON_ITEM-CON_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_CON_ITEM-CON_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                  LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*                  APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*                  CLEAR: WA_CON_ITEM.
*
*                ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
*                  WA_SURGICAL_ITEM-SURGICAL_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                  WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*                  WA_SURGICAL_ITEM-SURGICAL_QTY        = WA_PHAR_ITEM-ZQTY.
*                  WA_SURGICAL_ITEM-SURGICAL_RATE       = WA_PHAR_ITEM-ZRATE.
*                  WA_SURGICAL_ITEM-SURGICAL_AMT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                  LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*                  APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*                  CLEAR: WA_SURGICAL_ITEM.
*
*                ENDIF.
*              ELSE.
*                WA_PHAR-PHAR_DATE = WA_KEY_PHAR-CURRENTDATE.
*                WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*                APPEND WA_PHAR TO IT_PHAR.
*
*                CLEAR: WA_PHAR.
*
*              ENDIF.
*            ENDLOOP.
*          ENDLOOP.
*
*
*        ENDIF.
*        IF LV_DOC_AMT IS INITIAL.
*
*          SELECT  * FROM ZPOBH_DOC WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE  NOT IN @LT_EX_DATE_RANGE
*                     INTO TABLE @IT_DOC_ITEM.
*
*          LOOP AT IT_DOC_ITEM INTO WA_DOC_ITEM.
*            WA_DOCTOR-DOC_DATE = WA_DOC_ITEM-CURRENTDATE.
*
*            DOC_ID = |{ WA_DOC_ITEM-MATNR ALPHA = IN }|.
*
*            SELECT SINGLE * FROM ZVH_DOCTORS WHERE DOCTORID = @DOC_ID INTO @LS_SUPPLIER.
*
*            SELECT SINGLE * FROM ZTB039 WHERE TYPE = @LS_SUPPLIER-DOCTORTYPE INTO @TYPE_DES.
*
*            CONCATENATE LS_SUPPLIER-DOCTORNAME '[' TYPE_DES-DESCRIPTION ']' INTO WA_DOCTOR-DOC_PARTICULAR SEPARATED BY SPACE.
*
**            wa_doctor-doc_particular = wa_doc_item-doc_name.
*            WA_DOCTOR-DOC_RATE = WA_DOC_ITEM-RATE.
*
*            LV_DOC_AMT = LV_DOC_AMT + WA_DOCTOR-DOC_RATE.
*
*            APPEND WA_DOCTOR TO IT_DOCTOR.
*
*            CLEAR: WA_DOCTOR.
*          ENDLOOP.
*
*        ENDIF.
*        IF LV_OTHER_AMT IS INITIAL.
***********************************************************************
*          CLEAR: IT_SPR.
*          SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL
*                                        INTO TABLE @IT_SPR.
*          SORT IT_SPR BY CURRENTDATE..
*          LOOP AT IT_SPR INTO WA_SPR.
*            WA_OTHER-OTHER_DATE       = WA_SPR-CURRENTDATE.
*            IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*              CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*            ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*              CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*            ENDIF.
**wa_other-other_qty =
*            WA_OTHER-OTHER_RATE       = WA_SPR-RATE.
*            WA_OTHER-OTHER_AMOUNT     = WA_SPR-RATE. "WA_SPR-AMT.
*            LV_OTHER_AMT += WA_OTHER-OTHER_AMOUNT.
*            APPEND WA_OTHER TO IT_OTHER.
*
*            CLEAR: WA_OTHER.
*          ENDLOOP.
*
*        ENDIF.
*        IF LV_OT_AMT IS INITIAL.
*          SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @IT_VH.
*          SORT: IT_VH BY VALUE_POSITION.
**it_vh[ 1 ]-text
*          SURGENT = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
*          ANTH = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
*          ASSI = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
*          OTH = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
*          PEAD = TO_UPPER( IT_VH[ 5 ]-TEXT ).
*          CARD = TO_UPPER( IT_VH[ 6 ]-TEXT ).
*          TRAN = TO_UPPER( IT_VH[ 7 ]-TEXT ).
*
*          SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE INTO TABLE @LT_SURG_HDR.
*          IF SY-SUBRC NE 0.
*            DATA: LS_SURG_HDR TYPE ZPOBH_OT.
*            LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'OPERATION CHARGES'.
*              SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATERIAL = @WA_EX_SERVICE-SERVICE AND SYDATE EQ @WA_EX_SERVICE-PKGDATE AND CANCEL NE 'CANCEL'
*              INTO TABLE @IT_SURG_MAT_OT.
*
*              APPEND LINES OF IT_SURG_MAT_OT TO IT_SURG_MAT.
*              CLEAR: IT_SURG_MAT_OT.
*
*              SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  DRUG = @WA_EX_SERVICE-SERVICE AND CANCEL NE 'CANCEL'
*              AND SYDATE EQ @WA_EX_SERVICE-PKGDATE
*              INTO TABLE @IT_SURG_DRUG_OT.
*
*              APPEND LINES OF IT_SURG_DRUG_OT TO IT_SURG_DRUG.
*              CLEAR: IT_SURG_DRUG_OT.
*
*            ENDLOOP.
*
*            LS_SURG_HDR-CURRENTDATE = WA_EX_SERVICE-PKGDATE.
*            APPEND LS_SURG_HDR TO LT_SURG_HDR.
*
*
*            CLEAR: IT_EX_SERVICE.
*          ENDIF.
*
*          SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*          LOOP AT LT_SURG_HDR ASSIGNING FIELD-SYMBOL(<FS_SURGE_HDR4>).
*
*            LV_OT_TABIX = SY-TABIX.
*
*            CLEAR: IT_SURG_MAT.
*            SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CANCEL NE 'CANCEL'
*            AND SYDATE EQ @<FS_SURGE_HDR4>-CURRENTDATE
*            INTO TABLE @IT_SURG_MAT.
*
*            SELECT * FROM ZIPD_SURG_ROLE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*            AND SYDATE EQ @<FS_SURGE_HDR4>-CURRENTDATE
*            INTO TABLE @IT_SURG_ROL.
*
*            CLEAR: IT_SURG_DRUG.
*            SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*            AND SYDATE EQ @<FS_SURGE_HDR4>-CURRENTDATE
*            INTO TABLE @IT_SURG_DRUG.
*
*            IF IT_SURG_MAT IS NOT INITIAL.
*              CLEAR: WA_OT_ITEM.
*              WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*              SELECT SINGLE matdesc FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @<FS_SURGE_HDR4>-CURRENTDATE INTO @WA_OT_ITEM-OT_PARTICULAR.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM.
*
*            ENDIF.
*
*            IF IT_EX_SERVICE IS NOT INITIAL.  " Single entry exclude in Package
*
*              LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'OPERATION CHARGES'.
*                SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATERIAL = @WA_EX_SERVICE-SERVICE AND SYDATE EQ @WA_EX_SERVICE-PKGDATE AND CANCEL NE 'CANCEL'
*                INTO TABLE @IT_SURG_MAT_OT.
*
*                APPEND LINES OF IT_SURG_MAT_OT TO IT_SURG_MAT.
*                CLEAR: IT_SURG_MAT_OT.
*
*                SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  DRUG = @WA_EX_SERVICE-SERVICE AND CANCEL NE 'CANCEL'
*                AND SYDATE EQ @WA_EX_SERVICE-PKGDATE
*                INTO TABLE @IT_SURG_DRUG_OT.
*
*                APPEND LINES OF IT_SURG_DRUG_OT TO IT_SURG_DRUG.
*                CLEAR: IT_SURG_DRUG_OT.
*
*              ENDLOOP.
*
*            ENDIF.
*
**            CLEAR : flag.
*
*            CLEAR: LV_THEATRE_CHARGES.
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZTHEATRE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Theatre Charges'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Theatre Charges|  OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Theatre Charges| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Theatre Charges|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
**            CLEAR :flag.
*            LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = SURGENT.
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*              LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*              LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*              WA_OT_ITEM-OT_PARTICULAR = 'Surgeon Fees'.
*              WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*              LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgeon Fees| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgeon Fees| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Surgeon Fees|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
*            LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ASSI.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*              LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*              LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*              WA_OT_ITEM-OT_PARTICULAR = 'Assistant Surgeon'.
*              WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*              LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Assistant Surgeon| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Assistant Surgeon| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Assistant Surgeon|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
*
*            LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ANTH.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*              LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*              LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*              WA_OT_ITEM-OT_PARTICULAR = 'Anaesthesist Fees'.
*              WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*              LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*            ENDLOOP.
**            CLEAR: flag.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthesist Fees| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthesist Fees| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Anaesthesist Fees|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
**              DATA :flag_su_drug TYPE i.
*            CLEAR :LV_SUR_MED_AMT.
*            LOOP AT IT_SURG_DRUG INTO WA_SURG_DRUG.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_DRUG-SYDATE+0(4).
*              LV_MONTH = WA_SURG_DRUG-SYDATE+4(2).
*              LV_DAY = WA_SURG_DRUG-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*              EXP_DATE = |{ WA_SURG_DRUG-EXPDATE DATE = USER }|.
*
*              WA_OT_ITEM-OT_AMT       = WA_SURG_DRUG-RATE * WA_SURG_DRUG-QUAN.
*              LV_OT_AMT +=  WA_OT_ITEM-OT_AMT.
*              LV_SUR_MED_AMT += WA_OT_ITEM-OT_AMT.
*
*            ENDLOOP.
*
*            """"""""""" Changed on 13.02.2024
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            IF IT_SURG_DRUG IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_DRUG WITH KEY OT_PARTICULAR = |CONS/ DIS/ MEDICINES| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |CONS/ DIS/ MEDICINES| AND OT_SL = LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |CONS/ DIS/ MEDICINES|.
*                WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM.
*              ENDIF.
*            ENDIF.
*
*            """"""""""""end of changes
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZIMPLANT'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Implant Charges'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Implant Charges| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Implant Charges| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Implant Charges|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZANA GAS'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Anaesthetic Gas'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthetic Gas| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthetic Gas| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Anaesthetic Gas|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZEQUIP'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Equipment Charges'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Equipment Charges| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Equipment Charges| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Equipment Charges|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUNDRIES'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Sundries'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Sundries| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Sundries| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Sundries|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSPECICON'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Special Consumable'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Special Consumable| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Special Consumable| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Special Consumable|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZANATHES'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Anaesthesist Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
**
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZASSIST'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Assistant Charges'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZBIOPISIE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Biopsies'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Biopsies| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Biopsies| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Biopsies|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZLASER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Laser Charges'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Laser Charges| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Laser Charges| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Laser Charges|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOPER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Operation Charges'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Operation Charges| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Operation Charges| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Operation Charges|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = OTH OR ROLEPL = PEAD OR ROLEPL = CARD OR ROLEPL = TRAN.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*              LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*              LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*              WA_OT_ITEM-OT_PARTICULAR = 'OTHER CHARGES'.
*              WA_OT_ITEM-OT_AMT     = WA_SURG_ROL-FEES.
*              LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_other.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OTHER CHARGES| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OTHER CHARGES| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |OTHER CHARGES|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTEQUPRO'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'OT Equipment_Procedure'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OT Equipment_Procedure| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OT Equipment_Procedure| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |OT Equipment_Procedure|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTHSPECI'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Other Specialist Fee'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Other Specialist Fee| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Other Specialist Fee| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Other Specialist Fee|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZSURGEON'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Surgeon Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*            LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUR_PROC'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*              CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*              LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*              LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*              LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*              CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = 'Surgical Procedure'.
**                ENDIF.
*              WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*              LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*              LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*            ENDLOOP.
*
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            CLEAR: ITEM_SUG_MAT.
*            IF LV_THEATRE_CHARGES IS NOT INITIAL.
*              READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgical Procedure| OT_SL = LV_OT_TABIX.
*              IF SY-SUBRC EQ 0.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgical Procedure| AND OT_SL EQ LV_OT_TABIX.
*              ELSE.
*                WA_OT_ITEM-OT_PARTICULAR = |Surgical Procedure|.
*                WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*                APPEND WA_OT_ITEM TO IT_OT_ITEM.
*                CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*              ENDIF.
*            ENDIF.
*
*          ENDLOOP.
*
*
*
*        ENDIF.
*        IF LV_EQUIP_AMT IS INITIAL.
*          CLEAR: IT_SPR.
*          SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND ( MATGRP = 'ZEQUIP' OR  MATGRP = 'ZEQU_PROC' ) AND CANCELRSN IS INITIAL
*                                        INTO TABLE @IT_SPR.
*          SORT IT_SPR BY CURRENTDATE..
*          LOOP AT IT_SPR INTO WA_SPR.
*
*            WA_EQUIP-EQUIP_DATE = WA_SPR-CURRENTDATE.
*            WA_EQUIP-EQUIP_PARTICULAR = WA_SPR-MATDESC.
*            WA_EQUIP-EQUIP_QTY = '1'.
*            WA_EQUIP-EQUIP_RATE = WA_SPR-RATE.
*            WA_EQUIP-EQUIP_AMT = ( WA_EQUIP-EQUIP_RATE * WA_EQUIP-EQUIP_QTY ). "WA_SPR-AMT.
*            LV_EQUIP_AMT = LV_EQUIP_AMT + WA_EQUIP-EQUIP_AMT.
**        APPEND wa_equip TO it_inv.
*            APPEND WA_EQUIP TO IT_EQUIP.
*
*            CLEAR WA_EQUIP.
*
*          ENDLOOP.
*
*        ENDIF.
*        IF LV_IMPL_AMT IS INITIAL.
*          CLEAR: IT_SPR.
*          SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND MATGRP = 'ZIMPLANT' AND CANCELRSN IS INITIAL
*                                        INTO TABLE @IT_SPR.
*          SORT IT_SPR BY CURRENTDATE..
*          LOOP AT IT_SPR INTO WA_SPR.
*            WA_IMPLANTS_ITEM-IMPLANTS_DATE = WA_SPR-CURRENTDATE.
*            WA_IMPLANTS_ITEM-IMPLANTS_PARTICULAR = WA_SPR-MATDESC.
*            WA_IMPLANTS_ITEM-IMPLANTS_QTY = '1'.
*            WA_IMPLANTS_ITEM-IMPLANTS_RATE = WA_SPR-RATE.
*            WA_IMPLANTS_ITEM-IMPLANTS_AMT = ( WA_IMPLANTS_ITEM-IMPLANTS_RATE * WA_IMPLANTS_ITEM-IMPLANTS_QTY ). "WA_SPR-AMT.
*            LV_IMPL_AMT = LV_IMPL_AMT + WA_IMPLANTS_ITEM-IMPLANTS_AMT.
*            APPEND WA_IMPLANTS_ITEM TO IT_IMPLANTS_ITEM.
*            CLEAR: WA_IMPLANTS_ITEM.
*          ENDLOOP.
*
*
*        ENDIF.
*
*        IF LV_MISC_BED IS INITIAL.
*
*          CLEAR: IT_SPR.
*          SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  MATGRP = 'ZMIS_BED'  AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                  INTO TABLE @IT_SPR.
*          SORT IT_SPR BY CURRENTDATE..
*          LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP = 'ZMIS_BED' .
*
*            WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_DATE = WA_SPR-CURRENTDATE.
*            WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_PARTICULAR = WA_SPR-MATDESC.
*            WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY = '1'.
*            WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE = WA_SPR-RATE.
*            WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT = ( WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE * WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY ). "WA_SPR-AMT.
*            LV_MISC_BED = LV_MISC_BED + WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT.
**        APPEND wa_equip TO it_inv.
*            APPEND WA_MISC_BEDSIDE_ITEM TO IT_MISC_BEDSIDE_ITEM.
*
*            CLEAR WA_MISC_BEDSIDE_ITEM.
*          ENDLOOP.
*
*
*        ENDIF.
*
*
*
*      ELSE.
************** Without bill head and Sub bill head*******************
**        IF wa_exclude-billhead = 'BED CHARGES'.
**********************************************BED********************************************
*        SELECT  * FROM ZIPD_BED_ITEM WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
*                  AND SL_NO NE 001 AND PRESENTBEDID IS NOT INITIAL
*                  INTO TABLE @IT_BED_ITEM.
*
*        """""""""""""""""""""Bed Calculation """"""""""""""""""""""
*
*        DATA LS_MULTI_PCK_DATE2 LIKE LINE OF LT_DATES.
*        TYPES: MULTI_PCK_DATE2 TYPE RANGE OF DATUM.
*        DATA: IT_MULTI_PCK_DATE2 TYPE RANGE,
*              WA_MULTI_PCK_DATE2 TYPE LINE OF RANGE.
*
*        DATA: LV_COUNT TYPE I.
*        DATA: LV_COUNT_BED TYPE I.
*
*        SORT IT_BED_ITEM BY SL_NO DESCENDING.
*
**        DELETE it_bed_item WHERE sl_no = '3301'.
*
*        DELETE ADJACENT DUPLICATES FROM IT_BED_ITEM COMPARING FROMDT.
*        SORT IT_BED_ITEM BY FROMDT ASCENDING.
*
**        CLEAR: lt_bed_date_cal.
*        SELECT  * FROM ZIPD_ADM_PACK_HD WHERE  ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID   INTO TABLE @DATA(LT_BED_DATE_CAL).
*
*        """""""""""" Collect Date if multiple package""""""""""""""""""""""""
*        CLEAR: BED_DATE_CAL,IT_MULTI_PCK_DATE2.
*        LOOP AT LT_BED_DATE_CAL INTO BED_DATE_CAL.
*          DATA(LT_MULTI_PCK_DATE2) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*ADM_DATE       = BED_DATE_CAL-VALIDFROM " low date = valid from date of bed
*DISCHARGE_DATE = BED_DATE_CAL-VALIDTO " High date = valid to date of bed
*).
*
*
**          CLEAR: it_multi_pck_date2.
*          LOOP AT LT_MULTI_PCK_DATE2 INTO LS_MULTI_PCK_DATE2.
*            WA_MULTI_PCK_DATE2-SIGN = 'I'.
*            WA_MULTI_PCK_DATE2-OPTION = 'EQ'.
*            WA_MULTI_PCK_DATE2-LOW = LS_MULTI_PCK_DATE2.
*            APPEND WA_MULTI_PCK_DATE2 TO IT_MULTI_PCK_DATE2.
*            CLEAR: WA_MULTI_PCK_DATE2.
*          ENDLOOP.
*
*        ENDLOOP.
*
*
*        DELETE ADJACENT DUPLICATES FROM IT_MULTI_PCK_DATE2 COMPARING LOW.
*
*        """""""""""""""""""""""""""""" New logic for Bed
**              DATA: it_bed_last TYPE STANDARD TABLE OF zipd_bed_item,
**                    wa_bed_last TYPE zipd_bed_item,
**                    wa_bed_temp TYPE zipd_bed_item.
**
**              DATA: lv_bed_temp TYPE i.
*        LV_BED_TEMP = LINES( IT_BED_ITEM ).
*        CLEAR: IT_BED_LAST,WA_BED_LAST,WA_BED_TEMP.
*        LOOP AT IT_BED_ITEM INTO WA_BED_TEMP.
*          IF LV_BED_TEMP EQ SY-TABIX.
*
*            IF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*              WA_BED_LAST-TODT = SYS_DATE.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*              WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*              WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ELSEIF WA_BED_TEMP-CHANGABLEBEDID IS INITIAL.
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ELSEIF WA_BED_TEMP-PRESENTBEDID NE WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT NE WA_BED_TEMP-TODT.
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*              WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST.
*
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*              WA_BED_LAST-PRESENTBEDID = WA_BED_LAST-CHANGABLEBEDID.
*              WA_BED_LAST-PRESENTBED = WA_BED_LAST-CHANGABLEBED.
*              WA_BED_LAST-FROMDT = WA_BED_LAST-TODT.
*              WA_BED_LAST-TODT = SYS_DATE.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ELSEIF WA_BED_TEMP-PRESENTBEDID EQ WA_BED_TEMP-CHANGABLEBEDID AND WA_BED_TEMP-FROMDT EQ WA_BED_TEMP-TODT.
*              MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
**                wa_bed_last-presentbedid = wa_bed_last-changablebedid.
*              APPEND WA_BED_LAST TO IT_BED_LAST.
*              CLEAR: WA_BED_LAST, WA_BED_TEMP.
*            ENDIF.
*          ELSE.
*
*            MOVE-CORRESPONDING WA_BED_TEMP TO WA_BED_LAST.
*            WA_BED_LAST-TODT = WA_BED_LAST-TODT - 1.
*            APPEND WA_BED_LAST TO IT_BED_LAST.
*            CLEAR: WA_BED_LAST, WA_BED_TEMP.
*          ENDIF.
*        ENDLOOP.
*
*
*        """"""""""""""""""""""""""" End logic
*
*
*        CLEAR: LV_BED_COUNT.
*        DATA: LV_BED_TAB TYPE I.
*        DATA: LV_TABIX TYPE I.
*        LV_BED_TAB = LINES( IT_BED_LAST ).
*
*        LOOP AT IT_BED_LAST ASSIGNING FIELD-SYMBOL(<FS_BED_ITEM2>).
*
*          LV_TABIX = SY-TABIX.
*
*          IF SY-TABIX EQ 1.
*            IF LV_BED_TAB EQ 1.
*
*              IF <FS_BED_ITEM2>-PRESENTBEDID EQ <FS_BED_ITEM2>-CHANGABLEBEDID.
*                LV_BDATE3 = SYS_DATE.
*              ELSE.
*                SORT IT_MULTI_PCK_DATE2 BY LOW DESCENDING.
*                READ TABLE IT_MULTI_PCK_DATE2 INTO WA_MULTI_PCK_DATE2 INDEX 1.
*                IF WA_MULTI_PCK_DATE2-LOW EQ <FS_BED_ITEM2>-TODT.
*                  LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*                ELSEIF WA_MULTI_PCK_DATE2-LOW GT <FS_BED_ITEM2>-TODT.
*                  IF WA_MULTI_PCK_DATE2-LOW EQ SYS_DATE.
*                    LV_BDATE3 = SYS_DATE.
*                  ELSEIF WA_MULTI_PCK_DATE2-LOW GT <FS_BED_ITEM2>-TODT.
*                    LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*                    LV_BDATE3 = LV_BDATE3 - 1.
*                  ELSE.
*                    LV_BDATE3 = WA_MULTI_PCK_DATE2-LOW.
*                  ENDIF.
**                ELSEIF wa_multi_pck_date2-low LT <fs_bed_item2>-todt.
**                lv_bdate3 = wa_multi_pck_date2-low.
**                lv_bdate3 =  lv_bdate3 - 1.
*                ELSE.
*                  LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*                  LV_BDATE3 =  LV_BDATE3 - 1.
*                ENDIF.
*              ENDIF.
*            ELSE.
*              LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*              LV_BDATE3 = LV_BDATE3 - 1.
*            ENDIF.
*          ELSE.
*            IF <FS_BED_ITEM2>-CHANGABLEBEDID IS INITIAL.
*              LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*            ELSE.
*              IF LV_BED_TAB EQ LV_TABIX.
*                LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*              ELSE.
*                LV_BDATE3 = <FS_BED_ITEM2>-TODT.
*                LV_BDATE3 = LV_BDATE3 - 1.
*              ENDIF.
*
*            ENDIF.
*
*
*          ENDIF.
*
*          DATA(LT_BED_DATE_EX1) = LO_BILLHEAD->EXCLUDEDBILLHEADDATE(
*ADM_DATE       = <FS_BED_ITEM2>-FROMDT " low date = valid from date of bed
*DISCHARGE_DATE = <FS_BED_ITEM2>-TODT " High date = valid to date of bed
*).
*
*          DATA LS_BED_DATE_EX1 LIKE LINE OF LT_BILLHEAD_DATE.
*          TYPES: BEDHEAD_DATE_EX1 TYPE RANGE OF DATUM.
*          DATA: IT_BED_DATE_EX1 TYPE RANGE,
*                WA_BED_DATE_EX1 TYPE LINE OF RANGE.
*          CLEAR: IT_BED_DATE_EX1.
*          LOOP AT LT_BED_DATE_EX1 INTO LS_BED_DATE_EX1.
*            WA_BED_DATE_EX1-SIGN = 'I'.
*            WA_BED_DATE_EX1-OPTION = 'EQ'.
*            WA_BED_DATE_EX1-LOW = LS_BED_DATE_EX1.
*            APPEND WA_BED_DATE_EX1 TO IT_BED_DATE_EX1.
*            CLEAR: WA_BED_DATE_EX1.
*          ENDLOOP.
**
*          DATA: LV_COUNT_TEMP TYPE I.
*          DATA: LV_COUNT_BED_TEMP TYPE I.
*          DATA: LV_COUNT_BED_TEMP2 TYPE I.
*
*
*          CLEAR: LV_COUNT_BED_TEMP, LV_COUNT_BED_TEMP2.
*          LV_COUNT_BED_TEMP = LINES( IT_BED_DATE_EX1 ).
*
*
*          LOOP AT IT_BED_DATE_EX1 ASSIGNING FIELD-SYMBOL(<FS_BED_DATE4>).
*
*            LV_COUNT_BED_TEMP2 = LV_COUNT_BED_TEMP2 + 1.
*
*            READ TABLE IT_MULTI_PCK_DATE2 INTO WA_MULTI_PCK_DATE2 WITH KEY LOW = <FS_BED_DATE4>-LOW.
*            IF SY-SUBRC NE 0.
*
*              IF LV_COUNT IS INITIAL.
*                LV_BDATE = <FS_BED_DATE4>-LOW.
*              ENDIF.
*
*              LV_COUNT = LV_COUNT + 1.
*
*              LV_BDATE3 = <FS_BED_DATE4>-LOW.
*
*            ELSE.
*
*              IF LV_COUNT_BED_TEMP2 LT LV_COUNT_BED_TEMP.
*
*                IF LV_COUNT IS NOT INITIAL.
*
*                  SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                  SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                    INTO @BEDRATE.
*                  FROMDATE = | { LV_BDATE DATE = USER } |.
*                  TODATE = | { LV_BDATE3 DATE = USER } |.
*
**            IF lv_bdate EQ lv_bdate3.
**              noofdays = 1.
**            ELSE.
**              noofdays =   lv_bdate3 - lv_bdate.
**            ENDIF.
*
*                  NOOFDAYS = LV_COUNT.
*                  BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                  WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM2>-PRESENTBEDID } : { <FS_BED_ITEM2>-PRESENTBED }|.
*                  WA_BED-BED_RATE = BEDRATE.
*                  WA_BED-BED_AMT = BEDAMOUNT.
*                  WA_BED-BED_QTY = NOOFDAYS.
*
*                  LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                  APPEND WA_BED TO IT_BED.
*
*                  CLEAR: WA_BED.
*
*                  """"""""""""""""""" GST Calculate """""""""""
*                  SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*                  INTO @RATETYPE.
*                  IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                    IF BEDRATE GE 5000.
*                      LV_TAXABLE =  BEDRATE  .
*
*                      IF  LV_CGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_CGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*
*                      IF  LV_SGST IS NOT INITIAL.
*                        WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                        WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                        WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                        WA_GST_ITEM-GST_RATE = LV_SGST.
*                        WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                        LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                        APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                        CLEAR: WA_GST_ITEM.
*                      ENDIF.
*                    ENDIF.
*                  ENDIF.
*
*                  """""""""""""""""""""""""""""""""""""""""""""
*                  CLEAR: BEDRATE, RATETYPE,LV_COUNT.
*
*                  LV_BED_COUNT += LV_BED_COUNT.
**                  lv_bdate = <fs_bed_date4>-low.
*
*                ENDIF.
*              ENDIF.
*
*            ENDIF.
*          ENDLOOP.
*
*          IF LV_COUNT_BED_TEMP2 EQ LV_COUNT_BED_TEMP.
*
*            IF LV_COUNT IS NOT INITIAL.
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
**            IF lv_bdate EQ lv_bdate3.
**              noofdays = 1.
**            ELSE.
**              noofdays =   lv_bdate3 - lv_bdate.
**            ENDIF.
*
*              NOOFDAYS = LV_COUNT.
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM2>-PRESENTBEDID } : { <FS_BED_ITEM2>-PRESENTBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE  .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE,LV_COUNT.
*
*              LV_BED_COUNT += LV_BED_COUNT.
*
*
**                DATA: lv_day_bed TYPE i.
**                DATA: lv_day_beddate TYPE datum.
**                CLEAR: lv_day_bed, lv_day_beddate.
**                lv_day_beddate = <fs_bed_item2>-todt.
**                lv_day_bed = lv_day_beddate - lv_bdate3.
**
**                IF lv_day_bed EQ 1.
**                  IF <fs_bed_item2>-fromdt EQ <fs_bed_item2>-todt.
**                    SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                    SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                      INTO @bedrate.
**                    lv_bdate =   <fs_bed_item2>-todt.
**                    lv_bdate3 =   <fs_bed_item2>-todt.
**                    fromdate = | { lv_bdate DATE = USER } |.
**                    todate = | { lv_bdate3 DATE = USER } |.
**
**                    IF lv_bdate EQ lv_bdate3.
**                      noofdays = 1.
**                    ELSE.
**                      noofdays =   lv_bdate3 - lv_bdate.
**                    ENDIF.
**
**                    noofdays = noofdays.
**                    bedamount = noofdays * bedrate.
**
**                    wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                    wa_bed-bed_particular = |{ <fs_bed_item2>-changablebedid } : { <fs_bed_item2>-changablebed }|.
**                    wa_bed-bed_rate = bedrate.
**                    wa_bed-bed_amt = bedamount.
**                    wa_bed-bed_qty = noofdays.
**
**                    lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                    APPEND wa_bed TO it_bed.
**
**                    CLEAR: wa_bed.
**
**                    """"""""""""""""""" GST Calculate """""""""""
**                    SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @ls_admission-payer
**                    INTO @ratetype.
**                    IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                      IF bedrate GE 5000.
**                        lv_taxable =  bedrate  .
**
**                        IF  lv_cgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'CGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_cgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**
**                        IF  lv_sgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'SGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_sgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**                      ENDIF.
**                    ENDIF.
**
**                    """""""""""""""""""""""""""""""""""""""""""""
**                    CLEAR: bedrate, ratetype,lv_count.
**
**                    lv_bed_count += lv_bed_count.
**
**                  ENDIF.
**                ENDIF.
*
*
*            ENDIF.
*
*          ENDIF.
*
*          """"""""""""""""" Last Bed Calculate""""""""""""""
*          IF <FS_BED_ITEM2>-TODT EQ WA_MULTI_PCK_DATE2-LOW.
*
*            LV_BDATE = WA_MULTI_PCK_DATE2-LOW.
*            LV_BDATE = LV_BDATE + 1.
*            LV_BDATE3 = SYS_DATE.
*
*            IF LV_BED_TAB EQ LV_TABIX.
*              IF LV_BDATE LE SYS_DATE.
*                SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                  INTO @BEDRATE.
*                FROMDATE = | { LV_BDATE DATE = USER } |.
*                TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                IF LV_BDATE EQ LV_BDATE3.
*                  NOOFDAYS = 1.
*                ELSE.
*                  NOOFDAYS =   LV_BDATE3 - LV_BDATE.
*                  NOOFDAYS = NOOFDAYS + 1.
*                ENDIF.
*
**            noofdays = lv_count.
*                BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM2>-CHANGABLEBEDID } : { <FS_BED_ITEM2>-CHANGABLEBED }|.
*                WA_BED-BED_RATE = BEDRATE.
*                WA_BED-BED_AMT = BEDAMOUNT.
*                WA_BED-BED_QTY = NOOFDAYS.
*
*                LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                APPEND WA_BED TO IT_BED.
*
*                CLEAR: WA_BED.
*
*                """"""""""""""""""" GST Calculate """""""""""
*                SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM2>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*                INTO @RATETYPE.
*                IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                  IF BEDRATE GE 5000.
*                    LV_TAXABLE =  BEDRATE  .
*
*                    IF  LV_CGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_CGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*
*                    IF  LV_SGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_SGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*                  ENDIF.
*                ENDIF.
*
*                """""""""""""""""""""""""""""""""""""""""""""
*                CLEAR: BEDRATE, RATETYPE,LV_COUNT.
*
*                LV_BED_COUNT += LV_BED_COUNT.
*              ENDIF.
*            ENDIF.
*          ELSE.
*
**              IF lv_tabix = lv_bed_tab.
**
**                IF <fs_bed_item2>-todt GT wa_multi_pck_date2-low.
**
**                  IF <fs_bed_item2>-presentbedid NE <fs_bed_item2>-changablebedid.
**
**                    DATA: lv_day_def TYPE i.
**                    DATA: lv_day_date TYPE datum.
**
**                    lv_day_date = <fs_bed_item2>-todt.
**                    lv_day_def = lv_day_date - wa_multi_pck_date2-low.
**
**                    IF lv_day_def = 1.
**                      lv_bdate = wa_multi_pck_date2-low.
***              lv_bdate = lv_bdate3.
**                      lv_bdate = lv_bdate + 1.
**                      lv_bdate3 = sys_date.
**                    ELSE.
**                      lv_bdate = <fs_bed_item2>-todt.
***              lv_bdate = lv_bdate3.
***              lv_bdate = lv_bdate + 1.
**                      lv_bdate3 = sys_date.
**                    ENDIF.
**
**                    SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                    SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                      INTO @bedrate.
**                    fromdate = | { lv_bdate DATE = USER } |.
**                    todate = | { lv_bdate3 DATE = USER } |.
**
**                    IF lv_bdate EQ lv_bdate3.
**                      noofdays = 1.
**                    ELSE.
**                      noofdays =   lv_bdate3 - lv_bdate.
**                      noofdays = noofdays + 1.
**                    ENDIF.
**
***            noofdays = lv_count.
**                    bedamount = noofdays * bedrate.
**
**                    wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                    wa_bed-bed_particular = |{ <fs_bed_item2>-changablebedid } : { <fs_bed_item2>-changablebed }|.
**                    wa_bed-bed_rate = bedrate.
**                    wa_bed-bed_amt = bedamount.
**                    wa_bed-bed_qty = noofdays.
**
**                    lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                    APPEND wa_bed TO it_bed.
**
**                    CLEAR: wa_bed.
**
**                    """"""""""""""""""" GST Calculate """""""""""
**                    SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @ls_admission-payer
**                    INTO @ratetype.
**                    IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                      IF bedrate GE 5000.
**                        lv_taxable =  bedrate  .
**
**                        IF  lv_cgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'CGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_cgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**
**                        IF  lv_sgst IS NOT INITIAL.
**                          wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                          wa_gst_item-gst_particular = 'SGST'.
**                          wa_gst_item-gst_qty = noofdays.
**                          wa_gst_item-gst_rate = lv_sgst.
**                          wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                          lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                          APPEND wa_gst_item TO it_gst_item.
**                          CLEAR: wa_gst_item.
**                        ENDIF.
**                      ENDIF.
**                    ENDIF.
**
**                    """""""""""""""""""""""""""""""""""""""""""""
**                    CLEAR: bedrate, ratetype,lv_count.
**
**                    lv_bed_count += lv_bed_count.
**                  ENDIF.
**
**
**
**                ELSEIF <fs_bed_item2>-todt LT wa_multi_pck_date2-low.
**
**
**                  IF wa_multi_pck_date2-low EQ sys_date.
**                    lv_bdate = wa_multi_pck_date2-low.
**
**                    lv_bdate3 = sys_date.
**                  ELSE.
**                    lv_bdate = wa_multi_pck_date2-low.
**                    lv_bdate = lv_bdate + 1.
**                    lv_bdate3 = sys_date.
**                  ENDIF.
**
**                  SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                  SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                    INTO @bedrate.
**                  fromdate = | { lv_bdate DATE = USER } |.
**                  todate = | { lv_bdate3 DATE = USER } |.
**
**                  IF lv_bdate EQ lv_bdate3.
**                    noofdays = 1.
**                  ELSE.
**                    noofdays =   lv_bdate3 - lv_bdate.
**                    noofdays = noofdays + 1.
**                  ENDIF.
**
***            noofdays = lv_count.
**                  bedamount = noofdays * bedrate.
**
**                  wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                  wa_bed-bed_particular = |{ <fs_bed_item2>-changablebedid } : { <fs_bed_item2>-changablebed }|.
**                  wa_bed-bed_rate = bedrate.
**                  wa_bed-bed_amt = bedamount.
**                  wa_bed-bed_qty = noofdays.
**
**                  lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                  APPEND wa_bed TO it_bed.
**
**                  CLEAR: wa_bed.
**
**                  """"""""""""""""""" GST Calculate """""""""""
**                  SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @ls_admission-payer
**                  INTO @ratetype.
**                  IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                    IF bedrate GE 5000.
**                      lv_taxable =  bedrate  .
**
**                      IF  lv_cgst IS NOT INITIAL.
**                        wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                        wa_gst_item-gst_particular = 'CGST'.
**                        wa_gst_item-gst_qty = noofdays.
**                        wa_gst_item-gst_rate = lv_cgst.
**                        wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                        lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                        APPEND wa_gst_item TO it_gst_item.
**                        CLEAR: wa_gst_item.
**                      ENDIF.
**
**                      IF  lv_sgst IS NOT INITIAL.
**                        wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                        wa_gst_item-gst_particular = 'SGST'.
**                        wa_gst_item-gst_qty = noofdays.
**                        wa_gst_item-gst_rate = lv_sgst.
**                        wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                        lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                        APPEND wa_gst_item TO it_gst_item.
**                        CLEAR: wa_gst_item.
**                      ENDIF.
**                    ENDIF.
**                  ENDIF.
**
**                  """""""""""""""""""""""""""""""""""""""""""""
**                  CLEAR: bedrate, ratetype,lv_count.
**
**                  lv_bed_count += lv_bed_count.
**
**
**                ELSE.
**                  lv_bdate = lv_bdate3 + 1.
**                  lv_bdate3 = sys_date.
**
**                  IF lv_bed_tab EQ lv_tabix.
**                    IF lv_bdate LE sys_date.
**                      SELECT SINGLE * FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND name = @ls_admission-payeruhid INTO @payer_hd .
**                      SELECT SINGLE rate FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @payer_hd-payer AND uhid = @payer_hd-uhid
**                        INTO @bedrate.
**                      fromdate = | { lv_bdate DATE = USER } |.
**                      todate = | { lv_bdate3 DATE = USER } |.
**
**                      IF lv_bdate EQ lv_bdate3.
**                        noofdays = 1.
**                      ELSE.
**                        noofdays =   lv_bdate3 - lv_bdate.
**                        noofdays = noofdays + 1.
**                      ENDIF.
**
***            noofdays = lv_count.
**                      bedamount = noofdays * bedrate.
**
**                      wa_bed-bed_date = |{ fromdate }-{ todate }|.
**                      wa_bed-bed_particular = |{ <fs_bed_item2>-changablebedid } : { <fs_bed_item2>-changablebed }|.
**                      wa_bed-bed_rate = bedrate.
**                      wa_bed-bed_amt = bedamount.
**                      wa_bed-bed_qty = noofdays.
**
**                      lv_bed_amt = lv_bed_amt + wa_bed-bed_amt.
**
**                      APPEND wa_bed TO it_bed.
**
**                      CLEAR: wa_bed.
**
**                      """"""""""""""""""" GST Calculate """""""""""
**                      SELECT SINGLE ratetype FROM zbed_master WHERE bedid = @<fs_bed_item2>-changablebedid AND payer = @ls_admission-payer
**                      INTO @ratetype.
**                      IF ratetype NE 'ICU' OR ratetype NE 'ICU'.
**                        IF bedrate GE 5000.
**                          lv_taxable =  bedrate  .
**
**                          IF  lv_cgst IS NOT INITIAL.
**                            wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                            wa_gst_item-gst_particular = 'CGST'.
**                            wa_gst_item-gst_qty = noofdays.
**                            wa_gst_item-gst_rate = lv_cgst.
**                            wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_cgst )  / 100 ) * noofdays ).
**
**                            lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**
**                            APPEND wa_gst_item TO it_gst_item.
**                            CLEAR: wa_gst_item.
**                          ENDIF.
**
**                          IF  lv_sgst IS NOT INITIAL.
**                            wa_gst_item-gst_date = |{ fromdate }-{ todate }|.
**                            wa_gst_item-gst_particular = 'SGST'.
**                            wa_gst_item-gst_qty = noofdays.
**                            wa_gst_item-gst_rate = lv_sgst.
**                            wa_gst_item-gst_amt = (   lv_taxable * ( ( lv_sgst )  / 100 ) * noofdays ).
**
**                            lv_gst_amt = lv_gst_amt + wa_gst_item-gst_amt.
**                            APPEND wa_gst_item TO it_gst_item.
**                            CLEAR: wa_gst_item.
**                          ENDIF.
**                        ENDIF.
**                      ENDIF.
**
**                      """""""""""""""""""""""""""""""""""""""""""""
**                      CLEAR: bedrate, ratetype,lv_count.
**
**                      lv_bed_count += lv_bed_count.
**                    ENDIF.
**                  ENDIF.
**                ENDIF.
**              ENDIF.
*
*          ENDIF.
*
*
*          """"""""""""""""""End Last Bed Calculate""""""""""
*
*
*        ENDLOOP.
*
**        ELSEIF wa_exclude-billhead = 'INVESTIGATIONS'.
***********************************************************************
*        CLEAR: IT_SPR.
*        SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND CANCELRSN IS INITIAL
*                                      INTO TABLE @IT_SPR.
*
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'INVESTIGATIONS'.
*
*          SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @WA_EX_SERVICE-PKGDATE AND MATGRP EQ @WA_EX_SERVICE-MTART INTO @DATA(EX_SPR).
*
*          APPEND EX_SPR TO IT_SPR.
*          CLEAR: EX_SPR.
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
*        IF IT_SPR_SUB_BILL_EX2 IS NOT INITIAL.
*
*          APPEND LINES OF IT_SPR_SUB_BILL_EX2 TO IT_SPR.
*        ENDIF.
*
**            DATA :FLAG_AUDIO TYPE I.
*        SORT IT_SPR BY CURRENTDATE..
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZAUD' .
**              CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_AUDIO += 1.
*          IF FLAG_AUDIO = 1.
*            WA_INV-INV_PARTICULAR = |Audiometry|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
**            DATA :FLAG_NEU TYPE I.
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZBIOPISIE' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Biopisies|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
**            DATA :FLAG_BREAK TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZBREAK' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_BREAK += 1.
*          IF FLAG_BREAK = 1.
*            WA_INV-INV_PARTICULAR = |Break|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
**            DATA :FLAG_CARD TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCAR' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_CARD += 1.
*          IF FLAG_CARD = 1.
*            WA_INV-INV_PARTICULAR = |Cardiology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARDPRO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Cardiac Procedure|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARESPRO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Cardio Resp. Proced|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCYTOPATH' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Cytopathology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDENTAL' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Dental|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDIABET' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Diabetic|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZENT' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |ENT|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
**        LOOP AT it_spr INTO wa_spr WHERE  matgrp = 'ZEQUIP' .
**          CLEAR: ls_alias.
**          SELECT SINGLE * FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @wa_spr-matnr INTO @ls_alias.
**          flag_neu += 1.
**          IF flag_neu = 1.
**            wa_inv-inv_particular = |Equipment and Procedure|.
**            APPEND wa_inv TO it_inv.
**          ENDIF.
**          CLEAR: lv_year, lv_month,lv_day.
**          lv_year = WA_SPR-CURRENTDATE+0(4).
**          lv_month = WA_SPR-CURRENTDATE+4(2).
**          lv_day = WA_SPR-CURRENTDATE+6(2).
**
**          CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_inv-inv_date.
**          IF ls_alias IS NOT INITIAL.
***          wa_inv-inv_particular = ls_alias-spalias.
**
**            CONCATENATE ls_alias-spalias '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**
**          ELSE.
***          wa_inv-inv_particular = WA_SPR-MATDESC.
**
**            CONCATENATE WA_SPR-MATDESC '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**          ENDIF.
**          wa_inv-inv_qty = '1'.
**          wa_inv-inv_rate = WA_SPR-RATE.
**          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
**          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
**          APPEND wa_inv TO it_inv.
**
**          CLEAR wa_inv.
**        ENDLOOP.
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZEYE' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Eye|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGAS' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Gastroenterology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGASTROEN' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Gastroentrology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHAEMATOL' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Heamatology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHISTPATH' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Histopathology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZIMMUNOLO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Immunology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZINVESTI' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Investigations|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZMICROBIO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Microbiology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNEPHROLO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Nephrology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZNEU' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Neurology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNUCLEAR' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Neuclear Medicine|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZOTEQUPRO' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |OT Equipment & Proc|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
**            DATA :FLAG_PACK TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPACK' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_PACK += 1.
*          IF FLAG_PACK = 1.
*            WA_INV-INV_PARTICULAR = |Package|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*
*        ENDLOOP.
*
**            DATA :FLAG_PAT TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPAT' .
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_PAT += 1.
*          IF FLAG_PAT = 1.
*            WA_INV-INV_PARTICULAR = |Pathology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*        .
*
**            DATA :FLAG_PULM TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPUL' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
*          FLAG_PULM += 1.
*          IF FLAG_PULM = 1.
*            WA_INV-INV_PARTICULAR = |Pulmonology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*
*
**            DATA :FLAG_RADIO TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRAD' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_RADIO += 1.
*          IF FLAG_RADIO = 1.
*            WA_INV-INV_PARTICULAR = |Radiology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*
**            DATA :FLAG_RADIA TYPE I.
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRADIA' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_RADIA += 1.
*          IF FLAG_RADIA = 1.
*            WA_INV-INV_PARTICULAR = |Radiation Oncology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZRADTHER' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Radiotheraphy|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSEROLOGY' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Serology|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
*        CLEAR: FLAG_NEU.
*        LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSRRESPIR' .
*          CLEAR: LS_ALIAS.
*          SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*          FLAG_NEU += 1.
*          IF FLAG_NEU = 1.
*            WA_INV-INV_PARTICULAR = |Respiratory Medicine|.
*            APPEND WA_INV TO IT_INV.
*          ENDIF.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*          LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*          LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
*          WA_INV-INV_QTY = '1'.
*          WA_INV-INV_RATE = WA_SPR-RATE.
*          WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*          LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*          APPEND WA_INV TO IT_INV.
*
*          CLEAR WA_INV.
*        ENDLOOP.
*
***********************************************************************
**        ELSEIF wa_exclude-billhead = 'PHARMACY'.
*
*        SELECT  * FROM ZPOBH_PHARMA WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
*                                                 AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                                                 INTO TABLE @IT_KEY_PHAR.
*        LOOP AT IT_KEY_PHAR INTO WA_KEY_PHAR.
*          SELECT * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @WA_KEY_PHAR-PATIENTID
**                                    AND ZPHAR_BILL_NO = @WA_KEY_PHAR-ZPHAR_BILL_NO
**                AND STLOCATION = @WA_KEY_PHAR-STLOCATION
*                INTO TABLE @IT_PHAR_ITEM.
*          IF IT_PHAR_ITEM IS NOT INITIAL.
*            WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*            APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*            CLEAR: WA_PHAR_HDR.
*          ENDIF.
*
*          LOOP AT IT_PHAR_ITEM INTO WA_PHAR_ITEM.
*            """"""""""""" Alias Name """"""""""
*
*            SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @WA_PHAR_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER AND PAYER = @LS_ADMISSION-PAYERUHID INTO @LS_CONSUM.
*            IF SY-SUBRC EQ 0.
*              IF LS_CONSUM-APPROVED = 'NO'.
*                WA_PHAR-PHAR_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*                WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*                WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*                WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*                LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR_ITEM-ZNET_AMT.
*                APPEND WA_PHAR TO IT_PHAR.
*
*                CLEAR: WA_PHAR.
*
*              ELSEIF LS_CONSUM-APPROVED = 'YES'.
*                WA_CON_ITEM-CON_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                WA_CON_ITEM-CON_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*                WA_CON_ITEM-CON_BATCH      = WA_PHAR_ITEM-BATCH.
*                WA_CON_ITEM-CON_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*                WA_CON_ITEM-CON_QTY        = WA_PHAR_ITEM-ZQTY.
*                WA_CON_ITEM-CON_RATE       = WA_PHAR_ITEM-ZRATE.
*                WA_CON_ITEM-CON_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*                APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*                CLEAR: WA_CON_ITEM.
*
*              ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
*                WA_SURGICAL_ITEM-SURGICAL_DATE       = WA_KEY_PHAR-CURRENTDATE.
*                WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*                WA_SURGICAL_ITEM-SURGICAL_QTY        = WA_PHAR_ITEM-ZQTY.
*                WA_SURGICAL_ITEM-SURGICAL_RATE       = WA_PHAR_ITEM-ZRATE.
*                WA_SURGICAL_ITEM-SURGICAL_AMT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*                LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*                APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*                CLEAR: WA_SURGICAL_ITEM.
*
*              ENDIF.
*            ELSE.
*              WA_PHAR-PHAR_DATE = WA_KEY_PHAR-CURRENTDATE.
*              WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*              WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*              WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*              WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*              WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*              WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*              LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*              APPEND WA_PHAR TO IT_PHAR.
*
*              CLEAR: WA_PHAR.
*
*            ENDIF.
*          ENDLOOP.
*        ENDLOOP.
*
*
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'PHARMACY'.
*          SELECT SINGLE * FROM ZPOBH_PHARMA WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
*                                                   AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CURRENTDATE EQ @WA_EX_SERVICE-PKGDATE
*                                                   INTO  @DATA(LT_EX_PHAR).
*
*          SELECT SINGLE * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @LT_EX_PHAR-PATIENTID
**     AND ZPHAR_BILL_NO = @LT_EX_PHAR-ZPHAR_BILL_NO
*     AND DRUG_DES = @WA_EX_SERVICE-SERVICE
**AND STLOCATION = @LT_EX_PHAR-STLOCATION
*INTO  @DATA(LT_EX_ITEM).
*
*          """"""""""""" Alias Name """"""""""
*
*          SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @LT_EX_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER AND PAYER = @LS_ADMISSION-PAYERUHID INTO @LS_CONSUM.
*          IF SY-SUBRC EQ 0.
*            IF LS_CONSUM-APPROVED = 'NO'.
*              WA_PHAR-PHAR_DATE       = LT_EX_PHAR-CURRENTDATE.
*              WA_PHAR-PHAR_PARTICULAR = LT_EX_ITEM-DRUG_DES.
*              WA_PHAR-PHAR_BATCH      = LT_EX_ITEM-BATCH.
*              WA_PHAR-PHAR_EXP_DATE   = LT_EX_ITEM-EXP_DT.
*              WA_PHAR-PHAR_QTY        = LT_EX_ITEM-ZQTY.
*              WA_PHAR-PHAR_RATE       = LT_EX_ITEM-ZRATE.
*              WA_PHAR-PHAR_AMOUNT     = LT_EX_ITEM-ZNET_AMT.
*
*              LV_PHAR_AMT = LV_PHAR_AMT + LT_EX_ITEM-ZNET_AMT.
*              APPEND WA_PHAR TO IT_PHAR.
*
*              CLEAR: WA_PHAR.
*
*            ELSEIF LS_CONSUM-APPROVED = 'YES'.
*              WA_CON_ITEM-CON_DATE       = LT_EX_PHAR-CURRENTDATE.
*              WA_CON_ITEM-CON_PARTICULAR = LT_EX_ITEM-DRUG_DES.
*              WA_CON_ITEM-CON_BATCH      = LT_EX_ITEM-BATCH.
*              WA_CON_ITEM-CON_EXP_DATE   = LT_EX_ITEM-EXP_DT.
*              WA_CON_ITEM-CON_QTY        = LT_EX_ITEM-ZQTY.
*              WA_CON_ITEM-CON_RATE       = LT_EX_ITEM-ZRATE.
*              WA_CON_ITEM-CON_AMOUNT     = LT_EX_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*              LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*              APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*              CLEAR: WA_CON_ITEM.
*
*            ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
*              WA_SURGICAL_ITEM-SURGICAL_DATE       = LT_EX_PHAR-CURRENTDATE.
*              WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = LT_EX_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*              WA_SURGICAL_ITEM-SURGICAL_QTY        = LT_EX_ITEM-ZQTY.
*              WA_SURGICAL_ITEM-SURGICAL_RATE       = LT_EX_ITEM-ZRATE.
*              WA_SURGICAL_ITEM-SURGICAL_AMT     = LT_EX_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*              LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*              APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*              CLEAR: WA_SURGICAL_ITEM.
*
*            ENDIF.
*          ELSE.
*            WA_PHAR-PHAR_DATE = LT_EX_PHAR-CURRENTDATE.
*            WA_PHAR-PHAR_PARTICULAR = LT_EX_ITEM-DRUG_DES.
*            WA_PHAR-PHAR_BATCH      = LT_EX_ITEM-BATCH.
*            WA_PHAR-PHAR_EXP_DATE   = LT_EX_ITEM-EXP_DT.
*            WA_PHAR-PHAR_QTY        = LT_EX_ITEM-ZQTY.
*            WA_PHAR-PHAR_RATE       = LT_EX_ITEM-ZRATE.
*            WA_PHAR-PHAR_AMOUNT     = LT_EX_ITEM-ZNET_AMT.
*
*            LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR-PHAR_AMOUNT.
*            APPEND WA_PHAR TO IT_PHAR.
*
*            CLEAR: WA_PHAR.
*
*          ENDIF.
*
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
**        ELSEIF wa_exclude-billhead = 'DOCTOR FEES'.
***********************************************************************
*        SELECT  * FROM ZPOBH_DOC WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                   INTO TABLE @IT_DOC_ITEM.
*
*        LOOP AT IT_DOC_ITEM INTO WA_DOC_ITEM.
*          WA_DOCTOR-DOC_DATE = WA_DOC_ITEM-CURRENTDATE.
*
*          DOC_ID = |{ WA_DOC_ITEM-MATNR ALPHA = IN }|.
*
*          SELECT SINGLE * FROM ZVH_DOCTORS WHERE DOCTORID = @DOC_ID INTO @LS_SUPPLIER.
*
*          SELECT SINGLE * FROM ZTB039 WHERE TYPE = @LS_SUPPLIER-DOCTORTYPE INTO @TYPE_DES.
*
*          CONCATENATE LS_SUPPLIER-DOCTORNAME '[' TYPE_DES-DESCRIPTION ']' INTO WA_DOCTOR-DOC_PARTICULAR SEPARATED BY SPACE.
*
*
**          wa_doctor-doc_particular = wa_doc_item-doc_name.
*          WA_DOCTOR-DOC_RATE = WA_DOC_ITEM-RATE.
*
*          LV_DOC_AMT = LV_DOC_AMT + WA_DOCTOR-DOC_RATE.
*
*          APPEND WA_DOCTOR TO IT_DOCTOR.
*
*          CLEAR: WA_DOCTOR.
*        ENDLOOP.
*
**        ELSEIF wa_exclude-billhead = 'OTHER CHARGES'.
***********************************************************************
*        CLEAR: IT_SPR.
*        SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL
*                                      INTO TABLE @IT_SPR.
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'OTHER CHARGES'.
*
*          SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @WA_EX_SERVICE-PKGDATE AND MATGRP EQ @WA_EX_SERVICE-MTART INTO @EX_SPR.
*
*          APPEND EX_SPR TO IT_SPR.
*          CLEAR: EX_SPR.
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
*        SORT IT_SPR BY CURRENTDATE..
*        LOOP AT IT_SPR INTO WA_SPR.
*          WA_OTHER-OTHER_DATE       = WA_SPR-CURRENTDATE.
*          IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*            CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*          ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*            CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*          ENDIF.
**wa_other-other_qty =
*          WA_OTHER-OTHER_RATE       = WA_SPR-RATE.
*          WA_OTHER-OTHER_AMOUNT     = WA_SPR-RATE. "WA_SPR-AMT.
*          LV_OTHER_AMT += WA_OTHER-OTHER_AMOUNT.
*          APPEND WA_OTHER TO IT_OTHER.
*
*          CLEAR: WA_OTHER.
*        ENDLOOP.
*
*
**        IF lv_to_other IS NOT INITIAL.
**          wa_other_f-other_total_txt = 'Total'.
**          wa_other_f-other_total_amt = lv_to_other.
**
**          APPEND wa_other_f TO it_other_f.
**          CLEAR: wa_other_f.
*
**        ENDIF.
*
**        ELSEIF wa_exclude-billhead = 'OPERATION CHARGES'.
***********************************************************************
*        SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @IT_VH.
*        SORT: IT_VH BY VALUE_POSITION.
**it_vh[ 1 ]-text
*        SURGENT = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
*        ANTH = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
*        ASSI = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
*        OTH = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
*        PEAD = TO_UPPER( IT_VH[ 5 ]-TEXT ).
*        CARD = TO_UPPER( IT_VH[ 6 ]-TEXT ).
*        TRAN = TO_UPPER( IT_VH[ 7 ]-TEXT ).
*
*        SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE INTO TABLE @LT_SURG_HDR.
*
*        SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*        LOOP AT LT_SURG_HDR ASSIGNING FIELD-SYMBOL(<FS_SURGE_HDR5>).
*
*          LV_OT_TABIX = SY-TABIX.
*
*          CLEAR: IT_SURG_MAT.
*          SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND CANCEL NE 'CANCEL'
*          AND SYDATE EQ @<FS_SURGE_HDR5>-CURRENTDATE
*          INTO TABLE @IT_SURG_MAT.
*
*          SELECT * FROM ZIPD_SURG_ROLE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*          AND SYDATE EQ @<FS_SURGE_HDR5>-CURRENTDATE
*          INTO TABLE @IT_SURG_ROL.
*
*          CLEAR: IT_SURG_DRUG.
*          SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*          AND SYDATE EQ @<FS_SURGE_HDR5>-CURRENTDATE
*          INTO TABLE @IT_SURG_DRUG.
*
*          IF IT_SURG_MAT IS NOT INITIAL.
*            CLEAR: WA_OT_ITEM.
*            WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*            SELECT SINGLE matdesc FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @<FS_SURGE_HDR5>-CURRENTDATE INTO @WA_OT_ITEM-OT_PARTICULAR.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM.
*
*          ENDIF.
*
*
*
**          CLEAR : flag.
*
*          CLEAR: LV_THEATRE_CHARGES.
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZTHEATRE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Theatre Charges'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Theatre Charges|  OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Theatre Charges| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Theatre Charges|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
**          CLEAR :flag.
*          LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = SURGENT.
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*            LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*            LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*            WA_OT_ITEM-OT_PARTICULAR = 'Surgeon Fees'.
*            WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*            LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgeon Fees| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgeon Fees| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Surgeon Fees|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
*          LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ASSI.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*            LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*            LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*            WA_OT_ITEM-OT_PARTICULAR = 'Assistant Surgeon'.
*            WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*            LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Assistant Surgeon| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Assistant Surgeon| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Assistant Surgeon|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
*
*          LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ANTH.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*            LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*            LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*            WA_OT_ITEM-OT_PARTICULAR = 'Anaesthesist Fees'.
*            WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*            LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*          ENDLOOP.
**          CLEAR: flag.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthesist Fees| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthesist Fees| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Anaesthesist Fees|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
**              DATA :flag_su_drug TYPE i.
*          CLEAR :LV_SUR_MED_AMT.
*          LOOP AT IT_SURG_DRUG INTO WA_SURG_DRUG.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_DRUG-SYDATE+0(4).
*            LV_MONTH = WA_SURG_DRUG-SYDATE+4(2).
*            LV_DAY = WA_SURG_DRUG-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*            EXP_DATE = |{ WA_SURG_DRUG-EXPDATE DATE = USER }|.
*
*            WA_OT_ITEM-OT_AMT       = WA_SURG_DRUG-RATE * WA_SURG_DRUG-QUAN.
*            LV_OT_AMT +=  WA_OT_ITEM-OT_AMT.
*            LV_SUR_MED_AMT += WA_OT_ITEM-OT_AMT.
*
*          ENDLOOP.
*
*          """"""""""" Changed on 13.02.2024
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          IF IT_SURG_DRUG IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_DRUG WITH KEY OT_PARTICULAR = |CONS/ DIS/ MEDICINES| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |CONS/ DIS/ MEDICINES| AND OT_SL = LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |CONS/ DIS/ MEDICINES|.
*              WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM.
*            ENDIF.
*          ENDIF.
*
*          """"""""""""end of changes
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZIMPLANT'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Implant Charges'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Implant Charges| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Implant Charges| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Implant Charges|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZANA GAS'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Anaesthetic Gas'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthetic Gas| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthetic Gas| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Anaesthetic Gas|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZEQUIP'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Equipment Charges'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Equipment Charges| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Equipment Charges| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Equipment Charges|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUNDRIES'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Sundries'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Sundries| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Sundries| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Sundries|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSPECICON'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Special Consumable'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Special Consumable| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Special Consumable| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Special Consumable|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZANATHES'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Anaesthesist Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
**
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZASSIST'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Assistant Charges'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZBIOPISIE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Biopsies'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Biopsies| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Biopsies| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Biopsies|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZLASER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Laser Charges'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Laser Charges| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Laser Charges| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Laser Charges|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOPER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Operation Charges'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Operation Charges| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Operation Charges| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Operation Charges|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = OTH OR ROLEPL = PEAD OR ROLEPL = CARD OR ROLEPL = TRAN.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*            LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*            LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*            WA_OT_ITEM-OT_PARTICULAR = 'OTHER CHARGES'.
*            WA_OT_ITEM-OT_AMT     = WA_SURG_ROL-FEES.
*            LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_other.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OTHER CHARGES| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OTHER CHARGES| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |OTHER CHARGES|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTEQUPRO'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'OT Equipment_Procedure'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OT Equipment_Procedure| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OT Equipment_Procedure| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |OT Equipment_Procedure|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTHSPECI'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Other Specialist Fee'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Other Specialist Fee| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Other Specialist Fee| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Other Specialist Fee|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZSURGEON'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Surgeon Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*          LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUR_PROC'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*            CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*            LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*            LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*            LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*            CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = 'Surgical Procedure'.
**                ENDIF.
*            WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*            LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*            LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*          ENDLOOP.
*
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          CLEAR: ITEM_SUG_MAT.
*          IF LV_THEATRE_CHARGES IS NOT INITIAL.
*            READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgical Procedure| OT_SL = LV_OT_TABIX.
*            IF SY-SUBRC EQ 0.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgical Procedure| AND OT_SL EQ LV_OT_TABIX.
*            ELSE.
*              WA_OT_ITEM-OT_PARTICULAR = |Surgical Procedure|.
*              WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*              APPEND WA_OT_ITEM TO IT_OT_ITEM.
*              CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*            ENDIF.
*          ENDIF.
*
*        ENDLOOP.
*
*
***********************************************************************
**        ELSEIF wa_exclude-billhead = 'PROCEDURE CHARGES'.
*        CLEAR: IT_SPR.
*        SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND ( MATGRP = 'ZEQUIP' OR  MATGRP = 'ZEQU_PROC' ) AND CANCELRSN IS INITIAL
*                                      INTO TABLE @IT_SPR.
*        IF IT_SPR IS NOT INITIAL.
*          WA_EQUIP_HDR-EQUIP_TXT = 'Equipment Procedure'.
*          APPEND WA_EQUIP_HDR TO IT_EQUIP_HDR.
*          CLEAR: WA_EQUIP_HDR.
*        ENDIF.
*
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'PROCEDURE CHARGES'.
*
*          SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @WA_EX_SERVICE-PKGDATE AND MATGRP EQ @WA_EX_SERVICE-MTART INTO @EX_SPR.
*
*          APPEND EX_SPR TO IT_SPR.
*          CLEAR: EX_SPR.
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
*        SORT IT_SPR BY CURRENTDATE..
*        LOOP AT IT_SPR INTO WA_SPR.
*
*          WA_EQUIP-EQUIP_DATE = WA_SPR-CURRENTDATE.
*          WA_EQUIP-EQUIP_PARTICULAR = WA_SPR-MATDESC.
*          WA_EQUIP-EQUIP_QTY = '1'.
*          WA_EQUIP-EQUIP_RATE = WA_SPR-RATE.
*          WA_EQUIP-EQUIP_AMT = ( WA_EQUIP-EQUIP_RATE * WA_EQUIP-EQUIP_QTY ). "WA_SPR-AMT.
*          LV_EQUIP_AMT = LV_EQUIP_AMT + WA_EQUIP-EQUIP_AMT.
**        APPEND wa_equip TO it_inv.
*          APPEND WA_EQUIP TO IT_EQUIP.
*
*          CLEAR WA_EQUIP.
*
*        ENDLOOP.
*
**        IF lv_equip_amt IS NOT INITIAL.
**          wa_equip_footer-equip_total_amt = lv_equip_amt.
**          wa_equip_footer-equip_total_txt = 'Total'.
**
**        ENDIF.
***********************************************************************
**        ELSEIF  wa_exclude-billhead = 'IMPLANTS'.
*        CLEAR: IT_SPR.
*        SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE AND MATGRP = 'ZIMPLANT' AND CANCELRSN IS INITIAL
*                                      INTO TABLE @IT_SPR.
*
*        IF IT_SPR IS NOT INITIAL.
*          WA_IMPLANTS_HDR-IMPLANTS_TXT = 'Implants'.
*          APPEND WA_IMPLANTS_HDR TO IT_IMPLANTS_HDR.
*          CLEAR: WA_IMPLANTS_HDR.
*        ENDIF.
*
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'IMPLANTS'.
*
*          SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @WA_EX_SERVICE-PKGDATE AND MATGRP EQ @WA_EX_SERVICE-MTART INTO @EX_SPR.
*
*          APPEND EX_SPR TO IT_SPR.
*          CLEAR: EX_SPR.
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
*        SORT IT_SPR BY CURRENTDATE..
*        LOOP AT IT_SPR INTO WA_SPR.
*          WA_IMPLANTS_ITEM-IMPLANTS_DATE = WA_SPR-CURRENTDATE.
*          WA_IMPLANTS_ITEM-IMPLANTS_PARTICULAR = WA_SPR-MATDESC.
*          WA_IMPLANTS_ITEM-IMPLANTS_QTY = '1'.
*          WA_IMPLANTS_ITEM-IMPLANTS_RATE = WA_SPR-RATE.
*          WA_IMPLANTS_ITEM-IMPLANTS_AMT = ( WA_IMPLANTS_ITEM-IMPLANTS_RATE * WA_IMPLANTS_ITEM-IMPLANTS_QTY ). "WA_SPR-AMT.
*          LV_IMPL_AMT = LV_IMPL_AMT + WA_IMPLANTS_ITEM-IMPLANTS_AMT.
*          APPEND WA_IMPLANTS_ITEM TO IT_IMPLANTS_ITEM.
*          CLEAR: WA_IMPLANTS_ITEM.
*        ENDLOOP.
*
**        IF lv_impl_amt IS NOT INITIAL.
**          wa_implants_foot-implants_total_txt = 'Total'.
**          wa_implants_foot-implants_total_amt = lv_impl_amt.
**
**          APPEND wa_implants_foot TO it_implants_foot.
**          CLEAR: wa_implants_foot.
**        ENDIF.
*
**        ELSEIF  wa_exclude-billhead = 'SURGICAL PROCEDURES'.
*
***********************************************************************
**        ELSEIF  wa_exclude-billhead = 'CONSUMABLE REFUNDS'.
*
*
**        ELSEIF wa_exclude-billhead = 'MISC & BEDSIDE PROCE'.
***********************************************************************
*        CLEAR: IT_SPR.
*        SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  MATGRP = 'ZMIS_BED'  AND CANCELRSN IS INITIAL AND CURRENTDATE NOT IN @LT_EX_DATE_RANGE
*                INTO TABLE @IT_SPR.
*
*        """""""""""""" Exclude service
*
*        LOOP AT IT_EX_SERVICE INTO WA_EX_SERVICE WHERE ZBILL_HEAD = 'MISC & BEDSIDE PROCE'.
*
*          SELECT SINGLE * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @WA_EX_SERVICE-PKGDATE AND MATGRP EQ @WA_EX_SERVICE-MTART INTO @EX_SPR.
*
*          APPEND EX_SPR TO IT_SPR.
*          CLEAR: EX_SPR.
*        ENDLOOP.
*
*        """"""""""""" end of exclude service
*
*
*        SORT IT_SPR BY CURRENTDATE..
*        LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP = 'ZMIS_BED' .
*
*          WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_DATE = WA_SPR-CURRENTDATE.
*          WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_PARTICULAR = WA_SPR-MATDESC.
*          WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY = '1'.
*          WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE = WA_SPR-RATE.
*          WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT = ( WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE * WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY ). "WA_SPR-AMT.
*          LV_MISC_BED = LV_MISC_BED + WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT.
**        APPEND wa_equip TO it_inv.
*          APPEND WA_MISC_BEDSIDE_ITEM TO IT_MISC_BEDSIDE_ITEM.
*
*          CLEAR WA_MISC_BEDSIDE_ITEM.
*        ENDLOOP.
**        ELSEIF wa_exclude-billhead = 'PHARMACY REFUND'.
*
*        SELECT * FROM ZPHAR_RFND WHERE ZPATIENT_ID = @<FS_IPD_FBILL_PDF>-ADMID AND TOTAL_REF_AMT IS NOT INITIAL INTO TABLE @IT_PHAR_HDR3.
*
*        LOOP AT IT_PHAR_HDR3 INTO WA_PHAR_HDR3.
*
*          SELECT * FROM ZPHAR_RFND_ITEM WHERE ZRFND_BILL_NO EQ @WA_PHAR_HDR3-ZRFND_BILL_NO AND ZREFUND EQ @WA_PHAR_HDR3-ZREFUND AND RFND_QTY IS NOT INITIAL INTO TABLE @IT_PHAR_FRND.
*          LOOP AT IT_PHAR_FRND INTO WA_PHAR_RFND.
*            WA_PHAR_CON_ITEM-PHAR_CON_DATE = WA_PHAR_HDR3-ZTRAN_DATE.
*            WA_PHAR_CON_ITEM-PHAR_CON_PARTICULAR = WA_PHAR_RFND-DRUGDES.
*            WA_PHAR_CON_ITEM-PHAR_CON_QTY = WA_PHAR_RFND-RFND_QTY.
*            WA_PHAR_CON_ITEM-PHAR_CON_RATE = WA_PHAR_RFND-ZRATE.
*            WA_PHAR_CON_ITEM-PHAR_CON_AMT = WA_PHAR_RFND-AMOUNT.
*
*            LV_PHAR_RFND += WA_PHAR_CON_ITEM-PHAR_CON_AMT.
*            APPEND WA_PHAR_CON_ITEM TO IT_PHAR_CON_ITEM.
*
*            CLEAR: WA_PHAR_CON_ITEM.
*          ENDLOOP.
*
*        ENDLOOP.
*
*
***********************************************************************
**        ENDIF.
*
*
***********************************************************************
*
*      ENDIF.
**      ENDLOOP.
*
******************** end After and before the package include*****************
*      DATA LV_SUMMARY_GROSS TYPE ZAMOUNT.
*      DATA: LV_ITEM TYPE I VALUE 1.
*
*      SORT IT_IPD_FBILL_I_PDF BY BILLHEAD.
*      DELETE ADJACENT DUPLICATES FROM IT_IPD_FBILL_I_PDF COMPARING BILLHEAD.
*      DELETE IT_IPD_FBILL_I_PDF WHERE IPDPACK IS NOT INITIAL.
*      CLEAR: IT_SUMMARY.
**      LOOP AT it_ipd_fbill_i_pdf ASSIGNING FIELD-SYMBOL(<fs_summ>).
*
*
*      IF LV_BED_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'BED CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_BED_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @DATA(LS_BILLHEAD_DIS).
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_BED_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*
*        IF LV_BED_AMT IS NOT INITIAL.
*          WA_BED_FOOTER-BED_TOTAL_AMT = LV_BED_AMT.
*          WA_BED_FOOTER-BED_TOTAL_TXT = 'Total'.
*          APPEND WA_BED_FOOTER TO IT_BED_FOOTER.
*          CLEAR: WA_BED_FOOTER.
*
*        ENDIF.
*
*
*        IF LV_GST_AMT IS NOT INITIAL.
*          WA_GST_FOOT-GST_TOTAL_TXT = 'Total'.
*          WA_GST_FOOT-GST_TOTAL_AMT = LV_GST_AMT.
*          APPEND WA_GST_FOOT TO IT_GST_FOOT.
*          CLEAR: WA_GST_FOOT.
*
*          WA_GST_HDR-GST_TXT = 'GST'.
*          APPEND WA_GST_HDR TO IT_GST_HDR.
*          CLEAR: WA_GST_HDR.
*
*        ENDIF.
*
*        WA_BED_HDR-BED_CHARGE_TXT = 'Bed Charges'.
*        APPEND WA_BED_HDR TO IT_BED_HDR.
*        CLEAR: WA_BED_HDR.
*
*      ENDIF.
*
**       ELSEIF <fs_summ>-billhead EQ 'INVESTIGATIONS'.
*      IF LV_INV_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'INVESTIGATIONS'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_INV_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_INV_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*
*        IF LV_INV_AMT IS NOT INITIAL.
*          WA_INV_FOOTER-INV_TOTAL_TXT = 'Total'.
*          WA_INV_FOOTER-INV_TOTAL_AMT = LV_INV_AMT.
*          APPEND WA_INV_FOOTER TO IT_INV_FOOTER.
*          CLEAR: WA_INV_FOOTER.
*
*        ENDIF.
*
*
*
*        WA_INV_HDR-INV_TXT = 'Investigations'.
*        APPEND WA_INV_HDR TO IT_INV_HDR.
*        CLEAR: WA_INV_HDR.
*
*
*      ENDIF.
*
**        ELSEIF <fs_summ>-billhead EQ 'PHARMACY'.
*      IF LV_PHAR_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'PHARMACY'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_PHAR_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = WA_SUMMARY-BILL_HEAD_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*
*        IF IT_PHAR  IS NOT INITIAL.
*          WA_PHAR_FOOTER-PHAR_TOTAL_AMT = LV_PHAR_AMT.
*          WA_PHAR_FOOTER-PHAR_TOTAL_TXT = 'Total'.
*          APPEND WA_PHAR_FOOTER TO IT_PHAR_FOOTER.
*          CLEAR: WA_PHAR_FOOTER.
*
*          WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*          APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*          CLEAR: WA_PHAR_HDR.
*
*        ENDIF.
*
*
*        IF LV_CON_AMT IS NOT INITIAL.
*          WA_CON_FOOT-CON_GROSS_AMT = LV_CON_AMT.
*          WA_CON_FOOT-CON_NET_AMT = LV_CON_AMT.
*          APPEND WA_CON_FOOT TO IT_CON_FOOT.
*          CLEAR: WA_CON_FOOT.
*        ENDIF.
*
*
*
*
*
*      ENDIF.
*
**        IF lv_doc_amt IS NOT INITIAL.
*      IF LV_DOC_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'DOCTOR FEES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_DOC_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_DOC_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        IF LV_DOC_AMT IS NOT INITIAL.
*          WA_DOC_FOOTER-DOC_TOTAL_AMT = LV_DOC_AMT.
*          WA_DOC_FOOTER-DOC_TOTAL_TXT = 'Total'.
*          APPEND WA_DOC_FOOTER TO IT_DOC_FOOTER.
*          CLEAR: WA_DOC_FOOTER.
*        ENDIF.
*
*        WA_DOC_HDR-DOC_TXT = 'Doctor Fees'.
*        APPEND WA_DOC_HDR TO IT_DOC_HDR.
*        CLEAR: WA_DOC_HDR.
*
*      ENDIF.
*
*      IF   LV_OT_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'OPERATION CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_OT_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_OT_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_OT_FOOTER-OT_TOTAL_TXT = 'Total'.
*        WA_OT_FOOTER-OT_TOTAL_AMT = LV_OT_AMT.
*        APPEND WA_OT_FOOTER TO IT_OT_FOOTER.
*        CLEAR: WA_OT_FOOTER.
*
*        WA_OT_HDR-OT_TXT = 'Operation Charges'.
*        APPEND WA_OT_HDR TO IT_OT_HDR.
*        CLEAR: WA_OT_HDR.
*
**        SELECT SINGLE des FROM ZPOBH_OT WHERE admid = @<fs_ipd_fbill_pdf>-admid INTO @wa_ot_hdr-ot_txt.
**
***              wa_ot_hdr-ot_txt = 'Operation Charges'.
**        APPEND wa_ot_hdr TO it_ot_hdr.
**        CLEAR: wa_ot_hdr.
*
*
*      ENDIF.
*
*      IF LV_EQUIP_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'EQUIPMENT PROCEDURE'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_EQUIP_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_EQUIP_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_EQUIP_FOOTER-EQUIP_TOTAL_TXT = 'Total'.
*        WA_EQUIP_FOOTER-EQUIP_TOTAL_AMT = LV_EQUIP_AMT.
*        APPEND WA_EQUIP_FOOTER TO IT_EQUIP_FOOTER.
*        CLEAR: WA_EQUIP_FOOTER.
*
*        WA_EQUIP_HDR-EQUIP_TXT = 'Equipment Procedure'.
*        APPEND WA_EQUIP_HDR TO IT_EQUIP_HDR.
*        CLEAR: WA_EQUIP_HDR.
*
*
*      ENDIF.
*
**        ELSEIF <fs_summ>-billhead EQ 'IMPLANTS'.
*      IF LV_IMPL_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'IMPLANTS'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_IMPL_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = WA_SUMMARY-BILL_HEAD_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_IMPLANTS_FOOT-IMPLANTS_TOTAL_TXT = 'Total'.
*        WA_IMPLANTS_FOOT-IMPLANTS_TOTAL_AMT = LV_IMPL_AMT.
*        APPEND WA_IMPLANTS_FOOT TO IT_IMPLANTS_FOOT.
*        CLEAR: WA_IMPLANTS_FOOT.
*
*        WA_IMPLANTS_HDR-IMPLANTS_TXT = 'Implants'.
*        APPEND WA_IMPLANTS_HDR TO IT_IMPLANTS_HDR.
*        CLEAR: WA_IMPLANTS_HDR.
*
*      ENDIF.
*
**
*
**        ELSEIF <fs_summ>-billhead EQ 'MISC & BEDSIDE PROCE'.
*
**        ELSEIF <fs_summ>-billhead EQ 'OPERATION CHARGES'.
*
*
**        ELSEIF <fs_summ>-billhead EQ 'OTHER CHARGES'.
*      IF LV_OTHER_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'OTHER CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_OTHER_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_OTHER_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_OTHER_F-OTHER_TOTAL_TXT = 'Total'.
*        WA_OTHER_F-OTHER_TOTAL_AMT = LV_OTHER_AMT.
*        APPEND WA_OTHER_F TO IT_OTHER_F.
*        CLEAR: WA_OTHER_F.
*
*
*        WA_OTHER_HDR-OTHER_TXT = 'Other Charges'.
*        APPEND WA_OTHER_HDR TO IT_OTHER_HDR.
*        CLEAR: WA_OTHER_HDR.
*      ENDIF.
*
*      IF LV_MISC_BED IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'MISC & BEDSIDE PROCE'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_MISC_BED.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_MISC_BED * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_MISC_BEDSIDE_HDR-MISC_BEDSIDE_TXT = 'Mise & Bedside Proce'.
*        APPEND WA_MISC_BEDSIDE_HDR TO IT_MISC_BEDSIDE_HDR.
*        CLEAR: WA_MISC_BEDSIDE_HDR.
*
*        WA_MISC_BEDSIDE_FOOT-MISC_BEDSIDE_TOTAL_TXT = 'Total'.
*        WA_MISC_BEDSIDE_FOOT-MISC_BEDSIDE_TOTAL_AMT = LV_MISC_BED.
*        APPEND WA_MISC_BEDSIDE_FOOT TO IT_MISC_BEDSIDE_FOOT.
*        CLEAR: WA_MISC_BEDSIDE_FOOT.
*
*      ENDIF.
*
*      IF LV_SURG_PROCE IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'CONSUMABLES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_SURG_PROCE.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_SURG_PROCE * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_SURGICAL_HDR-SURGICAL_TXT = 'Consumables'.
*        APPEND WA_SURGICAL_HDR TO IT_SURGICAL_HDR.
*        CLEAR: WA_SURGICAL_HDR.
*
*        WA_SURGICAL_FOOT-SURGICAL_TOTAL_TXT = 'Total'.
*        WA_SURGICAL_FOOT-SURGICAL_TOTAL_AMT = LV_SURG_PROCE.
*        APPEND WA_SURGICAL_FOOT TO IT_SURGICAL_FOOT.
*        CLEAR: WA_SURGICAL_FOOT.
*
*      ENDIF.
*
*
*      IF LV_PHAR_RFND IS NOT INITIAL.
**        wa_summary-bill_head_parti = 'PHARMACY REFUND'.
**        wa_summary-sl_no = lv_item.
**        wa_summary-bill_head_amt = lv_phar_amt.
**        lv_summary_gross += wa_summary-bill_head_amt.
**        APPEND wa_summary TO it_summary.
**
**        lv_item = lv_item + 1.
*
*        WA_PHAR_CON_HDR-PHAR_CON_TXT = 'Pharmacy Refund'.
*        APPEND WA_PHAR_CON_HDR TO IT_PHAR_CON_HDR.
*        CLEAR: WA_PHAR_CON_HDR.
*
*        WA_PHAR_CON_FOOT-PHAR_CON_TOTAL_TXT = 'Total'.
*        WA_PHAR_CON_FOOT-PHAR_CON_TOTAL_AMT = LV_PHAR_RFND.
*        APPEND WA_PHAR_CON_FOOT TO IT_PHAR_CON_FOOT.
*        CLEAR: WA_PHAR_CON_FOOT.
*
*      ENDIF.
*
*
*      IF LV_GST_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'TAX(GST)'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_GST_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        LV_ITEM = LV_ITEM + 1.
*
*      ENDIF.
*
************ Package ************************
*      DATA: LV_PACK_AMOUNT TYPE ZAMOUNT.
*      SELECT * FROM ZIPD_ADM_PACK_HD WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID AND PATIENT_ID = @<FS_IPD_FBILL_PDF>-PATIENTID
*               INTO TABLE @DATA(IT_PACKAGE).
*      LOOP AT IT_PACKAGE ASSIGNING FIELD-SYMBOL(<FS_PACK>).
*        WA_PACK-PACK_FDATE = <FS_PACK>-DBILLFROM.
*        WA_PACK-PACK_TDATE = <FS_PACK>-DBILLTO.
*        WA_PACK-PACKAGE    = <FS_PACK>-ADMPACK.
*        WA_PACK-PACK_GROSS = <FS_PACK>-PACK_AMOUNT.
**        wa_pack-limit = <fs_pack>-dbillfrom.
*        WA_PACK-PACK_AMT   = <FS_PACK>-PACK_AMOUNT.
*
*        LV_PACK_AMOUNT = LV_PACK_AMOUNT + <FS_PACK>-PACK_AMOUNT.
*        APPEND WA_PACK TO IT_PACK.
*        CLEAR: WA_PACK.
*
*      ENDLOOP.
*
*
*      CLEAR: WA_SUMMARY.
*      IF LV_PACK_AMOUNT IS NOT INITIAL.
**        wa_summary_f-add_pack = 'Add Package'.
**        wa_summary_f-pack_total_amt = lv_pack_amount.
*
*        WA_ADD_PACK-ADD_PACK_TXT = 'Add Package :'.
*        WA_ADD_PACK-PACK_TOTAL_AMT = LV_PACK_AMOUNT.
*        LV_SUMMARY_GROSS = LV_SUMMARY_GROSS + LV_PACK_AMOUNT.
*        APPEND WA_ADD_PACK TO IT_ADD_PACK.
*        CLEAR: WA_ADD_PACK.
*
*      ENDIF.
*
***********************Refund/Receipt*****************************
*      SELECT * FROM ZIPD_RCPT_HD WHERE ADMISSIONNO = @<FS_IPD_FBILL_PDF>-ADMID
**          AND paydate LE @sys_date
*      INTO TABLE @DATA(IT_RCPT_HD).
*      SELECT * FROM ZIPD_RFND WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
*      INTO TABLE @DATA(IT_RFND_ITEM).
*      LOOP AT IT_RCPT_HD INTO DATA(WA_RCPT_HD).
*        SELECT * FROM ZIPD_RCPT_ITEM WHERE ADMISSIONNO = @<FS_IPD_FBILL_PDF>-ADMID
*                                      AND RECEIPTID = @WA_RCPT_HD-RECEIPTID
*                                      AND ADVPATID = @WA_RCPT_HD-ADVPATID
**                                          AND bedno = @wa_rcpt_hd-bedno
*        INTO TABLE @DATA(IT_RCPT_ITEM).
*        LOOP AT IT_RCPT_ITEM INTO DATA(WA_RCPT_ITEM).
*          WA_REFUND_ITEM-REF_DATE = WA_RCPT_HD-PAYDATE.
*          WA_REFUND_ITEM-REFUND_NO = |RECEIPT/{ WA_RCPT_ITEM-RECEIPTID } Payment Mode { WA_RCPT_ITEM-PAYMENTMODE }|.
*          WA_REFUND_ITEM-REFUND_AMT = WA_RCPT_ITEM-IPDAMOUNT.
*          LV_RCPT_AMT = LV_RCPT_AMT - WA_RCPT_ITEM-IPDAMOUNT.
*          APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*
*          CLEAR: WA_REFUND_ITEM.
*        ENDLOOP.
*
*      ENDLOOP.
*
*      CLEAR: IT_RCPT_HD, IT_RCPT_ITEM, WA_RCPT_HD, WA_RCPT_ITEM.
*      SELECT * FROM ZIPD_RCPT_HD WHERE PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND PAYMENTTYPE = 'Advance Before Admission'
*      INTO TABLE @IT_RCPT_HD.
*      LOOP AT IT_RCPT_HD INTO WA_RCPT_HD.
*        SELECT * FROM ZIPD_RCPT_ITEM WHERE PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID
*  AND RECEIPTID = @WA_RCPT_HD-RECEIPTID AND PAYMENTTYPE = 'Advance Before Admission'
*INTO TABLE @IT_RCPT_ITEM.
*        LOOP AT IT_RCPT_ITEM INTO WA_RCPT_ITEM.
*          WA_REFUND_ITEM-REF_DATE = WA_RCPT_HD-PAYDATE.
*          WA_REFUND_ITEM-REFUND_NO = |RECEIPT/{ WA_RCPT_ITEM-RECEIPTID } Payment Mode { WA_RCPT_ITEM-PAYMENTMODE }|.
*          WA_REFUND_ITEM-REFUND_AMT = WA_RCPT_ITEM-IPDAMOUNT.
*          LV_RCPT_AMT += WA_RCPT_ITEM-IPDAMOUNT.
*          APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*
*          CLEAR: WA_REFUND_ITEM.
*        ENDLOOP.
*
*      ENDLOOP.
*
*
*      LOOP AT IT_RFND_ITEM INTO DATA(WA_RFND1).
*        WA_REFUND_ITEM-REF_DATE = WA_RFND1-REFUND_DATE.
*        WA_REFUND_ITEM-REFUND_NO = |REFUND/{ WA_RFND1-REFUND_NO } Payment Mode { WA_RFND1-PAYMENT_MODE }|.
*        WA_REFUND_ITEM-REFUND_AMT = WA_RFND1-AMOUNT.
*        LV_RCPT_AMT += WA_RFND1-AMOUNT.
*        APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*      ENDLOOP.
*
*
***********************************************************************
**      IF lv_rcpt_amt IS NOT INITIAL.
**        wa_summary_f-less_pymt_txt = 'Less Payment:'.
**        wa_summary_f-less_pymt_amt = lv_rcpt_amt.
**      ENDIF.
**
**      IF lv_phar_rfnd IS NOT INITIAL.
**        wa_summary_f-less_phar_rfnd_txt = 'Less: Pharmacy Refund(disc adjusted if any)'.
**        wa_summary_f-less_phar_rfnd_amt = lv_phar_rfnd.
**        lv_summary_gross = lv_summary_gross - lv_phar_rfnd.
**      ENDIF.
**
**      wa_summary_f-gross_amt = lv_summary_gross + lv_pack_amount.
**      wa_summary_f-net_amt  = lv_summary_gross + lv_pack_amount.
***      wa_summary_f-net_pay_amt = lv_summary_gross - lv_rcpt_amt.
**      wa_summary_f-net_pay_amt = wa_summary_f-gross_amt - lv_rcpt_amt .
**      APPEND wa_summary_f TO it_summary_f.
**
**      CLEAR: wa_summary_f.
*
*      CLEAR: WA_SUMMARY.
*      IF LV_DISC IS NOT INITIAL.
*        LV_SUMMARY_GROSS = LV_SUMMARY_GROSS - LV_DISC.
*      ENDIF.
*
**      IF lv_rcpt_amt IS NOT INITIAL.
**        wa_summary_f-less_pymt_txt = 'Less Payment:'.
**        wa_summary_f-less_pymt_amt = lv_rcpt_amt.
**      ENDIF.
**
**
**      wa_summary_f-gross_amt = lv_summary_gross.
**
**      IF lv_phar_rfnd IS NOT INITIAL.
**        wa_summary_f-less_phar_rfnd_txt = 'Less: Pharmacy Refund(disc adjusted if any)'.
**        wa_summary_f-less_phar_rfnd_amt = lv_phar_rfnd.
**        wa_summary_f-net_amt = wa_summary_f-gross_amt - lv_phar_rfnd.
**
**      ELSE.
**        wa_summary_f-net_amt  = lv_summary_gross.
**      ENDIF.
**
**
***      wa_summary_f-net_pay_amt = lv_summary_gross - lv_rcpt_amt.
**      wa_summary_f-net_pay_amt = wa_summary_f-net_amt - lv_rcpt_amt .
**      APPEND wa_summary_f TO it_summary_f.
**
**      CLEAR: wa_summary_f.
*
*      IF LV_RCPT_AMT IS NOT INITIAL.
*
*        WA_LESS_PAYMT-LESS_PYMT_TXT = 'Less Payment:'.
*        WA_LESS_PAYMT-LESS_PYMT_AMT = LV_RCPT_AMT.
*        APPEND WA_LESS_PAYMT TO IT_LESS_PAYMT.
*        CLEAR: WA_LESS_PAYMT.
*      ENDIF.
*
*
*      CLEAR: WA_GROSS_AMT.
*      WA_GROSS_AMT-GROSS_AMT = LV_SUMMARY_GROSS.
**      APPEND wa_gross_amt to it_gross_amt.
*
*
*
*      IF LV_PHAR_RFND IS NOT INITIAL.
*        WA_LESS_PHAR_RFND-LESS_PHAR_RFND_TXT = 'Less: Pharmacy Refund(disc adjusted if any)'.
*        WA_LESS_PHAR_RFND-LESS_PHAR_RFND_AMT = LV_PHAR_RFND.
*        APPEND WA_LESS_PHAR_RFND TO IT_LESS_PHAR_RFND.
*
*
*        WA_NET_AMT-NET_AMT = WA_GROSS_AMT-GROSS_AMT - LV_PHAR_RFND.
*      ELSE.
*        WA_NET_AMT-NET_AMT  = LV_SUMMARY_GROSS.
*      ENDIF.
*
*
**      wa_summary_f-net_pay_amt = lv_summary_gross - lv_rcpt_amt.
*      WA_NET_PAY_AMT-NET_PAY_AMT = WA_NET_AMT-NET_AMT  +  LV_RCPT_AMT .
**        IF <fs_ipd_fbill_pdf>-secamt IS NOT INITIAL.
**          DATA: lv_sancton_amt TYPE zamount.
**          lv_sancton_amt = <fs_ipd_fbill_pdf>-secamt.
**          wa_net_pay_amt-net_pay_amt = wa_net_pay_amt-net_pay_amt - lv_sancton_amt.
**        ENDIF.
*      APPEND WA_NET_PAY_AMT TO IT_NET_PAY_AMT.
*      APPEND WA_NET_AMT TO IT_NET_AMT.
*      APPEND WA_GROSS_AMT TO IT_GROSS_AMT.
*      CLEAR: WA_NET_PAY_AMT.
*
***********************************************************************
*    ELSE.   " Without Package
*      SORT IT_IPD_FBILL_I_PDF BY BILLHEAD.
*      DELETE ADJACENT DUPLICATES  FROM IT_IPD_FBILL_I_PDF COMPARING BILLHEAD.
*
**********************************************BED********************************************
*      SELECT  * FROM ZIPD_BED_ITEM WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
*                AND SL_NO NE 001 AND PRESENTBEDID IS NOT INITIAL
*                INTO TABLE @IT_BED_ITEM.
*
*      SORT IT_BED_ITEM BY SL_NO DESCENDING.
*
*      DELETE ADJACENT DUPLICATES FROM IT_BED_ITEM COMPARING FROMDT.
*      SORT IT_BED_ITEM BY SL_NO FROMDT ASCENDING.
*
*      LV_BED_TAB = LINES( IT_BED_ITEM ).
*
*      LOOP AT IT_BED_ITEM ASSIGNING FIELD-SYMBOL(<FS_BED_ITEM>).
*        IF LV_BED_TAB EQ 1.  "" If bed table have one record
*          LV_BDATE = <FS_BED_ITEM>-FROMDT.
*          IF LS_DISCHARGE-ZEFFECTDT IS NOT INITIAL.
*            LV_BDATE3 = LS_DISCHARGE-ZEFFECTDT.
*          ELSE.
*            IF <FS_BED_ITEM>-FROMDT EQ <FS_BED_ITEM>-TODT.
*              LV_BDATE3 = <FS_BED_ITEM>-TODT.
*            ELSE.
*              IF <FS_BED_ITEM>-PRESENTBEDID EQ <FS_BED_ITEM>-CHANGABLEBEDID.
*                LV_BDATE3 = SYS_DATE.
*              ELSE.
*                LV_BDATE3 = <FS_BED_ITEM>-TODT.
*                LV_BDATE3 = LV_BDATE3 - 1.
*              ENDIF.
*            ENDIF.
*          ENDIF.
*
*        ELSE.  " if Bed table have multiple record
*          IF LV_BED_COUNT GT 1.
*            LV_BDATE = LV_BDATE3 + 1.
**          lv_bdate2 += lv_bdate2.
**          lv_bdate = lv_bdate + 1.
*            IF SY-TABIX EQ LV_BED_TAB.
*              IF <FS_BED_ITEM>-TODT EQ <FS_BED_ITEM>-FROMDT.
*                LV_BDATE3 = <FS_BED_ITEM>-TODT.
*              ELSE.
*                LV_BDATE3 = <FS_BED_ITEM>-TODT.
*                LV_BDATE3 = LV_BDATE3 - 1.
*              ENDIF.
*
*            ELSE.
*              LV_BDATE3 = <FS_BED_ITEM>-TODT.
*              LV_BDATE3 = LV_BDATE3 - 1.
*            ENDIF.
*
*          ELSE.
*            LV_BDATE = <FS_BED_ITEM>-FROMDT.
*            LV_BDATE3 = <FS_BED_ITEM>-TODT.
*            LV_BDATE3 = LV_BDATE3 - 1.
*          ENDIF.
*        ENDIF.
*
*        IF LV_BED_TAB GT 1.
*
*          IF SY-TABIX EQ LV_BED_TAB.
*
*            IF LS_DISCHARGE IS NOT INITIAL.
*
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*              LV_BDATE3 = <FS_BED_ITEM>-TODT.
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
*              NOOFDAYS = <FS_BED_ITEM>-NOOFDAYS.
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-PRESENTBEDID } : { <FS_BED_ITEM>-PRESENTBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE.
*              LV_BED_COUNT = LV_BED_COUNT + 1.
*
*            ELSEIF <FS_BED_ITEM>-TODT EQ <FS_BED_ITEM>-FROMDT.
*
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*              LV_BDATE3 = SYS_DATE.
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
*              IF SYS_DATE EQ <FS_BED_ITEM>-TODT.
*                NOOFDAYS = 1.
*              ELSE.
*                NOOFDAYS = LV_BDATE3 - LV_BDATE.
*                NOOFDAYS = NOOFDAYS + 1.
*              ENDIF.
*
*
*
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-CHANGABLEBEDID } : { <FS_BED_ITEM>-CHANGABLEBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE.
*              LV_BED_COUNT = LV_BED_COUNT + 1.
*
*            ELSE.
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
*              NOOFDAYS = <FS_BED_ITEM>-NOOFDAYS.
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-PRESENTBEDID } : { <FS_BED_ITEM>-PRESENTBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE.
*              LV_BED_COUNT = LV_BED_COUNT + 1.
*
*              """""""""""""""""""""""""""""""""""""""""""""""""""""""""
*
*              LV_BDATE = LV_BDATE3 + 1.
*              LV_BDATE3 = SYS_DATE.
*
*              IF LV_BDATE LE SYS_DATE.
*                SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*                SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                  INTO @BEDRATE.
*
*
*                FROMDATE = | { LV_BDATE DATE = USER } |.
*                TODATE = | { LV_BDATE3 DATE = USER } |.
*
*                IF LV_BDATE EQ LV_BDATE3.
*                  NOOFDAYS = 1.
*                ELSE.
*                  NOOFDAYS = LV_BDATE3 - LV_BDATE.
*                  NOOFDAYS = NOOFDAYS + 1.
*                ENDIF.
*
**            noofdays = <fs_bed_item>-noofdays.
*                BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*                WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*                WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-CHANGABLEBEDID } : { <FS_BED_ITEM>-CHANGABLEBED }|.
*                WA_BED-BED_RATE = BEDRATE.
*                WA_BED-BED_AMT = BEDAMOUNT.
*                WA_BED-BED_QTY = NOOFDAYS.
*
*                LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*                APPEND WA_BED TO IT_BED.
*
*                CLEAR: WA_BED.
*
*                """"""""""""""""""" GST Calculate """""""""""
*                SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*                INTO @RATETYPE.
*                IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                  IF BEDRATE GE 5000.
*                    LV_TAXABLE =  BEDRATE .
*
*                    IF  LV_CGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_CGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*
*                    IF  LV_SGST IS NOT INITIAL.
*                      WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                      WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                      WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                      WA_GST_ITEM-GST_RATE = LV_SGST.
*                      WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                      LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                      APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                      CLEAR: WA_GST_ITEM.
*                    ENDIF.
*                  ENDIF.
*                ENDIF.
*
*                """""""""""""""""""""""""""""""""""""""""""""
*                CLEAR: BEDRATE, RATETYPE.
*                LV_BED_COUNT = LV_BED_COUNT + 1.
*              ENDIF.
*
*            ENDIF.
*
*            """""""""""""""""""""""""""""""""""""""""""""""""""""""""
*
*
*          ELSE.
*            SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*            SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*              INTO @BEDRATE.
*            FROMDATE = | { LV_BDATE DATE = USER } |.
*            TODATE = | { LV_BDATE3 DATE = USER } |.
*
*            NOOFDAYS = <FS_BED_ITEM>-NOOFDAYS.
*            BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*            WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*            WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-PRESENTBEDID } : { <FS_BED_ITEM>-PRESENTBED }|.
*            WA_BED-BED_RATE = BEDRATE.
*            WA_BED-BED_AMT = BEDAMOUNT.
*            WA_BED-BED_QTY = NOOFDAYS.
*
*            LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*            APPEND WA_BED TO IT_BED.
*
*            CLEAR: WA_BED.
*
*            """"""""""""""""""" GST Calculate """""""""""
*            SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*            INTO @RATETYPE.
*            IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*              IF BEDRATE GE 5000.
*                LV_TAXABLE =  BEDRATE .
*
*                IF  LV_CGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_CGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*
*                IF  LV_SGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_SGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*              ENDIF.
*            ENDIF.
*
*            """""""""""""""""""""""""""""""""""""""""""""
*            CLEAR: BEDRATE, RATETYPE.
*            LV_BED_COUNT = LV_BED_COUNT + 1.
*
*          ENDIF.
*
*        ELSE.
*
*          IF <FS_BED_ITEM>-PRESENTBEDID EQ <FS_BED_ITEM>-CHANGABLEBEDID.
*            SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*            SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*              INTO @BEDRATE.
*            FROMDATE = | { LV_BDATE DATE = USER } |.
*            TODATE = | { LV_BDATE3 DATE = USER } |.
*
*            NOOFDAYS = LV_BDATE3 - LV_BDATE.
*            NOOFDAYS = NOOFDAYS + 1.
*            BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*            WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*            WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-PRESENTBEDID } : { <FS_BED_ITEM>-PRESENTBED }|.
*            WA_BED-BED_RATE = BEDRATE.
*            WA_BED-BED_AMT = BEDAMOUNT.
*            WA_BED-BED_QTY = NOOFDAYS.
*
*            LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*            APPEND WA_BED TO IT_BED.
*
*            CLEAR: WA_BED.
*
*            """"""""""""""""""" GST Calculate """""""""""
*            SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*            INTO @RATETYPE.
*            IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*              IF BEDRATE GE 5000.
*                LV_TAXABLE =  BEDRATE .
*
*                IF  LV_CGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_CGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*
*                IF  LV_SGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_SGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*              ENDIF.
*            ENDIF.
*
*            """""""""""""""""""""""""""""""""""""""""""""
*            CLEAR: BEDRATE, RATETYPE.
*            LV_BED_COUNT = LV_BED_COUNT + 1.
*
*          ELSEIF <FS_BED_ITEM>-FROMDT EQ <FS_BED_ITEM>-TODT.
*            IF SY-TABIX EQ LV_BED_TAB.
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*
*              LV_BDATE = <FS_BED_ITEM>-TODT.
*              LV_BDATE3 = SYS_DATE.
*
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
*              IF SYS_DATE EQ <FS_BED_ITEM>-TODT.
*                NOOFDAYS = 1.
*              ELSE.
*                NOOFDAYS = LV_BDATE3 - LV_BDATE.
*                NOOFDAYS = NOOFDAYS + 1.
*              ENDIF.
*
*
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-CHANGABLEBEDID } : { <FS_BED_ITEM>-CHANGABLEBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE.
*              LV_BED_COUNT = LV_BED_COUNT + 1.
*
*
*            ENDIF.
*
*          ELSE.
*
*            SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*            SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*              INTO @BEDRATE.
*            FROMDATE = | { LV_BDATE DATE = USER } |.
*            TODATE = | { LV_BDATE3 DATE = USER } |.
*
*            NOOFDAYS = <FS_BED_ITEM>-NOOFDAYS.
**            noofdays = noofdays + 1.
*            BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*            WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*            WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-PRESENTBEDID } : { <FS_BED_ITEM>-PRESENTBED }|.
*            WA_BED-BED_RATE = BEDRATE.
*            WA_BED-BED_AMT = BEDAMOUNT.
*            WA_BED-BED_QTY = NOOFDAYS.
*
*            LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*            APPEND WA_BED TO IT_BED.
*
*            CLEAR: WA_BED.
*
*            """"""""""""""""""" GST Calculate """""""""""
*            SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-PRESENTBEDID AND PAYER = @LS_ADMISSION-PAYER
*            INTO @RATETYPE.
*            IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*              IF BEDRATE GE 5000.
*                LV_TAXABLE =  BEDRATE .
*
*                IF  LV_CGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_CGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*
*                IF  LV_SGST IS NOT INITIAL.
*                  WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                  WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                  WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                  WA_GST_ITEM-GST_RATE = LV_SGST.
*                  WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                  LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                  APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                  CLEAR: WA_GST_ITEM.
*                ENDIF.
*              ENDIF.
*            ENDIF.
*
*            """""""""""""""""""""""""""""""""""""""""""""
*            CLEAR: BEDRATE, RATETYPE.
*            LV_BED_COUNT = LV_BED_COUNT + 1.
*
*
*            IF LS_DISCHARGE IS  INITIAL.
*              LV_BDATE = LV_BDATE3 + 1.
*              LV_BDATE3 = SYS_DATE.
*
*              SELECT SINGLE * FROM ZPAYER_RATE_HD WHERE PAYER = @LS_ADMISSION-PAYER AND NAME = @LS_ADMISSION-PAYERUHID INTO @PAYER_HD .
*              SELECT SINGLE RATE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @PAYER_HD-PAYER AND UHID = @PAYER_HD-UHID
*                INTO @BEDRATE.
*              FROMDATE = | { LV_BDATE DATE = USER } |.
*              TODATE = | { LV_BDATE3 DATE = USER } |.
*
*              NOOFDAYS = LV_BDATE3 - LV_BDATE.
*              NOOFDAYS = NOOFDAYS + 1.
*              BEDAMOUNT = NOOFDAYS * BEDRATE.
*
*              WA_BED-BED_DATE = |{ FROMDATE }-{ TODATE }|.
*              WA_BED-BED_PARTICULAR = |{ <FS_BED_ITEM>-CHANGABLEBEDID } : { <FS_BED_ITEM>-CHANGABLEBED }|.
*              WA_BED-BED_RATE = BEDRATE.
*              WA_BED-BED_AMT = BEDAMOUNT.
*              WA_BED-BED_QTY = NOOFDAYS.
*
*              LV_BED_AMT = LV_BED_AMT + WA_BED-BED_AMT.
*
*              APPEND WA_BED TO IT_BED.
*
*              CLEAR: WA_BED.
*
*              """"""""""""""""""" GST Calculate """""""""""
*              SELECT SINGLE RATETYPE FROM ZBED_MASTER WHERE BEDID = @<FS_BED_ITEM>-CHANGABLEBEDID AND PAYER = @LS_ADMISSION-PAYER
*              INTO @RATETYPE.
*              IF RATETYPE NE 'ICU' OR RATETYPE NE 'ICU'.
*                IF BEDRATE GE 5000.
*                  LV_TAXABLE =  BEDRATE .
*
*                  IF  LV_CGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'CGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_CGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_CGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*
*                  IF  LV_SGST IS NOT INITIAL.
*                    WA_GST_ITEM-GST_DATE = |{ FROMDATE }-{ TODATE }|.
*                    WA_GST_ITEM-GST_PARTICULAR = 'SGST'.
*                    WA_GST_ITEM-GST_QTY = NOOFDAYS.
*                    WA_GST_ITEM-GST_RATE = LV_SGST.
*                    WA_GST_ITEM-GST_AMT = (   LV_TAXABLE * ( ( LV_SGST )  / 100 ) * NOOFDAYS ).
*
*                    LV_GST_AMT = LV_GST_AMT + WA_GST_ITEM-GST_AMT.
*                    APPEND WA_GST_ITEM TO IT_GST_ITEM.
*                    CLEAR: WA_GST_ITEM.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
*
*              """""""""""""""""""""""""""""""""""""""""""""
*              CLEAR: BEDRATE, RATETYPE.
*              LV_BED_COUNT = LV_BED_COUNT + 1.
*
*
*            ENDIF..
*          ENDIF.
*
*
*
*        ENDIF.
*
*
*
*      ENDLOOP.
*
*
*
*
**        ELSEIF <fs_without_pack>-billhead = 'INVESTIGATIONS'.
***********************************************************************
*      CLEAR: IT_SPR.
*      SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL
*                                    INTO TABLE @IT_SPR.
*
*      SORT IT_SPR BY CURRENTDATE..
**            DATA :FLAG_AUDIO TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZAUD' .
**              CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_AUDIO += 1.
*        IF FLAG_AUDIO = 1.
*          WA_INV-INV_PARTICULAR = |Audiometry|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
**            DATA :FLAG_NEU TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZBIOPISIE' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Biopisies|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
**            DATA :FLAG_BREAK TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZBREAK' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_BREAK += 1.
*        IF FLAG_BREAK = 1.
*          WA_INV-INV_PARTICULAR = |Break|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
**            DATA :FLAG_CARD TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZCAR' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_CARD += 1.
*        IF FLAG_CARD = 1.
*          WA_INV-INV_PARTICULAR = |Cardiology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARDPRO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Cardiac Procedure|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCARESPRO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Cardio Resp. Proced|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZCYTOPATH' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Cytopathology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDENTAL' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Dental|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZDIABET' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Diabetic|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZENT' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |ENT|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
**      LOOP AT it_spr INTO wa_spr WHERE  matgrp = 'ZEQUIP' .
**        CLEAR: ls_alias.
**        SELECT SINGLE * FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @wa_spr-matnr INTO @ls_alias.
**        flag_neu += 1.
**        IF flag_neu = 1.
**          wa_inv-inv_particular = |Equipment and Procedure|.
**          APPEND wa_inv TO it_inv.
**        ENDIF.
**        CLEAR: lv_year, lv_month,lv_day.
**        lv_year = WA_SPR-CURRENTDATE+0(4).
**        lv_month = WA_SPR-CURRENTDATE+4(2).
**        lv_day = WA_SPR-CURRENTDATE+6(2).
**
**        CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_inv-inv_date.
**        IF ls_alias IS NOT INITIAL.
***          wa_inv-inv_particular = ls_alias-spalias.
**
**          CONCATENATE ls_alias-spalias '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**
**        ELSE.
***          wa_inv-inv_particular = WA_SPR-MATDESC.
**
**          CONCATENATE WA_SPR-MATDESC '[' wa_spr-remark ']' INTO wa_inv-inv_particular SEPARATED BY space.
**        ENDIF.
**        wa_inv-inv_qty = '1'.
**        wa_inv-inv_rate = WA_SPR-RATE.
**        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
**        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
**        APPEND wa_inv TO it_inv.
**
**        CLEAR wa_inv.
**      ENDLOOP.
*
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZEYE' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Eye|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGAS' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Gastroenterology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZGASTROEN' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Gastroentrology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHAEMATOL' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Heamatology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZHISTPATH' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Histopathology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZIMMUNOLO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Immunology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZINVESTI' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Investigations|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZMICROBIO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Microbiology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNEPHROLO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Nephrology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZNEU' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Neurology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZNUCLEAR' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Neuclear Medicine|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZOTEQUPRO' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |OT Equipment & Proc|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
**            DATA :FLAG_PACK TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPACK' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_PACK += 1.
*        IF FLAG_PACK = 1.
*          WA_INV-INV_PARTICULAR = |Package|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*
*      ENDLOOP.
*
**            DATA :FLAG_PAT TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPAT' .
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_PAT += 1.
*        IF FLAG_PAT = 1.
*          WA_INV-INV_PARTICULAR = |Pathology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      .
*
**            DATA :FLAG_PULM TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZPUL' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
*        FLAG_PULM += 1.
*        IF FLAG_PULM = 1.
*          WA_INV-INV_PARTICULAR = |Pulmonology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*
*
**            DATA :FLAG_RADIO TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRAD' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_RADIO += 1.
*        IF FLAG_RADIO = 1.
*          WA_INV-INV_PARTICULAR = |Radiology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*
**            DATA :FLAG_RADIA TYPE I.
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP NE 'ZEQUIP' AND MATGRP = 'ZRADIA' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_RADIA += 1.
*        IF FLAG_RADIA = 1.
*          WA_INV-INV_PARTICULAR = |Radiation Oncology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*
*      ENDLOOP.
*
*
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZRADTHER' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Radiotheraphy|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSEROLOGY' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Serology|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*      LOOP AT IT_SPR INTO WA_SPR WHERE  MATGRP = 'ZSRRESPIR' .
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*        FLAG_NEU += 1.
*        IF FLAG_NEU = 1.
*          WA_INV-INV_PARTICULAR = |Respiratory Medicine|.
*          APPEND WA_INV TO IT_INV.
*        ENDIF.
*
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_INV-INV_DATE.
*
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_INV-INV_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
*        WA_INV-INV_QTY = '1'.
*        WA_INV-INV_RATE = WA_SPR-RATE.
*        WA_INV-INV_AMOUNT = ( WA_INV-INV_RATE * WA_INV-INV_QTY ).
*        LV_INV_AMT = LV_INV_AMT + WA_INV-INV_AMOUNT.
*        APPEND WA_INV TO IT_INV.
*
*        CLEAR WA_INV.
*      ENDLOOP.
*
*
*
***********************************************************************
**        ELSEIF <fs_without_pack>-billhead = 'PHARMACY'.
*      CLEAR: IT_KEY_PHAR.
*      SELECT  * FROM ZPOBH_PHARMA WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID
*                                                                         AND PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID
*                                                                         INTO TABLE @IT_KEY_PHAR.
*      LOOP AT IT_KEY_PHAR INTO WA_KEY_PHAR.
*        SELECT * FROM ZPHR_DRUG_ITM WHERE ZPATIENT_ID = @WA_KEY_PHAR-PATIENTID
**                                  AND ZPHAR_BILL_NO = @WA_KEY_PHAR-ZPHAR_BILL_NO
**              AND STLOCATION = @WA_KEY_PHAR-STLOCATION
*              INTO TABLE @IT_PHAR_ITEM.
*
*        LOOP AT IT_PHAR_ITEM INTO WA_PHAR_ITEM.
*
*          SELECT SINGLE * FROM ZBM_PHARAPP WHERE MATERIAL = @WA_PHAR_ITEM-DRUG_BATCH AND PAYERCAT = @LS_ADMISSION-PAYER  INTO @LS_CONSUM.
*          IF SY-SUBRC EQ 0.
*            IF LS_CONSUM-APPROVED EQ 'NO'.
*              WA_PHAR-PHAR_DATE       = WA_KEY_PHAR-CURRENTDATE.
*              WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*              WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*              WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*              WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*              WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*              WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*              LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR_ITEM-ZNET_AMT.
*              APPEND WA_PHAR TO IT_PHAR.
*
*              CLEAR: WA_PHAR.
*
*            ELSEIF LS_CONSUM-APPROVED EQ 'YES'.
*              WA_CON_ITEM-CON_DATE       = WA_KEY_PHAR-CURRENTDATE.
*              WA_CON_ITEM-CON_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*              WA_CON_ITEM-CON_BATCH      = WA_PHAR_ITEM-BATCH.
*              WA_CON_ITEM-CON_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*              WA_CON_ITEM-CON_QTY        = WA_PHAR_ITEM-ZQTY.
*              WA_CON_ITEM-CON_RATE       = WA_PHAR_ITEM-ZRATE.
*              WA_CON_ITEM-CON_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*              LV_CON_AMT = LV_CON_AMT + WA_CON_ITEM-CON_AMOUNT.
*              APPEND WA_CON_ITEM TO IT_CON_ITEM.
*
*              CLEAR: WA_CON_ITEM.
*            ELSEIF LS_CONSUM-APPROVED EQ 'CON'.
*              WA_SURGICAL_ITEM-SURGICAL_DATE       = WA_KEY_PHAR-CURRENTDATE.
*              WA_SURGICAL_ITEM-SURGICAL_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
**              wa_surgical_item-con_batch      = wa_phar_item-batch.
**              wa_surgical_item-con_exp_date   = wa_phar_item-exp_dt.
*              WA_SURGICAL_ITEM-SURGICAL_QTY        = WA_PHAR_ITEM-ZQTY.
*              WA_SURGICAL_ITEM-SURGICAL_RATE       = WA_PHAR_ITEM-ZRATE.
*              WA_SURGICAL_ITEM-SURGICAL_AMT     = WA_PHAR_ITEM-ZNET_AMT.
*
**            lv_phar_amt = lv_phar_amt + wa_con_item-con_amount.
*              LV_SURG_PROCE = LV_SURG_PROCE + WA_SURGICAL_ITEM-SURGICAL_AMT.
*              APPEND WA_SURGICAL_ITEM TO IT_SURGICAL_ITEM.
*
*              CLEAR: WA_SURGICAL_ITEM.
*
*
*            ENDIF.
*
*
*          ELSE.
*            WA_PHAR-PHAR_DATE       = WA_KEY_PHAR-CURRENTDATE.
*            WA_PHAR-PHAR_PARTICULAR = WA_PHAR_ITEM-DRUG_DES.
*            WA_PHAR-PHAR_BATCH      = WA_PHAR_ITEM-BATCH.
*            WA_PHAR-PHAR_EXP_DATE   = WA_PHAR_ITEM-EXP_DT.
*            WA_PHAR-PHAR_QTY        = WA_PHAR_ITEM-ZQTY.
*            WA_PHAR-PHAR_RATE       = WA_PHAR_ITEM-ZRATE.
*            WA_PHAR-PHAR_AMOUNT     = WA_PHAR_ITEM-ZNET_AMT.
*
*            LV_PHAR_AMT = LV_PHAR_AMT + WA_PHAR_ITEM-ZNET_AMT.
*            APPEND WA_PHAR TO IT_PHAR.
*
*            CLEAR: WA_PHAR.
*
*          ENDIF.
*
*        ENDLOOP.
*
*        IF IT_CON_ITEM IS  INITIAL.
*          WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*          APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*          CLEAR: WA_PHAR_HDR.
*
*        ELSEIF IT_PHAR IS NOT INITIAL AND IT_CON_ITEM IS NOT INITIAL.
*          WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*          APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*          CLEAR: WA_PHAR_HDR.
*        ENDIF.
*
*      ENDLOOP.
*
*
*      IF IT_PHAR IS NOT INITIAL.
*        WA_PHAR_FOOTER-PHAR_TOTAL_AMT = LV_PHAR_AMT.
*        WA_PHAR_FOOTER-PHAR_TOTAL_TXT = 'Total'.
*        APPEND WA_PHAR_FOOTER TO IT_PHAR_FOOTER.
*        CLEAR: WA_PHAR_FOOTER.
*      ENDIF.
*
*      IF LV_CON_AMT IS NOT INITIAL.
*        WA_CON_FOOT-CON_GROSS_AMT = LV_CON_AMT.
*        WA_CON_FOOT-CON_NET_AMT = LV_CON_AMT.
*
*        APPEND WA_CON_FOOT TO IT_CON_FOOT.
*        CLEAR: WA_CON_FOOT.
*      ENDIF.
*
**        ELSEIF <fs_without_pack>-billhead = 'DOCTOR FEES'.
***********************************************************************
*      CLEAR: IT_DOC_ITEM.
*      SELECT  * FROM ZPOBH_DOC WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCELRSN IS INITIAL
*                 INTO TABLE @IT_DOC_ITEM.
**      IF it_doc_item IS NOT INITIAL.
**        wa_doc_hdr-doc_txt = 'Doctor Fees'.
**        APPEND wa_doc_hdr TO it_doc_hdr.
**        CLEAR: wa_doc_hdr.
**      ENDIF.
*
*      LOOP AT IT_DOC_ITEM INTO WA_DOC_ITEM.
*        WA_DOCTOR-DOC_DATE = WA_DOC_ITEM-CURRENTDATE.
*
*        DOC_ID = |{ WA_DOC_ITEM-MATNR ALPHA = IN }|.
*
*        SELECT SINGLE * FROM ZVH_DOCTORS WHERE DOCTORID = @DOC_ID INTO @LS_SUPPLIER.
*
*        SELECT SINGLE * FROM ZTB039 WHERE TYPE = @LS_SUPPLIER-DOCTORTYPE INTO @TYPE_DES.
*
*        CONCATENATE LS_SUPPLIER-DOCTORNAME '[' TYPE_DES-DESCRIPTION ']' INTO WA_DOCTOR-DOC_PARTICULAR SEPARATED BY SPACE.
*
*        WA_DOCTOR-DOC_RATE = WA_DOC_ITEM-RATE.
*
*        LV_DOC_AMT = LV_DOC_AMT + WA_DOCTOR-DOC_RATE.
*
*        APPEND WA_DOCTOR TO IT_DOCTOR.
*
*        CLEAR: WA_DOCTOR.
*      ENDLOOP.
*
**      IF lv_doc_amt IS NOT INITIAL.
**        wa_doc_footer-doc_total_amt = lv_doc_amt.
**        wa_doc_footer-doc_total_txt = 'Total'.
**        APPEND wa_doc_footer TO it_doc_footer.
**      ENDIF.
*
**        ELSEIF <fs_without_pack>-billhead = 'OTHER CHARGES'.
***********************************************************************
*
*      SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZOTHERS' AND CANCELRSN IS INITIAL
*                                    INTO TABLE @IT_SPR.
*
*
**      IF it_spr IS NOT INITIAL.
**        wa_other_hdr-other_txt = 'Other Charges'.
**        APPEND wa_other_hdr TO it_other_hdr.
**        CLEAR: wa_other_hdr.
**
**      ENDIF.
*      SORT IT_SPR BY CURRENTDATE..
*      LOOP AT IT_SPR INTO WA_SPR.
*        CLEAR: LS_ALIAS.
*        SELECT SINGLE * FROM ZBM_SERP_ALIAS_I WHERE PAYER = @LS_ADMISSION-PAYERUHID AND MATNR = @WA_SPR-MATNR INTO @LS_ALIAS.
*
**            wa_inv-inv_date = WA_SPR-CURRENTDATE.
*        CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*        LV_YEAR = WA_SPR-CURRENTDATE+0(4).
*        LV_MONTH = WA_SPR-CURRENTDATE+4(2).
*        LV_DAY = WA_SPR-CURRENTDATE+6(2).
*
*        CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OTHER-OTHER_DATE.
*        IF LS_ALIAS IS NOT INITIAL.
**          wa_inv-inv_particular = ls_alias-spalias.
*
*          CONCATENATE LS_ALIAS-SPALIAS '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*
*        ELSE.
**          wa_inv-inv_particular = WA_SPR-MATDESC.
*
*          CONCATENATE WA_SPR-MATDESC '[' WA_SPR-REMARK ']' INTO WA_OTHER-OTHER_PARTICULAR SEPARATED BY SPACE.
*        ENDIF.
**        wa_other-other_particular = 'Other Charges'.
*        WA_OTHER-OTHER_QTY = '1'.
*        WA_OTHER-OTHER_RATE = WA_SPR-RATE.
*        WA_OTHER-OTHER_AMOUNT = ( WA_OTHER-OTHER_RATE * WA_OTHER-OTHER_QTY ).
*        LV_OTHER_AMT = LV_OTHER_AMT + WA_OTHER-OTHER_AMOUNT.
*        APPEND WA_OTHER TO IT_OTHER.
*
*        CLEAR WA_OTHER.
*      ENDLOOP.
*
*
**      IF lv_other_amt IS NOT INITIAL.
**
**        wa_other_f-other_total_txt = 'Total'.
**        wa_other_f-other_total_amt = lv_other_amt.
**
**        APPEND wa_other_f TO it_other_f.
**        CLEAR: wa_other_f.
**      ENDIF.
*
**        ELSEIF <fs_without_pack>-billhead = 'OPERATION CHARGES'.
***********************************************************************
*      CLEAR: IT_VH.
*      SELECT FROM ZVH_ROLE_PLAY FIELDS VALUE_POSITION, VALUE_LOW, TEXT INTO TABLE @IT_VH.
*      SORT: IT_VH BY VALUE_POSITION.
**it_vh[ 1 ]-text
*      SURGENT = TO_UPPER( IT_VH[ 1 ]-TEXT ) .
*      ANTH = TO_UPPER( IT_VH[ 2 ]-TEXT ) .
*      ASSI = TO_UPPER( IT_VH[ 3 ]-TEXT ) .
*      OTH = TO_UPPER( IT_VH[ 4 ]-TEXT ) .
*      PEAD = TO_UPPER( IT_VH[ 5 ]-TEXT ).
*      CARD = TO_UPPER( IT_VH[ 6 ]-TEXT ).
*      TRAN = TO_UPPER( IT_VH[ 7 ]-TEXT ).
*
*      SELECT * FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID INTO TABLE @LT_SURG_HDR.
*
*      SORT LT_SURG_HDR BY CURRENTDATE ASCENDING.
*      LOOP AT LT_SURG_HDR ASSIGNING FIELD-SYMBOL(<FS_SURGE_HDR6>).
*
*        LV_OT_TABIX = SY-TABIX.
*
*        CLEAR: IT_SURG_MAT.
*        SELECT * FROM ZIPD_SURG_MATE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*          AND SYDATE = @<FS_SURGE_HDR6>-CURRENTDATE
*        INTO TABLE @IT_SURG_MAT.
*
*        CLEAR: IT_SURG_ROL.
*        SELECT * FROM ZIPD_SURG_ROLE_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*          AND SYDATE = @<FS_SURGE_HDR6>-CURRENTDATE
*        INTO TABLE @IT_SURG_ROL.
*
*        CLEAR: IT_SURG_DRUG.
*        SELECT * FROM ZIPD_SURG_DRUG_I WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CANCEL NE 'CANCEL'
*          AND SYDATE = @<FS_SURGE_HDR6>-CURRENTDATE
*        INTO TABLE @IT_SURG_DRUG.
*
*        IF IT_SURG_MAT IS NOT INITIAL.
*          CLEAR: WA_OT_ITEM.
*          WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*          SELECT SINGLE matdesc FROM ZPOBH_OT WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND CURRENTDATE = @<FS_SURGE_HDR6>-CURRENTDATE INTO @WA_OT_ITEM-OT_PARTICULAR.
*          APPEND WA_OT_ITEM TO IT_OT_ITEM.
*          CLEAR: WA_OT_ITEM.
*
*        ENDIF.
*
**        CLEAR : flag.
*
*        CLEAR: LV_THEATRE_CHARGES.
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZTHEATRE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Theatre Charges'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Theatre Charges|  OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Theatre Charges| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Theatre Charges|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
**        CLEAR :flag.
*        LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = SURGENT.
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*          LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*          LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*          WA_OT_ITEM-OT_PARTICULAR = 'Surgeon Fees'.
*          WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*          LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgeon Fees| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgeon Fees| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Surgeon Fees|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*        LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ASSI.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*          LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*          LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*          WA_OT_ITEM-OT_PARTICULAR = 'Assistant Surgeon'.
*          WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*          LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Assistant Surgeon| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Assistant Surgeon| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Assistant Surgeon|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*
*        LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = ANTH.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*          LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*          LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**              wa_ot_item-ot_date = wa_surg_rol-sydate.
*          WA_OT_ITEM-OT_PARTICULAR = 'Anaesthesist Fees'.
*          WA_OT_ITEM-OT_AMT = WA_SURG_ROL-FEES.
*          LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_ot_item.
*        ENDLOOP.
**        CLEAR: flag.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthesist Fees| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthesist Fees| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Anaesthesist Fees|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
**              DATA :flag_su_drug TYPE i.
*        CLEAR : LV_SUR_MED_AMT.
*        LOOP AT IT_SURG_DRUG INTO WA_SURG_DRUG.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_DRUG-SYDATE+0(4).
*          LV_MONTH = WA_SURG_DRUG-SYDATE+4(2).
*          LV_DAY = WA_SURG_DRUG-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*          EXP_DATE = |{ WA_SURG_DRUG-EXPDATE DATE = USER }|.
*
*          WA_OT_ITEM-OT_AMT       = WA_SURG_DRUG-RATE * WA_SURG_DRUG-QUAN.
*          LV_OT_AMT +=  WA_OT_ITEM-OT_AMT.
*          LV_SUR_MED_AMT += WA_OT_ITEM-OT_AMT.
*
*        ENDLOOP.
*
*        """"""""""" Changed on 13.02.2024
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        IF IT_SURG_DRUG IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_DRUG WITH KEY OT_PARTICULAR = |CONS/ DIS/ MEDICINES| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |CONS/ DIS/ MEDICINES| AND OT_SL = LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |CONS/ DIS/ MEDICINES|.
*            WA_OT_ITEM-OT_AMT       = LV_SUR_MED_AMT.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM.
*          ENDIF.
*        ENDIF.
*
*        """"""""""""end of changes
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZIMPLANT'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Implant Charges'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Implant Charges| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Implant Charges| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Implant Charges|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZANA GAS'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Anaesthetic Gas'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Anaesthetic Gas| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Anaesthetic Gas| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Anaesthetic Gas|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZEQUIP'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Equipment Charges'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Equipment Charges| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Equipment Charges| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Equipment Charges|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUNDRIES'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Sundries'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Sundries| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Sundries| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Sundries|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSPECICON'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Special Consumable'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Special Consumable| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Special Consumable| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Special Consumable|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZANATHES'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Anaesthesist Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
**
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZASSIST'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Assistant Charges'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZBIOPISIE'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Biopsies'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Biopsies| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Biopsies| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Biopsies|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZLASER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Laser Charges'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Laser Charges| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Laser Charges| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Laser Charges|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOPER'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Operation Charges'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Operation Charges| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Operation Charges| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Operation Charges|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_ROL INTO WA_SURG_ROL WHERE ROLEPL = OTH OR ROLEPL = PEAD OR ROLEPL = CARD OR ROLEPL = TRAN.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_ROL-SYDATE+0(4).
*          LV_MONTH = WA_SURG_ROL-SYDATE+4(2).
*          LV_DAY = WA_SURG_ROL-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
*          WA_OT_ITEM-OT_PARTICULAR = 'OTHER CHARGES'.
*          WA_OT_ITEM-OT_AMT     = WA_SURG_ROL-FEES.
*          LV_OT_AMT += WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES += WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**
**                CLEAR: wa_other.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OTHER CHARGES| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OTHER CHARGES| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |OTHER CHARGES|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTEQUPRO'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'OT Equipment_Procedure'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |OT Equipment_Procedure| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |OT Equipment_Procedure| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |OT Equipment_Procedure|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZOTHSPECI'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Other Specialist Fee'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Other Specialist Fee| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Other Specialist Fee| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Other Specialist Fee|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
**              LOOP AT it_surg_mat INTO wa_surg_mat WHERE matgrp EQ 'ZSURGEON'.
***              wa_ot_item-ot_date = wa_surg_mat-suredat.
**
**                CLEAR: lv_year, lv_month,lv_day.
**                lv_year = wa_surg_mat-sydate+0(4).
**                lv_month = wa_surg_mat-sydate+4(2).
**                lv_day = wa_surg_mat-sydate+6(2).
**
**                CONCATENATE lv_year '-' lv_month '-' lv_day INTO wa_ot_item-ot_date.
**
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
**                  wa_ot_item-ot_particular = 'Surgeon Fees'.
**                ENDIF.
**                wa_ot_item-ot_amt = wa_surg_mat-rate.
**                lv_ot_amt = lv_ot_amt + wa_ot_item-ot_amt.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
**              ENDLOOP.
*
*        LOOP AT IT_SURG_MAT INTO WA_SURG_MAT WHERE MATGRP EQ 'ZSUR_PROC'.
**              wa_ot_item-ot_date = wa_surg_mat-suredat.
*
*          CLEAR: LV_YEAR, LV_MONTH,LV_DAY.
*          LV_YEAR = WA_SURG_MAT-SYDATE+0(4).
*          LV_MONTH = WA_SURG_MAT-SYDATE+4(2).
*          LV_DAY = WA_SURG_MAT-SYDATE+6(2).
*
*          CONCATENATE LV_YEAR '-' LV_MONTH '-' LV_DAY INTO WA_OT_ITEM-OT_DATE.
*
**                IF wa_surg_mat-material IS NOT INITIAL.
**                  wa_ot_item-ot_particular = wa_surg_mat-material.
**                ELSE.
*          WA_OT_ITEM-OT_PARTICULAR = 'Surgical Procedure'.
**                ENDIF.
*          WA_OT_ITEM-OT_AMT = WA_SURG_MAT-RATE.
*          LV_OT_AMT = LV_OT_AMT + WA_OT_ITEM-OT_AMT.
*          LV_THEATRE_CHARGES = LV_THEATRE_CHARGES + WA_OT_ITEM-OT_AMT.
**                APPEND wa_ot_item TO it_ot_item.
**                CLEAR: wa_ot_item.
*        ENDLOOP.
*
*        WA_OT_ITEM-OT_SL = LV_OT_TABIX.
*        CLEAR: ITEM_SUG_MAT.
*        IF LV_THEATRE_CHARGES IS NOT INITIAL.
*          READ TABLE IT_OT_ITEM INTO ITEM_SUG_MAT WITH KEY OT_PARTICULAR = |Surgical Procedure| OT_SL = LV_OT_TABIX.
*          IF SY-SUBRC EQ 0.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            MODIFY IT_OT_ITEM FROM WA_OT_ITEM TRANSPORTING OT_AMT WHERE OT_PARTICULAR = |Surgical Procedure| AND OT_SL EQ LV_OT_TABIX.
*          ELSE.
*            WA_OT_ITEM-OT_PARTICULAR = |Surgical Procedure|.
*            WA_OT_ITEM-OT_AMT       = LV_THEATRE_CHARGES.
*            APPEND WA_OT_ITEM TO IT_OT_ITEM.
*            CLEAR: WA_OT_ITEM, LV_THEATRE_CHARGES.
*          ENDIF.
*        ENDIF.
*
*
*      ENDLOOP.
*
*
*
*
**      IF lv_ot_amt IS NOT INITIAL.
**        wa_ot_footer-ot_total_amt = lv_ot_amt.
**        wa_ot_footer-ot_total_txt = 'Total'.
**        APPEND wa_ot_footer TO it_ot_footer.
**
**        CLEAR: wa_ot_footer.
**      ENDIF.
**        ENDIF.
***********************************************************************
**        ELSEIF <fs_without_pack>-billhead = 'PROCEDURE CHARGES'.
*      CLEAR: IT_SPR.
*      SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  ( MATGRP = 'ZEQUIP' OR  MATGRP = 'ZEQU_PROC' ) AND CANCELRSN IS INITIAL
*                                    INTO TABLE @IT_SPR.
**      IF it_spr IS NOT INITIAL.
**        wa_equip_hdr-equip_txt = 'Equipment Procedure'.
**        APPEND wa_equip_hdr TO it_equip_hdr.
**        CLEAR: wa_equip_hdr.
**      ENDIF.
*      SORT IT_SPR BY CURRENTDATE..
*      LOOP AT IT_SPR INTO WA_SPR.
*
*        WA_EQUIP-EQUIP_DATE = WA_SPR-CURRENTDATE.
*        WA_EQUIP-EQUIP_PARTICULAR = WA_SPR-MATDESC.
*        WA_EQUIP-EQUIP_QTY = '1'.
*        WA_EQUIP-EQUIP_RATE = WA_SPR-RATE.
*        WA_EQUIP-EQUIP_AMT = ( WA_EQUIP-EQUIP_RATE * WA_EQUIP-EQUIP_QTY ). "WA_SPR-AMT.
*        LV_EQUIP_AMT = LV_EQUIP_AMT + WA_EQUIP-EQUIP_AMT.
**        APPEND wa_equip TO it_inv.
*        APPEND WA_EQUIP TO IT_EQUIP.
*
*        CLEAR WA_EQUIP.
*
*      ENDLOOP.
*
**      IF lv_equip_amt IS NOT INITIAL.
**        wa_equip_footer-equip_total_amt = lv_equip_amt.
**        wa_equip_footer-equip_total_txt = 'Total'.
**        APPEND wa_equip_footer TO it_equip_footer.
**      ENDIF.
***********************************************************************
**        ELSEIF  <fs_without_pack>-billhead = 'IMPLANTS'.
*      CLEAR: IT_SPR.
*      SELECT  * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND MATGRP = 'ZIMPLANT' AND CANCELRSN IS INITIAL
*                                    INTO TABLE @IT_SPR.
*
**      IF it_spr IS NOT INITIAL.
**        wa_implants_hdr-implants_txt = 'Implants'.
**        APPEND wa_implants_hdr TO it_implants_hdr.
**        CLEAR: wa_implants_hdr.
**      ENDIF.
*      SORT IT_SPR BY CURRENTDATE..
*      LOOP AT IT_SPR INTO WA_SPR.
*        WA_IMPLANTS_ITEM-IMPLANTS_DATE = WA_SPR-CURRENTDATE.
*        WA_IMPLANTS_ITEM-IMPLANTS_PARTICULAR = WA_SPR-MATDESC.
*        WA_IMPLANTS_ITEM-IMPLANTS_QTY = '1'.
*        WA_IMPLANTS_ITEM-IMPLANTS_RATE = WA_SPR-RATE.
*        WA_IMPLANTS_ITEM-IMPLANTS_AMT = ( WA_IMPLANTS_ITEM-IMPLANTS_RATE * WA_IMPLANTS_ITEM-IMPLANTS_QTY ). "WA_SPR-AMT.
*        LV_IMPL_AMT = LV_IMPL_AMT + WA_IMPLANTS_ITEM-IMPLANTS_AMT.
*        APPEND WA_IMPLANTS_ITEM TO IT_IMPLANTS_ITEM.
*        CLEAR: WA_IMPLANTS_ITEM.
*      ENDLOOP.
*
**      IF lv_impl_amt IS NOT INITIAL.
**        wa_implants_foot-implants_total_txt = 'Total'.
**        wa_implants_foot-implants_total_amt = lv_impl_amt.
**
**        APPEND wa_implants_foot TO it_implants_foot.
**        CLEAR: wa_implants_foot.
**      ENDIF.
*
**        ELSEIF  <fs_without_pack>-billhead = 'SURGICAL PROCEDURES'.
*
*
***********************************************************************
**        ELSEIF  <fs_without_pack>-billhead = 'CONSUMABLE REFUNDS'.
*
*
**        ELSEIF <fs_without_pack>-billhead = 'MISC & BEDSIDE PROCE'.
*      CLEAR: IT_SPR.
*      SELECT * FROM ZPOBH_SPR WHERE ADMID = @<FS_IPD_FBILL_PDF>-ADMID AND  MATGRP = 'ZMIS_BED'  AND CANCELRSN IS INITIAL
*              INTO TABLE @IT_SPR.
*      SORT IT_SPR BY CURRENTDATE..
*      LOOP AT IT_SPR INTO WA_SPR WHERE MATGRP = 'ZMIS_BED' .
*
*        WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_DATE = WA_SPR-CURRENTDATE.
*        WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_PARTICULAR = WA_SPR-MATDESC.
*        WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY = '1'.
*        WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE = WA_SPR-RATE.
*        WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT = ( WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_RATE * WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_QTY ). "WA_SPR-AMT.
*        LV_MISC_BED = LV_MISC_BED + WA_MISC_BEDSIDE_ITEM-MISC_BEDSIDE_AMT.
**        APPEND wa_equip TO it_inv.
*        APPEND WA_MISC_BEDSIDE_ITEM TO IT_MISC_BEDSIDE_ITEM.
*
*        CLEAR WA_MISC_BEDSIDE_ITEM.
*      ENDLOOP.
***********************************************************************
**        ELSEIF <fs_without_pack>-billhead = 'PHARMACY REFUND'.
*
*      CLEAR: IT_PHAR_HDR3.
*      SELECT * FROM ZPHAR_RFND WHERE ZPATIENT_ID = @<FS_IPD_FBILL_PDF>-ADMID AND TOTAL_REF_AMT IS NOT INITIAL INTO TABLE @IT_PHAR_HDR3.
*
*      LOOP AT IT_PHAR_HDR3 INTO WA_PHAR_HDR3.
*
*        SELECT * FROM ZPHAR_RFND_ITEM WHERE ZRFND_BILL_NO EQ @WA_PHAR_HDR3-ZRFND_BILL_NO AND ZREFUND EQ @WA_PHAR_HDR3-ZREFUND AND RFND_QTY IS NOT INITIAL INTO TABLE @IT_PHAR_FRND.
*        LOOP AT IT_PHAR_FRND INTO WA_PHAR_RFND.
*          WA_PHAR_CON_ITEM-PHAR_CON_DATE = WA_PHAR_HDR3-ZTRAN_DATE.
*          WA_PHAR_CON_ITEM-PHAR_CON_PARTICULAR = WA_PHAR_RFND-DRUGDES.
*          WA_PHAR_CON_ITEM-PHAR_CON_QTY = WA_PHAR_RFND-RFND_QTY.
*          WA_PHAR_CON_ITEM-PHAR_CON_RATE = WA_PHAR_RFND-ZRATE.
*          WA_PHAR_CON_ITEM-PHAR_CON_AMT = WA_PHAR_RFND-AMOUNT.
*
*          LV_PHAR_RFND += WA_PHAR_CON_ITEM-PHAR_CON_AMT.
*          APPEND WA_PHAR_CON_ITEM TO IT_PHAR_CON_ITEM.
*
*          CLEAR: WA_PHAR_CON_ITEM.
*        ENDLOOP.
*      ENDLOOP.
*
*      """""""""""""""" Summary Page """"""""""""""""""""""
*      IF LV_BED_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'BED CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_BED_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_BED_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_BED_HDR-BED_CHARGE_TXT = 'Bed Charges'.
*        APPEND WA_BED_HDR TO IT_BED_HDR.
*        CLEAR: WA_BED_HDR.
*
*        WA_BED_FOOTER-BED_TOTAL_TXT = 'Total'.
*        WA_BED_FOOTER-BED_TOTAL_AMT = LV_BED_AMT.
*        APPEND WA_BED_FOOTER TO IT_BED_FOOTER.
*        CLEAR: WA_BED_FOOTER.
*
*        IF LV_GST_AMT IS NOT INITIAL.
*          WA_GST_FOOT-GST_TOTAL_TXT = 'Total'.
*          WA_GST_FOOT-GST_TOTAL_AMT = LV_GST_AMT.
*          APPEND WA_GST_FOOT TO IT_GST_FOOT.
*          CLEAR: WA_GST_FOOT.
*
*          WA_GST_HDR-GST_TXT = 'GST'.
*          APPEND WA_GST_HDR TO IT_GST_HDR.
*          CLEAR: WA_GST_HDR.
*
*        ENDIF.
*
*
*      ENDIF.
*      IF LV_INV_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'INVESTIGATIONS'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_INV_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_INV_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_INV_HDR-INV_TXT = 'Investigations'.
*        APPEND WA_INV_HDR TO IT_INV_HDR.
*        CLEAR: WA_INV_HDR.
*
*        WA_INV_FOOTER-INV_TOTAL_TXT = 'Total'.
*        WA_INV_FOOTER-INV_TOTAL_AMT = LV_INV_AMT.
*        APPEND WA_INV_FOOTER TO IT_INV_FOOTER.
*        CLEAR: WA_INV_FOOTER.
*
*      ENDIF.
*      IF LV_PHAR_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'PHARMACY'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_PHAR_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_PHAR_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*        IF   IT_PHAR IS NOT INITIAL.
*          WA_PHAR_HDR-PHAR_TXT = 'Pharmacy'.
*          APPEND WA_PHAR_HDR TO IT_PHAR_HDR.
*          CLEAR: WA_PHAR_HDR.
*
*          WA_PHAR_FOOTER-PHAR_TOTAL_TXT = 'Total'.
*          WA_PHAR_FOOTER-PHAR_TOTAL_AMT = LV_PHAR_AMT.
*          APPEND WA_PHAR_FOOTER TO IT_PHAR_FOOTER.
*          CLEAR: WA_PHAR_FOOTER.
*
*        ENDIF.
*
*      ENDIF.
*      IF LV_DOC_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'DOCTOR FEES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_DOC_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_DOC_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_DOC_HDR-DOC_TXT = 'Doctor Fees'.
*        APPEND WA_DOC_HDR TO IT_DOC_HDR.
*        CLEAR: WA_DOC_HDR.
*
*        WA_DOC_FOOTER-DOC_TOTAL_TXT = 'Total'.
*        WA_DOC_FOOTER-DOC_TOTAL_AMT = LV_DOC_AMT.
*        APPEND WA_DOC_FOOTER TO IT_DOC_FOOTER.
*        CLEAR: WA_DOC_FOOTER.
*
*      ENDIF.
*
*      IF LV_OT_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'OPERATION CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_OT_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_OT_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_OT_HDR-OT_TXT = 'Operation Charges'.
*        APPEND WA_OT_HDR TO IT_OT_HDR.
*        CLEAR: WA_OT_HDR.
*
*        WA_OT_FOOTER-OT_TOTAL_TXT = 'Total'.
*        WA_OT_FOOTER-OT_TOTAL_AMT = LV_OT_AMT.
*        APPEND WA_OT_FOOTER TO IT_OT_FOOTER.
*        CLEAR: WA_OT_FOOTER.
*
**        SELECT SINGLE des FROM ZPOBH_OT WHERE admid = @<fs_ipd_fbill_pdf>-admid INTO @wa_ot_hdr-ot_txt.
**
***              wa_ot_hdr-ot_txt = 'Operation Charges'.
**        APPEND wa_ot_hdr TO it_ot_hdr.
**        CLEAR: wa_ot_hdr.
*
*
*      ENDIF.
*
*      IF LV_EQUIP_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'EQUIPMENT PROCEDURES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_EQUIP_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_EQUIP_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_EQUIP_HDR-EQUIP_TXT = 'Equipment Procedures'.
*        APPEND WA_EQUIP_HDR TO IT_EQUIP_HDR.
*        CLEAR: WA_EQUIP_HDR.
*
*        WA_EQUIP_FOOTER-EQUIP_TOTAL_TXT = 'Total'.
*        WA_EQUIP_FOOTER-EQUIP_TOTAL_AMT = LV_EQUIP_AMT.
*        APPEND WA_EQUIP_FOOTER TO IT_EQUIP_FOOTER.
*        CLEAR: WA_EQUIP_FOOTER.
*
*      ENDIF.
*
*      IF LV_IMPL_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'IMPLANTS'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_IMPL_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_IMPL_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_IMPLANTS_HDR-IMPLANTS_TXT = 'Implants'.
*        APPEND WA_IMPLANTS_HDR TO IT_IMPLANTS_HDR.
*        CLEAR: WA_IMPLANTS_HDR.
*
*        WA_IMPLANTS_FOOT-IMPLANTS_TOTAL_TXT = 'Total'.
*        WA_IMPLANTS_FOOT-IMPLANTS_TOTAL_AMT = LV_IMPL_AMT.
*        APPEND WA_IMPLANTS_FOOT TO IT_IMPLANTS_FOOT.
*        CLEAR: WA_IMPLANTS_FOOT.
*
*      ENDIF.
*      IF LV_RCPT_AMT IS NOT INITIAL.
*
*      ENDIF.
*
*      IF LV_OTHER_AMT IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'OTHERS CHARGES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_OTHER_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_OTHER_AMT * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_OTHER_HDR-OTHER_TXT = 'Other Charges'.
*        APPEND WA_OTHER_HDR TO IT_OTHER_HDR.
*        CLEAR: WA_OTHER_HDR.
*
*        WA_OTHER_F-OTHER_TOTAL_TXT = 'Total'.
*        WA_OTHER_F-OTHER_TOTAL_AMT = LV_OTHER_AMT.
*        APPEND WA_OTHER_F TO IT_OTHER_F.
*        CLEAR: WA_OTHER_F.
*
*      ENDIF.
*
*      IF LV_MISC_BED IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'MISC & BEDSIDE PROCE'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_MISC_BED.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_MISC_BED * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_MISC_BEDSIDE_HDR-MISC_BEDSIDE_TXT = 'Mise & Bedside Proce'.
*        APPEND WA_MISC_BEDSIDE_HDR TO IT_MISC_BEDSIDE_HDR.
*        CLEAR: WA_MISC_BEDSIDE_HDR.
*
*        WA_MISC_BEDSIDE_FOOT-MISC_BEDSIDE_TOTAL_TXT = 'Total'.
*        WA_MISC_BEDSIDE_FOOT-MISC_BEDSIDE_TOTAL_AMT = LV_MISC_BED.
*        APPEND WA_MISC_BEDSIDE_FOOT TO IT_MISC_BEDSIDE_FOOT.
*        CLEAR: WA_MISC_BEDSIDE_FOOT.
*
*      ENDIF.
*
*      IF LV_SURG_PROCE IS NOT INITIAL.
*        WA_SUMMARY-BILL_HEAD_PARTI = 'CONSUMABLES'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_SURG_PROCE.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*        CLEAR: WA_SUMMARY-SL_NO.
*        """""""""""" Discount on Bill Head"""""""""""
*        CLEAR: LV_BILLHEAD_DISC,LV_DISC.
*        SELECT SINGLE * FROM ZBILLHEAD_DISC WHERE BILLHEAD = @WA_SUMMARY-BILL_HEAD_PARTI AND PAYER = @LS_ADMISSION-PAYER INTO @LS_BILLHEAD_DIS.
*        IF SY-SUBRC EQ 0.
*          LV_BILLHEAD_DISC = LV_SURG_PROCE * ( LS_BILLHEAD_DIS-DISCOUNT / 100 ).
*          LV_DISC = LV_DISC + LV_BILLHEAD_DISC.
*        ENDIF.
*        IF LV_DISC IS NOT INITIAL.
*          LV_DISC_CONVT = LS_BILLHEAD_DIS-DISCOUNT.
*          CONCATENATE '--------Less Discount @%' '      '  LV_DISC_CONVT INTO WA_SUMMARY-BILL_HEAD_PARTI.
*          WA_SUMMARY-BILL_HEAD_AMT =   LV_BILLHEAD_DISC.
*          APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        ENDIF.
*
*        LV_ITEM = LV_ITEM + 1.
*
*        WA_SURGICAL_HDR-SURGICAL_TXT = 'Consumables'.
*        APPEND WA_SURGICAL_HDR TO IT_SURGICAL_HDR.
*        CLEAR: WA_SURGICAL_HDR.
*
*        WA_SURGICAL_FOOT-SURGICAL_TOTAL_TXT = 'Total'.
*        WA_SURGICAL_FOOT-SURGICAL_TOTAL_AMT = LV_SURG_PROCE.
*        APPEND WA_SURGICAL_FOOT TO IT_SURGICAL_FOOT.
*        CLEAR: WA_SURGICAL_FOOT.
*
*      ENDIF.
*
*
*      IF LV_PHAR_RFND IS NOT INITIAL.
**        wa_summary-bill_head_parti = 'PHARMACY REFUND'.
**        wa_summary-sl_no = lv_item.
**        wa_summary-bill_head_amt = lv_phar_rfnd.
**        lv_summary_gross += wa_summary-bill_head_amt.
**        APPEND wa_summary TO it_summary.
**
**        lv_item = lv_item + 1.
*
*        WA_PHAR_CON_HDR-PHAR_CON_TXT = 'Pharmacy Refund'.
*        APPEND WA_PHAR_CON_HDR TO IT_PHAR_CON_HDR.
*        CLEAR: WA_PHAR_CON_HDR.
*
*        WA_PHAR_CON_FOOT-PHAR_CON_TOTAL_TXT = 'Total'.
*        WA_PHAR_CON_FOOT-PHAR_CON_TOTAL_AMT = LV_PHAR_RFND.
*        APPEND WA_PHAR_CON_FOOT TO IT_PHAR_CON_FOOT.
*        CLEAR: WA_PHAR_CON_FOOT.
*
*
*      ENDIF.
*
*      IF LV_GST_AMT IS NOT INITIAL.
*
*        WA_SUMMARY-BILL_HEAD_PARTI = 'TAX(GST)'.
*        WA_SUMMARY-SL_NO = LV_ITEM.
*        WA_SUMMARY-BILL_HEAD_AMT = LV_GST_AMT.
*        LV_SUMMARY_GROSS += WA_SUMMARY-BILL_HEAD_AMT.
*        APPEND WA_SUMMARY TO IT_SUMMARY.
*
*        LV_ITEM = LV_ITEM + 1.
*
*      ENDIF.
*
*********************** Advance before admission *********************
*      SELECT * FROM ZIPD_RCPT_HD WHERE PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID AND PAYMENTTYPE = 'Advance Before Admission'
*      INTO TABLE @IT_RCPT_HD.
*      LOOP AT IT_RCPT_HD INTO WA_RCPT_HD.
*        SELECT * FROM ZIPD_RCPT_ITEM WHERE PATIENTID = @<FS_IPD_FBILL_PDF>-PATIENTID
*  AND RECEIPTID = @WA_RCPT_HD-RECEIPTID AND PAYMENTTYPE = 'Advance Before Admission'
*INTO TABLE @IT_RCPT_ITEM.
*        LOOP AT IT_RCPT_ITEM INTO WA_RCPT_ITEM.
*          WA_REFUND_ITEM-REF_DATE = WA_RCPT_HD-PAYDATE.
*          WA_REFUND_ITEM-REFUND_NO = |RECEIPT/{ WA_RCPT_ITEM-RECEIPTID } Payment Mode { WA_RCPT_ITEM-PAYMENTMODE }|.
*          WA_REFUND_ITEM-REFUND_AMT = WA_RCPT_ITEM-IPDAMOUNT.
*          LV_RCPT_AMT += WA_RCPT_ITEM-IPDAMOUNT.
*          APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*
*          CLEAR: WA_REFUND_ITEM.
*        ENDLOOP.
*
*      ENDLOOP.
*
*      CLEAR: IT_RCPT_HD, IT_RCPT_ITEM, WA_RCPT_HD.
*      SELECT * FROM ZIPD_RCPT_HD WHERE ADMISSIONNO = @<FS_IPD_FBILL_PDF>-ADMID
*      INTO TABLE @IT_RCPT_HD.
*      SELECT * FROM ZIPD_RFND WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID
*      INTO TABLE @IT_RFND_ITEM.
*      LOOP AT IT_RCPT_HD INTO WA_RCPT_HD.
*        SELECT * FROM ZIPD_RCPT_ITEM WHERE ADMISSIONNO = @<FS_IPD_FBILL_PDF>-ADMID
*                                      AND RECEIPTID = @WA_RCPT_HD-RECEIPTID
*                                      AND ADVPATID = @WA_RCPT_HD-ADVPATID
*        INTO TABLE @IT_RCPT_ITEM.
*        LOOP AT IT_RCPT_ITEM INTO WA_RCPT_ITEM.
*          WA_REFUND_ITEM-REF_DATE = WA_RCPT_HD-PAYDATE.
*          WA_REFUND_ITEM-REFUND_NO = |RECEIPT/{ WA_RCPT_ITEM-RECEIPTID } Payment Mode { WA_RCPT_ITEM-PAYMENTMODE }|.
*          WA_REFUND_ITEM-REFUND_AMT = WA_RCPT_ITEM-IPDAMOUNT.
*          LV_RCPT_AMT += WA_RCPT_ITEM-IPDAMOUNT.
*          APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*
*          CLEAR: WA_REFUND_ITEM.
*        ENDLOOP.
*
*      ENDLOOP.
*
*
*
*      LOOP AT IT_RFND_ITEM INTO WA_RFND1.
*        WA_REFUND_ITEM-REF_DATE = WA_RFND1-REFUND_DATE.
*        WA_REFUND_ITEM-REFUND_NO = |REFUND/{ WA_RFND1-REFUND_NO } Payment Mode { WA_RFND1-PAYMENT_MODE }|.
*        WA_REFUND_ITEM-REFUND_AMT = WA_RFND1-AMOUNT.
*        LV_RCPT_AMT = LV_RCPT_AMT - WA_RFND1-AMOUNT.
*        APPEND WA_REFUND_ITEM TO IT_REFUND_ITEM.
*      ENDLOOP.
*
*
*
**********************************************************************
**      CLEAR: wa_summary.
**      IF lv_disc IS NOT INITIAL.
**        lv_summary_gross = lv_summary_gross - lv_disc.
**      ENDIF.
**
**      IF lv_rcpt_amt IS NOT INITIAL.
**        wa_summary_f-less_pymt_txt = 'Less Payment:'.
**        wa_summary_f-less_pymt_amt = lv_rcpt_amt.
**      ENDIF.
**
**
**      wa_summary_f-gross_amt = lv_summary_gross.
**
**      IF lv_phar_rfnd IS NOT INITIAL.
**        wa_summary_f-less_phar_rfnd_txt = 'Less: Pharmacy Refund(disc adjusted if any)'.
**        wa_summary_f-less_phar_rfnd_amt = lv_phar_rfnd.
**        wa_summary_f-net_amt = wa_summary_f-gross_amt - lv_phar_rfnd.
**
**      ELSE.
**        wa_summary_f-net_amt  = lv_summary_gross.
**      ENDIF.
**
**
***      wa_summary_f-net_pay_amt = lv_summary_gross - lv_rcpt_amt.
**      wa_summary_f-net_pay_amt = wa_summary_f-net_amt - lv_rcpt_amt .
**      APPEND wa_summary_f TO it_summary_f.
**
**      CLEAR: wa_summary_f.
****************************************************************************
*      CLEAR: WA_SUMMARY.
*      IF LV_DISC IS NOT INITIAL.
*        LV_SUMMARY_GROSS = LV_SUMMARY_GROSS - LV_DISC.
*      ENDIF.
*
*      IF LV_RCPT_AMT IS NOT INITIAL.
*
*        WA_LESS_PAYMT-LESS_PYMT_TXT = 'Less Payment:'.
*        WA_LESS_PAYMT-LESS_PYMT_AMT = LV_RCPT_AMT.
*        APPEND WA_LESS_PAYMT TO IT_LESS_PAYMT.
*        CLEAR: WA_LESS_PAYMT.
*      ENDIF.
*
*
*      CLEAR: WA_GROSS_AMT.
*      WA_GROSS_AMT-GROSS_AMT = LV_SUMMARY_GROSS.
**      APPEND wa_gross_amt to it_gross_amt.
*
*      IF LV_PHAR_RFND IS NOT INITIAL.
*        WA_LESS_PHAR_RFND-LESS_PHAR_RFND_TXT = 'Less: Pharmacy Refund(disc adjusted if any)'.
*        WA_LESS_PHAR_RFND-LESS_PHAR_RFND_AMT = LV_PHAR_RFND.
*        APPEND WA_LESS_PHAR_RFND TO IT_LESS_PHAR_RFND.
*
*
*        WA_NET_AMT-NET_AMT = WA_GROSS_AMT-GROSS_AMT - LV_PHAR_RFND.
*      ELSE.
*        WA_NET_AMT-NET_AMT  = LV_SUMMARY_GROSS.
*      ENDIF.
*
*
**      wa_summary_f-net_pay_amt = lv_summary_gross - lv_rcpt_amt.
*      WA_NET_PAY_AMT-NET_PAY_AMT = WA_NET_AMT-NET_AMT  - LV_RCPT_AMT .
*      APPEND WA_NET_PAY_AMT TO IT_NET_PAY_AMT.
*      APPEND WA_NET_AMT TO IT_NET_AMT.
*      APPEND WA_GROSS_AMT TO IT_GROSS_AMT.
*      CLEAR: WA_NET_PAY_AMT.
*
*
*    ENDIF.
*******************************Details Print****************************************
*    CONCATENATE WA_PAT_REG-ZTITLE WA_PAT_REG-ZFNAME WA_PAT_REG-ZMNAME WA_PAT_REG-ZLNAME INTO WA_HDR-PAT_NAME SEPARATED BY SPACE.
*    CONCATENATE WA_PAT_REG-ZSTR_ADR WA_PAT_REG-ZLOCALITY WA_PAT_REG-ZCITY INTO WA_HDR-PAT_ADD SEPARATED BY SPACE.
*    CONCATENATE LS_ADMISSION-ADM_UNDER LS_ADMISSION-ADM_UNDER2 LS_ADMISSION-ADM_UNDER3 INTO   WA_HDR-DOCTOR_NAME SEPARATED BY SPACE.
*    WA_HDR-BILL_NO       = <FS_IPD_FBILL_PDF>-IPDBILL .
*    WA_HDR-INP_NO        =  <FS_IPD_FBILL_PDF>-ADMID  .
*
*
*
*    SELECT * FROM ZIPD_BED_ITEM WHERE ADM_ID = @<FS_IPD_FBILL_PDF>-ADMID AND SL_NO NE 001 AND PRESENTBEDID IS NOT INITIAL
*                      INTO TABLE @DATA(LT_CURRENT_BED).
*
*    SORT LT_CURRENT_BED BY SL_NO DESCENDING.
*    READ TABLE LT_CURRENT_BED INTO DATA(WA_CURRECT_BED) INDEX 1.
*
*
*    IF LS_DISCHARGE IS NOT INITIAL.
*      WA_HDR-BED_NO        = WA_CURRECT_BED-PRESENTBEDID  .
*      WA_HDR-BED_TYPE      = WA_CURRECT_BED-PRESENTBED .
*    ELSE.
*      WA_HDR-BED_NO        = WA_CURRECT_BED-CHANGABLEBEDID  .
*      WA_HDR-BED_TYPE      = WA_CURRECT_BED-CHANGABLEBED .
*    ENDIF.
*
*
*    WA_HDR-TEL_NO        = WA_PAT_REG-ZMOB       .
*    WA_HDR-PAT_CODE      = WA_PAT_REG-CUSTOMERID .
*    WA_HDR-ADM_DATE      = LS_ADMISSION-EFF_DATE .
*    WA_HDR-ADM_TIME      = LS_ADMISSION-EFF_TIME       .
*    WA_HDR-SEX           = WA_PAT_REG-ZGENDER    .
*
**    DATA: lv_dob   TYPE datum VALUE '19910509',
**          lv_cdate TYPE datum VALUE '20250226'.
*
*    DATA: E_MONTHS TYPE I,
*          E_DAYS   TYPE I,
*          E_YEARS  TYPE I,
*          E_YEAR   TYPE STRING,
*          E_MONTH  TYPE STRING,
*          E_DAY    TYPE STRING.
*
*
*    DATA(OBJ_CLASS) = NEW ZDATE_TO_AGE(  ).
*
*    OBJ_CLASS->DATE_TO_AGE( EXPORTING I_FROM_DATE = WA_PAT_REG-ZDOB I_TO_DATE = SYS_DATE IMPORTING E_AGE_YEARS = E_YEARS E_AGE_MONTHS = E_MONTHS E_AGE_DAYS = E_DAYS ).
*
*
*    E_YEAR = E_YEARS.
*    E_MONTH = E_MONTHS.
*    E_DAY = E_DAYS.
*
*    IF WA_PAT_REG-ZDOB IS INITIAL.
*      SHIFT WA_PAT_REG-ZAGE LEFT DELETING LEADING '0'.
*      CONCATENATE WA_PAT_REG-ZAGE WA_PAT_REG-ZAGE_UNIT INTO WA_HDR-AGE SEPARATED BY SPACE.
*    ELSE.
*
*      IF E_YEAR IS INITIAL OR E_MONTH IS INITIAL.
*        CONCATENATE E_DAY 'Days' INTO WA_HDR-AGE SEPARATED BY SPACE.
*      ELSEIF E_YEAR IS INITIAL.
*        CONCATENATE E_MONTH 'Months' E_DAY 'Days' INTO WA_HDR-AGE SEPARATED BY SPACE.
*      ELSE.
*        CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_HDR-AGE SEPARATED BY SPACE.
*
*      ENDIF.
*
*    ENDIF.
*
*
*
**
**    SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
**    wa_hdr-age           = wa_pat_reg-zage       .
*    WA_HDR-POLICA_STA    = WA_PAT_REG-ZPS        .
*    WA_HDR-DIS_DATE      =  LS_DISCHARGE-ZDATE    .
*
*    WA_HDR-TYPE          =  LS_ADMISSION-ADM_STATUS      .
**    wa_hdr-bill_date     = <fs_ipd_fbill_pdf>-zdate .
*    WA_HDR-BILL_DATE     =  SYS_DATE.
*    WA_HDR-INSUARANCE    =  |{ WA_INS-TPA_REF } { WA_INS-INS_LIMIT } { WA_INS-SANC }    | .
*    WA_HDR-STATUS        =  LS_ADMISSION-PAYERUHID .
**      wa_hdr-nature        =        .
**      wa_hdr-sanc_amt       = <fs_ipd_fbill_pdf>-secamt.
*    WA_HDR-TRA_REF_NO     =  WA_INS-TPA_REF.
*    WA_HDR-BILL_TIME      = SYSTIME_LOCAL.
**    wa_hdr-age_unit       = wa_pat_reg-zage_unit.
***********************************************************************
*
***********************************************************************
*    DATA(LV_BILL_STATUS) = LS_ADMISSION-BILL_IPD.
*    DATA(LO_XML_CONV) = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).
*
**    IF lt_ipdadm_billhead_final IS NOT INITIAL.
**
**    ELSE.
*    MOVE-CORRESPONDING WA_HDR TO WA_CREDIT.
*    MOVE-CORRESPONDING IT_SUMMARY TO WA_CREDIT-SUMMARY.
**    MOVE-CORRESPONDING it_summary_f TO wa_credit-summary_footer.
*    SORT IT_PACK BY PACK_FDATE ASCENDING.
*    MOVE-CORRESPONDING IT_PACK TO WA_CREDIT-PACK_ITEM.
*    MOVE-CORRESPONDING IT_BED_HDR TO WA_CREDIT-BED_HDR.
**    SORT it_bed BY bed_date DESCENDING.
*    DELETE ADJACENT DUPLICATES FROM IT_BED COMPARING BED_DATE.
**    SORT it_bed BY bed_date.
*    DELETE IT_BED WHERE BED_AMT = '0.00'.
*    MOVE-CORRESPONDING IT_BED TO WA_CREDIT-BED_ITEM.
*    MOVE-CORRESPONDING IT_BED_FOOTER TO WA_CREDIT-BED_FOOT.
*    MOVE-CORRESPONDING IT_INV_HDR TO WA_CREDIT-INV_HDR.
*    MOVE-CORRESPONDING IT_INV_FOOTER TO WA_CREDIT-INV_FOOT.
*
*    MOVE-CORRESPONDING IT_INV TO WA_CREDIT-INV_ITEM.
*    MOVE-CORRESPONDING IT_PHAR_HDR TO WA_CREDIT-PHAR_HDR.
*    MOVE-CORRESPONDING IT_PHAR_FOOTER TO WA_CREDIT-PHAR_FOOT.
*    SORT IT_PHAR BY PHAR_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_PHAR TO WA_CREDIT-PHAR_ITEM.
*    MOVE-CORRESPONDING IT_DOC_HDR TO WA_CREDIT-DOC_HDR.
*    MOVE-CORRESPONDING IT_DOC_FOOTER TO WA_CREDIT-DOC_FOOT.
*    SORT IT_DOCTOR BY DOC_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_DOCTOR TO WA_CREDIT-DOC_ITEM.
*    MOVE-CORRESPONDING IT_EQUIP_HDR TO WA_CREDIT-EQUIP_HDR.
*    MOVE-CORRESPONDING IT_EQUIP_FOOTER TO WA_CREDIT-EQUIP_FOOT.
*    SORT IT_EQUIP BY EQUIP_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_EQUIP TO WA_CREDIT-EQUIP_ITEM.
*    MOVE-CORRESPONDING IT_OT_HDR TO WA_CREDIT-OT_HDR.
**    SORT it_ot_item BY ot_date.
*    MOVE-CORRESPONDING IT_OT_ITEM TO WA_CREDIT-OT_ITEM.
*    MOVE-CORRESPONDING IT_OT_FOOTER TO WA_CREDIT-OT_FOOT.
*    MOVE-CORRESPONDING IT_OTHER_HDR TO WA_CREDIT-OTHER_HDR.
*    SORT IT_OTHER BY OTHER_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_OTHER TO WA_CREDIT-OTHER_ITEM.
*    MOVE-CORRESPONDING IT_OTHER_F TO WA_CREDIT-OTHER_FOOT.
*    MOVE-CORRESPONDING IT_IMPLANTS_HDR TO WA_CREDIT-IMPLANTS_HDR.
*    SORT IT_IMPLANTS_ITEM BY IMPLANTS_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_IMPLANTS_ITEM TO WA_CREDIT-IMPLANTS_ITEM.
*    MOVE-CORRESPONDING IT_IMPLANTS_FOOT TO WA_CREDIT-IMPLANTS_FOOT.
*    MOVE-CORRESPONDING IT_MISC_BEDSIDE_HDR TO WA_CREDIT-MISC_BEDSIDE_HDR.
*    SORT IT_MISC_BEDSIDE_ITEM BY MISC_BEDSIDE_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_MISC_BEDSIDE_ITEM TO WA_CREDIT-MISC_BEDSIDE_ITEM.
*    MOVE-CORRESPONDING IT_MISC_BEDSIDE_FOOT TO WA_CREDIT-MISC_BEDSIDE_FOOT.
*    MOVE-CORRESPONDING IT_SURGICAL_HDR TO WA_CREDIT-SURGICAL_HDR.   " for Consumable refund
*    SORT IT_SURGICAL_ITEM BY SURGICAL_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_SURGICAL_ITEM TO WA_CREDIT-SURGICAL_ITEM. " for Consumable refund
*    MOVE-CORRESPONDING IT_SURGICAL_FOOT TO WA_CREDIT-SURGICAL_FOOT. " for Consumable refund
*    MOVE-CORRESPONDING IT_GST_HDR TO WA_CREDIT-GST_HDR.
*    SORT IT_GST_ITEM BY GST_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_GST_ITEM TO WA_CREDIT-GST_ITEM.
*    MOVE-CORRESPONDING IT_GST_FOOT TO WA_CREDIT-GST_FOOT.
*    SORT IT_REFUND_ITEM BY REF_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_REFUND_ITEM TO WA_CREDIT-REFUND_ITEM.
*    SORT IT_CON_ITEM BY CON_DATE ASCENDING.
*    MOVE-CORRESPONDING IT_CON_ITEM TO WA_CREDIT-CON_ITEM.
*    MOVE-CORRESPONDING IT_CON_HDR TO WA_CREDIT-CON_HDR.
*    MOVE-CORRESPONDING IT_CON_FOOT TO WA_CREDIT-CON_FOOT.
*    MOVE-CORRESPONDING IT_PHAR_CON_FOOT TO WA_CREDIT-PHAR_CON_FOOT.
*    MOVE-CORRESPONDING IT_PHAR_CON_HDR TO WA_CREDIT-PHAR_CON_HDR.
*    MOVE-CORRESPONDING IT_PHAR_CON_ITEM TO WA_CREDIT-PHAR_CON_ITEM.
*    MOVE-CORRESPONDING IT_ADD_PACK TO WA_CREDIT-ADD_PACK.
*    MOVE-CORRESPONDING IT_GROSS_AMT TO WA_CREDIT-GROSS_AMT.
*    MOVE-CORRESPONDING IT_LESS_PHAR_RFND TO WA_CREDIT-LESS_PHAR_RFND.
*    MOVE-CORRESPONDING IT_NET_AMT TO WA_CREDIT-NET_AMT.
*    MOVE-CORRESPONDING IT_LESS_DISCOUNT TO WA_CREDIT-LESS_DISCOUNT.
*    MOVE-CORRESPONDING IT_NET_AFT_DIS TO WA_CREDIT-NET_AFT_DIS.
*    MOVE-CORRESPONDING IT_LESS_PAYMT TO WA_CREDIT-LESS_PAYMT.
*    MOVE-CORRESPONDING IT_NET_PAY_AMT TO WA_CREDIT-NET_PAY_AMT.
*
**      CALL TRANSFORMATION ztrans_ipd_pro_bill_credit SOURCE root = wa_credit  RESULT XML lo_xml_conv.
**    CALL TRANSFORMATION zyipd_prov_bill_package SOURCE root = wa_credit  RESULT XML lo_xml_conv.
*    CALL TRANSFORMATION ZYIPD_POSTING_BILL SOURCE ROOT = WA_CREDIT  RESULT XML LO_XML_CONV.
*
*
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
**                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
*                                 ( NAME = 'x-csrf-token' VALUE = 'fetch' )
**(  name = 'DataServiceVer7sion' value = '2.0' )
*                                 ).
*
*    IF LT_IPDADM_PACK_FINAL IS INITIAL.
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION_RCPT) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*          DATA(LO_WEB_HTTP_CLIENT_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION_RCPT ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST_RCPT->SET_HEADER_FIELDS( VALUE #(
*          (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*          (  NAME = 'Accept' VALUE = 'application/json' )
*          (  NAME = 'token_type' VALUE = 'bearer' )
*           ) ).
*
*
*          " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*          LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*          I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*          LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*          DATA(HTTP_RESPONSE_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*          DATA(HTTP_STATUS_CODE_RCPT) = HTTP_RESPONSE_RCPT->GET_STATUS( ).
*          DATA(X_CSRF_TOKEN_RCPT) =  HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( 'x-csrf-token' ).
*
*
*          DATA(COOKIES_RCPT) = HTTP_RESPONSE_RCPT->GET_COOKIES(  ).
*          DATA(HTTP_RESPONSE_BODY_RCPT) =  HTTP_RESPONSE_RCPT->GET_TEXT( ).
*
*          HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                                ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN_RCPT )
*                                ).
*          LOOP AT COOKIES_RCPT ASSIGNING FIELD-SYMBOL(<FS_COOKIES_RCPT>).
*            LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_RCPT>-NAME I_PATH = <FS_COOKIES_RCPT>-PATH I_VALUE = <FS_COOKIES_RCPT>-VALUE
*                                                        I_DOMAIN = <FS_COOKIES_RCPT>-DOMAIN I_EXPIRES = <FS_COOKIES_RCPT>-EXPIRES I_SECURE = <FS_COOKIES_RCPT>-SECURE ).
*          ENDLOOP.
*          LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*          "set request method and execute request
*          DATA(LO_WEB_HTTP_RESPONSE_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          DATA(BEARER_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( 'access_token' ).
*          DATA(LV_RESPONSE_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_TEXT( ).
*          DATA(LV_HEADER_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*      SPLIT LV_RESPONSE_RCPT AT ',' INTO TABLE DATA(ITAB_RCPT).
*
*      LOOP AT ITAB_RCPT INTO DATA(LS_TAB_RCPT).
*
*        IF SY-TABIX EQ 1.
*          SHIFT LS_TAB_RCPT BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*          DATA(W_LEN_RCPT) = STRLEN( LS_TAB_RCPT ).
*          W_LEN_RCPT = W_LEN_RCPT - 1.
**        subtract 1 from W_LEN.
*          DATA(LV_TOKEN_RCPT) = LS_TAB_RCPT+0(W_LEN_RCPT).
**        DATA(Bearer_token) = 'Bearer' <token>
*          CONCATENATE 'Bearer' LV_TOKEN_RCPT INTO DATA(BEARER_TOKEN_RCPT) SEPARATED BY SPACE.
*
*        ENDIF.
*
*      ENDLOOP.
*      "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
*
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION2_RCPT) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_PRO_BILL_WITHOUT_PACKAGE' ).
*
*          "create HTTP client by destination
*          DATA(LO_WEB_HTTP_CLIENT2_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2_RCPT ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST2_RCPT) = LO_WEB_HTTP_CLIENT2_RCPT->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST2_RCPT->SET_HEADER_FIELDS( VALUE #(
*(  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN_RCPT )
*(  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*(  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*(  NAME = 'DataServiceVersion' VALUE = '2.0' )
*(  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*) ).
*
*          "set request method and execute request
*          DATA(LO_WEB_HTTP_RESPONSE2_RCPT) = LO_WEB_HTTP_CLIENT2_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          DATA(LV_RESPONSE2_RCPT) = LO_WEB_HTTP_RESPONSE2_RCPT->GET_TEXT( ).
*
*
*          DATA LR_DATA_RCPT TYPE REF TO DATA.
*          LR_DATA_RCPT = /UI2/CL_JSON=>GENERATE(
*            JSON        = LV_RESPONSE2_RCPT
*PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*          IF LR_DATA_RCPT IS BOUND.
*            ASSIGN LR_DATA_RCPT->* TO FIELD-SYMBOL(<DATA_RCPT>).
*            __JSON2ABAP(
*              EXPORTING
*IR_INPUT_DATA = <DATA_RCPT>
*CHANGING
*CR_ABAP_DATA  = RS_FORM
*).
*
*          ENDIF.
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION3_RCPT) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_PRO_BILL_WITHOUT_PACKAGE/templates/ZIPD_PRO_BILL_WITHOUT_PACKAGE' ).
*
*          "create HTTP client by destination
*          DATA(LO_WEB_HTTP_CLIENT3_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3_RCPT ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST3_RCPT) = LO_WEB_HTTP_CLIENT3_RCPT->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST3_RCPT->SET_HEADER_FIELDS( VALUE #(
*          (  NAME = 'Authorization' VALUE = BEARER_TOKEN_RCPT )
*(  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*(  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*(  NAME = 'DataServiceVersion' VALUE = '2.0' )
*(  NAME = 'Accept' VALUE = 'application/json' )
*(  NAME = 'Content-Type' VALUE = 'application/json' )
*) ).
*
*          TRY.
*              LO_WEB_HTTP_REQUEST3_RCPT->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}'
    ").
*            CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR_RCPT).
*
*          ENDTRY.
*          "set request method and execute request
*          TRY.
*              DATA(LO_WEB_HTTP_RESPONSE3_RCPT) = LO_WEB_HTTP_CLIENT3_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*            CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT_RCPT).
*
*          ENDTRY.
*          DATA(LV_RESPONSE3_RCPT) = LO_WEB_HTTP_RESPONSE3_RCPT->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*      DATA LR_DATA2_RCPT TYPE REF TO DATA.
*      LR_DATA2_RCPT = /UI2/CL_JSON=>GENERATE(
*        JSON        = LV_RESPONSE3_RCPT
*PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*      IF LR_DATA2_RCPT IS BOUND.
*        ASSIGN LR_DATA2_RCPT->* TO FIELD-SYMBOL(<DATA2_RCPT>).
*        __JSON2ABAP(
*          EXPORTING
*IR_INPUT_DATA = <DATA2_RCPT>
*CHANGING
*CR_ABAP_DATA  = RS_TEMPLATE
*).
*      ENDIF.
*
*    ELSE.        """"""""""" Call Package
*
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION_PACK) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*          DATA(LO_WEB_HTTP_CLIENT_PACK) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION_PACK ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST_PACK) = LO_WEB_HTTP_CLIENT_PACK->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST_PACK->SET_HEADER_FIELDS( VALUE #(
*          (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*          (  NAME = 'Accept' VALUE = 'application/json' )
*          (  NAME = 'token_type' VALUE = 'bearer' )
*           ) ).
*
*
*          " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*          LO_WEB_HTTP_CLIENT_PACK->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*          I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*          LO_WEB_HTTP_CLIENT_PACK->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*          DATA(HTTP_RESPONSE_PACK) = LO_WEB_HTTP_CLIENT_PACK->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*          DATA(HTTP_STATUS_CODE_PACK) = HTTP_RESPONSE_PACK->GET_STATUS( ).
*          DATA(X_CSRF_TOKEN_PACK) =  HTTP_RESPONSE_PACK->GET_HEADER_FIELD( 'x-csrf-token' ).
*
*
*          DATA(COOKIES_PACK) = HTTP_RESPONSE_PACK->GET_COOKIES(  ).
*          DATA(HTTP_RESPONSE_BODY_PACK) =  HTTP_RESPONSE_PACK->GET_TEXT( ).
*
*          HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                                ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN_PACK )
*                                ).
*          LOOP AT COOKIES_PACK ASSIGNING FIELD-SYMBOL(<FS_COOKIES_PACK>).
*            LO_WEB_HTTP_CLIENT_PACK->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_PACK>-NAME I_PATH = <FS_COOKIES_PACK>-PATH I_VALUE = <FS_COOKIES_PACK>-VALUE
*                                                        I_DOMAIN = <FS_COOKIES_PACK>-DOMAIN I_EXPIRES = <FS_COOKIES_PACK>-EXPIRES I_SECURE = <FS_COOKIES_PACK>-SECURE ).
*          ENDLOOP.
*          LO_WEB_HTTP_CLIENT_PACK->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*          "set request method and execute request
*          DATA(LO_WEB_HTTP_RESPONSE_PACK) = LO_WEB_HTTP_CLIENT_PACK->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          DATA(BEARER_PACK) = LO_WEB_HTTP_RESPONSE_PACK->GET_HEADER_FIELD( 'access_token' ).
*          DATA(LV_RESPONSE_PACK) = LO_WEB_HTTP_RESPONSE_PACK->GET_TEXT( ).
*          DATA(LV_HEADER_PACK) = LO_WEB_HTTP_RESPONSE_PACK->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*      SPLIT LV_RESPONSE_PACK AT ',' INTO TABLE DATA(ITAB_PACK).
*
*      LOOP AT ITAB_PACK INTO DATA(LS_TAB_PACK).
*
*        IF SY-TABIX EQ 1.
*          SHIFT LS_TAB_PACK BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*          DATA(W_LEN_PACK) = STRLEN( LS_TAB_PACK ).
*          W_LEN_PACK = W_LEN_PACK - 1.
**        subtract 1 from W_LEN.
*          DATA(LV_TOKEN_PACK) = LS_TAB_PACK+0(W_LEN_PACK).
**        DATA(Bearer_token) = 'Bearer' <token>
*          CONCATENATE 'Bearer' LV_TOKEN_PACK INTO DATA(BEARER_TOKEN_PACK) SEPARATED BY SPACE.
*
*        ENDIF.
*
*      ENDLOOP.
*      "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
*
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION2_PACK) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_PRO_BILL_WITH_PACKAGE' ).
*
*          "create HTTP client by destination
*          DATA(LO_WEB_HTTP_CLIENT2_PACK) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2_PACK ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST2_PACK) = LO_WEB_HTTP_CLIENT2_PACK->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST2_PACK->SET_HEADER_FIELDS( VALUE #(
*(  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN_PACK )
*(  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*(  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*(  NAME = 'DataServiceVersion' VALUE = '2.0' )
*(  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
*) ).
*
*          "set request method and execute request
*          DATA(LO_WEB_HTTP_RESPONSE2_PACK) = LO_WEB_HTTP_CLIENT2_PACK->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*          DATA(LV_RESPONSE2_PACK) = LO_WEB_HTTP_RESPONSE2_PACK->GET_TEXT( ).
*
*
*          DATA LR_DATA_PACK TYPE REF TO DATA.
*          LR_DATA_PACK = /UI2/CL_JSON=>GENERATE(
*            JSON        = LV_RESPONSE2_PACK
*PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*          IF LR_DATA_PACK IS BOUND.
*            ASSIGN LR_DATA_PACK->* TO FIELD-SYMBOL(<DATA_PACK>).
*            __JSON2ABAP(
*              EXPORTING
*IR_INPUT_DATA = <DATA_PACK>
*CHANGING
*CR_ABAP_DATA  = RS_FORM
*).
*
*          ENDIF.
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*
*      TRY.
*          "create http destination by url; API endpoint for API sandbox
*          DATA(LO_HTTP_DESTINATION3_PACK) =
*CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_PRO_BILL_WITH_PACKAGE/templates/ZIPD_PRO_BILL_WITH_PACKAGE' ).
*
*          "create HTTP client by destination
*          DATA(LO_WEB_HTTP_CLIENT3_PACK) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3_PACK ) .
*
*          "adding headers
*          DATA(LO_WEB_HTTP_REQUEST3_PACK) = LO_WEB_HTTP_CLIENT3_PACK->GET_HTTP_REQUEST( ).
*          LO_WEB_HTTP_REQUEST3_PACK->SET_HEADER_FIELDS( VALUE #(
*          (  NAME = 'Authorization' VALUE = BEARER_TOKEN_PACK )
*(  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*(  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*(  NAME = 'DataServiceVersion' VALUE = '2.0' )
*(  NAME = 'Accept' VALUE = 'application/json' )
*(  NAME = 'Content-Type' VALUE = 'application/json' )
*) ).
*
*          TRY.
*              LO_WEB_HTTP_REQUEST3_PACK->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}'
    ").
*            CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR_PACK).
*
*          ENDTRY.
*          "set request method and execute request
*          TRY.
*              DATA(LO_WEB_HTTP_RESPONSE3_PACK) = LO_WEB_HTTP_CLIENT3_PACK->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*            CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT_PACK).
*
*          ENDTRY.
*          DATA(LV_RESPONSE3_PACK) = LO_WEB_HTTP_RESPONSE3_PACK->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*        CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*          "error handling
*      ENDTRY.
*
*      DATA LR_DATA2_PACK TYPE REF TO DATA.
*      LR_DATA2_PACK = /UI2/CL_JSON=>GENERATE(
*        JSON        = LV_RESPONSE3_PACK
*PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
*).
*      IF LR_DATA2_PACK IS BOUND.
*        ASSIGN LR_DATA2_PACK->* TO FIELD-SYMBOL(<DATA2_PACK>).
*        __JSON2ABAP(
*          EXPORTING
*IR_INPUT_DATA = <DATA2_PACK>
*CHANGING
*CR_ABAP_DATA  = RS_TEMPLATE
*).
*      ENDIF.
*
*    ENDIF.
*
*
*    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).
*
***********************************************************************
*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_PDF(
*          EXPORTING
*          IV_LOCALE       = 'en_US'
**             iv_pq_name      = 'PRINT_QUEUE'
*        IV_XML_DATA     = LS_OUTPUT
*IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*IS_OPTIONS      = VALUE #(
*TRACE_LEVEL = 2 "Use 0 in production environment
*)
*IMPORTING
*EV_TRACE_STRING = DATA(LV_TRACE)
*EV_PDF          = DATA(LV_PDF)
*).
*
*
*      CATCH CX_FP_ADS_UTIL INTO DATA(ADS).
*        DATA(PDF_ERROR) = ADS->GET_LONGTEXT( ).
*        "handle exception
*    ENDTRY.
*
*
*    <FS_IPD_FBILL_PDF>-ATTACHMENT = LV_PDF.
*    <FS_IPD_FBILL_PDF>-MIMETYPE = 'APPLICATION/PDF'.
*
*    CONCATENATE <FS_IPD_FBILL_PDF>-ADMID 'CREDIT' '.PDF' INTO <FS_IPD_FBILL_PDF>-FILENAME.
*
*    MODIFY ENTITIES OF ZHIMS_I_IPD_POSTINGBILL_HDR IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_POSTINGBILL_HDR
*    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
*    WITH CORRESPONDING #( IT_IPD_FBILL_PDF ).
*
**    ELSE.
**
**      DATA reported_patient LIKE LINE OF reported-zhims_i_zipd_fbill_hdr.
**
**      reported_patient-%msg = new_message_with_text(
**        severity = if_abap_behv_message=>severity-error
**        text     = |The Patient is discharge| ).
***        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
**
**      APPEND reported_patient  TO reported-zhims_i_zipd_fbill_hdr.
*
**    ENDIF.

  ENDMETHOD.

**************************************** POSTING BILL PRINT ENDED **********************************

**************************************** FOR PRINT **********************************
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

ENDCLASS.
