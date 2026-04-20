CLASS LSC_ZHIMS_I_IPD_DISCH_SUMM DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

    METHODS SAVE_MODIFIED REDEFINITION.

************************* Start (Definition): For Log Mechanism | Discharge Summary | Pritam Chattopadhyay ************************
  PRIVATE SECTION.

    "-------------------------------------------------------------------
    " Number range object and interval
    "-------------------------------------------------------------------
    CONSTANTS: C_OBJECT   TYPE C LENGTH 10 VALUE 'ZNR_DISSUM',
               C_INTERVAL TYPE C LENGTH 2  VALUE '01'.

    "-------------------------------------------------------------------
    " Table name constants (with alias comments)
    "-------------------------------------------------------------------
    CONSTANTS:
      C_HEADER_TABLE TYPE STRING VALUE 'ZIPD_DISCHA_SUMM',    "Header
      C_ITEM_TABLE_1 TYPE STRING VALUE 'ZIPD_DISCH_MED',      "ITM1 - Medicine
      C_ITEM_TABLE_2 TYPE STRING VALUE 'ZIPD_MNG_ICU',        "ITM2 - ICU
      C_ITEM_TABLE_3 TYPE STRING VALUE 'ZIPD_REF_DOC',        "ITM3 - Referred Doctor
      C_ITEM_TABLE_4 TYPE STRING VALUE 'ZADM_UND_DOC',        "ITM4 - Admission Under Doc
      C_ITEM_TABLE_5 TYPE STRING VALUE 'ZIPD_DIS_AFTMED'.     "ITM5 - Medication at Discharge

    "-------------------------------------------------------------------
    " Types for change tracking
    "-------------------------------------------------------------------
    TYPES: BEGIN OF TY_FIELD_CHANGE,
             FIELD_NAME TYPE STRING,
             OLD_VALUE  TYPE STRING,
             NEW_VALUE  TYPE STRING,
           END OF TY_FIELD_CHANGE,
           TT_FIELD_CHANGES TYPE STANDARD TABLE OF TY_FIELD_CHANGE WITH NON-UNIQUE DEFAULT KEY.

    TYPES:
      TT_DSUMM_HEADER_LOG TYPE TABLE OF ZDISCH_SUMM_LOG  WITH NON-UNIQUE DEFAULT KEY,
      TT_DSUMM_ITEM_LOG   TYPE TABLE OF ZDISCH_ITEM_LOG  WITH NON-UNIQUE DEFAULT KEY,
      TT_DSUMM_FIELD_LOG  TYPE TABLE OF ZDISCH_FIELD_LOG WITH NON-UNIQUE DEFAULT KEY.

    METHODS: GET_NEXT_LOG_ID RETURNING VALUE(RV_LOG_ID) TYPE STRING RAISING CX_NUMBER_RANGES.
    METHODS: GET_SESSION_ID RETURNING VALUE(RV_SESSION_ID) TYPE STRING.

    METHODS: COMPARE_HEADER_RECORDS
      IMPORTING IR_OLD_HDR        TYPE REF TO DATA
                IR_NEW_HDR        TYPE REF TO DATA
      RETURNING VALUE(RT_CHANGES) TYPE TT_FIELD_CHANGES.

    METHODS: CREATE_HEADER_LOG_ENTRY
      IMPORTING IV_PATIENT_ID   TYPE STRING
                IV_ADM_ID       TYPE STRING
                IV_DISCHARGE_ID TYPE STRING
                IV_OPERATION    TYPE STRING
                IV_SESSION_ID   TYPE STRING
                IR_DATA         TYPE REF TO DATA
                IV_CHANGE_COUNT TYPE I DEFAULT 0
      RETURNING VALUE(RS_LOG)   TYPE ZDISCH_SUMM_LOG.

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
      RETURNING VALUE(RT_FIELD_LOGS) TYPE TT_DSUMM_FIELD_LOG.

    METHODS: HDR_FIELD_CHANGES_CREATE
      IMPORTING IS_CREATE  TYPE ZIPD_DISCHA_SUMM
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: HDR_FIELD_CHANGES_DELETE
      IMPORTING IS_DELETE  TYPE ZIPD_DISCHA_SUMM
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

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
      RETURNING VALUE(RS_LOG)   TYPE ZDISCH_ITEM_LOG.

    METHODS: ITM1_FIELD_CHANGES_CREATE "zipd_disch_med
      IMPORTING IS_CREATE  TYPE ZIPD_DISCH_MED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM1_FIELD_CHANGES_DELETE "zipd_disch_med
      IMPORTING IS_DELETE  TYPE ZIPD_DISCH_MED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM2_FIELD_CHANGES_CREATE "zipd_mng_icu
      IMPORTING IS_CREATE  TYPE ZIPD_MNG_ICU
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM2_FIELD_CHANGES_DELETE "zipd_mng_icu
      IMPORTING IS_DELETE  TYPE ZIPD_MNG_ICU
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM3_FIELD_CHANGES_CREATE "zipd_ref_doc
      IMPORTING IS_CREATE  TYPE ZIPD_REF_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM3_FIELD_CHANGES_DELETE "zipd_ref_doc
      IMPORTING IS_DELETE  TYPE ZIPD_REF_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM4_FIELD_CHANGES_CREATE "zadm_und_doc
      IMPORTING IS_CREATE  TYPE ZADM_UND_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM4_FIELD_CHANGES_DELETE "zadm_und_doc
      IMPORTING IS_DELETE  TYPE ZADM_UND_DOC
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM5_FIELD_CHANGES_CREATE "zipd_dis_aftmed
      IMPORTING IS_CREATE  TYPE ZIPD_DIS_AFTMED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

    METHODS: ITM5_FIELD_CHANGES_DELETE "zipd_dis_aftmed
      IMPORTING IS_DELETE  TYPE ZIPD_DIS_AFTMED
      CHANGING  CT_CHANGES TYPE TT_FIELD_CHANGES.

************************* End (Definition): For Log Mechanism | Discharge Summary | Pritam Chattopadhyay ************************

ENDCLASS.

CLASS LSC_ZHIMS_I_IPD_DISCH_SUMM IMPLEMENTATION.

  METHOD SAVE_MODIFIED.

*************************** Start (Implementation): For Log Mechanism | Discharge Summary | Pritam Chattopadhyay ************************

    DATA: LT_HEADER_DATA   TYPE STANDARD TABLE OF ZIPD_DISCHA_SUMM,
          LT_HEADER_LOG    TYPE TT_DSUMM_HEADER_LOG,
          LS_HEADER_LOG    TYPE LINE OF TT_DSUMM_HEADER_LOG,
          LT_ITEM_LOG      TYPE TT_DSUMM_ITEM_LOG,
          LS_ITEM_LOG      TYPE LINE OF TT_DSUMM_ITEM_LOG,
          LT_FIELD_LOG     TYPE TT_DSUMM_FIELD_LOG,
          LS_FIELD_LOG     TYPE LINE OF TT_DSUMM_FIELD_LOG,
          LV_TIMESTAMP     TYPE TZNTSTMPS,
          LV_SESSION_ID    TYPE STRING,
          LV_LOG_ID        TYPE STRING,
          LT_FIELD_CHANGES TYPE TT_FIELD_CHANGES.

    DATA:  LS_ITM1_LOG TYPE ZDISCH_ITEM_LOG.

    " For original/current record handling
    DATA: LT_CURRENT_HEADER  TYPE STANDARD TABLE OF ZIPD_DISCHA_SUMM,
          LT_ORIGINAL_HEADER TYPE STANDARD TABLE OF ZIPD_DISCHA_SUMM,
          LT_DELETE_HEADER   TYPE STANDARD TABLE OF ZIPD_DISCHA_SUMM.

    " ITM1 (Medicine table)
    DATA:
      LT_ITEM1_DATA_CREATE   TYPE STANDARD TABLE OF ZIPD_DISCH_MED,
      LT_ITEM1_DATA_UPDATE   TYPE STANDARD TABLE OF ZIPD_DISCH_MED,
      LT_ITEM1_DATA_DELETE   TYPE STANDARD TABLE OF ZIPD_DISCH_MED,
      LT_ORIGINAL_ITEM1_DATA TYPE STANDARD TABLE OF ZIPD_DISCH_MED.

    " ITM2 (Manage ICU table)
    DATA:
      LT_ITEM2_DATA_CREATE   TYPE STANDARD TABLE OF ZIPD_MNG_ICU,
      LT_ITEM2_DATA_UPDATE   TYPE STANDARD TABLE OF ZIPD_MNG_ICU,
      LT_ITEM2_DATA_DELETE   TYPE STANDARD TABLE OF ZIPD_MNG_ICU,
      LT_ORIGINAL_ITEM2_DATA TYPE STANDARD TABLE OF ZIPD_MNG_ICU.

    " ITM3 (Referred Doctor table)
    DATA:
      LT_ITEM3_DATA_CREATE   TYPE STANDARD TABLE OF ZIPD_REF_DOC,
      LT_ITEM3_DATA_UPDATE   TYPE STANDARD TABLE OF ZIPD_REF_DOC,
      LT_ITEM3_DATA_DELETE   TYPE STANDARD TABLE OF ZIPD_REF_DOC,
      LT_ORIGINAL_ITEM3_DATA TYPE STANDARD TABLE OF ZIPD_REF_DOC.

    " ITM4 (Admission Under Doctor table)
    DATA:
      LT_ITEM4_DATA_CREATE   TYPE STANDARD TABLE OF ZADM_UND_DOC,
      LT_ITEM4_DATA_UPDATE   TYPE STANDARD TABLE OF ZADM_UND_DOC,
      LT_ITEM4_DATA_DELETE   TYPE STANDARD TABLE OF ZADM_UND_DOC,
      LT_ORIGINAL_ITEM4_DATA TYPE STANDARD TABLE OF ZADM_UND_DOC.

    " ITM5 (Medication at Discharge table)
    DATA:
      LT_ITEM5_DATA_CREATE   TYPE STANDARD TABLE OF ZIPD_DIS_AFTMED,
      LT_ITEM5_DATA_UPDATE   TYPE STANDARD TABLE OF ZIPD_DIS_AFTMED,
      LT_ITEM5_DATA_DELETE   TYPE STANDARD TABLE OF ZIPD_DIS_AFTMED,
      LT_ORIGINAL_ITEM5_DATA TYPE STANDARD TABLE OF ZIPD_DIS_AFTMED.

    DATA: LT_CURRENT_FIELD_LOGS TYPE TT_DSUMM_FIELD_LOG.


    GET TIME STAMP FIELD LV_TIMESTAMP.
    LV_SESSION_ID = ME->GET_SESSION_ID( ).

    "===================================================================
    " HEADER CREATE
    "===================================================================
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      LT_HEADER_DATA = CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM
        MAPPING
          PATIENT_ID    = PATIENT_ID
          ADM_ID        = ADM_ID
          DISCHARGE_ID  = DISCHARGE_ID
          ZPATIENTNAME  = ZPATIENTNAME
          DDATE         = DDATE
          DTIME         = DTIME
          PCSS          = PCSS
          DIAG          = DIAG
          CLINICAL_SMRY = CLINICAL_SMRY
          COND_PAT      = COND_PAT
          REST          = REST
          DIET          = DIET
          FLUID_INTAKE  = FLUID_INTAKE
          OTHER_AVC     = OTHER_AVC
          REVIEW        = REVIEW
          ATTACH        = ATTACH
          SUGG_PLAN     = SUGG_PLAN
          OT_NOTE       = OT_NOTE
          REAOFADM      = REAOFADM
          PROCE         = PROCE
          THERAPE       = THERAPE
          ANGIO         = ANGIO
          MED_PAT_COPD  = MED_PAT_COPD
          CARD_SURG     = CARD_SURG
          ORTHO         = ORTHO
          SURG_APPEND   = SURG_APPEND
          APPVD         = APPVD
          ATTACHMENT    = ATTACHMENT
          MIMETYPE      = MIMETYPE
          FILENAME      = FILENAME
          ZCREATEDBY    = ZCREATEDBY
          ZCREATEDAT    = ZCREATEDAT
          ZCHNGDBY      = ZCHNGDBY
          ZLCLLASTCHANGED = ZLCLLASTCHANGED
          ZLASTCHANGED    = ZLASTCHANGED
      ).

      LOOP AT LT_HEADER_DATA INTO DATA(LS_HEADER_DATA).
        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID   = |{ LS_HEADER_DATA-PATIENT_ID }|
              IV_ADM_ID       = |{ LS_HEADER_DATA-ADM_ID }|
              IV_DISCHARGE_ID = |{ LS_HEADER_DATA-DISCHARGE_ID }|
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( LS_HEADER_DATA )
              IV_CHANGE_COUNT = 0
                ).

            LS_HEADER_LOG-LOGID        = LV_LOG_ID.
            LS_HEADER_LOG-ZCHANGEAT    = LV_TIMESTAMP.
            LS_HEADER_LOG-ZCHANGEDBY   = SY-UNAME.
            LS_HEADER_LOG-TABLE_NAME   = C_HEADER_TABLE.
            APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

            CLEAR LT_FIELD_CHANGES.
            ME->HDR_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = LS_HEADER_DATA
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).
            DATA(LT_FIELDLOG_CREATE) = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ LS_HEADER_DATA-PATIENT_ID }|
              IV_ADM_ID         = |{ LS_HEADER_DATA-ADM_ID }|
              IV_DISCHARGE_ID   = |{ LS_HEADER_DATA-DISCHARGE_ID }|
              IV_TABLE_NAME     = C_HEADER_TABLE
              IV_OPERATION      = 'CREATE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_FIELDLOG_CREATE TO LT_FIELD_LOG.
          CATCH CX_NUMBER_RANGES INTO DATA(LX_ERROR).
        ENDTRY.
      ENDLOOP.
    ENDIF.

    "===================================================================
    " HEADER UPDATE
    "===================================================================
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_DISCHA_SUMM
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_HEADER.

      LT_CURRENT_HEADER = CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        MAPPING
          PATIENT_ID    = PATIENT_ID
          ADM_ID        = ADM_ID
          DISCHARGE_ID  = DISCHARGE_ID
          ZPATIENTNAME  = ZPATIENTNAME
          DDATE         = DDATE
          DTIME         = DTIME
*          ... "all other fields
*      ZLASTCHANGED = ZLASTCHANGED
  ).

      LOOP AT LT_CURRENT_HEADER INTO DATA(LS_CURRENT_HEADER).
        READ TABLE LT_ORIGINAL_HEADER INTO DATA(LS_ORIGINAL_HEADER)
          WITH KEY PATIENT_ID = LS_CURRENT_HEADER-PATIENT_ID
                   ADM_ID     = LS_CURRENT_HEADER-ADM_ID
                   DISCHARGE_ID = LS_CURRENT_HEADER-DISCHARGE_ID.

        IF LS_ORIGINAL_HEADER IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).
              LT_FIELD_CHANGES = ME->COMPARE_HEADER_RECORDS(
                IR_OLD_HDR = REF #( LS_ORIGINAL_HEADER )
                IR_NEW_HDR = REF #( LS_CURRENT_HEADER )
              ).
              IF LINES( LT_FIELD_CHANGES ) > 0.
                LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
                    IV_PATIENT_ID     = |{ LS_CURRENT_HEADER-PATIENT_ID }|
                    IV_ADM_ID         = |{ LS_CURRENT_HEADER-ADM_ID }|
                    IV_DISCHARGE_ID   = |{ LS_CURRENT_HEADER-DISCHARGE_ID }|
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_CURRENT_HEADER )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_HEADER_LOG-LOGID        = LV_LOG_ID.
                LS_HEADER_LOG-ZCHANGEAT    = LV_TIMESTAMP.
                LS_HEADER_LOG-ZCHANGEDBY   = SY-UNAME.
                LS_HEADER_LOG-TABLE_NAME   = C_HEADER_TABLE.
                APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

                DATA(LT_FIELDLOG_UPDATE) = ME->CREATE_FIELD_LOG_ENTRIES(
                    IV_PATIENT_ID     = |{ LS_CURRENT_HEADER-PATIENT_ID }|
                    IV_ADM_ID         = |{ LS_CURRENT_HEADER-ADM_ID }|
                    IV_DISCHARGE_ID   = |{ LS_CURRENT_HEADER-DISCHARGE_ID }|
                  IV_TABLE_NAME     = C_HEADER_TABLE
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_FIELDLOG_UPDATE TO LT_FIELD_LOG.
              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "===================================================================
    " HEADER DELETE
    "===================================================================
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.
      LT_DELETE_HEADER = CORRESPONDING #( DELETE-ZHIMS_I_IPD_DISCH_SUMM
        MAPPING
          PATIENT_ID    = PATIENT_ID
          ADM_ID        = ADM_ID
          DISCHARGE_ID  = DISCHARGE_ID
*          ... "all other fields
*      ZLASTCHANGED = ZLASTCHANGED
  ).

      LOOP AT LT_DELETE_HEADER INTO DATA(LS_DELETE_HEADER).
        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_HEADER_LOG = ME->CREATE_HEADER_LOG_ENTRY(
              IV_PATIENT_ID     = |{ LS_DELETE_HEADER-PATIENT_ID }|
                    IV_ADM_ID         = |{ LS_DELETE_HEADER-ADM_ID }|
                    IV_DISCHARGE_ID   = |{ LS_DELETE_HEADER-DISCHARGE_ID }|
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( LS_DELETE_HEADER )
              IV_CHANGE_COUNT = 0
            ).
            LS_HEADER_LOG-LOGID        = LV_LOG_ID.
            LS_HEADER_LOG-ZCHANGEAT    = LV_TIMESTAMP.
            LS_HEADER_LOG-ZCHANGEDBY   = SY-UNAME.
            LS_HEADER_LOG-TABLE_NAME   = C_HEADER_TABLE.
            APPEND LS_HEADER_LOG TO LT_HEADER_LOG.

            CLEAR LT_FIELD_CHANGES.
            ME->HDR_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = LS_DELETE_HEADER
              CHANGING  CT_CHANGES = LT_FIELD_CHANGES
            ).

            DATA(LT_FIELDLOG_DELETE) = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ LS_DELETE_HEADER-PATIENT_ID }|
            IV_ADM_ID         = |{ LS_DELETE_HEADER-ADM_ID }|
            IV_DISCHARGE_ID   = |{ LS_DELETE_HEADER-DISCHARGE_ID }|
              IV_TABLE_NAME     = C_HEADER_TABLE
              IV_OPERATION      = 'DELETE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_FIELDLOG_DELETE TO LT_FIELD_LOG.
          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
        ENDTRY.
      ENDLOOP.
    ENDIF.

    "===================================================================
    " ITEM 1 (Medicine): CREATE/UPDATE/DELETE
    "===================================================================

    "--- CREATE: ITM1 ---"
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.
      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_MED
        ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM1_ENTITY_CREATE).

      LT_ITEM1_DATA_CREATE = CORRESPONDING #( LT_ITEM1_ENTITY_CREATE
        MAPPING
          PATIENT_ID   = PATIENT_ID
          ADM_ID       = ADM_ID
          DISCHARGE_ID = DISCHARGE_ID
          ITEMNO       = ITEMNO
          ZMATNR       = ZMATNR
          ZMAKTX       = ZMAKTX
          DRUG         = DRUG
          MOLECULE     = MOLECULE
          DOSE         = DOSE
          ROUTE        = ROUTE
          FREQ_TIME    = FREQ_TIME
          MEAL_TIME    = MEAL_TIME
          DURN         = DURN
          LAST_GOT_ON  = LAST_GOT_ON
          NDOSE        = NDOSE
          NOTE         = NOTE
          ZCREATEDBY   = ZCREATEDBY
          ZCREATEDAT   = ZCREATEDAT
          ZCHNGDBY     = ZCHNGDBY
          ZLCLLASTCHANGED = ZLCLLASTCHANGED
          ZLASTCHANGED = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM1_DATA_CREATE INTO DATA(LS_ITEM1_DATA_CREATE).
        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITM1_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID     = |{ LS_ITEM1_DATA_CREATE-PATIENT_ID }|
                    IV_ADM_ID         = |{ LS_ITEM1_DATA_CREATE-ADM_ID }|
                    IV_DISCHARGE_ID   = |{ LS_ITEM1_DATA_CREATE-DISCHARGE_ID }|
              IV_ITEM         = |{ LS_ITEM1_DATA_CREATE-ITEMNO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'CREATE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( LS_ITEM1_DATA_CREATE )
              IV_CHANGE_COUNT = 0
            ).
            LS_ITM1_LOG-LOGID      = LV_LOG_ID.
            LS_ITM1_LOG-ZCHANGEAT  = LV_TIMESTAMP.
            LS_ITM1_LOG-ZCHANGEDBY = SY-UNAME.
            APPEND LS_ITM1_LOG TO LT_ITEM_LOG.

            CLEAR LT_FIELD_CHANGES.
            ME->ITM1_FIELD_CHANGES_CREATE(
              EXPORTING IS_CREATE = LS_ITEM1_DATA_CREATE
              CHANGING CT_CHANGES = LT_FIELD_CHANGES
            ).

            DATA(LT_FIELDLOG_ITM1_CREATE) = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ LS_ITEM1_DATA_CREATE-PATIENT_ID }|
              IV_ADM_ID         = |{ LS_ITEM1_DATA_CREATE-ADM_ID }|
              IV_DISCHARGE_ID   = |{ LS_ITEM1_DATA_CREATE-DISCHARGE_ID }|
              IV_ITEM           = |{ LS_ITEM1_DATA_CREATE-ITEMNO }|
              IV_TABLE_NAME     = C_ITEM_TABLE_1
              IV_OPERATION      = 'CREATE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).

            APPEND LINES OF LT_FIELDLOG_ITM1_CREATE TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
        ENDTRY.
      ENDLOOP.
    ENDIF.

    "--- UPDATE: ITM1 ---"
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_DISCH_MED
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_ITEM1_DATA.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_MED
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM1_ENTITY_UPDATE).

      LT_ITEM1_DATA_UPDATE = CORRESPONDING #( LT_ITEM1_ENTITY_UPDATE
        MAPPING
          PATIENT_ID   = PATIENT_ID
          ADM_ID       = ADM_ID
          DISCHARGE_ID = DISCHARGE_ID
          ITEMNO       = ITEMNO
