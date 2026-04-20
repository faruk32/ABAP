CLASS LSC_ZHIMS_I_EMR_NRL_TREAT DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.

  PROTECTED SECTION.

    METHODS SAVE_MODIFIED REDEFINITION.

ENDCLASS.

CLASS LSC_ZHIMS_I_EMR_NRL_TREAT IMPLEMENTATION.

  METHOD SAVE_MODIFIED.

    "*-----------------------------------------------------------------------------------
    "* End Of: Log Generation for Normal Emergency Treatment App | Pritam Chattopadhyay
    "*-----------------------------------------------------------------------------------
    DATA: LT_ZEMR_NRL_TREAT  TYPE STANDARD TABLE OF ZEMR_NRL_TREAT,   " Current Table
          LS_ZEMR_NRL_TREAT  TYPE ZEMR_NRL_TREAT,
          LT_EMR_NRL_TRT_LOG TYPE STANDARD TABLE OF ZEMR_NRL_TRT_LOG, " Log Table
          LS_EMR_NRL_TRT_LOG TYPE ZEMR_NRL_TRT_LOG.                   " Log Work-area

    DATA: ZTIME TYPE TZNTSTMPS.          " Time stamp
    DATA: LV_OBJECT            TYPE C LENGTH 10 VALUE 'ZNR_ENTLOG',     " Number Range Obj
          LV_INTERVAL          TYPE C LENGTH 2 VALUE '1',
          LV_QUANTITY          TYPE N LENGTH 20 VALUE '1',
          LV_YEAR              TYPE N LENGTH 4 VALUE 2025,
          LV_NUMBER            TYPE N LENGTH 20,
          LV_RETURNED_QUANTITY TYPE N LENGTH 20.

    DATA: LO_GET_NUMBER TYPE REF TO CL_NUMBERRANGE_BUFFER.
    LO_GET_NUMBER = CL_NUMBERRANGE_BUFFER=>GET_INSTANCE( ).

    "*---------------------- CREATE Logging ------------------------
    IF CREATE-ZHIMS_I_EMR_NRL_TREAT IS NOT INITIAL.
      LT_ZEMR_NRL_TREAT = CORRESPONDING #( CREATE-ZHIMS_I_EMR_NRL_TREAT
                                            MAPPING
*                                              CLIENT        = CLIENT
                                              PATIENTID     = PATIENTID
                                              EMRNO         = EMRNO
                                              PATNAME       = PATNAME
                                              AGE           = AGE
                                              AGEUNIT       = AGEUNIT
                                              GENDER        = GENDER
                                              REL           = REL
                                              REL_PHONE     = RELPHONE
                                              ZADD          = ZADD
                                              ZREL_ADD      = ZRELADD
                                              ZDATE         = ZDATE
                                              ZTIME         = ZTIME
                                              ATTEND_DOC    = ATTENDDOC
                                              BROUGHT       = BROUGHT
                                              ADM_UND1      = ADMUND1
                                              ADM_UND2      = ADMUND2
                                              ADM_UND3      = ADMUND3
                                              ADM_UND4      = ADMUND4
                                              CATEGORY      = CATEGORY
                                              TRIAGE        = TRIAGE
                                              HTN           = HTN
                                              IHD           = IHD
                                              DM            = DM
                                              CVA           = CVA
                                              AIRWAY        = AIRWAY
                                              ZTEMP         = ZTEMP
                                              ZUNIT         = ZUNIT
                                              HR            = HR
                                              RR            = RR
                                              BP            = BP
                                              SPO2          = SPO2
                                              FOOD_TAKEN    = FOODTAKEN
                                              CVS           = CVS
                                              PA            = PA
                                              CHEST         = CHEST
                                              GCS           = GCS
                                              HOTHER        = HOTHER
                                              ALLERGY       = ALLERGY
                                              LMP           = LMP
                                              PAIN_SCR      = PAINSCR
                                              BLOOD_AGNT    = BLOODAGNT
                                              CBG           = CBG
                                              CNS           = CNS
                                              OTHERS        = OTHERS
                                              INST_NAME     = INSTNAME
                                              PRO_DIAG      = PRODIAG
                                              ADVICE        = ADVICE
                                              CO            = CO
                                              HO            = HO
                                              PAST_HISTORY  = PASTHISTORY
                                              MEDICATION    = MEDICATION
                                              ATTACHMENT    = ATTACHMENT
                                              MIMETYPE      = MIMETYPE
                                              FILENAME      = FILENAME
                                              ZCREATEDBY    = ZCREATEDBY
                                              ZCREATEDAT    = ZCREATEDAT
                                              ZCHNGDBY      = ZCHNGDBY
                                              ZLCLLASTCHANGED = ZLCLLASTCHANGED
                                              ZLASTCHANGED  = ZLASTCHANGED
                                           ).

      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR).
      ENDTRY.

      LOOP AT LT_ZEMR_NRL_TREAT INTO LS_ZEMR_NRL_TREAT.
        GET TIME STAMP FIELD ZTIME.
        MOVE-CORRESPONDING LS_ZEMR_NRL_TREAT TO LS_EMR_NRL_TRT_LOG.
        LS_EMR_NRL_TRT_LOG-LOGID           = LV_NUMBER.
        LS_EMR_NRL_TRT_LOG-ZCHANGEDBY      = SY-UNAME.
        LS_EMR_NRL_TRT_LOG-ZCHANGEAT       = ZTIME.
        LS_EMR_NRL_TRT_LOG-CHANGING_OPER   = 'CREATE'.
        APPEND LS_EMR_NRL_TRT_LOG TO LT_EMR_NRL_TRT_LOG.
      ENDLOOP.

      IF LT_EMR_NRL_TRT_LOG IS NOT INITIAL.
        INSERT ZEMR_NRL_TRT_LOG FROM TABLE @LT_EMR_NRL_TRT_LOG.
      ENDIF.
    ENDIF.

    "*---------------------- UPDATE Logging ------------------------
    IF UPDATE-ZHIMS_I_EMR_NRL_TREAT IS NOT INITIAL.
      LT_ZEMR_NRL_TREAT = CORRESPONDING #( UPDATE-ZHIMS_I_EMR_NRL_TREAT
                                          MAPPING
*                                              CLIENT        = CLIENT
                                              PATIENTID     = PATIENTID
                                              EMRNO         = EMRNO
                                              PATNAME       = PATNAME
                                              AGE           = AGE
                                              AGEUNIT       = AGEUNIT
                                              GENDER        = GENDER
                                              REL           = REL
                                              REL_PHONE     = RELPHONE
                                              ZADD          = ZADD
                                              ZREL_ADD      = ZRELADD
                                              ZDATE         = ZDATE
                                              ZTIME         = ZTIME
                                              ATTEND_DOC    = ATTENDDOC
                                              BROUGHT       = BROUGHT
                                              ADM_UND1      = ADMUND1
                                              ADM_UND2      = ADMUND2
                                              ADM_UND3      = ADMUND3
                                              ADM_UND4      = ADMUND4
                                              CATEGORY      = CATEGORY
                                              TRIAGE        = TRIAGE
                                              HTN           = HTN
                                              IHD           = IHD
                                              DM            = DM
                                              CVA           = CVA
                                              AIRWAY        = AIRWAY
                                              ZTEMP         = ZTEMP
                                              ZUNIT         = ZUNIT
                                              HR            = HR
                                              RR            = RR
                                              BP            = BP
                                              SPO2          = SPO2
                                              FOOD_TAKEN    = FOODTAKEN
                                              CVS           = CVS
                                              PA            = PA
                                              CHEST         = CHEST
                                              GCS           = GCS
                                              HOTHER        = HOTHER
                                              ALLERGY       = ALLERGY
                                              LMP           = LMP
                                              PAIN_SCR      = PAINSCR
                                              BLOOD_AGNT    = BLOODAGNT
                                              CBG           = CBG
                                              CNS           = CNS
                                              OTHERS        = OTHERS
                                              INST_NAME     = INSTNAME
                                              PRO_DIAG      = PRODIAG
                                              ADVICE        = ADVICE
                                              CO            = CO
                                              HO            = HO
                                              PAST_HISTORY  = PASTHISTORY
                                              MEDICATION    = MEDICATION
                                              ATTACHMENT    = ATTACHMENT
                                              MIMETYPE      = MIMETYPE
                                              FILENAME      = FILENAME
                                              ZCREATEDBY    = ZCREATEDBY
                                              ZCREATEDAT    = ZCREATEDAT
                                              ZCHNGDBY      = ZCHNGDBY
                                              ZLCLLASTCHANGED = ZLCLLASTCHANGED
                                              ZLASTCHANGED  = ZLASTCHANGED
                                           ).

      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR_UPDATE).
      ENDTRY.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""Comment for Now
      LOOP AT LT_ZEMR_NRL_TREAT INTO LS_ZEMR_NRL_TREAT.
        GET TIME STAMP FIELD ZTIME.
        MOVE-CORRESPONDING LS_ZEMR_NRL_TREAT to LS_EMR_NRL_TRT_LOG.
        LS_EMR_NRL_TRT_LOG-LOGID           = LV_NUMBER.
        LS_EMR_NRL_TRT_LOG-ZCHANGEDBY      = SY-UNAME.
        LS_EMR_NRL_TRT_LOG-ZCHANGEAT       = ZTIME.
        LS_EMR_NRL_TRT_LOG-CHANGING_OPER   = 'UPDATE'.
        APPEND LS_EMR_NRL_TRT_LOG TO LT_EMR_NRL_TRT_LOG.
      ENDLOOP.

      IF LT_EMR_NRL_TRT_LOG IS NOT INITIAL.
        INSERT ZEMR_NRL_TRT_LOG FROM TABLE @LT_EMR_NRL_TRT_LOG.
      ENDIF.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    ENDIF.

    "*---------------------- DELETE Logging ------------------------
    IF DELETE-ZHIMS_I_EMR_NRL_TREAT IS NOT INITIAL.
      LT_ZEMR_NRL_TREAT = CORRESPONDING #( DELETE-ZHIMS_I_EMR_NRL_TREAT
                                          MAPPING
*                                              CLIENT        = CLIENT
                                              PATIENTID     = PATIENTID
                                              EMRNO         = EMRNO
*                                              PATNAME       = PATNAME
*                                              AGE           = AGE
*                                              AGEUNIT       = AGEUNIT
*                                              GENDER        = GENDER
*                                              REL           = REL
*                                              REL_PHONE     = RELPHONE
*                                              ZADD          = ZADD
*                                              ZREL_ADD      = ZRELADD
*                                              ZDATE         = ZDATE
*                                              ZTIME         = ZTIME
*                                              ATTEND_DOC    = ATTENDDOC
*                                              BROUGHT       = BROUGHT
*                                              ADM_UND1      = ADMUND1
*                                              ADM_UND2      = ADMUND2
*                                              ADM_UND3      = ADMUND3
*                                              ADM_UND4      = ADMUND4
*                                              CATEGORY      = CATEGORY
*                                              TRIAGE        = TRIAGE
*                                              HTN           = HTN
*                                              IHD           = IHD
*                                              DM            = DM
*                                              CVA           = CVA
*                                              AIRWAY        = AIRWAY
*                                              ZTEMP         = ZTEMP
*                                              ZUNIT         = ZUNIT
*                                              HR            = HR
*                                              RR            = RR
*                                              BP            = BP
*                                              SPO2          = SPO2
*                                              FOOD_TAKEN    = FOODTAKEN
*                                              CVS           = CVS
*                                              PA            = PA
*                                              CHEST         = CHEST
*                                              GCS           = GCS
*                                              HOTHER        = HOTHER
*                                              ALLERGY       = ALLERGY
*                                              LMP           = LMP
*                                              PAIN_SCR      = PAINSCR
*                                              BLOOD_AGNT    = BLOODAGNT
*                                              CBG           = CBG
*                                              CNS           = CNS
*                                              OTHERS        = OTHERS
*                                              INST_NAME     = INSTNAME
*                                              PRO_DIAG      = PRODIAG
*                                              ADVICE        = ADVICE
*                                              CO            = CO
*                                              HO            = HO
*                                              PAST_HISTORY  = PASTHISTORY
*                                              MEDICATION    = MEDICATION
*                                              ATTACHMENT    = ATTACHMENT
*                                              MIMETYPE      = MIMETYPE
*                                              FILENAME      = FILENAME
*                                              ZCREATEDBY    = ZCREATEDBY
*                                              ZCREATEDAT    = ZCREATEDAT
*                                              ZCHANGEDBY    = ZCHNGDBY
*                                              ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                              ZLASTCHANGED  = ZLASTCHANGED
                                           ).

      TRY.
          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
            EXPORTING IV_OBJECT = |{ LV_OBJECT }|
                      IV_INTERVAL = LV_INTERVAL
                      IV_QUANTITY = LV_QUANTITY
            IMPORTING EV_NUMBER = LV_NUMBER
                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERROR_DELETE).
      ENDTRY.

      LOOP AT LT_ZEMR_NRL_TREAT INTO LS_ZEMR_NRL_TREAT.
        GET TIME STAMP FIELD ZTIME.
        MOVE-CORRESPONDING LS_ZEMR_NRL_TREAT TO LS_EMR_NRL_TRT_LOG.
        LS_EMR_NRL_TRT_LOG-LOGID           = LV_NUMBER.
        LS_EMR_NRL_TRT_LOG-ZCHANGEDBY      = SY-UNAME.
        LS_EMR_NRL_TRT_LOG-ZCHANGEAT       = ZTIME.
        LS_EMR_NRL_TRT_LOG-CHANGING_OPER   = 'DELETE'.
        APPEND LS_EMR_NRL_TRT_LOG TO LT_EMR_NRL_TRT_LOG.
      ENDLOOP.

      IF LT_EMR_NRL_TRT_LOG IS NOT INITIAL.
        INSERT ZEMR_NRL_TRT_LOG FROM TABLE @LT_EMR_NRL_TRT_LOG.
      ENDIF.
    ENDIF.

    "*-----------------------------------------------------------------------------------
    "* End Of: Log Generation for Normal Emergency Treatment App | Pritam Chattopadhyay
    "*-----------------------------------------------------------------------------------

  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZHIMS_I_EMR_NRL_TREAT DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    CONSTANTS: C_MIN TYPE I VALUE 10000000,
               C_MAX TYPE I VALUE 19999999.


    METHODS SYS_FIELDS FOR DETERMINE ON MODIFY
      IMPORTING KEYS FOR ZHIMS_I_EMR_NRL_TREAT~SYS_FIELDS.
    METHODS PRINT FOR DETERMINE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_EMR_NRL_TREAT~PRINT.
    METHODS GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_EMR_NRL_TREAT RESULT RESULT.
    METHODS PRINT_EMR FOR MODIFY
      IMPORTING KEYS FOR ACTION ZHIMS_I_EMR_NRL_TREAT~PRINT_EMR.
    METHODS GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
      IMPORTING KEYS REQUEST REQUESTED_FEATURES FOR ZHIMS_I_EMR_NRL_TREAT RESULT RESULT.
    METHODS MANDATORY_FIELD_CHECK FOR VALIDATE ON SAVE
      IMPORTING KEYS FOR ZHIMS_I_EMR_NRL_TREAT~MANDATORY_FIELD_CHECK.
    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_EMR_NRL_TREAT RESULT RESULT.

    METHODS EARLYNUMBERING_CREATE FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_EMR_NRL_TREAT.

    DATA:
  MV_USE_DEST_SRV TYPE ABAP_BOOLEAN.
    METHODS:

      __JSON2ABAP
        IMPORTING
          IR_INPUT_DATA TYPE DATA
        CHANGING
          CR_ABAP_DATA  TYPE DATA.