*          ... "all other fields
      ).

      LOOP AT LT_ITEM1_DATA_UPDATE INTO DATA(LS_ITEM1_DATA_UPDATE).

        READ TABLE LT_ORIGINAL_ITEM1_DATA INTO DATA(LS_ORIGINAL_ITEM1_DATA)
          WITH KEY PATIENT_ID = LS_ITEM1_DATA_UPDATE-PATIENT_ID
                   ADM_ID     = LS_ITEM1_DATA_UPDATE-ADM_ID
                   DISCHARGE_ID = LS_ITEM1_DATA_UPDATE-DISCHARGE_ID
                   ITEMNO     = LS_ITEM1_DATA_UPDATE-ITEMNO.

        IF LS_ORIGINAL_ITEM1_DATA IS NOT INITIAL OR LS_ITEM1_DATA_UPDATE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD   = REF #( LS_ORIGINAL_ITEM1_DATA )
                IR_NEW_RECORD   = REF #( LS_ITEM1_DATA_UPDATE )
                IV_TABLE_NAME = C_ITEM_TABLE_1
              ).

              IF LINES( LT_FIELD_CHANGES ) > 0.

                LS_ITM1_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ LS_ITEM1_DATA_UPDATE-PATIENT_ID }|
                  IV_ADM_ID       = |{ LS_ITEM1_DATA_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID = |{ LS_ITEM1_DATA_UPDATE-DISCHARGE_ID }|
                  IV_ITEM         = |{ LS_ITEM1_DATA_UPDATE-ITEMNO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_1
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_ITEM1_DATA_UPDATE )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_ITM1_LOG-LOGID      = LV_LOG_ID.
                LS_ITM1_LOG-ZCHANGEAT  = LV_TIMESTAMP.
                LS_ITM1_LOG-ZCHANGEDBY = SY-UNAME.
                APPEND LS_ITM1_LOG TO LT_ITEM_LOG.

                DATA(LT_FIELDLOG_ITM1_UPDATE) = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ LS_ITEM1_DATA_UPDATE-PATIENT_ID }|
                  IV_ADM_ID         = |{ LS_ITEM1_DATA_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ LS_ITEM1_DATA_UPDATE-DISCHARGE_ID }|
                  IV_ITEM           = |{ LS_ITEM1_DATA_UPDATE-ITEMNO }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_1
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_FIELDLOG_ITM1_UPDATE TO LT_FIELD_LOG.

              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "--- DELETE: ITM1 ---"
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_DISCH_MED
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ITEM1_DATA_DELETE.

      LOOP AT LT_ITEM1_DATA_DELETE INTO DATA(LS_ITEM1_DATA_DELETE).
        TRY.
            LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

            LS_ITM1_LOG = ME->CREATE_ITEM_LOG_ENTRY(
              IV_PATIENT_ID   = |{ LS_ITEM1_DATA_DELETE-PATIENT_ID }|
              IV_ADM_ID       = |{ LS_ITEM1_DATA_DELETE-ADM_ID }|
              IV_DISCHARGE_ID = |{ LS_ITEM1_DATA_DELETE-DISCHARGE_ID }|
              IV_ITEM         = |{ LS_ITEM1_DATA_DELETE-ITEMNO }|
              IV_TABLE_NAME   = C_ITEM_TABLE_1
              IV_OPERATION    = 'DELETE'
              IV_SESSION_ID   = LV_SESSION_ID
              IR_DATA         = REF #( LS_ITEM1_DATA_DELETE )
              IV_CHANGE_COUNT = 0
            ).
            LS_ITM1_LOG-LOGID      = LV_LOG_ID.
            LS_ITM1_LOG-ZCHANGEAT  = LV_TIMESTAMP.
            LS_ITM1_LOG-ZCHANGEDBY = SY-UNAME.
            APPEND LS_ITM1_LOG TO LT_ITEM_LOG.

            CLEAR LT_FIELD_CHANGES.
            ME->ITM1_FIELD_CHANGES_DELETE(
              EXPORTING IS_DELETE = LS_ITEM1_DATA_DELETE
              CHANGING CT_CHANGES = LT_FIELD_CHANGES
            ).

            DATA(LT_FIELDLOG_ITM1_DELETE) = ME->CREATE_FIELD_LOG_ENTRIES(
              IV_PATIENT_ID     = |{ LS_ITEM1_DATA_DELETE-PATIENT_ID }|
              IV_ADM_ID         = |{ LS_ITEM1_DATA_DELETE-ADM_ID }|
              IV_DISCHARGE_ID   = |{ LS_ITEM1_DATA_DELETE-DISCHARGE_ID }|
              IV_ITEM           = |{ LS_ITEM1_DATA_DELETE-ITEMNO }|
              IV_TABLE_NAME     = C_ITEM_TABLE_1
              IV_OPERATION      = 'DELETE'
              IV_SESSION_ID     = LV_SESSION_ID
              IV_LOG_ID         = LV_LOG_ID
              IT_FIELD_CHANGES  = LT_FIELD_CHANGES
            ).
            APPEND LINES OF LT_FIELDLOG_ITM1_DELETE TO LT_FIELD_LOG.

          CATCH CX_NUMBER_RANGES INTO LX_ERROR.
        ENDTRY.
      ENDLOOP.
    ENDIF.

    "===================================================================
    " ...Repeat above blocks for ITM2 – ITM5, keeping the same structure...
    "===================================================================

* ======================================================================
* ITM2 (Manage ICU) - zipd_mng_icu
* ======================================================================

    "---------- CREATE ----------
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_ICU
        ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM2_ASSOC_CREATE).

      LT_ITEM2_DATA_CREATE = CORRESPONDING #( LT_ITEM2_ASSOC_CREATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_ICU_ID     = DOC_ICU_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM2_DATA_CREATE INTO DATA(LS_ITM2_CREATE).
        IF LS_ITM2_CREATE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM2_CREATE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM2_CREATE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM2_CREATE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM2_CREATE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_2
                IV_OPERATION    = 'CREATE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM2_CREATE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM2_FIELD_CHANGES_CREATE(
                EXPORTING IS_CREATE = LS_ITM2_CREATE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).

              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM2_CREATE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM2_CREATE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM2_CREATE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM2_CREATE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_2
                IV_OPERATION      = 'CREATE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- UPDATE ----------
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_MNG_ICU
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_ITEM2_DATA.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_ICU
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM2_ASSOC_UPDATE).

      LT_ITEM2_DATA_UPDATE = CORRESPONDING #( LT_ITEM2_ASSOC_UPDATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_ICU_ID     = DOC_ICU_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM2_DATA_UPDATE INTO DATA(LS_ITM2_UPDATE).
        READ TABLE LT_ORIGINAL_ITEM2_DATA INTO DATA(LS_ITM2_ORIG)
          WITH KEY PATIENT_ID   = LS_ITM2_UPDATE-PATIENT_ID
                   ADM_ID       = LS_ITM2_UPDATE-ADM_ID
                   DISCHARGE_ID = LS_ITM2_UPDATE-DISCHARGE_ID
                   ITEMNO       = LS_ITM2_UPDATE-ITEMNO.
        IF LS_ITM2_UPDATE IS NOT INITIAL AND LS_ITM2_ORIG IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD   = REF #( LS_ITM2_ORIG )
                IR_NEW_RECORD   = REF #( LS_ITM2_UPDATE )
                IV_TABLE_NAME   = C_ITEM_TABLE_2
              ).
              IF LINES( LT_FIELD_CHANGES ) > 0.
                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ LS_ITM2_UPDATE-PATIENT_ID }|
                  IV_ADM_ID       = |{ LS_ITM2_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID = |{ LS_ITM2_UPDATE-DISCHARGE_ID }|
                  IV_ITEM         = |{ LS_ITM2_UPDATE-ITEMNO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_2
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_ITM2_UPDATE )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_ITEM_LOG-LOGID      = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ LS_ITM2_UPDATE-PATIENT_ID }|
                  IV_ADM_ID         = |{ LS_ITM2_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ LS_ITM2_UPDATE-DISCHARGE_ID }|
                  IV_ITEM           = |{ LS_ITM2_UPDATE-ITEMNO }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_2
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- DELETE ----------
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_MNG_ICU
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ITEM2_DATA_DELETE.

      LOOP AT LT_ITEM2_DATA_DELETE INTO DATA(LS_ITM2_DELETE).
        IF LS_ITM2_DELETE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM2_DELETE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM2_DELETE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM2_DELETE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM2_DELETE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_2
                IV_OPERATION    = 'DELETE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM2_DELETE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM2_FIELD_CHANGES_DELETE(
                EXPORTING IS_DELETE = LS_ITM2_DELETE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM2_DELETE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM2_DELETE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM2_DELETE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM2_DELETE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_2
                IV_OPERATION      = 'DELETE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

* ======================================================================
* ITM3 (Referred Doctor) - zipd_ref_doc
* ======================================================================

    "---------- CREATE ----------
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_REFDOC
        ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM3_ASSOC_CREATE).

      LT_ITEM3_DATA_CREATE = CORRESPONDING #( LT_ITEM3_ASSOC_CREATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_REF_ID     = DOC_REF_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM3_DATA_CREATE INTO DATA(LS_ITM3_CREATE).
        IF LS_ITM3_CREATE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).
              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM3_CREATE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM3_CREATE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM3_CREATE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM3_CREATE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_3
                IV_OPERATION    = 'CREATE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM3_CREATE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM3_FIELD_CHANGES_CREATE(
                EXPORTING IS_CREATE = LS_ITM3_CREATE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM3_CREATE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM3_CREATE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM3_CREATE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM3_CREATE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_3
                IV_OPERATION      = 'CREATE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- UPDATE ----------
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_REF_DOC
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_ITEM3_DATA.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_REFDOC
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM3_ASSOC_UPDATE).

      LT_ITEM3_DATA_UPDATE = CORRESPONDING #( LT_ITEM3_ASSOC_UPDATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_REF_ID     = DOC_REF_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM3_DATA_UPDATE INTO DATA(LS_ITM3_UPDATE).
        READ TABLE LT_ORIGINAL_ITEM3_DATA INTO DATA(LS_ITM3_ORIG)
          WITH KEY PATIENT_ID   = LS_ITM3_UPDATE-PATIENT_ID
                   ADM_ID       = LS_ITM3_UPDATE-ADM_ID
                   DISCHARGE_ID = LS_ITM3_UPDATE-DISCHARGE_ID
                   ITEMNO       = LS_ITM3_UPDATE-ITEMNO.
        IF LS_ITM3_UPDATE IS NOT INITIAL AND LS_ITM3_ORIG IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD   = REF #( LS_ITM3_ORIG )
                IR_NEW_RECORD   = REF #( LS_ITM3_UPDATE )
                IV_TABLE_NAME   = C_ITEM_TABLE_3
              ).
              IF LINES( LT_FIELD_CHANGES ) > 0.
                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ LS_ITM3_UPDATE-PATIENT_ID }|
                  IV_ADM_ID       = |{ LS_ITM3_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID = |{ LS_ITM3_UPDATE-DISCHARGE_ID }|
                  IV_ITEM         = |{ LS_ITM3_UPDATE-ITEMNO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_3
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_ITM3_UPDATE )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_ITEM_LOG-LOGID      = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ LS_ITM3_UPDATE-PATIENT_ID }|
                  IV_ADM_ID         = |{ LS_ITM3_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ LS_ITM3_UPDATE-DISCHARGE_ID }|
                  IV_ITEM           = |{ LS_ITM3_UPDATE-ITEMNO }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_3
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- DELETE ----------
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_REF_DOC
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ITEM3_DATA_DELETE.

      LOOP AT LT_ITEM3_DATA_DELETE INTO DATA(LS_ITM3_DELETE).
        IF LS_ITM3_DELETE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM3_DELETE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM3_DELETE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM3_DELETE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM3_DELETE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_3
                IV_OPERATION    = 'DELETE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM3_DELETE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM3_FIELD_CHANGES_DELETE(
                EXPORTING IS_DELETE = LS_ITM3_DELETE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM3_DELETE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM3_DELETE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM3_DELETE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM3_DELETE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_3
                IV_OPERATION      = 'DELETE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

* ======================================================================
* ITM4 (Admission Under Doctor) - zadm_und_doc
* ======================================================================

    "---------- CREATE ----------
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_UNDDOC
        ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM4_ASSOC_CREATE).

      LT_ITEM4_DATA_CREATE = CORRESPONDING #( LT_ITEM4_ASSOC_CREATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_ID         = DOC_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM4_DATA_CREATE INTO DATA(LS_ITM4_CREATE).
        IF LS_ITM4_CREATE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).
              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM4_CREATE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM4_CREATE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM4_CREATE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM4_CREATE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_4
                IV_OPERATION    = 'CREATE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM4_CREATE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM4_FIELD_CHANGES_CREATE(
                EXPORTING IS_CREATE = LS_ITM4_CREATE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM4_CREATE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM4_CREATE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM4_CREATE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM4_CREATE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_4
                IV_OPERATION      = 'CREATE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- UPDATE ----------
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZADM_UND_DOC
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_ITEM4_DATA.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_UNDDOC
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM4_ASSOC_UPDATE).

      LT_ITEM4_DATA_UPDATE = CORRESPONDING #( LT_ITEM4_ASSOC_UPDATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          DOC_ID         = DOC_ID
          DOC_NAME       = DOC_NAME
          DSPLN          = DSPLN
          ROLE_PLAY      = ROLE_PLAY
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM4_DATA_UPDATE INTO DATA(LS_ITM4_UPDATE).
        READ TABLE LT_ORIGINAL_ITEM4_DATA INTO DATA(LS_ITM4_ORIG)
          WITH KEY PATIENT_ID   = LS_ITM4_UPDATE-PATIENT_ID
                   ADM_ID       = LS_ITM4_UPDATE-ADM_ID
                   DISCHARGE_ID = LS_ITM4_UPDATE-DISCHARGE_ID
                   ITEMNO       = LS_ITM4_UPDATE-ITEMNO.
        IF LS_ITM4_UPDATE IS NOT INITIAL AND LS_ITM4_ORIG IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD   = REF #( LS_ITM4_ORIG )
                IR_NEW_RECORD   = REF #( LS_ITM4_UPDATE )
                IV_TABLE_NAME   = C_ITEM_TABLE_4
              ).
              IF LINES( LT_FIELD_CHANGES ) > 0.
                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ LS_ITM4_UPDATE-PATIENT_ID }|
                  IV_ADM_ID       = |{ LS_ITM4_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID = |{ LS_ITM4_UPDATE-DISCHARGE_ID }|
                  IV_ITEM         = |{ LS_ITM4_UPDATE-ITEMNO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_4
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_ITM4_UPDATE )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_ITEM_LOG-LOGID      = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ LS_ITM4_UPDATE-PATIENT_ID }|
                  IV_ADM_ID         = |{ LS_ITM4_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ LS_ITM4_UPDATE-DISCHARGE_ID }|
                  IV_ITEM           = |{ LS_ITM4_UPDATE-ITEMNO }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_4
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- DELETE ----------
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZADM_UND_DOC
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ITEM4_DATA_DELETE.

      LOOP AT LT_ITEM4_DATA_DELETE INTO DATA(LS_ITM4_DELETE).
        IF LS_ITM4_DELETE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM4_DELETE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM4_DELETE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM4_DELETE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM4_DELETE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_4
                IV_OPERATION    = 'DELETE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM4_DELETE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM4_FIELD_CHANGES_DELETE(
                EXPORTING IS_DELETE = LS_ITM4_DELETE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM4_DELETE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM4_DELETE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM4_DELETE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM4_DELETE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_4
                IV_OPERATION      = 'DELETE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