ENDCLASS.

CLASS LHC_ZHIMS_I_EMR_NRL_TREAT IMPLEMENTATION.


  METHOD SYS_FIELDS.

    DATA: MAPPED_RESP   TYPE RESPONSE FOR MAPPED ZHIMS_I_EMR_NRL_TREAT,
          FAILED_RESP   TYPE RESPONSE FOR FAILED ZHIMS_I_EMR_NRL_TREAT,
          REPORTED_RESP TYPE RESPONSE FOR REPORTED ZHIMS_I_EMR_NRL_TREAT.

    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
    TRY.
        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(SYSTIME).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO DATE DATA(SYSTIME_DATE).


    READ ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
    ENTITY ZHIMS_I_EMR_NRL_TREAT  ALL FIELDS WITH
     CORRESPONDING #( KEYS )
    RESULT DATA(INT_TREAT)
     FAILED DATA(INT_TREAT_READ_FAILED).


    MODIFY ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
   ENTITY ZHIMS_I_EMR_NRL_TREAT

   UPDATE
   FIELDS ( ZDATE ZTIME ) WITH
     VALUE #( FOR EMR IN INT_TREAT (

                   %KEY = EMR-%KEY
                   %IS_DRAFT = EMR-%IS_DRAFT
                   PATIENTID = EMR-PATIENTID
                   EMRNO = EMR-EMRNO
                   ZDATE = SYSTIME_DATE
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

    SELECT SINGLE FROM ZEMR_NRL_TREAT FIELDS MAX( EMRNO ) INTO @DATA(ID_MAX).
    SELECT SINGLE FROM ZEMR_NRL_TREATDT FIELDS MAX( EMRNO ) INTO @DATA(ID_MAX1).
    LOOP AT ENTITIES INTO DATA(ENTITY).

      IF ID_MAX IS INITIAL AND ID_MAX1 IS INITIAL.
        ID_MAX = C_MIN.
      ELSEIF ID_MAX IS INITIAL AND ID_MAX1 IS NOT INITIAL.
        ID_MAX =  ID_MAX1 + 1.
      ELSE.
        IF ENTITY-%IS_DRAFT = IF_ABAP_BEHV=>MK-ON.
          IF ID_MAX1 IS NOT INITIAL AND ID_MAX1 GT ID_MAX.
            ID_MAX = ID_MAX1.
            ID_MAX += 1.
          ELSE.
            ID_MAX += 1.
          ENDIF.
        ELSE.
          ID_MAX += 1.
        ENDIF.
      ENDIF.
*
      ENTITY-EMRNO = ID_MAX.

      APPEND CORRESPONDING #( ENTITY ) TO MAPPED-ZHIMS_I_EMR_NRL_TREAT.

*      IF ID_MAX IS INITIAL.
*        ID_MAX = C_MIN.
*      ELSE.
*        IF ID_MAX1 IS NOT INITIAL AND ID_MAX1 GT ID_MAX.
*          ID_MAX = ID_MAX1.
**        id_max += 1.
*        ELSE.
*          ID_MAX += 1.
*        ENDIF.
*      ENDIF.
*
*      ENTITY-EMRNO = ID_MAX.
**      APPEND CORRESPONDING #( entity )
*      APPEND VALUE #( %CID = ENTITY-%CID %IS_DRAFT = ENTITY-%IS_DRAFT %KEY = ENTITY-%KEY )
*      TO MAPPED-ZHIMS_I_EMR_NRL_TREAT.

    ENDLOOP.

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

  METHOD PRINT.