* ======================================================================
* ITM5 (Medication at Discharge) - zipd_dis_aftmed
* ======================================================================

    "---------- CREATE ----------
    IF CREATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_AFTMED
        ALL FIELDS WITH CORRESPONDING #( CREATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM5_ASSOC_CREATE).

      LT_ITEM5_DATA_CREATE = CORRESPONDING #( LT_ITEM5_ASSOC_CREATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          ZMATNR         = ZMATNR
          ZMAKTX         = ZMAKTX
          DRUG           = DRUG
          MOLECULE       = MOLECULE
          DOSE           = DOSE
          ROUTE          = ROUTE
          FREQ_TIME      = FREQ_TIME
          ZDATE          = ZDATE
          ZTIME          = ZTIME
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM5_DATA_CREATE INTO DATA(LS_ITM5_CREATE).
        IF LS_ITM5_CREATE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).
              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM5_CREATE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM5_CREATE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM5_CREATE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM5_CREATE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_5
                IV_OPERATION    = 'CREATE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM5_CREATE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM5_FIELD_CHANGES_CREATE(
                EXPORTING IS_CREATE = LS_ITM5_CREATE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM5_CREATE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM5_CREATE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM5_CREATE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM5_CREATE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_5
                IV_OPERATION      = 'CREATE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- UPDATE ----------
    IF UPDATE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_DIS_AFTMED
        FOR ALL ENTRIES IN @UPDATE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @UPDATE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ORIGINAL_ITEM5_DATA.

      READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
        ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_AFTMED
        ALL FIELDS WITH CORRESPONDING #( UPDATE-ZHIMS_I_IPD_DISCH_SUMM )
        RESULT DATA(LT_ITEM5_ASSOC_UPDATE).

      LT_ITEM5_DATA_UPDATE = CORRESPONDING #( LT_ITEM5_ASSOC_UPDATE
        MAPPING
          PATIENT_ID     = PATIENT_ID
          ADM_ID         = ADM_ID
          DISCHARGE_ID   = DISCHARGE_ID
          ITEMNO         = ITEMNO
          ZMATNR         = ZMATNR
          ZMAKTX         = ZMAKTX
          DRUG           = DRUG
          MOLECULE       = MOLECULE
          DOSE           = DOSE
          ROUTE          = ROUTE
          FREQ_TIME      = FREQ_TIME
          ZDATE          = ZDATE
          ZTIME          = ZTIME
          ZCREATEDBY     = ZCREATEDBY
          ZCREATEDAT     = ZCREATEDAT
          ZCHNGDBY       = ZCHNGDBY
          ZLASTCHANGED   = ZLASTCHANGED
      ).

      LOOP AT LT_ITEM5_DATA_UPDATE INTO DATA(LS_ITM5_UPDATE).
        READ TABLE LT_ORIGINAL_ITEM5_DATA INTO DATA(LS_ITM5_ORIG)
          WITH KEY PATIENT_ID   = LS_ITM5_UPDATE-PATIENT_ID
                   ADM_ID       = LS_ITM5_UPDATE-ADM_ID
                   DISCHARGE_ID = LS_ITM5_UPDATE-DISCHARGE_ID
                   ITEMNO       = LS_ITM5_UPDATE-ITEMNO.
        IF LS_ITM5_UPDATE IS NOT INITIAL AND LS_ITM5_ORIG IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LT_FIELD_CHANGES = ME->COMPARE_ITEM_RECORDS(
                IR_OLD_RECORD   = REF #( LS_ITM5_ORIG )
                IR_NEW_RECORD   = REF #( LS_ITM5_UPDATE )
                IV_TABLE_NAME   = C_ITEM_TABLE_5
              ).
              IF LINES( LT_FIELD_CHANGES ) > 0.
                LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                  IV_PATIENT_ID   = |{ LS_ITM5_UPDATE-PATIENT_ID }|
                  IV_ADM_ID       = |{ LS_ITM5_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID = |{ LS_ITM5_UPDATE-DISCHARGE_ID }|
                  IV_ITEM         = |{ LS_ITM5_UPDATE-ITEMNO }|
                  IV_TABLE_NAME   = C_ITEM_TABLE_5
                  IV_OPERATION    = 'UPDATE'
                  IV_SESSION_ID   = LV_SESSION_ID
                  IR_DATA         = REF #( LS_ITM5_UPDATE )
                  IV_CHANGE_COUNT = LINES( LT_FIELD_CHANGES )
                ).
                LS_ITEM_LOG-LOGID      = LV_LOG_ID.
                LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
                LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.
                APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

                LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                  IV_PATIENT_ID     = |{ LS_ITM5_UPDATE-PATIENT_ID }|
                  IV_ADM_ID         = |{ LS_ITM5_UPDATE-ADM_ID }|
                  IV_DISCHARGE_ID   = |{ LS_ITM5_UPDATE-DISCHARGE_ID }|
                  IV_ITEM           = |{ LS_ITM5_UPDATE-ITEMNO }|
                  IV_TABLE_NAME     = C_ITEM_TABLE_5
                  IV_OPERATION      = 'UPDATE'
                  IV_SESSION_ID     = LV_SESSION_ID
                  IV_LOG_ID         = LV_LOG_ID
                  IT_FIELD_CHANGES  = LT_FIELD_CHANGES
                ).
                APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
              ENDIF.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

    "---------- DELETE ----------
    IF DELETE-ZHIMS_I_IPD_DISCH_SUMM IS NOT INITIAL.

      SELECT * FROM ZIPD_DIS_AFTMED
        FOR ALL ENTRIES IN @DELETE-ZHIMS_I_IPD_DISCH_SUMM
        WHERE PATIENT_ID   = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-PATIENT_ID
          AND ADM_ID       = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-ADM_ID
          AND DISCHARGE_ID = @DELETE-ZHIMS_I_IPD_DISCH_SUMM-DISCHARGE_ID
        INTO TABLE @LT_ITEM5_DATA_DELETE.

      LOOP AT LT_ITEM5_DATA_DELETE INTO DATA(LS_ITM5_DELETE).
        IF LS_ITM5_DELETE IS NOT INITIAL.
          TRY.
              LV_LOG_ID = ME->GET_NEXT_LOG_ID( ).

              LS_ITEM_LOG = ME->CREATE_ITEM_LOG_ENTRY(
                IV_PATIENT_ID   = |{ LS_ITM5_DELETE-PATIENT_ID }|
                IV_ADM_ID       = |{ LS_ITM5_DELETE-ADM_ID }|
                IV_DISCHARGE_ID = |{ LS_ITM5_DELETE-DISCHARGE_ID }|
                IV_ITEM         = |{ LS_ITM5_DELETE-ITEMNO }|
                IV_TABLE_NAME   = C_ITEM_TABLE_5
                IV_OPERATION    = 'DELETE'
                IV_SESSION_ID   = LV_SESSION_ID
                IR_DATA         = REF #( LS_ITM5_DELETE )
                IV_CHANGE_COUNT = 0
              ).
              LS_ITEM_LOG-LOGID      = LV_LOG_ID.
              LS_ITEM_LOG-ZCHANGEAT  = LV_TIMESTAMP.
              LS_ITEM_LOG-ZCHANGEDBY = SY-UNAME.

              APPEND LS_ITEM_LOG TO LT_ITEM_LOG.

              CLEAR LT_FIELD_CHANGES.
              ME->ITM5_FIELD_CHANGES_DELETE(
                EXPORTING IS_DELETE = LS_ITM5_DELETE
                CHANGING  CT_CHANGES = LT_FIELD_CHANGES
              ).
              LT_CURRENT_FIELD_LOGS = ME->CREATE_FIELD_LOG_ENTRIES(
                IV_PATIENT_ID     = |{ LS_ITM5_DELETE-PATIENT_ID }|
                IV_ADM_ID         = |{ LS_ITM5_DELETE-ADM_ID }|
                IV_DISCHARGE_ID   = |{ LS_ITM5_DELETE-DISCHARGE_ID }|
                IV_ITEM           = |{ LS_ITM5_DELETE-ITEMNO }|
                IV_TABLE_NAME     = C_ITEM_TABLE_5
                IV_OPERATION      = 'DELETE'
                IV_SESSION_ID     = LV_SESSION_ID
                IV_LOG_ID         = LV_LOG_ID
                IT_FIELD_CHANGES  = LT_FIELD_CHANGES
              ).
              APPEND LINES OF LT_CURRENT_FIELD_LOGS TO LT_FIELD_LOG.
            CATCH CX_NUMBER_RANGES INTO LX_ERROR.
          ENDTRY.
        ENDIF.
      ENDLOOP.
    ENDIF.

* ======================================================================
* END ITM2–ITM5 LOGIC
* ======================================================================


    "===================================================================
    " INSERT LOGS
    "===================================================================

    IF LT_HEADER_LOG IS NOT INITIAL.
      INSERT ZDISCH_SUMM_LOG FROM TABLE @LT_HEADER_LOG.
    ENDIF.
    IF LT_ITEM_LOG IS NOT INITIAL.
      INSERT ZDISCH_ITEM_LOG FROM TABLE @LT_ITEM_LOG.
    ENDIF.
    IF LT_FIELD_LOG IS NOT INITIAL.
      INSERT ZDISCH_FIELD_LOG FROM TABLE @LT_FIELD_LOG.
    ENDIF.

*************************** End (Implementation): For Log Mechanism | Discharge Summary | Pritam Chattopadhyay ************************

  ENDMETHOD.


  METHOD GET_NEXT_LOG_ID.
    DATA: LV_OBJECT            TYPE C LENGTH 10 VALUE 'ZNR_DISSUM',
          LV_INTERVAL          TYPE C LENGTH 2  VALUE '1',
          LV_QUANTITY          TYPE N LENGTH 20 VALUE '1',
          LV_NUMBER            TYPE N LENGTH 20,
          LV_RETURNED_QUANTITY TYPE N LENGTH 20.
    TRY.
        DATA(LO_GET_NUMBER) = CL_NUMBERRANGE_BUFFER=>GET_INSTANCE( ).
        LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
           EXPORTING IV_OBJECT = LV_OBJECT IV_INTERVAL = LV_INTERVAL IV_QUANTITY = LV_QUANTITY
           IMPORTING EV_NUMBER = LV_NUMBER EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY
        ).
        SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        RV_LOG_ID = |{ LV_NUMBER }|.
      CATCH CX_NUMBER_RANGES INTO DATA(LR_ERROR).
    ENDTRY.
  ENDMETHOD.

  METHOD GET_SESSION_ID.
    DATA: LO_SYSTEM_UUID TYPE REF TO IF_SYSTEM_UUID,
          LV_UUID_X16    TYPE SYSUUID_X16,
          LO_EXCEPTION   TYPE REF TO CX_UUID_ERROR.
    LO_SYSTEM_UUID = CL_UUID_FACTORY=>CREATE_SYSTEM_UUID( ).
    TRY.
        LV_UUID_X16 = LO_SYSTEM_UUID->CREATE_UUID_X16( ).
        RV_SESSION_ID = LV_UUID_X16.
      CATCH CX_UUID_ERROR INTO LO_EXCEPTION.
    ENDTRY.
  ENDMETHOD.

  " =============================================================
  " Compare Header Records (All Fields from ZIPD_DISCHA_SUMM)
  " =============================================================
  METHOD COMPARE_HEADER_RECORDS.
    FIELD-SYMBOLS <OLD_HDR> TYPE ZIPD_DISCHA_SUMM.
    FIELD-SYMBOLS <NEW_HDR> TYPE ZIPD_DISCHA_SUMM.

    ASSIGN IR_OLD_HDR->* TO <OLD_HDR>.
    ASSIGN IR_NEW_HDR->* TO <NEW_HDR>.

    IF <OLD_HDR> IS ASSIGNED AND <NEW_HDR> IS ASSIGNED.

      IF <OLD_HDR>-PATIENT_ID <> <NEW_HDR>-PATIENT_ID.
        APPEND VALUE #( FIELD_NAME = 'PATIENT_ID' OLD_VALUE = |{ <OLD_HDR>-PATIENT_ID }| NEW_VALUE = |{ <NEW_HDR>-PATIENT_ID }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ADM_ID <> <NEW_HDR>-ADM_ID.
        APPEND VALUE #( FIELD_NAME = 'ADM_ID' OLD_VALUE = |{ <OLD_HDR>-ADM_ID }| NEW_VALUE = |{ <NEW_HDR>-ADM_ID }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-DISCHARGE_ID <> <NEW_HDR>-DISCHARGE_ID.
        APPEND VALUE #( FIELD_NAME = 'DISCHARGE_ID' OLD_VALUE = |{ <OLD_HDR>-DISCHARGE_ID }| NEW_VALUE = |{ <NEW_HDR>-DISCHARGE_ID }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ZPATIENTNAME <> <NEW_HDR>-ZPATIENTNAME.
        APPEND VALUE #( FIELD_NAME = 'ZPATIENTNAME' OLD_VALUE = |{ <OLD_HDR>-ZPATIENTNAME }| NEW_VALUE = |{ <NEW_HDR>-ZPATIENTNAME }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-DDATE <> <NEW_HDR>-DDATE.
        APPEND VALUE #( FIELD_NAME = 'DDATE' OLD_VALUE = |{ <OLD_HDR>-DDATE }| NEW_VALUE = |{ <NEW_HDR>-DDATE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-DTIME <> <NEW_HDR>-DTIME.
        APPEND VALUE #( FIELD_NAME = 'DTIME' OLD_VALUE = |{ <OLD_HDR>-DTIME }| NEW_VALUE = |{ <NEW_HDR>-DTIME }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-PCSS <> <NEW_HDR>-PCSS.
        APPEND VALUE #( FIELD_NAME = 'PCSS' OLD_VALUE = |{ <OLD_HDR>-PCSS }| NEW_VALUE = |{ <NEW_HDR>-PCSS }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-DIAG <> <NEW_HDR>-DIAG.
        APPEND VALUE #( FIELD_NAME = 'DIAG' OLD_VALUE = |{ <OLD_HDR>-DIAG }| NEW_VALUE = |{ <NEW_HDR>-DIAG }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-CLINICAL_SMRY <> <NEW_HDR>-CLINICAL_SMRY.
        APPEND VALUE #( FIELD_NAME = 'CLINICAL_SMRY' OLD_VALUE = |{ <OLD_HDR>-CLINICAL_SMRY }| NEW_VALUE = |{ <NEW_HDR>-CLINICAL_SMRY }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-COND_PAT <> <NEW_HDR>-COND_PAT.
        APPEND VALUE #( FIELD_NAME = 'COND_PAT' OLD_VALUE = |{ <OLD_HDR>-COND_PAT }| NEW_VALUE = |{ <NEW_HDR>-COND_PAT }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-REST <> <NEW_HDR>-REST.
        APPEND VALUE #( FIELD_NAME = 'REST' OLD_VALUE = |{ <OLD_HDR>-REST }| NEW_VALUE = |{ <NEW_HDR>-REST }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-DIET <> <NEW_HDR>-DIET.
        APPEND VALUE #( FIELD_NAME = 'DIET' OLD_VALUE = |{ <OLD_HDR>-DIET }| NEW_VALUE = |{ <NEW_HDR>-DIET }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-FLUID_INTAKE <> <NEW_HDR>-FLUID_INTAKE.
        APPEND VALUE #( FIELD_NAME = 'FLUID_INTAKE' OLD_VALUE = |{ <OLD_HDR>-FLUID_INTAKE }| NEW_VALUE = |{ <NEW_HDR>-FLUID_INTAKE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-OTHER_AVC <> <NEW_HDR>-OTHER_AVC.
        APPEND VALUE #( FIELD_NAME = 'OTHER_AVC' OLD_VALUE = |{ <OLD_HDR>-OTHER_AVC }| NEW_VALUE = |{ <NEW_HDR>-OTHER_AVC }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-REVIEW <> <NEW_HDR>-REVIEW.
        APPEND VALUE #( FIELD_NAME = 'REVIEW' OLD_VALUE = |{ <OLD_HDR>-REVIEW }| NEW_VALUE = |{ <NEW_HDR>-REVIEW }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ATTACH <> <NEW_HDR>-ATTACH.
        APPEND VALUE #( FIELD_NAME = 'ATTACH' OLD_VALUE = |{ <OLD_HDR>-ATTACH }| NEW_VALUE = |{ <NEW_HDR>-ATTACH }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-SUGG_PLAN <> <NEW_HDR>-SUGG_PLAN.
        APPEND VALUE #( FIELD_NAME = 'SUGG_PLAN' OLD_VALUE = |{ <OLD_HDR>-SUGG_PLAN }| NEW_VALUE = |{ <NEW_HDR>-SUGG_PLAN }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-OT_NOTE <> <NEW_HDR>-OT_NOTE.
        APPEND VALUE #( FIELD_NAME = 'OT_NOTE' OLD_VALUE = |{ <OLD_HDR>-OT_NOTE }| NEW_VALUE = |{ <NEW_HDR>-OT_NOTE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-REAOFADM <> <NEW_HDR>-REAOFADM.
        APPEND VALUE #( FIELD_NAME = 'REAOFADM' OLD_VALUE = |{ <OLD_HDR>-REAOFADM }| NEW_VALUE = |{ <NEW_HDR>-REAOFADM }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-PROCE <> <NEW_HDR>-PROCE.
        APPEND VALUE #( FIELD_NAME = 'PROCE' OLD_VALUE = |{ <OLD_HDR>-PROCE }| NEW_VALUE = |{ <NEW_HDR>-PROCE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-THERAPE <> <NEW_HDR>-THERAPE.
        APPEND VALUE #( FIELD_NAME = 'THERAPE' OLD_VALUE = |{ <OLD_HDR>-THERAPE }| NEW_VALUE = |{ <NEW_HDR>-THERAPE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ANGIO <> <NEW_HDR>-ANGIO.
        APPEND VALUE #( FIELD_NAME = 'ANGIO' OLD_VALUE = |{ <OLD_HDR>-ANGIO }| NEW_VALUE = |{ <NEW_HDR>-ANGIO }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-MED_PAT_COPD <> <NEW_HDR>-MED_PAT_COPD.
        APPEND VALUE #( FIELD_NAME = 'MED_PAT_COPD' OLD_VALUE = |{ <OLD_HDR>-MED_PAT_COPD }| NEW_VALUE = |{ <NEW_HDR>-MED_PAT_COPD }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-CARD_SURG <> <NEW_HDR>-CARD_SURG.
        APPEND VALUE #( FIELD_NAME = 'CARD_SURG' OLD_VALUE = |{ <OLD_HDR>-CARD_SURG }| NEW_VALUE = |{ <NEW_HDR>-CARD_SURG }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ORTHO <> <NEW_HDR>-ORTHO.
        APPEND VALUE #( FIELD_NAME = 'ORTHO' OLD_VALUE = |{ <OLD_HDR>-ORTHO }| NEW_VALUE = |{ <NEW_HDR>-ORTHO }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-SURG_APPEND <> <NEW_HDR>-SURG_APPEND.
        APPEND VALUE #( FIELD_NAME = 'SURG_APPEND' OLD_VALUE = |{ <OLD_HDR>-SURG_APPEND }| NEW_VALUE = |{ <NEW_HDR>-SURG_APPEND }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-APPVD <> <NEW_HDR>-APPVD.
        APPEND VALUE #( FIELD_NAME = 'APPVD' OLD_VALUE = |{ <OLD_HDR>-APPVD }| NEW_VALUE = |{ <NEW_HDR>-APPVD }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-ATTACHMENT <> <NEW_HDR>-ATTACHMENT.
        APPEND VALUE #( FIELD_NAME = 'ATTACHMENT' OLD_VALUE = 'Binary Data Changed' NEW_VALUE = 'Binary Data Changed' ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-MIMETYPE <> <NEW_HDR>-MIMETYPE.
        APPEND VALUE #( FIELD_NAME = 'MIMETYPE' OLD_VALUE = |{ <OLD_HDR>-MIMETYPE }| NEW_VALUE = |{ <NEW_HDR>-MIMETYPE }| ) TO RT_CHANGES.
      ENDIF.
      IF <OLD_HDR>-FILENAME <> <NEW_HDR>-FILENAME.
        APPEND VALUE #( FIELD_NAME = 'FILENAME' OLD_VALUE = |{ <OLD_HDR>-FILENAME }| NEW_VALUE = |{ <NEW_HDR>-FILENAME }| ) TO RT_CHANGES.
      ENDIF.

    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Compare item records
  "--------------------------
  METHOD COMPARE_ITEM_RECORDS.
    DATA(RV_FIELD) = ''.
    FIELD-SYMBOLS: <ITM1_OLD> TYPE ZIPD_DISCH_MED,
                   <ITM1_NEW> TYPE ZIPD_DISCH_MED,
                   <ITM2_OLD> TYPE ZIPD_MNG_ICU,
                   <ITM2_NEW> TYPE ZIPD_MNG_ICU,
                   <ITM3_OLD> TYPE ZIPD_REF_DOC,
                   <ITM3_NEW> TYPE ZIPD_REF_DOC,
                   <ITM4_OLD> TYPE ZADM_UND_DOC,
                   <ITM4_NEW> TYPE ZADM_UND_DOC,
                   <ITM5_OLD> TYPE ZIPD_DIS_AFTMED,
                   <ITM5_NEW> TYPE ZIPD_DIS_AFTMED.

    CASE IV_TABLE_NAME.
      WHEN C_ITEM_TABLE_1.
        ASSIGN IR_OLD_RECORD->* TO <ITM1_OLD>.
        ASSIGN IR_NEW_RECORD->* TO <ITM1_NEW>.
        IF <ITM1_OLD> IS ASSIGNED AND <ITM1_NEW> IS ASSIGNED.
          IF <ITM1_OLD>-DRUG <> <ITM1_NEW>-DRUG.
            APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = |{ <ITM1_OLD>-DRUG }| NEW_VALUE = |{ <ITM1_NEW>-DRUG }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-DOSE <> <ITM1_NEW>-DOSE.
            APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = |{ <ITM1_OLD>-DOSE }| NEW_VALUE = |{ <ITM1_NEW>-DOSE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-ROUTE <> <ITM1_NEW>-ROUTE.
            APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = |{ <ITM1_OLD>-ROUTE }| NEW_VALUE = |{ <ITM1_NEW>-ROUTE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-ZMATNR <> <ITM1_NEW>-ZMATNR.
            APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = |{ <ITM1_OLD>-ZMATNR }| NEW_VALUE = |{ <ITM1_NEW>-ZMATNR }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-ZMAKTX <> <ITM1_NEW>-ZMAKTX.
            APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = |{ <ITM1_OLD>-ZMAKTX }| NEW_VALUE = |{ <ITM1_NEW>-ZMAKTX }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-MOLECULE <> <ITM1_NEW>-MOLECULE.
            APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = |{ <ITM1_OLD>-MOLECULE }| NEW_VALUE = |{ <ITM1_NEW>-MOLECULE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-FREQ_TIME <> <ITM1_NEW>-FREQ_TIME.
            APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = |{ <ITM1_OLD>-FREQ_TIME }| NEW_VALUE = |{ <ITM1_NEW>-FREQ_TIME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-MEAL_TIME <> <ITM1_NEW>-MEAL_TIME.
            APPEND VALUE #( FIELD_NAME = `meal_time` OLD_VALUE = |{ <ITM1_OLD>-MEAL_TIME }| NEW_VALUE = |{ <ITM1_NEW>-MEAL_TIME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-DURN <> <ITM1_NEW>-DURN.
            APPEND VALUE #( FIELD_NAME = `durn` OLD_VALUE = |{ <ITM1_OLD>-DURN }| NEW_VALUE = |{ <ITM1_NEW>-DURN }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-LAST_GOT_ON <> <ITM1_NEW>-LAST_GOT_ON.
            APPEND VALUE #( FIELD_NAME = `last_got_on` OLD_VALUE = |{ <ITM1_OLD>-LAST_GOT_ON }| NEW_VALUE = |{ <ITM1_NEW>-LAST_GOT_ON }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-NDOSE <> <ITM1_NEW>-NDOSE.
            APPEND VALUE #( FIELD_NAME = `ndose` OLD_VALUE = |{ <ITM1_OLD>-NDOSE }| NEW_VALUE = |{ <ITM1_NEW>-NDOSE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM1_OLD>-NOTE <> <ITM1_NEW>-NOTE.
            APPEND VALUE #( FIELD_NAME = `note` OLD_VALUE = |{ <ITM1_OLD>-NOTE }| NEW_VALUE = |{ <ITM1_NEW>-NOTE }| ) TO RT_CHANGES.
          ENDIF.
        ENDIF.

      WHEN C_ITEM_TABLE_2.
        ASSIGN IR_OLD_RECORD->* TO <ITM2_OLD>.
        ASSIGN IR_NEW_RECORD->* TO <ITM2_NEW>.
        IF <ITM2_OLD> IS ASSIGNED AND <ITM2_NEW> IS ASSIGNED.
          IF <ITM2_OLD>-DOC_ICU_ID <> <ITM2_NEW>-DOC_ICU_ID.
            APPEND VALUE #( FIELD_NAME = `doc_icu_id` OLD_VALUE = |{ <ITM2_OLD>-DOC_ICU_ID }| NEW_VALUE = |{ <ITM2_NEW>-DOC_ICU_ID }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM2_OLD>-DOC_NAME <> <ITM2_NEW>-DOC_NAME.
            APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ <ITM2_OLD>-DOC_NAME }| NEW_VALUE = |{ <ITM2_NEW>-DOC_NAME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM2_OLD>-DSPLN <> <ITM2_NEW>-DSPLN.
            APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ <ITM2_OLD>-DSPLN }| NEW_VALUE = |{ <ITM2_NEW>-DSPLN }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM2_OLD>-ROLE_PLAY <> <ITM2_NEW>-ROLE_PLAY.
            APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ <ITM2_OLD>-ROLE_PLAY }| NEW_VALUE = |{ <ITM2_NEW>-ROLE_PLAY }| ) TO RT_CHANGES.
          ENDIF.
        ENDIF.

      WHEN C_ITEM_TABLE_3.
        ASSIGN IR_OLD_RECORD->* TO <ITM3_OLD>.
        ASSIGN IR_NEW_RECORD->* TO <ITM3_NEW>.
        IF <ITM3_OLD> IS ASSIGNED AND <ITM3_NEW> IS ASSIGNED.
          IF <ITM3_OLD>-DOC_REF_ID <> <ITM3_NEW>-DOC_REF_ID.
            APPEND VALUE #( FIELD_NAME = `doc_ref_id` OLD_VALUE = |{ <ITM3_OLD>-DOC_REF_ID }| NEW_VALUE = |{ <ITM3_NEW>-DOC_REF_ID }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM3_OLD>-DOC_NAME <> <ITM3_NEW>-DOC_NAME.
            APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ <ITM3_OLD>-DOC_NAME }| NEW_VALUE = |{ <ITM3_NEW>-DOC_NAME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM3_OLD>-DSPLN <> <ITM3_NEW>-DSPLN.
            APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ <ITM3_OLD>-DSPLN }| NEW_VALUE = |{ <ITM3_NEW>-DSPLN }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM3_OLD>-ROLE_PLAY <> <ITM3_NEW>-ROLE_PLAY.
            APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ <ITM3_OLD>-ROLE_PLAY }| NEW_VALUE = |{ <ITM3_NEW>-ROLE_PLAY }| ) TO RT_CHANGES.
          ENDIF.
        ENDIF.

      WHEN C_ITEM_TABLE_4.
        ASSIGN IR_OLD_RECORD->* TO <ITM4_OLD>.
        ASSIGN IR_NEW_RECORD->* TO <ITM4_NEW>.
        IF <ITM4_OLD> IS ASSIGNED AND <ITM4_NEW> IS ASSIGNED.
          IF <ITM4_OLD>-DOC_ID <> <ITM4_NEW>-DOC_ID.
            APPEND VALUE #( FIELD_NAME = `doc_id` OLD_VALUE = |{ <ITM4_OLD>-DOC_ID }| NEW_VALUE = |{ <ITM4_NEW>-DOC_ID }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM4_OLD>-DOC_NAME <> <ITM4_NEW>-DOC_NAME.
            APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ <ITM4_OLD>-DOC_NAME }| NEW_VALUE = |{ <ITM4_NEW>-DOC_NAME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM4_OLD>-DSPLN <> <ITM4_NEW>-DSPLN.
            APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ <ITM4_OLD>-DSPLN }| NEW_VALUE = |{ <ITM4_NEW>-DSPLN }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM4_OLD>-ROLE_PLAY <> <ITM4_NEW>-ROLE_PLAY.
            APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ <ITM4_OLD>-ROLE_PLAY }| NEW_VALUE = |{ <ITM4_NEW>-ROLE_PLAY }| ) TO RT_CHANGES.
          ENDIF.
        ENDIF.

      WHEN C_ITEM_TABLE_5.
        ASSIGN IR_OLD_RECORD->* TO <ITM5_OLD>.
        ASSIGN IR_NEW_RECORD->* TO <ITM5_NEW>.
        IF <ITM5_OLD> IS ASSIGNED AND <ITM5_NEW> IS ASSIGNED.
          IF <ITM5_OLD>-DRUG <> <ITM5_NEW>-DRUG.
            APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = |{ <ITM5_OLD>-DRUG }| NEW_VALUE = |{ <ITM5_NEW>-DRUG }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-ZMATNR <> <ITM5_NEW>-ZMATNR.
            APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = |{ <ITM5_OLD>-ZMATNR }| NEW_VALUE = |{ <ITM5_NEW>-ZMATNR }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-ZMAKTX <> <ITM5_NEW>-ZMAKTX.
            APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = |{ <ITM5_OLD>-ZMAKTX }| NEW_VALUE = |{ <ITM5_NEW>-ZMAKTX }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-MOLECULE <> <ITM5_NEW>-MOLECULE.
            APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = |{ <ITM5_OLD>-MOLECULE }| NEW_VALUE = |{ <ITM5_NEW>-MOLECULE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-DOSE <> <ITM5_NEW>-DOSE.
            APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = |{ <ITM5_OLD>-DOSE }| NEW_VALUE = |{ <ITM5_NEW>-DOSE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-ROUTE <> <ITM5_NEW>-ROUTE.
            APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = |{ <ITM5_OLD>-ROUTE }| NEW_VALUE = |{ <ITM5_NEW>-ROUTE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-FREQ_TIME <> <ITM5_NEW>-FREQ_TIME.
            APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = |{ <ITM5_OLD>-FREQ_TIME }| NEW_VALUE = |{ <ITM5_NEW>-FREQ_TIME }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-ZDATE <> <ITM5_NEW>-ZDATE.
            APPEND VALUE #( FIELD_NAME = `zdate` OLD_VALUE = |{ <ITM5_OLD>-ZDATE }| NEW_VALUE = |{ <ITM5_NEW>-ZDATE }| ) TO RT_CHANGES.
          ENDIF.
          IF <ITM5_OLD>-ZTIME <> <ITM5_NEW>-ZTIME.
            APPEND VALUE #( FIELD_NAME = `ztime` OLD_VALUE = |{ <ITM5_OLD>-ZTIME }| NEW_VALUE = |{ <ITM5_NEW>-ZTIME }| ) TO RT_CHANGES.
          ENDIF.
        ENDIF.

      WHEN OTHERS.
        " Optionally add log for unknown table or do nothing
    ENDCASE.
  ENDMETHOD.

  "--------------------------
  " Header field changes for create
  "--------------------------
  METHOD HDR_FIELD_CHANGES_CREATE.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZPATIENTNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zpatientname` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZPATIENTNAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ddate` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dtime` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DTIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PCSS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `pcss` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PCSS }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DIAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `diag` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DIAG }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CLINICAL_SMRY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `clinical_smry` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLINICAL_SMRY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-COND_PAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `cond_pat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-COND_PAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-REST IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `rest` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-REST }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DIET IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `diet` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DIET }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-FLUID_INTAKE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `fluid_intake` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-FLUID_INTAKE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-OTHER_AVC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `other_avc` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-OTHER_AVC }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-REVIEW IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `review` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-REVIEW }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ATTACH IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `attach` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ATTACH }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SUGG_PLAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `sugg_plan` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-SUGG_PLAN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-OT_NOTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ot_note` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-OT_NOTE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-REAOFADM IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `reaofadm` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-REAOFADM }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PROCE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `proce` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PROCE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-THERAPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `therape` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-THERAPE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ANGIO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `angio` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ANGIO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MED_PAT_COPD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `med_pat_copd` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-MED_PAT_COPD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-CARD_SURG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `card_surg` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CARD_SURG }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ORTHO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ortho` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ORTHO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-SURG_APPEND IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `surg_append` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-SURG_APPEND }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-APPVD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `appvd` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-APPVD }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ATTACHMENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `attachment` OLD_VALUE = `Binary Data Added` NEW_VALUE = `Binary Data Added` ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MIMETYPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `mimetype` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-MIMETYPE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-FILENAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `filename` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-FILENAME }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Header field changes for delete
  "--------------------------
  METHOD HDR_FIELD_CHANGES_DELETE.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZPATIENTNAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zpatientname` OLD_VALUE = |{ IS_DELETE-ZPATIENTNAME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ddate` OLD_VALUE = |{ IS_DELETE-DDATE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dtime` OLD_VALUE = |{ IS_DELETE-DTIME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PCSS IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `pcss` OLD_VALUE = |{ IS_DELETE-PCSS }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DIAG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `diag` OLD_VALUE = |{ IS_DELETE-DIAG }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CLINICAL_SMRY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `clinical_smry` OLD_VALUE = |{ IS_DELETE-CLINICAL_SMRY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-COND_PAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `cond_pat` OLD_VALUE = |{ IS_DELETE-COND_PAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-REST IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `rest` OLD_VALUE = |{ IS_DELETE-REST }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DIET IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `diet` OLD_VALUE = |{ IS_DELETE-DIET }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-FLUID_INTAKE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `fluid_intake` OLD_VALUE = |{ IS_DELETE-FLUID_INTAKE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-OTHER_AVC IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `other_avc` OLD_VALUE = |{ IS_DELETE-OTHER_AVC }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-REVIEW IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `review` OLD_VALUE = |{ IS_DELETE-REVIEW }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ATTACH IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `attach` OLD_VALUE = |{ IS_DELETE-ATTACH }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SUGG_PLAN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `sugg_plan` OLD_VALUE = |{ IS_DELETE-SUGG_PLAN }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-OT_NOTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ot_note` OLD_VALUE = |{ IS_DELETE-OT_NOTE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-REAOFADM IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `reaofadm` OLD_VALUE = |{ IS_DELETE-REAOFADM }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PROCE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `proce` OLD_VALUE = |{ IS_DELETE-PROCE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-THERAPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `therape` OLD_VALUE = |{ IS_DELETE-THERAPE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ANGIO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `angio` OLD_VALUE = |{ IS_DELETE-ANGIO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MED_PAT_COPD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `med_pat_copd` OLD_VALUE = |{ IS_DELETE-MED_PAT_COPD }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-CARD_SURG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `card_surg` OLD_VALUE = |{ IS_DELETE-CARD_SURG }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ORTHO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ortho` OLD_VALUE = |{ IS_DELETE-ORTHO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-SURG_APPEND IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `surg_append` OLD_VALUE = |{ IS_DELETE-SURG_APPEND }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-APPVD IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `appvd` OLD_VALUE = |{ IS_DELETE-APPVD }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ATTACHMENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `attachment` OLD_VALUE = `Binary Data Deleted` NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MIMETYPE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `mimetype` OLD_VALUE = |{ IS_DELETE-MIMETYPE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-FILENAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `filename` OLD_VALUE = |{ IS_DELETE-FILENAME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item1 field changes for create
  "--------------------------
  METHOD ITM1_FIELD_CHANGES_CREATE.
    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ITEMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZMATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZMATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZMAKTX IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZMAKTX }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DRUG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DRUG }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MOLECULE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-MOLECULE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOSE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ROUTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ROUTE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-FREQ_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-FREQ_TIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MEAL_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `meal_time` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-MEAL_TIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DURN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `durn` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DURN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-LAST_GOT_ON IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `last_got_on` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-LAST_GOT_ON }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-NDOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ndose` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-NDOSE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-NOTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `note` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-NOTE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item1 field changes for delete
  "--------------------------
  METHOD ITM1_FIELD_CHANGES_DELETE.
    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = |{ IS_DELETE-ITEMNO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZMATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = |{ IS_DELETE-ZMATNR }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZMAKTX IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = |{ IS_DELETE-ZMAKTX }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DRUG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = |{ IS_DELETE-DRUG }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MOLECULE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = |{ IS_DELETE-MOLECULE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = |{ IS_DELETE-DOSE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ROUTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = |{ IS_DELETE-ROUTE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-FREQ_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = |{ IS_DELETE-FREQ_TIME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MEAL_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `meal_time` OLD_VALUE = |{ IS_DELETE-MEAL_TIME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DURN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `durn` OLD_VALUE = |{ IS_DELETE-DURN }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-LAST_GOT_ON IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `last_got_on` OLD_VALUE = |{ IS_DELETE-LAST_GOT_ON }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-NDOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ndose` OLD_VALUE = |{ IS_DELETE-NDOSE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-NOTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `note` OLD_VALUE = |{ IS_DELETE-NOTE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = |{ IS_DELETE-ZCREATEDAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item2 field changes create
  "--------------------------
  METHOD ITM2_FIELD_CHANGES_CREATE.
    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ITEMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_ICU_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_icu_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_ICU_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_NAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DSPLN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ROLE_PLAY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item2 field changes delete
  "--------------------------
  METHOD ITM2_FIELD_CHANGES_DELETE.
    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = |{ IS_DELETE-ITEMNO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_ICU_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_icu_id` OLD_VALUE = |{ IS_DELETE-DOC_ICU_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ IS_DELETE-DOC_NAME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ IS_DELETE-DSPLN }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ IS_DELETE-ROLE_PLAY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = |{ IS_DELETE-ZCREATEDAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item3 field changes create
  "--------------------------
  METHOD ITM3_FIELD_CHANGES_CREATE.
    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ITEMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_REF_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_ref_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_REF_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_NAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DSPLN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ROLE_PLAY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item3 field changes delete
  "--------------------------
  METHOD ITM3_FIELD_CHANGES_DELETE.
    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = |{ IS_DELETE-ITEMNO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_REF_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_ref_id` OLD_VALUE = |{ IS_DELETE-DOC_REF_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ IS_DELETE-DOC_NAME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ IS_DELETE-DSPLN }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ IS_DELETE-ROLE_PLAY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = |{ IS_DELETE-ZCREATEDAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item4 field changes create
  "--------------------------
  METHOD ITM4_FIELD_CHANGES_CREATE.
    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ITEMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOC_NAME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DSPLN }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ROLE_PLAY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item4 field changes delete
  "--------------------------
  METHOD ITM4_FIELD_CHANGES_DELETE.
    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = |{ IS_DELETE-ITEMNO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_id` OLD_VALUE = |{ IS_DELETE-DOC_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOC_NAME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `doc_name` OLD_VALUE = |{ IS_DELETE-DOC_NAME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DSPLN IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dspln` OLD_VALUE = |{ IS_DELETE-DSPLN }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ROLE_PLAY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `role_play` OLD_VALUE = |{ IS_DELETE-ROLE_PLAY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = |{ IS_DELETE-ZCREATEDAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item5 field changes create
  "--------------------------
  METHOD ITM5_FIELD_CHANGES_CREATE.
    IF IS_CREATE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-CLIENT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-PATIENT_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ADM_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DISCHARGE_ID }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ITEMNO }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZMATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZMATNR }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZMAKTX IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZMAKTX }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DRUG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DRUG }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-MOLECULE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-MOLECULE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-DOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-DOSE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ROUTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ROUTE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-FREQ_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-FREQ_TIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zdate` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZDATE }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ztime` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZTIME }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCREATEDAT }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZCHNGDBY }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLCLLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
    IF IS_CREATE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = `` NEW_VALUE = |{ IS_CREATE-ZLASTCHANGED }| ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.

  "--------------------------
  " Item5 field changes delete
  "--------------------------
  METHOD ITM5_FIELD_CHANGES_DELETE.
    IF IS_DELETE-CLIENT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `client` OLD_VALUE = |{ IS_DELETE-CLIENT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-PATIENT_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `patient_id` OLD_VALUE = |{ IS_DELETE-PATIENT_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ADM_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `adm_id` OLD_VALUE = |{ IS_DELETE-ADM_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DISCHARGE_ID IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `discharge_id` OLD_VALUE = |{ IS_DELETE-DISCHARGE_ID }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ITEMNO IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `itemno` OLD_VALUE = |{ IS_DELETE-ITEMNO }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZMATNR IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmatnr` OLD_VALUE = |{ IS_DELETE-ZMATNR }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZMAKTX IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zmaktx` OLD_VALUE = |{ IS_DELETE-ZMAKTX }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DRUG IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `drug` OLD_VALUE = |{ IS_DELETE-DRUG }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-MOLECULE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `molecule` OLD_VALUE = |{ IS_DELETE-MOLECULE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-DOSE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `dose` OLD_VALUE = |{ IS_DELETE-DOSE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ROUTE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `route` OLD_VALUE = |{ IS_DELETE-ROUTE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-FREQ_TIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `freq_time` OLD_VALUE = |{ IS_DELETE-FREQ_TIME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZDATE IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zdate` OLD_VALUE = |{ IS_DELETE-ZDATE }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZTIME IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ztime` OLD_VALUE = |{ IS_DELETE-ZTIME }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedby` OLD_VALUE = |{ IS_DELETE-ZCREATEDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCREATEDAT IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zcreatedat` OLD_VALUE = |{ IS_DELETE-ZCREATEDAT }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZCHNGDBY IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `ZCHNGDBY` OLD_VALUE = |{ IS_DELETE-ZCHNGDBY }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLCLLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlcllastchanged` OLD_VALUE = |{ IS_DELETE-ZLCLLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
    IF IS_DELETE-ZLASTCHANGED IS NOT INITIAL.
      APPEND VALUE #( FIELD_NAME = `zlastchanged` OLD_VALUE = |{ IS_DELETE-ZLASTCHANGED }| NEW_VALUE = `` ) TO CT_CHANGES.
    ENDIF.
  ENDMETHOD.
  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  METHOD CREATE_HEADER_LOG_ENTRY.
    FIELD-SYMBOLS <LS_SOURCE> TYPE ZIPD_DISCHA_SUMM.
    RS_LOG-CLIENT = SY-MANDT.
    RS_LOG-PATIENT_ID = IV_PATIENT_ID.
    RS_LOG-ADM_ID = IV_ADM_ID.
    RS_LOG-DISCHARGE_ID = IV_DISCHARGE_ID.
    RS_LOG-CHANGING_OPERATION = IV_OPERATION.
    RS_LOG-SESSION_ID = IV_SESSION_ID.
    RS_LOG-CHANGE_COUNT = IV_CHANGE_COUNT.
    ASSIGN IR_DATA->* TO <LS_SOURCE>.
    IF <LS_SOURCE> IS ASSIGNED.
      MOVE-CORRESPONDING <LS_SOURCE> TO RS_LOG.
    ENDIF.
  ENDMETHOD.


  METHOD CREATE_ITEM_LOG_ENTRY.
    FIELD-SYMBOLS <LS_SOURCE> TYPE ANY.
    RS_LOG-CLIENT         = SY-MANDT.
    RS_LOG-PATIENT_ID     = IV_PATIENT_ID.
    RS_LOG-ADM_ID         = IV_ADM_ID.
    RS_LOG-DISCHARGE_ID   = IV_DISCHARGE_ID.
    RS_LOG-ITEMNO         = IV_ITEM.
    RS_LOG-TABLE_NAME     = IV_TABLE_NAME.
    RS_LOG-CHANGING_OPERATION = IV_OPERATION.
    RS_LOG-SESSION_ID     = IV_SESSION_ID.
    RS_LOG-CHANGE_COUNT   = IV_CHANGE_COUNT.
    ASSIGN IR_DATA->* TO <LS_SOURCE>.
    IF <LS_SOURCE> IS ASSIGNED.
      MOVE-CORRESPONDING <LS_SOURCE> TO RS_LOG.
    ENDIF.
  ENDMETHOD.

  METHOD CREATE_FIELD_LOG_ENTRIES.
    DATA: LS_FIELD_LOG TYPE ZDISCH_FIELD_LOG,
          LV_TIMESTAMP TYPE TZNTSTMPS.
    GET TIME STAMP FIELD LV_TIMESTAMP.
    LOOP AT IT_FIELD_CHANGES INTO DATA(LS_CHANGE).
      CLEAR LS_FIELD_LOG.
      LS_FIELD_LOG-CLIENT         = SY-MANDT.
      LS_FIELD_LOG-LOGID          = IV_LOG_ID.
      LS_FIELD_LOG-PATIENT_ID     = IV_PATIENT_ID.
      LS_FIELD_LOG-ADM_ID         = IV_ADM_ID.
      LS_FIELD_LOG-DISCHARGE_ID   = IV_DISCHARGE_ID.
      LS_FIELD_LOG-ITEMNO         = IV_ITEM.
      LS_FIELD_LOG-TABLE_NAME     = IV_TABLE_NAME.
      LS_FIELD_LOG-FIELD_NAME     = LS_CHANGE-FIELD_NAME.
      LS_FIELD_LOG-CHANGING_OPERATION = IV_OPERATION.
      LS_FIELD_LOG-OLD_VALUE      = LS_CHANGE-OLD_VALUE.
      LS_FIELD_LOG-NEW_VALUE      = LS_CHANGE-NEW_VALUE.
      LS_FIELD_LOG-SESSION_ID     = IV_SESSION_ID.
      LS_FIELD_LOG-ZCHANGEAT      = LV_TIMESTAMP.
      LS_FIELD_LOG-ZCHANGEDBY     = SY-UNAME.
      APPEND LS_FIELD_LOG TO RT_FIELD_LOGS.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DIS_AFTMED DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS DRUGMOLECULENAME FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_DIS_AFTMED~DRUGMOLECULENAME.
    METHODS DATETIME FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_DIS_AFTMED~DATETIME.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DIS_AFTMED IMPLEMENTATION.

  METHOD DRUGMOLECULENAME.

    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_DIS_AFTMED
      ALL FIELDS WITH CORRESPONDING #( KEYS )
      RESULT DATA(IT_DIS_SUMM).

    LOOP AT IT_DIS_SUMM INTO DATA(LS_DIS_SUMM).

      SELECT SINGLE * FROM ZVH_DIS_SUMM_DRUG
      WHERE UPPER( PRODUCTSTATUS ) = @LS_DIS_SUMM-DRUG
      AND UPPER( MAKTX ) = @LS_DIS_SUMM-ZMAKTX
      AND MATNR = @LS_DIS_SUMM-ZMATNR
      INTO @DATA(LS_DRUG).

      MODIFY ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
           ENTITY ZHIMS_I_IPD_DIS_AFTMED
           UPDATE FIELDS ( MOLECULE )
           WITH VALUE #( (
                              %KEY        = LS_DIS_SUMM-%KEY
                              %IS_DRAFT   = LS_DIS_SUMM-%IS_DRAFT
*                           zmatnr      = ls_drug-Matnr
*                           zmaktx      = ls_drug-Maktx
                              MOLECULE    = LS_DRUG-MOLECULEDES
                              %CONTROL = VALUE #(

*                           zmatnr     = if_abap_behv=>mk-on
*                           zmaktx     = if_abap_behv=>mk-on
                              MOLECULE   = IF_ABAP_BEHV=>MK-ON
                        ) ) ) .

    ENDLOOP.

  ENDMETHOD.

  METHOD DATETIME.

    DATA: MAPPED_RESP   TYPE RESPONSE FOR MAPPED ZHIMS_I_IPD_DISCH_SUMM,
          FAILED_RESP   TYPE RESPONSE FOR FAILED ZHIMS_I_IPD_DISCH_SUMM,
          REPORTED_RESP TYPE RESPONSE FOR REPORTED ZHIMS_I_IPD_DISCH_SUMM.
*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO DATE DATA(SYS_DATE).


    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DIS_AFTMED  ALL FIELDS WITH
     CORRESPONDING #( KEYS )
    RESULT DATA(IPD_DISCHARGE)
     FAILED DATA(DISCHARGE_FAILED).

    MODIFY ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
   ENTITY ZHIMS_I_IPD_DIS_AFTMED


   UPDATE
   FIELDS ( ZDATE ZTIME ) WITH
     VALUE #( FOR DISCHARGE IN IPD_DISCHARGE (

                   %KEY = DISCHARGE-%KEY
                   %IS_DRAFT = DISCHARGE-%IS_DRAFT

                   ZDATE = SYS_DATE
                   ZTIME = SYSTIME_LOCAL
                   %CONTROL = VALUE #(

                   ZDATE            = IF_ABAP_BEHV=>MK-ON
                   ZTIME            = IF_ABAP_BEHV=>MK-ON
                  ) ) )

     MAPPED MAPPED_RESP
     FAILED FAILED_RESP
     REPORTED  REPORTED_RESP.

  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DISCH_MED DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.

  PRIVATE SECTION.

    METHODS DISCHARGE_SUMM_OUTPUT FOR DETERMINE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_DISCH_MED~DISCHARGE_SUMM_OUTPUT.
    METHODS MOLECULENAME FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_DISCH_MED~MOLECULENAME.

**********************************************************************
    DATA:
    MV_USE_DEST_SRV TYPE ABAP_BOOLEAN.
    METHODS:

      __JSON2ABAP
        IMPORTING
          IR_INPUT_DATA TYPE DATA
        CHANGING
          CR_ABAP_DATA  TYPE DATA.

**********************************************************************

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DISCH_MED IMPLEMENTATION.

  METHOD MOLECULENAME.

    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_MED
    ALL FIELDS WITH CORRESPONDING #( KEYS )
    RESULT DATA(IT_DIS_SUMM).

    LOOP AT IT_DIS_SUMM INTO DATA(LS_DIS_SUMM).

      SELECT SINGLE * FROM ZVH_DIS_SUMM_DRUG
      WHERE UPPER( PRODUCTSTATUS ) = @LS_DIS_SUMM-DRUG
      AND UPPER( MAKTX ) = @LS_DIS_SUMM-ZMAKTX
      AND MATNR = @LS_DIS_SUMM-ZMATNR
      INTO @DATA(LS_DRUG).

      MODIFY ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
           ENTITY ZHIMS_I_IPD_DISCH_MED
           UPDATE FIELDS ( MOLECULE )
           WITH VALUE #( (
                              %KEY        = LS_DIS_SUMM-%KEY
                              %IS_DRAFT   = LS_DIS_SUMM-%IS_DRAFT
*                           zmatnr      = ls_drug-Matnr
*                           zmaktx      = ls_drug-Maktx
                              MOLECULE    = LS_DRUG-MOLECULEDES
                              %CONTROL = VALUE #(

*                           zmatnr     = if_abap_behv=>mk-on
*                           zmaktx     = if_abap_behv=>mk-on
                              MOLECULE   = IF_ABAP_BEHV=>MK-ON
                        ) ) ) .

    ENDLOOP.

  ENDMETHOD.

  METHOD DISCHARGE_SUMM_OUTPUT.

*    TYPES : BEGIN OF ty_discharge_item,
*              tab        TYPE c LENGTH 50,
*              drugs      TYPE zmaktx,
*              dosage     TYPE zdose,
*              route      TYPE zroute,
*              frequency  TYPE c LENGTH 40,
*              relevenace TYPE c LENGTH 40,
*              duration   TYPE zdurn,
*            END OF ty_discharge_item.
*
*    DATA: it_medicine TYPE STANDARD TABLE OF ty_discharge_item,
*          wa_medicine TYPE ty_discharge_item.
*
*    TYPES: BEGIN OF ty_dis_chrg_summ,
*             inp_no         TYPE zadm_id,
*             bed_no         TYPE zbed_id,
*             pat_name       TYPE c LENGTH 80,
*             self           TYPE c LENGTH 30,
*             address        TYPE c LENGTH 100,
*             tel_no         TYPE c LENGTH 13,
*             consult_name   TYPE c LENGTH 200,
*             mang_icu       TYPE c LENGTH 200,
*             refe_con       TYPE c LENGTH 200,
*             pat_code       TYPE zpatient_id,
*             adm_date       TYPE zvdate,
*             adm_time       TYPE ztime,
*             disch_date     TYPE zvdate,
*             disch_time     TYPE ztime,
*             sex            TYPE zgender,
*             age            TYPE zage,
*             patient_condi  TYPE zdiag,
*             clinical_summ  TYPE zdiag,
*             final_dia      TYPE zdiag,
*             diet           TYPE zdiag,
*             fluid_intake   TYPE zdiag,
*             others         TYPE zdiag,
*             rest_con       TYPE zdiag,
*             test_report    TYPE zdiag,
*             otnote         TYPE zdiag,
*             discharge_item TYPE STANDARD TABLE OF ty_discharge_item WITH NON-UNIQUE DEFAULT KEY,
*           END OF ty_dis_chrg_summ.
*
*
*    DATA: wa_dis_chrg_summ TYPE ty_dis_chrg_summ.
*
*    TYPES :
*      BEGIN OF ty_schema_body,
*        xsd_schema  TYPE xstring,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body,
*      BEGIN OF ty_schema_body_in,
*        xsd_schema  TYPE string,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body_in,
*      BEGIN OF ty_template_body,
*        xdp_template        TYPE xstring,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body,
*      BEGIN OF ty_template_body_in,
*        xdp_template        TYPE string,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body_in,
*      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
*      BEGIN OF ty_form_body,
*        form_name   TYPE c LENGTH 30,
*        description TYPE c LENGTH 280,
*        note        TYPE c LENGTH 30,
*      END OF ty_form_body,
*      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
*      BEGIN OF ty_version_history,
*        version_object_id      TYPE string,
*        version_number         TYPE string,
*        is_latest_version      TYPE abap_boolean,
*        last_modification_date TYPE string,
*      END OF ty_version_history,
*      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.
*
*    DATA: rs_form TYPE ty_form_body.
*    DATA: rs_form_rcpt TYPE ty_form_body.
*    DATA: rs_template TYPE ty_template_body.
*    DATA: rs_template_rcpt TYPE ty_template_body.
***********************************************************************
*
*    READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ
*    ALL FIELDS
*    WITH CORRESPONDING #(  keys )
*    RESULT DATA(it_dis_chrg_summ_pdf).
*    READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ BY \_icu
*    ALL FIELDS
*    WITH CORRESPONDING #( it_dis_chrg_summ_pdf )
*    RESULT DATA(it_icu_pdf).
*    READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ BY \_med
*    ALL FIELDS
*    WITH CORRESPONDING #( it_dis_chrg_summ_pdf )
*    RESULT DATA(it_med_pdf).
*    READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ BY \_refdoc
*    ALL FIELDS
*    WITH CORRESPONDING #( it_dis_chrg_summ_pdf )
*    RESULT DATA(it_ref_pdf).
*    READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ BY \_unddoc
*    ALL FIELDS
*    WITH CORRESPONDING #( it_dis_chrg_summ_pdf )
*    RESULT DATA(it_under_pdf).
*
*
*
*    LOOP AT it_dis_chrg_summ_pdf ASSIGNING FIELD-SYMBOL(<fs_dis_chrg_summ_pdf>).
*      SELECT SINGLE zfname, zmname, zlname, zreligion,
*                    zstr_adr,zlocality, zps, zcity, zpin_code, zmob
*                     FROM zpatient_reg
*        WHERE customerid EQ @<fs_dis_chrg_summ_pdf>-patient_id INTO ( @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_religion), @DATA(lv_str_add),
*                                                            @DATA(lv_local), @DATA(lv_ps), @DATA(lv_city), @DATA(lv_pin_code), @DATA(lv_mobile) ).
*
*      CONCATENATE lv_fname lv_mname lv_lname INTO wa_dis_chrg_summ-pat_name SEPARATED BY space.
*      CONCATENATE lv_str_add lv_local lv_ps lv_city lv_pin_code INTO wa_dis_chrg_summ-address SEPARATED BY space.
*
*      SELECT SINGLE zage, alloc_bed,zgender,adm_date,adm_time FROM zipd_adm WHERE adm_id = @<fs_dis_chrg_summ_pdf>-adm_id INTO
*                                  ( @wa_dis_chrg_summ-age, @wa_dis_chrg_summ-bed_no, @wa_dis_chrg_summ-sex, @wa_dis_chrg_summ-adm_date, @wa_dis_chrg_summ-adm_time ).
*
*
*      SELECT SINGLE zdate, ztime FROM zipd_discharge WHERE zdischargeid = @<fs_dis_chrg_summ_pdf>-discharge_id
*                                 INTO ( @wa_dis_chrg_summ-disch_date, @wa_dis_chrg_summ-disch_time ).
*
*      wa_dis_chrg_summ-inp_no  = <fs_dis_chrg_summ_pdf>-adm_id.
**      wa_dis_chrg_summ-self  =
*      wa_dis_chrg_summ-tel_no  = lv_mobile.
*      wa_dis_chrg_summ-pat_code  = <fs_dis_chrg_summ_pdf>-patient_id.
*      wa_dis_chrg_summ-patient_condi  = <fs_dis_chrg_summ_pdf>-cond_pat.
*      wa_dis_chrg_summ-clinical_summ  = <fs_dis_chrg_summ_pdf>-clinical_smry.
*      wa_dis_chrg_summ-final_dia  = <fs_dis_chrg_summ_pdf>-diag.
*      wa_dis_chrg_summ-diet  = <fs_dis_chrg_summ_pdf>-diet.
*      wa_dis_chrg_summ-fluid_intake  = <fs_dis_chrg_summ_pdf>-fluid_intake.
*      wa_dis_chrg_summ-others  = <fs_dis_chrg_summ_pdf>-other_avc.
*      wa_dis_chrg_summ-rest_con  = <fs_dis_chrg_summ_pdf>-rest.
*      wa_dis_chrg_summ-test_report  = <fs_dis_chrg_summ_pdf>-review.
*      wa_dis_chrg_summ-otnote  = <fs_dis_chrg_summ_pdf>-ot_note.
*
*    ENDLOOP.
*
*    LOOP AT it_med_pdf ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
**        wa_medicine-tab  = <fs_med_pdf>-
*      SELECT SINGLE productstatus FROM zphar_mole_group WHERE matnr = @<fs_med_pdf>-zmatnr INTO @wa_medicine-tab.
*      wa_medicine-drugs  = <fs_med_pdf>-zmaktx.
*      wa_medicine-dosage  = <fs_med_pdf>-dose.
*      wa_medicine-duration  = <fs_med_pdf>-durn.
*      wa_medicine-frequency  = <fs_med_pdf>-freq_time.
*      wa_medicine-route  = <fs_med_pdf>-route.
*
*      APPEND wa_medicine TO it_medicine.
*      CLEAR: wa_medicine.
*
*    ENDLOOP.
*
*    DATA: lv_count TYPE i VALUE 1.
*
*    LOOP AT it_under_pdf ASSIGNING FIELD-SYMBOL(<fs_consul>).
*
*      IF lv_count LE 5.
*        IF wa_dis_chrg_summ-consult_name IS INITIAL.
*          wa_dis_chrg_summ-consult_name = <fs_consul>-doc_name.
*        ELSE.
*          CONCATENATE  wa_dis_chrg_summ-consult_name ','  <fs_consul>-doc_name INTO wa_dis_chrg_summ-consult_name SEPARATED BY space.
*        ENDIF.
*        lv_count = lv_count + 1.
*      ENDIF.
*
*    ENDLOOP.
*
*    CLEAR: lv_count.
*
*    LOOP AT it_ref_pdf ASSIGNING FIELD-SYMBOL(<fs_ref_name>).
*
*      IF wa_dis_chrg_summ-refe_con IS INITIAL.
*        wa_dis_chrg_summ-refe_con = <fs_ref_name>-doc_name.
*      ELSE.
*        CONCATENATE  wa_dis_chrg_summ-refe_con ',' <fs_ref_name>-doc_name  INTO wa_dis_chrg_summ-refe_con SEPARATED BY space.
*      ENDIF.
*
*      lv_count = lv_count + 1.
*
*    ENDLOOP.
*
*    CLEAR: lv_count.
*    LOOP AT it_icu_pdf ASSIGNING FIELD-SYMBOL(<fs_icu>).
*      IF lv_count LE 5.
*        IF wa_dis_chrg_summ-mang_icu IS INITIAL.
*          wa_dis_chrg_summ-mang_icu = <fs_icu>-doc_name.
*        ELSE.
*          CONCATENATE wa_dis_chrg_summ-mang_icu ','  <fs_icu>-doc_name INTO wa_dis_chrg_summ-mang_icu SEPARATED BY space.
*        ENDIF.
*
*        lv_count = lv_count + 1.
*      ENDIF.
*
*    ENDLOOP.
*
*    MOVE-CORRESPONDING it_medicine TO wa_dis_chrg_summ-discharge_item.
*
*    DATA: ls_cookies_rcpt TYPE if_web_http_request=>cookies .
*    DATA: base64encoder_rcpt TYPE REF TO cl_web_http_utility.
*    DATA(demo_mode) = abap_false.
*
*    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
*    DATA tpuser TYPE string.
*    DATA tppassword TYPE string.
*
*
*    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
**                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
*                                  ( name = 'x-csrf-token' value = 'fetch' )
**(  name = 'DataServiceVer7sion' value = '2.0' )
*                                  ).
*
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination_rcpt) =
*          cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .
*
*        "adding headers
*        DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
*        lo_web_http_request_rcpt->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'token_type' value = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).
*
*
*        DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
*        DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
*        DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).
*
*
*        DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
*        DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).
*
*        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
*                              ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
*                              ).
*        LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
*          lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
*                                                         i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
*        ENDLOOP.
*        lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).
*
*        "set request method and execute request
*        DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
*        DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
*        DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
*        DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*    SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).
*
*    LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).
*
*      IF sy-tabix EQ 1.
*        SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
*        w_len_rcpt = w_len_rcpt - 1.
**        subtract 1 from W_LEN.
*        DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.
*
*      ENDIF.
*
*    ENDLOOP.
*    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
*
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination2_rcpt) =
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCHAR_SUMM' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .
*
*        "adding headers
*        DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
*        lo_web_http_request2_rcpt->set_header_fields( VALUE #(
*        (  name = if_web_http_header=>authorization value = bearer_token_rcpt )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = if_web_http_header=>accept value = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
*        DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).
*
*
*        DATA lr_data_rcpt TYPE REF TO data.
*        lr_data_rcpt = /ui2/cl_json=>generate(
*          json        = lv_response2_rcpt
*          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*        ).
*        IF lr_data_rcpt IS BOUND.
*          ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
*          __json2abap(
*            EXPORTING
*              ir_input_data = <data_rcpt>
*            CHANGING
*              cr_abap_data  = rs_form_rcpt
*          ).
*
*        ENDIF.
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination3_rcpt) =
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCHAR_SUMM/templates/ZIPD_DISCHAR_SUMM' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .
*
*        "adding headers
*        DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
*        lo_web_http_request3_rcpt->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = bearer_token_rcpt )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'Content-Type' value = 'application/json' )
*         ) ).
*
*        TRY.
*            lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
*          CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).
*
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).
*
*        ENDTRY.
*        DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*    DATA lr_data2_rcpt TYPE REF TO data.
*    lr_data2_rcpt = /ui2/cl_json=>generate(
*      json        = lv_response3_rcpt
*      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*    ).
*    IF lr_data2_rcpt IS BOUND.
*      ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
*      __json2abap(
*        EXPORTING
*          ir_input_data = <data2_rcpt>
*        CHANGING
*          cr_abap_data  = rs_template_rcpt
*      ).
*    ENDIF.
*
*    DATA: lo_xml_conv2 TYPE REF TO cl_sxml_string_writer.
*
*    lo_xml_conv2 = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*
*    CALL TRANSFORMATION ztrans_discharge_summ SOURCE root = wa_dis_chrg_summ  RESULT XML lo_xml_conv2.
*
*    DATA(ls_output2) = lo_xml_conv2->get_output(  ).
*
*    TRY.
*        cl_fp_ads_util=>render_pdf(
*          EXPORTING
*            iv_locale       = 'en_US'
**           iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output2
*            iv_xdp_layout   = rs_template_rcpt-xdp_template
*            is_options      = VALUE #(
*              trace_level = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace_rcpt)
*            ev_pdf          = DATA(lv_pdf_rcpt)
*        ).
*
*      CATCH cx_fp_ads_util.
*        "handle exception
*    ENDTRY.
*
*    <fs_dis_chrg_summ_pdf>-attachment = lv_pdf_rcpt.
*    <fs_dis_chrg_summ_pdf>-mimetype = 'APPLICATION/PDF'.
*
*    CONCATENATE <fs_dis_chrg_summ_pdf>-adm_id '.PDF' INTO <fs_dis_chrg_summ_pdf>-filename.
*
*    MODIFY ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*    ENTITY zhims_i_ipd_disch_summ
*    UPDATE FIELDS (  attachment mimetype filename )
*    WITH CORRESPONDING #( it_dis_chrg_summ_pdf )
*    REPORTED DATA(report_pdf)
*    FAILED DATA(failed_pdf).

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



ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DISCH_SUMM DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_DISCH_SUMM RESULT RESULT.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_IPD_DISCH_SUMM RESULT RESULT.

    METHODS PRINT FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_IPD_DISCH_SUMM~PRINT RESULT RESULT.
    METHODS UPDATIPDBED FOR DETERMINE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_DISCH_SUMM~UPDATIPDBED.
    METHODS MANDATORY_FIELD FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_IPD_DISCH_SUMM~MANDATORY_FIELD.
    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_IPD_DISCH_SUMM RESULT RESULT.
    METHODS SETDATETIME FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_IPD_DISCH_SUMM~SETDATETIME.
    METHODS EARLYNUMBERING_CBA_AFTMED FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_DISCH_SUMM\_AFTMED.
    METHODS EARLYNUMBERING_CBA_REFDOC FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_DISCH_SUMM\_REFDOC.

    METHODS EARLYNUMBERING_CBA_UNDDOC FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_DISCH_SUMM\_UNDDOC.
    METHODS EARLYNUMBERING_CBA_ICU FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_DISCH_SUMM\_ICU.
    METHODS EARLYNUMBERING_CBA_MED FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_IPD_DISCH_SUMM\_MED.

    DATA:
  MV_USE_DEST_SRV TYPE ABAP_BOOLEAN.
    METHODS:
*      __CLOSE_REQUEST,
*      __CONV_PATH
*        IMPORTING
*                  IV_PATH        TYPE STRING
*        RETURNING VALUE(RV_PATH) TYPE STRING,
*      __GET_REQUEST
*        RETURNING VALUE(RO_REQUEST) TYPE REF TO IF_WEB_HTTP_REQUEST,
      __JSON2ABAP
        IMPORTING
          IR_INPUT_DATA TYPE DATA
        CHANGING
          CR_ABAP_DATA  TYPE DATA.

ENDCLASS.

CLASS LHC_ZHIMS_I_IPD_DISCH_SUMM IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.
    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDDISHS'
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).

    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
          ENTITY ZHIMS_I_IPD_DISCH_SUMM ALL FIELDS WITH
          CORRESPONDING #( KEYS ) RESULT DATA(LT_DISCH).

    LOOP AT LT_DISCH INTO DATA(LS_DISCH).

      SELECT SINGLE * FROM ZIPD_DISWARD
      WHERE PATIENTID = @LS_DISCH-PATIENT_ID
      AND ADMISSIONID = @LS_DISCH-ADM_ID
*      AND dischargeid = @ls_disch-Zdischargeid
      INTO @DATA(LS_DISWARD).

      SELECT SINGLE * FROM ZIPD_DISCHA_SUMM WHERE ADM_ID = @LS_DISCH-ADM_ID
      AND DISCHARGE_ID = @LS_DISCH-DISCHARGE_ID AND PATIENT_ID = @LS_DISCH-PATIENT_ID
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
    %ACTION-PRINT  = COND #( WHEN LS_DISCH-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