*
*    TYPES: BEGIN OF ty_xml,
*             emg_bill_no         TYPE zemr_no,
*             patient_name        TYPE zpatient_name,
*             per_address         TYPE zemr_nrl_treat-zadd,
*             curr_address        TYPE zemr_nrl_treat-zrel_add,
*             attn_doc            TYPE zint_dcotor,
*             adm_under1          TYPE zint_dcotor,
*             adm_under2          TYPE zint_dcotor,
*             adm_under3          TYPE zint_dcotor,
*             adm_under4          TYPE zint_dcotor,
*             age                 TYPE zage,
*             sex                 TYPE zemr_nrl_treat-gender,
*             brought_by          TYPE zemr_nrl_treat-brought,
*             relation            TYPE zemr_nrl_treat-rel,
*             phone_no            TYPE zemr_nrl_treat-rel_phone,
*             emg_regn_no         TYPE zemr_no,
*             patient_id          TYPE zpatient_id,
*             temp                TYPE zemr_nrl_treat-ztemp,
*             hr                  TYPE zemr_nrl_treat-hr,
*             rr                  TYPE zemr_nrl_treat-rr,
*             bp                  TYPE zemr_nrl_treat-bp,
*             spo2                TYPE zemr_nrl_treat-spo2,
*             cbg                 TYPE zemr_nrl_treat-cbg,
*             cns                 TYPE zemr_nrl_treat-cns,
*             gcs                 TYPE zemr_nrl_treat-gcs,
*             cvs                 TYPE zemr_nrl_treat-cvs,
*             chest               TYPE zemr_nrl_treat-chest,
*             pa                  TYPE zemr_nrl_treat-pa,
*             allergy_fd          TYPE zemr_nrl_treat-allergy,
*             last_food_taken     TYPE zemr_nrl_treat-food_taken,
*             pain_score          TYPE zemr_nrl_treat-pain_scr,
*             blood_thining_agent TYPE zemr_nrl_treat-blood_agnt,
*             lmp                 TYPE zemr_nrl_treat-lmp,
*             others              TYPE zemr_nrl_treat-others,
*             co                  TYPE zemr_nrl_treat-co,
*             htn                 TYPE zemr_nrl_treat-htn,
*             dm                  TYPE zemr_nrl_treat-dm,
*             ihd                 TYPE zemr_nrl_treat-ihd,
*             cva                 TYPE zemr_nrl_treat-cva,
*             others2             TYPE zemr_nrl_treat-others,
*             prov_diagnosis      TYPE zemr_nrl_treat-pro_diag,
*             investigation       TYPE zemr_nrl_treat-inst_name,
*             advice              TYPE zemr_nrl_treat-advice,
*             medicine            TYPE zemr_nrl_treat-medication,
*             sys_date            TYPE zemr_nrl_treat-zdate,
*             sys_time            TYPE zemr_nrl_treat-ztime,
*             ep                  TYPE zint_dcotor,
*             reg_no              TYPE zemr_nrl_treat-emrno,
*             mob_no              TYPE zemr_nrl_treat-rel_phone,
**             row1       TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
**             row2       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
*           END OF ty_xml.
*
*    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
*          wa_xml TYPE ty_xml.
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
*
*    READ ENTITIES OF zhims_i_emr_nrl_treat IN LOCAL MODE
*      ENTITY zhims_i_emr_nrl_treat  ALL FIELDS WITH
*       CORRESPONDING #( keys )
*      RESULT DATA(lt_nrm_emg_pdf)
*       FAILED DATA(lt_nrm_emg_pdf_failed).
*
*    LOOP AT lt_nrm_emg_pdf ASSIGNING FIELD-SYMBOL(<fs_nrm_emg_pdf>).
*
*      wa_xml-emg_bill_no            = <fs_nrm_emg_pdf>-emrno.
*      wa_xml-patient_name           = <fs_nrm_emg_pdf>-patname.
*      wa_xml-per_address            = <fs_nrm_emg_pdf>-zadd.
*      wa_xml-curr_address           = <fs_nrm_emg_pdf>-zadd.
*      wa_xml-attn_doc               = <fs_nrm_emg_pdf>-attenddoc.
*      wa_xml-adm_under1             = <fs_nrm_emg_pdf>-admund1.
*      wa_xml-adm_under2             = <fs_nrm_emg_pdf>-admund2.
*      wa_xml-adm_under3             = <fs_nrm_emg_pdf>-admund3.
*      wa_xml-adm_under4             = <fs_nrm_emg_pdf>-admund4.
*      wa_xml-age                    = <fs_nrm_emg_pdf>-age.
*      wa_xml-sex                    = <fs_nrm_emg_pdf>-gender.
*      wa_xml-brought_by             = <fs_nrm_emg_pdf>-brought.
*      wa_xml-relation               = <fs_nrm_emg_pdf>-rel.
*      wa_xml-phone_no               = <fs_nrm_emg_pdf>-relphone.
*      wa_xml-emg_regn_no            = <fs_nrm_emg_pdf>-emrno.
*      wa_xml-patient_id             = <fs_nrm_emg_pdf>-patientid.
*      wa_xml-temp                   = <fs_nrm_emg_pdf>-ztemp.
*      wa_xml-hr                     = <fs_nrm_emg_pdf>-hr.
*      wa_xml-rr                     = <fs_nrm_emg_pdf>-rr.
*      wa_xml-bp                     = <fs_nrm_emg_pdf>-bp.
*      wa_xml-spo2                   = <fs_nrm_emg_pdf>-spo2.
*      wa_xml-cbg                    = <fs_nrm_emg_pdf>-cbg.
*      wa_xml-cns                    = <fs_nrm_emg_pdf>-cns.
*      wa_xml-gcs                    = <fs_nrm_emg_pdf>-gcs.
*      wa_xml-cvs                    = <fs_nrm_emg_pdf>-cvs.
*      wa_xml-chest                  = <fs_nrm_emg_pdf>-chest.
*      wa_xml-pa                     = <fs_nrm_emg_pdf>-pa.
*      wa_xml-allergy_fd             = <fs_nrm_emg_pdf>-allergy.
*      wa_xml-last_food_taken        = <fs_nrm_emg_pdf>-foodtaken.
*      wa_xml-pain_score             = <fs_nrm_emg_pdf>-painscr.
*      wa_xml-blood_thining_agent    = <fs_nrm_emg_pdf>-bloodagnt.
*      wa_xml-lmp                    = <fs_nrm_emg_pdf>-lmp.
*      wa_xml-others                 = <fs_nrm_emg_pdf>-others.
*      wa_xml-co                     = <fs_nrm_emg_pdf>-co.
*      wa_xml-htn                    = <fs_nrm_emg_pdf>-htn.
*      wa_xml-dm                     = <fs_nrm_emg_pdf>-dm.
*      wa_xml-ihd                    = <fs_nrm_emg_pdf>-ihd.
*      wa_xml-cva                    = <fs_nrm_emg_pdf>-cva.
*      wa_xml-others2                = <fs_nrm_emg_pdf>-others.
*      wa_xml-prov_diagnosis         = <fs_nrm_emg_pdf>-prodiag.
*      wa_xml-investigation          = <fs_nrm_emg_pdf>-instname.
*      wa_xml-advice                 = <fs_nrm_emg_pdf>-advice.
*      wa_xml-medicine               = <fs_nrm_emg_pdf>-medication.
*      wa_xml-sys_date               = <fs_nrm_emg_pdf>-zdate.
*      wa_xml-sys_time               = <fs_nrm_emg_pdf>-ztime.
*      wa_xml-ep                     = <fs_nrm_emg_pdf>-attenddoc.
**      WA_XML-REG_NO = <FS_NRM_EMG_PDF>-.
**      WA_XML-MOB_NO = <FS_NRM_EMG_PDF>-.
*
*    ENDLOOP.
*
*    DATA: ls_cookies TYPE if_web_http_request=>cookies .
*    DATA: base64encoder TYPE REF TO cl_web_http_utility.
*    DATA(demo_mode) = abap_false.
*
*    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
*    DATA tpuser TYPE string.
*    DATA tppassword TYPE string.
*
*    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( name = 'x-csrf-token' value = 'fetch' )
*                                  ).
*
*    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.
*
*    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*
*    CALL TRANSFORMATION zyemr_nrl_treat SOURCE root = wa_xml  RESULT XML lo_xml_conv.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination) =
*             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
*
*        "adding headers
*        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
*        lo_web_http_request->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'token_type' value = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*
*        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
*        DATA(http_status_code) = http_response->get_status( ).
*        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).
*
*
*        DATA(cookies) = http_response->get_cookies(  ).
*        DATA(http_response_body) =  http_response->get_text( ).
*
*        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
*                              ( name = 'x-csrf-token' value =  x_csrf_token )
*                              ).
*        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
*          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
*                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
*        ENDLOOP.
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*        "set request method and execute request
*        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
*        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
*        DATA(lv_response) = lo_web_http_response->get_text( ).
*        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*    SPLIT lv_response AT ',' INTO TABLE DATA(itab).
*
*    LOOP AT itab INTO DATA(ls_tab).
*
*      IF sy-tabix EQ 1.
*        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(w_len) = strlen( ls_tab ).
*        w_len = w_len - 1.
**        subtract 1 from W_LEN.
*        DATA(lv_token) = ls_tab+0(w_len).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination2) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZEMG_NRML_TREAT' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .
*
*        "adding headers
*        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
*        lo_web_http_request2->set_header_fields( VALUE #(
*        (  name = if_web_http_header=>authorization value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = if_web_http_header=>accept value = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error.
*            "handle exception
*        ENDTRY.
*        DATA(lv_response2) = lo_web_http_response2->get_text( ).
*
*
*        DATA lr_data TYPE REF TO data.
*        lr_data = /ui2/cl_json=>generate(
*          json = lv_response2
*          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*        ).
*        IF lr_data IS BOUND.
*          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
*          __json2abap(
*            EXPORTING
*              ir_input_data = <data>
*            CHANGING
*              cr_abap_data = rs_form
*          ).
*
*        ENDIF.
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination3) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZEMG_NRML_TREAT/templates/ZEMG_NRML_TREAT' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .
*
*        "adding headers
*        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
*        lo_web_http_request3->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'Content-Type' value = 'application/json' )
*         ) ).
*
*        TRY.
*            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZEMG_NRML_TREAT/ZEMG_NRML_TREAT"}' ).
*          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).
*
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).
*
*        ENDTRY.
*        DATA(lv_response3) = lo_web_http_response3->get_text( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*
*    DATA lr_data2 TYPE REF TO data.
*    lr_data2 = /ui2/cl_json=>generate(
*  json = lv_response3
*  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*).
*    IF lr_data2 IS BOUND.
*      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
*      __json2abap(
*          EXPORTING
*            ir_input_data = <data2_opd>
*          CHANGING
*            cr_abap_data = rs_template
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(ls_output) = lo_xml_conv->get_output(  ).
*    TRY.
*        cl_fp_ads_util=>render_pdf(
*          EXPORTING
*            iv_locale       = 'en_US'
**            IV_PQ_NAME      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template-xdp_template
*            is_options      = VALUE #(
*              trace_level = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdf          = DATA(lv_pdf)
*        ).
*
*      CATCH cx_fp_ads_util.
*        "handle exception
*    ENDTRY.
*
*    <fs_nrm_emg_pdf>-attachment = lv_pdf.
*    <fs_nrm_emg_pdf>-mimetype = 'APPLICATION/PDF'.
*
*    CONCATENATE <fs_nrm_emg_pdf>-emrno '.PDF' INTO <fs_nrm_emg_pdf>-filename.
*
*    MODIFY ENTITIES OF zhims_i_emr_nrl_treat IN LOCAL MODE
*    ENTITY zhims_i_emr_nrl_treat
*    UPDATE FIELDS ( attachment mimetype filename )
*    WITH CORRESPONDING #( lt_nrm_emg_pdf )
*    REPORTED DATA(report_pdf)
*    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.

    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'NET'       "Normal Emergency Treatment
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
*    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*      IF ls_auth-deleteflag = abap_true.
*        result-%delete =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%delete =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.


  ENDMETHOD.

  METHOD PRINT_EMR.

    TYPES: BEGIN OF TY_XML,
*             emg_bill_no         TYPE zemr_no,
             NAME                TYPE ZPATIENT_NAME,
             PER_ADDRESS         TYPE ZEMR_NRL_TREAT-ZADD,
             CURR_ADDRESS        TYPE ZEMR_NRL_TREAT-ZREL_ADD,
             ATTN_DOC            TYPE ZINT_DCOTOR,
             ADM_UNDER1          TYPE  C LENGTH 140,
             ADM_UNDER2          TYPE ZINT_DCOTOR,
             ADM_UNDER3          TYPE ZINT_DCOTOR,
             ADM_UNDER4          TYPE ZINT_DCOTOR,
             CATE                TYPE ZEMR_NRL_TREAT-CATEGORY,
             LMP                 TYPE ZEMR_NRL_TREAT-LMP,
             AGE                 TYPE C LENGTH 40,
             SEX                 TYPE ZEMR_NRL_TREAT-GENDER,
             BROUGHT_BY          TYPE ZEMR_NRL_TREAT-BROUGHT,
             RELATION            TYPE ZEMR_NRL_TREAT-REL,
             PHONE_NO            TYPE ZEMR_NRL_TREAT-REL_PHONE,
             EMG_REGN_NO         TYPE ZEMR_NO,
             PATIENT_ID          TYPE ZPATIENT_ID,
             TRIAGE              TYPE ZEMR_NRL_TREAT-TRIAGE,
             TEMP                TYPE ZEMR_NRL_TREAT-ZTEMP,
             AIRWAY              TYPE ZEMR_NRL_TREAT-AIRWAY,
             HR                  TYPE ZEMR_NRL_TREAT-HR,
             RR                  TYPE ZEMR_NRL_TREAT-RR,
             BP                  TYPE ZEMR_NRL_TREAT-BP,
             SPO2                TYPE ZEMR_NRL_TREAT-SPO2,
             CBG                 TYPE ZEMR_NRL_TREAT-CBG,
             GCS                 TYPE ZEMR_NRL_TREAT-GCS,
             ALLERGY_FD          TYPE ZEMR_NRL_TREAT-ALLERGY,
             LAST_FOOD_TAKEN     TYPE ZEMR_NRL_TREAT-FOOD_TAKEN,
             PAIN_SCORE          TYPE ZEMR_NRL_TREAT-PAIN_SCR,
             BLOOD_THINING_AGENT TYPE ZEMR_NRL_TREAT-BLOOD_AGNT,
             OTHERS              TYPE ZEMR_NRL_TREAT-OTHERS,
*             co                  TYPE zemr_nrl_treat-co,
*             htn                 TYPE zemr_nrl_treat-htn,
*             dm                  TYPE zemr_nrl_treat-dm,
*             ihd                 TYPE zemr_nrl_treat-ihd,
*             cva                 TYPE zemr_nrl_treat-cva,
*             others2             TYPE zemr_nrl_treat-others,
*             prov_diagnosis      TYPE zemr_nrl_treat-pro_diag,
*             investigation       TYPE zemr_nrl_treat-inst_name,
*             advice              TYPE zemr_nrl_treat-advice,
*             medicine            TYPE zemr_nrl_treat-medication,
             SYS_DATE            TYPE ZEMR_NRL_TREAT-ZDATE,
             SYS_TIME            TYPE ZEMR_NRL_TREAT-ZTIME,
             EP                  TYPE ZINT_DCOTOR,
             REG_NO              TYPE C LENGTH 10,
             MOB_NO              TYPE ZEMR_NRL_TREAT-REL_PHONE,
             CHIEF_COMP_TXT      TYPE C LENGTH 30,
             CHIEF_COMP_VAL      TYPE ZEMR_NRL_TREAT-CO,
             PRE_COMP_TXT        TYPE C LENGTH 30,
             PRE_COMP_VAL        TYPE ZEMR_NRL_TREAT-HO,
             CNS_TXT             TYPE C LENGTH 30,
             CNS                 TYPE ZEMR_NRL_TREAT-CNS,
             CVS_TXT             TYPE C LENGTH 30,
             CVS                 TYPE ZEMR_NRL_TREAT-CVS,
             CHEST_TXT           TYPE C LENGTH 30,
             CHEST               TYPE ZEMR_NRL_TREAT-CHEST,
             PA_TXT              TYPE C LENGTH 30,
             PA                  TYPE ZEMR_NRL_TREAT-PA,
             PAST_HIST_TXT       TYPE C LENGTH 30,
             PAST_HIST_VAL       TYPE ZEMR_NRL_TREAT-PAST_HISTORY,
             MED_HIST_TXT        TYPE C LENGTH 30,
             MED_HIST_VAL        TYPE ZEMR_NRL_TREAT-MEDICATION,
             PROV_DIAG_TXT       TYPE C LENGTH 30,
             PROV_DIAG_VAL       TYPE ZEMR_NRL_TREAT-PRO_DIAG,
             INVEST_TXT          TYPE C LENGTH 30,
             INVEST_VAL          TYPE ZEMR_NRL_TREAT-INST_NAME,
             MANAG_TXT           TYPE C LENGTH 30,
             MANAG_VAL           TYPE ZEMR_NRL_TREAT-ADVICE,
*             row1       TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
*             row2       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
           END OF TY_XML.

    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
          WA_XML TYPE TY_XML.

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

    READ ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
      ENTITY ZHIMS_I_EMR_NRL_TREAT  ALL FIELDS WITH
      CORRESPONDING #( KEYS )
      RESULT DATA(LT_NRM_EMG_PDF)
      FAILED DATA(LT_NRM_EMG_PDF_FAILED).

    LOOP AT LT_NRM_EMG_PDF ASSIGNING FIELD-SYMBOL(<FS_NRM_EMG_PDF>).

      SELECT SINGLE ZDOB, ZAGE
       FROM ZPATIENT_REG
       WHERE CUSTOMERID EQ @<FS_NRM_EMG_PDF>-PATIENTID INTO ( @DATA(LV_DOB), @<FS_NRM_EMG_PDF>-AGE ).

      SELECT SINGLE SUPPLIER FROM I_SUPPLIER
      WHERE UPPER( SUPPLIERNAME ) EQ @<FS_NRM_EMG_PDF>-ATTENDDOC INTO @DATA(LV_DOC_ID).

*      DATA(obj_class) = NEW zdate_to_age(  ).
**      lv_cdate = sys_date.
*      obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
*      e_year = e_years.
*      e_month = e_months.
*      e_day = e_days.

      SELECT SINGLE * FROM ZPATIENT_REG
      WHERE CUSTOMERID EQ @<FS_NRM_EMG_PDF>-PATIENTID
      INTO  @DATA(WA_PAT_REG).

      DATA(OBJ_CLASS) = NEW ZDATE_TO_AGE(  ).

      OBJ_CLASS->DATE_TO_AGE( EXPORTING I_FROM_DATE = WA_PAT_REG-ZDOB I_TO_DATE = SYS_DATE IMPORTING E_AGE_YEARS = E_YEARS E_AGE_MONTHS = E_MONTHS E_AGE_DAYS = E_DAYS ).

      E_YEAR = E_YEARS.
      E_MONTH = E_MONTHS.
      E_DAY = E_DAYS.

      IF WA_PAT_REG-ZDOB IS INITIAL.
        SHIFT WA_PAT_REG-ZAGE LEFT DELETING LEADING '0'.
        CONCATENATE WA_PAT_REG-ZAGE WA_PAT_REG-ZAGE_UNIT INTO WA_XML-AGE SEPARATED BY SPACE.
      ELSE.

        IF E_YEAR IS INITIAL OR E_MONTH IS INITIAL.
          CONCATENATE E_DAY 'Days' INTO WA_XML-AGE SEPARATED BY SPACE.
        ELSEIF E_YEAR IS INITIAL.
          CONCATENATE E_MONTH 'Months' E_DAY 'Days' INTO WA_XML-AGE SEPARATED BY SPACE.
        ELSE.
          CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_XML-AGE SEPARATED BY SPACE.

        ENDIF.

      ENDIF.


*      wa_xml-emg_bill_no            = <fs_nrm_emg_pdf>-emrno.
*      wa_xml-name                   = <fs_nrm_emg_pdf>-patname.
      CONCATENATE WA_PAT_REG-ZTITLE WA_PAT_REG-ZFNAME WA_PAT_REG-ZMNAME WA_PAT_REG-ZLNAME INTO WA_XML-NAME SEPARATED BY SPACE.
      WA_XML-PER_ADDRESS            = <FS_NRM_EMG_PDF>-ZADD.
      WA_XML-CURR_ADDRESS           = <FS_NRM_EMG_PDF>-ZADD.
      WA_XML-ATTN_DOC               = <FS_NRM_EMG_PDF>-ATTENDDOC.
*      wa_xml-adm_under1             = <fs_nrm_emg_pdf>-admund1.
*      wa_xml-adm_under2             = <fs_nrm_emg_pdf>-admund2.
*      wa_xml-adm_under3             = <fs_nrm_emg_pdf>-admund3.
*      wa_xml-adm_under4             = <fs_nrm_emg_pdf>-admund4.
      WA_XML-CATE                   = <FS_NRM_EMG_PDF>-CATEGORY.
      WA_XML-LMP                    = <FS_NRM_EMG_PDF>-LMP.
*      wa_xml-age                    = <fs_nrm_emg_pdf>-age.
*      CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-age SEPARATED BY space.
      WA_XML-SEX                    = <FS_NRM_EMG_PDF>-GENDER.
      WA_XML-BROUGHT_BY             = <FS_NRM_EMG_PDF>-BROUGHT.
      WA_XML-RELATION               = <FS_NRM_EMG_PDF>-REL.
      WA_XML-PHONE_NO               = <FS_NRM_EMG_PDF>-RELPHONE.
      WA_XML-EMG_REGN_NO            = <FS_NRM_EMG_PDF>-EMRNO.
      WA_XML-PATIENT_ID             = <FS_NRM_EMG_PDF>-PATIENTID.
      WA_XML-TRIAGE                 = <FS_NRM_EMG_PDF>-TRIAGE.
      WA_XML-AIRWAY                 = <FS_NRM_EMG_PDF>-AIRWAY.
      WA_XML-TEMP                   = <FS_NRM_EMG_PDF>-ZTEMP.
      WA_XML-HR                     = <FS_NRM_EMG_PDF>-HR.
      WA_XML-RR                     = <FS_NRM_EMG_PDF>-RR.
      WA_XML-BP                     = <FS_NRM_EMG_PDF>-BP.
      WA_XML-SPO2                   = <FS_NRM_EMG_PDF>-SPO2.
      WA_XML-CBG                    = <FS_NRM_EMG_PDF>-CBG.
      WA_XML-GCS                    = <FS_NRM_EMG_PDF>-GCS.
      WA_XML-ALLERGY_FD             = <FS_NRM_EMG_PDF>-ALLERGY.
      WA_XML-LAST_FOOD_TAKEN        = <FS_NRM_EMG_PDF>-FOODTAKEN.
      WA_XML-PAIN_SCORE             = <FS_NRM_EMG_PDF>-PAINSCR.
      WA_XML-BLOOD_THINING_AGENT    = <FS_NRM_EMG_PDF>-BLOODAGNT.
      WA_XML-OTHERS                 = <FS_NRM_EMG_PDF>-OTHERS.
*      wa_xml-co                     = <fs_nrm_emg_pdf>-co.
*      wa_xml-htn                    = <fs_nrm_emg_pdf>-htn.
*      wa_xml-dm                     = <fs_nrm_emg_pdf>-dm.
*      wa_xml-ihd                    = <fs_nrm_emg_pdf>-ihd.
*      wa_xml-cva                    = <fs_nrm_emg_pdf>-cva.
*      wa_xml-others2                = <fs_nrm_emg_pdf>-others.
      WA_XML-SYS_DATE               = <FS_NRM_EMG_PDF>-ZDATE.
      WA_XML-SYS_TIME               = <FS_NRM_EMG_PDF>-ZTIME.
      WA_XML-EP                     = <FS_NRM_EMG_PDF>-ATTENDDOC.
      WA_XML-REG_NO = LV_DOC_ID.
      WA_XML-MOB_NO = <FS_NRM_EMG_PDF>-RELPHONE.

      WA_XML-CHIEF_COMP_TXT  = 'Chief Complaint(s) :'.
      WA_XML-CHIEF_COMP_VAL  = <FS_NRM_EMG_PDF>-CO.
      WA_XML-PRE_COMP_TXT    = 'Presenting Complaint(s) :'.
      WA_XML-PRE_COMP_VAL    = <FS_NRM_EMG_PDF>-HO.
      WA_XML-CNS_TXT         = 'CNS :'.
      WA_XML-CNS             = <FS_NRM_EMG_PDF>-CNS.
      WA_XML-CVS_TXT         = 'CVS :'.
      WA_XML-CVS             = <FS_NRM_EMG_PDF>-CVS.
      WA_XML-CHEST_TXT       = 'CHEST :'.
      WA_XML-CHEST           = <FS_NRM_EMG_PDF>-CHEST.
      WA_XML-PA_TXT          = 'P/A :'.
      WA_XML-PA              = <FS_NRM_EMG_PDF>-PA.
      WA_XML-PAST_HIST_TXT   = 'Past History :'.
      WA_XML-PAST_HIST_VAL   = <FS_NRM_EMG_PDF>-PASTHISTORY.
      WA_XML-MED_HIST_TXT    = 'Medication History :'.
      WA_XML-MED_HIST_VAL    = <FS_NRM_EMG_PDF>-MEDICATION.
      WA_XML-PROV_DIAG_TXT   = 'Provisional Diagnosis :'.
      WA_XML-PROV_DIAG_VAL   = <FS_NRM_EMG_PDF>-PRODIAG.
      WA_XML-INVEST_TXT      = 'Investigation :'.
      WA_XML-INVEST_VAL      = <FS_NRM_EMG_PDF>-INSTNAME.
      WA_XML-MANAG_TXT       = 'Management :'.
      WA_XML-MANAG_VAL       = <FS_NRM_EMG_PDF>-ADVICE.
*      WA_XML-REG_NO = <FS_NRM_EMG_PDF>-.
*      WA_XML-MOB_NO = <FS_NRM_EMG_PDF>-.

      IF <FS_NRM_EMG_PDF>-ADMUND1 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND2  IS INITIAL AND <FS_NRM_EMG_PDF>-ADMUND3 IS INITIAL AND <FS_NRM_EMG_PDF>-ADMUND4 IS INITIAL.
        WA_XML-ADM_UNDER1 = <FS_NRM_EMG_PDF>-ADMUND1.

      ELSEIF <FS_NRM_EMG_PDF>-ADMUND1 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND2  IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND3 IS INITIAL AND <FS_NRM_EMG_PDF>-ADMUND4 IS INITIAL.
        CONCATENATE <FS_NRM_EMG_PDF>-ADMUND1 ',' <FS_NRM_EMG_PDF>-ADMUND2 INTO WA_XML-ADM_UNDER1 SEPARATED BY SPACE.

      ELSEIF  <FS_NRM_EMG_PDF>-ADMUND1 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND2  IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND3 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND4 IS INITIAL.
*
        CONCATENATE <FS_NRM_EMG_PDF>-ADMUND1 ',' <FS_NRM_EMG_PDF>-ADMUND2 ',' <FS_NRM_EMG_PDF>-ADMUND3 INTO WA_XML-ADM_UNDER1 SEPARATED BY SPACE.

      ELSEIF  <FS_NRM_EMG_PDF>-ADMUND1 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND2  IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND3 IS NOT INITIAL AND <FS_NRM_EMG_PDF>-ADMUND4 IS NOT INITIAL.
*
        CONCATENATE <FS_NRM_EMG_PDF>-ADMUND1 ',' <FS_NRM_EMG_PDF>-ADMUND2 ',' <FS_NRM_EMG_PDF>-ADMUND3 ',' <FS_NRM_EMG_PDF>-ADMUND4 INTO WA_XML-ADM_UNDER1 SEPARATED BY SPACE.

      ENDIF.
    ENDLOOP.

    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
    DATA(DEMO_MODE) = ABAP_FALSE.

    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
    DATA TPUSER TYPE STRING.
    DATA TPPASSWORD TYPE STRING.

    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
                                  ).

    DATA: LO_XML_CONV TYPE REF TO CL_SXML_STRING_WRITER.

    LO_XML_CONV = CL_SXML_STRING_WRITER=>CREATE( TYPE = IF_SXML=>CO_XT_XML10 ).

    CALL TRANSFORMATION ZYEMR_NRL_TREAT SOURCE ROOT = WA_XML  RESULT XML LO_XML_CONV.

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
        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES_IPD>).
          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES_IPD>-NAME I_PATH = <FS_COOKIES_IPD>-PATH I_VALUE = <FS_COOKIES_IPD>-VALUE
                                                         I_DOMAIN = <FS_COOKIES_IPD>-DOMAIN I_EXPIRES = <FS_COOKIES_IPD>-EXPIRES I_SECURE = <FS_COOKIES_IPD>-SECURE ).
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
             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZEMG_NRML_TREAT' ).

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
        TRY.
            DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
          CATCH CX_WEB_HTTP_CLIENT_ERROR.
            "handle exception
        ENDTRY.
        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).


        DATA LR_DATA TYPE REF TO DATA.
        LR_DATA = /UI2/CL_JSON=>GENERATE(
          JSON = LV_RESPONSE2
          PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
        ).
        IF LR_DATA IS BOUND.
          ASSIGN LR_DATA->* TO FIELD-SYMBOL(<DATA>).
          __JSON2ABAP(
            EXPORTING
              IR_INPUT_DATA = <DATA>
            CHANGING
              CR_ABAP_DATA = RS_FORM
          ).

        ENDIF.
      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(LO_HTTP_DESTINATION3) =
             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZEMG_NRML_TREAT/templates/ZEMG_NRML_TREAT' ).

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
            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZEMG_NRML_TREAT/ZEMG_NRML_TREAT"}' ).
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


    DATA LR_DATA2 TYPE REF TO DATA.
    LR_DATA2 = /UI2/CL_JSON=>GENERATE(
  JSON = LV_RESPONSE3
  PRETTY_NAME = /UI2/CL_JSON=>PRETTY_MODE-CAMEL_CASE
).
    IF LR_DATA2 IS BOUND.
      ASSIGN LR_DATA2->* TO FIELD-SYMBOL(<DATA2_OPD>).
      __JSON2ABAP(
          EXPORTING
            IR_INPUT_DATA = <DATA2_OPD>
          CHANGING
            CR_ABAP_DATA = RS_TEMPLATE
      ).
    ENDIF.