*                                  AND ls_auth-readflag = abap_true
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
    ) TO RESULT.

      CLEAR: LS_DISCH, LS_DISWARD.
    ENDLOOP.

  ENDMETHOD.

  METHOD PRINT.
    TYPES : BEGIN OF TY_DISCHARGE_ITEM,
              TAB        TYPE C LENGTH 50,
              DRUGS      TYPE ZMOLECULEDES,
              DOSAGE     TYPE ZDOSE,
              ROUTE      TYPE ZROUTE,
              FREQUENCY  TYPE C LENGTH 70,
              RELEVENACE TYPE C LENGTH 40,
              DURATION   TYPE C LENGTH 50,
            END OF TY_DISCHARGE_ITEM.

    TYPES : BEGIN OF TY_DISCHARGE_ITEM2,
              TAB2       TYPE C LENGTH 50,
              DRUGS2     TYPE ZMOLECULEDES,
              DOSAGE2    TYPE ZDOSE,
              ROUTE2     TYPE ZROUTE,
              FREQUENCY2 TYPE C LENGTH 70,
              DATE       TYPE ZDATE,
              TIME       TYPE ZTIME,
            END OF TY_DISCHARGE_ITEM2.

    TYPES: BEGIN OF TY_FINALITEM,
             FINAL_DIA TYPE ZIPD_DISCHA_SUMM-FLUID_INTAKE,
           END OF TY_FINALITEM.

    TYPES: BEGIN OF TY_CLINICITEM,
             CLINIC_SUMM TYPE ZIPD_DISCHA_SUMM-CLINICAL_SMRY,
           END OF TY_CLINICITEM.

    TYPES: BEGIN OF TY_CON_PATITEM,
             CON_PAT TYPE ZIPD_DISCHA_SUMM-COND_PAT,
           END OF TY_CON_PATITEM.

    TYPES: BEGIN OF TY_OTITEM,
             OTNOTE TYPE ZIPD_DISCHA_SUMM-OT_NOTE,
           END OF TY_OTITEM.

    TYPES: BEGIN OF TY_RESTITEM,
             REST TYPE ZIPD_DISCHA_SUMM-REST,
           END OF TY_RESTITEM.

    TYPES: BEGIN OF TY_DIETITEM,
             DIET TYPE ZIPD_DISCHA_SUMM-DIET,
           END OF TY_DIETITEM.

    TYPES: BEGIN OF TY_FLUIDITEM,
             FLUID_INTAKE TYPE ZIPD_DISCHA_SUMM-FLUID_INTAKE,
           END OF TY_FLUIDITEM.

    TYPES: BEGIN OF TY_OTHERITEM,
             OTHERS TYPE ZIPD_DISCHA_SUMM-OT_NOTE,
           END OF TY_OTHERITEM.

    DATA: IT_MEDICINE  TYPE STANDARD TABLE OF TY_DISCHARGE_ITEM,
          WA_MEDICINE  TYPE TY_DISCHARGE_ITEM,
          IT_MEDICINE2 TYPE STANDARD TABLE OF TY_DISCHARGE_ITEM2,
          WA_MEDICINE2 TYPE TY_DISCHARGE_ITEM2.

    DATA: IT_FINALITEM   TYPE STANDARD TABLE OF TY_FINALITEM,
          WA_FINALITEM   TYPE TY_FINALITEM,
          IT_CLINICITEM  TYPE STANDARD TABLE OF TY_CLINICITEM,
          WA_CLINICITEM  TYPE TY_CLINICITEM,
          IT_CON_PATITEM TYPE STANDARD TABLE OF TY_CON_PATITEM,
          WA_CON_PATITEM TYPE TY_CON_PATITEM,
          IT_OTITEM      TYPE STANDARD TABLE OF TY_OTITEM,
          WA_OTITEM      TYPE TY_OTITEM,
          IT_RESTITEM    TYPE STANDARD TABLE OF TY_RESTITEM,
          WA_RESTITEM    TYPE TY_RESTITEM,
          IT_DIETITEM    TYPE STANDARD TABLE OF TY_DIETITEM,
          WA_DIETITEM    TYPE TY_DIETITEM,
          IT_FLUIDITEM   TYPE STANDARD TABLE OF TY_FLUIDITEM,
          WA_FLUIDITEM   TYPE TY_FLUIDITEM,
          IT_OTHERITEM   TYPE STANDARD TABLE OF TY_OTHERITEM,
          WA_OTHERITEM   TYPE TY_OTHERITEM.

    TYPES: BEGIN OF TY_DIS_CHRG_SUMM,
             DIS_TYPE           TYPE C LENGTH 40,
             INP_NO             TYPE ZADM_ID,
             BED_NO             TYPE ZBED_ID,
             PAT_NAME           TYPE C LENGTH 80,
             SELF               TYPE C LENGTH 30,
             ADDRESS            TYPE C LENGTH 100,
             TEL_NO             TYPE C LENGTH 13,
             CONSULT_NAME       TYPE C LENGTH 200,
             MANG_ICU           TYPE C LENGTH 200,
             REFE_CON           TYPE C LENGTH 200,
             PAT_CODE           TYPE ZPATIENT_ID,
             ADM_DATE           TYPE ZVDATE,
             ADM_TIME           TYPE ZTIME,
             DISCH_DATE         TYPE ZVDATE,
             DISCH_TIME         TYPE ZTIME,
             SEX                TYPE ZGENDER,
             AGE                TYPE C LENGTH 40,
             PATIENT_CONDI_TEXT TYPE C LENGTH 50,
             PATIENT_CONDI      TYPE ZIPD_DISCHA_SUMM-COND_PAT,
             CLINICAL_SUMM_TEXT TYPE C LENGTH 30,
             CLINICAL_SUMM      TYPE ZIPD_DISCHA_SUMM-CLINICAL_SMRY,
             FINAL_DIA_TEXT     TYPE C LENGTH 30,
             FINAL_DIA          TYPE ZIPD_DISCHA_SUMM-DIAG,
             READM_TXT          TYPE C LENGTH 50,
             READM              TYPE ZIPD_DISCHA_SUMM-REAOFADM,
             PROCE_TXT          TYPE C LENGTH 50,
             PROCE              TYPE ZIPD_DISCHA_SUMM-PROCE,
             DIET_TEXT          TYPE C LENGTH 30,
             DIET               TYPE ZIPD_DISCHA_SUMM-DIET,
             FLUID_INTAKE_TEXT  TYPE C LENGTH 30,
             FLUID_INTAKE       TYPE ZIPD_DISCHA_SUMM-FLUID_INTAKE,
             OTHERS_TEXT        TYPE C LENGTH 30,
             OTHERS             TYPE ZIPD_DISCHA_SUMM-OTHER_AVC,
             REST_CON_TEXT      TYPE C LENGTH 30,
             REST_CON           TYPE ZIPD_DISCHA_SUMM-REST,
             THERAPE_TXT        TYPE C LENGTH 50,
             THERAPE            TYPE ZIPD_DISCHA_SUMM-THERAPE,
             DR_APPOINT1        TYPE C LENGTH 40,
             TEST_REPORT        TYPE ZDIAG,
             FOLLOW_UP1         TYPE C LENGTH 40,
             FOLLOW_UP2         TYPE ZDIAG,
             DR_APPOINT2        TYPE C LENGTH 40,
             REMARKS            TYPE ZDIAG,
             ANGTXT             TYPE STRING,
             ANG_VAL            TYPE STRING,

             MEDITXT            TYPE STRING,
             MEDI_VAL           TYPE STRING,
             CARDTXT            TYPE STRING,
             CARD_VAL           TYPE STRING,
             ORTHOTXT           TYPE STRING,
             ORTHO_VAL          TYPE STRING,
             SURGTXT            TYPE STRING,
             SUGR_VAL           TYPE STRING,
             GYNTXT             TYPE STRING,
             GYN_VAL            TYPE STRING,
             ONCOTXT            TYPE STRING,
             ONCO_VAL           TYPE STRING,
             NEWBTXT            TYPE STRING,
             NEWB_VAL           TYPE STRING,
             PEDITXT            TYPE STRING,
             PEDI_VAL           TYPE STRING,
             OT_NOTE_TEXT       TYPE C LENGTH 30,
             OTNOTE             TYPE ZIPD_DISCHA_SUMM-OT_NOTE,
             MEDICINE2TXT       TYPE C LENGTH 50,
             DISCHARGE_ITEM     TYPE STANDARD TABLE OF TY_DISCHARGE_ITEM WITH NON-UNIQUE DEFAULT KEY,
             DISCHARGE_ITEM2    TYPE STANDARD TABLE OF TY_DISCHARGE_ITEM2 WITH NON-UNIQUE DEFAULT KEY,
           END OF TY_DIS_CHRG_SUMM.


    DATA: WA_DIS_CHRG_SUMM TYPE TY_DIS_CHRG_SUMM.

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
      TT_TEMPLATES TYPE STANDARD TABLE OF TY_TEMPLATE_BODY WITH KEY TEMPLATE_NAME,
      BEGIN OF TY_FORM_BODY,
        FORM_NAME   TYPE C LENGTH 30,
        DESCRIPTION TYPE C LENGTH 280,
        NOTE        TYPE C LENGTH 30,
      END OF TY_FORM_BODY,
      TT_FORMS TYPE STANDARD TABLE OF TY_FORM_BODY WITH KEY FORM_NAME,
      BEGIN OF TY_VERSION_HISTORY,
        VERSION_OBJECT_ID      TYPE STRING,
        VERSION_NUMBER         TYPE STRING,
        IS_LATEST_VERSION      TYPE ABAP_BOOLEAN,
        LAST_MODIFICATION_DATE TYPE STRING,
      END OF TY_VERSION_HISTORY,
      TT_VERSIONS TYPE STANDARD TABLE OF TY_VERSION_HISTORY WITH KEY VERSION_OBJECT_ID.

    DATA: RS_FORM TYPE TY_FORM_BODY.
    DATA: RS_FORM_RCPT TYPE TY_FORM_BODY.
    DATA: RS_TEMPLATE TYPE TY_TEMPLATE_BODY.
    DATA: RS_TEMPLATE_RCPT TYPE TY_TEMPLATE_BODY.

    DATA: E_MONTHS TYPE I,
          E_DAYS   TYPE I,
          E_YEARS  TYPE I,
          E_YEAR   TYPE STRING,
          E_MONTH  TYPE STRING,
          E_DAY    TYPE STRING.

    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