**********************************************************************
**********************************************************************
    DATA(LS_OUTPUT) = LO_XML_CONV->GET_OUTPUT(  ).
    TRY.
        CL_FP_ADS_UTIL=>RENDER_PDF(
          EXPORTING
            IV_LOCALE       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
            IV_XML_DATA     = LS_OUTPUT
            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
            IS_OPTIONS      = VALUE #(
              TRACE_LEVEL = 2 "Use 0 in production environment
            )
          IMPORTING
            EV_TRACE_STRING = DATA(LV_TRACE)
            EV_PDF          = DATA(LV_PDF)
        ).

      CATCH CX_FP_ADS_UTIL.
        "handle exception
    ENDTRY.

    <FS_NRM_EMG_PDF>-ATTACHMENT = LV_PDF.
    <FS_NRM_EMG_PDF>-MIMETYPE = 'APPLICATION/PDF'.

    CONCATENATE <FS_NRM_EMG_PDF>-EMRNO '.PDF' INTO <FS_NRM_EMG_PDF>-FILENAME.

    MODIFY ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
    ENTITY ZHIMS_I_EMR_NRL_TREAT
    UPDATE FIELDS ( ATTACHMENT MIMETYPE FILENAME )
    WITH CORRESPONDING #( LT_NRM_EMG_PDF )
    REPORTED DATA(REPORT_PDF)
    FAILED DATA(FAILED_PDF).

  ENDMETHOD.

  METHOD GET_INSTANCE_FEATURES.
    TRY.
        DATA(LV_USER_BP) = CL_ABAP_CONTEXT_INFO=>GET_USER_BUSINESS_PARTNER_ID( ).
      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM ZAUTH_ADMIN_TAB
    WHERE APPNAME = 'NET'       "Normal Emergency Treatment
    AND USERID = @LV_USER_BP
    INTO @DATA(LS_AUTH).

    READ ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
          ENTITY ZHIMS_I_EMR_NRL_TREAT ALL FIELDS
          WITH CORRESPONDING #( KEYS )
          RESULT DATA(LT_EMR).
    LOOP AT LT_EMR INTO DATA(LS_EMR).

      SELECT SINGLE * FROM ZEMR_NRL_TREAT WHERE
           PATIENTID = @LS_EMR-PATIENTID
           AND EMRNO = @LS_EMR-EMRNO
           INTO @DATA(EMRDB).

      APPEND VALUE #(

     %TKY = LS_EMR-%TKY
   %ACTION-EDIT  = COND #( WHEN  LS_AUTH-UPDATEFLAG = ABAP_TRUE
                                   OR EMRDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %UPDATE = COND #(  WHEN  LS_AUTH-UPDATEFLAG = ABAP_TRUE
                                   OR EMRDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
   %DELETE = COND #(  WHEN  LS_AUTH-DELETEFLAG = ABAP_TRUE
                                   OR EMRDB IS INITIAL
                                   THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                   ELSE IF_ABAP_BEHV=>FC-O-DISABLED )


     %ACTION-PRINT_EMR  = COND #( WHEN LS_EMR-%IS_DRAFT = IF_ABAP_BEHV=>MK-OFF
                                THEN IF_ABAP_BEHV=>FC-O-ENABLED
                                ELSE IF_ABAP_BEHV=>FC-O-DISABLED )
               ) TO RESULT.
    ENDLOOP.

  ENDMETHOD.

  METHOD MANDATORY_FIELD_CHECK.
    DATA PERMISSION_REQUEST TYPE STRUCTURE FOR PERMISSIONS REQUEST ZHIMS_I_EMR_NRL_TREAT.
    DATA REPORTED_PATIENT LIKE LINE OF REPORTED-ZHIMS_I_EMR_NRL_TREAT.
    DATA(DESCRIPTION_PERMISSION_REQUEST) = CAST CL_ABAP_STRUCTDESCR( CL_ABAP_TYPEDESCR=>DESCRIBE_BY_DATA_REF( REF #( PERMISSION_REQUEST-%FIELD ) ) ).
    DATA(COMPONENTS_PERMISSION_REQUEST) = DESCRIPTION_PERMISSION_REQUEST->GET_COMPONENTS(  ).

    LOOP AT COMPONENTS_PERMISSION_REQUEST INTO DATA(COMPONENT_PERMISSION_REQUEST).
      PERMISSION_REQUEST-%FIELD-(COMPONENT_PERMISSION_REQUEST-NAME) = IF_ABAP_BEHV=>MK-ON.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF ZHIMS_I_EMR_NRL_TREAT IN LOCAL MODE
    ENTITY ZHIMS_I_EMR_NRL_TREAT
    ALL FIELDS
    WITH CORRESPONDING #( KEYS )
    RESULT DATA(ENTITIES).

    LOOP AT ENTITIES INTO DATA(ENTITY).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY ZHIMS_I_EMR_NRL_TREAT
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

          APPEND VALUE #( %TKY = ENTITY-%TKY ) TO FAILED-ZHIMS_I_EMR_NRL_TREAT.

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
                                                           TEXT       = |Mandatory field { ERROR_LABLE } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND REPORTED_PATIENT  TO REPORTED-ZHIMS_I_EMR_NRL_TREAT.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

ENDCLASS.