**********************************************************************

    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM
    ALL FIELDS
    WITH CORRESPONDING #(  KEYS )
    RESULT DATA(IT_DIS_CHRG_SUMM_PDF).
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_ICU
    ALL FIELDS
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    RESULT DATA(IT_ICU_PDF).
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_MED
    ALL FIELDS
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    RESULT DATA(IT_MED_PDF).
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_AFTMED
    ALL FIELDS
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    RESULT DATA(IT_AFTMED_PDF).
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_REFDOC
    ALL FIELDS
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    RESULT DATA(IT_REF_PDF).
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM BY \_UNDDOC
    ALL FIELDS
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    RESULT DATA(IT_UNDER_PDF).



    LOOP AT IT_DIS_CHRG_SUMM_PDF ASSIGNING FIELD-SYMBOL(<FS_DIS_CHRG_SUMM_PDF>).
      SELECT SINGLE ZTITLE, ZFNAME, ZMNAME, ZLNAME, ZRELIGION,
                    ZSTR_ADR,ZLOCALITY, ZPS, ZCITY, ZPIN_CODE, ZMOB, ZGENDER
                     FROM ZPATIENT_REG
        WHERE CUSTOMERID EQ @<FS_DIS_CHRG_SUMM_PDF>-PATIENT_ID INTO (  @DATA(LV_TITLE), @DATA(LV_FNAME), @DATA(LV_MNAME), @DATA(LV_LNAME), @DATA(LV_RELIGION), @DATA(LV_STR_ADD),
                                                            @DATA(LV_LOCAL), @DATA(LV_PS), @DATA(LV_CITY), @DATA(LV_PIN_CODE), @DATA(LV_MOBILE), @WA_DIS_CHRG_SUMM-SEX ).

      CONCATENATE LV_TITLE LV_FNAME LV_MNAME LV_LNAME INTO WA_DIS_CHRG_SUMM-PAT_NAME SEPARATED BY SPACE.
      CONCATENATE LV_STR_ADD LV_LOCAL LV_PS LV_CITY LV_PIN_CODE INTO WA_DIS_CHRG_SUMM-ADDRESS SEPARATED BY SPACE.

      SELECT SINGLE ADM_DATE,ADM_TIME FROM ZIPD_ADM WHERE ADM_ID = @<FS_DIS_CHRG_SUMM_PDF>-ADM_ID INTO
                                  ( @WA_DIS_CHRG_SUMM-ADM_DATE, @WA_DIS_CHRG_SUMM-ADM_TIME ).

      SELECT SINGLE *
       FROM ZPATIENT_REG
       WHERE CUSTOMERID EQ @<FS_DIS_CHRG_SUMM_PDF>-PATIENT_ID INTO  @DATA(WA_PAT_REG).
*      data: wa_pat_reg  TYPE zpatient_reg.

*      DATA(obj_class) = NEW zdate_to_age(  ).
*      lv_cdate = sys_date.
*      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      DATA(OBJ_CLASS) = NEW ZDATE_TO_AGE(  ).

      OBJ_CLASS->DATE_TO_AGE( EXPORTING I_FROM_DATE = WA_PAT_REG-ZDOB I_TO_DATE = SYS_DATE IMPORTING E_AGE_YEARS = E_YEARS E_AGE_MONTHS = E_MONTHS E_AGE_DAYS = E_DAYS ).

      E_YEAR = E_YEARS.
      E_MONTH = E_MONTHS.
      E_DAY = E_DAYS.

*      CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_dis_chrg_summ-age SEPARATED BY space.

      IF WA_PAT_REG-ZDOB IS INITIAL.
        SHIFT WA_PAT_REG-ZAGE LEFT DELETING LEADING '0'.
        CONCATENATE WA_PAT_REG-ZAGE WA_PAT_REG-ZAGE_UNIT INTO WA_DIS_CHRG_SUMM-AGE SEPARATED BY SPACE.
      ELSE.

        IF E_YEAR IS INITIAL OR E_MONTH IS INITIAL.
          CONCATENATE E_DAY 'Days' INTO WA_DIS_CHRG_SUMM-AGE SEPARATED BY SPACE.
        ELSEIF E_YEAR IS INITIAL.
          CONCATENATE E_MONTH 'Months' E_DAY 'Days' INTO WA_DIS_CHRG_SUMM-AGE SEPARATED BY SPACE.
        ELSE.
          CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_DIS_CHRG_SUMM-AGE SEPARATED BY SPACE.

        ENDIF.

      ENDIF.

      SELECT SINGLE CURRENTBED1 FROM ZMIS_BED_ALLOCATION_C WHERE ADMID = @<FS_DIS_CHRG_SUMM_PDF>-ADM_ID
      INTO @DATA(LV_BED).
      SELECT SINGLE ALLOC_BED FROM ZIPD_ADM
      WHERE ADM_ID = @<FS_DIS_CHRG_SUMM_PDF>-ADM_ID
      INTO @DATA(LV_ADM_BED).

      DATA LV_CURRBED TYPE ZALLOC_BED.
      IF LV_BED IS NOT INITIAL.
        LV_CURRBED = LV_BED.
      ELSE.
        LV_CURRBED = LV_ADM_BED.
      ENDIF.

      WA_DIS_CHRG_SUMM-BED_NO = LV_CURRBED.
*      SHIFT wa_dis_chrg_summ-age
*      SELECT SINGLE zdate, ztime FROM zipd_discharge WHERE zadmissionid = @<fs_dis_chrg_summ_pdf>-adm_id
*                                 INTO ( @wa_dis_chrg_summ-disch_date, @wa_dis_chrg_summ-disch_time ).

      SELECT SINGLE ZDISCHARGEDESC FROM ZIPD_DISCHARGE
      WHERE ZADMISSIONID = @<FS_DIS_CHRG_SUMM_PDF>-ADM_ID
      INTO @DATA(LV_DISTYPE).

      IF LV_DISTYPE = 'Expired'.
        WA_DIS_CHRG_SUMM-DIS_TYPE = 'Death'.
      ELSE.
        WA_DIS_CHRG_SUMM-DIS_TYPE = LV_DISTYPE.
      ENDIF.


      WA_DIS_CHRG_SUMM-DISCH_DATE = <FS_DIS_CHRG_SUMM_PDF>-DDATE.
      WA_DIS_CHRG_SUMM-DISCH_TIME = <FS_DIS_CHRG_SUMM_PDF>-DTIME.

      WA_DIS_CHRG_SUMM-INP_NO  = <FS_DIS_CHRG_SUMM_PDF>-ADM_ID.
*      wa_dis_chrg_summ-self  =
      WA_DIS_CHRG_SUMM-TEL_NO  = LV_MOBILE.
      WA_DIS_CHRG_SUMM-PAT_CODE  = <FS_DIS_CHRG_SUMM_PDF>-PATIENT_ID.
      ""'""""""""" Parient Condition"""""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-COND_PAT IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-PATIENT_CONDI_TEXT = 'Condition of the Patient at Discharge'.
        WA_DIS_CHRG_SUMM-PATIENT_CONDI  = <FS_DIS_CHRG_SUMM_PDF>-COND_PAT.
      ENDIF.


      """"""""""""""""" Clinic Summary """"""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-CLINICAL_SMRY IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-CLINICAL_SUMM_TEXT = 'Clinical Summary'.
        WA_DIS_CHRG_SUMM-CLINICAL_SUMM  = <FS_DIS_CHRG_SUMM_PDF>-CLINICAL_SMRY.
      ENDIF.
      """""""""""" Final Diagnosis """""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-DIAG IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-FINAL_DIA_TEXT = 'Final Diagnosis'.
        WA_DIS_CHRG_SUMM-FINAL_DIA = <FS_DIS_CHRG_SUMM_PDF>-DIAG.

      ENDIF.

      """""""""""" Reason for Admission """""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-REAOFADM IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-READM_TXT = 'Reason for Admission, Diagnosis and Co-morbidities'.
        WA_DIS_CHRG_SUMM-READM = <FS_DIS_CHRG_SUMM_PDF>-REAOFADM.

      ENDIF.

      """""""""""" Procedure Performed """""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-PROCE IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-PROCE_TXT = 'Diagnostic and Therapeutic Procedures Performed'.
        WA_DIS_CHRG_SUMM-PROCE = <FS_DIS_CHRG_SUMM_PDF>-PROCE.

      ENDIF.

      """"""""""""""""" Diet """""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-DIET IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-DIET_TEXT = 'Diet'.
        WA_DIS_CHRG_SUMM-DIET = <FS_DIS_CHRG_SUMM_PDF>-DIET.
      ENDIF.


      """"""""""" Fluid Intake """""""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-FLUID_INTAKE IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-FLUID_INTAKE_TEXT = 'Fluid Intake'.
        WA_DIS_CHRG_SUMM-FLUID_INTAKE = <FS_DIS_CHRG_SUMM_PDF>-FLUID_INTAKE.

      ENDIF.

      """""""""""" Other """""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-OTHER_AVC IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-OTHERS_TEXT = 'Other(s)'.
        WA_DIS_CHRG_SUMM-OTHERS = <FS_DIS_CHRG_SUMM_PDF>-OTHER_AVC.

      ENDIF.

      """"""""""""""" Rest """""""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-REST IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-REST_CON_TEXT = 'Rest'.
        WA_DIS_CHRG_SUMM-REST_CON = <FS_DIS_CHRG_SUMM_PDF>-REST.

      ENDIF.

      """""""""""""" OT Note """""""""""
      IF <FS_DIS_CHRG_SUMM_PDF>-OT_NOTE IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-OT_NOTE_TEXT = 'OT Note'.
        WA_DIS_CHRG_SUMM-OTNOTE = <FS_DIS_CHRG_SUMM_PDF>-OT_NOTE.

      ENDIF.

      WA_DIS_CHRG_SUMM-MEDICINE2TXT = 'Medicine At The Time of Discharge'.

      IF <FS_DIS_CHRG_SUMM_PDF>-REVIEW IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-DR_APPOINT1 = 'Review With'.
        WA_DIS_CHRG_SUMM-TEST_REPORT  = <FS_DIS_CHRG_SUMM_PDF>-REVIEW.
      ENDIF.

      IF <FS_DIS_CHRG_SUMM_PDF>-ATTACH IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-FOLLOW_UP1 = 'Attachment'.
        WA_DIS_CHRG_SUMM-FOLLOW_UP2  = <FS_DIS_CHRG_SUMM_PDF>-ATTACH.
      ENDIF.

      IF <FS_DIS_CHRG_SUMM_PDF>-SUGG_PLAN IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-DR_APPOINT2 = 'Suggested Plan/Remarks'.
        WA_DIS_CHRG_SUMM-REMARKS  = <FS_DIS_CHRG_SUMM_PDF>-SUGG_PLAN.
      ENDIF.

      IF <FS_DIS_CHRG_SUMM_PDF>-THERAPE IS NOT INITIAL.
        WA_DIS_CHRG_SUMM-THERAPE_TXT = 'Therapeutic equipment at the time of discharge'.
        WA_DIS_CHRG_SUMM-THERAPE = <FS_DIS_CHRG_SUMM_PDF>-THERAPE.
      ENDIF.

    ENDLOOP.

    SORT: IT_AFTMED_PDF BY ITEMNO ASCENDING.
    LOOP AT IT_AFTMED_PDF ASSIGNING FIELD-SYMBOL(<FS_AFTMED_PDF>).
*        wa_medicine-tab  = <fs_med_pdf>-
*      SELECT SINGLE productstatus FROM zphar_mole_group WHERE matnr = @<fs_med_pdf>-zmatnr INTO @wa_medicine-tab.
      WA_MEDICINE2-TAB2 = <FS_AFTMED_PDF>-DRUG.
*      wa_medicine2-relevenace  = <fs_aftmed_pdf>-meal_time.
      WA_MEDICINE2-DRUGS2  = <FS_AFTMED_PDF>-MOLECULE.
      WA_MEDICINE2-DOSAGE2  = <FS_AFTMED_PDF>-DOSE.
*      wa_medicine2-duration  = <fs_med_pdf>-durn.
      WA_MEDICINE2-FREQUENCY2  = <FS_AFTMED_PDF>-FREQ_TIME.
      WA_MEDICINE2-ROUTE2  = <FS_AFTMED_PDF>-ROUTE.
      WA_MEDICINE2-DATE = <FS_AFTMED_PDF>-ZDATE.
      WA_MEDICINE2-TIME = <FS_AFTMED_PDF>-ZTIME.

      APPEND WA_MEDICINE2 TO IT_MEDICINE2.
      CLEAR: WA_MEDICINE2.

    ENDLOOP.

    SORT: IT_MED_PDF BY ITEMNO ASCENDING.
    LOOP AT IT_MED_PDF ASSIGNING FIELD-SYMBOL(<FS_MED_PDF>).
*        wa_medicine-tab  = <fs_med_pdf>-
*      SELECT SINGLE productstatus FROM zphar_mole_group WHERE matnr = @<fs_med_pdf>-zmatnr INTO @wa_medicine-tab.
      WA_MEDICINE-TAB = <FS_MED_PDF>-DRUG.
      WA_MEDICINE-RELEVENACE  = <FS_MED_PDF>-MEAL_TIME.
      WA_MEDICINE-DRUGS  = <FS_MED_PDF>-MOLECULE.
      WA_MEDICINE-DOSAGE  = <FS_MED_PDF>-DOSE.
      WA_MEDICINE-DURATION  = <FS_MED_PDF>-DURN.
      WA_MEDICINE-FREQUENCY  = <FS_MED_PDF>-FREQ_TIME.
      WA_MEDICINE-ROUTE  = <FS_MED_PDF>-ROUTE.

      APPEND WA_MEDICINE TO IT_MEDICINE.
      CLEAR: WA_MEDICINE.

    ENDLOOP.

    DATA: LV_COUNT TYPE I VALUE 1.

    SORT: IT_UNDER_PDF BY ITEMNO ASCENDING.
    LOOP AT IT_UNDER_PDF ASSIGNING FIELD-SYMBOL(<FS_CONSUL>).

      IF LV_COUNT LE 5.
        IF WA_DIS_CHRG_SUMM-CONSULT_NAME IS INITIAL.
          WA_DIS_CHRG_SUMM-CONSULT_NAME = <FS_CONSUL>-DOC_NAME.
        ELSE.
          CONCATENATE  WA_DIS_CHRG_SUMM-CONSULT_NAME ','  <FS_CONSUL>-DOC_NAME INTO WA_DIS_CHRG_SUMM-CONSULT_NAME SEPARATED BY SPACE.
        ENDIF.
        LV_COUNT = LV_COUNT + 1.
      ENDIF.


    ENDLOOP.
    CLEAR: LV_COUNT.

    SORT: IT_REF_PDF BY ITEMNO ASCENDING.
    LOOP AT IT_REF_PDF ASSIGNING FIELD-SYMBOL(<FS_REF_NAME>).

      IF LV_COUNT LE 5.
        IF WA_DIS_CHRG_SUMM-REFE_CON IS INITIAL.
          WA_DIS_CHRG_SUMM-REFE_CON = <FS_REF_NAME>-DOC_NAME.
        ELSE.
          CONCATENATE  WA_DIS_CHRG_SUMM-REFE_CON ',' <FS_REF_NAME>-DOC_NAME  INTO WA_DIS_CHRG_SUMM-REFE_CON SEPARATED BY SPACE.
        ENDIF.

        LV_COUNT = LV_COUNT + 1.
      ENDIF.

    ENDLOOP.

    CLEAR: LV_COUNT.
    SORT: IT_ICU_PDF BY ITEMNO ASCENDING.
    LOOP AT IT_ICU_PDF ASSIGNING FIELD-SYMBOL(<FS_ICU>).
      IF LV_COUNT LE 5.
        IF WA_DIS_CHRG_SUMM-MANG_ICU IS INITIAL.
          WA_DIS_CHRG_SUMM-MANG_ICU = <FS_ICU>-DOC_NAME.
        ELSE.
          CONCATENATE WA_DIS_CHRG_SUMM-MANG_ICU ','  <FS_ICU>-DOC_NAME INTO WA_DIS_CHRG_SUMM-MANG_ICU SEPARATED BY SPACE.
        ENDIF.

        LV_COUNT = LV_COUNT + 1.
      ENDIF.

    ENDLOOP.
    IF <FS_DIS_CHRG_SUMM_PDF>-ANGIO         = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-ANGTXT   = '[]For Angiography/Angioplasty'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-MED_PAT_COPD  = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-MEDITXT  = '[ ]For Medical patients like DM, HTN, COPD, Sepsis etc.'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-CARD_SURG     = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-CARDTXT  = '[ ]For Cardiac surgeries'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-ORTHO         = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-ORTHOTXT = '[ ]For Orthopedic cases'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-SURG_APPEND   = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-SURGTXT  = '[ ]For surgeries like Appendicectomy, Cholecystectomy, Hernia operation, Lumpectomy, Hysterectomy, Laparotomy'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-NEWBORN       = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-NEWBTXT  = '[ ]For Newborn'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-PEADIATRIC    = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-PEDITXT  = '[ ]For Pediatrics'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-GYNEA         = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-GYNTXT   = '[ ]For Gynaecology/Obstetrics'.
    ENDIF.
    IF <FS_DIS_CHRG_SUMM_PDF>-ONCO         = ABAP_TRUE.
      WA_DIS_CHRG_SUMM-ONCOTXT  = '[ ]For Oncology'.
    ENDIF.

*                    wa_dis_chrg_summ-angtxt = 'xyz'.
    MOVE-CORRESPONDING IT_MEDICINE TO WA_DIS_CHRG_SUMM-DISCHARGE_ITEM.
    MOVE-CORRESPONDING IT_MEDICINE2 TO WA_DIS_CHRG_SUMM-DISCHARGE_ITEM2.


    DATA: LS_COOKIES_RCPT TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
    DATA: BASE64ENCODER_RCPT TYPE REF TO CL_WEB_HTTP_UTILITY.
    DATA(DEMO_MODE) = ABAP_FALSE.

    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
    DATA TPUSER TYPE STRING.
    DATA TPPASSWORD TYPE STRING.


    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                  ).


    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION_RCPT) =
          CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(LO_WEB_HTTP_CLIENT_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION_RCPT ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST_RCPT->SET_HEADER_FIELDS( VALUE #(
        (  NAME = 'Authorization' VALUE = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = 'Accept' VALUE = 'application/json' )
        (  NAME = 'token_type' VALUE = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).


        DATA(HTTP_RESPONSE_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
        DATA(HTTP_STATUS_CODE_RCPT) = HTTP_RESPONSE_RCPT->GET_STATUS( ).
        DATA(X_CSRF_TOKEN_RCPT) =  HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( 'x-csrf-token' ).


        DATA(COOKIES_RCPT) = HTTP_RESPONSE_RCPT->GET_COOKIES(  ).
        DATA(HTTP_RESPONSE_BODY_RCPT) =  HTTP_RESPONSE_RCPT->GET_TEXT( ).

        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN_RCPT )
                              ).
        LOOP AT COOKIES_RCPT ASSIGNING FIELD-SYMBOL(<FS_COOKIES_RCPT>).
          LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_RCPT>-NAME I_PATH = <FS_COOKIES_RCPT>-PATH I_VALUE = <FS_COOKIES_RCPT>-VALUE
                                                         I_DOMAIN = <FS_COOKIES_RCPT>-DOMAIN I_EXPIRES = <FS_COOKIES_RCPT>-EXPIRES I_SECURE = <FS_COOKIES_RCPT>-SECURE ).
        ENDLOOP.
        LO_WEB_HTTP_CLIENT_RCPT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).

        "set request method and execute request
        DATA(LO_WEB_HTTP_RESPONSE_RCPT) = LO_WEB_HTTP_CLIENT_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
        DATA(BEARER_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( 'access_token' ).
        DATA(LV_RESPONSE_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_TEXT( ).
        DATA(LV_HEADER_RCPT) = LO_WEB_HTTP_RESPONSE_RCPT->GET_HEADER_FIELD( I_NAME = 'access_token' ).

      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
        "error handling
    ENDTRY.

    SPLIT LV_RESPONSE_RCPT AT ',' INTO TABLE DATA(ITAB_RCPT).

    LOOP AT ITAB_RCPT INTO DATA(LS_TAB_RCPT).

      IF SY-TABIX EQ 1.
        SHIFT LS_TAB_RCPT BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(W_LEN_RCPT) = STRLEN( LS_TAB_RCPT ).
        W_LEN_RCPT = W_LEN_RCPT - 1.
*        subtract 1 from W_LEN.
        DATA(LV_TOKEN_RCPT) = LS_TAB_RCPT+0(W_LEN_RCPT).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' LV_TOKEN_RCPT INTO DATA(BEARER_TOKEN_RCPT) SEPARATED BY SPACE.

      ENDIF.

    ENDLOOP.
    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION2_RCPT) =
          CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCHAR_SUMM' ).

        "create HTTP client by destination
        DATA(LO_WEB_HTTP_CLIENT2_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2_RCPT ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST2_RCPT) = LO_WEB_HTTP_CLIENT2_RCPT->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST2_RCPT->SET_HEADER_FIELDS( VALUE #(
        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN_RCPT )
        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
         ) ).

        "set request method and execute request
        DATA(LO_WEB_HTTP_RESPONSE2_RCPT) = LO_WEB_HTTP_CLIENT2_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
        DATA(LV_RESPONSE2_RCPT) = LO_WEB_HTTP_RESPONSE2_RCPT->GET_TEXT( ).


        DATA LR_DATA_RCPT TYPE REF TO DATA.
        LR_DATA_RCPT = /UI2/CL_JSON=>GENERATE(
          JSON        = LV_RESPONSE2_RCPT
          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
        ).
        IF LR_DATA_RCPT IS BOUND.
          ASSIGN LR_DATA_RCPT->* TO FIELD-SYMBOL(<DATA_RCPT>).
          __JSON2ABAP(
            EXPORTING
              IR_INPUT_DATA = <DATA_RCPT>
            CHANGING
              CR_ABAP_DATA  = RS_FORM_RCPT
          ).

        ENDIF.
      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
        "error handling
    ENDTRY.


    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION3_RCPT) =
          CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_DISCHAR_SUMM/templates/ZIPD_DISCHAR_SUMM' ).

        "create HTTP client by destination
        DATA(LO_WEB_HTTP_CLIENT3_RCPT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3_RCPT ) .

        "adding headers
        DATA(LO_WEB_HTTP_REQUEST3_RCPT) = LO_WEB_HTTP_CLIENT3_RCPT->GET_HTTP_REQUEST( ).
        LO_WEB_HTTP_REQUEST3_RCPT->SET_HEADER_FIELDS( VALUE #(
        (  NAME = 'Authorization' VALUE = BEARER_TOKEN_RCPT )
        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  NAME = 'Accept' VALUE = 'application/json' )
        (  NAME = 'Content-Type' VALUE = 'application/json' )
         ) ).

        TRY.
            LO_WEB_HTTP_REQUEST3_RCPT->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR_RCPT).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(LO_WEB_HTTP_RESPONSE3_RCPT) = LO_WEB_HTTP_CLIENT3_RCPT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT_RCPT).

        ENDTRY.
        DATA(LV_RESPONSE3_RCPT) = LO_WEB_HTTP_RESPONSE3_RCPT->GET_TEXT( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
        "error handling
    ENDTRY.

    DATA LR_DATA2_RCPT TYPE REF TO DATA.
    LR_DATA2_RCPT = /UI2/CL_JSON=>GENERATE(
      JSON        = LV_RESPONSE3_RCPT
      PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
    ).
    IF LR_DATA2_RCPT IS BOUND.
      ASSIGN LR_DATA2_RCPT->* TO FIELD-SYMBOL(<DATA2_RCPT>).
      __JSON2ABAP(
        EXPORTING
          IR_INPUT_DATA = <DATA2_RCPT>
        CHANGING
          CR_ABAP_DATA  = RS_TEMPLATE_RCPT
      ).
    ENDIF.

    DATA: LO_XML_CONV2 TYPE REF TO CL_SXML_STRING_WRITER.

    LO_XML_CONV2 = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).

    CALL TRANSFORMATION ZTRANS_DISCHARGE_SUMM SOURCE ROOT = WA_DIS_CHRG_SUMM  RESULT XML LO_XML_CONV2.
*    CALL TRANSFORMATION zipd_summ_dischar SOURCE root = wa_dis_chrg_summ  RESULT XML lo_xml_conv2.

    DATA(LS_OUTPUT2) = LO_XML_CONV2->GET_OUTPUT(  ).

    TRY.
        CL_FP_ADS_UTIL=>RENDER_PDF(
          EXPORTING
            IV_LOCALE       = 'en_US'
*           iv_pq_name      = 'PRINT_QUEUE'
            IV_XML_DATA     = LS_OUTPUT2
            IV_XDP_LAYOUT   = RS_TEMPLATE_RCPT-XDP_TEMPLATE
            IS_OPTIONS      = VALUE #(
              TRACE_LEVEL = 2 "Use 0 in production environment
            )
          IMPORTING
            EV_TRACE_STRING = DATA(LV_TRACE_RCPT)
            EV_PDF          = DATA(LV_PDF_RCPT)
        ).

      CATCH CX_FP_ADS_UTIL.
        "handle exception
    ENDTRY.

    <FS_DIS_CHRG_SUMM_PDF>-ATTACHMENT = LV_PDF_RCPT.
    <FS_DIS_CHRG_SUMM_PDF>-MIMETYPE = 'APPLICATION/PDF'.

    CONCATENATE <FS_DIS_CHRG_SUMM_PDF>-ADM_ID '.PDF' INTO <FS_DIS_CHRG_SUMM_PDF>-FILENAME.

    MODIFY ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM
    UPDATE FIELDS (  ATTACHMENT MIMETYPE FILENAME )
    WITH CORRESPONDING #( IT_DIS_CHRG_SUMM_PDF )
    REPORTED DATA(REPORT_PDF)
    FAILED DATA(FAILED_PDF).

*    "Read changed data for action result
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
      ENTITY ZHIMS_I_IPD_DISCH_SUMM
      ALL FIELDS WITH
      CORRESPONDING #( KEYS )
      RESULT DATA(DIS).

    RESULT = VALUE #( FOR DISS IN DIS
             ( %TKY   = DISS-%TKY
               %PARAM = DISS ) ).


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
**************************************************************************************************************************
  METHOD UPDATIPDBED.
*  DATA: ls_bed_item   TYPE zipd_bed_id=>tys_zhims_c_ipd_bed_itemtype.
*    DATA(obj_upd) = NEW zcl_ipd_bed_api_handler(  )  .
*
*
*  READ ENTITIES OF zhims_i_ipd_disch_summ IN LOCAL MODE
*  ENTITY zhims_i_ipd_disch_summ ALL FIELDS WITH
*  CORRESPONDING #( keys )
*  RESULT DATA(lt_summ).
*  LOOP AT lt_summ INTO DATA(ls_summ).
*        SELECT  MAX( sl_no ) FROM zipd_bed_item
*        WHERE adm_id = @ls_summ-adm_id
*        AND patient_id = @ls_summ-patient_id
*        INTO @DATA(max_slno).
*
*        SELECT SINGLE * FROM zipd_bed_item
*        WHERE adm_id = @ls_summ-adm_id
*        AND patient_id = @ls_summ-patient_id
*        AND sl_no = @max_slno
*        INTO  @DATA(ls_dis_summ).
*
*       ls_bed_item-patient_id       =  ls_dis_summ-patient_id       .
*       ls_bed_item-adm_id           =  ls_dis_summ-adm_id           .
*       ls_bed_item-todt             =  ls_summ-ddate            .
*       ls_bed_item-zlcllastchanged  =  ls_summ-zlcllastchanged  .
*       ls_bed_item-zlastchanged     =  ls_summ-zlastchanged     .
*
*TRY.
*    data(result)  = obj_upd->ipdbeditemcreate( ls_bed_item = ls_bed_item ).
*  CATCH cx_static_check.
*    "handle exception
*ENDTRY.

*  ENDLOOP.




  ENDMETHOD.

  METHOD MANDATORY_FIELD.

    DATA PERMISSION_REQUEST TYPE STRUCTURE FOR PERMISSIONS REQUEST ZHIMS_I_IPD_DISCH_SUMM.
    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_IPD_DISCH_SUMM.
    DATA(DESCRIPTION_PERMISSION_REQUEST) = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA_REF( REF #( PERMISSION_REQUEST-%FIELD ) ) ).
    DATA(COMPONENTS_PERMISSION_REQUEST) = DESCRIPTION_PERMISSION_REQUEST->GET_COMPONENTS(  ).

    LOOP AT COMPONENTS_PERMISSION_REQUEST INTO DATA(COMPONENT_PERMISSION_REQUEST).
      PERMISSION_REQUEST-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    LOOP AT ENTITIES INTO DATA(ENTITY).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY ZHIMS_I_IPD_DISCH_SUMM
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

          APPEND VALUE #( %TKY = ENTITY-%TKY ) TO FAILED-ZHIMS_I_IPD_DISCH_SUMM.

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

          APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_IPD_DISCH_SUMM.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.

    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'IPDDISHS'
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
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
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

  METHOD SETDATETIME.

    DATA: MAPPED_RESP   TYPE RESPONSE FOR MAPPED ZHIMS_I_IPD_DISCH_SUMM,
          FAILED_RESP   TYPE RESPONSE FOR FAILED ZHIMS_I_IPD_DISCH_SUMM,
          REPORTED_RESP TYPE RESPONSE FOR REPORTED ZHIMS_I_IPD_DISCH_SUMM.
*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO DATE DATA(SYS_DATE).


    READ ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
    ENTITY ZHIMS_I_IPD_DISCH_SUMM  ALL FIELDS WITH
     CORRESPONDING #( KEYS )
    RESULT DATA(IPD_DISCHARGE)
     FAILED DATA(DISCHARGE_FAILED).

    MODIFY ENTITIES OF ZHIMS_I_IPD_DISCH_SUMM IN LOCAL MODE
   ENTITY ZHIMS_I_IPD_DISCH_SUMM


   UPDATE
   FIELDS ( DDATE DTIME ) WITH
     VALUE #( FOR DISCHARGE IN IPD_DISCHARGE (

                   %KEY = DISCHARGE-%KEY
                   %IS_DRAFT = DISCHARGE-%IS_DRAFT

                   DDATE = SYS_DATE
                   DTIME = SYSTIME_LOCAL
                   %CONTROL = VALUE #(

                   DDATE            = IF_ABAP_BEHV=>MK-ON
                   DTIME            = IF_ABAP_BEHV=>MK-ON
                  ) ) )

     MAPPED MAPPED_RESP
     FAILED FAILED_RESP
     REPORTED  REPORTED_RESP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_MED.

    SELECT PATIENT_ID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_DIS_MED_DT
      FOR ALL ENTRIES IN @ENTITIES
      WHERE PATIENT_ID = @ENTITIES-PATIENT_ID
         INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENT_ID
       INTO @DATA(LV_SLNO1).

      SORT : LS_FINAL_KEY-%TARGET BY ITEMNO ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENT_ID = LS_FINAL_KEY-PATIENT_ID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_DISCH_MED.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_ICU.

    SELECT PATIENT_ID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_MNG_ICUDT
        FOR ALL ENTRIES IN @ENTITIES
        WHERE PATIENT_ID = @ENTITIES-PATIENT_ID
           INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENT_ID
       INTO @DATA(LV_SLNO1).

      SORT : LS_FINAL_KEY-%TARGET BY ITEMNO ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENT_ID = LS_FINAL_KEY-PATIENT_ID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_MNG_ICU.

      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_REFDOC.

    SELECT PATIENT_ID AS PATID, ITEMNO AS ITEM_NO FROM ZIPD_REF_DOCDT
          FOR ALL ENTRIES IN @ENTITIES
          WHERE PATIENT_ID = @ENTITIES-PATIENT_ID
             INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENT_ID
       INTO @DATA(LV_SLNO1).

      SORT : LS_FINAL_KEY-%TARGET BY ITEMNO ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENT_ID = LS_FINAL_KEY-PATIENT_ID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_REF_DOC.

      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_UNDDOC.

    SELECT PATIENT_ID AS PATID, ITEMNO AS ITEM_NO FROM ZADM_UND_DOCDT
          FOR ALL ENTRIES IN @ENTITIES
          WHERE PATIENT_ID = @ENTITIES-PATIENT_ID
             INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENT_ID
       INTO @DATA(LV_SLNO1).

      SORT : LS_FINAL_KEY-%TARGET BY ITEMNO ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENT_ID = LS_FINAL_KEY-PATIENT_ID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_UND_DOC.

      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_AFTMED.

    SELECT PATIENT_ID AS PATID, ITEMNO AS ITEM_NO FROM ZIPDDIS_AFTMEDDT
        FOR ALL ENTRIES IN @ENTITIES
        WHERE PATIENT_ID = @ENTITIES-PATIENT_ID
           INTO TABLE @DATA(LT_TAB).


    DATA(LT_FINAL_KEYS) = ENTITIES.

    LOOP AT LT_FINAL_KEYS INTO DATA(LS_FINAL_KEY) .

      SELECT MAX( ITEM_NO ) FROM @LT_TAB AS ITEMKEYS
       WHERE PATID = @LS_FINAL_KEY-PATIENT_ID
       INTO @DATA(LV_SLNO1).

      SORT : LS_FINAL_KEY-%TARGET BY ITEMNO ASCENDING.
      LOOP AT LS_FINAL_KEY-%TARGET INTO DATA(LS_ITEM1).

        LV_SLNO1 += 1.
        LS_ITEM1-ITEMNO = LV_SLNO1.
        LS_ITEM1-PATIENT_ID = LS_FINAL_KEY-PATIENT_ID.
        APPEND VALUE #( %CID = LS_ITEM1-%CID %IS_DRAFT = LS_ITEM1-%IS_DRAFT %KEY = LS_ITEM1-%KEY )
        TO MAPPED-ZHIMS_I_IPD_DIS_AFTMED.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
